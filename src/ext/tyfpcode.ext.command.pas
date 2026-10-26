unit tyfpcode.ext.command;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtPendingCommand = record
    CommandId: string;
    RequestId: string;
    DeadlineMs: Int64;
  end;

  TTyExtensionCommands = class
  private
    FCommands: array of string;
    FPending: array of TTyExtPendingCommand;
    FRouting: Boolean;
    function IndexOfCommand(const ACommandId: string): Integer;
    function IndexOfPending(const ARequestId: string): Integer;
  public
    procedure RegisterCommand(const ACommandId: string);
    procedure SetRouting(AIsRouting: Boolean);
    function TryInvoke(const ACommandId, ARequestId: string; ANowMs,
      ATimeoutMs: Int64; out AReason: string): Boolean;
    function TryAnswer(const ARequestId, AResultText: string; ANowMs: Int64;
      out ARouted, AReason: string): Boolean;
    function PendingCount: Integer;
  end;

implementation

function TTyExtensionCommands.IndexOfCommand(
  const ACommandId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FCommands) do
    if FCommands[Index] = ACommandId then
      Exit(Index);
  Result := -1;
end;

function TTyExtensionCommands.IndexOfPending(
  const ARequestId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FPending) do
    if FPending[Index].RequestId = ARequestId then
      Exit(Index);
  Result := -1;
end;

procedure TTyExtensionCommands.RegisterCommand(const ACommandId: string);
var
  Slot: Integer;
begin
  if IndexOfCommand(ACommandId) >= 0 then
    Exit;
  Slot := Length(FCommands);
  SetLength(FCommands, Slot + 1);
  FCommands[Slot] := ACommandId;
end;

procedure TTyExtensionCommands.SetRouting(AIsRouting: Boolean);
begin
  FRouting := AIsRouting;
end;

function TTyExtensionCommands.TryInvoke(const ACommandId, ARequestId: string;
  ANowMs, ATimeoutMs: Int64; out AReason: string): Boolean;
var
  Slot: Integer;
begin
  if IndexOfCommand(ACommandId) < 0 then
  begin
    AReason := 'unknown command "' + ACommandId + '" was refused.';
    Exit(False);
  end;
  if not FRouting then
  begin
    AReason := 'the extension is unavailable and the request ' +
      ARequestId + ' with deadline ' + IntToStr(ATimeoutMs) +
      ' was refused without hanging.';
    Exit(False);
  end;
  Slot := Length(FPending);
  SetLength(FPending, Slot + 1);
  FPending[Slot].CommandId := ACommandId;
  FPending[Slot].RequestId := ARequestId;
  FPending[Slot].DeadlineMs := ANowMs + ATimeoutMs;
  AReason := '';
  Result := True;
end;

function TTyExtensionCommands.TryAnswer(const ARequestId,
  AResultText: string; ANowMs: Int64; out ARouted,
  AReason: string): Boolean;
var
  At: Integer;
begin
  At := IndexOfPending(ARequestId);
  if At < 0 then
  begin
    ARouted := '';
    AReason := 'unknown request "' + ARequestId + '" was refused.';
    Exit(False);
  end;
  if (not FRouting) or (ANowMs > FPending[At].DeadlineMs) then
  begin
    ARouted := '';
    AReason := 'the extension is unavailable and request ' + ARequestId +
      ' missed its deadline and was refused without hanging.';
    FPending[At] := FPending[High(FPending)];
    SetLength(FPending, Length(FPending) - 1);
    Exit(False);
  end;
  ARouted := AResultText;
  AReason := '';
  FPending[At] := FPending[High(FPending)];
  SetLength(FPending, Length(FPending) - 1);
  Result := True;
end;

function TTyExtensionCommands.PendingCount: Integer;
begin
  Result := Length(FPending);
end;

end.
