@echo off
chcp 65001 > nul
set FAILED=0

echo --- 開始打包 Web App ---
call flutter build web --release --no-tree-shake-icons --base-href "/bee2gether/"
if errorlevel 1 (
    echo [失敗] Web 打包失敗
    set FAILED=1
)

echo --- 開始打包 Android APK ---
call flutter build apk --release --no-tree-shake-icons
if errorlevel 1 (
    echo [失敗] Android APK 打包失敗
    set FAILED=1
)

echo 當前系統不支援打包ios

if %FAILED%==1 exit /b 1
exit /b 0