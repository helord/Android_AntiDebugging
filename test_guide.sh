#!/bin/bash

# Android Anti-Debug Testing Guide Script (5 Techniques)
# 각 안티디버깅 기법을 단계별로 테스트할 수 있는 가이드

echo "========================================"
echo "  Android Anti-Debug Testing Guide"
echo "  5 Core Anti-Debug Techniques"
echo "========================================"

APP_PACKAGE="com.example.antidebug"
ACTIVITY="$APP_PACKAGE/.MainActivity"

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

function print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

function print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

function print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

function print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

function print_info() {
    echo -e "${PURPLE}[INFO]${NC} $1"
}

function show_main_menu() {
    echo ""
    echo "========================================"
    echo "  Select Test Option:"
    echo "========================================"
    echo "1. Setup (Check device & install app)"
    echo "2. Individual Technique Testing Guide"
    echo "3. Normal Test (No debugger)"
    echo "4. GDB Test (Native debugging)"
    echo "5. Frida Test (With bypass script)"
    echo "6. Monitor Logs"
    echo "7. Code Modification Guide"
    echo "8. Exit"
    echo ""
}

function check_device() {
    print_step "Checking connected Android device..."
    if ! adb devices | grep -q "device$"; then
        print_error "No Android device connected!"
        echo "Please connect your Android device and enable USB debugging."
        return 1
    fi
    print_success "Device connected"
    return 0
}

function install_app() {
    print_step "Installing Anti-Debug Test App..."
    if [ ! -f "app/build/outputs/apk/debug/app-debug.apk" ]; then
        print_warning "APK not found. Building project..."
        ./gradlew assembleDebug
        if [ $? -ne 0 ]; then
            print_error "Build failed!"
            return 1
        fi
    fi
    
    adb install -r app/build/outputs/apk/debug/app-debug.apk
    if [ $? -eq 0 ]; then
        print_success "App installed successfully"
        return 0
    else
        print_error "Failed to install app"
        return 1
    fi
}

function show_individual_guide() {
    echo ""
    echo "========================================"
    echo "  Individual Technique Testing Guide"
    echo "========================================"
    echo ""
    echo "각 안티디버깅 기법을 개별적으로 테스트하는 방법:"
    echo ""
    echo "1. MainActivity.java 파일을 열어주세요"
    echo "2. executeAntiDebugChecks() 메소드로 이동"
    echo "3. 테스트하고 싶은 기법의 주석을 해제하세요"
    echo ""
    echo "=== 예시: File-based Detection만 테스트 ==="
    echo ""
    echo 'private void executeAntiDebugChecks() {'
    echo '    // 1. File-based Detection 테스트 - 주석 해제'
    echo '    /*'
    echo '    Log.d(TAG, "Checking File-based Detection...");'
    echo '    checkFileBasedDetection();'
    echo '    */'
    echo '    '
    echo '    // 다른 기법들은 주석 처리된 상태로 유지'
    echo '    // /*'
    echo '    // Log.d(TAG, "Checking Ptrace-based Detection...");'
    echo '    // checkPtraceBasedDetection();'
    echo '    // */'
    echo '}'
    echo ""
    echo "4. 빌드 및 설치:"
    echo "   ./gradlew assembleDebug"
    echo "   adb install -r app/build/outputs/apk/debug/app-debug.apk"
    echo ""
    echo "5. 테스트 실행:"
    echo "   adb shell am start -n $ACTIVITY"
    echo ""
    echo "=== 5가지 안티디버깅 기법 ==="
    echo "1. File-based Detection (TracerPid 확인)"
    echo "2. Ptrace-based Detection (ptrace 호출)"
    echo "3. Breakpoint Detection (ELF 스캔)"
    echo "4. Signal-based Detection (SIGTRAP 처리)"
    echo "5. Fork-based Detection (프로세스 모니터링)"
    echo ""
    echo "⚠️  중요: 한 번에 하나의 기법만 활성화하세요!"
    echo "    여러 기법을 동시에 활성화하면 첫 번째 탐지에서 앱이 종료됩니다."
    echo ""
}

function run_normal_test() {
    print_step "Running Normal Test (No Debugger)"
    echo "모든 안티디버깅 기법이 주석 처리된 상태에서는 'All checks passed' 메시지가 표시됩니다."
    echo "안티디버깅 기법을 활성화한 상태에서는 '✅ check passed' 메시지가 표시됩니다."
    echo ""
    adb shell am start -n $ACTIVITY
    echo ""
    echo "앱이 실행되었습니다. 결과를 확인하고 Enter를 누르세요..."
    read
}

function run_gdb_test() {
    print_step "Running GDB Test (Native Debugging)"
    echo "이 테스트는 Ptrace Detection과 File Detection을 확인합니다."
    
    # 앱 시작
    adb shell am start -n $ACTIVITY
    sleep 2
    
    # PID 확인
    PID=$(adb shell pidof $APP_PACKAGE)
    
    if [ -z "$PID" ]; then
        print_error "앱 프로세스를 찾을 수 없습니다."
        echo "앱이 실행 중인지 확인해주세요."
        return 1
    fi
    
    print_success "앱 PID: $PID"
    echo ""
    print_info "GDB 연결 방법:"
    echo "1. 다른 터미널을 열어주세요"
    echo "2. 다음 명령어를 실행하세요:"
    echo ""
    echo "   adb shell"
    echo "   gdbserver :1234 --attach $PID"
    echo ""
    echo "3. GDB 연결 후 앱을 다시 시작하거나 활성화하세요:"
    echo "   adb shell am start -n $ACTIVITY"
    echo ""
    echo "예상 결과:"
    echo "- File Detection 활성화 시: '🚨 ANTI-DEBUG DETECTED 🚨' 후 3초 뒤 종료"
    echo "- Ptrace Detection 활성화 시: '🚨 ANTI-DEBUG DETECTED 🚨' 후 3초 뒤 종료"
    echo ""
    echo "Enter를 눌러 계속하세요..."
    read
}

function run_frida_test() {
    print_step "Running Frida Test"
    echo "Frida로 모든 안티디버깅 기법을 우회하는 테스트입니다."
    
    if ! command -v frida &> /dev/null; then
        print_error "Frida가 설치되지 않았습니다."
        echo "Frida 설치 방법:"
        echo "pip install frida-tools"
        echo ""
        return 1
    fi
    
    if [ ! -f "frida_bypass.js" ]; then
        print_error "frida_bypass.js 파일을 찾을 수 없습니다."
        return 1
    fi
    
    print_info "Frida 우회 스크립트로 앱을 실행합니다..."
    echo ""
    echo "실행 명령어: frida -U -f $APP_PACKAGE -l frida_bypass.js --no-pause"
    echo ""
    echo "예상 결과:"
    echo "- 모든 안티디버깅 기법이 우회됨"
    echo "- 콘솔에 우회 메시지 표시"
    echo "- 앱이 정상적으로 실행됨 (종료되지 않음)"
    echo ""
    echo "Frida를 실행하시겠습니까? (y/n)"
    read -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        frida -U -f $APP_PACKAGE -l frida_bypass.js --no-pause
    fi
}

function monitor_logs() {
    print_step "Monitoring App Logs"
    echo "실시간 앱 로그를 모니터링합니다..."
    echo "Ctrl+C로 중지하세요"
    echo ""
    
    echo "어떤 로그를 확인하시겠습니까?"
    echo "1. 전체 안티디버깅 로그"
    echo "2. 네이티브 로그만"
    echo "3. Java 로그만"
    echo "4. 탐지 결과만"
    echo ""
    echo -n "선택 (1-4): "
    read log_choice
    
    case $log_choice in
        1)
            echo "전체 안티디버깅 로그 모니터링..."
            adb logcat -s AntiDebugNative:D AntiDebug:D
            ;;
        2)
            echo "네이티브 로그만 모니터링..."
            adb logcat -s AntiDebugNative:D
            ;;
        3)
            echo "Java 로그만 모니터링..."
            adb logcat -s AntiDebug:D
            ;;
        4)
            echo "탐지 결과만 모니터링..."
            adb logcat | grep -E "(DETECTED|ANTI-DEBUG|check passed)"
            ;;
        *)
            print_error "잘못된 선택입니다."
            ;;
    esac
}

function show_code_modification_guide() {
    echo ""
    echo "========================================"
    echo "  Code Modification Guide"
    echo "========================================"
    echo ""
    echo "각 안티디버깅 기법을 활성화하는 방법:"
    echo ""
    echo "📁 파일 위치: app/src/main/java/com/example/antidebug/MainActivity.java"
    echo ""
    echo "🔧 수정할 메소드: executeAntiDebugChecks()"
    echo ""
    echo "=== 1. File-based Detection 활성화 ==="
    echo "다음 주석을 해제하세요:"
    echo ""
    echo "/*"
    echo "Log.d(TAG, \"Checking File-based Detection...\");"
    echo "checkFileBasedDetection();"
    echo "*/"
    echo ""
    echo "↓ 이렇게 변경:"
    echo ""
    echo "Log.d(TAG, \"Checking File-based Detection...\");"
    echo "checkFileBasedDetection();"
    echo ""
    echo "=== 2. Ptrace-based Detection 활성화 ==="
    echo "/*"
    echo "Log.d(TAG, \"Checking Ptrace-based Detection...\");"
    echo "checkPtraceBasedDetection();"
    echo "*/"
    echo ""
    echo "=== 3. Breakpoint Detection 활성화 ==="
    echo "/*"
    echo "Log.d(TAG, \"Checking Breakpoint Detection...\");"
    echo "checkBreakpointDetection();"
    echo "*/"
    echo ""
    echo "=== 4. Signal-based Detection 활성화 ==="
    echo "/*"
    echo "Log.d(TAG, \"Checking Signal-based Detection...\");"
    echo "checkSignalBasedDetection();"
    echo "*/"
    echo ""
    echo "=== 5. Fork-based Detection 활성화 ==="
    echo "/*"
    echo "Log.d(TAG, \"Checking Fork-based Detection...\");"
    echo "checkForkBasedDetection();"
    echo "*/"
    echo ""
    echo "⚠️  주의사항:"
    echo "1. 한 번에 하나의 기법만 활성화하세요"
    echo "2. 코드 수정 후 반드시 빌드해야 합니다: ./gradlew assembleDebug"
    echo "3. 빌드 후 앱을 재설치해야 합니다: adb install -r app-debug.apk"
    echo ""
    echo "🔄 테스트 사이클:"
    echo "코드 수정 → 빌드 → 설치 → 테스트 → 분석 → 반복"
    echo ""
}

function run_setup() {
    print_step "Starting Setup Process"
    
    if ! check_device; then
        return 1
    fi
    
    if ! install_app; then
        return 1
    fi
    
    print_success "Setup completed successfully!"
    echo ""
    echo "다음 단계:"
    echo "1. MainActivity.java에서 테스트할 안티디버깅 기법 활성화"
    echo "2. 빌드 및 재설치"
    echo "3. 테스트 실행"
    echo ""
}

# Main loop
while true; do
    show_main_menu
    echo -n "Enter your choice (1-8): "
    read choice
    
    case $choice in
        1)
            run_setup
            ;;
        2)
            show_individual_guide
            ;;
        3)
            run_normal_test
            ;;
        4)
            run_gdb_test
            ;;
        5)
            run_frida_test
            ;;
        6)
            monitor_logs
            ;;
        7)
            show_code_modification_guide
            ;;
        8)
            echo "Exiting..."
            exit 0
            ;;
        *)
            print_error "Invalid choice. Please enter 1-8."
            ;;
    esac
done