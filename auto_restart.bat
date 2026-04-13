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
) else (
    echo [INFO] 偵測到有玩家在線，準備廣播倒數訊息。

    :: ===== 廣播倒數通知 =====
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] The server will restart in 10 minutes, please save your progress!"
    timeout /t 300 >nul
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] The server will restart in 5 minutes, please save your progress!"
    timeout /t 240 >nul
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] The server will restart in 60 seconds!"
    timeout /t 30 >nul
    %RCON_PATH% -H %RCON_IP% -P %RCON_PORT% -p %RCON_PW% "say [Server Announcement] Restarting soon, 30 seconds remaining, please reconnect later!"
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

:: ===== 等待伺服器關閉 =====
echo [INFO] 等待伺服器完全關閉...
timeout /t 10 >nul

:: ===== 啟動伺服器 =====
echo [INFO] 正在重新啟動伺服器...
cd /d "%SERVER_PATH%"
start "" "%START_SCRIPT%"

:: ===== 等待伺服器啟動完成，再移除旗標 =====
set ATTEMPT=0
:WAIT_LOOP
set /a ATTEMPT+=1
echo [INFO] 嘗試檢查伺服器是否啟動中（第 !ATTEMPT! 次）...

powershell -Command ^
    "$found = Get-CimInstance Win32_Process -Filter \"Name = 'java.exe'\" | Where-Object { $_.CommandLine -like '*server.jar*' }; if ($found) { exit 0 } else { exit 1 }"

if %errorlevel%==0 (
    echo [INFO] 偵測到伺服器已啟動 ✅
    del /f /q "%SERVER_PATH%\watchdog_pause.txt"
    echo [%date% %time%] Restart成功：伺服器已重新啟動 ✅ >> "%LOG_PATH%"
    goto DONE
)

if !ATTEMPT! GEQ %MAX_ATTEMPTS% (
    echo [ERROR] 嘗試 %MAX_ATTEMPTS% 次後仍無法確認伺服器啟動 ❌
    echo [ERROR] 自動移除暫停旗標，並記錄錯誤！
    del /f /q "%SERVER_PATH%\watchdog_pause.txt"
    echo [%date% %time%] Restart失敗：伺服器啟動逾時 >> "%LOG_PATH%"
    goto DONE
)

timeout /t %RETRY_DELAY% >nul
goto WAIT_LOOP

:DONE
endlocal
exit