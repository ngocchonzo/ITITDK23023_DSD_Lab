@echo off
setlocal EnableExtensions
if "%~1"=="" goto :usage
set "EXP=%~1"
for %%X in (1 2 3 4 5 6 7 8 9 10) do if "%EXP%"=="%%X" goto :valid
goto :usage
:valid
call "%~dp0prepare_rom.bat" || exit /b 1
call :findtools || exit /b 1
cd /d "%~dp0quartus"
rem Remove old bitstreams before starting; NEVER accidentally program stale .sof
if exist "output_files\lab4.sof" del /q "output_files\lab4.sof"
if exist "lab4.sof" del /q "lab4.sof"
if exist "CURRENT_EXPERIMENT.txt" del /q "CURRENT_EXPERIMENT.txt"
echo [1/2] Selecting lab4_e%EXP%_top for original DE2 Cyclone II
"%QSH%" -t select_experiment.tcl %EXP% || exit /b 1
echo [2/2] Compiling with Quartus II (Cyclone II support required)
"%QSH%" --flow compile lab4 || exit /b 1
if exist "output_files\lab4.sof" goto :compiled
if exist "lab4.sof" goto :compiled
echo ERROR: No lab4.sof after compiling; check Flow Summary / Messages.
exit /b 1
:compiled
> CURRENT_EXPERIMENT.txt echo %EXP%
echo SUCCESS: EP2C35F672C6 bitstream generated. Now use Programmer JTAG.
exit /b 0
:findtools
if defined QUARTUS_BIN (
  if exist "%QUARTUS_BIN%\quartus_sh.exe" (
    set "QSH=%QUARTUS_BIN%\quartus_sh.exe"
    exit /b 0
  )
)
for %%P in ("C:\altera\90\quartus\bin" "C:\altera\90\quartus\bin64" "C:\altera\91\quartus\bin" "C:\altera\91sp2\quartus\bin" "C:\altera\13.0sp1\quartus\bin" "C:\altera\13.0sp1\quartus\bin64") do (
  if exist "%%~P\quartus_sh.exe" (
    set "QSH=%%~P\quartus_sh.exe"
    exit /b 0
  )
)
echo ERROR: Quartus II 9.x or 13.0 SP1 not found at standard locations.
echo Set QUARTUS_BIN to the BIN folder in your installed Cyclone-II-capable Quartus.
echo Do not use Quartus Prime 17.1 for DE2 Cyclone II.
exit /b 1
:usage
echo Usage: compile_exp.bat ^<1..10^>
echo Example: compile_exp.bat 1
exit /b 2
