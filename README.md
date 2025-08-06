# Android Anti-Debugging Project

이 프로젝트는 Android 환경에서 `TracerPid`를 이용한 기본적인 안티디버깅 기법을 구현하고 테스트하는 방법을 보여줍니다.

## 🛠 구현된 안티디버깅 기법

### 1. TracerPid 검사를 통한 디버거 탐지

- **원리**: `/proc/self/status` 파일의 `TracerPid` 값을 주기적으로 확인합니다. 디버거가 프로세스에 연결되면 `TracerPid` 값이 `0`이 아닌 다른 값으로 변경됩니다.
- **구현**: `native-antidebug.cpp`의 `isDebuggerAttached` 함수에서 이 로직을 처리합니다.
- **탐지 시**: 디버거가 탐지되면 앱은 감지 사실을 로그로 남기고, 3초 후에 자동으로 종료됩니다.

## 🚀 사용 방법

### 1. 프로젝트 빌드 및 실행

Android Studio에서 프로젝트를 열고, `Run 'app'`을 실행하여 기기나 에뮬레이터에 앱을 설치하고 실행합니다.

### 2. 디버거 없이 실행

앱을 정상적으로 실행하면, "Anti-Debug check passed" 메시지가 화면에 표시됩니다.

### 3. 디버거 연결하여 테스트

1.  Android Studio에서 `Attach Debugger to Android Process`를 선택하여 실행 중인 앱 프로세스에 디버거를 연결합니다.
2.  디버거가 연결되면, 앱은 "Debugger Detected!" 메시지를 표시하고 3초 후에 자동으로 종료됩니다.

## 📊 로그 모니터링

Logcat에서 `AntiDebug` 또는 `AntiDebugNative` 태그로 필터링하여 앱의 동작과 디버거 탐지 로그를 확인할 수 있습니다.

```bash
# 실시간 안티디버깅 로그 확인
adb logcat -s AntiDebug:D AntiDebugNative:D
```

## 📂 핵심 파일

-   `app/src/main/java/com/example/antidebug/MainActivity.java`: 안티디버깅 검사를 주기적으로 호출하고, 탐지 시 UI를 업데이트하는 메인 액티비티입니다.
-   `app/src/main/cpp/native-antidebug.cpp`: `TracerPid`를 확인하는 네이티브 C++ 코드입니다.
-   `app/src/main/AndroidManifest.xml`: 앱의 기본 설정 파일입니다.

이 프로젝트를 통해 안드로이드 안티디버깅의 기본적인 원리를 이해하고, 실제로 디버거를 탐지하는 과정을 확인할 수 있습니다.
