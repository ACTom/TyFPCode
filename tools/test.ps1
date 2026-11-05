[CmdletBinding()]
param(
    [string]$LazBuild = 'lazbuild.exe',
    [string]$BuildMode = 'Debug',
    [switch]$SkipBootstrap
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'lib/TyFPCode.Build.ps1')
$lazarusConfigPath = Get-TyFPCodeLazarusConfigPath -RepoRoot $repoRoot
Push-Location $repoRoot
try {
    $projectPath = Join-Path $repoRoot 'tests/tyfpcode.tests.lpi'
    if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
        throw "Test preflight failed: test project is missing: $projectPath"
    }

    $versionIncludePath = Join-Path $repoRoot 'build/generated/tyfpcode.version.inc'
    if (-not (Test-Path -LiteralPath $versionIncludePath -PathType Leaf)) {
        throw "Test preflight failed: the version include is missing: $versionIncludePath. Run tools/build.ps1 or tools/prepare-version.ps1 once; the suite compiles app/ui/tyfpcode.mainform.pas, which reaches tyfpcode.core.version."
    }

    $workerBinDirectory = Join-Path $repoRoot 'build/bin'
    foreach ($workerName in (Get-TyFPCodeRequiredWorkerBinaryName)) {
        $workerBinaryPath = Join-Path $workerBinDirectory $workerName
        if (-not (Test-Path -LiteralPath $workerBinaryPath -PathType Leaf)) {
            throw "Test preflight failed: a worker binary is missing: $workerBinaryPath. Run tools/build.ps1 once; the suite drives TMainForm, which resolves its workers beside the running executable."
        }
    }

    if (-not $SkipBootstrap) {
        & (Join-Path $repoRoot 'tools/bootstrap-dependencies.ps1') -LazBuild $LazBuild -PrimaryConfigPath $lazarusConfigPath
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
    }

    & $LazBuild "--pcp=$lazarusConfigPath" --bm=$BuildMode tests/tyfpcode.tests.lpi
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    $testExecutable = Join-Path $repoRoot 'tests/tyfpcode.tests.exe'
    if (-not (Test-Path -LiteralPath $testExecutable -PathType Leaf)) {
        throw "Test preflight failed: compiled test executable is missing: $testExecutable"
    }
    Copy-TyFPCodeWorkerBinaries -BinDirectory $workerBinDirectory -DestinationDirectory (Split-Path -Parent $testExecutable) | Out-Null
    & $testExecutable --all --format=plain
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
