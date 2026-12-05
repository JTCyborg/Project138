@echo off
setlocal
cd /d "%~dp0"
if errorlevel 1 goto :BUILD_FAILED

echo [BUILD] Project138 Pentagon 1024

if not exist "tools\sjasmplus.exe" (
  echo [ERROR] tools\sjasmplus.exe not found.
  goto :BUILD_FAILED
)

del /q "p138.trd" 2>nul
del /q "p138.lst" 2>nul
del /q "p138.map" 2>nul

tools\sjasmplus.exe --dirbol --lst=p138.lst --sym=p138.map p138.asm
if errorlevel 1 goto :BUILD_FAILED
if not exist "p138.trd" goto :BUILD_FAILED

echo.
echo [SUCCESS] p138.trd created.
echo [OUTPUT]  %CD%\p138.trd
echo [LIST]    %CD%\p138.lst
echo [SYMBOLS] %CD%\p138.map
echo.
pause
exit /b 0

:BUILD_FAILED
echo.
echo [ERROR] Build failed. Do not run an older p138.trd.
pause
exit /b 1
