#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="just"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
LSPVERSION=${LSPVERSION:-"false"}

case "${ARCH}" in
    amd64) asset_arch="x86_64" ;;
    arm64) asset_arch="aarch64" ;;
esac

# just tags have no "v" prefix
resolve_version VERSION casey/just ""

tmp="$(download_tarball "https://github.com/casey/just/releases/download/${VERSION}/just-${VERSION}-${asset_arch}-unknown-linux-musl.tar.gz")"
install -m 0755 "${tmp}/just" /usr/local/bin/just
mkdir -p /usr/share/man/man1
install -m 0644 "${tmp}/just.1" /usr/share/man/man1/just.1
rm -rf "${tmp}"

# Shell completions, system-wide. Rewriting these files makes a reinstall
# idempotent (the old ~/.bashrc line was appended again on every install).
mkdir -p /usr/share/bash-completion/completions /usr/local/share/zsh/site-functions /usr/share/fish/vendor_completions.d
just --completions bash > /usr/share/bash-completion/completions/just
just --completions zsh > /usr/local/share/zsh/site-functions/_just
just --completions fish > /usr/share/fish/vendor_completions.d/just.fish

# Without the bash-completion package, nothing loads the file above:
# source it from the system bashrc, once.
if [ ! -f /usr/share/bash-completion/bash_completion ]; then
    case "${OS_FAMILY}" in
        debian) bashrc=/etc/bash.bashrc ;;
        alpine) bashrc=/etc/bash/bashrc ;;
    esac
    completion_line='[ -f /usr/share/bash-completion/completions/just ] && . /usr/share/bash-completion/completions/just'
    mkdir -p "$(dirname "${bashrc}")"
    if ! grep -qxF "${completion_line}" "${bashrc}" 2>/dev/null; then
        echo "${completion_line}" >> "${bashrc}"
    fi
fi

just --version

if [ "${LSPVERSION}" != "false" ]; then
    # just-lsp tags have no "v" prefix
    resolve_version LSPVERSION terror/just-lsp ""
    install_from_tarball \
        "https://github.com/terror/just-lsp/releases/download/${LSPVERSION}/just-lsp-${LSPVERSION}-${asset_arch}-unknown-linux-musl.tar.gz" \
        "just-lsp"
    log "just-lsp ${LSPVERSION} installed."
fi

cleanup
log "Done!"
