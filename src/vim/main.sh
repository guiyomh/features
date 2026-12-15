#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="vim"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os
check_packages vim

vim --version | sed -n 1p

cleanup
log "Done!"
