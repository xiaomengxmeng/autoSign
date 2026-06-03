# Create Windows Scheduled Task for Auto Sign-in

$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument '-ExecutionPolicy Bypass -File "D:\TraePro\autoSign\sign-all.ps1"'
$trigger = New-ScheduledTaskTrigger -Daily -At 8am
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopOnIdleEnd -AllowStartIfOnBatteries

Register-ScheduledTask -TaskName "AutoSignIn" -Action $action -Trigger $trigger -Settings $settings -Description "Daily auto sign-in for Kesini Card Game" -Force

Write-Host "Scheduled task 'AutoSignIn' created successfully!" -ForegroundColor Green
Write-Host "The task will run daily at 8:00 AM" -ForegroundColor Cyan
