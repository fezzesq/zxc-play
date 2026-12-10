@echo off
rem TsukiyomiLauncher - MSVC build (x64). Run from "x64 Native Tools Command Prompt for VS".
setlocal
chcp 65001 >nul
set OUT=TsukiyomiLauncher.exe
echo [tsukiyomi] compiling resources...
rc /nologo /fo src\resource.res src\resource.rc
if errorlevel 1 goto :err
echo [tsukiyomi] compiling launcher (C++20, x64)...
cl /nologo /std:c++20 /utf-8 /O2 /EHsc /DUNICODE /D_UNICODE /D_CRT_SECURE_NO_WARNINGS ^
   /Isrc src\main.cpp src\resource.res ^
   /Fe:%OUT% /link winhttp.lib advapi32.lib shell32.lib user32.lib
if errorlevel 1 goto :err
echo [tsukiyomi] built %OUT%
echo [tsukiyomi] ship %OUT% next to the "payload" folder (offline install),
echo             or set kBaseUrl in src\config.hpp for remote download.
goto :eof
:err
echo [tsukiyomi] BUILD FAILED
exit /b 1
