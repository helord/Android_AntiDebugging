cmake_minimum_required(VERSION 3.22.1)

# 프로젝트 이름
project("native-antidebug")

# C++ 표준 설정
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 소스 파일들
add_library(
    native-antidebug
    SHARED
    native-antidebug.cpp
)

# 컴파일러 플래그
target_compile_options(native-antidebug PRIVATE
    -Wall
    -Wextra
    -fvisibility=hidden
)

# 링크 라이브러리들
target_link_libraries(
    native-antidebug
    android
    log
)

# 헤더 파일 경로
target_include_directories(native-antidebug PRIVATE
    ${ANDROID_NDK}/sources/android/native_app_glue
)