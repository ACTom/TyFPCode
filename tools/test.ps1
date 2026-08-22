[CmdletBinding()]
param(
    [string]$LazBuild = 'lazbuild.exe',
    [string]$BuildMode = 'Debug',
    [switch]$SkipBootstrap
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $repoRoot
try {
    $projectPath = Join-Path $repoRoot 'tests/tyfpcode.tests.lpi'
    if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
        throw "Test preflight failed: test project is missing: $projectPath"
    }

    if (-not $SkipBootstrap) {
        & (Join-Path $repoRoot 'tools/bootstrap-dependencies.ps1') -LazBuild $LazBuild -PrimaryConfigPath (Join-Path $repoRoot 'build/lazarus-config')
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
    }

    & (Join-Path $repoRoot 'tools/prepare-version.ps1') | Out-Null
    & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode tests/tyfpcode.tests.lpi
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    $testExecutable = Join-Path $repoRoot 'tests/tyfpcode.tests.exe'
    if (-not (Test-Path -LiteralPath $testExecutable -PathType Leaf)) {
        throw "Test preflight failed: compiled test executable is missing: $testExecutable"
    }
    & $testExecutable --all --format=plain
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
