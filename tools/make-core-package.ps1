[CmdletBinding()]
param(
    [string]$PackagePath
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if ([string]::IsNullOrWhiteSpace($PackagePath)) {
    $PackagePath = Join-Path $repoRoot 'packages/tyfpcode_core.lpk'
}

$directories = @('core', 'build', 'lazarus', 'lang', 'run', 'term', 'vcs', 'create',
    'doc', 'design', 'debug', 'test', 'diag', 'ext', 'ops', 'multiview')

$sourceFiles = @()
foreach ($directory in $directories) {
    $directoryPath = Join-Path $repoRoot (Join-Path 'src' $directory)
    if (-not (Test-Path -LiteralPath $directoryPath -PathType Container)) {
        throw "Package source directory is missing: $directoryPath"
    }
    $sourceFiles += Get-ChildItem -LiteralPath $directoryPath -Filter '*.pas' -File |
        Sort-Object Name |
        ForEach-Object { 'src\' + $directory + '\' + $_.Name }
}

$unitPaths = ($directories | ForEach-Object { '..\src\' + $_ }) -join ';'

$builder = [System.Text.StringBuilder]::new()
[void]$builder.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$builder.AppendLine('<CONFIG>')
[void]$builder.AppendLine('  <Package Version="5">')
[void]$builder.AppendLine('    <PathDelim Value="\"/>')
[void]$builder.AppendLine('    <Name Value="tyfpcode_core"/>')
[void]$builder.AppendLine('    <Type Value="RunTimeOnly"/>')
[void]$builder.AppendLine('    <Author Value="TyFPCode"/>')
[void]$builder.AppendLine('    <CompilerOptions>')
[void]$builder.AppendLine('      <Version Value="11"/>')
[void]$builder.AppendLine('      <PathDelim Value="\"/>')
[void]$builder.AppendLine('      <SearchPaths>')
[void]$builder.AppendLine('        <IncludeFiles Value="..\build\generated"/>')
[void]$builder.AppendLine(('        <OtherUnitFiles Value="{0}"/>' -f $unitPaths))
[void]$builder.AppendLine('        <UnitOutputDirectory Value="..\build\lib\$(TargetCPU)-$(TargetOS)\core"/>')
[void]$builder.AppendLine('      </SearchPaths>')
[void]$builder.AppendLine('      <Linking>')
[void]$builder.AppendLine('        <Debugging>')
[void]$builder.AppendLine('          <DebugInfoType Value="dsDwarf3"/>')
[void]$builder.AppendLine('        </Debugging>')
[void]$builder.AppendLine('      </Linking>')
[void]$builder.AppendLine('    </CompilerOptions>')
[void]$builder.AppendLine('    <Description Value="TyFPCode platform units that do not depend on the LCL."/>')
[void]$builder.AppendLine('    <License Value="GPL-2.0-or-later"/>')
[void]$builder.AppendLine(('    <Files Count="{0}">' -f $sourceFiles.Count))

$index = 0
foreach ($sourceFile in $sourceFiles) {
    $index++
    $unitName = [System.IO.Path]::GetFileNameWithoutExtension($sourceFile)
    [void]$builder.AppendLine(('      <Item{0}>' -f $index))
    [void]$builder.AppendLine(('        <Filename Value="..\{0}"/>' -f $sourceFile))
    [void]$builder.AppendLine(('        <UnitName Value="{0}"/>' -f $unitName))
    [void]$builder.AppendLine(('      </Item{0}>' -f $index))
}

[void]$builder.AppendLine('    </Files>')
[void]$builder.AppendLine('    <CompatibilityMode Value="True"/>')
[void]$builder.AppendLine('    <RequiredPkgs Count="2">')
[void]$builder.AppendLine('      <Item1>')
[void]$builder.AppendLine('        <PackageName Value="LazUtils"/>')
[void]$builder.AppendLine('      </Item1>')
[void]$builder.AppendLine('      <Item2>')
[void]$builder.AppendLine('        <PackageName Value="FCL"/>')
[void]$builder.AppendLine('      </Item2>')
[void]$builder.AppendLine('    </RequiredPkgs>')
[void]$builder.AppendLine('    <UsageOptions>')
[void]$builder.AppendLine('      <UnitPath Value="$(PkgOutDir)"/>')
[void]$builder.AppendLine('    </UsageOptions>')
[void]$builder.AppendLine('    <PublishOptions>')
[void]$builder.AppendLine('      <Version Value="2"/>')
[void]$builder.AppendLine('    </PublishOptions>')
[void]$builder.AppendLine('  </Package>')
[void]$builder.AppendLine('</CONFIG>')

New-Item -ItemType Directory -Force (Split-Path -Parent $PackagePath) | Out-Null
[System.IO.File]::WriteAllText($PackagePath, $builder.ToString(), [System.Text.UTF8Encoding]::new($false))
Write-Output ('Regenerated {0} with {1} units.' -f $PackagePath, $sourceFiles.Count)
