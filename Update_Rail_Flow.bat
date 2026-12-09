@echo off
rem Rail Flow updater: double-click (close Houdini first). Pass -Check to only look, -Force to reinstall the latest.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update_rail_flow.ps1" %*
echo.
pause
