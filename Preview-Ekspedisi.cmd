@echo off
setlocal
set "K3_PREVIEW_EXPEDITION=1"
call "%~dp0Preview-K3.cmd" %*
exit /b %errorlevel%
