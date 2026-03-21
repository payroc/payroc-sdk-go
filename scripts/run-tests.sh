#!/usr/bin/env bash
# Run tests after resetting WireMock's request journal.
# This ensures counts are fresh on every invocation.

set -e

COMPOSE_FILE="wiremock/docker-compose.test.yml"

# If WIREMOCK_URL is not set, try to discover the dynamic port from docker-compose
if [ -z "$WIREMOCK_URL" ]; then
    if [ -f "$COMPOSE_FILE" ]; then
        PORT_OUTPUT=$(docker compose -f "$COMPOSE_FILE" port wiremock 8080 2>/dev/null || true)
        if [ -n "$PORT_OUTPUT" ]; then
            WIREMOCK_PORT=$(echo "$PORT_OUTPUT" | cut -d: -f2)
            WIREMOCK_URL="http://localhost:${WIREMOCK_PORT}"
            echo "Discovered WireMock on dynamic port: $WIREMOCK_URL"
        fi
    fi
    WIREMOCK_URL="${WIREMOCK_URL:-http://localhost:8080}"
fi

export WIREMOCK_URL

echo "Resetting WireMock request journal at $WIREMOCK_URL..."
if curl -s -o /dev/null -w "%{http_code}" -X POST "$WIREMOCK_URL/__admin/reset" | grep -q "200"; then
    echo "WireMock reset OK."
else
    echo "WARNING: Could not reset WireMock. Tests may fail if WireMock has stale request history."
fi

echo "Running tests..."
go test ./... "$@"
