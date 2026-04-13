@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: ===== 路徑設定 =====
set SERVER_PATH=D:\FoxMC\server
set START_SCRIPT=%SERVER_PATH%\Start.bat
set WATCHDOG_SCRIPT=D:\FoxMC\scripts\watchdog.bat
set DELAY_SECONDS=30

echo [INFO] 開始啟動伺服器...

:: ===== 啟動伺服器 =====
start "" "%START_SCRIPT%"
echo [INFO] 已呼叫 Start.bat 啟動伺服器。

:: ===== 等待伺服器啟動完成 =====
echo [INFO] 等待 %DELAY_SECONDS% 秒以確保伺服器初始化完成...
timeout /t %DELAY_SECONDS% /nobreak >nul
call D:\FoxMC\scripts\send_to_discord.bat "✅ FoxMC 伺服器 已重啟完畢，歡迎重新加入！！"

:: ===== 移除暫停旗標 =====
if exist "%SERVER_PATH%\watchdog_pause.txt" (
    del "%SERVER_PATH%\watchdog_pause.txt"
    echo [INFO] 已移除 watchdog 暫停旗標。
) else (
    echo [INFO] 未偵測到暫停旗標，無需移除。
)

:: ===== 啟動 watchdog.bat =====
echo [INFO] 啟動 watchdog.bat...
start "" "%WATCHDOG_SCRIPT%"

echo [INFO] 啟動流程完成。
exit