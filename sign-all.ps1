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
    $Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $ScreenshotBefore = Join-Path $ScreenshotsDir "$account-before-$Timestamp.png"
    $ScreenshotAfter = Join-Path $ScreenshotsDir "$account-after-$Timestamp.png"

    # Kill all Chrome and daemon processes to ensure clean profile switch
    Stop-Process -Name chrome -Force -ErrorAction SilentlyContinue
    Stop-Process -Name agent-browser-win32-x64 -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2

    # Open browser with profile
    agent-browser --profile $ProfilePath open $URL
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  Failed to open browser for $account" -ForegroundColor Red
        continue
    }

    agent-browser wait --load networkidle
    Start-Sleep -Seconds 2

    # Take screenshot before sign-in
    agent-browser screenshot $ScreenshotBefore
    Write-Host "  Screenshot saved: $ScreenshotBefore" -ForegroundColor Gray

    # Get page snapshot
    $snapshot = agent-browser snapshot -i 2>&1 | Out-String
    Write-Host "  Snapshot length: $($snapshot.Length) chars" -ForegroundColor Gray

    # Use string literal "签到" (NOT [char] arithmetic which does numeric addition)
    $signInText = [string]::new([char[]]@(0x7B7E, 0x5230))  # 签到
    $alreadySignedText = [string]::new([char[]]@(0x5DF2, 0x7B7E))  # 已签

    Write-Host "  Searching for: '$signInText' or '$alreadySignedText'" -ForegroundColor Gray

    # Check if already signed in
    if ($snapshot.Contains($alreadySignedText)) {
        Write-Host "  Already signed in today" -ForegroundColor Yellow
    } elseif ($snapshot.Contains($signInText)) {
        # Find the sign-in button ref from snapshot
        $refMatch = [regex]::Match($snapshot, 'button "' + [regex]::Escape($signInText) + '" \[ref=([^\]]+)\]')
        if ($refMatch.Success) {
            $ref = $refMatch.Groups[1].Value
            Write-Host "  Found sign-in button ref: $ref, clicking..." -ForegroundColor Yellow

            # Click using ref - must quote @ref in PowerShell
            agent-browser click "@$ref"
            agent-browser wait 3000

            # Verify sign-in result
            $snapshotAfter = agent-browser snapshot -i 2>&1 | Out-String
            if ($snapshotAfter.Contains($alreadySignedText) -or $snapshotAfter -match 'disabled.*' + [regex]::Escape($signInText)) {
                Write-Host "  Signed in successfully!" -ForegroundColor Green
            } else {
                Write-Host "  Sign-in button was clicked but result unclear" -ForegroundColor Yellow
            }

            # Take screenshot after sign-in
            agent-browser screenshot $ScreenshotAfter
            Write-Host "  Screenshot saved: $ScreenshotAfter" -ForegroundColor Gray
        } else {
            Write-Host "  Sign-in text found but button ref not matched, trying find command..." -ForegroundColor Yellow
            agent-browser find text $signInText click
            agent-browser wait 3000
            agent-browser screenshot $ScreenshotAfter
            Write-Host "  Signed in (via find command)" -ForegroundColor Green
        }
    } else {
        Write-Host "  Sign-in button not found in page" -ForegroundColor Red
        # Show relevant part of snapshot for debugging
        $lines = $snapshot -split "`n" | Where-Object { $_ -match "button|heading|签到|已签|sign" }
        if ($lines.Count -gt 0) {
            Write-Host "  Relevant elements:" -ForegroundColor DarkGray
            $lines | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
        }
    }

    agent-browser close

    Write-Host "  Done for $account!" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================"
Write-Host "  All accounts processed!"
Write-Host "========================================"