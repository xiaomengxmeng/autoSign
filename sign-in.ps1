param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("account1", "account2")]
    [string]$Account
)

$URL = "https://card-game.yuimeta.com/draw"
$ProfilePath = Join-Path $PSScriptRoot "profiles\$Account"
$ScreenshotsDir = Join-Path $PSScriptRoot "screenshots"

# Fix encoding: agent-browser outputs UTF-8, PowerShell must decode as UTF-8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

if (-not (Test-Path $ScreenshotsDir)) {
    New-Item -ItemType Directory -Path $ScreenshotsDir -Force | Out-Null
}

Write-Host "Processing $Account..."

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

Write-Host "  Done for $Account!"
