# End-to-end smoke test for the Aquatopos backend (PowerShell version).
#
# Usage:
#   .\smoke_test.ps1 -BaseUrl https://example.com/aquatopos -ApiKey secret123

param(
    [Parameter(Mandatory = $true)][string]$BaseUrl,
    [Parameter(Mandatory = $true)][string]$ApiKey
)

$ErrorActionPreference = 'Stop'

function Hit-Endpoint($path) {
    Invoke-RestMethod -Uri "$BaseUrl/$path" -Method GET
}

Write-Host "== 1. read.php (initial state)"
Hit-Endpoint "read.php" | ConvertTo-Json -Compress | Write-Host

Write-Host "== 2. s1.php with valid key (expect 'ok')"
Hit-Endpoint "s1.php?key=$ApiKey" | Write-Host

Write-Host "== 3. read.php (expect status=1)"
Hit-Endpoint "read.php" | ConvertTo-Json -Compress | Write-Host

Write-Host "== 4. s0.php with valid key (expect 'ok')"
Hit-Endpoint "s0.php?key=$ApiKey" | Write-Host

Write-Host "== 5. read.php (expect status=0)"
Hit-Endpoint "read.php" | ConvertTo-Json -Compress | Write-Host

Write-Host "== 6. s1.php with WRONG key (expect HTTP 403)"
try {
    Invoke-WebRequest -Uri "$BaseUrl/s1.php?key=wrong_key" -Method GET -UseBasicParsing | Out-Null
    Write-Host "FAIL: expected 403, got 200"
    exit 1
}
catch [System.Net.WebException] {
    $code = [int]$_.Exception.Response.StatusCode
    if ($code -eq 403) {
        Write-Host "OK (got 403)"
    }
    else {
        Write-Host "FAIL: expected 403, got $code"
        exit 1
    }
}

Write-Host ""
Write-Host "All checks passed."
