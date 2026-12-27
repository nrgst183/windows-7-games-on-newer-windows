@echo off
rem Patches and installs. Double-click it to use the "Original Games" folder,
rem or drag a Windows 7 ISO, a folder or the game .exe files onto it.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Patch-Win7Games.ps1" -Install %*
set "CODE=%ERRORLEVEL%"
echo.
pause
exit /b %CODE%
