#!/bin/sh
# Entry point of every feature: makes sure bash is available, then runs main.sh
# with it. Bare images such as alpine do not ship bash, and main.sh needs it.
#
# Source of truth: scripts/lib/install.sh. Every src/<feature>/install.sh is a
# copy made by `just sync-lib`; CI fails if a copy differs from the source.
# Put the feature's own logic in src/<feature>/main.sh.
set -e

cd "$(dirname "$0")"

if ! command -v bash >/dev/null 2>&1; then
    if command -v apk >/dev/null 2>&1; then
        echo "bash not found: installing it with apk..."
        apk add --no-cache bash
    else
        echo "(!) bash is required to install this feature, and no known package manager was found to install it." >&2
        exit 1
    fi
fi

exec bash ./main.sh "$@"
