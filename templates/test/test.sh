#!/bin/bash

set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

check "__ID__ version" __ID__ --version

reportResults
