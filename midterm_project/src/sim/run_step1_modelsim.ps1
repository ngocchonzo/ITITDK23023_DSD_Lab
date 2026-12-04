param(
    [string]$ModelSimBin = '',
    [string]$BuildDirectory = (Join-Path ([IO.Path]::GetTempPath()) ('t5-step1-' + [guid]::NewGuid().ToString('N')))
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
Copy-Item -LiteralPath (Join-Path $repoRoot 'rtl/timer32.v') -Destination $buildRoot
Copy-Item -LiteralPath (Join-Path $repoRoot 'tb/tb_step1_timer.v') -Destination $buildRoot
Copy-Item -LiteralPath (Join-Path $repoRoot 'tb/tb_step1_timer_extra.v') -Destination $buildRoot
Push-Location -LiteralPath $buildRoot
try {
    & (Join-Path $ModelSimBin 'vlib.exe') work
    if ($LASTEXITCODE -ne 0) { throw 'vlib failed.' }
    & (Join-Path $ModelSimBin 'vlog.exe') -sv timer32.v tb_step1_timer.v tb_step1_timer_extra.v
    if ($LASTEXITCODE -ne 0) { throw 'vlog failed.' }
    foreach ($case in @(
        @{ Top = 'tb_step1_timer'; Log = 'step1.log'; Pass = '*** STEP 1 PASS ***' },
        @{ Top = 'tb_step1_timer_extra'; Log = 'step1_extra.log'; Pass = '*** STEP 1 EXTRA PASS ***' }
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
    Write-Output ('Both Step 1 tests passed. Results: ' + $buildRoot)
} finally { Pop-Location }
