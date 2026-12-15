#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="gotestsum"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
resolve_version VERSION gotestyourself/gotestsum

install_from_tarball \
    "https://github.com/gotestyourself/gotestsum/releases/download/v${VERSION}/gotestsum_${VERSION}_linux_${ARCH}.tar.gz" \
    "gotestsum"

gotestsum --version

cleanup
log "Done!"
