#!/usr/bin/env bash
# TypeScript and Go gate. Every dependency comes from the npm registry and
# the Go module proxy, at the version this repository's manifests name:
# the TypeScript package installs its `@tabnas` packages from the registry,
# and the Go module builds with no workspace (GOWORK=off), so no checkout
# beside this one is read and both are tested against what a consumer
# installs. The tests that run programs on transduce and render are
# dmog's, which .github/workflows/downstream.yml runs against this
# checkout.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)

echo "typescript: install alchemy (25%)"
(cd "$ROOT/ts" && npm install --ignore-scripts --no-save)
echo "typescript: test alchemy (50%)"
(cd "$ROOT/ts" && npm test)

echo "go: test alchemy (75%)"
(cd "$ROOT/go" && GOWORK=off go test -count=1 ./...)
echo "go: vet alchemy (100%)"
(cd "$ROOT/go" && GOWORK=off go vet ./...)
echo "polyglot gate: green"
