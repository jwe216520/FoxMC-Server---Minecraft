@echo off
chcp 65001 >nul
setlocal

:: === 設定資料夾路徑與天數 ===
set LOG_DIR=D:\FoxMC\server\logs
set DAYS=30

echo [INFO] 開始清理 %DAYS% 天前的 .log 和 .gz 檔案...
forfiles /p "%LOG_DIR%" /s /m *.log /d -%DAYS% /c "cmd /c echo 刪除：@path & del /f /q @path"
forfiles /p "%LOG_DIR%" /s /m *.gz  /d -%DAYS% /c "cmd /c echo 刪除：@path & del /f /q @path"

echo [INFO] 清理完成 ✅
endlocal
exit