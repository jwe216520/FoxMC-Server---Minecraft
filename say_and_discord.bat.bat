@echo off
setlocal enabledelayedexpansion

:: 儲存傳入的訊息
set "MSG=%~1"

:: 廣播到 Minecraft（請根據你的路徑調整）
set RCON_PATH=D:\FoxMC\mcrcon\mcrcon.exe
set RCON_IP=192.168.68.106
set RCON_PORT=25575
set RCON_PW=FoxMC_rcon1020

%RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say !MSG!"

:: 同步到 Discord
call D:\FoxMC\scripts\send_to_discord.bat "!MSG!"

endlocal