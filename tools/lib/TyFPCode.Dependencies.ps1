function Get-TyFPCodeDependencyRevision {
    param(
        [Parameter(Mandatory)] [string] $RootPath,
        [Parameter(Mandatory)] [string] $Name
    )

    $revision = (& git -C $RootPath rev-parse HEAD 2>$null)
    if ($LASTEXITCODE -ne 0) {
        throw "Dependency '$Name' is not a Git checkout: $RootPath"
    }
    return $revision.Trim()
}

function Test-TyFPCodeDependencyRoot {
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] $Spec,
        [Parameter(Mandatory)] [string] $RootPath,
        [switch] $AllowRevisionMismatch,
        [ref] $ResolvedRevision
    )

    if (-not (Test-Path -LiteralPath $RootPath -PathType Container)) {
        throw "Dependency '$Name' directory is missing: $RootPath"
    }

    $actualRevision = Get-TyFPCodeDependencyRevision -RootPath $RootPath -Name $Name
    if ($null -ne $ResolvedRevision) {
        $ResolvedRevision.Value = $actualRevision
    }
    if ($actualRevision -ine $Spec.revision) {
        if (-not $AllowRevisionMismatch) {
            throw "Dependency '$Name' revision mismatch at '$RootPath'. Expected '$($Spec.revision)', got '$actualRevision'."
        }
        Write-Warning "Dependency '$Name' revision mismatch at '$RootPath'. Expected '$($Spec.revision)', got '$actualRevision'. Developer mode is building against the checkout, not the lock."
    }

    $packagePath = Join-Path $RootPath $Spec.package
    if (-not (Test-Path -LiteralPath $packagePath -PathType Leaf)) {
        $packageMatches = @(Get-ChildItem -LiteralPath $RootPath -Recurse -File -Filter ([System.IO.Path]::GetFileName($Spec.package)))
        if ($packageMatches.Count -eq 1) {
            $packagePath = $packageMatches[0].FullName
        }
        elseif ($packageMatches.Count -eq 0) {
            throw "Dependency '$Name' package is missing: $packagePath"
        }
        else {
            throw "Dependency '$Name' package name is ambiguous: $($Spec.package)"
        }
    }

    return $packagePath
}

function Resolve-TyFPCodeDependency {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] $Spec,
        $Overrides,
        [Parameter(Mandatory)] [string] $RepoRoot,
        [switch] $Offline,
        [switch] $AllowRevisionMismatch
    )

    $overrideProperty = if ($null -ne $Overrides) { $Overrides.PSObject.Properties[$Name] } else { $null }
    if ($null -ne $overrideProperty -and -not [string]::IsNullOrWhiteSpace([string]$overrideProperty.Value)) {
        $overrideRoot = [string]$overrideProperty.Value
        $checkedOutRevision = $Spec.revision
        $packagePath = Test-TyFPCodeDependencyRoot -Name $Name -Spec $Spec -RootPath $overrideRoot -AllowRevisionMismatch:$AllowRevisionMismatch -ResolvedRevision ([ref]$checkedOutRevision)
        return [pscustomobject]@{
            id = $Name
            source = 'override'
            rootPath = $overrideRoot
            packagePath = $packagePath
            revision = $checkedOutRevision
        }
    }

    $lockedRoot = Join-Path $RepoRoot (Join-Path '.deps' $Name)
    if (Test-Path -LiteralPath $lockedRoot -PathType Container) {
        $packagePath = Test-TyFPCodeDependencyRoot -Name $Name -Spec $Spec -RootPath $lockedRoot
        return [pscustomobject]@{
            id = $Name
            source = 'locked'
            rootPath = $lockedRoot
            packagePath = $packagePath
            revision = $Spec.revision
        }
    }

    if ($Offline) {
        throw "Dependency '$Name' unavailable while offline. Expected locked directory: $lockedRoot. Either allow the clone from $($Spec.url), or point '$Name' at a local checkout in config/dependencies.local.json."
    }

    New-Item -ItemType Directory -Force (Split-Path -Parent $lockedRoot) | Out-Null
    & git clone $Spec.url $lockedRoot
    if ($LASTEXITCODE -ne 0) { throw "Clone failed: $Name" }

    & git -C $lockedRoot checkout --detach $Spec.revision
    if ($LASTEXITCODE -ne 0) { throw "Detached checkout failed: $Name" }

    $packagePath = Test-TyFPCodeDependencyRoot -Name $Name -Spec $Spec -RootPath $lockedRoot
    return [pscustomobject]@{
        id = $Name
        source = 'cloned'
        rootPath = $lockedRoot
        packagePath = $packagePath
        revision = $Spec.revision
    }
}
