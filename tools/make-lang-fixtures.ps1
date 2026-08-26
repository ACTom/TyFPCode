[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$root = Join-Path $repoRoot 'tests\fixtures\lang\refs'
New-Item -ItemType Directory -Force $root | Out-Null

function Write-Unit {
    param([string]$Name, [string[]]$Lines)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes((($Lines -join "`r`n") + "`r`n"))
    [System.IO.File]::WriteAllBytes((Join-Path $root $Name), $bytes)
    Write-Output ('{0} {1} bytes' -f $Name, $bytes.Length)
}

Write-Unit 'refs_target.pas' @(
    'unit refs_target;',
    '',
    '{$mode objfpc}{$H+}',
    '',
    'interface',
    '',
    'type',
    '  TRefsTarget = class',
    '  public',
    '    function Wanted(AValue: Integer): Integer;',
    '  end;',
    '',
    'function PlainWanted(AValue: Integer): Integer;',
    '',
    'implementation',
    '',
    'function TRefsTarget.Wanted(AValue: Integer): Integer;',
    'begin',
    '  Result := AValue;',
    'end;',
    '',
    'function PlainWanted(AValue: Integer): Integer;',
    'begin',
    '  Result := AValue;',
    'end;',
    '',
    'end.'
)

Write-Unit 'refs_caller.pas' @(
    'unit refs_caller;',
    '',
    '{$mode objfpc}{$H+}',
    '',
    'interface',
    '',
    'uses',
    '  refs_target;',
    '',
    'function CallQualified: Integer;',
    'function CallPlain: Integer;',
    '',
    'implementation',
    '',
    'function CallQualified: Integer;',
    'var',
    '  Target: TRefsTarget;',
    'begin',
    '  Target := TRefsTarget.Create;',
    '  try',
    '    Result := Target.Wanted(1);',
    '  finally',
    '    Target.Free;',
    '  end;',
    'end;',
    '',
    'function CallPlain: Integer;',
    'begin',
    '  Result := PlainWanted(2);',
    'end;',
    '',
    'end.'
)

Write-Unit 'refs_second.pas' @(
    'unit refs_second;',
    '',
    '{$mode objfpc}{$H+}',
    '',
    'interface',
    '',
    'uses',
    '  refs_target;',
    '',
    'function SecondQualified: Integer;',
    'function SecondPlain: Integer;',
    '',
    'implementation',
    '',
    'function SecondQualified: Integer;',
    'var',
    '  Target: TRefsTarget;',
    'begin',
    '  Target := TRefsTarget.Create;',
    '  try',
    '    Result := Target.Wanted(3);',
    '  finally',
    '    Target.Free;',
    '  end;',
    'end;',
    '',
    'function SecondPlain: Integer;',
    'begin',
    '  Result := PlainWanted(4);',
    'end;',
    '',
    'end.'
)
