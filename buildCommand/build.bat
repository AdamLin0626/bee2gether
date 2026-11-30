@echo off
chcp 65001 > nul

echo --- 開始打包 Web App ---
call flutter build web --release --base-href "/bee2gether/"

echo --- 開始打包 Android APK ---
call flutter build apk --release

echo 當前系統不支援打包ios
pause
