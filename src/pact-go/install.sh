#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="pact-go"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
detect_arch

VERSION=${VERSION:-"2.0.0-beta.10"}
resolve_version VERSION pact-foundation/pact-go

install_from_tarball \
    "https://github.com/pact-foundation/pact-go/releases/download/v${VERSION}/pact-go_${VERSION}_linux_${ARCH}.tar.gz" \
    "pact-go"

# Downloads the Pact FFI library into /usr/local/lib
pact-go -l DEBUG install
chmod 0755 /usr/local/lib/libpact_ffi.so

cleanup
log "Done!"
