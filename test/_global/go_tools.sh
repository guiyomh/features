#!/bin/bash
# The Go tools of this repository, installed after the official Go feature
# (installsAfter), used together on a small module.

set -e

# shellcheck source=/dev/null
source dev-container-features-test-lib

module="$(mktemp -d)"
cd "${module}"
cat > go.mod <<'GOMOD'
module example.com/demo

go 1.22
GOMOD
cat > demo.go <<'GO'
// Package demo is a tiny module for the global scenario.
package demo

// Add returns the sum of a and b.
func Add(a, b int) int { return a + b }
GO
cat > demo_test.go <<'GO'
package demo

import "testing"

func TestAdd(t *testing.T) {
	if Add(1, 2) != 3 {
		t.Fatal("1 + 2 != 3")
	}
}
GO

check "go" go version
check "gotestsum runs the tests" gotestsum --format testname -- ./...
check "golangci-lint lints the module" golangci-lint run ./...
check "gomarkdoc documents the module" bash -c "gomarkdoc ./... | grep -q 'func Add'"
check "mage" mage -version
check "goreleaser" goreleaser --version

reportResults
