$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $repoRoot
try {
    $lockPath = Join-Path $repoRoot 'config/dependencies.lock.json'
    if (-not (Test-Path -LiteralPath $lockPath -PathType Leaf)) {
        throw "Dependency lock file is missing: $lockPath"
    }
    $lockDocument = Get-Content -Raw -LiteralPath $lockPath | ConvertFrom-Json
    $displayNames = [ordered]@{
        tycontrols = 'TyControls'
        atsynedit = 'ATSynEdit'
        bgrabitmap = 'BGRABitmap'
        encconv = 'EncConv'
        atflatcontrols = 'ATFlatControls'
    }
    $licenseLabels = [ordered]@{
        tycontrols = 'Modified LGPL-2.1-or-later with static-linking exception'
        atsynedit = 'MPL-2.0 or LGPL at recipient choice'
        bgrabitmap = 'Modified LGPL-3 with static-linking exception'
        encconv = 'Same as Lazarus'
        atflatcontrols = 'MPL-2.0 or LGPL at recipient choice'
    }
    $works = @()
    foreach ($workProperty in $lockDocument.dependencies.PSObject.Properties) {
        $workId = $workProperty.Name
        if (-not $displayNames.Contains($workId)) {
            throw "The lock names an unexpected work: $workId"
        }
        $works += [ordered]@{
            id = $displayNames[$workId]
            url = $workProperty.Value.url
            revision = $workProperty.Value.revision
            license = $licenseLabels[$workId]
        }
    }
    $binaries = @(
        'tyfpcode.exe',
        'tyfpcode-langworker.exe',
        'tyfpcode-docworker.exe',
        'tyfpcode-designerhost.exe',
        'tyfpcode-debugadapter.exe',
        'tyfpcode-testadapter.exe',
        'tyfpcode-diagcollector.exe',
        'tyfpcode-extdemo.exe',
        'tyfpcode-cli.exe'
    )
    $dependencyFingerprint = (Get-FileHash -LiteralPath $lockPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $gitRevision = 'unknown'
    $gitOutput = & git -C $repoRoot rev-parse HEAD 2>$null
    if ($LASTEXITCODE -eq 0) {
        $gitRevision = $gitOutput.Trim()
    }
    $manifest = [ordered]@{
        schema = 'tyfpcode-license-manifest/v1'
        revision = $gitRevision
        dependencyFingerprint = $dependencyFingerprint
        works = $works
        binaries = $binaries
        conclusion = 'combined-work conclusion: GPLv2-or-later TyFPCode Core linking the pinned works under their per-file licenses; process isolation changes no license obligation.'
    }
    $manifestPath = Join-Path $repoRoot 'docs/licenses/manifest.json'
    New-Item -ItemType Directory -Force (Split-Path -Parent $manifestPath) | Out-Null
    $manifestText = ($manifest | ConvertTo-Json -Depth 5) + [Environment]::NewLine
    $temporaryPath = Join-Path (Split-Path -Parent $manifestPath) ('manifest.json.' + [guid]::NewGuid() + '.tmp')
    try {
        [System.IO.File]::WriteAllText($temporaryPath, $manifestText, [System.Text.UTF8Encoding]::new($false))
        if ([System.IO.File]::Exists($manifestPath)) {
            [System.IO.File]::Replace($temporaryPath, $manifestPath, [NullString]::Value)
        }
        else {
            [System.IO.File]::Move($temporaryPath, $manifestPath)
        }
    }
    finally {
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -Force -LiteralPath $temporaryPath
        }
    }
    Write-Output "License manifest written: $manifestPath"
}
finally {
    Pop-Location
}
