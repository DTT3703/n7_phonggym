@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Tools\Start-N7.ps1"
if errorlevel 1 (
  echo Khong the khoi dong. Xem thong bao ben tren va README.md.
  pause
  exit /b 1
)
