# Ground Branch Watchdog

**Windows watchdog and player monitoring for Ground Branch dedicated servers**

Created by **Blackheart_Six and assisted by ChatGPT AI**

---

## 1. Overview

The Ground Branch Watchdog is a Windows-based utility designed to start, update, and monitor a Ground Branch dedicated server.

It also monitors player connections and disconnections, records player history, and sends server and player notifications to Discord.

This package is intended for Ground Branch. It does not include Arma Reforger monitoring or hardware monitoring.

## 2. Package Contents

This package contains three script files and a Git configuration file:

| File | Description |
|---|---|
| `GroundBranchWatchdog.bat` | Starts, updates, and monitors the Ground Branch dedicated server |
| `GroundBranchPlayerMonitor.ps1` | Monitors player connections and disconnections and records player history |
| `SendDiscord.ps1` | Sends watchdog and player-monitor notifications to Discord |
| `.gitignore` | Excludes local logs and private files from Git tracking |

## 3. Requirements

- Windows computer running a Ground Branch dedicated server
- SteamCMD installed on the computer
- Windows PowerShell
- Discord server and Discord webhook (optional)

## 4. Installation

1. Download or clone this repository.
2. Create a folder to hold the watchdog files. For example:

   `C:\ServerWatchDogs`

3. Copy the three script files into that folder.
4. Keep all three files together in the same folder.
5. Keep the supplied `.gitignore` file in the repository.

**Important:** The folder shown above is an example, not a required installation location. You can use another location as long as all three script files remain together.

## 5. Configure the Watchdog

Open `GroundBranchWatchdog.bat` in a text editor such as Notepad.

Find the configuration section near the top of the file:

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

The supplied watchdog uses:

- **Steam App ID:** `476400`
- **SteamCMD:** Used to check for and install server updates.

Review the server startup arguments in the batch file. If your server setup requires different arguments, adjust them carefully for your installation.

## 6. Configure the Player Monitor

Open `GroundBranchPlayerMonitor.ps1` in a text editor.

Find the configuration section:

```powershell
$LogDirectory = "C:\groundbranchserver\GroundBranch\Saved\Logs"
$MaxPlayers = 12
$GameName = "GROUND BRANCH"
```

Adjust these settings:

| Setting | Description |
|---|---|
| `$LogDirectory` | Location of your Ground Branch server log files |
| `$MaxPlayers` | Maximum player count configured for your server |
| `$GameName` | Name displayed in Discord player notifications |

The monitor looks for the newest `GroundBranch*.log` file in the configured log directory.

## 7. Configure Discord Notifications

Discord notifications are optional.

Each server administrator must create their own Discord webhook.

### 1. Create a Discord webhook

1. Open your Discord server.
2. Navigate to the text channel where you want notifications to appear.
3. Open the channel's **Edit Channel** settings.
4. Select **Integrations**.
5. Select **Webhooks**.
6. Click **New Webhook**.
7. Give the webhook a name, such as `Ground Branch Watchdog`.
8. Confirm that it is assigned to the correct notification channel.
9. Click **Copy Webhook URL**.

Keep this URL private. Do not share it or publish it on GitHub.

### 2. Configure the Windows environment variable

The scripts read the webhook from a Windows User environment variable named:

`DISCORD_WEBHOOK_URL`

To set the variable:

1. Open Windows PowerShell under the same Windows account that will run the watchdog.
2. Paste the following commands:

```powershell
$Webhook = Read-Host "Paste your Discord webhook URL"
[Environment]::SetEnvironmentVariable("DISCORD_WEBHOOK_URL", $Webhook, "User")
Remove-Variable Webhook
```

3. Paste your own Discord webhook URL when prompted.
4. Close and reopen any command windows or applications that were already running before setting the variable.

Run the watchdog under the same Windows user account where the environment variable was created.

**Important:** Anyone with access to your webhook URL may be able to post messages to your Discord channel.

If you do not configure a webhook, Discord notifications will not work. The watchdog and player monitor can still be used without Discord notifications.

## 8. Starting the Watchdog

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

## 9. Server Shutdown and Restart

Ground Branch supports scheduled server shutdown and restart settings through its server configuration (`server.ini`).

The watchdog detects when the Ground Branch server process stops and begins its update and startup process.

Scheduled shutdown settings are separate from the watchdog and should be configured through the Ground Branch server configuration where applicable.

The watchdog does not configure the server's scheduled shutdown settings.

## 10. Log Files and Player History

The watchdog creates:

`GroundBranchWatchdog.log`

This file records watchdog activity and SteamCMD update output.

The player monitor creates:

`GroundBranchPlayerHistory.log`

This file records player connection and disconnection events, including:

- Player names
- SteamIDs

**IMPORTANT — KEEP PLAYER HISTORY PRIVATE**

- Do not upload `GroundBranchPlayerHistory.log` to GitHub.
- Do not publish player names or SteamIDs.
- Do not share private player history publicly.
- Keep local server logs and watchdog logs private.

The included `.gitignore` excludes log files and player history from Git tracking.

**Ground Branch recommends regular server shutdown and restart.** Follow the server's recommended restart practices and configure scheduled shutdown settings through `server.ini` where applicable.

Do not include live player history logs when sharing or publishing the watchdog package.

## 11. Troubleshooting

### Watchdog does not detect the server

- Check `SERVER_DIR` and `SERVER_BIN` in `GroundBranchWatchdog.bat`.
- Confirm the server executable exists at the configured location.
- Confirm `SERVER_TITLE` matches the actual server window title.

### SteamCMD update fails

- Check `STEAMCMD_DIR`.
- Confirm `steamcmd.exe` exists in that directory.
- Confirm the server computer has internet access.

### Player monitor does not detect players

- Check `$LogDirectory` in `GroundBranchPlayerMonitor.ps1`.
- Confirm the path points to your Ground Branch server's log directory.
- Confirm the server is generating `GroundBranch*.log` files.
- Confirm `GroundBranchPlayerMonitor.ps1` and `SendDiscord.ps1` are in the same folder.

### Discord notifications fail

- Confirm `DISCORD_WEBHOOK_URL` is set for the Windows user running the watchdog.
- Confirm the webhook URL is valid.
- Confirm the webhook is assigned to the correct Discord channel.
- Restart the watchdog after setting or changing the variable.

## 12. Important Notes

- The supplied paths are from the original author's computer. They must be changed to match your own installation.
- Keep the three script files together in one folder.
- Keep the `.gitignore` file in the repository.
- Each administrator must use their own Discord webhook.
- Do not share your Discord webhook URL.
- Do not publish live server logs, player history, SteamIDs, or private configuration files.
- Test the watchdog in your own server environment before relying on it for unattended operation.

---

Created by **Blackheart_Six and assisted by ChatGPT AI**
