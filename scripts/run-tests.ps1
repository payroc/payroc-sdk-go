#!/usr/bin/env pwsh
# Run tests after resetting WireMock's request journal.
# This ensures counts are fresh on every invocation.

param(
    [string]$WiremockUrl = $env:WIREMOCK_URL
)

if (-not $WiremockUrl) {
    $WiremockUrl = "http://localhost:8080"
}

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
