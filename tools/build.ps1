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
    $projectPath = Join-Path $repoRoot 'app/tyfpcode.lpi'
    if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) {
        throw "Build preflight failed: application project is missing: $projectPath"
    }

    $workerProjectPath = Join-Path $repoRoot 'worker/tyfpcode.langworker.lpi'
    if (-not (Test-Path -LiteralPath $workerProjectPath -PathType Leaf)) {
        throw "Build preflight failed: language worker project is missing: $workerProjectPath"
    }

    if (-not $SkipBootstrap) {
        & (Join-Path $repoRoot 'tools/bootstrap-dependencies.ps1') -LazBuild $LazBuild -PrimaryConfigPath (Join-Path $repoRoot 'build/lazarus-config')
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
    }

    $version = (& (Join-Path $repoRoot 'tools/prepare-version.ps1')).Trim()
    $logDirectory = Join-Path $repoRoot 'build/logs'
    New-Item -ItemType Directory -Force $logDirectory | Out-Null
    $logPath = Join-Path 'build/logs' ('build-{0}.log' -f $version)

    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode app/tyfpcode.lpi 2>&1 |
            Tee-Object -FilePath $logPath
        $buildExitCode = $LASTEXITCODE
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.langworker.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
    }
    finally {
        $ErrorActionPreference = $previousErrorAction
    }
    if ($null -eq $buildExitCode) {
        exit 1
    }
    exit $buildExitCode
}
finally {
    Pop-Location
}
