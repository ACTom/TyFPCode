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

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$helperPath = Join-Path $repoRoot 'tools/lib/TyFPCode.Build.ps1'
if (Test-Path -LiteralPath $helperPath) { . $helperPath }

$gatePath = Join-Path $repoRoot 'tools/gate.ps1'
if (-not (Test-Path -LiteralPath $gatePath -PathType Leaf)) { throw "The gate is missing: $gatePath" }

$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("tyfpcode gate test " + [guid]::NewGuid())
try {
    $statusDirectory = Join-Path $testRoot 'status documents'
    New-Item -ItemType Directory -Force $statusDirectory | Out-Null

    $floorPath = Join-Path $statusDirectory 'current.md'
    Set-Content -LiteralPath $floorPath -Value @(
        '# where the work stands',
        '',
        'Version line: `0.9.388`',
        'Test count: 7',
        '',
        'Test count: 11')
    Assert-Equal (Get-TyFPCodeRecordedTestCount -StatusPath $floorPath) 11 'The last Test count line in the status document is the floor'

    $singlePath = Join-Path $statusDirectory 'single.md'
    Set-Content -LiteralPath $singlePath -Value @('Test count: 3912')
    Assert-Equal (Get-TyFPCodeRecordedTestCount -StatusPath $singlePath) 3912 'A status document with one floor returns it'

    $floorlessPath = Join-Path $statusDirectory 'floorless.md'
    Set-Content -LiteralPath $floorlessPath -Value @('# no floor here', 'Test count is 12')
    Assert-Throws { Get-TyFPCodeRecordedTestCount -StatusPath $floorlessPath } 'Test count'

    $absentPath = Join-Path $statusDirectory 'absent.md'
    Assert-Throws { Get-TyFPCodeRecordedTestCount -StatusPath $absentPath } 'is missing'

    $gateText = Get-Content -Raw -LiteralPath $gatePath
    if ($gateText -match '0\.9\.388') {
        throw 'The gate must carry no hard-coded version line.'
    }
    foreach ($requiredSuite in 'test-version.ps1', 'test-bootstrap.ps1', 'test-build.ps1', 'test-gate.ps1') {
        if ($gateText -notmatch [regex]::Escape($requiredSuite)) {
            throw "The gate must run the script suite: $requiredSuite"
        }
    }
    if ($gateText -notmatch [regex]::Escape("'--bm=Release'")) {
        throw 'The gate must build the release mode.'
    }
    if ($gateText -notmatch [regex]::Escape('docs/status/current.md')) {
        throw 'The gate must read its floor from the current-status document.'
    }

    Write-Output 'test-gate: all cases passed.'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force -LiteralPath $testRoot }
}
