# Auto Sign-in

Multi-account automatic sign-in tool for Kesini Card Game.

## Features

- Multi-account support with isolated browser profiles
- Automatic daily sign-in
- Screenshot capture for verification
- Smart detection of already signed-in status

## Prerequisites

- Windows PowerShell 5.1+
- [agent-browser](https://github.com/nicholasoxford/agent-browser) CLI tool

Install agent-browser:

```powershell
npm install -g agent-browser
```

## Project Structure

```
autoSign/
├── login.ps1          # Login script for initial authentication
├── sign-in.ps1        # Single account sign-in script
├── sign-all.ps1       # Batch sign-in for all accounts
├── create-task.ps1    # Create Windows scheduled task
├── profiles/          # Browser profile storage
│   ├── account1/      # Profile for account1
│   └── account2/      # Profile for account2
└── screenshots/       # Sign-in screenshots
```

## Usage

### Step 1: Add New Account

Edit `login.ps1` and `sign-in.ps1` to add new account name to `ValidateSet`:

```powershell
[ValidateSet("account1", "account2", "account3")]
```

Create profile directory:

```powershell
mkdir profiles\account3
```

### Step 2: Login (First Time Only)

Run login script for each account:

```powershell
.\login.ps1 -Account account1
.\login.ps1 -Account account2
```

A browser window will open. Login to the website, then press any key in the terminal to save the session.

### Step 3: Daily Sign-in

**Single account:**

```powershell
.\sign-in.ps1 -Account account1
```

**All accounts:**

```powershell
.\sign-all.ps1
```

## Automation

### Windows Task Scheduler

**Method 1: Use the provided script (Recommended)**

```powershell
.\create-task.ps1
```

This creates a daily task named "AutoSignIn" that runs at 8:00 AM.

**Method 2: Manual creation via GUI**

1. Press `Win + R`, type `taskschd.msc` to open Task Scheduler
2. Click "Create Basic Task" on the right panel
3. Configure:
   - **Name**: Auto Sign-in
   - **Trigger**: Daily
   - **Time**: 08:00 (adjust as needed)
   - **Action**: Start a program
   - **Program**: `powershell.exe`
   - **Arguments**: `-ExecutionPolicy Bypass -File "D:\TraePro\autoSign\sign-all.ps1"`

**Manage scheduled tasks:**

```powershell
# View task status
Get-ScheduledTask -TaskName "AutoSignIn"

# Run task manually
Start-ScheduledTask -TaskName "AutoSignIn"

# Disable task
Disable-ScheduledTask -TaskName "AutoSignIn"

# Enable task
Enable-ScheduledTask -TaskName "AutoSignIn"

# Delete task
Unregister-ScheduledTask -TaskName "AutoSignIn" -Confirm:$false
```

### Cron (WSL/Linux)

```bash
0 8 * * * powershell.exe -ExecutionPolicy Bypass -File "/mnt/d/TraePro/autoSign/sign-all.ps1"
```

## Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| URL | Target website URL | https://card-game.yuimeta.com/draw |
| ProfilesDir | Browser profiles directory | ./profiles |
| ScreenshotsDir | Screenshots output directory | ./screenshots |

## Troubleshooting

**Element not found error:**
- The website may have updated. Run with `--headed` flag to debug.
- Check if already signed in today.

**Profile ignored warning:**
- Close existing browser session first: `agent-browser close`

**Login state not saved:**
- Ensure you press any key in the terminal after logging in.
- Check profile directory permissions.

## License

MIT
