@echo off
rem eXoWin3x v6 launcher. Called from each game's launcher with the eXo folder as the
rem current folder and var, GameDir and GameName already set.
SET SDL_WINDOWS_DPI_SCALING=0
set eXoRoot=%CD%
set opts=
IF NOT EXIST .\emulators\dosbox\options.conf goto english
IF EXIST .\util\AYES.SEL .\util\ssr 0 aspect=false aspect=true .\emulators\dosbox\options.conf
IF EXIST .\util\ANO.SEL .\util\ssr 0 aspect=true aspect=false .\emulators\dosbox\options.conf
IF EXIST .\util\FULL.SEL .\util\ssr 0 fullscreen=false fullscreen=true .\emulators\dosbox\options.conf
IF EXIST .\util\WIN.SEL .\util\ssr 0 fullscreen=true fullscreen=false .\emulators\dosbox\options.conf
IF EXIST .\util\SML.SEL .\util\ssr 0 windowresolution=1280x960 windowresolution=640x480 .\emulators\dosbox\options.conf
IF EXIST .\util\SML.SEL .\util\ssr 0 windowresolution=2560x1920 windowresolution=640x480 .\emulators\dosbox\options.conf
IF EXIST .\util\MED.SEL .\util\ssr 0 windowresolution=640x480 windowresolution=1280x960 .\emulators\dosbox\options.conf
IF EXIST .\util\MED.SEL .\util\ssr 0 windowresolution=2560x1920 windowresolution=1280x960 .\emulators\dosbox\options.conf
IF EXIST .\util\LRG.SEL .\util\ssr 0 windowresolution=640x480 windowresolution=2560x1920 .\emulators\dosbox\options.conf
IF EXIST .\util\LRG.SEL .\util\ssr 0 windowresolution=1280x960 windowresolution=2560x1920 .\emulators\dosbox\options.conf

:english
IF NOT EXIST ".\eXoWin3x\%GameDir%\" goto none

:launch
rem Games not listed in dosbox3x.txt use DOSBox ECE r4230, the build eXoWin3x always shipped
set dosbox=ece4230\dosbox.exe
set dosindex=
for /F "delims=" %%a in ('findstr /i /b /C:"%GameName%:" .\util\dosbox3x.txt 2^>nul') do set dosindex=%%a
if defined dosindex set dosbox=%dosindex:*:=%

rem The global display options are applied on top of the game's own settings, except for
rem games that turn aspect correction off on purpose
set opts=
if exist .\emulators\dosbox\options.conf set opts=-conf ".\emulators\dosbox\options.conf"
findstr /i /r /c:"^ *aspect *= *false" "%var%\dosbox.conf" >nul 2>nul && set opts=

cls
".\emulators\dosbox\%dosbox%" -conf "%var%\dosbox.conf" %opts% -noconsole -exit -nomenu
cd /d "%eXoRoot%"
if exist stdout.txt del stdout.txt
if exist stderr.txt del stderr.txt
if exist glide*.* del glide*.*
if exist OpenGL*.* del OpenGL*.*
if exist .\eXoWin3x\CWSDPMI.swp del .\eXoWin3x\CWSDPMI.swp
if exist .\eXoWin3x\Windows\CWSDPMI.swp del .\eXoWin3x\Windows\CWSDPMI.swp
goto end

:none
.\util\setconsole.exe /reset
cls
echo.
echo Game has not been installed
echo.
echo Would you like to install the game?
echo.
.\util\choice

if errorlevel = 2 goto end
if errorlevel = 1 goto yes
goto end

:yes
cd /d "%var%"
call "%var%\install.bat"
cd /d "%eXoRoot%"
.\util\setconsole.exe /minimize
cls
IF NOT EXIST ".\eXoWin3x\%GameDir%\" goto end
goto launch

:end
cd /d "%eXoRoot%"
