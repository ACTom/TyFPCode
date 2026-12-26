unit tyfpcode.debugadapter.values;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, DbgIntfBaseTypes, FpDbgClasses, FpDbgInfo,
  FPDbgController, FpDbgUtil, FpdMemoryTools, FpErrorMessages,
  FpPascalParser, FpPascalBuilder, tyfpcode.debug.payload,
  tyfpcode.debugadapter.calls, tyfpcode.debugadapter.stacks,
  tyfpcode.debugadapter.texts, tyfpcode.debugadapter.typeinfo;

type
  TTyKeptKind = (tkkObject, tkkProperties, tkkRecord, tkkArray, tkkPointer);

  TTyPropertySource = (tpsMember, tpsPublished, tpsDeclared);

  TTyKnownProperty = record
    Name: string;
    TypeName: string;
    Source: TTyPropertySource;
    Published: TTyPublishedProperty;
    IsPublished: Boolean;
    IsDeclared: Boolean;
    Owner: string;
    Reader: string;
    Writer: string;
    IsIndexed: Boolean;
    Member: Integer;
  end;

  TTyKnownProperties = array of TTyKnownProperty;

  TTyKnownObject = record
    Instance: TDBGPtr;
    Place: string;
    Properties: TTyKnownProperties;
    Unknown: TTyDebugClasses;
  end;

  TTyFoundMember = record
    Value: TFpValue;
    Level: string;
    Name: string;
    IsProperty: Boolean;
    IsShadowed: Boolean;
  end;

  TTyFoundMembers = array of TTyFoundMember;

  TTyKept = record
    Kind: TTyKeptKind;
    Thread: Integer;
    Frame: Integer;
    Named: string;
    Place: string;
    Instance: TDBGPtr;
    RealClass: string;
    Level: string;
    First: Int64;
    Count: Int64;
    Properties: TTyKnownProperties;
    IsForced: Boolean;
  end;

  TTyValueBook = class
  private
    FCalls: TTyProgramCalls;
    FWaitsForCall: Boolean;
    FController: TDbgController;
    FDeclared: TTyDebugDeclarations;
    FHung: TStringList;
    FKept: array of TTyKept;
    FKnown: array of TTyKnownObject;
    FPlace: string;
    FSize: Integer;
    FPrinter: TFpPascalPrettyPrinter;
    FStacks: TTyStacks;
    FStopped: TDbgThread;
    FTexts: TTyProgramTexts;
    FThread: TDbgThread;
    FTypes: TTyProgramTypes;
    FUnknown: TTyDebugClasses;
    procedure Enter(AContext: TFpDbgLocationContext);
    function TakeThreadOf(const AKept: TTyKept): Boolean;
    function Keep(const AKept: TTyKept): Integer;
    function PrintedText(AValue: TFpValue): string;
    function TypeNameOf(AValue: TFpValue): string;
    function VariantText(AValue: TFpValue): string;
    function TryPointedText(AValue: TFpValue; ALimit: Integer;
      out AText: string): Boolean;
    function BriefText(AValue: TFpValue): string;
    procedure DescribeInstance(var ALine: TTyDebugVariable;
      AInstance: TDBGPtr; AFrame: Integer);
    procedure DescribeArray(var ALine: TTyDebugVariable; AValue: TFpValue;
      AFrame: Integer; const APlace: string);
    procedure DescribeRecord(var ALine: TTyDebugVariable; AValue: TFpValue;
      AFrame: Integer; const APlace: string);
    procedure DescribeText(var ALine: TTyDebugVariable; AValue: TFpValue;
      ALimit: Integer);
    function Describe(AValue: TFpValue; const AName, AExpression: string;
      AFrame: Integer; ALimit: Integer;
      const APlace: string): TTyDebugVariable;
    function FieldLine(AMember: TFpValue; const AKept: TTyKept;
      const ALevel: string; AIsShadowed: Boolean): TTyDebugVariable;
    function OpenObject(const AKept: TTyKept; out ALines: TTyDebugVariables;
      out AReason: string): Boolean;
    function OpenRecord(const AKept: TTyKept; AValue: TFpValue):
      TTyDebugVariables;
    function OpenArray(const AKept: TTyKept; AValue: TFpValue; AFirst,
      ACount: Integer): TTyDebugVariables;
    function OpenPointer(const AKept: TTyKept; out ALines: TTyDebugVariables;
      out AReason: string): Boolean;
    function OpenProperties(const AKept: TTyKept): TTyDebugVariables;
    function PropertiesOf(AInstance: TDBGPtr; const APlace: string;
      AFrame: Integer): TTyKnownProperties;
    function PropertyLine(const AKept: TTyKept;
      const AProperty: TTyKnownProperty): TTyDebugVariable;
    function ReadProperty(AInstance: TDBGPtr; const APlace: string;
      const AProperty: TTyKnownProperty; AFrame: Integer; AAgain: Boolean;
      ALimit: Integer): TTyDebugVariable;
    function ReadPublished(AInstance: TDBGPtr;
      const AProperty: TTyKnownProperty; AFrame: Integer;
      ALimit: Integer): TTyDebugVariable;
    function PlaceOf(AInstance: TDBGPtr; const AClass: string;
      AFrame: Integer): string;
    function TryResolve(const APath: string; AFrame: Integer;
      const AQuestion: TTyDebugQuestion; ALimit: Integer;
      out ALine: TTyDebugVariable; out AReason: string): Boolean;
    function TryDirect(const AText, ANamed: string; AFrame: Integer;
      ACalls: Boolean; ALimit: Integer; out ALine: TTyDebugVariable;
      out AInstance: TDBGPtr; out AReason: string): Boolean;
    function WithProperties(const AText: string; AFrame: Integer;
      const AQuestion: TTyDebugQuestion): string;
    function TryViewAs(const AType: string; AFrame, ALimit: Integer;
      var ALine: TTyDebugVariable; out AReason: string): Boolean;
    function MayWrite(const AProperty: TTyKnownProperty): Boolean;
    function AsProperty(const AKept: TTyKept;
      const AProperty: TTyKnownProperty;
      const ALine: TTyDebugVariable): TTyDebugVariable;
    function PropertiesAmong(AInstance: TDBGPtr; const APlace: string;
      const AMembers: TTyFoundMembers): TTyKnownProperties;
    function Reach(const APath: string; AFrame: Integer;
      const AQuestion: TTyDebugQuestion): string;
  public
    constructor Create(AController: TDbgController;
      AStacks: TTyStacks; AMemReader: TFpDbgMemReaderBase;
      AMemModel: TFpDbgMemModel; AMemConvertor: TFpDbgMemConvertor);
    destructor Destroy; override;
    function ScopeOf(AFrame: Integer): TFpDbgSymbolScope;
    procedure Use(AThread, AStopped: TDbgThread);
    procedure Forget;
    function ThreadClassOf(AThread: TDbgThread; AFrame: Integer): string;
    procedure Declare(const ADeclared: TTyDebugDeclarations);
    function Locals(AFrame: Integer; out ALines: TTyDebugVariables): Boolean;
    function Evaluate(const AQuestion: TTyDebugQuestion; AFrame: Integer;
      out ALines: TTyDebugLines; out AReason: string): Boolean;
    function Open(const AOpening: TTyDebugOpening; out ALines: TTyDebugLines;
      out AReason: string): Boolean;
    function Read(const AOpening: TTyDebugOpening; out ALines: TTyDebugLines;
      out AReason: string): Boolean;
    function PlaceToWrite(const AExpression: string; AFrame: Integer): string;
    function TryFindProperty(const AExpression: string; AFrame: Integer;
      out AInstance: TDBGPtr; out APlace: string;
      out AProperty: TTyKnownProperty): Boolean;
    function IsField(const APlace: string; AFrame: Integer): Boolean;
    property Calls: TTyProgramCalls read FCalls;
    property Texts: TTyProgramTexts read FTexts;
    property Types: TTyProgramTypes read FTypes;
  end;

  TTyAsked = class
  private
    FBefore: TFpDbgLocationContext;
    FBook: TTyValueBook;
    FExpression: TFpPascalExpression;
    FReason: string;
    FScope: TFpDbgSymbolScope;
    FValue: TFpValue;
    function NoteCall(AnExpressionPart: TFpPascalExpressionPart;
      AFunctionValue, ASelfValue: TFpValue;
      AParams: TFpPascalExpressionPartList; out AResult: TFpValue;
      var AnError: TFpError): Boolean;
  public
    constructor Create(ABook: TTyValueBook; const AText: string;
      AFrame: Integer; ACalls: Boolean);
    destructor Destroy; override;
    property Reason: string read FReason;
    property Value: TFpValue read FValue;
  end;

implementation

resourcestring
  ValueArrayFormat = '(%s) %d items';
  ValueNoArray = '(no items)';
  ValueNoObject = 'no object at %s';
  ValueStale = 'the program has gone on since.';
  ValueNoScope = 'frame %d has no debug information. Project Options, ' +
    'Debugging, Write debug information turns it on.';
  ValueNotRead = '...';
  ValueNoType = 'there is no type %s.';
  ValueForced = '(not its class)';
  ValueNeedsBrackets = 'write %s() to call it.';
  ValueIndexed = '%s[...]';
  ValueNoDebugInfo = 'the class %s has no debug information.';

const
  LineLimit = 200;
  WholeLimit = 1024 * 1024;
  BriefMembers = 4;
  BriefElements = 6;
  BriefLimit = 120;
  GroupSize = 100;
  DeepestClass = 100;
  VmtField = '_vptr$';
  ThreadBase = 'TThread';
  TextKinds = [skString, skAnsiString, skWideString];
  WritableKinds = [skInteger, skCardinal, skBoolean, skChar, skEnum, skSet,
    skFloat, skPointer];
  RoutineKinds = [skProcedure, skFunction];

function CutText(const AText: string; ALimit: Integer): string;
begin
  Result := AText;
  if Length(AText) <= ALimit then
    Exit;
  while (ALimit > 0) and (Byte(AText[ALimit + 1]) and $C0 = $80) do
    Dec(ALimit);
  Result := Copy(AText, 1, ALimit) + DebugValueCutMarker;
end;

function OneLine(const AText: string): string;
begin
  Result := StringReplace(StringReplace(AText, #13#10, ' ', [rfReplaceAll]),
    #10, ' ', [rfReplaceAll]);
end;

function RoutineName(const APrinted: string): string;
var
  Start, Stop: Integer;
begin
  Result := APrinted;
  if Pos('nil', APrinted) = 1 then
    Exit('nil');
  Start := Pos(' = ', APrinted);
  if Start = 0 then
    Exit;
  Result := Copy(APrinted, Start + 3, MaxInt);
  Stop := Pos(':', Result);
  if Stop > 0 then
    Result := Copy(Result, 1, Stop - 1);
  Result := Trim(Result);
end;

function IsOneClass(const ADeclared, AReal: string): Boolean;
var
  Base: string;
begin
  Base := Copy(AReal, 1, Pos('<', AReal) - 1);
  Result := SameText(ADeclared, AReal) or (Base <> '') and
    SameText(Copy(ADeclared, 1, Length(Base) + 1), Base + '$');
end;

function SizeOf_(AValue: TFpValue): Integer;
var
  Size: TFpDbgValueSize;
begin
  Result := SizeOf(Int64);
  if AValue.GetSize(Size) and (Size.Size in [1..SizeOf(Int64)]) then
    Result := Size.Size;
end;

function IsCharPointer(AType: TFpSymbol): Boolean;
var
  Size: TFpDbgValueSize;
begin
  Result := Assigned(AType) and Assigned(AType.TypeInfo) and
    (AType.TypeInfo.Kind = skChar) and AType.TypeInfo.ReadSize(nil,
    Size) and (Size.Size = 1);
end;

function AddressIn(const AText: string): string;
begin
  Result := Copy(AText, 1, Pos(' ', AText + ' ') - 1);
end;

function IsVariantType(const AType: string): Boolean;
begin
  Result := SameText(AType, 'Variant') or SameText(AType, 'OleVariant');
end;

constructor TTyAsked.Create(ABook: TTyValueBook; const AText: string;
  AFrame: Integer; ACalls: Boolean);
begin
  inherited Create;
  FBook := ABook;
  FBefore := FBook.FPrinter.Context;
  FScope := ABook.ScopeOf(AFrame);
  if FScope = nil then
  begin
    FReason := Format(ValueNoScope, [AFrame]);
    Exit;
  end;
  FBook.Enter(FScope.LocationContext);
  if AText = '' then
    Exit;
  FExpression := TFpPascalExpression.Create(AText, FScope, True);
  if ACalls then
    FExpression.OnFunctionCall := @ABook.FCalls.CallFunction
  else
    FExpression.OnFunctionCall := @NoteCall;
  FExpression.Parse;
  FValue := FExpression.ResultValue;
  if not FExpression.Valid or (FValue = nil) then
  begin
    FValue := nil;
    FReason := ErrorHandler.ErrorAsString(FExpression.Error);
    Exit;
  end;
  if (FValue.DbgSymbol <> nil) and (FValue.DbgSymbol.SymbolType = stType)
    then
  begin
    FValue := nil;
    FReason := AText;
  end;
end;

function TTyAsked.NoteCall(AnExpressionPart: TFpPascalExpressionPart;
  AFunctionValue, ASelfValue: TFpValue; AParams: TFpPascalExpressionPartList;
  out AResult: TFpValue; var AnError: TFpError): Boolean;
begin
  AResult := nil;
  FBook.FWaitsForCall := True;
  Result := False;
end;

destructor TTyAsked.Destroy;
begin
  FExpression.Free;
  FBook.Enter(FBefore);
  if FScope <> nil then
    FScope.ReleaseReference;
  inherited Destroy;
end;

constructor TTyValueBook.Create(AController: TDbgController;
  AStacks: TTyStacks; AMemReader: TFpDbgMemReaderBase;
  AMemModel: TFpDbgMemModel; AMemConvertor: TFpDbgMemConvertor);
begin
  inherited Create;
  FController := AController;
  FStacks := AStacks;
  FHung := TStringList.Create;
  FCalls := TTyProgramCalls.Create(AController, AMemReader, AMemModel,
    AMemConvertor);
  FTexts := TTyProgramTexts.Create(AController, FCalls);
end;

destructor TTyValueBook.Destroy;
begin
  FPrinter.Free;
  FTypes.Free;
  FTexts.Free;
  FCalls.Free;
  FHung.Free;
  inherited Destroy;
end;

procedure TTyValueBook.Use(AThread, AStopped: TDbgThread);
begin
  FThread := AThread;
  FStopped := AStopped;
  FTexts.Use(AStopped);
  FUnknown := nil;
  if FTypes = nil then
    FTypes := TTyProgramTypes.Create(FController.CurrentProcess);
  if FPrinter = nil then
    FPrinter := TFpPascalPrettyPrinter.Create(
      FController.CurrentProcess.PointerSize);
end;

procedure TTyValueBook.Enter(AContext: TFpDbgLocationContext);
begin
  FPrinter.Context := AContext;
  FCalls.Use(FStopped, AContext);
end;

function TTyValueBook.ScopeOf(AFrame: Integer): TFpDbgSymbolScope;
var
  Found: TFpDbgSymbolScope;
  Owner: TDBGPtr;
  Routine: TFpSymbol;
begin
  if AFrame > 0 then
    FStacks.Fill(FThread);
  Result := FController.CurrentProcess.FindSymbolScope(FThread.ID, AFrame);
  if (Result = nil) or (AFrame >= FThread.CallStackEntryList.Count) then
    Exit;
  Owner := FStacks.OwnerOf(FThread.CallStackEntryList[AFrame].AnAddress);
  if Owner = 0 then
    Exit;
  Routine := FController.CurrentProcess.FindProcSymbol(Owner);
  if Routine = nil then
    Exit;
  Found := Routine.CreateSymbolScope(TFpDbgSimpleLocationContext(
    Result.LocationContext));
  Routine.ReleaseReference;
  if Found = nil then
    Exit;
  Result.ReleaseReference;
  Result := Found;
end;

function TTyValueBook.TakeThreadOf(const AKept: TTyKept): Boolean;
begin
  Result := FController.CurrentProcess.GetThread(AKept.Thread, FThread) and
    Assigned(FThread);
end;

function TTyValueBook.ThreadClassOf(AThread: TDbgThread;
  AFrame: Integer): string;
var
  Asked: TTyAsked;
  Instance: TDBGPtr;
  Info: TDBGPtr;
begin
  Result := '';
  Use(AThread, FStopped);
  Asked := TTyAsked.Create(Self, 'Self', AFrame, False);
  try
    if (Asked.Value = nil) or (Asked.Value.Kind <> skClass) then
      Exit;
    Instance := Asked.Value.AsCardinal;
  finally
    Asked.Free;
  end;
  Info := FTypes.TypeOfInstance(Instance);
  while (Info <> 0) and not SameText(FTypes.TypeName(Info), ThreadBase) do
    Info := FTypes.ParentType(Info);
  if Info <> 0 then
    Result := FTypes.ClassNameOf(Instance);
end;

procedure TTyValueBook.Forget;
begin
  FKept := nil;
  FKnown := nil;
end;

procedure TTyValueBook.Declare(const ADeclared: TTyDebugDeclarations);
begin
  FDeclared := Concat(FDeclared, ADeclared);
  FKnown := nil;
end;

function TTyValueBook.Keep(const AKept: TTyKept): Integer;
begin
  SetLength(FKept, Length(FKept) + 1);
  FKept[High(FKept)] := AKept;
  FKept[High(FKept)].Thread := FThread.ID;
  Result := Length(FKept);
end;

function TTyValueBook.PrintedText(AValue: TFpValue): string;
begin
  if not FPrinter.PrintValue(Result, AValue) then
    Result := '';
  if IsError(AValue.LastError) then
    Result := ErrorHandler.ErrorAsString(AValue.LastError);
end;

function TTyValueBook.TypeNameOf(AValue: TFpValue): string;
begin
  Result := '';
  if AValue.TypeInfo = nil then
    Exit;
  if not GetTypeName(Result, AValue.TypeInfo) and
    not GetTypeAsDeclaration(Result, AValue.TypeInfo) then
    Result := '';
  Result := OneLine(Result);
end;

function TTyValueBook.VariantText(AValue: TFpValue): string;
var
  Address, Text: TDBGPtr;
  Double_: Double;
  Kind, Number: QWord;
  Words: string;
begin
  Result := '{Variant}';
  Address := AValue.Address.Address;
  if not FTypes.TryNumber(Address, 2, Kind) then
    Exit;
  FTypes.TryNumber(Address + 8, 8, Number);
  case Kind of
    0: Result := 'Unassigned';
    1: Result := 'Null';
    2: Result := IntToStr(SmallInt(Word(Number)));
    3: Result := IntToStr(LongInt(LongWord(Number)));
    5, 7:
      begin
        Move(Number, Double_, SizeOf(Double_));
        Result := FloatToStr(Double_);
      end;
    11: Result := BoolToStr(Word(Number) <> 0, True);
    16: Result := IntToStr(ShortInt(Byte(Number)));
    17: Result := IntToStr(Byte(Number));
    18: Result := IntToStr(Word(Number));
    19: Result := IntToStr(LongWord(Number));
    20: Result := IntToStr(Int64(Number));
    21: Result := IntToStr(Number);
    256:
      begin
        Text := FTypes.Pointer_(Address + 8);
        Words := '';
        if (Text <> 0) and FTypes.TryNumber(Text -
          TDBGPtr(FController.CurrentProcess.PointerSize),
          FController.CurrentProcess.PointerSize, Number) and
          (Number > 0) then
        begin
          if Number > WholeLimit then
            Number := WholeLimit;
          SetLength(Words, Number);
          if not FController.CurrentProcess.ReadData(Text, Number,
            Words[1]) then
            Words := '';
        end;
        Result := QuotedText(Words);
      end;
  end;
end;

function TTyValueBook.TryPointedText(AValue: TFpValue; ALimit: Integer;
  out AText: string): Boolean;
var
  Address: TDBGPtr;
  Kind_: TTyCallResult;
begin
  AText := '';
  Kind_ := TextBehindPointer(AValue.TypeInfo);
  Result := Kind_ <> tcrNumber;
  if not Result then
    Exit;
  Address := AValue.AsCardinal;
  case Kind_ of
    tcrWideText: AText := FTypes.SystemTextAt(Address, ALimit + 1);
  else
    if Address <> 0 then
      AText := FTypes.TextAt(Address, Kind_ = tcrUnicodeText, ALimit + 1);
    if Kind_ = tcrAnsiText then
      AText := FTexts.AsUtf8(AText, Length(AText) > ALimit,
        FTexts.PageOfText(Address));
  end;
  AText := CutText(QuotedText(AText), ALimit);
end;

function TTyValueBook.BriefText(AValue: TFpValue): string;
var
  Name_: string;
begin
  case AValue.Kind of
    skClass:
      begin
        Name_ := FTypes.ClassNameOf(AValue.AsCardinal);
        if AValue.AsCardinal = 0 then
          Result := 'nil'
        else
          Result := '{' + Name_ + '}';
      end;
    skPointer:
      begin
        if TryPointedText(AValue, BriefLimit, Result) then
          Exit;
        Result := 'nil';
        if AValue.AsCardinal <> 0 then
          Result := '$' + IntToHex(AValue.AsCardinal, 1);
      end;
    skRecord, skObject, skArray, skInterface:
      Result := '{' + TypeNameOf(AValue) + '}';
    skProcedureRef, skFunctionRef:
      Result := RoutineName(PrintedText(AValue));
  else
    Result := CutText(OneLine(PrintedText(AValue)), BriefLimit);
  end;
end;

procedure TTyValueBook.DescribeInstance(var ALine: TTyDebugVariable;
  AInstance: TDBGPtr; AFrame: Integer);
var
  Info: TDBGPtr;
  Kept: TTyKept;
begin
  if AInstance = 0 then
  begin
    ALine.Value := 'nil';
    Exit;
  end;
  ALine.RealType := FTypes.ClassNameOf(AInstance);
  if ALine.RealType = '' then
  begin
    ALine.Value := Format(ValueNoObject, ['$' + IntToHex(AInstance, 1)]);
    ALine.Failed := True;
    Exit;
  end;
  ALine.Value := '{' + ALine.RealType + '}';
  Info := FTypes.ParentType(FTypes.TypeOfInstance(AInstance));
  while (Info <> 0) and (Length(ALine.Ancestors) < DeepestClass) do
  begin
    ALine.Ancestors := Concat(ALine.Ancestors, [FTypes.TypeName(Info)]);
    Info := FTypes.ParentType(Info);
  end;
  Kept := Default(TTyKept);
  Kept.Kind := tkkObject;
  Kept.Frame := AFrame;
  Kept.Named := ALine.Expression;
  Kept.Instance := AInstance;
  Kept.RealClass := ALine.RealType;
  ALine.Number := Keep(Kept);
end;

procedure TTyValueBook.DescribeRecord(var ALine: TTyDebugVariable;
  AValue: TFpValue; AFrame: Integer; const APlace: string);
var
  Index, Shown: Integer;
  IsEvent: Boolean;
  Kept: TTyKept;
  Member: TFpValue;
  Text: string;
begin
  Text := '';
  Shown := 0;
  IsEvent := False;
  for Index := 0 to AValue.MemberCount - 1 do
  begin
    Member := AValue.Member[Index];
    if Member = nil then
      Continue;
    try
      if (Member.DbgSymbol = nil) or
        (Member.DbgSymbol.Kind in RoutineKinds) then
        Continue;
      if (Shown = 0) and (Member.Kind in [skProcedureRef, skFunctionRef]) and
        SameText(Member.DbgSymbol.Name, 'Proc') then
      begin
        IsEvent := True;
        Text := RoutineName(PrintedText(Member));
        Break;
      end;
      if Shown = BriefMembers then
      begin
        Text := Text + '; ...';
        Break;
      end;
      if Shown > 0 then
        Text := Text + '; ';
      Text := Text + Member.DbgSymbol.Name + ': ' + BriefText(Member);
      Inc(Shown);
    finally
      Member.ReleaseReference;
    end;
  end;
  ALine.Value := Text;
  if not IsEvent then
    ALine.Value := '(' + CutText(Text, BriefLimit) + ')';
  if (APlace = '') or (IsEvent and (Text = 'nil')) then
    Exit;
  Kept := Default(TTyKept);
  Kept.Kind := tkkRecord;
  Kept.Frame := AFrame;
  Kept.Named := ALine.Expression;
  Kept.Place := APlace;
  ALine.Number := Keep(Kept);
end;

procedure TTyValueBook.DescribeArray(var ALine: TTyDebugVariable;
  AValue: TFpValue; AFrame: Integer; const APlace: string);
var
  Count: Integer;
  Index: Integer;
  Kept: TTyKept;
  Member: TFpValue;
  Text: string;
begin
  Count := AValue.MemberCount;
  if Count <= 0 then
  begin
    ALine.Value := ValueNoArray;
    Exit;
  end;
  Text := '';
  Index := 0;
  while (Index < Count) and (Index < BriefElements) do
  begin
    Member := AValue.Member[AValue.OrdLowBound + Index];
    if Member <> nil then
    begin
      if Index > 0 then
        Text := Text + ', ';
      Text := Text + BriefText(Member);
      Member.ReleaseReference;
    end;
    Inc(Index);
  end;
  if Index < Count then
    Text := Text + ', ...';
  ALine.Value := Format(ValueArrayFormat, [CutText(Text, BriefLimit),
    Count]);
  ALine.Count := Count;
  if APlace = '' then
    Exit;
  Kept := Default(TTyKept);
  Kept.Kind := tkkArray;
  Kept.Frame := AFrame;
  Kept.Named := ALine.Expression;
  Kept.Place := APlace;
  Kept.First := AValue.OrdLowBound;
  Kept.Count := Count;
  ALine.Number := Keep(Kept);
end;

procedure TTyValueBook.DescribeText(var ALine: TTyDebugVariable;
  AValue: TFpValue; ALimit: Integer);
var
  Text: string;
  Wide: WideString;
begin
  if AValue.Kind = skWideString then
  begin
    if not AValue.GetSubWideString(1, ALimit + 1, Wide) and
      IsError(AValue.LastError) then
      Exit;
    Text := UTF8Encode(Wide);
  end
  else
  begin
    if not AValue.GetSubString(1, ALimit + 1, Text) and
      IsError(AValue.LastError) then
      Exit;
    Text := FTexts.AsUtf8(Text, Length(Text) > ALimit);
  end;
  ALine.Value := CutText(QuotedText(Text), ALimit);
end;

function TTyValueBook.Describe(AValue: TFpValue; const AName,
  AExpression: string; AFrame: Integer; ALimit: Integer;
  const APlace: string): TTyDebugVariable;
var
  Address: TDBGPtr;
  Characters: TTyTextPlace;
  IsPlaced: Boolean;
  Kept: TTyKept;
begin
  Result := Default(TTyDebugVariable);
  Result.Name := AName;
  Result.Expression := AExpression;
  Result.TypeName := TypeNameOf(AValue);
  IsPlaced := APlace <> '';
  if IsVariantType(Result.TypeName) then
  begin
    Result.Value := CutText(VariantText(AValue), ALimit);
    Exit;
  end;
  case AValue.Kind of
    skClass:
      begin
        DescribeInstance(Result, AValue.AsCardinal, AFrame);
        if IsPlaced and (Result.Number > 0) and
          IsOneClass(Result.TypeName, Result.RealType) and
          (AValue.MemberCount > 0) then
          FKept[Result.Number - 1].Place := APlace;
      end;
    skInterface:
      begin
        Address := FTypes.Pointer_(AValue.Address.Address);
        Result.Value := 'nil';
        if Address <> 0 then
        begin
          Result.Value := '$' + IntToHex(Address, 1);
          Address := FTypes.InstanceOfInterface(Address);
          if Address <> 0 then
            DescribeInstance(Result, Address, AFrame);
        end;
      end;
    skRecord, skObject:
      DescribeRecord(Result, AValue, AFrame, APlace);
    skArray:
      begin
        DescribeArray(Result, AValue, AFrame, APlace);
        Characters := FTexts.PlaceOf(AValue);
        if Characters.Kind = ttkCharacters then
          Result.Value := CutText(QuotedText(FTexts.AsUtf8(
            FTypes.ZeroTextAt(Characters.Address, Characters.Room), False)),
            ALimit);
      end;
    skPointer:
      begin
        if TryPointedText(AValue, ALimit, Result.Value) then
        begin
          Result.CanChange := (AExpression <> '') and
            IsTargetAddr(AValue.Address);
          Exit;
        end;
        Result.Value := BriefText(AValue);
        if (AValue.AsCardinal <> 0) and IsCharPointer(AValue.TypeInfo) then
          Result.Value := Result.Value + ' ' + CutText(QuotedText(
            FTypes.ZeroTextAt(AValue.AsCardinal, BriefLimit + 1)),
            BriefLimit);
        if (AValue.AsCardinal <> 0) and IsPlaced and
          (AValue.TypeInfo <> nil) and (AValue.TypeInfo.TypeInfo <> nil) and
          (AValue.TypeInfo.TypeInfo.Kind <> skNone) then
        begin
          Kept := Default(TTyKept);
          Kept.Kind := tkkPointer;
          Kept.Frame := AFrame;
          Kept.Named := AExpression;
          Kept.Place := APlace;
          Result.Number := Keep(Kept);
        end;
      end;
    skProcedureRef, skFunctionRef:
      Result.Value := RoutineName(PrintedText(AValue));
  else
    if AValue.Kind in TextKinds then
      DescribeText(Result, AValue, ALimit)
    else
      Result.Value := CutText(PrintedText(AValue), ALimit);
  end;
  Result.CanChange := (AExpression <> '') and
    IsTargetAddr(AValue.Address) and ((AValue.Kind in WritableKinds) or
    (FTexts.PlaceOf(AValue).Kind <> ttkNone));
  if IsError(AValue.LastError) and (Result.Number = 0) then
  begin
    Result.Value := ErrorHandler.ErrorAsString(AValue.LastError);
    Result.Failed := True;
    Result.CanChange := False;
  end;
end;

function TTyValueBook.Locals(AFrame: Integer;
  out ALines: TTyDebugVariables): Boolean;
var
  Index: Integer;
  Member, Routine: TFpValue;
  Name_: string;
  Scope: TFpDbgSymbolScope;
begin
  ALines := nil;
  Scope := ScopeOf(AFrame);
  Result := (Scope <> nil) and (Scope.SymbolAtAddress <> nil);
  if not Result then
  begin
    if Scope <> nil then
      Scope.ReleaseReference;
    Exit;
  end;
  Enter(Scope.LocationContext);
  Routine := Scope.ProcedureAtAddress;
  try
    for Index := 0 to Routine.MemberCount - 1 do
    begin
      Member := Routine.Member[Index];
      if Member = nil then
        Continue;
      try
        if (Member.DbgSymbol = nil) or
          (Member.DbgSymbol.Kind in RoutineKinds) then
          Continue;
        Name_ := Member.DbgSymbol.Name;
        if Pos('$', Name_) = 1 then
          Continue;
        if Name_ = 'self' then
          Name_ := 'Self';
        SetLength(ALines, Length(ALines) + 1);
        ALines[High(ALines)] := Describe(Member, Name_, Name_, AFrame,
          LineLimit, Name_);
        ALines[High(ALines)].IsParameter := sfParameter in
          Member.DbgSymbol.Flags;
      finally
        Member.ReleaseReference;
      end;
    end;
  finally
    Enter(nil);
    Routine.ReleaseReference;
    Scope.ReleaseReference;
  end;
end;

function TTyValueBook.PlaceOf(AInstance: TDBGPtr; const AClass: string;
  AFrame: Integer): string;
var
  Asked: TTyAsked;
  Info: TDBGPtr;
  Name_: string;
begin
  Result := '';
  Name_ := AClass;
  Info := FTypes.TypeOfInstance(AInstance);
  while Name_ <> '' do
  begin
    Result := Format('%s($%x)', [Name_, AInstance]);
    Asked := TTyAsked.Create(Self, Result, AFrame, False);
    try
      if (Asked.Value <> nil) and (Asked.Value.Kind = skClass) and
        (Asked.Value.MemberCount > 0) then
        Exit;
    finally
      Asked.Free;
    end;
    Info := FTypes.ParentType(Info);
    Name_ := '';
    if Info <> 0 then
      Name_ := FTypes.TypeName(Info);
  end;
  Result := '';
end;

type
  TTyMemberPlace = record
    First, Last: TDBGPtr;
  end;

function MembersOf(AValue: TFpValue; out ALevels: TStringArray):
  TTyFoundMembers;
var
  Covered: array of TTyMemberPlace;
  Count, Earlier, Index, Places: Integer;
  Member: TFpValue;
  Place: TTyMemberPlace;
  Size: TFpDbgValueSize;
begin
  Result := nil;
  ALevels := nil;
  Covered := nil;
  Count := 0;
  Places := 0;
  SetLength(Result, AValue.MemberCount);
  SetLength(Covered, AValue.MemberCount);
  for Index := 0 to AValue.MemberCount - 1 do
  begin
    Member := AValue.Member[Index];
    if Member = nil then
      Continue;
    if (Member.DbgSymbol = nil) or (Member.DbgSymbol.Kind in RoutineKinds) or
      (Pos(VmtField, Member.DbgSymbol.Name) = 1) then
    begin
      Member.ReleaseReference;
      Continue;
    end;
    Result[Count].Value := Member;
    Result[Count].Name := Member.DbgSymbol.Name;
    Result[Count].Level := '';
    if Member.ParentTypeInfo <> nil then
      Result[Count].Level := Member.ParentTypeInfo.Name;
    if (Length(ALevels) = 0) or
      (ALevels[High(ALevels)] <> Result[Count].Level) then
      ALevels := Concat(ALevels, [Result[Count].Level]);
    Place.First := Member.Address.Address;
    Place.Last := Place.First;
    if Member.GetSize(Size) and (Size.Size > 0) then
      Place.Last := Place.First + TDBGPtr(Size.Size) - 1;
    for Earlier := 0 to Places - 1 do
      if (Place.First >= Covered[Earlier].First) and
        (Place.Last <= Covered[Earlier].Last) then
      begin
        Result[Count].IsProperty := Member.Address.BitOffset = 0;
        Break;
      end;
    if not Result[Count].IsProperty then
    begin
      Covered[Places] := Place;
      Inc(Places);
    end;
    Inc(Count);
  end;
  SetLength(Result, Count);
  for Index := 0 to High(Result) do
    for Earlier := Index + 1 to High(Result) do
      if SameText(Result[Index].Name, Result[Earlier].Name) and
        (Result[Index].Level <> Result[Earlier].Level) then
        Result[Index].IsShadowed := True;
end;

procedure ReleaseMembers(const AMembers: TTyFoundMembers);
var
  Member: TTyFoundMember;
begin
  for Member in AMembers do
    Member.Value.ReleaseReference;
end;

function Part(const ABase, AStep: string): string;
begin
  Result := '';
  if ABase <> '' then
    Result := ABase + AStep;
end;

function TTyValueBook.FieldLine(AMember: TFpValue; const AKept: TTyKept;
  const ALevel: string; AIsShadowed: Boolean): TTyDebugVariable;
var
  Name_, Named, Place: string;
begin
  Name_ := AMember.DbgSymbol.Name;
  Place := AKept.Place;
  Named := '';
  if AKept.Named <> '' then
    Named := AKept.RealClass + '(' + AKept.Named + ')';
  if AIsShadowed then
  begin
    Place := ALevel + '(' + Place + ')';
    if Named <> '' then
      Named := ALevel + '(' + Named + ')';
  end;
  Result := Describe(AMember, Name_, Part(Named, '.' + Name_), AKept.Frame,
    LineLimit, Place + '.' + Name_);
end;

function TTyValueBook.OpenObject(const AKept: TTyKept;
  out ALines: TTyDebugVariables; out AReason: string): Boolean;
var
  Asked: TTyAsked;
  At, Index: Integer;
  Deeper: TTyKept;
  Level: string;
  Levels: TStringArray;
  Members: TTyFoundMembers;
  Place: string;

  function HasFields(const ALevel: string): Boolean;
  var
    Member: TTyFoundMember;
  begin
    Result := False;
    for Member in Members do
      if (Member.Level = ALevel) and not Member.IsProperty then
        Exit(True);
  end;

  procedure AddGroup(const AName: string; AKind: TTyDebugLineKind;
    const AGroup: TTyKept);
  begin
    SetLength(ALines, Length(ALines) + 1);
    ALines[High(ALines)] := Default(TTyDebugVariable);
    ALines[High(ALines)].Name := AName;
    ALines[High(ALines)].Kind := AKind;
    ALines[High(ALines)].Number := Keep(AGroup);
    ALines[High(ALines)].Count := Length(AGroup.Properties);
  end;

  procedure AddMissing;
  begin
    SetLength(ALines, Length(ALines) + 1);
    ALines[High(ALines)] := Default(TTyDebugVariable);
    ALines[High(ALines)].Name := AKept.RealClass;
    ALines[High(ALines)].Value := Format(ValueNoDebugInfo,
      [AKept.RealClass]);
    ALines[High(ALines)].Failed := True;
  end;

begin
  ALines := nil;
  AReason := '';
  Place := AKept.Place;
  if Place = '' then
    Place := PlaceOf(AKept.Instance, AKept.RealClass, AKept.Frame);
  Deeper := AKept;
  Deeper.Place := Place;
  Asked := TTyAsked.Create(Self, Place, AKept.Frame, False);
  try
    Members := nil;
    Levels := nil;
    if Asked.Value <> nil then
      Members := MembersOf(Asked.Value, Levels);
    try
      if (AKept.Level = '') and not AKept.IsForced then
      begin
        Deeper.Kind := tkkProperties;
        Deeper.Properties := PropertiesAmong(AKept.Instance, Place, Members);
        if Length(Deeper.Properties) > 0 then
          AddGroup('Properties', dlkProperties, Deeper);
        Deeper.Kind := tkkObject;
        Deeper.Properties := nil;
      end;
      Result := (Length(ALines) > 0) or (Asked.Value <> nil);
      if Asked.Value = nil then
      begin
        AReason := Asked.Reason;
        if Place = '' then
          AReason := Format(ValueNoDebugInfo, [AKept.RealClass]);
        Exit;
      end;
      At := High(Levels);
      if AKept.Level <> '' then
        while (At >= 0) and (Levels[At] <> AKept.Level) do
          Dec(At);
      if At < 0 then
        Exit;
      if (AKept.Level = '') and (AKept.Place = '') and
        (Pos(LowerCase(AKept.RealClass) + '($', LowerCase(Place)) <> 1) then
        AddMissing
      else
      begin
        Level := Levels[At];
        for Index := 0 to High(Members) do
          if (Members[Index].Level = Level) and
            not Members[Index].IsProperty then
            ALines := Concat(ALines, [FieldLine(Members[Index].Value,
              Deeper, Level, Members[Index].IsShadowed)]);
        Dec(At);
      end;
      while (At >= 0) and not HasFields(Levels[At]) do
        Dec(At);
      if At < 0 then
        Exit;
      Deeper.Level := Levels[At];
      AddGroup(Levels[At], dlkInherited, Deeper);
    finally
      ReleaseMembers(Members);
    end;
  finally
    Asked.Free;
  end;
end;

function TTyValueBook.OpenRecord(const AKept: TTyKept;
  AValue: TFpValue): TTyDebugVariables;
var
  Index: Integer;
  Member: TFpValue;
begin
  Result := nil;
  for Index := 0 to AValue.MemberCount - 1 do
  begin
    Member := AValue.Member[Index];
    if Member = nil then
      Continue;
    try
      if (Member.DbgSymbol = nil) or
        (Member.DbgSymbol.Kind in RoutineKinds) then
        Continue;
      Result := Concat(Result, [Describe(Member, Member.DbgSymbol.Name,
        Part(AKept.Named, '.' + Member.DbgSymbol.Name), AKept.Frame,
        LineLimit, AKept.Place + '.' + Member.DbgSymbol.Name)]);
    finally
      Member.ReleaseReference;
    end;
  end;
end;

function TTyValueBook.OpenArray(const AKept: TTyKept; AValue: TFpValue;
  AFirst, ACount: Integer): TTyDebugVariables;
var
  Group: TTyKept;
  Index, Last, Step: Int64;
  Member: TFpValue;
begin
  Result := nil;
  if AKept.Count > GroupSize then
  begin
    Step := GroupSize;
    while (AKept.Count + Step - 1) div Step > GroupSize do
      Step := Step * GroupSize;
    Index := AKept.First;
    while Index < AKept.First + AKept.Count do
    begin
      Last := Index + Step - 1;
      if Last > AKept.First + AKept.Count - 1 then
        Last := AKept.First + AKept.Count - 1;
      Group := AKept;
      Group.First := Index;
      Group.Count := Last - Index + 1;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Default(TTyDebugVariable);
      Result[High(Result)].Name := Format('[%d..%d]', [Index, Last]);
      Result[High(Result)].Kind := dlkElements;
      Result[High(Result)].Number := Keep(Group);
      Index := Last + 1;
    end;
    Exit;
  end;
  if ACount <= 0 then
    ACount := GroupSize;
  Index := AKept.First + AFirst;
  while (Index < AKept.First + AKept.Count) and (Length(Result) < ACount) do
  begin
    Member := AValue.Member[Index];
    if Member <> nil then
    begin
      Result := Concat(Result, [Describe(Member, Format('[%d]', [Index]),
        Part(AKept.Named, Format('[%d]', [Index])), AKept.Frame, LineLimit,
        Format('%s[%d]', [AKept.Place, Index]))]);
      Member.ReleaseReference;
    end;
    Inc(Index);
  end;
end;

function TTyValueBook.OpenPointer(const AKept: TTyKept;
  out ALines: TTyDebugVariables; out AReason: string): Boolean;
var
  Asked: TTyAsked;
  Kept: TTyKept;
begin
  ALines := nil;
  AReason := '';
  Asked := TTyAsked.Create(Self, AKept.Place + '^', AKept.Frame, False);
  try
    Result := Asked.Value <> nil;
    if not Result then
    begin
      AReason := Asked.Reason;
      Exit;
    end;
    Kept := AKept;
    Kept.Named := Part(AKept.Named, '^');
    Kept.Place := AKept.Place + '^';
    if Asked.Value.Kind in [skRecord, skObject] then
      ALines := OpenRecord(Kept, Asked.Value)
    else
      ALines := [Describe(Asked.Value, '^', Kept.Named, AKept.Frame,
        LineLimit, Kept.Place)];
  finally
    Asked.Free;
  end;
end;

function CompareProperties(const ALeft, ARight: TTyKnownProperty): Integer;
begin
  Result := CompareText(ALeft.Name, ARight.Name);
end;

procedure SortProperties(var AList: TTyKnownProperties);
var
  Index, Place: Integer;
  Moved: TTyKnownProperty;
begin
  for Index := 1 to High(AList) do
  begin
    Moved := AList[Index];
    Place := Index;
    while (Place > 0) and
      (CompareProperties(AList[Place - 1], Moved) > 0) do
    begin
      AList[Place] := AList[Place - 1];
      Dec(Place);
    end;
    AList[Place] := Moved;
  end;
end;

function TTyValueBook.PropertiesOf(AInstance: TDBGPtr; const APlace: string;
  AFrame: Integer): TTyKnownProperties;
var
  Asked: TTyAsked;
  Entry: TTyKnownObject;
  Levels: TStringArray;
  Members: TTyFoundMembers;
begin
  for Entry in FKnown do
    if (Entry.Instance = AInstance) and (Entry.Place = APlace) then
    begin
      FUnknown := Concat(FUnknown, Entry.Unknown);
      Exit(Entry.Properties);
    end;
  if APlace = '' then
    Exit(PropertiesAmong(AInstance, APlace, nil));
  Asked := TTyAsked.Create(Self, APlace, AFrame, False);
  try
    Members := nil;
    if Asked.Value <> nil then
      Members := MembersOf(Asked.Value, Levels);
    try
      Result := PropertiesAmong(AInstance, APlace, Members);
    finally
      ReleaseMembers(Members);
    end;
  finally
    Asked.Free;
  end;
end;

function TTyValueBook.PropertiesAmong(AInstance: TDBGPtr;
  const APlace: string;
  const AMembers: TTyFoundMembers): TTyKnownProperties;
var
  Before: Integer;
  Declared: TTyDebugProperty;
  Found: TTyKnownProperty;
  Index: Integer;
  Info: TDBGPtr;
  Known: TTyKnownObject;
  List: TTyKnownProperties;
  Name_: string;
  One: TTyPublishedProperty;

  function IndexOf(const AName: string): Integer;
  begin
    Result := High(List);
    while (Result >= 0) and not SameText(List[Result].Name, AName) do
      Dec(Result);
  end;

  function DeclaredOf(const AClass: string): Integer;
  begin
    Result := High(FDeclared);
    while (Result >= 0) and
      not SameText(FDeclared[Result].ClassName_, AClass) do
      Dec(Result);
  end;

begin
  List := nil;
  for One in FTypes.PropertiesOf(AInstance) do
  begin
    Found := Default(TTyKnownProperty);
    Found.Name := One.Name;
    Found.TypeName := One.TypeName;
    Found.Source := tpsPublished;
    Found.Published := One;
    Found.IsPublished := True;
    List := Concat(List, [Found]);
  end;
  for Index := High(AMembers) downto 0 do
    if AMembers[Index].IsProperty then
    begin
      Found := Default(TTyKnownProperty);
      Found.Name := AMembers[Index].Name;
      Found.TypeName := TypeNameOf(AMembers[Index].Value);
      Found.Source := tpsMember;
      if AMembers[Index].IsShadowed then
        Found.Owner := AMembers[Index].Level;
      Found.Member := Index;
      if IndexOf(Found.Name) < 0 then
        List := Concat(List, [Found])
      else if List[IndexOf(Found.Name)].Published.Access = tpaField then
      begin
        Found.Published := List[IndexOf(Found.Name)].Published;
        Found.IsPublished := List[IndexOf(Found.Name)].IsPublished;
        List[IndexOf(Found.Name)] := Found;
      end;
    end;
  Before := Length(FUnknown);
  Info := FTypes.TypeOfInstance(AInstance);
  while Info <> 0 do
  begin
    Name_ := FTypes.TypeName(Info);
    Index := DeclaredOf(Name_);
    if Index < 0 then
    begin
      SetLength(FUnknown, Length(FUnknown) + 1);
      FUnknown[High(FUnknown)].Name := Name_;
      FUnknown[High(FUnknown)].UnitName_ := FTypes.UnitOfType(Info);
    end
    else
      for Declared in FDeclared[Index].Properties do
        if IndexOf(Declared.Name) >= 0 then
        begin
          if List[IndexOf(Declared.Name)].IsPublished or
            List[IndexOf(Declared.Name)].IsDeclared then
            Continue;
          List[IndexOf(Declared.Name)].IsDeclared := True;
          List[IndexOf(Declared.Name)].Writer := Declared.Writer;
        end
        else if Declared.Reader <> '' then
        begin
          Found := Default(TTyKnownProperty);
          Found.Name := Declared.Name;
          Found.TypeName := Declared.TypeName;
          Found.Source := tpsDeclared;
          Found.Owner := Name_;
          Found.Reader := Declared.Reader;
          Found.Writer := Declared.Writer;
          Found.IsDeclared := True;
          Found.IsIndexed := Declared.IsIndexed;
          List := Concat(List, [Found]);
        end;
    Info := FTypes.ParentType(Info);
  end;
  SortProperties(List);
  Result := List;
  Known.Instance := AInstance;
  Known.Place := APlace;
  Known.Properties := List;
  Known.Unknown := Copy(FUnknown, Before, Length(FUnknown) - Before);
  FKnown := Concat(FKnown, [Known]);
end;

function PlaceOfProperty(const APlace: string;
  const AProperty: TTyKnownProperty): string;
begin
  Result := APlace + '.' + AProperty.Name;
  if AProperty.Owner <> '' then
    Result := AProperty.Owner + '(' + APlace + ').' + AProperty.Name;
end;

function TTyValueBook.MayWrite(
  const AProperty: TTyKnownProperty): Boolean;
begin
  Result := False;
  if AProperty.IsIndexed then
    Exit;
  if not AProperty.IsPublished then
    Exit(AProperty.IsDeclared and (AProperty.Writer <> ''));
  if AProperty.Published.WritePlace = 0 then
    Exit;
  case AProperty.Published.TypeKind of
    tkInt64, tkQWord:
      Result := (AProperty.Published.Writes = tpaField) or
        (FTypes.Process.Mode = dm64);
    tkInteger, tkBool, tkEnumeration, tkSet, tkChar,
      tkWChar, tkAString, tkUString, tkWString:
      Result := True;
    tkFloat:
      Result := (FTypes.FloatKind(AProperty.Published) in [ftSingle,
        ftDouble]) and ((AProperty.Published.Writes = tpaField) or
        (FTypes.Process.Mode = dm64));
  end;
end;

function TTyValueBook.AsProperty(const AKept: TTyKept;
  const AProperty: TTyKnownProperty;
  const ALine: TTyDebugVariable): TTyDebugVariable;
begin
  Result := ALine;
  Result.Name := AProperty.Name;
  if AProperty.IsIndexed then
    Result.Name := Format(ValueIndexed, [AProperty.Name]);
  Result.Kind := dlkProperty;
  Result.CanChange := not Result.Waits and not Result.Failed and
    MayWrite(AProperty);
  Result.Expression := '';
  if not AProperty.IsIndexed then
    Result.Expression := Part(AKept.Named, '.' + AProperty.Name);
  if Result.Number > 0 then
    FKept[Result.Number - 1].Named := Result.Expression;
end;

function TTyValueBook.PropertyLine(const AKept: TTyKept;
  const AProperty: TTyKnownProperty): TTyDebugVariable;
begin
  if (AProperty.Source = tpsMember) or ((AProperty.Source = tpsPublished) and
    (AProperty.Published.Access in [tpaField, tpaConstant])) then
    Result := ReadProperty(AKept.Instance, AKept.Place, AProperty,
      AKept.Frame, False, LineLimit)
  else
  begin
    Result := Default(TTyDebugVariable);
    Result.TypeName := AProperty.TypeName;
    Result.Value := ValueNotRead;
    Result.Waits := not AProperty.IsIndexed;
  end;
  Result := AsProperty(AKept, AProperty, Result);
end;

function TTyValueBook.OpenProperties(
  const AKept: TTyKept): TTyDebugVariables;
var
  Asked: TTyAsked;
  Index: Integer;
  Levels: TStringArray;
  Members: TTyFoundMembers;
  One: TTyKnownProperty;
begin
  Result := nil;
  SetLength(Result, Length(AKept.Properties));
  Asked := TTyAsked.Create(Self, AKept.Place, AKept.Frame, False);
  try
    Members := nil;
    if Asked.Value <> nil then
      Members := MembersOf(Asked.Value, Levels);
    try
      for Index := 0 to High(Result) do
      begin
        One := AKept.Properties[Index];
        if (One.Source <> tpsMember) or (One.Member > High(Members)) then
          Result[Index] := PropertyLine(AKept, One)
        else
          Result[Index] := AsProperty(AKept, One, Describe(
            Members[One.Member].Value, One.Name, Part(AKept.Named, '.' +
            One.Name), AKept.Frame, LineLimit, PlaceOfProperty(AKept.Place,
            One)));
      end;
    finally
      ReleaseMembers(Members);
    end;
  finally
    Asked.Free;
  end;
end;

function TTyValueBook.ReadPublished(AInstance: TDBGPtr;
  const AProperty: TTyKnownProperty; AFrame: Integer;
  ALimit: Integer): TTyDebugVariable;
var
  Answer: TTyCallAnswer;
  Kind: TTyCallResult;
  Place, Size: QWord;
  Parameters: array of QWord;

  function FloatText: string;
  var
    AsCurrency: Currency;
    AsInteger: Int64;
  begin
    Move(Answer.AsDouble, AsInteger, SizeOf(AsInteger));
    Move(Answer.AsDouble, AsCurrency, SizeOf(AsCurrency));
    case FTypes.FloatKind(AProperty.Published) of
      ftSingle: Result := FloatToStr(Answer.AsSingle);
      ftComp: Result := IntToStr(AsInteger);
      ftCurr: Result := CurrToStr(AsCurrency);
    else
      Result := FloatToStr(Answer.AsDouble);
    end;
  end;

  procedure TakeField;
  begin
    Place := AInstance + AProperty.Published.Place;
    Answer.Outcome := tcoDone;
    case AProperty.Published.TypeKind of
      tkFloat:
        if (FTypes.FloatKind(AProperty.Published) = ftExtended) or
          not FController.CurrentProcess.ReadData(Place, SizeOf(Double),
          Answer.AsDouble) or not FController.CurrentProcess.ReadData(Place,
          SizeOf(Single), Answer.AsSingle) then
          Answer.Outcome := tcoRefused;
      tkAString, tkUString:
        Answer.Text := FTypes.TextAt(FTypes.Pointer_(Place),
          AProperty.Published.TypeKind = tkUString, ALimit + 1);
    else
      if (Size = 0) or not FTypes.TryNumber(Place, Size,
        Answer.Number) then
        Answer.Outcome := tcoRefused;
    end;
  end;

begin
  Result := Default(TTyDebugVariable);
  Result.TypeName := AProperty.TypeName;
  Size := FTypes.SizeOfType(AProperty.Published);
  FSize := Size;
  Answer := Default(TTyCallAnswer);
  case AProperty.Published.TypeKind of
    tkAString: Kind := tcrAnsiText;
    tkUString: Kind := tcrUnicodeText;
    tkWString: Kind := tcrWideText;
    tkFloat: Kind := tcrFloat;
  else
    Kind := tcrNumber;
  end;
  case AProperty.Published.Access of
    tpaField:
      TakeField;
    tpaConstant:
      Answer.Number := AProperty.Published.Place;
  else
    begin
      Parameters := [AInstance];
      if AProperty.Published.HasIndex then
        Parameters := [AInstance, QWord(Int64(AProperty.Published.Index))];
      if (Kind = tcrNumber) and ((Size = 0) or
        (AProperty.Published.TypeKind = tkMethod)) then
        Answer.Outcome := tcoRefused
      else
        Answer := FCalls.Read(FTypes.EntryOf(AInstance,
          AProperty.Published), Parameters, Kind);
    end;
  end;
  if Answer.Outcome <> tcoDone then
  begin
    Result.Value := CallOutcomeText(Answer.Outcome);
    Result.Failed := True;
    Exit;
  end;
  case AProperty.Published.TypeKind of
    tkClass:
      DescribeInstance(Result, Answer.Number, AFrame);
    tkInterface, tkInterfaceRaw:
      begin
        Result.Value := FTypes.OrdinalText(AProperty.Published,
          Answer.Number);
        if FTypes.InstanceOfInterface(Answer.Number) <> 0 then
          DescribeInstance(Result, FTypes.InstanceOfInterface(
            Answer.Number), AFrame);
      end;
    tkAString, tkUString, tkWString:
      Result.Value := CutText(QuotedText(FTexts.AsUtf8(Answer.Text,
        Length(Answer.Text) > ALimit)), ALimit);
    tkFloat:
      Result.Value := FloatText;
  else
    Result.Value := FTypes.OrdinalText(AProperty.Published, Answer.Number);
  end;
end;

function TTyValueBook.ReadProperty(AInstance: TDBGPtr; const APlace: string;
  const AProperty: TTyKnownProperty; AFrame: Integer; AAgain: Boolean;
  ALimit: Integer): TTyDebugVariable;
var
  Asked: TTyAsked;
  Key: string;
  Outcome: TTyCallOutcome;

  function Failed_(const AText: string): TTyDebugVariable;
  begin
    Result := Default(TTyDebugVariable);
    Result.TypeName := AProperty.TypeName;
    Result.Value := AText;
    Result.Failed := True;
  end;

  function TryText(const AText: string; AIsPlace: Boolean): Boolean;
  var
    Place: string;
  begin
    Asked := TTyAsked.Create(Self, AText, AFrame, True);
    try
      Result := Asked.Value <> nil;
      if not Result then
      begin
        ReadProperty := Failed_(Asked.Reason);
        Exit;
      end;
      if (Asked.Value.DbgSymbol <> nil) and
        (Asked.Value.DbgSymbol.Kind in RoutineKinds) then
        Exit(False);
      Place := '';
      if AIsPlace then
        Place := AText;
      FSize := SizeOf_(Asked.Value);
      ReadProperty := Describe(Asked.Value, '', '', AFrame, ALimit, Place);
    finally
      Asked.Free;
    end;
  end;

begin
  Key := FTypes.ClassNameOf(AInstance) + '.' + AProperty.Name;
  if AAgain and (FHung.IndexOf(Key) >= 0) then
    FHung.Delete(FHung.IndexOf(Key));
  if FHung.IndexOf(Key) >= 0 then
    Exit(Failed_(CallOutcomeText(tcoHung)));
  FCalls.Outcome := tcoDone;
  Outcome := tcoDone;
  FPlace := '';
  if AProperty.Source = tpsPublished then
  begin
    Asked := TTyAsked.Create(Self, '', AFrame, False);
    try
      Result := ReadPublished(AInstance, AProperty, AFrame, ALimit);
      Outcome := FCalls.Outcome;
    finally
      Asked.Free;
    end;
  end
  else if AProperty.Source = tpsMember then
    TryText(PlaceOfProperty(APlace, AProperty), True)
  else
  begin
    if not TryText(APlace + '.' + AProperty.Reader,
      Pos('(', AProperty.Reader) = 0) and
      (Pos('(', AProperty.Reader) = 0) then
      TryText(APlace + '.' + AProperty.Reader + '()', False);
    Outcome := FCalls.Outcome;
  end;
  if Outcome = tcoHung then
    FHung.Add(Key);
end;

function TTyValueBook.Open(const AOpening: TTyDebugOpening;
  out ALines: TTyDebugLines; out AReason: string): Boolean;
var
  Asked: TTyAsked;
  Kept: TTyKept;
begin
  ALines := Default(TTyDebugLines);
  AReason := ValueStale;
  Result := (AOpening.Number > 0) and
    (AOpening.Number <= Length(FKept)) and
    TakeThreadOf(FKept[AOpening.Number - 1]);
  if not Result then
    Exit;
  AReason := '';
  Kept := FKept[AOpening.Number - 1];
  case Kept.Kind of
    tkkObject:
      Result := OpenObject(Kept, ALines.Lines, AReason);
    tkkProperties:
      ALines.Lines := OpenProperties(Kept);
    tkkPointer:
      Result := OpenPointer(Kept, ALines.Lines, AReason);
  else
    begin
      Asked := TTyAsked.Create(Self, Kept.Place, Kept.Frame, False);
      try
        Result := Asked.Value <> nil;
        if not Result then
          AReason := Asked.Reason
        else if Kept.Kind = tkkRecord then
          ALines.Lines := OpenRecord(Kept, Asked.Value)
        else
          ALines.Lines := OpenArray(Kept, Asked.Value, AOpening.First,
            AOpening.Count);
      finally
        Asked.Free;
      end;
    end;
  end;
  ALines.Unknown := FUnknown;
end;

function TTyValueBook.Read(const AOpening: TTyDebugOpening;
  out ALines: TTyDebugLines; out AReason: string): Boolean;
var
  Index: Integer;
  IsStuck: Boolean;
  Kept: TTyKept;
  Name_, Named: string;
begin
  ALines := Default(TTyDebugLines);
  AReason := ValueStale;
  Result := (AOpening.Number > 0) and
    (AOpening.Number <= Length(FKept)) and
    (FKept[AOpening.Number - 1].Kind = tkkProperties) and
    TakeThreadOf(FKept[AOpening.Number - 1]);
  if not Result then
    Exit;
  AReason := '';
  Kept := FKept[AOpening.Number - 1];
  SetLength(ALines.Lines, Length(AOpening.Chosen));
  IsStuck := False;
  for Index := 0 to High(AOpening.Chosen) do
  begin
    if (AOpening.Chosen[Index] < 0) or
      (AOpening.Chosen[Index] > High(Kept.Properties)) then
      Continue;
    ALines.Lines[Index] := PropertyLine(Kept,
      Kept.Properties[AOpening.Chosen[Index]]);
    if IsStuck or FCalls.HasEnded or not ALines.Lines[Index].Waits then
      Continue;
    Name_ := ALines.Lines[Index].Name;
    Named := ALines.Lines[Index].Expression;
    ALines.Lines[Index] := ReadProperty(Kept.Instance, Kept.Place,
      Kept.Properties[AOpening.Chosen[Index]], Kept.Frame, AOpening.Again,
      LineLimit);
    ALines.Lines[Index].Name := Name_;
    ALines.Lines[Index].Expression := Named;
    ALines.Lines[Index].Kind := dlkProperty;
    ALines.Lines[Index].CanChange := not ALines.Lines[Index].Failed and
      MayWrite(Kept.Properties[AOpening.Chosen[Index]]);
    if ALines.Lines[Index].Number > 0 then
      FKept[ALines.Lines[Index].Number - 1].Named := Named;
    IsStuck := FCalls.Outcome = tcoHung;
  end;
end;

function TTyValueBook.TryDirect(const AText, ANamed: string;
  AFrame: Integer; ACalls: Boolean; ALimit: Integer;
  out ALine: TTyDebugVariable; out AInstance: TDBGPtr;
  out AReason: string): Boolean;
var
  Asked: TTyAsked;
begin
  ALine := Default(TTyDebugVariable);
  AInstance := 0;
  Asked := TTyAsked.Create(Self, AText, AFrame, ACalls);
  try
    AReason := Asked.Reason;
    Result := Asked.Value <> nil;
    if not Result then
      Exit;
    if (Asked.Value.DbgSymbol <> nil) and
      (Asked.Value.DbgSymbol.Kind in RoutineKinds) then
    begin
      AReason := Format(ValueNeedsBrackets, [ANamed]);
      Exit(False);
    end;
    ALine := Describe(Asked.Value, ANamed, ANamed, AFrame, ALimit, AText);
    FPlace := AText;
    FSize := SizeOf_(Asked.Value);
    if Asked.Value.Kind = skClass then
      AInstance := Asked.Value.AsCardinal;
  finally
    Asked.Free;
  end;
end;

function SkipBalanced(const AText: string; AFrom: Integer): Integer;
var
  Depth: Integer;
  IsQuoted: Boolean;
begin
  Depth := 0;
  IsQuoted := False;
  Result := AFrom;
  while Result <= Length(AText) do
  begin
    if AText[Result] = '''' then
      IsQuoted := not IsQuoted
    else if not IsQuoted then
      case AText[Result] of
        '(', '[': Inc(Depth);
        ')', ']': Dec(Depth);
      end;
    Inc(Result);
    if Depth = 0 then
      Exit;
  end;
end;

function SkipWord(const AText: string; AFrom: Integer): Integer;
begin
  Result := AFrom;
  while (Result <= Length(AText)) and
    (AText[Result] in ['A'..'Z', 'a'..'z', '0'..'9', '_', '&', '$']) do
    Inc(Result);
end;

function SkipSuffixes(const AText: string; AFrom: Integer): Integer;
begin
  Result := AFrom;
  while (Result <= Length(AText)) and (AText[Result] in ['(', '[', '^']) do
    if AText[Result] = '^' then
      Inc(Result)
    else
      Result := SkipBalanced(AText, Result);
end;

function SkipPath(const AText: string; AFrom: Integer): Integer;
begin
  Result := SkipSuffixes(AText, SkipWord(AText, AFrom));
  while (Result < Length(AText)) and (AText[Result] = '.') and
    (AText[Result + 1] in ['A'..'Z', 'a'..'z', '_', '&']) do
    Result := SkipSuffixes(AText, SkipWord(AText, Result + 1));
end;

function StepsOf(const APath: string): TStringArray;
var
  Start, Stop: Integer;
begin
  Result := nil;
  Start := 1;
  while Start <= Length(APath) do
  begin
    Stop := SkipSuffixes(APath, SkipWord(APath, Start));
    if Stop = Start then
      Exit(nil);
    Result := Concat(Result, [Copy(APath, Start, Stop - Start)]);
    if (Stop <= Length(APath)) and (APath[Stop] <> '.') then
      Exit(nil);
    Start := Stop + 1;
  end;
end;

procedure SplitFormat(const AText: string; out AExpression,
  AFormat: string);
var
  Index: Integer;
begin
  AExpression := Trim(AText);
  AFormat := '';
  Index := Length(AExpression);
  while (Index > 0) and (AExpression[Index] in ['a'..'z', 'A'..'Z',
    '0'..'9', ' ']) do
    Dec(Index);
  if (Index < 2) or (AExpression[Index] <> ',') then
    Exit;
  AFormat := LowerCase(Trim(Copy(AExpression, Index + 1, MaxInt)));
  if (AFormat <> 'x') and (AFormat <> 'd') and (AFormat <> 'b') and
    (AFormat <> 's') and (StrToIntDef(AFormat, 0) <= 0) then
    AFormat := ''
  else
    SetLength(AExpression, Index - 1);
end;

function TTyValueBook.Reach(const APath: string; AFrame: Integer;
  const AQuestion: TTyDebugQuestion): string;
var
  Bracket, Close: Integer;
  Inner, Reason: string;
  Instance: TDBGPtr;
  Line: TTyDebugVariable;
begin
  Result := APath;
  Bracket := SkipWord(APath, 1);
  if (Bracket < 2) or (Bracket > Length(APath)) or (APath[Bracket] <> '(')
    then
    Exit;
  Close := SkipBalanced(APath, Bracket);
  Inner := Trim(Copy(APath, Bracket + 1, Close - Bracket - 2));
  if (Inner = '') or not (Inner[1] in ['A'..'Z', 'a'..'z', '_']) or
    (SkipPath(Inner, 1) <> Length(Inner) + 1) or
    not TryResolve(Inner, AFrame, AQuestion, LineLimit, Line, Reason) or
    (Line.Number = 0) or (FKept[Line.Number - 1].Kind <> tkkObject) then
    Exit;
  Instance := FKept[Line.Number - 1].Instance;
  Result := Format('%s$%x)%s', [Copy(APath, 1, Bracket), Instance,
    Copy(APath, Close, MaxInt)]);
end;

function TTyValueBook.PlaceToWrite(const AExpression: string;
  AFrame: Integer): string;
var
  Format_, Reason: string;
  Line: TTyDebugVariable;
  Question: TTyDebugQuestion;
begin
  SplitFormat(AExpression, Result, Format_);
  Question := Default(TTyDebugQuestion);
  Question.Reads := True;
  FPlace := '';
  if (SkipPath(Result, 1) = Length(Result) + 1) and TryResolve(Result,
    AFrame, Question, LineLimit, Line, Reason) and (FPlace <> '') then
    Result := FPlace;
end;

function TTyValueBook.TryFindProperty(const AExpression: string;
  AFrame: Integer; out AInstance: TDBGPtr; out APlace: string;
  out AProperty: TTyKnownProperty): Boolean;
var
  Format_, Name_, Owner, Path, Reason: string;
  Line: TTyDebugVariable;
  Lines: TTyDebugVariables;
  Question: TTyDebugQuestion;
  Steps: TStringArray;
begin
  Result := False;
  AInstance := 0;
  APlace := '';
  AProperty := Default(TTyKnownProperty);
  SplitFormat(AExpression, Path, Format_);
  Path := Trim(Path);
  if (Path = '') or (SkipPath(Path, 1) <> Length(Path) + 1) then
    Exit;
  Steps := StepsOf(Path);
  if Steps = nil then
    Exit;
  Name_ := Steps[High(Steps)];
  if SkipWord(Name_, 1) <> Length(Name_) + 1 then
    Exit;
  Owner := 'Self';
  if Length(Steps) > 1 then
    Owner := Copy(Path, 1, Length(Path) - Length(Name_) - 1)
  else
  begin
    if not Locals(AFrame, Lines) then
      Exit;
    for Line in Lines do
      if SameText(Line.Name, Name_) then
        Exit;
  end;
  Question := Default(TTyDebugQuestion);
  Question.Reads := True;
  if not TryResolve(Owner, AFrame, Question, LineLimit, Line, Reason) or
    (Line.Number = 0) or (FKept[Line.Number - 1].Kind <> tkkObject) then
    Exit;
  AInstance := FKept[Line.Number - 1].Instance;
  APlace := PlaceOf(AInstance, FTypes.ClassNameOf(AInstance), AFrame);
  for AProperty in PropertiesOf(AInstance, APlace, AFrame) do
    if SameText(AProperty.Name, Name_) then
      Exit(True);
  AInstance := 0;
end;

function TTyValueBook.IsField(const APlace: string;
  AFrame: Integer): Boolean;
var
  Asked: TTyAsked;
begin
  Asked := TTyAsked.Create(Self, APlace, AFrame, False);
  try
    Result := (Asked.Value <> nil) and ((Asked.Value.DbgSymbol = nil) or
      not (Asked.Value.DbgSymbol.Kind in RoutineKinds));
  finally
    Asked.Free;
  end;
end;

function TTyValueBook.TryResolve(const APath: string; AFrame: Integer;
  const AQuestion: TTyDebugQuestion; ALimit: Integer;
  out ALine: TTyDebugVariable; out AReason: string): Boolean;
var
  At, Index, Named_: Integer;
  Built, First, Place, Step, Suffix, Word_: string;
  Instance, Next: TDBGPtr;
  IsWritten: Boolean;
  Known: TTyKnownProperties;
  Steps: TStringArray;
  Whole: string;
begin
  IsWritten := False;
  Result := TryDirect(Reach(APath, AFrame, AQuestion), APath, AFrame,
    AQuestion.Calls, ALimit, ALine, Instance, First);
  AReason := First;
  if Result then
    Exit;
  Steps := StepsOf(Reach(APath, AFrame, AQuestion));
  if Length(Steps) < 2 then
  begin
    if (Length(Steps) = 1) and TryDirect('Self', 'Self', AFrame, False,
      ALimit, ALine, Instance, Whole) and (Instance <> 0) then
      Steps := ['Self', Steps[0]]
    else
      Exit;
  end;
  Built := Steps[0];
  if not TryDirect(Built, Built, AFrame, AQuestion.Calls, ALimit, ALine,
    Instance, Whole) then
    Exit;
  for At := 1 to High(Steps) do
  begin
    Step := Steps[At];
    if TryDirect(Built + '.' + Step, APath, AFrame, AQuestion.Calls, ALimit,
      ALine, Next, Whole) then
    begin
      Built := Built + '.' + Step;
      Instance := Next;
      Continue;
    end;
    if Instance = 0 then
      Exit(False);
    Place := PlaceOf(Instance, FTypes.ClassNameOf(Instance), AFrame);
    if (Place <> '') and TryDirect(Place + '.' + Step, APath, AFrame,
      AQuestion.Calls, ALimit, ALine, Next, Whole) then
    begin
      Built := Place + '.' + Step;
      Instance := Next;
      Continue;
    end;
    Index := SkipWord(Step, 1);
    Word_ := Copy(Step, 1, Index - 1);
    Suffix := Copy(Step, Index, MaxInt);
    Known := PropertiesOf(Instance, Place, AFrame);
    Named_ := High(Known);
    while (Named_ >= 0) and not SameText(Known[Named_].Name, Word_) do
      Dec(Named_);
    if Named_ < 0 then
      Exit(False);
    if not AQuestion.Reads then
    begin
      FWaitsForCall := True;
      Exit(False);
    end;
    if Known[Named_].IsIndexed then
    begin
      if (Suffix = '') or (Suffix[1] <> '[') then
        Exit(False);
      Index := SkipBalanced(Suffix, 1);
      Built := Place + '.' + Known[Named_].Reader + '(' +
        Copy(Suffix, 2, Index - 3) + ')' + Copy(Suffix, Index, MaxInt);
      if not TryDirect(Built, APath, AFrame, True, ALimit, ALine, Next,
        AReason) then
        Exit(False);
      ALine.Expression := '';
      FPlace := '';
      Instance := Next;
      if Instance <> 0 then
        Built := PlaceOf(Instance, FTypes.ClassNameOf(Instance), AFrame);
      Continue;
    end;
    ALine := ReadProperty(Instance, Place, Known[Named_], AFrame,
      AQuestion.Calls, ALimit);
    if ALine.Failed then
    begin
      AReason := ALine.Value;
      Exit(False);
    end;
    IsWritten := (At = High(Steps)) and (Suffix = '') and
      MayWrite(Known[Named_]);
    Next := 0;
    if ALine.Number > 0 then
      Next := FKept[ALine.Number - 1].Instance;
    if (Next = 0) and ((At < High(Steps)) or (Suffix <> '')) then
      Exit(False);
    Instance := Next;
    if Next = 0 then
      Continue;
    Built := PlaceOf(Next, FTypes.ClassNameOf(Next), AFrame);
    if Suffix <> '' then
    begin
      Built := Built + Suffix;
      if not TryDirect(Built, APath, AFrame, AQuestion.Calls, ALimit, ALine,
        Instance, AReason) then
        Exit(False);
    end;
  end;
  Result := True;
  AReason := '';
  ALine.Name := APath;
  ALine.Expression := APath;
  ALine.CanChange := IsWritten or ALine.CanChange and (FPlace <> '');
  if (ALine.Number > 0) then
    FKept[ALine.Number - 1].Named := APath;
end;

function TTyValueBook.WithProperties(const AText: string; AFrame: Integer;
  const AQuestion: TTyDebugQuestion): string;
var
  Index, Stop: Integer;
  Line: TTyDebugVariable;
  Part, Reason: string;
begin
  Result := '';
  Index := 1;
  while Index <= Length(AText) do
  begin
    if AText[Index] = '''' then
    begin
      Stop := Index + 1;
      while (Stop <= Length(AText)) and (AText[Stop] <> '''') do
        Inc(Stop);
      Inc(Stop);
      Result := Result + Copy(AText, Index, Stop - Index);
    end
    else if AText[Index] in ['A'..'Z', 'a'..'z', '_'] then
    begin
      Stop := SkipPath(AText, Index);
      Part := Copy(AText, Index, Stop - Index);
      if (Pos('.', Part) > 0) and TryResolve(Part, AFrame, AQuestion,
        WholeLimit, Line, Reason) then
        if Line.Number > 0 then
          Part := PlaceOf(FKept[Line.Number - 1].Instance, Line.RealType,
            AFrame)
        else
          Part := Line.Value;
      Result := Result + Part;
    end
    else
    begin
      Stop := SkipWord(AText, Index);
      if Stop = Index then
        Inc(Stop);
      Result := Result + Copy(AText, Index, Stop - Index);
    end;
    Index := Stop;
  end;
end;

function TTyValueBook.TryViewAs(const AType: string; AFrame,
  ALimit: Integer; var ALine: TTyDebugVariable;
  out AReason: string): Boolean;
var
  Ancestor, Place: string;
  Instance: TDBGPtr;
  IsAncestor: Boolean;
  Viewed: TTyDebugVariable;
begin
  Instance := 0;
  if (ALine.Number > 0) and
    (FKept[ALine.Number - 1].Kind = tkkObject) then
    Instance := FKept[ALine.Number - 1].Instance;
  if Instance = 0 then
  begin
    Place := ALine.Expression;
    if FPlace <> '' then
      Place := FPlace;
    Result := TryDirect(AType + '(' + Place + ')', AType + '(' +
      ALine.Expression + ')', AFrame, False, ALimit, Viewed, Instance,
      AReason);
    if Result then
      ALine := Viewed;
    Exit;
  end;
  Place := Format('%s($%x)', [AType, Instance]);
  Result := TryDirect(Place, Place, AFrame, False, ALimit, Viewed, Instance,
    AReason);
  if not Result then
  begin
    AReason := Format(ValueNoType, [AType]);
    Exit;
  end;
  IsAncestor := SameText(AType, ALine.RealType);
  for Ancestor in ALine.Ancestors do
    IsAncestor := IsAncestor or SameText(Ancestor, AType);
  FKept[ALine.Number - 1].Place := Place;
  FKept[ALine.Number - 1].RealClass := AType;
  FKept[ALine.Number - 1].IsForced := not IsAncestor;
  ALine.RealType := AType;
  ALine.Value := '{' + AType + '}';
  if not IsAncestor then
    ALine.Value := ALine.Value + ' ' + ValueForced;
end;

function FormattedNumber(const AText, AFormat: string;
  ASize: Integer): string;
var
  Number: Int64;
begin
  Result := AText;
  if not TryStrToInt64(AText, Number) then
    Exit;
  if ASize < SizeOf(Number) then
    Number := Number and ((Int64(1) shl (ASize * 8)) - 1);
  case AFormat of
    'x': Result := '$' + HexStr(QWord(Number), 16);
    'b': Result := '%' + BinStr(QWord(Number), 64);
  else
    Exit;
  end;
  while (Length(Result) > 2) and (Result[2] = '0') do
    Delete(Result, 2, 1);
end;

function TTyValueBook.Evaluate(const AQuestion: TTyDebugQuestion;
  AFrame: Integer; out ALines: TTyDebugLines; out AReason: string): Boolean;
var
  Count, Limit: Integer;
  Expression, Format_, Replaced: string;
  Instance, Text: TDBGPtr;
  Kept: TTyKept;
  Line: TTyDebugVariable;
begin
  ALines := Default(TTyDebugLines);
  FWaitsForCall := False;
  SplitFormat(AQuestion.Expression, Expression, Format_);
  Limit := LineLimit;
  if AQuestion.Whole then
    Limit := WholeLimit;
  if (Expression <> '') and (SkipPath(Expression, 1) =
    Length(Expression) + 1) then
    Result := TryResolve(Expression, AFrame, AQuestion, Limit, Line, AReason)
  else
  begin
    Result := TryDirect(Expression, Expression, AFrame, AQuestion.Calls,
      Limit, Line, Instance, AReason);
    if not Result then
    begin
      Replaced := WithProperties(Expression, AFrame, AQuestion);
      if Replaced <> Expression then
      begin
        Result := TryDirect(Replaced, Expression, AFrame, AQuestion.Calls,
          Limit, Line, Instance, AReason);
        Line.CanChange := False;
      end;
    end;
  end;
  ALines.Unknown := FUnknown;
  if not Result and FWaitsForCall then
  begin
    Line := Default(TTyDebugVariable);
    Line.Name := AQuestion.Expression;
    Line.Expression := Expression;
    Line.Value := ValueNotRead;
    Line.Waits := True;
    ALines.Lines := [Line];
    AReason := '';
    Exit(True);
  end;
  if Result and (AQuestion.AsType <> '') then
    Result := TryViewAs(AQuestion.AsType, AFrame, Limit, Line, AReason);
  if not Result then
    Exit;
  Line.Name := AQuestion.Expression;
  Count := StrToIntDef(Format_, 0);
  if (Count > 0) and (Pos('$', Line.Value) = 1) then
  begin
    Kept := Default(TTyKept);
    Kept.Kind := tkkArray;
    Kept.Frame := AFrame;
    Kept.Named := Expression;
    Kept.Place := Expression;
    Kept.Count := Count;
    Line.Count := Count;
    Line.Number := Keep(Kept);
  end
  else if (Format_ = 's') and (Pos('$', Line.Value) = 1) then
  begin
    Text := StrToQWordDef(AddressIn(Line.Value), 0);
    Line.Value := CutText(QuotedText(FTypes.ZeroTextAt(Text, Limit + 1)),
      Limit);
    Line.CanChange := False;
  end
  else if Format_ <> '' then
    Line.Value := FormattedNumber(Line.Value, Format_, FSize);
  ALines.Lines := [Line];
end;

end.
