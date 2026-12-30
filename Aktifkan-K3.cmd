@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\aktifkan-k3.ps1"
if errorlevel 1 echo Aktivasi belum terkonfirmasi. Periksa pesan di atas.
pause
