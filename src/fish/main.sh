#!/usr/bin/env bash
set -eo pipefail

FEATURE_ID="fish"
# shellcheck source=common.sh
. "$(dirname "$0")/common.sh"

require_root
load_os

log "DEPRECATED: this feature is no longer developed."
log "Use ghcr.io/meaningful-ooo/devcontainer-features/fish:2 instead."

PURE=${PURE:-"true"}
REMOTE_USER=${_REMOTE_USER:-"root"}

check_packages fish curl ca-certificates git
fish --version

# Runs a fish command as the given user (Fisher plugins live in the user's home).
fish_as() {
    local user=$1
    local command=$2
    if [ "${user}" = "root" ]; then
        fish -c "${command}"
    else
        su "${user}" -s "$(command -v fish)" -c "${command}"
    fi
}

users="root"
if [ "${REMOTE_USER}" != "root" ] && id -u "${REMOTE_USER}" >/dev/null 2>&1; then
    users="root ${REMOTE_USER}"
fi

for user in ${users}; do
    log "Installing Fisher for ${user}..."
    fish_as "${user}" 'curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher'
    if [ "${PURE}" = "true" ]; then
        log "Installing Pure for ${user}..."
        fish_as "${user}" 'fisher install pure-fish/pure'
    fi
done

cleanup
log "Done!"
