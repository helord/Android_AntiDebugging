#!/bin/bash

chmod +x /Users/helord/Downloads/AntiDebug/test_guide.sh
chmod +x /Users/helord/Downloads/AntiDebug/cleanup.sh
rm -f /Users/helord/Downloads/AntiDebug/frida_bypass.js

echo "✅ Setup completed!"
echo ""
echo "Available scripts:"
echo "  ./test_guide.sh    - Interactive testing guide"
echo "  ./cleanup.sh       - Clean up project"
echo ""
echo "Project structure:"
echo "  MainActivity.java  - Edit this file to enable/disable anti-debug techniques"
echo "  native-antidebug.cpp - Native implementation"
echo "  README.md          - Usage instructions"
echo ""
echo "Ready for testing! 🚀"