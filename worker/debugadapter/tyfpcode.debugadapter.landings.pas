unit tyfpcode.debugadapter.landings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DbgIntfBaseTypes, FpDbgClasses, FpDbgInfo,
  FpdMemoryTools, FpDbgUtil, tyfpcode.debugadapter.stacks;

type
  TTyLanding = record
    Address: TDBGPtr;
    Frame: TDBGPtr;
    IsFinally: Boolean;
    IsOfInnermost: Boolean;
  end;
  TTyLandingArray = array of TTyLanding;

  TTyHandlerKind = (thkNone, thkTable, thkFinally, thkCatch, thkOn);

  TTyLandings = class
  private
    FAddresses: array of TDBGPtr;
    FFound: TTyLandingArray;
    FKinds: array of TTyHandlerKind;
    FProcess: TDbgProcess;
    FStacks: TTyStacks;
    FUnwinder: TDBGPtr;
    FUnwinderIsKnown: Boolean;
    function EntryOf(AAddress: TDBGPtr; out ALine: Cardinal;
      out AFileName: string): TDBGPtr;
    function KindOf(AHandler: TDBGPtr): TTyHandlerKind;
    procedure Add(AAddress, AFrame: TDBGPtr; AIsFinally,
      AIsOfInnermost: Boolean);
    procedure AddFilters(ATable, ABase, AFrame: TDBGPtr;
      AIsOfInnermost: Boolean);
    function IsCaught(APlace, AFrame: TDBGPtr;
      AIsOfInnermost: Boolean): Boolean;
    procedure CollectChain(AThread: TDbgThread);
    procedure CollectTables(AThread: TDbgThread);
  public
    constructor Create(AProcess: TDbgProcess; AStacks: TTyStacks);
    function CleanupAt(AAddress: TDBGPtr; out ATarget: TDBGPtr): Boolean;
    function LeavesAt(AAddress: TDBGPtr): Boolean;
    function Unwinder: TDBGPtr;
    function IsHidden(AFinally: TDBGPtr): Boolean;
    function Of_(AThread: TDbgThread): TTyLandingArray;
  end;

implementation

{$IFDEF WINDOWS}
uses
  Windows;
{$ENDIF}

const
  MostFrames = 256;
  MostScopes = 4096;
  MostFilters = 1024;
  ScopeFinally = 0;
  ScopeCatchAll = 1;
  ScopeImplicit = 2;
  HasHandlerFlags = 3;
  EndOfChain = $FFFFFFFF;
  CallCode = $E8;
  NopCode = $90;
  CallSize = 5;

type
  TTyScope = packed record
    Kind, First, After, Handler: DWord;
  end;

  TTyChainLink = packed record
    Next, Handler, Frame, Argument: DWord;
  end;

  TTyFilter = packed record
    ClassPlace, Handler: DWord;
  end;

constructor TTyLandings.Create(AProcess: TDbgProcess; AStacks: TTyStacks);
begin
  inherited Create;
  FProcess := AProcess;
  FStacks := AStacks;
end;

function TTyLandings.KindOf(AHandler: TDBGPtr): TTyHandlerKind;
var
  Index: Integer;
  Name: string;
  Routine: TFpSymbol;
begin
  for Index := 0 to High(FAddresses) do
    if FAddresses[Index] = AHandler then
      Exit(FKinds[Index]);
  Result := thkNone;
  Routine := FProcess.FindProcSymbol(AHandler);
  if Assigned(Routine) then
  begin
    Name := LowerCase(Routine.Name);
    Routine.ReleaseReference;
    if Pos('fpc_specific_handler', Name) > 0 then
      Result := thkTable
    else if Pos('fpc_finally_handler', Name) > 0 then
      Result := thkFinally
    else if (Pos('fpc_except_handler', Name) > 0) or
      (Pos('fpc_except_safecall', Name) > 0) then
      Result := thkCatch
    else if Pos('fpc_on_handler', Name) > 0 then
      Result := thkOn;
  end;
  FAddresses := Concat(FAddresses, [AHandler]);
  FKinds := Concat(FKinds, [Result]);
end;

function TTyLandings.EntryOf(AAddress: TDBGPtr; out ALine: Cardinal;
  out AFileName: string): TDBGPtr;
var
  Owner: TDBGPtr;
  Routine: TFpSymbol;
begin
  Result := 0;
  ALine := 0;
  AFileName := '';
  Owner := FStacks.OwnerOf(AAddress);
  if Owner <> 0 then
    AAddress := Owner;
  Routine := FProcess.FindProcSymbol(AAddress);
  if Routine = nil then
    Exit;
  if IsTargetNotNil(Routine.Address) then
    Result := Routine.Address.Address;
  ALine := Routine.Line;
  AFileName := Routine.FileName;
  Routine.ReleaseReference;
end;

function TTyLandings.IsHidden(AFinally: TDBGPtr): Boolean;
var
  Address, Entry, First, Last: TDBGPtr;
  Addresses: TDBGPtrArray;
  FileName: string;
  Line: Cardinal;
begin
  Result := True;
  Entry := EntryOf(AFinally, Line, FileName);
  if (Entry = 0) or (Entry = AFinally) or (Line = 0) or
    not FProcess.FindProcStartEndPC(AFinally, First, Last) then
    Exit;
  EntryOf(Entry, Line, FileName);
  Addresses := nil;
  if (Line = 0) or not FProcess.GetLineAddresses(FileName, Line,
    Addresses) then
    Exit(False);
  for Address in Addresses do
    if (Address >= First) and (Address < Last) then
      Exit;
  Result := False;
end;

function TTyLandings.CleanupAt(AAddress: TDBGPtr;
  out ATarget: TDBGPtr): Boolean;
var
  Code: array[0..11] of Byte;
  FileName: string;
  Line: Cardinal;
  Offset: LongInt;
  Place: Integer;
  Routine: TDBGPtr;
begin
  ATarget := 0;
  Result := FProcess.ReadData(AAddress, SizeOf(Code), Code);
  if not Result then
    Exit;
  Place := 0;
  while (Place < 3) and (Code[Place] = NopCode) do
    Inc(Place);
  if FProcess.Mode = dm64 then
  begin
    Result := (Code[Place] = $48) and (Code[Place + 1] = $89) and
      (Code[Place + 2] = $E9);
    Inc(Place, 3);
  end
  else
  begin
    Result := (Code[Place] = $89) and (Code[Place + 1] = $E8);
    Inc(Place, 2);
  end;
  Result := Result and (Code[Place] = CallCode);
  if not Result then
    Exit;
  Offset := 0;
  Move(Code[Place + 1], Offset, SizeOf(Offset));
  ATarget := TDBGPtr(Int64(AAddress) + Place + CallSize + Offset);
  Routine := EntryOf(AAddress, Line, FileName);
  Result := (Routine <> 0) and (Routine <> ATarget) and
    (EntryOf(ATarget, Line, FileName) = Routine);
end;

function TTyLandings.LeavesAt(AAddress: TDBGPtr): Boolean;
var
  Code: array[0..CallSize - 1] of Byte;
  Offset: LongInt;
  Routine: TFpSymbol;
begin
  Result := (FProcess.Mode = dm32) and FProcess.ReadData(AAddress,
    SizeOf(Code), Code) and (Code[0] = CallCode);
  if not Result then
    Exit;
  Offset := 0;
  Move(Code[1], Offset, SizeOf(Offset));
  Routine := FProcess.FindProcSymbol(TDBGPtr(Int64(AAddress) + CallSize +
    Offset));
  Result := Assigned(Routine) and (Pos('fpc_leave', LowerCase(
    Routine.Name)) > 0);
  Routine.ReleaseReference;
end;

function TTyLandings.Unwinder: TDBGPtr;
var
  Routine: TFpSymbol;
  Routines: TFpSymbolArray;
begin
  if not FUnwinderIsKnown and (FProcess.Mode = dm64) then
  begin
    Routines := nil;
    FProcess.FindProcSymbol('_fpc_local_unwind', nil, Routines, True);
    for Routine in Routines do
    begin
      if IsTargetNotNil(Routine.Address) then
        FUnwinder := Routine.Address.Address;
      Routine.ReleaseReference;
    end;
  end;
  FUnwinderIsKnown := True;
  Result := FUnwinder;
end;

procedure TTyLandings.Add(AAddress, AFrame: TDBGPtr; AIsFinally,
  AIsOfInnermost: Boolean);
var
  FileName: string;
  Landing: TTyLanding;
  Line: Cardinal;
begin
  if AIsFinally then
  begin
    if IsHidden(AAddress) then
      Exit;
  end
  else
  begin
    EntryOf(AAddress, Line, FileName);
    if Line = 0 then
      Exit;
  end;
  Landing.Address := AAddress;
  Landing.Frame := AFrame;
  Landing.IsFinally := AIsFinally;
  Landing.IsOfInnermost := AIsOfInnermost;
  FFound := Concat(FFound, [Landing]);
end;

procedure TTyLandings.AddFilters(ATable, ABase, AFrame: TDBGPtr;
  AIsOfInnermost: Boolean);
var
  Count: LongInt;
  Filter: TTyFilter;
  Index: Integer;
begin
  Count := 0;
  if not FProcess.ReadData(ATable, SizeOf(Count), Count) or
    (Count > MostFilters) then
    Exit;
  for Index := 0 to Count - 1 do
    if FProcess.ReadData(ATable + SizeOf(Count) +
      TDBGPtr(Index) * SizeOf(Filter), SizeOf(Filter), Filter) then
      Add(ABase + Filter.Handler, AFrame, False, AIsOfInnermost);
end;

function TTyLandings.IsCaught(APlace, AFrame: TDBGPtr;
  AIsOfInnermost: Boolean): Boolean;
var
  Base, Data: TDBGPtr;
  Count, Handler: DWord;
  Header: array[0..3] of Byte;
  Index: Integer;
  Range: PTyRoutineRange;
  Scope: TTyScope;
begin
  Result := False;
  Range := FStacks.RangeOf(APlace);
  if Range = nil then
    Exit;
  Base := FStacks.BaseOf(APlace);
  if (Range^.Unwinding and 1 <> 0) or not FProcess.ReadData(Base +
    Range^.Unwinding, SizeOf(Header), Header) or
    ((Header[0] shr 3) and HasHandlerFlags = 0) then
    Exit;
  Data := Base + Range^.Unwinding + SizeOf(Header) +
    TDBGPtr((Header[2] + 1) and not 1) * 2;
  Handler := 0;
  Count := 0;
  if not FProcess.ReadData(Data, SizeOf(Handler), Handler) or
    (KindOf(Base + Handler) <> thkTable) or
    not FProcess.ReadData(Data + 4, SizeOf(Count), Count) or
    (Count > MostScopes) then
    Exit;
  Dec(APlace, Base);
  for Index := 0 to Integer(Count) - 1 do
  begin
    if not FProcess.ReadData(Data + 8 + TDBGPtr(Index) * SizeOf(Scope),
      SizeOf(Scope), Scope) then
      Exit;
    if (APlace < Scope.First) or (APlace >= Scope.After) then
      Continue;
    case Scope.Kind of
      ScopeFinally:
        Add(Base + Scope.Handler, AFrame, True, AIsOfInnermost);
      ScopeCatchAll, ScopeImplicit:
        begin
          Add(Base + Scope.After, AFrame, False, AIsOfInnermost);
          Exit(True);
        end;
    else
      AddFilters(Base + Scope.Kind, Base, AFrame, AIsOfInnermost);
    end;
  end;
end;

procedure TTyLandings.CollectTables(AThread: TDbgThread);
var
  Entry: TDbgCallstackEntry;
  Index: Integer;
  Innermost: TDBGPtr;
begin
  FStacks.Fill(AThread);
  Innermost := 0;
  if AThread.CallStackEntryList.Count > 0 then
    Innermost := AThread.CallStackEntryList[0].FrameAdress;
  Index := 0;
  while (Index < AThread.CallStackEntryList.Count) and
    (Index < MostFrames) do
  begin
    Entry := AThread.CallStackEntryList[Index];
    if IsCaught(Entry.AnAddress, Entry.FrameAdress,
      Entry.FrameAdress = Innermost) then
      Exit;
    Inc(Index);
  end;
end;

{$IFDEF WINDOWS}
type
  TThreadFacts = record
    Status: LongInt;
    Block: QWord;
    ProcessNumber, ThreadNumber: QWord;
    Affinity: QWord;
    Priority, BasePriority: LongInt;
  end;

function NtQueryInformationThread(AThread: THandle; AKind: LongInt;
  out AFacts: TThreadFacts; ASize: DWord; ARead: PDWord): LongInt; stdcall;
  external 'ntdll.dll';

procedure TTyLandings.CollectChain(AThread: TDbgThread);
var
  Block: QWord;
  Count: Integer;
  Facts: TThreadFacts;
  Innermost, Place: DWord;
  IsInnermost: Boolean;
  Link: TTyChainLink;
begin
  Block := 0;
  Place := EndOfChain;
  if (NtQueryInformationThread(AThread.Handle, 0, Facts, SizeOf(Facts),
    nil) < 0) or not FProcess.ReadData(Facts.Block, SizeOf(Block),
    Block) or (Block = 0) or
    not FProcess.ReadData(Block, SizeOf(Place), Place) then
    Exit;
  Innermost := DWord(AThread.GetStackBasePointerRegisterValue);
  for Count := 1 to MostFrames do
  begin
    if (Place = EndOfChain) or (Place = 0) or
      not FProcess.ReadData(Place, SizeOf(Link), Link) then
      Exit;
    IsInnermost := Link.Frame = Innermost;
    case KindOf(Link.Handler) of
      thkFinally:
        Add(Link.Argument, Link.Frame, True, IsInnermost);
      thkCatch:
        begin
          Add(Link.Argument, Link.Frame, False, IsInnermost);
          Exit;
        end;
      thkOn:
        AddFilters(Link.Argument, 0, Link.Frame, IsInnermost);
    end;
    Place := Link.Next;
  end;
end;
{$ELSE}
procedure TTyLandings.CollectChain(AThread: TDbgThread);
begin
end;
{$ENDIF}

function TTyLandings.Of_(AThread: TDbgThread): TTyLandingArray;
begin
  FFound := nil;
  if FProcess.Mode = dm64 then
    CollectTables(AThread)
  else
    CollectChain(AThread);
  Result := FFound;
  FFound := nil;
end;

end.
