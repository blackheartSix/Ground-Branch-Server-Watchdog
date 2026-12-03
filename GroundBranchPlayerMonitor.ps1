# ============================================================
# GROUND BRANCH PLAYER MONITOR
# Private player history + Discord notifications
# ============================================================

$LogDirectory = "C:\groundbranchserver\GroundBranch\Saved\Logs"
$MaxPlayers = 12
$GameName = "GROUND BRANCH"
$DiscordScript = Join-Path $PSScriptRoot "SendDiscord.ps1"
$HistoryLog = Join-Path $PSScriptRoot "GroundBranchPlayerHistory.log"
$PollSeconds = 2

$Players = @{}
$PendingLogins = @{}
$CurrentLog = ""
$LastPosition = 0

Write-Host "============================================"
Write-Host "GROUND BRANCH PLAYER MONITOR"
Write-Host "============================================"
Write-Host "Monitoring: $LogDirectory"
Write-Host "Maximum players: $MaxPlayers"
Write-Host "Private history: $HistoryLog"
Write-Host ""

function Write-PlayerHistory {
    param([string]$Event, [string]$PlayerName, [string]$SteamID)
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -LiteralPath $HistoryLog -Value "$Timestamp | $Event | Player: $PlayerName | SteamID: $SteamID" -Encoding UTF8
}

function Send-PlayerUpdate {
    param([string]$Title, [string]$Message, [string]$Color)
    if (Test-Path $DiscordScript) {
        try {
            & $DiscordScript -Title $Title -Message $Message -Color $Color
            if ($LASTEXITCODE -ne 0) {
                Write-Host "Discord notification helper returned a failure code."
            }
        }
        catch {
            Write-Host "Discord notification failed: $_"
        }
    }
    else {
        Write-Host "Discord helper not found: $DiscordScript"
    }
}

function Show-PlayerCount {
    param([string]$Event, [string]$PlayerName)
    $Count = $Players.Count
    Write-Host "Players Online: $Count/$MaxPlayers"
    $Message = "Game: $GameName`nPlayer: $PlayerName`nPlayers Online: $Count/$MaxPlayers"
    if ($Event -eq "PLAYER CONNECTED") {
        Send-PlayerUpdate -Title "PLAYER CONNECTED" -Message $Message -Color "green"
    }
    elseif ($Event -eq "PLAYER DISCONNECTED") {
        Send-PlayerUpdate -Title "PLAYER DISCONNECTED" -Message $Message -Color "yellow"
    }
}

function Get-LatestLog {
    Get-ChildItem -Path $LogDirectory -Filter "GroundBranch*.log" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

Write-Host "Loading existing log position..."
$Log = Get-LatestLog
if ($Log) {
    $CurrentLog = $Log.FullName
    $LastPosition = $Log.Length
    Write-Host "Current log: $CurrentLog"
}
else {
    Write-Host "Waiting for Ground Branch log..."
}
Write-Host "Monitor active."
Write-Host ""

while ($true) {
    $Log = Get-LatestLog
    if (-not $Log) {
        Start-Sleep -Seconds $PollSeconds
        continue
    }

    if ($Log.FullName -ne $CurrentLog) {
        $CurrentLog = $Log.FullName
        $LastPosition = 0
        Write-Host ""
        Write-Host "NEW LOG DETECTED: $CurrentLog"
    }

    try {
        $Stream = [System.IO.File]::Open(
            $CurrentLog,
            [System.IO.FileMode]::Open,
            [System.IO.FileAccess]::Read,
            [System.IO.FileShare]::ReadWrite
        )

        if ($Stream.Length -lt $LastPosition) {
            $LastPosition = 0
        }

        $Stream.Seek($LastPosition, [System.IO.SeekOrigin]::Begin) | Out-Null
        $Reader = New-Object System.IO.StreamReader($Stream)
        $NewText = $Reader.ReadToEnd()
        $LastPosition = $Stream.Position
        $Reader.Close()
        $Stream.Close()

        if ($NewText) {
            foreach ($Line in ($NewText -split "`r?`n")) {

                # Actual Ground Branch login format:
                # Login request: ?Name=CINDER_BLOCK userId: Steam:UNKNOWN [0x1100001357B947D] platform: Steam
                # Convert the hexadecimal SteamID to decimal for disconnect matching.
                if ($Line -match 'Login request:.*?\?Name=([^?\s]+).*?\[0x([0-9A-Fa-f]+)\]') {
                    $Name = $Matches[1].Trim()
                    $HexSteamID = $Matches[2]
                    try {
                        $SteamID = ([Convert]::ToUInt64($HexSteamID, 16)).ToString()
                        $PendingLogins[$Name] = $SteamID
                        Write-Host "LOGIN REQUEST: $Name (SteamID: $SteamID)"
                    }
                    catch {
                        Write-Host "Could not convert SteamID for $Name`: $HexSteamID"
                    }
                }
                # Keep compatibility with the older log format.
                elseif ($Line -match 'Login attempt by admin (.+?) with UniqueID (\d+)') {
                    $Name = $Matches[1].Trim()
                    $SteamID = $Matches[2]
                    $PendingLogins[$Name] = $SteamID
                    Write-Host "LOGIN ATTEMPT: $Name (SteamID: $SteamID)"
                }
                # Successful join.
                elseif ($Line -match 'Join succeeded:\s*(.+?)\s*$') {
                    $Name = $Matches[1].Trim()
                    $SteamID = "UNKNOWN"
                    if ($PendingLogins.ContainsKey($Name)) {
                        $SteamID = $PendingLogins[$Name]
                        $PendingLogins.Remove($Name)
                    }

                    if ($SteamID -ne "UNKNOWN") {
                        $PlayerKey = "STEAM:$SteamID"
                    }
                    else {
                        $PlayerKey = "NAME:$Name"
                    }

                    # Prevent duplicate counts if a repeated join line appears.
                    $AlreadyTracked = $false
                    foreach ($ExistingPlayer in $Players.Values) {
                        if ($ExistingPlayer.Name -eq $Name) {
                            $AlreadyTracked = $true
                            break
                        }
                    }

                    if (-not $AlreadyTracked) {
                        $Players[$PlayerKey] = [PSCustomObject]@{
                            Name = $Name
                            SteamID = $SteamID
                        }
                        Write-Host "PLAYER CONNECTED: $Name (SteamID: $SteamID)"
                        Write-PlayerHistory -Event "PLAYER CONNECTED" -PlayerName $Name -SteamID $SteamID
                        Show-PlayerCount -Event "PLAYER CONNECTED" -PlayerName $Name
                    }
                }
                # Disconnect RemoteAddr contains decimal SteamID:port.
                elseif ($Line -match 'UChannel::CleanUp: ChIndex == 0.*?RemoteAddr:\s*(\d+):\d+') {
                    $SteamID = $Matches[1]
                    $PlayerKey = "STEAM:$SteamID"
                    if ($Players.ContainsKey($PlayerKey)) {
                        $Name = $Players[$PlayerKey].Name
                        $Players.Remove($PlayerKey)
                        Write-Host "PLAYER DISCONNECTED: $Name (SteamID: $SteamID)"
                        Write-PlayerHistory -Event "PLAYER DISCONNECTED" -PlayerName $Name -SteamID $SteamID
                        Show-PlayerCount -Event "PLAYER DISCONNECTED" -PlayerName $Name
                    }
                    else {
                        Write-Host "DISCONNECT SEEN: SteamID $SteamID was not in the active player list."
                    }
                }
            }
        }
    }
    catch {
        Write-Host "Log read error: $($_.Exception.Message)"
    }

    Start-Sleep -Seconds $PollSeconds
}
