param(
    [string]$ModelSimBin = '',
    [string]$BuildDirectory = (Join-Path ([IO.Path]::GetTempPath()) ('t5-step2-' + [guid]::NewGuid().ToString('N')))
)
$ErrorActionPreference = 'Stop'
if (!$ModelSimBin) {
    $compiler = Get-Command vlog.exe -ErrorAction Stop
    $ModelSimBin = Split-Path -Parent $compiler.Source
}
$repoRoot = Split-Path -Parent $PSScriptRoot
$buildRoot = [IO.Path]::GetFullPath($BuildDirectory)
if ($buildRoot -match '[^\x00-\x7f]') { throw 'Use an ASCII-only build directory for older ModelSim versions.' }
if (Test-Path -LiteralPath $buildRoot) { throw 'BuildDirectory must be a new directory, to preserve previous results.' }
New-Item -ItemType Directory -Path $buildRoot | Out-Null
foreach ($file in @('rtl/pwm4.v', 'tb/tb_step2_pwm.v', 'tb/tb_step2_pwm_extra.v')) {
    Copy-Item -LiteralPath (Join-Path $repoRoot $file) -Destination $buildRoot
}
Push-Location -LiteralPath $buildRoot
try {
    & (Join-Path $ModelSimBin 'vlib.exe') work
    if ($LASTEXITCODE -ne 0) { throw 'vlib failed.' }
    & (Join-Path $ModelSimBin 'vlog.exe') -sv pwm4.v tb_step2_pwm.v tb_step2_pwm_extra.v
    if ($LASTEXITCODE -ne 0) { throw 'vlog failed.' }
    foreach ($case in @(
        @{ Top = 'tb_step2_pwm'; Log = 'step2.log'; Pass = '*** STEP 2 PASS ***' },
        @{ Top = 'tb_step2_pwm_extra'; Log = 'step2_extra.log'; Pass = '*** STEP 2 EXTRA PASS ***' }
    )) {
        & (Join-Path $ModelSimBin 'vsim.exe') -c -onfinish exit -l $case.Log -wlf ($case.Top + '.wlf') ('work.' + $case.Top) -do 'run -all; quit -f'
        if ($LASTEXITCODE -ne 0) { throw ('vsim failed: ' + $case.Top) }
        $logPath = Join-Path $buildRoot $case.Log
        if (!(Test-Path -LiteralPath $logPath)) { throw ('No simulation log: ' + $case.Top) }
        $logText = [IO.File]::ReadAllText($logPath)
        if (!$logText.Contains($case.Pass) -or $logText -match '\bFAIL\b|\*\* (Error|Fatal):') {
            throw ('Test failed or did not finish: ' + $case.Top + '. Inspect ' + $logPath)
        }
    }
    Write-Output ('Both Step 2 tests passed. Results: ' + $buildRoot)
} finally { Pop-Location }
