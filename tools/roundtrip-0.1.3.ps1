[CmdletBinding()]
param(
    [ValidateSet('Prepare', 'Compare')]
    [string]$Mode = 'Prepare',
    [string]$WorkRoot = ''
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $repoRoot
try {
    if ($WorkRoot -eq '') {
        $WorkRoot = Join-Path $env:TEMP 'tyfpcode-acceptance-roundtrip'
    }
    $beforeRoot = Join-Path $WorkRoot 'before'
    $afterRoot = Join-Path $WorkRoot 'after'

    if ($Mode -eq 'Prepare') {
        if (Test-Path -LiteralPath $WorkRoot) {
            Remove-Item -LiteralPath $WorkRoot -Recurse -Force
        }
        New-Item -ItemType Directory -Force $WorkRoot | Out-Null
        $fixtureRoot = Join-Path $repoRoot 'tests/fixtures/lpi'
        Copy-Item -LiteralPath $fixtureRoot -Destination $beforeRoot -Recurse
        Copy-Item -LiteralPath $fixtureRoot -Destination $afterRoot -Recurse
        Write-Output 'Golden Journey 2 round trip is staged.'
        Write-Output ('  open  {0}' -f (Join-Path $afterRoot 'build_modes.lpi'))
        Write-Output '  change nothing, Save All, close the window'
        Write-Output ('  then  tools\roundtrip-0.1.3.ps1 -Mode Compare')
        exit 0
    }

    if (-not (Test-Path -LiteralPath $beforeRoot)) {
        throw "Round trip has not been staged: $beforeRoot is missing. Run -Mode Prepare first."
    }

    function Get-TyFPCodeFileDigest {
        param([string]$Root)
        Get-ChildItem -LiteralPath $Root -Recurse -File |
            ForEach-Object {
                $relative = $_.FullName.Substring($Root.Length).TrimStart('\', '/')
                '{0} {1} {2}' -f $relative, $_.Length,
                    (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
            } | Sort-Object
    }

    $before = Get-TyFPCodeFileDigest -Root $beforeRoot
    $after = Get-TyFPCodeFileDigest -Root $afterRoot
    $differences = Compare-Object -ReferenceObject $before -DifferenceObject $after

    Write-Output ('Compared {0} files before against {1} files after.' -f $before.Count, $after.Count)
    foreach ($line in $before) {
        Write-Output ('  {0}' -f $line)
    }

    if ($null -ne $differences) {
        Write-Output ''
        Write-Output 'DIFFERENCES:'
        $differences | ForEach-Object { Write-Output ('  {0} {1}' -f $_.SideIndicator, $_.InputObject) }
        throw 'Golden Journey 2 requires every project asset to be byte-identical after a no-op open and save.'
    }

    Write-Output 'Golden Journey 2 round trip: every project asset is byte-identical.'
    exit 0
}
finally {
    Pop-Location
}
