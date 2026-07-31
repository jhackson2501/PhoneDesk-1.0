@echo off
setlocal
set "ROOT=%~dp0"
set "APP=%ROOT%app\PhoneDesk.ps1"

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%APP%"
endlocal
