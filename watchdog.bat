@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: ===== 設定路徑與參數 =====
set SERVER_PATH=D:\FoxMC\server
set START_SCRIPT=%SERVER_PATH%\start.bat
set LOG_PATH=%SERVER_PATH%\logs\restart_watchdog.log
set DISCORD_NOTIFY=D:\FoxMC\scripts\send_to_discord.bat
set MC_PORT=25565

:: 確保 logs 資料夾存在
if not exist "%SERVER_PATH%\logs" (
    mkdir "%SERVER_PATH%\logs"
)

:LOOP
echo [INFO] 開始檢查伺服器狀態...

:: ===== 判斷是否存在暫停旗標 =====
if exist "%SERVER_PATH%\watchdog_pause.txt" (
    echo [INFO] 偵測到暫停旗標，略過此次檢查...
    echo [%date% %time%] 暫停旗標存在，略過檢查。 >> "%LOG_PATH%"
    timeout /t 30 >nul
    goto LOOP
)

:: ===== 判斷伺服器埠號是否正在監聽 =====
powershell -Command ^
  "$tcp = Get-NetTCPConnection -LocalPort %MC_PORT% -State Listen -ErrorAction SilentlyContinue; if ($tcp) { exit 0 } else { exit 1 }"

if %errorlevel%==0 (
    echo [INFO] 伺服器正在運行中。
) else (
    echo [WARNING] 未偵測到伺服器埠號 %MC_PORT%，準備重新啟動伺服器...
    echo [%date% %time%] 未偵測到埠號 %MC_PORT%，準備重新啟動伺服器... >> "%LOG_PATH%"

    :: ===== Discord 通知崩潰 =====
    call "%DISCORD_NOTIFY%" "⚠ FoxMC 伺服器已崩潰，正在嘗試自動重啟中..."

    :: ===== 強制關閉所有 java.exe（保險措施） =====
    tasklist /fi "imagename eq java.exe" | find /i "java.exe" >nul
    if %errorlevel%==0 (
        echo [WARNING] 偵測到殘留 java.exe，準備強制關閉...
        echo [%date% %time%] 發現殘留 java.exe，已執行強制關閉。 >> "%LOG_PATH%"
        taskkill /f /im java.exe >nul
        timeout /t 3 >nul
    )

    :: ===== 啟動伺服器 =====
    echo [INFO] 啟動伺服器中...
    echo [%date% %time%] 啟動伺服器... >> "%LOG_PATH%"
    cd /d "%SERVER_PATH%"
    start "" "%START_SCRIPT%"
    timeout /t 5 >nul

    :: ===== 重試檢查伺服器是否成功監聽埠號 =====
    set /a RETRY_COUNT=0
    :RETRY_CHECK
    powershell -Command ^
      "$tcp = Get-NetTCPConnection -LocalPort %MC_PORT% -State Listen -ErrorAction SilentlyContinue; if ($tcp) { exit 0 } else { exit 1 }"

    if %errorlevel%==0 (
        echo [INFO] 伺服器成功啟動！
        echo [%date% %time%] ✅ 伺服器啟動成功！ >> "%LOG_PATH%"
        call "%DISCORD_NOTIFY%" "✅ FoxMC 伺服器已成功自動重啟，歡迎重新加入！"
    ) else (
        set /a RETRY_COUNT+=1
        if !RETRY_COUNT! LSS 6 (
            echo [INFO] 第 !RETRY_COUNT! 次檢查未成功，等待 5 秒後重試...
            timeout /t 5 >nul
            goto RETRY_CHECK
        ) else (
            echo [ERROR] 伺服器重啟失敗！
            echo [%date% %time%] ❌ 重啟失敗，請手動檢查。 >> "%LOG_PATH%"
            call "%DISCORD_NOTIFY%" "❌ FoxMC 嘗試自動重啟失敗，請立即登入主機查看狀況！"
        )
    )
)

echo [INFO] 等待 30 秒後再次檢查...
timeout /t 30 >nul
goto LOOP