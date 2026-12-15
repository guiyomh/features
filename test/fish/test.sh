#!/bin/bash

set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "fish version" fish --version
check "fisher installed" fish -c "fisher --version"
check "pure installed" fish -c "fisher list | grep -q pure-fish/pure"

reportResults
