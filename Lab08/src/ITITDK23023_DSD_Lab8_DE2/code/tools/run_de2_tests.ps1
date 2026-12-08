param(
    [string]$Iverilog = 'iverilog',
    [string]$Vvp = 'vvp'
)
$ErrorActionPreference = 'Stop'
$codeRoot = Split-Path -Parent $PSScriptRoot
$results = Join-Path $codeRoot 'de2_test_results'
New-Item -ItemType Directory -Force -Path $results | Out-Null
$compiler = (Get-Command $Iverilog -ErrorAction Stop).Source
$runtime = (Get-Command $Vvp -ErrorAction Stop).Source
$toolLibrary = Join-Path (Split-Path -Parent (Split-Path -Parent $compiler)) 'lib\ivl'
$baseArgs = @()
if (Test-Path -LiteralPath $toolLibrary) { $baseArgs = @('-B', $toolLibrary) }
$vvpArgs = @()
if (Test-Path -LiteralPath $toolLibrary) { $vvpArgs = @('-M', $toolLibrary) }
$unitTests = @('tb_flops','tb_mux','tb_extend','tb_alu','tb_regfile','tb_mem','tb_decoders','tb_controller','tb_hazard')
$allTests = $unitTests + @('tb_demos','tb_board','testbench','tb_top_de2')
$summary = @()
Push-Location -LiteralPath $codeRoot
try {
    New-Item -ItemType Directory -Force -Path 'logs' | Out-Null
    foreach ($test in $allTests) {
        $exe = "de2_test_results/$test"
        $args = $baseArgs + @('-g2005','-Wall','-s',$test,'-o',$exe)
        if ($test -in @('tb_demos','tb_board','tb_top_de2')) {
            $args += @('-f','tb/de2_sources.f')
        } else {
            $args += @(Get-ChildItem -LiteralPath 'src' -Filter '*.v' | ForEach-Object { 'src/' + $_.Name })
        }
        $args += "tb/$test.v"
        $compileOutput = & $compiler @args 2>&1
        $compileExit = $LASTEXITCODE
        $compileOutput | Set-Content -LiteralPath (Join-Path $results "$test.compile.log") -Encoding utf8
        if ($compileExit -ne 0) { throw "Compile failed: $test. See de2_test_results." }
        $runOutput = & $runtime @vvpArgs $exe 2>&1
        $runExit = $LASTEXITCODE
        $runOutput | Set-Content -LiteralPath (Join-Path $results "$test.log") -Encoding utf8
        $text = $runOutput -join "`n"
        $pass = ($runExit -eq 0 -and $text -notmatch '(?m)^FAIL|^ERROR' -and ($text -match '(?m)^PASS' -or ($test -eq 'testbench' -and $text -match 'Simulation succeeded')))
        $summary += [pscustomobject]@{ test=$test; passed=$pass; compile_exit=$compileExit; simulation_exit=$runExit }
        Write-Output ((@{ $true='PASS'; $false='FAIL' }[$pass]) + " $test")
        if (-not $pass) { throw "Simulation failed: $test. See de2_test_results." }
    }
} finally {
    $summary | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $results 'summary.json') -Encoding utf8
    Pop-Location
}
Write-Output "All $($summary.Count) DE2/core tests passed. Logs: de2_test_results/"
