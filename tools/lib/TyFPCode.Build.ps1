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
