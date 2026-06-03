$URL = "https://card-game.yuimeta.com/draw"
$ProfilesDir = Join-Path $PSScriptRoot "profiles"
$ScreenshotsDir = Join-Path $PSScriptRoot "screenshots"

if (-not (Test-Path $ScreenshotsDir)) {
    New-Item -ItemType Directory -Path $ScreenshotsDir -Force | Out-Null
}

$accounts = Get-ChildItem -Path $ProfilesDir -Directory | ForEach-Object { $_.Name }

Write-Host "========================================"
Write-Host "  Batch Sign-in Script"
Write-Host "  Found $($accounts.Count) accounts"
Write-Host "========================================"

foreach ($account in $accounts) {
    Write-Host ""
    Write-Host "Processing $account..." -ForegroundColor Cyan
    
    $ProfilePath = Join-Path $ProfilesDir $account
    
    agent-browser --profile $ProfilePath open $URL
    agent-browser wait --load networkidle
    
    # Get page snapshot to check button status
    $snapshot = agent-browser snapshot -i 2>&1 | Out-String
    
    if ($snapshot.Contains([char]0x7B7E + [char]0x5230)) {
        # Found sign-in button, click it
        agent-browser find text ([char]0x7B7E + [char]0x5230) click
        agent-browser wait 2000
        Write-Host "  Signed in successfully!" -ForegroundColor Green
    } elseif ($snapshot.Contains([char]0x5DF2 + [char]0x7B7E)) {
        Write-Host "  Already signed in today" -ForegroundColor Yellow
    } else {
        Write-Host "  Sign-in button not found" -ForegroundColor Red
    }
    
    agent-browser close
    
    Write-Host "  Done for $account!" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================"
Write-Host "  All accounts processed!"
Write-Host "========================================"
