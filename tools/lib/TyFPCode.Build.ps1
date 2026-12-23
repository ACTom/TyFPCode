function Get-TyFPCodeLazarusConfigPath {
    param(
        [Parameter(Mandatory)] [string] $RepoRoot
    )

    if (-not [string]::IsNullOrWhiteSpace($env:TYFPCODE_LAZARUS_CONFIG)) {
        return $env:TYFPCODE_LAZARUS_CONFIG
    }
    return (Join-Path $RepoRoot 'build/lazarus-config')
}

function Assert-TyFPCodeCheckoutDepth {
    param(
        [Parameter(Mandatory)] [string] $RepoRoot
    )

    $maximumLength = 110
    if ($RepoRoot.Length -gt $maximumLength) {
        throw ('The checkout path is too deep for FPC 3.2.2 ({0} characters, at most {1}): {2}. Its internal linker cannot open object files whose directory and unit name together exceed about 240 characters, and packages compile about 65 characters below the checkout. Clone somewhere shorter.' -f $RepoRoot.Length, $maximumLength, $RepoRoot)
    }
}

function Assert-TyFPCodeSubmodulesPresent {
    param(
        [Parameter(Mandatory)] [string] $RepoRoot
    )

    $probePath = Join-Path $RepoRoot 'deps/tycontrols/tycontrols.lpk'
    if (-not (Test-Path -LiteralPath $probePath -PathType Leaf)) {
        throw "The tools build against the pinned dependencies, which are not checked out: $probePath is missing. Run: git submodule update --init"
    }
}

function Register-TyFPCodePinnedDependencies {
    param(
        [Parameter(Mandatory)] [string] $LazBuild,
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $ConfigPath
    )

    if (-not [string]::IsNullOrWhiteSpace($env:TYFPCODE_LAZARUS_CONFIG)) {
        return
    }
    Assert-TyFPCodeSubmodulesPresent -RepoRoot $RepoRoot
    New-Item -ItemType Directory -Force $ConfigPath | Out-Null
    $linksPath = Join-Path $ConfigPath 'packagefiles.xml'
    $registeredLinks = ''
    if (Test-Path -LiteralPath $linksPath -PathType Leaf) {
        $registeredLinks = Get-Content -Raw -LiteralPath $linksPath
    }
    $pinnedPackages = [ordered]@{
        encconv_package = 'deps/encconv/encconv/encconv_package.lpk'
        BGRABitmapPack = 'deps/bgrabitmap/bgrabitmap/bgrabitmappack.lpk'
        atflatcontrols_package = 'deps/atflatcontrols/atflatcontrols/atflatcontrols_package.lpk'
        atsynedit_package = 'deps/atsynedit/atsynedit/atsynedit_package.lpk'
        tycontrols = 'deps/tycontrols/tycontrols.lpk'
        tycontrols_db = 'deps/tycontrols/tycontrols_db.lpk'
    }
    foreach ($packageName in $pinnedPackages.Keys) {
        if ($registeredLinks -match [regex]::Escape('"' + $packageName + '"')) {
            continue
        }
        $packagePath = Join-Path $RepoRoot $pinnedPackages[$packageName]
        $previousErrorAction = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & $LazBuild "--pcp=$ConfigPath" '--add-package-link' $packagePath 2>&1 | Out-Null
            $linkExitCode = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $previousErrorAction
        }
        if ($linkExitCode -ne 0) {
            throw "Package link failed: $packageName"
        }
    }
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
        if ($statusLine -match '^Test count:\s*(\d+)\s*$') {
            $recordedCount = [int]$Matches[1]
        }
    }
    if ($recordedCount -lt 0) {
        throw "the status document carries no 'Test count: <n>' line: $StatusPath"
    }
    return $recordedCount
}

function Get-TyFPCodeProjectVersion {
    param(
        [Parameter(Mandatory)] [string] $ProjectPath
    )

    if (-not (Test-Path -LiteralPath $ProjectPath -PathType Leaf)) {
        throw "the project file is missing: $ProjectPath"
    }
    [xml]$projectDocument = Get-Content -Raw -LiteralPath $ProjectPath
    $versionInfo = $projectDocument.CONFIG.ProjectOptions.VersionInfo
    if ($null -eq $versionInfo) {
        throw "the project file declares no version: $ProjectPath"
    }
    $fields = foreach ($fieldName in 'MajorVersionNr', 'MinorVersionNr', 'RevisionNr', 'BuildNr') {
        $fieldNode = $versionInfo.SelectSingleNode($fieldName)
        if ($null -eq $fieldNode) { '0' } else { $fieldNode.GetAttribute('Value') }
    }
    return ($fields -join '.')
}

function Get-TyFPCodeGitRevision {
    param(
        [Parameter(Mandatory)] [string] $RepoRoot
    )

    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $revision = & git -C $RepoRoot rev-parse HEAD 2>$null
        if ($LASTEXITCODE -ne 0) {
            return ''
        }
        return ([string]$revision).Trim()
    }
    finally {
        $ErrorActionPreference = $previousErrorAction
    }
}

function Get-TyFPCodeDependencyFingerprint {
    param(
        [Parameter(Mandatory)] [string] $RepoRoot
    )

    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $pinLines = & git -C $RepoRoot ls-tree HEAD deps/ 2>$null
        if (($LASTEXITCODE -ne 0) -or ($null -eq $pinLines)) {
            return ''
        }
    }
    finally {
        $ErrorActionPreference = $previousErrorAction
    }
    $pinBytes = [System.Text.Encoding]::UTF8.GetBytes(($pinLines -join "`n"))
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    try {
        return (($hasher.ComputeHash($pinBytes) | ForEach-Object { $_.ToString('x2') }) -join '')
    }
    finally {
        $hasher.Dispose()
    }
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

function Get-TyFPCodeApplicationProject {
    return @(
        'ide/tyfpcode.lpi',
        'worker/langworker/tyfpcode.langworker.lpi',
        'worker/docworker/tyfpcode.docworker.lpi',
        'worker/designerhost/tyfpcode.designerhost.lpi',
        'worker/debugadapter/tyfpcode.debugadapter.lpi',
        'worker/testadapter/tyfpcode.testadapter.lpi',
        'worker/diagcollector/tyfpcode.diagcollector.lpi',
        'worker/extdemo/tyfpcode.extdemo.lpi',
        'worker/cli/tyfpcode.cli.lpi'
    )
}

function Find-TyFPCodeNativeControl {
    param(
        [Parameter(Mandatory)] [string[]] $Roots
    )

    $nativeNames = 'TEdit|TComboBox|TListBox|TMemo|TButton|TBitBtn|TSpeedButton|TPanel|TLabel|TImage|TCheckBox|TRadioButton|TSplitter|TPageControl|TTabSheet|TTreeView|TListView|TStatusBar|TToolBar|TScrollBox|TGroupBox|TProgressBar|TShape|TBevel'
    $findings = @()
    foreach ($sourceFile in (Get-ChildItem -LiteralPath $Roots -Recurse -File | Where-Object { $_.Extension -in @('.pas', '.lpr', '.lfm') })) {
        $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $sourceFile.FullName
        if ($sourceFile.Extension -eq '.lfm') {
            $pattern = "(?m)^\s*(object|inherited)\s+\w+\s*:\s*($nativeNames)\b"
        }
        else {
            $text = $text -replace "'(''|[^'])*'", ''
            $pattern = "\b($nativeNames)\b"
        }
        foreach ($match in [regex]::Matches($text, $pattern)) {
            $findings += "$($sourceFile.FullName): $($match.Value.Trim())"
        }
    }
    return $findings
}

function Find-TyFPCodeMemoView {
    param(
        [Parameter(Mandatory)] [string[]] $Roots,
        [string[]] $Exceptions = @()
    )

    $names = @()
    foreach ($sourceFile in (Get-ChildItem -LiteralPath $Roots -Recurse -File | Where-Object { $_.Extension -in @('.pas', '.lpr', '.lfm') })) {
        $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $sourceFile.FullName
        if ($sourceFile.Extension -eq '.lfm') {
            foreach ($match in [regex]::Matches($text, '(?m)^\s*(object|inherited)\s+(\w+)\s*:\s*TTyMemo\b')) {
                $names += $match.Groups[2].Value
            }
            continue
        }
        $code = $text -replace "'(''|[^'])*'", "''"
        foreach ($match in [regex]::Matches($code, '(\w+)\s*:=\s*TTyMemo\.Create\b')) {
            $variable = $match.Groups[1].Value
            $named = [regex]::Match($text, '\b' + [regex]::Escape($variable) + "\.Name\s*:=\s*'(\w+)'")
            if ($named.Success) {
                $names += $named.Groups[1].Value
            }
            else {
                $names += $variable
            }
        }
    }
    return @($names | Where-Object { $_ -notin $Exceptions } | Sort-Object -Unique)
}
