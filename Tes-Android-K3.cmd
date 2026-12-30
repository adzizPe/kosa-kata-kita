@echo off
setlocal
pushd "%~dp0" || exit /b 1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\tes-android.ps1" %*
set "hasil=%errorlevel%"
popd
if not "%hasil%"=="0" if "%~1"=="" pause
exit /b %hasil%
