[CmdletBinding()]
param(
    [string]$LazBuild = 'lazbuild.exe',
    [ValidateSet('Debug', 'Release')]
    [string]$BuildMode = 'Debug'
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'lib/TyFPCode.Build.ps1')
Assert-TyFPCodeCheckoutDepth -RepoRoot $repoRoot
$lazarusConfigPath = Get-TyFPCodeLazarusConfigPath -RepoRoot $repoRoot
Push-Location $repoRoot
try {
    $projectPath = Join-Path $repoRoot 'tests/tyfpcode.tests.lpi'
    if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
        throw "Test preflight failed: test project is missing: $projectPath"
    }
    Register-TyFPCodePinnedDependencies -LazBuild $LazBuild -RepoRoot $repoRoot -ConfigPath $lazarusConfigPath

    $binDirectory = Join-Path $repoRoot (Join-Path 'build' (Join-Path $BuildMode 'bin'))
    foreach ($relativeProject in (Get-TyFPCodeApplicationProject)) {
        $binaryName = ([System.IO.Path]::GetFileNameWithoutExtension($relativeProject)) -replace '^tyfpcode\.', 'tyfpcode-'
        $binaryPath = Join-Path $binDirectory "$binaryName.exe"
        if (-not (Test-Path -LiteralPath $binaryPath -PathType Leaf)) {
            throw "Test preflight failed: a binary is missing: $binaryPath. Run tools/build.ps1 -BuildMode $BuildMode once; the suite drives TMainForm, which resolves its workers beside the running executable."
        }
    }

    & $LazBuild "--pcp=$lazarusConfigPath" "--bm=$BuildMode" tests/tyfpcode.tests.lpi
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }

    $testExecutable = Join-Path $binDirectory 'tyfpcode.tests.exe'
    if (-not (Test-Path -LiteralPath $testExecutable -PathType Leaf)) {
        throw "Test preflight failed: compiled test executable is missing: $testExecutable"
    }
    & $testExecutable --all --format=plain
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
