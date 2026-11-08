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

    $controlDirectory = Join-Path $testRoot 'control sources'
    New-Item -ItemType Directory -Force $controlDirectory | Out-Null
    Set-Content -LiteralPath (Join-Path $controlDirectory 'native view.pas') -Value @(
        'unit nativeview;',
        'implementation',
        'procedure Build; begin FEdit := TEdit.Create(nil); Caption := ''a TListBox in a string''; end;',
        'end.')
    Set-Content -LiteralPath (Join-Path $controlDirectory 'themed view.pas') -Value @(
        'unit themedview;',
        'implementation',
        'procedure Build; begin FEdit := TTyEdit.Create(nil); FList := TTyListBox.Create(nil); end;',
        'end.')
    Set-Content -LiteralPath (Join-Path $controlDirectory 'native frame.lfm') -Value @(
        'object NativeFrame: TFrame',
        '  object Filter: TComboBox',
        '  end',
        '  object Themed: TTyComboBox',
        '  end',
        'end')
    $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $controlDirectory 'unicode view.pas'),
        "unit unicodeview;`r`nimplementation`r`nconst`r`n  Ellipsis = '$([char]0x2026)';`r`n  Hidden = 'TMemo inside a string';`r`nend.`r`n", $utf8WithoutBom)
    $nativeFindings = @(Find-TyFPCodeNativeControl -Roots $controlDirectory)
    Assert-Equal (@($nativeFindings | Where-Object { $_ -like '*unicode view.pas*' }).Count) 0 'A UTF-8 source with a non-ASCII literal keeps its strings paired, so a control name inside a later string is not found'
    Assert-Equal $nativeFindings.Count 2 'A native control in code and one in a form file are found, and nothing else'
    Assert-Equal (@($nativeFindings | Where-Object { $_ -like '*native view.pas: TEdit' }).Count) 1 'TEdit in code is found, a name inside a string is not'
    Assert-Equal (@($nativeFindings | Where-Object { $_ -like '*native frame.lfm: object Filter: TComboBox' }).Count) 1 'A TComboBox object in a form file is found'

    $memoDirectory = Join-Path $testRoot 'memo sources'
    New-Item -ItemType Directory -Force $memoDirectory | Out-Null
    Set-Content -LiteralPath (Join-Path $memoDirectory 'stray view.pas') -Value @(
        'unit strayview;',
        'implementation',
        'procedure Build;',
        'begin',
        '  FStray := TTyMemo.Create(Self);',
        '  FStray.Name := ''StrayMemo'';',
        '  FLabel.Caption := ''FWords := TTyMemo.Create(nil)'';',
        'end;',
        'end.')
    Set-Content -LiteralPath (Join-Path $memoDirectory 'other frame.lfm') -Value @(
        'object OtherFrame: TFrame',
        '  object OtherMemo: TTyMemo',
        '  end',
        '  object OtherTree: TTyTreeView',
        '  end',
        'end')
    Set-Content -LiteralPath (Join-Path $memoDirectory 'output view.pas') -Value @(
        'unit outputview;',
        'implementation',
        'procedure Build;',
        'begin',
        '  FOutput := TTyMemo.Create(Self);',
        '  FOutput.Name := ''OutputMemo'';',
        'end;',
        'end.')
    $allMemos = @(Find-TyFPCodeMemoView -Roots $memoDirectory)
    Assert-Equal $allMemos.Count 3 'A memo created in code, one declared in a form file and an allowed one are all found, and nothing inside a string'
    Assert-Equal (@($allMemos | Where-Object { $_ -eq 'StrayMemo' }).Count) 1 'A memo created in code is found by the name it is given'
    Assert-Equal (@($allMemos | Where-Object { $_ -eq 'OtherMemo' }).Count) 1 'A memo declared in a form file is found'
    $strayMemos = @(Find-TyFPCodeMemoView -Roots $memoDirectory -Exceptions @('OutputMemo'))
    Assert-Equal $strayMemos.Count 2 'A memo on the exception list is not reported'
    Assert-Equal (@($strayMemos | Where-Object { $_ -eq 'OutputMemo' }).Count) 0 'OutputMemo is allowed'

    $gateText = Get-Content -Raw -LiteralPath $gatePath
    if ($gateText -notmatch [regex]::Escape('A view writes into a memo outside the exception list: ')) {
        throw 'The gate must refuse a view that writes into a memo.'
    }
    if ($gateText -match '0\.9\.388') {
        throw 'The gate must carry no hard-coded version line.'
    }
    foreach ($requiredSuite in 'test-build.ps1', 'test-gate.ps1') {
        if ($gateText -notmatch [regex]::Escape($requiredSuite)) {
            throw "The gate must run the script suite: $requiredSuite"
        }
    }
    if ($gateText -notmatch [regex]::Escape('-BuildMode Release')) {
        throw 'The gate must build the release mode.'
    }
    if ($gateText -match 'Read-TyFPCodeTextFile') {
        throw 'The gate must judge behaviour, not read a source file for a token (F108).'
    }
    $gateLineCount = @(Get-Content -LiteralPath $gatePath).Count
    if ($gateLineCount -gt 500) {
        throw "The gate has grown to $gateLineCount lines; it must stay short enough to read."
    }
    if (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'docs/acceptance/manual-checklist.md') -PathType Leaf)) {
        throw 'The manual checklist must stay beside the acceptance records.'
    }
    if ($gateText -notmatch [regex]::Escape('docs/status/current.md')) {
        throw 'The gate must read its floor from the current-status document.'
    }

    Write-Output 'test-gate: all cases passed.'
}
finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -Recurse -Force -LiteralPath $testRoot }
}
