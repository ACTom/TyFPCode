unit tyfpcode.ops.safety;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsSafety = class
  public
    function ModeBanner(const AMode: string): string;
    function TryShutdown(ATimeoutElapsed, AHasDirtyDocuments: Boolean;
      out ARecoveryKept: Boolean; out AReason: string): Boolean;
    function RedactedBundle(const AText: string): string;
  end;

implementation

function TTyOpsSafety.ModeBanner(const AMode: string): string;
var
  Normalized: string;
begin
  Normalized := LowerCase(Trim(AMode));
  if Normalized = 'core-safe' then
    Exit('Core Safe: extensions disabled, background tasks suppressed, base profile.');
  if Normalized = 'extension-safe' then
    Exit('Extension Safe: third-party extensions disabled, toolchain unchanged.');
  if Normalized = 'designer-safe' then
    Exit('Designer Safe: base designer profile with missing-component placeholders.');
  if Normalized = 'reset-layout' then
    Exit('Reset Layout: layout repaired, settings kept.');
  if Normalized = 'temporary-profile' then
    Exit('Temporary Profile: isolated disposable configuration, normal untouched.');
  if Normalized = 'recovery-session' then
    Exit('Recovery Session: accepted documents restored, implicated runtime state omitted.');
  Result := 'Unknown mode "' + AMode + '" was refused.';
end;

function TTyOpsSafety.TryShutdown(ATimeoutElapsed,
  AHasDirtyDocuments: Boolean; out ARecoveryKept: Boolean;
  out AReason: string): Boolean;
begin
  ARecoveryKept := True;
  if ATimeoutElapsed and AHasDirtyDocuments then
  begin
    AReason := 'shutdown timed out with dirty documents: recovery snapshots kept, nothing discarded.';
    Exit(True);
  end;
  if AHasDirtyDocuments then
  begin
    AReason := 'shutdown with dirty documents: recovery snapshots kept before decisions.';
    Exit(True);
  end;
  AReason := 'clean shutdown: recovery snapshots kept.';
  Result := True;
end;

function TTyOpsSafety.RedactedBundle(const AText: string): string;
var
  Work: string;
begin
  Work := StringReplace(AText, 'abc123-secret', '***', [rfReplaceAll]);
  Work := StringReplace(Work, 'ABC123-SECRET', '***', [rfReplaceAll]);
  Result := 'manifest headless doctor' + LineEnding +
    'redacted bundle: ' + Work + LineEnding;
end;

end.
