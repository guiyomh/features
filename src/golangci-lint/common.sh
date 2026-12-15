#!/usr/bin/env bash
# Shared helpers for the features of this repository.
#
# Source of truth: scripts/lib/common.sh. Every src/<feature>/common.sh is a copy
# made by `just sync-lib` (the spec has no shared-library mechanism, and only the
# files inside a feature folder are published with it). Edit the source, then
# run `just sync-lib`; CI fails if a copy differs from the source.
#
# Usage, at the top of main.sh (install.sh is a shared bootstrap that runs it):
#   set -eo pipefail
#   FEATURE_ID="<id>"
#   . "$(dirname "$0")/common.sh"
#   require_root
#   load_os

GITHUB_URL="https://github.com"

# Logs go to stderr so that functions can return values on stdout.
log() {
    echo "[${FEATURE_ID:-feature}] $*" >&2
}

die() {
    echo "(!) [${FEATURE_ID:-feature}] $*" >&2
    exit 1
}

require_root() {
    if [ "$(id -u)" -ne 0 ]; then
        die 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    fi
}

# Sets OS_ID (from /etc/os-release) and OS_FAMILY ("debian" or "alpine").
# os-release is read in a subshell: sourcing it directly would overwrite the
# feature options, since it defines VERSION (and NAME, ID...) too.
load_os() {
    local os_id_like
    # shellcheck source=/dev/null
    OS_ID="$(. /etc/os-release && echo "${ID}")"
    # shellcheck source=/dev/null
    os_id_like="$(. /etc/os-release && echo "${ID_LIKE:-}")"
    case "${OS_ID}" in
        debian|ubuntu) OS_FAMILY="debian" ;;
        alpine) OS_FAMILY="alpine" ;;
        *)
            case " ${os_id_like} " in
                *" debian "*|*" ubuntu "*) OS_FAMILY="debian" ;;
                *) die "Unsupported distribution '${OS_ID}'. Supported: Debian, Ubuntu, Alpine." ;;
            esac
        ;;
    esac
    export DEBIAN_FRONTEND=noninteractive
}

# Sets ARCH to "amd64" or "arm64". Each feature maps it to its release naming.
detect_arch() {
    # shellcheck disable=SC2034 # ARCH is this function's output
    case "$(uname -m)" in
        x86_64|amd64) ARCH="amd64" ;;
        aarch64|arm64) ARCH="arm64" ;;
        *) die "Unsupported architecture '$(uname -m)'. Supported: amd64, arm64." ;;
    esac
}

apt_get_update() {
    if [ "$(find /var/lib/apt/lists -mindepth 1 -maxdepth 1 2>/dev/null | wc -l)" = "0" ]; then
        log "Running apt-get update..."
        apt-get update -y >&2
    fi
}

# Installs the given packages if any of them is missing. Package manager output
# goes to stderr, so that check_packages can run inside a command substitution.
check_packages() {
    case "${OS_FAMILY}" in
        debian)
            if ! dpkg -s "$@" >/dev/null 2>&1; then
                apt_get_update
                apt-get -y install --no-install-recommends "$@" >&2
            fi
        ;;
        alpine)
            if ! apk -e info "$@" >/dev/null 2>&1; then
                apk add --no-cache "$@" >&2
            fi
        ;;
    esac
}

cleanup() {
    if [ "${OS_FAMILY}" = "debian" ]; then
        rm -rf /var/lib/apt/lists/*
    fi
}

# Sorts X.Y[.Z] versions, newest first, with POSIX sort only (busybox has no -V).
sort_versions_desc() {
    sort -t. -k1,1nr -k2,2nr -k3,3nr | uniq
}

# resolve_version VAR OWNER/REPO [TAG_PREFIX]
#
# Resolves the version requested in the variable VAR against the tags of the
# GitHub repository, and stores the exact version (without prefix) back in VAR:
#   latest      -> newest stable X.Y[.Z] tag
#   1 or 1.40   -> newest stable tag with that prefix
#   1.40.0      -> that exact tag (pre-releases such as 2.0.0-beta.1 are accepted
#                  when given exactly)
# A leading "v" in the requested value is ignored. TAG_PREFIX defaults to "v";
# pass "" for repositories whose tags have no prefix.
#
# Uses `git ls-remote` rather than the GitHub API: no rate limit on shared CI IPs.
resolve_version() {
    local var=$1
    local repo=$2
    local prefix=${3-v}
    local requested=${!var}
    requested=${requested#v}

    if ! command -v git >/dev/null 2>&1; then
        check_packages git
    fi
    check_packages ca-certificates

    local tags
    tags="$(git ls-remote --tags --refs "${GITHUB_URL}/${repo}" | sed -nE "s#.*refs/tags/${prefix}##p")"
    local stable
    stable="$(echo "${tags}" | grep -E '^[0-9]+\.[0-9]+(\.[0-9]+)?$' | sort_versions_desc || true)"

    local resolved=""
    if [ "${requested}" = "latest" ]; then
        resolved="$(echo "${stable}" | sed -n 1p)"
    elif [[ "${requested}" =~ ^[0-9]+\.[0-9]+\.[0-9]+ ]] && echo "${tags}" | grep -qxF "${requested}"; then
        # Exact match only for full versions: some repositories also have
        # moving major tags (golangci-lint has "v1"), which must not win over
        # the prefix search below.
        resolved="${requested}"
    else
        resolved="$(echo "${stable}" | grep -E -m 1 "^${requested//./\\.}(\\.|$)" || true)"
    fi

    if [ -z "${resolved}" ]; then
        {
            echo "(!) [${FEATURE_ID:-feature}] Invalid ${var} value: '${!var}'"
            echo "Use 'latest', a major/minor prefix (e.g. '1' or '1.40') or an exact version."
            echo "Most recent valid values:"
            echo "${stable}" | sed -n '1,10s/^/  /p'
            if [ -n "${FEATURE_ID:-}" ] && [ "${var}" = "VERSION" ]; then
                echo ""
                echo "Hint: in devcontainer.json, a string value sets the version of the tool, not of the feature:"
                echo "  \"ghcr.io/guiyomh/features/${FEATURE_ID}\": \"1.2.3\"   -> installs version 1.2.3 of the tool"
                echo "To pin the feature version, put it in the reference and pass options as an object:"
                echo "  \"ghcr.io/guiyomh/features/${FEATURE_ID}:0\": { \"version\": \"latest\" }"
            fi
        } >&2
        exit 1
    fi

    printf -v "${var}" '%s' "${resolved}"
    log "${var}=${resolved}"
}

# download_tarball URL
#
# Downloads and extracts a .tar.gz archive into a new temporary directory, and
# prints the path of that directory. The caller removes it when done.
download_tarball() {
    local url=$1
    local tmp
    tmp="$(mktemp -d)"

    check_packages curl ca-certificates
    log "Downloading ${url}"
    curl -fsSL -o "${tmp}/archive.tar.gz" "${url}" || die "Download failed: ${url}"
    tar -xzf "${tmp}/archive.tar.gz" -C "${tmp}"
    rm -f "${tmp}/archive.tar.gz"
    echo "${tmp}"
}

# install_from_tarball URL MEMBER [NAME]
#
# Downloads a .tar.gz archive and installs MEMBER (path of the binary inside the
# archive) as /usr/local/bin/NAME (default: basename of MEMBER).
install_from_tarball() {
    local url=$1
    local member=$2
    local name=${3:-$(basename "$2")}
    local tmp
    tmp="$(download_tarball "${url}")"
    install -m 0755 "${tmp}/${member}" "/usr/local/bin/${name}"
    rm -rf "${tmp}"
}
