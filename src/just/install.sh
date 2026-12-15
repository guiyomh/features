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

echo -e "\nsource <(just --completions bash)\n" >> "${_REMOTE_USER_HOME}/.bashrc"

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
