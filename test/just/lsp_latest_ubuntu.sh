#!/usr/bin/env bash
set -e
source dev-container-features-test-lib
check "just" just --version
check "just-lsp" just-lsp --version
reportResults
