unit tyfpcode.debugadapter.typeinfo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, TypInfo, DbgIntfBaseTypes, FpDbgClasses, fpdbgutil,
  tyfpcode.debug.typedtext;

type
  TTyPropertyAccess = (tpaField, tpaStatic, tpaVirtual, tpaConstant);

  TTyPublishedProperty = record
    Name: string;
    TypeName: string;
    TypeAddress: TDBGPtr;
    TypeKind: TTypeKind;
    Access: TTyPropertyAccess;
    Place: TDBGPtr;
    HasIndex: Boolean;
    Index: Integer;
    Writes: TTyPropertyAccess;
    WritePlace: TDBGPtr;
  end;

  TTyPublishedProperties = array of TTyPublishedProperty;

  TTyProgramTypes = class
  private
    FProcess: TDbgProcess;
    procedure AddProperties(var AList: TTyPublishedProperties;
      AInfo: TDBGPtr);
    function Name_(AAddress: TDBGPtr): string;
    function OrdinalOf(AData: TDBGPtr; ANumber: QWord): Int64;
    function ElementName(AType: TDBGPtr; AOrdinal: Int64): string;
    function SetText(AData: TDBGPtr; ANumber: QWord): string;
    function TryElement(AType: TDBGPtr; const AName: string;
      out AOrdinal: Integer): Boolean;
  public
    constructor Create(AProcess: TDbgProcess);
    function TryNumber(AAddress: TDBGPtr; ASize: Integer;
      out ANumber: QWord): Boolean;
    function Pointer_(AAddress: TDBGPtr): TDBGPtr;
    function TypeOfInstance(AInstance: TDBGPtr): TDBGPtr;
    function ClassNameOf(AInstance: TDBGPtr): string;
    function PropertiesOf(AInstance: TDBGPtr): TTyPublishedProperties;
    function EntryOf(AInstance: TDBGPtr;
      const AProperty: TTyPublishedProperty): TDBGPtr;
    function SizeOfType(const AProperty: TTyPublishedProperty): Integer;
    function OrdinalText(const AProperty: TTyPublishedProperty;
      ANumber: QWord): string;
    function TryOrdinal(const AProperty: TTyPublishedProperty;
      const AText: string; out ANumber: QWord): Boolean;
    function WriteEntryOf(AInstance: TDBGPtr;
      const AProperty: TTyPublishedProperty): TDBGPtr;
    function InstanceOfInterface(AInterface: TDBGPtr): TDBGPtr;
    function TypeName(AType: TDBGPtr): string;
    function ParentType(AType: TDBGPtr): TDBGPtr;
    function UnitOfType(AType: TDBGPtr): string;
    function FloatKind(const AProperty: TTyPublishedProperty): TFloatType;
    function TextAt(AAddress: TDBGPtr; AWide: Boolean;
      ALimit: Integer): string;
    function SystemTextAt(AAddress: TDBGPtr; ALimit: Integer): string;
    function ZeroTextAt(AAddress: TDBGPtr; ALimit: Integer): string;
    property Process: TDbgProcess read FProcess;
  end;

function QuotedText(const AText: string): string;

implementation

const
  LargestName = 255;
  MostProperties = 4000;
  DeepestClass = 100;
  MostSetElements = 64;

type
  TTyOrdinalWidth = record
    Size: Integer;
    IsSigned: Boolean;
  end;

const
  OrdinalWidths: array[TOrdType] of TTyOrdinalWidth = (
    (Size: 1; IsSigned: True), (Size: 1; IsSigned: False),
    (Size: 2; IsSigned: True), (Size: 2; IsSigned: False),
    (Size: 4; IsSigned: True), (Size: 4; IsSigned: False),
    (Size: 8; IsSigned: True), (Size: 8; IsSigned: False));

function QuotedText(const AText: string): string;
var
  Index: Integer;
  IsOpen: Boolean;

  procedure Turn(AOpen: Boolean);
  begin
    if IsOpen <> AOpen then
      Result := Result + '''';
    IsOpen := AOpen;
  end;

begin
  Result := '';
  IsOpen := False;
  for Index := 1 to Length(AText) do
    if AText[Index] < ' ' then
    begin
      Turn(False);
      Result := Result + '#' + IntToStr(Ord(AText[Index]));
    end
    else
    begin
      Turn(True);
      Result := Result + AText[Index];
      if AText[Index] = '''' then
        Result := Result + '''';
    end;
  Turn(False);
  if Result = '' then
    Result := '''''';
end;

constructor TTyProgramTypes.Create(AProcess: TDbgProcess);
begin
  inherited Create;
  FProcess := AProcess;
end;

function TTyProgramTypes.TryNumber(AAddress: TDBGPtr; ASize: Integer;
  out ANumber: QWord): Boolean;
begin
  ANumber := 0;
  Result := (AAddress <> 0) and (ASize > 0) and
    (ASize <= SizeOf(ANumber)) and
    FProcess.ReadData(AAddress, ASize, ANumber);
  if not Result then
    ANumber := 0;
end;

function TTyProgramTypes.Pointer_(AAddress: TDBGPtr): TDBGPtr;
begin
  TryNumber(AAddress, FProcess.PointerSize, Result);
end;

function TTyProgramTypes.Name_(AAddress: TDBGPtr): string;
var
  Length_: QWord;
begin
  Result := '';
  if not TryNumber(AAddress, 1, Length_) or (Length_ = 0) then
    Exit;
  SetLength(Result, Length_);
  if not FProcess.ReadData(AAddress + 1, Length_, Result[1]) then
    Result := '';
end;

function TTyProgramTypes.TypeOfInstance(AInstance: TDBGPtr): TDBGPtr;
var
  Table: TDBGPtr;
begin
  Result := 0;
  Table := Pointer_(AInstance);
  if Table <> 0 then
    Result := Pointer_(Table + TDBGPtr(7 * FProcess.PointerSize));
end;

function IsClassName(const AText: string): Boolean;
var
  Letter: Char;
begin
  Result := (AText <> '') and (AText[1] in ['A'..'Z', 'a'..'z', '_']);
  for Letter in AText do
    Result := Result and (Letter in ['A'..'Z', 'a'..'z', '0'..'9', '_', '$',
      '<', '>', '.', ',']);
end;

function TTyProgramTypes.ClassNameOf(AInstance: TDBGPtr): string;
var
  Table: TDBGPtr;
begin
  Result := '';
  Table := Pointer_(AInstance);
  if Table = 0 then
    Exit;
  Result := Name_(Pointer_(Table + TDBGPtr(3 * FProcess.PointerSize)));
  if not IsClassName(Result) then
    Result := '';
end;

function TTyProgramTypes.TypeName(AType: TDBGPtr): string;
begin
  Result := '';
  if AType <> 0 then
    Result := Name_(AType + 1);
end;

function TTyProgramTypes.ParentType(AType: TDBGPtr): TDBGPtr;
var
  Reference: TDBGPtr;
begin
  Result := 0;
  if AType = 0 then
    Exit;
  Reference := Pointer_(AType + 2 + TDBGPtr(Length(TypeName(AType))) +
    TDBGPtr(FProcess.PointerSize));
  if Reference <> 0 then
    Result := Pointer_(Reference);
end;

function TTyProgramTypes.UnitOfType(AType: TDBGPtr): string;
begin
  Result := Name_(AType + 4 + TDBGPtr(Length(TypeName(AType))) +
    2 * TDBGPtr(FProcess.PointerSize));
end;

function TTyProgramTypes.SystemTextAt(AAddress: TDBGPtr;
  ALimit: Integer): string;
var
  Length_: QWord;
  Wide: UnicodeString;
begin
  Result := '';
  if (AAddress = 0) or not TryNumber(AAddress - 4, 4, Length_) then
    Exit;
  Length_ := Length_ div 2;
  if Length_ > QWord(ALimit) then
    Length_ := ALimit;
  SetLength(Wide, Length_);
  if (Length_ > 0) and FProcess.ReadData(AAddress, Length_ * 2,
    Wide[1]) then
    Result := UTF8Encode(Wide);
end;

function TTyProgramTypes.TextAt(AAddress: TDBGPtr; AWide: Boolean;
  ALimit: Integer): string;
var
  Length_: QWord;
  Wide: UnicodeString;
begin
  Result := '';
  if not TryNumber(AAddress - TDBGPtr(FProcess.PointerSize),
    FProcess.PointerSize, Length_) or (Length_ = 0) then
    Exit;
  if Length_ > QWord(ALimit) then
    Length_ := ALimit;
  if AWide then
  begin
    SetLength(Wide, Length_);
    if FProcess.ReadData(AAddress, Length_ * 2, Wide[1]) then
      Result := UTF8Encode(Wide);
    Exit;
  end;
  SetLength(Result, Length_);
  if not FProcess.ReadData(AAddress, Length_, Result[1]) then
    Result := '';
end;

function TTyProgramTypes.ZeroTextAt(AAddress: TDBGPtr;
  ALimit: Integer): string;
begin
  if (AAddress = 0) or not FProcess.ReadString(AAddress, ALimit,
    Result) then
    Result := '';
end;

procedure TTyProgramTypes.AddProperties(var AList: TTyPublishedProperties;
  AInfo: TDBGPtr);
var
  At, Count, Procs, Size: QWord;
  Known: TTyPublishedProperty;
  Found: TTyPublishedProperty;
  Index: Integer;
  IsKnown: Boolean;
  Numbers: QWord;
begin
  Size := FProcess.PointerSize;
  At := AInfo + 2 + QWord(Length(Name_(AInfo + 1))) + 2 * Size + 2;
  At := At + 1 + QWord(Length(Name_(At)));
  if not TryNumber(At, 2, Count) or (Count > MostProperties) then
    Exit;
  Inc(At, 2);
  for Index := 1 to Count do
  begin
    Found := Default(TTyPublishedProperty);
    if not TryNumber(At + 4 * Size + 10, 1, Procs) then
      Exit;
    Found.Name := Name_(At + 4 * Size + 11);
    if Found.Name = '' then
      Exit;
    Found.TypeAddress := Pointer_(Pointer_(At));
    Found.Place := Pointer_(At + Size);
    Found.Access := TTyPropertyAccess(Procs and 3);
    Found.WritePlace := Pointer_(At + 2 * Size);
    Found.Writes := TTyPropertyAccess(Procs shr 2 and 3);
    Found.HasIndex := Procs and 64 <> 0;
    TryNumber(At + 4 * Size, 4, Numbers);
    Found.Index := Integer(Numbers);
    TryNumber(Found.TypeAddress, 1, Numbers);
    Found.TypeKind := TTypeKind(Numbers);
    Found.TypeName := Name_(Found.TypeAddress + 1);
    IsKnown := False;
    for Known in AList do
      IsKnown := IsKnown or SameText(Known.Name, Found.Name);
    if not IsKnown then
      AList := Concat(AList, [Found]);
    At := At + 4 * Size + 12 + QWord(Length(Found.Name));
  end;
end;

function TTyProgramTypes.PropertiesOf(
  AInstance: TDBGPtr): TTyPublishedProperties;
var
  Depth: Integer;
  Info: TDBGPtr;
begin
  Result := nil;
  Info := TypeOfInstance(AInstance);
  Depth := 0;
  while (Info <> 0) and (Depth < DeepestClass) do
  begin
    AddProperties(Result, Info);
    Info := ParentType(Info);
    Inc(Depth);
  end;
end;

function TTyProgramTypes.EntryOf(AInstance: TDBGPtr;
  const AProperty: TTyPublishedProperty): TDBGPtr;
begin
  Result := AProperty.Place;
  if AProperty.Access = tpaVirtual then
    Result := Pointer_(Pointer_(AInstance) + AProperty.Place);
end;

function TTyProgramTypes.WriteEntryOf(AInstance: TDBGPtr;
  const AProperty: TTyPublishedProperty): TDBGPtr;
begin
  Result := AProperty.WritePlace;
  if AProperty.Writes = tpaVirtual then
    Result := Pointer_(Pointer_(AInstance) + AProperty.WritePlace);
end;

function TypeDataOf(AType: TDBGPtr; const AName: string): TDBGPtr;
begin
  Result := AType + 2 + TDBGPtr(Length(AName));
end;

function TTyProgramTypes.FloatKind(
  const AProperty: TTyPublishedProperty): TFloatType;
var
  Number: QWord;
begin
  Result := ftExtended;
  if TryNumber(TypeDataOf(AProperty.TypeAddress, AProperty.TypeName), 1,
    Number) and (Number <= Ord(High(TFloatType))) then
    Result := TFloatType(Number);
end;

function TTyProgramTypes.SizeOfType(
  const AProperty: TTyPublishedProperty): Integer;
var
  Number: QWord;
begin
  Result := 0;
  TryNumber(TypeDataOf(AProperty.TypeAddress, AProperty.TypeName), 1,
    Number);
  case AProperty.TypeKind of
    tkInteger, tkChar, tkEnumeration, tkBool, tkWChar:
      if Number <= Ord(High(TOrdType)) then
        Result := OrdinalWidths[TOrdType(Number)].Size;
    tkInt64, tkQWord:
      Result := 8;
    tkSet:
      begin
        TryNumber(TypeDataOf(AProperty.TypeAddress, AProperty.TypeName) + 1,
          FProcess.PointerSize, Number);
        if Number <= 8 then
          Result := Number;
      end;
    tkFloat:
      if Number <= Ord(High(TFloatType)) then
        case TFloatType(Number) of
          ftSingle: Result := 4;
          ftDouble, ftComp, ftCurr: Result := 8;
        end;
    tkClass, tkInterface, tkInterfaceRaw, tkPointer, tkClassRef, tkAString,
    tkUString, tkWString, tkProcVar, tkMethod, tkDynArray:
      Result := FProcess.PointerSize;
  end;
end;

function TTyProgramTypes.OrdinalOf(AData: TDBGPtr; ANumber: QWord): Int64;
var
  Kind: QWord;
  Width: TTyOrdinalWidth;
begin
  Result := Int64(ANumber);
  if not TryNumber(AData, 1, Kind) or (Kind > Ord(High(TOrdType))) then
    Exit;
  Width := OrdinalWidths[TOrdType(Kind)];
  case Width.Size of
    1: Result := Byte(ANumber);
    2: Result := Word(ANumber);
    4: Result := LongWord(ANumber);
  end;
  if Width.IsSigned then
    case Width.Size of
      1: Result := ShortInt(Byte(ANumber));
      2: Result := SmallInt(Word(ANumber));
      4: Result := LongInt(LongWord(ANumber));
    end;
end;

function TTyProgramTypes.ElementName(AType: TDBGPtr;
  AOrdinal: Int64): string;
var
  At, Data, Lowest: QWord;
  Kind: QWord;
  Step: Int64;
begin
  Result := IntToStr(AOrdinal);
  if not TryNumber(AType, 1, Kind) then
    Exit;
  Data := AType + 2 + QWord(Length(Name_(AType + 1)));
  case TTypeKind(Kind) of
    tkChar:
      Exit(QuotedText(Chr(Byte(AOrdinal))));
    tkBool:
      Exit(BoolToStr(AOrdinal <> 0, True));
    tkEnumeration:
      ;
  else
    Exit;
  end;
  if not TryNumber(Data + 1, 4, Lowest) then
    Exit;
  Step := AOrdinal - LongInt(LongWord(Lowest));
  if (Step < 0) or (Step > LargestName) then
    Exit;
  At := Data + 9 + QWord(FProcess.PointerSize);
  while Step > 0 do
  begin
    At := At + 1 + QWord(Length(Name_(At)));
    Dec(Step);
  end;
  if IsValidIdent(Name_(At)) then
    Result := Name_(At);
end;

function TTyProgramTypes.SetText(AData: TDBGPtr; ANumber: QWord): string;
var
  Element: TDBGPtr;
  Index: Integer;
begin
  Element := Pointer_(Pointer_(AData + 1 +
    TDBGPtr(FProcess.PointerSize)));
  Result := '';
  for Index := 0 to MostSetElements - 1 do
    if ANumber and (QWord(1) shl Index) <> 0 then
    begin
      if Result <> '' then
        Result := Result + ', ';
      Result := Result + ElementName(Element, Index);
    end;
  Result := '[' + Result + ']';
end;

function TTyProgramTypes.OrdinalText(const AProperty: TTyPublishedProperty;
  ANumber: QWord): string;
var
  Data: TDBGPtr;
begin
  Data := TypeDataOf(AProperty.TypeAddress, AProperty.TypeName);
  case AProperty.TypeKind of
    tkInteger:
      Result := IntToStr(OrdinalOf(Data, ANumber));
    tkInt64:
      Result := IntToStr(Int64(ANumber));
    tkQWord:
      Result := IntToStr(ANumber);
    tkBool:
      Result := BoolToStr(OrdinalOf(Data, ANumber) <> 0, True);
    tkChar:
      Result := QuotedText(Chr(Byte(ANumber)));
    tkWChar:
      Result := QuotedText(UTF8Encode(UnicodeString(WideChar(
        Word(ANumber)))));
    tkEnumeration:
      Result := ElementName(AProperty.TypeAddress,
        OrdinalOf(Data, ANumber));
    tkSet:
      Result := SetText(Data, ANumber);
  else
    if ANumber = 0 then
      Result := 'nil'
    else
      Result := '$' + IntToHex(ANumber, FProcess.PointerSize * 2);
  end;
end;

function TTyProgramTypes.TryElement(AType: TDBGPtr; const AName: string;
  out AOrdinal: Integer): Boolean;
var
  Data, Highest, Kind, Lowest: QWord;
begin
  AOrdinal := 0;
  Result := False;
  if not TryNumber(AType, 1, Kind) then
    Exit;
  if TTypeKind(Kind) = tkBool then
  begin
    AOrdinal := Ord(SameText(AName, 'True'));
    Exit((AOrdinal = 1) or SameText(AName, 'False'));
  end;
  if TTypeKind(Kind) <> tkEnumeration then
    Exit;
  Data := TypeDataOf(AType, Name_(AType + 1));
  if not TryNumber(Data + 1, 4, Lowest) or
    not TryNumber(Data + 5, 4, Highest) then
    Exit;
  AOrdinal := LongInt(LongWord(Lowest));
  while (AOrdinal <= LongInt(LongWord(Highest))) and
    (AOrdinal <= LongInt(LongWord(Lowest)) + LargestName) do
  begin
    if SameText(ElementName(AType, AOrdinal), AName) then
      Exit(True);
    Inc(AOrdinal);
  end;
end;

function TTyProgramTypes.TryOrdinal(const AProperty: TTyPublishedProperty;
  const AText: string; out ANumber: QWord): Boolean;
var
  Bits, Element: Integer;
  Kind: QWord;
  Signed: Int64;
  Text, Word_: string;
  Wide: UnicodeString;
  Width: TTyOrdinalWidth;
begin
  ANumber := 0;
  Text := Trim(AText);
  case AProperty.TypeKind of
    tkInteger, tkInt64:
      begin
        Result := TryStrToInt64(Text, Signed);
        ANumber := QWord(Signed);
        if not Result or (AProperty.TypeKind = tkInt64) then
          Exit;
        Kind := 0;
        if not TryNumber(TypeDataOf(AProperty.TypeAddress,
          AProperty.TypeName), 1, Kind) or
          (Kind > Ord(High(TOrdType))) then
          Exit(False);
        Width := OrdinalWidths[TOrdType(Kind)];
        Bits := Width.Size * 8;
        if Width.IsSigned then
          Result := (Bits = 64) or (Signed >= -(Int64(1) shl (Bits - 1)))
            and (Signed < Int64(1) shl (Bits - 1))
        else
          Result := (Signed >= 0) and ((Bits = 64) or
            (Signed < Int64(1) shl Bits));
      end;
    tkQWord:
      Result := TryStrToQWord(Text, ANumber);
    tkBool, tkEnumeration:
      begin
        Result := TryElement(AProperty.TypeAddress, Text, Element);
        ANumber := QWord(Int64(Element));
      end;
    tkChar, tkWChar:
      begin
        if (Length(Text) > 1) and (Text[1] = '#') then
          Text := '''''' + Text;
        Wide := UTF8Decode(TypedText(Text));
        Result := (Length(Wide) = 1) and ((AProperty.TypeKind = tkWChar) or
          (Ord(Wide[1]) < 128));
        if Result then
          ANumber := Ord(Wide[1]);
      end;
    tkSet:
      begin
        Result := (Length(Text) > 1) and (Text[1] = '[') and
          (Text[Length(Text)] = ']');
        if not Result then
          Exit;
        for Word_ in Copy(Text, 2, Length(Text) - 2).Split([','],
          TStringSplitOptions.ExcludeEmpty) do
        begin
          if Trim(Word_) = '' then
            Continue;
          if not TryElement(Pointer_(Pointer_(TypeDataOf(
            AProperty.TypeAddress, AProperty.TypeName) + 1 +
            TDBGPtr(FProcess.PointerSize))), Trim(Word_), Element) or
            (Element < 0) or (Element >= MostSetElements) then
            Exit(False);
          ANumber := ANumber or (QWord(1) shl Element);
        end;
      end;
  else
    Result := False;
  end;
end;

function TTyProgramTypes.InstanceOfInterface(
  AInterface: TDBGPtr): TDBGPtr;
var
  Bytes: array[0..7] of Byte;
  Code: TDBGPtr;
  Offset: LongInt;
begin
  Result := 0;
  Code := Pointer_(Pointer_(AInterface));
  if (Code = 0) or not FProcess.ReadData(Code, SizeOf(Bytes), Bytes) then
    Exit;
  Offset := 0;
  if FProcess.Mode = dm64 then
  begin
    if (Bytes[0] <> $48) or (Bytes[2] <> $E9) then
      Exit;
    if Bytes[1] = $83 then
      Offset := ShortInt(Bytes[3])
    else if Bytes[1] = $81 then
      Move(Bytes[3], Offset, SizeOf(Offset))
    else
      Exit;
  end
  else if (Bytes[0] in [$81, $83]) and (Bytes[1] = $6C) and
    (Bytes[2] = $24) and (Bytes[3] = 4) then
  begin
    if Bytes[0] = $83 then
      Offset := ShortInt(Bytes[4])
    else
      Move(Bytes[4], Offset, SizeOf(Offset));
  end
  else
    Exit;
  if (Offset <= 0) or (ClassNameOf(AInterface - TDBGPtr(Offset)) = '') then
    Exit;
  Result := AInterface - TDBGPtr(Offset);
end;

end.
