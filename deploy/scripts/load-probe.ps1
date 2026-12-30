# PowerShell load probe for Windows workstation during live Blue-Green cutover & switchback.
# Usage: .\load-probe.ps1 -BaseUrl "http://<PROD_IP>" -DurationSeconds 60
param(
    [Parameter(Mandatory = $true)][string]$BaseUrl,
    [int]$DurationSeconds = 60
)

$endTime = (Get-Date).AddSeconds($DurationSeconds)
$total = 0; $success = 0; $errors = 0; $lastKey = ""

Write-Host "Probing $BaseUrl/api/checkout?delayMs=250 for ${DurationSeconds}s..." -ForegroundColor Cyan
while ((Get-Date) -lt $endTime) {
    $total++
    try {
        $resp = Invoke-RestMethod -Uri "$BaseUrl/api/checkout?delayMs=250" -TimeoutSec 5
        $success++
        $key = "$($resp.slot):$($resp.version)"
        if ($key -ne $lastKey) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] TRAFFIC TRANSITION -> slot=$($resp.slot) version=$($resp.version) (req #$total)" -ForegroundColor Green
            $lastKey = $key
        }
    } catch {
        $errors++
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] ERROR: $($_.Exception.Message) (req #$total)" -ForegroundColor Red
    }
    Start-Sleep -Milliseconds 200
}

Write-Host "=========================================="
Write-Host "Load Probe Complete: Total=$total | Success=$success | Errors=$errors"
Write-Host "=========================================="
if ($errors -gt 0) { exit 1 }
