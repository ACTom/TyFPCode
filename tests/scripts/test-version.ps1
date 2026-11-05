$ErrorActionPreference = 'Stop'

function Assert-Equal {
    param($Actual, $Expected, [string]$Message)
    if ($Actual -ne $Expected) {
        throw "$Message. Expected '$Expected', got '$Actual'."
    }
}

function Assert-Throws {
    param([scriptblock]$Action, [string]$Contains)
    try {
        & $Action
    }
    catch {
        if ($_.Exception.Message -notlike "*$Contains*") {
            throw "Expected error containing '$Contains', got '$($_.Exception.Message)'."
        }
        return
    }
    throw "Expected error containing '$Contains'."
}

function Get-PowerShellHostPath {
    $hostPath = (Get-Process -Id $PID).Path
    if ([string]::IsNullOrWhiteSpace($hostPath)) {
        throw 'Unable to resolve the PowerShell host executable for entry-point fixtures.'
    }
    return $hostPath
}

function ConvertTo-ProcessArgumentString {
    param([Parameter(Mandatory)] [string[]]$Arguments)

    $quotedArguments = foreach ($argument in $Arguments) {
        if ($argument.Length -gt 0 -and $argument -notmatch '[\s"]') {
            $argument
        }
        else {
            $escapedQuotes = [regex]::Replace($argument, '(\\*)"', '$1$1\"')
            $escapedTrailingBackslashes = [regex]::Replace($escapedQuotes, '(\\+)$', '$1$1')
            '"' + $escapedTrailingBackslashes + '"'
        }
    }
    return ($quotedArguments -join ' ')
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$prepareVersion = Join-Path $repoRoot 'tools/prepare-version.ps1'
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tyfpcode version test " + [guid]::NewGuid().ToString('N').Substring(0, 8))

try {
    $configDirectory = Join-Path $testRoot 'config'
    $stateDirectory = Join-Path $testRoot '.state'
    $generatedDirectory = Join-Path $testRoot 'build/generated'
    New-Item -ItemType Directory -Force $configDirectory, $stateDirectory, $generatedDirectory | Out-Null

    $versionPath = Join-Path $configDirectory 'version.json'
    $counterPath = Join-Path $stateDirectory 'build-counter.json'
    $outputPath = Join-Path $generatedDirectory 'tyfpcode.version.inc'
    Set-Content -LiteralPath $versionPath -Encoding utf8 '{ "major": 0, "minor": 1, "patch": 0 }'
    Copy-Item -LiteralPath (Join-Path $repoRoot 'config/dependencies.lock.json') -Destination (Join-Path $configDirectory 'dependencies.lock.json')

    $atomicStateDirectory = Join-Path $testRoot 'atomic state'
    $atomicGeneratedDirectory = Join-Path $testRoot 'atomic build/generated'
    New-Item -ItemType Directory -Force $atomicStateDirectory, $atomicGeneratedDirectory | Out-Null
    $atomicCounterPath = Join-Path $atomicStateDirectory 'build-counter.json'
    $atomicOutputPath = Join-Path $atomicGeneratedDirectory 'tyfpcode.version.inc'

    $createdVersion = (& $prepareVersion -VersionPath $versionPath -CounterPath $atomicCounterPath -OutputPath $atomicOutputPath).Trim()
    Assert-Equal $createdVersion '0.1.0.1' 'Allocation must succeed when no counter file exists yet'
    if (-not (Test-Path -LiteralPath $atomicCounterPath -PathType Leaf)) {
        throw 'Atomic write must create the build counter when the destination is absent.'
    }
    if (-not (Test-Path -LiteralPath $atomicOutputPath -PathType Leaf)) {
        throw 'Atomic write must create the version include when the destination is absent.'
    }
    $createdCounter = Get-Content -Raw -LiteralPath $atomicCounterPath | ConvertFrom-Json
    Assert-Equal $createdCounter.build 1 'Created counter must record the allocated Build'
    $createdStateTemporaries = @(Get-ChildItem -LiteralPath $atomicStateDirectory -File -Filter '*.tmp')
    Assert-Equal $createdStateTemporaries.Count 0 'Creating the counter must leave no temporary sibling'
    $createdGeneratedTemporaries = @(Get-ChildItem -LiteralPath $atomicGeneratedDirectory -File -Filter '*.tmp')
    Assert-Equal $createdGeneratedTemporaries.Count 0 'Creating the include must leave no temporary sibling'

    $overwrittenVersion = (& $prepareVersion -VersionPath $versionPath -CounterPath $atomicCounterPath -OutputPath $atomicOutputPath).Trim()
    Assert-Equal $overwrittenVersion '0.1.0.2' 'Allocation must succeed when the counter file already exists'
    $overwrittenCounter = Get-Content -Raw -LiteralPath $atomicCounterPath | ConvertFrom-Json
    Assert-Equal $overwrittenCounter.build 2 'Overwritten counter must record the incremented Build'
    $overwrittenInclude = Get-Content -Raw -LiteralPath $atomicOutputPath
    if ($overwrittenInclude -notmatch 'TyFPCodeVersionBuild = 2;') {
        throw 'Atomic write must replace the version include contents on overwrite.'
    }
    if ($overwrittenInclude -match 'TyFPCodeVersionBuild = 1;') {
        throw 'Atomic write must not retain the superseded version include contents.'
    }
    $overwrittenStateTemporaries = @(Get-ChildItem -LiteralPath $atomicStateDirectory -File -Filter '*.tmp')
    Assert-Equal $overwrittenStateTemporaries.Count 0 'Overwriting the counter must leave no temporary sibling'
    $overwrittenGeneratedTemporaries = @(Get-ChildItem -LiteralPath $atomicGeneratedDirectory -File -Filter '*.tmp')
    Assert-Equal $overwrittenGeneratedTemporaries.Count 0 'Overwriting the include must leave no temporary sibling'

    $first = (& $prepareVersion -VersionPath $versionPath -CounterPath $counterPath -OutputPath $outputPath).Trim()
    Assert-Equal $first '0.1.0.1' 'First allocation must start at Build 1'

    $second = (& $prepareVersion -VersionPath $versionPath -CounterPath $counterPath -OutputPath $outputPath).Trim()
    Assert-Equal $second '0.1.0.2' 'Second allocation must increment Build'

    Set-Content -LiteralPath $versionPath -Encoding utf8 '{ "major": 0, "minor": 1, "patch": 1 }'
    $reset = (& $prepareVersion -VersionPath $versionPath -CounterPath $counterPath -OutputPath $outputPath).Trim()
    Assert-Equal $reset '0.1.1.1' 'Changing the three-field version must reset Build'

    $counter = Get-Content -Raw -LiteralPath $counterPath | ConvertFrom-Json
    Assert-Equal $counter.major 0 'Counter must record major'
    Assert-Equal $counter.minor 1 'Counter must record minor'
    Assert-Equal $counter.patch 1 'Counter must record patch'
    Assert-Equal $counter.build 1 'Counter must record reset Build'

    $include = Get-Content -Raw -LiteralPath $outputPath
    if ($include -notmatch "TyFPCodeVersion = '0.1.1.1';") {
        throw 'Generated include must contain the allocated four-field version.'
    }
    if ($include -notmatch "TyFPCodeGitRevision = 'unknown';") {
        throw 'Generated include must deterministically record an unavailable Git revision.'
    }
    if ($include -notmatch "TyFPCodeDependencyFingerprint = '[0-9a-f]{64}';") {
        throw 'Generated include must record a SHA-256 dependency fingerprint.'
    }

    $coreDirectory = Join-Path $testRoot 'core'
    New-Item -ItemType Directory -Force $coreDirectory | Out-Null
    Copy-Item -LiteralPath (Join-Path $repoRoot 'src/core/tyfpcode.core.version.pas') -Destination (Join-Path $coreDirectory 'tyfpcode.core.version.pas')
    Copy-Item -LiteralPath $outputPath -Destination (Join-Path $coreDirectory 'tyfpcode.version.inc')
    $versionProgram = Join-Path $testRoot 'print-version.pas'
    Set-Content -LiteralPath $versionProgram -Encoding utf8 @('program printversion;', 'uses tyfpcode.core.version;', 'begin', '  WriteLn(TyFPCodeFullVersion);', 'end.')
    $binaryDirectory = Join-Path $testRoot 'bin'
    New-Item -ItemType Directory -Force $binaryDirectory | Out-Null
    & fpc "-Fu$coreDirectory" "-FE$binaryDirectory" $versionProgram | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw 'TyFPCodeFullVersion test program must compile.'
    }
    $fullVersion = (& (Join-Path $binaryDirectory 'print-version.exe')).Trim()
    $fingerprint = (Get-FileHash -LiteralPath (Join-Path $configDirectory 'dependencies.lock.json') -Algorithm SHA256).Hash.ToLowerInvariant()
    Assert-Equal $fullVersion "0.1.1.1 (git unknown; dependencies $fingerprint)" 'TyFPCodeFullVersion must begin with the four-field version and retain provenance'
    $entryRoot = Join-Path $testRoot 'test-entrypoint'
    $productCounterPath = Join-Path $entryRoot '.state/build-counter.json'
    $productIncludePath = Join-Path $entryRoot 'build/generated/tyfpcode.version.inc'
    if ((Test-Path -LiteralPath $productCounterPath) -or (Test-Path -LiteralPath $productIncludePath)) {
        throw 'Test entry-point isolation fixture requires no existing product version artifacts.'
    }
    $entryConfig = Join-Path $entryRoot 'config'
    $entryTools = Join-Path $entryRoot 'tools'
    $entryTests = Join-Path $entryRoot 'tests'
    $entryGenerated = Join-Path $entryRoot 'build/generated'
    $entryToolsLib = Join-Path $entryTools 'lib'
    $entryBin = Join-Path $entryRoot 'build/bin'
    New-Item -ItemType Directory -Force $entryConfig, $entryTools, $entryToolsLib, $entryTests, $entryGenerated, $entryBin | Out-Null
    Set-Content -LiteralPath (Join-Path $entryBin 'tyfpcode-langworker.exe') -Value 'language worker fixture'
    Set-Content -LiteralPath (Join-Path $entryBin 'tyfpcode-docworker.exe') -Value 'documentation worker fixture'
    Copy-Item -LiteralPath $versionPath -Destination (Join-Path $entryConfig 'version.json')
    Copy-Item -LiteralPath (Join-Path $configDirectory 'dependencies.lock.json') -Destination (Join-Path $entryConfig 'dependencies.lock.json')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1') -Destination (Join-Path $entryToolsLib 'TyFPCode.Build.ps1')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/test.ps1') -Destination (Join-Path $entryTools 'test.ps1')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/prepare-version.ps1') -Destination (Join-Path $entryTools 'prepare-version.ps1')
    Set-Content -LiteralPath (Join-Path $entryTests 'tyfpcode.tests.lpi') -Encoding utf8 '<PROJECT/>'
    $runnerSource = Join-Path $entryTests 'tyfpcode.tests.pas'
    $runnerPath = Join-Path $entryTests 'tyfpcode.tests.exe'
    Set-Content -LiteralPath $runnerSource -Encoding utf8 @('program tyfpcodetests;', 'begin', 'end.')
    & fpc "-o$runnerPath" $runnerSource | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw 'Test entry-point runner fixture must compile.'
    }
    $powerShellHostPath = Get-PowerShellHostPath
    $entryStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $entryStartInfo.FileName = $powerShellHostPath
    $entryStartInfo.WorkingDirectory = $entryRoot
    $entryStartInfo.UseShellExecute = $false
    $entryStartInfo.Arguments = ConvertTo-ProcessArgumentString -Arguments @('-NoProfile', '-File', (Join-Path $entryTools 'test.ps1'), '-SkipBootstrap', '-LazBuild', $runnerPath)
    $missingIncludeProcess = [System.Diagnostics.Process]::Start($entryStartInfo)
    $missingIncludeProcess.WaitForExit()
    if ($missingIncludeProcess.ExitCode -eq 0) {
        throw 'Test entry point must refuse to run when the generated version include is absent.'
    }

    $preexistingIncludeText = "const" + [Environment]::NewLine + "  TyFPCodeVersion = '9.9.9.9';" + [Environment]::NewLine
    Set-Content -LiteralPath $productIncludePath -Encoding utf8 -Value $preexistingIncludeText -NoNewline
    $entryProcess = [System.Diagnostics.Process]::Start($entryStartInfo)
    $entryProcess.WaitForExit()
    Assert-Equal $entryProcess.ExitCode 0 'Test entry point must pass with fake LazBuild and runner fixtures'
    if (Test-Path -LiteralPath $productCounterPath) {
        throw 'Test entry point must not consume the default product build counter.'
    }
    Assert-Equal (Get-Content -Raw -LiteralPath $productIncludePath) $preexistingIncludeText 'Test entry point must leave the generated version include untouched'
    $buildRoot = Join-Path $testRoot 'build entrypoint'
    $buildConfig = Join-Path $buildRoot 'config'
    $buildTools = Join-Path $buildRoot 'tools'
    $buildApp = Join-Path $buildRoot 'app'
    $buildWorker = Join-Path $buildRoot 'worker'
    $buildBin = Join-Path $buildRoot 'bin'
    $buildToolsLib = Join-Path $buildTools 'lib'
    $buildOutputBin = Join-Path $buildRoot 'build/bin'
    New-Item -ItemType Directory -Force $buildConfig, $buildTools, $buildToolsLib, $buildApp, $buildWorker, $buildBin, $buildOutputBin | Out-Null
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1') -Destination (Join-Path $buildToolsLib 'TyFPCode.Build.ps1')
    Set-Content -LiteralPath (Join-Path $buildOutputBin 'tyfpcode-langworker.exe') -Value 'language worker fixture'
    Set-Content -LiteralPath (Join-Path $buildOutputBin 'tyfpcode-docworker.exe') -Value 'documentation worker fixture'
    Set-Content -LiteralPath (Join-Path $buildConfig 'version.json') -Encoding utf8 '{ "major": 0, "minor": 1, "patch": 0 }'
    Copy-Item -LiteralPath (Join-Path $configDirectory 'dependencies.lock.json') -Destination (Join-Path $buildConfig 'dependencies.lock.json')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/build.ps1') -Destination (Join-Path $buildTools 'build.ps1')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/prepare-version.ps1') -Destination (Join-Path $buildTools 'prepare-version.ps1')
    Set-Content -LiteralPath (Join-Path $buildApp 'tyfpcode.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.langworker.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.docworker.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.designerhost.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.debugadapter.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.testadapter.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.diagcollector.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.extdemo.lpi') -Encoding utf8 '<PROJECT/>'
    Set-Content -LiteralPath (Join-Path $buildWorker 'tyfpcode.cli.lpi') -Encoding utf8 '<PROJECT/>'
    $fakeLazBuildSource = Join-Path $buildBin 'fake-lazbuild.pas'
    $fakeLazBuild = Join-Path $buildBin 'fake lazbuild.exe'
    Set-Content -LiteralPath $fakeLazBuildSource -Encoding utf8 @('program fakelazbuild;', 'begin', '  WriteLn(''fake LazBuild output'');', 'end.')
    & fpc "-o$fakeLazBuild" $fakeLazBuildSource | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw 'Build entry-point fake LazBuild fixture must compile.'
    }
    $buildStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $buildStartInfo.FileName = $powerShellHostPath
    $buildStartInfo.WorkingDirectory = $buildRoot
    $buildStartInfo.UseShellExecute = $false
    $buildStartInfo.Arguments = ConvertTo-ProcessArgumentString -Arguments @('-NoProfile', '-File', (Join-Path $buildTools 'build.ps1'), '-SkipBootstrap', '-LazBuild', $fakeLazBuild)
    $buildProcess = [System.Diagnostics.Process]::Start($buildStartInfo)
    $buildProcess.WaitForExit()
    Assert-Equal $buildProcess.ExitCode 0 'Build entry point must reach fake LazBuild'
    $buildCounter = Get-Content -Raw -LiteralPath (Join-Path $buildRoot '.state/build-counter.json') | ConvertFrom-Json
    Assert-Equal $buildCounter.build 1 'First build fixture allocation must be Build 1'
    $buildLogPath = Join-Path $buildRoot 'build/logs/build-0.1.0.1.log'
    if (-not (Test-Path -LiteralPath $buildLogPath)) {
        throw 'Build entry point must create a versioned log for fake LazBuild output.'
    }
    $buildLog = Get-Content -Raw -LiteralPath $buildLogPath
    if ($buildLog -notmatch 'fake LazBuild output') {
        throw 'Build log must retain fake LazBuild standard output.'
    }
    $failingLazBuildSource = Join-Path $buildBin 'failing-lazbuild.pas'
    $failingLazBuild = Join-Path $buildBin 'failing lazbuild.exe'
    Set-Content -LiteralPath $failingLazBuildSource -Encoding utf8 @(
        'program failinglazbuild;',
        'begin',
        '  WriteLn(StdErr, ''fake LazBuild diagnostic on stderr'');',
        '  Halt(3);',
        'end.')
    & fpc "-o$failingLazBuild" $failingLazBuildSource | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw 'Build entry-point failing LazBuild fixture must compile.'
    }
    $failingStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $failingStartInfo.FileName = $powerShellHostPath
    $failingStartInfo.WorkingDirectory = $buildRoot
    $failingStartInfo.UseShellExecute = $false
    $failingStartInfo.Arguments = ConvertTo-ProcessArgumentString -Arguments @('-NoProfile', '-File', (Join-Path $buildTools 'build.ps1'), '-SkipBootstrap', '-LazBuild', $failingLazBuild)
    $failingProcess = [System.Diagnostics.Process]::Start($failingStartInfo)
    $failingProcess.WaitForExit()
    Assert-Equal $failingProcess.ExitCode 3 'Build entry point must propagate the failing LazBuild exit code'
    $failingLogPath = Join-Path $buildRoot 'build/logs/build-0.1.0.2.log'
    if (-not (Test-Path -LiteralPath $failingLogPath)) {
        throw 'Build entry point must create a versioned log for a failing LazBuild run.'
    }
    $failingLog = Get-Content -Raw -LiteralPath $failingLogPath
    if ($failingLog -notmatch 'fake LazBuild diagnostic on stderr') {
        throw 'Build log must retain failing LazBuild standard error.'
    }
    $temporarySiblings = @(Get-ChildItem -LiteralPath $stateDirectory -File -Filter 'build-counter.json.*.tmp') +
                         @(Get-ChildItem -LiteralPath $generatedDirectory -File -Filter 'tyfpcode.version.inc.*.tmp')
    Assert-Equal $temporarySiblings.Count 0 'Atomic allocation must not leave sibling temporary files'

    Set-Content -LiteralPath $versionPath -Encoding utf8 '{ "major": -1, "minor": 1, "patch": 1 }'
    Assert-Throws {
        & $prepareVersion -VersionPath $versionPath -CounterPath $counterPath -OutputPath $outputPath
    } 'nonnegative integer'
}
finally {
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -Recurse -Force -LiteralPath $testRoot
    }
}
