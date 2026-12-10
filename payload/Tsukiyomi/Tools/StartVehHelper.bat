@echo off
chcp 65001 >nul
setlocal

set "TOOLS_DIR=%~dp0"
for %%I in ("%TOOLS_DIR%..") do set "MOD_DIR=%%~fI"
set "EXE=%TOOLS_DIR%VehRepairHelper.exe"
set "SRC=%TOOLS_DIR%VehRepairHelper.cs"
set "STAMP=%TOOLS_DIR%helper_v8.stamp"
set "LOG=%TOOLS_DIR%veh_helper.log"
set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"

if not exist "%SRC%" goto :no_src
if exist "%EXE%" if exist "%STAMP%" goto :run_exe

if not exist "%CSC%" goto :no_csc

echo QUIT>"%MOD_DIR%\veh_cmd.txt"
ping 127.0.0.1 -n 2 >nul
taskkill /f /im VehRepairHelper.exe >nul 2>&1
ping 127.0.0.1 -n 2 >nul
if exist "%MOD_DIR%\veh_cmd.txt" del /f /q "%MOD_DIR%\veh_cmd.txt" >nul 2>&1
if exist "%MOD_DIR%\veh_res.txt" del /f /q "%MOD_DIR%\veh_res.txt" >nul 2>&1
if exist "%EXE%" del /f /q "%EXE%" >nul 2>&1
if exist "%EXE%" goto :exe_locked

echo [tsukiyomi] Compiling VehRepairHelper.exe x64 v8...
"%CSC%" /nologo /platform:x64 /target:winexe /codepage:65001 /optimize+ /out:"%EXE%" "%SRC%"
if errorlevel 1 goto :compile_err
echo v8>"%STAMP%"

:run_exe
if exist "%MOD_DIR%\veh_cmd.txt" del /f /q "%MOD_DIR%\veh_cmd.txt" >nul 2>&1
if exist "%MOD_DIR%\veh_res.txt" del /f /q "%MOD_DIR%\veh_res.txt" >nul 2>&1
start "" "%EXE%" "%MOD_DIR%"
ping 127.0.0.1 -n 2 >nul
tasklist /fi "IMAGENAME eq VehRepairHelper.exe" 2>nul | find /i "VehRepairHelper.exe" >nul
if errorlevel 1 goto :not_running
exit /b 0

:not_running
echo [tsukiyomi] ERROR: VehRepairHelper.exe exited immediately after start!
if exist "%LOG%" type "%LOG%"
pause
exit /b 1

:exe_locked
echo [tsukiyomi] ERROR: Old VehRepairHelper.exe is still running as Admin.
echo [tsukiyomi] Close it in Task Manager or run StartVehHelper.bat as Administrator.
pause
exit /b 1

:no_src
echo [tsukiyomi] ERROR: VehRepairHelper.cs not found in %TOOLS_DIR%
pause
exit /b 1

:no_csc
echo [tsukiyomi] ERROR: .NET Framework 4.0 x64 compiler not found: %CSC%
pause
exit /b 1

:compile_err
echo [tsukiyomi] ERROR: Compilation failed!
pause
exit /b 1
