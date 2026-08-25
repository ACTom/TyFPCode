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

$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tyfpcode-dependencies-test-" + [guid]::NewGuid())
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

    $lockedRoot = Join-Path $testRoot '.deps/locked'
    $lockedRevision = New-TestRepository -Path $lockedRoot -Package 'locked.lpk'
    $lockedSpec = [pscustomobject]@{ url = 'https://example.invalid/locked.git'; revision = $lockedRevision; package = 'locked.lpk' }
    $locked = Resolve-TyFPCodeDependency -Name 'locked' -Spec $lockedSpec -Overrides ([pscustomobject]@{}) -RepoRoot $testRoot -Offline
    Assert-Equal $locked.source 'locked' 'Existing dependency-ID directory must resolve offline'
    Assert-Equal $locked.rootPath $lockedRoot 'Locked dependency root must be returned'

    Assert-Throws { Resolve-TyFPCodeDependency -Name 'missing' -Spec $lockedSpec -Overrides ([pscustomobject]@{}) -RepoRoot $testRoot -Offline } 'unavailable while offline'
    $nestedRoot = Join-Path $testRoot 'nested'
    $nestedRevision = New-TestRepository -Path $nestedRoot -Package 'subdir/fallback.lpk'
    $nestedSpec = [pscustomobject]@{ url = 'https://example.invalid/nested.git'; revision = $nestedRevision; package = 'fallback.lpk' }
    $nested = Resolve-TyFPCodeDependency -Name 'nested' -Spec $nestedSpec -Overrides ([pscustomobject]@{ nested = $nestedRoot }) -RepoRoot $testRoot -Offline
    Assert-Equal $nested.packagePath (Join-Path $nestedRoot 'subdir/fallback.lpk') 'A uniquely named nested package must resolve to its actual package path'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force $testRoot }
}
