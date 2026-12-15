#!/usr/bin/env bash
set -e
source dev-container-features-test-lib
check "just-lsp 0.4.2" bash -c "just-lsp --version | grep 0.4.2"
reportResults
