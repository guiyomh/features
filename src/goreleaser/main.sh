#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="goreleaser"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
resolve_version VERSION goreleaser/goreleaser

case "${ARCH}" in
    amd64) asset_arch="x86_64" ;;
    arm64) asset_arch="arm64" ;;
esac
install_from_tarball \
    "https://github.com/goreleaser/goreleaser/releases/download/v${VERSION}/goreleaser_Linux_${asset_arch}.tar.gz" \
    "goreleaser"

goreleaser --version

cleanup
log "Done!"
