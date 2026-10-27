[CmdletBinding()]
param(
    [string] $LazBuild = 'lazbuild.exe',
    [string] $PrimaryConfigPath,
    [switch] $Offline,
    [switch] $Dev
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'lib/TyFPCode.Build.ps1')
if ([string]::IsNullOrWhiteSpace($PrimaryConfigPath)) {
    $PrimaryConfigPath = Get-TyFPCodeLazarusConfigPath -RepoRoot $repoRoot
}
. (Join-Path $PSScriptRoot 'lib/TyFPCode.Dependencies.ps1')

$lockPath = Join-Path $repoRoot 'config/dependencies.lock.json'
$lock = Get-Content -Raw $lockPath | ConvertFrom-Json
$localConfigPath = Join-Path $repoRoot 'config/dependencies.local.json'
$overrides = if (Test-Path -LiteralPath $localConfigPath) {
    (Get-Content -Raw $localConfigPath | ConvertFrom-Json).overrides
} else {
    [pscustomobject]@{}
}

$resolvedProperties = [ordered]@{}
$missing = [System.Collections.Generic.List[string]]::new()
foreach ($name in 'tycontrols', 'atsynedit', 'bgrabitmap', 'encconv', 'atflatcontrols') {
    try {
        $resolvedProperties[$name] = Resolve-TyFPCodeDependency -Name $name -Spec $lock.dependencies.$name -Overrides $overrides -RepoRoot $repoRoot -Offline:$Offline -AllowRevisionMismatch:$Dev
    }
    catch {
        if ($Offline -and $_.Exception.Message -like '*unavailable while offline*') {
            $missing.Add($name)
            continue
        }
        throw
    }
}

if ($missing.Count -gt 0) {
    throw "Offline mode missing dependencies: $($missing -join ', ')"
}

$resolved = [pscustomobject]$resolvedProperties
$buildPath = Join-Path $repoRoot 'build'
New-Item -ItemType Directory -Force $buildPath | Out-Null
[pscustomobject]@{
    schema = 1
    dependencies = $resolved
} | ConvertTo-Json -Depth 6 | Set-Content (Join-Path $buildPath 'dependencies.resolved.json')

New-Item -ItemType Directory -Force $PrimaryConfigPath | Out-Null
$packageOrder = 'encconv', 'bgrabitmap', 'atflatcontrols', 'atsynedit', 'tycontrols'
foreach ($name in $packageOrder) {
    & $LazBuild "--pcp=$PrimaryConfigPath" '--add-package-link' $resolved.$name.packagePath
    if ($LASTEXITCODE -ne 0) { throw "Package link failed: $name" }
}

$ownPackageOrder = 'tyfpcode_core', 'tyfpcode_app', 'tyfpcode_ui'
foreach ($name in $ownPackageOrder) {
    $ownPackagePath = Join-Path $repoRoot (Join-Path 'packages' ($name + '.lpk'))
    if (-not (Test-Path -LiteralPath $ownPackagePath -PathType Leaf)) {
        throw "Own package is missing: $ownPackagePath"
    }
    & $LazBuild "--pcp=$PrimaryConfigPath" '--add-package-link' $ownPackagePath
    if ($LASTEXITCODE -ne 0) { throw "Package link failed: $name" }
}

