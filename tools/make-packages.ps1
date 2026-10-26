[CmdletBinding()]
param(
    [string]$PackageDirectory
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if ([string]::IsNullOrWhiteSpace($PackageDirectory)) {
    $PackageDirectory = Join-Path $repoRoot 'packages'
}

$packageDefinitions = @(
    [ordered]@{
        Name = 'tyfpcode_core'
        Description = 'TyFPCode platform units that do not depend on the LCL.'
        Directories = @('core', 'build', 'lazarus', 'lang', 'run', 'term', 'vcs',
            'create', 'doc', 'design', 'debug', 'test', 'diag', 'ext', 'ops',
            'multiview')
        Requires = @('LazUtils', 'FCL')
        IncludesGenerated = $true
    },
    [ordered]@{
        Name = 'tyfpcode_app'
        Description = 'TyFPCode orchestration. Requires no widgetset, so it stays headlessly testable.'
        Directories = @('app')
        Requires = @('tyfpcode_core')
        IncludesGenerated = $false
    },
    [ordered]@{
        Name = 'tyfpcode_ui'
        Description = 'TyFPCode views and the control adapters that bind them to TyControls and ATSynEdit.'
        Directories = @('ui')
        Requires = @('tyfpcode_core', 'tyfpcode_app', 'LCL', 'tycontrols', 'atsynedit_package')
        IncludesGenerated = $false
    }
)

function Write-TyFPCodePackage {
    param(
        [Parameter(Mandatory)] $Definition,
        [Parameter(Mandatory)] [string]$RepoRoot,
        [Parameter(Mandatory)] [string]$OutputDirectory
    )

    $sourceFiles = @()
    foreach ($directory in $Definition.Directories) {
        $directoryPath = Join-Path $RepoRoot (Join-Path 'src' $directory)
        if (-not (Test-Path -LiteralPath $directoryPath -PathType Container)) {
            throw "Package source directory is missing: $directoryPath"
        }
        $sourceFiles += Get-ChildItem -LiteralPath $directoryPath -Filter '*.pas' -File |
            Sort-Object Name |
            ForEach-Object { 'src\' + $directory + '\' + $_.Name }
    }
    if ($sourceFiles.Count -eq 0) {
        throw "Package names no units: $($Definition.Name)"
    }

    $unitPaths = ($Definition.Directories | ForEach-Object { '..\src\' + $_ }) -join ';'
    $outputSubdirectory = $Definition.Name -replace '^tyfpcode_', ''

    $builder = [System.Text.StringBuilder]::new()
    [void]$builder.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
    [void]$builder.AppendLine('<CONFIG>')
    [void]$builder.AppendLine('  <Package Version="5">')
    [void]$builder.AppendLine('    <PathDelim Value="\"/>')
    [void]$builder.AppendLine(('    <Name Value="{0}"/>' -f $Definition.Name))
    [void]$builder.AppendLine('    <Type Value="RunTimeOnly"/>')
    [void]$builder.AppendLine('    <Author Value="TyFPCode"/>')
    [void]$builder.AppendLine('    <CompilerOptions>')
    [void]$builder.AppendLine('      <Version Value="11"/>')
    [void]$builder.AppendLine('      <PathDelim Value="\"/>')
    [void]$builder.AppendLine('      <SearchPaths>')
    if ($Definition.IncludesGenerated) {
        [void]$builder.AppendLine('        <IncludeFiles Value="..\build\generated"/>')
    }
    [void]$builder.AppendLine(('        <OtherUnitFiles Value="{0}"/>' -f $unitPaths))
    [void]$builder.AppendLine(('        <UnitOutputDirectory Value="..\build\lib\$(TargetCPU)-$(TargetOS)\{0}"/>' -f $outputSubdirectory))
    [void]$builder.AppendLine('      </SearchPaths>')
    [void]$builder.AppendLine('      <Linking>')
    [void]$builder.AppendLine('        <Debugging>')
    [void]$builder.AppendLine('          <DebugInfoType Value="dsDwarf3"/>')
    [void]$builder.AppendLine('        </Debugging>')
    [void]$builder.AppendLine('      </Linking>')
    [void]$builder.AppendLine('    </CompilerOptions>')
    [void]$builder.AppendLine(('    <Description Value="{0}"/>' -f $Definition.Description))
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
    [void]$builder.AppendLine(('    <RequiredPkgs Count="{0}">' -f $Definition.Requires.Count))
    $requiredIndex = 0
    foreach ($requiredName in $Definition.Requires) {
        $requiredIndex++
        [void]$builder.AppendLine(('      <Item{0}>' -f $requiredIndex))
        [void]$builder.AppendLine(('        <PackageName Value="{0}"/>' -f $requiredName))
        [void]$builder.AppendLine(('      </Item{0}>' -f $requiredIndex))
    }
    [void]$builder.AppendLine('    </RequiredPkgs>')
    [void]$builder.AppendLine('    <UsageOptions>')
    [void]$builder.AppendLine('      <UnitPath Value="$(PkgOutDir)"/>')
    [void]$builder.AppendLine('    </UsageOptions>')
    [void]$builder.AppendLine('    <PublishOptions>')
    [void]$builder.AppendLine('      <Version Value="2"/>')
    [void]$builder.AppendLine('    </PublishOptions>')
    [void]$builder.AppendLine('  </Package>')
    [void]$builder.AppendLine('</CONFIG>')

    $packagePath = Join-Path $OutputDirectory ($Definition.Name + '.lpk')
    [System.IO.File]::WriteAllText($packagePath, $builder.ToString(), [System.Text.UTF8Encoding]::new($false))
    Write-Output ('Regenerated {0} with {1} units.' -f $packagePath, $sourceFiles.Count)
}

New-Item -ItemType Directory -Force $PackageDirectory | Out-Null
foreach ($packageDefinition in $packageDefinitions) {
    Write-TyFPCodePackage -Definition $packageDefinition -RepoRoot $repoRoot -OutputDirectory $PackageDirectory
}
