@echo off
setlocal EnableExtensions

TITLE GROUND BRANCH SERVER WATCHDOG
COLOR 0A

:: ==================================================
:: GROUND BRANCH SERVER WATCHDOG
:: Created for Blackheart_Six
:: Based on the working Arma Reforger watchdog structure.
:: ==================================================

:: CONFIGURATION

set "SERVER_DIR=C:\groundbranchserver"
set "SERVER_BIN=%SERVER_DIR%\GroundBranch\Binaries\Win64"
set "STEAMCMD_DIR=C:\SteamCMD"
set "SERVER_EXE=GroundBranchServer-Win64-Shipping.exe"
set "STEAM_APP_ID=476400"
set "SERVER_TITLE=GROUND BRANCH SERVER"
set "LOGFILE=%~dp0GroundBranchWatchdog.log"
set "MONITOR=%~dp0GroundBranchPlayerMonitor.ps1"
set "DISCORD=%~dp0SendDiscord.ps1"

:: NOTIFICATION STATE

set "SERVER_ONLINE_NOTIFIED=0"
set "UPDATE_ALERT_SENT=0"

:: ==================================================
:: WATCHDOG INITIALIZATION
:: ==================================================

cls
echo ==================================================
echo          GROUND BRANCH SERVER WATCHDOG
echo ==================================================
echo.
echo Initializing watchdog...
echo.

call :LOG Watchdog initialized.

call :NOTIFY "WATCHDOG STARTED" "Ground Branch watchdog is now monitoring the server." green

:: START PLAYER MONITOR

if not exist "%MONITOR%" goto MONITOR_MISSING

start "GB PLAYER MONITOR" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%MONITOR%"
goto CHECKSERVER

:MONITOR_MISSING
echo WARNING: Ground Branch player monitor not found.
call :LOG Ground Branch player monitor script missing.

:: ==================================================
:: SERVER MONITOR
:: Preserve the original working window-title detection.
:: ==================================================

:CHECKSERVER

tasklist /v /fi "windowtitle eq %SERVER_TITLE%" 2>nul | find /i "%SERVER_TITLE%" >nul

if not errorlevel 1 goto SERVERRUNNING

goto SERVERSTOPPED


:: ==================================================
:: SERVER RUNNING
:: ==================================================

:SERVERRUNNING

if "%SERVER_ONLINE_NOTIFIED%"=="1" goto SERVERWAIT

set "SERVER_ONLINE_NOTIFIED=1"

cls
echo ==================================================
echo          GROUND BRANCH SERVER WATCHDOG
echo ==================================================
echo.
echo SERVER STATUS: ONLINE
echo.
echo Server detected successfully.
echo.

call :LOG Ground Branch server is online.

call :NOTIFY "SERVER ONLINE" "Ground Branch server process is running." green


:SERVERWAIT

for /L %%s in (30,-1,1) do (
    cls
    echo ==================================================
    echo          GROUND BRANCH SERVER WATCHDOG
    echo ==================================================
    echo.
    echo SERVER STATUS: ONLINE
    echo.
    echo Next server check in %%s seconds...
    timeout /t 1 /nobreak >nul
)

goto CHECKSERVER


:: ==================================================
:: SERVER STOPPED
:: ==================================================

:SERVERSTOPPED

cls
echo ==================================================
echo          GROUND BRANCH SERVER WATCHDOG
echo ==================================================
echo.
echo SERVER STATUS: OFFLINE
echo.
echo Server process not detected.
echo Preparing update and restart...
echo.

if "%SERVER_ONLINE_NOTIFIED%"=="1" goto SERVERWENTOFFLINE

goto UPDATESERVER


:SERVERWENTOFFLINE

set "SERVER_ONLINE_NOTIFIED=0"

call :LOG Ground Branch server process stopped.

call :NOTIFY "SERVER OFFLINE" "Ground Branch server process has stopped. Beginning recovery and update cycle." yellow

goto UPDATESERVER


:: ==================================================
:: STEAMCMD UPDATE
:: Preserve the existing Ground Branch update command.
:: ==================================================

:UPDATESERVER

cls
echo ==================================================
echo          GROUND BRANCH SERVER WATCHDOG
echo ==================================================
echo.
echo CHECKING FOR SERVER UPDATES
echo.

call :LOG SteamCMD update started.

cd /d "%STEAMCMD_DIR%"

steamcmd.exe +force_install_dir "%SERVER_DIR%" +login anonymous +app_update %STEAM_APP_ID% +quit >>"%LOGFILE%" 2>&1

if errorlevel 1 goto UPDATEFAILED

call :LOG SteamCMD update completed successfully.

if "%UPDATE_ALERT_SENT%"=="1" goto UPDATERECOVERED

call :NOTIFY "UPDATE COMPLETE" "SteamCMD update completed successfully. Preparing Ground Branch server startup." green

goto STARTSERVER


:: ==================================================
:: UPDATE FAILURE
:: ==================================================

:UPDATEFAILED

cls
echo ==================================================
echo          GROUND BRANCH SERVER WATCHDOG
echo ==================================================
echo.
echo ERROR: STEAMCMD UPDATE FAILED!
echo.
echo Server startup aborted.
echo Retrying in 60 seconds...
echo.

call :LOG SteamCMD update failed.

if "%UPDATE_ALERT_SENT%"=="1" goto UPDATERETRY

set "UPDATE_ALERT_SENT=1"

call :NOTIFY "UPDATE FAILED" "SteamCMD update failed. Ground Branch server startup aborted. Retrying in 60 seconds." red


:UPDATERETRY

timeout /t 60 /nobreak >nul

goto UPDATESERVER


:: ==================================================
:: UPDATE RECOVERED
:: ==================================================

:UPDATERECOVERED

set "UPDATE_ALERT_SENT=0"

call :LOG SteamCMD update recovered successfully.

call :NOTIFY "UPDATE RECOVERED" "SteamCMD update succeeded after a previous failure. Ground Branch server startup proceeding." green

goto STARTSERVER


:: ==================================================
:: START SERVER
:: Preserve the original executable and launch arguments.
:: ==================================================

:STARTSERVER

cls
echo ==================================================
echo          GROUND BRANCH SERVER WATCHDOG
echo ==================================================
echo.
echo STARTING GROUND BRANCH SERVER
echo.

:: Final duplicate check using the original working method.

tasklist /v /fi "windowtitle eq %SERVER_TITLE%" 2>nul | find /i "%SERVER_TITLE%" >nul

if not errorlevel 1 goto CHECKSERVER

call :LOG Launching Ground Branch server.

cd /d "%SERVER_BIN%"

start "%SERVER_TITLE%" "%SERVER_BIN%\%SERVER_EXE%" MultiHome=0.0.0.0 Port=9003 QueryPort=27015 -LOCALLOGTIMES -log -ReadyCountdownTime=45

echo.
echo Server launch command issued.
echo Waiting for initialization...

call :LOG Ground Branch server launch command issued.

timeout /t 15 /nobreak >nul

tasklist /v /fi "windowtitle eq %SERVER_TITLE%" 2>nul | find /i "%SERVER_TITLE%" >nul

if errorlevel 1 goto STARTFAILED

call :LOG Ground Branch server detected after launch.

goto CHECKSERVER


:: ==================================================
:: SERVER START FAILURE
:: ==================================================

:STARTFAILED

call :LOG Ground Branch server failed to appear after launch.

call :NOTIFY "STARTUP FAILED" "Ground Branch server failed to appear after launch. Retrying in 60 seconds." red

echo.
echo Server failed to start.
echo Retrying in 60 seconds...

timeout /t 60 /nobreak >nul

goto STARTSERVER


:: ==================================================
:: DISCORD NOTIFICATION FUNCTION
:: ==================================================

:NOTIFY

if not exist "%DISCORD%" goto DISCORDMISSING

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%DISCORD%" -Title "%~1" -Message "%~2" -Color "%~3"

if errorlevel 1 call :LOG Discord notification failed.

exit /b


:DISCORDMISSING

echo WARNING: SendDiscord.ps1 not found.
call :LOG Discord helper script missing.

exit /b


:: ==================================================
:: LOGGING FUNCTION
:: ==================================================

:LOG

echo [%date% %time%] %*>>"%LOGFILE%"

exit /b
