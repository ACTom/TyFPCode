unit tyfpcode.debugadapter.changes;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, DbgIntfBaseTypes, FpDbgClasses, FpDbgInfo,
  FpDbgUtil, FPDbgController, FpdMemoryTools,
  tyfpcode.debug.payload, tyfpcode.debug.typedtext,
  tyfpcode.debugadapter.calls, tyfpcode.debugadapter.texts,
  tyfpcode.debugadapter.typeinfo, tyfpcode.debugadapter.values;

type
  TTyAssignEvent = function(const AExpression, AText: string;
    AFrame: Integer; out AReason: string): Boolean of object;

  TTyWritten = (twNoProperty, twDone, twRefused, twElsewhere);

  TTyValueChanges = class
  private
    FBook: TTyValueBook;
    FCode: TDBGPtr;
    FController: TDbgController;
    FOnAssign: TTyAssignEvent;
    function AsWhole(const AText: string; AFrame: Integer): string;
    function CallWriter(AEntry, AInstance: TDBGPtr; AHasIndex: Boolean;
      AIndex: Integer; AValue: QWord; AIsFloat: Boolean;
      out AReason: string): Boolean;
    function WriteDeclared(AInstance: TDBGPtr; const APlace: string;
      const AProperty: TTyKnownProperty; const AText: string;
      AFrame: Integer; out AReason: string): Boolean;
    function WritePublished(AInstance: TDBGPtr;
      const AProperty: TTyPublishedProperty; const AText: string;
      AFrame: Integer; out AReason: string): Boolean;
  public
    constructor Create(AController: TDbgController; ABook: TTyValueBook;
      AOnAssign: TTyAssignEvent);
    function Write(const AExpression, AText: string; AFrame: Integer;
      out AElsewhere, AReason: string): TTyWritten;
  end;

implementation

resourcestring
  ChangeReadOnly = 'this property can only be read.';
  ChangeKind = 'a value of this type cannot be changed.';
  ChangeBadFormat = '"%s" is no value for it.';
  ChangeNotWritten = 'the value could not be written.';
  ChangeCallFormat = 'the property %s.';
  ChangeNoWriterFormat = 'the program does not contain %s.';

const
  ScratchFormat = '^%s($%x)^';
  ToSecondFloat: array[0..4] of Byte = ($66, $48, $0F, $6E, $CA);
  ToThirdFloat: array[0..4] of Byte = ($66, $49, $0F, $6E, $D0);
  RoutineKinds = [skProcedure, skFunction];

constructor TTyValueChanges.Create(AController: TDbgController;
  ABook: TTyValueBook; AOnAssign: TTyAssignEvent);
begin
  inherited Create;
  FController := AController;
  FBook := ABook;
  FOnAssign := AOnAssign;
end;

function TTyValueChanges.AsWhole(const AText: string;
  AFrame: Integer): string;
var
  Lines: TTyDebugLines;
  Question: TTyDebugQuestion;
  Reason: string;
  Signed: Int64;
  Unsigned: QWord;
begin
  Result := Trim(AText);
  if TryStrToInt64(Result, Signed) or TryStrToQWord(Result, Unsigned) then
    Exit;
  Question := Default(TTyDebugQuestion);
  Question.Expression := Result;
  Question.Reads := True;
  if FBook.Evaluate(Question, AFrame, Lines, Reason) and
    (Length(Lines.Lines) = 1) and not Lines.Lines[0].Waits then
    Result := Lines.Lines[0].Value;
end;

function TTyValueChanges.CallWriter(AEntry, AInstance: TDBGPtr;
  AHasIndex: Boolean; AIndex: Integer; AValue: QWord; AIsFloat: Boolean;
  out AReason: string): Boolean;
var
  Answer: TTyCallAnswer;
  Bridge: array[0..16] of Byte;
  Parameters: array of QWord;
begin
  AReason := ChangeKind;
  Result := AEntry <> 0;
  if not Result then
    Exit;
  Parameters := [AInstance, AValue];
  if AHasIndex then
    Parameters := [AInstance, QWord(Int64(AIndex)), AValue];
  if AIsFloat then
  begin
    if FController.CurrentProcess.Mode <> dm64 then
      Exit(False);
    Move(ToSecondFloat, Bridge[0], SizeOf(ToSecondFloat));
    if AHasIndex then
      Move(ToThirdFloat, Bridge[0], SizeOf(ToThirdFloat));
    Bridge[5] := $48;
    Bridge[6] := $B8;
    Move(AEntry, Bridge[7], SizeOf(AEntry));
    Bridge[15] := $FF;
    Bridge[16] := $E0;
    if FCode = 0 then
      Result := FBook.Texts.TryPlaceCode(Bridge, FCode)
    else
      Result := FController.CurrentProcess.WriteData(FCode, SizeOf(Bridge),
        Bridge);
    if not Result then
      Exit;
    AEntry := FCode;
  end;
  Answer := FBook.Calls.Read(AEntry, Parameters, tcrNumber);
  Result := Answer.Outcome = tcoDone;
  if Result then
    AReason := ''
  else if Answer.Outcome = tcoNotHere then
    AReason := CallOutcomeText(Answer.Outcome) + '.'
  else
    AReason := Format(ChangeCallFormat, [CallOutcomeText(Answer.Outcome)]);
end;

function TTyValueChanges.WritePublished(AInstance: TDBGPtr;
  const AProperty: TTyPublishedProperty; const AText: string;
  AFrame: Integer; out AReason: string): Boolean;
var
  AsDouble: Double;
  AsSingle: Single;
  IsFloat: Boolean;
  Number: QWord;
  Place: TTyTextPlace;
  Size: Integer;
  Text: TDBGPtr;
begin
  AReason := '';
  IsFloat := False;
  Number := 0;
  Size := FBook.Types.SizeOfType(AProperty);
  Place := Default(TTyTextPlace);
  Place.Address := AInstance + AProperty.WritePlace;
  if (AProperty.TypeKind in [tkInt64, tkQWord]) and
    (AProperty.Writes <> tpaField) and
    (FController.CurrentProcess.Mode = dm32) then
  begin
    AReason := ChangeKind;
    Exit(False);
  end;
  case AProperty.TypeKind of
    tkAString: Place.Kind := ttkAnsi;
    tkUString: Place.Kind := ttkUnicode;
    tkWString: Place.Kind := ttkWide;
    tkFloat:
      begin
        IsFloat := True;
        Result := TryStrToFloat(Trim(AText), AsDouble,
          DefaultFormatSettings);
        AsSingle := AsDouble;
        case FBook.Types.FloatKind(AProperty) of
          ftSingle:
            begin
              Size := SizeOf(AsSingle);
              Move(AsSingle, Number, Size);
            end;
          ftDouble:
            begin
              Size := SizeOf(AsDouble);
              Move(AsDouble, Number, Size);
            end;
        else
          begin
            AReason := ChangeKind;
            Exit(False);
          end;
        end;
      end;
    tkInteger, tkInt64, tkQWord:
      Result := FBook.Types.TryOrdinal(AProperty, AsWhole(AText, AFrame),
        Number);
    tkBool, tkEnumeration, tkSet, tkChar, tkWChar:
      Result := FBook.Types.TryOrdinal(AProperty, AText, Number);
  else
    begin
      AReason := ChangeKind;
      Exit(False);
    end;
  end;
  if Place.Kind <> ttkNone then
  begin
    if AProperty.Writes = tpaField then
      Exit(FBook.Texts.TryWrite(Place, TypedText(AText), AReason));
    if SameText(AProperty.TypeName, 'UTF8String') then
      Place.CodePage := Utf8Page;
    if not FBook.Texts.TryPlaceText(Place.Kind, Place.CodePage,
      TypedText(AText), Text, AReason) then
      Exit(False);
    Number := Text;
  end
  else if not Result then
  begin
    AReason := Format(ChangeBadFormat, [AText]);
    Exit;
  end;
  if AProperty.Writes <> tpaField then
    Exit(CallWriter(FBook.Types.WriteEntryOf(AInstance, AProperty),
      AInstance, AProperty.HasIndex, AProperty.Index, Number, IsFloat,
      AReason));
  Result := (Size > 0) and FController.CurrentProcess.WriteData(
    Place.Address, Size, Number);
  if not Result then
    AReason := ChangeNotWritten;
end;

function TTyValueChanges.WriteDeclared(AInstance: TDBGPtr;
  const APlace: string; const AProperty: TTyKnownProperty;
  const AText: string; AFrame: Integer; out AReason: string): Boolean;
var
  Entry, Scratch: TDBGPtr;
  HasIndex: Boolean;
  Index, Mark: Integer;
  Name_, TypeName: string;
  Number: QWord;
  Owner, Routine: TTyAsked;
  Parameter, ValueType: TFpSymbol;
  IsFloat: Boolean;
  Kind: TDbgSymbolKind;
  Size: TFpDbgValueSize;
begin
  Name_ := AProperty.Writer;
  Mark := Pos('(', Name_);
  HasIndex := Mark > 0;
  Index := 0;
  if HasIndex then
  begin
    Index := StrToIntDef(Copy(Name_, Mark + 1, Length(Name_) - Mark - 1),
      0);
    Name_ := Copy(Name_, 1, Mark - 1);
  end;
  Entry := 0;
  TypeName := '';
  Kind := skNone;
  Size := Default(TFpDbgValueSize);
  AReason := Format(ChangeNoWriterFormat, [Name_]);
  Owner := TTyAsked.Create(FBook, APlace, AFrame, False);
  Routine := TTyAsked.Create(FBook, APlace + '.' + Name_, AFrame, False);
  try
    Result := (Routine.Value <> nil) and (Routine.Value.DbgSymbol <> nil)
      and (Routine.Value.DbgSymbol.Kind in RoutineKinds) and
      (Routine.Value.DbgSymbol.TypeInfo <> nil);
    if not Result then
      Exit;
    Entry := FBook.Calls.EntryOf(Routine.Value, Owner.Value);
    ValueType := nil;
    for Mark := 0 to Routine.Value.DbgSymbol.TypeInfo.NestedSymbolCount - 1
      do
    begin
      Parameter := Routine.Value.DbgSymbol.TypeInfo.NestedSymbol[Mark];
      if Assigned(Parameter) and (sfParameter in Parameter.Flags) then
        ValueType := Parameter.TypeInfo;
    end;
    if ValueType <> nil then
    begin
      TypeName := ValueType.Name;
      Kind := ValueType.Kind;
      ValueType.ReadSize(nil, Size);
    end;
  finally
    Routine.Free;
    Owner.Free;
  end;
  Result := Entry <> 0;
  if not Result then
    Exit;
  AReason := ChangeKind;
  IsFloat := Kind = skFloat;
  Result := (TypeName <> '') and not (Kind in [skRecord, skObject, skArray])
    and (Size.Size > 0) and (Size.Size <= SizeOf(Number)) and
    not (IsFloat and (SameText(TypeName, 'Currency') or
    SameText(TypeName, 'Comp'))) and
    ((FController.CurrentProcess.Mode = dm64) or not IsFloat and
    (Size.Size <= SizeOf(DWord))) and FBook.Texts.TryScratch(Scratch);
  if not Result then
    Exit;
  Result := FOnAssign(Format(ScratchFormat, [TypeName, Scratch]), AText,
    AFrame, AReason);
  if not Result then
    Exit;
  Number := 0;
  FController.CurrentProcess.ReadData(Scratch, SizeOf(Number), Number);
  if (Size.Size > 0) and (Size.Size < SizeOf(Number)) then
    Number := Number and ((QWord(1) shl (Size.Size * 8)) - 1);
  Result := CallWriter(Entry, AInstance, HasIndex, Index, Number, IsFloat,
    AReason);
end;

function TTyValueChanges.Write(const AExpression, AText: string;
  AFrame: Integer; out AElsewhere, AReason: string): TTyWritten;
var
  Instance: TDBGPtr;
  IsDone: Boolean;
  Known: TTyKnownProperty;
  Place: string;
begin
  AReason := '';
  AElsewhere := '';
  if not FBook.TryFindProperty(AExpression, AFrame, Instance, Place, Known)
    or not Known.IsPublished and not Known.IsDeclared then
    Exit(twNoProperty);
  if Known.IsIndexed then
    Exit(twNoProperty);
  if Known.IsPublished and (Known.Published.WritePlace = 0) or
    not Known.IsPublished and (Known.Writer = '') then
  begin
    AReason := ChangeReadOnly;
    Exit(twRefused);
  end;
  if Known.IsPublished then
    IsDone := WritePublished(Instance, Known.Published, AText, AFrame,
      AReason)
  else
  begin
    AElsewhere := Place + '.' + Known.Writer;
    if FBook.IsField(AElsewhere, AFrame) then
      Exit(twElsewhere);
    IsDone := WriteDeclared(Instance, Place, Known, AText, AFrame, AReason);
  end;
  Result := twRefused;
  if IsDone then
    Result := twDone;
end;

end.
