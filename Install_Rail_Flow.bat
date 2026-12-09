@echo off
rem Rail Flow installer: double-click. Pass "-Uninstall", "-Check" or "-Versions 20.5" to change what it does.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_rail_flow.ps1" %*
echo.
pause
