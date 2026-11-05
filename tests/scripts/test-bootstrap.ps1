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

function New-TestRepository {
    param([string]$Path, [string]$Package)
    New-Item -ItemType Directory -Force $Path | Out-Null
    & git -C $Path init -q
    & git -C $Path config user.email 'tests@example.invalid'
    & git -C $Path config user.name 'TyFPCode tests'
    $packagePath = Join-Path $Path $Package
    New-Item -ItemType Directory -Force (Split-Path -Parent $packagePath) | Out-Null
    Set-Content $packagePath 'package'
    & git -C $Path add -f -- $Package
    & git -C $Path commit -qm 'test dependency'
    return (& git -C $Path rev-parse HEAD).Trim()
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$lock = Get-Content -Raw (Join-Path $repoRoot 'config/dependencies.lock.json') | ConvertFrom-Json
$expected = 'tycontrols', 'atsynedit', 'bgrabitmap', 'encconv', 'atflatcontrols'
foreach ($name in $expected) {
    if (-not $lock.dependencies.$name.revision) { throw "Missing revision: $name" }
    if (-not $lock.dependencies.$name.package) { throw "Missing package: $name" }
}

$helperPath = Join-Path $repoRoot 'tools/lib/TyFPCode.Dependencies.ps1'
if (-not (Test-Path -LiteralPath $helperPath)) { throw 'Missing dependency resolver helper.' }
. $helperPath

$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tyfpcode-dependencies-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    $overrideRoot = Join-Path $testRoot 'override'
    $revision = New-TestRepository -Path $overrideRoot -Package 'packages/test.lpk'
    $spec = [pscustomobject]@{ url = 'https://example.invalid/test.git'; revision = $revision; package = 'packages/test.lpk' }
    $overrides = [pscustomobject]@{ test = $overrideRoot }

    $resolved = Resolve-TyFPCodeDependency -Name 'test' -Spec $spec -Overrides $overrides -RepoRoot $testRoot -Offline
    Assert-Equal $resolved.source 'override' 'Valid override must win'
    Assert-Equal $resolved.packagePath (Join-Path $overrideRoot 'packages/test.lpk') 'Override package path must be returned'
    Assert-Equal ((& git -C $overrideRoot status --porcelain) -join '') '' 'Resolver must not change override'

    $invalidSpec = [pscustomobject]@{ url = $spec.url; revision = ('0' * 40); package = $spec.package }
    Assert-Throws { Resolve-TyFPCodeDependency -Name 'test' -Spec $invalidSpec -Overrides $overrides -RepoRoot $testRoot -Offline } 'revision mismatch'

    $developerWarnings = @()
    $developerResolved = Resolve-TyFPCodeDependency -Name 'test' -Spec $invalidSpec -Overrides $overrides -RepoRoot $testRoot -Offline -AllowRevisionMismatch -WarningVariable developerWarnings -WarningAction SilentlyContinue
    Assert-Equal $developerResolved.source 'override' 'Developer mode must still resolve the override'
    Assert-Equal $developerResolved.revision $revision 'Developer mode must report the revision actually checked out'
    Assert-Equal $developerWarnings.Count 1 'Developer mode must warn exactly once about the mismatch'
    $developerWarningText = [string]$developerWarnings[0]
    if ($developerWarningText -notlike "*$revision*") { throw "The developer-mode warning must name the actual revision: $developerWarningText" }
    if ($developerWarningText -notlike "*$('0' * 40)*") { throw "The developer-mode warning must name the expected revision: $developerWarningText" }

    $matchingDeveloper = Resolve-TyFPCodeDependency -Name 'test' -Spec $spec -Overrides $overrides -RepoRoot $testRoot -Offline -AllowRevisionMismatch
    Assert-Equal $matchingDeveloper.revision $revision 'Developer mode on a matching checkout reports the locked revision'

    $lockedRoot = Join-Path $testRoot '.deps/locked'
    $lockedRevision = New-TestRepository -Path $lockedRoot -Package 'locked.lpk'
    $lockedSpec = [pscustomobject]@{ url = 'https://example.invalid/locked.git'; revision = $lockedRevision; package = 'locked.lpk' }
    $locked = Resolve-TyFPCodeDependency -Name 'locked' -Spec $lockedSpec -Overrides ([pscustomobject]@{}) -RepoRoot $testRoot -Offline
    Assert-Equal $locked.source 'locked' 'Existing dependency-ID directory must resolve offline'
    Assert-Equal $locked.rootPath $lockedRoot 'Locked dependency root must be returned'

    Assert-Throws { Resolve-TyFPCodeDependency -Name 'missing' -Spec $lockedSpec -Overrides ([pscustomobject]@{}) -RepoRoot $testRoot -Offline } 'unavailable while offline'
    Assert-Throws { Resolve-TyFPCodeDependency -Name 'missing' -Spec $lockedSpec -Overrides ([pscustomobject]@{}) -RepoRoot $testRoot -Offline } 'config/dependencies.local.json'
    Assert-Throws { Resolve-TyFPCodeDependency -Name 'missing' -Spec $lockedSpec -Overrides ([pscustomobject]@{}) -RepoRoot $testRoot -Offline } $lockedSpec.url
    $nestedRoot = Join-Path $testRoot 'nested'
    $nestedRevision = New-TestRepository -Path $nestedRoot -Package 'subdir/fallback.lpk'
    $nestedSpec = [pscustomobject]@{ url = 'https://example.invalid/nested.git'; revision = $nestedRevision; package = 'fallback.lpk' }
    $nested = Resolve-TyFPCodeDependency -Name 'nested' -Spec $nestedSpec -Overrides ([pscustomobject]@{ nested = $nestedRoot }) -RepoRoot $testRoot -Offline
    Assert-Equal $nested.packagePath (Join-Path $nestedRoot 'subdir/fallback.lpk') 'A uniquely named nested package must resolve to its actual package path'

    $bootstrapRoot = Join-Path $testRoot 'bootstrap entrypoint'
    $bootstrapConfig = Join-Path $bootstrapRoot 'config'
    $bootstrapTools = Join-Path $bootstrapRoot 'tools'
    $bootstrapLib = Join-Path $bootstrapTools 'lib'
    $bootstrapBin = Join-Path $bootstrapRoot 'bin'
    $bootstrapPackages = Join-Path $bootstrapRoot 'packages'
    $bootstrapConfigPath = Join-Path $bootstrapRoot 'primary config'
    New-Item -ItemType Directory -Force $bootstrapConfig, $bootstrapLib, $bootstrapBin, $bootstrapPackages | Out-Null
    foreach ($ownPackageName in 'tyfpcode_core', 'tyfpcode_app', 'tyfpcode_ui') {
        Set-Content -LiteralPath (Join-Path $bootstrapPackages ($ownPackageName + '.lpk')) -Value 'package'
    }
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/bootstrap-dependencies.ps1') -Destination (Join-Path $bootstrapTools 'bootstrap-dependencies.ps1')
    Copy-Item -LiteralPath $helperPath -Destination (Join-Path $bootstrapLib 'TyFPCode.Dependencies.ps1')
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1') -Destination (Join-Path $bootstrapLib 'TyFPCode.Build.ps1')

    $lockEntries = [ordered]@{}
    $overrideEntries = [ordered]@{}
    foreach ($name in $expected) {
        $dependencyRoot = Join-Path $bootstrapRoot ('checkout ' + $name)
        $dependencyRevision = New-TestRepository -Path $dependencyRoot -Package ($name + '.lpk')
        $lockEntries[$name] = [ordered]@{ url = "https://example.invalid/$name.git"; revision = $dependencyRevision; package = ($name + '.lpk') }
        $overrideEntries[$name] = $dependencyRoot
    }
    [pscustomobject]@{ schema = 1; dependencies = [pscustomobject]$lockEntries } | ConvertTo-Json -Depth 6 |
        Set-Content -LiteralPath (Join-Path $bootstrapConfig 'dependencies.lock.json') -Encoding utf8
    [pscustomobject]@{ schema = 1; overrides = [pscustomobject]$overrideEntries } | ConvertTo-Json -Depth 6 |
        Set-Content -LiteralPath (Join-Path $bootstrapConfig 'dependencies.local.json') -Encoding utf8

    $linkLogPath = Join-Path $bootstrapRoot 'package link.log'
    $fakeLinkSource = Join-Path $bootstrapBin 'fake-link-lazbuild.pas'
    $fakeLink = Join-Path $bootstrapBin 'fake link lazbuild.exe'
    Set-Content -LiteralPath $fakeLinkSource -Encoding utf8 @(
        'program fakelinklazbuild;',
        '{$mode objfpc}{$H+}',
        'uses SysUtils;',
        'var LogFile: TextFile; I: Integer; LogPath: string;',
        'begin',
        '  LogPath := GetEnvironmentVariable(''TYFPCODE_FAKE_LAZBUILD_LOG'');',
        '  AssignFile(LogFile, LogPath);',
        '  if FileExists(LogPath) then Append(LogFile) else Rewrite(LogFile);',
        '  for I := 1 to ParamCount do WriteLn(LogFile, ParamStr(I));',
        '  WriteLn(LogFile, ''--'');',
        '  CloseFile(LogFile);',
        'end.')
    & fpc "-o$fakeLink" $fakeLinkSource | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Bootstrap fake LazBuild fixture must compile.' }

    $env:TYFPCODE_FAKE_LAZBUILD_LOG = $linkLogPath
    try {
        & (Join-Path $bootstrapTools 'bootstrap-dependencies.ps1') -LazBuild $fakeLink -PrimaryConfigPath $bootstrapConfigPath -Offline
    }
    finally {
        Remove-Item Env:\TYFPCODE_FAKE_LAZBUILD_LOG
    }

    $linkLines = @(Get-Content -LiteralPath $linkLogPath)
    Assert-Equal $linkLines.Count 32 'Bootstrap must invoke LazBuild eight times with three arguments each'
    $linkedOrder = @()
    for ($invocation = 0; $invocation -lt 8; $invocation++) {
        $offset = $invocation * 4
        Assert-Equal $linkLines[$offset] "--pcp=$bootstrapConfigPath" 'Every package link must name the primary config path first'
        Assert-Equal $linkLines[$offset + 1] '--add-package-link' 'The add-package-link switch must be its own argument'
        Assert-Equal $linkLines[$offset + 3] '--' 'Each invocation must end at its separator'
        $linkedOrder += [System.IO.Path]::GetFileNameWithoutExtension($linkLines[$offset + 2])
    }
    Assert-Equal ($linkedOrder -join ',') 'encconv,bgrabitmap,atflatcontrols,atsynedit,tycontrols,tyfpcode_core,tyfpcode_app,tyfpcode_ui' 'Packages must be linked in dependency order, with our own package last'

    $savedLazarusConfig = $env:TYFPCODE_LAZARUS_CONFIG
    Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue
    $defaultLinkLogPath = Join-Path $bootstrapRoot 'default config link.log'
    $defaultConfigPath = Join-Path $bootstrapRoot 'build/lazarus-config'
    $env:TYFPCODE_FAKE_LAZBUILD_LOG = $defaultLinkLogPath
    try {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $bootstrapTools 'bootstrap-dependencies.ps1') -LazBuild $fakeLink -Offline
        Assert-Equal $LASTEXITCODE 0 'Bootstrap must run when invoked with -File and no primary config path'
    }
    finally {
        Remove-Item Env:\TYFPCODE_FAKE_LAZBUILD_LOG
    }

    $relocatedLinkLogPath = Join-Path $bootstrapRoot 'relocated config link.log'
    $relocatedConfigPath = Join-Path $testRoot 'shared conf/TyFPCode'
    $env:TYFPCODE_FAKE_LAZBUILD_LOG = $relocatedLinkLogPath
    $env:TYFPCODE_LAZARUS_CONFIG = $relocatedConfigPath
    try {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $bootstrapTools 'bootstrap-dependencies.ps1') -LazBuild $fakeLink -Offline
        Assert-Equal $LASTEXITCODE 0 'Bootstrap must run with a relocated configuration'
    }
    finally {
        Remove-Item Env:\TYFPCODE_FAKE_LAZBUILD_LOG
        if ($null -eq $savedLazarusConfig) { Remove-Item Env:\TYFPCODE_LAZARUS_CONFIG -ErrorAction SilentlyContinue }
        else { $env:TYFPCODE_LAZARUS_CONFIG = $savedLazarusConfig }
    }
    $relocatedLinkLines = @(Get-Content -LiteralPath $relocatedLinkLogPath)
    Assert-Equal $relocatedLinkLines[0] "--pcp=$relocatedConfigPath" 'TYFPCODE_LAZARUS_CONFIG must relocate where package links are registered'
    if (-not (Test-Path -LiteralPath $defaultLinkLogPath)) {
        throw 'Bootstrap invoked with -File must still register package links.'
    }
    $defaultLinkLines = @(Get-Content -LiteralPath $defaultLinkLogPath)
    Assert-Equal $defaultLinkLines.Count 32 'Bootstrap invoked with -File must register all eight package links'
    Assert-Equal $defaultLinkLines[0] "--pcp=$defaultConfigPath" 'The default primary config path must resolve against the repository root'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force $testRoot }
}
