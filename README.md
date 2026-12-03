# Ground Branch Watchdog

**Created by Blackheart_Six and ChatGPT AI**

A Windows batch-file watchdog and PowerShell player-monitoring system for Ground Branch dedicated servers.

The watchdog monitors the Ground Branch server process, checks for updates through SteamCMD, starts the server when it is offline, and sends status notifications to Discord.

The player monitor tracks player connections and disconnections, maintains a local player history, and reports current player counts to Discord.

## Features

- Monitors the Ground Branch dedicated server process.
- Automatically checks for server updates through SteamCMD.
- Starts the server when it is not detected.
- Detects server startup failures and retries.
- Starts a separate player-monitoring process.
- Tracks player connections and disconnections.
- Records player names and SteamIDs in a local history file.
- Sends server and player notifications to Discord.
- Keeps the Discord webhook in a Windows environment variable rather than in the scripts.

## Files

| File | Purpose |
|---|---|
| `GroundBranchWatchdog.bat` | Main server watchdog and restart process |
| `GroundBranchPlayerMonitor.ps1` | Monitors player activity and maintains player history |
| `SendDiscord.ps1` | Sends notifications to Discord |
| `.gitignore` | Excludes local logs and private files from Git |

## Requirements

- Windows computer or dedicated server
- Ground Branch dedicated server installation
- SteamCMD
- Windows PowerShell
- Discord server and webhook URL

## Installation

1. Download or clone this repository.
2. Place the three script files together in a folder on your server.
3. Open `GroundBranchWatchdog.bat` in a text editor.
4. Review the configuration paths and settings.
5. Configure the Discord webhook environment variable as described below.
6. Start the watchdog by running `GroundBranchWatchdog.bat`.

## Configuration

**Important:** The paths in the included scripts reflect the original author's installation. They are examples, not required installation locations. You must adjust them to match your own server setup.

### 1. Watchdog configuration

Open `GroundBranchWatchdog.bat` and locate the configuration section:

```bat
set "SERVER_DIR=C:\groundbranchserver"
set "SERVER_BIN=%SERVER_DIR%\GroundBranch\Binaries\Win64"
set "STEAMCMD_DIR=C:\SteamCMD"
set "SERVER_EXE=GroundBranchServer-Win64-Shipping.exe"
set "STEAM_APP_ID=476400"
set "SERVER_TITLE=GROUND BRANCH SERVER"
```

Adjust the directory paths to match your installation.

The server executable name, Steam application ID, and server window title should match your Ground Branch installation and launch configuration.

### 2. Player monitor configuration

Open `GroundBranchPlayerMonitor.ps1` and locate the configuration section:

```powershell
$LogDirectory = "C:\groundbranchserver\GroundBranch\Saved\Logs"
$MaxPlayers = 12
$GameName = "GROUND BRANCH"
```

Adjust these settings:

- `$LogDirectory`: Location of your Ground Branch server log files.
- `$MaxPlayers`: Your server's maximum player count.
- `$GameName`: Name displayed in Discord player notifications.

The monitor looks for the newest `GroundBranch*.log` file in the configured log directory.

### 3. Discord webhook configuration

The Discord webhook is stored as a Windows **User environment variable** named:

`DISCORD_WEBHOOK_URL`

Create this variable in Windows Environment Variables and set its value to your Discord webhook URL.

Do not paste the webhook URL directly into `SendDiscord.ps1`.

After creating or changing the variable, restart the watchdog and any PowerShell sessions that need to use it.

**Never publish your Discord webhook URL.** Anyone with access to it may be able to send messages to your Discord channel.

## Starting the Watchdog

Run:

`GroundBranchWatchdog.bat`

The watchdog will:

1. Initialize and send a watchdog-started notification.
2. Start the player monitor.
3. Check whether the Ground Branch server process is running.
4. If the server is offline, run SteamCMD to check for updates.
5. Start the Ground Branch server.
6. Continue monitoring the server and recover if it stops.

The watchdog uses the server window title for process detection. Avoid changing the configured title unless you also update the watchdog configuration.

## Server Shutdown and Restart

The watchdog detects when the Ground Branch server process stops and begins its update and startup process.

Scheduled shutdown settings are separate from the watchdog and should be configured through the Ground Branch server configuration (`server.ini`) where applicable.

The watchdog does not configure the server's scheduled shutdown settings.

## Local Logs and Player Privacy

The player monitor creates:

`GroundBranchPlayerHistory.log`

This file records player connection and disconnection events, including player names and SteamIDs.

**IMPORTANT: PLAYER HISTORY IS PRIVATE.**

- Do not upload `GroundBranchPlayerHistory.log` to GitHub.
- Do not publish player names or SteamIDs.
- Do not share private player history publicly.
- Keep local server logs and watchdog logs private.

The included `.gitignore` excludes log files and player history from Git tracking.

The watchdog also creates:

`GroundBranchWatchdog.log`

This file records watchdog activity and SteamCMD update output.

Keep these local files on your server. Do not include them in public releases.

## Troubleshooting

### Discord notifications are not working

Check that:

- `DISCORD_WEBHOOK_URL` exists as a Windows User environment variable.
- The webhook URL is correct.
- The watchdog is running under the same Windows user that owns the environment variable.

### The watchdog does not detect the server

Check that:

- The Ground Branch server is running.
- `SERVER_TITLE` matches the actual server window title.
- The server executable and directory paths are correct.

### The player monitor does not detect players

Check that:

- `$LogDirectory` points to the Ground Branch server's log directory.
- The server is generating `GroundBranch*.log` files.
- `GroundBranchPlayerMonitor.ps1` and `SendDiscord.ps1` are in the same folder.

## Important Notes

- This project is provided as-is.
- Your installation paths and server settings may differ from the author's.
- Review the configuration before running the watchdog.
- Keep your Discord webhook private.
- Keep player history and local logs private.
- Do not publish personal player information.

---

**Created by Blackheart_Six and ChatGPT AI**
