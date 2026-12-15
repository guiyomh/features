#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="golangci-lint"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
resolve_version VERSION golangci/golangci-lint

name="golangci-lint-${VERSION}-linux-${ARCH}"
install_from_tarball \
    "https://github.com/golangci/golangci-lint/releases/download/v${VERSION}/${name}.tar.gz" \
    "${name}/golangci-lint"

golangci-lint --version

cleanup
log "Done!"
