@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

:: ===== 基本設定 =====
set RCON_PATH=D:\FoxMC\mcrcon\mcrcon.exe
set RCON_IP=192.168.68.106
set RCON_PORT=25575
set RCON_PW=FoxMC_rcon1020
set SERVER_PATH=D:\FoxMC\server
set START_SCRIPT=Start.bat
set LOG_PATH=%SERVER_PATH%\logs\restart_error.log
set MAX_ATTEMPTS=10
set RETRY_DELAY=5

:: ===== 建立暫停旗標，暫停 watchdog 運作 =====
echo pause > "%SERVER_PATH%\watchdog_pause.txt"
echo [INFO] 已建立暫停旗標，watchdog 暫停監控。
call D:\FoxMC\scripts\send_to_discord.bat "📢 FoxMC 伺服器準備重啟，請於關服後2~5分鐘重新連線！"

:: ===== 判斷是否有玩家在線 =====
set "PLAYERS="
for /f "usebackq delims=" %%i in (`%RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "list"`) do (
    set "PLAYERS=%%i"
)

echo [INFO] 玩家列表回傳：!PLAYERS!

:: === 額外格式檢查（防止異常回傳） ===
echo !PLAYERS! | findstr /i "players online" >nul
if !errorlevel! neq 0 (
    echo [WARNING] 無法解析玩家列表格式，RCON 可能異常或語言設定不同！
    echo [%date% %time%] ⚠ 玩家列表格式異常：!PLAYERS! >> "%LOG_PATH%"
)

:: === 判斷是否有玩家 ===
echo !PLAYERS! | findstr /c:"There are 0" >nul
if !errorlevel! equ 0 (
    echo [INFO] 偵測到沒有玩家在線，跳過廣播訊息。
    timeout /t 5 >nul
    call D:\FoxMC\scripts\send_to_discord.bat "⚠ FoxMC 伺服器 將於 10 分鐘後重啟，請各位玩家注意！"
    timeout /t 595 >nul
) else (
    echo [INFO] 偵測到有玩家在線，準備廣播倒數訊息。

    :: ===== 廣播倒數通知 =====
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] Restart in 10 minutes. Save your progress!"
    call D:\FoxMC\scripts\send_to_discord.bat "⚠ FoxMC 伺服器 將於 10 分鐘後重啟，請儲存進度！"
    timeout /t 300 >nul
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] Restart in 5 minutes!"
    call D:\FoxMC\scripts\send_to_discord.bat "⚠ FoxMC 伺服器 將於 5 分鐘後重啟，請儲存進度！"
    timeout /t 240 >nul
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] Restart in 60 seconds!"
    call D:\FoxMC\scripts\send_to_discord.bat "⚠ FoxMC 伺服器 將於 60 秒後重啟，請儲存進度！伺服器關閉後，請於2~5分鐘後重新連線！"
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] Please reconnect 2 to 5 minutes after the server shuts down."
    timeout /t 30 >nul
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] Restarting in 30 seconds. Please log out safely."
    call D:\FoxMC\scripts\send_to_discord.bat "⚠ FoxMC 伺服器 將於 30 秒後重啟，請儲存進度！伺服器關閉後，請於2~5分鐘後重新連線！"
    timeout /t 20 >nul

    for /l %%i in (10,-1,1) do (
        %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say %%i"
        timeout /t 1 >nul
    )
)

:: ===== 儲存地圖並關閉伺服器 =====
echo [INFO] 儲存地圖中...
%RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "save-all"
timeout /t 1 >nul
echo [INFO] 關閉伺服器中...
%RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "stop"
call D:\FoxMC\scripts\send_to_discord.bat "📢 FoxMC 伺服器已關閉，請於2~5分鐘後重新連線！"
timeout /t 10 >nul

:: ===== 重啟電腦 =====
echo [INFO] 已關閉伺服器，準備重新啟動電腦...
shutdown /r /t 10 /c "伺服器維護完成，重新啟動中..." || (
    echo [ERROR] shutdown 指令執行失敗！ >> "%LOG_PATH%"
    echo [%date% %time%] ⚠ 無法執行 shutdown，請手動檢查系統權限 >> "%LOG_PATH%"
)

endlocal
exit