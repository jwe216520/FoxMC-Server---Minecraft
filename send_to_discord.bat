@echo off
setlocal enabledelayedexpansion

:: 儲存傳入的訊息
set "MSG=%~1"

:: Discord Webhook URL
set "WEBHOOK=https://discord.com/api/webhooks/1383736213978091570/zIp3YVd3sp7A86jIxT70KZ17mWX5onW7-j57aRzboJnjn7nKgGFldEXBhsfg1KP0XORR"

:: 建立 JSON payload，正確使用延遲展開
(
    echo { "content": "!MSG!" }
) > "%TEMP%\discord_payload.json"

:: 傳送訊息
curl -H "Content-Type: application/json" ^
     -X POST ^
     -d "@%TEMP%\discord_payload.json" ^
     %WEBHOOK%

:: 清除暫存
del "%TEMP%\discord_payload.json"

endlocal