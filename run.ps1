# Run from a Windows x64 PowerShell session with the two toolchains configured.
param(
    [ValidateRange(1,100)][int]$Trials = 1,
    [ValidateRange(0,1000)][int]$Warm = 0,
    [ValidateRange(0,1000)][int]$Cold = 0,
    [ValidateRange(0,1000)][int]$Slots = 0,
    [ValidateRange(1,16)][int]$Jobs = 2
)
$ErrorActionPreference = 'Stop'
function Test-ExitCode([string]$Stage) {
    if ($LASTEXITCODE -ne 0) { throw "$Stage exited with code $LASTEXITCODE" }
}
if (($Warm -eq 1) -or ($Cold -eq 1) -or ($Slots -eq 1)) { throw 'Use zero or at least two samples per optional run.' }
$originalPath = $env:PATH
$priorPin = $env:TETRACRED_SIGNER_SHA256
Push-Location -LiteralPath $PSScriptRoot
try {
    foreach ($var in 'TETRACRED_UCRT','TETRACRED_SAGE') {
        if (![Environment]::GetEnvironmentVariable($var)) { throw "Set $var first. See README.md." }
    }
    $bash = Join-Path $env:TETRACRED_SAGE 'bin\bash.exe'
    $pq = $env:TETRACRED_PQ
    if (!$pq) { $pq = Join-Path $PSScriptRoot 'vendor\pqcrypto-site' }
    python -B tools/check_data.py
    Test-ExitCode 'Data check'
    python -B -m unittest discover -s source/tests
    Test-ExitCode 'Unit tests'
    $pin = python -B tools/build_signer.py
    Test-ExitCode 'Signer build'
    if ($pin -notmatch '^[a-f0-9]{64}$') { throw 'Missing signer digest' }
    $env:TETRACRED_SIGNER_SHA256 = $pin
    $env:PATH = "$env:TETRACRED_SAGE\bin;$originalPath"
    & $bash -c "export PATH=/usr/bin:/bin; cmake -S native/degree64-ours146 -B build/show -DCMAKE_BUILD_TYPE=Release && cmake --build build/show --target ours146_product3 ours146_product3_bench ours146_slot_scaling ours146_poly_mul_check -j $Jobs"
    Test-ExitCode 'SHOW build'
    $env:PATH = $originalPath
    $run = 'build/run-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
    python -B tools/run_ccs_full_flow_benchmark.py --v54-root . --bash $bash --binary build/show/ours146_product3.exe --params native/degree64-ours146/include/params.h --vendor $pq --trials $Trials --warm-trials $Warm --cold-trials $Cold --slot-trials $Slots --output $run
    Test-ExitCode 'Lifecycle'
    python -B tools/check_proof.py $run
    Test-ExitCode 'Proof checks'
    Write-Output "Results in $run"
} finally {
    $env:PATH = $originalPath
    $env:TETRACRED_SIGNER_SHA256 = $priorPin
    Pop-Location
}
