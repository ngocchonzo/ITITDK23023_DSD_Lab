@echo off
setlocal EnableExtensions
cd /d "%~dp0.."
where iverilog.exe >nul 2>&1
if errorlevel 1 (
 echo Icarus Verilog not on PATH. Use ModelSim via sim\modelsim\E1.do .. E10.do.
 exit /b 1
)
if not exist sim\out mkdir sim\out
copy /Y tb\alu.tv sim\out\alu.tv >nul
copy /Y prog\lab4_prog.dat sim\out\lab4_prog.dat >nul
set "FAILED=0"
for %%T in (tb_flopenr tb_adder tb_pc_inc tb_imem tb_fetch tb_mux2 tb_signext tb_regfile tb_alu tb_dmem tb_rtype_dp tb_boards) do call :run %%T
if "%FAILED%"=="0" echo All simulation testbenches returned PASS.
if not "%FAILED%"=="0" echo FAILURE: at least one testbench failed; see sim\out\*.log
exit /b %FAILED%
:run
set "NAME=%~1"
iverilog -g2005 -Wall -s %NAME% -o sim\out\%NAME%.vvp -f sim\all_sources.f tb\%NAME%.v > sim\out\%NAME%.compile.log 2>&1
if errorlevel 1 (
 echo %NAME%: COMPILE FAILED. See sim\out\%NAME%.compile.log
 set "FAILED=1"
 exit /b 0
)
pushd sim\out
vvp -n "%NAME%.vvp" > "%NAME%.log" 2>&1
if errorlevel 1 set "FAILED=1"
findstr /C:"-> PASS" "%NAME%.log" >nul
if errorlevel 1 (
 echo %NAME%: FAIL - see sim\out\%NAME%.log
 set "FAILED=1"
) else (
 echo %NAME%: PASS
)
popd
exit /b 0
