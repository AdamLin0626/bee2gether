#!/bin/bash

if [[ "$OSTYPE" == "darwin"* ]]; then
  echo "mac全部打包"
  
  echo "--- 開始打包 Web App ---"
  flutter build web --release --base-href "/bee2gether/"

  echo "--- 開始打包 Android APK ---"
  flutter build apk --release

  echo "--- 開始打包 iOS ---"
  flutter build ios --release --no-codesign
else
  echo "當前系統不支援打包ios"
fi
