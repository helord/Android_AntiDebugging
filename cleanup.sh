#!/bin/bash

echo "Cleaning up unnecessary files..."

# Frida 관련 파일 제거
if [ -f "frida_bypass.js" ]; then
    rm frida_bypass.js
    echo "Removed frida_bypass.js"
fi

echo "Cleanup completed!"
echo ""
echo "Project is now ready for testing!"
echo ""
echo "Next steps:"
echo "1. Edit MainActivity.java to uncomment desired anti-debug technique"
echo "2. Build: ./gradlew assembleDebug"
echo "3. Install: adb install -r app/build/outputs/apk/debug/app-debug.apk"
echo "4. Test: adb shell am start -n com.example.antidebug/.MainActivity"