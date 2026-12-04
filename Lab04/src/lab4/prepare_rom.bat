@echo off
setlocal
cd /d "%~dp0"
if not exist "prog\lab4_prog.dat" (
  echo ERROR: Missing prog\lab4_prog.dat
  exit /b 1
)
copy /Y "prog\lab4_prog.dat" "quartus\lab4_prog.dat" >nul
if errorlevel 1 exit /b 1
echo ROM ready: quartus\lab4_prog.dat copied from prog\lab4_prog.dat
endlocal

