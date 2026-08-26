[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$fixtureDirectory = Join-Path $repoRoot 'tests/fixtures/lpi'
New-Item -ItemType Directory -Force $fixtureDirectory | Out-Null

function Write-CrlfFixture {
    param([string]$Name, [string[]]$Lines)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes((($Lines -join "`r`n") + "`r`n"))
    [System.IO.File]::WriteAllBytes((Join-Path $fixtureDirectory $Name), $bytes)
    Write-Output ('{0} {1} bytes' -f $Name, $bytes.Length)
}

Write-CrlfFixture 'lazarus_generated.lpi' @(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>',
    '    <General>',
    '      <Flags>',
    '        <MainUnitHasCreateFormStatements Value="False"/>',
    '        <MainUnitHasTitleStatement Value="False"/>',
    '      </Flags>',
    '      <SessionStorage Value="InProjectDir"/>',
    '      <Title Value="generated"/>',
    '    </General>',
    '    <BuildModes Count="1">',
    '      <Item1 Name="Default" Default="True"/>',
    '    </BuildModes>',
    '    <Units Count="1">',
    '      <Unit0>',
    '        <Filename Value="generated.lpr"/>',
    '        <IsPartOfProject Value="True"/>',
    '      </Unit0>',
    '    </Units>',
    '  </ProjectOptions>',
    '  <CompilerOptions>',
    '    <Version Value="11"/>',
    '    <Target>',
    '      <Filename Value="generated"/>',
    '    </Target>',
    '  </CompilerOptions>',
    '</CONFIG>'
)

Write-CrlfFixture 'hand_written.lpi' @(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>',
    '    <General>',
    '      <Title Value="hand written"/>',
    '    </General>',
    '    <RequiredPackages Count="2">',
    '      <Item1><PackageName Value="atsynedit_package"/></Item1>',
    '      <Item2><PackageName Value="tycontrols"/></Item2>',
    '    </RequiredPackages>',
    '    <Units Count="1">',
    '      <Unit0><Filename Value="hand_written.lpr"/><IsPartOfProject Value="True"/></Unit0>',
    '    </Units>',
    '  </ProjectOptions>',
    '</CONFIG>'
)

Write-CrlfFixture 'unknown_content.lpi' @(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>',
    '    <General>',
    '      <Title Value="unknown content"/>',
    '    </General>',
    '    <i18n>',
    '      <EnableI18N LFM="False"/>',
    '    </i18n>',
    '    <VersionInfo>',
    '      <StringTable ProductVersion=""/>',
    '    </VersionInfo>',
    '    <BuildModes Count="1">',
    '      <Item1 Name="Default" Default="True"/>',
    '      <SharedMatrixOptions Count="1">',
    '        <Item1 ID="704283391513" Modes="Default" Type="IDEMacro" MacroName="LCLWidgetType" Value="win32"/>',
    '      </SharedMatrixOptions>',
    '    </BuildModes>',
    '    <PublishOptions>',
    '      <Version Value="2"/>',
    '      <UseFileFilters Value="True"/>',
    '    </PublishOptions>',
    '    <RunParams>',
    '      <FormatVersion Value="2"/>',
    '      <Modes Count="0"/>',
    '    </RunParams>',
    '    <Units Count="1">',
    '      <Unit0>',
    '        <Filename Value="unknown_content.lpr"/>',
    '        <IsPartOfProject Value="True"/>',
    '      </Unit0>',
    '    </Units>',
    '  </ProjectOptions>',
    '  <CompilerOptions>',
    '    <Version Value="11"/>',
    '    <Target>',
    '      <Filename Value="unknown_content"/>',
    '    </Target>',
    '    <Other>',
    '      <CustomOptions Value="-dSOMETHING_TYFPCODE_DOES_NOT_MODEL"/>',
    '    </Other>',
    '  </CompilerOptions>',
    '  <Debugging>',
    '    <Exceptions Count="1">',
    '      <Item1 Name="EAbort" Enabled="False"/>',
    '    </Exceptions>',
    '  </Debugging>',
    '</CONFIG>'
)

Write-CrlfFixture 'build_modes.lpi' @(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>',
    '    <General>',
    '      <Title Value="build modes"/>',
    '    </General>',
    '    <BuildModes Count="3">',
    '      <Item1 Name="Debug" Default="True"/>',
    '      <Item2 Name="Release">',
    '        <CompilerOptions>',
    '          <Version Value="11"/>',
    '          <Target>',
    '            <Filename Value="bin/release/build_modes"/>',
    '          </Target>',
    '        </CompilerOptions>',
    '      </Item2>',
    '      <Item3 Name="Profiling">',
    '        <CompilerOptions>',
    '          <Version Value="11"/>',
    '          <Target>',
    '            <Filename Value="bin/profiling/build_modes"/>',
    '          </Target>',
    '        </CompilerOptions>',
    '      </Item3>',
    '    </BuildModes>',
    '    <Units Count="2">',
    '      <Unit0>',
    '        <Filename Value="build_modes.lpr"/>',
    '        <IsPartOfProject Value="True"/>',
    '      </Unit0>',
    '      <Unit1>',
    '        <Filename Value="helper.pas"/>',
    '        <IsPartOfProject Value="True"/>',
    '        <UnitName Value="helper"/>',
    '      </Unit1>',
    '    </Units>',
    '  </ProjectOptions>',
    '  <CompilerOptions>',
    '    <Version Value="11"/>',
    '    <Target>',
    '      <Filename Value="bin/debug/build_modes"/>',
    '    </Target>',
    '    <SearchPaths>',
    '      <IncludeFiles Value="include;shared/inc"/>',
    '      <OtherUnitFiles Value="units;../common"/>',
    '    </SearchPaths>',
    '    <Other>',
    '      <CustomOptions Value="-dDEMO_DEFINE -dSECOND_DEFINE -dSOMETHING_TYFPCODE_DOES_NOT_MODEL"/>',
    '    </Other>',
    '  </CompilerOptions>',
    '</CONFIG>'
)

$encodingBody = @(
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<CONFIG>',
    '  <ProjectOptions>',
    '    <Version Value="12"/>',
    '    <General>',
    '      <Title Value="encoding variant"/>',
    '    </General>',
    '    <Units Count="1">',
    '      <Unit0>',
    '        <Filename Value="encoding.lpr"/>',
    '        <IsPartOfProject Value="True"/>',
    '      </Unit0>',
    '    </Units>',
    '  </ProjectOptions>',
    '</CONFIG>'
)

$lfNoFinalNewline = [System.Text.Encoding]::UTF8.GetBytes(($encodingBody -join "`n"))
[System.IO.File]::WriteAllBytes(
    (Join-Path $fixtureDirectory 'lf_no_final_newline.lpi'), $lfNoFinalNewline)

$bomPrefix = [byte[]](0xEF, 0xBB, 0xBF)
$crlfBody = [System.Text.Encoding]::UTF8.GetBytes((($encodingBody -join "`r`n") + "`r`n"))
$withBom = New-Object byte[] ($bomPrefix.Length + $crlfBody.Length)
[System.Array]::Copy($bomPrefix, 0, $withBom, 0, $bomPrefix.Length)
[System.Array]::Copy($crlfBody, 0, $withBom, $bomPrefix.Length, $crlfBody.Length)
[System.IO.File]::WriteAllBytes((Join-Path $fixtureDirectory 'utf8_bom.lpi'), $withBom)

Write-Output ('lf_no_final_newline.lpi {0} bytes' -f $lfNoFinalNewline.Length)
Write-Output ('utf8_bom.lpi {0} bytes' -f $withBom.Length)

function Write-CrlfSource {
    param([string]$Name, [string[]]$Lines)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes((($Lines -join "`r`n") + "`r`n"))
    [System.IO.File]::WriteAllBytes((Join-Path $fixtureDirectory $Name), $bytes)
    Write-Output ('{0} {1} bytes' -f $Name, $bytes.Length)
}

foreach ($program in @('generated', 'hand_written', 'unknown_content', 'encoding')) {
    Write-CrlfSource ($program + '.lpr') @(
        ('program ' + $program + ';'),
        '',
        '{$mode objfpc}{$H+}',
        '',
        'begin',
        ("  WriteLn('" + $program + "');"),
        'end.'
    )
}

Write-CrlfSource 'build_modes.lpr' @(
    'program build_modes;',
    '',
    '{$mode objfpc}{$H+}',
    '',
    'uses',
    '  helper;',
    '',
    'begin',
    '  WriteLn(HelperValue);',
    'end.'
)

Write-CrlfSource 'helper.pas' @(
    'unit helper;',
    '',
    '{$mode objfpc}{$H+}',
    '',
    'interface',
    '',
    'function HelperValue: Integer;',
    '',
    'implementation',
    '',
    'function HelperValue: Integer;',
    'begin',
    '  Result := 3;',
    'end;',
    '',
    'end.'
)
