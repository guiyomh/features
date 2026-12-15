#!/bin/bash

set -e

# git is present: the feature installs it to resolve versions
LATEST_VERSION="$(git ls-remote --tags --refs https://github.com/casey/just \
    | sed -nE 's#.*refs/tags/([0-9]+\.[0-9]+\.[0-9]+)$#\1#p' \
    | sort -t. -k1,1nr -k2,2nr -k3,3nr | sed -n 1p)"

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "version" bash -c "just --version | grep -F '${LATEST_VERSION}'"
check "bash completion" test -s /usr/share/bash-completion/completions/just
check "zsh completion" test -s /usr/local/share/zsh/site-functions/_just
check "fish completion" test -s /usr/share/fish/vendor_completions.d/just.fish

reportResults
