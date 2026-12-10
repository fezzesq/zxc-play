# TsukiyomiLauncher/CMakeLists.txt  (MSVC, x64, C++20, Windows 11)
cmake_minimum_required(VERSION 3.20)
project(TsukiyomiLauncher LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(TsukiyomiLauncher
    src/main.cpp
    src/resource.rc
)

target_include_directories(TsukiyomiLauncher PRIVATE src)

if (MSVC)
    target_compile_options(TsukiyomiLauncher PRIVATE /utf-8 /W4 /O2 /EHsc)
    target_compile_definitions(TsukiyomiLauncher PRIVATE UNICODE _UNICODE _CRT_SECURE_NO_WARNINGS)
endif()

# WinHTTP + registry.
target_link_libraries(TsukiyomiLauncher PRIVATE winhttp advapi32 shell32 user32)
