@echo off
rem eXoWin3x v6 alternate launcher (Pixel Perfect and shader options). Called from each
rem game's Extras\Alternate Launcher.bat with the eXo folder as the current folder.
SET SDL_WINDOWS_DPI_SCALING=0
set eXoRoot=%CD%
IF NOT EXIST ".\eXoWin3x\%GameDir%\" goto none

:menu
.\util\setconsole.exe /reset
cls
echo.
echo Press 1 for Pixel Perfect mode
echo Press 2 for Curved CRT mode
echo Press 3 for No Scan Lines mode
echo Press 4 to Quit
echo.
echo Please note, all of the above options are experimental.
echo There is a chance your game won't run at all in this mode.
echo.
echo Pixel Perfect attempts to properly emulate pixel ratio
echo Curved CRT emulates the effects of a CRT monitor
echo No Scan Line Mode removes scan lines from select FMV games
echo.
.\util\choice /C:1234 /N Please Choose:

if errorlevel = 4 goto end
if errorlevel = 3 goto NSLmode
if errorlevel = 2 goto CRTmode
if errorlevel = 1 goto PPmode
goto end

:PPmode
set dosbox=".\emulators\dosbox\ece4230\dosbox.exe"
set conf=".\emulators\dosbox\ece4230\ECE_PP.conf"
IF EXIST .\emulators\dosbox\check3x.txt goto launch
cls
echo.
echo You have selected to play with Pixel Perfect mode.
echo This warning\explanation will only appears once.
echo.
echo Pixel Perfect mode emulates the pixel ratio
echo of DOS Games as accurately as can be managed
echo with DOSBox, however it is not compatible with
echo all games and may cause issues - in some cases
echo making the game unplayable. If this happens
echo restart the game using the standard launch method.
echo.
echo Other potential benefits of choosing this
echo mode is that in some cases DOSBox will be
echo using a more accurate OPL Audio emulation
echo [nuked OPL] and have more accurate PC Speaker
echo emulation.
echo.
pause
echo.>>.\emulators\dosbox\check3x.txt
goto launch

:CRTmode
set dosbox=".\emulators\dosbox\ece_svn\dosbox.exe"
set conf=".\emulators\dosbox\crt3x.conf"
goto launch

:NSLmode
set dosbox=".\emulators\dosbox\daum\dosbox.exe"
set conf=".\emulators\dosbox\no_line.conf"
goto launch

:launch
.\util\setconsole.exe /minimize
copy /Y ".\mt32\c*.rom" .\ >nul 2>nul
%dosbox% -conf "%var%\dosbox.conf" -conf %conf% -noconsole -exit -nomenu
cd /d "%eXoRoot%"
if exist stdout.txt del stdout.txt
if exist stderr.txt del stderr.txt
if exist glide*.* del glide*.*
if exist OpenGL*.* del OpenGL*.*
if exist c*.rom del c*.rom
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
IF NOT EXIST ".\eXoWin3x\%GameDir%\" goto end
goto menu

:end
cd /d "%eXoRoot%"
