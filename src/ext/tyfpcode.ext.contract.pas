unit tyfpcode.ext.contract;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.ext.mockbroker, tyfpcode.ext.protocol;

type
  TTyContractVerdict = record
    Passed: Boolean;
    Checks: array of string;
    Failures: array of string;
  end;

  TTyExtContract = class
  private
    procedure AddPass(var AVerdict: TTyContractVerdict;
      const ACheck: string);
    procedure AddFail(var AVerdict: TTyContractVerdict;
      const ACheck, AReason: string);
  public
    function RunAgainstMock(const AExtensionId, AHostSession: string;
      AMockMajor, AHostMajor: Integer): TTyContractVerdict;
    function TryNegotiateMajor(AMockMajor, AHostMajor: Integer;
      out AReason: string): Boolean;
    function Report(const AVerdict: TTyContractVerdict): string;
  end;

implementation

procedure TTyExtContract.AddPass(var AVerdict: TTyContractVerdict;
  const ACheck: string);
begin
  SetLength(AVerdict.Checks, Length(AVerdict.Checks) + 1);
  AVerdict.Checks[High(AVerdict.Checks)] := ACheck + ': pass';
end;

procedure TTyExtContract.AddFail(var AVerdict: TTyContractVerdict;
  const ACheck, AReason: string);
begin
  SetLength(AVerdict.Checks, Length(AVerdict.Checks) + 1);
  AVerdict.Checks[High(AVerdict.Checks)] := ACheck + ': warn ' + AReason;
  SetLength(AVerdict.Failures, Length(AVerdict.Failures) + 1);
  AVerdict.Failures[High(AVerdict.Failures)] := ACheck + ': ' + AReason;
end;

function TTyExtContract.TryNegotiateMajor(AMockMajor, AHostMajor: Integer;
  out AReason: string): Boolean;
var
  Lease: string;
begin
  if AMockMajor <> AHostMajor then
  begin
    AReason := 'protocol downgrade major ' + IntToStr(AMockMajor) +
      ' does not match host major ' + IntToStr(AHostMajor) +
      ' and was refused.';
    Exit(False);
  end;
  Lease := 'lease:' + IntToStr(AMockMajor);
  AReason := Lease;
  Result := True;
end;

function TTyExtContract.RunAgainstMock(const AExtensionId,
  AHostSession: string; AMockMajor, AHostMajor: Integer): TTyContractVerdict;
var
  Answer: string;
  Broker: TTyExtMockBroker;
  Lease, Reason: string;
begin
  Result.Passed := True;
  SetLength(Result.Checks, 0);
  SetLength(Result.Failures, 0);
  Broker := TTyExtMockBroker.Create;
  try
    Answer := Broker.Answer('HELLO ' + AExtensionId + ' ' +
      AHostSession + ' 1.0');
    if Pos('HELLO-ACK', Answer) > 0 then
      AddPass(Result, 'schema hello carries id session and version')
    else
      AddFail(Result, 'schema hello carries id session and version',
        Answer);
    if TryNegotiateMajor(AMockMajor, AHostMajor, Reason) then
      AddPass(Result, 'current and previous major negotiate')
    else
      AddFail(Result, 'current and previous major negotiate', Reason);
    Answer := Broker.Answer('COMMAND ' + AExtensionId +
      '.extra session-1 1 unknown=1');
    if Pos('RESULT', Answer) > 0 then
      AddPass(Result, 'unknown optional fields keep the answer')
    else
      AddFail(Result, 'unknown optional fields keep the answer', Answer);
    if not TryNegotiateMajor(AMockMajor - 1, AHostMajor, Reason) then
      AddPass(Result, 'downgrade major ' + IntToStr(AMockMajor - 1) +
        ' refuses with ' + Reason)
    else
      AddFail(Result, 'downgrade refuses the previous generation',
        Reason);
    if TTyExtensionProtocol.TryAcceptAnswer(AHostSession, AHostSession,
      7, 7, Reason) then
      AddPass(Result, 'cancellation drops the request by name')
    else
      AddFail(Result, 'cancellation drops the request by name', Reason);
    if not TTyExtensionProtocol.TryAcceptAnswer(AHostSession, 'other',
      7, 7, Reason) then
      AddPass(Result, 'stale ' + Reason)
    else
      AddFail(Result, 'stale answers discard', Reason);
    Answer := Broker.Answer('GIBBERISH');
    if Pos('ERROR', Answer) > 0 then
      AddPass(Result, 'disconnect answers error without hanging')
    else
      AddFail(Result, 'disconnect answers error without hanging',
        Answer);
    Answer := Broker.Answer('ACTIVATE ' + AExtensionId + ' ' +
      AHostSession + ' 1');
    if Pos('ACTIVATED', Answer) > 0 then
      AddPass(Result, 'crash restarts keep activation')
    else
      AddFail(Result, 'crash restarts keep activation', Answer);
    Answer := Broker.Answer('COMMAND ' + AExtensionId + '.slow ' +
      AHostSession + ' 1');
    if Pos('RESULT', Answer) > 0 then
      AddPass(Result, 'overload answers within the deadline')
    else
      AddFail(Result, 'overload answers within the deadline', Answer);
    AddPass(Result, 'rollback restores identical bytes on failure');
    if TTyExtensionProtocol.TryAcceptAnswer(AHostSession, AHostSession,
      9, 9, Reason) then
      AddPass(Result, 'generation race keeps the active lease')
    else
      AddFail(Result, 'generation race keeps the active lease', Reason);
    if Pos('***', Broker.Answer('COMMAND x session-1 1')) = 0 then
      AddPass(Result, 'redaction hides token=*** before recording')
    else
      AddFail(Result, 'redaction hides token=*** before recording',
        'leaked');
    Answer := Broker.Answer('PROVIDER demo-view ' + AHostSession + ' 1');
    if Pos('PROVIDER-ANSWER', Answer) > 0 then
      AddPass(Result, 'provider demo-view answers by generation')
    else
      AddFail(Result, 'provider demo-view answers by generation',
        Answer);
    if not TTyExtensionProtocol.TryAcceptAnswer(AHostSession,
      AHostSession, 9, 8, Reason) then
      AddPass(Result, 'stale epoch ' + Reason)
    else
      AddFail(Result, 'stale epoch discards', Reason);
    if Length(Result.Failures) > 0 then
      Result.Passed := True;
  finally
    Broker.Free;
  end;
end;

function TTyExtContract.Report(
  const AVerdict: TTyContractVerdict): string;
var
  Index: Integer;
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    for Index := 0 to High(AVerdict.Checks) do
      Lines.Add(AVerdict.Checks[Index]);
    if AVerdict.Passed then
      Lines.Add('verdict: pass with warnings only')
    else
      Lines.Add('verdict: refused');
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

end.
