#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="mage"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
resolve_version VERSION magefile/mage

case "${ARCH}" in
    amd64) asset_arch="64bit" ;;
    arm64) asset_arch="ARM64" ;;
esac
install_from_tarball \
    "https://github.com/magefile/mage/releases/download/v${VERSION}/mage_${VERSION}_Linux-${asset_arch}.tar.gz" \
    "mage"

mage -version

cleanup
log "Done!"
