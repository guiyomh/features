#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="gomarkdoc"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
resolve_version VERSION princjef/gomarkdoc

name="gomarkdoc_${VERSION}_linux_${ARCH}"
install_from_tarball \
    "https://github.com/princjef/gomarkdoc/releases/download/v${VERSION}/${name}.tar.gz" \
    "${name}/gomarkdoc"

gomarkdoc --version

cleanup
log "Done!"
