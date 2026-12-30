@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\pasang-k3.ps1"
if errorlevel 1 echo Pemasangan belum terkonfirmasi. Periksa pesan di atas.
pause
