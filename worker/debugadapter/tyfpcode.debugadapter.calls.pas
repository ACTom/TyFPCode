unit tyfpcode.debugadapter.calls;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SyncObjs, DbgIntfBaseTypes, FpDbgClasses, FpDbgUtil,
  FpDbgInfo, FPDbgController, FpDbgCallContextInfo, FpDbgDwarf,
  FpDbgDwarfDataClasses,
  FpdMemoryTools, FpErrorMessages, FpPascalParser;

type
  TTyCallOutcome = (tcoDone, tcoRaised, tcoHung, tcoEnded, tcoRefused,
    tcoNotHere);
  TTyCallResult = (tcrNumber, tcrAnsiText, tcrUnicodeText, tcrWideText,
    tcrFloat);

  TTyCallAnswer = record
    Outcome: TTyCallOutcome;
    Number: QWord;
    Text: string;
    AsDouble: Double;
    AsSingle: Single;
  end;

  TTyCallGuard = class(TThread)
  private
    FBegun: TEvent;
    FController: TDbgController;
    FEnded: TEvent;
    FFired: Boolean;
    FIdle: TEvent;
  protected
    procedure Execute; override;
  public
    constructor Create(AController: TDbgController);
    destructor Destroy; override;
    procedure Watch;
    function Release: Boolean;
  end;

  TTyProgramCalls = class;

  TTyCallCommand = class(TDbgControllerCallRoutineCmd)
  private
    FCalls: TTyProgramCalls;
    procedure KeepFloat;
  protected
    procedure DoResolveEvent(var AnEvent: TFPDEvent;
      AnEventThread: TDbgThread; out Finished: Boolean); override;
  public
    procedure PutBack;
  end;

  TTyProgramCalls = class
  private
    FCommand: TTyCallCommand;
    FContext: TFpDbgInfoCallContext;
    FController: TDbgController;
    FFloat: array[0..15] of Byte;
    FGuard: TTyCallGuard;
    FHasEnded: Boolean;
    FIsOver: Boolean;
    FMemConvertor: TFpDbgMemConvertor;
    FMemModel: TFpDbgMemModel;
    FMemReader: TFpDbgMemReaderBase;
    FOutcome: TTyCallOutcome;
    FRaiseAddress: TDBGPtr;
    FScope: TFpDbgLocationContext;
    FStackBefore: TDBGPtr;
    FTop: TFpDbgSymbolScope;
    FThread: TDbgThread;
    function AddressOf(const ARoutine: string): TDBGPtr;
    function EntryOf(AFunctionValue, ASelfValue: TFpValue): TDBGPtr;
    procedure AlignStack;
    procedure LeaveRaise;
    function Begin_(AEntry: TDBGPtr): Boolean;
    procedure End_;
    procedure DropPause;
    procedure Settle;
    function Finish: TTyCallOutcome;
    procedure ForgetText(ARoutine, AText: TDBGPtr);
    procedure PassBreakpoint(AnAddress: TDBGPtr; out ACanContinue: Boolean);
    function RunProgram: TTyCallOutcome;
    function TakeText(AResult: TTyCallResult; out AText: string): Boolean;
    function TryResult(AFunction, AType: TFpSymbol;
      out AResult: TFpValue): Boolean;
  public
    constructor Create(AController: TDbgController;
      AMemReader: TFpDbgMemReaderBase; AMemModel: TFpDbgMemModel;
      AMemConvertor: TFpDbgMemConvertor);
    destructor Destroy; override;
    procedure Use(AThread: TDbgThread; AScope: TFpDbgLocationContext);
    function IsPossible: Boolean;
    function Read(AEntry: TDBGPtr; const AParameters: array of QWord;
      AResult: TTyCallResult): TTyCallAnswer;
    function CallFunction(AnExpressionPart: TFpPascalExpressionPart;
      AFunctionValue, ASelfValue: TFpValue;
      AParams: TFpPascalExpressionPartList; out AResult: TFpValue;
      var AnError: TFpError): Boolean;
    property HasEnded: Boolean read FHasEnded;
    property Outcome: TTyCallOutcome read FOutcome write FOutcome;
  end;

const
  CallLimitMs = 1000;

function CallOutcomeText(AOutcome: TTyCallOutcome): string;
function TextBehindPointer(AType: TFpSymbol): TTyCallResult;

implementation

resourcestring
  CallRaised = 'raised an exception';
  CallHung = 'did not answer in 1 s';
  CallEnded = 'ended the program';
  CallRefused = 'cannot be read';
  CallNotHere = 'functions can only be called when the program stopped in ' +
    'code of its own';
  CallNoEntryFormat = 'the program has no code for %s';
  CallResultFormat = 'the result of %s cannot be read';
  CallParameterFormat = 'parameter %d of %s cannot be passed';

const
  CallTextLimit = 1024 * 1024;
  DeepestClass = 100;
  FloatRegister = 'Xmm0';
  ReleaseRoutines: array[tcrAnsiText..tcrWideText] of string = (
    'FPC_ANSISTR_DECR_REF', 'FPC_UNICODESTR_DECR_REF',
    'FPC_WIDESTR_DECR_REF');

function CallOutcomeText(AOutcome: TTyCallOutcome): string;
begin
  case AOutcome of
    tcoRaised: Result := CallRaised;
    tcoHung: Result := CallHung;
    tcoEnded: Result := CallEnded;
    tcoRefused: Result := CallRefused;
    tcoNotHere: Result := CallNotHere;
  else
    Result := '';
  end;
end;

type
  TTyNamedType = class(TFpSymbolDwarf);

function TextBehindPointer(AType: TFpSymbol): TTyCallResult;
var
  Step: TFpSymbol;
begin
  Result := tcrNumber;
  Step := AType;
  if not Assigned(AType) or (AType.Kind <> skPointer) then
    Exit;
  while Step is TFpSymbolDwarf do
  begin
    case UpperCase(Step.Name) of
      'ANSISTRING', 'RAWBYTESTRING', 'UTF8STRING', 'TTRANSLATESTRING',
        'TCAPTION', 'TFILENAME', 'TCOMPONENTNAME': Exit(tcrAnsiText);
      'UNICODESTRING': Exit(tcrUnicodeText);
      'WIDESTRING': Exit(tcrWideText);
    end;
    if Step is TFpSymbolDwarfTypePointer then
      Exit;
    Step := TTyNamedType(Step).NestedTypeInfo;
  end;
end;

constructor TTyCallGuard.Create(AController: TDbgController);
begin
  FController := AController;
  FBegun := TEvent.Create(nil, False, False, '');
  FEnded := TEvent.Create(nil, False, False, '');
  FIdle := TEvent.Create(nil, False, False, '');
  inherited Create(False);
end;

destructor TTyCallGuard.Destroy;
begin
  Terminate;
  FBegun.SetEvent;
  WaitFor;
  FBegun.Free;
  FEnded.Free;
  FIdle.Free;
  inherited Destroy;
end;

procedure TTyCallGuard.Execute;
begin
  while True do
  begin
    FBegun.WaitFor(INFINITE);
    if Terminated then
      Exit;
    if FEnded.WaitFor(CallLimitMs) = wrTimeout then
    begin
      FFired := True;
      FController.Pause;
      FEnded.WaitFor(INFINITE);
    end;
    FIdle.SetEvent;
  end;
end;

procedure TTyCallGuard.Watch;
begin
  FFired := False;
  FBegun.SetEvent;
end;

function TTyCallGuard.Release: Boolean;
begin
  FEnded.SetEvent;
  FIdle.WaitFor(INFINITE);
  Result := FFired;
end;

procedure TTyCallCommand.KeepFloat;
var
  Register_: TDbgRegisterValue;
begin
  Register_ := FController.CurrentThread.RegisterValueList.
    FindRegisterByName(FloatRegister);
  if Assigned(Register_) and Assigned(Register_.Data) and
    (Register_.Size >= SizeOf(FCalls.FFloat)) then
    Move(Register_.Data^, FCalls.FFloat, SizeOf(FCalls.FFloat));
end;

procedure TTyCallCommand.DoResolveEvent(var AnEvent: TFPDEvent;
  AnEventThread: TDbgThread; out Finished: Boolean);
begin
  if (FStep = sRunRoutine) and (AnEvent = deBreakpoint) and
    (FController.CurrentProcess.Mode = dm64) and
    (FController.CurrentThread.GetInstructionPointerRegisterValue =
    FReturnAddress) then
    KeepFloat;
  inherited DoResolveEvent(AnEvent, AnEventThread, Finished);
  FCalls.FIsOver := Finished;
end;

procedure TTyCallCommand.PutBack;
begin
  FController.CurrentThreadId := FThread.ID;
  RestoreState;
end;

constructor TTyProgramCalls.Create(AController: TDbgController;
  AMemReader: TFpDbgMemReaderBase; AMemModel: TFpDbgMemModel;
  AMemConvertor: TFpDbgMemConvertor);
begin
  inherited Create;
  FController := AController;
  FMemReader := AMemReader;
  FMemModel := AMemModel;
  FMemConvertor := AMemConvertor;
end;

destructor TTyProgramCalls.Destroy;
begin
  FGuard.Free;
  inherited Destroy;
end;

procedure TTyProgramCalls.Use(AThread: TDbgThread;
  AScope: TFpDbgLocationContext);
begin
  FThread := AThread;
  FScope := AScope;
end;

function TTyProgramCalls.AddressOf(const ARoutine: string): TDBGPtr;
var
  Routine: TFpSymbol;
begin
  Result := 0;
  Routine := FController.CurrentProcess.FindProcSymbol(ARoutine);
  if Routine = nil then
    Exit;
  if IsTargetNotNil(Routine.Address) then
    Result := Routine.Address.Address;
  Routine.ReleaseReference;
end;

function MangledArguments(AFunction: TFpSymbol): string;
var
  Declared: TFpSymbol;
  Index: Integer;
  IsSelf: Boolean;
begin
  Result := '';
  IsSelf := True;
  for Index := 0 to AFunction.NestedSymbolCount - 1 do
  begin
    Declared := AFunction.NestedSymbol[Index];
    if not Assigned(Declared) or not (sfParameter in Declared.Flags) then
      Continue;
    if not IsSelf and Assigned(Declared.TypeInfo) then
      Result := Result + '$' + Declared.TypeInfo.Name;
    IsSelf := False;
  end;
  if Assigned(AFunction.TypeInfo) then
    Result := Result + '$$' + AFunction.TypeInfo.Name;
end;

function TTyProgramCalls.EntryOf(AFunctionValue,
  ASelfValue: TFpValue): TDBGPtr;
var
  Depth: Integer;
  ClassName_, UnitName_: string;
  Entry: TFpDbgMemLocation;
begin
  Result := 0;
  Entry := AFunctionValue.EntryPCAddress;
  if IsTargetNotNil(Entry) then
    Exit(Entry.Address);
  if not Assigned(ASelfValue) then
    Exit;
  Depth := 0;
  while (Result = 0) and (Depth < DeepestClass) and
    ASelfValue.GetInstanceClassName(@ClassName_, @UnitName_, Depth) do
  begin
    Result := AddressOf(UpperCase(UnitName_ + '$_$' + ClassName_ +
      '_$__$$_' + AFunctionValue.DbgSymbol.Name + MangledArguments(
      AFunctionValue.DbgSymbol.TypeInfo)));
    Inc(Depth);
  end;
end;

function TTyProgramCalls.IsPossible: Boolean;
var
  Scope: TFpDbgSymbolScope;
begin
  Result := False;
  if FHasEnded or not Assigned(FThread) then
    Exit;
  if FRaiseAddress = 0 then
    FRaiseAddress := AddressOf('FPC_RAISEEXCEPTION');
  if (FRaiseAddress <> 0) and
    (FThread.GetInstructionPointerRegisterValue = FRaiseAddress) then
    Exit(True);
  Scope := FController.CurrentProcess.FindSymbolScope(FThread.ID, 0);
  if Scope = nil then
    Exit;
  Result := Scope.SymbolAtAddress <> nil;
  Scope.ReleaseReference;
end;

procedure TTyProgramCalls.PassBreakpoint(AnAddress: TDBGPtr;
  out ACanContinue: Boolean);
begin
  ACanContinue := AnAddress <> FRaiseAddress;
end;

procedure TTyProgramCalls.LeaveRaise;
var
  Landing: TDBGPtr;
begin
  if (FRaiseAddress = 0) or
    (FThread.GetInstructionPointerRegisterValue <> FRaiseAddress) then
    Exit;
  Landing := 0;
  if FController.CurrentProcess.ReadData(FThread.GetStackPointerRegisterValue,
    FController.CurrentProcess.PointerSize, Landing) and (Landing <> 0) then
    FThread.SetInstructionPointerRegisterValue(Landing);
end;

procedure TTyProgramCalls.AlignStack;
var
  Top: TDBGPtr;
begin
  if FController.CurrentProcess.Mode <> dm64 then
    Exit;
  Top := FThread.GetStackPointerRegisterValue;
  if Top and 15 <> 0 then
    FThread.SetStackPointerRegisterValue(Top and not TDBGPtr(15));
end;

function TTyProgramCalls.Begin_(AEntry: TDBGPtr): Boolean;
begin
  Result := False;
  FOutcome := tcoRefused;
  if AEntry = 0 then
    Exit;
  if not IsPossible then
  begin
    FOutcome := tcoNotHere;
    Exit;
  end;
  FController.CurrentThreadId := FThread.ID;
  FTop := FController.CurrentProcess.FindSymbolScope(FThread.ID, 0);
  FContext := TFpDbgInfoCallContext.Create(FTop.LocationContext,
    FMemReader, FMemModel,
    FMemConvertor, FController.CurrentProcess, FThread);
  FContext.OnCallRoutineHitBreapoint := @PassBreakpoint;
  FCommand := TTyCallCommand.Create(FController, TargetLoc(AEntry),
    FContext);
  FCommand.FCalls := Self;
  FStackBefore := FThread.GetStackPointerRegisterValue;
  LeaveRaise;
  AlignStack;
  FIsOver := False;
  FController.InitializeCommand(FCommand);
  Result := True;
end;

procedure TTyProgramCalls.End_;
var
  WasHung: Boolean;
begin
  WasHung := FOutcome = tcoHung;
  FController.AbortCurrentCommand(True);
  FCommand := nil;
  FContext.ReleaseReference;
  FContext := nil;
  FTop.ReleaseReference;
  FTop := nil;
  if FHasEnded then
    Exit;
  FThread.SetStackPointerRegisterValue(FStackBefore);
  FThread.RestoreStackMem;
  if not WasHung then
    Exit;
  Settle;
  FOutcome := tcoHung;
end;

procedure TTyProgramCalls.DropPause;
var
  Ignored: Boolean;
  Loaded: TOnLibraryLoadedEvent;
  Stopped: TOnHitBreakpointEvent;
  Unloaded: TOnLibraryUnloadedEvent;
  Thrown: TOnExceptionEvent;
begin
  Loaded := FController.OnLibraryLoadedEvent;
  Unloaded := FController.OnLibraryUnloadedEvent;
  Stopped := FController.OnHitBreakpointEvent;
  Thrown := FController.OnExceptionEvent;
  FController.OnLibraryLoadedEvent := nil;
  FController.OnLibraryUnloadedEvent := nil;
  FController.OnHitBreakpointEvent := nil;
  FController.OnExceptionEvent := nil;
  try
    FController.SendEvents(Ignored);
  finally
    FController.OnLibraryLoadedEvent := Loaded;
    FController.OnLibraryUnloadedEvent := Unloaded;
    FController.OnHitBreakpointEvent := Stopped;
    FController.OnExceptionEvent := Thrown;
  end;
end;

procedure TTyProgramCalls.Settle;
begin
  FOutcome := tcoDone;
  if not Begin_(AddressOf(ReleaseRoutines[tcrAnsiText])) then
    Exit;
  try
    FContext.AddOrdinalViaRefAsParam(0);
    Finish;
  finally
    End_;
  end;
end;

function TTyProgramCalls.RunProgram: TTyCallOutcome;
var
  Fired: Boolean;
  Other: TDbgThread;
begin
  if FGuard = nil then
    FGuard := TTyCallGuard.Create(FController);
  for Other in FController.CurrentProcess.ThreadMap do
    if Other <> FThread then
      Other.IncSuspendCount;
  FGuard.Watch;
  repeat
    FController.ProcessLoop;
    FHasEnded := FController.Event in [deExitProcess, deDetachFromProcess];
  until FIsOver or FHasEnded or FGuard.FFired or
    (FController.Event = deFailed);
  Fired := FGuard.Release;
  if FHasEnded then
    Exit(tcoEnded);
  if Fired then
    DropPause;
  for Other in FController.CurrentProcess.ThreadMap do
    if (Other <> FThread) and (Other.SuspendCount > 0) then
      Other.DecSuspendCount;
  if not FIsOver then
  begin
    FCommand.PutBack;
    if Fired then
      Exit(tcoHung);
    Exit(tcoRefused);
  end;
  if not FContext.IsValid then
    Exit(tcoRaised);
  Result := tcoDone;
end;

function TTyProgramCalls.Finish: TTyCallOutcome;
begin
  if not FContext.FinalizeParams then
    FOutcome := tcoRefused
  else
    FOutcome := RunProgram;
  Result := FOutcome;
end;

function TTyProgramCalls.TakeText(AResult: TTyCallResult;
  out AText: string): Boolean;
var
  Address: TDBGPtr;
  Length_: QWord;
  Size: Integer;
  Wide: UnicodeString;
begin
  AText := '';
  Result := FContext.GetStringResultAsPointer(Address);
  if not Result or (Address = 0) then
    Exit;
  Size := FController.CurrentProcess.PointerSize;
  Length_ := 0;
  if AResult = tcrWideText then
    Result := FController.CurrentProcess.ReadData(Address - 4, 4, Length_)
  else
    Result := FController.CurrentProcess.ReadData(Address - TDBGPtr(Size),
      Size, Length_);
  if AResult = tcrWideText then
    Length_ := Length_ div 2;
  if not Result or (Length_ = 0) then
    Exit;
  if Length_ > CallTextLimit then
    Length_ := CallTextLimit;
  if AResult = tcrAnsiText then
  begin
    SetLength(AText, Length_);
    Result := FController.CurrentProcess.ReadData(Address, Length_,
      AText[1]);
    Exit;
  end;
  SetLength(Wide, Length_);
  Result := FController.CurrentProcess.ReadData(Address, Length_ * 2,
    Wide[1]);
  AText := UTF8Encode(Wide);
end;

procedure TTyProgramCalls.ForgetText(ARoutine, AText: TDBGPtr);
var
  Kept: TTyCallOutcome;
begin
  if (ARoutine = 0) or (AText = 0) then
    Exit;
  Kept := FOutcome;
  if not Begin_(ARoutine) then
    Exit;
  try
    FContext.AddOrdinalViaRefAsParam(AText);
    Finish;
  finally
    End_;
    FOutcome := Kept;
  end;
end;

function TTyProgramCalls.Read(AEntry: TDBGPtr;
  const AParameters: array of QWord; AResult: TTyCallResult): TTyCallAnswer;
var
  Index: Integer;
  Text: TDBGPtr;
begin
  Result := Default(TTyCallAnswer);
  Result.Outcome := tcoRefused;
  if not Begin_(AEntry) then
  begin
    Result.Outcome := FOutcome;
    Exit;
  end;
  Text := 0;
  try
    for Index := 0 to High(AParameters) do
    begin
      if not FContext.AddOrdinalParam(AParameters[Index]) then
        Exit;
      if (Index = 0) and (AResult in [tcrAnsiText..tcrWideText]) and
        not FContext.AddStringResult then
        Exit;
    end;
    Result.Outcome := Finish;
    if Result.Outcome <> tcoDone then
      Exit;
    case AResult of
      tcrNumber:
        FContext.ReadRegister(0, Result.Number);
      tcrFloat:
        if FController.CurrentProcess.Mode = dm64 then
        begin
          Move(FFloat, Result.AsDouble, SizeOf(Double));
          Move(FFloat, Result.AsSingle, SizeOf(Single));
        end
        else
          Result.Outcome := tcoRefused;
    else
      begin
        FContext.GetStringResultAsPointer(Text);
        if not TakeText(AResult, Result.Text) then
          Result.Outcome := tcoRefused;
      end;
    end;
  finally
    End_;
    if Text <> 0 then
      ForgetText(AddressOf(ReleaseRoutines[AResult]), Text);
  end;
end;

function TTyProgramCalls.TryResult(AFunction, AType: TFpSymbol;
  out AResult: TFpValue): Boolean;
var
  Double_: Double;
  Single_: Single;
  Size: TFpDbgValueSize;
begin
  AResult := nil;
  if AType.Kind <> skFloat then
  begin
    AResult := FContext.CreateParamSymbol(-1, AFunction, AFunction.Name);
    Exit(AResult <> nil);
  end;
  Result := (FController.CurrentProcess.Mode = dm64) and
    AType.ReadSize(nil, Size);
  if not Result then
    Exit;
  Move(FFloat, Double_, SizeOf(Double_));
  Move(FFloat, Single_, SizeOf(Single_));
  if Size.Size = SizeOf(Single) then
    Double_ := Single_;
  AResult := TFpValueConstFloat.Create(Double_);
end;

function IsTextType(AType: TFpSymbol; APointerSize: Integer;
  out AResult: TTyCallResult): Boolean;
var
  Size: TFpDbgValueSize;
begin
  AResult := TextBehindPointer(AType);
  if AResult <> tcrNumber then
    Exit(True);
  Result := AType.Kind in [skString, skAnsiString, skWideString];
  if not Result then
    Exit;
  AResult := tcrAnsiText;
  if AType.Kind = skWideString then
    AResult := tcrUnicodeText;
  if SameText(AType.Name, 'WideString') then
    AResult := tcrWideText;
  Result := AType.ReadSize(nil, Size) and (Size.Size = APointerSize);
end;

function TTyProgramCalls.CallFunction(
  AnExpressionPart: TFpPascalExpressionPart; AFunctionValue,
  ASelfValue: TFpValue; AParams: TFpPascalExpressionPartList;
  out AResult: TFpValue; var AnError: TFpError): Boolean;
var
  Declared, FunctionType, ResultType: TFpSymbol;
  Index, Given: Integer;
  Entry, Text: TDBGPtr;
  TextKind: TTyCallResult;
  Words: string;
  Value: TFpValue;

  function Refuse(const AReason: string): Boolean;
  begin
    AnError := CreateError(fpErrAnyError, [AReason]);
    Result := False;
  end;

begin
  AResult := nil;
  if not IsPossible then
    Exit(Refuse(CallNotHere));
  FunctionType := AFunctionValue.DbgSymbol.TypeInfo;
  ResultType := nil;
  if Assigned(FunctionType) then
    ResultType := FunctionType.TypeInfo;
  if not Assigned(ResultType) or not (ResultType.Kind in [skInteger,
    skCardinal, skBoolean, skChar, skEnum, skSet, skPointer, skClass,
    skFloat, skCurrency, skString, skAnsiString, skWideString]) then
    Exit(Refuse(Format(CallResultFormat, [AFunctionValue.DbgSymbol.Name])));
  if not IsTextType(ResultType, FController.CurrentProcess.PointerSize,
    TextKind) and (TextKind <> tcrNumber) then
    Exit(Refuse(Format(CallResultFormat, [AFunctionValue.DbgSymbol.Name])));
  Entry := EntryOf(AFunctionValue, ASelfValue);
  if Entry = 0 then
    Exit(Refuse(Format(CallNoEntryFormat,
      [AFunctionValue.DbgSymbol.Name])));
  if not Begin_(Entry) then
    Exit(Refuse(CallNotHere));
  Text := 0;
  try
    if not Assigned(ASelfValue) and (TextKind <> tcrNumber) and
      not FContext.AddStringResult then
      Exit(Refuse(CallRefused));
    Given := 0;
    for Index := 0 to FunctionType.NestedSymbolCount - 1 do
    begin
      Declared := FunctionType.NestedSymbol[Index];
      if not Assigned(Declared) or not (sfParameter in Declared.Flags) then
        Continue;
      if Assigned(ASelfValue) and (Given = 0) then
        Value := ASelfValue
      else if Given - Ord(Assigned(ASelfValue)) < AParams.Count then
        Value := AParams.Items[Given - Ord(Assigned(ASelfValue))].
          ResultValue
      else
        Value := nil;
      Inc(Given);
      if not Assigned(Value) or not (Value.Kind in [skInteger, skCardinal,
        skBoolean, skChar, skEnum, skPointer, skClass]) or
        not FContext.AddParam(Declared.TypeInfo, Value) then
        Exit(Refuse(Format(CallParameterFormat, [Given -
          Ord(Assigned(ASelfValue)), AFunctionValue.DbgSymbol.Name])));
      if (Given = 1) and Assigned(ASelfValue) and
        (TextKind <> tcrNumber) and not FContext.AddStringResult then
        Exit(Refuse(CallRefused));
    end;
    if Finish <> tcoDone then
      Exit(Refuse(CallOutcomeText(FOutcome)));
    if TextKind = tcrNumber then
      Result := TryResult(FunctionType, ResultType, AResult)
    else
    begin
      FContext.GetStringResultAsPointer(Text);
      Result := TakeText(TextKind, Words);
      if Result then
        AResult := TFpValueConstString.Create(Words);
    end;
    if not Result then
      Refuse(CallRefused);
  finally
    End_;
    if Text <> 0 then
      ForgetText(AddressOf(ReleaseRoutines[TextKind]), Text);
  end;
end;

end.
