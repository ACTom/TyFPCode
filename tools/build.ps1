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
    foreach ($relativeProject in (Get-TyFPCodeApplicationProject)) {
        if (-not (Test-Path -LiteralPath (Join-Path $repoRoot $relativeProject) -PathType Leaf)) {
            throw "Build preflight failed: a project is missing: $relativeProject"
        }
    }
    Register-TyFPCodePinnedDependencies -LazBuild $LazBuild -RepoRoot $repoRoot -ConfigPath $lazarusConfigPath

    $version = Get-TyFPCodeProjectVersion -ProjectPath (Join-Path $repoRoot 'app/tyfpcode.lpi')
    $gitRevision = Get-TyFPCodeGitRevision -RepoRoot $repoRoot
    $dependencyFingerprint = Get-TyFPCodeDependencyFingerprint -RepoRoot $repoRoot
    $env:TYFPCODE_GIT_REVISION = $gitRevision
    $env:TYFPCODE_DEPENDENCY_FINGERPRINT = $dependencyFingerprint

    $modeDirectory = Join-Path $repoRoot (Join-Path 'build' $BuildMode)
    New-Item -ItemType Directory -Force $modeDirectory | Out-Null
    $stampPath = Join-Path $modeDirectory 'stamp.txt'
    $stampText = "$version $gitRevision $dependencyFingerprint"
    $previousStamp = ''
    if (Test-Path -LiteralPath $stampPath -PathType Leaf) {
        $previousStamp = (Get-Content -Raw -LiteralPath $stampPath).Trim()
    }
    if ($previousStamp -ne $stampText) {
        Clear-TyFPCodeVersionUnitCache -UnitCacheDirectory (Join-Path $modeDirectory 'packages') | Out-Null
    }

    $logDirectory = Join-Path $repoRoot 'build/logs'
    New-Item -ItemType Directory -Force $logDirectory | Out-Null
    $logPath = Join-Path $logDirectory ('build-{0}-{1}.log' -f $version, $BuildMode)
    if (Test-Path -LiteralPath $logPath -PathType Leaf) {
        Remove-Item -Force -LiteralPath $logPath
    }

    $buildExitCode = 0
    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        foreach ($relativeProject in (Get-TyFPCodeApplicationProject)) {
            & $LazBuild "--pcp=$lazarusConfigPath" "--bm=$BuildMode" $relativeProject 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
            if ($buildExitCode -ne 0) {
                break
            }
        }
    }
    finally {
        $ErrorActionPreference = $previousErrorAction
    }
    if ($null -eq $buildExitCode) {
        exit 1
    }
    if ($buildExitCode -eq 0) {
        [System.IO.File]::WriteAllText($stampPath, $stampText)
    }
    exit $buildExitCode
}
finally {
    Pop-Location
}
