unit tyfpcode.test.discovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDiscoveredCandidate = record
    SuiteName: string;
    MethodName: string;
    Provisional: Boolean;
  end;

  TTyTestDiscoverer = class
  private
    FCandidates: array of TTyDiscoveredCandidate;
    function IndexOf(const ASuite, AMethod: string): Integer;
    function KeyOf(const ASuite, AMethod: string): string;
  public
    procedure Propose(const ASuite, AMethod: string);
    procedure Confirm(const ASuite, AMethod: string);
    procedure RemoveMissing(const AKept: array of string);
    function Rename(const ASuite, AOldMethod, ANewMethod: string): Boolean;
    function Contains(const ASuite, AMethod: string): Boolean;
    function IsProvisional(const ASuite, AMethod: string): Boolean;
    function HasResult(const ASuite, AMethod: string): Boolean;
    function ProvisionalCount: Integer;
    function CandidateCount: Integer;
  end;

implementation

function TTyTestDiscoverer.KeyOf(const ASuite, AMethod: string): string;
begin
  Result := ASuite + '.' + AMethod;
end;

function TTyTestDiscoverer.IndexOf(const ASuite, AMethod: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FCandidates) do
    if (FCandidates[Index].SuiteName = ASuite) and
      (FCandidates[Index].MethodName = AMethod) then
      Exit(Index);
  Result := -1;
end;

procedure TTyTestDiscoverer.Propose(const ASuite, AMethod: string);
var
  Slot: Integer;
begin
  if IndexOf(ASuite, AMethod) >= 0 then
    Exit;
  Slot := Length(FCandidates);
  SetLength(FCandidates, Slot + 1);
  FCandidates[Slot].SuiteName := ASuite;
  FCandidates[Slot].MethodName := AMethod;
  FCandidates[Slot].Provisional := True;
end;

procedure TTyTestDiscoverer.Confirm(const ASuite, AMethod: string);
var
  At: Integer;
begin
  At := IndexOf(ASuite, AMethod);
  if At < 0 then
    Exit;
  FCandidates[At].Provisional := False;
end;

procedure TTyTestDiscoverer.RemoveMissing(const AKept: array of string);
var
  Index, Kept: Integer;
  Keep: Boolean;
  Survivors: array of TTyDiscoveredCandidate;
begin
  SetLength(Survivors, 0);
  for Index := 0 to High(FCandidates) do
  begin
    Keep := False;
    for Kept := 0 to High(AKept) do
      if AKept[Kept] = KeyOf(FCandidates[Index].SuiteName, FCandidates[Index].MethodName) then
      begin
        Keep := True;
        Break;
      end;
    if Keep then
    begin
      SetLength(Survivors, Length(Survivors) + 1);
      Survivors[High(Survivors)] := FCandidates[Index];
    end;
  end;
  FCandidates := Survivors;
end;

function TTyTestDiscoverer.Rename(const ASuite, AOldMethod,
  ANewMethod: string): Boolean;
var
  At: Integer;
begin
  At := IndexOf(ASuite, AOldMethod);
  Result := At >= 0;
  if not Result then
    Exit;
  if IndexOf(ASuite, ANewMethod) >= 0 then
    Exit(False);
  FCandidates[At].MethodName := ANewMethod;
  Result := True;
end;

function TTyTestDiscoverer.Contains(const ASuite, AMethod: string): Boolean;
begin
  Result := IndexOf(ASuite, AMethod) >= 0;
end;

function TTyTestDiscoverer.IsProvisional(const ASuite,
  AMethod: string): Boolean;
var
  At: Integer;
begin
  At := IndexOf(ASuite, AMethod);
  Result := (At >= 0) and FCandidates[At].Provisional;
end;

function TTyTestDiscoverer.HasResult(const ASuite, AMethod: string): Boolean;
begin
  Result := False;
end;

function TTyTestDiscoverer.ProvisionalCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FCandidates) do
    if FCandidates[Index].Provisional then
      Inc(Result);
end;

function TTyTestDiscoverer.CandidateCount: Integer;
begin
  Result := Length(FCandidates);
end;

end.
