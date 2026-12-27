@echo off
setlocal
title Install Games
set "SELF=%~f0"
set "SRC=%~dp0."
set "DEST=%ProgramFiles%\Microsoft Games"
set "XPDEST=%ProgramFiles%\Microsoft Games XP"

fltmc >nul 2>&1
if not errorlevel 1 goto admin
if "%~1"=="elevated" echo Could not get administrator rights.& pause & exit /b 1
powershell -NoProfile -Command "try { Start-Process -FilePath $env:SELF -ArgumentList 'elevated' -Verb RunAs -ErrorAction Stop } catch { exit 1 }"
if errorlevel 1 echo Administrator rights are needed to install the games. Nothing was changed.& pause
exit /b

:admin
dir /s /b "%SRC%\*.exe" >nul 2>&1
if errorlevel 1 echo The games are not next to this script. Keep it inside the Microsoft Games folder.& pause & exit /b 1
set "FAILED="

if /i "%~dp0"=="%DEST%\" goto xp
echo Copying the Windows 7 games...
robocopy "%SRC%" "%DEST%" /E /IS /IT /R:2 /W:2 /XF "%~nx0" /NFL /NDL /NJH /NJS /NP
if errorlevel 8 set "FAILED=1"

:xp
set "XPSRC="
if exist "%SRC%\..\Microsoft Games XP\Pinball\pinball.exe" set "XPSRC=%SRC%\..\Microsoft Games XP"
if not defined XPSRC goto shortcuts
if /i "%~dp0"=="%DEST%\" goto shortcuts
echo Copying the Windows XP games...
robocopy "%XPSRC%" "%XPDEST%" /E /IS /IT /R:2 /W:2 /NFL /NDL /NJH /NJS /NP
if errorlevel 8 set "FAILED=1"

:shortcuts
echo Making the Start menu shortcuts...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; $n = 0; $g = Join-Path $env:ProgramFiles 'Microsoft Games'; $m = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Games'; New-Item -ItemType Directory -Force $m | Out-Null; $w = New-Object -ComObject WScript.Shell; foreach ($x in @(@('Solitaire','Solitaire'),@('SpiderSolitaire','Spider Solitaire'),@('FreeCell','FreeCell'),@('Hearts','Hearts'),@('Minesweeper','Minesweeper'),@('Mahjong','Mahjong Titans'),@('Chess','Chess Titans'),@('Purble Place','Purble Place'))) { $e = Join-Path $g ($x[0] + '\' + ($x[0] -replace ' ','') + '.exe'); if (Test-Path $e) { $s = $w.CreateShortcut((Join-Path $m ($x[1] + '.lnk'))); $s.TargetPath = $e; $s.WorkingDirectory = Split-Path $e; $s.Save(); $n++ } }; $p = Join-Path $env:ProgramFiles 'Microsoft Games XP'; foreach ($x in @(@('Pinball\pinball.exe','3D Pinball Space Cadet'),@('Minesweeper\winmine.exe','Minesweeper XP'),@('Hearts\mshearts.exe','Hearts XP'),@('Solitaire XP\sol.exe','Solitaire XP'),@('FreeCell XP\freecell.exe','FreeCell XP'),@('Spider Solitaire XP\spider.exe','Spider Solitaire XP'))) { $e = Join-Path $p $x[0]; if (Test-Path $e) { $s = $w.CreateShortcut((Join-Path $m ($x[1] + '.lnk'))); $s.TargetPath = $e; $s.WorkingDirectory = Split-Path $e; $s.Save(); $n++ } }; if ($n -eq 0) { exit 1 }"
if errorlevel 1 set "FAILED=1"

echo.
if defined FAILED (echo Something went wrong, see above. Close any open games and run this again.) else (echo Done. The games are in the Start menu, in the Games folder.)
pause
if defined FAILED exit /b 1
exit /b 0
