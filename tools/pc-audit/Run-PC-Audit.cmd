@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0AJNETWORKS-PC-Audit.ps1" -PauseOnExit %*
endlocal
