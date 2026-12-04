@echo off
setlocal
if "%FOCUSFLOW_BRIDGE_TOKEN%"=="" (
  echo FOCUSFLOW_BRIDGE_TOKEN is not set.
  echo Set a random token with at least 16 characters, then run this file again.
  echo Example: set FOCUSFLOW_BRIDGE_TOKEN=replace-with-a-long-random-token
  pause
  exit /b 1
)
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0FocusFlowQQBridge.ps1" -Token "%FOCUSFLOW_BRIDGE_TOKEN%" -Port 17823
pause
