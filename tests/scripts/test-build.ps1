$ErrorActionPreference = 'Stop'

function Assert-Equal {
    param($Actual, $Expected, [string]$Message)
    if ($Actual -ne $Expected) { throw "$Message. Expected '$Expected', got '$Actual'." }
}

function Assert-Throws {
    param([scriptblock]$Action, [string]$Contains)
    try { & $Action } catch {
        if ($_.Exception.Message -notlike "*$Contains*") { throw "Expected error containing '$Contains', got '$($_.Exception.Message)'." }
        return
    }
    throw "Expected error containing '$Contains'."
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$helperPath = Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1'
if (Test-Path -LiteralPath $helperPath) { . $helperPath }

$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tyfpcode build test " + [guid]::NewGuid())
try {
    $binDirectory = Join-Path $testRoot 'bin directory'
    $destinationDirectory = Join-Path $testRoot 'destination directory'
    New-Item -ItemType Directory -Force $binDirectory, $destinationDirectory | Out-Null
    Set-Content -LiteralPath (Join-Path $binDirectory 'tyfpcode-langworker.exe') -Value 'language worker one'
    Set-Content -LiteralPath (Join-Path $binDirectory 'tyfpcode-docworker.exe') -Value 'documentation worker one'

    $copied = @(Copy-TyFPCodeWorkerBinaries -BinDirectory $binDirectory -DestinationDirectory $destinationDirectory)
    Assert-Equal $copied.Count 2 'Both required worker binaries must be copied'
    Assert-Equal (Test-Path -LiteralPath (Join-Path $destinationDirectory 'tyfpcode-langworker.exe')) $true 'The language worker must arrive beside the test binary'
    Assert-Equal (Test-Path -LiteralPath (Join-Path $destinationDirectory 'tyfpcode-docworker.exe')) $true 'The documentation worker must arrive beside the test binary'

    $incompleteBin = Join-Path $testRoot 'incomplete bin'
    New-Item -ItemType Directory -Force $incompleteBin | Out-Null
    Set-Content -LiteralPath (Join-Path $incompleteBin 'tyfpcode-langworker.exe') -Value 'language worker one'
    Assert-Throws { Copy-TyFPCodeWorkerBinaries -BinDirectory $incompleteBin -DestinationDirectory $destinationDirectory } 'worker binary is missing'

    $staleDestination = Join-Path $testRoot 'stale destination'
    New-Item -ItemType Directory -Force $staleDestination | Out-Null
    Set-Content -LiteralPath (Join-Path $staleDestination 'tyfpcode-langworker.exe') -Value 'language worker zero'
    Set-Content -LiteralPath (Join-Path $staleDestination 'tyfpcode-docworker.exe') -Value 'documentation worker zero'
    Copy-TyFPCodeWorkerBinaries -BinDirectory $binDirectory -DestinationDirectory $staleDestination | Out-Null
    $refreshed = (Get-Content -Raw -LiteralPath (Join-Path $staleDestination 'tyfpcode-langworker.exe')).Trim()
    Assert-Equal $refreshed 'language worker one' 'A stale copy must be overwritten by the freshly built binary'

    $missingBin = Join-Path $testRoot 'absent bin'
    Assert-Throws { Copy-TyFPCodeWorkerBinaries -BinDirectory $missingBin -DestinationDirectory $destinationDirectory } 'worker binary is missing'

    Write-Output 'test-build: all cases passed.'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force -LiteralPath $testRoot }
}
