#!/usr/bin/env bash
set -e
source dev-container-features-test-lib
check "just" just --version
check "no just-lsp" bash -c "! command -v just-lsp"
reportResults
