@echo off
rem eXoWin3x v6 install script. Each game's install.bat sets FOLDER to the game's
rem launch folder (eXo\eXoWin3x\!win3x\<game>) and runs this file.
cd /d "%FOLDER%"
set CONF=%CD%
set RESTORE=NO
set nasconf=.\util\nas_eXoWin3x.conf
for %%I in (.) do set GameDir=%%~nxI
for %%f in (*^).bat) do set GameName2=%%f
set GameName=%GameName2:~0,-4%
cd ..
cd ..
cd ..
set eXoRoot=%CD%
if exist .\util\theme.bat call .\util\theme.bat

for %%G in (".\eXoWin3x\%GameName%.zip") do set size=%%~zG
if "%size%"=="0" del ".\eXoWin3x\%GameName%.zip"

:next
IF EXIST ".\eXoWin3x\%GameDir%\" GOTO dele

:unzip
IF EXIST ".\eXoWin3x\%GameName%.zip" goto unzipsave
IF EXIST %nasconf% goto nasprompt
.\util\setconsole.exe /reset
cls
echo.
echo %GameName%.zip was not found in the eXo\eXoWin3x folder.
echo.
echo Copy the game zip into eXo\eXoWin3x and install the game again.
echo.
pause
goto exit

:unzipsave
if not exist ".\eXoWin3x\!save\%GameName%.zip" goto unzipgame
.\util\setconsole.exe /reset
cls
echo.
echo You have backed up save data for this game. Would you like to restore it?
echo.
.\util\choice /C:YND /N [Y]es or [N]o, or [D]elete your Save

if errorlevel = 3 goto removesave
If errorlevel = 2 goto unzipgame
If errorlevel = 1 goto restore
goto unzipgame

:removesave
del ".\eXoWin3x\!save\%GameName%.zip"
goto unzipgame

:restore
set RESTORE=Y

:unzipgame
.\util\setconsole.exe /reset
cls
.\util\unzip -o ".\eXoWin3x\%GameName%.zip" -d .\eXoWin3x\
IF %RESTORE% == Y .\util\unzip -o ".\eXoWin3x\!save\%GameName%.zip" -d .\eXoWin3x\
IF NOT EXIST ".\eXoWin3x\%GameDir%\" goto unzipfailed
goto config

:unzipfailed
cls
echo.
echo %GameName% could not be installed. The game zip may be damaged.
echo.
pause
goto exit

:dele
.\util\setconsole.exe /reset
cls
echo.
echo Would you like to
echo [C]onfigure settings
echo [U]ninstall the game
echo.
.\util\choice /C:CU /N Please Choose: [C,U]

IF ERRORLEVEL 2 GOTO erase
IF ERRORLEVEL 1 GOTO config
goto exit

:config
IF NOT EXIST ".\eXoWin3x\%GameDir%\" GOTO exit
IF NOT EXIST .\emulators\dosbox\config.bat goto scaler1
.\util\setconsole.exe /reset
cls
echo.
echo Your current global config settings are:
echo.
IF EXIST ".\util\WIN.SEL" echo Windowed mode
IF EXIST ".\util\FULL.SEL" echo Fullscreen mode
IF EXIST ".\util\SML.SEL" echo Small desktop window resolution (less than 1080)
IF EXIST ".\util\MED.SEL" echo Medium desktop window resolution (1080)
IF EXIST ".\util\LRG.SEL" echo Large desktop window resolution (4k)
IF EXIST ".\util\ANO.SEL" echo Aspect correction off
IF EXIST ".\util\AYES.SEL" echo Aspect correction on
echo.
echo Would you like to change any of these?
echo.
echo NOTE: These settings apply to every game in your eXo install. Desktop resolution
echo is only used in windowed mode. Fullscreen scales to your full desktop resolution.
echo.
.\util\choice /C:YN /N [Y]es or [N]o

If errorlevel = 2 goto scaler1
If errorlevel = 1 goto global
goto scaler1

:global
call .\emulators\dosbox\config.bat
cd /d "%eXoRoot%"
goto scaler1

:scaler1
.\util\setconsole.exe /reset
cls
echo.
echo Would you like to change your graphics filter?
echo.
echo Note: This only affects this game
echo.
.\util\choice /C:YN /N [Y]es or [N]o

if errorlevel = 2 goto exit
if errorlevel = 1 goto sy
goto exit

:sy
cls
echo.
echo Press 1 for no scaler
echo Press 2 for normal3x
echo Press 3 for hq2x
echo Press 4 for hq3x
echo Press 5 for 2xsai
echo Press 6 for super2xsai
echo press 7 for advmame2x
echo press 8 for advmame3x
echo press 9 for tv2x
echo Press 0 for normal2x
echo.
.\util\choice /C:1234567890 /N

if errorlevel = 10 set SC=normal2x& goto scaler
if errorlevel = 9 set SC=tv2x& goto scaler
if errorlevel = 8 set SC=advmame3x& goto scaler
if errorlevel = 7 set SC=advmame2x& goto scaler
if errorlevel = 6 set SC=super2xsai& goto scaler
if errorlevel = 5 set SC=2xsai& goto scaler
if errorlevel = 4 set SC=hq3x& goto scaler
if errorlevel = 3 set SC=hq2x& goto scaler
if errorlevel = 2 set SC=normal3x& goto scaler
if errorlevel = 1 set SC=none& goto scaler
goto exit

:scaler
for %%S in (none normal3x hq2x hq3x 2xsai super2xsai advmame2x advmame3x tv2x normal2x) do .\util\ssr 0 scaler=%%S scaler=%SC% "%CONF%\dosbox.conf"
goto exit

:erase
cls
echo.
echo Would you like to backup your saves and game settings before you uninstall?
echo.
echo NOTE: If you choose yes, then the next time you install this game, it will ask if you
echo would like to restore your saves and settings. These files are stored in your !save
echo folder, in a zip file with the same name as the game.
echo.
echo NOTE 2: If you have already backed up previously, this will overwrite your prior save.
echo.
.\util\choice /C:YN /N [Y]es or [N]o

If errorlevel = 2 goto delete
If errorlevel = 1 goto backup
goto delete

:backup
if not exist ".\eXoWin3x\!save\" md ".\eXoWin3x\!save"
if not exist ".\eXoWin3x\%GameName%.zip" goto delete
cd eXoWin3x
..\util\zip2 --dif "%GameName%.zip" -r ".\%GameDir%" --out ".\!save\%GameName%.zip"
cd /d "%eXoRoot%"

:delete
rd /q /s ".\eXoWin3x\%GameDir%\"
IF EXIST %nasconf% IF EXIST ".\eXoWin3x\%GameName%.zip" goto rmzip
goto exit

:rmzip
cls
echo.
echo Would you like to delete the game zip file?
echo.
echo NOTE: If you choose yes, the game will be copied from the network share again
echo the next time you install it.
echo.
.\util\choice /C:YN /N [Y]es or [N]o

If errorlevel = 2 goto exit
If errorlevel = 1 del /F /Q ".\eXoWin3x\%GameName%.zip"
goto exit

:nasprompt
.\util\setconsole.exe /reset
cls
echo.
echo This game has not been copied from the network share yet.
echo.
echo Would you like to copy %GameName% now?
echo.
.\util\choice /C:YN /N [Y]es or [N]o

If errorlevel = 2 goto exit
If errorlevel = 1 goto nas
goto exit

:nas
set naspath=
set /p naspath=<%nasconf%
if not defined naspath goto nasmissing
if "%naspath:~-1%"==" " set naspath=%naspath:~0,-1%
if "%naspath:~-1%"=="\" set naspath=%naspath:~0,-1%
IF NOT EXIST "%naspath%\eXo\eXoWin3x\%GameName%.zip" goto nasmissing
cls
echo.
echo Copying %GameName% from the network share...
echo.
copy /Y "%naspath%\eXo\eXoWin3x\%GameName%.zip" ".\eXoWin3x\%GameName%.zip"
if errorlevel 1 goto nasfailed
goto unzipsave

:nasfailed
if exist ".\eXoWin3x\%GameName%.zip" del ".\eXoWin3x\%GameName%.zip"
cls
echo.
echo %GameName% could not be copied from the network share.
echo.
pause
goto exit

:nasmissing
cls
echo.
echo %GameName% was not found on the network share:
echo %naspath%
echo.
pause
goto exit

:exit
cd /d "%eXoRoot%"
