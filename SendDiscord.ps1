param(
    [Parameter(Mandatory=$true)]
    [string]$Message,

    [string]$Title = "Blackheart_Six Watchdog",

    [ValidateSet("green","yellow","red","blue")]
    [string]$Color = "blue"
)

# ==========================================
# BLACKHEART_SIX WATCHDOG - DISCORD SETTINGS
# ==========================================

# The webhook is stored locally as a Windows User environment variable.
# Do not place the webhook URL directly in this script.
$WebhookUrl = [Environment]::GetEnvironmentVariable("DISCORD_WEBHOOK_URL", "User")

if ([string]::IsNullOrWhiteSpace($WebhookUrl)) {
    Write-Host "Discord notification failed: DISCORD_WEBHOOK_URL is not set for this Windows user." -ForegroundColor Red
    exit 1
}

$Colors = @{
    green  = 5763719
    yellow = 16776960
    red    = 15548997
    blue   = 3447003
}

# ==========================================
# BUILD DISCORD MESSAGE
# ==========================================

$Payload = @{
    username = "Blackheart_Six Watchdog"

    embeds = @(
        @{
            title = $Title
            description = $Message
            color = $Colors[$Color]
            timestamp = (Get-Date).ToUniversalTime().ToString("o")
            footer = @{
                text = $env:COMPUTERNAME
            }
        }
    )
}

$Json = $Payload | ConvertTo-Json -Depth 5 -Compress

# ==========================================
# SEND NOTIFICATION
# ==========================================

try {
    Invoke-RestMethod `
        -Uri $WebhookUrl `
        -Method Post `
        -ContentType "application/json" `
        -Body ([System.Text.Encoding]::UTF8.GetBytes($Json)) `
        -ErrorAction Stop | Out-Null

    exit 0
}
catch {
    Write-Host "Discord notification failed: $_" -ForegroundColor Red
    exit 1
}
