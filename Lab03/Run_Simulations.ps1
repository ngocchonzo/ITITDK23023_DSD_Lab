param([string[]]$Exercises = @('all'))

Set-Location -LiteralPath $PSScriptRoot
$runScript = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'run.sh') -Raw
$cases = @{}
foreach ($match in [regex]::Matches($runScript, '(?m)^\s*([A-G][0-9]+[a-z]?)\) F="([^"]+)"')) {
    $cases[$match.Groups[1].Value] = $match.Groups[2].Value
}
$cases['G1'] = 'src/design/G1_lab1_fixed.v testbench/tb/tb_G1.v'
if ($Exercises.Count -eq 1 -and $Exercises[0] -eq 'all') {
    $Exercises = @($cases.Keys | Sort-Object)
}
$output = Join-Path $PSScriptRoot 'simulation'
New-Item -ItemType Directory -Force -Path $output | Out-Null
$failures = @()
foreach ($name in $Exercises) {
    if (-not $cases.ContainsKey($name)) { throw "Unknown exercise: $name" }
    $files = $cases[$name] -split '\s+'
    $executable = Join-Path $output "$name.vvp"
    & iverilog -g2005 -o $executable @files
    if ($LASTEXITCODE -ne 0) {
        Write-Output "$name COMPILE FAIL"
        $failures += $name
        continue
    }
    Push-Location $output
    try {
        & vvp -n "$name.vvp" 2>&1 | Out-File -LiteralPath "$name.log" -Encoding utf8
        $code = $LASTEXITCODE
    } finally { Pop-Location }
    if ($code -ne 0) {
        Write-Output "$name SIMULATION FAIL"
        $failures += $name
    } else {
        Write-Output "$name COMPLETE"
    }
}
Write-Output "Completed $($Exercises.Count - $failures.Count)/$($Exercises.Count) without a tool error."
if ($failures.Count) { Write-Output "Failed: $($failures -join ', ')"; exit 1 }
