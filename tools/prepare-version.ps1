[CmdletBinding()]
param(
  [string]$VersionPath = 'config/version.json',
  [string]$CounterPath = '.state/build-counter.json',
  [string]$OutputPath = 'build/generated/tyfpcode.version.inc'
)

$ErrorActionPreference = 'Stop'

function Get-NonnegativeInteger {
    param(
        [Parameter(Mandatory)] $Document,
        [Parameter(Mandatory)] [string]$Name,
        [Parameter(Mandatory)] [string]$SourceName
    )

    $property = $Document.PSObject.Properties[$Name]
    if ($null -eq $property) {
        throw "$SourceName is missing '$Name'; expected a nonnegative integer."
    }

    [long]$result = 0
    $rawValue = [string]$property.Value
    if (-not [long]::TryParse($rawValue, [System.Globalization.NumberStyles]::None, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$result) -or $result -lt 0) {
        throw "$SourceName field '$Name' must be a nonnegative integer."
    }
    return $result
}

function Write-AtomicText {
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$Text
    )

    $directory = Split-Path -Parent $Path
    New-Item -ItemType Directory -Force $directory | Out-Null
    $temporaryPath = Join-Path $directory ('{0}.{1}.tmp' -f (Split-Path -Leaf $Path), [guid]::NewGuid())
    try {
        [System.IO.File]::WriteAllText($temporaryPath, $Text, [System.Text.UTF8Encoding]::new($false))
        if ([System.IO.File]::Exists($Path)) {
            [System.IO.File]::Replace($temporaryPath, $Path, [NullString]::Value)
        }
        else {
            [System.IO.File]::Move($temporaryPath, $Path)
        }
    }
    finally {
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -Force -LiteralPath $temporaryPath
        }
    }
}

$resolvedVersionPath = (Resolve-Path -LiteralPath $VersionPath).Path
$versionDocument = Get-Content -Raw -LiteralPath $resolvedVersionPath | ConvertFrom-Json
$major = Get-NonnegativeInteger -Document $versionDocument -Name 'major' -SourceName 'Version file'
$minor = Get-NonnegativeInteger -Document $versionDocument -Name 'minor' -SourceName 'Version file'
$patch = Get-NonnegativeInteger -Document $versionDocument -Name 'patch' -SourceName 'Version file'

$resolvedCounterPath = [System.IO.Path]::GetFullPath($CounterPath)
$resolvedOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
$previousBuild = 0L
$resetBuild = $true
if (Test-Path -LiteralPath $resolvedCounterPath) {
    try {
        $counterDocument = Get-Content -Raw -LiteralPath $resolvedCounterPath | ConvertFrom-Json
    }
    catch {
        throw "Build counter is invalid: $($_.Exception.Message)"
    }
    $counterMajor = Get-NonnegativeInteger -Document $counterDocument -Name 'major' -SourceName 'Build counter'
    $counterMinor = Get-NonnegativeInteger -Document $counterDocument -Name 'minor' -SourceName 'Build counter'
    $counterPatch = Get-NonnegativeInteger -Document $counterDocument -Name 'patch' -SourceName 'Build counter'
    $previousBuild = Get-NonnegativeInteger -Document $counterDocument -Name 'build' -SourceName 'Build counter'
    $resetBuild = $counterMajor -ne $major -or $counterMinor -ne $minor -or $counterPatch -ne $patch
}

if ($resetBuild) {
    $build = 1L
}
else {
    if ($previousBuild -eq [long]::MaxValue) {
        throw 'Build counter cannot exceed Int64 maximum.'
    }
    $build = $previousBuild + 1
}

$version = "$major.$minor.$patch.$build"
$projectRoot = Split-Path -Parent (Split-Path -Parent $resolvedVersionPath)
$lockPath = Join-Path $projectRoot 'config/dependencies.lock.json'
if (-not (Test-Path -LiteralPath $lockPath -PathType Leaf)) {
    throw "Dependency lock file is missing: $lockPath"
}
$dependencyFingerprint = (Get-FileHash -LiteralPath $lockPath -Algorithm SHA256).Hash.ToLowerInvariant()
$gitRevision = 'unknown'
try {
    $gitOutput = & git -C $projectRoot rev-parse HEAD 2>$null
    if ($LASTEXITCODE -eq 0) {
        $gitRevision = $gitOutput.Trim()
    }
}
catch {
    $gitRevision = 'unknown'
}

$counterLines = [ordered]@{
    major = $major
    minor = $minor
    patch = $patch
    build = $build
} | ConvertTo-Json

$includeLines = @(
  'const',
  "  TyFPCodeVersionMajor = $major;",
  "  TyFPCodeVersionMinor = $minor;",
  "  TyFPCodeVersionPatch = $patch;",
  "  TyFPCodeVersionBuild = $build;",
  "  TyFPCodeVersion = '$version';",
  "  TyFPCodeGitRevision = '$gitRevision';",
  "  TyFPCodeDependencyFingerprint = '$dependencyFingerprint';"
)

Write-AtomicText -Path $resolvedCounterPath -Text ($counterLines + [Environment]::NewLine)
Write-AtomicText -Path $resolvedOutputPath -Text (($includeLines -join [Environment]::NewLine) + [Environment]::NewLine)
Write-Output $version
