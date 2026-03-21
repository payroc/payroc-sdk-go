#!/usr/bin/env pwsh
# Run tests after resetting WireMock's request journal.
# This ensures counts are fresh on every invocation.

param(
    [string]$WiremockUrl = $env:WIREMOCK_URL
)

$ComposeFile = "wiremock/docker-compose.test.yml"

# If WIREMOCK_URL is not set, try to discover the dynamic port from docker-compose
if (-not $WiremockUrl) {
    if (Test-Path $ComposeFile) {
        try {
            $PortOutput = docker compose -f $ComposeFile port wiremock 8080 2>$null
            if ($PortOutput) {
                $Port = ($PortOutput -split ':')[-1]
                $WiremockUrl = "http://localhost:$Port"
                Write-Host "Discovered WireMock on dynamic port: $WiremockUrl"
            }
        } catch {
            # Ignore errors from docker compose port (e.g., container not running)
        }
    }
    if (-not $WiremockUrl) {
        $WiremockUrl = "http://localhost:8080"
    }
}

$env:WIREMOCK_URL = $WiremockUrl

Write-Host "Resetting WireMock request journal at $WiremockUrl..."
try {
    Invoke-RestMethod -Method POST -Uri "$WiremockUrl/__admin/reset" -ContentType "application/json" -Body '{}' | Out-Null
    Write-Host "WireMock reset OK."
} catch {
    Write-Warning "Could not reset WireMock: $_"
    Write-Warning "Tests may fail if WireMock has stale request history."
}

Write-Host "Running tests..."
go test ./... @args
