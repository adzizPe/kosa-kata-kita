@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\play-k3.ps1"
if errorlevel 1 echo Langkah belum selesai. Periksa pesan di atas.
pause
