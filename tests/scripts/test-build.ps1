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

function Invoke-EntryPoint {
    param([string]$WorkDirectory, [string]$Script, [string[]]$Arguments)

    $startInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $startInfo.FileName = (Get-Process -Id $PID).Path
    $startInfo.WorkingDirectory = $WorkDirectory
    $startInfo.UseShellExecute = $false
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.Arguments = ConvertTo-ProcessArgumentString -Arguments (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script) + $Arguments)
    $process = [System.Diagnostics.Process]::Start($startInfo)
    $errorTask = $process.StandardError.ReadToEndAsync()
    $outputText = $process.StandardOutput.ReadToEnd()
    $process.WaitForExit()
    return [pscustomobject]@{ ExitCode = $process.ExitCode; Text = $outputText + $errorTask.Result }
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1')

$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tyfpcode build test " + [guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    $configRepo = 'C:\checkout with spaces\TyFPCode'
    $savedConfigVariable = $env:TYFPCODE_LAZARUS_CONFIG
    try {
        Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo) (Join-Path $configRepo 'build/lazarus-config') 'Without the variable the configuration lives inside the checkout'

        $sharedConfig = 'D:\Conf with spaces\TyFPCode'
        $env:TYFPCODE_LAZARUS_CONFIG = $sharedConfig
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo) $sharedConfig 'The variable relocates the configuration'

        $env:TYFPCODE_LAZARUS_CONFIG = '   '
        Assert-Equal (Get-TyFPCodeLazarusConfigPath -RepoRoot $configRepo) (Join-Path $configRepo 'build/lazarus-config') 'A blank variable is treated as unset'
    }
    finally {
        if ($null -eq $savedConfigVariable) { Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue }
        else { $env:TYFPCODE_LAZARUS_CONFIG = $savedConfigVariable }
    }

    Assert-TyFPCodeCheckoutDepth -RepoRoot ('C:\' + ('r' * 107))
    Assert-Throws { Assert-TyFPCodeCheckoutDepth -RepoRoot ('C:\' + ('r' * 108)) } 'too deep for FPC'

    Assert-Throws { Assert-TyFPCodeSubmodulesPresent -RepoRoot (Join-Path $testRoot 'no checkout') } 'git submodule update --init'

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
    Assert-Equal (Test-Path -LiteralPath (Join-Path $firstTarget 'tyfpcode.core.document.ppu')) $true 'Unrelated units must survive'
    Assert-Equal (@(Clear-TyFPCodeVersionUnitCache -UnitCacheDirectory (Join-Path $testRoot 'absent cache'))).Count 0 'A missing unit cache is not an error'

    $statusPath = Join-Path $testRoot 'current.md'
    Set-Content -LiteralPath $statusPath -Value @('Test count: 7', '', 'Test count: 11')
    Assert-Equal (Get-TyFPCodeRecordedTestCount -StatusPath $statusPath) 11 'The last Test count line is the floor'

    $projectRoot = Join-Path $testRoot 'project files'
    New-Item -ItemType Directory -Force $projectRoot | Out-Null
    $versionedProject = Join-Path $projectRoot 'versioned.lpi'
    Set-Content -LiteralPath $versionedProject -Value '<CONFIG><ProjectOptions><VersionInfo><UseVersionInfo Value="True"/><MajorVersionNr Value="1"/><MinorVersionNr Value="2"/><RevisionNr Value="3"/><BuildNr Value="4"/></VersionInfo></ProjectOptions></CONFIG>'
    Assert-Equal (Get-TyFPCodeProjectVersion -ProjectPath $versionedProject) '1.2.3.4' 'The project file is the source of the version'
    $sparseProject = Join-Path $projectRoot 'sparse.lpi'
    Set-Content -LiteralPath $sparseProject -Value '<CONFIG><ProjectOptions><VersionInfo><MinorVersionNr Value="9"/></VersionInfo></ProjectOptions></CONFIG>'
    Assert-Equal (Get-TyFPCodeProjectVersion -ProjectPath $sparseProject) '0.9.0.0' 'An absent field is zero, which is how the IDE omits it'
    $versionlessProject = Join-Path $projectRoot 'versionless.lpi'
    Set-Content -LiteralPath $versionlessProject -Value '<CONFIG><ProjectOptions/></CONFIG>'
    Assert-Throws { Get-TyFPCodeProjectVersion -ProjectPath $versionlessProject } 'declares no version'

    Assert-Equal (Get-TyFPCodeDependencyFingerprint -RepoRoot $repoRoot).Length 64 'The dependency fingerprint is a SHA-256 of the submodule pins'

    $entryRoot = Join-Path $testRoot 'entry point'
    $entryTools = Join-Path $entryRoot 'tools'
    $entryLib = Join-Path $entryTools 'lib'
    $entryFakes = Join-Path $entryRoot 'fakes'
    New-Item -ItemType Directory -Force $entryLib, $entryFakes, (Join-Path $entryRoot 'deps/tycontrols') | Out-Null
    Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1') -Destination (Join-Path $entryLib 'TyFPCode.Build.ps1')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/build.ps1') -Destination (Join-Path $entryTools 'build.ps1')
    Set-Content -LiteralPath (Join-Path $entryRoot 'deps/tycontrols/tycontrols.lpk') -Value '<CONFIG/>'
    foreach ($relativeProject in (Get-TyFPCodeApplicationProject)) {
        $entryProject = Join-Path $entryRoot $relativeProject
        New-Item -ItemType Directory -Force (Split-Path -Parent $entryProject) | Out-Null
        Copy-Item -LiteralPath $versionedProject -Destination $entryProject
    }

    $fakeSource = Join-Path $entryFakes 'fake.pas'
    $fakeLazBuild = Join-Path $entryFakes 'fake lazbuild.exe'
    Set-Content -LiteralPath $fakeSource -Value @('program fake;', 'var i: Integer;', 'begin', '  WriteLn(''fake LazBuild output'');', '  for i := 1 to ParamCount do WriteLn(''arg='', ParamStr(i));', 'end.')
    & fpc "-o$fakeLazBuild" $fakeSource | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'The fake LazBuild fixture must compile.' }

    $passing = Invoke-EntryPoint -WorkDirectory $entryRoot -Script (Join-Path $entryTools 'build.ps1') -Arguments @('-LazBuild', $fakeLazBuild, '-BuildMode', 'Release')
    Assert-Equal $passing.ExitCode 0 "The build entry point must reach LazBuild: $($passing.Text)"
    $logPath = Join-Path $entryRoot 'build/logs/build-1.2.3.4-Release.log'
    Assert-Equal (Test-Path -LiteralPath $logPath -PathType Leaf) $true 'The build names its log after the version and the mode'
    $logText = Get-Content -Raw -LiteralPath $logPath
    foreach ($relativeProject in (Get-TyFPCodeApplicationProject)) {
        if ($logText -notmatch [regex]::Escape("arg=$relativeProject")) { throw "The build must compile $relativeProject" }
    }
    if ($logText -notmatch 'arg=--bm=Release') { throw 'The build must pass the requested mode' }
    if ($logText -match 'arg=--add-package-link') { throw 'Registering a pin is not part of the build log' }
    Assert-Equal (Test-Path -LiteralPath (Join-Path $entryRoot 'build/Release/stamp.txt') -PathType Leaf) $true 'A finished build records its stamp'

    $failingSource = Join-Path $entryFakes 'failing.pas'
    $failingLazBuild = Join-Path $entryFakes 'failing lazbuild.exe'
    Set-Content -LiteralPath $failingSource -Value @('program failing;', 'begin', '  WriteLn(StdErr, ''fake LazBuild diagnostic on stderr'');', '  Halt(3);', 'end.')
    & fpc "-o$failingLazBuild" $failingSource | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'The failing LazBuild fixture must compile.' }

    $env:TYFPCODE_LAZARUS_CONFIG = Join-Path $entryRoot 'developer config'
    $failing = Invoke-EntryPoint -WorkDirectory $entryRoot -Script (Join-Path $entryTools 'build.ps1') -Arguments @('-LazBuild', $failingLazBuild)
    Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
    Assert-Equal $failing.ExitCode 3 'The build must propagate a failing LazBuild exit code'
    $failingLog = Get-Content -Raw -LiteralPath (Join-Path $entryRoot 'build/logs/build-1.2.3.4-Debug.log')
    if ($failingLog -notmatch 'fake LazBuild diagnostic on stderr') {
        throw 'The build log must retain what a failing LazBuild wrote to standard error.'
    }
    if ($failingLog -match 'worker') {
        throw 'The build must stop at the first project that fails.'
    }
    Assert-Equal (Test-Path -LiteralPath (Join-Path $entryRoot 'build/Debug/stamp.txt') -PathType Leaf) $false 'A failed build records no stamp'

    $linkRoot = Join-Path $testRoot 'link fixture'
    $linkConfig = Join-Path $linkRoot 'config'
    New-Item -ItemType Directory -Force (Join-Path $linkRoot 'deps/tycontrols') | Out-Null
    Set-Content -LiteralPath (Join-Path $linkRoot 'deps/tycontrols/tycontrols.lpk') -Value '<CONFIG/>'
    $recordingSource = Join-Path $entryFakes 'recording.pas'
    $recordingLazBuild = Join-Path $entryFakes 'recording lazbuild.exe'
    $recordingLog = Join-Path $linkRoot 'calls.txt'
    Set-Content -LiteralPath $recordingSource -Value @('program recording;', 'var f: Text; i: Integer;', 'begin', ("  Assign(f, '" + $recordingLog + "');"), '  {$I-} Append(f); {$I+}', '  if IOResult <> 0 then Rewrite(f);', '  for i := 1 to ParamCount do WriteLn(f, ParamStr(i));', '  Close(f);', 'end.')
    & fpc "-o$recordingLazBuild" $recordingSource | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'The recording LazBuild fixture must compile.' }

    Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
    Register-TyFPCodePinnedDependencies -LazBuild $recordingLazBuild -RepoRoot $linkRoot -ConfigPath $linkConfig
    $callText = Get-Content -Raw -LiteralPath $recordingLog
    foreach ($pinnedFile in 'encconv_package.lpk', 'bgrabitmappack.lpk', 'atflatcontrols_package.lpk', 'atsynedit_package.lpk', 'tycontrols.lpk', 'tycontrols_db.lpk') {
        if ($callText -notmatch [regex]::Escape($pinnedFile)) { throw "The pinned dependency must be registered: $pinnedFile" }
    }
    Set-Content -LiteralPath (Join-Path $linkConfig 'packagefiles.xml') -Value '"encconv_package" "BGRABitmapPack" "atflatcontrols_package" "atsynedit_package" "tycontrols" "tycontrols_db"'
    Remove-Item -LiteralPath $recordingLog
    Register-TyFPCodePinnedDependencies -LazBuild $recordingLazBuild -RepoRoot $linkRoot -ConfigPath $linkConfig
    Assert-Equal (Test-Path -LiteralPath $recordingLog) $false 'A pin already registered is not registered again'
    $savedConfig = $env:TYFPCODE_LAZARUS_CONFIG
    try {
        $env:TYFPCODE_LAZARUS_CONFIG = 'D:\a developer config'
        Register-TyFPCodePinnedDependencies -LazBuild $recordingLazBuild -RepoRoot (Join-Path $testRoot 'no checkout') -ConfigPath $linkConfig
        Assert-Equal (Test-Path -LiteralPath $recordingLog) $false 'A developer configuration keeps its own packages and needs no submodules'
    }
    finally {
        if ($null -eq $savedConfig) { Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue }
        else { $env:TYFPCODE_LAZARUS_CONFIG = $savedConfig }
    }

    Write-Output 'test-build: all cases passed.'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force -LiteralPath $testRoot }
}
