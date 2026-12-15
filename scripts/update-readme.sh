#!/usr/bin/env bash
# Regenerates the list of features in README.md (between the features:start and
# features:end markers) from src/*/devcontainer-feature.json.
#
# Usage: scripts/update-readme.sh [--check]
#   --check  fail instead of writing when README.md is out of date (used in CI)
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
readme="${repo}/README.md"
namespace="ghcr.io/guiyomh/features"

table="$(
    echo "| Feature | Description | Version | Reference |"
    echo "|---|---|---|---|"
    for json in "${repo}"/src/*/devcontainer-feature.json; do
        jq -r --arg ns "${namespace}" '
            (.version | split(".")[0]) as $major
            | "| [\(.id)](src/\(.id)) \(if .deprecated then "⚠️ deprecated" else "" end)"
              + " | \(.description | gsub("\\|"; "\\|"))"
              + " | \(.version)"
              + " | `\($ns)/\(.id):\($major)` |"
        ' "${json}"
    done | sed 's/  *|/ |/g'
)"

# The table goes through the environment: BSD awk (macOS) rejects newlines in -v.
generated="$(TABLE="${table}" awk '
    /<!-- features:start -->/ { print; print ""; print ENVIRON["TABLE"]; print ""; skip = 1; next }
    /<!-- features:end -->/ { skip = 0 }
    !skip { print }
' "${readme}")"

if [ "${1:-}" = "--check" ]; then
    if [ "${generated}" != "$(cat "${readme}")" ]; then
        echo "README.md is out of date: run 'just readme'" >&2
        diff <(cat "${readme}") <(echo "${generated}") >&2 || true
        exit 1
    fi
    echo "README.md is up to date"
else
    echo "${generated}" > "${readme}"
    echo "README.md updated"
fi
