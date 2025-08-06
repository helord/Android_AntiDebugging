# Android Anti-Debug Testing Project

Android 환경에서 5가지 핵심 안티디버깅 기법을 개별적으로 테스트할 수 있는 프로젝트입니다.

**핵심 특징**: 각 안티디버깅 로직이 소스코드에 주석 처리되어 있어, 직접 주석을 해제하면서 빌드/테스트할 수 있습니다.

## 🛠 구현된 안티디버깅 기법 (5가지)

### 1. File-based Detection (파일 기반 탐지)
- **원리**: `/proc/[pid]/status`의 `TracerPid` 값 확인
- **탐지 시**: 앱이 3초 후 자동 종료

### 2. Ptrace-based Detection
- **원리**: `ptrace(PTRACE_TRACEME)` 호출로 디버거 탐지
- **탐지 시**: 앱이 3초 후 자동 종료

### 3. Breakpoint Detection (브레이크포인트 탐지)
- **원리**: ELF 바이너리에서 브레이크포인트 명령어 스캔
- **탐지 시**: 앱이 3초 후 자동 종료

### 4. Signal-based Detection (시그널 기반 탐지)
- **원리**: `SIGTRAP` 시그널 처리 확인
- **탐지 시**: 앱이 3초 후 자동 종료

### 5. Fork-based Detection (포크 기반 탐지)
- **원리**: 자식 프로세스로 부모 프로세스 모니터링
- **탐지 시**: 앱이 3초 후 자동 종료

## 🚀 사용 방법

### 1. 개별 테스트 방법

**MainActivity.java** 파일의 `executeAntiDebugChecks()` 메소드에서 테스트하고 싶은 안티디버깅 기법의 주석을 해제하세요:

```java
private void executeAntiDebugChecks() {
    // 1. File-based Detection 테스트하려면 주석 해제
    /*
    Log.d(TAG, "Checking File-based Detection...");
    if (checkFileBasedDetection()) {
        handleDetection("File Detection", "TracerPid indicates debugger attached");
        return;
    }
    appendStatus("✅ File Detection: PASSED");
    */
    
    // 2. Ptrace-based Detection 테스트하려면 주석 해제
    /*
    Log.d(TAG, "Checking Ptrace-based Detection...");
    if (checkPtraceBasedDetection()) {
        handleDetection("Ptrace Detection", "ptrace(PTRACE_TRACEME) failed - debugger detected");
        return;
    }
    appendStatus("✅ Ptrace Detection: PASSED");
    */
    
    // ... 나머지 기법들도 동일
}
```

### 2. 빌드 및 테스트 과정

```bash
# 1. 원하는 안티디버깅 기법 주석 해제
# MainActivity.java 수정

# 2. 프로젝트 빌드
./gradlew assembleDebug

# 3. 앱 설치
adb install -r app/build/outputs/apk/debug/app-debug.apk

# 4. 정상 실행 테스트 (디버거 없이)
adb shell am start -n com.example.antidebug/.MainActivity

# 5. 디버거 연결 후 테스트
# GDB: adb shell -> gdbserver :1234 --attach [PID]
```

## 📊 테스트 시나리오

### 시나리오 1: 정상 실행 (예상 결과: 통과)
```bash
adb shell am start -n com.example.antidebug/.MainActivity
```
- 활성화된 기법: "✅ [기법명] Detection: PASSED" 표시
- 비활성화된 상태: "All Anti-Debug checks disabled or passed"

### 시나리오 2: GDB 연결 (예상 결과: Ptrace, File Detection에서 탐지)
```bash
# 앱 실행
adb shell am start -n com.example.antidebug/.MainActivity

# PID 확인 후 GDB 연결
adb shell pidof com.example.antidebug
adb shell
gdbserver :1234 --attach [PID]
```
- File Detection: "🚨 ANTI-DEBUG DETECTED 🚨" 표시 후 3초 뒤 종료
- Ptrace Detection: "🚨 ANTI-DEBUG DETECTED 🚨" 표시 후 3초 뒤 종료

## 🔧 단계별 학습 가이드

### Step 1: File-based Detection 테스트
```java
// MainActivity.java에서 이 부분만 주석 해제
/*
Log.d(TAG, "Checking File-based Detection...");
if (checkFileBasedDetection()) {
    handleDetection("File Detection", "TracerPid indicates debugger attached");
    return;
}
appendStatus("✅ File Detection: PASSED");
*/
```
1. 빌드 & 설치
2. 정상 실행 → "✅ File Detection: PASSED" 확인
3. GDB 연결 후 실행 → "🚨 ANTI-DEBUG DETECTED 🚨" 확인

### Step 2: 여러 기법 조합 테스트
```java
// 두 개 이상의 기법을 동시에 활성화 가능
// 단, 첫 번째 탐지에서 앱이 종료되므로 순서 고려 필요
```

## 📱 로그 모니터링

```bash
# 실시간 안티디버깅 로그 확인
adb logcat -s AntiDebugNative:D AntiDebug:D

# 탐지 결과만 필터링
adb logcat | grep -E "(DETECTED|ANTI-DEBUG)"
```

## ⚠️ 주의사항

1. **앱 크래시 방지**: 이전 버전의 JNI 콜백 문제 해결됨
2. **메모리 안전성**: 네이티브 코드에서 예외 처리 강화
3. **한 번에 하나씩**: 여러 안티디버깅 기법 동시 활성화 시 첫 번째 탐지에서 앱 종료
4. **디바이스별 차이**: Android 버전이나 제조사별로 동작이 다를 수 있음

## 🎯 학습 목표

1. **개별 이해**: 각 안티디버깅 기법의 동작 원리 파악
2. **탐지 확인**: 실제로 디버거가 탐지되는지 확인
3. **조합 분석**: 여러 기법을 조합했을 때의 효과 분석

## 📂 핵심 파일들

- `MainActivity.java`: 메인 로직 (주석 처리/해제 지점)
- `native-antidebug.cpp`: 네이티브 안티디버깅 구현
- `test_guide.sh`: 자동 테스트 스크립트

이제 MainActivity.java에서 원하는 안티디버깅 기법의 주석을 해제하고 빌드하여 테스트해보세요!