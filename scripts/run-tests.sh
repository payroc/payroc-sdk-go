#!/usr/bin/env bash
# Run tests after resetting WireMock's request journal.
# This ensures counts are fresh on every invocation.

set -e

WIREMOCK_URL="${WIREMOCK_URL:-http://localhost:8080}"

echo "Resetting WireMock request journal at $WIREMOCK_URL..."
if curl -s -o /dev/null -w "%{http_code}" -X POST "$WIREMOCK_URL/__admin/reset" | grep -q "200"; then
    echo "WireMock reset OK."
else
    echo "WARNING: Could not reset WireMock. Tests may fail if WireMock has stale request history."
fi

echo "Running tests..."
go test ./... "$@"
