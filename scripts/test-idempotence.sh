#!/usr/bin/env bash
# Installs a feature twice in the same container: the second install must
# succeed too (a feature can be reinstalled with other options, or appear in a
# base image that already has it), and must leave the shell rc files unchanged
# (no line appended again).
#
# Usage: scripts/test-idempotence.sh FEATURE [IMAGE]
set -euo pipefail

feature=$1
image=${2:-debian:stable-slim}
repo="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -d "${repo}/src/${feature}" ]; then
    echo "Unknown feature: ${feature}" >&2
    exit 1
fi

echo "Installing '${feature}' twice in ${image}..."
docker run --rm -v "${repo}/src/${feature}:/feature:ro" "${image}" sh -c '
    set -e
    cp -r /feature /tmp/feature
    cd /tmp/feature
    export _REMOTE_USER=root _REMOTE_USER_HOME=/root
    echo "--- first install"
    ./install.sh > /tmp/first.log 2>&1 || { cat /tmp/first.log; exit 1; }
    rc_files="/etc/bash.bashrc /etc/bash/bashrc /root/.bashrc /root/.zshrc"
    for rc in $rc_files; do
        [ -f "$rc" ] && cp "$rc" "/tmp/after-first-$(echo "$rc" | tr / _)"
    done
    echo "--- second install"
    ./install.sh > /tmp/second.log 2>&1 || { cat /tmp/second.log; exit 1; }
    for rc in $rc_files; do
        [ -f "$rc" ] || continue
        if ! cmp -s "$rc" "/tmp/after-first-$(echo "$rc" | tr / _)"; then
            echo "(!) $rc changed during the second install:"
            diff "/tmp/after-first-$(echo "$rc" | tr / _)" "$rc" || true
            exit 1
        fi
    done
    echo "OK: installed twice"
'
