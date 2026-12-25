[CmdletBinding()]
param(
    [string]$Version,
    [string]$LazBuild = 'lazbuild.exe',
    [string]$Fpc = 'fpc.exe',
    [string]$BuildMode = 'Debug',
    [switch]$SkipRelease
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
. (Join-Path $PSScriptRoot 'lib/TyFPCode.Build.ps1')

function Read-TyFPCodeCapturedOutput {
    param(
        [Parameter(Mandatory)] [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return ''
    }
    $capturedText = Get-Content -Raw -LiteralPath $Path
    if ($null -eq $capturedText) {
        return ''
    }
    return $capturedText
}

function Get-TyFPCodeCodeWithoutStrings {
    param(
        [Parameter(Mandatory)] [string]$Path
    )

    return ((Get-Content -Raw -Encoding UTF8 -LiteralPath $Path) -replace "'(''|[^'])*'", '')
}

function Assert-TyFPCodeNothingNames {
    param(
        [Parameter(Mandatory)] [string[]]$Roots,
        [Parameter(Mandatory)] [string]$Pattern,
        [Parameter(Mandatory)] [string]$Rule,
        [string]$Exempt = ''
    )

    $leaks = @()
    foreach ($sourceFile in (Get-ChildItem -Path $Roots -Recurse -File | Where-Object { $_.Extension -in @('.pas', '.lpr') })) {
        if (($Exempt -ne '') -and ($sourceFile.Name -eq $Exempt)) {
            continue
        }
        if ((Get-TyFPCodeCodeWithoutStrings -Path $sourceFile.FullName) -match $Pattern) {
            $leaks += $sourceFile.FullName
        }
    }
    Assert-TyFPCodeSmoke -Condition ($leaks.Count -eq 0) -Message ($Rule + ': ' + ($leaks -join ', '))
    Write-Output "Smoke boundary: $Rule."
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
    $processResult = [pscustomobject]@{
        ExitCode = $childProcess.ExitCode
        Text = (Read-TyFPCodeCapturedOutput -Path $standardOutputPath)
        ErrorText = (Read-TyFPCodeCapturedOutput -Path $standardErrorPath)
    }
    if ($processResult.ExitCode -ne 0) {
        Write-Host "$FilePath exited with code $($processResult.ExitCode) and said: $($processResult.Text) $($processResult.ErrorText)"
    }
    return $processResult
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
Assert-TyFPCodeCheckoutDepth -RepoRoot $repoRoot
$smokeRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('tyfpcode smoke ' + [guid]::NewGuid())
New-Item -ItemType Directory -Force $smokeRoot | Out-Null
Push-Location $repoRoot
try {
    $progressPath = Join-Path $repoRoot 'docs/status/current.md'
    $recordedTestCount = Get-TyFPCodeRecordedTestCount -StatusPath $progressPath
    Write-Output "Smoke baseline: the recorded test count is $recordedTestCount."

    $declaredVersion = Get-TyFPCodeProjectVersion -ProjectPath (Join-Path $repoRoot 'ide/tyfpcode.lpi')
    Write-Output "Smoke baseline: the application project declares $declaredVersion."
    if ([string]::IsNullOrWhiteSpace($Version)) {
        $Version = $declaredVersion
    }
    Assert-TyFPCodeSmoke -Condition ($declaredVersion -eq $Version) -Message "the application project declares $declaredVersion, expected $Version"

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

    Assert-TyFPCodeSubmodulesPresent -RepoRoot $repoRoot
    $binDirectory = Join-Path $repoRoot (Join-Path 'build' (Join-Path $BuildMode 'bin'))

    & (Join-Path $repoRoot 'tools/build.ps1') -LazBuild $LazBuild -BuildMode $BuildMode
    $buildExitCode = $LASTEXITCODE
    Assert-TyFPCodeSmoke -Condition ($buildExitCode -eq 0) -Message "the application build exited with code $buildExitCode"

    $applicationPath = Join-Path $binDirectory 'tyfpcode.exe'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $applicationPath -PathType Leaf) -Message "the application binary is missing: $applicationPath"

    $testOutput = & (Join-Path $repoRoot 'tools/test.ps1') -LazBuild $LazBuild -BuildMode $BuildMode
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

    foreach ($toolingSuiteName in @('test-build.ps1', 'test-gate.ps1')) {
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
    $reportedVersion = '{0}.{1}.{2}.{3}' -f $Matches[1], $Matches[2], $Matches[3], $Matches[4]
    Assert-TyFPCodeSmoke -Condition ($reportedVersion -eq $declaredVersion) -Message "--version reported $reportedVersion, which is not what the project declares: $declaredVersion"
    $expectedRevision = Get-TyFPCodeGitRevision -RepoRoot $repoRoot
    Assert-TyFPCodeSmoke -Condition ($reportedVersionLine -match [regex]::Escape("git $expectedRevision")) -Message "--version reported $reportedVersionLine, which does not carry the revision $expectedRevision"
    $expectedFingerprint = Get-TyFPCodeDependencyFingerprint -RepoRoot $repoRoot
    Assert-TyFPCodeSmoke -Condition ($reportedVersionLine -match [regex]::Escape("dependencies $expectedFingerprint")) -Message "--version reported $reportedVersionLine, which does not carry the fingerprint $expectedFingerprint"
    Write-Output "Smoke version: the delivered binary reports $reportedVersionLine"

    $userDataRoot = Join-Path $env:LOCALAPPDATA 'tyfpcode'
    $userDataBefore = @(if (Test-Path -LiteralPath $userDataRoot) { Get-ChildItem -LiteralPath $userDataRoot -Recurse -File | ForEach-Object { $_.FullName + '|' + $_.Length } } else { @() })
    $secondVersionResult = Invoke-TyFPCodeDetachedProcess -FilePath $applicationPath -WorkDirectory $smokeRoot -Arguments @('--version')
    Assert-TyFPCodeSmoke -Condition ($secondVersionResult.ExitCode -eq 0) -Message "--version exited with code $($secondVersionResult.ExitCode) on its second invocation"
    $userDataAfter = @(if (Test-Path -LiteralPath $userDataRoot) { Get-ChildItem -LiteralPath $userDataRoot -Recurse -File | ForEach-Object { $_.FullName + '|' + $_.Length } } else { @() })
    Assert-TyFPCodeSmoke -Condition (($userDataBefore -join ';') -eq ($userDataAfter -join ';')) -Message 'a --version invocation must not write user state'
    Write-Output 'Smoke bootstrap: --version writes no user state.'

    $noticeText = Get-Content -Raw -LiteralPath (Join-Path $repoRoot 'NOTICE.md')
    foreach ($linkedWork in @('TyControls', 'ATSynEdit', 'BGRABitmap', 'EncConv', 'ATFlatControls')) {
        Assert-TyFPCodeSmoke -Condition ($noticeText -match [regex]::Escape($linkedWork)) -Message "the notice manifest does not cover $linkedWork"
    }
    $pinnedWorks = @(Get-Content -LiteralPath (Join-Path $repoRoot '.gitmodules') | Where-Object { $_ -match '^\[submodule ' })
    Assert-TyFPCodeSmoke -Condition ($pinnedWorks.Count -eq 5) -Message "the repository pins $($pinnedWorks.Count) works; the notice manifest covers 5"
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

    if (-not $SkipRelease) {
        & (Join-Path $repoRoot 'tools/build.ps1') -LazBuild $LazBuild -BuildMode Release | Out-Null
        Assert-TyFPCodeSmoke -Condition ($LASTEXITCODE -eq 0) -Message "the release build exited with code $LASTEXITCODE"
        $releaseBinary = Join-Path $repoRoot 'build/Release/bin/tyfpcode.exe'
        Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $releaseBinary -PathType Leaf) -Message "the release binary is missing: $releaseBinary"
        $releaseStamp = Invoke-TyFPCodeDetachedProcess -FilePath $releaseBinary -WorkDirectory $smokeRoot -Arguments @('--version')
        Assert-TyFPCodeSmoke -Condition ($releaseStamp.ExitCode -eq 0) -Message "the release binary failed to report its version: $($releaseStamp.ExitCode)"
        Assert-TyFPCodeSmoke -Condition ($releaseStamp.Text -match [regex]::Escape($Version)) -Message "the release binary reports $($releaseStamp.Text), expected $Version"
        Write-Output 'Smoke build: the release binary builds and reports the declared version.'
    }

    $selfTests = @(
        @{ Name = 'tyfpcode-langworker'; Arguments = @('--selftest'); Expect = @('tyfpcode-lang 1', 'codetools linked: TRUE') },
        @{ Name = 'tyfpcode-docworker'; Arguments = @('--selftest'); Expect = @('tyfpcode-doc 1', 'codetools linked: FALSE') },
        @{ Name = 'tyfpcode-designerhost'; Arguments = @('--selftest'); Expect = @('DESIGNERHOST-ROUNDTRIP MATCH', 'problems=0', 'class=TTyForm', 'class=TTyButton') },
        @{ Name = 'tyfpcode-debugadapter'; Arguments = @('--selftest'); Expect = @('tyfpcode-debug 1') },
        @{ Name = 'tyfpcode-testadapter'; Arguments = @('--selftest'); Expect = @('tyfpcode-test 1') },
        @{ Name = 'tyfpcode-diagcollector'; Arguments = @('--selftest'); Expect = @('tyfpcode-diag 1') },
        @{ Name = 'tyfpcode-extdemo'; Arguments = @('--selftest'); Expect = @('tyfpcode-ext 1') },
        @{ Name = 'tyfpcode-cli'; Arguments = @('--selftest'); Expect = @('tyfpcode-cli 1', 'headless linked') },
        @{ Name = 'tyfpcode-cli'; Arguments = @('doctor', '--json'); Expect = @('"status":"ok"') },
        @{ Name = 'tyfpcode-cli'; Arguments = @('gates', '--json'); Expect = @('"v":1', '"command":"gates"') }
    )
    foreach ($selfTest in $selfTests) {
        $programPath = Join-Path $binDirectory ($selfTest.Name + '.exe')
        Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $programPath -PathType Leaf) -Message "the program is missing: $programPath"
        $selfTestResult = Invoke-TyFPCodeDetachedProcess -FilePath $programPath -WorkDirectory $smokeRoot -Arguments $selfTest.Arguments
        $selfTestName = '{0} {1}' -f $selfTest.Name, ($selfTest.Arguments -join ' ')
        Assert-TyFPCodeSmoke -Condition ($selfTestResult.ExitCode -eq 0) -Message "$selfTestName exited with code $($selfTestResult.ExitCode)"
        foreach ($expected in $selfTest.Expect) {
            Assert-TyFPCodeSmoke -Condition ($selfTestResult.Text -match [regex]::Escape($expected)) -Message "$selfTestName does not report '$expected': $($selfTestResult.Text)"
        }
        Write-Output "Smoke program: $selfTestName holds."
    }
    $designerCrash = Invoke-TyFPCodeDetachedProcess -FilePath (Join-Path $binDirectory 'tyfpcode-designerhost.exe') -WorkDirectory $smokeRoot -Arguments @('--crash')
    Assert-TyFPCodeSmoke -Condition ($designerCrash.ExitCode -ne 0) -Message 'the designer host crash flag exited zero, so it cannot prove recovery'

    $productRoots = @((Join-Path $repoRoot 'src'), (Join-Path $repoRoot 'ide'))
    $codeToolsNames = '\bCodeTools\b|\bCodeToolBoss\b|\bCodeToolManager\b|\bCodeCache\b|\bFindDeclarationTool\b|\bIdentCompletionTool\b|\bPascalParserTool\b'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern $codeToolsNames -Rule 'CodeTools stays inside worker/, a licence boundary'
    Assert-TyFPCodeNothingNames -Roots (Join-Path $repoRoot 'worker/docworker') -Pattern $codeToolsNames -Rule 'the documentation worker links no CodeTools'
    Assert-TyFPCodeNothingNames -Roots (Join-Path $repoRoot 'src/core') -Pattern '\btyfpcode\.(?!core\.|version\.inc\b)[a-z]+\.[a-z]+' -Rule 'src/core names only src/core'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern 'tyfpcode\.designerhost\.[a-z]+' -Rule 'the designer host units stay inside worker/'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern '\b(PropEdits|ComponentEditors|FormEditingIntf|LazIDEIntf|IDEOptEditorIntf)\b' -Rule 'the design-time interfaces of Lazarus stay inside worker/'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern 'tyfpcode\.debugadapter\.engine|FpDebug|GDBMI|DbgInfo' -Rule 'debugger backends stay inside worker/'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern 'tyfpcode\.testadapter\.engine|TyTestBridge' -Rule 'the test provider stays inside worker/'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern 'tyfpcode\.diagcollector\.engine|TTyDiagCollectorEngine' -Rule 'the diagnostics provider stays inside worker/'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern 'tyfpcode\.extdemo\.engine|TTyExtDemoEngine' -Rule 'extension backends stay inside worker/'
    Assert-TyFPCodeNothingNames -Roots (Join-Path $repoRoot 'worker/cli') -Pattern '\b(Forms|Controls|Graphics|Dialogs|ATSynEdit|tyControls|TTyForm|TATSynEdit)\b' -Rule 'the CLI stays headless'
    Assert-TyFPCodeNothingNames -Roots $productRoots -Pattern 'CreatePseudoConsole|ResizePseudoConsole|ClosePseudoConsole' -Exempt 'tyfpcode.term.session.pas' -Rule 'ConPTY stays in the terminal session provider'
    $nativeControls = @(Find-TyFPCodeNativeControl -Roots @((Join-Path $repoRoot 'ide'), (Join-Path $repoRoot 'src/ui')))
    Assert-TyFPCodeSmoke -Condition ($nativeControls.Count -eq 0) -Message ('the window uses TyControls, never native LCL controls: ' + ($nativeControls -join ', '))
    Write-Output 'Smoke boundary: the window uses TyControls, never native LCL controls.'
    $memoExceptions = @('OutputMemo', 'MergeMemo', 'MergeResultMemo', 'ExplorerMemo', 'MessageMemo')
    $strayMemos = @(Find-TyFPCodeMemoView -Roots @((Join-Path $repoRoot 'ide'), (Join-Path $repoRoot 'src/ui')) -Exceptions $memoExceptions)
    Assert-TyFPCodeSmoke -Condition ($strayMemos.Count -eq 0) -Message ('A view writes into a memo outside the exception list: ' + ($strayMemos -join ', '))
    Write-Output 'Smoke boundary: only the listed text views write into a memo.'

    $localizedLeaks = @()
    foreach ($localizedUnit in @('src/ui/tyfpcode.ui.outlineview.pas', 'src/ui/tyfpcode.ui.outlineframe.pas')) {
        $localizedText = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $repoRoot $localizedUnit)
        $localizedCode = $localizedText -replace '(?ms)^resourcestring\b.*?^(?=const|type|var|function|procedure|implementation)', ''
        if ($localizedCode -match "'[^']*[A-Za-z][^']*'") {
            $localizedLeaks += "$localizedUnit has $($Matches[0])"
        }
    }
    Assert-TyFPCodeSmoke -Condition ($localizedLeaks.Count -eq 0) -Message ("a localized unit carries a literal string; use resourcestring: " + ($localizedLeaks -join ', '))
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath (Join-Path $repoRoot 'languages/tyfpcode.ui.outlineview.zh_CN.po') -PathType Leaf) -Message 'the Simplified Chinese catalog is missing'
    Write-Output 'Smoke boundary: localized units carry no literal strings.'

    $licenseManifestPath = Join-Path $repoRoot 'docs/licenses/manifest.json'
    Assert-TyFPCodeSmoke -Condition (Test-Path -LiteralPath $licenseManifestPath -PathType Leaf) -Message "the generated license manifest is missing: $licenseManifestPath"
    $licenseManifest = Get-Content -Raw -LiteralPath $licenseManifestPath | ConvertFrom-Json
    Assert-TyFPCodeSmoke -Condition ($licenseManifest.schema -eq 'tyfpcode-license-manifest/v1') -Message 'the license manifest names no schema'
    $manifestWorks = @($licenseManifest.works | ForEach-Object { $_.id })
    foreach ($linkedWork in @('TyControls', 'ATSynEdit', 'BGRABitmap', 'EncConv', 'ATFlatControls')) {
        Assert-TyFPCodeSmoke -Condition ($manifestWorks -contains $linkedWork) -Message "the license manifest does not cover $linkedWork"
    }
    foreach ($relativeProject in (Get-TyFPCodeApplicationProject)) {
        $manifestBinary = ([System.IO.Path]::GetFileNameWithoutExtension($relativeProject) -replace '^tyfpcode\.', 'tyfpcode-') + '.exe'
        Assert-TyFPCodeSmoke -Condition ($licenseManifest.binaries -contains $manifestBinary) -Message "the license manifest does not cover $manifestBinary"
    }
    Assert-TyFPCodeSmoke -Condition ($licenseManifest.conclusion -match 'combined-work conclusion') -Message 'the license manifest carries no combined-work conclusion'
    $manifestFingerprint = Get-TyFPCodeDependencyFingerprint -RepoRoot $repoRoot
    Assert-TyFPCodeSmoke -Condition ($licenseManifest.dependencyFingerprint -eq $manifestFingerprint) -Message 'the license manifest fingerprint is stale against the submodule pins; run tools/generate-license-manifest.ps1'
    Write-Output 'Smoke licensing: the manifest covers every pinned work and every binary.'

    Write-Output ''
    Write-Output "Automated gate passed for $reportedVersion with $reportedTestCount tests."
    Write-Output 'Before accepting a stage, drive the real window: docs/acceptance/manual-checklist.md.'
    exit 0
}
finally {
    Pop-Location
    if (Test-Path -LiteralPath $smokeRoot) {
        Remove-Item -Recurse -Force -LiteralPath $smokeRoot
    }
}
