@echo off
rem Builds an eXo v6 version of eXoWin3x from the stock eXoWin3x v2 folder.
rem Usage: make_win3x_v6.bat "STOCK eXoWin3x FOLDER" "NEW eXoWin3x v6 FOLDER" [/nogames]
rem The eXoWin9x and eXoDOS folders must sit next to the stock eXoWin3x folder.
if "%~2"=="" (
	echo Usage: make_win3x_v6.bat "STOCK eXoWin3x FOLDER" "NEW eXoWin3x v6 FOLDER" [/nogames]
	echo.
	echo Example:
	echo   make_win3x_v6.bat "\\192.168.1.10\Media\Games\eXo\eXoWin3x" "\\192.168.1.10\Media\Games\eXo\eXoWin3x-v6"
	exit /B 1
)
set "extra="
if /I "%~3"=="/nogames" set "extra=-NoGames"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_win3x_v6.ps1" -Source "%~1" -Dest "%~2" %extra%
