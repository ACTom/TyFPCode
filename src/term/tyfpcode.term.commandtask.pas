unit tyfpcode.term.commandtask;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.term.task;

type
  TTyCommandExecute = function(const ACommandId, AParentOpId: string;
    out AError: string): Boolean of object;

  TTyCommandInvocation = record
    CommandId: string;
    ParentId: string;
  end;

  TTyCommandInvocations = array of TTyCommandInvocation;

  TTyCommandEntry = record
    Id: string;
    Title: string;
    Handler: TTyCommandExecute;
    Deps: TTyTaskNameArray;
  end;

  TTyCommandTaskProvider = class
  private
    FEntries: array of TTyCommandEntry;
    FInvocations: TTyCommandInvocations;
    function Find(const ACommandId: string): Integer;
    function GetInvocationCount: Integer;
    function GetInvocation(AIndex: Integer): TTyCommandInvocation;
  public
    procedure RegisterCommand(const AId, ATitle: string;
      AHandler: TTyCommandExecute);
    function IsRegistered(const ACommandId: string): Boolean;
    procedure SetCommandDeps(const ACommandId: string;
      const ADeps: array of string);
    function ResolveDeps(const ACommandId: string;
      out ARegistered: Boolean): TTyTaskNameArray;
    function Execute(const ACommandId, AParentOpId: string;
      out AError: string): Boolean;
    property InvocationCount: Integer read GetInvocationCount;
    property Invocations[AIndex: Integer]: TTyCommandInvocation
      read GetInvocation;
  end;

implementation

function TTyCommandTaskProvider.Find(const ACommandId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FEntries) do
    if SameText(FEntries[Index].Id, ACommandId) then
      Exit(Index);
  Result := -1;
end;

function TTyCommandTaskProvider.GetInvocationCount: Integer;
begin
  Result := Length(FInvocations);
end;

function TTyCommandTaskProvider.GetInvocation(
  AIndex: Integer): TTyCommandInvocation;
begin
  Result := FInvocations[AIndex];
end;

procedure TTyCommandTaskProvider.RegisterCommand(const AId, ATitle: string;
  AHandler: TTyCommandExecute);
var
  At: Integer;
begin
  At := Find(AId);
  if At >= 0 then
  begin
    FEntries[At].Title := ATitle;
    FEntries[At].Handler := AHandler;
    Exit;
  end;
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[High(FEntries)].Id := AId;
  FEntries[High(FEntries)].Title := ATitle;
  FEntries[High(FEntries)].Handler := AHandler;
  FEntries[High(FEntries)].Deps := nil;
end;

function TTyCommandTaskProvider.IsRegistered(
  const ACommandId: string): Boolean;
var
  At: Integer;
begin
  At := Find(ACommandId);
  Result := (At >= 0) and Assigned(FEntries[At].Handler);
end;

procedure TTyCommandTaskProvider.SetCommandDeps(const ACommandId: string;
  const ADeps: array of string);
var
  At, Index: Integer;
begin
  At := Find(ACommandId);
  if At < 0 then
    Exit;
  SetLength(FEntries[At].Deps, Length(ADeps));
  for Index := 0 to High(ADeps) do
    FEntries[At].Deps[Index] := ADeps[Index];
end;

function TTyCommandTaskProvider.ResolveDeps(const ACommandId: string;
  out ARegistered: Boolean): TTyTaskNameArray;
var
  At: Integer;
begin
  At := Find(ACommandId);
  ARegistered := (At >= 0) and Assigned(FEntries[At].Handler);
  if not ARegistered then
  begin
    SetLength(Result, 0);
    Exit;
  end;
  Result := Copy(FEntries[At].Deps, 0, Length(FEntries[At].Deps));
end;

function TTyCommandTaskProvider.Execute(const ACommandId, AParentOpId: string;
  out AError: string): Boolean;
var
  At: Integer;
  Invocation: TTyCommandInvocation;
begin
  Result := False;
  At := Find(ACommandId);
  if (At < 0) or not Assigned(FEntries[At].Handler) then
  begin
    AError := TaskUnknownCommandPrefix + ACommandId;
    Exit;
  end;
  if not FEntries[At].Handler(ACommandId, AParentOpId, AError) then
    Exit;
  Invocation.CommandId := ACommandId;
  Invocation.ParentId := AParentOpId;
  SetLength(FInvocations, Length(FInvocations) + 1);
  FInvocations[High(FInvocations)] := Invocation;
  AError := '';
  Result := True;
end;

end.
