unit tyfpcode.debugadapter.stacks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DbgIntfBaseTypes, FpDbgClasses, FpDbgInfo,
  FpdMemoryTools, FpDbgUtil;

type
  TTyRoutineRange = packed record
    First, After, Unwinding: DWord;
  end;
  PTyRoutineRange = ^TTyRoutineRange;

  TTyImageTable = record
    Base: TDBGPtr;
    Ranges: array of TTyRoutineRange;
  end;

  TTyStacks = class
  private
    FProcess: TDbgProcess;
    FTables: array of TTyImageTable;
    function ReadTable(ABase: TDBGPtr): Integer;
    function TryNumber(AAddress: TDBGPtr; ASize: Integer;
      out ANumber: QWord): Boolean;
  public
    constructor Create(AProcess: TDbgProcess);
    function BaseOf(AAddress: TDBGPtr): TDBGPtr;
    function RangeOf(AAddress: TDBGPtr): PTyRoutineRange;
    function OwnerOf(AAddress: TDBGPtr): TDBGPtr;
    procedure Fill(AThread: TDbgThread);
    procedure Forget;
    property Process: TDbgProcess read FProcess;
  end;

implementation

{$IF defined(WINDOWS) and defined(CPUX86_64)}
  {$DEFINE HasUnwindTables}
{$ENDIF}

{$IFDEF HasUnwindTables}
uses
  Windows;
{$ENDIF}

const
  MostFrames = 2000;
  MostRanges = 1024 * 1024;
  HeaderPlace = $3C;
  RangeDirectory = $A0;
  MostBlocks = 256;
  RoutineAlignment = 16;

constructor TTyStacks.Create(AProcess: TDbgProcess);
begin
  inherited Create;
  FProcess := AProcess;
end;

function TTyStacks.OwnerOf(AAddress: TDBGPtr): TDBGPtr;
var
  After, Count, First: TDBGPtr;

  function IsFinally: Boolean;
  var
    Name: string;
    Routine: TFpSymbol;
  begin
    Routine := FProcess.FindProcSymbol(AAddress);
    Name := '';
    if Assigned(Routine) then
      Name := LowerCase(Routine.Name);
    Result := (Pos('$fin', Name) = 1) or (Pos('fin$', Name) = 1);
    Routine.ReleaseReference;
  end;

begin
  Result := 0;
  if not IsFinally then
    Exit;
  for Count := 1 to MostBlocks do
  begin
    if not FProcess.FindProcStartEndPC(AAddress, First, After) or
      (After <= AAddress) then
      Exit;
    AAddress := (After + RoutineAlignment - 1) and
      not TDBGPtr(RoutineAlignment - 1);
    if not IsFinally then
      Exit(AAddress);
  end;
end;

procedure TTyStacks.Forget;
begin
  FTables := nil;
end;

function TTyStacks.TryNumber(AAddress: TDBGPtr; ASize: Integer;
  out ANumber: QWord): Boolean;
begin
  ANumber := 0;
  Result := FProcess.ReadData(AAddress, ASize, ANumber);
end;

function TTyStacks.ReadTable(ABase: TDBGPtr): Integer;
var
  Bytes, Header, Place: QWord;
begin
  for Result := 0 to High(FTables) do
    if FTables[Result].Base = ABase then
      Exit;
  Result := Length(FTables);
  SetLength(FTables, Result + 1);
  FTables[Result].Base := ABase;
  FTables[Result].Ranges := nil;
  if not TryNumber(ABase + HeaderPlace, 4, Header) or
    not TryNumber(ABase + Header + RangeDirectory, 4, Place) or
    not TryNumber(ABase + Header + RangeDirectory + 4, 4, Bytes) or
    (Place = 0) or (Bytes div SizeOf(TTyRoutineRange) > MostRanges) or
    (Bytes < SizeOf(TTyRoutineRange)) then
    Exit;
  SetLength(FTables[Result].Ranges, Bytes div SizeOf(TTyRoutineRange));
  if not FProcess.ReadData(ABase + Place, Length(FTables[Result].Ranges) *
    SizeOf(TTyRoutineRange), FTables[Result].Ranges[0]) then
    FTables[Result].Ranges := nil;
end;

function TTyStacks.RangeOf(AAddress: TDBGPtr): PTyRoutineRange;
var
  Base, Place: TDBGPtr;
  First, Last, Middle, Table: Integer;
begin
  Result := nil;
  Base := BaseOf(AAddress);
  if Base = 0 then
    Exit;
  Table := ReadTable(Base);
  Place := AAddress - Base;
  First := 0;
  Last := High(FTables[Table].Ranges);
  while First <= Last do
  begin
    Middle := (First + Last) div 2;
    if Place < FTables[Table].Ranges[Middle].First then
      Last := Middle - 1
    else if Place >= FTables[Table].Ranges[Middle].After then
      First := Middle + 1
    else
      Exit(@FTables[Table].Ranges[Middle]);
  end;
end;

{$IFDEF HasUnwindTables}
type
  TStackAddress = record
    Offset: QWord;
    Segment: Word;
    Mode: DWord;
  end;

  TStackFrame = record
    Place, Return, Frame, Stack, Store: TStackAddress;
    Table: Pointer;
    Parameters: array[0..3] of QWord;
    IsFar, IsVirtual: BOOL;
    Reserved: array[0..2] of QWord;
    Helper: array[0..127] of Byte;
  end;

  TStackWalk = function(AMachine: DWord; AProcess, AThread: THandle;
    var AFrame: TStackFrame; AContext, ARead, ATable, ABase,
    ATranslate: Pointer): BOOL; stdcall;

const
  MachineX64 = $8664;
  FlatAddress = 3;
  HelperLibrary = 'dbghelp.dll';
  WalkName = 'StackWalk64';

var
  Walk: TStackWalk;
  Walked: TTyStacks;

function ReadForWalk(AProcess: THandle; AAddress: QWord; ABuffer: Pointer;
  ASize: DWord; ARead: PDWord): BOOL; stdcall;
begin
  Result := Walked.Process.ReadData(AAddress, ASize, ABuffer^);
  if ARead <> nil then
    ARead^ := ASize * DWord(Ord(Boolean(Result)));
end;

function RangeForWalk(AProcess: THandle; AAddress: QWord): Pointer; stdcall;
begin
  Result := Walked.RangeOf(AAddress);
end;

function BaseForWalk(AProcess: THandle; AAddress: QWord): QWord; stdcall;
begin
  Result := Walked.BaseOf(AAddress);
end;

function TTyStacks.BaseOf(AAddress: TDBGPtr): TDBGPtr;
var
  Region: TMemoryBasicInformation;
begin
  Region := Default(TMemoryBasicInformation);
  Result := 0;
  if (VirtualQueryEx(FProcess.Handle, Pointer(PtrUInt(AAddress)), Region,
    SizeOf(Region)) <> 0) and (Region._Type = MEM_IMAGE) then
    Result := TDBGPtr(PtrUInt(Region.AllocationBase));
end;

procedure AddFrame(AThread: TDbgThread; const AContext: TContext);
var
  Entry: TDbgCallstackEntry;

  procedure Put(const AName: string; ANumber: Cardinal; AValue: QWord);
  begin
    Entry.RegisterValueList.DbgRegisterAutoCreate[AName].SetValue(AValue,
      IntToStr(AValue), 8, ANumber);
  end;

begin
  Entry := TDbgCallstackEntry.Create(AThread,
    AThread.CallStackEntryList.Count, AContext.Rbp, AContext.Rip);
  Put('rbx', 3, AContext.Rbx);
  Put('rsi', 4, AContext.Rsi);
  Put('rdi', 5, AContext.Rdi);
  Put('rbp', 6, AContext.Rbp);
  Put('rsp', 7, AContext.Rsp);
  Put('r12', 12, AContext.R12);
  Put('r13', 13, AContext.R13);
  Put('r14', 14, AContext.R14);
  Put('r15', 15, AContext.R15);
  Put('rip', 16, AContext.Rip);
  AThread.CallStackEntryList.Add(Entry);
end;

function TryWalk(AStacks: TTyStacks; AThread: TDbgThread): Boolean;
var
  Buffer: array[0..SizeOf(TContext) + 15] of Byte;
  Context: PContext;
  Frame: TStackFrame;

  function Register_(const AName: string): QWord;
  var
    Found: TDbgRegisterValue;
  begin
    Found := AThread.RegisterValueList.FindRegisterByName(AName);
    Result := 0;
    if Found <> nil then
      Result := Found.NumValue;
  end;

begin
  Result := False;
  if Walk = nil then
    Pointer(Walk) := GetProcAddress(LoadLibrary(HelperLibrary), WalkName);
  if Walk = nil then
    Exit;
  Context := Align(@Buffer[0], 16);
  FillChar(Context^, SizeOf(TContext), 0);
  Context^.ContextFlags := CONTEXT_FULL;
  Context^.Rax := Register_('rax');
  Context^.Rbx := Register_('rbx');
  Context^.Rcx := Register_('rcx');
  Context^.Rdx := Register_('rdx');
  Context^.Rsi := Register_('rsi');
  Context^.Rdi := Register_('rdi');
  Context^.Rbp := Register_('rbp');
  Context^.Rsp := Register_('rsp');
  Context^.R8 := Register_('r8');
  Context^.R9 := Register_('r9');
  Context^.R10 := Register_('r10');
  Context^.R11 := Register_('r11');
  Context^.R12 := Register_('r12');
  Context^.R13 := Register_('r13');
  Context^.R14 := Register_('r14');
  Context^.R15 := Register_('r15');
  Context^.Rip := Register_('rip');
  FillChar(Frame, SizeOf(Frame), 0);
  Frame.Place.Offset := Context^.Rip;
  Frame.Place.Mode := FlatAddress;
  Frame.Frame.Offset := Context^.Rbp;
  Frame.Frame.Mode := FlatAddress;
  Frame.Stack.Offset := Context^.Rsp;
  Frame.Stack.Mode := FlatAddress;
  Walked := AStacks;
  try
    if not Walk(MachineX64, AStacks.Process.Handle, AThread.Handle, Frame,
      Context, @ReadForWalk, @RangeForWalk, @BaseForWalk, nil) then
      Exit;
    while (AThread.CallStackEntryList.Count < MostFrames) and
      Walk(MachineX64, AStacks.Process.Handle, AThread.Handle, Frame,
      Context, @ReadForWalk, @RangeForWalk, @BaseForWalk, nil) and
      (Frame.Place.Offset <> 0) do
      AddFrame(AThread, Context^);
  finally
    Walked := nil;
  end;
  Result := AThread.CallStackEntryList.Count > 1;
end;

procedure TTyStacks.Fill(AThread: TDbgThread);
begin
  if FProcess.Mode <> dm64 then
  begin
    AThread.PrepareCallStackEntryList;
    Exit;
  end;
  if Assigned(AThread.CallStackEntryList) and
    AThread.CallStackEntryList.HasReadAllAvailableFrames then
    Exit;
  AThread.ClearCallStack;
  AThread.PrepareCallStackEntryList(1);
  while AThread.CallStackEntryList.Count > 1 do
    AThread.CallStackEntryList.Delete(1);
  if TryWalk(Self, AThread) then
    AThread.CallStackEntryList.SetHasReadAllAvailableFrames
  else
    AThread.PrepareCallStackEntryList;
end;
{$ELSE}
function TTyStacks.BaseOf(AAddress: TDBGPtr): TDBGPtr;
begin
  Result := 0;
end;

procedure TTyStacks.Fill(AThread: TDbgThread);
begin
  AThread.PrepareCallStackEntryList;
end;
{$ENDIF}

end.
