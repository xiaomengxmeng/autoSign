param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("account1", "account2")]
    [string]$Account
)

$URL = "https://card-game.yuimeta.com/draw"
$ProfilePath = Join-Path $PSScriptRoot "profiles\$Account"

Write-Host "========================================"
Write-Host "  Login Script - Account: $Account"
Write-Host "  Please login in browser"
Write-Host "  Close browser when done"
Write-Host "========================================"

agent-browser --headed --profile $ProfilePath open $URL
agent-browser wait --load networkidle

Write-Host ""
Write-Host "Page loaded. Please login now..."
Write-Host "Press any key after you finish login to save state..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

agent-browser close

Write-Host ""
Write-Host "Login state saved for $Account!"
