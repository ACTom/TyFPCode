[CmdletBinding()]
param(
    [string]$LazBuild = 'lazbuild.exe',
    [string]$BuildMode = 'Debug',
    [switch]$SkipBootstrap
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'lib/TyFPCode.Build.ps1')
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

    $docWorkerProjectPath = Join-Path $repoRoot 'worker/tyfpcode.docworker.lpi'
    if (-not (Test-Path -LiteralPath $docWorkerProjectPath -PathType Leaf)) {
        throw "Build preflight failed: documentation worker project is missing: $docWorkerProjectPath"
    }

    $designerHostProjectPath = Join-Path $repoRoot 'worker/tyfpcode.designerhost.lpi'
    if (-not (Test-Path -LiteralPath $designerHostProjectPath -PathType Leaf)) {
        throw "Build preflight failed: designer host project is missing: $designerHostProjectPath"
    }

    $debugAdapterProjectPath = Join-Path $repoRoot 'worker/tyfpcode.debugadapter.lpi'
    if (-not (Test-Path -LiteralPath $debugAdapterProjectPath -PathType Leaf)) {
        throw "Build preflight failed: debug adapter project is missing: $debugAdapterProjectPath"
    }

    $testAdapterProjectPath = Join-Path $repoRoot 'worker/tyfpcode.testadapter.lpi'
    if (-not (Test-Path -LiteralPath $testAdapterProjectPath -PathType Leaf)) {
        throw "Build preflight failed: test adapter project is missing: $testAdapterProjectPath"
    }

    $diagCollectorProjectPath = Join-Path $repoRoot 'worker/tyfpcode.diagcollector.lpi'
    if (-not (Test-Path -LiteralPath $diagCollectorProjectPath -PathType Leaf)) {
        throw "Build preflight failed: diagnostics collector project is missing: $diagCollectorProjectPath"
    }

    $extDemoProjectPath = Join-Path $repoRoot 'worker/tyfpcode.extdemo.lpi'
    if (-not (Test-Path -LiteralPath $extDemoProjectPath -PathType Leaf)) {
        throw "Build preflight failed: extension demo project is missing: $extDemoProjectPath"
    }

    $cliProjectPath = Join-Path $repoRoot 'worker/tyfpcode.cli.lpi'
    if (-not (Test-Path -LiteralPath $cliProjectPath -PathType Leaf)) {
        throw "Build preflight failed: cli project is missing: $cliProjectPath"
    }

    if (-not $SkipBootstrap) {
        & (Join-Path $repoRoot 'tools/bootstrap-dependencies.ps1') -LazBuild $LazBuild -PrimaryConfigPath (Join-Path $repoRoot 'build/lazarus-config')
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
    }

    $version = (& (Join-Path $repoRoot 'tools/prepare-version.ps1')).Trim()
    Clear-TyFPCodeVersionUnitCache -UnitCacheDirectory (Join-Path $repoRoot 'build/lib') | Out-Null
    $logDirectory = Join-Path $repoRoot 'build/logs'
    New-Item -ItemType Directory -Force $logDirectory | Out-Null
    $logPath = Join-Path 'build/logs' ('build-{0}.log' -f $version)

    $unitCacheDirectory = Join-Path $repoRoot 'build/lib'
    $isFirstBuild = -not (Test-Path -LiteralPath $unitCacheDirectory -PathType Container)

    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        if ($isFirstBuild) {
            Write-Output 'First build in this checkout: rebuilding every required package once.'
            & $LazBuild --pcp=build/lazarus-config -B --bm=$BuildMode app/tyfpcode.lpi 2>&1 |
                Tee-Object -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
            if ($buildExitCode -ne 0) {
                exit $buildExitCode
            }
        }

        & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode packages/tyfpcode_core.lpk 2>&1 |
            Tee-Object -Append:$isFirstBuild -FilePath $logPath
        $buildExitCode = $LASTEXITCODE
        foreach ($packageName in 'tyfpcode_app', 'tyfpcode_ui') {
            if ($buildExitCode -eq 0) {
                & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode ('packages/' + $packageName + '.lpk') 2>&1 |
                    Tee-Object -Append -FilePath $logPath
                $buildExitCode = $LASTEXITCODE
            }
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode app/tyfpcode.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.langworker.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.docworker.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.designerhost.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.debugadapter.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.testadapter.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.diagcollector.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.extdemo.lpi 2>&1 |
                Tee-Object -Append -FilePath $logPath
            $buildExitCode = $LASTEXITCODE
        }
        if ($buildExitCode -eq 0) {
            & $LazBuild --pcp=build/lazarus-config --bm=$BuildMode worker/tyfpcode.cli.lpi 2>&1 |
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
    if ($buildExitCode -eq 0) {
        Copy-TyFPCodeWorkerBinaries -BinDirectory (Join-Path $repoRoot 'build/bin') -DestinationDirectory (Join-Path $repoRoot 'tests') | Out-Null
    }
    exit $buildExitCode
}
finally {
    Pop-Location
}
