function Get-TyFPCodeLazarusConfigPath {
    param(
        [Parameter(Mandatory)] [string] $RepoRoot
    )

    if (-not [string]::IsNullOrWhiteSpace($env:TYFPCODE_LAZARUS_CONFIG)) {
        return $env:TYFPCODE_LAZARUS_CONFIG
    }
    return (Join-Path $RepoRoot 'build/lazarus-config')
}

function Get-TyFPCodeRecordedTestCount {
    param(
        [Parameter(Mandatory)] [string] $StatusPath
    )

    if (-not (Test-Path -LiteralPath $StatusPath -PathType Leaf)) {
        throw "the status document is missing: $StatusPath"
    }
    $recordedCount = -1
    foreach ($statusLine in (Get-Content -LiteralPath $StatusPath)) {
        if ($statusLine -match '^Test count: (\d+)$') {
            $recordedCount = [int]$Matches[1]
        }
    }
    if ($recordedCount -lt 0) {
        throw "the status document carries no 'Test count: <n>' line: $StatusPath"
    }
    return $recordedCount
}

function Clear-TyFPCodeVersionUnitCache {
    param(
        [Parameter(Mandatory)] [string] $UnitCacheDirectory
    )

    $removedPaths = @()
    if (-not (Test-Path -LiteralPath $UnitCacheDirectory -PathType Container)) {
        return $removedPaths
    }

    foreach ($stalePattern in 'tyfpcode.core.version.*', 'tyfpcode_core.compiled') {
        foreach ($staleFile in (Get-ChildItem -LiteralPath $UnitCacheDirectory -Recurse -File -Filter $stalePattern)) {
            Remove-Item -Force -LiteralPath $staleFile.FullName
            $removedPaths += $staleFile.FullName
        }
    }
    return $removedPaths
}

function Get-TyFPCodeRequiredWorkerBinaryName {
    return @('tyfpcode-langworker.exe', 'tyfpcode-docworker.exe')
}

function Copy-TyFPCodeWorkerBinaries {
    param(
        [Parameter(Mandatory)] [string] $BinDirectory,
        [Parameter(Mandatory)] [string] $DestinationDirectory
    )

    $requiredNames = Get-TyFPCodeRequiredWorkerBinaryName
    $sourcePaths = [ordered]@{}
    foreach ($requiredName in $requiredNames) {
        $sourcePath = Join-Path $BinDirectory $requiredName
        if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
            throw "worker binary is missing: $sourcePath"
        }
        $sourcePaths[$requiredName] = $sourcePath
    }

    if (-not (Test-Path -LiteralPath $DestinationDirectory -PathType Container)) {
        New-Item -ItemType Directory -Force $DestinationDirectory | Out-Null
    }

    $copiedNames = @()
    foreach ($requiredName in $requiredNames) {
        $destinationPath = Join-Path $DestinationDirectory $requiredName
        Copy-Item -LiteralPath $sourcePaths[$requiredName] -Destination $destinationPath -Force
        $copiedNames += $requiredName
    }
    return $copiedNames
}
