@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: ===== 設定路徑與參數 =====
set SERVER_DIR=D:\FoxMC\server
set WORLD_NAME=world
set BACKUP_DIR=D:\FoxMC\backups
set DAILY_DIR=%BACKUP_DIR%\daily
set WEEKLY_DIR=%BACKUP_DIR%\weekly
set MCRCON_PATH=D:\FoxMC\mcrcon\mcrcon.exe
set RCON_IP=192.168.68.106
set RCON_PORT=25575
set RCON_PASSWORD=FoxMC_rcon1020

:: ===== 日期與星期取得 =====
for /f %%a in ('wmic os get localdatetime ^| find "."') do set datetime=%%a
set YYYY=!datetime:~0,4!
set MM=!datetime:~4,2!
set DD=!datetime:~6,2!
set DATE_STR=!YYYY!-!MM!-!DD!

:: 使用 PowerShell 取得英文星期幾（避免中文系統判斷錯誤）
for /f %%a in ('powershell -command "(Get-Date).DayOfWeek"') do set DAYOFWEEK=%%a

:: ===== 建立備份資料夾（如果不存在） =====
if not exist "%DAILY_DIR%" mkdir "%DAILY_DIR%"
if not exist "%WEEKLY_DIR%" mkdir "%WEEKLY_DIR%"

:: ===== RCON 儲存並暫停自動儲存 =====
echo [INFO] 通知伺服器儲存世界...
"%MCRCON_PATH%" -H %RCON_IP% -P %RCON_PORT% -p %RCON_PASSWORD% save-all
"%MCRCON_PATH%" -H %RCON_IP% -P %RCON_PORT% -p %RCON_PASSWORD% save-off
timeout /t 3 >nul

:: ===== 備份世界資料 =====
echo [INFO] 備份世界資料夾...
robocopy "%SERVER_DIR%\%WORLD_NAME%" "%DAILY_DIR%\%DATE_STR%" /MIR /Z /R:1 /W:1 /NFL /NDL >nul
echo [INFO] 世界備份完成：%DATE_STR%

:: ===== 恢復自動儲存 =====
"%MCRCON_PATH%" -H %RCON_IP% -P %RCON_PORT% -p %RCON_PASSWORD% save-on

:: ===== 每週六壓縮週備份 =====
if /I "%DAYOFWEEK%"=="Saturday" (
    echo [INFO] 今天是星期六，開始壓縮週備份...
    powershell Compress-Archive -Path "%DAILY_DIR%\%DATE_STR%" -DestinationPath "%WEEKLY_DIR%\%DATE_STR%.zip"
    echo [INFO] 壓縮完成：%WEEKLY_DIR%\%DATE_STR%.zip
)

:: ===== 清除 28 天前的壓縮備份 =====
echo [INFO] 清除 28 天前的舊備份...
forfiles /p "%WEEKLY_DIR%" /s /m *.zip /d -28 /c "cmd /c del @path"

echo [INFO] 備份作業完成！
endlocal
exit