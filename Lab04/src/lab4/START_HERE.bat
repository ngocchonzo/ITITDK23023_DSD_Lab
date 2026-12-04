@echo off
setlocal
cd /d "%~dp0"
echo ==========================================================
echo DSD LAB 4 / ORIGINAL DE2 / CYCLONE II EP2C35F672C6
echo Use Quartus II 9.0, NOT Quartus Prime 17.1.
echo ==========================================================
set /p EXP=Experiment number (1-10):
call "%~dp0compile_exp.bat" "%EXP%"
if errorlevel 1 (
 echo Compilation did not complete. Open quartus\lab4.qpf in Quartus II 9.0.
 pause
 exit /b 1
)
echo.
choice /C YN /M "Program original DE2 with EP2C35 using USB-Blaster now"
if errorlevel 2 goto :end
call "%~dp0program_board.bat"
:end
echo.
echo See HUONG_DAN_QUARTUS_KIT.txt for all board test steps.
pause
