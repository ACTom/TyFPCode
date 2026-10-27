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

    $unitCache = Join-Path $testRoot 'unit cache'
    $firstTarget = Join-Path $unitCache 'x86_64-win64/core'
    $secondTarget = Join-Path $unitCache 'x86_64-win64/release/core'
    New-Item -ItemType Directory -Force $firstTarget, $secondTarget | Out-Null
    foreach ($staleDirectory in $firstTarget, $secondTarget) {
        Set-Content -LiteralPath (Join-Path $staleDirectory 'tyfpcode.core.version.ppu') -Value 'stale'
        Set-Content -LiteralPath (Join-Path $staleDirectory 'tyfpcode.core.version.o') -Value 'stale'
        Set-Content -LiteralPath (Join-Path $staleDirectory 'tyfpcode_core.compiled') -Value 'stale'
        Set-Content -LiteralPath (Join-Path $staleDirectory 'tyfpcode.core.document.ppu') -Value 'keep'
    }

    $removed = @(Clear-TyFPCodeVersionUnitCache -UnitCacheDirectory $unitCache)
    Assert-Equal $removed.Count 6 'Every compiled version unit and package state file at any depth must be removed'
    Assert-Equal (Test-Path -LiteralPath (Join-Path $firstTarget 'tyfpcode.core.version.ppu')) $false 'The stale version unit must be gone'
    Assert-Equal (Test-Path -LiteralPath (Join-Path $secondTarget 'tyfpcode.core.version.o')) $false 'The stale version object at depth must be gone'
    Assert-Equal (Test-Path -LiteralPath (Join-Path $firstTarget 'tyfpcode_core.compiled')) $false 'The package state file must be gone, or lazbuild skips the rebuild'
    Assert-Equal (Test-Path -LiteralPath (Join-Path $firstTarget 'tyfpcode.core.document.ppu')) $true 'Unrelated units must survive'

    $absentCache = Join-Path $testRoot 'absent cache'
    Assert-Equal (@(Clear-TyFPCodeVersionUnitCache -UnitCacheDirectory $absentCache)).Count 0 'A missing unit cache is not an error'

    $configRepo = 'C:\checkout with spaces\TyFPCode'
    $savedConfigVariable = $env:TYFPCODE_LAZARUS_CONFIG
    try {
        Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo) (Join-Path $configRepo 'build/lazarus-config') 'Without the variable the configuration lives inside the checkout'

        $sharedConfig = 'D:\Conf with spaces\TyFPCode'
        $env:TYFPCODE_LAZARUS_CONFIG = $sharedConfig
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo) $sharedConfig 'The variable relocates the configuration and every compiled package with it'

        $env:TYFPCODE_LAZARUS_CONFIG = '   '
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo) (Join-Path $configRepo 'build/lazarus-config') 'A blank variable is treated as unset'

        Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
        $deepestFittingRepo = 'C:\' + ('r' * 96)
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $deepestFittingRepo).Length 120 'A configuration path of exactly 120 characters is accepted'
        $tooDeepRepo = 'C:\' + ('r' * 97)
        Assert-Throws { Get-TyFPCodeLazarusConfigPath -RepoRoot $tooDeepRepo } 'too deep for FPC'
        Assert-Throws { Get-TyFPCodeLazarusConfigPath -RepoRoot $tooDeepRepo } 'TYFPCODE_LAZARUS_CONFIG'

        $env:TYFPCODE_LAZARUS_CONFIG = 'D:\' + ('c' * 117)
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $tooDeepRepo).Length 120 'A short relocated configuration rescues a deep checkout'
        $env:TYFPCODE_LAZARUS_CONFIG = 'D:\' + ('c' * 118)
        Assert-Throws { Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo } 'too deep for FPC'
    }
    finally {
        if ($null -eq $savedConfigVariable) { Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue }
        else { $env:TYFPCODE_LAZARUS_CONFIG = $savedConfigVariable }
    }

    Write-Output 'test-build: all cases passed.'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force -LiteralPath $testRoot }
}
