@echo off
setlocal
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Database\Setup.ps1"
if errorlevel 1 pause
endlocal
