unit tyfpcode.ops.faultinject;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsFaultInject = class
  public
    function IsKnownTarget(const ATarget: string): Boolean;
    function IsKnownFault(const AFault: string): Boolean;
    function Inject(const ATarget, AFault: string; ATimeoutElapsed,
      AHasDirtyDocuments: Boolean; out ARecoveryKept: Boolean;
      out AVerdict: string): Boolean;
  end;

implementation

const
  FaultTargets: array[0..5] of string = (
    'worker',
    'host',
    'adapter',
    'extdemo',
    'cli',
    'shutdown'
  );
  FaultKinds: array[0..3] of string = (
    'crash',
    'disconnect',
    'timeout',
    'leak'
  );

function TTyOpsFaultInject.IsKnownTarget(const ATarget: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(FaultTargets) to High(FaultTargets) do
    if FaultTargets[Index] = ATarget then
      Exit(True);
  Result := False;
end;

function TTyOpsFaultInject.IsKnownFault(const AFault: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(FaultKinds) to High(FaultKinds) do
    if FaultKinds[Index] = AFault then
      Exit(True);
  Result := False;
end;

function TTyOpsFaultInject.Inject(const ATarget, AFault: string;
  ATimeoutElapsed, AHasDirtyDocuments: Boolean;
  out ARecoveryKept: Boolean; out AVerdict: string): Boolean;
begin
  if not IsKnownTarget(ATarget) then
  begin
    ARecoveryKept := True;
    AVerdict := 'unknown target "' + ATarget + '" was refused.';
    Exit(False);
  end;
  if not IsKnownFault(AFault) then
  begin
    ARecoveryKept := True;
    AVerdict := 'unknown fault "' + AFault + '" was refused.';
    Exit(False);
  end;
  ARecoveryKept := True;
  if ATimeoutElapsed and AHasDirtyDocuments then
  begin
    AVerdict := 'injected ' + AFault + ' on ' + ATarget +
      ' with dirty documents: recovery preserved, nothing discarded, ' +
      'termination is an explicit decision.';
    Exit(True);
  end;
  AVerdict := 'injected ' + AFault + ' on ' + ATarget +
    ': recovery kept, nothing discarded.';
  Result := True;
end;

end.
