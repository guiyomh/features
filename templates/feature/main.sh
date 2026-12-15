#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="__ID__"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"latest"}
# TODO: GitHub repository whose tags hold the versions (and the tag prefix if not "v")
resolve_version VERSION OWNER/REPO

# TODO: map ARCH (amd64 or arm64) to the release naming, and fix the archive URL and
# the path of the binary inside the archive.
install_from_tarball \
    "https://github.com/OWNER/REPO/releases/download/v${VERSION}/__ID___${VERSION}_linux_${ARCH}.tar.gz" \
    "__ID__"

__ID__ --version

cleanup
log "Done!"
