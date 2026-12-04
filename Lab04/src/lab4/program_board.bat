@echo off
setlocal EnableExtensions
cd /d "%~dp0quartus"
findstr /C:"DEVICE EP2C35F672C6" "lab4.qsf" >nul
if errorlevel 1 (
 echo ERROR: project device must be EP2C35F672C6. STOP.
 exit /b 1
)
if not exist "CURRENT_EXPERIMENT.txt" (
 echo WARNING: No experiment marker from compile_exp.bat.
 echo If compiled manually, verify Flow Summary device EP2C35F672C6.
)
set "SOF=output_files\lab4.sof"
if not exist "%SOF%" set "SOF=lab4.sof"
if not exist "%SOF%" (
 echo ERROR: no fresh lab4.sof found. Compile the Cyclone II project first.
 exit /b 1
)
call :findtools || exit /b 1
if "%~1"=="" (set "CABLE=USB-Blaster [USB-0]") else (set "CABLE=%~1")
echo DE2 EP2C35 only. Board switch RUN/PROG must be RUN.
echo JTAG: use the EP2C35 device row, not the EP4CE115 one.
echo File to program: %SOF%
"%QPGM%" -l
"%QPGM%" -m JTAG -c "%CABLE%" -o "p;%SOF%"
exit /b %ERRORLEVEL%
:findtools
if defined QUARTUS_BIN (
 if exist "%QUARTUS_BIN%\quartus_pgm.exe" (
  set "QPGM=%QUARTUS_BIN%\quartus_pgm.exe"
  exit /b 0
 )
)
for %%P in ("C:\altera\90\quartus\bin" "C:\altera\90\quartus\bin64" "C:\altera\91\quartus\bin" "C:\altera\91sp2\quartus\bin" "C:\altera\13.0sp1\quartus\bin" "C:\altera\13.0sp1\quartus\bin64") do (
 if exist "%%~P\quartus_pgm.exe" (
  set "QPGM=%%~P\quartus_pgm.exe"
  exit /b 0
 )
)
echo ERROR: Use Quartus II 9.x or 13.0 SP1 Programmer; or set QUARTUS_BIN.
exit /b 1
