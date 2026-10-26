[CmdletBinding()]
param(
    [string]$LazBuild = 'lazbuild.exe',
    [string]$Fpc = 'fpc.exe',
    [string]$BuildMode = 'Debug',
    [switch]$SkipBootstrap
)

$ErrorActionPreference = 'Stop'

function Assert-TyFPCodeSmoke {
    param(
        [Parameter(Mandatory)] [bool]$Condition,
        [Parameter(Mandatory)] [string]$Message
    )

    if (-not $Condition) {
        throw "Smoke assertion failed: $Message"
    }
}

function Get-TyFPCodeRecordedTestCount {
    param(
        [Parameter(Mandatory)] [string]$ProgressPath
    )

    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $ProgressPath -PathType Leaf) -Message "the progress record is missing: $ProgressPath"
    $recordedCount = -1
    foreach ($progressLine in (Get-Content -LiteralPath $ProgressPath)) {
        if ($progressLine -match '^Test count: (\d+)$') {
            $recordedCount = [int]$Matches[1]
        }
    }
    Assert-TyFPCodeSmoke -Condition ($recordedCount -ge 0) -Message "the progress record carries no 'Test count: <n>' line: $ProgressPath"
    return $recordedCount
}

function Read-TyFPCodeTextFile {
    param(
        [Parameter(Mandatory)] [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return ''
    }
    $fileText = Get-Content -Raw -LiteralPath $Path
    if ($null -eq $fileText) {
        return ''
    }
    return $fileText
}

function Invoke-TyFPCodeFixtureCompile {
    param(
        [Parameter(Mandatory)] [string]$CompilerPath,
        [Parameter(Mandatory)] [string]$SourcePath,
        [Parameter(Mandatory)] [string]$ArtifactDirectory,
        [Parameter(Mandatory)] [string]$UnitDirectory
    )

    New-Item -ItemType Directory -Force $UnitDirectory | Out-Null
    $artifactArgument = '-FE' + $ArtifactDirectory.TrimEnd('\', '/')
    $unitArgument = '-FU' + $UnitDirectory.TrimEnd('\', '/')
    $compilerOutput = & $CompilerPath '-B' $artifactArgument $unitArgument $SourcePath
    $compilerExitCode = $LASTEXITCODE
    return [pscustomobject]@{
        ExitCode = $compilerExitCode
        Text = ($compilerOutput -join [Environment]::NewLine)
    }
}

function Invoke-TyFPCodeDetachedProcess {
    param(
        [Parameter(Mandatory)] [string]$FilePath,
        [Parameter(Mandatory)] [string]$WorkDirectory,
        [string[]]$Arguments = @()
    )

    $standardOutputPath = Join-Path $WorkDirectory ('stdout-{0}.txt' -f [guid]::NewGuid())
    $standardErrorPath = Join-Path $WorkDirectory ('stderr-{0}.txt' -f [guid]::NewGuid())
    if ($Arguments.Count -eq 0) {
        $childProcess = Start-Process -FilePath $FilePath -NoNewWindow -Wait -PassThru -RedirectStandardOutput $standardOutputPath -RedirectStandardError $standardErrorPath
    }
    else {
        $childProcess = Start-Process -FilePath $FilePath -ArgumentList $Arguments -NoNewWindow -Wait -PassThru -RedirectStandardOutput $standardOutputPath -RedirectStandardError $standardErrorPath
    }
    return [pscustomobject]@{
        ExitCode = $childProcess.ExitCode
        Text = (Read-TyFPCodeTextFile -Path $standardOutputPath)
        ErrorText = (Read-TyFPCodeTextFile -Path $standardErrorPath)
    }
}

function Invoke-TyFPCodeGitCommand {
    param(
        [Parameter(Mandatory)] [string]$GitExecutable,
        [Parameter(Mandatory)] [string]$RepositoryDirectory,
        [Parameter(Mandatory)] [string[]]$GitArguments
    )

    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $commandOutput = & $GitExecutable -C $RepositoryDirectory @GitArguments 2>&1
        $commandExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorAction
    }
    return [pscustomobject]@{
        ExitCode = $commandExitCode
        Text = ($commandOutput -join [Environment]::NewLine)
    }
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$smokeRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('tyfpcode smoke ' + [guid]::NewGuid())
New-Item -ItemType Directory -Force $smokeRoot | Out-Null
Push-Location $repoRoot
try {
    $progressPath = Join-Path $repoRoot 'docs/status/0.9.388-progress.md'
    $recordedTestCount = Get-TyFPCodeRecordedTestCount -ProgressPath $progressPath
    Write-Output "Smoke baseline: the recorded test count is $recordedTestCount."

    $declaredVersionPath = Join-Path $repoRoot 'config/version.json'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $declaredVersionPath -PathType Leaf) -Message "the declared version document is missing: $declaredVersionPath"
    $declaredVersion = Get-Content -Raw -LiteralPath $declaredVersionPath | ConvertFrom-Json
    $declaredLine = '{0}.{1}.{2}' -f $declaredVersion.major, $declaredVersion.minor, $declaredVersion.patch
    Write-Output "Smoke baseline: the declared source version line is $declaredLine."
    Assert-TyFPCodeSmoke -Condition ($declaredLine -eq '0.9.388') -Message "the declared source version line is $declaredLine, expected 0.9.388"

    $gitLookup = Get-Command 'git.exe' -ErrorAction SilentlyContinue
    $gitExecutablePath = $null
    if ($null -ne $gitLookup) {
        $gitExecutablePath = $gitLookup.Source
    }
    Assert-TyFPCodeSmoke -Condition (-not [string]::IsNullOrWhiteSpace($gitExecutablePath)) -Message 'Smoke git 0.4.0: git.exe was not found on PATH, so no fixture-repository suite can run'
    $gitVersionLines = & $gitExecutablePath --version
    $gitVersionExitCode = $LASTEXITCODE
    Assert-TyFPCodeSmoke -Condition ($gitVersionExitCode -eq 0) -Message "Smoke git 0.4.0: git.exe --version exited with code $gitVersionExitCode"
    $gitVersionText = ($gitVersionLines -join [Environment]::NewLine).Trim()
    Assert-TyFPCodeSmoke -Condition ($gitVersionText -match '^git version \d+\.\d+') -Message "Smoke git 0.4.0: git.exe reported no version: $gitVersionText"
    Write-Output "Smoke git: $gitVersionText."

    $powerShellHostPath = (Get-Process -Id $PID).Path
    Assert-TyFPCodeSmoke -Condition (-not [string]::IsNullOrWhiteSpace($powerShellHostPath)) -Message 'the PowerShell host executable could not be resolved for the tooling suites'

    if (-not $SkipBootstrap) {
        & (Join-Path $repoRoot 'tools/bootstrap-dependencies.ps1') -LazBuild $LazBuild -PrimaryConfigPath (Join-Path $repoRoot 'build/lazarus-config')
        $bootstrapExitCode = $LASTEXITCODE
        Assert-TyFPCodeSmoke -Condition ($bootstrapExitCode -eq 0) -Message "dependency bootstrap exited with code $bootstrapExitCode"
    }

    & (Join-Path $repoRoot 'tools/build.ps1') -LazBuild $LazBuild -BuildMode $BuildMode -SkipBootstrap
    $buildExitCode = $LASTEXITCODE
    Assert-TyFPCodeSmoke -Condition ($buildExitCode -eq 0) -Message "the application build exited with code $buildExitCode"

    $applicationPath = Join-Path $repoRoot 'build/bin/tyfpcode.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $applicationPath -PathType Leaf) -Message "the application binary is missing: $applicationPath"

    $versionIncludePath = Join-Path $repoRoot 'build/generated/tyfpcode.version.inc'
    $versionIncludeText = Read-TyFPCodeTextFile -Path $versionIncludePath
    Assert-TyFPCodeSmoke -Condition ($versionIncludeText -match "TyFPCodeVersion = '([^']+)';") -Message "the generated version include names no version: $versionIncludePath"
    $allocatedVersion = $Matches[1]
    Write-Output "Smoke build: the application build allocated $allocatedVersion."

    $testOutput = & (Join-Path $repoRoot 'tools/test.ps1') -LazBuild $LazBuild -BuildMode $BuildMode -SkipBootstrap
    $testExitCode = $LASTEXITCODE
    Write-Output $testOutput
    Assert-TyFPCodeSmoke -Condition ($testExitCode -eq 0) -Message "the FPCUnit suite exited with code $testExitCode"

    $testText = ($testOutput -join [Environment]::NewLine)
    Assert-TyFPCodeSmoke -Condition ($testText -match 'Number of run tests:\s+(\d+)') -Message 'the FPCUnit suite reported no test count'
    $reportedTestCount = [int]$Matches[1]
    Assert-TyFPCodeSmoke -Condition ($testText -match 'Number of errors:\s+(\d+)') -Message 'the FPCUnit suite reported no error count'
    $reportedErrorCount = [int]$Matches[1]
    Assert-TyFPCodeSmoke -Condition ($testText -match 'Number of failures:\s+(\d+)') -Message 'the FPCUnit suite reported no failure count'
    $reportedFailureCount = [int]$Matches[1]

    Assert-TyFPCodeSmoke -Condition ($reportedErrorCount -eq 0) -Message "the FPCUnit suite reported $reportedErrorCount errors"
    Assert-TyFPCodeSmoke -Condition ($reportedFailureCount -eq 0) -Message "the FPCUnit suite reported $reportedFailureCount failures"
    Assert-TyFPCodeSmoke -Condition ($reportedTestCount -ge $recordedTestCount) -Message "the FPCUnit suite ran $reportedTestCount tests, below the $recordedTestCount recorded in $progressPath; a shrinking suite means a unit stopped being registered"

    foreach ($toolingSuiteName in @('test-version.ps1', 'test-bootstrap.ps1')) {
        $toolingSuitePath = Join-Path (Join-Path $repoRoot 'tests/scripts') $toolingSuiteName
        Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $toolingSuitePath -PathType Leaf) -Message "the tooling suite is missing: $toolingSuitePath"
        $toolingResult = Invoke-TyFPCodeDetachedProcess -FilePath $powerShellHostPath -WorkDirectory $smokeRoot -Arguments @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $toolingSuitePath)
        if ($toolingResult.ExitCode -ne 0) {
            Write-Output $toolingResult.Text
            Write-Output $toolingResult.ErrorText
        }
        Assert-TyFPCodeSmoke -Condition ($toolingResult.ExitCode -eq 0) -Message "the tooling suite $toolingSuiteName exited with code $($toolingResult.ExitCode)"
        Write-Output "Smoke tooling: $toolingSuiteName passed."
    }

    $versionResult = Invoke-TyFPCodeDetachedProcess -FilePath $applicationPath -WorkDirectory $smokeRoot -Arguments @('--version')
    Assert-TyFPCodeSmoke -Condition ($versionResult.ExitCode -eq 0) -Message "--version exited with code $($versionResult.ExitCode)"
    $reportedVersionLine = $versionResult.Text.Trim()
    Assert-TyFPCodeSmoke -Condition ($reportedVersionLine -match '^(\d+)\.(\d+)\.(\d+)\.(\d+)(\s|$)') -Message "--version did not report four numeric fields: $reportedVersionLine"
    $reportedMajor = $Matches[1]
    $reportedMinor = $Matches[2]
    $reportedPatch = $Matches[3]
    $reportedBuild = $Matches[4]
    $reportedVersion = "$reportedMajor.$reportedMinor.$reportedPatch.$reportedBuild"
    Assert-TyFPCodeSmoke -Condition ("$reportedMajor.$reportedMinor.$reportedPatch" -eq $declaredLine) -Message "--version reported $reportedVersion, which is not on the $declaredLine line declared by config/version.json"
    Assert-TyFPCodeSmoke -Condition ($reportedVersion -eq $allocatedVersion) -Message "--version reported $reportedVersion but this run allocated $allocatedVersion"
    Write-Output "Smoke version: the delivered binary reports $reportedVersionLine"

    $userDataRoot = Join-Path $env:LOCALAPPDATA 'tyfpcode'
    $userDataBefore = @(if (Test-Path -LiteralPath $userDataRoot) { Get-ChildItem -LiteralPath $userDataRoot -Recurse -File | ForEach-Object { $_.FullName + '|' + $_.Length } } else { @() })
    $secondVersionResult = Invoke-TyFPCodeDetachedProcess -FilePath $applicationPath -WorkDirectory $smokeRoot -Arguments @('--version')
    Assert-TyFPCodeSmoke -Condition ($secondVersionResult.ExitCode -eq 0) -Message "--version exited with code $($secondVersionResult.ExitCode) on its second invocation"
    $userDataAfter = @(if (Test-Path -LiteralPath $userDataRoot) { Get-ChildItem -LiteralPath $userDataRoot -Recurse -File | ForEach-Object { $_.FullName + '|' + $_.Length } } else { @() })
    Assert-TyFPCodeSmoke -Condition (($userDataBefore -join ';') -eq ($userDataAfter -join ';')) -Message 'a --version invocation must not write user state'
    Write-Output 'Smoke bootstrap: --version writes no user state.'

    $noticeText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'NOTICE.md')
    foreach ($linkedWork in @('TyControls', 'ATSynEdit', 'BGRABitmap', 'EncConv', 'ATFlatControls')) {
        Assert-TyFPCodeSmoke -Condition ($noticeText -match [regex]::Escape($linkedWork)) -Message "the notice manifest does not cover $linkedWork"
    }
    $lockedNames = (Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'config/dependencies.lock.json') | ConvertFrom-Json).dependencies.PSObject.Properties.Name
    Assert-TyFPCodeSmoke -Condition ($lockedNames.Count -eq 5) -Message "the dependency lock names $($lockedNames.Count) works; the notice manifest covers 5"
    Write-Output 'Smoke licensing: the notice manifest still covers every locked work.'

    $workspaceRoot = Join-Path (Join-Path $env:LOCALAPPDATA 'tyfpcode') 'workspaces'
    $workspaceBefore = @(if (Test-Path -LiteralPath $workspaceRoot) { Get-ChildItem -LiteralPath $workspaceRoot -Recurse -File | ForEach-Object { $_.FullName + '|' + $_.Length } } else { @() })
    $thirdVersionResult = Invoke-TyFPCodeDetachedProcess -FilePath $applicationPath -WorkDirectory $smokeRoot -Arguments @('--version')
    Assert-TyFPCodeSmoke -Condition ($thirdVersionResult.ExitCode -eq 0) -Message "--version exited with code $($thirdVersionResult.ExitCode) on its third invocation"
    $workspaceAfter = @(if (Test-Path -LiteralPath $workspaceRoot) { Get-ChildItem -LiteralPath $workspaceRoot -Recurse -File | ForEach-Object { $_.FullName + '|' + $_.Length } } else { @() })
    Assert-TyFPCodeSmoke -Condition (($workspaceBefore -join ';') -eq ($workspaceAfter -join ';')) -Message 'a --version invocation must not write workspace state'
    Write-Output 'Smoke bootstrap: --version writes no workspace state.'

    $helloDirectory = Join-Path $smokeRoot 'hello source'
    New-Item -ItemType Directory -Force $helloDirectory | Out-Null
    $helloSourcePath = Join-Path $helloDirectory 'hello.lpr'
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tests/fixtures/hello/hello.lpr') -Destination $helloSourcePath
    $helloCompile = Invoke-TyFPCodeFixtureCompile -CompilerPath $Fpc -SourcePath $helloSourcePath -ArtifactDirectory $helloDirectory -UnitDirectory (Join-Path $helloDirectory 'lib')
    Assert-TyFPCodeSmoke -Condition ($helloCompile.ExitCode -eq 0) -Message "the hello fixture failed to compile with exit code $($helloCompile.ExitCode): $($helloCompile.Text)"
    $helloArtifactPath = Join-Path $helloDirectory 'hello.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $helloArtifactPath -PathType Leaf) -Message "the hello fixture produced no artifact: $helloArtifactPath"

    $helloRun = Invoke-TyFPCodeDetachedProcess -FilePath $helloArtifactPath -WorkDirectory $smokeRoot
    Assert-TyFPCodeSmoke -Condition ($helloRun.ExitCode -eq 0) -Message "the hello program exited with code $($helloRun.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($helloRun.Text -match 'TYFPCODE_HELLO') -Message "the hello program produced no output marker: $($helloRun.Text)"
    Write-Output ('Smoke run: the hello program printed ' + $helloRun.Text.Trim())

    $deployDirectory = Join-Path $smokeRoot 'deployed artifact'
    New-Item -ItemType Directory -Force $deployDirectory | Out-Null
    $deployedHelloPath = Join-Path $deployDirectory 'hello.exe'
    Copy-Item -LiteralPath $helloArtifactPath -Destination $deployedHelloPath
    $deployedHash = (Get-FileHash -LiteralPath $deployedHelloPath -Algorithm SHA256).Hash
    $sourceHash = (Get-FileHash -LiteralPath $helloArtifactPath -Algorithm SHA256).Hash
    Assert-TyFPCodeSmoke -Condition ($deployedHash -eq $sourceHash) -Message 'the local deploy copy is not byte-identical with its source'
    $deployedRun = Invoke-TyFPCodeDetachedProcess -FilePath $deployedHelloPath -WorkDirectory $smokeRoot
    Assert-TyFPCodeSmoke -Condition ($deployedRun.ExitCode -eq 0) -Message "the deployed program exited with code $($deployedRun.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($deployedRun.Text -match 'TYFPCODE_HELLO') -Message "the deployed program produced no output marker: $($deployedRun.Text)"
    Write-Output 'Smoke deploy: the local copy lands byte-identical and runs.'

    $brokenDirectory = Join-Path $smokeRoot 'broken source'
    New-Item -ItemType Directory -Force $brokenDirectory | Out-Null
    $brokenSourcePath = Join-Path $brokenDirectory 'broken.lpr'
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tests/fixtures/broken/broken.lpr') -Destination $brokenSourcePath
    $brokenCompile = Invoke-TyFPCodeFixtureCompile -CompilerPath $Fpc -SourcePath $brokenSourcePath -ArtifactDirectory $brokenDirectory -UnitDirectory (Join-Path $brokenDirectory 'lib')
    Assert-TyFPCodeSmoke -Condition ($brokenCompile.ExitCode -ne 0) -Message 'the broken fixture compiled, so it can carry no diagnostic'
    Assert-TyFPCodeSmoke -Condition ($brokenCompile.Text -match '(?m)^(\S+\.lpr)\((\d+),(\d+)\)\s+(Fatal|Error):\s*(.+)$') -Message "the broken fixture produced no located diagnostic: $($brokenCompile.Text)"
    $diagnosticFile = $Matches[1]
    $diagnosticLine = [int]$Matches[2]
    $diagnosticColumn = [int]$Matches[3]
    $diagnosticSeverity = $Matches[4]
    Assert-TyFPCodeSmoke -Condition ($diagnosticLine -gt 0) -Message "the broken diagnostic names line $diagnosticLine"
    Assert-TyFPCodeSmoke -Condition ($diagnosticColumn -gt 0) -Message "the broken diagnostic names column $diagnosticColumn"
    Write-Output "Smoke diagnostic: $diagnosticFile($diagnosticLine,$diagnosticColumn) $diagnosticSeverity"

    $gateRepoRoot = Join-Path $smokeRoot 'gate repository'
    New-Item -ItemType Directory -Force $gateRepoRoot | Out-Null
    $gateInit = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('init', '-b', 'main')
    Assert-TyFPCodeSmoke -Condition ($gateInit.ExitCode -eq 0) -Message "the gate repository failed to init: $($gateInit.Text)"
    foreach ($gateConfigPair in @(@('user.email', 'tyfpcode-gate@example.invalid'), @('user.name', 'TyFPCode Gate'), @('commit.gpgsign', 'false'), @('core.autocrlf', 'false'))) {
        $gateConfig = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('config', $gateConfigPair[0], $gateConfigPair[1])
        Assert-TyFPCodeSmoke -Condition ($gateConfig.ExitCode -eq 0) -Message "the gate repository failed to configure $($gateConfigPair[0]): $($gateConfig.Text)"
    }
    $gateNotesPath = Join-Path $gateRepoRoot 'notes.txt'
    $gateBaselineRows = @()
    for ($gateRow = 1; $gateRow -le 10; $gateRow++) {
        $gateBaselineRows += ('row ' + $gateRow)
    }
    [System.IO.File]::WriteAllText($gateNotesPath, (($gateBaselineRows -join "`n") + "`n"))
    $gateAdd = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('add', '-A')
    Assert-TyFPCodeSmoke -Condition ($gateAdd.ExitCode -eq 0) -Message "the gate repository failed to stage: $($gateAdd.Text)"
    $gateCommit = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('commit', '-m', 'gate baseline')
    Assert-TyFPCodeSmoke -Condition ($gateCommit.ExitCode -eq 0) -Message "the gate repository failed to commit: $($gateCommit.Text)"
    $gateClean = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('status', '--porcelain=v1', '-z')
    Assert-TyFPCodeSmoke -Condition ($gateClean.ExitCode -eq 0) -Message "the gate repository failed to report status: $($gateClean.Text)"
    Assert-TyFPCodeSmoke -Condition ([string]::IsNullOrWhiteSpace($gateClean.Text)) -Message "the gate repository is not clean after commit: $($gateClean.Text)"
    Add-Content -LiteralPath $gateNotesPath -Value 'row 11' -Encoding Ascii
    $gateDirty = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('status', '--porcelain=v1', '-z')
    Assert-TyFPCodeSmoke -Condition ($gateDirty.ExitCode -eq 0) -Message "the gate repository failed to report its external edit: $($gateDirty.Text)"
    Assert-TyFPCodeSmoke -Condition ($gateDirty.Text -match 'notes\.txt') -Message "the external edit is not detected: $($gateDirty.Text)"
    $gateDiff = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('diff', '--no-color', '--no-ext-diff')
    Assert-TyFPCodeSmoke -Condition ($gateDiff.ExitCode -eq 0) -Message "the gate repository failed to diff: $($gateDiff.Text)"
    Assert-TyFPCodeSmoke -Condition ($gateDiff.Text -match 'notes\.txt') -Message "the external edit has no diff hunk: $($gateDiff.Text)"
    $gateStage = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('add', '--', 'notes.txt')
    Assert-TyFPCodeSmoke -Condition ($gateStage.ExitCode -eq 0) -Message "the gate repository failed to stage its edit: $($gateStage.Text)"
    $gateCached = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('diff', '--cached', '--no-color', '--no-ext-diff')
    Assert-TyFPCodeSmoke -Condition ($gateCached.ExitCode -eq 0) -Message "the gate repository failed to diff its index: $($gateCached.Text)"
    Assert-TyFPCodeSmoke -Condition ($gateCached.Text -match '\+row 11') -Message "the staged hunk carries no added line: $($gateCached.Text)"
    $gateSecondCommit = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('commit', '-m', 'gate second')
    Assert-TyFPCodeSmoke -Condition ($gateSecondCommit.ExitCode -eq 0) -Message "the gate repository failed to commit its edit: $($gateSecondCommit.Text)"
    $gateLog = Invoke-TyFPCodeGitCommand -GitExecutable $gitExecutablePath -RepositoryDirectory $gateRepoRoot -GitArguments @('log', '--format=%s', '-n', '1')
    Assert-TyFPCodeSmoke -Condition ($gateLog.ExitCode -eq 0) -Message "the gate repository failed to read its log: $($gateLog.Text)"
    Assert-TyFPCodeSmoke -Condition ($gateLog.Text.Trim() -eq 'gate second') -Message "the gate repository committed no second commit: $($gateLog.Text)"
    Write-Output 'Smoke repository: the fixture status, stage and commit round trip holds.'

    $workerPath = Join-Path $repoRoot 'build/bin/tyfpcode-langworker.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $workerPath -PathType Leaf) -Message "the language worker binary is missing: $workerPath"
    Write-Output 'Smoke build: the language worker binary is present.'

    $docWorkerPath = Join-Path $repoRoot 'build/bin/tyfpcode-docworker.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $docWorkerPath -PathType Leaf) -Message "the documentation worker binary is missing: $docWorkerPath"
    Write-Output 'Smoke build: the documentation worker binary is present.'

    $docWorkerSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $docWorkerPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($docWorkerSelfTest.ExitCode -eq 0) -Message "the documentation worker self-test exited with code $($docWorkerSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($docWorkerSelfTest.Text -match 'tyfpcode-doc 1') -Message "the documentation worker names no protocol line: $($docWorkerSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($docWorkerSelfTest.Text -match 'codetools linked: FALSE') -Message "the documentation worker must not link CodeTools: $($docWorkerSelfTest.Text)"
    Write-Output 'Smoke build: the documentation worker names its protocol without CodeTools.'

    $leaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        if ($productText -match '(?im)^\s*uses\b[\s\S]{0,2000}?\bCodeTool') {
            $leaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($leaks.Count -eq 0) -Message ("CodeTools must stay inside worker/: " + ($leaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names CodeTools.'

    $docProtocolLeaks = @()
    foreach ($protocolFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src/doc') -Filter '*.pas' -File)) {
        $protocolText = Get-Content -Raw -LiteralPath $protocolFile.FullName
        if ($protocolText -cmatch '\bCodeTools\b|\bCodeToolBoss\b|\bCodeToolManager\b|\bCodeCache\b|\bFindDeclarationTool\b|\bIdentCompletionTool\b|\bPascalParserTool\b') {
            $docProtocolLeaks += $protocolFile.FullName
        }
    }
    foreach ($protocolFile in (Get-ChildItem -Path (Join-Path $repoRoot 'worker') -Filter 'tyfpcode.docworker.*' -File)) {
        $protocolText = Get-Content -Raw -LiteralPath $protocolFile.FullName
        if ($protocolText -cmatch '\bCodeTools\b|\bCodeToolBoss\b|\bCodeToolManager\b|\bCodeCache\b|\bFindDeclarationTool\b|\bIdentCompletionTool\b|\bPascalParserTool\b') {
            $docProtocolLeaks += $protocolFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($docProtocolLeaks.Count -eq 0) -Message ("CodeTools must stay off the doc worker protocol side: " + ($docProtocolLeaks -join ', '))
    Write-Output 'Smoke boundary: the doc worker protocol side names no CodeTools unit.'

    $fpdocParserText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/doc/tyfpcode.doc.fpdoc.pas')
    Assert-TyFPCodeSmoke -Condition ($fpdocParserText -cnotmatch '\bCodeTools\b') -Message 'the FPDoc parser must stay hand-written text parsing without CodeTools'
    Write-Output 'Smoke boundary: the FPDoc workflow parses text without CodeTools.'

    $conptyLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        if ($productFile.FullName -like '*tyfpcode.term.session.pas') {
            continue
        }
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        if ($productText -match 'CreatePseudoConsole|ResizePseudoConsole|ClosePseudoConsole') {
            $conptyLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($conptyLeaks.Count -eq 0) -Message ("ConPTY entry points outside the terminal session provider row: " + ($conptyLeaks -join ', '))
    Write-Output 'Smoke terminal: ConPTY entry points live only in the terminal session provider.'

    $sessionUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.session.pas')
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'TerminalPtyRefusedText') -Message 'the terminal provider names no PTY refusal text'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'pipe-console') -Message 'the terminal provider names no pipe-backed provider kind'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'TerminalConPtyProviderKind') -Message 'the terminal provider names no conpty provider kind'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match "'conpty'") -Message 'the conpty provider kind is not conpty'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'TTyConPtyProvider') -Message 'the conpty provider class is missing'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'IsTerminalEmulator') -Message 'the conpty emulator claim is missing'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'CreatePseudoConsole') -Message 'the conpty provider never creates a pseudo console'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'STARTF_USESTDHANDLES') -Message 'the conpty child inherits no empty standard handles'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'CreateProcessW') -Message 'the conpty child spawns through no wide spawn call'
    Write-Output 'Smoke terminal: the pipe-backed provider contract plus the conpty provider row are present.'

    $mainformText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'CreateTerminalProvider') -Message 'the terminal provider factory is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TTyConPtyProvider\.Create') -Message 'the window terminal session is not created on the conpty provider'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'FTerminalSession\.Open\(True') -Message 'the window terminal button does not demand a PTY open'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'PushTerminalOutput\(RawByteString\(ErrorText') -Message 'the refusal text never reaches the terminal view'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TerminalButtonOpensAConPtySession')) -Message 'the conpty window case never ran: TerminalButtonOpensAConPtySession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TerminalViewShowsRefusalTextWhenConPtyUnavailable')) -Message 'the refusal view case never ran: TerminalViewShowsRefusalTextWhenConPtyUnavailable'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'TryGetExitCode') -Message 'the terminal exit-code contract is missing'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'HasExitCode') -Message 'the terminal exit-code latch is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'closed \(exit') -Message 'the window closed line never names the exit code'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SessionExitCodeStaysAbsentWhileRunning')) -Message 'the exit-absence case never ran: SessionExitCodeStaysAbsentWhileRunning'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SessionExitCodeNamesChildFateAfterPoll')) -Message 'the exit-fate case never ran: SessionExitCodeNamesChildFateAfterPoll'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TerminalClosedLineNamesExitCodeWhenChildExits')) -Message 'the exit-code window case never ran: TerminalClosedLineNamesExitCodeWhenChildExits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TabListAddsASecondSessionKeepingTheFirstTranscript')) -Message 'the second-tab case never ran: TabListAddsASecondSessionKeepingTheFirstTranscript'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TabListSwitchingExposesTheOtherSession')) -Message 'the tab-switch case never ran: TabListSwitchingExposesTheOtherSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TabListPollAllKeepsBackgroundTranscripts')) -Message 'the background-poll case never ran: TabListPollAllKeepsBackgroundTranscripts'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TabListClosingTheActiveTabFallsBackToFirst')) -Message 'the tab-close case never ran: TabListClosingTheActiveTabFallsBackToFirst'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NewTabButtonCreatesASecondSession')) -Message 'the new-tab window case never ran: NewTabButtonCreatesASecondSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SwitchingTabsShowsTheOtherTranscript')) -Message 'the tab-switch window case never ran: SwitchingTabsShowsTheOtherTranscript'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingTheActiveTabReturnsToTheFirst')) -Message 'the tab-close window case never ran: ClosingTheActiveTabReturnsToTheFirst'
    $tabsUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.tabs.pas')
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'TTyTerminalTabList') -Message 'the terminal tab list is missing'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'PollAll') -Message 'the tab list never polls background tabs'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalNewTabButton') -Message 'the terminal new-tab button is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalCloseTabButton') -Message 'the terminal close-tab button is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'RefreshTerminalTabStrip') -Message 'the terminal tab strip refresh is missing'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'TabTitle') -Message 'the terminal tab title is missing'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'RenameTab') -Message 'the terminal tab rename is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'RenameTerminalTabForTest') -Message 'the window rename seam is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TabTitleDefaultsToSessionIdentity')) -Message 'the title-default case never ran: TabTitleDefaultsToSessionIdentity'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameTabStoresTitleAndBlankFallsBackToIdentity')) -Message 'the rename-rules case never ran: RenameTabStoresTitleAndBlankFallsBackToIdentity'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingShiftsTitlesWithTheirTabs')) -Message 'the title-shift case never ran: ClosingShiftsTitlesWithTheirTabs'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TabButtonsShowDefaultTitles')) -Message 'the default-title window case never ran: TabButtonsShowDefaultTitles'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenamedTabShowsItsTitle')) -Message 'the renamed-title window case never ran: RenamedTabShowsItsTitle'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BlankRenameFallsBackToIdentity')) -Message 'the blank-rename window case never ran: BlankRenameFallsBackToIdentity'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'Dec\(FActiveIndex\)') -Message 'the close-index decrement is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'HandleTerminalNewTabClick') -Message 'the terminal new-tab handler is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingATabBeforeTheActiveKeepsTheActiveSession')) -Message 'the close-index case never ran: ClosingATabBeforeTheActiveKeepsTheActiveSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingAllTabsThenAddingContinuesNumbering')) -Message 'the numbering-continuity case never ran: ClosingAllTabsThenAddingContinuesNumbering'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CloseActiveOnEmptyStaysEmpty')) -Message 'the empty-close case never ran: CloseActiveOnEmptyStaysEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingTheLastTabEmptiesTheStripAndClearsTheView')) -Message 'the empty-strip window case never ran: ClosingTheLastTabEmptiesTheStripAndClearsTheView'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NewTabAloneRebuildsAWorkingSession')) -Message 'the rebuild window case never ran: NewTabAloneRebuildsAWorkingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CloseTabOnEmptyStaysEmpty')) -Message 'the empty close-tab window case never ran: CloseTabOnEmptyStaysEmpty'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'MoveActive') -Message 'the terminal tab single-step move is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -notmatch 'TerminalMoveLeftButton') -Message 'the retired terminal move-left button is still present'
    Assert-TyFPCodeSmoke -Condition ($mainformText -notmatch 'TerminalMoveRightButton') -Message 'the retired terminal move-right button is still present'
    Assert-TyFPCodeSmoke -Condition ($mainformText -notmatch 'HandleTerminalMoveLeftClick') -Message 'the retired terminal move-left handler is still present'
    Assert-TyFPCodeSmoke -Condition ($mainformText -notmatch 'HandleTerminalMoveRightClick') -Message 'the retired terminal move-right handler is still present'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MovingActiveLeftSwapsWithItsPredecessor')) -Message 'the move-left case never ran: MovingActiveLeftSwapsWithItsPredecessor'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MovingActiveRightAtTheEdgeStaysPut')) -Message 'the move-edge case never ran: MovingActiveRightAtTheEdgeStaysPut'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MovingWithASingleTabStaysPut')) -Message 'the single-tab move case never ran: MovingWithASingleTabStaysPut'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SwitchToFirstTabShowsItsTranscript')) -Message 'the tab-switch window case never ran: SwitchToFirstTabShowsItsTranscript'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SwitchAtTheEdgeKeepsTheActiveTab')) -Message 'the switch-edge window case never ran: SwitchAtTheEdgeKeepsTheActiveTab'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MoveButtonsStayRemovedOnEmpty')) -Message 'the move-removed window case never ran: MoveButtonsStayRemovedOnEmpty'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'RenameActive') -Message 'the terminal tab active rename is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalRenameEdit') -Message 'the terminal rename edit is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalRenameButton') -Message 'the terminal rename button is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'HandleTerminalRenameClick') -Message 'the terminal rename handler is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'SetTerminalRenameTextForTest') -Message 'the terminal rename test seam is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameActiveStoresTheTrimmedTitle')) -Message 'the active-rename case never ran: RenameActiveStoresTheTrimmedTitle'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameActiveBlankFallsBackToIdentity')) -Message 'the active-rename fallback case never ran: RenameActiveBlankFallsBackToIdentity'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameActiveOnEmptyStaysEmpty')) -Message 'the active-rename empty case never ran: RenameActiveOnEmptyStaysEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameButtonStoresTheEditText')) -Message 'the rename-button window case never ran: RenameButtonStoresTheEditText'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BlankRenameButtonFallsBackToIdentity')) -Message 'the blank-rename window case never ran: BlankRenameButtonFallsBackToIdentity'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameControlsHideOnEmpty')) -Message 'the rename-empty window case never ran: RenameControlsHideOnEmpty'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'IsTabRunning') -Message 'the terminal tab running status is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match [regex]::Escape('(exited)')) -Message 'the terminal exited suffix is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IsTabRunningTrueWhileChildRuns')) -Message 'the running-status case never ran: IsTabRunningTrueWhileChildRuns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IsTabRunningFalseAfterChildExits')) -Message 'the stopped-status case never ran: IsTabRunningFalseAfterChildExits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IsTabRunningPastTheLastTabRaises')) -Message 'the status-range case never ran: IsTabRunningPastTheLastTabRaises'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RunningTabShowsItsPlainTitle')) -Message 'the running-title window case never ran: RunningTabShowsItsPlainTitle'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExitedTabShowsExitedSuffix')) -Message 'the exited-suffix window case never ran: ExitedTabShowsExitedSuffix'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExitedSuffixSurvivesASwitch')) -Message 'the suffix-switch window case never ran: ExitedSuffixSurvivesASwitch'
    Assert-TyFPCodeSmoke -Condition ($sessionUnitText -match 'HasOpened') -Message 'the terminal ever-opened latch is missing'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'IsTabExited') -Message 'the terminal tab exited query is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'IsTabExited') -Message 'the window strip never reads the exited query'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NeverOpenedTabIsNotExited')) -Message 'the never-opened headless case never ran: NeverOpenedTabIsNotExited'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RunningChildIsNotExited')) -Message 'the running-not-exited case never ran: RunningChildIsNotExited'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExitedChildReportsExited')) -Message 'the exited headless case never ran: ExitedChildReportsExited'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IsTabExitedPastTheLastTabRaises')) -Message 'the exited-range case never ran: IsTabExitedPastTheLastTabRaises'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RefusedOpenNeverLatchesEverOpened')) -Message 'the refused-open latch case never ran: RefusedOpenNeverLatchesEverOpened'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NeverOpenedTabShowsPlainTitle')) -Message 'the never-opened window case never ran: NeverOpenedTabShowsPlainTitle'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'TabColor') -Message 'the terminal tab color reader is missing'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'SetTabColor') -Message 'the terminal tab color setter is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'SetTerminalTabColorForTest') -Message 'the window color test seam is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TabColor') -Message 'the window strip never reads the tab color'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultTabColorIsEmpty')) -Message 'the default-color case never ran: DefaultTabColorIsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SetTabColorStoresTheTrimmedValue')) -Message 'the color-trim case never ran: SetTabColorStoresTheTrimmedValue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SetTabColorEmptyClearsTheColor')) -Message 'the color-clear case never ran: SetTabColorEmptyClearsTheColor'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SetTabColorPastTheLastTabRaises')) -Message 'the color-range case never ran: SetTabColorPastTheLastTabRaises'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingAndMovingCarryColorsWithTheirTabs')) -Message 'the color-carry case never ran: ClosingAndMovingCarryColorsWithTheirTabs'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ColoredTabShowsColorPrefix')) -Message 'the color-prefix window case never ran: ColoredTabShowsColorPrefix'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'TabIcon') -Message 'the terminal tab icon reader is missing'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'SetTabIcon') -Message 'the terminal tab icon setter is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'SetTerminalTabIconForTest') -Message 'the window icon test seam is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TabIcon') -Message 'the window strip never reads the tab icon'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultTabIconIsEmpty')) -Message 'the default-icon case never ran: DefaultTabIconIsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SetTabIconStoresTheTrimmedValue')) -Message 'the icon-trim case never ran: SetTabIconStoresTheTrimmedValue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SetTabIconEmptyClearsTheIcon')) -Message 'the icon-clear case never ran: SetTabIconEmptyClearsTheIcon'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SetTabIconPastTheLastTabRaises')) -Message 'the icon-range case never ran: SetTabIconPastTheLastTabRaises'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClosingAndMovingCarryIconsWithTheirTabs')) -Message 'the icon-carry case never ran: ClosingAndMovingCarryIconsWithTheirTabs'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IconedTabShowsIconPrefix')) -Message 'the icon-prefix window case never ran: IconedTabShowsIconPrefix'
    Assert-TyFPCodeSmoke -Condition ($tabsUnitText -match 'AWorkingDirectory') -Message 'the terminal tab working-directory parameter is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalInheritDirectory') -Message 'the window inherit-directory rule is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'OpenTerminalTabInForTest') -Message 'the window directory test seam is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExplicitDirectoryIsStored')) -Message 'the explicit-directory case never ran: ExplicitDirectoryIsStored'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultDirectoryIsEmpty')) -Message 'the default-directory case never ran: DefaultDirectoryIsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MovingCarriesTheWorkingDirectory')) -Message 'the directory-carry case never ran: MovingCarriesTheWorkingDirectory'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NewTabInheritsTheActiveDirectory')) -Message 'the inherit window case never ran: NewTabInheritsTheActiveDirectory'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NewTabFromAnEmptyDirectoryStaysEmpty')) -Message 'the empty-stays-empty window case never ran: NewTabFromAnEmptyDirectoryStaysEmpty'
    $linksUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.links.pas')
    Assert-TyFPCodeSmoke -Condition ($linksUnitText -match 'TTyTerminalLinkKind') -Message 'the terminal link kind is missing'
    Assert-TyFPCodeSmoke -Condition ($linksUnitText -match 'ClassifyTerminalLink') -Message 'the terminal link classifier is missing'
    Assert-TyFPCodeSmoke -Condition ($linksUnitText -match 'FormatTerminalLinkReport') -Message 'the terminal link report is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -cnotmatch 'FollowTerminalLinkAt|HandleTerminalControlMouseUp') -Message 'the old cell-based link tail is still present; the event migration never landed'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalLastLinkReportForTest') -Message 'the window link report seam is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('EmptyUriIsNone')) -Message 'the empty-uri case never ran: EmptyUriIsNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpUriIsUrl')) -Message 'the http-uri case never ran: HttpUriIsUrl'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileUriIsFile')) -Message 'the file-uri case never ran: FileUriIsFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AbsolutePathIsFile')) -Message 'the absolute-path case never ran: AbsolutePathIsFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ReportNamesKindAndUri')) -Message 'the report-names case never ran: ReportNamesKindAndUri'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CtrlClickOnDetectedUrlReportsIt')) -Message 'the ctrl-click window case never ran: CtrlClickOnDetectedUrlReportsIt'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ClickWithoutLinkReportsNothing')) -Message 'the no-link window case never ran: ClickWithoutLinkReportsNothing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'HandleTerminalControlLinkActivate') -Message 'the window link event handler is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'procedure FollowTerminalLink') -Message 'the window uri link tail is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'OnLinkActivate') -Message 'the window never attaches the live link event'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('PressElsewhereReleaseOnLinkReportsNothing')) -Message 'the same-link window case never ran: PressElsewhereReleaseOnLinkReportsNothing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('Osc8HyperlinkReportsIt')) -Message 'the osc8 window case never ran: Osc8HyperlinkReportsIt'
    Assert-TyFPCodeSmoke -Condition ($linksUnitText -match 'TryResolveTerminalLinkOpen') -Message 'the terminal link open resolver is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'OpenExternalUrl') -Message 'the window external-url seam is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalLastLinkOpenForTest') -Message 'the window link open seam is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NoneUriNeverOpens')) -Message 'the none-never-opens case never ran: NoneUriNeverOpens'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpUriOpensVerbatim')) -Message 'the http-opens case never ran: HttpUriOpensVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeOpensWithStrippedPath')) -Message 'the file-scheme case never ran: FileSchemeOpensWithStrippedPath'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePathOpensVerbatim')) -Message 'the drive-path case never ran: DrivePathOpensVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AbsolutePathOpensVerbatim')) -Message 'the absolute-path case never ran: AbsolutePathOpensVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UrlCtrlClickOpensBrowserTarget')) -Message 'the url-opens window case never ran: UrlCtrlClickOpensBrowserTarget'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkCtrlClickOpensTheDocument')) -Message 'the file-opens window case never ran: FileLinkCtrlClickOpensTheDocument'
    Assert-TyFPCodeSmoke -Condition ($linksUnitText -match 'TrySplitTerminalFileLocation') -Message 'the terminal link location splitter is missing'
    Assert-TyFPCodeSmoke -Condition ($mainformText -match 'TerminalLastLinkLocationForTest') -Message 'the window link location seam is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePathWithLineAndColumnSplits')) -Message 'the drive-line-column case never ran: DrivePathWithLineAndColumnSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AbsolutePathWithLineDefaultsColumn')) -Message 'the line-defaults-column case never ran: AbsolutePathWithLineDefaultsColumn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SuffixWithoutDigitsOpensWholePath')) -Message 'the non-digit-suffix case never ran: SuffixWithoutDigitsOpensWholePath'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveLetterColonIsNotALocation')) -Message 'the drive-colon case never ran: DriveLetterColonIsNotALocation'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ZeroLineIsNotALocation')) -Message 'the zero-line case never ran: ZeroLineIsNotALocation'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithLineColumnOpensAndNavigates')) -Message 'the location window case never ran: FileLinkWithLineColumnOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithBadSuffixOpensWholeFile')) -Message 'the bad-suffix window case never ran: FileLinkWithBadSuffixOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePathWithParenLineAndColumnSplits')) -Message 'the paren drive-line-column case never ran: DrivePathWithParenLineAndColumnSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AbsolutePathWithParenLineDefaultsColumn')) -Message 'the paren line-defaults-column case never ran: AbsolutePathWithParenLineDefaultsColumn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenWithoutDigitsOpensWholePath')) -Message 'the paren non-digit case never ran: ParenWithoutDigitsOpensWholePath'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenZeroLineIsNotALocation')) -Message 'the paren zero-line case never ran: ParenZeroLineIsNotALocation'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenExtraCommaIsNotALocation')) -Message 'the paren extra-comma case never ran: ParenExtraCommaIsNotALocation'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithParenLocationOpensAndNavigates')) -Message 'the paren location window case never ran: FileLinkWithParenLocationOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithBadParenOpensWholeFile')) -Message 'the bad-paren window case never ran: FileLinkWithBadParenOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareRelativeWithLineAndColumnSplits')) -Message 'the bare-relative line-column case never ran: BareRelativeWithLineAndColumnSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareRelativeWithParenDefaultsColumn')) -Message 'the bare-relative paren-defaults case never ran: BareRelativeWithParenDefaultsColumn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareWordWithoutLocationStaysNone')) -Message 'the bare-word case never ran: BareWordWithoutLocationStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DotlessLocationStaysNone')) -Message 'the dotless-location case never ran: DotlessLocationStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnknownSchemeWithSuffixStaysNone')) -Message 'the unknown-scheme-suffix case never ran: UnknownSchemeWithSuffixStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithBareParenLocationOpensAndNavigates')) -Message 'the bare-relative window case never ran: FileLinkWithBareParenLocationOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithBareWordOpensNothing')) -Message 'the bare-word window case never ran: FileLinkWithBareWordOpensNothing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UncPathIsFile')) -Message 'the unc path case never ran: UncPathIsFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UncPathWithLineAndColumnSplits')) -Message 'the unc line-column case never ran: UncPathWithLineAndColumnSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UncPathWithParenDefaultsColumn')) -Message 'the unc paren-defaults case never ran: UncPathWithParenDefaultsColumn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SingleLeadingBackslashStaysNone')) -Message 'the single-backslash case never ran: SingleLeadingBackslashStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareDoubleBackslashStaysNone')) -Message 'the bare double-backslash case never ran: BareDoubleBackslashStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithUncParenLocationOpensAndNavigates')) -Message 'the unc window case never ran: FileLinkWithUncParenLocationOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithSingleBackslashOpensNothing')) -Message 'the single-backslash window case never ran: FileLinkWithSingleBackslashOpensNothing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeUncResolvesToUncPath')) -Message 'the file-scheme unc case never ran: FileSchemeUncResolvesToUncPath'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeUncWithColonLocationResolvesAndSplits')) -Message 'the file-scheme unc line-column case never ran: FileSchemeUncWithColonLocationResolvesAndSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeUncWithParenDefaultsColumn')) -Message 'the file-scheme unc paren-defaults case never ran: FileSchemeUncWithParenDefaultsColumn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeLocalhostResolvesToLocalPath')) -Message 'the file-scheme localhost case never ran: FileSchemeLocalhostResolvesToLocalPath'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeDriveHostStaysVerbatim')) -Message 'the file-scheme drive-host case never ran: FileSchemeDriveHostStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeBareHostResolvesToServerRoot')) -Message 'the file-scheme bare-host case never ran: FileSchemeBareHostResolvesToServerRoot'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithFileSchemeUncParenLocationOpensAndNavigates')) -Message 'the file-scheme unc window case never ran: FileLinkWithFileSchemeUncParenLocationOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithFileSchemeDriveHostOpensVerbatim')) -Message 'the file-scheme drive-host window case never ran: FileLinkWithFileSchemeDriveHostOpensVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpaceBeforeParenSplitsAndTrims')) -Message 'the space-paren case never ran: SpaceBeforeParenSplitsAndTrims'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedPathWithSpaceParenSplits')) -Message 'the spaced-path space-paren case never ran: SpacedPathWithSpaceParenSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenInnerSpacesSplit')) -Message 'the paren inner-spaces case never ran: ParenInnerSpacesSplit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpaceParenClassifiesAsFile')) -Message 'the space-paren classify case never ran: SpaceParenClassifiesAsFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpaceOnlyInsideParenStaysWhole')) -Message 'the space-only-inside-paren case never ran: SpaceOnlyInsideParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareRelativeSpaceParenSplits')) -Message 'the bare-relative space-paren case never ran: BareRelativeSpaceParenSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithSpaceParenLocationOpensAndNavigates')) -Message 'the space-paren window case never ran: FileLinkWithSpaceParenLocationOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithInnerSpaceParenOpensAndNavigates')) -Message 'the inner-space-paren window case never ran: FileLinkWithInnerSpaceParenOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpaceBeforeColonSplitsAndTrims')) -Message 'the space-colon case never ran: SpaceBeforeColonSplitsAndTrims'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedPathWithSpaceColonSplits')) -Message 'the spaced-path space-colon case never ran: SpacedPathWithSpaceColonSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ColonInnerSpacesSplit')) -Message 'the colon inner-spaces case never ran: ColonInnerSpacesSplit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpaceColonClassifiesAsFile')) -Message 'the space-colon classify case never ran: SpaceColonClassifiesAsFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpaceOnlyInsideColonStaysWhole')) -Message 'the space-only-inside-colon case never ran: SpaceOnlyInsideColonStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareRelativeSpaceColonSplits')) -Message 'the bare-relative space-colon case never ran: BareRelativeSpaceColonSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithSpaceColonLocationOpensAndNavigates')) -Message 'the space-colon window case never ran: FileLinkWithSpaceColonLocationOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithInnerSpaceColonOpensAndNavigates')) -Message 'the inner-space-colon window case never ran: FileLinkWithInnerSpaceColonOpensAndNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareMixColonParenStaysWhole')) -Message 'the bare-mix case never ran: BareMixColonParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveMixColonParenStaysWhole')) -Message 'the drive-mix case never ran: DriveMixColonParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveMixColonParenStaysWhole')) -Message 'the spaced-drive-mix case never ran: SpacedDriveMixColonParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveParenWithoutColonStillSplits')) -Message 'the drive-paren-without-colon case never ran: DriveParenWithoutColonStillSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithMixedColonParenOpensWholeFile')) -Message 'the mixed window case never ran: FileLinkWithMixedColonParenOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareReverseMixStaysWhole')) -Message 'the bare-reverse-mix case never ran: BareReverseMixStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveReverseMixStaysWhole')) -Message 'the drive-reverse-mix case never ran: DriveReverseMixStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveReverseMixStaysWhole')) -Message 'the spaced-drive-reverse-mix case never ran: SpacedDriveReverseMixStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NonLocationParenWithColonStillSplits')) -Message 'the non-location-paren case never ran: NonLocationParenWithColonStillSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithReverseMixOpensWholeFile')) -Message 'the reverse-mix window case never ran: FileLinkWithReverseMixOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareStackedParenStaysWhole')) -Message 'the bare-stacked-paren case never ran: BareStackedParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveStackedParenStaysWhole')) -Message 'the drive-stacked-paren case never ran: DriveStackedParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveStackedParenStaysWhole')) -Message 'the spaced-drive-stacked-paren case never ran: SpacedDriveStackedParenStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NonLocationParenStackStillSplits')) -Message 'the non-location-paren-stack case never ran: NonLocationParenStackStillSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithStackedParenOpensWholeFile')) -Message 'the stacked-paren window case never ran: FileLinkWithStackedParenOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareTripleColonStaysWhole')) -Message 'the bare-triple-colon case never ran: BareTripleColonStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveTripleColonStaysWhole')) -Message 'the drive-triple-colon case never ran: DriveTripleColonStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveTripleColonStaysWhole')) -Message 'the spaced-drive-triple-colon case never ran: SpacedDriveTripleColonStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('NonLocationTripleColonStillSplits')) -Message 'the non-location-triple-colon case never ran: NonLocationTripleColonStillSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithTripleColonOpensWholeFile')) -Message 'the triple-colon window case never ran: FileLinkWithTripleColonOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareFourSegmentStaysWhole')) -Message 'the bare-four-segment case never ran: BareFourSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveFourSegmentStaysWhole')) -Message 'the drive-four-segment case never ran: DriveFourSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveFourSegmentStaysWhole')) -Message 'the spaced-drive-four-segment case never ran: SpacedDriveFourSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExtendedFourSegmentStaysWhole')) -Message 'the extended-four-segment case never ran: ExtendedFourSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithFourSegmentOpensWholeFile')) -Message 'the four-segment window case never ran: FileLinkWithFourSegmentOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareFiveSegmentStaysWhole')) -Message 'the bare-five-segment case never ran: BareFiveSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveFiveSegmentStaysWhole')) -Message 'the drive-five-segment case never ran: DriveFiveSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveFiveSegmentStaysWhole')) -Message 'the spaced-drive-five-segment case never ran: SpacedDriveFiveSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExtendedFiveSegmentStaysWhole')) -Message 'the extended-five-segment case never ran: ExtendedFiveSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithFiveSegmentOpensWholeFile')) -Message 'the five-segment window case never ran: FileLinkWithFiveSegmentOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareSixSegmentStaysWhole')) -Message 'the bare-six-segment case never ran: BareSixSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveSixSegmentStaysWhole')) -Message 'the drive-six-segment case never ran: DriveSixSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveSixSegmentStaysWhole')) -Message 'the spaced-drive-six-segment case never ran: SpacedDriveSixSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExtendedSixSegmentStaysWhole')) -Message 'the extended-six-segment case never ran: ExtendedSixSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithSixSegmentOpensWholeFile')) -Message 'the six-segment window case never ran: FileLinkWithSixSegmentOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareSevenSegmentStaysWhole')) -Message 'the bare-seven-segment case never ran: BareSevenSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveSevenSegmentStaysWhole')) -Message 'the drive-seven-segment case never ran: DriveSevenSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SpacedDriveSevenSegmentStaysWhole')) -Message 'the spaced-drive-seven-segment case never ran: SpacedDriveSevenSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExtendedSevenSegmentStaysWhole')) -Message 'the extended-seven-segment case never ran: ExtendedSevenSegmentStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithSevenSegmentOpensWholeFile')) -Message 'the seven-segment window case never ran: FileLinkWithSevenSegmentOpensWholeFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareQuerySuffixSplits')) -Message 'the bare-query-suffix case never ran: BareQuerySuffixSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareFragmentSuffixSplits')) -Message 'the bare-fragment-suffix case never ran: BareFragmentSuffixSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveQuerySuffixSplits')) -Message 'the drive-query-suffix case never ran: DriveQuerySuffixSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SingleQuerySuffixSplits')) -Message 'the single-query-suffix case never ran: SingleQuerySuffixSplits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithQuerySuffixNavigates')) -Message 'the query-suffix window case never ran: FileLinkWithQuerySuffixNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent20Decodes')) -Message 'the file-scheme-percent20 case never ran: FileSchemePercent20Decodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent20Decodes')) -Message 'the drive-percent20 case never ran: DrivePercent20Decodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent20Decodes')) -Message 'the bare-percent20 case never ran: BarePercent20Decodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('Percent20WithLocationDecodes')) -Message 'the percent20-with-location case never ran: Percent20WithLocationDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent20Navigates')) -Message 'the percent20 window case never ran: FileLinkWithPercent20Navigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent2DDecodes')) -Message 'the file-scheme-percent2d case never ran: FileSchemePercent2DDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent5FDecodes')) -Message 'the drive-percent5f case never ran: DrivePercent5FDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent7EDecodes')) -Message 'the bare-percent7e case never ran: BarePercent7EDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercaseHexDecodes')) -Message 'the lowercase-hex case never ran: LowercaseHexDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent2DNavigates')) -Message 'the percent2d window case never ran: FileLinkWithPercent2DNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent2BDecodes')) -Message 'the file-scheme-percent2b case never ran: FileSchemePercent2BDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent2BDecodes')) -Message 'the drive-percent2b case never ran: DrivePercent2BDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent2BDecodes')) -Message 'the bare-percent2b case never ran: BarePercent2BDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent2BDecodes')) -Message 'the lowercase-percent2b case never ran: LowercasePercent2BDecodes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePlusStaysVerbatim')) -Message 'the bare-plus-verbatim case never ran: BarePlusStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent2BNavigates')) -Message 'the percent2b window case never ran: FileLinkWithPercent2BNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent00StaysVerbatim')) -Message 'the file-scheme-percent00 case never ran: FileSchemePercent00StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent00StaysVerbatim')) -Message 'the drive-percent00 case never ran: DrivePercent00StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent00WithLocationStaysVerbatim')) -Message 'the bare-percent00 case never ran: BarePercent00WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent00StaysVerbatim')) -Message 'the lowercase-percent00 case never ran: LowercasePercent00StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent00WithLocationStaysVerbatim')) -Message 'the file-scheme-percent00-with-location case never ran: FileSchemePercent00WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent00StaysVerbatimNavigates')) -Message 'the percent00 window case never ran: FileLinkWithPercent00StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent25StaysVerbatim')) -Message 'the file-scheme-percent25 case never ran: FileSchemePercent25StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent25StaysVerbatim')) -Message 'the drive-percent25 case never ran: DrivePercent25StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent25WithLocationStaysVerbatim')) -Message 'the bare-percent25 case never ran: BarePercent25WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent25StaysVerbatim')) -Message 'the lowercase-percent25 case never ran: LowercasePercent25StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent25WithLocationStaysVerbatim')) -Message 'the file-scheme-percent25-with-location case never ran: FileSchemePercent25WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent25StaysVerbatimNavigates')) -Message 'the percent25 window case never ran: FileLinkWithPercent25StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeBarePercentStaysVerbatim')) -Message 'the file-scheme-bare-percent case never ran: FileSchemeBarePercentStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveBarePercentStaysVerbatim')) -Message 'the drive-bare-percent case never ran: DriveBarePercentStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentWithLocationStaysVerbatim')) -Message 'the bare-percent-with-location case never ran: BarePercentWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent41StaysVerbatim')) -Message 'the file-scheme-percent41 case never ran: FileSchemePercent41StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent41StaysVerbatim')) -Message 'the lowercase-percent41 case never ran: LowercasePercent41StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent41WithLocationStaysVerbatim')) -Message 'the file-scheme-percent41-with-location case never ran: FileSchemePercent41WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithBarePercentStaysVerbatimNavigates')) -Message 'the bare-percent window case never ran: FileLinkWithBarePercentStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeTrailingPercentStaysVerbatim')) -Message 'the file-scheme-trailing-percent case never ran: FileSchemeTrailingPercentStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveTrailingPercentStaysVerbatim')) -Message 'the drive-trailing-percent case never ran: DriveTrailingPercentStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TrailingPercentWithLocationStaysVerbatim')) -Message 'the trailing-percent-with-location case never ran: TrailingPercentWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeIncompleteHexStaysVerbatim')) -Message 'the file-scheme-incomplete-hex case never ran: FileSchemeIncompleteHexStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeBadHexStaysVerbatim')) -Message 'the file-scheme-bad-hex case never ran: FileSchemeBadHexStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemeIncompleteHexWithLocationStaysVerbatim')) -Message 'the file-scheme-incomplete-hex-with-location case never ran: FileSchemeIncompleteHexWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithTrailingPercentStaysVerbatimNavigates')) -Message 'the trailing-percent window case never ran: FileLinkWithTrailingPercentStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent42StaysVerbatim')) -Message 'the file-scheme-percent42 case never ran: FileSchemePercent42StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent42StaysVerbatim')) -Message 'the drive-percent42 case never ran: DrivePercent42StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent42WithLocationStaysVerbatim')) -Message 'the bare-percent42-with-location case never ran: BarePercent42WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent42StaysVerbatim')) -Message 'the lowercase-percent42 case never ran: LowercasePercent42StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent42WithLocationStaysVerbatim')) -Message 'the file-scheme-percent42-with-location case never ran: FileSchemePercent42WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent42StaysVerbatimNavigates')) -Message 'the percent42 window case never ran: FileLinkWithPercent42StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent44StaysVerbatim')) -Message 'the file-scheme-percent44 case never ran: FileSchemePercent44StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent44StaysVerbatim')) -Message 'the drive-percent44 case never ran: DrivePercent44StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent44WithLocationStaysVerbatim')) -Message 'the bare-percent44-with-location case never ran: BarePercent44WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent44StaysVerbatim')) -Message 'the lowercase-percent44 case never ran: LowercasePercent44StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent44WithLocationStaysVerbatim')) -Message 'the file-scheme-percent44-with-location case never ran: FileSchemePercent44WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent44StaysVerbatimNavigates')) -Message 'the percent44 window case never ran: FileLinkWithPercent44StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent45StaysVerbatim')) -Message 'the file-scheme-percent45 case never ran: FileSchemePercent45StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent45StaysVerbatim')) -Message 'the drive-percent45 case never ran: DrivePercent45StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent45WithLocationStaysVerbatim')) -Message 'the bare-percent45-with-location case never ran: BarePercent45WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent45StaysVerbatim')) -Message 'the lowercase-percent45 case never ran: LowercasePercent45StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent45WithLocationStaysVerbatim')) -Message 'the file-scheme-percent45-with-location case never ran: FileSchemePercent45WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent45StaysVerbatimNavigates')) -Message 'the percent45 window case never ran: FileLinkWithPercent45StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent46StaysVerbatim')) -Message 'the file-scheme-percent46 case never ran: FileSchemePercent46StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent46StaysVerbatim')) -Message 'the drive-percent46 case never ran: DrivePercent46StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent46WithLocationStaysVerbatim')) -Message 'the bare-percent46-with-location case never ran: BarePercent46WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent46StaysVerbatim')) -Message 'the lowercase-percent46 case never ran: LowercasePercent46StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent46WithLocationStaysVerbatim')) -Message 'the file-scheme-percent46-with-location case never ran: FileSchemePercent46WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent46StaysVerbatimNavigates')) -Message 'the percent46 window case never ran: FileLinkWithPercent46StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent47StaysVerbatim')) -Message 'the file-scheme-percent47 case never ran: FileSchemePercent47StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent47StaysVerbatim')) -Message 'the drive-percent47 case never ran: DrivePercent47StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent47WithLocationStaysVerbatim')) -Message 'the bare-percent47-with-location case never ran: BarePercent47WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent47StaysVerbatim')) -Message 'the lowercase-percent47 case never ran: LowercasePercent47StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent47WithLocationStaysVerbatim')) -Message 'the file-scheme-percent47-with-location case never ran: FileSchemePercent47WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent47StaysVerbatimNavigates')) -Message 'the percent47 window case never ran: FileLinkWithPercent47StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent48StaysVerbatim')) -Message 'the file-scheme-percent48 case never ran: FileSchemePercent48StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent48StaysVerbatim')) -Message 'the drive-percent48 case never ran: DrivePercent48StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent48WithLocationStaysVerbatim')) -Message 'the bare-percent48-with-location case never ran: BarePercent48WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent48StaysVerbatim')) -Message 'the lowercase-percent48 case never ran: LowercasePercent48StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent48WithLocationStaysVerbatim')) -Message 'the file-scheme-percent48-with-location case never ran: FileSchemePercent48WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent48StaysVerbatimNavigates')) -Message 'the percent48 window case never ran: FileLinkWithPercent48StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent49StaysVerbatim')) -Message 'the file-scheme-percent49 case never ran: FileSchemePercent49StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent49StaysVerbatim')) -Message 'the drive-percent49 case never ran: DrivePercent49StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent49WithLocationStaysVerbatim')) -Message 'the bare-percent49-with-location case never ran: BarePercent49WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent49StaysVerbatim')) -Message 'the lowercase-percent49 case never ran: LowercasePercent49StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent49WithLocationStaysVerbatim')) -Message 'the file-scheme-percent49-with-location case never ran: FileSchemePercent49WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent49StaysVerbatimNavigates')) -Message 'the percent49 window case never ran: FileLinkWithPercent49StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4AStaysVerbatim')) -Message 'the file-scheme-percent4A case never ran: FileSchemePercent4AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent4AStaysVerbatim')) -Message 'the drive-percent4A case never ran: DrivePercent4AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent4AWithLocationStaysVerbatim')) -Message 'the bare-percent4A-with-location case never ran: BarePercent4AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent4AStaysVerbatim')) -Message 'the lowercase-percent4A case never ran: LowercasePercent4AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4AWithLocationStaysVerbatim')) -Message 'the file-scheme-percent4A-with-location case never ran: FileSchemePercent4AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent4AStaysVerbatimNavigates')) -Message 'the percent4A window case never ran: FileLinkWithPercent4AStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4BStaysVerbatim')) -Message 'the file-scheme-percent4B case never ran: FileSchemePercent4BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent4BStaysVerbatim')) -Message 'the drive-percent4B case never ran: DrivePercent4BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent4BWithLocationStaysVerbatim')) -Message 'the bare-percent4B-with-location case never ran: BarePercent4BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent4BStaysVerbatim')) -Message 'the lowercase-percent4B case never ran: LowercasePercent4BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4BWithLocationStaysVerbatim')) -Message 'the file-scheme-percent4B-with-location case never ran: FileSchemePercent4BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent4BStaysVerbatimNavigates')) -Message 'the percent4B window case never ran: FileLinkWithPercent4BStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4CStaysVerbatim')) -Message 'the file-scheme-percent4C case never ran: FileSchemePercent4CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent4CStaysVerbatim')) -Message 'the drive-percent4C case never ran: DrivePercent4CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent4CWithLocationStaysVerbatim')) -Message 'the bare-percent4C-with-location case never ran: BarePercent4CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent4CStaysVerbatim')) -Message 'the lowercase-percent4C case never ran: LowercasePercent4CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4CWithLocationStaysVerbatim')) -Message 'the file-scheme-percent4C-with-location case never ran: FileSchemePercent4CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent4CStaysVerbatimNavigates')) -Message 'the percent4C window case never ran: FileLinkWithPercent4CStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4DStaysVerbatim')) -Message 'the file-scheme-percent4D case never ran: FileSchemePercent4DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent4DStaysVerbatim')) -Message 'the drive-percent4D case never ran: DrivePercent4DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent4DWithLocationStaysVerbatim')) -Message 'the bare-percent4D-with-location case never ran: BarePercent4DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent4DStaysVerbatim')) -Message 'the lowercase-percent4D case never ran: LowercasePercent4DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4DWithLocationStaysVerbatim')) -Message 'the file-scheme-percent4D-with-location case never ran: FileSchemePercent4DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent4DStaysVerbatimNavigates')) -Message 'the percent4D window case never ran: FileLinkWithPercent4DStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4EStaysVerbatim')) -Message 'the file-scheme-percent4E case never ran: FileSchemePercent4EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent4EStaysVerbatim')) -Message 'the drive-percent4E case never ran: DrivePercent4EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent4EWithLocationStaysVerbatim')) -Message 'the bare-percent4E-with-location case never ran: BarePercent4EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent4EStaysVerbatim')) -Message 'the lowercase-percent4E case never ran: LowercasePercent4EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4EWithLocationStaysVerbatim')) -Message 'the file-scheme-percent4E-with-location case never ran: FileSchemePercent4EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent4EStaysVerbatimNavigates')) -Message 'the percent4E window case never ran: FileLinkWithPercent4EStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4FStaysVerbatim')) -Message 'the file-scheme-percent4F case never ran: FileSchemePercent4FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent4FStaysVerbatim')) -Message 'the drive-percent4F case never ran: DrivePercent4FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent4FWithLocationStaysVerbatim')) -Message 'the bare-percent4F-with-location case never ran: BarePercent4FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent4FStaysVerbatim')) -Message 'the lowercase-percent4F case never ran: LowercasePercent4FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent4FWithLocationStaysVerbatim')) -Message 'the file-scheme-percent4F-with-location case never ran: FileSchemePercent4FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent4FStaysVerbatimNavigates')) -Message 'the percent4F window case never ran: FileLinkWithPercent4FStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent50StaysVerbatim')) -Message 'the file-scheme-percent50 case never ran: FileSchemePercent50StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent50StaysVerbatim')) -Message 'the drive-percent50 case never ran: DrivePercent50StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent50WithLocationStaysVerbatim')) -Message 'the bare-percent50-with-location case never ran: BarePercent50WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent50StaysVerbatim')) -Message 'the lowercase-percent50 case never ran: LowercasePercent50StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent50WithLocationStaysVerbatim')) -Message 'the file-scheme-percent50-with-location case never ran: FileSchemePercent50WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent50StaysVerbatimNavigates')) -Message 'the percent50 window case never ran: FileLinkWithPercent50StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent51StaysVerbatim')) -Message 'the file-scheme-percent51 case never ran: FileSchemePercent51StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent51StaysVerbatim')) -Message 'the drive-percent51 case never ran: DrivePercent51StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent51WithLocationStaysVerbatim')) -Message 'the bare-percent51-with-location case never ran: BarePercent51WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent51StaysVerbatim')) -Message 'the lowercase-percent51 case never ran: LowercasePercent51StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent51WithLocationStaysVerbatim')) -Message 'the file-scheme-percent51-with-location case never ran: FileSchemePercent51WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent51StaysVerbatimNavigates')) -Message 'the percent51 window case never ran: FileLinkWithPercent51StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent52StaysVerbatim')) -Message 'the file-scheme-percent52 case never ran: FileSchemePercent52StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent52StaysVerbatim')) -Message 'the drive-percent52 case never ran: DrivePercent52StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent52WithLocationStaysVerbatim')) -Message 'the bare-percent52-with-location case never ran: BarePercent52WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent52StaysVerbatim')) -Message 'the lowercase-percent52 case never ran: LowercasePercent52StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent52WithLocationStaysVerbatim')) -Message 'the file-scheme-percent52-with-location case never ran: FileSchemePercent52WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent52StaysVerbatimNavigates')) -Message 'the percent52 window case never ran: FileLinkWithPercent52StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent53StaysVerbatim')) -Message 'the file-scheme-percent53 case never ran: FileSchemePercent53StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent53StaysVerbatim')) -Message 'the drive-percent53 case never ran: DrivePercent53StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent53WithLocationStaysVerbatim')) -Message 'the bare-percent53-with-location case never ran: BarePercent53WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent53StaysVerbatim')) -Message 'the lowercase-percent53 case never ran: LowercasePercent53StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent53WithLocationStaysVerbatim')) -Message 'the file-scheme-percent53-with-location case never ran: FileSchemePercent53WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent53StaysVerbatimNavigates')) -Message 'the percent53 window case never ran: FileLinkWithPercent53StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent54StaysVerbatim')) -Message 'the file-scheme-percent54 case never ran: FileSchemePercent54StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent54StaysVerbatim')) -Message 'the drive-percent54 case never ran: DrivePercent54StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent54WithLocationStaysVerbatim')) -Message 'the bare-percent54-with-location case never ran: BarePercent54WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent54StaysVerbatim')) -Message 'the lowercase-percent54 case never ran: LowercasePercent54StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent54WithLocationStaysVerbatim')) -Message 'the file-scheme-percent54-with-location case never ran: FileSchemePercent54WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent54StaysVerbatimNavigates')) -Message 'the percent54 window case never ran: FileLinkWithPercent54StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent55StaysVerbatim')) -Message 'the file-scheme-percent55 case never ran: FileSchemePercent55StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent55StaysVerbatim')) -Message 'the drive-percent55 case never ran: DrivePercent55StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent55WithLocationStaysVerbatim')) -Message 'the bare-percent55-with-location case never ran: BarePercent55WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent55StaysVerbatim')) -Message 'the lowercase-percent55 case never ran: LowercasePercent55StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent55WithLocationStaysVerbatim')) -Message 'the file-scheme-percent55-with-location case never ran: FileSchemePercent55WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent55StaysVerbatimNavigates')) -Message 'the percent55 window case never ran: FileLinkWithPercent55StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent56StaysVerbatim')) -Message 'the file-scheme-percent56 case never ran: FileSchemePercent56StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent56StaysVerbatim')) -Message 'the drive-percent56 case never ran: DrivePercent56StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent56WithLocationStaysVerbatim')) -Message 'the bare-percent56-with-location case never ran: BarePercent56WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent56StaysVerbatim')) -Message 'the lowercase-percent56 case never ran: LowercasePercent56StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent56WithLocationStaysVerbatim')) -Message 'the file-scheme-percent56-with-location case never ran: FileSchemePercent56WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent56StaysVerbatimNavigates')) -Message 'the percent56 window case never ran: FileLinkWithPercent56StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent57StaysVerbatim')) -Message 'the file-scheme-percent57 case never ran: FileSchemePercent57StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent57StaysVerbatim')) -Message 'the drive-percent57 case never ran: DrivePercent57StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent57WithLocationStaysVerbatim')) -Message 'the bare-percent57-with-location case never ran: BarePercent57WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent57StaysVerbatim')) -Message 'the lowercase-percent57 case never ran: LowercasePercent57StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent57WithLocationStaysVerbatim')) -Message 'the file-scheme-percent57-with-location case never ran: FileSchemePercent57WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent57StaysVerbatimNavigates')) -Message 'the percent57 window case never ran: FileLinkWithPercent57StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent58StaysVerbatim')) -Message 'the file-scheme-percent58 case never ran: FileSchemePercent58StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent58StaysVerbatim')) -Message 'the drive-percent58 case never ran: DrivePercent58StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent58WithLocationStaysVerbatim')) -Message 'the bare-percent58-with-location case never ran: BarePercent58WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent58StaysVerbatim')) -Message 'the lowercase-percent58 case never ran: LowercasePercent58StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent58WithLocationStaysVerbatim')) -Message 'the file-scheme-percent58-with-location case never ran: FileSchemePercent58WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent58StaysVerbatimNavigates')) -Message 'the percent58 window case never ran: FileLinkWithPercent58StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent59StaysVerbatim')) -Message 'the file-scheme-percent59 case never ran: FileSchemePercent59StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent59StaysVerbatim')) -Message 'the drive-percent59 case never ran: DrivePercent59StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent59WithLocationStaysVerbatim')) -Message 'the bare-percent59-with-location case never ran: BarePercent59WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent59StaysVerbatim')) -Message 'the lowercase-percent59 case never ran: LowercasePercent59StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent59WithLocationStaysVerbatim')) -Message 'the file-scheme-percent59-with-location case never ran: FileSchemePercent59WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent59StaysVerbatimNavigates')) -Message 'the percent59 window case never ran: FileLinkWithPercent59StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5AStaysVerbatim')) -Message 'the file-scheme-percent5A case never ran: FileSchemePercent5AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent5AStaysVerbatim')) -Message 'the drive-percent5A case never ran: DrivePercent5AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent5AWithLocationStaysVerbatim')) -Message 'the bare-percent5A-with-location case never ran: BarePercent5AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent5AStaysVerbatim')) -Message 'the lowercase-percent5A case never ran: LowercasePercent5AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5AWithLocationStaysVerbatim')) -Message 'the file-scheme-percent5A-with-location case never ran: FileSchemePercent5AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent5AStaysVerbatimNavigates')) -Message 'the percent5A window case never ran: FileLinkWithPercent5AStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5BStaysVerbatim')) -Message 'the file-scheme-percent5B case never ran: FileSchemePercent5BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent5BStaysVerbatim')) -Message 'the drive-percent5B case never ran: DrivePercent5BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent5BWithLocationStaysVerbatim')) -Message 'the bare-percent5B-with-location case never ran: BarePercent5BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent5BStaysVerbatim')) -Message 'the lowercase-percent5B case never ran: LowercasePercent5BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5BWithLocationStaysVerbatim')) -Message 'the file-scheme-percent5B-with-location case never ran: FileSchemePercent5BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent5BStaysVerbatimNavigates')) -Message 'the percent5B window case never ran: FileLinkWithPercent5BStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5CStaysVerbatim')) -Message 'the file-scheme-percent5C case never ran: FileSchemePercent5CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent5CStaysVerbatim')) -Message 'the drive-percent5C case never ran: DrivePercent5CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent5CWithLocationStaysVerbatim')) -Message 'the bare-percent5C-with-location case never ran: BarePercent5CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent5CStaysVerbatim')) -Message 'the lowercase-percent5C case never ran: LowercasePercent5CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5CWithLocationStaysVerbatim')) -Message 'the file-scheme-percent5C-with-location case never ran: FileSchemePercent5CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent5CStaysVerbatimNavigates')) -Message 'the percent5C window case never ran: FileLinkWithPercent5CStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5DStaysVerbatim')) -Message 'the file-scheme-percent5D case never ran: FileSchemePercent5DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent5DStaysVerbatim')) -Message 'the drive-percent5D case never ran: DrivePercent5DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent5DWithLocationStaysVerbatim')) -Message 'the bare-percent5D-with-location case never ran: BarePercent5DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent5DStaysVerbatim')) -Message 'the lowercase-percent5D case never ran: LowercasePercent5DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5DWithLocationStaysVerbatim')) -Message 'the file-scheme-percent5D-with-location case never ran: FileSchemePercent5DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent5DStaysVerbatimNavigates')) -Message 'the percent5D window case never ran: FileLinkWithPercent5DStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5EStaysVerbatim')) -Message 'the file-scheme-percent5E case never ran: FileSchemePercent5EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent5EStaysVerbatim')) -Message 'the drive-percent5E case never ran: DrivePercent5EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent5EWithLocationStaysVerbatim')) -Message 'the bare-percent5E-with-location case never ran: BarePercent5EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LowercasePercent5EStaysVerbatim')) -Message 'the lowercase-percent5E case never ran: LowercasePercent5EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent5EWithLocationStaysVerbatim')) -Message 'the file-scheme-percent5E-with-location case never ran: FileSchemePercent5EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent5EStaysVerbatimNavigates')) -Message 'the percent5E window case never ran: FileLinkWithPercent5EStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent60StaysVerbatim')) -Message 'the file-scheme-percent60 case never ran: FileSchemePercent60StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent60StaysVerbatim')) -Message 'the drive-percent60 case never ran: DrivePercent60StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent60WithLocationStaysVerbatim')) -Message 'the bare-percent60-with-location case never ran: BarePercent60WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent60WithLocationStaysVerbatim')) -Message 'the drive-percent60-with-location case never ran: DrivePercent60WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent60WithLocationStaysVerbatim')) -Message 'the file-scheme-percent60-with-location case never ran: FileSchemePercent60WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent60StaysVerbatimNavigates')) -Message 'the percent60 window case never ran: FileLinkWithPercent60StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent61StaysVerbatim')) -Message 'the drive-percent61 case never ran: DrivePercent61StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent61WithLocationStaysVerbatim')) -Message 'the bare-percent61-with-location case never ran: BarePercent61WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent61WithLocationStaysVerbatim')) -Message 'the file-scheme-percent61-with-location case never ran: FileSchemePercent61WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent61StaysVerbatimNavigates')) -Message 'the percent61 window case never ran: FileLinkWithPercent61StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent62StaysVerbatim')) -Message 'the drive-percent62 case never ran: DrivePercent62StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent62WithLocationStaysVerbatim')) -Message 'the bare-percent62-with-location case never ran: BarePercent62WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent62WithLocationStaysVerbatim')) -Message 'the file-scheme-percent62-with-location case never ran: FileSchemePercent62WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent62StaysVerbatimNavigates')) -Message 'the percent62 window case never ran: FileLinkWithPercent62StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent63StaysVerbatim')) -Message 'the drive-percent63 case never ran: DrivePercent63StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent63WithLocationStaysVerbatim')) -Message 'the bare-percent63-with-location case never ran: BarePercent63WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent63WithLocationStaysVerbatim')) -Message 'the file-scheme-percent63-with-location case never ran: FileSchemePercent63WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent63StaysVerbatimNavigates')) -Message 'the percent63 window case never ran: FileLinkWithPercent63StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent64StaysVerbatim')) -Message 'the drive-percent64 case never ran: DrivePercent64StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent64WithLocationStaysVerbatim')) -Message 'the bare-percent64-with-location case never ran: BarePercent64WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent64WithLocationStaysVerbatim')) -Message 'the file-scheme-percent64-with-location case never ran: FileSchemePercent64WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent64StaysVerbatimNavigates')) -Message 'the percent64 window case never ran: FileLinkWithPercent64StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent65StaysVerbatim')) -Message 'the drive-percent65 case never ran: DrivePercent65StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent65WithLocationStaysVerbatim')) -Message 'the bare-percent65-with-location case never ran: BarePercent65WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent65WithLocationStaysVerbatim')) -Message 'the file-scheme-percent65-with-location case never ran: FileSchemePercent65WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent65StaysVerbatimNavigates')) -Message 'the percent65 window case never ran: FileLinkWithPercent65StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent66StaysVerbatim')) -Message 'the drive-percent66 case never ran: DrivePercent66StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent66WithLocationStaysVerbatim')) -Message 'the bare-percent66-with-location case never ran: BarePercent66WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent66WithLocationStaysVerbatim')) -Message 'the file-scheme-percent66-with-location case never ran: FileSchemePercent66WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent66StaysVerbatimNavigates')) -Message 'the percent66 window case never ran: FileLinkWithPercent66StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent67StaysVerbatim')) -Message 'the drive-percent67 case never ran: DrivePercent67StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent67WithLocationStaysVerbatim')) -Message 'the bare-percent67-with-location case never ran: BarePercent67WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent67WithLocationStaysVerbatim')) -Message 'the file-scheme-percent67-with-location case never ran: FileSchemePercent67WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent67StaysVerbatimNavigates')) -Message 'the percent67 window case never ran: FileLinkWithPercent67StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent68StaysVerbatim')) -Message 'the drive-percent68 case never ran: DrivePercent68StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent68WithLocationStaysVerbatim')) -Message 'the bare-percent68-with-location case never ran: BarePercent68WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent68WithLocationStaysVerbatim')) -Message 'the file-scheme-percent68-with-location case never ran: FileSchemePercent68WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent68StaysVerbatimNavigates')) -Message 'the percent68 window case never ran: FileLinkWithPercent68StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent69StaysVerbatim')) -Message 'the drive-percent69 case never ran: DrivePercent69StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent69WithLocationStaysVerbatim')) -Message 'the bare-percent69-with-location case never ran: BarePercent69WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent69WithLocationStaysVerbatim')) -Message 'the file-scheme-percent69-with-location case never ran: FileSchemePercent69WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent69StaysVerbatimNavigates')) -Message 'the percent69 window case never ran: FileLinkWithPercent69StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent6AStaysVerbatim')) -Message 'the drive-percent6A case never ran: DrivePercent6AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent6AWithLocationStaysVerbatim')) -Message 'the bare-percent6A-with-location case never ran: BarePercent6AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent6AWithLocationStaysVerbatim')) -Message 'the file-scheme-percent6A-with-location case never ran: FileSchemePercent6AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent6AStaysVerbatimNavigates')) -Message 'the percent6A window case never ran: FileLinkWithPercent6AStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent6BStaysVerbatim')) -Message 'the drive-percent6B case never ran: DrivePercent6BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent6BWithLocationStaysVerbatim')) -Message 'the bare-percent6B-with-location case never ran: BarePercent6BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent6BWithLocationStaysVerbatim')) -Message 'the file-scheme-percent6B-with-location case never ran: FileSchemePercent6BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent6BStaysVerbatimNavigates')) -Message 'the percent6B window case never ran: FileLinkWithPercent6BStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent6CStaysVerbatim')) -Message 'the drive-percent6C case never ran: DrivePercent6CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent6CWithLocationStaysVerbatim')) -Message 'the bare-percent6C-with-location case never ran: BarePercent6CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent6CWithLocationStaysVerbatim')) -Message 'the file-scheme-percent6C-with-location case never ran: FileSchemePercent6CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent6CStaysVerbatimNavigates')) -Message 'the percent6C window case never ran: FileLinkWithPercent6CStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent6DStaysVerbatim')) -Message 'the drive-percent6D case never ran: DrivePercent6DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent6DWithLocationStaysVerbatim')) -Message 'the bare-percent6D-with-location case never ran: BarePercent6DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent6DWithLocationStaysVerbatim')) -Message 'the file-scheme-percent6D-with-location case never ran: FileSchemePercent6DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent6DStaysVerbatimNavigates')) -Message 'the percent6D window case never ran: FileLinkWithPercent6DStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent6EStaysVerbatim')) -Message 'the drive-percent6E case never ran: DrivePercent6EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent6EWithLocationStaysVerbatim')) -Message 'the bare-percent6E-with-location case never ran: BarePercent6EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent6EWithLocationStaysVerbatim')) -Message 'the file-scheme-percent6E-with-location case never ran: FileSchemePercent6EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent6EStaysVerbatimNavigates')) -Message 'the percent6E window case never ran: FileLinkWithPercent6EStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent6FStaysVerbatim')) -Message 'the drive-percent6F case never ran: DrivePercent6FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent6FWithLocationStaysVerbatim')) -Message 'the bare-percent6F-with-location case never ran: BarePercent6FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent6FWithLocationStaysVerbatim')) -Message 'the file-scheme-percent6F-with-location case never ran: FileSchemePercent6FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent6FStaysVerbatimNavigates')) -Message 'the percent6F window case never ran: FileLinkWithPercent6FStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent70StaysVerbatim')) -Message 'the drive-percent70 case never ran: DrivePercent70StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent70WithLocationStaysVerbatim')) -Message 'the bare-percent70-with-location case never ran: BarePercent70WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent70WithLocationStaysVerbatim')) -Message 'the file-scheme-percent70-with-location case never ran: FileSchemePercent70WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent70StaysVerbatimNavigates')) -Message 'the percent70 window case never ran: FileLinkWithPercent70StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent71StaysVerbatim')) -Message 'the drive-percent71 case never ran: DrivePercent71StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent71WithLocationStaysVerbatim')) -Message 'the bare-percent71-with-location case never ran: BarePercent71WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent71WithLocationStaysVerbatim')) -Message 'the file-scheme-percent71-with-location case never ran: FileSchemePercent71WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent71StaysVerbatimNavigates')) -Message 'the percent71 window case never ran: FileLinkWithPercent71StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent72StaysVerbatim')) -Message 'the drive-percent72 case never ran: DrivePercent72StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent72WithLocationStaysVerbatim')) -Message 'the bare-percent72-with-location case never ran: BarePercent72WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent72WithLocationStaysVerbatim')) -Message 'the file-scheme-percent72-with-location case never ran: FileSchemePercent72WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent72StaysVerbatimNavigates')) -Message 'the percent72 window case never ran: FileLinkWithPercent72StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent73StaysVerbatim')) -Message 'the drive-percent73 case never ran: DrivePercent73StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent73WithLocationStaysVerbatim')) -Message 'the bare-percent73-with-location case never ran: BarePercent73WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent73WithLocationStaysVerbatim')) -Message 'the file-scheme-percent73-with-location case never ran: FileSchemePercent73WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent73StaysVerbatimNavigates')) -Message 'the percent73 window case never ran: FileLinkWithPercent73StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent74StaysVerbatim')) -Message 'the drive-percent74 case never ran: DrivePercent74StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent74WithLocationStaysVerbatim')) -Message 'the bare-percent74-with-location case never ran: BarePercent74WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent74WithLocationStaysVerbatim')) -Message 'the file-scheme-percent74-with-location case never ran: FileSchemePercent74WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent74StaysVerbatimNavigates')) -Message 'the percent74 window case never ran: FileLinkWithPercent74StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent75StaysVerbatim')) -Message 'the drive-percent75 case never ran: DrivePercent75StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent75WithLocationStaysVerbatim')) -Message 'the bare-percent75-with-location case never ran: BarePercent75WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent75WithLocationStaysVerbatim')) -Message 'the file-scheme-percent75-with-location case never ran: FileSchemePercent75WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent75StaysVerbatimNavigates')) -Message 'the percent75 window case never ran: FileLinkWithPercent75StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent76StaysVerbatim')) -Message 'the drive-percent76 case never ran: DrivePercent76StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent76WithLocationStaysVerbatim')) -Message 'the bare-percent76-with-location case never ran: BarePercent76WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent76WithLocationStaysVerbatim')) -Message 'the file-scheme-percent76-with-location case never ran: FileSchemePercent76WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent76StaysVerbatimNavigates')) -Message 'the percent76 window case never ran: FileLinkWithPercent76StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent77StaysVerbatim')) -Message 'the drive-percent77 case never ran: DrivePercent77StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent77WithLocationStaysVerbatim')) -Message 'the bare-percent77-with-location case never ran: BarePercent77WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent77WithLocationStaysVerbatim')) -Message 'the file-scheme-percent77-with-location case never ran: FileSchemePercent77WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent77StaysVerbatimNavigates')) -Message 'the percent77 window case never ran: FileLinkWithPercent77StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent78StaysVerbatim')) -Message 'the drive-percent78 case never ran: DrivePercent78StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent78WithLocationStaysVerbatim')) -Message 'the bare-percent78-with-location case never ran: BarePercent78WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent78WithLocationStaysVerbatim')) -Message 'the file-scheme-percent78-with-location case never ran: FileSchemePercent78WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent78StaysVerbatimNavigates')) -Message 'the percent78 window case never ran: FileLinkWithPercent78StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent79StaysVerbatim')) -Message 'the drive-percent79 case never ran: DrivePercent79StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent79WithLocationStaysVerbatim')) -Message 'the bare-percent79-with-location case never ran: BarePercent79WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent79WithLocationStaysVerbatim')) -Message 'the file-scheme-percent79-with-location case never ran: FileSchemePercent79WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent79StaysVerbatimNavigates')) -Message 'the percent79 window case never ran: FileLinkWithPercent79StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent7AStaysVerbatim')) -Message 'the drive-percent7A case never ran: DrivePercent7AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent7AWithLocationStaysVerbatim')) -Message 'the bare-percent7A-with-location case never ran: BarePercent7AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent7AWithLocationStaysVerbatim')) -Message 'the file-scheme-percent7A-with-location case never ran: FileSchemePercent7AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent7AStaysVerbatimNavigates')) -Message 'the percent7A window case never ran: FileLinkWithPercent7AStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent7BStaysVerbatim')) -Message 'the drive-percent7B case never ran: DrivePercent7BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent7BWithLocationStaysVerbatim')) -Message 'the bare-percent7B-with-location case never ran: BarePercent7BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent7BWithLocationStaysVerbatim')) -Message 'the file-scheme-percent7B-with-location case never ran: FileSchemePercent7BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent7BStaysVerbatimNavigates')) -Message 'the percent7B window case never ran: FileLinkWithPercent7BStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent7CStaysVerbatim')) -Message 'the drive-percent7C case never ran: DrivePercent7CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent7CWithLocationStaysVerbatim')) -Message 'the bare-percent7C-with-location case never ran: BarePercent7CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent7CWithLocationStaysVerbatim')) -Message 'the file-scheme-percent7C-with-location case never ran: FileSchemePercent7CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent7CStaysVerbatimNavigates')) -Message 'the percent7C window case never ran: FileLinkWithPercent7CStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent7DStaysVerbatim')) -Message 'the drive-percent7D case never ran: DrivePercent7DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent7DWithLocationStaysVerbatim')) -Message 'the bare-percent7D-with-location case never ran: BarePercent7DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent7DWithLocationStaysVerbatim')) -Message 'the file-scheme-percent7D-with-location case never ran: FileSchemePercent7DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent7DStaysVerbatimNavigates')) -Message 'the percent7D window case never ran: FileLinkWithPercent7DStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent7FStaysVerbatim')) -Message 'the file-scheme-percent7F case never ran: FileSchemePercent7FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent7FStaysVerbatim')) -Message 'the drive-percent7F case never ran: DrivePercent7FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent7FWithLocationStaysVerbatim')) -Message 'the bare-percent7F-with-location case never ran: BarePercent7FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent7FWithLocationStaysVerbatim')) -Message 'the file-scheme-percent7F-with-location case never ran: FileSchemePercent7FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent7FStaysVerbatimNavigates')) -Message 'the percent7F window case never ran: FileLinkWithPercent7FStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent80StaysVerbatim')) -Message 'the file-scheme-percent80 case never ran: FileSchemePercent80StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent80StaysVerbatim')) -Message 'the drive-percent80 case never ran: DrivePercent80StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent80WithLocationStaysVerbatim')) -Message 'the bare-percent80-with-location case never ran: BarePercent80WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent80WithLocationStaysVerbatim')) -Message 'the file-scheme-percent80-with-location case never ran: FileSchemePercent80WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent80StaysVerbatimNavigates')) -Message 'the percent80 window case never ran: FileLinkWithPercent80StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent81StaysVerbatim')) -Message 'the file-scheme-percent81 case never ran: FileSchemePercent81StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent81StaysVerbatim')) -Message 'the drive-percent81 case never ran: DrivePercent81StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent81WithLocationStaysVerbatim')) -Message 'the bare-percent81-with-location case never ran: BarePercent81WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent81WithLocationStaysVerbatim')) -Message 'the file-scheme-percent81-with-location case never ran: FileSchemePercent81WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent81StaysVerbatimNavigates')) -Message 'the percent81 window case never ran: FileLinkWithPercent81StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent82StaysVerbatim')) -Message 'the file-scheme-percent82 case never ran: FileSchemePercent82StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent82StaysVerbatim')) -Message 'the drive-percent82 case never ran: DrivePercent82StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent82WithLocationStaysVerbatim')) -Message 'the bare-percent82-with-location case never ran: BarePercent82WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent82WithLocationStaysVerbatim')) -Message 'the file-scheme-percent82-with-location case never ran: FileSchemePercent82WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent82StaysVerbatimNavigates')) -Message 'the percent82 window case never ran: FileLinkWithPercent82StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent83StaysVerbatim')) -Message 'the file-scheme-percent83 case never ran: FileSchemePercent83StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent83StaysVerbatim')) -Message 'the drive-percent83 case never ran: DrivePercent83StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent83WithLocationStaysVerbatim')) -Message 'the bare-percent83-with-location case never ran: BarePercent83WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent83WithLocationStaysVerbatim')) -Message 'the file-scheme-percent83-with-location case never ran: FileSchemePercent83WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent83StaysVerbatimNavigates')) -Message 'the percent83 window case never ran: FileLinkWithPercent83StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent84StaysVerbatim')) -Message 'the file-scheme-percent84 case never ran: FileSchemePercent84StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent84StaysVerbatim')) -Message 'the drive-percent84 case never ran: DrivePercent84StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent84WithLocationStaysVerbatim')) -Message 'the bare-percent84-with-location case never ran: BarePercent84WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent84WithLocationStaysVerbatim')) -Message 'the file-scheme-percent84-with-location case never ran: FileSchemePercent84WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent84StaysVerbatimNavigates')) -Message 'the percent84 window case never ran: FileLinkWithPercent84StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent85StaysVerbatim')) -Message 'the file-scheme-percent85 case never ran: FileSchemePercent85StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent85StaysVerbatim')) -Message 'the drive-percent85 case never ran: DrivePercent85StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent85WithLocationStaysVerbatim')) -Message 'the bare-percent85-with-location case never ran: BarePercent85WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent85WithLocationStaysVerbatim')) -Message 'the file-scheme-percent85-with-location case never ran: FileSchemePercent85WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent85StaysVerbatimNavigates')) -Message 'the percent85 window case never ran: FileLinkWithPercent85StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent86StaysVerbatim')) -Message 'the file-scheme-percent86 case never ran: FileSchemePercent86StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent86StaysVerbatim')) -Message 'the drive-percent86 case never ran: DrivePercent86StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent86WithLocationStaysVerbatim')) -Message 'the bare-percent86-with-location case never ran: BarePercent86WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent86WithLocationStaysVerbatim')) -Message 'the file-scheme-percent86-with-location case never ran: FileSchemePercent86WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent86StaysVerbatimNavigates')) -Message 'the percent86 window case never ran: FileLinkWithPercent86StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent87StaysVerbatim')) -Message 'the file-scheme-percent87 case never ran: FileSchemePercent87StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent87StaysVerbatim')) -Message 'the drive-percent87 case never ran: DrivePercent87StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent87WithLocationStaysVerbatim')) -Message 'the bare-percent87-with-location case never ran: BarePercent87WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent87WithLocationStaysVerbatim')) -Message 'the file-scheme-percent87-with-location case never ran: FileSchemePercent87WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent87StaysVerbatimNavigates')) -Message 'the percent87 window case never ran: FileLinkWithPercent87StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent88StaysVerbatim')) -Message 'the file-scheme-percent88 case never ran: FileSchemePercent88StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent88StaysVerbatim')) -Message 'the drive-percent88 case never ran: DrivePercent88StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent88WithLocationStaysVerbatim')) -Message 'the bare-percent88-with-location case never ran: BarePercent88WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent88WithLocationStaysVerbatim')) -Message 'the file-scheme-percent88-with-location case never ran: FileSchemePercent88WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent88StaysVerbatimNavigates')) -Message 'the percent88 window case never ran: FileLinkWithPercent88StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent89StaysVerbatim')) -Message 'the file-scheme-percent89 case never ran: FileSchemePercent89StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent89StaysVerbatim')) -Message 'the drive-percent89 case never ran: DrivePercent89StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent89WithLocationStaysVerbatim')) -Message 'the bare-percent89-with-location case never ran: BarePercent89WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent89WithLocationStaysVerbatim')) -Message 'the file-scheme-percent89-with-location case never ran: FileSchemePercent89WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent89StaysVerbatimNavigates')) -Message 'the percent89 window case never ran: FileLinkWithPercent89StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8AStaysVerbatim')) -Message 'the file-scheme-percent8a case never ran: FileSchemePercent8AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent8AStaysVerbatim')) -Message 'the drive-percent8a case never ran: DrivePercent8AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent8AWithLocationStaysVerbatim')) -Message 'the bare-percent8a-with-location case never ran: BarePercent8AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8AWithLocationStaysVerbatim')) -Message 'the file-scheme-percent8a-with-location case never ran: FileSchemePercent8AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent8AStaysVerbatimNavigates')) -Message 'the percent8a window case never ran: FileLinkWithPercent8AStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8BStaysVerbatim')) -Message 'the file-scheme-percent8b case never ran: FileSchemePercent8BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent8BStaysVerbatim')) -Message 'the drive-percent8b case never ran: DrivePercent8BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent8BWithLocationStaysVerbatim')) -Message 'the bare-percent8b-with-location case never ran: BarePercent8BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8BWithLocationStaysVerbatim')) -Message 'the file-scheme-percent8b-with-location case never ran: FileSchemePercent8BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent8BStaysVerbatimNavigates')) -Message 'the percent8b window case never ran: FileLinkWithPercent8BStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8CStaysVerbatim')) -Message 'the file-scheme-percent8c case never ran: FileSchemePercent8CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent8CStaysVerbatim')) -Message 'the drive-percent8c case never ran: DrivePercent8CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent8CWithLocationStaysVerbatim')) -Message 'the bare-percent8c-with-location case never ran: BarePercent8CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8CWithLocationStaysVerbatim')) -Message 'the file-scheme-percent8c-with-location case never ran: FileSchemePercent8CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent8CStaysVerbatimNavigates')) -Message 'the percent8c window case never ran: FileLinkWithPercent8CStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8DStaysVerbatim')) -Message 'the file-scheme-percent8d case never ran: FileSchemePercent8DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent8DStaysVerbatim')) -Message 'the drive-percent8d case never ran: DrivePercent8DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent8DWithLocationStaysVerbatim')) -Message 'the bare-percent8d-with-location case never ran: BarePercent8DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8DWithLocationStaysVerbatim')) -Message 'the file-scheme-percent8d-with-location case never ran: FileSchemePercent8DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent8DStaysVerbatimNavigates')) -Message 'the percent8d window case never ran: FileLinkWithPercent8DStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8EStaysVerbatim')) -Message 'the file-scheme-percent8e case never ran: FileSchemePercent8EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent8EStaysVerbatim')) -Message 'the drive-percent8e case never ran: DrivePercent8EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent8EWithLocationStaysVerbatim')) -Message 'the bare-percent8e-with-location case never ran: BarePercent8EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8EWithLocationStaysVerbatim')) -Message 'the file-scheme-percent8e-with-location case never ran: FileSchemePercent8EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent8EStaysVerbatimNavigates')) -Message 'the percent8e window case never ran: FileLinkWithPercent8EStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8FStaysVerbatim')) -Message 'the file-scheme-percent8f case never ran: FileSchemePercent8FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent8FStaysVerbatim')) -Message 'the drive-percent8f case never ran: DrivePercent8FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent8FWithLocationStaysVerbatim')) -Message 'the bare-percent8f-with-location case never ran: BarePercent8FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent8FWithLocationStaysVerbatim')) -Message 'the file-scheme-percent8f-with-location case never ran: FileSchemePercent8FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent8FStaysVerbatimNavigates')) -Message 'the percent8f window case never ran: FileLinkWithPercent8FStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent90StaysVerbatim')) -Message 'the file-scheme-percent90 case never ran: FileSchemePercent90StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent90StaysVerbatim')) -Message 'the drive-percent90 case never ran: DrivePercent90StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent90WithLocationStaysVerbatim')) -Message 'the bare-percent90-with-location case never ran: BarePercent90WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent90WithLocationStaysVerbatim')) -Message 'the file-scheme-percent90-with-location case never ran: FileSchemePercent90WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent90StaysVerbatimNavigates')) -Message 'the percent90 window case never ran: FileLinkWithPercent90StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent91StaysVerbatim')) -Message 'the file-scheme-percent91 case never ran: FileSchemePercent91StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent91StaysVerbatim')) -Message 'the drive-percent91 case never ran: DrivePercent91StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent91WithLocationStaysVerbatim')) -Message 'the bare-percent91-with-location case never ran: BarePercent91WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent91WithLocationStaysVerbatim')) -Message 'the file-scheme-percent91-with-location case never ran: FileSchemePercent91WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent91StaysVerbatimNavigates')) -Message 'the percent91 window case never ran: FileLinkWithPercent91StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent92StaysVerbatim')) -Message 'the file-scheme-percent92 case never ran: FileSchemePercent92StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent92StaysVerbatim')) -Message 'the drive-percent92 case never ran: DrivePercent92StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent92WithLocationStaysVerbatim')) -Message 'the bare-percent92-with-location case never ran: BarePercent92WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent92WithLocationStaysVerbatim')) -Message 'the file-scheme-percent92-with-location case never ran: FileSchemePercent92WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent92StaysVerbatimNavigates')) -Message 'the percent92 window case never ran: FileLinkWithPercent92StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent93StaysVerbatim')) -Message 'the file-scheme-percent93 case never ran: FileSchemePercent93StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent93StaysVerbatim')) -Message 'the drive-percent93 case never ran: DrivePercent93StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent93WithLocationStaysVerbatim')) -Message 'the bare-percent93-with-location case never ran: BarePercent93WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent93WithLocationStaysVerbatim')) -Message 'the file-scheme-percent93-with-location case never ran: FileSchemePercent93WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent93StaysVerbatimNavigates')) -Message 'the percent93 window case never ran: FileLinkWithPercent93StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent94StaysVerbatim')) -Message 'the file-scheme-percent94 case never ran: FileSchemePercent94StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent94StaysVerbatim')) -Message 'the drive-percent94 case never ran: DrivePercent94StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent94WithLocationStaysVerbatim')) -Message 'the bare-percent94-with-location case never ran: BarePercent94WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent94WithLocationStaysVerbatim')) -Message 'the file-scheme-percent94-with-location case never ran: FileSchemePercent94WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent94StaysVerbatimNavigates')) -Message 'the percent94 window case never ran: FileLinkWithPercent94StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent95StaysVerbatim')) -Message 'the file-scheme-percent95 case never ran: FileSchemePercent95StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent95StaysVerbatim')) -Message 'the drive-percent95 case never ran: DrivePercent95StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent95WithLocationStaysVerbatim')) -Message 'the bare-percent95-with-location case never ran: BarePercent95WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent95WithLocationStaysVerbatim')) -Message 'the file-scheme-percent95-with-location case never ran: FileSchemePercent95WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent95StaysVerbatimNavigates')) -Message 'the percent95 window case never ran: FileLinkWithPercent95StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent96StaysVerbatim')) -Message 'the file-scheme-percent96 case never ran: FileSchemePercent96StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent96StaysVerbatim')) -Message 'the drive-percent96 case never ran: DrivePercent96StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent96WithLocationStaysVerbatim')) -Message 'the bare-percent96-with-location case never ran: BarePercent96WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent96WithLocationStaysVerbatim')) -Message 'the file-scheme-percent96-with-location case never ran: FileSchemePercent96WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent96StaysVerbatimNavigates')) -Message 'the percent96 window case never ran: FileLinkWithPercent96StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent97StaysVerbatim')) -Message 'the file-scheme-percent97 case never ran: FileSchemePercent97StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent97StaysVerbatim')) -Message 'the drive-percent97 case never ran: DrivePercent97StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent97WithLocationStaysVerbatim')) -Message 'the bare-percent97-with-location case never ran: BarePercent97WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent97WithLocationStaysVerbatim')) -Message 'the file-scheme-percent97-with-location case never ran: FileSchemePercent97WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent97StaysVerbatimNavigates')) -Message 'the percent97 window case never ran: FileLinkWithPercent97StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent98StaysVerbatim')) -Message 'the file-scheme-percent98 case never ran: FileSchemePercent98StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent98StaysVerbatim')) -Message 'the drive-percent98 case never ran: DrivePercent98StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent98WithLocationStaysVerbatim')) -Message 'the bare-percent98-with-location case never ran: BarePercent98WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent98WithLocationStaysVerbatim')) -Message 'the file-scheme-percent98-with-location case never ran: FileSchemePercent98WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent98StaysVerbatimNavigates')) -Message 'the percent98 window case never ran: FileLinkWithPercent98StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent99StaysVerbatim')) -Message 'the file-scheme-percent99 case never ran: FileSchemePercent99StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent99StaysVerbatim')) -Message 'the drive-percent99 case never ran: DrivePercent99StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent99WithLocationStaysVerbatim')) -Message 'the bare-percent99-with-location case never ran: BarePercent99WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent99WithLocationStaysVerbatim')) -Message 'the file-scheme-percent99-with-location case never ran: FileSchemePercent99WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent99StaysVerbatimNavigates')) -Message 'the percent99 window case never ran: FileLinkWithPercent99StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9AStaysVerbatim')) -Message 'the file-scheme-percent9a case never ran: FileSchemePercent9AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent9AStaysVerbatim')) -Message 'the drive-percent9a case never ran: DrivePercent9AStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent9AWithLocationStaysVerbatim')) -Message 'the bare-percent9a-with-location case never ran: BarePercent9AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9AWithLocationStaysVerbatim')) -Message 'the file-scheme-percent9a-with-location case never ran: FileSchemePercent9AWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent9AStaysVerbatimNavigates')) -Message 'the percent9a window case never ran: FileLinkWithPercent9AStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9BStaysVerbatim')) -Message 'the file-scheme-percent9b case never ran: FileSchemePercent9BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent9BStaysVerbatim')) -Message 'the drive-percent9b case never ran: DrivePercent9BStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent9BWithLocationStaysVerbatim')) -Message 'the bare-percent9b-with-location case never ran: BarePercent9BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9BWithLocationStaysVerbatim')) -Message 'the file-scheme-percent9b-with-location case never ran: FileSchemePercent9BWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent9BStaysVerbatimNavigates')) -Message 'the percent9b window case never ran: FileLinkWithPercent9BStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9CStaysVerbatim')) -Message 'the file-scheme-percent9c case never ran: FileSchemePercent9CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent9CStaysVerbatim')) -Message 'the drive-percent9c case never ran: DrivePercent9CStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent9CWithLocationStaysVerbatim')) -Message 'the bare-percent9c-with-location case never ran: BarePercent9CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9CWithLocationStaysVerbatim')) -Message 'the file-scheme-percent9c-with-location case never ran: FileSchemePercent9CWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent9CStaysVerbatimNavigates')) -Message 'the percent9c window case never ran: FileLinkWithPercent9CStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9DStaysVerbatim')) -Message 'the file-scheme-percent9d case never ran: FileSchemePercent9DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent9DStaysVerbatim')) -Message 'the drive-percent9d case never ran: DrivePercent9DStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent9DWithLocationStaysVerbatim')) -Message 'the bare-percent9d-with-location case never ran: BarePercent9DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9DWithLocationStaysVerbatim')) -Message 'the file-scheme-percent9d-with-location case never ran: FileSchemePercent9DWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent9DStaysVerbatimNavigates')) -Message 'the percent9d window case never ran: FileLinkWithPercent9DStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9EStaysVerbatim')) -Message 'the file-scheme-percent9e case never ran: FileSchemePercent9EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent9EStaysVerbatim')) -Message 'the drive-percent9e case never ran: DrivePercent9EStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent9EWithLocationStaysVerbatim')) -Message 'the bare-percent9e-with-location case never ran: BarePercent9EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9EWithLocationStaysVerbatim')) -Message 'the file-scheme-percent9e-with-location case never ran: FileSchemePercent9EWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent9EStaysVerbatimNavigates')) -Message 'the percent9e window case never ran: FileLinkWithPercent9EStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9FStaysVerbatim')) -Message 'the file-scheme-percent9f case never ran: FileSchemePercent9FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent9FStaysVerbatim')) -Message 'the drive-percent9f case never ran: DrivePercent9FStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent9FWithLocationStaysVerbatim')) -Message 'the bare-percent9f-with-location case never ran: BarePercent9FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent9FWithLocationStaysVerbatim')) -Message 'the file-scheme-percent9f-with-location case never ran: FileSchemePercent9FWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent9FStaysVerbatimNavigates')) -Message 'the percent9f window case never ran: FileLinkWithPercent9FStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA0StaysVerbatim')) -Message 'the file-scheme-percenta0 case never ran: FileSchemePercentA0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA0StaysVerbatim')) -Message 'the drive-percenta0 case never ran: DrivePercentA0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA0WithLocationStaysVerbatim')) -Message 'the bare-percenta0-with-location case never ran: BarePercentA0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA0WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta0-with-location case never ran: FileSchemePercentA0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA0StaysVerbatimNavigates')) -Message 'the percenta0 window case never ran: FileLinkWithPercentA0StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA1StaysVerbatim')) -Message 'the file-scheme-percenta1 case never ran: FileSchemePercentA1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA1StaysVerbatim')) -Message 'the drive-percenta1 case never ran: DrivePercentA1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA1WithLocationStaysVerbatim')) -Message 'the bare-percenta1-with-location case never ran: BarePercentA1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA1WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta1-with-location case never ran: FileSchemePercentA1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA1StaysVerbatimNavigates')) -Message 'the percenta1 window case never ran: FileLinkWithPercentA1StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA2StaysVerbatim')) -Message 'the file-scheme-percenta2 case never ran: FileSchemePercentA2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA2StaysVerbatim')) -Message 'the drive-percenta2 case never ran: DrivePercentA2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA2WithLocationStaysVerbatim')) -Message 'the bare-percenta2-with-location case never ran: BarePercentA2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA2WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta2-with-location case never ran: FileSchemePercentA2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA2StaysVerbatimNavigates')) -Message 'the percenta2 window case never ran: FileLinkWithPercentA2StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA3StaysVerbatim')) -Message 'the file-scheme-percenta3 case never ran: FileSchemePercentA3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA3StaysVerbatim')) -Message 'the drive-percenta3 case never ran: DrivePercentA3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA3WithLocationStaysVerbatim')) -Message 'the bare-percenta3-with-location case never ran: BarePercentA3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA3WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta3-with-location case never ran: FileSchemePercentA3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA3StaysVerbatimNavigates')) -Message 'the percenta3 window case never ran: FileLinkWithPercentA3StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA4StaysVerbatim')) -Message 'the file-scheme-percenta4 case never ran: FileSchemePercentA4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA4StaysVerbatim')) -Message 'the drive-percenta4 case never ran: DrivePercentA4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA4WithLocationStaysVerbatim')) -Message 'the bare-percenta4-with-location case never ran: BarePercentA4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA4WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta4-with-location case never ran: FileSchemePercentA4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA4StaysVerbatimNavigates')) -Message 'the percenta4 window case never ran: FileLinkWithPercentA4StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA5StaysVerbatim')) -Message 'the file-scheme-percenta5 case never ran: FileSchemePercentA5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA5StaysVerbatim')) -Message 'the drive-percenta5 case never ran: DrivePercentA5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA5WithLocationStaysVerbatim')) -Message 'the bare-percenta5-with-location case never ran: BarePercentA5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA5WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta5-with-location case never ran: FileSchemePercentA5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA5StaysVerbatimNavigates')) -Message 'the percenta5 window case never ran: FileLinkWithPercentA5StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA6StaysVerbatim')) -Message 'the file-scheme-percenta6 case never ran: FileSchemePercentA6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA6StaysVerbatim')) -Message 'the drive-percenta6 case never ran: DrivePercentA6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA6WithLocationStaysVerbatim')) -Message 'the bare-percenta6-with-location case never ran: BarePercentA6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA6WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta6-with-location case never ran: FileSchemePercentA6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA6StaysVerbatimNavigates')) -Message 'the percenta6 window case never ran: FileLinkWithPercentA6StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA7StaysVerbatim')) -Message 'the file-scheme-percenta7 case never ran: FileSchemePercentA7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA7StaysVerbatim')) -Message 'the drive-percenta7 case never ran: DrivePercentA7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA7WithLocationStaysVerbatim')) -Message 'the bare-percenta7-with-location case never ran: BarePercentA7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA7WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta7-with-location case never ran: FileSchemePercentA7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA7StaysVerbatimNavigates')) -Message 'the percenta7 window case never ran: FileLinkWithPercentA7StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA8StaysVerbatim')) -Message 'the file-scheme-percenta8 case never ran: FileSchemePercentA8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA8StaysVerbatim')) -Message 'the drive-percenta8 case never ran: DrivePercentA8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA8WithLocationStaysVerbatim')) -Message 'the bare-percenta8-with-location case never ran: BarePercentA8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA8WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta8-with-location case never ran: FileSchemePercentA8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA8StaysVerbatimNavigates')) -Message 'the percenta8 window case never ran: FileLinkWithPercentA8StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA9StaysVerbatim')) -Message 'the file-scheme-percenta9 case never ran: FileSchemePercentA9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentA9StaysVerbatim')) -Message 'the drive-percenta9 case never ran: DrivePercentA9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentA9WithLocationStaysVerbatim')) -Message 'the bare-percenta9-with-location case never ran: BarePercentA9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentA9WithLocationStaysVerbatim')) -Message 'the file-scheme-percenta9-with-location case never ran: FileSchemePercentA9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentA9StaysVerbatimNavigates')) -Message 'the percenta9 window case never ran: FileLinkWithPercentA9StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentAAStaysVerbatim')) -Message 'the file-scheme-percentaa case never ran: FileSchemePercentAAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentAAStaysVerbatim')) -Message 'the drive-percentaa case never ran: DrivePercentAAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentAAWithLocationStaysVerbatim')) -Message 'the bare-percentaa-with-location case never ran: BarePercentAAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentAAWithLocationStaysVerbatim')) -Message 'the file-scheme-percentaa-with-location case never ran: FileSchemePercentAAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentAAStaysVerbatimNavigates')) -Message 'the percentaa window case never ran: FileLinkWithPercentAAStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentABStaysVerbatim')) -Message 'the file-scheme-percentab case never ran: FileSchemePercentABStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentABStaysVerbatim')) -Message 'the drive-percentab case never ran: DrivePercentABStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentABWithLocationStaysVerbatim')) -Message 'the bare-percentab-with-location case never ran: BarePercentABWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentABWithLocationStaysVerbatim')) -Message 'the file-scheme-percentab-with-location case never ran: FileSchemePercentABWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentABStaysVerbatimNavigates')) -Message 'the percentab window case never ran: FileLinkWithPercentABStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentACStaysVerbatim')) -Message 'the file-scheme-percentac case never ran: FileSchemePercentACStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentACStaysVerbatim')) -Message 'the drive-percentac case never ran: DrivePercentACStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentACWithLocationStaysVerbatim')) -Message 'the bare-percentac-with-location case never ran: BarePercentACWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentACWithLocationStaysVerbatim')) -Message 'the file-scheme-percentac-with-location case never ran: FileSchemePercentACWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentACStaysVerbatimNavigates')) -Message 'the percentac window case never ran: FileLinkWithPercentACStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentADStaysVerbatim')) -Message 'the file-scheme-percentad case never ran: FileSchemePercentADStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentADStaysVerbatim')) -Message 'the drive-percentad case never ran: DrivePercentADStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentADWithLocationStaysVerbatim')) -Message 'the bare-percentad-with-location case never ran: BarePercentADWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentADWithLocationStaysVerbatim')) -Message 'the file-scheme-percentad-with-location case never ran: FileSchemePercentADWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentADStaysVerbatimNavigates')) -Message 'the percentad window case never ran: FileLinkWithPercentADStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentAEStaysVerbatim')) -Message 'the file-scheme-percentae case never ran: FileSchemePercentAEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentAEStaysVerbatim')) -Message 'the drive-percentae case never ran: DrivePercentAEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentAEWithLocationStaysVerbatim')) -Message 'the bare-percentae-with-location case never ran: BarePercentAEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentAEWithLocationStaysVerbatim')) -Message 'the file-scheme-percentae-with-location case never ran: FileSchemePercentAEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentAEStaysVerbatimNavigates')) -Message 'the percentae window case never ran: FileLinkWithPercentAEStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentAFStaysVerbatim')) -Message 'the file-scheme-percentaf case never ran: FileSchemePercentAFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentAFStaysVerbatim')) -Message 'the drive-percentaf case never ran: DrivePercentAFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentAFWithLocationStaysVerbatim')) -Message 'the bare-percentaf-with-location case never ran: BarePercentAFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentAFWithLocationStaysVerbatim')) -Message 'the file-scheme-percentaf-with-location case never ran: FileSchemePercentAFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentAFStaysVerbatimNavigates')) -Message 'the percentaf window case never ran: FileLinkWithPercentAFStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB0StaysVerbatim')) -Message 'the file-scheme-percentb0 case never ran: FileSchemePercentB0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB0StaysVerbatim')) -Message 'the drive-percentb0 case never ran: DrivePercentB0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB0WithLocationStaysVerbatim')) -Message 'the bare-percentb0-with-location case never ran: BarePercentB0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB0WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb0-with-location case never ran: FileSchemePercentB0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB0StaysVerbatimNavigates')) -Message 'the percentb0 window case never ran: FileLinkWithPercentB0StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB1StaysVerbatim')) -Message 'the file-scheme-percentb1 case never ran: FileSchemePercentB1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB1StaysVerbatim')) -Message 'the drive-percentb1 case never ran: DrivePercentB1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB1WithLocationStaysVerbatim')) -Message 'the bare-percentb1-with-location case never ran: BarePercentB1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB1WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb1-with-location case never ran: FileSchemePercentB1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB1StaysVerbatimNavigates')) -Message 'the percentb1 window case never ran: FileLinkWithPercentB1StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB2StaysVerbatim')) -Message 'the file-scheme-percentb2 case never ran: FileSchemePercentB2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB2StaysVerbatim')) -Message 'the drive-percentb2 case never ran: DrivePercentB2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB2WithLocationStaysVerbatim')) -Message 'the bare-percentb2-with-location case never ran: BarePercentB2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB2WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb2-with-location case never ran: FileSchemePercentB2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB2StaysVerbatimNavigates')) -Message 'the percentb2 window case never ran: FileLinkWithPercentB2StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB3StaysVerbatim')) -Message 'the file-scheme-percentb3 case never ran: FileSchemePercentB3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB3StaysVerbatim')) -Message 'the drive-percentb3 case never ran: DrivePercentB3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB3WithLocationStaysVerbatim')) -Message 'the bare-percentb3-with-location case never ran: BarePercentB3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB3WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb3-with-location case never ran: FileSchemePercentB3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB3StaysVerbatimNavigates')) -Message 'the percentb3 window case never ran: FileLinkWithPercentB3StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB4StaysVerbatim')) -Message 'the file-scheme-percentb4 case never ran: FileSchemePercentB4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB4StaysVerbatim')) -Message 'the drive-percentb4 case never ran: DrivePercentB4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB4WithLocationStaysVerbatim')) -Message 'the bare-percentb4-with-location case never ran: BarePercentB4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB4WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb4-with-location case never ran: FileSchemePercentB4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB4StaysVerbatimNavigates')) -Message 'the percentb4 window case never ran: FileLinkWithPercentB4StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB5StaysVerbatim')) -Message 'the file-scheme-percentb5 case never ran: FileSchemePercentB5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB5StaysVerbatim')) -Message 'the drive-percentb5 case never ran: DrivePercentB5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB5WithLocationStaysVerbatim')) -Message 'the bare-percentb5-with-location case never ran: BarePercentB5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB5WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb5-with-location case never ran: FileSchemePercentB5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB5StaysVerbatimNavigates')) -Message 'the percentb5 window case never ran: FileLinkWithPercentB5StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB6StaysVerbatim')) -Message 'the file-scheme-percentb6 case never ran: FileSchemePercentB6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB6StaysVerbatim')) -Message 'the drive-percentb6 case never ran: DrivePercentB6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB6WithLocationStaysVerbatim')) -Message 'the bare-percentb6-with-location case never ran: BarePercentB6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB6WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb6-with-location case never ran: FileSchemePercentB6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB6StaysVerbatimNavigates')) -Message 'the percentb6 window case never ran: FileLinkWithPercentB6StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB7StaysVerbatim')) -Message 'the file-scheme-percentb7 case never ran: FileSchemePercentB7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB7StaysVerbatim')) -Message 'the drive-percentb7 case never ran: DrivePercentB7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB7WithLocationStaysVerbatim')) -Message 'the bare-percentb7-with-location case never ran: BarePercentB7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB7WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb7-with-location case never ran: FileSchemePercentB7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB7StaysVerbatimNavigates')) -Message 'the percentb7 window case never ran: FileLinkWithPercentB7StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB8StaysVerbatim')) -Message 'the file-scheme-percentb8 case never ran: FileSchemePercentB8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB8StaysVerbatim')) -Message 'the drive-percentb8 case never ran: DrivePercentB8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB8WithLocationStaysVerbatim')) -Message 'the bare-percentb8-with-location case never ran: BarePercentB8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB8WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb8-with-location case never ran: FileSchemePercentB8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB8StaysVerbatimNavigates')) -Message 'the percentb8 window case never ran: FileLinkWithPercentB8StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB9StaysVerbatim')) -Message 'the file-scheme-percentb9 case never ran: FileSchemePercentB9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentB9StaysVerbatim')) -Message 'the drive-percentb9 case never ran: DrivePercentB9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentB9WithLocationStaysVerbatim')) -Message 'the bare-percentb9-with-location case never ran: BarePercentB9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentB9WithLocationStaysVerbatim')) -Message 'the file-scheme-percentb9-with-location case never ran: FileSchemePercentB9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentB9StaysVerbatimNavigates')) -Message 'the percentb9 window case never ran: FileLinkWithPercentB9StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBAStaysVerbatim')) -Message 'the file-scheme-percentba case never ran: FileSchemePercentBAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentBAStaysVerbatim')) -Message 'the drive-percentba case never ran: DrivePercentBAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentBAWithLocationStaysVerbatim')) -Message 'the bare-percentba-with-location case never ran: BarePercentBAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBAWithLocationStaysVerbatim')) -Message 'the file-scheme-percentba-with-location case never ran: FileSchemePercentBAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentBAStaysVerbatimNavigates')) -Message 'the percentba window case never ran: FileLinkWithPercentBAStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBBStaysVerbatim')) -Message 'the file-scheme-percentbb case never ran: FileSchemePercentBBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentBBStaysVerbatim')) -Message 'the drive-percentbb case never ran: DrivePercentBBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentBBWithLocationStaysVerbatim')) -Message 'the bare-percentbb-with-location case never ran: BarePercentBBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBBWithLocationStaysVerbatim')) -Message 'the file-scheme-percentbb-with-location case never ran: FileSchemePercentBBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentBBStaysVerbatimNavigates')) -Message 'the percentbb window case never ran: FileLinkWithPercentBBStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBCStaysVerbatim')) -Message 'the file-scheme-percentbc case never ran: FileSchemePercentBCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentBCStaysVerbatim')) -Message 'the drive-percentbc case never ran: DrivePercentBCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentBCWithLocationStaysVerbatim')) -Message 'the bare-percentbc-with-location case never ran: BarePercentBCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBCWithLocationStaysVerbatim')) -Message 'the file-scheme-percentbc-with-location case never ran: FileSchemePercentBCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentBCStaysVerbatimNavigates')) -Message 'the percentbc window case never ran: FileLinkWithPercentBCStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBDStaysVerbatim')) -Message 'the file-scheme-percentbd case never ran: FileSchemePercentBDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentBDStaysVerbatim')) -Message 'the drive-percentbd case never ran: DrivePercentBDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentBDWithLocationStaysVerbatim')) -Message 'the bare-percentbd-with-location case never ran: BarePercentBDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBDWithLocationStaysVerbatim')) -Message 'the file-scheme-percentbd-with-location case never ran: FileSchemePercentBDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentBDStaysVerbatimNavigates')) -Message 'the percentbd window case never ran: FileLinkWithPercentBDStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBEStaysVerbatim')) -Message 'the file-scheme-percentbe case never ran: FileSchemePercentBEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentBEStaysVerbatim')) -Message 'the drive-percentbe case never ran: DrivePercentBEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentBEWithLocationStaysVerbatim')) -Message 'the bare-percentbe-with-location case never ran: BarePercentBEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBEWithLocationStaysVerbatim')) -Message 'the file-scheme-percentbe-with-location case never ran: FileSchemePercentBEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentBEStaysVerbatimNavigates')) -Message 'the percentbe window case never ran: FileLinkWithPercentBEStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBFStaysVerbatim')) -Message 'the file-scheme-percentbf case never ran: FileSchemePercentBFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentBFStaysVerbatim')) -Message 'the drive-percentbf case never ran: DrivePercentBFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentBFWithLocationStaysVerbatim')) -Message 'the bare-percentbf-with-location case never ran: BarePercentBFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentBFWithLocationStaysVerbatim')) -Message 'the file-scheme-percentbf-with-location case never ran: FileSchemePercentBFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentBFStaysVerbatimNavigates')) -Message 'the percentbf window case never ran: FileLinkWithPercentBFStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC0StaysVerbatim')) -Message 'the file-scheme-percentc0 case never ran: FileSchemePercentC0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC0StaysVerbatim')) -Message 'the drive-percentc0 case never ran: DrivePercentC0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC0WithLocationStaysVerbatim')) -Message 'the bare-percentc0-with-location case never ran: BarePercentC0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC0WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc0-with-location case never ran: FileSchemePercentC0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC0StaysVerbatimNavigates')) -Message 'the percentc0 window case never ran: FileLinkWithPercentC0StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC1StaysVerbatim')) -Message 'the file-scheme-percentc1 case never ran: FileSchemePercentC1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC1StaysVerbatim')) -Message 'the drive-percentc1 case never ran: DrivePercentC1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC1WithLocationStaysVerbatim')) -Message 'the bare-percentc1-with-location case never ran: BarePercentC1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC1WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc1-with-location case never ran: FileSchemePercentC1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC1StaysVerbatimNavigates')) -Message 'the percentc1 window case never ran: FileLinkWithPercentC1StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC2StaysVerbatim')) -Message 'the file-scheme-percentc2 case never ran: FileSchemePercentC2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC2StaysVerbatim')) -Message 'the drive-percentc2 case never ran: DrivePercentC2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC2WithLocationStaysVerbatim')) -Message 'the bare-percentc2-with-location case never ran: BarePercentC2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC2WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc2-with-location case never ran: FileSchemePercentC2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC2StaysVerbatimNavigates')) -Message 'the percentc2 window case never ran: FileLinkWithPercentC2StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC3StaysVerbatim')) -Message 'the file-scheme-percentc3 case never ran: FileSchemePercentC3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC3StaysVerbatim')) -Message 'the drive-percentc3 case never ran: DrivePercentC3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC3WithLocationStaysVerbatim')) -Message 'the bare-percentc3-with-location case never ran: BarePercentC3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC3WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc3-with-location case never ran: FileSchemePercentC3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC3StaysVerbatimNavigates')) -Message 'the percentc3 window case never ran: FileLinkWithPercentC3StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC4StaysVerbatim')) -Message 'the file-scheme-percentc4 case never ran: FileSchemePercentC4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC4StaysVerbatim')) -Message 'the drive-percentc4 case never ran: DrivePercentC4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC4WithLocationStaysVerbatim')) -Message 'the bare-percentc4-with-location case never ran: BarePercentC4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC4WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc4-with-location case never ran: FileSchemePercentC4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC4StaysVerbatimNavigates')) -Message 'the percentc4 window case never ran: FileLinkWithPercentC4StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC5StaysVerbatim')) -Message 'the file-scheme-percentc5 case never ran: FileSchemePercentC5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC5StaysVerbatim')) -Message 'the drive-percentc5 case never ran: DrivePercentC5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC5WithLocationStaysVerbatim')) -Message 'the bare-percentc5-with-location case never ran: BarePercentC5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC5WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc5-with-location case never ran: FileSchemePercentC5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC5StaysVerbatimNavigates')) -Message 'the percentc5 window case never ran: FileLinkWithPercentC5StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC6StaysVerbatim')) -Message 'the file-scheme-percentc6 case never ran: FileSchemePercentC6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC6StaysVerbatim')) -Message 'the drive-percentc6 case never ran: DrivePercentC6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC6WithLocationStaysVerbatim')) -Message 'the bare-percentc6-with-location case never ran: BarePercentC6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC6WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc6-with-location case never ran: FileSchemePercentC6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC6StaysVerbatimNavigates')) -Message 'the percentc6 window case never ran: FileLinkWithPercentC6StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC7StaysVerbatim')) -Message 'the file-scheme-percentc7 case never ran: FileSchemePercentC7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC7StaysVerbatim')) -Message 'the drive-percentc7 case never ran: DrivePercentC7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC7WithLocationStaysVerbatim')) -Message 'the bare-percentc7-with-location case never ran: BarePercentC7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC7WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc7-with-location case never ran: FileSchemePercentC7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC7StaysVerbatimNavigates')) -Message 'the percentc7 window case never ran: FileLinkWithPercentC7StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC8StaysVerbatim')) -Message 'the file-scheme-percentc8 case never ran: FileSchemePercentC8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC8StaysVerbatim')) -Message 'the drive-percentc8 case never ran: DrivePercentC8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC8WithLocationStaysVerbatim')) -Message 'the bare-percentc8-with-location case never ran: BarePercentC8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC8WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc8-with-location case never ran: FileSchemePercentC8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC8StaysVerbatimNavigates')) -Message 'the percentc8 window case never ran: FileLinkWithPercentC8StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC9StaysVerbatim')) -Message 'the file-scheme-percentc9 case never ran: FileSchemePercentC9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentC9StaysVerbatim')) -Message 'the drive-percentc9 case never ran: DrivePercentC9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentC9WithLocationStaysVerbatim')) -Message 'the bare-percentc9-with-location case never ran: BarePercentC9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentC9WithLocationStaysVerbatim')) -Message 'the file-scheme-percentc9-with-location case never ran: FileSchemePercentC9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentC9StaysVerbatimNavigates')) -Message 'the percentc9 window case never ran: FileLinkWithPercentC9StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCAStaysVerbatim')) -Message 'the file-scheme-percentca case never ran: FileSchemePercentCAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentCAStaysVerbatim')) -Message 'the drive-percentca case never ran: DrivePercentCAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentCAWithLocationStaysVerbatim')) -Message 'the bare-percentca-with-location case never ran: BarePercentCAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCAWithLocationStaysVerbatim')) -Message 'the file-scheme-percentca-with-location case never ran: FileSchemePercentCAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentCAStaysVerbatimNavigates')) -Message 'the percentca window case never ran: FileLinkWithPercentCAStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCBStaysVerbatim')) -Message 'the file-scheme-percentcb case never ran: FileSchemePercentCBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentCBStaysVerbatim')) -Message 'the drive-percentcb case never ran: DrivePercentCBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentCBWithLocationStaysVerbatim')) -Message 'the bare-percentcb-with-location case never ran: BarePercentCBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCBWithLocationStaysVerbatim')) -Message 'the file-scheme-percentcb-with-location case never ran: FileSchemePercentCBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentCBStaysVerbatimNavigates')) -Message 'the percentcb window case never ran: FileLinkWithPercentCBStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCCStaysVerbatim')) -Message 'the file-scheme-percentcc case never ran: FileSchemePercentCCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentCCStaysVerbatim')) -Message 'the drive-percentcc case never ran: DrivePercentCCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentCCWithLocationStaysVerbatim')) -Message 'the bare-percentcc-with-location case never ran: BarePercentCCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCCWithLocationStaysVerbatim')) -Message 'the file-scheme-percentcc-with-location case never ran: FileSchemePercentCCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentCCStaysVerbatimNavigates')) -Message 'the percentcc window case never ran: FileLinkWithPercentCCStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCDStaysVerbatim')) -Message 'the file-scheme-percentcd case never ran: FileSchemePercentCDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentCDStaysVerbatim')) -Message 'the drive-percentcd case never ran: DrivePercentCDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentCDWithLocationStaysVerbatim')) -Message 'the bare-percentcd-with-location case never ran: BarePercentCDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCDWithLocationStaysVerbatim')) -Message 'the file-scheme-percentcd-with-location case never ran: FileSchemePercentCDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentCDStaysVerbatimNavigates')) -Message 'the percentcd window case never ran: FileLinkWithPercentCDStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCEStaysVerbatim')) -Message 'the file-scheme-percentce case never ran: FileSchemePercentCEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentCEStaysVerbatim')) -Message 'the drive-percentce case never ran: DrivePercentCEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentCEWithLocationStaysVerbatim')) -Message 'the bare-percentce-with-location case never ran: BarePercentCEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCEWithLocationStaysVerbatim')) -Message 'the file-scheme-percentce-with-location case never ran: FileSchemePercentCEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentCEStaysVerbatimNavigates')) -Message 'the percentce window case never ran: FileLinkWithPercentCEStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCFStaysVerbatim')) -Message 'the file-scheme-percentcf case never ran: FileSchemePercentCFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentCFStaysVerbatim')) -Message 'the drive-percentcf case never ran: DrivePercentCFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentCFWithLocationStaysVerbatim')) -Message 'the bare-percentcf-with-location case never ran: BarePercentCFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentCFWithLocationStaysVerbatim')) -Message 'the file-scheme-percentcf-with-location case never ran: FileSchemePercentCFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentCFStaysVerbatimNavigates')) -Message 'the percentcf window case never ran: FileLinkWithPercentCFStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD0StaysVerbatim')) -Message 'the file-scheme-percentd0 case never ran: FileSchemePercentD0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD0StaysVerbatim')) -Message 'the drive-percentd0 case never ran: DrivePercentD0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD0WithLocationStaysVerbatim')) -Message 'the bare-percentd0-with-location case never ran: BarePercentD0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD0WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd0-with-location case never ran: FileSchemePercentD0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD0StaysVerbatimNavigates')) -Message 'the percentd0 window case never ran: FileLinkWithPercentD0StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD1StaysVerbatim')) -Message 'the file-scheme-percentd1 case never ran: FileSchemePercentD1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD1StaysVerbatim')) -Message 'the drive-percentd1 case never ran: DrivePercentD1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD1WithLocationStaysVerbatim')) -Message 'the bare-percentd1-with-location case never ran: BarePercentD1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD1WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd1-with-location case never ran: FileSchemePercentD1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD1StaysVerbatimNavigates')) -Message 'the percentd1 window case never ran: FileLinkWithPercentD1StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD2StaysVerbatim')) -Message 'the file-scheme-percentd2 case never ran: FileSchemePercentD2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD2StaysVerbatim')) -Message 'the drive-percentd2 case never ran: DrivePercentD2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD2WithLocationStaysVerbatim')) -Message 'the bare-percentd2-with-location case never ran: BarePercentD2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD2WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd2-with-location case never ran: FileSchemePercentD2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD2StaysVerbatimNavigates')) -Message 'the percentd2 window case never ran: FileLinkWithPercentD2StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD3StaysVerbatim')) -Message 'the file-scheme-percentd3 case never ran: FileSchemePercentD3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD3StaysVerbatim')) -Message 'the drive-percentd3 case never ran: DrivePercentD3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD3WithLocationStaysVerbatim')) -Message 'the bare-percentd3-with-location case never ran: BarePercentD3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD3WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd3-with-location case never ran: FileSchemePercentD3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD3StaysVerbatimNavigates')) -Message 'the percentd3 window case never ran: FileLinkWithPercentD3StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD4StaysVerbatim')) -Message 'the file-scheme-percentd4 case never ran: FileSchemePercentD4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD4StaysVerbatim')) -Message 'the drive-percentd4 case never ran: DrivePercentD4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD4WithLocationStaysVerbatim')) -Message 'the bare-percentd4-with-location case never ran: BarePercentD4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD4WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd4-with-location case never ran: FileSchemePercentD4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD4StaysVerbatimNavigates')) -Message 'the percentd4 window case never ran: FileLinkWithPercentD4StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD5StaysVerbatim')) -Message 'the file-scheme-percentd5 case never ran: FileSchemePercentD5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD5StaysVerbatim')) -Message 'the drive-percentd5 case never ran: DrivePercentD5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD5WithLocationStaysVerbatim')) -Message 'the bare-percentd5-with-location case never ran: BarePercentD5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD5WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd5-with-location case never ran: FileSchemePercentD5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD5StaysVerbatimNavigates')) -Message 'the percentd5 window case never ran: FileLinkWithPercentD5StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD6StaysVerbatim')) -Message 'the file-scheme-percentd6 case never ran: FileSchemePercentD6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD6StaysVerbatim')) -Message 'the drive-percentd6 case never ran: DrivePercentD6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD6WithLocationStaysVerbatim')) -Message 'the bare-percentd6-with-location case never ran: BarePercentD6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD6WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd6-with-location case never ran: FileSchemePercentD6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD6StaysVerbatimNavigates')) -Message 'the percentd6 window case never ran: FileLinkWithPercentD6StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD7StaysVerbatim')) -Message 'the file-scheme-percentd7 case never ran: FileSchemePercentD7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD7StaysVerbatim')) -Message 'the drive-percentd7 case never ran: DrivePercentD7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD7WithLocationStaysVerbatim')) -Message 'the bare-percentd7-with-location case never ran: BarePercentD7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD7WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd7-with-location case never ran: FileSchemePercentD7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD7StaysVerbatimNavigates')) -Message 'the percentd7 window case never ran: FileLinkWithPercentD7StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD8StaysVerbatim')) -Message 'the file-scheme-percentd8 case never ran: FileSchemePercentD8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD8StaysVerbatim')) -Message 'the drive-percentd8 case never ran: DrivePercentD8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD8WithLocationStaysVerbatim')) -Message 'the bare-percentd8-with-location case never ran: BarePercentD8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD8WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd8-with-location case never ran: FileSchemePercentD8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD8StaysVerbatimNavigates')) -Message 'the percentd8 window case never ran: FileLinkWithPercentD8StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD9StaysVerbatim')) -Message 'the file-scheme-percentd9 case never ran: FileSchemePercentD9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentD9StaysVerbatim')) -Message 'the drive-percentd9 case never ran: DrivePercentD9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentD9WithLocationStaysVerbatim')) -Message 'the bare-percentd9-with-location case never ran: BarePercentD9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentD9WithLocationStaysVerbatim')) -Message 'the file-scheme-percentd9-with-location case never ran: FileSchemePercentD9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentD9StaysVerbatimNavigates')) -Message 'the percentd9 window case never ran: FileLinkWithPercentD9StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDAStaysVerbatim')) -Message 'the file-scheme-percentda case never ran: FileSchemePercentDAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentDAStaysVerbatim')) -Message 'the drive-percentda case never ran: DrivePercentDAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentDAWithLocationStaysVerbatim')) -Message 'the bare-percentda-with-location case never ran: BarePercentDAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDAWithLocationStaysVerbatim')) -Message 'the file-scheme-percentda-with-location case never ran: FileSchemePercentDAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentDAStaysVerbatimNavigates')) -Message 'the percentda window case never ran: FileLinkWithPercentDAStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDBStaysVerbatim')) -Message 'the file-scheme-percentdb case never ran: FileSchemePercentDBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentDBStaysVerbatim')) -Message 'the drive-percentdb case never ran: DrivePercentDBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentDBWithLocationStaysVerbatim')) -Message 'the bare-percentdb-with-location case never ran: BarePercentDBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDBWithLocationStaysVerbatim')) -Message 'the file-scheme-percentdb-with-location case never ran: FileSchemePercentDBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentDBStaysVerbatimNavigates')) -Message 'the percentdb window case never ran: FileLinkWithPercentDBStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDCStaysVerbatim')) -Message 'the file-scheme-percentdc case never ran: FileSchemePercentDCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentDCStaysVerbatim')) -Message 'the drive-percentdc case never ran: DrivePercentDCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentDCWithLocationStaysVerbatim')) -Message 'the bare-percentdc-with-location case never ran: BarePercentDCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDCWithLocationStaysVerbatim')) -Message 'the file-scheme-percentdc-with-location case never ran: FileSchemePercentDCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentDCStaysVerbatimNavigates')) -Message 'the percentdc window case never ran: FileLinkWithPercentDCStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDDStaysVerbatim')) -Message 'the file-scheme-percentdd case never ran: FileSchemePercentDDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentDDStaysVerbatim')) -Message 'the drive-percentdd case never ran: DrivePercentDDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentDDWithLocationStaysVerbatim')) -Message 'the bare-percentdd-with-location case never ran: BarePercentDDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDDWithLocationStaysVerbatim')) -Message 'the file-scheme-percentdd-with-location case never ran: FileSchemePercentDDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentDDStaysVerbatimNavigates')) -Message 'the percentdd window case never ran: FileLinkWithPercentDDStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDEStaysVerbatim')) -Message 'the file-scheme-percentde case never ran: FileSchemePercentDEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentDEStaysVerbatim')) -Message 'the drive-percentde case never ran: DrivePercentDEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentDEWithLocationStaysVerbatim')) -Message 'the bare-percentde-with-location case never ran: BarePercentDEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDEWithLocationStaysVerbatim')) -Message 'the file-scheme-percentde-with-location case never ran: FileSchemePercentDEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentDEStaysVerbatimNavigates')) -Message 'the percentde window case never ran: FileLinkWithPercentDEStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDFStaysVerbatim')) -Message 'the file-scheme-percentdf case never ran: FileSchemePercentDFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentDFStaysVerbatim')) -Message 'the drive-percentdf case never ran: DrivePercentDFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentDFWithLocationStaysVerbatim')) -Message 'the bare-percentdf-with-location case never ran: BarePercentDFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentDFWithLocationStaysVerbatim')) -Message 'the file-scheme-percentdf-with-location case never ran: FileSchemePercentDFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentDFStaysVerbatimNavigates')) -Message 'the percentdf window case never ran: FileLinkWithPercentDFStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE0StaysVerbatim')) -Message 'the file-scheme-percente0 case never ran: FileSchemePercentE0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE0StaysVerbatim')) -Message 'the drive-percente0 case never ran: DrivePercentE0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE0WithLocationStaysVerbatim')) -Message 'the bare-percente0-with-location case never ran: BarePercentE0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE0WithLocationStaysVerbatim')) -Message 'the file-scheme-percente0-with-location case never ran: FileSchemePercentE0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE0StaysVerbatimNavigates')) -Message 'the percente0 window case never ran: FileLinkWithPercentE0StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE1StaysVerbatim')) -Message 'the file-scheme-percente1 case never ran: FileSchemePercentE1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE1StaysVerbatim')) -Message 'the drive-percente1 case never ran: DrivePercentE1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE1WithLocationStaysVerbatim')) -Message 'the bare-percente1-with-location case never ran: BarePercentE1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE1WithLocationStaysVerbatim')) -Message 'the file-scheme-percente1-with-location case never ran: FileSchemePercentE1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE1StaysVerbatimNavigates')) -Message 'the percente1 window case never ran: FileLinkWithPercentE1StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE2StaysVerbatim')) -Message 'the file-scheme-percente2 case never ran: FileSchemePercentE2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE2StaysVerbatim')) -Message 'the drive-percente2 case never ran: DrivePercentE2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE2WithLocationStaysVerbatim')) -Message 'the bare-percente2-with-location case never ran: BarePercentE2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE2WithLocationStaysVerbatim')) -Message 'the file-scheme-percente2-with-location case never ran: FileSchemePercentE2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE2StaysVerbatimNavigates')) -Message 'the percente2 window case never ran: FileLinkWithPercentE2StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE3StaysVerbatim')) -Message 'the file-scheme-percente3 case never ran: FileSchemePercentE3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE3StaysVerbatim')) -Message 'the drive-percente3 case never ran: DrivePercentE3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE3WithLocationStaysVerbatim')) -Message 'the bare-percente3-with-location case never ran: BarePercentE3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE3WithLocationStaysVerbatim')) -Message 'the file-scheme-percente3-with-location case never ran: FileSchemePercentE3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE3StaysVerbatimNavigates')) -Message 'the percente3 window case never ran: FileLinkWithPercentE3StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE4StaysVerbatim')) -Message 'the file-scheme-percente4 case never ran: FileSchemePercentE4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE4StaysVerbatim')) -Message 'the drive-percente4 case never ran: DrivePercentE4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE4WithLocationStaysVerbatim')) -Message 'the bare-percente4-with-location case never ran: BarePercentE4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE4WithLocationStaysVerbatim')) -Message 'the file-scheme-percente4-with-location case never ran: FileSchemePercentE4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE4StaysVerbatimNavigates')) -Message 'the percente4 window case never ran: FileLinkWithPercentE4StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE5StaysVerbatim')) -Message 'the file-scheme-percente5 case never ran: FileSchemePercentE5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE5StaysVerbatim')) -Message 'the drive-percente5 case never ran: DrivePercentE5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE5WithLocationStaysVerbatim')) -Message 'the bare-percente5-with-location case never ran: BarePercentE5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE5WithLocationStaysVerbatim')) -Message 'the file-scheme-percente5-with-location case never ran: FileSchemePercentE5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE5StaysVerbatimNavigates')) -Message 'the percente5 window case never ran: FileLinkWithPercentE5StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE6StaysVerbatim')) -Message 'the file-scheme-percente6 case never ran: FileSchemePercentE6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE6StaysVerbatim')) -Message 'the drive-percente6 case never ran: DrivePercentE6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE6WithLocationStaysVerbatim')) -Message 'the bare-percente6-with-location case never ran: BarePercentE6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE6WithLocationStaysVerbatim')) -Message 'the file-scheme-percente6-with-location case never ran: FileSchemePercentE6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE6StaysVerbatimNavigates')) -Message 'the percente6 window case never ran: FileLinkWithPercentE6StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE7StaysVerbatim')) -Message 'the file-scheme-percente7 case never ran: FileSchemePercentE7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE7StaysVerbatim')) -Message 'the drive-percente7 case never ran: DrivePercentE7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE7WithLocationStaysVerbatim')) -Message 'the bare-percente7-with-location case never ran: BarePercentE7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE7WithLocationStaysVerbatim')) -Message 'the file-scheme-percente7-with-location case never ran: FileSchemePercentE7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE7StaysVerbatimNavigates')) -Message 'the percente7 window case never ran: FileLinkWithPercentE7StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE8StaysVerbatim')) -Message 'the file-scheme-percente8 case never ran: FileSchemePercentE8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE8StaysVerbatim')) -Message 'the drive-percente8 case never ran: DrivePercentE8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE8WithLocationStaysVerbatim')) -Message 'the bare-percente8-with-location case never ran: BarePercentE8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE8WithLocationStaysVerbatim')) -Message 'the file-scheme-percente8-with-location case never ran: FileSchemePercentE8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE8StaysVerbatimNavigates')) -Message 'the percente8 window case never ran: FileLinkWithPercentE8StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE9StaysVerbatim')) -Message 'the file-scheme-percente9 case never ran: FileSchemePercentE9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentE9StaysVerbatim')) -Message 'the drive-percente9 case never ran: DrivePercentE9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentE9WithLocationStaysVerbatim')) -Message 'the bare-percente9-with-location case never ran: BarePercentE9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentE9WithLocationStaysVerbatim')) -Message 'the file-scheme-percente9-with-location case never ran: FileSchemePercentE9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentE9StaysVerbatimNavigates')) -Message 'the percente9 window case never ran: FileLinkWithPercentE9StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEAStaysVerbatim')) -Message 'the file-scheme-percentea case never ran: FileSchemePercentEAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentEAStaysVerbatim')) -Message 'the drive-percentea case never ran: DrivePercentEAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentEAWithLocationStaysVerbatim')) -Message 'the bare-percentea-with-location case never ran: BarePercentEAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEAWithLocationStaysVerbatim')) -Message 'the file-scheme-percentea-with-location case never ran: FileSchemePercentEAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentEAStaysVerbatimNavigates')) -Message 'the percentea window case never ran: FileLinkWithPercentEAStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEBStaysVerbatim')) -Message 'the file-scheme-percenteb case never ran: FileSchemePercentEBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentEBStaysVerbatim')) -Message 'the drive-percenteb case never ran: DrivePercentEBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentEBWithLocationStaysVerbatim')) -Message 'the bare-percenteb-with-location case never ran: BarePercentEBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEBWithLocationStaysVerbatim')) -Message 'the file-scheme-percenteb-with-location case never ran: FileSchemePercentEBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentEBStaysVerbatimNavigates')) -Message 'the percenteb window case never ran: FileLinkWithPercentEBStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentECStaysVerbatim')) -Message 'the file-scheme-percentec case never ran: FileSchemePercentECStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentECStaysVerbatim')) -Message 'the drive-percentec case never ran: DrivePercentECStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentECWithLocationStaysVerbatim')) -Message 'the bare-percentec-with-location case never ran: BarePercentECWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentECWithLocationStaysVerbatim')) -Message 'the file-scheme-percentec-with-location case never ran: FileSchemePercentECWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentECStaysVerbatimNavigates')) -Message 'the percentec window case never ran: FileLinkWithPercentECStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEDStaysVerbatim')) -Message 'the file-scheme-percented case never ran: FileSchemePercentEDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentEDStaysVerbatim')) -Message 'the drive-percented case never ran: DrivePercentEDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentEDWithLocationStaysVerbatim')) -Message 'the bare-percented-with-location case never ran: BarePercentEDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEDWithLocationStaysVerbatim')) -Message 'the file-scheme-percented-with-location case never ran: FileSchemePercentEDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentEDStaysVerbatimNavigates')) -Message 'the percented window case never ran: FileLinkWithPercentEDStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEEStaysVerbatim')) -Message 'the file-scheme-percentee case never ran: FileSchemePercentEEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentEEStaysVerbatim')) -Message 'the drive-percentee case never ran: DrivePercentEEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentEEWithLocationStaysVerbatim')) -Message 'the bare-percentee-with-location case never ran: BarePercentEEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEEWithLocationStaysVerbatim')) -Message 'the file-scheme-percentee-with-location case never ran: FileSchemePercentEEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentEEStaysVerbatimNavigates')) -Message 'the percentee window case never ran: FileLinkWithPercentEEStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEFStaysVerbatim')) -Message 'the file-scheme-percentef case never ran: FileSchemePercentEFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentEFStaysVerbatim')) -Message 'the drive-percentef case never ran: DrivePercentEFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentEFWithLocationStaysVerbatim')) -Message 'the bare-percentef-with-location case never ran: BarePercentEFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentEFWithLocationStaysVerbatim')) -Message 'the file-scheme-percentef-with-location case never ran: FileSchemePercentEFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentEFStaysVerbatimNavigates')) -Message 'the percentef window case never ran: FileLinkWithPercentEFStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF0StaysVerbatim')) -Message 'the file-scheme-percentf0 case never ran: FileSchemePercentF0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF0StaysVerbatim')) -Message 'the drive-percentf0 case never ran: DrivePercentF0StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF0WithLocationStaysVerbatim')) -Message 'the bare-percentf0-with-location case never ran: BarePercentF0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF0WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf0-with-location case never ran: FileSchemePercentF0WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF0StaysVerbatimNavigates')) -Message 'the percentf0 window case never ran: FileLinkWithPercentF0StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF1StaysVerbatim')) -Message 'the file-scheme-percentf1 case never ran: FileSchemePercentF1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF1StaysVerbatim')) -Message 'the drive-percentf1 case never ran: DrivePercentF1StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF1WithLocationStaysVerbatim')) -Message 'the bare-percentf1-with-location case never ran: BarePercentF1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF1WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf1-with-location case never ran: FileSchemePercentF1WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF1StaysVerbatimNavigates')) -Message 'the percentf1 window case never ran: FileLinkWithPercentF1StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF2StaysVerbatim')) -Message 'the file-scheme-percentf2 case never ran: FileSchemePercentF2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF2StaysVerbatim')) -Message 'the drive-percentf2 case never ran: DrivePercentF2StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF2WithLocationStaysVerbatim')) -Message 'the bare-percentf2-with-location case never ran: BarePercentF2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF2WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf2-with-location case never ran: FileSchemePercentF2WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF2StaysVerbatimNavigates')) -Message 'the percentf2 window case never ran: FileLinkWithPercentF2StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF3StaysVerbatim')) -Message 'the file-scheme-percentf3 case never ran: FileSchemePercentF3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF3StaysVerbatim')) -Message 'the drive-percentf3 case never ran: DrivePercentF3StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF3WithLocationStaysVerbatim')) -Message 'the bare-percentf3-with-location case never ran: BarePercentF3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF3WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf3-with-location case never ran: FileSchemePercentF3WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF3StaysVerbatimNavigates')) -Message 'the percentf3 window case never ran: FileLinkWithPercentF3StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF4StaysVerbatim')) -Message 'the file-scheme-percentf4 case never ran: FileSchemePercentF4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF4StaysVerbatim')) -Message 'the drive-percentf4 case never ran: DrivePercentF4StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF4WithLocationStaysVerbatim')) -Message 'the bare-percentf4-with-location case never ran: BarePercentF4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF4WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf4-with-location case never ran: FileSchemePercentF4WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF4StaysVerbatimNavigates')) -Message 'the percentf4 window case never ran: FileLinkWithPercentF4StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF5StaysVerbatim')) -Message 'the file-scheme-percentf5 case never ran: FileSchemePercentF5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF5StaysVerbatim')) -Message 'the drive-percentf5 case never ran: DrivePercentF5StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF5WithLocationStaysVerbatim')) -Message 'the bare-percentf5-with-location case never ran: BarePercentF5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF5WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf5-with-location case never ran: FileSchemePercentF5WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF5StaysVerbatimNavigates')) -Message 'the percentf5 window case never ran: FileLinkWithPercentF5StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF6StaysVerbatim')) -Message 'the file-scheme-percentf6 case never ran: FileSchemePercentF6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF6StaysVerbatim')) -Message 'the drive-percentf6 case never ran: DrivePercentF6StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF6WithLocationStaysVerbatim')) -Message 'the bare-percentf6-with-location case never ran: BarePercentF6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF6WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf6-with-location case never ran: FileSchemePercentF6WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF6StaysVerbatimNavigates')) -Message 'the percentf6 window case never ran: FileLinkWithPercentF6StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF7StaysVerbatim')) -Message 'the file-scheme-percentf7 case never ran: FileSchemePercentF7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF7StaysVerbatim')) -Message 'the drive-percentf7 case never ran: DrivePercentF7StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF7WithLocationStaysVerbatim')) -Message 'the bare-percentf7-with-location case never ran: BarePercentF7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF7WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf7-with-location case never ran: FileSchemePercentF7WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF7StaysVerbatimNavigates')) -Message 'the percentf7 window case never ran: FileLinkWithPercentF7StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF8StaysVerbatim')) -Message 'the file-scheme-percentf8 case never ran: FileSchemePercentF8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF8StaysVerbatim')) -Message 'the drive-percentf8 case never ran: DrivePercentF8StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF8WithLocationStaysVerbatim')) -Message 'the bare-percentf8-with-location case never ran: BarePercentF8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF8WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf8-with-location case never ran: FileSchemePercentF8WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF8StaysVerbatimNavigates')) -Message 'the percentf8 window case never ran: FileLinkWithPercentF8StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF9StaysVerbatim')) -Message 'the file-scheme-percentf9 case never ran: FileSchemePercentF9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentF9StaysVerbatim')) -Message 'the drive-percentf9 case never ran: DrivePercentF9StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentF9WithLocationStaysVerbatim')) -Message 'the bare-percentf9-with-location case never ran: BarePercentF9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentF9WithLocationStaysVerbatim')) -Message 'the file-scheme-percentf9-with-location case never ran: FileSchemePercentF9WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentF9StaysVerbatimNavigates')) -Message 'the percentf9 window case never ran: FileLinkWithPercentF9StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFAStaysVerbatim')) -Message 'the file-scheme-percentfa case never ran: FileSchemePercentFAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentFAStaysVerbatim')) -Message 'the drive-percentfa case never ran: DrivePercentFAStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentFAWithLocationStaysVerbatim')) -Message 'the bare-percentfa-with-location case never ran: BarePercentFAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFAWithLocationStaysVerbatim')) -Message 'the file-scheme-percentfa-with-location case never ran: FileSchemePercentFAWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentFAStaysVerbatimNavigates')) -Message 'the percentfa window case never ran: FileLinkWithPercentFAStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFBStaysVerbatim')) -Message 'the file-scheme-percentfb case never ran: FileSchemePercentFBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentFBStaysVerbatim')) -Message 'the drive-percentfb case never ran: DrivePercentFBStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentFBWithLocationStaysVerbatim')) -Message 'the bare-percentfb-with-location case never ran: BarePercentFBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFBWithLocationStaysVerbatim')) -Message 'the file-scheme-percentfb-with-location case never ran: FileSchemePercentFBWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentFBStaysVerbatimNavigates')) -Message 'the percentfb window case never ran: FileLinkWithPercentFBStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFCStaysVerbatim')) -Message 'the file-scheme-percentfc case never ran: FileSchemePercentFCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentFCStaysVerbatim')) -Message 'the drive-percentfc case never ran: DrivePercentFCStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentFCWithLocationStaysVerbatim')) -Message 'the bare-percentfc-with-location case never ran: BarePercentFCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFCWithLocationStaysVerbatim')) -Message 'the file-scheme-percentfc-with-location case never ran: FileSchemePercentFCWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentFCStaysVerbatimNavigates')) -Message 'the percentfc window case never ran: FileLinkWithPercentFCStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFDStaysVerbatim')) -Message 'the file-scheme-percentfd case never ran: FileSchemePercentFDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentFDStaysVerbatim')) -Message 'the drive-percentfd case never ran: DrivePercentFDStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentFDWithLocationStaysVerbatim')) -Message 'the bare-percentfd-with-location case never ran: BarePercentFDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFDWithLocationStaysVerbatim')) -Message 'the file-scheme-percentfd-with-location case never ran: FileSchemePercentFDWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentFDStaysVerbatimNavigates')) -Message 'the percentfd window case never ran: FileLinkWithPercentFDStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFEStaysVerbatim')) -Message 'the file-scheme-percentfe case never ran: FileSchemePercentFEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentFEStaysVerbatim')) -Message 'the drive-percentfe case never ran: DrivePercentFEStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentFEWithLocationStaysVerbatim')) -Message 'the bare-percentfe-with-location case never ran: BarePercentFEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFEWithLocationStaysVerbatim')) -Message 'the file-scheme-percentfe-with-location case never ran: FileSchemePercentFEWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentFEStaysVerbatimNavigates')) -Message 'the percentfe window case never ran: FileLinkWithPercentFEStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFFStaysVerbatim')) -Message 'the file-scheme-percentff case never ran: FileSchemePercentFFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercentFFStaysVerbatim')) -Message 'the drive-percentff case never ran: DrivePercentFFStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercentFFWithLocationStaysVerbatim')) -Message 'the bare-percentff-with-location case never ran: BarePercentFFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercentFFWithLocationStaysVerbatim')) -Message 'the file-scheme-percentff-with-location case never ran: FileSchemePercentFFWithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercentFFStaysVerbatimNavigates')) -Message 'the percentff window case never ran: FileLinkWithPercentFFStaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent40StaysVerbatim')) -Message 'the file-scheme-percent40 case never ran: FileSchemePercent40StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DrivePercent40StaysVerbatim')) -Message 'the drive-percent40 case never ran: DrivePercent40StaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BarePercent40WithLocationStaysVerbatim')) -Message 'the bare-percent40-with-location case never ran: BarePercent40WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileSchemePercent40WithLocationStaysVerbatim')) -Message 'the file-scheme-percent40-with-location case never ran: FileSchemePercent40WithLocationStaysVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FileLinkWithPercent40StaysVerbatimNavigates')) -Message 'the percent40 window case never ran: FileLinkWithPercent40StaysVerbatimNavigates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareColonSpaceInsideDigitsStaysWhole')) -Message 'the bare-colon-space-inside-digits case never ran: BareColonSpaceInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveColonSpaceInsideDigitsStaysWhole')) -Message 'the drive-colon-space-inside-digits case never ran: DriveColonSpaceInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ColonPairSpaceInsideLineStaysWhole')) -Message 'the colon-pair-space-inside-line case never ran: ColonPairSpaceInsideLineStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ColonPairSpaceInsideColumnStaysWhole')) -Message 'the colon-pair-space-inside-column case never ran: ColonPairSpaceInsideColumnStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenSpaceInsideDigitsStaysWhole')) -Message 'the paren-space-inside-digits case never ran: ParenSpaceInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenCommaSpaceInsideDigitsStaysWhole')) -Message 'the paren-comma-space-inside-digits case never ran: ParenCommaSpaceInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareColonTabInsideDigitsStaysWhole')) -Message 'the bare-colon-tab-inside-digits case never ran: BareColonTabInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DriveColonTabInsideDigitsStaysWhole')) -Message 'the drive-colon-tab-inside-digits case never ran: DriveColonTabInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ColonPairTabInsideLineStaysWhole')) -Message 'the colon-pair-tab-inside-line case never ran: ColonPairTabInsideLineStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ColonPairTabInsideColumnStaysWhole')) -Message 'the colon-pair-tab-inside-column case never ran: ColonPairTabInsideColumnStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenTabInsideDigitsStaysWhole')) -Message 'the paren-tab-inside-digits case never ran: ParenTabInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParenCommaTabInsideDigitsStaysWhole')) -Message 'the paren-comma-tab-inside-digits case never ran: ParenCommaTabInsideDigitsStaysWhole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpPortStaysUrl')) -Message 'the http-port case never ran: HttpPortStaysUrl'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpsPortStaysUrl')) -Message 'the https-port case never ran: HttpsPortStaysUrl'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpPortRootStaysUrl')) -Message 'the http-port-root case never ran: HttpPortRootStaysUrl'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpPortUpperSchemeStaysUrl')) -Message 'the http-port-upper-scheme case never ran: HttpPortUpperSchemeStaysUrl'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('HttpIpv6PortStaysUrl')) -Message 'the http-ipv6-port case never ran: HttpIpv6PortStaysUrl'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareIpv6LoopbackStaysNone')) -Message 'the bare-ipv6-loopback case never ran: BareIpv6LoopbackStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareIpv6WithPortStaysNone')) -Message 'the bare-ipv6-with-port case never ran: BareIpv6WithPortStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BareIpv6FullStaysNone')) -Message 'the bare-ipv6-full case never ran: BareIpv6FullStaysNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TitlebarMenuLeavesDragSpace')) -Message 'the titlebar drag-space case never ran: TitlebarMenuLeavesDragSpace'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BottomSwitchSticksAcrossPoll')) -Message 'the bottom-switch-sticks case never ran: BottomSwitchSticksAcrossPoll'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SwitchToFirstTabShowsItsTranscript')) -Message 'the tab-switch case never ran: SwitchToFirstTabShowsItsTranscript'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SwitchAtTheEdgeKeepsTheActiveTab')) -Message 'the switch-edge case never ran: SwitchAtTheEdgeKeepsTheActiveTab'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MoveButtonsStayRemovedOnEmpty')) -Message 'the move-buttons-removed case never ran: MoveButtonsStayRemovedOnEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SearchMemoLivesInsideSearchWin')) -Message 'the search-window case never ran: SearchMemoLivesInsideSearchWin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SearchSelectionStaysAddressable')) -Message 'the search-selection case never ran: SearchSelectionStaysAddressable'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameMemoLivesInsideRenameWin')) -Message 'the rename-window case never ran: RenameMemoLivesInsideRenameWin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenameSelectionStaysAddressable')) -Message 'the rename-selection case never ran: RenameSelectionStaysAddressable'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ProjectMemoLivesInsideProjectWin')) -Message 'the project-window case never ran: ProjectMemoLivesInsideProjectWin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ProjectSelectionStaysAddressable')) -Message 'the project-selection case never ran: ProjectSelectionStaysAddressable'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OutlineMemoLivesInsideOutlineWin')) -Message 'the outline-window case never ran: OutlineMemoLivesInsideOutlineWin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OutlineSelectionStaysAddressable')) -Message 'the outline-selection case never ran: OutlineSelectionStaysAddressable'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OutputHeaderLivesInsideOutputWin')) -Message 'the output-header window case never ran: OutputHeaderLivesInsideOutputWin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ProblemsHeaderLivesInsideProblemsWin')) -Message 'the problems-header window case never ran: ProblemsHeaderLivesInsideProblemsWin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TerminalHeaderLeavesSurface')) -Message 'the terminal-header window case never ran: TerminalHeaderLeavesSurface'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TerminalActionsAreGhostIcons')) -Message 'the terminal-actions window case never ran: TerminalActionsAreGhostIcons'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SingleEditorVisibleByDefault')) -Message 'the single-editor window case never ran: SingleEditorVisibleByDefault'
    Write-Output 'Smoke terminal: the window session opens on conpty with honest refusal text.'

    $processUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/core/tyfpcode.core.process.pas')
    Assert-TyFPCodeSmoke -Condition ($processUnitText -match 'AssignProcessToJobObject') -Message 'the Job-Object assignment the tree-kill mutation removes is missing'
    Write-Output 'Smoke process: the Job-Object assignment is present.'

    $providerUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/vcs/tyfpcode.vcs.gitprovider.pas')
    Assert-TyFPCodeSmoke -Condition ($providerUnitText -match 'generation moved') -Message 'the stage generation check is missing'
    Assert-TyFPCodeSmoke -Condition ($providerUnitText -match 'has unsaved changes') -Message 'the version-checked commit refusal is missing'
    Write-Output 'Smoke vcs: the stage generation check and the dirty-commit check are present.'

    $mergeUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/vcs/tyfpcode.vcs.merge.pas')
    Assert-TyFPCodeSmoke -Condition ($mergeUnitText -match 'still carries conflict markers') -Message 'the LFM marker gate is missing'
    Write-Output 'Smoke merge: the marker gate is present.'

    foreach ($workspaceCase in @(
        'TProjectGroupTests',
        'TPackageTests',
        'TWorkspaceGraphTests',
        'TBuildContextTests',
        'TLaunchProfileTests',
        'TWorkspaceSearchTests',
        'TWorkspaceEditTests',
        'TRenameTests',
        'TSearchViewTests',
        'RenameFromAUseListsEveryOccurrenceWithSpans',
        'RenameFromTheDeclarationListsTheSameOccurrences',
        'RenameRefusesACaretThatNamesNothing',
        'StaleVersionRefusesWithoutTouchingAnything',
        'PreviewListsEveryFileAndSpan',
        'SwitchingConfigurationRestartsTheWorkerWithNewArguments',
        'UnresolvedPackageRefusesBuildWhileEditingStaysUsable',
        'WorkspaceMarksUnresolvedNodesWithRepairText',
        'SearchWorkspaceFindsAcrossProjectAndPackage',
        'RenameResponseBuildsAPreviewThatCommits',
        'OpeningAGroupShowsItsTargetsWithoutOpeningDocuments',
        'OpeningAPackageShowsItsFilesWithoutOpeningDocuments',
        'SelectingABuildModeSwitchesTheActiveConfiguration',
        'ApplyingATargetNamesItInTheStatus',
        'ActiveContextPrefersOpenProjectOverStartupPath',
        'ActiveContextPrefersActiveConfigurationOverDefault',
        'ActiveContextCarriesProfileName',
        'OpenFileKeepsTargetAndProfile',
        'ProfileChangeKeepsArtifactIdentity',
        'TheStartupComboListsGroupTargetsWithTheFirstSelected',
        'SwitchingDocumentsKeepsTheActiveTargetAndProfile',
        'SelectingAProfileNeverStartsAProcess',
        'TheToolchainComboNamesTheBoundIdWhileOneChoiceStaysInspectable',
        'ProjectionRebuildsTwoDiagnosticsFromTwoOutputRows',
        'ProjectionFiltersErrorsOnly',
        'ProjectionMapsProblemsRowBackToOutputRow',
        'ProjectionClearsOnNewBuildStart',
        'TheShelfOwnsAProblemsTab',
        'AFailingBuildRevealsProblemsWhileSuccessNeverFocuses',
        'ActivatingTheSecondProblemsRowOpensTheSecondDiagnosticFile',
        'ProjectionFilteredRowTextSkipsNonMatching',
        'ProblemsStatusStaysEmptyWhenClean',
        'ProblemsStatusNamesErrorCounts',
        'ProblemsStatusNamesWarningCounts',
        'ProblemsStatusNamesBothCounts',
        'TheProblemsFilterNarrowsTheListToErrors',
        'TheStatusNamesProblemTotalsWhileFiltered',
        'ActivatingUnderWarningsFilterOpensTheWarningFile',
        'ProjectionGroupsTwoFilesWithHeaderText',
        'ProjectionFilteredGroupsDropTheEmptiedFile',
        'ProjectionMemoLinesMapHeadersToNoOp',
        'TheProblemsListGroupsEntriesUnderFileHeaders',
        'ActivatingAHeaderRowChangesNothing',
        'ActivatingAGroupedEntryOpensTheRightFile',
        'ProjectionScopeNarrowsTwoFilesToOneGroup',
        'ProjectionScopePlusSeverityCompose',
        'ProjectionTotalsHonorScope',
        'ProjectionScopeMatchingIsExactNotPrefix',
        'TheProblemsScopeStaysDisabledWithNoProject',
        'OpeningAProjectNarrowsProblemsToProjectFiles',
        'TheStatusNamesInScopeTotalsUnderProjectScope',
        'ProjectionContextNarrowsTwoContextsToOneGroup',
        'ProjectionContextPlusProjectScopeCompose',
        'ProjectionContextTotalsHonorContext',
        'ProjectionContextMatchingIsExactNotPrefix',
        'TheContextScopeNarrowsToCurrentConfiguration',
        'ContextPlusProjectScopeCompose',
        'TheStatusNamesInContextTotalsUnderContextScope',
        'ProjectionFullContextNarrowsOnTargetSwitch',
        'ProjectionFullContextNarrowsOnFingerprintSwitch',
        'ProjectionFullContextPlusProjectScopePlusProfileCompose',
        'ProjectionFullContextTotalsHonorFullContext',
        'TheFullContextScopeNarrowsOnTargetSwitch',
        'FullContextPlusProjectScopePlusProfileCompose',
        'TheStatusNamesInFullContextTotalsUnderContextScope',
        'ProjectionProducerNarrowsTwoProducersToOneGroup',
        'ProjectionProducerPlusProjectScopePlusContextCompose',
        'ProjectionProducerTotalsHonorProducer',
        'ProjectionProducerMatchingIsCaseInsensitiveNotPrefix',
        'TheProducerScopeNarrowsToFpcRows',
        'ProducerPlusProjectScopePlusContextCompose',
        'TheStatusNamesInProducerTotalsUnderProducerScope',
        'ProjectionLifecycleNarrowsTwoLifetimesToOneGroup',
        'ProjectionLifecyclePlusScopesCompose',
        'ProjectionLifecycleTotalsHonorLifecycle',
        'ProjectionLifecycleMatchingIsCaseInsensitiveNotPrefix',
        'TheLifecycleScopeNarrowsToBuildRows',
        'LifecyclePlusScopesCompose',
        'TheStatusNamesInLifecycleTotalsUnderLifecycleScope',
        'ProjectionCollapseHidesEntriesKeepsHeadersAndCounts',
        'ProjectionCollapseToggleRestoresExpandedMapping',
        'ProjectionCollapseClearResetsCollapsedGroups',
        'ProjectionCollapseComposesWithProjectScopeAndMarksHeader',
        'ActivatingAHeaderCollapsesAndReexpandsItsGroup',
        'CollapsedGroupComposesWithProjectScope',
        'StatusNamesIdenticalTotalsWhileCollapsed',
        'ProjectionBatchIdentityAssignsStageOrderSequence',
        'ProjectionBatchIdentitySurvivesFilterAndProjectScope',
        'ProjectionBatchIdentityHeadersAndPastEndReadZero',
        'ProjectionBatchIdentityClearRestartsSequence',
        'BatchIdentitySurvivesCollapseAndToggleBack',
        'BatchIdentitySurvivesFilterChangeAtNewRow',
        'BatchIdentityComposesWithProjectScope',
        'ProjectionStableIdentityAssignsDistinctValues',
        'ProjectionStableIdentityRestageReproducesValue',
        'ProjectionStableIdentityDuplicateSharesValueWithTwoBatches',
        'ProjectionStableIdentitySurvivesFilterScopeAndCollapse',
        'ProjectionStableIdentityHeadersAndPastEndReadEmpty',
        'StableIdentitySurvivesCollapseAndToggleBack',
        'StableIdentitySurvivesFilterChangeAtNewRow',
        'StableIdentityComposesWithProjectScope', 'ProjectionCodeParsesLeadingNumberInStageOrder', 'ProjectionCodeRowTextKeepsCodeInlineByteIdentical', 'ProjectionCodeAloneChangesStableValue', 'ProjectionCodeSurvivesFilterScopeAndCollapse', 'ProjectionCodeHeadersAndPastEndReadEmpty', 'CodeSurvivesCollapseAndToggleBack', 'CodeSurvivesFilterChangeAtNewRow', 'CodeComposesWithProjectScope', 'ProjectionOperationAssignsStageOrderWithLegacyEmpty', 'ProjectionOperationSurvivesFilterScopeAndCollapse', 'ProjectionOperationSharesStableAcrossOwners', 'ProjectionOperationHeadersAndPastEndReadEmpty', 'OperationSurvivesCollapseAndToggleBack', 'OperationSurvivesFilterChangeAtNewRow', 'OperationComposesWithProjectScope', 'ProjectionRangeEndDefaultsToStartInStageOrder', 'ProjectionRangeRowTextKeepsNoRangeSuffix', 'ProjectionRangeSharesStableAcrossRestage', 'ProjectionRangeEndExcludedFromStableHash', 'ProjectionRangeSurvivesFilterScopeAndCollapse', 'ProjectionRangeHeadersAndPastEndReadZero', 'RangeEndSurvivesCollapseAndToggleBack', 'RangeEndSurvivesFilterChangeAtNewRow', 'RangeEndComposesWithProjectScope', 'ProjectionRelatedDefaultsEmptyInStageOrder', 'ProjectionRelatedRowTextKeepsNoRelatedSuffix', 'ProjectionRelatedSharesStableAcrossRestage', 'ProjectionRelatedExcludedFromStableHash', 'ProjectionRelatedSurvivesFilterScopeAndCollapse', 'ProjectionRelatedHeadersAndPastEndReadEmpty', 'RelatedSurvivesCollapseAndToggleBack', 'RelatedSurvivesFilterChangeAtNewRow', 'RelatedComposesWithProjectScope', 'ProjectionTagsDefaultsEmptyInStageOrder', 'ProjectionTagsRowTextKeepsNoTagSuffix', 'ProjectionTagsSharesStableAcrossRestage', 'ProjectionTagsExcludedFromStableHash', 'ProjectionTagsSurvivesFilterScopeAndCollapse', 'ProjectionTagsHeadersAndPastEndReadEmpty', 'TagsSurvivesCollapseAndToggleBack', 'TagsSurvivesFilterChangeAtNewRow', 'TagsComposesWithProjectScope', 'ProjectionFixesDefaultsEmptyInStageOrder', 'ProjectionFixesRowTextKeepsNoFixSuffix', 'ProjectionFixesSharesStableAcrossRestage', 'ProjectionFixesExcludedFromStableHash', 'ProjectionFixesSurvivesFilterScopeAndCollapse', 'ProjectionFixesHeadersAndPastEndReadEmpty', 'FixesSurvivesCollapseAndToggleBack', 'FixesSurvivesFilterChangeAtNewRow', 'FixesComposesWithProjectScope', 'ProjectionLiveSessionAssignsStageOrderWithLegacyEmpty', 'ProjectionLiveSessionRowTextKeepsNoSessionSuffix', 'ProjectionLiveSessionSharesStableAcrossRestage', 'ProjectionLiveSessionExcludedFromStableHash', 'ProjectionLiveSessionSurvivesFilterScopeAndCollapse', 'ProjectionLiveSessionHeadersAndPastEndReadEmpty', 'LiveSessionSurvivesCollapseAndToggleBack', 'LiveSessionSurvivesFilterChangeAtNewRow', 'LiveSessionComposesWithProjectScope', 'QuickFixPreviewReturnsBoundEditWithZeroWrites', 'QuickFixApplyCommitsOnceThroughStore', 'QuickFixUnknownFixRefusesWithZeroWrites', 'QuickFixStaleVersionRefusesWithZeroWrites', 'QuickFixOverlappingSpanRefusesWithZeroWrites', 'QuickFixTwoStablesStayIndependent', 'QuickFixPreviewLeavesDocumentUnchanged', 'QuickFixApplyChangesDocumentOnce', 'QuickFixUnknownFixAndHeaderRowsRefuse', 'QuickFixStaleBoundEditRefusesAfterAdvance', 'QuickFixPreviewComposesWithProjectScope', 'RetirementRemovesOnlyNamedOperationKeepingOthers', 'RetirementEmptyAndUnknownRemoveNothing', 'RetirementPreservesBatchIdentitiesWithoutReuse', 'RetirementKeepsStableIdentitiesOfSurvivors', 'RetirementPrunesOnlyEmptiedCollapsedFiles', 'RetirementKeepsHeadersWellFormedAfterRetire', 'RetirementKeepsOtherOperationPlusLegacyRow', 'RetirementEmptyAndUnknownChangeNothing', 'RetirementComposesWithCollapseAndToggleBack', 'RetirementComposesWithProjectScope', 'RestageRebuildReplacesOnlyNamedBatchKeepingOthers', 'RestageEmptyRestagesNothing', 'RestageUnknownStagesFreshRowsWhileRetiringNothing', 'RestagePreservesBatchIdentitiesWithoutReuse', 'RestageKeepsStableIdentitiesOfSurvivors', 'RestagePrunesOnlyEmptiedCollapsedFiles', 'RestageKeepsHeadersWellFormedAfterRestage', 'RestageEmptyChangesNothing', 'RestageUnknownStagesFreshWhileRetiringNothing', 'RestageComposesWithCollapseAndToggleBack', 'RestageComposesWithProjectScope', 'BuildOperationBindsProductionRowsToItsOperation', 'RunOperationKeepsProductionRowsEmpty', 'IdleProductionRowsKeepEmptyOperation', 'RowsAfterOperationCloseKeepEmptyOperation', 'RetiringBoundOperationKeepsLegacyRows', 'StoredRecordNavigatesAfterTheOutputRowsAreCleared', 'StoredRelativeRecordResolvesAgainstTheProjectRoot', 'StoredRecordWithAnEmptyFileNameRefuses', 'StoredRecordForAMissingFileRefusesWithoutOpening', 'SecondBuildOperationRetiresOnlyFirstBuildBatch', 'RunClearKeepsBuildBatchWithResynchronisedRows', 'ClearOutputKeepsEveryBatch', 'SurvivorActivationAfterClearOpensStoredFile', 'OwnerGenerationRemovesOnlyNamedPairKeepingOthers', 'OwnerGenerationEmptyAndUnknownRemoveNothing', 'OwnerGenerationPreservesBatchIdentitiesWithoutReuse', 'OwnerGenerationKeepsStableIdentitiesOfSurvivors', 'OwnerGenerationPrunesOnlyEmptiedCollapsedFiles', 'OwnerGenerationKeepsHeadersWellFormedAfterRetire', 'OwnerGenerationRetirementKeepsOtherGenerationPlusOtherOwnerPlusLegacyPlusLive', 'OwnerGenerationRetirementEmptyAndUnknownChangeNothing', 'OwnerGenerationRetirementComposesWithCollapseAndToggleBack', 'OwnerGenerationRetirementComposesWithProjectScope', 'TargetMappingGroupsUnderLocalWhileRawKeepsTarget', 'TargetMappingEmptyAndUnmappedStageUnchanged', 'TargetMappingClearRestoresIdentityWithoutRewritingHistory', 'TargetMappingMapsRelatedLocationsWithEntry', 'TargetMappingPreservesBatchAndStableFollowsLocal', 'TargetMappingKeepsHeadersWellFormedAfterMapping', 'TargetMappingStagesUnderLocalAndNavigatesWhileUnmappedKeepsTarget', 'TargetMappingEmptyStagesEverythingUnchanged', 'TargetMappingComposesWithProjectScope', 'ColonGccParsesSeverityWithProducer', 'ColonGccSeverityIsCaseInsensitive', 'ColonMakeBareDefaultsErrorWithColumnOne', 'ColonMakeWithColumnParsesFileLineColumn', 'ColonDrivePrefixStaysIntact', 'ColonRejectsUnknownSeverityAndBadLocations', 'ColonProjectionGroupsLikeFpc', 'ColonMixedStagesGroupAndNavigate', 'ColonSeveritiesFilterToErrors', 'ColonTargetMappingMapsGccRow', 'HeapTrcFrameParsesFileLineWithWarning', 'HeapTrcAbsoluteFrameKeepsDrivePath', 'HeapTrcRejectsAddressOnlyHeadersAndBadLocations', 'HeapTrcProjectionGroupsLikeFpc', 'HeapTrcMixedStagesGroupAndNavigate', 'HeapTrcWarningsFilterKeepsWhileErrorsDrops', 'HeapTrcRejectsStageNothingAndMappingComposes', 'GenericMatcherParsesFourGroupsWithError', 'GenericMatcherShortFormDefaultsColumnOne', 'GenericMatcherMalformedDegradesWithReason', 'GenericMatcherRejectsBadLocations', 'GenericMatcherProjectionGroupsLikeFpc', 'GenericMixedStagesGroupAndNavigate', 'GenericInvalidPatternStagesNothingWhileFpcSurvives', 'GenericTargetMappingMapsGenericRow', 'MultilineFourGroupsJoinContinuationsWithError', 'MultilineShortFormDefaultsColumnOne', 'MultilineBoundCompletesAtMaxLinesWithFreshStart', 'MultilineStaleCompletesByAgeWhileHugeAgePends', 'MultilineMalformedDegradesWithReason', 'MultilineRejectsBadStartLocations', 'MultilineMixedStagesGroupAndNavigate', 'MultilineBoundPlusFlushComposeTwoRows', 'MultilineInvalidPatternStagesNothingWhileFpcSurvives', 'MultilineRoutesStartPlusContinuationsAsOneDiagnostic', 'MultilineBoundCompletesWithoutBlank', 'MultilineExitFlushCompletesTrailingStart', 'MultilineMalformedDegradesWhileLegacyHits', 'MultilineMalformedStagesAConfigurationDiagnostic', 'MultilineMalformedSiblingStillRoutesBesideTheDiagnostic', 'ReadinessPortObservationPromotesToReadyWhileRunning', 'ReadinessUnlistenedPortKeepsWatchingWithoutADiagnostic', 'ReadinessPortRoundTripPreservesPort', 'MissingReadinessPortDefaultsToNone', 'RenderDefinitionNamesReadinessPortWhenDeclared', 'BackgroundPreBuildHookReleasesOnReadyLineWithZeroExits', 'BackgroundPreBuildHookWithoutLineStartsNothing', 'DegradedBackgroundPreBuildHookRefusesTheBuild', 'BackgroundPreLaunchHookReleasesOnReadyLineWithZeroExits', 'BackgroundPreDeployHookReleasesOnReadyLineWithZeroExits', 'RenderGroupListsMembersWithDefaultMarked', 'RenderGroupOfNoTasksSaysSo', 'RenderGroupsNamesEachGroupWithCounts', 'RenderGroupsOfNoGroupsSaysSo', 'GroupMembersListInDeclarationOrder', 'UnknownGroupListsNothing', 'DeclaredGroupsListFirstSeenSkippingEmpties', 'TasksGroupButtonIsWired', 'TasksGroupWithEmptyNameListsGroupsWithZeroSpawns', 'TasksGroupWithUnknownNameRefusesWithZeroSpawns', 'AttachedUserToolRunsWithHistoryAndZeroDialogs', 'AttachedSharedToolPromptsTrustBeforeSpawning', 'UnknownToolRefusesNamingItWithZeroSpawns', 'ToolRunWhilePlanActiveRefusesNamingPlan', 'DetachedToolRefusesWithDisclaimerAndZeroSpawns', 'TasksRunToolButtonIsWired', 'TasksRunToolWithEmptyNameStartsNoRun', 'TasksRunToolWithUnknownNameRefusesWithZeroSpawns', 'AliveProcessAnswersTrue', 'DeadProcessAnswersFalse', 'CrashLedgerNoteUpsertsOneEntryPerPlan', 'CrashLedgerSettleDropsThePlanKey', 'CrashLedgerUncleanSurvivesAReload', 'CrashLedgerMissingLoadsEmpty', 'CrashLedgerMalformedLoadsEmpty', 'CrashLedgerSeededWithLivePidReportsByNameAndClears', 'CrashLedgerAllDeadPrunesSilently', 'CrashLedgerMissingBindsSilently', 'CrashPlanStartNotesAndPlanEndForgets', 'TimedOutNodeSummaryNamesTheReadinessCause', 'LatchSkipsAnEmptyReadinessCause', 'LatchedCleanupTailKeepsTheReadinessCause', 'PlainFailureSummaryCarriesNoReadinessCause', 'TaskMultilineRoutesParsedRowToOutputSurface', 'ReadinessOutputSignalPromotesToReadyWhileRunning', 'ReadinessStaysWatchingWhileRunningWithoutSignal', 'ReadinessTimeoutDegradesWhileStillRunning', 'ReadinessRuledExitWithoutSignalDegrades', 'ReadinessRulelessExitStopsWithLegacyText', 'ReadinessStopBeforeExitStops', 'ReadinessProviderSignalsMoveOnlyOwnedStates', 'ReadinessWaitAnswersReadyVersusDeadline', 'RenderNamesReadyAndDegradedRuns', 'RenderNamesOriginAndGroupInRow', 'RenderNamesBareOriginWhenGroupEmpty', 'RenderKeepsExitTextWithOriginAndGroup', 'PreBuildHookRunsBeforeTheCompilerStarts', 'PreBuildHookFailureRefusesTheBuild', 'UnknownPreBuildHookRefusesWithZeroRunners', 'PreHookDiagnosticRoutesToTheSharedOutput', 'PostBuildHookRunsAfterCompletion', 'PostBuildHookFailureReportedButResultStands', 'BuildHooksRoundTripPreservesNames', 'PreLaunchHookRunsBeforeTheLauncherStarts', 'PreLaunchHookFailureRefusesTheRun', 'UnknownPreLaunchHookRefusesWithZeroRunners', 'PreLaunchDiagnosticRoutesToTheSharedOutput', 'PostRunHookRunsAfterCompletion', 'PostRunHookFailureReportedButResultStands', 'RunProfileRefusedBusyWhileHookPending', 'LaunchHooksRoundTripPreservesNames', 'TExtToolImportTests', 'FullFieldMappingImportsEveryField', 'ScannerMappingKeepsKnownTokensAndReviewsUnknown', 'MacroReferenceImportsVerbatimAndReviews', 'LegacyFlagsMapToScanners', 'MalformedDocumentRefusesWithZeroTools', 'MissingCountLoadsEmpty', 'ImportedToolsLandInTheListWithEnvironmentCarried', 'ImportScannerAndMacroReviewsReachTheDialogs', 'MalformedImportRefusesWithZeroTools', 'MissingImportFileRefusesNamingThePath', 'ToolCarriesEnvironmentIntoTheTask', 'ExternalToolsRoundTripPreservesEveryField', 'SidecarWithoutToolsKeyLoadsEmpty', 'MalformedToolEntryRefusesWithZeroTools', 'ImportedToolsPersistAcrossABoundSidecar', 'DeployHooksRoundTripPreservesNames', 'DeployPreHookSuccessDeploysTheFile', 'DeployPreHookFailureRefusesWithNothingDeployed', 'UnknownPreDeployHookRefusesWithZeroRunners', 'PostDeployHookFailureReportedButResultStands')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($workspaceCase)) -Message "the professional-workspace corpus never ran: $workspaceCase"
    }
    Write-Output 'Smoke workspace: the group, package, search and rename corpora all ran.'

    $contextFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StartupCombo') -Message 'the startup selector the startup-fill mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ToolchainCombo') -Message 'the toolchain selector is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProfileCombo') -Message 'the profile selector is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProfileSelectForTest') -Message 'the select-without-run seam is missing'
    Write-Output 'Smoke workspace: the startup plus toolchain plus profile selectors are present.'

    $problemsUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.problems.pas')
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TTyProblemsProjection') -Message 'the problems projection the output-row mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'OutputRow') -Message 'the output-row mapping the navigation mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'FilteredCount') -Message 'the severity filter the filter mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsWin') -Message 'the problems bottom window is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsMemo') -Message 'the problems memo is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RefreshProblems') -Message 'the problems refresh the poll path needs is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProblemsActivate') -Message 'the problems activation the mapped navigation needs is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'LayoutPageProblems') -Message 'the problems page id the reveal needs is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineForTest') -Message 'the output staging seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ActivateProblemsRowForTest') -Message 'the problems activation seam is missing'
    Write-Output 'Smoke problems: the projection plus shelf page plus reveal plus mapped navigation are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'FilteredRowText') -Message 'the filtered row text the raw-index mutation removes is missing'
    $presentationUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.presentation.pas')
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'ProblemsStatusText') -Message 'the problems status text the zero-guard mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsFilterCombo') -Message 'the problems filter combo is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProblemsFilterChange') -Message 'the filter change handler the unfiltered-render mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'SelectProblemsFilterForTest') -Message 'the filter selection seam is missing'
    Write-Output 'Smoke problems: the severity filter plus status counts are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupHeaderText') -Message 'the group header text the severity-group mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoLine') -Message 'the memo line mapping the header-shift mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupedRowText') -Message 'the grouped row text the flat-render mutation removes is missing'
    Write-Output 'Smoke problems: the file groups plus header navigation are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupCountInProject') -Message 'the scoped group count the scope-ignoring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'SameFileName') -Message 'the exact scope matching the substring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ProblemTotals') -Message 'the in-scope totals the unfiltered-status mutation removes are missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsScopeCombo') -Message 'the problems scope combo is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProblemsScopeChange') -Message 'the scope change handler the unscoped-render mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'SelectProblemsScopeForTest') -Message 'the scope selection seam is missing'
    Write-Output 'Smoke problems: the project scope plus in-scope totals are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupCountInBuildContext') -Message 'the context group count the context-ignoring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'SameText') -Message 'the case-insensitive context matching the case-sensitive mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ProblemTotalsInBuildContext') -Message 'the in-context totals the unfiltered-status mutation removes are missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsContextCombo') -Message 'the problems context combo is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProblemsContextChange') -Message 'the context change handler the context-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'SelectProblemsContextForTest') -Message 'the context selection seam is missing'
    Write-Output 'Smoke problems: the build context scope plus in-context totals are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupCountInFullContext') -Message 'the full-context group count the target-ignoring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'BuildTargetCpu') -Message 'the target snapshot the empty-capture mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'BuildToolchainFingerprint') -Message 'the fingerprint snapshot the exact-match mutation needs is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'BuildProfileName') -Message 'the profile snapshot the profile-ignoring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ProblemTotalsInFullContext') -Message 'the in-full-context totals the unfiltered-status mutation removes are missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'CollectProblemsFullContext') -Message 'the full-context capture the empty-target mutation removes is missing'
    Write-Output 'Smoke problems: the full build context scope plus in-context totals are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupCountInProducer') -Message 'the producer group count the producer-ignoring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'BuildProducer') -Message 'the producer snapshot the producer-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ProblemTotalsInProducer') -Message 'the in-producer totals the unfiltered-status mutation removes are missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsProducerCombo') -Message 'the problems producer combo is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProblemsProducerChange') -Message 'the producer change handler the producer-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'SelectProblemsProducerForTest') -Message 'the producer selection seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithProducerForTest') -Message 'the producer staging seam is missing'
    Write-Output 'Smoke problems: the producer scope plus in-producer totals are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'GroupCountInLifecycle') -Message 'the lifecycle group count the lifecycle-ignoring mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'BuildLifetime') -Message 'the lifecycle snapshot the lifecycle-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ProblemTotalsInLifecycle') -Message 'the in-lifecycle totals the unfiltered-status mutation removes are missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsLifecycleCombo') -Message 'the problems lifecycle combo is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleProblemsLifecycleChange') -Message 'the lifecycle change handler the lifecycle-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'SelectProblemsLifecycleForTest') -Message 'the lifecycle selection seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithLifecycleForTest') -Message 'the lifecycle staging seam is missing'
    Write-Output 'Smoke problems: the lifecycle scope plus in-lifecycle totals are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'SetGroupCollapsed') -Message 'the collapse setter the collapse-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'IsGroupCollapsed') -Message 'the collapse query the collapse-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ToggleGroupCollapsed') -Message 'the collapse toggle the never-toggling mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ToggleMemoHeader') -Message 'the header toggle the never-toggling mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match '\[\+\]') -Message 'the collapsed header mark the suffix-dropping mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ToggleMemoHeader') -Message 'the shelf header toggle is missing'
    Write-Output 'Smoke problems: the collapsible file groups plus header toggle are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'BatchIdentity') -Message 'the batch identity the sequence mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoBatchIdentity') -Message 'the memo identity mapping the row-index mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'FNextBatchIdentity') -Message 'the batch sequence the constant-identity mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsBatchIdentityForTest') -Message 'the shelf identity seam is missing'
    Write-Output 'Smoke problems: the batch identity plus memo identity mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'StableIdentity') -Message 'the stable identity the empty-stable mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoStableIdentity') -Message 'the memo stable mapping the row-fed mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'StableHash') -Message 'the stable hash the content-blind mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsStableIdentityForTest') -Message 'the shelf stable seam is missing'
    Write-Output 'Smoke problems: the stable identity plus memo stable mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'CodeAt') -Message 'the code accessor the empty-code mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoCode') -Message 'the memo code mapping the row-text mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsCodeForTest') -Message 'the shelf code seam is missing'
    Write-Output 'Smoke problems: the diagnostic code plus memo code mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'OperationAt') -Message 'the owner accessor the empty-owner mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoOperation') -Message 'the memo owner mapping the row-text mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'OwningOperation') -Message 'the owner field the hash-fed mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsOperationForTest') -Message 'the shelf owner seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithOperationForTest') -Message 'the owner staging seam is missing'
    Write-Output 'Smoke problems: the owning operation plus memo owner mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'EndLineAt') -Message 'the range end accessor the zero-end mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'EndColumnAt') -Message 'the range column accessor the zero-end mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoRangeEnd') -Message 'the memo range mapping the missing-seam mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'EndLine') -Message 'the range end field the hash-fed mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsEndLineForTest') -Message 'the shelf range end seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsEndColumnForTest') -Message 'the shelf range column seam is missing'
    Write-Output 'Smoke problems: the versioned range plus memo range mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'RelatedLocationCountAt') -Message 'the related count accessor the empty-related mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryRelatedLocationAt') -Message 'the related accessor the bad-index mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoRelatedCount') -Message 'the memo related mapping the missing-seam mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoRelatedLocation') -Message 'the memo related location the file-swap mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'RelatedLocations') -Message 'the related field the hash-fed mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsRelatedCountForTest') -Message 'the shelf related count seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsRelatedLocationForTest') -Message 'the shelf related location seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithRelatedForTest') -Message 'the related staging seam is missing'
    Write-Output 'Smoke problems: the related locations plus memo related mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TagCountAt') -Message 'the tag count accessor the empty-tags mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'HasTagAt') -Message 'the tag membership the always-true mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoTagCount') -Message 'the memo tag mapping the missing-seam mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoHasTag') -Message 'the memo tag membership the always-true mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsTagCountForTest') -Message 'the shelf tag count seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsHasTagForTest') -Message 'the shelf tag membership seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithTagsForTest') -Message 'the tags staging seam is missing'
    Write-Output 'Smoke problems: the tags plus memo tag mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'FixCountAt') -Message 'the fix count accessor the empty-fixes mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'HasFixAt') -Message 'the fix membership the always-true mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoFixCount') -Message 'the memo fix mapping the missing-seam mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoHasFix') -Message 'the memo fix membership the always-true mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsFixCountForTest') -Message 'the shelf fix count seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsHasFixForTest') -Message 'the shelf fix membership seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithFixesForTest') -Message 'the fixes staging seam is missing'
    Write-Output 'Smoke problems: the fixes plus memo fix mapping are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'LiveSessionAt') -Message 'the live session accessor the empty-session mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'TryMemoLiveSession') -Message 'the memo live session mapping the missing-seam mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'LiveSession') -Message 'the live session field the hash-fed mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ProblemsLiveSessionForTest') -Message 'the shelf live session seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageOutputLineWithLiveSessionForTest') -Message 'the live session staging seam is missing'
    Write-Output 'Smoke problems: the live session plus memo live session mapping are present.'

    $quickfixUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.quickfix.pas')
    Assert-TyFPCodeSmoke -Condition ($quickfixUnitText -match 'TTyProblemQuickFixRegistry') -Message 'the quickfix registry the skip-commit mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($quickfixUnitText -match 'BindFixEdit') -Message 'the quickfix bind the missing-seam mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($quickfixUnitText -match 'TryPreviewFix') -Message 'the quickfix preview the always-true mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($quickfixUnitText -match 'ApplyFix') -Message 'the quickfix apply the skip-commit mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'BindProblemsFixEditForTest') -Message 'the shelf quickfix bind seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TryPreviewProblemsFixForTest') -Message 'the shelf quickfix preview seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ApplyProblemsFixForTest') -Message 'the shelf quickfix apply seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TryProblemsQuickFixRow') -Message 'the scoped quickfix row helper is missing'
    Write-Output 'Smoke problems: the quickfix transactions plus scoped seams are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'RetireOperation') -Message 'the retirement the wipe-store mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RetireProblemsOperationForTest') -Message 'the shelf retirement seam is missing'
    Write-Output 'Smoke problems: the operation retirement plus shelf seam are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'RestageOperation') -Message 'the restage the stage-first mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RestageProblemsOperationForTest') -Message 'the shelf restage seam is missing'
    Write-Output 'Smoke problems: the rebuild restage plus shelf seam are present.'

    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StagingOperation') -Message 'the bound staging operation the empty-stage mutation removes is missing'
    Write-Output 'Smoke problems: the production build binding plus shelf seam are present.'

    $controllerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($controllerText -match 'NavigateDiagnosticRecord') -Message 'the stored-record navigation the row-trusting mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'NavigateDiagnosticRecord') -Message 'the shelf stored navigation the row-trusting mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ClearOutputForTest') -Message 'the output-clear seam the wipe-store mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RetireOperation\(FOpenOperationId\)') -Message 'the rebuild retire the double-batch mutation removes is missing'
    Write-Output 'Smoke problems: the rebuild keeps others plus stored navigation are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'RetireOwnerGeneration') -Message 'the owner generation retirement the root-only mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RetireProblemsOwnerGenerationForTest') -Message 'the shelf owner generation seam is missing'
    Write-Output 'Smoke problems: the owner generation retirement plus shelf seam are present.'

    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'SetTargetMapping') -Message 'the target mapping setter the identity mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'ClearTargetMapping') -Message 'the target mapping clear the history-rewrite mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($problemsUnitText -match 'MapTargetPath') -Message 'the target path mapper the prefix-folding mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'SetProblemsTargetMappingForTest') -Message 'the shelf target mapping seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'ClearProblemsTargetMappingForTest') -Message 'the shelf target mapping clear seam is missing'
    Write-Output 'Smoke problems: the target local path mapping plus shelf seam are present.'

    $diagnosticsUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/build/tyfpcode.build.diagnostics.pas')
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match 'TryColonParse') -Message 'the colon parser the FPC-only mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match "'GCC'") -Message 'the GCC producer the Make-only mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match "'Make'") -Message 'the Make producer the GCC-only mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match 'MapColonSeverity') -Message 'the case-insensitive severity map the case-sensitive mutation removes is missing'
    Write-Output 'Smoke problems: the Make plus GCC colon location formats are present.'

    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match 'TryHeapTrcParse') -Message 'the heaptrc parser the colon-only mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match "'HeapTrc'") -Message 'the HeapTrc producer the warning-to-error mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'FProblemsMemoSignature') -Message 'the memo signature the stale-render mutation removes is missing'
    Write-Output 'Smoke problems: the heaptrc frame locations plus memo signature are present.'

    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match 'TGenericProblemMatcher') -Message 'the generic matcher the no-matcher mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match "'Generic'") -Message 'the Generic producer the warning mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageGenericLineForTest') -Message 'the generic staging seam is missing'
    Write-Output 'Smoke problems: the generic regex matcher plus staging seam are present.'

    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match 'TBoundedMultilineMatcher') -Message 'the multiline matcher the no-feed mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match "'Multiline'") -Message 'the Multiline producer the drain mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagnosticsUnitText -match 'FlushIfStale') -Message 'the stale-flush bound the never-stale mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'StageMultilineLineForTest') -Message 'the multiline staging seam is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'FlushMultilineForTest') -Message 'the multiline flush seam is missing'
    Write-Output 'Smoke problems: the bounded multiline matcher plus staging seam are present.'

    $taskRunUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.task.pas')
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'DrainMultilineCompletions') -Message 'the completion drain the no-drain mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TTyReadinessState') -Message 'the readiness state the no-promotion mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'WaitForReady') -Message 'the ready query the hook path needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'CheckReadinessTimeout') -Message 'the timeout evaluation the no-timeout mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ApplyExitReadiness') -Message 'the exit mapping the always-stopped mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'SignalDegraded') -Message 'the provider signal the naming row needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'MaxLines') -Message 'the matcher bound the legacy-only mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'Flush') -Message 'the exit flush the no-flush mutation removes is missing'
    $taskStoreUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.store.pas')
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'maxlines') -Message 'the persisted bound the no-write mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'readiness') -Message 'the persisted rule the no-rule mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'readinesstimeoutms') -Message 'the persisted rule timeout the no-rule mutation removes is missing'
    Write-Output 'Smoke problems: the task multiline routing plus bound persistence are present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'Description') -Message 'the description field the description row needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'description') -Message 'the persisted description the round-trip needs is missing'
    Write-Output 'Smoke tasks: the task description declaration with persistence is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ContextExpression') -Message 'the context field the context row needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'contextExpression') -Message 'the persisted context the round-trip needs is missing'
    Write-Output 'Smoke tasks: the task context declaration with persistence is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'DependencyOrder') -Message 'the order field the order row needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'dependencyOrder') -Message 'the persisted order the round-trip needs is missing'
    Write-Output 'Smoke tasks: the task dependency-order declaration with persistence is present.'

    $tasksViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.tasksview.pas')
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksStateReady') -Message 'the ready naming the no-naming mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksStateDegraded') -Message 'the degraded naming the no-naming mutation removes is missing'
    Write-Output 'Smoke tasks: the readiness naming is present.'

    $controllerUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TTyBuildHookPhase') -Message 'the hook phase the no-start mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CheckBuildHook') -Message 'the hook poll check the no-start mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'StartPostBuildHook') -Message 'the post-hook start the no-post mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SetBuildHooks') -Message 'the hook seam the tests drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PreBuildTask') -Message 'the pre-build hook the failure mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PostBuildTask') -Message 'the post-build hook the no-post mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'buildHooks') -Message 'the persisted hooks the round-trip case needs are missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CheckLaunchHook') -Message 'the launch poll check the no-start mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'StartPostRunHook') -Message 'the post-run start the no-post mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SetLaunchHooks') -Message 'the launch seam the tests drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PreLaunchTask') -Message 'the pre-launch hook the failure mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PostRunTask') -Message 'the post-run hook the no-post mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'launchHooks') -Message 'the persisted launch hooks the round-trip case needs are missing'
    Write-Output 'Smoke tasks: the build hook orchestration plus persistence are present.'
    Write-Output 'Smoke tasks: the launch hook orchestration plus persistence are present.'

    $importUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.import.pas')
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'TryImportExtTools') -Message 'the importer the tests drive is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'ScanOutputForFPCMessages') -Message 'the legacy flag mapping the legacy case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'EnvironmentOverrides') -Message 'the environment mapping the full-field case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'needs manual review') -Message 'the review report the scanner plus macro cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'Tool') -Message 'the tool identity the mapping needs is missing'
    Write-Output 'Smoke tasks: the external-tool import mapping plus review report are present.'

    $toolsUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.tools.pas')
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ImportExternalTools') -Message 'the import entry the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ExternalToolCount') -Message 'the tool count seam the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'needs manual matcher wiring') -Message 'the scanner notice the review case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($toolsUnitText -match 'Environment: TTyTaskEnvironmentArray') -Message 'the carried environment the mapping case needs is missing'
    Write-Output 'Smoke tasks: the external-tool import wiring into the tool list is present.'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'Imported.Tool.Title := Title') -Message 'the imported title mapping the title case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'Tool.Title := Imported.Tool.Title') -Message 'the landed title copy the landing case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TitleLeafSurvivesIntoDisplayTitle')) -Message 'the import title case never ran: TitleLeafSurvivesIntoDisplayTitle'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportedToolKeepsItsTitleOnLanding')) -Message 'the landing title case never ran: ImportedToolKeepsItsTitleOnLanding'
    Write-Output 'Smoke tasks: the importer carries the declared tool title into the display field.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'BindTaskSidecar') -Message 'the sidecar seam the persistence case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'externalTools') -Message 'the persisted tool list the round-trip case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'an external tool entry is not an object') -Message 'the tool refusal the malformed case needs is missing'
    Write-Output 'Smoke tasks: the external-tool persistence across the bound sidecar is present.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SetDeployHooks') -Message 'the deploy seam the hook cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'Pre-deploy hook: ') -Message 'the pre-deploy announcement the success case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The deploy hook failed, so nothing was deployed: ') -Message 'the pre-deploy refusal the failure case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The post-deploy hook failed: ') -Message 'the post-deploy report the standby case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'A deploy is already running\.') -Message 'the busy guard the pending case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'deployHooks') -Message 'the persisted deploy hooks the round-trip case needs are missing'
    Write-Output 'Smoke tasks: the deploy task hooks around the pipeline are present.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SetDebugHooks') -Message 'the debug seam the hook cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'DebugHooks') -Message 'the debug getter the hooks listing drives is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'debugHooks') -Message 'the persisted debug hooks the round-trip case needs are missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DebugHooksRoundTripPreservesNames')) -Message 'the debug round-trip case never ran: DebugHooksRoundTripPreservesNames'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'DebugHooks') -Message 'the debug hooks the window listing drives are missing'
    Write-Output 'Smoke tasks: the debug post-hook is declared around the pipeline.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RegisterCommandTask') -Message 'the command registration seam the command cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'IsCommandTaskRegistered') -Message 'the command registration query the build-project case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'LastCommandInvocation') -Message 'the invocation ledger head the ancestry case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SyncCommandDeps') -Message 'the hook-fed command dependency sync the cycle case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CommandBuildProjectId') -Message 'the build.project command id the provider mapping needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'taskrun-') -Message 'the minted parent operation id the ancestry case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ResolveRunPlanWithCommands') -Message 'the command-aware plan resolution the cycle case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TTyCommandDepsResolver') -Message 'the implicit command dependency seam the cycle case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskUnknownCommandPrefix') -Message 'the unknown-command refusal the refusal case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match "Result\.Add\('command'") -Message 'the persisted command reference the round-trip case needs is missing'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath (Join-Path $repoRoot 'src/term/tyfpcode.term.commandtask.pas') -PathType Leaf) -Message 'the command-task provider unit is missing'
    Write-Output 'Smoke tasks: the command-task provider with ancestry and cycle guard is present.'

    foreach ($commandCase in @(
        'CommandRoundTripPreservesReference',
        'RegisteredCommandExecutesRecordingAncestry',
        'CommandDepsCycleRefusesNamingTheLoop',
        'UnknownCommandRefusesByName',
        'CommandTaskRunsRegisteredCommandWithAncestry',
        'BuildProjectCommandRunsTheRealBuild',
        'CommandCycleThroughPreBuildHookRefusesWithZeroSpawns',
        'UnknownCommandTaskRefusesNamingTheCommand')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($commandCase)) -Message "the command-task corpus never ran: $commandCase"
    }
    Write-Output 'Smoke tasks: the command execution, ancestry, cycle and unknown-command corpora all ran.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FPendingPlan') -Message 'the pending-plan slot the execution cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ContinueTaskPlan') -Message 'the plan-advance seam the order case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AdvanceTaskPlan') -Message 'the poll-tick advance the fail-fast case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FPendingPlanStopped') -Message 'the stop flag the cancellation case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task plan failed: ') -Message 'the fail-fast summary the failure case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task plan could not start: ') -Message 'the launch-failure summary the launch case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task plan was cancelled: ') -Message 'the cancellation summary the stop case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AppMessageTaskPlanBusy \+ FPendingPlanName') -Message 'the overlap guard the overlap cases drive is missing'
    Write-Output 'Smoke tasks: the sequential plan execution with fail-fast is present.'
    Write-Output 'Smoke tasks: the overlapping-plan refusal reuses the active-plan shape.'

    foreach ($planCase in @(
        'PlanExecutesDependenciesFirstInOrder',
        'PlanFailFastNamesNodeSkipsTheRest',
        'PlanStopAbandonsLaterNodesAsCancelled',
        'PlanLaterLaunchFailureNamesTheNode',
        'PlanCommandFailureFailsThePlanNamingTheNode',
        'PlanExecutesCommandNodeInlineAtItsPosition',
        'OverlappingRunTaskRefusesNamingTheRunningPlan',
        'OverlappingRefusalMatchesTheRerunShape',
        'WorkspaceRootStoredAtBindTimeIsExact',
        'UnboundWorkspaceFolderExpandsEmpty',
        'RebindingMovesTheWorkspaceRoot',
        'MultipleChoiceRoundTripsByName',
        'UnknownKindTextFallsBackToText',
        'MultiChoiceAnswerExecutesCommaJoined',
        'MultiChoiceOffListMemberRefusesNamingBoth',
        'MultiChoiceSpacedMemberRefuses',
        'OptionalMultiChoiceEmptyResolvesEmpty',
        'SelectionExpandsWithProvenance',
        'EmptySelectionExpandsEmptyWithProvenance',
        'SelectedTextReadsThroughTheSurface',
        'PreviewResolvesLiveSelectionSilently',
        'RunTaskExecutesSelectionUtf8Exact',
        'PreviewShowsEmptySelectionVisibly',
        'OriginAndGroupRoundTripPreservesBoth',
        'MissingOriginAndGroupDefaultToWorkspaceAndEmpty',
        'UnknownOriginRefusesNamingIt',
        'ResolvedPlanCarriesOriginAndGroup',
        'RenderNamesOriginAndGroupInRow',
        'RenderNamesBareOriginWhenGroupEmpty',
        'RenderKeepsExitTextWithOriginAndGroup',
        'SharedTaskFirstRunPromptsBeforeSpawning',
        'SharedTaskDeniedFirstRunRefusesWithZeroSpawns',
        'SharedTaskSecondRunPromptsNothing',
        'RedefinedExecutableForgetsTrustUntilReprompted',
        'RedefinedGroupKeepsTrust',
        'UserTaskNeverPromptsForTrust',
        'AutoRunRoundTripPreservesGranted',
        'MissingAutoRunDefaultsToManual',
        'ResolvedPlanCarriesAutoRun',
        'GrantedSidecarLoadSpawnsNothing',
        'AutoRunGateDeniesByDefaultAndAllowsWhenGranted',
        'RedefineExecutableMarksCommandChanged',
        'RedefineGroupAloneMarksCommandUnchanged',
        'RedefinedShellLineClearsGrantUntilRegranted',
        'RedefinedGroupKeepsGrant',
        'OnOpenRoundTripPreservesDeclared',
        'MissingOnOpenDefaultsToOff',
        'ResolvedPlanCarriesOnOpen',
        'DeclaredOnOpenLoadSpawnsNothingAndGateDenies',
        'DeclaredOnOpenStillStartsThroughManualRun',
        'OnSaveRoundTripPreservesDeclared',
        'MissingOnSaveDefaultsToOff',
        'ResolvedPlanCarriesOnSave',
        'DeclaredOnSaveLoadSpawnsNothingAndGateDenies',
        'DeclaredOnSaveStillStartsThroughManualRun',
        'SharedShellTaskFirstRunNamesTheInteractiveShell',
        'SharedExecutableTaskFirstRunNamesNoShell',
        'SharedShellTaskFirstRunNamesFilesystemScope',
        'SharedExecutableTaskFirstRunNamesFilesystemScope',
        'OnSaveBehaviorRoundTripPreservesDeclared',
        'MissingOnSaveBehaviorDefaultsSafely',
        'ResolvedPlanCarriesOnSaveBehavior',
        'RedefineOnSaveBehaviorAloneMarksCommandUnchanged',
        'GrantedTaskAutoRunsThroughTheEntry',
        'UngrantedTaskAutoRunRefusesWithZeroSpawns',
        'RedefinedGrantClearedRequiresRegrant',
        'AutoRunWhilePlanActiveRefusesNamingRunningPlan')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($planCase)) -Message "the plan-execution corpus never ran: $planCase"
    }
    Write-Output 'Smoke tasks: the order, fail-fast, cancellation, launch-failure and inline-command corpora all ran.'
    Write-Output 'Smoke tasks: the overlap-refusal and shared-shape corpora all ran.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FTaskWorkspaceRoot') -Message 'the stored workspace root the depth cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FTaskWorkspaceRoot := ExtractFileDir\(APath\)') -Message 'the bind-time root recording the rebind case drives is missing'
    Write-Output 'Smoke tasks: the stored workspace root with bind-time recording is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'tikMultipleChoice') -Message 'the multiple-choice kind the persistence cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'multichoice') -Message 'the multichoice kind name the round-trip case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'tikMultipleChoice') -Message 'the multi-member validation the refusal cases drive is missing'
    Write-Output 'Smoke tasks: the multiple-choice declaration, persistence and validation are present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskOriginName') -Message 'the shared origin naming the explorer rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'TaskOriginName') -Message 'the shared origin naming the store now uses is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ProvenanceText') -Message 'the provenance text the explorer cases drive is missing'
    Write-Output 'Smoke tasks: the explorer origin and group projection is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ttoImported') -Message 'the imported origin the round-trip case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'unknown task origin') -Message 'the strict origin refusal the unknown-origin case drives is missing'
    Write-Output 'Smoke tasks: the task origin and group declaration with persistence are present.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AskTaskTrust') -Message 'the trust question the first-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ConfirmPlanTrust') -Message 'the pre-spawn trust gate the denial case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task run was declined: ') -Message 'the declined-run refusal the denial case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FTrustedTasks') -Message 'the remembered trust the second-run case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SetLength\(FTrustedTasks, Kept\)') -Message 'the trust forgetting the redefine case drives is missing'
    Write-Output 'Smoke tasks: the shared-task first-run trust prompt is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'AutoRun') -Message 'the auto-run grant the persistence cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'autoRun') -Message 'the autoRun sidecar key the round-trip case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CanAutoRun') -Message 'the auto-run gate the default-deny case drives is missing'
    Write-Output 'Smoke tasks: the auto-run grant flag with default-deny is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskCommandChanged') -Message 'the command identity the invalidation cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'function TTyTaskStore\.Redefine') -Message 'the store redefine the invalidation cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'function TTyTaskGraph\.Redefine') -Message 'the graph redefine the invalidation cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RedefineTask') -Message 'the redefine gate the invalidation cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TryFindTask') -Message 'the task lookup the invalidation cases drive is missing'
    Write-Output 'Smoke tasks: the auto-run grant invalidation on redefine is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'OnOpen') -Message 'the onOpen declaration the persistence cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'runOnOpen') -Message 'the runOnOpen sidecar key the round-trip case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CanRunOnOpen') -Message 'the open gate the default-deny cases drive is missing'
    Write-Output 'Smoke tasks: the onOpen declaration denied by default is present.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'OnSave') -Message 'the onSave declaration the persistence cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'runOnSave') -Message 'the runOnSave sidecar key the round-trip case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CanRunOnSave') -Message 'the save gate the default-deny cases drive is missing'
    Write-Output 'Smoke tasks: the onSave declaration denied by default is present.'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SharedShellTaskFirstRunNamesTheInteractiveShell')) -Message 'the shell trust case never ran: SharedShellTaskFirstRunNamesTheInteractiveShell'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SharedExecutableTaskFirstRunNamesNoShell')) -Message 'the no-shell trust case never ran: SharedExecutableTaskFirstRunNamesNoShell'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'interactive shell') -Message 'the shell dimension the trust prompt shows is missing'
    Write-Output 'Smoke tasks: the trust prompt names the interactive shell.'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SharedShellTaskFirstRunNamesFilesystemScope')) -Message 'the shell filesystem trust case never ran: SharedShellTaskFirstRunNamesFilesystemScope'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SharedExecutableTaskFirstRunNamesFilesystemScope')) -Message 'the executable filesystem trust case never ran: SharedExecutableTaskFirstRunNamesFilesystemScope'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'in '' \+ ATask\.WorkingDirectory|in " \+ ATask\.WorkingDirectory|WorkingDirectory') -Message 'the filesystem dimension the trust prompt shows is missing'
    Write-Output 'Smoke tasks: the trust prompt names the filesystem scope.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'OnSaveBehavior') -Message 'the onSave behavior declaration the persistence cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'saveDebounceMs') -Message 'the saveDebounceMs sidecar key the round-trip case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'saveReentry') -Message 'the saveReentry sidecar key the round-trip case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OnSaveBehaviorRoundTripPreservesDeclared')) -Message 'the behavior round-trip case never ran: OnSaveBehaviorRoundTripPreservesDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MissingOnSaveBehaviorDefaultsSafely')) -Message 'the behavior defaults case never ran: MissingOnSaveBehaviorDefaultsSafely'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ResolvedPlanCarriesOnSaveBehavior')) -Message 'the behavior plan-carry case never ran: ResolvedPlanCarriesOnSaveBehavior'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RedefineOnSaveBehaviorAloneMarksCommandUnchanged')) -Message 'the behavior identity case never ran: RedefineOnSaveBehaviorAloneMarksCommandUnchanged'
    Write-Output 'Smoke tasks: the onSave behavior declaration is present.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'function TAppController\.AutoRunTask') -Message 'the auto-run entry the grant cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task has no auto-run grant: ') -Message 'the ungranted refusal the entry case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('GrantedTaskAutoRunsThroughTheEntry')) -Message 'the granted entry case never ran: GrantedTaskAutoRunsThroughTheEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UngrantedTaskAutoRunRefusesWithZeroSpawns')) -Message 'the ungranted entry case never ran: UngrantedTaskAutoRunRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RedefinedGrantClearedRequiresRegrant')) -Message 'the cleared-grant entry case never ran: RedefinedGrantClearedRequiresRegrant'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AutoRunWhilePlanActiveRefusesNamingRunningPlan')) -Message 'the busy entry case never ran: AutoRunWhilePlanActiveRefusesNamingRunningPlan'
    Write-Output 'Smoke tasks: the auto-run entry honors the grant.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'function TAppController\.RunOnSaveTasks') -Message 'the onSave entry the declaration cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DeclaredOnSaveTaskRunsThroughTheEntry')) -Message 'the declared onSave entry case never ran: DeclaredOnSaveTaskRunsThroughTheEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarDeclaredOnSaveBindsSilentlyThenRuns')) -Message 'the sidecar onSave entry case never ran: SidecarDeclaredOnSaveBindsSilentlyThenRuns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UndeclaredTaskNeverRunsThroughOnSaveEntry')) -Message 'the undeclared onSave entry case never ran: UndeclaredTaskNeverRunsThroughOnSaveEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OnSaveEntryWhilePlanActiveRefusesNamingRunningPlan')) -Message 'the busy onSave entry case never ran: OnSaveEntryWhilePlanActiveRefusesNamingRunningPlan'
    Write-Output 'Smoke tasks: the explicit onSave entry runs declared tasks.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'function TAppController\.OnSaveDebounced') -Message 'the debounce check the window cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'NoteOnSaveRun') -Message 'the run stamp the window cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DebouncedOnSaveTaskRunsFirstTimeThroughEntry')) -Message 'the first-run debounce case never ran: DebouncedOnSaveTaskRunsFirstTimeThroughEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DebouncedOnSaveTaskSkipsSecondEntryWithinWindow')) -Message 'the skip-within-window case never ran: DebouncedOnSaveTaskSkipsSecondEntryWithinWindow'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UndebouncedOnSaveTaskRunsEveryEntry')) -Message 'the unwindowed case never ran: UndebouncedOnSaveTaskRunsEveryEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExpiredDebounceRunsAgainThroughEntry')) -Message 'the expired-window case never ran: ExpiredDebounceRunsAgainThroughEntry'
    Write-Output 'Smoke tasks: the explicit onSave entry enforces the declared debounce.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TryRestartRunningPlan') -Message 'the restart check the reentry cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FPendingRestart') -Message 'the pending restart the reentry cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RestartDeclaredTaskRestartsThroughEntry')) -Message 'the restart case never ran: RestartDeclaredTaskRestartsThroughEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('QueuedReentryKeepsBusyRefusalNamingPlan')) -Message 'the queued refusal case never ran: QueuedReentryKeepsBusyRefusalNamingPlan'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('StopWithRestartPendingSettlesWithoutRerun')) -Message 'the stop-clears case never ran: StopWithRestartPendingSettlesWithoutRerun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ManualRunWithoutOnSaveNeverRestarts')) -Message 'the manual-guard case never ran: ManualRunWithoutOnSaveNeverRestarts'
    Write-Output 'Smoke tasks: the explicit onSave entry restarts a torRestart run.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CancelRunning') -Message 'the cancel permission the reentry cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CancelPermittedRestartRestartsThroughEntry')) -Message 'the permitted restart case never ran: CancelPermittedRestartRestartsThroughEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RestartWithoutCancelKeepsBusyRefusalNamingPlan')) -Message 'the no-cancel refusal case never ran: RestartWithoutCancelKeepsBusyRefusalNamingPlan'
    Write-Output 'Smoke tasks: the explicit onSave entry honors CancelRunning.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'torQueue') -Message 'the queue policy the queue cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('QueuedTaskQueuesSecondEntrySilently')) -Message 'the queue case never ran: QueuedTaskQueuesSecondEntrySilently'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CompletedPlanFiresQueuedRerun')) -Message 'the green-finish case never ran: CompletedPlanFiresQueuedRerun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SecondQueuedSaveReplacesTheFirst')) -Message 'the replace case never ran: SecondQueuedSaveReplacesTheFirst'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SkipReentryKeepsBusyRefusalNamingPlan')) -Message 'the skip refusal case never ran: SkipReentryKeepsBusyRefusalNamingPlan'
    Write-Output 'Smoke tasks: the explicit onSave entry honors torQueue.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'MaxDurationMs') -Message 'the duration cap the duration cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'StopOverdueOnSavePlan') -Message 'the poll-tick watchdog the duration cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MaxDurationStopsOverdueRunOnPollTick')) -Message 'the overdue-stop case never ran: MaxDurationStopsOverdueRunOnPollTick'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MaxDurationLetsTimelyRunContinue')) -Message 'the timely case never ran: MaxDurationLetsTimelyRunContinue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ZeroMaxDurationNeverStops')) -Message 'the zero-cap case never ran: ZeroMaxDurationNeverStops'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ManualRunIgnoresMaxDuration')) -Message 'the manual-guard case never ran: ManualRunIgnoresMaxDuration'
    Write-Output 'Smoke tasks: the explicit onSave entry enforces MaxDurationMs.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'MaxParallel') -Message 'the parallelism cap the parallelism cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AppMessageTaskParallelUnsupported') -Message 'the parallelism refusal the parallelism cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MaxParallelAboveOneRefusesNamingTask')) -Message 'the parallelism refusal case never ran: MaxParallelAboveOneRefusesNamingTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MaxParallelOneRunsThroughEntry')) -Message 'the cap-of-one case never ran: MaxParallelOneRunsThroughEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MaxParallelRefusalStopsSweepNamingLaterTask')) -Message 'the sweep-stop case never ran: MaxParallelRefusalStopsSweepNamingLaterTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ManualRunIgnoresMaxParallel')) -Message 'the manual-guard case never ran: ManualRunIgnoresMaxParallel'
    Write-Output 'Smoke tasks: the explicit onSave entry enforces MaxParallel.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'Length\(Report\.ReviewItems\) > 0') -Message 'the reviewed-import refusal the suggestion cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportScannerAndMacroReviewsReachTheDialogs')) -Message 'the reviewed-refusal case never ran: ImportScannerAndMacroReviewsReachTheDialogs'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ReviewedImportLeavesPriorToolsUntouched')) -Message 'the untouched-prior case never ran: ReviewedImportLeavesPriorToolsUntouched'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CleanImportAfterReviewRefusalLands')) -Message 'the clean-acceptance case never ran: CleanImportAfterReviewRefusalLands'
    Write-Output 'Smoke tasks: reviewed imports stay suggestions until accepted.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'IsUnsafeWritable') -Message 'the unsafe-profile refusal the suggestion cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'keeps the terminal profile as a suggestion') -Message 'the unsafe-profile report the refusal case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnsafeTerminalProfileRefusesWithZeroTerminals')) -Message 'the unsafe-refusal case never ran: UnsafeTerminalProfileRefusesWithZeroTerminals'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SafeTerminalProfileOpensAfterUnsafeRefusal')) -Message 'the safe-acceptance case never ran: SafeTerminalProfileOpensAfterUnsafeRefusal'
    Write-Output 'Smoke tasks: unsafe terminal profiles stay suggestions until accepted.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SuggestDetectedTask') -Message 'the suggestion shelf the suggestion cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AcceptSuggestedTask') -Message 'the acceptance path the acceptance case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'keeps the task as a suggestion until accepted') -Message 'the suggestion refusal the refusal case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DetectedTaskStaysASuggestionUntilAccepted')) -Message 'the suggestion-refusal case never ran: DetectedTaskStaysASuggestionUntilAccepted'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AcceptedDetectedTaskRunsNormally')) -Message 'the suggestion-acceptance case never ran: AcceptedDetectedTaskRunsNormally'
    Write-Output 'Smoke tasks: detected tasks stay suggestions until accepted.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RegisterExecutionTarget') -Message 'the target registry the target cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'names an unknown execution target') -Message 'the unknown-target refusal the refusal case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnknownExecutionTargetRefusesNamingTarget')) -Message 'the unknown-target case never ran: UnknownExecutionTargetRefusesNamingTarget'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RegisteredExecutionTargetRunsNormally')) -Message 'the registered-target case never ran: RegisteredExecutionTargetRunsNormally'
    Write-Output 'Smoke tasks: local execution target identity refuses unknown targets.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RequiresPty') -Message 'the PTY requirement the PTY cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SupportsPty') -Message 'the PTY capability the PTY cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'requires a PTY') -Message 'the PTY refusal the refusal case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('InteractiveTaskOnPtylessTargetRefusesNamingBoth')) -Message 'the PTY refusal case never ran: InteractiveTaskOnPtylessTargetRefusesNamingBoth'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('InteractiveTaskOnPtyTargetRunsNormally')) -Message 'the PTY acceptance case never ran: InteractiveTaskOnPtyTargetRunsNormally'
    Write-Output 'Smoke tasks: PTY capability refuses silent pipes.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'SupportsShell') -Message 'the shell capability the shell cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'SupportsShell') -Message 'the shell capability the shell guard drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'has no shell profiles') -Message 'the shell refusal the refusal case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShellTaskOnShellLessTargetRefusesNamingBoth')) -Message 'the shell refusal case never ran: ShellTaskOnShellLessTargetRefusesNamingBoth'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShellTaskOnShellTargetRunsNormally')) -Message 'the shell acceptance case never ran: ShellTaskOnShellTargetRunsNormally'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExecutableTaskOnShellLessTargetRunsNormally')) -Message 'the executable-on-shell-less case never ran: ExecutableTaskOnShellLessTargetRunsNormally'
    Write-Output 'Smoke tasks: shell capability refuses silent downgrade.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TrimTranscript') -Message 'the transcript trim the bound cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ProcessRetentionDefaultBytes') -Message 'the retention cap the bound cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ProcessTruncationMarker') -Message 'the truncation marker the bound cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FloodTailsTranscriptKeepingLatestWithMarker')) -Message 'the flood case never ran: FloodTailsTranscriptKeepingLatestWithMarker'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ModestOutputLeavesTranscriptUnmarked')) -Message 'the modest case never ran: ModestOutputLeavesTranscriptUnmarked'
    Write-Output 'Smoke tasks: flooding runs tail at the retention cap.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AskShutdownWithActiveOperations') -Message 'the shutdown question the cancel case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'HasActiveOperations') -Message 'the activeness query the cancel case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ActivePlanDeclinedCancelsTheCloseUntouched')) -Message 'the shutdown cancel case never ran: ActivePlanDeclinedCancelsTheCloseUntouched'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ActivePlanAllowedProceedsThroughTheClose')) -Message 'the shutdown allow case never ran: ActivePlanAllowedProceedsThroughTheClose'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IdleCloseAsksAboutNothingButDocuments')) -Message 'the idle close case never ran: IdleCloseAsksAboutNothingButDocuments'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShutdownNamesDetachedGrantOnRunningTask')) -Message 'the detached-grant shutdown case never ran: ShutdownNamesDetachedGrantOnRunningTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShutdownNamesPlainLineForOwnedRunningTask')) -Message 'the owned-run shutdown case never ran: ShutdownNamesPlainLineForOwnedRunningTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShutdownNamesClosePolicyOnRunningTask')) -Message 'the close-policy shutdown case never ran: ShutdownNamesClosePolicyOnRunningTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShutdownNamesComposedPolicyAndGrantOnRunningTask')) -Message 'the composed shutdown case never ran: ShutdownNamesComposedPolicyAndGrantOnRunningTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShutdownSettleDetachesGrantedRunningTask')) -Message 'the granted-settle case never ran: ShutdownSettleDetachesGrantedRunningTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ShutdownSettleStopsOwnedRunningTask')) -Message 'the owned-settle case never ran: ShutdownSettleStopsOwnedRunningTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DetachReleasesAGrantedRunWithoutAStopRequest')) -Message 'the run detach case never ran: DetachReleasesAGrantedRunWithoutAStopRequest'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DetachReleasesARunningChildWithoutTerminatingIt')) -Message 'the session detach case never ran: DetachReleasesARunningChildWithoutTerminatingIt'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('IdleDetachChangesNothing')) -Message 'the idle detach case never ran: IdleDetachChangesNothing'
    Write-Output 'Smoke tasks: shutdown names active operations and can be cancelled.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskTargetPrefix') -Message 'the target refusal the mixed-target cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MixedExecutionTargetsRefuseNamingBoth')) -Message 'the mixed-target case never ran: MixedExecutionTargetsRefuseNamingBoth'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UntargetedPlusLocalCountsAsOneTarget')) -Message 'the untargeted-plus-local case never ran: UntargetedPlusLocalCountsAsOneTarget'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MixedExecutionTargetsRefuseWithZeroSpawns')) -Message 'the mixed-target zero-spawn case never ran: MixedExecutionTargetsRefuseWithZeroSpawns'
    Write-Output 'Smoke tasks: incompatible execution targets refuse before the first spawn.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'AlwaysRun') -Message 'the cleanup flag the always-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AlwaysRunRoundTripPreservesCleanup')) -Message 'the cleanup round-trip case never ran: AlwaysRunRoundTripPreservesCleanup'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MissingAlwaysRunDefaultsToFailFast')) -Message 'the missing-flag case never ran: MissingAlwaysRunDefaultsToFailFast'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FailingPlanRunsItsAlwaysRunCleanup')) -Message 'the cleanup-run case never ran: FailingPlanRunsItsAlwaysRunCleanup'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FailingPlanSkipsNormalNodesButRunsCleanup')) -Message 'the skip-normal case never ran: FailingPlanSkipsNormalNodesButRunsCleanup'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('GreenPlanWithCleanupReportsNothing')) -Message 'the green-cleanup case never ran: GreenPlanWithCleanupReportsNothing'
    Write-Output 'Smoke tasks: failed plans still run their always-run cleanup nodes.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ContinueIndependent') -Message 'the branch flag the continue-independent cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ContinueIndependentRoundTripPreservesBranch')) -Message 'the branch round-trip case never ran: ContinueIndependentRoundTripPreservesBranch'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MissingContinueIndependentDefaultsToFailFast')) -Message 'the missing-flag case never ran: MissingContinueIndependentDefaultsToFailFast'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FailingPlanRunsItsIndependentBranch')) -Message 'the branch-run case never ran: FailingPlanRunsItsIndependentBranch'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FailingPlanSkipsFlaggedDependents')) -Message 'the flagged-dependent case never ran: FailingPlanSkipsFlaggedDependents'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('GreenPlanWithIndependentReportsNothing')) -Message 'the green-branch case never ran: GreenPlanWithIndependentReportsNothing'
    Write-Output 'Smoke tasks: failed plans keep running their independent branches.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FrozenPlanMatches') -Message 'the frozen-plan comparison the drift cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RerunRefusesWhenDefinitionDrifted')) -Message 'the drift-refusal case never ran: RerunRefusesWhenDefinitionDrifted'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RerunRefusesWhenDependencyEdgesDrifted')) -Message 'the edge-drift case never ran: RerunRefusesWhenDependencyEdgesDrifted'
    Write-Output 'Smoke tasks: reruns execute the frozen plan unless definitions drifted.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'DefaultInGroup') -Message 'the default-group flag the default cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'DefaultTaskInGroup') -Message 'the single-default query the group run drives is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskGroupDefaultPrefix') -Message 'the empty-group refusal the empty case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskGroupConflictPrefix') -Message 'the twice-claimed refusal the conflict case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'defaultInGroup') -Message 'the persisted default flag the round-trip case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RunDefaultTaskInGroup') -Message 'the group run entry the default cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultInGroupRoundTripPreservesFlag')) -Message 'the default round-trip case never ran: DefaultInGroupRoundTripPreservesFlag'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MissingDefaultInGroupDefaultsToNoRole')) -Message 'the missing-flag case never ran: MissingDefaultInGroupDefaultsToNoRole'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RunDefaultTaskInGroupExecutesSingleDefault')) -Message 'the single-default case never ran: RunDefaultTaskInGroupExecutesSingleDefault'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RunDefaultTaskInGroupRefusesEmptyNamingGroup')) -Message 'the empty-group case never ran: RunDefaultTaskInGroupRefusesEmptyNamingGroup'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RunDefaultTaskInGroupRefusesConflictNamingBoth')) -Message 'the twice-claimed case never ran: RunDefaultTaskInGroupRefusesConflictNamingBoth'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDefaultGroupFormat') -Message 'the declared default format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDefaultGroupNone') -Message 'the declared no-default the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionDefaultGroupText') -Message 'the default helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoDefaultRoleWhenUnflagged')) -Message 'the no-default definition case never ran: RenderDefinitionNamesNoDefaultRoleWhenUnflagged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesDefaultInGroupWhenFlagged')) -Message 'the default definition case never ran: RenderDefinitionNamesDefaultInGroupWhenFlagged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionDefaultRoleMirrorsTryFindTaskWithZeroSpawns')) -Message 'the default-mirrors case never ran: RenderDefinitionDefaultRoleMirrorsTryFindTaskWithZeroSpawns'
    Write-Output 'Smoke tasks: a group runs its single declared default.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TargetPrefix') -Message 'the target prefix the mapped navigate case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'LocalPrefix') -Message 'the local prefix the mapped navigate case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TargetMappedDiagnosticPath') -Message 'the target fold the mapped navigate case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticMappedPrefixNavigatesLocalFileWithZeroSpawns')) -Message 'the mapped navigate case never ran: TaskDiagnosticMappedPrefixNavigatesLocalFileWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticEmptyMappingNavigatesUnchangedWithZeroSpawns')) -Message 'the empty mapping case never ran: TaskDiagnosticEmptyMappingNavigatesUnchangedWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticUnmappedPrefixOpensNothingWithZeroSpawns')) -Message 'the unmapped prefix case never ran: TaskDiagnosticUnmappedPrefixOpensNothingWithZeroSpawns'
    Write-Output 'Smoke tasks: task diagnostics navigate through the owning target mapping.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TTyExecutionTarget = record') -Message 'the target record the environment merge reads is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TargetMergedTask') -Message 'the target merge the environment cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskTargetEnvironmentSuppliesDefaultValue')) -Message 'the target-default case never ran: TaskTargetEnvironmentSuppliesDefaultValue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskEnvironmentOverridesTargetSuppliedValue')) -Message 'the override case never ran: TaskEnvironmentOverridesTargetSuppliedValue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskEmptyTargetEnvironmentLaunchesUnchanged')) -Message 'the empty-target case never ran: TaskEmptyTargetEnvironmentLaunchesUnchanged'
    Write-Output 'Smoke tasks: launches merge the owning target declared environment.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TargetMappedLaunchPath') -Message 'the launch fold the launch-directory cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskLaunchDirectoryMapsThroughTargetPrefixPair')) -Message 'the mapped launch case never ran: TaskLaunchDirectoryMapsThroughTargetPrefixPair'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskLaunchDirectoryWithEmptyMappingLaunchesUnchanged')) -Message 'the empty launch case never ran: TaskLaunchDirectoryWithEmptyMappingLaunchesUnchanged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskLaunchDirectoryOutsideMappingPassesThrough')) -Message 'the outside launch case never ran: TaskLaunchDirectoryOutsideMappingPassesThrough'
    Write-Output 'Smoke tasks: launches map the working directory through the owning target mapping.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TargetDefaultDirectory') -Message 'the target default the workdir cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskEmptyDirectoryFallsBackToTargetDefault')) -Message 'the fallback case never ran: TaskEmptyDirectoryFallsBackToTargetDefault'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDeclaredDirectoryOverridesTargetDefault')) -Message 'the override case never ran: TaskDeclaredDirectoryOverridesTargetDefault'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskEmptyTargetDefaultLaunchesEmpty')) -Message 'the empty-default case never ran: TaskEmptyTargetDefaultLaunchesEmpty'
    Write-Output 'Smoke tasks: empty directories fall back to the owning target default.'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskAbsoluteExecutableMapsThroughTargetPrefixPair')) -Message 'the mapped executable case never ran: TaskAbsoluteExecutableMapsThroughTargetPrefixPair'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskBareExecutableNameLaunchesUnchanged')) -Message 'the bare-name case never ran: TaskBareExecutableNameLaunchesUnchanged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskAbsoluteExecutableWithEmptyMappingLaunchesUnchanged')) -Message 'the empty-mapping executable case never ran: TaskAbsoluteExecutableWithEmptyMappingLaunchesUnchanged'
    Write-Output 'Smoke tasks: absolute executables map through the owning target mapping.'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SingleMalformedDegradesWithAConfigurationDiagnostic')) -Message 'the malformed single-line case never ran: SingleMalformedDegradesWithAConfigurationDiagnostic'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SingleValidSiblingRoutesBesideAMalformedEntry')) -Message 'the valid-sibling case never ran: SingleValidSiblingRoutesBesideAMalformedEntry'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SingleEmptyPatternRoutesNothingWithoutADiagnostic')) -Message 'the empty-pattern case never ran: SingleEmptyPatternRoutesNothingWithoutADiagnostic'
    Write-Output 'Smoke tasks: malformed single-line matchers degrade with a diagnostic while siblings route.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskMatcherInvalidPrefix') -Message 'the configuration prefix the multiline diagnostic needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'AcquireMultilineMatchers') -Message 'the multiline acquire the malformed-multiline cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'CheckReadinessPort') -Message 'the port observation the port-readiness cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'ReadinessPortProbeHost') -Message 'the loopback probe the port observation needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultilineMalformedStagesAConfigurationDiagnostic')) -Message 'the malformed multiline case never ran: MultilineMalformedStagesAConfigurationDiagnostic'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultilineMalformedSiblingStillRoutesBesideTheDiagnostic')) -Message 'the multiline sibling case never ran: MultilineMalformedSiblingStillRoutesBesideTheDiagnostic'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultilineMalformedDegradesWhileLegacyHits')) -Message 'the multiline legacy case never ran: MultilineMalformedDegradesWhileLegacyHits'
    Write-Output 'Smoke tasks: malformed multiline matchers degrade with a diagnostic while siblings route.'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ReadinessPortObservationPromotesToReadyWhileRunning')) -Message 'the port-promotion case never ran: ReadinessPortObservationPromotesToReadyWhileRunning'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ReadinessUnlistenedPortKeepsWatchingWithoutADiagnostic')) -Message 'the unlistened-port case never ran: ReadinessUnlistenedPortKeepsWatchingWithoutADiagnostic'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ReadinessPortRoundTripPreservesPort')) -Message 'the port round-trip case never ran: ReadinessPortRoundTripPreservesPort'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MissingReadinessPortDefaultsToNone')) -Message 'the missing-port case never ran: MissingReadinessPortDefaultsToNone'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesReadinessPortWhenDeclared')) -Message 'the port definition case never ran: RenderDefinitionNamesReadinessPortWhenDeclared'
    Write-Output 'Smoke tasks: a listening loopback port promotes background readiness while siblings route.'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'WaitsForReady') -Message 'the ready-wait seam the pre-hook cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'WaitsForReady') -Message 'the hook readiness branch the pre-hook cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BackgroundPreBuildHookReleasesOnReadyLineWithZeroExits')) -Message 'the ready pre-build case never ran: BackgroundPreBuildHookReleasesOnReadyLineWithZeroExits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BackgroundPreBuildHookWithoutLineStartsNothing')) -Message 'the watching pre-build case never ran: BackgroundPreBuildHookWithoutLineStartsNothing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DegradedBackgroundPreBuildHookRefusesTheBuild')) -Message 'the degraded pre-build case never ran: DegradedBackgroundPreBuildHookRefusesTheBuild'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BackgroundPreLaunchHookReleasesOnReadyLineWithZeroExits')) -Message 'the ready pre-launch case never ran: BackgroundPreLaunchHookReleasesOnReadyLineWithZeroExits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('BackgroundPreDeployHookReleasesOnReadyLineWithZeroExits')) -Message 'the ready pre-deploy case never ran: BackgroundPreDeployHookReleasesOnReadyLineWithZeroExits'
    Write-Output 'Smoke tasks: background pre-hooks wait for Ready while foreground hooks stay exit-gated.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TasksInGroup') -Message 'the group query the discovery cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'DeclaredTaskGroups') -Message 'the groups query the discovery cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'RenderGroup') -Message 'the group render the discovery cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'RenderGroups') -Message 'the groups render the discovery cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksGroupHeadingFormat') -Message 'the group heading the discovery rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksGroupsEmpty') -Message 'the empty groups state the discovery rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksGroupButton') -Message 'the group button the discovery cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksGroupClick') -Message 'the group handler the discovery cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderGroupListsMembersWithDefaultMarked')) -Message 'the group members case never ran: RenderGroupListsMembersWithDefaultMarked'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderGroupOfNoTasksSaysSo')) -Message 'the empty group case never ran: RenderGroupOfNoTasksSaysSo'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderGroupsNamesEachGroupWithCounts')) -Message 'the groups listing case never ran: RenderGroupsNamesEachGroupWithCounts'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderGroupsOfNoGroupsSaysSo')) -Message 'the no-groups case never ran: RenderGroupsOfNoGroupsSaysSo'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('GroupMembersListInDeclarationOrder')) -Message 'the member-order case never ran: GroupMembersListInDeclarationOrder'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnknownGroupListsNothing')) -Message 'the unknown-group case never ran: UnknownGroupListsNothing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DeclaredGroupsListFirstSeenSkippingEmpties')) -Message 'the declared-groups case never ran: DeclaredGroupsListFirstSeenSkippingEmpties'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksGroupButtonIsWired')) -Message 'the group-button case never ran: TasksGroupButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksGroupWithEmptyNameListsGroupsWithZeroSpawns')) -Message 'the empty-name group case never ran: TasksGroupWithEmptyNameListsGroupsWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksGroupWithUnknownNameRefusesWithZeroSpawns')) -Message 'the unknown-name group case never ran: TasksGroupWithUnknownNameRefusesWithZeroSpawns'
    Write-Output 'Smoke tasks: a named group lists its members while an empty name lists the declared groups.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RunExternalTool') -Message 'the tool entry the tool-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($toolsUnitText -match 'ToolUnknownPrefix') -Message 'the unknown-tool refusal the tool-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($toolsUnitText -match 'ToolAsTask') -Message 'the tool conversion the tool-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksRunToolButton') -Message 'the run-tool button the tool-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksRunToolClick') -Message 'the run-tool handler the tool-run cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AttachedUserToolRunsWithHistoryAndZeroDialogs')) -Message 'the user tool case never ran: AttachedUserToolRunsWithHistoryAndZeroDialogs'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AttachedSharedToolPromptsTrustBeforeSpawning')) -Message 'the shared tool case never ran: AttachedSharedToolPromptsTrustBeforeSpawning'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnknownToolRefusesNamingItWithZeroSpawns')) -Message 'the unknown tool case never ran: UnknownToolRefusesNamingItWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ToolRunWhilePlanActiveRefusesNamingPlan')) -Message 'the busy tool case never ran: ToolRunWhilePlanActiveRefusesNamingPlan'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DetachedToolRefusesWithDisclaimerAndZeroSpawns')) -Message 'the detached tool case never ran: DetachedToolRefusesWithDisclaimerAndZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksRunToolButtonIsWired')) -Message 'the run-tool button case never ran: TasksRunToolButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksRunToolWithEmptyNameStartsNoRun')) -Message 'the empty tool case never ran: TasksRunToolWithEmptyNameStartsNoRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksRunToolWithUnknownNameRefusesWithZeroSpawns')) -Message 'the unknown-name tool case never ran: TasksRunToolWithUnknownNameRefusesWithZeroSpawns'
    Write-Output 'Smoke tasks: an attached tool runs by name while detached tools refuse with the disclaimer.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ReportCrashedTaskRuns') -Message 'the crash report the crash cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'NoteCrashPlan') -Message 'the crash note the crash cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AppMessageTaskCrashFound') -Message 'the crash message the crash cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($processUnitText -match 'CheckProcessAlive') -Message 'the liveness check the crash cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($processUnitText -match 'OwnedProcessId') -Message 'the pid seam the crash cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('AliveProcessAnswersTrue')) -Message 'the alive case never ran: AliveProcessAnswersTrue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DeadProcessAnswersFalse')) -Message 'the dead case never ran: DeadProcessAnswersFalse'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerNoteUpsertsOneEntryPerPlan')) -Message 'the ledger note case never ran: CrashLedgerNoteUpsertsOneEntryPerPlan'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerSettleDropsThePlanKey')) -Message 'the ledger settle case never ran: CrashLedgerSettleDropsThePlanKey'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerUncleanSurvivesAReload')) -Message 'the ledger reload case never ran: CrashLedgerUncleanSurvivesAReload'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerMissingLoadsEmpty')) -Message 'the missing ledger case never ran: CrashLedgerMissingLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerMalformedLoadsEmpty')) -Message 'the malformed ledger case never ran: CrashLedgerMalformedLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerSeededWithLivePidReportsByNameAndClears')) -Message 'the live report case never ran: CrashLedgerSeededWithLivePidReportsByNameAndClears'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerAllDeadPrunesSilently')) -Message 'the prune case never ran: CrashLedgerAllDeadPrunesSilently'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashLedgerMissingBindsSilently')) -Message 'the missing bind case never ran: CrashLedgerMissingBindsSilently'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CrashPlanStartNotesAndPlanEndForgets')) -Message 'the note-forget case never ran: CrashPlanStartNotesAndPlanEndForgets'
    Write-Output 'Smoke tasks: a crash ledger reports verified survivors by name while the dead prune silently.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FailureCauseSuffix') -Message 'the cause suffix the summary cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FPendingPlanFailReady') -Message 'the cause latch the summary cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RunDegradedTaskForTest') -Message 'the degraded latch the summary cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TimedOutNodeSummaryNamesTheReadinessCause')) -Message 'the timed-out summary case never ran: TimedOutNodeSummaryNamesTheReadinessCause'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LatchSkipsAnEmptyReadinessCause')) -Message 'the empty-cause case never ran: LatchSkipsAnEmptyReadinessCause'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LatchedCleanupTailKeepsTheReadinessCause')) -Message 'the latched tail case never ran: LatchedCleanupTailKeepsTheReadinessCause'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('PlainFailureSummaryCarriesNoReadinessCause')) -Message 'the plain failure case never ran: PlainFailureSummaryCarriesNoReadinessCause'
    Write-Output 'Smoke tasks: a degraded node names its readiness cause while plain failures stay bare.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PlanAllowsParallel') -Message 'the diamond trigger the parallel cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FPendingPlanParallel') -Message 'the parallel latch the parallel cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ContinueParallelPlan') -Message 'the parallel start the parallel cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AdvanceParallelPlan') -Message 'the parallel join the parallel cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DisjointPairSpawnsTogetherWithZeroExits')) -Message 'the together-spawn case never ran: DisjointPairSpawnsTogetherWithZeroExits'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ParallelPairCompletesWithTwoHistoryEntries')) -Message 'the join case never ran: ParallelPairCompletesWithTwoHistoryEntries'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FailingSiblingStopsTheOtherAndSummarizes')) -Message 'the failing-sibling case never ran: FailingSiblingStopsTheOtherAndSummarizes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('EdgedChainStaysSequential')) -Message 'the sequential-chain case never ran: EdgedChainStaysSequential'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PlanDependsOn') -Message 'the transitive closure the fork cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ForkBranchesSpawnTogetherAfterRoot')) -Message 'the fork together-spawn case never ran: ForkBranchesSpawnTogetherAfterRoot'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ForkFailingBranchStopsSiblingAndSummarizes')) -Message 'the fork failing-branch case never ran: ForkFailingBranchStopsSiblingAndSummarizes'
    Write-Output 'Smoke tasks: a fork runs its branches together while chains stay sequential.'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskMappedArgumentLaunchesWithTargetPathWhilePreviewKeepsLocal')) -Message 'the mapped argument case never ran: TaskMappedArgumentLaunchesWithTargetPathWhilePreviewKeepsLocal'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskBareArgumentLaunchesUnchanged')) -Message 'the bare-argument case never ran: TaskBareArgumentLaunchesUnchanged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskAbsoluteArgumentWithEmptyMappingLaunchesUnchanged')) -Message 'the empty-mapping argument case never ran: TaskAbsoluteArgumentWithEmptyMappingLaunchesUnchanged'
    Write-Output 'Smoke tasks: absolute arguments map through the owning target mapping.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'IsTaskTrusted') -Message 'the trust query the explorer rows read is missing'
    Assert-TyFPCodeSmoke -Condition ((Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.tasksview.pas')) -match 'TrustText') -Message 'the trust column the trust rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TrustedQueryMirrorsRunPath')) -Message 'the trust-query case never ran: TrustedQueryMirrorsRunPath'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesTrustedForUserTask')) -Message 'the user-trust row case never ran: RenderNamesTrustedForUserTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesUntrustedForSharedTask')) -Message 'the shared-trust row case never ran: RenderNamesUntrustedForSharedTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesExplicitTrustedWhenFlagSet')) -Message 'the explicit-trust row case never ran: RenderNamesExplicitTrustedWhenFlagSet'
    Write-Output 'Smoke tasks: explorer rows name task trust.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'LastTaskResultFor') -Message 'the last-result query the explorer rows read is missing'
    Assert-TyFPCodeSmoke -Condition ((Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.tasksview.pas')) -match 'LastResultText') -Message 'the last-result column the last-result rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('LastResultQueryMirrorsRunHistory')) -Message 'the last-result-query case never ran: LastResultQueryMirrorsRunHistory'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesLastExitForExitedRun')) -Message 'the exited last-result row case never ran: RenderNamesLastExitForExitedRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesLastExitBesideRunningState')) -Message 'the running last-result row case never ran: RenderNamesLastExitBesideRunningState'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesNoLastResultWhenHistoryAbsent')) -Message 'the no-last-result row case never ran: RenderNamesNoLastResultWhenHistoryAbsent'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesLastCancelledWhenHistoryCancelled')) -Message 'the cancelled last-result row case never ran: RenderNamesLastCancelledWhenHistoryCancelled'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesLastRefusedWhenHistoryRefused')) -Message 'the refused last-result row case never ran: RenderNamesLastRefusedWhenHistoryRefused'
    Write-Output 'Smoke tasks: explorer rows name last result.'
    Assert-TyFPCodeSmoke -Condition ((Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.tasksview.pas')) -match 'ActiveCount') -Message 'the active-run count the explorer heading reads is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesActiveCountForMixedRuns')) -Message 'the mixed active-count heading case never ran: RenderNamesActiveCountForMixedRuns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesZeroActiveWhenAllIdle')) -Message 'the zero-active heading case never ran: RenderNamesZeroActiveWhenAllIdle'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderListsARunningRunByName')) -Message 'the heading-count case never ran: RenderListsARunningRunByName'
    Write-Output 'Smoke tasks: explorer heading names active runs.'
    Assert-TyFPCodeSmoke -Condition ((Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.tasksview.pas')) -match 'DependsText') -Message 'the dependency-graph column the deps rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesDeclaredDepsInRow')) -Message 'the declared-deps row case never ran: RenderNamesDeclaredDepsInRow'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderNamesNoDependenciesWhenNoneDeclared')) -Message 'the no-deps row case never ran: RenderNamesNoDependenciesWhenNoneDeclared'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'Run\.Task\.DependsOn') -Message 'the revision key names no declared deps, so a redefine never re-renders'
    Write-Output 'Smoke tasks: explorer rows name declared dependencies.'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksRerunClick') -Message 'the rerun click the rerun cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksRerunButton') -Message 'the rerun button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RerunTask\(Trim\(FTasksNameEdit\.Text\)') -Message 'the recorded-plan call the rerun cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksRerunButtonIsWired')) -Message 'the rerun wiring case never ran: TasksRerunButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksRerunWithEmptyNameStartsNoRun')) -Message 'the rerun empty-name case never ran: TasksRerunWithEmptyNameStartsNoRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksRerunWithoutRecordRefusesWithZeroSpawns')) -Message 'the rerun refusal case never ran: TasksRerunWithoutRecordRefusesWithZeroSpawns'
    Write-Output 'Smoke tasks: the explorer reruns the recorded plan.'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksHistoryClick') -Message 'the history click the history cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksHistoryButton') -Message 'the history button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RenderHistory\(Entries\)') -Message 'the history listing the history cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksHistoryButtonIsWired')) -Message 'the history wiring case never ran: TasksHistoryButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksHistoryWithEmptyHistoryRendersEmptyState')) -Message 'the history empty-state case never ran: TasksHistoryWithEmptyHistoryRendersEmptyState'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHistoryOfNoEntriesSaysSo')) -Message 'the history empty case never ran: RenderHistoryOfNoEntriesSaysSo'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHistoryNamesRecordedCount')) -Message 'the history count case never ran: RenderHistoryNamesRecordedCount'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHistoryRowsNameStructurePlusResult')) -Message 'the history rows case never ran: RenderHistoryRowsNameStructurePlusResult'
    Write-Output 'Smoke tasks: the explorer lists recorded history.'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksOutputClick') -Message 'the output click the output cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksOutputButton') -Message 'the output button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RenderOutput\(TaskName, Lines\)') -Message 'the output listing the output cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksOutputButtonIsWired')) -Message 'the output wiring case never ran: TasksOutputButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksOutputWithEmptyNameStartsNoRun')) -Message 'the output empty-name case never ran: TasksOutputWithEmptyNameStartsNoRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksOutputWithUnknownNameRefusesWithZeroSpawns')) -Message 'the output refusal case never ran: TasksOutputWithUnknownNameRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderOutputOfNoLinesSaysSo')) -Message 'the output empty case never ran: RenderOutputOfNoLinesSaysSo'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderOutputNamesTaskWithLineCount')) -Message 'the output count case never ran: RenderOutputNamesTaskWithLineCount'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderOutputRowsCarryOneLineEach')) -Message 'the output rows case never ran: RenderOutputRowsCarryOneLineEach'
    Write-Output 'Smoke tasks: the explorer reveals the run output.'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'NavigateTaskDiagnostic') -Message 'the staged-diagnostic navigation seam the navigation cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksNavigateClick') -Message 'the navigate click the navigation cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksNavigateButton') -Message 'the navigate button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'NavigateTaskDiagnostic\(TaskName, 0\)') -Message 'the first-diagnostic call the navigate cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticLineStagesFileLineColumn')) -Message 'the staged diagnostic case never ran: TaskDiagnosticLineStagesFileLineColumn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskPlainLineStagesNothingWhileRecording')) -Message 'the plain-line case never ran: TaskPlainLineStagesNothingWhileRecording'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticNavigatesStagedFileLineWithZeroSpawns')) -Message 'the navigation case never ran: TaskDiagnosticNavigatesStagedFileLineWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticSecondIndexNavigatesSecondFile')) -Message 'the second-index case never ran: TaskDiagnosticSecondIndexNavigatesSecondFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticWithoutPositionRefusesWithZeroSpawns')) -Message 'the positionless refusal case never ran: TaskDiagnosticWithoutPositionRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticUnknownTaskRefusesWithZeroSpawns')) -Message 'the unknown-task refusal case never ran: TaskDiagnosticUnknownTaskRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TaskDiagnosticOutOfRangeRefusesWithZeroSpawns')) -Message 'the out-of-range refusal case never ran: TaskDiagnosticOutOfRangeRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksNavigateButtonIsWired')) -Message 'the navigate wiring case never ran: TasksNavigateButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksNavigateWithUnknownNameRefusesWithZeroSpawns')) -Message 'the navigate refusal case never ran: TasksNavigateWithUnknownNameRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksNavigateWithKnownRunOpensStagedFileWithZeroSpawns')) -Message 'the navigate case never ran: TasksNavigateWithKnownRunOpensStagedFileWithZeroSpawns'
    Write-Output 'Smoke tasks: the explorer navigates the staged diagnostic.'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksConfigureClick') -Message 'the configure click the definition cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksConfigureButton') -Message 'the configure button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RenderDefinition\(Task\)') -Message 'the definition listing the configure cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionHeadingFormat') -Message 'the definition heading the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionExecutableFormat') -Message 'the declared executable the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionShellFormat') -Message 'the declared shell the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionCommandFormat') -Message 'the declared command the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionArgumentsNone') -Message 'the no-arguments the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDirectoryFormat') -Message 'the declared directory the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionIdentityText') -Message 'the identity helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionArgumentsText') -Message 'the arguments helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionMatchersFormat') -Message 'the declared matchers the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionMatchersNone') -Message 'the no-matchers the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionMatchersText') -Message 'the matchers helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTerminalPty') -Message 'the declared pty the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTerminalPipe') -Message 'the declared pipe the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionTerminalText') -Message 'the terminal helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesExecutableTask')) -Message 'the executable definition case never ran: RenderDefinitionNamesExecutableTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesShellTask')) -Message 'the shell definition case never ran: RenderDefinitionNamesShellTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesCommandTask')) -Message 'the command definition case never ran: RenderDefinitionNamesCommandTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoArgumentsWhenEmpty')) -Message 'the no-arguments case never ran: RenderDefinitionNamesNoArgumentsWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionMirrorsTryFindTaskWithZeroSpawns')) -Message 'the definition-mirrors case never ran: RenderDefinitionMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureButtonIsWired')) -Message 'the configure wiring case never ran: TasksConfigureButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithEmptyNameStartsNoRun')) -Message 'the configure empty-name case never ran: TasksConfigureWithEmptyNameStartsNoRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithUnknownNameRefusesWithZeroSpawns')) -Message 'the configure refusal case never ran: TasksConfigureWithUnknownNameRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersDefinitionWithZeroSpawns')) -Message 'the configure case never ran: TasksConfigureWithKnownNameRendersDefinitionWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesMatchersWhenDeclared')) -Message 'the matchers definition case never ran: RenderDefinitionNamesMatchersWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoMatchersWhenEmpty')) -Message 'the no-matchers case never ran: RenderDefinitionNamesNoMatchersWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionMatchersMirrorTryFindTaskWithZeroSpawns')) -Message 'the matchers-mirrors case never ran: RenderDefinitionMatchersMirrorTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersMatchersWithZeroSpawns')) -Message 'the matchers configure case never ran: TasksConfigureWithKnownNameRendersMatchersWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesTerminalWhenDemanded')) -Message 'the terminal definition case never ran: RenderDefinitionNamesTerminalWhenDemanded'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesPipeWhenUndemanded')) -Message 'the pipe definition case never ran: RenderDefinitionNamesPipeWhenUndemanded'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionTerminalMirrorsTryFindTaskWithZeroSpawns')) -Message 'the terminal-mirrors case never ran: RenderDefinitionTerminalMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersTerminalWithZeroSpawns')) -Message 'the terminal configure case never ran: TasksConfigureWithKnownNameRendersTerminalWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionAutoRunGranted') -Message 'the declared grant the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionAutoRunNone') -Message 'the declared no-grant the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionAutoRunText') -Message 'the auto-run helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesAutoRunWhenGranted')) -Message 'the auto-run definition case never ran: RenderDefinitionNamesAutoRunWhenGranted'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoAutoRunWhenUngranted')) -Message 'the no-grant definition case never ran: RenderDefinitionNamesNoAutoRunWhenUngranted'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionAutoRunMirrorsTryFindTaskWithZeroSpawns')) -Message 'the auto-run-mirrors case never ran: RenderDefinitionAutoRunMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersAutoRunWithZeroSpawns')) -Message 'the auto-run configure case never ran: TasksConfigureWithKnownNameRendersAutoRunWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnOpenRequested') -Message 'the declared on-open request the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnOpenNone') -Message 'the declared no-on-open the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnOpenText') -Message 'the on-open helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnOpenWhenRequested')) -Message 'the on-open definition case never ran: RenderDefinitionNamesOnOpenWhenRequested'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoOnOpenWhenUnrequested')) -Message 'the no-on-open definition case never ran: RenderDefinitionNamesNoOnOpenWhenUnrequested'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionOnOpenMirrorsTryFindTaskWithZeroSpawns')) -Message 'the on-open-mirrors case never ran: RenderDefinitionOnOpenMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersOnOpenWithZeroSpawns')) -Message 'the on-open configure case never ran: TasksConfigureWithKnownNameRendersOnOpenWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveRequested') -Message 'the declared on-save request the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveNone') -Message 'the declared no-on-save the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnSaveText') -Message 'the on-save helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveWhenRequested')) -Message 'the on-save definition case never ran: RenderDefinitionNamesOnSaveWhenRequested'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoOnSaveWhenUnrequested')) -Message 'the no-on-save definition case never ran: RenderDefinitionNamesNoOnSaveWhenUnrequested'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionOnSaveMirrorsTryFindTaskWithZeroSpawns')) -Message 'the on-save-mirrors case never ran: RenderDefinitionOnSaveMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersOnSaveWithZeroSpawns')) -Message 'the on-save configure case never ran: TasksConfigureWithKnownNameRendersOnSaveWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveDebounceFormat') -Message 'the declared debounce the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveDebounceNone') -Message 'the declared no-debounce the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveReentrySkip') -Message 'the declared skip reentry the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveReentryQueue') -Message 'the declared queue reentry the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveReentryRestart') -Message 'the declared restart reentry the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveConcurrencyFormat') -Message 'the declared concurrency the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveDurationFormat') -Message 'the declared duration the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveDurationNone') -Message 'the declared no-duration the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveCancelRunning') -Message 'the declared cancellation the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionOnSaveKeepRunning') -Message 'the declared keep the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionEnvironmentFormat') -Message 'the declared environment the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionEnvironmentNone') -Message 'the declared no-environment the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTargetFormat') -Message 'the declared target the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTargetNone') -Message 'the declared no-target the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDependsFormat') -Message 'the declared depends the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDependsNone') -Message 'the declared no-depends the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionProvenanceFormat') -Message 'the declared provenance the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDescriptionFormat') -Message 'the declared description the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionContextFormat') -Message 'the declared context the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionContextNone') -Message 'the declared no-context the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDescriptionNone') -Message 'the declared no-description the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksHooksHeading') -Message 'the hooks heading the hooks listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksHooksBuildPreFormat') -Message 'the build pre-hook the hooks listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksHooksBuildPreNone') -Message 'the no build pre-hook the hooks listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'RenderHooks') -Message 'the hooks listing the hooks cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsHeading') -Message 'the tools heading the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsToolFormat') -Message 'the declared tool the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsNone') -Message 'the no-tool the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'RenderTools') -Message 'the tools listing the tools cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnSaveDebounceText') -Message 'the debounce helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnSaveReentryText') -Message 'the reentry helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnSaveConcurrencyText') -Message 'the concurrency helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnSaveDurationText') -Message 'the duration helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionOnSaveCancellationText') -Message 'the cancellation helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionEnvironmentText') -Message 'the environment helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionTargetText') -Message 'the target helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionDependsText') -Message 'the depends helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionProvenanceText') -Message 'the provenance helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionDescriptionText') -Message 'the description helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionContextText') -Message 'the context helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTypeProcess') -Message 'the declared process type the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTypeShell') -Message 'the declared shell type the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionTypeContributed') -Message 'the declared contributed type the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionTypeText') -Message 'the type helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDependencyOrderFormat') -Message 'the declared order format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDependencyOrderNone') -Message 'the declared order none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionDependencyOrderText') -Message 'the order helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionPresentationFormat') -Message 'the declared presentation format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionPresentationNone') -Message 'the declared presentation none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionPresentationText') -Message 'the presentation helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionCancellationFormat') -Message 'the declared cancellation format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionCancellationNone') -Message 'the declared cancellation none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionCancellationText') -Message 'the cancellation helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionRestartFormat') -Message 'the declared restart format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionRestartNone') -Message 'the declared restart none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionRestartText') -Message 'the restart helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionResourcesFormat') -Message 'the declared resources format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionResourcesNone') -Message 'the declared resources none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionResourcesText') -Message 'the resources helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionGroupFormat') -Message 'the declared group format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionGroupNone') -Message 'the declared group none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionGroupText') -Message 'the group helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDefaultGroupFormat') -Message 'the declared default-group format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionDefaultGroupNone') -Message 'the declared default-group none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionDefaultGroupText') -Message 'the default-group helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'Background') -Message 'the background field the background row needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'background') -Message 'the persisted background the round-trip needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionBackgroundBackground') -Message 'the declared background background the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionBackgroundForeground') -Message 'the declared background foreground the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionBackgroundText') -Message 'the background helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'LabelText') -Message 'the label field the label row needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match 'label') -Message 'the persisted label the round-trip needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionLabelFormat') -Message 'the declared label format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionLabelNone') -Message 'the declared label none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionLabelText') -Message 'the label helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionIdFormat') -Message 'the declared id format the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksDefinitionIdNone') -Message 'the declared id none the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'DefinitionIdText') -Message 'the id helper the definition rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskResourcePrefix') -Message 'the resource verdict the resolve needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SharedResourceRefusesNamingResourceAndTasks')) -Message 'the shared-resource case never ran: SharedResourceRefusesNamingResourceAndTasks'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DisjointResourcesResolveInOrder')) -Message 'the disjoint-resources case never ran: DisjointResourcesResolveInOrder'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UndeclaredResourcesResolveUntouched')) -Message 'the undeclared-resources case never ran: UndeclaredResourcesResolveUntouched'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ResourceConflictRefusesBeforeFirstSpawn')) -Message 'the resource-conflict controller case never ran: ResourceConflictRefusesBeforeFirstSpawn'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TaskUnsupportedPrefix') -Message 'the unsupported verdict the resolve needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnsupportedTaskRefusesNamingTheTask')) -Message 'the unsupported-task case never ran: UnsupportedTaskRefusesNamingTheTask'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnsupportedDependencyRefusesNamingTheBadNode')) -Message 'the unsupported-dependency case never ran: UnsupportedDependencyRefusesNamingTheBadNode'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('CommandReferenceResolvesUntouched')) -Message 'the command-reference case never ran: CommandReferenceResolvesUntouched'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnsupportedTaskRefusesBeforeFirstSpawn')) -Message 'the unsupported controller case never ran: UnsupportedTaskRefusesBeforeFirstSpawn'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoGroupWhenEmpty')) -Message 'the no-group definition case never ran: RenderDefinitionNamesNoGroupWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesGroupWhenDeclared')) -Message 'the group definition case never ran: RenderDefinitionNamesGroupWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionGroupMirrorsTryFindTaskWithZeroSpawns')) -Message 'the group-mirrors case never ran: RenderDefinitionGroupMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersGroupWithZeroSpawns')) -Message 'the group configure case never ran: TasksConfigureWithKnownNameRendersGroupWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesForegroundWhenUnset')) -Message 'the foreground definition case never ran: RenderDefinitionNamesForegroundWhenUnset'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesBackgroundWhenDeclared')) -Message 'the background definition case never ran: RenderDefinitionNamesBackgroundWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionBackgroundMirrorsTryFindTaskWithZeroSpawns')) -Message 'the background-mirrors case never ran: RenderDefinitionBackgroundMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersBackgroundWithZeroSpawns')) -Message 'the background configure case never ran: TasksConfigureWithKnownNameRendersBackgroundWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoLabelWhenEmpty')) -Message 'the no-label definition case never ran: RenderDefinitionNamesNoLabelWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesLabelWhenDeclared')) -Message 'the label definition case never ran: RenderDefinitionNamesLabelWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionLabelMirrorsTryFindTaskWithZeroSpawns')) -Message 'the label-mirrors case never ran: RenderDefinitionLabelMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersLabelWithZeroSpawns')) -Message 'the label configure case never ran: TasksConfigureWithKnownNameRendersLabelWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoIdWhenEmpty')) -Message 'the no-id definition case never ran: RenderDefinitionNamesNoIdWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesIdWhenDeclared')) -Message 'the id definition case never ran: RenderDefinitionNamesIdWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionIdMirrorsTryFindTaskWithZeroSpawns')) -Message 'the id-mirrors case never ran: RenderDefinitionIdMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersIdWithZeroSpawns')) -Message 'the id configure case never ran: TasksConfigureWithKnownNameRendersIdWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoCloseWhenEmpty')) -Message 'the no-close definition case never ran: RenderDefinitionNamesNoCloseWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesCloseWhenDeclared')) -Message 'the close definition case never ran: RenderDefinitionNamesCloseWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionCloseMirrorsTryFindTaskWithZeroSpawns')) -Message 'the close-mirrors case never ran: RenderDefinitionCloseMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersCloseWithZeroSpawns')) -Message 'the close configure case never ran: TasksConfigureWithKnownNameRendersCloseWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOwnedWhenUndetached')) -Message 'the owned-detached definition case never ran: RenderDefinitionNamesOwnedWhenUndetached'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesAllowedWhenDetached')) -Message 'the allowed-detached definition case never ran: RenderDefinitionNamesAllowedWhenDetached'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionDetachedMirrorsTryFindTaskWithZeroSpawns')) -Message 'the detached-mirrors case never ran: RenderDefinitionDetachedMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersDetachedWithZeroSpawns')) -Message 'the detached configure case never ran: TasksConfigureWithKnownNameRendersDetachedWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'HooksSlotText') -Message 'the hooks slot helper the hooks listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksHooksDebugPostFormat') -Message 'the declared debug post-hook format the hooks listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksHooksDebugPostNone') -Message 'the declared debug post-hook none the hooks listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsRowText') -Message 'the tools row helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveDebounceNoneWhenZero')) -Message 'the debounce-none definition case never ran: RenderDefinitionNamesOnSaveDebounceNoneWhenZero'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveDebounceWhenTimed')) -Message 'the debounce-timed definition case never ran: RenderDefinitionNamesOnSaveDebounceWhenTimed'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveReentryVariants')) -Message 'the reentry definition case never ran: RenderDefinitionNamesOnSaveReentryVariants'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveConcurrencyWhenDeclared')) -Message 'the concurrency definition case never ran: RenderDefinitionNamesOnSaveConcurrencyWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveDurationNoneWhenZero')) -Message 'the duration-none definition case never ran: RenderDefinitionNamesOnSaveDurationNoneWhenZero'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveDurationWhenTimed')) -Message 'the duration-timed definition case never ran: RenderDefinitionNamesOnSaveDurationWhenTimed'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveCancelWhenSet')) -Message 'the cancel definition case never ran: RenderDefinitionNamesOnSaveCancelWhenSet'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesOnSaveKeepWhenUnset')) -Message 'the keep definition case never ran: RenderDefinitionNamesOnSaveKeepWhenUnset'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionOnSaveBehaviorMirrorsTryFindTaskWithZeroSpawns')) -Message 'the behavior-mirrors case never ran: RenderDefinitionOnSaveBehaviorMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersOnSaveBehaviorWithZeroSpawns')) -Message 'the behavior configure case never ran: TasksConfigureWithKnownNameRendersOnSaveBehaviorWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoEnvironmentWhenEmpty')) -Message 'the no-environment definition case never ran: RenderDefinitionNamesNoEnvironmentWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesEnvironmentWhenDeclared')) -Message 'the environment definition case never ran: RenderDefinitionNamesEnvironmentWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionEnvironmentWithoutLeakingValues')) -Message 'the environment values case never ran: RenderDefinitionEnvironmentWithoutLeakingValues'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionEnvironmentMirrorsTryFindTaskWithZeroSpawns')) -Message 'the environment-mirrors case never ran: RenderDefinitionEnvironmentMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersEnvironmentWithZeroSpawns')) -Message 'the environment configure case never ran: TasksConfigureWithKnownNameRendersEnvironmentWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoTargetWhenEmpty')) -Message 'the no-target definition case never ran: RenderDefinitionNamesNoTargetWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesTargetWhenDeclared')) -Message 'the target definition case never ran: RenderDefinitionNamesTargetWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionTargetNamesUnknownIdVerbatim')) -Message 'the target verbatim case never ran: RenderDefinitionTargetNamesUnknownIdVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionTargetMirrorsTryFindTaskWithZeroSpawns')) -Message 'the target-mirrors case never ran: RenderDefinitionTargetMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersTargetWithZeroSpawns')) -Message 'the target configure case never ran: TasksConfigureWithKnownNameRendersTargetWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoDependsWhenEmpty')) -Message 'the no-depends definition case never ran: RenderDefinitionNamesNoDependsWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesDependsWhenDeclared')) -Message 'the depends definition case never ran: RenderDefinitionNamesDependsWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionDependsPreservesDeclaredOrder')) -Message 'the depends order case never ran: RenderDefinitionDependsPreservesDeclaredOrder'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionDependsMirrorsTryFindTaskWithZeroSpawns')) -Message 'the depends-mirrors case never ran: RenderDefinitionDependsMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersDependsWithZeroSpawns')) -Message 'the depends configure case never ran: TasksConfigureWithKnownNameRendersDependsWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesProvenanceWhenBare')) -Message 'the bare-provenance definition case never ran: RenderDefinitionNamesProvenanceWhenBare'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesProvenanceWithGroupWhenDeclared')) -Message 'the grouped-provenance definition case never ran: RenderDefinitionNamesProvenanceWithGroupWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionProvenancePreservesGroupVerbatim')) -Message 'the provenance verbatim case never ran: RenderDefinitionProvenancePreservesGroupVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionProvenanceMirrorsTryFindTaskWithZeroSpawns')) -Message 'the provenance-mirrors case never ran: RenderDefinitionProvenanceMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersProvenanceWithZeroSpawns')) -Message 'the provenance configure case never ran: TasksConfigureWithKnownNameRendersProvenanceWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoDescriptionWhenEmpty')) -Message 'the no-description definition case never ran: RenderDefinitionNamesNoDescriptionWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesDescriptionWhenDeclared')) -Message 'the description definition case never ran: RenderDefinitionNamesDescriptionWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionDescriptionMirrorsTryFindTaskWithZeroSpawns')) -Message 'the description-mirrors case never ran: RenderDefinitionDescriptionMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersDescriptionWithZeroSpawns')) -Message 'the description configure case never ran: TasksConfigureWithKnownNameRendersDescriptionWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoContextWhenEmpty')) -Message 'the no-context definition case never ran: RenderDefinitionNamesNoContextWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesContextWhenDeclared')) -Message 'the context definition case never ran: RenderDefinitionNamesContextWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionContextMirrorsTryFindTaskWithZeroSpawns')) -Message 'the context-mirrors case never ran: RenderDefinitionContextMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersContextWithZeroSpawns')) -Message 'the context configure case never ran: TasksConfigureWithKnownNameRendersContextWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesProcessTypeWhenExecutable')) -Message 'the process-type definition case never ran: RenderDefinitionNamesProcessTypeWhenExecutable'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesShellTypeWhenShellLine')) -Message 'the shell-type definition case never ran: RenderDefinitionNamesShellTypeWhenShellLine'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesContributedTypeWhenCommand')) -Message 'the contributed-type definition case never ran: RenderDefinitionNamesContributedTypeWhenCommand'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionTypeMirrorsTryFindTaskWithZeroSpawns')) -Message 'the type-mirrors case never ran: RenderDefinitionTypeMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersTypeWithZeroSpawns')) -Message 'the type configure case never ran: TasksConfigureWithKnownNameRendersTypeWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoDependencyOrderWhenEmpty')) -Message 'the no-order definition case never ran: RenderDefinitionNamesNoDependencyOrderWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesDependencyOrderWhenDeclared')) -Message 'the order definition case never ran: RenderDefinitionNamesDependencyOrderWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionDependencyOrderMirrorsTryFindTaskWithZeroSpawns')) -Message 'the order-mirrors case never ran: RenderDefinitionDependencyOrderMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersDependencyOrderWithZeroSpawns')) -Message 'the order configure case never ran: TasksConfigureWithKnownNameRendersDependencyOrderWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoPresentationWhenEmpty')) -Message 'the no-presentation definition case never ran: RenderDefinitionNamesNoPresentationWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesPresentationWhenDeclared')) -Message 'the presentation definition case never ran: RenderDefinitionNamesPresentationWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionPresentationMirrorsTryFindTaskWithZeroSpawns')) -Message 'the presentation-mirrors case never ran: RenderDefinitionPresentationMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersPresentationWithZeroSpawns')) -Message 'the presentation configure case never ran: TasksConfigureWithKnownNameRendersPresentationWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoCancellationWhenEmpty')) -Message 'the no-cancellation definition case never ran: RenderDefinitionNamesNoCancellationWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesCancellationWhenDeclared')) -Message 'the cancellation definition case never ran: RenderDefinitionNamesCancellationWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionCancellationMirrorsTryFindTaskWithZeroSpawns')) -Message 'the cancellation-mirrors case never ran: RenderDefinitionCancellationMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoRestartWhenEmpty')) -Message 'the no-restart definition case never ran: RenderDefinitionNamesNoRestartWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesRestartWhenDeclared')) -Message 'the restart definition case never ran: RenderDefinitionNamesRestartWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionRestartMirrorsTryFindTaskWithZeroSpawns')) -Message 'the restart-mirrors case never ran: RenderDefinitionRestartMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersRestartWithZeroSpawns')) -Message 'the restart configure case never ran: TasksConfigureWithKnownNameRendersRestartWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesNoResourcesWhenEmpty')) -Message 'the no-resources definition case never ran: RenderDefinitionNamesNoResourcesWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionNamesResourcesWhenDeclared')) -Message 'the resources definition case never ran: RenderDefinitionNamesResourcesWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderDefinitionResourcesMirrorsTryFindTaskWithZeroSpawns')) -Message 'the resources-mirrors case never ran: RenderDefinitionResourcesMirrorsTryFindTaskWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersResourcesWithZeroSpawns')) -Message 'the resources configure case never ran: TasksConfigureWithKnownNameRendersResourcesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksConfigureWithKnownNameRendersCancellationWithZeroSpawns')) -Message 'the cancellation configure case never ran: TasksConfigureWithKnownNameRendersCancellationWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHooksNamesNoneWhenEmpty')) -Message 'the hooks-none case never ran: RenderHooksNamesNoneWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHooksNamesDeclaredHooksVerbatim')) -Message 'the hooks-verbatim case never ran: RenderHooksNamesDeclaredHooksVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHooksKeepsPartialDeclarations')) -Message 'the hooks-partial case never ran: RenderHooksKeepsPartialDeclarations'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderHooksMirrorsControllerGettersWithZeroSpawns')) -Message 'the hooks-mirrors case never ran: RenderHooksMirrorsControllerGettersWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksHooksButtonIsWired')) -Message 'the hooks wired case never ran: TasksHooksButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksHooksWithNoHooksListsNoneWithZeroSpawns')) -Message 'the hooks empty case never ran: TasksHooksWithNoHooksListsNoneWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksHooksWithKnownHooksRendersRowsWithZeroSpawns')) -Message 'the hooks declared case never ran: TasksHooksWithKnownHooksRendersRowsWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesNoneWhenEmpty')) -Message 'the tools-none case never ran: RenderToolsNamesNoneWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesDeclaredToolsVerbatim')) -Message 'the tools-verbatim case never ran: RenderToolsNamesDeclaredToolsVerbatim'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsPreservesDeclaredOrder')) -Message 'the tools-order case never ran: RenderToolsPreservesDeclaredOrder'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsMirrorsControllerGettersWithZeroSpawns')) -Message 'the tools-mirrors case never ran: RenderToolsMirrorsControllerGettersWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksToolsButtonIsWired')) -Message 'the tools wired case never ran: TasksToolsButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksToolsWithNoToolsListsNoneWithZeroSpawns')) -Message 'the tools empty case never ran: TasksToolsWithNoToolsListsNoneWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksToolsWithKnownToolsRendersRowsWithZeroSpawns')) -Message 'the tools declared case never ran: TasksToolsWithKnownToolsRendersRowsWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsTitleSuffixFormat') -Message 'the declared title suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsTitleSuffix') -Message 'the title helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolTitleRoundTripPreservesTitle')) -Message 'the title round-trip case never ran: ExternalToolTitleRoundTripPreservesTitle'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutTitleKeyLoadsEmpty')) -Message 'the title-missing case never ran: SidecarWithoutTitleKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesTitleWhenDeclared')) -Message 'the title-declared case never ran: RenderToolsNamesTitleWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsTitleWhenEmpty')) -Message 'the title-empty case never ran: RenderToolsOmitsTitleWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsIconSuffixFormat') -Message 'the declared icon suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsIconSuffix') -Message 'the icon helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolIconRoundTripPreservesIcon')) -Message 'the icon round-trip case never ran: ExternalToolIconRoundTripPreservesIcon'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutIconKeyLoadsEmpty')) -Message 'the icon-missing case never ran: SidecarWithoutIconKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesIconWhenDeclared')) -Message 'the icon-declared case never ran: RenderToolsNamesIconWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsIconWhenEmpty')) -Message 'the icon-empty case never ran: RenderToolsOmitsIconWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsOriginSuffixFormat') -Message 'the declared origin suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsOriginSuffix') -Message 'the origin helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolOriginRoundTripPreservesOrigin')) -Message 'the origin round-trip case never ran: ExternalToolOriginRoundTripPreservesOrigin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutOriginKeyLoadsUser')) -Message 'the origin-missing case never ran: SidecarWithoutOriginKeyLoadsUser'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('UnknownToolOriginRefusesNamingIt')) -Message 'the origin-unknown case never ran: UnknownToolOriginRefusesNamingIt'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesOriginWhenDeclared')) -Message 'the origin-declared case never ran: RenderToolsNamesOriginWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsOriginWhenUser')) -Message 'the origin-user case never ran: RenderToolsOmitsOriginWhenUser'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsContextSuffixFormat') -Message 'the declared context suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsContextSuffix') -Message 'the context helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolContextRoundTripPreservesContext')) -Message 'the context round-trip case never ran: ExternalToolContextRoundTripPreservesContext'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutContextKeyLoadsEmpty')) -Message 'the context-missing case never ran: SidecarWithoutContextKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesContextWhenDeclared')) -Message 'the context-declared case never ran: RenderToolsNamesContextWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsContextWhenEmpty')) -Message 'the context-empty case never ran: RenderToolsOmitsContextWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsInputSuffixFormat') -Message 'the declared input suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsInputSuffix') -Message 'the input helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolInputRoundTripPreservesPolicy')) -Message 'the input round-trip case never ran: ExternalToolInputRoundTripPreservesPolicy'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutInputKeyLoadsEmpty')) -Message 'the input-missing case never ran: SidecarWithoutInputKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesInputWhenDeclared')) -Message 'the input-declared case never ran: RenderToolsNamesInputWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsInputWhenEmpty')) -Message 'the input-empty case never ran: RenderToolsOmitsInputWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsOutputSuffixFormat') -Message 'the declared output suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsOutputSuffix') -Message 'the output helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolOutputRoundTripPreservesPolicy')) -Message 'the output round-trip case never ran: ExternalToolOutputRoundTripPreservesPolicy'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutOutputKeyLoadsEmpty')) -Message 'the output-missing case never ran: SidecarWithoutOutputKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesOutputWhenDeclared')) -Message 'the output-declared case never ran: RenderToolsNamesOutputWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsOutputWhenEmpty')) -Message 'the output-empty case never ran: RenderToolsOmitsOutputWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsPresentationSuffixFormat') -Message 'the declared presentation suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsPresentationSuffix') -Message 'the presentation helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolPresentationRoundTripPreservesPolicy')) -Message 'the presentation round-trip case never ran: ExternalToolPresentationRoundTripPreservesPolicy'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutPresentationKeyLoadsEmpty')) -Message 'the presentation-missing case never ran: SidecarWithoutPresentationKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesPresentationWhenDeclared')) -Message 'the presentation-declared case never ran: RenderToolsNamesPresentationWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsPresentationWhenEmpty')) -Message 'the presentation-empty case never ran: RenderToolsOmitsPresentationWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsPlacementSuffixFormat') -Message 'the declared placement suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsPlacementSuffix') -Message 'the placement helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolPlacementRoundTripPreservesPlacement')) -Message 'the placement round-trip case never ran: ExternalToolPlacementRoundTripPreservesPlacement'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutPlacementKeyLoadsEmpty')) -Message 'the placement-missing case never ran: SidecarWithoutPlacementKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesPlacementWhenDeclared')) -Message 'the placement-declared case never ran: RenderToolsNamesPlacementWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsPlacementWhenEmpty')) -Message 'the placement-empty case never ran: RenderToolsOmitsPlacementWhenEmpty'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksToolsTrustSuffixFormat') -Message 'the declared trust suffix the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'ToolsTrustSuffix') -Message 'the trust helper the tools listing needs is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExternalToolTrustRoundTripPreservesRequirement')) -Message 'the trust round-trip case never ran: ExternalToolTrustRoundTripPreservesRequirement'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('SidecarWithoutTrustKeyLoadsEmpty')) -Message 'the trust-missing case never ran: SidecarWithoutTrustKeyLoadsEmpty'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsNamesTrustWhenDeclared')) -Message 'the trust-declared case never ran: RenderToolsNamesTrustWhenDeclared'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderToolsOmitsTrustWhenEmpty')) -Message 'the trust-empty case never ran: RenderToolsOmitsTrustWhenEmpty'
    Write-Output 'Smoke tasks: the explorer configures the declared definition.'
    Write-Output 'Smoke tasks: the definition names the declared matchers.'
    Write-Output 'Smoke tasks: the definition names the declared readiness rule.'
    Write-Output 'Smoke tasks: the definition names the declared inputs.'
    Write-Output 'Smoke tasks: the definition names the declared terminal demand.'
    Write-Output 'Smoke tasks: the definition names the declared auto-run grant.'
    Write-Output 'Smoke tasks: the definition names the declared on-open request.'
    Write-Output 'Smoke tasks: the definition names the declared on-save request.'
    Write-Output 'Smoke tasks: the definition names the declared on-save behavior.'
    Write-Output 'Smoke tasks: the definition names the declared environment.'
    Write-Output 'Smoke tasks: the definition names the declared target.'
    Write-Output 'Smoke tasks: the definition names the declared depends.'
    Write-Output 'Smoke tasks: the definition names the declared provenance.'
    Write-Output 'Smoke tasks: the definition names the declared description.'
    Write-Output 'Smoke tasks: the definition names the declared context.'
    Write-Output 'Smoke tasks: the definition names the declared type.'
    Write-Output 'Smoke tasks: the definition names the declared dependency order.'
    Write-Output 'Smoke tasks: the definition names the declared presentation policy.'
    Write-Output 'Smoke tasks: the definition names the declared cancellation policy.'
    Write-Output 'Smoke tasks: the definition names the declared restart policy.'
    Write-Output 'Smoke tasks: the definition names the declared resources.'
    Write-Output 'Smoke tasks: the definition names the declared background demand.'
    Write-Output 'Smoke tasks: the explorer names the declared hooks.'
    Write-Output 'Smoke tasks: the explorer names the declared tools.'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksTrustClick') -Message 'the trust click the trust cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksTrustButton') -Message 'the trust button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RenderTrust\(Task') -Message 'the trust listing the trust cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksTrustHeadingFormat') -Message 'the trust heading the trust cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TrustAuthorityText') -Message 'the trust authority the trust rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksTrustUserOrigin') -Message 'the user authority the trust rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksTrustAutoGrant') -Message 'the auto-run authority the trust rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksTrustAllowedShared') -Message 'the allowed authority the trust rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksTrustPromptShared') -Message 'the prompting authority the trust rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksTrustButtonIsWired')) -Message 'the trust wiring case never ran: TasksTrustButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksTrustWithEmptyNameStartsNoRun')) -Message 'the trust empty-name case never ran: TasksTrustWithEmptyNameStartsNoRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksTrustWithKnownNameRendersGrantWithZeroSpawns')) -Message 'the trust grant case never ran: TasksTrustWithKnownNameRendersGrantWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksTrustWithUnknownNameRefusesWithZeroSpawns')) -Message 'the trust refusal case never ran: TasksTrustWithUnknownNameRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderTrustOfUserOriginNamesTrustedAuthority')) -Message 'the user trust case never ran: RenderTrustOfUserOriginNamesTrustedAuthority'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderTrustOfAutoGrantNamesTrustedAuthority')) -Message 'the auto-grant trust case never ran: RenderTrustOfAutoGrantNamesTrustedAuthority'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderTrustOfAllowedSharedNamesTrustedAuthority')) -Message 'the allowed trust case never ran: RenderTrustOfAllowedSharedNamesTrustedAuthority'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderTrustOfPromptingSharedNamesUntrustedAuthority')) -Message 'the prompting trust case never ran: RenderTrustOfPromptingSharedNamesUntrustedAuthority'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderTrustVerdictMirrorsIsTaskTrustedWithZeroSpawns')) -Message 'the trust-verdict case never ran: RenderTrustVerdictMirrorsIsTaskTrustedWithZeroSpawns'
    Write-Output 'Smoke tasks: the explorer reviews the trust grant.'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'HandleTasksPreviewClick') -Message 'the preview click the preview cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'TasksPreviewButton') -Message 'the preview button the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($contextFormText -match 'RenderPreview\(Preview\)') -Message 'the preview listing the preview cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewHeadingFormat') -Message 'the preview heading the preview cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewExecutableFormat') -Message 'the preview executable the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewArgumentsFormat') -Message 'the preview arguments the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewArgumentsNone') -Message 'the preview no-arguments the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewDirectoryFormat') -Message 'the preview directory the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewSecretsFormat') -Message 'the preview secrets the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewSecretsNone') -Message 'the preview no-secrets the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewEnvironmentFormat') -Message 'the preview environment the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewEnvironmentNone') -Message 'the preview no-environment the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewTargetFormat') -Message 'the preview target the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewTargetNone') -Message 'the preview no-target the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'PreviewEnvironmentText') -Message 'the preview environment helper the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'PreviewTargetText') -Message 'the preview target helper the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksPreviewButtonIsWired')) -Message 'the preview wiring case never ran: TasksPreviewButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksPreviewWithEmptyNameStartsNoRun')) -Message 'the preview empty-name case never ran: TasksPreviewWithEmptyNameStartsNoRun'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksPreviewWithKnownNameRendersPreviewWithZeroSpawns')) -Message 'the preview case never ran: TasksPreviewWithKnownNameRendersPreviewWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksPreviewWithUnknownNameRefusesWithZeroSpawns')) -Message 'the preview refusal case never ran: TasksPreviewWithUnknownNameRefusesWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewNamesTaskWithExecutable')) -Message 'the preview heading case never ran: RenderPreviewNamesTaskWithExecutable'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewRowsCarryArgumentsDirectoryAndSecrets')) -Message 'the preview rows case never ran: RenderPreviewRowsCarryArgumentsDirectoryAndSecrets'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewNamesNoSecretsWhenNothingHides')) -Message 'the preview no-secrets case never ran: RenderPreviewNamesNoSecretsWhenNothingHides'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewMirrorsPreviewTaskPlanWithZeroSpawns')) -Message 'the preview-mirrors case never ran: RenderPreviewMirrorsPreviewTaskPlanWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewRowsNameEnvironmentAndTarget')) -Message 'the preview environment-target case never ran: RenderPreviewRowsNameEnvironmentAndTarget'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewNamesEmptyEnvironmentAndTarget')) -Message 'the preview empty-environment-target case never ran: RenderPreviewNamesEmptyEnvironmentAndTarget'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewEnvironmentAndTargetMirrorPreviewTaskPlan')) -Message 'the preview environment-target-mirrors case never ran: RenderPreviewEnvironmentAndTargetMirrorPreviewTaskPlan'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewProvenanceFormat') -Message 'the preview provenance the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewProvenanceNone') -Message 'the preview no-provenance the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'PreviewProvenanceText') -Message 'the preview provenance helper the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('VariablesTrailNamesTokensWithOrigins')) -Message 'the provenance trail case never ran: VariablesTrailNamesTokensWithOrigins'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('VariablesTrailDedupsRepeatedToken')) -Message 'the provenance dedup case never ran: VariablesTrailDedupsRepeatedToken'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('VariablesTrailStaysEmptyWithoutTokens')) -Message 'the provenance empty-trail case never ran: VariablesTrailStaysEmptyWithoutTokens'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewRowsNameProvenance')) -Message 'the preview provenance case never ran: RenderPreviewRowsNameProvenance'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewNamesNoProvenanceWhenNothingInterpolates')) -Message 'the preview no-provenance case never ran: RenderPreviewNamesNoProvenanceWhenNothingInterpolates'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewProvenanceMirrorsPreviewTaskPlan')) -Message 'the preview provenance-mirrors case never ran: RenderPreviewProvenanceMirrorsPreviewTaskPlan'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewValuesFormat') -Message 'the preview values the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewValuesNone') -Message 'the preview no-values the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'TasksPreviewValuesHidden') -Message 'the preview hidden-value marker the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($tasksViewText -match 'PreviewValuesText') -Message 'the preview values helper the preview rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewRowsNameResolvedValues')) -Message 'the preview values case never ran: RenderPreviewRowsNameResolvedValues'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewValuesKeepSecretPositions')) -Message 'the preview secret-positional case never ran: RenderPreviewValuesKeepSecretPositions'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewValuesNameAllValuesWhenNoSecrets')) -Message 'the preview no-secrets-verbatim case never ran: RenderPreviewValuesNameAllValuesWhenNoSecrets'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RenderPreviewValuesMirrorPreviewTaskPlanWithZeroSpawns')) -Message 'the preview values-mirrors case never ran: RenderPreviewValuesMirrorPreviewTaskPlanWithZeroSpawns'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TasksPreviewWithKnownNameRendersValuesWithZeroSpawns')) -Message 'the preview values window case never ran: TasksPreviewWithKnownNameRendersValuesWithZeroSpawns'
    Write-Output 'Smoke tasks: the preview names the resolved values.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TTyTaskHistory') -Message 'the history ledger the last-result cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RecordCompletedTaskRuns') -Message 'the completion sweep the hook-history case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'RerunTask') -Message 'the safe-rerun seam the rerun cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'LastTaskResultFor') -Message 'the last-result query the history cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task has no recorded run: ') -Message 'the unrecorded-rerun refusal the rerun case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'A task plan is already running: ') -Message 'the active-plan refusal the rerun case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'StartedAt') -Message 'the run start time the history case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'StopRequested') -Message 'the cancellation signal the cancelled-outcome case needs is missing'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath (Join-Path $repoRoot 'src/term/tyfpcode.term.history.pas') -PathType Leaf) -Message 'the history ledger unit is missing'
    Write-Output 'Smoke tasks: the run history with redaction, last result and safe rerun is present.'

    foreach ($historyCase in @(
        'HistoryRecordsStructureAndResult',
        'HistoryDropsOldestBeyondCap',
        'HistoryLastResultFindsLatest',
        'PlanCompletionRecordsPerNodeLastResults',
        'FailedPlanRecordsFailedOutcomeSkippingTheRest',
        'StoppedPlanRecordsCancelledOutcome',
        'SecretNeverReachesHistory',
        'RefusedNodeRecordsRefusedWithZeroTimes',
        'RerunRefusesWithoutRecordedRun',
        'RerunRefusesWhilePlanActive',
        'RerunReexecutesResolvedPlan',
        'RerunRefusesWhenDefinitionDrifted',
        'RerunRefusesWhenDependencyEdgesDrifted',
        'PreBuildHookSuccessLandsInHistory')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($historyCase)) -Message "the history corpus never ran: $historyCase"
    }
    Write-Output 'Smoke tasks: the ledger, outcome, redaction, refusal and rerun corpora all ran.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PreviewTaskPlan') -Message 'the preview seam the preview cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'PreviewResolvedTask') -Message 'the shared preview-plus-execution path the expansion case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'VariableContext') -Message 'the variable context the preview cases drive is missing'
    $variableUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/term/tyfpcode.term.variables.pas')
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'VariableUnknownTokenPrefix') -Message 'the unknown-token refusal the refusal cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ResolveTaskText') -Message 'the variable resolver the expansion cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'ResolveSecretText') -Message 'the secret redaction the redaction case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'tvoConfiguration') -Message 'the configuration origin the context cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'tvoToolchain') -Message 'the toolchain origin the toolchain cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'ProvenanceTrail') -Message 'the provenance trail the provenance rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'VariableOriginName') -Message 'the origin namer the provenance rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CollectProvenancePairs') -Message 'the provenance collector the provenance rows need is missing'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'ToolchainFPC') -Message 'the toolchain context field the toolchain cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'TargetText') -Message 'the target text the target cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'BuildArtifact') -Message 'the artifact path the artifact case drives is missing'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath (Join-Path $repoRoot 'src/term/tyfpcode.term.variables.pas') -PathType Leaf) -Message 'the variable resolver unit is missing'
    Write-Output 'Smoke tasks: the task variable resolution with preview and redaction is present.'
    Write-Output 'Smoke tasks: the build-context variables resolve from controller-owned state.'

    foreach ($variableCase in @(
        'VariablesExpandWorkspaceFolderAndEnv',
        'VariablesExpandProjectDirAndActiveFile',
        'VariablesRefuseUnknownTokenNamingIt',
        'VariablesRefuseInputTokenWithSameShape',
        'VariablesHideSecretValuesKeepingBoundaries',
        'PreviewResolvesEffectiveSpecSilently',
        'PreviewRefusesUnknownTokenNamingIt',
        'RunTaskRefusesUnknownTokenNamingIt',
        'RunTaskExecutesExpandedSpec',
        'PreviewHidesSecretValues',
        'VariablesExpandBuildContextTokens',
        'VariablesEmptyBuildContextKeepsProvenance',
        'VariablesRefuseUnknownToolchainNamingIt',
        'PreviewResolvesBuildContextSilently',
        'RunTaskExecutesBuildContextExpansion',
        'PreviewShowsEmptyConfigurationVisibly')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($variableCase)) -Message "the variable corpus never ran: $variableCase"
    }
    Write-Output 'Smoke tasks: the expansion, refusal, execution and redaction corpora all ran.'
    Write-Output 'Smoke tasks: the build-context expansion, empty-provenance, toolchain-refusal and silent-preview corpora all ran.'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'tvoSelection') -Message 'the selection origin the provenance cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($variableUnitText -match 'SelectionText') -Message 'the selection context field the expansion cases need is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'FEditorView\.SelectedText') -Message 'the live selection read the execution case drives is missing'
    Write-Output 'Smoke tasks: the selection token resolves from the live editor with provenance.'

    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'AskTaskInput') -Message 'the input prompt seam the collection cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'CollectPlanInputs') -Message 'the once-per-plan collection the dedup case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task input was cancelled: ') -Message 'the cancellation refusal the cancel case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($controllerUnitText -match 'The task input is invalid: ') -Message 'the choice refusal the validation case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskRunUnitText -match 'TTyTaskInputKind') -Message 'the input declaration the round-trip case needs is missing'
    Assert-TyFPCodeSmoke -Condition ($taskStoreUnitText -match "'inputs'") -Message 'the persisted input declarations the round-trip case needs is missing'
    Write-Output 'Smoke tasks: the task input collection with validation is present.'

    foreach ($inputCase in @(
        'InputsRoundTripPreservesDeclarationsWithoutValues',
        'InputTokenResolvesFromProvidedMap',
        'UndeclaredInputNameRefusesNamingIt',
        'PasswordInputHidesValueInPreview',
        'PreviewCollectsInputsOnceSilently',
        'InputCancellationRefusesNamingIt',
        'RunExecutesWithCollectedValue',
        'SecondRunReusesRememberedValue',
        'ChoiceViolationRefusesNamingBoth',
        'PreviewHidesPasswordValues')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($inputCase)) -Message "the input corpus never ran: $inputCase"
    }
    Write-Output 'Smoke tasks: the declaration, collection, validation, reuse and password corpora all ran.'

    foreach ($dailyCase in @(
        'TProcessTreeTests',
        'TTerminalSessionTests',
        'TMainFormTerminalTests',
        'TTaskTests',
        'TGitStatusTests',
        'TGitCommitTests',
        'TGitOpsTests',
        'TMergeTests',
        'TPackageHealthTests',
        'TDeployTests',
        'TTerminalViewTests',
        'TTasksViewTests',
        'TSourceControlViewTests',
        'TMergeViewTests',
        'TProjectHealthRowsTests',
        'TSnapshotRefreshTests',
        'TSourceControlStageTests',
        'TMainFormViewsTests',
        'TControllerTests',
        'TLpiRoundTripTests',
        'TreeKillReapsAGrandchildThatOutlivedItsParent',
        'TranscriptTailCapsAtTheScrollbackLimit',
        'FloodTailsTranscriptKeepingLatestWithMarker',
        'ModestOutputLeavesTranscriptUnmarked',
        'ActivePlanDeclinedCancelsTheCloseUntouched',
        'ActivePlanAllowedProceedsThroughTheClose',
        'IdleCloseAsksAboutNothingButDocuments',
        'ShutdownNamesDetachedGrantOnRunningTask',
        'ShutdownNamesPlainLineForOwnedRunningTask',
        'ShutdownNamesClosePolicyOnRunningTask',
        'ShutdownNamesComposedPolicyAndGrantOnRunningTask',
        'ShutdownSettleDetachesGrantedRunningTask',
        'ShutdownSettleStopsOwnedRunningTask',
        'DetachReleasesAGrantedRunWithoutAStopRequest',
        'DetachReleasesARunningChildWithoutTerminatingIt',
        'IdleDetachChangesNothing',
        'MultilineMalformedStagesAConfigurationDiagnostic',
        'MultilineMalformedSiblingStillRoutesBesideTheDiagnostic',
        'MultilineMalformedDegradesWhileLegacyHits',
        'ReadinessPortObservationPromotesToReadyWhileRunning',
        'ReadinessUnlistenedPortKeepsWatchingWithoutADiagnostic',
        'ReadinessPortRoundTripPreservesPort',
        'MissingReadinessPortDefaultsToNone',
        'RenderDefinitionNamesReadinessPortWhenDeclared',
        'BackgroundPreBuildHookReleasesOnReadyLineWithZeroExits',
        'BackgroundPreBuildHookWithoutLineStartsNothing',
        'DegradedBackgroundPreBuildHookRefusesTheBuild',
        'BackgroundPreLaunchHookReleasesOnReadyLineWithZeroExits',
        'BackgroundPreDeployHookReleasesOnReadyLineWithZeroExits',
        'RenderGroupListsMembersWithDefaultMarked',
        'RenderGroupOfNoTasksSaysSo',
        'RenderGroupsNamesEachGroupWithCounts',
        'RenderGroupsOfNoGroupsSaysSo',
        'GroupMembersListInDeclarationOrder',
        'UnknownGroupListsNothing',
        'DeclaredGroupsListFirstSeenSkippingEmpties',
        'TasksGroupButtonIsWired',
        'TasksGroupWithEmptyNameListsGroupsWithZeroSpawns',
        'TasksGroupWithUnknownNameRefusesWithZeroSpawns',
        'AttachedUserToolRunsWithHistoryAndZeroDialogs',
        'AttachedSharedToolPromptsTrustBeforeSpawning',
        'UnknownToolRefusesNamingItWithZeroSpawns',
        'ToolRunWhilePlanActiveRefusesNamingPlan',
        'DetachedToolRefusesWithDisclaimerAndZeroSpawns',
        'TasksRunToolButtonIsWired',
        'TasksRunToolWithEmptyNameStartsNoRun',
        'TasksRunToolWithUnknownNameRefusesWithZeroSpawns',
        'AliveProcessAnswersTrue',
        'DeadProcessAnswersFalse',
        'CrashLedgerNoteUpsertsOneEntryPerPlan',
        'CrashLedgerSettleDropsThePlanKey',
        'CrashLedgerUncleanSurvivesAReload',
        'CrashLedgerMissingLoadsEmpty',
        'CrashLedgerMalformedLoadsEmpty',
        'CrashLedgerSeededWithLivePidReportsByNameAndClears',
        'CrashLedgerAllDeadPrunesSilently',
        'CrashLedgerMissingBindsSilently',
        'CrashPlanStartNotesAndPlanEndForgets',
        'TimedOutNodeSummaryNamesTheReadinessCause',
        'LatchSkipsAnEmptyReadinessCause',
        'LatchedCleanupTailKeepsTheReadinessCause',
        'PlainFailureSummaryCarriesNoReadinessCause',
        'DisjointPairSpawnsTogetherWithZeroExits',
        'ParallelPairCompletesWithTwoHistoryEntries',
        'FailingSiblingStopsTheOtherAndSummarizes',
        'EdgedChainStaysSequential',
        'ForkBranchesSpawnTogetherAfterRoot',
        'ForkFailingBranchStopsSiblingAndSummarizes',
        'MixedExecutionTargetsRefuseNamingBoth',
        'UntargetedPlusLocalCountsAsOneTarget',
        'MixedExecutionTargetsRefuseWithZeroSpawns',
        'AlwaysRunRoundTripPreservesCleanup',
        'MissingAlwaysRunDefaultsToFailFast',
        'FailingPlanRunsItsAlwaysRunCleanup',
        'FailingPlanSkipsNormalNodesButRunsCleanup',
        'GreenPlanWithCleanupReportsNothing',
        'ContinueIndependentRoundTripPreservesBranch',
        'MissingContinueIndependentDefaultsToFailFast',
        'FailingPlanRunsItsIndependentBranch',
        'FailingPlanSkipsFlaggedDependents',
        'GreenPlanWithIndependentReportsNothing',
        'PipeProviderRefusesAPtyDemandWithoutSpawning',
        'OpenWithPtyRequiredRefusesWithoutSpawning',
        'CycleRefusesNamingTheLoop',
        'SecretNeverReachesTheSharedFile',
        'DiscoveryFindsTheNestedRoot',
        'StagedVersusUnstagedSplitMatchesTheFixture',
        'HunkStageSplitsTheFixtureChange',
        'StageRefusesOnMovedGeneration',
        'CommitWithDirtyOpenDocumentRefusesNamingThePath',
        'PullFastForwardReloadsCleanDocument',
        'PullAgainstDirtyDocumentRefusesThroughExternallyChangedPath',
        'TextResolveCommitsThroughVersionCheckedPath',
        'LfmWithLeftoverMarkersRefuses',
        'PasLfmPairGroupsAsOneModule',
        'CycleNamesTheLoop',
        'MissingSourceNamesThePath',
        'LocalCopyLandsByteIdentical',
        'MissingProviderReportsBuildableButNotRunnableWithoutSpawning',
        'RenderCapsRowsAtTheViewLimit',
        'StageSelectedLinesRefusesAReplacementSubset',
        'TheWorkbenchCountsEveryNewSurfaceByClass',
        'PollRefreshesCreationAndHelpWithoutStealingFocus',
        'PollAppliesACompletedRefreshOnALaterTick',
        'CompletionAppliesTheSnapshotOnALaterPoll')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($dailyCase)) -Message "the daily-engineering corpus never ran: $dailyCase"
    }
    Write-Output 'Smoke daily: the process-tree, terminal, task, repository, merge, health, deploy and view corpora all ran.'

    foreach ($creationSuite in @(
        'TTemplateManifestTests',
        'TGenerationPlanTests',
        'TBuiltinTemplatesTests',
        'TLazarusImportTests',
        'TSnippetTests',
        'TSnippetKeyTests',
        'TSymbolIdTests',
        'TDocSourcesTests',
        'THelpFlowTests',
        'TApiExplorerTests',
        'TFpdocTests',
        'TTemplateViewTests',
        'THelpViewTests',
        'TApiExplorerViewTests',
        'TFpdocViewTests',
        'TMainFormViewsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($creationSuite)) -Message "the creation-and-help corpus never ran: $creationSuite"
    }
    Write-Output 'Smoke create: every new suite from test_templatemanifest through the four view suites ran.'

    foreach ($creationCase in @(
        'SameNameConflictStaysVisible',
        'LateStepFailureRollsBackToIdenticalBytes',
        'JournalFollowsTheM15Shape',
        'WildCorpusImportEmitsAResolvedPlan',
        'RefusedDescriptorsNeverImportSilently',
        'ExistingFileConflictRefusesWithoutADecision',
        'BinaryPassesThroughUndiffedAndNeverDiffedAsText',
        'ExpansionLandsAsDocumentText',
        'ChoiceExpansionLandsFirstItemWithList',
        'ChoosingPropagatesToMirrorsVersioned',
        'OffListChoiceRefusesWithoutEditing',
        'NavigationReachesChoiceStopAndPlainKeepsZeroChoices',
        'SurroundWrapsSelectionWithPrefixAndSuffix',
        'SurroundKeepsPlaceholdersAndChoicesBesideMarker',
        'EmptySelectionRefusesWithoutEditing',
        'OutOfRangeSelectionRefusesWithoutEditing',
        'MarkerFreeBodyStillExpandsAtCaret',
        'SurroundWithoutMarkerRefusesNamingIt',
        'ContextNamesTheInterfaceSection',
        'ContextNamesTheImplementationSection',
        'ContextNamesTheProgramMain',
        'CatalogListsOnlyApplicableSnippets',
        'DynamicUnitNameExpandsSanitized',
        'DynamicFileNameExpandsBare',
        'UnknownDynamicNameStaysLiteral',
        'SurroundComposesRegistryWithSelection',
        'DciImportListsBothTriggers',
        'DciImportStripsAttributesKeepsCaret',
        'DciMalformedHeaderIgnored',
        'DciEmptyReturnsZero',
        'ImportedParamsExpandAsNumberedDefaults',
        'ImportedCaretLandsFinalStop',
        'UnknownImportedTriggerRefusesWithoutEditing',
        'UnclosedParamMarkerStaysLiteral',
        'ProcedureNameInsideMethodExpandsToMethodName',
        'ProcedureNameLandsNearestNameWithParamsStripped',
        'BareProcedureNameExpandsWithoutParens',
        'AddSemicolonAppendsWhenMissing',
        'AddSemicolonSkipsWhenPresent',
        'BareAddSemicolonExpands',
        'UpperMapsParameterToCasedText',
        'LowerMapsParameterToCasedText',
        'BareUpperStaysLiteral',
        'UnclosedLowerStaysLiteral',
        'UniqueNameFreeBaseLandsUnchanged',
        'UniqueNameTakenBaseGainsNumericSuffix',
        'BareUniqueNameStaysLiteral',
        'UnclosedUniqueNameStaysLiteral',
        'WordAtCursorInsideWordLandsThatWord',
        'WordAtCursorOnWhitespaceLandsEmpty',
        'WordAtCursorParenFormResolves',
        'UnclosedWordAtCursorStaysLiteral',
        'AddMissingEndInsertsWhenMissing',
        'AddMissingEndSuppressesWhenPresent',
        'BareAddMissingEndInserts',
        'UnclosedAddMissingEndStaysLiteral',
        'ImportedSyncNumericMirrorsFirstValue',
        'ImportedSyncBareMirrorsByValue',
        'ImportedSyncDefaultStripsToBase',
        'UnclosedSyncParamStaysLiteral',
        'PrevWordIndexedLandsRotatedWords',
        'PrevWordZeroLandsTriggerWord',
        'BarePrevWordStaysLiteral',
        'UnclosedPrevWordStaysLiteral',
        'SelectionInSurroundExpandsToSelectedText',
        'SelectionParenFormExpandsInSurround',
        'SelectionWithoutSelectionStaysLiteral',
        'PasteWithCarriedTextExpandsToClipboardText',
        'PasteParenFormExpandsInPaste',
        'PasteWithoutCarriedTextStaysLiteral',
        'MultiCaretConsistentInOneContextReportsTrue',
        'MultiCaretMixedContextsRefusesNamingCaret',
        'MultiCaretOutsideDocumentRefusesNamingCaret',
        'MultiCaretEmptySetRefuses',
        'MultiCaretInsertLandsBodyAtBothCaretsInOneEdit',
        'MultiCaretInsertMixedContextsRefusesNamingCaret',
        'MultiCaretInsertPlaceholderBodyRefusesNamingLimit',
        'MultiCaretInsertEmptySetRefuses',
        'MultiCaretPasteLandsCarriedTextAtBothCaretsInOneEdit',
        'MultiCaretPasteMixedContextsRefusesNamingCaret',
        'MultiCaretPastePlaceholderBodyRefusesNamingLimit',
        'MultiCaretPasteEmptySetRefuses',
        'MultiCaretSessionsTrackDefaultsAtBothCaretsInOneEdit',
        'MultiCaretSiblingEditEndsSiblingOnVersionMismatch',
        'MultiCaretSessionsMixedContextsRefuseWithNoSessions',
        'MultiCaretSessionsPlaceholderFreeBodyReturnsInactiveSessions',
        'MultiCaretSessionsEmptySetRefuses',
        'MultiCaretJointAdvanceMovesBothSessionsToSecondStop',
        'MultiCaretJointRetreatReturnsBothSessionsToFirstStop',
        'MultiCaretJointAdvanceWithDeadSiblingRefusesNamingSession',
        'MultiCaretJointNavigationEmptySetRefuses',
        'MultiCaretJointChoiceDriverTakesWhileSiblingEnds',
        'MultiCaretJointChoiceOffListRefusesWithoutEditing',
        'MultiCaretJointChoiceStaleSetRefusesNamingSession',
        'MultiCaretJointChoiceEmptySetRefuses',
        'MultiCaretJointEditDriverTakesWhileSiblingEnds',
        'MultiCaretJointEditStaleSetRefusesNamingSession',
        'MultiCaretJointEditDeadSiblingRefusesNamingSession',
        'MultiCaretJointEditEmptySetRefuses',
        'MultiCaretJointAcceptBothEndKeepingTextAndVersion',
        'MultiCaretJointAcceptNilEntryRefusesNamingSession',
        'MultiCaretJointAcceptEmptySetRefuses',
        'MultiCaretJointCancelDriverCancelsWhileSiblingEnds',
        'MultiCaretJointCancelStaleSetRefusesNamingSession',
        'MultiCaretJointCancelEmptySetRefuses',
        'KeyTabAdvancesJointSetAndConsumesKey',
        'KeyShiftTabRetreatsJointSetAndConsumesKey',
        'KeyEscapeCancelsSingleSessionAndConsumesKey',
        'KeyEscapeAcrossLivePairRefusesNamingSibling',
        'KeyEmptySetLeavesKeyUnconsumed',
        'KeyNilEntryRefusesNamingSession',
        'KeyOrdinaryKeyLeavesKeyUnconsumed',
        'KeyAdapterRequiresCatalog',
        'RouteConsumedTabZeroesKey',
        'RouteFallthroughLeavesKeyUnchanged',
        'RouteRefusedNilEntryStillZeroesKeyNamingSession',
        'AttachSuccessThenTabConsumes',
        'AttachFailureLeavesFallthrough',
        'AttachNilDocumentRefusesWithoutTouching',
        'TriggerSuccessThenTabConsumes',
        'TriggerUnknownRefusesWithoutTouching',
        'TriggerNilDocumentRefusesWithoutTouching',
        'TriggerWordExpandDeletesWordAndAttaches',
        'TriggerWordUnknownLeavesKeyUnconsumed',
        'TriggerWordNoWordLeavesKeyUnconsumed',
        'TriggerWordNilDocumentRefuses',
        'TriggerWordsJointExpandAtBothCarets',
        'TriggerWordsMixedRefuseWithoutEditing',
        'TriggerWordsEmptySetRefuses',
        'TriggerWordsNilDocumentNamesIt',
        'TriggerOffsetMixedLineEndings',
        'RefreshActiveEditorPushesDocumentText',
        'DefaultSeedNilRefuses',
        'DefaultSeedLandsThreeTriggers',
        'DefaultSeedSecondRunKeepsCount',
        'DefaultSeedWordExpandsEndToEnd',
        'RegisteredContextKeepsBodyAfterImport',
        'RegisteredContextListsOnlyAtInterface',
        'RegisteredContextExpandsImportedBody',
        'FreshSeedCountsStayUnchanged',
        'TriggerWordContextMismatchRefusesWithoutEditing',
        'TriggerWordContextMatchExpands',
        'TriggerWordsJointContextMismatchRefusesWithoutEditing',
        'ClockDateFormattedLandsShapedDate',
        'ClockTimeBareLandsNonEmpty',
        'ClockDateTimeFormattedLandsShapedStamp',
        'ClockUnclosedDateStaysLiteral',
        'ExportInventoryClassifiesIncludedAndExcluded',
        'ExportInventoryMissingSourceRefusesNamingPath',
        'ExportInventoryEmptyDirectoryYieldsEmptyLists',
        'ExportInventoryWalkWritesNothing',
        'ExportSubstitutionReplacesEveryOccurrence',
        'ExportSubstitutionEmptyProjectNameRefuses',
        'ExportSubstitutionWithoutNamePassesThrough',
        'ExportPathProjectFileLandsRenamed',
        'ExportPathNestedProjectFileKeepsDirectory',
        'ExportPathOtherFilePassesThrough',
        'ExportPathEmptyProjectNamePassesThrough',
        'ExportDependenciesRecordRequiresOntoPlan',
        'ExportDependenciesMissingLpkRefusesNamingPath',
        'ExportDependenciesEmptyRequiresRecordNothing',
        'ExportDependenciesMalformedLpkRefuses',
        'ExportPlanBuildsPreviewablePlan',
        'ExportPlanMissingSourceRefusesNamingPath',
        'ExportPlanEmptyProjectNameRefuses',
        'ExportPlanExcludedArtifactsStayOut',
        'ExportPlanLpkRequiresLandOnPlan',
        'ExportPlanMissingLpkRefuses',
        'ExportCommitWritesBuiltPlan',
        'ExportCommitRefusedActionWritesNothing',
        'ExportCommitNilPlanRefuses',
        'ExportOriginLandsWithIdSourceVersion',
        'ExportOriginHashesStagedBytes',
        'ExportOriginKeepsEmptyParametersWithPlanOrderPaths',
        'ExportCommitWritesOriginToStaging',
        'ImportStaleOriginReplacedByFreshOrigin',
        'ImportStaleOriginStaysOutOfPreview',
        'ImportSameBasenameElsewhereSurvives',
        'ImportOriginLandsWithIdSourceVersion',
        'ImportOriginHashesStagedBytes',
        'ImportOriginKeepsEmptyParametersWithPlanOrderPaths',
        'ImportCommitWritesOriginToStaging',
        'OriginDriftCleanAfterCommit',
        'OriginDriftNamesEditedFile',
        'OriginDriftNamesDeletedFile',
        'OriginDriftMissingWithoutOrigin',
        'SandboxRefusalsNameTheMissingCapability',
        'ScaffoldOutputIsAlwaysAPlan',
        'CaretOnWorkspaceSymbolResolvesExactIdentity',
        'OverloadedCandidatesYieldAQualifiedChoice',
        'UnrelatedSameTextIdentifiersStayDistinct',
        'PriorityOrderPinsWorkspaceBeforeCachedBeforeNotFetchedBeforeFallback',
        'OnlineTiersResolveToNotFetchedWithoutFetching',
        'MismatchWarningSurfacesWhenVersionsDiffer',
        'LookupResponseIsRoutedWithTheKindThatAsked',
        'UniqueResultOpensDirectly',
        'EmptyFallsBackThroughTheChainInOrder',
        'CandidateAmbiguityNeedsAQualifiedChoice',
        'DiagnosticStableCodePrefersCodeWithToolchainVersion',
        'ViewerExecutesNothingHostileContentRendersInert',
        'WorkspacePackageProjectsToMemberDepth',
        'MemberCarriesSignatureVisibilityInheritanceAndLinks',
        'ExplorerBuildsNoSecondParserOrTypeIndex',
        'SkeletonInsertsInsideTheMatchingModule',
        'CoverageListsEveryUndocumentedSymbolByQualifiedName',
        'DiagnoseNamesOrphansDuplicatesAndBrokenLinks',
        'FormalBuildStreamsOutputAndNamesTheFailingNode',
        'FpdocWorkflowParsesTextWithoutCodeTools',
        'TemplateBrowseToCommitThroughController',
        'ExportBuildAndCommitThroughController',
        'ExportBuildMissingSourceRefusesNamingPath',
        'ExportCommitNilPlanRefusesWritesNothing',
        'ExportPreviewThroughController',
        'ExportPreviewNilPlanPreviewsEmptyWritesNothing',
        'F1UniqueOpensDirectlyThroughController',
        'CatalogListsEveryManifestWithSourceAndState',
        'PlanPreviewNamesTreeConflictsAndPostActions',
        'ActiveSnippetNamesItsPlaceholder',
        'OpenSymbolRendersTitleSourceAndContent',
        'NodesRenderKindSignatureVisibilityAndDocMark',
        'CoverageNamesTotalsAndUndocumentedSymbols')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($creationCase)) -Message "the creation-and-help corpus never ran: $creationCase"
    }
    Write-Output 'Smoke create: manifest conflicts, plan rollback, Lazarus import, snippet document-only, Symbol-ID resolution, source priority, F1 fallback, explorer projection and FPDoc coverage corpora all ran.'

    $manifestUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/create/tyfpcode.create.manifest.pas')
    Assert-TyFPCodeSmoke -Condition ($manifestUnitText -match 'HasConflict') -Message 'the manifest conflict check the mutation removes is missing'
    Write-Output 'Smoke create: the manifest conflict check is present.'

    $planUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/create/tyfpcode.create.plan.pas')
    Assert-TyFPCodeSmoke -Condition ($planUnitText -match 'rolledback') -Message 'the rollback journal step the mutation removes is missing'
    Write-Output 'Smoke create: the plan rollback step is present.'

    $snippetUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/create/tyfpcode.create.snippet.pas')
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'TTyDocument') -Message 'the snippet session must edit through the Document Platform'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -notmatch 'TATSynEdit') -Message 'the snippet session must never touch an editor control'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ChooseChoice') -Message 'the snippet choice selection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ChoiceCount') -Message 'the snippet choice listing the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'Surround') -Message 'the snippet surround entry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match '\$SEL') -Message 'the snippet selection marker the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'TTySnippetCatalog') -Message 'the snippet catalog the filter cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ContextAt') -Message 'the snippet context probe the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ApplicableAt') -Message 'the snippet applicability filter the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'DynamicUnitName') -Message 'the snippet unit-name registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'DynamicFileName') -Message 'the snippet file-name registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ImportDci') -Message 'the snippet dci import the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'BodyOf') -Message 'the snippet dci body store the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ExpandImported') -Message 'the snippet dci macro expansion the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'RewriteImportedMacros') -Message 'the snippet dci macro rewrite the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'DynamicProcedureName') -Message 'the snippet procedure-name registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'AddSemicolon') -Message 'the snippet add-semicolon registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition (($snippetUnitText -match "'Upper'") -and ($snippetUnitText -match "'Lower'")) -Message 'the snippet case-transform registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'UniqueName') -Message 'the snippet unique-name registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'WordAtCursor') -Message 'the snippet word-at-cursor registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'AddMissingEnd') -Message 'the snippet missing-end registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'PrevWord') -Message 'the snippet prev-word registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'Selection') -Message 'the snippet selection registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ExpandWithPaste') -Message 'the snippet paste entry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'FPasteText') -Message 'the carried paste text the paste cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'FUsePaste') -Message 'the paste guard the no-paste case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'Paste') -Message 'the snippet paste registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'CheckMultiCaret') -Message 'the snippet multi-caret preview the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'InsertAtCarets') -Message 'the snippet multi-caret insertion the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'InsertAtCaretsWithPaste') -Message 'the snippet multi-caret paste insertion the no-carry mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'InsertionTextWithPaste') -Message 'the snippet paste-carrying probe the no-carry mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ExpandAtCarets') -Message 'the snippet multi-caret session expansion the no-sessions mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ExpandTriggerAtCarets') -Message 'the snippet trigger expansion the trigger cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'TTySnippetSessionArray') -Message 'the snippet session array the no-sessions mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'AdvanceSessions') -Message 'the snippet joint advance the rollback mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'RetreatSessions') -Message 'the snippet joint retreat the rollback mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'ChooseChoiceAtCarets') -Message 'the snippet joint choice the siblings-first mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'EditPlaceholderAtCarets') -Message 'the snippet joint edit the siblings-first mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'AcceptSessions') -Message 'the snippet joint accept the skip-driver mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'CancelSessions') -Message 'the snippet joint cancel the siblings-first mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'FSelText') -Message 'the carried selection the selection case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'FUseSel') -Message 'the selection guard the no-selection case drives is missing'
    Assert-TyFPCodeSmoke -Condition (($snippetUnitText -match "'Date'") -and ($snippetUnitText -match "'Time'") -and ($snippetUnitText -match "'DateTime'")) -Message 'the snippet clock registry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetUnitText -match 'FormatDateTime') -Message 'the snippet clock format the mutation removes is missing'
    $importUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/create/tyfpcode.create.lazarusimport.pas')
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'TryExportInventory') -Message 'the export inventory the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'IsExportExcludedDir') -Message 'the export directory exclusion the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'IsExportExcludedFile') -Message 'the export extension exclusion the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'SubstituteExportText') -Message 'the export substitution the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match '__ProjName__') -Message 'the export placeholder the substitution writes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'RenameExportStem') -Message 'the export path rename the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'TryExportDependencies') -Message 'the export dependency record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'TryBuildExportPlan') -Message 'the export plan builder the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'CommitExport') -Message 'the export commit the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'BuildExportOrigin') -Message 'the export origin builder the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'template-origin\.json') -Message 'the export origin file the origin cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportOriginLandsWithIdSourceVersion')) -Message 'the export origin case never ran: ExportOriginLandsWithIdSourceVersion'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportOriginHashesStagedBytes')) -Message 'the export origin case never ran: ExportOriginHashesStagedBytes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportOriginKeepsEmptyParametersWithPlanOrderPaths')) -Message 'the export origin case never ran: ExportOriginKeepsEmptyParametersWithPlanOrderPaths'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportCommitWritesOriginToStaging')) -Message 'the export origin case never ran: ExportCommitWritesOriginToStaging'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'IsStaleTemplateOrigin') -Message 'the stale origin skip the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition (([regex]::Matches($importUnitText, 'AddTextFile\(OriginPath')).Count -ge 2) -Message 'the fresh import origin entry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportStaleOriginReplacedByFreshOrigin')) -Message 'the import origin case never ran: ImportStaleOriginReplacedByFreshOrigin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportStaleOriginStaysOutOfPreview')) -Message 'the import origin case never ran: ImportStaleOriginStaysOutOfPreview'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportSameBasenameElsewhereSurvives')) -Message 'the import origin case never ran: ImportSameBasenameElsewhereSurvives'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportOriginLandsWithIdSourceVersion')) -Message 'the import origin case never ran: ImportOriginLandsWithIdSourceVersion'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportOriginHashesStagedBytes')) -Message 'the import origin case never ran: ImportOriginHashesStagedBytes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportOriginKeepsEmptyParametersWithPlanOrderPaths')) -Message 'the import origin case never ran: ImportOriginKeepsEmptyParametersWithPlanOrderPaths'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ImportCommitWritesOriginToStaging')) -Message 'the import origin case never ran: ImportCommitWritesOriginToStaging'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'TryCheckOriginDrift') -Message 'the drift query the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'odClean') -Message 'the clean drift verdict the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'odDrifted') -Message 'the drifted verdict the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($importUnitText -match 'odMissing') -Message 'the missing drift verdict the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OriginDriftCleanAfterCommit')) -Message 'the drift case never ran: OriginDriftCleanAfterCommit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OriginDriftNamesEditedFile')) -Message 'the drift case never ran: OriginDriftNamesEditedFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OriginDriftNamesDeletedFile')) -Message 'the drift case never ran: OriginDriftNamesDeletedFile'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('OriginDriftMissingWithoutOrigin')) -Message 'the drift case never ran: OriginDriftMissingWithoutOrigin'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('PasteWithCarriedTextExpandsToClipboardText')) -Message 'the paste case never ran: PasteWithCarriedTextExpandsToClipboardText'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('PasteParenFormExpandsInPaste')) -Message 'the paste case never ran: PasteParenFormExpandsInPaste'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('PasteWithoutCarriedTextStaysLiteral')) -Message 'the paste case never ran: PasteWithoutCarriedTextStaysLiteral'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretConsistentInOneContextReportsTrue')) -Message 'the multi-caret case never ran: MultiCaretConsistentInOneContextReportsTrue'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretMixedContextsRefusesNamingCaret')) -Message 'the multi-caret case never ran: MultiCaretMixedContextsRefusesNamingCaret'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretOutsideDocumentRefusesNamingCaret')) -Message 'the multi-caret case never ran: MultiCaretOutsideDocumentRefusesNamingCaret'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretEmptySetRefuses')) -Message 'the multi-caret case never ran: MultiCaretEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretInsertLandsBodyAtBothCaretsInOneEdit')) -Message 'the multi-caret insert case never ran: MultiCaretInsertLandsBodyAtBothCaretsInOneEdit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretInsertMixedContextsRefusesNamingCaret')) -Message 'the multi-caret insert case never ran: MultiCaretInsertMixedContextsRefusesNamingCaret'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretInsertPlaceholderBodyRefusesNamingLimit')) -Message 'the multi-caret insert case never ran: MultiCaretInsertPlaceholderBodyRefusesNamingLimit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretInsertEmptySetRefuses')) -Message 'the multi-caret insert case never ran: MultiCaretInsertEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretPasteLandsCarriedTextAtBothCaretsInOneEdit')) -Message 'the multi-caret paste case never ran: MultiCaretPasteLandsCarriedTextAtBothCaretsInOneEdit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretPasteMixedContextsRefusesNamingCaret')) -Message 'the multi-caret paste case never ran: MultiCaretPasteMixedContextsRefusesNamingCaret'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretPastePlaceholderBodyRefusesNamingLimit')) -Message 'the multi-caret paste case never ran: MultiCaretPastePlaceholderBodyRefusesNamingLimit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretPasteEmptySetRefuses')) -Message 'the multi-caret paste case never ran: MultiCaretPasteEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretSessionsTrackDefaultsAtBothCaretsInOneEdit')) -Message 'the multi-caret sessions case never ran: MultiCaretSessionsTrackDefaultsAtBothCaretsInOneEdit'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretSiblingEditEndsSiblingOnVersionMismatch')) -Message 'the multi-caret sibling case never ran: MultiCaretSiblingEditEndsSiblingOnVersionMismatch'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretSessionsMixedContextsRefuseWithNoSessions')) -Message 'the multi-caret sessions case never ran: MultiCaretSessionsMixedContextsRefuseWithNoSessions'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretSessionsPlaceholderFreeBodyReturnsInactiveSessions')) -Message 'the multi-caret sessions case never ran: MultiCaretSessionsPlaceholderFreeBodyReturnsInactiveSessions'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretSessionsEmptySetRefuses')) -Message 'the multi-caret sessions case never ran: MultiCaretSessionsEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointAdvanceMovesBothSessionsToSecondStop')) -Message 'the multi-caret joint advance case never ran: MultiCaretJointAdvanceMovesBothSessionsToSecondStop'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointRetreatReturnsBothSessionsToFirstStop')) -Message 'the multi-caret joint retreat case never ran: MultiCaretJointRetreatReturnsBothSessionsToFirstStop'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointAdvanceWithDeadSiblingRefusesNamingSession')) -Message 'the multi-caret dead-sibling case never ran: MultiCaretJointAdvanceWithDeadSiblingRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointNavigationEmptySetRefuses')) -Message 'the multi-caret joint empty case never ran: MultiCaretJointNavigationEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointChoiceDriverTakesWhileSiblingEnds')) -Message 'the multi-caret joint choice driver case never ran: MultiCaretJointChoiceDriverTakesWhileSiblingEnds'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointChoiceOffListRefusesWithoutEditing')) -Message 'the multi-caret joint choice off-list case never ran: MultiCaretJointChoiceOffListRefusesWithoutEditing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointChoiceStaleSetRefusesNamingSession')) -Message 'the multi-caret joint choice stale case never ran: MultiCaretJointChoiceStaleSetRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointChoiceEmptySetRefuses')) -Message 'the multi-caret joint choice empty case never ran: MultiCaretJointChoiceEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointEditDriverTakesWhileSiblingEnds')) -Message 'the multi-caret joint edit driver case never ran: MultiCaretJointEditDriverTakesWhileSiblingEnds'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointEditStaleSetRefusesNamingSession')) -Message 'the multi-caret joint edit stale case never ran: MultiCaretJointEditStaleSetRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointEditDeadSiblingRefusesNamingSession')) -Message 'the multi-caret joint edit dead-sibling case never ran: MultiCaretJointEditDeadSiblingRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointEditEmptySetRefuses')) -Message 'the multi-caret joint edit empty case never ran: MultiCaretJointEditEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointAcceptBothEndKeepingTextAndVersion')) -Message 'the multi-caret joint accept case never ran: MultiCaretJointAcceptBothEndKeepingTextAndVersion'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointAcceptNilEntryRefusesNamingSession')) -Message 'the multi-caret joint accept nil case never ran: MultiCaretJointAcceptNilEntryRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointAcceptEmptySetRefuses')) -Message 'the multi-caret joint accept empty case never ran: MultiCaretJointAcceptEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointCancelDriverCancelsWhileSiblingEnds')) -Message 'the multi-caret joint cancel driver case never ran: MultiCaretJointCancelDriverCancelsWhileSiblingEnds'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointCancelStaleSetRefusesNamingSession')) -Message 'the multi-caret joint cancel stale case never ran: MultiCaretJointCancelStaleSetRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('MultiCaretJointCancelEmptySetRefuses')) -Message 'the multi-caret joint cancel empty case never ran: MultiCaretJointCancelEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TSnippetKeyTests')) -Message 'the snippet key adapter suite never ran: TSnippetKeyTests'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyTabAdvancesJointSetAndConsumesKey')) -Message 'the key tab case never ran: KeyTabAdvancesJointSetAndConsumesKey'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyShiftTabRetreatsJointSetAndConsumesKey')) -Message 'the key shift tab case never ran: KeyShiftTabRetreatsJointSetAndConsumesKey'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyEscapeCancelsSingleSessionAndConsumesKey')) -Message 'the key escape case never ran: KeyEscapeCancelsSingleSessionAndConsumesKey'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyEscapeAcrossLivePairRefusesNamingSibling')) -Message 'the key escape pair case never ran: KeyEscapeAcrossLivePairRefusesNamingSibling'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyEmptySetLeavesKeyUnconsumed')) -Message 'the key empty case never ran: KeyEmptySetLeavesKeyUnconsumed'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyNilEntryRefusesNamingSession')) -Message 'the key nil case never ran: KeyNilEntryRefusesNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyOrdinaryKeyLeavesKeyUnconsumed')) -Message 'the key ordinary case never ran: KeyOrdinaryKeyLeavesKeyUnconsumed'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('KeyAdapterRequiresCatalog')) -Message 'the key catalog case never ran: KeyAdapterRequiresCatalog'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RouteConsumedTabZeroesKey')) -Message 'the route consumed case never ran: RouteConsumedTabZeroesKey'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RouteFallthroughLeavesKeyUnchanged')) -Message 'the route fallthrough case never ran: RouteFallthroughLeavesKeyUnchanged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RouteRefusedNilEntryStillZeroesKeyNamingSession')) -Message 'the route refused nil case never ran: RouteRefusedNilEntryStillZeroesKeyNamingSession'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerSuccessThenTabConsumes')) -Message 'the trigger success case never ran: TriggerSuccessThenTabConsumes'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerUnknownRefusesWithoutTouching')) -Message 'the trigger unknown case never ran: TriggerUnknownRefusesWithoutTouching'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerNilDocumentRefusesWithoutTouching')) -Message 'the trigger nil document case never ran: TriggerNilDocumentRefusesWithoutTouching'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordExpandDeletesWordAndAttaches')) -Message 'the trigger word expand case never ran: TriggerWordExpandDeletesWordAndAttaches'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordUnknownLeavesKeyUnconsumed')) -Message 'the trigger word unknown case never ran: TriggerWordUnknownLeavesKeyUnconsumed'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordNoWordLeavesKeyUnconsumed')) -Message 'the trigger word no-word case never ran: TriggerWordNoWordLeavesKeyUnconsumed'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordNilDocumentRefuses')) -Message 'the trigger word nil document case never ran: TriggerWordNilDocumentRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordsJointExpandAtBothCarets')) -Message 'the joint words expand case never ran: TriggerWordsJointExpandAtBothCarets'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordsMixedRefuseWithoutEditing')) -Message 'the mixed words refuse case never ran: TriggerWordsMixedRefuseWithoutEditing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordsEmptySetRefuses')) -Message 'the empty words set case never ran: TriggerWordsEmptySetRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordsNilDocumentNamesIt')) -Message 'the joint words nil document case never ran: TriggerWordsNilDocumentNamesIt'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerOffsetMixedLineEndings')) -Message 'the trigger offset case never ran: TriggerOffsetMixedLineEndings'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RefreshActiveEditorPushesDocumentText')) -Message 'the refresh case never ran: RefreshActiveEditorPushesDocumentText'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultSeedNilRefuses')) -Message 'the seed nil case never ran: DefaultSeedNilRefuses'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultSeedLandsThreeTriggers')) -Message 'the seed three case never ran: DefaultSeedLandsThreeTriggers'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultSeedSecondRunKeepsCount')) -Message 'the seed second case never ran: DefaultSeedSecondRunKeepsCount'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('DefaultSeedWordExpandsEndToEnd')) -Message 'the seed end-to-end case never ran: DefaultSeedWordExpandsEndToEnd'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RegisteredContextKeepsBodyAfterImport')) -Message 'the registered body fill case never ran: RegisteredContextKeepsBodyAfterImport'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RegisteredContextListsOnlyAtInterface')) -Message 'the registered filter case never ran: RegisteredContextListsOnlyAtInterface'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('RegisteredContextExpandsImportedBody')) -Message 'the registered expand case never ran: RegisteredContextExpandsImportedBody'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('FreshSeedCountsStayUnchanged')) -Message 'the fresh seed counts case never ran: FreshSeedCountsStayUnchanged'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordContextMismatchRefusesWithoutEditing')) -Message 'the context mismatch case never ran: TriggerWordContextMismatchRefusesWithoutEditing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordContextMatchExpands')) -Message 'the context match case never ran: TriggerWordContextMatchExpands'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TriggerWordsJointContextMismatchRefusesWithoutEditing')) -Message 'the joint context mismatch case never ran: TriggerWordsJointContextMismatchRefusesWithoutEditing'
    $snippetKeysUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.snippetkeys.pas')
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'TTySnippetKeyAdapter') -Message 'the snippet key adapter the tab mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'HandleKey') -Message 'the snippet key entry the tab mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'SetSessions') -Message 'the snippet attached set the nil mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'TySnippetTabKey') -Message 'the snippet tab code the tab mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'TySnippetEscapeKey') -Message 'the snippet escape code the escape mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'AdvanceSessions') -Message 'the key tab delegation the retreat mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'RetreatSessions') -Message 'the key shift tab delegation the advance mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'CancelSessions') -Message 'the key escape delegation the accept mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'RouteEditorKey') -Message 'the snippet editor router the swallow mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'AttachTriggerSessions') -Message 'the snippet trigger seam the trigger cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'ExpandTriggerWordAtCaret') -Message 'the snippet word seam the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'ExpandTriggerWordAtCarets') -Message 'the snippet joint word seam the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'SnippetTriggerWordBeforeCaret') -Message 'the snippet word scan the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'SnippetOffsetFromLineColumn') -Message 'the snippet offset map the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'HasTrigger') -Message 'the snippet trigger predicate the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -match 'ApplicableAt') -Message 'the snippet applicability gate the context cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetKeysUnitText -notmatch 'TATSynEdit') -Message 'the snippet key adapter must never touch an editor control'
    $snippetCatalogText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/create/tyfpcode.create.snippet.pas')
    Assert-TyFPCodeSmoke -Condition ($snippetCatalogText -match 'HasTrigger') -Message 'the snippet catalog predicate the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetCatalogText -match 'CatalogIndexOf') -Message 'the snippet catalog index the predicate drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetCatalogText -match 'SeedDefaultSnippets') -Message 'the snippet default seed the window catalog drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetCatalogText -match 'Register') -Message 'the snippet register composition the fill cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetCatalogText -match 'StoreBody') -Message 'the snippet body fill the fill cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetCatalogText -match 'FContexts') -Message 'the snippet context set the fill cases keep is missing'
    $snippetMainformText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'tyfpcode.ui.snippetkeys') -Message 'the snippet keys unit the editor hookup needs is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'HandleCodeEditorKey') -Message 'the code editor key handler the hookup needs is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'FCodeEditor.OnKeyDown') -Message 'the code editor key assignment the hookup needs is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'ExpandTriggerWordAtCaret') -Message 'the window word expansion the Tab wiring drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'ExpandTriggerWordAtCarets') -Message 'the window joint word expansion the Tab wiring drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'SnippetOffsetFromLineColumn') -Message 'the window offset map the Tab wiring drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'RefreshActiveEditor') -Message 'the window publish step the Tab wiring drives is missing'
    Assert-TyFPCodeSmoke -Condition ($snippetMainformText -match 'SeedDefaultSnippets') -Message 'the window seed call the catalog drives is missing'
    $exportControllerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($exportControllerText -match 'BuildExportPlan') -Message 'the export build seam the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($exportControllerText -match 'CommitExportPlan') -Message 'the export commit seam the wiring cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($exportControllerText -match 'CommitResult\.Success') -Message 'the export verdict branch the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($exportControllerText -match 'PreviewExportPlan') -Message 'the export preview seam the preview cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($exportControllerText -match 'APlan\.Preview') -Message 'the export preview reuse the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($exportControllerText -match 'RefreshActiveEditor') -Message 'the publish refresh the window trigger drives is missing'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportCommitButtonIsWired')) -Message 'the export window commit case never ran: ExportCommitButtonIsWired'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportCommitWithOpenProjectLandsRenamedFileWithZeroDialogs')) -Message 'the export window commit case never ran: ExportCommitWithOpenProjectLandsRenamedFileWithZeroDialogs'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('ExportCommitWithNoProjectKeepsCatalogWithZeroDialogs')) -Message 'the export window no-project commit case never ran: ExportCommitWithNoProjectKeepsCatalogWithZeroDialogs'
    $exportFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($exportFormText -match 'ExportCommitButton') -Message 'the export commit button the window cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($exportFormText -match 'HandleExportCommitClick') -Message 'the export commit handler the window cases drive is missing'
    Assert-TyFPCodeSmoke -Condition ($exportFormText -match 'CommitExportPlan') -Message 'the export commit seam the window commit drives is missing'
    Assert-TyFPCodeSmoke -Condition ($exportFormText -match 'RenderCatalog') -Message 'the catalog fallback the window commit drives is missing'
    Write-Output 'Smoke create: the export workbench preview is present.'
    Write-Output 'Smoke create: the export window commit is present.'
    Write-Output 'Smoke create: the snippet session stays document-only.'

    $symbolUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/doc/tyfpcode.doc.symbolid.pas')
    Assert-TyFPCodeSmoke -Condition ($symbolUnitText -match 'lrkSymbolIdentity') -Message 'the Symbol-ID worker-query follow-up names no lrkSymbolIdentity arm'
    Write-Output 'Smoke create: the Symbol-ID resolution follow-up is named.'

    foreach ($multiviewSuite in @(
        'TMultiViewRegistryTests',
        'TMultiViewUndoTests',
        'TMultiViewAdapterTests',
        'TReconcileTests',
        'TSplitViewTests',
        'TReconcileViewTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($multiviewSuite)) -Message "the multi-view corpus never ran: $multiviewSuite"
    }
    Write-Output 'Smoke multiview: every new suite from test_multiviewregistry through the two view suites ran.'

    foreach ($exitCase in @(
        'ThreeViewsOverOneDocumentConvergeOnOneVersion',
        'IndependentCaretSelectionFoldSurvivePeerEdit',
        'ViewCloseKeepsDocumentAlive',
        'EditUndoRedoConvergesAllViews',
        'SavePointSurvivesUndo',
        'RedoAfterNewEditIsRefused',
        'PeerRefreshCarriesNoSecondVersionBump',
        'ThirdViewFoldRoundTripsThroughSideStorage',
        'FoldClientIndexTwoRaisesLoudly',
        'IndexTwoIsRejectedLoudly',
        'CleanRemoteAppliesWithoutMarkers',
        'OverlappingEditsConflictNamingBothSides',
        'OverlappingEditRendersTheM17ConflictShape',
        'MergedResultRendersBaseLocalRemoteWithoutMarkers',
        'CancelledReconciliationRendersItsIdleLine',
        'CancelLeavesAllThreeSidesUntouched',
        'CommitConvergesVersionAndBaseline',
        'CleanDocumentKeepsExplicitReload',
        'ConflictCommitRefusesWithoutWriting',
        'SplitActiveViewKeepsOneDocumentWithThreeViews',
        'ActiveViewEditConvergesOneVersionWithOneUndoEntry',
        'CloseActiveViewKeepsDocumentAlive',
        'DirtyExternalChangeRoutesToReconcilerWithoutPrompt',
        'SecondAndThirdViewBindThroughTheAdapter',
        'PeerEditConvergesWithoutStealingFocus',
        'WorkbenchCaptureKeepsCaretSelectionAndViewport',
        'WorkbenchApplyRestoresCaretSelectionAndViewport',
        'BaseBytesTracksTheJournaledDiskBaseline',
        'FirstEditorTypingAppendsOneUndoEntry',
        'SaveAfterFirstEditorTypingKeepsHistoryAndClearsModified',
        'ShippedSecondEditorTypingConvergesOnce',
        'ShippedDirtyExternalChangeRendersOverlappingEdit',
        'TheWorkbenchStillConstructsExactlyOneCodeEditor')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($exitCase)) -Message "the G0-B exit corpus never ran: $exitCase"
    }
    Write-Output 'Smoke multiview: the convergence, one-Undo, View-close, loud-guard, side-storage, reconciliation and retired-assertion corpora all ran.'

    $registryUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/multiview/tyfpcode.multiview.registry.pas')
    Assert-TyFPCodeSmoke -Condition ($registryUnitText -match 'CommitText') -Message 'the registry fan-out the mutation removes is missing'
    Write-Output 'Smoke multiview: the registry fan-out step is present.'

    $undoUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/multiview/tyfpcode.multiview.undo.pas')
    Assert-TyFPCodeSmoke -Condition ($undoUnitText -match 'SetLength\(FHistory, FCurrent \+ 1\)') -Message 'the Redo-clear the mutation removes is missing'
    Write-Output 'Smoke multiview: the Undo Redo-clear is present.'

    $adapterUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/multiview/tyfpcode.multiview.adapter.pas')
    Assert-TyFPCodeSmoke -Condition ($adapterUnitText -match 'ETyMultiViewAdapterError') -Message 'the loud fold-client guard the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($adapterUnitText -match 'CheckFoldClientIndex') -Message 'the fold-client index check the mutation removes is missing'
    Write-Output 'Smoke multiview: the loud fold-client guard is present.'

    $reconcileUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/multiview/tyfpcode.multiview.reconcile.pas')
    Assert-TyFPCodeSmoke -Condition ($reconcileUnitText -match 'overlapping-edit') -Message 'the conflict arm the mutation removes is missing'
    Write-Output 'Smoke multiview: the reconciliation conflict arm is present.'

    $splitUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.splitview.pas')
    Assert-TyFPCodeSmoke -Condition ($splitUnitText -match 'TTySplitView') -Message 'the split-view presentation is missing'
    Assert-TyFPCodeSmoke -Condition ($splitUnitText -match 'StoreThirdViewFold') -Message 'the third-view side-storage route the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($splitUnitText -match 'FocusKept') -Message 'the focus-kept presentation check is missing'
    Write-Output 'Smoke multiview: the split-view presentation routes third-view fold through side storage.'

    $reconcileViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.reconcileview.pas')
    Assert-TyFPCodeSmoke -Condition ($reconcileViewText -match 'overlapping-edit') -Message 'the reconciliation surface names no M17 conflict shape'
    Write-Output 'Smoke multiview: the reconciliation surface carries the M17 conflict shape.'

    $documentUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/core/tyfpcode.core.document.pas')
    Assert-TyFPCodeSmoke -Condition ($documentUnitText -match 'BaseBytes') -Message 'the journaled disk baseline accessor is missing'
    Write-Output 'Smoke multiview: the document exposes its journaled disk baseline.'

    $editorViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.editorview.pas')
    Assert-TyFPCodeSmoke -Condition ($editorViewText -match 'SetOnCommit') -Message 'the first-editor platform commit hook is missing'
    Write-Output 'Smoke multiview: the first editor commits through platform undo.'
    Assert-TyFPCodeSmoke -Condition ($editorViewText -match 'GetSelectedText') -Message 'the surface selection accessor the view case drives is missing'
    Assert-TyFPCodeSmoke -Condition ($editorViewText -match 'function TTyEditorView\.SelectedText') -Message 'the view selection seam the live cases drive is missing'
    Write-Output 'Smoke tasks: the live selection seam is present on the surface and the view.'

    $mainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($mainFormText -match 'HandleSecondSplitChanged') -Message 'the second split host commit wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($mainFormText -match 'HandleThirdSplitChanged') -Message 'the third split host commit wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($mainFormText -match 'FSecondHost\.SetText') -Message 'the poll still overwrites the second editor instead of its host'
    Assert-TyFPCodeSmoke -Condition ($mainFormText -match 'FThirdHost\.SetText') -Message 'the poll still overwrites the third editor instead of its host'
    Assert-TyFPCodeSmoke -Condition ($mainFormText -match 'Document\.BaseBytes') -Message 'the reconciliation still reads its base from live text'
    Write-Output 'Smoke multiview: the split hosts commit through the platform and reconcile against the baseline.'

    foreach ($layoutSuite in @(
        'TLayoutModelTests',
        'TUserSettingsTests',
        'TMainFormViewsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($layoutSuite)) -Message "the layout corpus never ran: $layoutSuite"
    }
    Write-Output 'Smoke layout: the model, settings and views suites all ran.'

    foreach ($layoutCase in @(
        'SelectingAPageMakesItTheOnlyActivePage',
        'UnknownPageIdsFallBackToOutput',
        'CollapseKeepsTheSelection',
        'SettingsRoundTripPreservesAllFourFields',
        'LayoutKeysSurviveAReload',
        'AnUnknownLayoutPageSurvivesTheFile',
        'CorruptLayoutBooleansReadAsDefaults',
        'ShelfShowsExactlyOneBottomHost',
        'ShelfTabsShowEachHost',
        'ShelfCollapseHidesAllHostsAndRestores',
        'LeftSidebarCollapseHidesHostAndSplitter',
        'RightSidebarCollapseHidesBothHosts',
        'AllFourSidebarCombinationsLeaveCodeHostWithRemainder')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($layoutCase)) -Message "the layout corpus never ran: $layoutCase"
    }
    Write-Output 'Smoke layout: the single-active, fallback, collapse and sidebar corpora all ran.'

    foreach ($layoutKeptCase in @(
        'TheWorkbenchCountsEveryNewSurfaceByClass',
        'TheWorkbenchStillConstructsExactlyOneCodeEditor',
        'BaseBytesTracksTheJournaledDiskBaseline',
        'FirstEditorTypingAppendsOneUndoEntry',
        'SaveAfterFirstEditorTypingKeepsHistoryAndClearsModified',
        'ShippedSecondEditorTypingConvergesOnce',
        'ShippedDirtyExternalChangeRendersOverlappingEdit',
        'TLpiRoundTripTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($layoutKeptCase)) -Message "the kept 0.1.8 corpus never ran: $layoutKeptCase"
    }
    Write-Output 'Smoke layout: the 18-memo census, the G0-B exit corpus with its five wiring cases and retired assertions, and the G0-A round trip all still ran.'

    $layoutUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.layout.pas')
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageOutput') -Message 'the layout model names no output page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageTerminal') -Message 'the layout model names no terminal page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageTasks') -Message 'the layout model names no tasks page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageSourceControl') -Message 'the layout model names no sourcecontrol page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageMerge') -Message 'the layout model names no merge page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageDeploy') -Message 'the layout model names no deploy page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageTemplate') -Message 'the layout model names no template page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageHelp') -Message 'the layout model names no help page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageExplorer') -Message 'the layout model names no explorer page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutPageFpdoc') -Message 'the layout model names no fpdoc page id'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'FActivePage := LayoutPageOutput') -Message 'the unknown-page fallback the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutBottomPageKey') -Message 'the layout model names no bottom-page key'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutBottomCollapsedKey') -Message 'the layout model names no bottom-collapsed key'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutLeftCollapsedKey') -Message 'the layout model names no left-collapsed key'
    Assert-TyFPCodeSmoke -Condition ($layoutUnitText -match 'LayoutRightCollapsedKey') -Message 'the layout model names no right-collapsed key'
    Write-Output 'Smoke layout: the ten page ids with output fallback and four keys are present.'

    $layoutSettingsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/core/tyfpcode.core.settings.pas')
    Assert-TyFPCodeSmoke -Condition ($layoutSettingsText -match 'UserSettingsLayoutBottomPageKey') -Message 'the bottom-page persistence key is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutSettingsText -match 'UserSettingsLayoutBottomCollapsedKey') -Message 'the bottom-collapsed persistence key is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutSettingsText -match 'UserSettingsLayoutLeftCollapsedKey') -Message 'the left-collapsed persistence key is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutSettingsText -match 'UserSettingsLayoutRightCollapsedKey') -Message 'the right-collapsed persistence key is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutSettingsText -match 'UserSettingsLayoutBottomPageDefault') -Message 'the output default the persistence round trip needs is missing'
    Write-Output 'Smoke layout: the four persisted layout keys with output default are present.'

    $layoutFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'OutputWin') -Message 'the bottom output window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'TerminalWin') -Message 'the bottom terminal window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'TasksWin') -Message 'the bottom tasks window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'SourceControlWin') -Message 'the bottom source window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'MergeWin') -Message 'the bottom merge window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'DeployWin') -Message 'the bottom deploy window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'TemplateWin') -Message 'the bottom template window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'HelpWin') -Message 'the bottom help window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'ExplorerWin') -Message 'the bottom explorer window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'FpdocWin') -Message 'the bottom fpdoc window is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'FBottomBar\.ActiveWindow') -Message 'the bottom bar selection is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'HandleLeftBarCollapseChange') -Message 'the left bar collapse handler is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'HandleRightBarCollapseChange') -Message 'the right bar collapse handler is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -notmatch 'LeftCollapseButton') -Message 'the retired titlebar left collapse button is still present'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -notmatch 'RightCollapseButton') -Message 'the retired titlebar right collapse button is still present'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'ApplyLayout') -Message 'the poll-tick layout application is missing'
    Assert-TyFPCodeSmoke -Condition ($layoutFormText -match 'StoreLayout') -Message 'the layout persistence write is missing'
    Write-Output 'Smoke layout: the ten bottom windows, bar selection, bar collapse handlers and poll application are present.'

    $designerHostPath = Join-Path $repoRoot 'build/bin/tyfpcode-designerhost.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $designerHostPath -PathType Leaf) -Message "the designer host binary is missing: $designerHostPath"
    Write-Output 'Smoke build: the designer host binary is present.'

    $designerSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $designerHostPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($designerSelfTest.ExitCode -eq 0) -Message "the designer host self-test exited with code $($designerSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($designerSelfTest.Text -match 'DESIGNERHOST-ROUNDTRIP MATCH') -Message "the designer host self-test names no round-trip match: $($designerSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($designerSelfTest.Text -match 'match=TRUE') -Message "the designer host self-test names no revision match: $($designerSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($designerSelfTest.Text -match 'class=TTyForm') -Message "the designer host self-test names no TTyForm root: $($designerSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($designerSelfTest.Text -match 'class=TATButton') -Message "the designer host self-test names no third-party component: $($designerSelfTest.Text)"
    Write-Output 'Smoke designer: the host self-test proves a real TTyForm round trip with matching revisions.'

    $designerCrashTest = Invoke-TyFPCodeDetachedProcess -FilePath $designerHostPath -WorkDirectory $smokeRoot -Arguments @('--crash')
    Assert-TyFPCodeSmoke -Condition ($designerCrashTest.ExitCode -ne 0) -Message 'the designer host crash flag exited zero, so it cannot prove recovery'
    Write-Output 'Smoke designer: the host crash flag exits nonzero.'

    $designerLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        $codeWithoutStrings = $productText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'ATButtons|TATButton|tyfpcode\.designerhost\.engine') {
            $designerLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($designerLeaks.Count -eq 0) -Message ("Designer host units must stay inside worker/: " + ($designerLeaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names the designer host engine.'

    $applicationProjectText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/tyfpcode.lpi')
    Assert-TyFPCodeSmoke -Condition ($applicationProjectText -match '\.\./src/design') -Message 'the application project does not see src/design'
    Assert-TyFPCodeSmoke -Condition ($applicationProjectText -notmatch '\.\./worker') -Message 'the application project must never see worker/'
    Write-Output 'Smoke boundary: the application sees src/design and never worker/.'

    $designProtocolText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.protocol.pas')
    Assert-TyFPCodeSmoke -Condition ($designProtocolText -match 'TyDesignerFrameInlineLimit = 4096') -Message 'the Ruling 116 inline limit is missing'
    Assert-TyFPCodeSmoke -Condition ($designProtocolText -match 'm19profile/v1') -Message 'the M19 profile key prefix is missing'
    Assert-TyFPCodeSmoke -Condition ($designProtocolText -match 'stale LfmDocumentVersion') -Message 'the LFM stale check the mutation removes is missing'
    Write-Output 'Smoke designer: the protocol locks the 4096-byte inline limit, the M19 profile key and the stale check.'

    $designSessionText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.session.pas')
    Assert-TyFPCodeSmoke -Condition ($designSessionText -match 'Inc\(FGeneration\)') -Message 'the Generation bump the mutation removes is missing'
    Write-Output 'Smoke designer: the session Generation bump is present.'

    $designClientText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.client.pas')
    Assert-TyFPCodeSmoke -Condition ($designClientText -match 'Inc\(FDroppedStale\)') -Message 'the superseded-drop the mutation removes is missing'
    Write-Output 'Smoke designer: the client superseded-drop is present.'

    $designHostText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'worker/tyfpcode.designerhost.engine.pas')
    Assert-TyFPCodeSmoke -Condition ($designHostText -match 'BumpRevisions') -Message 'the revision bump the mutation removes is missing'
    Write-Output 'Smoke designer: the host revision bump is present.'

    foreach ($designerSuite in @(
        'TDesignerProtocolTests',
        'TDesignerSessionTests',
        'TDesignerClientTests',
        'TDesignerHostTests',
        'TDesignerTransactionTests',
        'TDesignerHistoryTests',
        'TDesignerSelectionTests',
        'TDesignerCatalogTests',
        'TDesignerStructureTests',
        'TDesignerEventPlannerTests',
        'TDesignerProfileTests',
        'TDesignerPackageSetTests',
        'TDesignerProfilesTests',
        'TPackageHealthTests',
        'TProjectViewTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($designerSuite)) -Message "the designer corpus never ran: $designerSuite"
    }
    Write-Output 'Smoke designer: every suite from test_designprotocol through test_designevents ran.'

    foreach ($frameCase in @(
        'FrameAndSceneCarryMatchingRevisions',
        'FrameRoundTripsWithRevisions',
        'SceneRoundTripsWithRevisions',
        'SelfTestProvesRealRootAndRoundtrip',
        'DesignViewShowsMatchingRevisionsBesideCode',
        'LfmLoadsToARealRoot')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($frameCase)) -Message "the Frame/Scene match corpus never ran: $frameCase"
    }
    Write-Output 'Smoke designer: the Frame/Scene match corpus ran.'

    foreach ($prepareCase in @(
        'PrepareCarriesTheBaseVersion',
        'PrepareRoundTripsWithBaseVersionAndPayload',
        'StalePrepareRefusesByNameWhileFreshStages',
        'StalePrepareIsRefusedBeforeSend',
        'MoveIsAnsweredWithNewBounds',
        'SetPropIsAnsweredWithNewValue',
        'SelectIsAnswered',
        'StaleRequestRefusesByName')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($prepareCase)) -Message "the prepare/commit corpus never ran: $prepareCase"
    }
    Write-Output 'Smoke designer: the prepare/commit corpus ran.'

    foreach ($recoveryCase in @(
        'DesignViewKillRecoversWithLfmUnchanged',
        'DeathRestartsTheHostWithAGenerationBump',
        'CrashFlagExitsNonzero',
        'InvalidLfmKeepsLastValidPreview',
        'GenerationBumpKeepsSessionIdAndRetiresOldHandles')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($recoveryCase)) -Message "the crash-recovery corpus never ran: $recoveryCase"
    }
    Write-Output 'Smoke designer: the crash-recovery corpus ran.'

    foreach ($profileCase in @(
        'ProfileSwitchKeepsTheSessionId',
        'RollbackRestoresThePreviousProfile',
        'ProfileRoundTripsWithM19Key',
        'ProfileKeyShapeRequiresM19Prefix',
        'PackageOrderNormalizes',
        'EmptySetKeepsTheBaseKey',
        'MalformedKeyRefusesByFieldName',
        'ChangedSetNeedsRebuildWhileIdenticalDoesNot',
        'MissingLpkRefusesNamingThePath',
        'DesignTimeClassReachesCatalogFeedWhileRuntimeDoesNot',
        'RemovingUnknownNameRefuses',
        'PairsSortByName',
        'QueueNeverReusesTheActiveDirectory',
        'FailedHealthNeverBecomesActive',
        'LogsNameTheFailingClass',
        'TwoGenerationsQueueInParallelWithoutSharingADirectory',
        'ActivationCarriesTheNewKey',
        'UnhealthyGenerationRefusesBeforeSend',
        'SessionIdSurvivesActivation',
        'ReopenReentersLoadingOnTheNewGeneration',
        'TransientGestureCancelsByNameWhileCommittedStays',
        'QueuedGenerationNamesTheSwitch',
        'LocalLpkNamesTheInstall',
        'ResolvingGenerationReopensMissingFormReady',
        'SafeModeRendersMinimalKeyWithFailingClassAndLog',
        'GenerationRowNamesFingerprintClassAndLog',
        'DevelopmentProfileSelftestsGreen',
        'ActivePackageRemovalRefusesNamingTheGeneration',
        'GenerationsListFingerprintWithLogPath')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($profileCase)) -Message "the Profile switch corpus never ran: $profileCase"
    }
    Write-Output 'Smoke designer: the Profile switch corpus ran.'

    foreach ($templateCase in @(
        'TyControlsApplicationValidatesClean',
        'GeneratedFormLfmLoadsInTask4Host',
        'NonTyControlsVisualStillRefusesNamingTheHost',
        'VisualTemplatesAreLiveInThisRow')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($templateCase)) -Message "the template-live corpus never ran: $templateCase"
    }
    Write-Output 'Smoke designer: the template-live corpus ran.'

    foreach ($gestureCase in @(
        'CreateRoundTripsWithClassAndParent',
        'DeleteRoundTripsWithComponent',
        'ResizeRoundTripsWithSize',
        'GestureRoundTripsWithIdAndOperation',
        'InspectorRoundTripsWithVerb',
        'OldLineWithoutGestureFieldsStillDecodes',
        'SelectionRoundTripsWithPrimary',
        'InspectorSnapshotRoundTripsWithEntries',
        'StaleCreateRefusesByName')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($gestureCase)) -Message "the gesture-protocol corpus never ran: $gestureCase"
    }
    Write-Output 'Smoke designer: the gesture, selection and snapshot protocol corpus ran.'

    foreach ($interactionCase in @(
        'CreateStreamsANewRealButton',
        'CreateWithUnknownClassRefusesByName',
        'ResizePersistsNewBounds',
        'DeleteRemovesTheNamedComponent',
        'InspectorCarriesTheCommonAllowlist',
        'UnknownPropertyRefusesByName')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($interactionCase)) -Message "the host interaction corpus never ran: $interactionCase"
    }
    Write-Output 'Smoke designer: the host create, resize, delete and inspector corpus ran.'

    foreach ($eventCase in @(
        'RenameStreamsTheNewName',
        'RenameDuplicateRefusesByName',
        'RenameRootRefusesByName',
        'EventsListNamesOnClick',
        'AssignStreamsHandlerAndReloads',
        'AssignUnknownEventRefusesByName',
        'MissingClassRefusesNamingTheClass')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($eventCase)) -Message "the host rename/event corpus never ran: $eventCase"
    }
    Write-Output 'Smoke designer: the host rename, events, assign and missing-class corpus ran.'

    foreach ($plannerCase in @(
        'FreshHandlerEditInsertsDeclPlusBody',
        'DuplicateHandlerGainsDigit',
        'MissingClassAnchorRefuses',
        'CandidatesListClickMethodButNotPlainProcedures',
        'RenameSwapsDeclarationLine',
        'ReferencedNameRefusesNamingBlocker')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($plannerCase)) -Message "the event-planner corpus never ran: $plannerCase"
    }
    Write-Output 'Smoke designer: the handler-name, Pascal-half, candidates and rename-guard corpus ran.'

    foreach ($structureCase in @(
        'TreeBuildsParentChild',
        'SearchFindsAcrossNameClassCaption',
        'SearchEmptyReturnsAll',
        'RebindDropsDeadNodesAndReparentsOrphans',
        'DuplicateNameKeepsFirst')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($structureCase)) -Message "the structure corpus never ran: $structureCase"
    }
    Write-Output 'Smoke designer: the structure tree, search and rebind corpus ran.'

    foreach ($unresolvedCase in @(
        'MissingKeepsPreviewPlusNamesTheClass',
        'ResolveReentersLoading',
        'TwoFileUndoRestoresBothTexts',
        'StalePascalHalfRefusesWithNothingWritten')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($unresolvedCase)) -Message "the unresolved plus two-file corpus never ran: $unresolvedCase"
    }
    Write-Output 'Smoke designer: the unresolved state, two-file undo and atomic-edit corpus ran.'

    foreach ($eventClientCase in @(
        'RenameCarriesTheNewName',
        'EventsAnswerReachesTheCaller',
        'StaleAssignRefusesBeforeSend',
        'SupersededEventsAnswerDrops')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($eventClientCase)) -Message "the event-client corpus never ran: $eventClientCase"
    }
    Write-Output 'Smoke designer: the rename, events, assign and clear client corpus ran.'

    foreach ($catalogActionCase in @(
        'UnitAndPackageActionForUnavailableEntry',
        'MissingClassResolvesToAnAction')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($catalogActionCase)) -Message "the catalog-action corpus never ran: $catalogActionCase"
    }
    Write-Output 'Smoke designer: the catalog unit plus package-action corpus ran.'

    foreach ($eventWorkbenchCase in @(
        'DesignCreateEventCommitsPascalPlusLfmAndNavigates',
        'DesignStaleEventRefusesWithNothingWritten',
        'DesignRenameSwapsBothFilesAndUndoesBoth',
        'DesignMissingClassRendersUnresolvedWithMutationDisabled',
        'DesignStructureTextNamesTheButton')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($eventWorkbenchCase)) -Message "the event workbench corpus never ran: $eventWorkbenchCase"
    }
    Write-Output 'Smoke designer: the event, rename, unresolved and structure workbench corpus ran.'

    foreach ($transactionCase in @(
        'FreshBaseCommitsAndBumpsTheDocument',
        'StaleBaseRefusesByName',
        'InvalidPayloadRefusesWithTheStoreUntouched',
        'UndoRestoresTheExactBeforeText')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($transactionCase)) -Message "the LFM transaction corpus never ran: $transactionCase"
    }
    Write-Output 'Smoke designer: the version-checked LFM transaction corpus ran.'

    foreach ($undoCase in @(
        'MoveThenUndoThenRedoRestoresExactTexts',
        'CreatePlusDeleteCarryTheirLabels',
        'ExternalLfmClearsRedo',
        'EmptyUndoRefusesByName')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($undoCase)) -Message "the platform undo corpus never ran: $undoCase"
    }
    Write-Output 'Smoke designer: the platform undo and redo corpus ran.'

    foreach ($clientInteractionCase in @(
        'CreateCarriesClassAndParent',
        'ResizeCarriesSize',
        'StaleDeleteRefusesBeforeSend',
        'InspectorAnswerReachesTheCaller',
        'SupersededGestureUpdateDrops')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($clientInteractionCase)) -Message "the client interaction corpus never ran: $clientInteractionCase"
    }
    Write-Output 'Smoke designer: the client create, delete, resize and inspector corpus ran.'

    foreach ($selectionCase in @(
        'PrimarySurvivesMultiSelect',
        'EscMovesToTheRoot',
        'TabCyclesInSceneOrder',
        'RebindKeepsOnlyLiveNames',
        'CatalogListsButtonWithDefaultBounds',
        'UnavailableClassRefusesNamingThePackage',
        'UnknownClassRefusesByName')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($selectionCase)) -Message "the selection and catalog corpus never ran: $selectionCase"
    }
    Write-Output 'Smoke designer: the typed selection and palette catalog corpus ran.'

    foreach ($workbenchCase in @(
        'DesignCreateCommitsNewButtonAndWritesLfm',
        'DesignMovePlusUndoRestoresExactBytes',
        'DesignStaleCommitRefusesByName',
        'DesignInvalidLfmDisablesMutatingCommands')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($workbenchCase)) -Message "the workbench interaction corpus never ran: $workbenchCase"
    }
    Write-Output 'Smoke designer: the workbench create, undo, stale and invalid-guard corpus ran.'

    $designTransactionText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.transaction.pas')
    Assert-TyFPCodeSmoke -Condition ($designTransactionText -match 'stale LfmDocumentVersion') -Message 'the transaction base-version check the mutation removes is missing'
    Write-Output 'Smoke designer: the transaction stale-base check is present.'

    $designHistoryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.history.pas')
    Assert-TyFPCodeSmoke -Condition ($designHistoryText -match 'SetLength\(FEntries, FPosition\)') -Message 'the redo-clear the mutation removes is missing'
    Write-Output 'Smoke designer: the history redo-clear is present.'

    Assert-TyFPCodeSmoke -Condition ($designClientText -match 'StaleRefuses') -Message 'the client pre-send stale check the mutation removes is missing'
    Write-Output 'Smoke designer: the client pre-send stale check is present.'

    $designMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'SweepStaleDesignerPending') -Message 'the stale-pending sweep the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignerCanMutate') -Message 'the invalid-LFM mutate guard is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignerUndo') -Message 'the platform undo wiring is missing'
    Write-Output 'Smoke designer: the stale sweep, mutate guard and undo wiring are present.'

    Assert-TyFPCodeSmoke -Condition ($designProtocolText -match "'create', 'delete', 'resize', 'gesture', 'inspector'") -Message 'the appended Ruling 119 verbs are missing'
    Write-Output 'Smoke designer: the appended gesture verbs are present.'

    Assert-TyFPCodeSmoke -Condition ($designProtocolText -match "'rename', 'events', 'assignevent'") -Message 'the appended Ruling 122 verbs are missing'
    Write-Output 'Smoke designer: the appended rename and event verbs are present.'

    Assert-TyFPCodeSmoke -Condition ($designSessionText -match 'dssUnresolved') -Message 'the appended Ruling 122 unresolved state is missing'
    Write-Output 'Smoke designer: the appended unresolved state is present.'

    $designEventsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.events.pas')
    Assert-TyFPCodeSmoke -Condition ($designEventsText -match 'ProposeHandlerName') -Message 'the handler-name proposal the mutation removes is missing'
    Write-Output 'Smoke designer: the event-planner handler proposal is present.'

    $designStructureText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.structure.pas')
    Assert-TyFPCodeSmoke -Condition ($designStructureText -match 'SearchByText') -Message 'the structure search the mutation removes is missing'
    Write-Output 'Smoke designer: the structure search is present.'

    $designerHostEventText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'worker/tyfpcode.designerhost.engine.pas')
    Assert-TyFPCodeSmoke -Condition ($designerHostEventText -match 'OnFindMethod') -Message 'the Ruling 124 stub binding is missing'
    Write-Output 'Smoke designer: the Host stub binding is present.'

    Assert-TyFPCodeSmoke -Condition ($designerHostEventText -match 'missing component class') -Message 'the Ruling 124 missing-class report is missing'
    Write-Output 'Smoke designer: the Host missing-class report is present.'

    Assert-TyFPCodeSmoke -Condition ($designHistoryText -match 'SecondBeforeText') -Message 'the two-file undo slot the mutation removes is missing'
    Write-Output 'Smoke designer: the two-file undo slot is present.'

    Assert-TyFPCodeSmoke -Condition ($designTransactionText -match 'CommitEdit') -Message 'the Ruling 123 one-edit commit is missing'
    Write-Output 'Smoke designer: the one-edit atomic commit is present.'

    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignEventButton') -Message 'the event header button is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignRenameButton') -Message 'the rename header button is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignerCreateEvent') -Message 'the create-event wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignerRenameComponent') -Message 'the rename wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'DesignerStructureText') -Message 'the structure text wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($designMainFormText -match 'RenderUnresolved') -Message 'the unresolved rendering is missing'
    Write-Output 'Smoke designer: the events, rename, structure and unresolved wiring are present.'

    $designerSelfTestText = $designerSelfTest.Text
    Assert-TyFPCodeSmoke -Condition ($designerSelfTestText -match 'DESIGNERHOST-EVENT assign=MATCH') -Message "the designer host self-test names no event assign match: $designerSelfTestText"
    Write-Output 'Smoke designer: the host self-test proves assign plus reload round-trip.'

    $designCatalogText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.catalog.pas')
    Assert-TyFPCodeSmoke -Condition ($designCatalogText -match 'TATButton') -Message 'the palette catalog names no button class'
    Write-Output 'Smoke designer: the palette catalog source is present.'

    $designProfileText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.profile.pas')
    Assert-TyFPCodeSmoke -Condition ($designProfileText -match 'm19profile/v1') -Message 'the Ruling 126 fingerprint prefix is missing'
    Assert-TyFPCodeSmoke -Condition ($designProfileText -match 'SortedPairs') -Message 'the ordered fingerprint rendering the mutation removes is missing'
    Write-Output 'Smoke ecosystem: the ordered fingerprint fields are present.'

    $designPackageSetText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.packageset.pas')
    Assert-TyFPCodeSmoke -Condition ($designPackageSetText -match 'IsDesignTime') -Message 'the runtime exclusion the mutation removes is missing'
    Write-Output 'Smoke ecosystem: the runtime/design-time split is present.'

    $designProfilesText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/design/tyfpcode.design.profiles.pas')
    Assert-TyFPCodeSmoke -Condition ($designProfilesText -match 'generation-') -Message 'the Ruling 127 side-by-side generation directory is missing'
    Assert-TyFPCodeSmoke -Condition ($designProfilesText -match 'FActive') -Message 'the Ruling 128 failed-health hold is missing'
    Write-Output 'Smoke ecosystem: side-by-side generation with failed health never activating is present.'

    Assert-TyFPCodeSmoke -Condition ($designClientText -match 'ActivateGeneration') -Message 'the activation health pre-send check the mutation removes is missing'
    Write-Output 'Smoke ecosystem: the activation health gate is present.'

    $designSafeViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.designerview.pas')
    Assert-TyFPCodeSmoke -Condition ($designSafeViewText -match 'Minimal profile') -Message 'the safe-mode minimal key line is missing'
    Assert-TyFPCodeSmoke -Condition ($designSafeViewText -match 'Log: %s') -Message 'the safe-mode log-path line the mutation removes is missing'
    Write-Output 'Smoke ecosystem: safe-mode diagnostics with log paths are present.'

    $packageHealthText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/core/tyfpcode.core.packagehealth.pas')
    Assert-TyFPCodeSmoke -Condition ($packageHealthText -match 'GenerationRow') -Message 'the per-generation health row is missing'
    Assert-TyFPCodeSmoke -Condition ($packageHealthText -match 'TryRemovePackage') -Message 'the active-package removal refusal is missing'
    Assert-TyFPCodeSmoke -Condition ($packageHealthText -match 'DevelopmentProfileSelftests') -Message 'the development profile proof is missing'
    Write-Output 'Smoke ecosystem: per-generation health rows with active-package refusal are present.'

    $projectGenerationsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.projectview.pas')
    Assert-TyFPCodeSmoke -Condition ($projectGenerationsText -match 'Designer generations') -Message 'the Package Explorer generation section is missing'
    Write-Output 'Smoke ecosystem: the Package Explorer generation section is present.'

    $debugAdapterPath = Join-Path $repoRoot 'build/bin/tyfpcode-debugadapter.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $debugAdapterPath -PathType Leaf) -Message "the debug adapter binary is missing: $debugAdapterPath"
    Write-Output 'Smoke build: the debug adapter binary is present.'

    $debugAdapterSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $debugAdapterPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($debugAdapterSelfTest.ExitCode -eq 0) -Message "the debug adapter self-test exited with code $($debugAdapterSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($debugAdapterSelfTest.Text -match 'tyfpcode-debug 1') -Message "the debug adapter names no protocol line: $($debugAdapterSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($debugAdapterSelfTest.Text -match 'stub backend linked') -Message "the debug adapter names no stub backend: $($debugAdapterSelfTest.Text)"
    Write-Output 'Smoke debug: the adapter self-test names its protocol with the stub backend.'

    $debugLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        $codeWithoutStrings = $productText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'tyfpcode\.debugadapter\.engine|FpDebug|GDBMI|DbgInfo') {
            $debugLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($debugLeaks.Count -eq 0) -Message ("Debugger backend units must stay inside worker/: " + ($debugLeaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names a debugger backend.'

    $debugApplicationText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/tyfpcode.lpi')
    Assert-TyFPCodeSmoke -Condition ($debugApplicationText -match '\.\./src/debug') -Message 'the application project does not see src/debug'
    Assert-TyFPCodeSmoke -Condition ($debugApplicationText -notmatch '\.\./worker') -Message 'the application project must never see worker/'
    Write-Output 'Smoke boundary: the application sees src/debug and never worker/.'

    $debugProtocolText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/debug/tyfpcode.debug.protocol.pas')
    Assert-TyFPCodeSmoke -Condition ($debugProtocolText -match 'TyDebugFrameInlineLimit = 4096') -Message 'the Ruling 130 inline limit is missing'
    Assert-TyFPCodeSmoke -Condition ($debugProtocolText -match 'stale StopEpoch') -Message 'the Stop Epoch stale check the mutation removes is missing'
    Write-Output 'Smoke debug: the protocol locks the 4096-byte inline limit and the epoch stale check.'

    $debugSessionText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/debug/tyfpcode.debug.session.pas')
    Assert-TyFPCodeSmoke -Condition ($debugSessionText -match 'Inc\(FStopEpoch\)') -Message 'the Stop Epoch bump the mutation removes is missing'
    Write-Output 'Smoke debug: the session Stop Epoch bump is present.'

    $debugBreakpointText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/debug/tyfpcode.debug.breakpoints.pas')
    Assert-TyFPCodeSmoke -Condition ($debugBreakpointText -match 'IndexOfBinding') -Message 'the two-session binding split the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($debugBreakpointText -match 'BreakpointId') -Message 'the breakpoint identity half of the binding split is missing'
    Assert-TyFPCodeSmoke -Condition ($debugBreakpointText -match 'SessionId') -Message 'the session identity half of the binding split is missing'
    Write-Output 'Smoke debug: the per-session breakpoint binding split is present.'

    $debugMapText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/debug/tyfpcode.debug.sourcemap.pas')
    Assert-TyFPCodeSmoke -Condition ($debugMapText -match 'dsmChanged') -Message 'the changed marking the mutation removes is missing'
    Write-Output 'Smoke debug: the changed-source marking is present.'

    $debugAdapterText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/debug/tyfpcode.debug.adapter.pas')
    Assert-TyFPCodeSmoke -Condition ($debugAdapterText -match 'before send') -Message 'the capability pre-send check the mutation removes is missing'
    Write-Output 'Smoke debug: the capability pre-send check is present.'

    $debugHealthText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/debug/tyfpcode.debug.health.pas')
    Assert-TyFPCodeSmoke -Condition ($debugHealthText -match 'verify-symbols') -Message 'the symbol verification step the mutation removes is missing'
    Write-Output 'Smoke debug: the launch symbol verification is present.'

    $debugViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.debugview.pas')
    Assert-TyFPCodeSmoke -Condition ($debugViewText -match 'stale StopEpoch') -Message 'the view epoch guard the mutation removes is missing'
    Write-Output 'Smoke debug: the view epoch guard is present.'

    Assert-TyFPCodeSmoke -Condition ($debugHealthText -match 'no global debugger|no debugger object' -or $debugSessionText -match 'TTyDebugSessionManager') -Message 'the Ruling 129 session manager is missing'
    Write-Output 'Smoke debug: the session manager owns selection with no global debugger.'

    $debugMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($debugMainFormText -match 'DebugNoteStopped') -Message 'the stopped wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($debugMainFormText -match 'DebugTryAcceptResult') -Message 'the late-result guard wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($debugMainFormText -match 'DebugEvaluate') -Message 'the evaluation refusal wiring is missing'
    Write-Output 'Smoke debug: the stopped, late-result and evaluation wiring are present.'

    foreach ($debugSuite in @(
        'TDebugProtocolTests',
        'TDebugBreakpointsTests',
        'TDebugSessionTests',
        'TDebugSourceMapTests',
        'TDebugAdapterTests',
        'TDebugHealthTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($debugSuite)) -Message "the debug corpus never ran: $debugSuite"
    }
    Write-Output 'Smoke debug: every suite from test_debugprotocol through test_debughealth ran.'

    foreach ($debugCase in @(
        'RequestRoundTripsWithEpochIdentity',
        'StaleEpochRefusesByName',
        'UnknownVerbRefusesNamingTheVerb',
        'LargePayloadRequiresFileReference',
        'PersistentDefinitionSurvivesBinding',
        'OneBreakpointBindsDifferentlyInTwoSessions',
        'EphemeralRunToCursorLeavesNoPersistentEntry',
        'UnsupportedBindingNamesTheCapability',
        'WatchDefinitionsPersistWhileValuesStayOut',
        'StopBumpsEpochAndRetiresOldHandles',
        'LateResultFromPriorEpochDiscards',
        'AdapterCrashKeepsEventsWithFateNamed',
        'SecondSessionNeverRepaintsFirst',
        'IdenticalHashMapsExactly',
        'ChangedSourceMarksVisibly',
        'UnreliableSourceOpensTheSnapshot',
        'BreakpointAfterChangeStaysPending',
        'UnsupportedCapabilityRefusesBeforeSend',
        'StaleEpochAnswerDiscards',
        'AdapterCrashSurfacesFate',
        'MissingSymbolsRefuseNamingTheRepair',
        'IncompatibleAdapterRefusesNamingTheLimitation',
        'HealthyAdapterSelectsByHealth',
        'DebugStopRendersLocationPlusStackPlusLocals',
        'DebugLateEpochNeverRepaints',
        'DebugConsoleEvaluationWithCallsRefuses')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($debugCase)) -Message "the debug corpus never ran: $debugCase"
    }
    Write-Output 'Smoke debug: the protocol, registry, epoch, mapping, adapter, health and projection corpora all ran.'

    $testAdapterPath = Join-Path $repoRoot 'build/bin/tyfpcode-testadapter.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $testAdapterPath -PathType Leaf) -Message "the test adapter binary is missing: $testAdapterPath"
    Write-Output 'Smoke build: the test adapter binary is present.'

    $testAdapterSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $testAdapterPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($testAdapterSelfTest.ExitCode -eq 0) -Message "the test adapter self-test exited with code $($testAdapterSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($testAdapterSelfTest.Text -match 'tyfpcode-test 1') -Message "the test adapter names no protocol line: $($testAdapterSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($testAdapterSelfTest.Text -match 'stub provider linked') -Message "the test adapter names no stub provider: $($testAdapterSelfTest.Text)"
    Write-Output 'Smoke test: the adapter self-test names its protocol with the stub provider.'

    $testProviderLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        $codeWithoutStrings = $productText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'tyfpcode\.testadapter\.engine|TyTestBridge|FPCUnit.*Provider|TTestCase.*Provider') {
            $testProviderLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($testProviderLeaks.Count -eq 0) -Message ("Test provider units must stay inside worker/: " + ($testProviderLeaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names a test provider.'

    $testApplicationText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/tyfpcode.lpi')
    Assert-TyFPCodeSmoke -Condition ($testApplicationText -match '\.\./src/test') -Message 'the application project does not see src/test'
    Assert-TyFPCodeSmoke -Condition ($testApplicationText -notmatch '\.\./worker') -Message 'the application project must never see worker/'
    Write-Output 'Smoke boundary: the application sees src/test and never worker/.'

    $testCatalogText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.catalog.pas')
    Assert-TyFPCodeSmoke -Condition ($testCatalogText -match 'has no variant and was refused') -Message 'the Ruling 132 variant isolation the mutation removes is missing'
    Write-Output 'Smoke test: the catalog owns identity with variant isolation.'

    $testDiscoveryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.discovery.pas')
    Assert-TyFPCodeSmoke -Condition ($testDiscoveryText -match 'Provisional := True') -Message 'the Ruling 133 provisional proposal the mutation removes is missing'
    Write-Output 'Smoke test: static discovery only proposes provisional entries.'

    $testAdapterText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.adapter.pas')
    Assert-TyFPCodeSmoke -Condition ($testAdapterText -match 'before send') -Message 'the Ruling 134 process-seam pre-send check the mutation removes is missing'
    Write-Output 'Smoke test: the adapter stays behind the process seam.'

    $testRunText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.run.pas')
    Assert-TyFPCodeSmoke -Condition ($testRunText -match 'trsCancelled') -Message 'the run cancellation state the mutation removes is missing'
    Write-Output 'Smoke test: the run keeps cancellation with retained partials.'

    $testViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.testview.pas')
    Assert-TyFPCodeSmoke -Condition ($testViewText -match 'stale') -Message 'the explorer stale marking the mutation removes is missing'
    Write-Output 'Smoke test: the explorer marks stale without erasing history.'

    $testDebugLinkText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.debuglink.pas')
    Assert-TyFPCodeSmoke -Condition ($testDebugLinkText -match 'only the suite scope is selectable') -Message 'the honest debug-scope text the mutation removes is missing'
    Write-Output 'Smoke test: the debug link states its honest scope.'

    $testHistoryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.history.pas')
    Assert-TyFPCodeSmoke -Condition ($testHistoryText -match 'IsProvenStable') -Message 'the flaky-evidence check the mutation removes is missing'
    Write-Output 'Smoke test: one pass after retry never proves stable.'

    $testCoverageText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/test/tyfpcode.test.coverage.pas')
    Assert-TyFPCodeSmoke -Condition ($testCoverageText -match 'without merging') -Message 'the cross-context merge refusal the mutation removes is missing'
    Write-Output 'Smoke test: coverage refuses cross-context merge.'

    $testMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($testMainFormText -match 'TestNoteRun') -Message 'the test run wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($testMainFormText -match 'TestApplyFilter') -Message 'the test filter wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($testMainFormText -match 'TestNoteSourceChanged') -Message 'the stale-mark wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($testMainFormText -match 'TestDebugLink') -Message 'the debug-link wiring is missing'
    Write-Output 'Smoke test: the run, filter, stale and debug-link wiring are present.'

    foreach ($testSuite in @(
        'TTestCatalogTests',
        'TTestDiscoveryTests',
        'TTestAdapterTests',
        'TTestRunTests',
        'TTestDebugLinkTests',
        'TTestHistoryTests',
        'TTestCoverageTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($testSuite)) -Message "the test corpus never ran: $testSuite"
    }
    Write-Output 'Smoke test: every suite from test_testcatalog through test_testcoverage ran.'

    foreach ($testCase in @(
        'SameTestUnderTwoContextsKeepsTwoVariants',
        'ResultOnOneVariantNeverTouchesTheOther',
        'StableIdLookupFindsByName',
        'UnknownIdRefusesByName',
        'StaticProposesProvisionalWithNoResult',
        'RuntimeConfirmMarksConfirmed',
        'StaleEntriesAreRemoved',
        'RenamedMethodCorrectsIdentity',
        'ListParsesToCatalogEntries',
        'SelectedRunReturnsOnlySelectedStates',
        'CrashKeepsCompletedResults',
        'CancelRetainsCompletedPlusPartial',
        'FailedOnlyRerunSelectsFailures',
        'TimeoutMarksTimeoutWithoutLosingPriorPasses',
        'TestRunRendersGroupedResults',
        'TestFilterNarrowsByState',
        'TestStaleMarksAfterEdit',
        'TestDebugLinkKeepsRunningTestWhileStopped',
        'LinkKeepsTestWhileStopped',
        'LargerScopeStatesActualScope',
        'DebugIntentCarriesTestPlusArtifactPlusScope',
        'DebugProfileCarriesArtifactAndSelection',
        'UnlinkClearsLink',
        'HistoryAccumulatesWithoutErasing',
        'OnePassAfterRetryNeverProvesStable',
        'StableHistoryProvesStable',
        'CoverageBindsToItsRun',
        'CrossContextMergeRefuses',
        'SameContextMergeCopies')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($testCase)) -Message "the test corpus never ran: $testCase"
    }
    Write-Output 'Smoke test: the catalog, discovery, adapter, run, explorer, debug-link, history and coverage corpora all ran.'

    $diagCollectorPath = Join-Path $repoRoot 'build/bin/tyfpcode-diagcollector.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $diagCollectorPath -PathType Leaf) -Message "the diagnostics collector binary is missing: $diagCollectorPath"
    Write-Output 'Smoke build: the diagnostics collector binary is present.'

    $diagCollectorSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $diagCollectorPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($diagCollectorSelfTest.ExitCode -eq 0) -Message "the diagnostics collector self-test exited with code $($diagCollectorSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($diagCollectorSelfTest.Text -match 'tyfpcode-diag 1') -Message "the diagnostics collector names no protocol line: $($diagCollectorSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($diagCollectorSelfTest.Text -match 'sampling stub linked') -Message "the diagnostics collector names no sampling stub: $($diagCollectorSelfTest.Text)"
    Write-Output 'Smoke diag: the collector self-test names its protocol with the sampling stub.'

    $diagProviderLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        $codeWithoutStrings = $productText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'tyfpcode\.diagcollector\.engine|TTyDiagCollectorEngine') {
            $diagProviderLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($diagProviderLeaks.Count -eq 0) -Message ("Diagnostics provider units must stay inside worker/: " + ($diagProviderLeaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names a diagnostics provider.'

    $diagApplicationText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/tyfpcode.lpi')
    Assert-TyFPCodeSmoke -Condition ($diagApplicationText -match '\.\./src/diag') -Message 'the application project does not see src/diag'
    Assert-TyFPCodeSmoke -Condition ($diagApplicationText -notmatch '\.\./worker') -Message 'the application project must never see worker/'
    Write-Output 'Smoke boundary: the application sees src/diag and never worker/.'

    $diagSessionText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/diag/tyfpcode.diag.session.pas')
    Assert-TyFPCodeSmoke -Condition ($diagSessionText -match 'StopCollection') -Message 'the Ruling 135 stop distinction is missing'
    Assert-TyFPCodeSmoke -Condition ($diagSessionText -match 'TerminateProgram') -Message 'the Ruling 135 terminate distinction is missing'
    Assert-TyFPCodeSmoke -Condition ($diagSessionText -match 'TargetAlive') -Message 'the attach-target liveness the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagSessionText -match 'CollectorFinalized') -Message 'the collector-finalized separation the mutation removes is missing'
    Write-Output 'Smoke diag: the session keeps stop versus terminate with attach liveness and collector separation.'

    $diagCollectorUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/diag/tyfpcode.diag.collector.pas')
    Assert-TyFPCodeSmoke -Condition ($diagCollectorUnitText -match 'FMaxBytes') -Message 'the Ruling 137 byte bound the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagCollectorUnitText -match 'FMaxEvents') -Message 'the Ruling 137 event bound is missing'
    Assert-TyFPCodeSmoke -Condition ($diagCollectorUnitText -match 'DroppedBytes') -Message 'the bounded-drop count is missing'
    Assert-TyFPCodeSmoke -Condition ($diagCollectorUnitText -match 'ITyProcessFactory') -Message 'the collector process seam is missing'
    Write-Output 'Smoke diag: the collector seam carries bounded bytes plus events with drop counts.'

    $diagHeapText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/diag/tyfpcode.diag.heaptrc.pas')
    Assert-TyFPCodeSmoke -Condition ($diagHeapText -match 'ClaimsObjectGraph') -Message 'the Ruling 136 meaning check the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagHeapText -match 'leak-report') -Message 'the leak measurement class is missing'
    Assert-TyFPCodeSmoke -Condition ($diagHeapText -match 'GrowthBytes') -Message 'the growth separation is missing'
    Write-Output 'Smoke diag: HeapTrc keeps growth apart from leaks with its own class.'

    $diagSymbolText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/diag/tyfpcode.diag.symbol.pas')
    Assert-TyFPCodeSmoke -Condition ($diagSymbolText -match 'dlsExact') -Message 'the exact state the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagSymbolText -match 'dlsSourceChanged') -Message 'the changed-source marking is missing'
    Write-Output 'Smoke diag: symbol mapping keeps exact versus changed with snapshots.'

    $diagImportText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/diag/tyfpcode.diag.import.pas')
    Assert-TyFPCodeSmoke -Condition ($diagImportText -match 'gprof') -Message 'the gprof provenance is missing'
    Assert-TyFPCodeSmoke -Condition ($diagImportText -match 'callgrind') -Message 'the callgrind family separation is missing'
    Assert-TyFPCodeSmoke -Condition ($diagImportText -match 'crash') -Message 'the crash import is missing'
    Write-Output 'Smoke diag: gprof plus callgrind plus crash imports keep provenance.'

    $diagViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.diagview.pas')
    Assert-TyFPCodeSmoke -Condition ($diagViewText -match 'Loss:') -Message 'the loss row the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagViewText -match 'CollectorLog') -Message 'the collector channel separation is missing'
    Assert-TyFPCodeSmoke -Condition ($diagViewText -match 'ProgramOutput') -Message 'the program channel separation is missing'
    Assert-TyFPCodeSmoke -Condition ($diagViewText -match 'AnalysisLog') -Message 'the analysis channel separation is missing'
    Write-Output 'Smoke diag: the view keeps loss visible with three separate channels.'

    $diagArtifactText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/diag/tyfpcode.diag.artifact.pas')
    Assert-TyFPCodeSmoke -Condition ($diagArtifactText -match 'metric mismatch') -Message 'the comparison guard the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($diagArtifactText -match 'redacted') -Message 'the bundle redaction is missing'
    Assert-TyFPCodeSmoke -Condition ($diagArtifactText -match 'noise warns') -Message 'the noise warning is missing'
    Write-Output 'Smoke diag: the artifact bundle redacts with guarded noisy comparison.'

    $diagMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($diagMainFormText -match 'DiagRenderSummary') -Message 'the summary wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($diagMainFormText -match 'DiagRenderLeak') -Message 'the leak wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($diagMainFormText -match 'DiagNoteCollectorLog') -Message 'the collector channel wiring is missing'
    Write-Output 'Smoke diag: the summary, leak and channel wiring are present.'

    foreach ($diagSuite in @(
        'TDiagSessionTests',
        'TDiagProfileTests',
        'TDiagCollectorTests',
        'TDiagHeapTrcTests',
        'TDiagSymbolTests',
        'TDiagImportTests',
        'TDiagArtifactTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($diagSuite)) -Message "the diagnostics corpus never ran: $diagSuite"
    }
    Write-Output 'Smoke diag: every suite from test_diagsession through test_diagartifact ran.'

    foreach ($diagCase in @(
        'LaunchReachesCompletedWithEventsKept',
        'AttachStopKeepsTargetAlive',
        'CollectorCrashKeepsPartialData',
        'TargetExitNeverImpliesCollectorSuccess',
        'OverlayDerivesWithoutTouchingProject',
        'MissingToolRefusesNamingRequirement',
        'HealthyCollectorSelectsByHealth',
        'BoundedStorageDropsWithCountsKept',
        'PausePlusResumeKeepsMarks',
        'CrashKeepsFinalizedPartials',
        'LeakGroupsMergeEqualStacks',
        'InvalidFreeMapsToSourceSpan',
        'UnfreedBlocksNeverClaimObjectGraph',
        'IdenticalHashMapsExactly',
        'ChangedSourceMarksWithSnapshot',
        'GprofKeepsProvenanceWithoutThreads',
        'CrashKeepsStacksWithModules',
        'DiagSummaryRendersFunctionsPlusHotPath',
        'DiagLeakRendersGroupPlusSourceSpan',
        'DiagLostEventsRenderVisibly',
        'ExportKeepsNativeWithInventoryPlusRedaction',
        'IncompatibleMetricsRefuseNamingMismatch',
        'NoisyComparisonWarnsWithoutAsserting')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($diagCase)) -Message "the diagnostics corpus never ran: $diagCase"
    }
    Write-Output 'Smoke diag: the session, profile, collector, heaptrc, symbol, projection and artifact corpora all ran.'

    $extDemoPath = Join-Path $repoRoot 'build/bin/tyfpcode-extdemo.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $extDemoPath -PathType Leaf) -Message "the extension demo binary is missing: $extDemoPath"
    Write-Output 'Smoke build: the extension demo binary is present.'

    $extDemoSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $extDemoPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($extDemoSelfTest.ExitCode -eq 0) -Message "the extension demo self-test exited with code $($extDemoSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($extDemoSelfTest.Text -match 'tyfpcode-ext 1') -Message "the extension demo names no protocol line: $($extDemoSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($extDemoSelfTest.Text -match 'demo linked') -Message "the extension demo names no demo: $($extDemoSelfTest.Text)"
    Write-Output 'Smoke ext: the demo self-test names its protocol with the demo.'

    $extBackendLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        $codeWithoutStrings = $productText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'tyfpcode\.extdemo\.engine|TTyExtDemoEngine') {
            $extBackendLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($extBackendLeaks.Count -eq 0) -Message ("Extension backend units must stay inside worker/: " + ($extBackendLeaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names an extension backend.'

    $extApplicationText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/tyfpcode.lpi')
    Assert-TyFPCodeSmoke -Condition ($extApplicationText -match '\.\./src/ext') -Message 'the application project does not see src/ext'
    Assert-TyFPCodeSmoke -Condition ($extApplicationText -notmatch '\.\./worker') -Message 'the application project must never see worker/'
    Write-Output 'Smoke boundary: the application sees src/ext and never worker/.'

    $extManifestText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.manifest.pas')
    Assert-TyFPCodeSmoke -Condition ($extManifestText -match 'unconditional startup') -Message 'the Ruling 138 startup refusal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($extManifestText -match 'protocol range') -Message 'the protocol range check is missing'
    Write-Output 'Smoke ext: the manifest refuses startup and checks ranges.'

    $extProtocolText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.protocol.pas')
    Assert-TyFPCodeSmoke -Condition ($extProtocolText -match 'stale session') -Message 'the Ruling 140 stale discard the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($extProtocolText -match 'protocol major') -Message 'the major negotiation is missing'
    Assert-TyFPCodeSmoke -Condition ($extProtocolText -match 'lease:') -Message 'the lease grant is missing'
    Write-Output 'Smoke ext: the protocol negotiates majors with leases and discards stale.'

    $extHostText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.host.pas')
    Assert-TyFPCodeSmoke -Condition ($extHostText -match 'exsQuarantined') -Message 'the quarantine bound the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($extHostText -match 'ITyProcessFactory') -Message 'the Ruling 139 process seam is missing'
    Assert-TyFPCodeSmoke -Condition ($extHostText -match 'DocumentsTouched') -Message 'the document-safety proof is missing'
    Write-Output 'Smoke ext: the host quarantines with the process seam and clean documents.'

    $extCommandText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.command.pas')
    Assert-TyFPCodeSmoke -Condition ($extCommandText -match 'deadline') -Message 'the async deadline the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($extCommandText -match 'unavailable') -Message 'the unavailable report is missing'
    Write-Output 'Smoke ext: commands route async with deadlines and unavailable reports.'

    $extSettingsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.settings.pas')
    Assert-TyFPCodeSmoke -Condition ($extSettingsText -match 'secret') -Message 'the secret refusal the mutation removes is missing'
    Write-Output 'Smoke ext: settings refuse secrets by name.'

    $extProviderText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.provider.pas')
    Assert-TyFPCodeSmoke -Condition ($extProviderText -match 'generation') -Message 'the lease generation routing is missing'
    Assert-TyFPCodeSmoke -Condition ($extProviderText -match 'discarded') -Message 'the old-generation discard is missing'
    Write-Output 'Smoke ext: providers route by lease generation with discards.'

    $extViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.extview.pas')
    Assert-TyFPCodeSmoke -Condition ($extViewText -match 'Unavailable:') -Message 'the unavailable placeholder the mutation removes is missing'
    Write-Output 'Smoke ext: the view keeps the unavailable placeholder visible.'

    $extTrustText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.trust.pas')
    Assert-TyFPCodeSmoke -Condition ($extTrustText -match 'generation mismatch') -Message 'the update guard the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($extTrustText -match 'health check') -Message 'the rollback health check is missing'
    Write-Output 'Smoke ext: trust keeps provenance with guarded rollback.'

    $extMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($extMainFormText -match 'ExtRenderList') -Message 'the list wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($extMainFormText -match 'ExtRenderRemote') -Message 'the remote wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($extMainFormText -match 'ExtRenderUnavailable') -Message 'the unavailable wiring is missing'
    Write-Output 'Smoke ext: the list, remote and unavailable wiring are present.'

    foreach ($extSuite in @(
        'TExtManifestTests',
        'TExtProtocolTests',
        'TExtHostTests',
        'TExtCommandTests',
        'TExtSettingsTests',
        'TExtProviderTests',
        'TExtTrustTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($extSuite)) -Message "the extension corpus never ran: $extSuite"
    }
    Write-Output 'Smoke ext: every suite from test_extmanifest through test_exttrust ran.'

    foreach ($extCase in @(
        'ValidManifestValidatesWithNamespacedCommands',
        'UnconditionalStartupRefusesByName',
        'IncompatibleProtocolRangeRefusesNamingRange',
        'MatchingMajorsNegotiateWithLease',
        'MismatchedMajorsRefuseNamingMajor',
        'StaleSessionAnswersDiscard',
        'LazyActivationFiresOnlyOnItsCommand',
        'CrashQuarantinesAfterBoundedRestarts',
        'DisableStopsRouting',
        'RegisteredCommandInvokesAndRoutes',
        'UnknownCommandRefusesByName',
        'CrashedExtensionReportsUnavailable',
        'DefaultsApplyUnderNamespacedKeys',
        'MistypedValuesRefuseNamingKey',
        'SecretEntriesRefuseWithSecretNamed',
        'RegistrationRoutesByLeaseGeneration',
        'OldGenerationAnswersDiscard',
        'ExtListRendersPhase',
        'ExtRemoteRendersTextPlusCommand',
        'ExtCrashedRendersUnavailable',
        'ProvenanceKeepsHashesWithLicenses',
        'FailedUpdatesKeepOldRouting',
        'IncompatibleGenerationsRefuseNamingMismatch')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($extCase)) -Message "the extension corpus never ran: $extCase"
    }
    Write-Output 'Smoke ext: the manifest, protocol, host, command, settings, projection, provider and trust corpora all ran.'

    $sdkBackendLeaks = @()
    foreach ($productFile in (Get-ChildItem -Path (Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'app') -Recurse -Filter '*.pas' -File)) {
        $productText = Get-Content -Raw -LiteralPath $productFile.FullName
        $codeWithoutStrings = $productText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'tyfpcode\.extdemo\.engine|TTyExtDemoEngine') {
            $sdkBackendLeaks += $productFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($sdkBackendLeaks.Count -eq 0) -Message ("Extension backend units must stay inside worker/: " + ($sdkBackendLeaks -join ', '))
    Write-Output 'Smoke boundary: no unit under src/ or app/ names an extension backend.'

    Assert-TyFPCodeSmoke -Condition ($extApplicationText -match '\.\./src/ext') -Message 'the application project does not see src/ext'
    Assert-TyFPCodeSmoke -Condition ($extApplicationText -notmatch '\.\./worker') -Message 'the application project must never see worker/'
    Write-Output 'Smoke boundary: the application sees src/ext and never worker/.'

    $sdkWorkerPrograms = @(Get-ChildItem -Path (Join-Path $repoRoot 'worker') -Filter '*sdk*' -File)
    Assert-TyFPCodeSmoke -Condition ($sdkWorkerPrograms.Count -eq 0) -Message ("no new worker program belongs in this row: " + (($sdkWorkerPrograms | ForEach-Object { $_.Name }) -join ', '))
    Write-Output 'Smoke boundary: the demo stays the only extension program with no new worker.'

    $sdkTemplateText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.sdktemplate.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkTemplateText -match 'rolled back') -Message 'the Ruling 141 rollback the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkTemplateText -match 'PlanCount') -Message 'the Ruling 141 staged plan is missing'
    Write-Output 'Smoke sdk: the template stages a plan with rollback.'

    $sdkBindingsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.bindings.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkBindingsText -match 'HELLO') -Message 'the Ruling 142 hello line the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkBindingsText -match 'LEASE') -Message 'the Ruling 142 lease line the mutation removes is missing'
    Write-Output 'Smoke sdk: bindings emit generated text with hello plus lease.'

    $sdkDevProfileText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.devprofile.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkDevProfileText -match 'escapes and was refused') -Message 'the Ruling 143 escape refusal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkDevProfileText -match 'IsWithin') -Message 'the Ruling 143 path-root isolation is missing'
    Write-Output 'Smoke sdk: the dev profile isolates by path root with escape refusal.'

    $sdkSelfHostText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.selfhost.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkSelfHostText -match 'is not positive and was refused') -Message 'the pid refusal the mutation removes is missing'
    Write-Output 'Smoke sdk: self-host descriptors refuse empty demo plus non-positive pid.'

    $sdkInspectorText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.inspector.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkInspectorText -match '\*\*\*') -Message 'the redaction the mutation removes is missing'
    Write-Output 'Smoke sdk: the inspector redacts secrets visibly.'

    $sdkMockText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.mockbroker.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkMockText -match 'HELLO-ACK') -Message 'the deterministic mock hello is missing'
    Write-Output 'Smoke sdk: the mock broker answers deterministically.'

    $sdkContractText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ext/tyfpcode.ext.contract.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkContractText -match 'downgrade') -Message 'the contract downgrade check is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkContractText -match 'warnings only') -Message 'the contract warn-instead-of-proving verdict is missing'
    Write-Output 'Smoke sdk: the contract warns instead of proving.'

    $sdkViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.extsdkview.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkViewText -match 'SDK scaffold') -Message 'the scaffold projection is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkViewText -match 'SDK bindings') -Message 'the bindings preview projection is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkViewText -match 'SDK trace') -Message 'the redacted trace projection is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkViewText -match 'SDK contract') -Message 'the contract verdict projection is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkViewText -match '\*\*\*') -Message 'the view redaction the mutation removes is missing'
    Write-Output 'Smoke sdk: the workbench projections reuse the output host with redaction.'

    $sdkMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($sdkMainFormText -match 'SdkRenderScaffold') -Message 'the scaffold wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkMainFormText -match 'SdkRenderBindings') -Message 'the bindings wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkMainFormText -match 'SdkRenderDevRoots') -Message 'the dev-roots wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkMainFormText -match 'SdkRenderTrace') -Message 'the trace wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($sdkMainFormText -match 'SdkRenderContract') -Message 'the contract wiring is missing'
    Write-Output 'Smoke sdk: the scaffold, bindings, dev-roots, trace and contract wiring are present.'

    foreach ($sdkSuite in @(
        'TExtSdkTemplateTests',
        'TExtBindingsTests',
        'TExtDevProfileTests',
        'TExtSelfHostTests',
        'TExtInspectorTests',
        'TExtMockBrokerTests',
        'TExtContractTests',
        'TMainFormViewsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($sdkSuite)) -Message "the sdk corpus never ran: $sdkSuite"
    }
    Write-Output 'Smoke sdk: every suite from test_extsdktemplate through test_extcontract ran.'

    foreach ($sdkCase in @(
        'ScaffoldStagesThreeFilesWithNamespacedUnit',
        'CommitWritesStagedFiles',
        'LateFailureRollsBackToIdenticalBytes',
        'GeneratedTextNamesUnitPlusHelloPlusLeasePlusCommand',
        'DeterministicRerunIsByteIdentical',
        'RootsStayUnderTheDevRoot',
        'EscapeRefusesByName',
        'NormalProfileStaysUntouched',
        'LaunchDescriptorCarriesDemoPlusProfilePlusSession',
        'AttachDescriptorCarriesPid',
        'InvalidDescriptorsRefuseByName',
        'TraceRecordsHelloPlusLease',
        'SessionFilterNarrows',
        'SecretsRedactVisibly',
        'MockAnswersDeterministically',
        'ContractPassesOnTheMockWithEveryCheckNamed',
        'DowngradeRefusalNamesTheMajor',
        'SdkScaffoldRendersPlanRows',
        'SdkBindingsRenderUnitPreview',
        'SdkDevRootsRenderUnderRoot',
        'SdkTraceRendersRedacted',
        'SdkContractRendersVerdicts')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($sdkCase)) -Message "the sdk corpus never ran: $sdkCase"
    }
    Write-Output 'Smoke sdk: the template, bindings, devprofile, selfhost, inspector, mock, contract and projection corpora all ran.'

    $cliPath = Join-Path $repoRoot 'build/bin/tyfpcode-cli.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $cliPath -PathType Leaf) -Message "the cli binary is missing: $cliPath"
    Write-Output 'Smoke build: the cli binary is present.'

    $cliSelfTest = Invoke-TyFPCodeDetachedProcess -FilePath $cliPath -WorkDirectory $smokeRoot -Arguments @('--selftest')
    Assert-TyFPCodeSmoke -Condition ($cliSelfTest.ExitCode -eq 0) -Message "the cli self-test exited with code $($cliSelfTest.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($cliSelfTest.Text -match 'tyfpcode-cli 1') -Message "the cli names no protocol line: $($cliSelfTest.Text)"
    Assert-TyFPCodeSmoke -Condition ($cliSelfTest.Text -match 'headless linked') -Message "the cli names no headless proof: $($cliSelfTest.Text)"
    Write-Output 'Smoke ops: the cli self-test names its protocol headlessly.'

    $cliDoctor = Invoke-TyFPCodeDetachedProcess -FilePath $cliPath -WorkDirectory $smokeRoot -Arguments @('doctor', '--json')
    Assert-TyFPCodeSmoke -Condition ($cliDoctor.ExitCode -eq 0) -Message "the cli doctor exited with code $($cliDoctor.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($cliDoctor.Text -match '"status":"ok"') -Message "the cli doctor names no json ok: $($cliDoctor.Text)"
    Write-Output 'Smoke ops: the cli doctor answers json headlessly.'

    $cliGates = Invoke-TyFPCodeDetachedProcess -FilePath $cliPath -WorkDirectory $smokeRoot -Arguments @('gates', '--json')
    Assert-TyFPCodeSmoke -Condition ($cliGates.ExitCode -eq 0) -Message "the cli gates exited with code $($cliGates.ExitCode)"
    Assert-TyFPCodeSmoke -Condition ($cliGates.Text -match '"v":1') -Message "the cli gates names no versioned envelope: $($cliGates.Text)"
    Assert-TyFPCodeSmoke -Condition ($cliGates.Text -match '"command":"gates"') -Message "the cli gates names no command: $($cliGates.Text)"
    Write-Output 'Smoke harden: the cli gates answers json headlessly.'

    $cliLeaks = @()
    foreach ($cliFile in (Get-ChildItem -Path (Join-Path $repoRoot 'worker') -Filter 'tyfpcode.cli.*' -File | Where-Object { $_.Extension -in @('.pas', '.lpr') })) {
        $cliText = Get-Content -Raw -LiteralPath $cliFile.FullName
        $codeWithoutStrings = $cliText -replace "'(''|[^'])*'", ''
        if ($codeWithoutStrings -match 'Forms|Controls|Graphics|Dialogs|ATSynEdit|tyControls|TTyForm|TATSynEdit') {
            $cliLeaks += $cliFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($cliLeaks.Count -eq 0) -Message ("CLI must stay headless with no GUI: " + ($cliLeaks -join ', '))
    Write-Output 'Smoke boundary: the cli links no GUI unit.'

    $opsApplicationText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/tyfpcode.lpi')
    Assert-TyFPCodeSmoke -Condition ($opsApplicationText -match '\.\./src/ops') -Message 'the application project does not see src/ops'
    Assert-TyFPCodeSmoke -Condition ($opsApplicationText -notmatch 'tyfpcode\.cli\.engine') -Message 'the application must never link the cli engine'
    Write-Output 'Smoke boundary: the application sees src/ops and never the cli engine.'

    $cliPrograms = @(Get-ChildItem -Path (Join-Path $repoRoot 'worker') -Filter 'tyfpcode.cli.*' -File)
    Assert-TyFPCodeSmoke -Condition ($cliPrograms.Count -eq 3) -Message ("the cli ships as exactly lpr plus lpi plus engine: " + ($cliPrograms.Count))
    Write-Output 'Smoke boundary: tyfpcode-cli is the one new worker program.'

    $opsAssetsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.assets.pas')
    Assert-TyFPCodeSmoke -Condition ($opsAssetsText -match 'health check') -Message 'the Ruling 144 health check the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsAssetsText -match 'mismatch') -Message 'the Ruling 144 generation mismatch is missing'
    Write-Output 'Smoke ops: assets stage plus verify plus atomic with rollback.'

    $opsToolchainsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.toolchains.pas')
    Assert-TyFPCodeSmoke -Condition ($opsToolchainsText -match 'repairable') -Message 'the repairable candidate the mutation removes is missing'
    Write-Output 'Smoke ops: toolchains keep side-by-side identities with repairable candidates.'

    $opsBrokerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.broker.pas')
    Assert-TyFPCodeSmoke -Condition ($opsBrokerText -match 'belongs to') -Message 'the Ruling 145 single-owner refusal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsBrokerText -match 'stale') -Message 'the stale expiry is missing'
    Assert-TyFPCodeSmoke -Condition ($opsBrokerText -match 'isolated mode') -Message 'the isolated start is missing'
    Write-Output 'Smoke ops: the broker routes one owner with stale expiry and isolated start.'

    $opsCliText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'worker/tyfpcode.cli.engine.pas')
    Assert-TyFPCodeSmoke -Condition ($opsCliText -match '\*\*\*') -Message 'the Ruling 146 redaction the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsCliText -match 'was refused') -Message 'the headless refusal is missing'
    Assert-TyFPCodeSmoke -Condition ($opsCliText -match '"v":1') -Message 'the versioned CLI JSON envelope is missing'
    Assert-TyFPCodeSmoke -Condition ($opsCliText -match 'no-interactive instead of waiting') -Message 'the non-interactive refusal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsCliText -match 'was cancelled') -Message 'the cancellation verdict is missing'
    Write-Output 'Smoke ops: the cli redacts secrets and refuses without dialogs.'

    $opsProfilesText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.profiles.pas')
    Assert-TyFPCodeSmoke -Condition ($opsProfilesText -match 'IsWithin') -Message 'the temporary isolation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsProfilesText -match 'migration') -Message 'the transactional migration is missing'
    Write-Output 'Smoke ops: profiles isolate temporary with transactional migration.'

    $opsSafetyText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.safety.pas')
    Assert-TyFPCodeSmoke -Condition ($opsSafetyText -match 'recovery snapshots kept') -Message 'the no-dirty-loss shutdown the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsSafetyText -match 'redacted bundle') -Message 'the redacted bundle is missing'
    Write-Output 'Smoke ops: safety keeps recovery on timeout with redacted bundles.'

    $opsViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.opsview.pas')
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations activation') -Message 'the activation projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations binding') -Message 'the binding projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations routing') -Message 'the routing projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations cli') -Message 'the cli projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations bundle') -Message 'the bundle projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations intent') -Message 'the intent projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations bootstrap') -Message 'the bootstrap projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations shutdown') -Message 'the shutdown projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Operations locale') -Message 'the locale projection is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match 'Fallback marker') -Message 'the fallback marker the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsViewText -match '\*\*\*') -Message 'the view redaction the mutation removes is missing'
    Write-Output 'Smoke ops: the workbench projections reuse the output host with redaction.'

    $opsMainFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderActivation') -Message 'the activation wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderBinding') -Message 'the binding wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderRouting') -Message 'the routing wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderCli') -Message 'the cli wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderBundle') -Message 'the bundle wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderIntent') -Message 'the intent wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderStages') -Message 'the stages wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderShutdown') -Message 'the shutdown wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderLocale') -Message 'the locale wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderGates') -Message 'the gates wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderBudgets') -Message 'the budgets wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'OpsRenderLicense') -Message 'the license wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($opsMainFormText -match 'FShutdownReport') -Message 'the close-path shutdown report is missing'
    Write-Output 'Smoke ops: the activation, binding, routing, cli, bundle, intent, stages, shutdown, locale, gates, budgets and license wiring are present.'

    $opsCmdlineText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.cmdline.pas')
    Assert-TyFPCodeSmoke -Condition ($opsCmdlineText -match 'conflicting switches') -Message 'the Ruling 147 conflict refusal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsCmdlineText -match "'--'") -Message 'the operand sealing is missing'
    Write-Output 'Smoke entry: the command line refuses conflicts and seals operands.'

    $opsBootstrapText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.bootstrap.pas')
    Assert-TyFPCodeSmoke -Condition ($opsBootstrapText -match 'incompatible state was not consumed') -Message 'the migration gate the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsBootstrapText -match 'stage editable ok') -Message 'the editable stage verdict is missing'
    Write-Output 'Smoke entry: the bootstrap stages to editable behind the migration gate.'

    $opsShutdownText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.shutdown.pas')
    Assert-TyFPCodeSmoke -Condition ($opsShutdownText -match 'snapshots kept first') -Message 'the persist-before-ask the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsShutdownText -match 'ownership held') -Message 'the timeout ownership hold is missing'
    Write-Output 'Smoke entry: the shutdown persists before asking and holds ownership on timeout.'

    $opsLocaleText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.locale.pas')
    Assert-TyFPCodeSmoke -Condition ($opsLocaleText -match 'en fallback') -Message 'the locale fallback the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsLocaleText -match 'needs a Workbench restart') -Message 'the restart impact display is missing'
    Write-Output 'Smoke entry: the locale resolves stable ids with fallback and restart impact.'

    $opsGatesText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.releasegates.pas')
    Assert-TyFPCodeSmoke -Condition ($opsGatesText -match 'unknown blocker') -Message 'the unknown-blocker refusal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsGatesText -match 'host-crash') -Message 'the release blocker list is missing'
    Write-Output 'Smoke harden: the release gates name every blocker with refusal.'

    $opsBudgetsText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.budgets.pas')
    Assert-TyFPCodeSmoke -Condition ($opsBudgetsText -match 'decision record') -Message 'the Ruling 150 decision-record rule the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsBudgetsText -match "'soak'") -Message 'the soak budget is missing'
    Write-Output 'Smoke harden: the budgets pin thresholds behind a decision record.'

    $opsFaultText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.faultinject.pas')
    Assert-TyFPCodeSmoke -Condition ($opsFaultText -match 'recovery preserved') -Message 'the timeout recovery the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsFaultText -match 'unknown target') -Message 'the unknown-target refusal is missing'
    Write-Output 'Smoke harden: fault injection keeps recovery with refusal.'

    $opsDisplayText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.display.pas')
    Assert-TyFPCodeSmoke -Condition ($opsDisplayText -match 'visible rectangle') -Message 'the recovery clamp the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsDisplayText -match 'TyControls;') -Message 'the Ruling G0-D boundary statement is missing'
    Write-Output 'Smoke harden: the display recovers geometry with the docking boundary.'

    $opsLicenseText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.license.pas')
    Assert-TyFPCodeSmoke -Condition ($opsLicenseText -match 'ATFlatControls') -Message 'the locked work the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($opsLicenseText -match 'combined-work conclusion') -Message 'the combined-work conclusion is missing'
    Write-Output 'Smoke harden: the license table names every locked work with its conclusion.'

    Assert-TyFPCodeSmoke -Condition ($opsCliText -match "'gates'") -Message 'the CLI gates answer is missing'
    Write-Output 'Smoke harden: the CLI answers gates headlessly.'

    $licenseManifestPath = Join-Path $repoRoot 'docs/licenses/manifest.json'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $licenseManifestPath -PathType Leaf) -Message "the generated license manifest is missing: $licenseManifestPath"
    $licenseManifest = Get-Content -Raw -LiteralPath $licenseManifestPath | ConvertFrom-Json
    Assert-TyFPCodeSmoke -Condition ($licenseManifest.schema -eq 'tyfpcode-license-manifest/v1') -Message 'the license manifest names no schema'
    $lockedManifestIds = @($licenseManifest.works | ForEach-Object { $_.id })
    foreach ($lockedWork in @('TyControls', 'ATSynEdit', 'BGRABitmap', 'EncConv', 'ATFlatControls')) {
        Assert-TyFPCodeSmoke -Condition ($lockedManifestIds -contains $lockedWork) -Message "the license manifest does not cover $lockedWork"
    }
    foreach ($manifestBinary in @('tyfpcode.exe', 'tyfpcode-langworker.exe', 'tyfpcode-docworker.exe', 'tyfpcode-designerhost.exe', 'tyfpcode-debugadapter.exe', 'tyfpcode-testadapter.exe', 'tyfpcode-diagcollector.exe', 'tyfpcode-extdemo.exe', 'tyfpcode-cli.exe')) {
        Assert-TyFPCodeSmoke -Condition ($licenseManifest.binaries -contains $manifestBinary) -Message "the license manifest does not cover $manifestBinary"
    }
    Assert-TyFPCodeSmoke -Condition ($licenseManifest.conclusion -match 'combined-work conclusion') -Message 'the license manifest carries no combined-work conclusion'
    $manifestFingerprint = (Get-FileHash -LiteralPath (Join-Path $repoRoot 'config/dependencies.lock.json') -Algorithm SHA256).Hash.ToLowerInvariant()
    Assert-TyFPCodeSmoke -Condition ($licenseManifest.dependencyFingerprint -eq $manifestFingerprint) -Message 'the license manifest fingerprint is stale against the lock file'
    Write-Output 'Smoke harden: the generated manifest covers every locked work and binary.'

    foreach ($opsSuite in @(
        'TOpsAssetsTests',
        'TOpsToolchainsTests',
        'TOpsBrokerTests',
        'TOpsCliTests',
        'TOpsProfilesTests',
        'TOpsSafetyTests',
        'TOpsCmdlineTests',
        'TOpsBootstrapTests',
        'TOpsShutdownTests',
        'TOpsLocaleTests',
        'TOpsReleaseGatesTests',
        'TOpsBudgetsTests',
        'TOpsFaultInjectTests',
        'TOpsDisplayTests',
        'TOpsLicenseTests',
        'TOpsReleaseCheckTests',
        'TMainFormViewsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($opsSuite)) -Message "the ops corpus never ran: $opsSuite"
    }
    Write-Output 'Smoke ops: every suite from test_opsassets through test_opslicense ran.'

    foreach ($opsCase in @(
        'StagedActivationFlipsAtomically',
        'FailedHealthKeepsOldRouting',
        'IncompatibleGenerationRefusesNamingMismatch',
        'UpdatingOneToolchainCreatesNewIdentity',
        'ExistingWorkspaceBindingNeverMovesSilently',
        'FailedDiscoveryStaysRepairable',
        'RoutingGrantsOneOwnerPerWorkspace',
        'StaleRegistrationExpiresByName',
        'BrokerFailureStillStartsIsolated',
        'DoctorValidatesWithHeadlessProof',
        'BuildRunsHeadlessly',
        'UnknownCommandRefusesByName',
        'SecretsNeverPrint',
        'ProvenanceResolvesThroughScopes',
        'TemporaryProfileNeverTouchesNormal',
        'MigrationFailureKeepsOldState',
        'PortablePathsStayRelative',
        'SafeModesNameOmittedCapabilities',
        'ShutdownWithTimeoutKeepsRecoveryData',
        'BundlesRedactSecretsVisibly',
        'OpsActivationRendersAtomicRows',
        'OpsBindingRendersExplicitToolchain',
        'OpsRoutingRendersOwner',
        'OpsCliRendersJsonPlusHuman',
        'OpsBundleRendersRedactedManifest',
        'OperandsCarryGotoLineColumnShape',
        'ConflictingSwitchesRefuseByName',
        'DoubleDashSealsSwitchesAsOperands',
        'HelpNamesTheStableSurface',
        'StagesCompleteInOrderToEditable',
        'MalformedSettingsQuarantineWithoutBlockingOpen',
        'MigrationGateRefusesIncompatibleBeforeConsume',
        'SnapshotsPrecedeDecisions',
        'TimeoutKeepsRecoveryWithReport',
        'OwnershipReleasesAfterSave',
        'ProjectListAnswers',
        'TemplateInstantiateAnswers',
        'InteractiveDemandRefusesUnderNoInteractive',
        'CancelledCommandReportsCancellation',
        'IdsResolveInBothLocales',
        'MissingChineseFallsBackToEnglishVisibly',
        'LogicKeysNeverLocalize',
        'LocaleSwitchNamesRestartImpact',
        'OpsIntentRendersOperands',
        'OpsStagesRenderVerdicts',
        'OpsShutdownRendersSummary',
        'OpsLocaleRendersFallbackVisibly',
        'BlockersListEveryReleaseRow',
        'CleanStatePassesWithEvidence',
        'FailingProbeFailsByName',
        'UnknownBlockerRefuses',
        'BudgetsListEveryBudgetRow',
        'MeasurementsRecordWithVerdicts',
        'SilentThresholdEditsRefuseByName',
        'UnknownBudgetRefuses',
        'InjectedCrashKeepsRecovery',
        'InjectedTimeoutKeepsRecoveryWithReport',
        'UnknownTargetRefuses',
        'OffScreenGeometryRecoversVisibly',
        'VisibleGeometryStaysPut',
        'UnknownDockingActionRefuses',
        'KeyboardCoversEveryRegisteredAction',
        'LockedWorksListEveryPinnedDependency',
        'ManifestNamesEveryDeliveredBinary',
        'StaleManifestRefusesByName',
        'CombinedConclusionNamesCoreLicense',
        'GatesAnswer',
        'OpsGatesRenderVerdicts',
        'OpsBudgetsRenderThresholds',
        'OpsLicenseRendersConclusion',
        'RecordsListAllTwentyTwoRows',
        'BinariesListAllNinePrograms',
        'ExternalsResolveToPendingWithOwners',
        'VerdictNamesEveryPendingItem',
        'CodeViewsHideUnprintedMarks',
        'BarsContainEveryCaption')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($opsCase)) -Message "the ops corpus never ran: $opsCase"
    }
    Write-Output 'Smoke ops: the assets, toolchains, broker, cli, profiles, safety, cmdline, bootstrap, shutdown, locale, gates, budgets, fault, display, license and projection corpora all ran.'

    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TMainFormViewsTests')) -Message 'the shipped-form suite never ran'
    Write-Output 'Smoke face: the shipped-form suite ran.'

    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TStartCenterViewTests')) -Message 'the start-center view suite never ran'
    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TStartCenterModelTests')) -Message 'the start-center model suite never ran'
    Write-Output 'Smoke rows: the start-center view and model suites ran.'

    foreach ($foldCase in @(
        'LongDetailRowsFoldOntoContinuationIndent',
        'RenderEmitsFullyReadableShortRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($foldCase)) -Message "the start-center rows corpus never ran: $foldCase"
    }
    Write-Output 'Smoke rows: the fold plus shortened-source corpora ran.'

    $faceFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'OptUnprintedVisible := False') -Message 'the unprinted-marks hide the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FMenuBar\.Parent := AppTitleBar') -Message 'the titlebar menu the rearrange lands is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FAppIcon\.Parent := AppTitleBar') -Message 'the titlebar program icon the rearrange lands is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FMenuBar\.Align := alNone') -Message 'the titlebar menu alnone pin is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FMenuBar\.Left := 28') -Message 'the titlebar menu fixed left is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FMenuBar\.Top := 4') -Message 'the titlebar menu fixed top is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FMenuBar\.Height := 26') -Message 'the titlebar menu fixed height is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FAppIcon\.Align := alNone') -Message 'the titlebar icon alnone pin is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'Menu := nil') -Message 'the form menu nil pin is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FDocumentPages.*TTyPageControl') -Message 'the document PageControl the rearrange lands is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FTerminalPages.*TTyPageControl') -Message 'the terminal PageControl the rearrange lands is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FBottomBar\.ActiveWindow') -Message 'the BottomBar routing the rearrange lands is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'ImageName :=') -Message 'the ToolWindow icons the rearrange lands are missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FSearchMemo\.Parent := FSearchWin') -Message 'the search memo reparent into the search window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FSearchWin\.Parent := FRightBar') -Message 'the search window right-bar parenting the removal keeps is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FRenameMemo\.Parent := FRenameWin') -Message 'the rename memo reparent into the rename window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FRenameWin\.Parent := FRightBar') -Message 'the rename window right-bar parenting the removal keeps is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FProjectMemo\.Parent := FProjectWin') -Message 'the project memo reparent into the project window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FOutlineMemo\.Parent := FOutlineWin') -Message 'the outline memo reparent into the outline window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FProjectSplitter\.Visible := not FLayout\.LeftCollapsed') -Message 'the project splitter collapse wiring the removal keeps is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FSearchHost') -Message 'the dead search host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FRenameHost') -Message 'the dead rename host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FProjectHost') -Message 'the dead project host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FOutlineHost') -Message 'the dead outline host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FOutputMemo\.Parent := FOutputWin') -Message 'the output memo reparent into the output window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FProblemsMemo\.Parent := FProblemsWin') -Message 'the problems memo reparent into the problems window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FTerminalPages\.Parent := FTerminalWin') -Message 'the terminal pages reparent into the terminal window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FTasksMemo\.Parent := FTasksWin') -Message 'the tasks memo reparent into the tasks window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FTemplateMemo\.Parent := FTemplateWin') -Message 'the template memo reparent into the template window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FSourceControlMemo\.Parent := FSourceControlWin') -Message 'the sourcecontrol memo reparent into the sourcecontrol window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FMergeMemo\.Parent := FMergeWin') -Message 'the merge memo reparent into the merge window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FDeployTargetEdit\.Parent := FDeployWin') -Message 'the deploy edit reparent into the deploy window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FHelpMemo\.Parent := FHelpWin') -Message 'the help memo reparent into the help window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FExplorerMemo\.Parent := FExplorerWin') -Message 'the explorer memo reparent into the explorer window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FFpdocMemo\.Parent := FFpdocWin') -Message 'the fpdoc memo reparent into the fpdoc window is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -match 'FOutputSplitter\.Visible := not BottomHidden') -Message 'the output splitter collapse wiring the removal keeps is missing'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FOutputHost') -Message 'the dead output host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FProblemsHost') -Message 'the dead problems host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FTerminalHost') -Message 'the dead terminal host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FTasksHost') -Message 'the dead tasks host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FSourceControlHost') -Message 'the dead sourcecontrol host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FMergeHost') -Message 'the dead merge host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FDeployHost') -Message 'the dead deploy host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FTemplateHost') -Message 'the dead template host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FHelpHost') -Message 'the dead help host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FExplorerHost') -Message 'the dead explorer host panel is still declared'
    Assert-TyFPCodeSmoke -Condition ($faceFormText -notmatch 'FFpdocHost') -Message 'the dead fpdoc host panel is still declared'
    Write-Output 'Smoke face: the unprinted-marks hide plus the vscode titlebar menu plus PageControl tabs plus BottomBar routing plus icons plus search window plus rename window plus project window plus bottom windows are present.'

    Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape('TMainFormLayoutTests')) -Message 'the layout suite never ran'
    foreach ($layoutCase in @(
        'MenuBarLivesInsideTheTitleBarZone',
        'TitleBarShowsTheProgramIcon',
        'NoToolbarRemainsOnTop',
        'TopLevelMenusCarryMnemonics',
        'ToolWindowIconsResolveInSharedManagerList',
        'BottomBarLivesInsideEditorHostOnly',
        'BarsContainEveryCaption')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($layoutCase)) -Message "the layout corpus never ran: $layoutCase"
    }
    Write-Output 'Smoke layout: the titlebar menu plus icons plus BottomBar plus PageControl corpus ran.'

    $rowsViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.startcenterview.pas')
    Assert-TyFPCodeSmoke -Condition ($rowsViewText -match 'StartCenterWrapWidth = 60') -Message 'the fold width the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($rowsViewText -match 'EmitFolded') -Message 'the folded emit the mutation removes is missing'
    Write-Output 'Smoke rows: the view seam folds overlong rows at width 60.'

    $rowsModelText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.startcenter.pas')
    Assert-TyFPCodeSmoke -Condition ($rowsModelText -match 'no Toolchain needed') -Message 'the shortened pascal detail the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($rowsModelText -match 'Its folder becomes the Workspace') -Message 'the shortened folder detail the mutation removes is missing'
    Write-Output 'Smoke rows: the longest source strings stay shortened.'

    foreach ($centerSuite in @(
        'TCommandCenterTests',
        'TMainFormCommandCenterTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($centerSuite)) -Message "the command-center corpus never ran: $centerSuite"
    }
    Write-Output 'Smoke center: the headless registry and the shipped-form overlay suites ran.'

    foreach ($centerCase in @(
        'RegistrationKeepsStableId',
        'DisabledCommandsListWithReason',
        'EmptyQueryListsEveryCommand',
        'DocumentsAndRecentsFederate',
        'RankingKeepsRegistrationOrder',
        'TheOverlayListsEveryShippedCommand',
        'TypedQueryFiltersToMatchingCommands',
        'InvokingStartCenterRunsItsButtonHandler',
        'DismissingLeavesDocumentsUntouched')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($centerCase)) -Message "the command-center corpus never ran: $centerCase"
    }
    Write-Output 'Smoke center: the registry ranking plus overlay filter invoke dismiss corpora ran.'

    $centerRegistryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.commandcenter.pas')
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCommandRegistry') -Message 'the headless command registry is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCommandCenter') -Message 'the ranked query center is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'SetEnabled') -Message 'the enablement reason the mutation removes is missing'
    Write-Output 'Smoke center: the headless registry keeps enablement reasons.'

    $centerViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.commandcenter.pas')
    Assert-TyFPCodeSmoke -Condition ($centerViewText -match 'CenterRowText') -Message 'the overlay row projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerViewText -match 'TTyCommandCenterView') -Message 'the overlay view is missing'
    Write-Output 'Smoke center: the overlay projection renders ranked rows.'

    $centerFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'RegisterCenterCommands') -Message 'the shipped command wiring the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'OpenCommandCenter') -Message 'the overlay open wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'workbench\.build') -Message 'the build command registration the mutation removes is missing'
    Write-Output 'Smoke center: the workbench wires every shipped command into the overlay.'

    foreach ($fileCase in @(
        'ProjectFilesFederate',
        'WorkspaceFilesFederate',
        'TypedQueryFiltersToOneFileRow',
        'ProviderOrderKeepsFilesLast',
        'WorkspaceFileFiltersToOneRow',
        'InvokingWorkspaceFileOpensTheDocument',
        'ProjectUnitFiltersThroughTheProject')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($fileCase)) -Message "the command-center file corpus never ran: $fileCase"
    }
    Write-Output 'Smoke center: the project plus workspace file federation, filter and invoke corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikProjectFile') -Message 'the project-file kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikWorkspaceFile') -Message 'the workspace-file kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'Project file') -Message 'the project-file category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'Workspace file') -Message 'the workspace-file category the mutation removes is missing'
    Write-Output 'Smoke center: the file provider kinds plus categories are present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'CenterWorkspaceFileLimit = 100') -Message 'the bounded workspace aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'FController\.Project\.UnitCount') -Message 'the project-unit aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'FWorkspace\.IsOpen') -Message 'the workspace-open guard is missing'
    Write-Output 'Smoke center: the workbench aggregates project units plus bounded workspace files.'

    foreach ($symbolCase in @(
        'DocumentSymbolsFederate',
        'TypedQueryFiltersToOneSymbolRow',
        'ProviderOrderKeepsSymbolsLast',
        'SymbolRowCarriesLineAndColumn',
        'StagedSymbolFiltersToOneRow',
        'InvokingSymbolOpensTheDocumentAndDismisses',
        'EmptyOutlineListsNoSymbolRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($symbolCase)) -Message "the command-center symbol corpus never ran: $symbolCase"
    }
    Write-Output 'Smoke center: the document-symbol federation, filter and invoke corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterSymbol') -Message 'the plain symbol record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikDocumentSymbol') -Message 'the document-symbol kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'Document symbol') -Message 'the document-symbol category the mutation removes is missing'
    Write-Output 'Smoke center: the symbol provider kind plus category are present.'

    Assert-TyFPCodeSmoke -Condition ($centerViewText -match 'cikDocumentSymbol') -Message 'the symbol row branch the mutation removes is missing'
    Write-Output 'Smoke center: the overlay projection renders symbol rows with lines.'

    $symbolControllerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($symbolControllerText -match 'SetOutlineForTest') -Message 'the outline stager the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($symbolControllerText -match 'FOutlineForPath') -Message 'the stager path key the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($symbolControllerText -match 'FOutlineForVersion') -Message 'the stager version key the mutation removes is missing'
    Write-Output 'Smoke center: the controller stages outlines with poll-stable keys.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'FController\.Outline') -Message 'the outline aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'NavigateTo\(Chosen\.Line') -Message 'the symbol navigation the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates the outline and navigates on invoke.'

    foreach ($workspaceCase in @(
        'ProjectsFederate',
        'PackagesFederate',
        'TypedQueryFiltersToOneProjectRow',
        'ProviderOrderKeepsProjectsAndPackagesLast',
        'StagedProjectFiltersToOneRow',
        'InvokingProjectOpensThroughTheProjectPathAndDismisses',
        'StagedPackageFiltersToOneRow',
        'EmptyGraphListsNoProjectOrPackageRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($workspaceCase)) -Message "the command-center workspace corpus never ran: $workspaceCase"
    }
    Write-Output 'Smoke center: the project plus package federation, filter and invoke corpora ran.'

    foreach ($catalogCase in @(
        'TemplatesFederate',
        'ApiMembersFederate',
        'TypedQueryFiltersToOneTemplateRow',
        'ProviderOrderKeepsTemplatesAndApiLast',
        'StagedTemplateFiltersToOneRow',
        'InvokingTemplateSelectsThroughTheTemplatePathAndDismisses',
        'StagedApiMemberFiltersToOneRow',
        'InvokingApiMemberOpensTheDocumentAndDismisses',
        'EmptyCatalogsListNoTemplateOrApiRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($catalogCase)) -Message "the command-center catalog corpus never ran: $catalogCase"
    }
    Write-Output 'Smoke center: the template plus API member federation, filter and invoke corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterCatalogEntry') -Message 'the plain catalog record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikTemplate') -Message 'the template kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikApiMember') -Message 'the API member kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'Template') -Message 'the template category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'API member') -Message 'the API member category the mutation removes is missing'
    Write-Output 'Smoke center: the template plus API member kinds with categories are present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'CatalogTemplates') -Message 'the template catalog aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'ApiEntries') -Message 'the API member aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'SelectTemplate\(Chosen\.Id') -Message 'the template select wiring the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'OpenExplorerMember\(Chosen\.Id') -Message 'the API member open wiring the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates catalogs and invokes through shipped paths.'

    $catalogControllerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($catalogControllerText -match 'ExplorerNodeCount') -Message 'the empty-search-proof node count the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($catalogControllerText -match 'ExplorerNodeAt') -Message 'the node enumerator the mutation removes is missing'
    Write-Output 'Smoke center: the controller enumerates explorer nodes without an empty search.'

    foreach ($designerCase in @(
        'FormsFederate',
        'ComponentsFederate',
        'TypedQueryMatchesComponentByClassName',
        'ProviderOrderKeepsFormsAndComponentsLast',
        'StagedFormFiltersToOneRow',
        'InvokingFormSelectsThroughTheSelectionPathAndDismisses',
        'StagedComponentFiltersToOneRowByClassName',
        'InvokingComponentSelectsAndDismisses',
        'EmptyStructureListsNoFormOrComponentRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($designerCase)) -Message "the command-center designer corpus never ran: $designerCase"
    }
    Write-Output 'Smoke center: the form plus component federation, filter and invoke corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterDesignerEntry') -Message 'the plain designer record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikForm') -Message 'the form kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikComponent') -Message 'the component kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Form'") -Message 'the form category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Component'") -Message 'the component category the mutation removes is missing'
    Write-Output 'Smoke center: the form plus component kinds with categories are present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'DesignerForms') -Message 'the form aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'DesignerComponents') -Message 'the component aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match "SetSingle\(Chosen\.Id, 'center'\)") -Message 'the reveal-select wiring the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'StageDesignerSceneForTest') -Message 'the scene staging hook the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates designer scenes and reveals through selection.'

    foreach ($layoutCase in @(
        'LayoutsFederate',
        'TypedQueryFiltersToOneLayoutRow',
        'TypedQueryMatchesLayoutByPageId',
        'ProviderOrderKeepsLayoutsLast',
        'FpdocFiltersToOneLayoutRow',
        'InvokingLayoutSelectsThePageThroughTheTabPathAndDismisses',
        'SourceCaptionFiltersToOneLayoutRow',
        'EmptyQueryListsLayoutRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($layoutCase)) -Message "the command-center layout corpus never ran: $layoutCase"
    }
    Write-Output 'Smoke center: the layout federation, filter and invoke corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterLayoutEntry') -Message 'the plain layout record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikLayout') -Message 'the layout kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Layout'") -Message 'the layout category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'ALayouts') -Message 'the layout provider the mutation removes is missing'
    Write-Output 'Smoke center: the layout kind with category is present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'LayoutPages') -Message 'the bottom window aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'IsKnownPage') -Message 'the known-page filter the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'SelectBottomPage') -Message 'the bottom select wiring the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates bottom windows and selects through the bottom bar.'

    foreach ($testCase in @(
        'TestsFederate',
        'TypedQueryFiltersToOneTestRow',
        'TypedQueryMatchesTestByState',
        'ProviderOrderKeepsTestsLast',
        'StagedRunFiltersToOneTestRow',
        'InvokingTestRevealsTheOutputPageAndDismisses',
        'StateQueryMatchesTestRowByResultState',
        'EmptyRunListShowsNoTestRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($testCase)) -Message "the command-center test corpus never ran: $testCase"
    }
    Write-Output 'Smoke center: the test federation, filter and reveal corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterTestEntry') -Message 'the plain test record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikTest') -Message 'the test kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Test'") -Message 'the test category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'ATests') -Message 'the test provider the mutation removes is missing'
    Write-Output 'Smoke center: the test kind with category is present.'

    $testViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.testview.pas')
    Assert-TyFPCodeSmoke -Condition ($testViewText -match 'function EntryAt') -Message 'the indexed entry accessor the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'TestRuns') -Message 'the test run aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'LayoutPageOutput') -Message 'the output-page reveal the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates test runs and reveals the output page.'

    foreach ($helpCase in @(
        'HelpFederate',
        'TypedQueryFiltersToOneHelpRow',
        'TypedQueryMatchesHelpBySourceId',
        'ProviderOrderKeepsHelpLast',
        'OpenedHelpFiltersToOneRow',
        'InvokingHelpRevealsTheHelpPageAndDismisses',
        'SourceIdQueryMatchesHelpRow',
        'NoOpenedHelpShowsNoHelpRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($helpCase)) -Message "the command-center help corpus never ran: $helpCase"
    }
    Write-Output 'Smoke center: the help federation, filter and reveal corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterHelpEntry') -Message 'the plain help record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikHelp') -Message 'the help kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Help'") -Message 'the help category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'AHelp') -Message 'the help provider the mutation removes is missing'
    Write-Output 'Smoke center: the help kind with category is present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'HelpDocuments') -Message 'the help document aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'HelpSessionCount') -Message 'the help session walk the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'LayoutPageHelp') -Message 'the help-page reveal the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates opened help and reveals the help page.'

    foreach ($settingsCase in @(
        'SettingsFederate',
        'TypedQueryFiltersToOneSettingRow',
        'TypedQueryMatchesSettingByGroup',
        'ProviderOrderKeepsSettingsLast',
        'StagedSettingsFilterToOneSettingRow',
        'InvokingSettingOpensTheSettingsDocumentAndDismisses',
        'GroupQueryMatchesSettingRow',
        'EmptyQueryListsSettingRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($settingsCase)) -Message "the command-center settings corpus never ran: $settingsCase"
    }
    Write-Output 'Smoke center: the settings federation, filter and reveal corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterSettingEntry') -Message 'the plain settings record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikSetting') -Message 'the settings kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Setting'") -Message 'the settings category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'ASettings') -Message 'the settings provider the mutation removes is missing'
    Write-Output 'Smoke center: the settings kind with category is present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'SettingEntries') -Message 'the settings catalog aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'FSettings\.Path') -Message 'the settings-document reveal the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates settings and opens the settings document.'

    foreach ($workspaceCase in @(
        'WorkspaceSymbolsFederate',
        'TypedQueryFiltersToOneWorkspaceRow',
        'TypedQueryMatchesWorkspaceByUnitName',
        'WorkspaceRowCarriesLineAndColumn',
        'ProviderOrderKeepsWorkspaceLast',
        'StagedWorkspaceSymbolFiltersToOneWorkspaceRow',
        'InvokingWorkspaceSymbolOpensTheDocumentAndDismisses',
        'UnitNameQueryMatchesWorkspaceRow',
        'EmptyExplorerListsNoWorkspaceRows')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($workspaceCase)) -Message "the command-center workspace corpus never ran: $workspaceCase"
    }
    Write-Output 'Smoke center: the workspace-symbols federation, filter and reveal corpora ran.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterWorkspaceEntry') -Message 'the plain workspace record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikWorkspaceSymbol') -Message 'the workspace kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match "'Workspace symbol'") -Message 'the workspace category the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'AWorkspace') -Message 'the workspace provider the mutation removes is missing'
    Write-Output 'Smoke center: the workspace kind with category is present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'WorkspaceSymbols') -Message 'the workspace aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'WorkspaceNode') -Message 'the explorer node walk the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'OpenExplorerMember\(Chosen\.Title') -Message 'the workspace explorer reveal the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates workspace symbols and opens through the explorer.'

    foreach ($feedCase in @(
        'RefreshUnitOutlineReplacesMovedMembersWithoutDuplicating',
        'RefreshUnitOutlineKeepsTheUnitNode',
        'RefreshUnitOutlineKeepsOtherUnits',
        'RefreshUnitOutlineKeepsSameNamedUnitInOtherPackage',
        'OutlineResponseFeedsExplorerUnderTheFileUnit',
        'OutlineResponseWithMovedLinesReplacesWithoutDuplicating',
        'OutlineResponseWithNoRequestedPathFeedsNothing',
        'OutlineResponseFeedsOneWorkspaceRow',
        'RefeedWithMovedLineKeepsOneWorkspaceRow')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($feedCase)) -Message "the explorer auto-feed corpus never ran: $feedCase"
    }
    Write-Output 'Smoke center: the explorer refresh plus outline-feed corpora ran.'

    $feedExplorerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/doc/tyfpcode.doc.explorer.pas')
    Assert-TyFPCodeSmoke -Condition ($feedExplorerText -match 'RefreshUnitOutline') -Message 'the unit refresh the mutation removes is missing'
    Write-Output 'Smoke center: the explorer refreshes one unit without duplicating.'

    $feedControllerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($feedControllerText -match 'FeedExplorerFromOutline') -Message 'the outline feed the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($feedControllerText -match 'RefreshUnitOutline') -Message 'the refresh call the raw-add mutation removes is missing'
    Write-Output 'Smoke center: the controller feeds outline arrivals through refresh.'

    foreach ($prefixCase in @(
        'PrefixNarrowsToOneKindWhileSiblingStaysOut',
        'UnknownPrefixFallsBackToOrdinarySearch',
        'UppercasePrefixMatchesItsKind',
        'EmptyNeedleListsTheWholeKind',
        'PrefixFiltersOverlayToOneWorkspaceRow',
        'UnknownPrefixStillFindsOnOverlay')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($prefixCase)) -Message "the query-prefix corpus never ran: $prefixCase"
    }
    Write-Output 'Smoke center: the query-prefix narrowing plus fallback corpora ran.'

    $prefixRegistryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.commandcenter.pas')
    Assert-TyFPCodeSmoke -Condition ($prefixRegistryText -match 'SplitQuery') -Message 'the prefix parse the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($prefixRegistryText -match 'PrefixKind') -Message 'the prefix table the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($prefixRegistryText -match 'not HasPrefix or') -Message 'the kind gate the mutation removes is missing'
    Write-Output 'Smoke center: the prefix parse plus table plus kind gate are present.'

    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'TTyCenterFile') -Message 'the plain file record the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikProject') -Message 'the project kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerRegistryText -match 'cikPackage') -Message 'the package kind the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerViewText -match 'CenterRowText') -Message 'the overlay row projection the mutation removes is missing'
    Write-Output 'Smoke center: the project plus package kinds with row text are present.'

    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'GraphProjects') -Message 'the graph project aggregation the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($centerFormText -match 'GraphPackages') -Message 'the graph package aggregation the mutation removes is missing'
    Write-Output 'Smoke center: the workbench aggregates open graph projects plus packages.'

    foreach ($operationSuite in @(
        'TOperationCenterTests',
        'TMainFormOperationsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($operationSuite)) -Message "the operation-center corpus never ran: $operationSuite"
    }
    Write-Output 'Smoke operations: the headless registry and the shipped-form overlay suites ran.'

    foreach ($operationCase in @(
        'StartAssignsStableId',
        'ProgressUpdates',
        'CancelRequestsWithoutDeleting',
        'FinishRetiresToRecentWithOutcome',
        'ActiveListsBeforeRecent',
        'HistoryCapsAtBound',
        'ChildStartKeepsStableIdPlusParentLink',
        'AggregateDerivesWeightedMean',
        'AggregateWithNoChildrenKeepsStoredProgress',
        'FinishingChildKeepsParentActive',
        'UnknownParentRefusesByName',
        'ConflictingToolchainClaimRefusesByName',
        'UnrelatedClaimStaysStartable',
        'FinishReleasesTheClaim',
        'ChannelAppendRetainsSourcePlusText',
        'ChannelCapKeepsNewestWithDroppedCounts',
        'TheOverlayListsTheStartedBuild',
        'InvokingStopRequestsCancelThroughTheButton',
        'DismissingKeepsTheOperationAlive',
        'HierarchyListsParentWithAggregatePlusIndentedChild',
        'InvokingChildRequestsCancelKeepsParentActive')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($operationCase)) -Message "the operation-center corpus never ran: $operationCase"
    }
    Write-Output 'Smoke operations: the start progress cancel finish plus overlay corpora ran.'

    $operationRegistryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.operations.pas')
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'TTyOperationCenter') -Message 'the headless operation registry is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'OperationHistoryLimit = 20') -Message 'the history bound the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'RequestCancel') -Message 'the cancel request the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'StartChildOperation') -Message 'the hierarchy start the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'AggregateProgress') -Message 'the weighted aggregate the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'OperationChannelLimit = 200') -Message 'the channel bound the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'CanStartResources') -Message 'the scheduler arbitration the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'ResourceOwner') -Message 'the claim ownership the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'ReleaseClaims') -Message 'the claim release the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'AppendChannelEvent') -Message 'the channel append the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'ListChannelEvents') -Message 'the channel listing the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationRegistryText -match 'DroppedChannelCount') -Message 'the dropped count the mutation removes is missing'
    Write-Output 'Smoke operations: the headless registry keeps bounded active-first history.'
    Write-Output 'Smoke operations: the hierarchy plus scheduler plus channels are present.'

    $operationViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.operations.pas')
    Assert-TyFPCodeSmoke -Condition ($operationViewText -match 'OperationRowText') -Message 'the overlay row projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationViewText -match 'TTyOperationView') -Message 'the overlay view is missing'
    Assert-TyFPCodeSmoke -Condition ($operationViewText -match 'OperationDisplayText') -Message 'the hierarchy row projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationViewText -match 'DepthOf') -Message 'the indent depth the mutation removes is missing'
    Write-Output 'Smoke operations: the overlay projection renders active rows.'
    Write-Output 'Smoke operations: the overlay projection renders hierarchy with aggregate.'

    $operationFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($operationFormText -match 'OpenOperations') -Message 'the overlay open wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($operationFormText -match 'CloseOperations') -Message 'the dismiss-only close the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationFormText -match 'RequestCancel\(Chosen\.Id\)') -Message 'the cancel-through-stop wiring the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($operationFormText -match 'FOperationView\.Render\(FOperations\)') -Message 'the hierarchy pass-through the mutation removes is missing'
    Write-Output 'Smoke operations: the workbench opens, dismisses and cancels without killing work.'

    foreach ($notificationSuite in @(
        'TNotificationCenterTests',
        'TMainFormNotificationsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($notificationSuite)) -Message "the notification-center corpus never ran: $notificationSuite"
    }
    Write-Output 'Smoke notifications: the headless registry and the shipped-form overlay suites ran.'

    foreach ($notificationCase in @(
        'PostAssignsStableId',
        'RepeatsCoalesceWithOccurrences',
        'DistinctKeysListSeparately',
        'AcknowledgeRetiresToRecent',
        'RepostAfterAcknowledgeOpensNewRow',
        'ActiveListsBeforeRecent',
        'HistoryCapsAtBound',
        'FailedBuildsCoalesceOnOneRow',
        'DistinctContextsListSeparately',
        'SuccessfulBuildPostsNothing',
        'FailedRunsCoalesceWithOccurrences',
        'CleanRunPostsNothing',
        'StoppedRunPostsNothing',
        'TheOverlayListsThePostedNotification',
        'InvokingAcknowledgesThroughTheButton',
        'DismissingKeepsTheNotificationAlive',
        'FailedBuildTransitionFinishesAndNotifiesOnce',
        'SuccessfulBuildTransitionStaysQuiet',
        'RepeatedBuildFailuresCoalesce',
        'TransitionWithNoOpenOperationPostsNothing',
        'FailedRunTransitionNotifiesOnce',
        'CleanRunTransitionStaysQuiet',
        'StoppedRunTransitionStaysQuiet',
        'StoppedBuildTransitionStaysQuiet',
        'SuccessfulBuildTransitionToastsOnceWithoutReveal',
        'StoppedRunTransitionToastsOnceWithoutRow',
        'FailedBuildTransitionRevealsOutputWithoutFocusAndPostsNoToast',
        'StatusSuffixNamesCountsAfterFailureAndMatchesControllerWhenQuiet')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($notificationCase)) -Message "the notification-center corpus never ran: $notificationCase"
    }
    Write-Output 'Smoke notifications: the post coalesce acknowledge plus overlay corpora ran.'
    Write-Output 'Smoke notifications: the producer plus transition corpora ran.'
    Write-Output 'Smoke notifications: the toast plus reveal plus status corpora ran.'

    foreach ($presentationSuite in @(
        'TPresentationTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($presentationSuite)) -Message "the presentation corpus never ran: $presentationSuite"
    }
    Write-Output 'Smoke presentation: the headless toast queue plus shelf plus status suite ran.'

    foreach ($presentationCase in @(
        'ToastsCapAtFiveKeepingNewest',
        'ExpiryDropsOnlyStaleEntries',
        'ShelfRevealsOnlyOnFailedBuild',
        'StatusStaysEmptyWhenQuiet',
        'StatusNamesCountsWithSingularForms',
        'StatusNamesCountsWithPluralForms')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($presentationCase)) -Message "the presentation corpus never ran: $presentationCase"
    }
    Write-Output 'Smoke presentation: the cap expiry reveal and status corpora all ran.'

    $presentationUnitText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.presentation.pas')
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'TTyToastCenter') -Message 'the headless toast queue is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'ToastLimit = 5') -Message 'the toast bound the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'ToastTimeoutMs = 5000') -Message 'the toast expiry the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'ClearExpired') -Message 'the expiry sweep the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'ShelfRevealForTransition') -Message 'the shelf policy the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationUnitText -match 'StatusProjectionText') -Message 'the status projection the mutation removes is missing'
    Write-Output 'Smoke presentation: the headless queue bounds plus expires with policy.'

    $toastViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.toasts.pas')
    Assert-TyFPCodeSmoke -Condition ($toastViewText -match 'ToastRowText') -Message 'the toast row projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($toastViewText -match 'TTyToastView') -Message 'the toast view is missing'
    Write-Output 'Smoke presentation: the toast projection renders transient rows.'

    $presentationFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($presentationFormText -match 'ToastsList') -Message 'the toasts list surface is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationFormText -match 'RenderToasts') -Message 'the toast rendering the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationFormText -match 'RevealFailedBuildShelf') -Message 'the failed-build reveal the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationFormText -match 'StatusProjectionText') -Message 'the status suffix the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($presentationFormText -match 'Build succeeded: ') -Message 'the success toast the mutation removes is missing'
    Write-Output 'Smoke presentation: the workbench toasts plus reveals plus projects counts.'

    $notificationRegistryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.notifications.pas')
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'TTyNotificationCenter') -Message 'the headless notification registry is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'NotificationHistoryLimit = 20') -Message 'the history bound the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'Occurrences') -Message 'the coalesced count the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'Acknowledge') -Message 'the acknowledge the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'TTyNotificationProducer') -Message 'the headless notification producer is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'NoteBuildFinished') -Message 'the build producer mapping the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationRegistryText -match 'NoteRunFinished') -Message 'the run producer mapping the mutation removes is missing'
    Write-Output 'Smoke notifications: the headless registry coalesces repeats with bounded history.'
    Write-Output 'Smoke notifications: the producer maps failures onto the coalescing entry.'

    $notificationViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.notifications.pas')
    Assert-TyFPCodeSmoke -Condition ($notificationViewText -match 'NotificationRowText') -Message 'the overlay row projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationViewText -match 'TTyNotificationView') -Message 'the overlay view is missing'
    Write-Output 'Smoke notifications: the overlay projection renders coalesced rows.'

    $notificationFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'OpenNotifications') -Message 'the overlay open wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'CloseNotifications') -Message 'the dismiss-only close the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'FNotifications\.Acknowledge\(Chosen\.Id\)') -Message 'the acknowledge-through-invoke wiring the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'NotificationsList') -Message 'the notifications list surface is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'NoteControllerTransition') -Message 'the poll-tick transition observer is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'FNotificationProducer') -Message 'the producer wiring the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'FOpenOperationId') -Message 'the armed operation trigger the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($notificationFormText -match 'OperationContextText') -Message 'the operation context the mutation removes is missing'
    Write-Output 'Smoke notifications: the workbench opens, acknowledges and dismisses without losing work.'
    Write-Output 'Smoke notifications: production clicks arm operations that finish on the poll tick.'

    $notificationControllerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.controller.pas')
    Assert-TyFPCodeSmoke -Condition ($notificationControllerText -match 'LastBuildSucceeded') -Message 'the build-success outcome getter the mutation removes is missing'
    Write-Output 'Smoke notifications: the controller exposes its build outcome read-only.'

    foreach ($keybindingSuite in @(
        'TKeybindingRegistryTests',
        'TMainFormKeybindingsTests')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($keybindingSuite)) -Message "the keybinding corpus never ran: $keybindingSuite"
    }
    Write-Output 'Smoke keybindings: the headless registry and the shipped-form viewer suites ran.'

    foreach ($keybindingCase in @(
        'RegistrationKeepsCommandId',
        'EffectiveBindingPrefersPriorityOverOrder',
        'TiesBreakByEarliestRegistration',
        'PlatformPlusWhenMismatchRefuses',
        'EmptyRecordMatchesAnyContext',
        'ShadowingPairsNameWinnerPlusLoser',
        'DistinctChordsNeverConflict',
        'UnboundCommandsReportNoBinding',
        'TheOverlayListsEveryShippedCommand',
        'SeededConflictSurfacesRowPlusMovesEffectiveBinding',
        'DismissingChangesNothing')) {
        Assert-TyFPCodeSmoke -Condition ($testText -match [regex]::Escape($keybindingCase)) -Message "the keybinding corpus never ran: $keybindingCase"
    }
    Write-Output 'Smoke keybindings: the register resolve conflict plus viewer corpora ran.'

    $keybindingRegistryText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/app/tyfpcode.app.keybindings.pas')
    Assert-TyFPCodeSmoke -Condition ($keybindingRegistryText -match 'TTyKeybindingRegistry') -Message 'the headless keybinding registry is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingRegistryText -match 'TryEffectiveBinding') -Message 'the effective binding the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingRegistryText -match 'ListConflicts') -Message 'the conflict listing the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingRegistryText -match 'Priority') -Message 'the priority the mutation removes is missing'
    Write-Output 'Smoke keybindings: the headless registry resolves plus names conflicts.'

    $keybindingViewText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ui/tyfpcode.ui.keybindings.pas')
    Assert-TyFPCodeSmoke -Condition ($keybindingViewText -match 'KeybindingCommandRow') -Message 'the viewer command projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingViewText -match 'KeybindingConflictRow') -Message 'the viewer conflict projection the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingViewText -match 'TTyKeybindingView') -Message 'the viewer is missing'
    Write-Output 'Smoke keybindings: the viewer projection renders commands plus conflicts.'

    $keybindingFormText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'app/ui/tyfpcode.mainform.pas')
    Assert-TyFPCodeSmoke -Condition ($keybindingFormText -match 'OpenKeybindings') -Message 'the viewer open wiring is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingFormText -match 'CloseKeybindings') -Message 'the dismiss-only close the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingFormText -match 'RegisterKeybindingDefaults') -Message 'the default chords the mutation removes are missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingFormText -match 'KeybindingsList') -Message 'the keybindings list surface is missing'
    Assert-TyFPCodeSmoke -Condition ($keybindingFormText -match 'FKeybindingView\.Render\(FKeybindings') -Message 'the conflict pass-through the mutation removes is missing'
    Write-Output 'Smoke keybindings: the workbench registers defaults and shows conflicts read-only.'

    $releaseCheckText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'src/ops/tyfpcode.ops.releasecheck.pas')
    Assert-TyFPCodeSmoke -Condition ($releaseCheckText -match 'code-complete on Windows') -Message 'the honest release verdict the mutation removes is missing'
    Assert-TyFPCodeSmoke -Condition ($releaseCheckText -match 'g0g-signoff') -Message 'the sign-off external gate is missing'
    Assert-TyFPCodeSmoke -Condition ($releaseCheckText -match 'unix-tier1') -Message 'the unix external gate is missing'
    Assert-TyFPCodeSmoke -Condition ($releaseCheckText -match 'at-lab') -Message 'the access-lab external gate is missing'
    Assert-TyFPCodeSmoke -Condition ($releaseCheckText -cnotmatch "'passed'") -Message 'an external gate claims passed, violating Ruling 153'
    Write-Output 'Smoke release: the checklist names code-complete plus every pending external, never claimed.'

    $ledgerText = Read-TyFPCodeTextFile -Path (Join-Path $repoRoot 'docs/licenses/import-ledger.md')
    Assert-TyFPCodeSmoke -Condition ($ledgerText -match 'Verification method') -Message 'the import ledger names no verification method'
    Assert-TyFPCodeSmoke -Condition ($ledgerText -match 'Zero-import statement') -Message 'the import ledger carries no zero-import statement'
    Write-Output 'Smoke ledger: the zero-import ledger exists with its method (Ruling 154 decision record in plan).'

    foreach ($acceptanceId in @('0.1.0', '0.1.1', '0.1.2', '0.1.3', '0.1.4', '0.1.5', '0.1.6', '0.1.7', '0.1.8', '0.1.9', '0.2.0', '0.2.1', '0.2.2', '0.2.3', '0.3.0', '0.3.1', '0.3.2', '0.4.0', '0.4.1', '0.5.0', '0.5.1', '0.9.0', '0.9.1', '0.9.2', '0.9.3', '0.9.4', '0.9.5', '0.9.6', '0.9.7', '0.9.8', '0.9.9', '0.9.10', '0.9.11', '0.9.12', '0.9.13', '0.9.14', '0.9.15', '0.9.16', '0.9.17', '0.9.18', '0.9.19', '0.9.20', '0.9.21', '0.9.22', '0.9.23', '0.9.24', '0.9.25', '0.9.26', '0.9.27', '0.9.28', '0.9.29', '0.9.30', '0.9.31', '0.9.32', '0.9.33', '0.9.34', '0.9.35', '0.9.36', '0.9.37', '0.9.38', '0.9.39', '0.9.40', '0.9.41', '0.9.42', '0.9.43', '0.9.44', '0.9.45', '0.9.46', '0.9.47', '0.9.48', '0.9.49', '0.9.50', '0.9.51', '0.9.52', '0.9.53', '0.9.54', '0.9.55', '0.9.56', '0.9.57', '0.9.58', '0.9.59', '0.9.60', '0.9.61', '0.9.62', '0.9.63', '0.9.64', '0.9.65', '0.9.66', '0.9.67', '0.9.68', '0.9.69', '0.9.70', '0.9.71', '0.9.72', '0.9.73', '0.9.74', '0.9.75', '0.9.76', '0.9.77', '0.9.78', '0.9.79', '0.9.80', '0.9.81', '0.9.82', '0.9.83', '0.9.84', '0.9.85', '0.9.86', '0.9.87', '0.9.88', '0.9.89', '0.9.90', '0.9.91', '0.9.92', '0.9.93', '0.9.94', '0.9.95', '0.9.96', '0.9.97', '0.9.98', '0.9.99', '0.9.100', '0.9.101', '0.9.102', '0.9.103', '0.9.104', '0.9.105', '0.9.106', '0.9.107', '0.9.108', '0.9.109', '0.9.110', '0.9.111', '0.9.112', '0.9.113', '0.9.114', '0.9.115', '0.9.116', '0.9.117', '0.9.118', '0.9.119', '0.9.120', '0.9.121', '0.9.122', '0.9.123', '0.9.124', '0.9.125', '0.9.126', '0.9.127', '0.9.128', '0.9.129', '0.9.130', '0.9.131', '0.9.132', '0.9.133', '0.9.134', '0.9.135', '0.9.136', '0.9.137', '0.9.138', '0.9.139', '0.9.140', '0.9.141', '0.9.142', '0.9.143', '0.9.144', '0.9.145', '0.9.146', '0.9.147', '0.9.148', '0.9.149', '0.9.150', '0.9.151', '0.9.152', '0.9.153', '0.9.154', '0.9.155', '0.9.156', '0.9.157', '0.9.158', '0.9.159', '0.9.160', '0.9.161', '0.9.162', '0.9.163', '0.9.164', '0.9.165', '0.9.166', '0.9.167', '0.9.168', '0.9.169', '0.9.170', '0.9.171', '0.9.172', '0.9.173', '0.9.174', '0.9.175', '0.9.176', '0.9.177', '0.9.178', '0.9.179', '0.9.180', '0.9.181', '0.9.182', '0.9.183', '0.9.184', '0.9.185', '0.9.186', '0.9.187', '0.9.188', '0.9.189', '0.9.190', '0.9.191', '0.9.192', '0.9.193', '0.9.194', '0.9.195', '0.9.196', '0.9.197', '0.9.198', '0.9.199', '0.9.200', '0.9.201', '0.9.202', '0.9.203', '0.9.204', '0.9.205', '0.9.206', '0.9.207', '0.9.208', '0.9.209', '0.9.210', '0.9.211', '0.9.212', '0.9.213', '0.9.214', '0.9.215', '0.9.216', '0.9.217', '0.9.218', '0.9.219', '0.9.220', '0.9.221', '0.9.222', '0.9.223', '0.9.224', '0.9.225', '0.9.226', '0.9.227', '0.9.228', '0.9.229', '0.9.230', '0.9.231', '0.9.232', '0.9.233', '0.9.234', '0.9.235', '0.9.236', '0.9.237', '0.9.238', '0.9.239', '0.9.240', '0.9.241', '0.9.242', '0.9.243', '0.9.244', '0.9.245', '0.9.246', '0.9.247', '0.9.248', '0.9.249', '0.9.250', '0.9.251', '0.9.252', '0.9.253', '0.9.254', '0.9.255', '0.9.256', '0.9.257', '0.9.258', '0.9.259', '0.9.260', '0.9.261', '0.9.262', '0.9.263', '0.9.264', '0.9.265', '0.9.266', '0.9.267', '0.9.268', '0.9.269', '0.9.270', '0.9.271', '0.9.272', '0.9.273', '0.9.274', '0.9.275', '0.9.276', '0.9.277', '0.9.278', '0.9.279', '0.9.280', '0.9.281', '0.9.282', '0.9.283', '0.9.284', '0.9.285', '0.9.286', '0.9.287', '0.9.288', '0.9.289', '0.9.290', '0.9.291', '0.9.292', '0.9.293', '0.9.294', '0.9.295', '0.9.296', '0.9.297', '0.9.298', '0.9.299', '0.9.300', '0.9.301', '0.9.302', '0.9.303', '0.9.304', '0.9.305', '0.9.306', '0.9.307', '0.9.308', '0.9.309', '0.9.310', '0.9.311', '0.9.312', '0.9.313', '0.9.314', '0.9.315', '0.9.316', '0.9.317', '0.9.318', '0.9.319', '0.9.320', '0.9.321', '0.9.322', '0.9.323', '0.9.324', '0.9.325', '0.9.326', '0.9.327', '0.9.328', '0.9.329', '0.9.330', '0.9.331', '0.9.332', '0.9.333', '0.9.334', '0.9.335', '0.9.336', '0.9.337', '0.9.338', '0.9.339', '0.9.340', '0.9.341', '0.9.342', '0.9.343', '0.9.344', '0.9.345', '0.9.346', '0.9.347', '0.9.348', '0.9.349', '0.9.350', '0.9.351', '0.9.352', '0.9.353', '0.9.354', '0.9.355', '0.9.356', '0.9.357', '0.9.358', '0.9.359', '0.9.360', '0.9.361', '0.9.362', '0.9.363', '0.9.364', '0.9.365', '0.9.366', '0.9.367', '0.9.368', '0.9.369', '0.9.370', '0.9.371', '0.9.372', '0.9.373', '0.9.374', '0.9.375', '0.9.376', '0.9.377', '0.9.378', '0.9.379', '0.9.380', '0.9.381', '0.9.382', '0.9.383', '0.9.384', '0.9.385', '0.9.386', '0.9.387', '0.9.388')) {
        Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath (Join-Path $repoRoot ('docs/acceptance/' + $acceptanceId + '.md')) -PathType Leaf) -Message "the acceptance record is missing: $acceptanceId"
    }
    Write-Output 'Smoke release: all 410 acceptance records are present.'
    Write-Output ''
    Write-Output "Automated smoke passed for $reportedVersion with $reportedTestCount tests."
    Write-Output ''
    Write-Output 'Manual Golden Journey checklist - record evidence in docs/acceptance/0.9.388.md:'
    Write-Output '   1. the application opens as a TTyForm'
    Write-Output '   2. an .lpr opens in ATSynEdit'
    Write-Output '   3. a supported save preserves encoding and line endings'
    Write-Output '   4. a dirty close offers Save, Discard and Cancel, and each behaves'
    Write-Output '   5. neither the compiler nor the program freezes the user interface'
    Write-Output '   6. a broken source yields a diagnostic that navigates to its location'
    Write-Output '   7. a successful source yields a runnable artifact and its output'
    Write-Output '   8. Stop waits for observed termination, and a child that ignores termination'
    Write-Output '      produces an explicit deadline-exceeded report rather than a hang'
    Write-Output '   9. the application depends on no SynEdit and no tycontrols_dt, and constructs'
    Write-Output '      exactly three TATSynEdit hosts - the split Code Views (G0-B exit:'
    Write-Output '      the one-editor assertion TheWorkbenchStillConstructsExactlyOneCodeEditor'
    Write-Output '      retires here by name, now pinning three editors plus three live views)'
    Write-Output '  10. the dependency checkouts retain their pre-existing status'
    Write-Output '  11. NOTICE.md covers every linked work and states the combined-work conclusion'
    Write-Output '  12. every finding in docs/status/0.9.0-progress.md carries a disposition'
    Write-Output '  13. the workbench opens into a Start Center that is visible without any action'
    Write-Output '  14. the Start Center renders only entries that work today, plus Toolchain Health'
    Write-Output '  15. with no compiler reachable at all, the workbench still opens and a .pas file'
    Write-Output '      opens, reads and edits'
    Write-Output '  16. discovery runs in the background; the window never freezes and the Toolchain'
    Write-Output '      Health row updates by itself'
    Write-Output '  17. removing lazbuild degrades nothing: Build stays Ready and only the lazbuild'
    Write-Output '      row reports its absence'
    Write-Output '  18. Bind Toolchain records the binding, the status bar names it, and it survives a'
    Write-Output '      restart'
    Write-Output '  19. several Documents open at once, each switchable from the strip, with the'
    Write-Output '      dirty marker following the document that is actually dirty'
    Write-Output '  20. Find shows its bar, finds a literal match, and moves the caret to it'
    Write-Output '  21. a killed process leaves a Recovery Center row naming the unsaved Document'
    Write-Output '  22. recovering it fills the editor and leaves it dirty; the file on disk is'
    Write-Output '      unchanged until the user saves'
    Write-Output '  23. a Workspace binding overrides the user-level default and survives a restart'
    Write-Output '  24. opening a file adopts its folder as the Workspace and remembers it as recent'
    Write-Output '  25. a .lpi opens as a Project and is not itself a Document; its main unit opens as one'
    Write-Output '  26. the Project Explorer lists every declared file and marks a missing one'
    Write-Output '  27. the status bar names the Project and the Build Mode Build will use'
    Write-Output '  28. Build invokes lazbuild and reports its diagnostics'
    Write-Output '  29. a diagnostic in a unit that is not open opens it and navigates'
    Write-Output '  30. a modified project unit is saved before the build starts, and a'
    Write-Output '      modified file outside the Project is NOT saved by it'
    Write-Output '  31. a malformed .lpi reports and leaves the Workspace usable'
    Write-Output '  32. opening a .lpi from the command line works'
    Write-Output '  33. closing the window three times never crashes'
    Write-Output '  34. the Outline lists the active document''s declarations and follows a'
    Write-Output '      document switch without being asked'
    Write-Output '  35. completion opens at the caret on Ctrl+J or Ctrl+Space, offers the scope''s'
    Write-Output '      own members before inherited ones, and filters by what is already typed'
    Write-Output '  36. accepting a completion inserts only the part not yet typed, and the key'
    Write-Output '      that accepted it never reaches the editor'
    Write-Output '  37. the popup dismisses without inserting anything when focus leaves it'
    Write-Output '  38. Definition navigates to a declaration in another unit of the Project'
    Write-Output '  39. References lists every occurrence across the Project, not only the open file'
    Write-Output '  40. the worker is a separate process, and killing it degrades the language'
    Write-Output '      features without disturbing the editor'
    Write-Output '  41. no language request blocks the window; typing stays responsive throughout'
    Write-Output '  42. a .lpg opens as a group: its targets list with per-target modes,'
    Write-Output '      and none of them enters the Document strip'
    Write-Output '  43. a .lpk opens as a package: its files list, a missing file is marked,'
    Write-Output '      and its required packages list'
    Write-Output '  44. a required-but-unprovided package appears as an unresolved node with'
    Write-Output '      repair text, and a workspace build naming it is refused while editing'
    Write-Output '      stays usable'
    Write-Output '  45. switching the configuration in the workspace bar restarts the worker'
    Write-Output '      with the new build mode and keeps every mirror'
    Write-Output '  46. applying a CPU/OS target names it in the status bar'
    Write-Output '  47. a named launch profile from the workspace sidecar runs its executable'
    Write-Output '      with its arguments, and a missing executable is refused with its path'
    Write-Output '  48. workspace search finds a needle across project units and package files,'
    Write-Output '      honours the graph scope, and navigates from a result row'
    Write-Output '  49. rename previews every file and span, commits atomically, refuses a'
    Write-Output '      stale version with nothing touched, and cancels cleanly'
    Write-Output '  50. killing the worker mid-row degrades the language features without'
    Write-Output '      losing edits, and the next request restarts it with every mirror'
    Write-Output '  51. the terminal opens as a labelled non-PTY console session, resizes,'
    Write-Output '      tails its transcript at the scrollback cap, and refuses a PTY'
    Write-Output '      demand with its reason instead of degrading silently'
    Write-Output '  52. a declared task runs to completion from the Tasks view, and Stop'
    Write-Output '      settles a runaway through interrupt, graceful close and tree kill'
    Write-Output '  53. file, hunk and additive-line stage reach the index, and a commit'
    Write-Output '      with a dirty open document refuses naming the path while an'
    Write-Output '      unrelated dirty document never blocks the commit'
    Write-Output '  54. pull fast-forwards and reloads the clean document, and pull'
    Write-Output '      against a dirty document refuses with both copies intact'
    Write-Output '  55. a diverged pull resolves as text, a .pas result gates on reparse,'
    Write-Output '      an .lfm result gates on marker clearance plus syntax, and a'
    Write-Output '      .pas/.lfm pair groups as one module'
    Write-Output '  56. package health names the loop, the missing path and both owners'
    Write-Output '      with repair links, and a healthy graph reports clean'
    Write-Output '  57. local deploy copies byte-identical and reports its location, and'
    Write-Output '      a missing provider reports buildable-but-not-runnable before'
    Write-Output '      spawning anything'
    Write-Output '  58. a killed task tree reaps the outliving grandchild, Stop covers'
    Write-Output '      terminal sessions and task runs, and the status names branch,'
    Write-Output '      ahead/behind, task state and deploy target'
    Write-Output '  59. the Start Center offers create from Template, and the template'
    Write-Output '      browser previews tree, diffs, conflicts and Post Actions'
    Write-Output '  60. a console project and a unit create from a template through'
    Write-Output '      preview and commit, and a late failure rolls back to'
    Write-Output '      identical bytes'
    Write-Output '  61. a snippet expands as document text with tab-stop navigation,'
    Write-Output '      never writing a file or touching the Project graph'
    Write-Output '  62. F1 on a workspace symbol opens its help, F1 on an RTL symbol'
    Write-Output '      opens the cached source, and an unknown symbol falls back'
    Write-Output '      through declaration, source, inherited members, related API'
    Write-Output '      and text search in order'
    Write-Output '  63. the API Explorer projects package, unit, type and member with'
    Write-Output '      signatures, visibility, inheritance and navigation to a member'
    Write-Output '  64. FPDoc skeleton inserts at the right node, preview renders the'
    Write-Output '      active revision, coverage names every undocumented symbol,'
    Write-Output '      and the formal build names its failing node'
    Write-Output '  65. Golden Journeys 1-3, 7 and the professional-workspace plus'
    Write-Output '      daily-engineering loops still pass by hand'
    Write-Output '  66. one unit splits into three Views, an edit in one converges all'
    Write-Output '      three on one version with one Undo history, and no refresh'
    Write-Output '      steals editor focus'
    Write-Output '  67. closing one View leaves the Document open with the survivors'
    Write-Output '      still committing exactly once'
    Write-Output '  68. a dirty Document whose file changed on disk reconciles by'
    Write-Output '      base/local/remote comparison with the overlapping-edit shape,'
    Write-Output '      losing neither side'
    Write-Output '  69. the maximized workbench shows exactly one Results Shelf page behind'
    Write-Output '      ten tab buttons, every bottom memo one click away, collapse hiding'
    Write-Output '      all ten and restoring the selection'
    Write-Output '  70. the left Navigator and the right Search/Rename sidebars collapse and'
    Write-Output '      restore with their splitters, the Code host keeping the remainder'
    Write-Output '      in all four combinations with the majority of the client area'
    Write-Output '  71. the shelf selection plus all three collapsed flags survive a restart'
    Write-Output '      through the four layout.* settings keys, an unknown page falling'
    Write-Output '      back to output and corrupt booleans reading as defaults'
    Write-Output '  72. the 18-memo census still holds with hidden shelf memos addressable,'
    Write-Output '      the G0-B exit corpus still runs, and G0-D stays open with R1 requested'
    Write-Output '  73. a TyControls application creates from the template through preview'
    Write-Output '      and commit, and its form LFM loads in the designer host'
    Write-Output '  74. opening the generated form shows Code plus Design side by side'
    Write-Output '      with matching Frame and Scene revisions on the poll tick'
    Write-Output '  75. a move plus property prepare reaches the host and commits through'
    Write-Output '      the version-checked document path, a stale prepare refusing'
    Write-Output '  76. killing the designer host degrades the view with Restart, Previous'
    Write-Output '      Profile and Safe Mode offers, and recovery keeps the last'
    Write-Output '      accepted LFM revision with the .lfm bytes unchanged'
    Write-Output '  77. switching the host Profile needs no IDE restart, rollback'
    Write-Output '      restores the previous profile, and the SessionId stays stable'
    Write-Output '  78. Journey 4 opens its first leg: create the TyControls RAD'
    Write-Output '      application, open its form in the host, see matching revisions,'
    Write-Output '      prepare a change, kill the host, watch the session recover'
    Write-Output '  79. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.1.9 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  80. Journey 4 grows its third leg: invoke the empty OnClick event,'
    Write-Output '      land on the new method in the Code View with Design still'
    Write-Output '      visible, rename the button with Pascal plus LFM in one undo,'
    Write-Output '      open a form with a missing class and see Unresolved instead'
    Write-Output '      of damage'
    Write-Output '  81. Journey 4 grows its fourth leg: install a local design-time .lpk'
    Write-Output '      while the IDE runs, watch only a new Host profile compile, see'
    Write-Output '      the component in the Palette, place it on a real TTyForm, save,'
    Write-Output '      build, run; then break the package and watch the rollback keep'
    Write-Output '      the prior generation alive with the main IDE never restarting'
    Write-Output '  82. Journey 7 opens its debug leg: launch a built console program'
    Write-Output '      under the adapter, break on a source line, inspect stack plus'
    Write-Output '      locals plus watches, continue and terminate'
    Write-Output '  83. kill the adapter and watch the session fail with fate reported'
    Write-Output '      and Documents untouched, the main IDE never restarting'
    Write-Output '  84. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.3.0 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  85. Journey 7 grows its test leg: discover the workspace FPCUnit'
    Write-Output '      suite, run all plus selected plus failed, inspect a failure'
    Write-Output '      with source navigation, debug the selected test with the Debug'
    Write-Output '      Session linked, keep history plus line coverage'
    Write-Output '  86. kill the adapter mid-run and watch completed results stay with'
    Write-Output '      the IDE alive, the main workbench never restarting'
    Write-Output '  87. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.3.1 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  88. Journey 7 grows its diagnose leg: profile a built console program'
    Write-Output '      for CPU plus memory, capture a HeapTrc leak with source'
    Write-Output '      navigation, import a crash trace with stacks, compare two'
    Write-Output '      compatible sessions with noise warnings, export a redacted'
    Write-Output '      bundle; then kill the collector mid-run and watch partial data'
    Write-Output '      stay with the IDE alive'
    Write-Output '  89. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.3.2 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  90. install the demo extension with no native code entering the main'
    Write-Output '      IDE, invoke its command, render its remote view, answer a'
    Write-Output '      provider request; then crash it into quarantine and roll an'
    Write-Output '      update back, with Documents intact and the IDE alive'
    Write-Output '  91. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.4.0 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  92. scaffold the demo extension from the SDK template, generate and diff'
    Write-Output '      its bindings, launch it under the isolated dev profile, inspect'
    Write-Output '      its redacted RPC trace, run its contract suite against the mock'
    Write-Output '      broker, and describe launch plus attach, with Documents untouched'
    Write-Output '      and the main IDE never restarting'
    Write-Output '  93. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.4.1 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  94. route two Workspaces through the Broker, bind two Toolchains without'
    Write-Output '      silent moves, run CLI doctor plus build plus test with JSON, open'
    Write-Output '      portable plus Temporary Profile plus Safe Modes, migrate with'
    Write-Output '      rollback, export a redacted bundle, with Documents intact and dirty'
    Write-Output '      state never lost'
    Write-Output '  95. Golden Journeys 1-3, 7-9 plus the 0.1.5-0.9.0 loops still pass so'
    Write-Output '      far as automation plus real-binary launches reach'
    Write-Output '  96. the Command Center lists every shipped command with reason,'
    Write-Output '      filters workbench.build to one row, invokes Start Center through'
    Write-Output '      the same button handler, and dismisses without opening a document'
    Write-Output '  97. the Command Center finds a Project unit plus a top-level Workspace'
    Write-Output '      file by typed query and opens the file through the same'
    Write-Output '      invocation the button path uses'
    Write-Output '  98. the Operation Center lists the active build with state,'
    Write-Output '      requests cancel through the stop path, and dismisses'
    Write-Output '      without terminating the operation'
    Write-Output '  99. the Operation Center nests Compile Packages plus Link under'
    Write-Output '      the Build with the derived 62 aggregate, refuses the'
    Write-Output '      conflicting Toolchain claim, retains channel events under'
    Write-Output '      the bound, and dismisses without terminating anything'
    Write-Output ' 100. the Notification Center coalesces three posts of one key'
    Write-Output '      to one row with three occurrences, acknowledges through'
    Write-Output '      the invoke path, and dismisses without acknowledging'
    Write-Output ' 101. the keybinding viewer lists every shipped command with'
    Write-Output '      its default chord or unbound, surfaces a seeded conflict'
    Write-Output '      naming winner plus loser, and dismisses without'
    Write-Output '      rebinding anything'
    Write-Output ' 102. a failed build finishes its Operation as Failed and posts'
    Write-Output '      one coalesced notification, a passing build plus a clean'
    Write-Output '      or stopped run finish quietly, and Stop plus restart'
    Write-Output '      never double-posts'
    Write-Output ' 103. a passing build toasts once with no row and no shelf'
    Write-Output '      change, a failed build reveals Output without moving'
    Write-Output '      focus and posts no toast, and the status names counts'
    Write-Output '      after failure while matching the controller when quiet'
    Write-Output ' 104. the Command Center finds a declaration in the active document'
    Write-Output '      by typed query and navigates to its line through the same'
    Write-Output '      invocation the button path uses, with an empty outline'
    Write-Output '      listing no symbol rows'
    Write-Output ' 105. the Command Center finds an open project plus package by'
    Write-Output '      typed query and opens each through the same invocation'
    Write-Output '      the button path uses, with an empty graph listing'
    Write-Output '      no project or package rows'
    Write-Output ' 106. the Command Center finds a registered template plus a staged'
    Write-Output '      API member by typed query, selects the template plus opens'
    Write-Output '      the member through the same invocation the button path uses,'
    Write-Output '      with empty catalogs listing no template or API rows'
    Write-Output ' 107. an outline arrival feeds the explorer under the file''s unit,'
    Write-Output '      a re-feed after an edit replaces moved members without'
    Write-Output '      duplicating, and the Command Center lists the fed member'
    Write-Output '      as one workspace row with the new line'
    Write-Output ' 108. a `ws:` query lists only workspace rows, an uppercase'
    Write-Output '      prefix matches, an unknown prefix still searches, and'
    Write-Output '      ordinary text without a prefix is unchanged'
    Write-Output ' 109. the Context Bar names Startup plus Configuration plus'
    Write-Output '      Target plus Toolchain plus Launch Profile, a group lists'
    Write-Output '      its targets with the first selected, a document switch'
    Write-Output '      keeps Target plus Profile, a single choice collapses while'
    Write-Output '      staying inspectable in the status, and selecting a profile'
    Write-Output '      never starts a process'
    Write-Output ''
    Write-Output 'Golden Journey 2 no-op round trip (spec 30.3) - drive it with:'
    Write-Output '  tools\\roundtrip-lpi.ps1 -Mode Prepare'
    Write-Output '  ...open the staged build_modes.lpi, change nothing, Save All, close...'
    Write-Output '  tools\\roundtrip-lpi.ps1 -Mode Compare'
    exit 0
}
finally {
    Pop-Location
    if (Test-Path -LiteralPath $smokeRoot) {
        Remove-Item -Recurse -Force -LiteralPath $smokeRoot
    }
}









