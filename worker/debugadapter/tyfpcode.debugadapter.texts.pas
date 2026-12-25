unit tyfpcode.debugadapter.texts;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DbgIntfBaseTypes, FpDbgClasses, FpDbgInfo, FpDbgUtil,
  FPDbgController, FpDbgDwarf, FpDbgDwarfDataClasses, FpdMemoryTools,
  tyfpcode.debugadapter.calls;

type
  TTyTextKind = (ttkNone, ttkAnsi, ttkUnicode, ttkWide, ttkShort,
    ttkCharacters);

  TTyTextPlace = record
    Kind: TTyTextKind;
    Address: TDBGPtr;
    CodePage: Word;
    Room: Integer;
    RoomIsKnown: Boolean;
    IsBorrowed: Boolean;
  end;

  TTyProgramTexts = class
  private
    FArena: TDBGPtr;
    FArenaLeft: Integer;
    FCalls: TTyProgramCalls;
    FCodePage: Word;
    FController: TDbgController;
    FScratch: TDBGPtr;
    FStopped: TDbgThread;
    function CompilerIsKnown(out AReason: string): Boolean;
    function DefaultCodePage: Word;
    function CodePageIn(const APlace: TTyTextPlace): Word;
    function PointerIn(AAddress: TDBGPtr): TDBGPtr;
    function Reserve(ASize: Integer; out AAddress: TDBGPtr): Boolean;
    function InCodePage(const AText: string; ACodePage: Word;
      out ABytes: RawByteString; out AReason: string): Boolean;
    function WriteRoom(const APlace: TTyTextPlace; const AText: string;
      out AReason: string): Boolean;
  public
    constructor Create(AController: TDbgController;
      ACalls: TTyProgramCalls);
    procedure Use(AStopped: TDbgThread);
    function AsUtf8(const AText: string; AIsCut: Boolean;
      ACodePage: Word = 0): string;
    function PageOfText(AText: TDBGPtr): Word;
    function PlaceOf(AValue: TFpValue): TTyTextPlace;
    function TryPlaceText(AKind: TTyTextKind; ACodePage: Word;
      const AText: string; out AAddress: TDBGPtr;
      out AReason: string): Boolean;
    function TryWrite(const APlace: TTyTextPlace; const AText: string;
      out AReason: string): Boolean;
    function TryPlaceCode(const ABytes: array of Byte;
      out AAddress: TDBGPtr): Boolean;
    function TryScratch(out AAddress: TDBGPtr): Boolean;
  end;

const
  Utf8Page = 65001;
  Utf16Page = 1200;

implementation

{$IFDEF WINDOWS}
uses
  Windows;
{$ENDIF}

resourcestring
  TextNoRoomFormat = 'the text takes %d bytes, and there is room for %d.';
  TextRoomUnknownFormat = 'the text takes %d bytes. The debug information ' +
    'does not say how many fit, and only the present %d are safe.';
  TextNoCharacterFormat = 'the code page %d of this string lacks a ' +
    'character of the text.';
  TextNotPlaced = 'the program has no room for the text.';
  TextCompilerFormat = 'texts of a program built with %s cannot be ' +
    'changed.';
  TextNotWritten = 'the value could not be written.';

const
  ArenaSize = 65536;
  ScratchSize = 256;
  NearestSteps = 8192;
  ConstantText = -1;
  LongestShort = 255;
  AssignRoutines: array[ttkAnsi..ttkWide] of string =
    ('FPC_ANSISTR_ASSIGN', 'FPC_UNICODESTR_ASSIGN', 'FPC_WIDESTR_ASSIGN');
  CodePageVariable = 'U_$SYSTEM_$$_DEFAULTSYSTEMCODEPAGE';
  CompilerName = 'free pascal ';

type
  TTyNamedType = class(TFpSymbolDwarf);

constructor TTyProgramTexts.Create(AController: TDbgController;
  ACalls: TTyProgramCalls);
begin
  inherited Create;
  FController := AController;
  FCalls := ACalls;
end;

procedure TTyProgramTexts.Use(AStopped: TDbgThread);
begin
  FStopped := AStopped;
end;

function TTyProgramTexts.PointerIn(AAddress: TDBGPtr): TDBGPtr;
begin
  Result := 0;
  if not FController.CurrentProcess.ReadData(AAddress,
    FController.CurrentProcess.PointerSize, Result) then
    Result := 0;
end;

function TTyProgramTexts.CompilerIsKnown(out AReason: string): Boolean;
var
  Info: TFpDwarfInfo;
  Producer: string;
  Start: Integer;
begin
  Producer := '';
  if FController.CurrentProcess.DbgInfo is TFpDwarfInfo then
  begin
    Info := TFpDwarfInfo(FController.CurrentProcess.DbgInfo);
    if Info.CompilationUnitsCount > 0 then
      Producer := Info.CompilationUnits[0].Producer;
  end;
  Start := Pos(CompilerName, LowerCase(Producer));
  Result := False;
  if Start > 0 then
    case Copy(Producer, Start + Length(CompilerName), 3) of
      '3.0', '3.2': Result := True;
    end;
  AReason := '';
  if not Result then
    AReason := Format(TextCompilerFormat, [Producer]);
end;

function TTyProgramTexts.DefaultCodePage: Word;
var
  Address: TDBGPtr;
begin
  if FCodePage <> 0 then
    Exit(FCodePage);
  FCodePage := Utf8Page;
  Address := FCalls.AddressOf(CodePageVariable);
  if (Address = 0) or not FController.CurrentProcess.ReadData(Address,
    SizeOf(Result), Result) or (Result = 0) then
    Exit(FCodePage);
  FCodePage := Result;
end;

function IsUtf8(const AText: string; AIsCut: Boolean): Boolean;
var
  Index, Rest: Integer;
begin
  Index := 1;
  while Index <= Length(AText) do
  begin
    case Byte(AText[Index]) of
      0..$7F: Rest := 0;
      $C2..$DF: Rest := 1;
      $E0..$EF: Rest := 2;
      $F0..$F4: Rest := 3;
    else
      Exit(False);
    end;
    Inc(Index);
    while (Rest > 0) and (Index <= Length(AText)) do
    begin
      if Byte(AText[Index]) and $C0 <> $80 then
        Exit(False);
      Inc(Index);
      Dec(Rest);
    end;
    if (Rest > 0) and not AIsCut then
      Exit(False);
  end;
  Result := True;
end;

function TTyProgramTexts.AsUtf8(const AText: string;
  AIsCut: Boolean; ACodePage: Word): string;
var
  Page: Word;
  Wide: UnicodeString;
begin
  if IsUtf8(AText, AIsCut) then
    Exit(AText);
  Page := ACodePage;
  if Page = 0 then
    Page := StringCodePage(AText);
  if (Page = 0) or (Page = $FFFF) or (Page = Utf8Page) then
    Page := DefaultCodePage;
  Wide := '';
  WideStringManager.Ansi2UnicodeMoveProc(PChar(AText), Page, Wide,
    Length(AText));
  Result := UTF8Encode(Wide);
end;

function TTyProgramTexts.PageOfText(AText: TDBGPtr): Word;
var
  Head: Integer;
begin
  Head := 4 + 2 * FController.CurrentProcess.PointerSize;
  if FController.CurrentProcess.Mode = dm64 then
    Head := 8 + 2 * FController.CurrentProcess.PointerSize;
  Result := 0;
  if (AText = 0) or not FController.CurrentProcess.ReadData(AText -
    TDBGPtr(Head), SizeOf(Result), Result) then
    Result := 0;
end;

function TTyProgramTexts.CodePageIn(const APlace: TTyTextPlace): Word;
var
  Text: TDBGPtr;
begin
  Result := APlace.CodePage;
  if APlace.Kind = ttkAnsi then
  begin
    Text := PointerIn(APlace.Address);
    if Text <> 0 then
      Result := PageOfText(Text);
  end;
  if (Result = 0) or (Result = $FFFF) then
    Result := DefaultCodePage;
end;

function TTyProgramTexts.PlaceOf(AValue: TFpValue): TTyTextPlace;
var
  Length_: Byte;
  Size: TFpDbgValueSize;
  Step: TFpSymbol;
begin
  Result := Default(TTyTextPlace);
  if not IsTargetAddr(AValue.Address) or (AValue.TypeInfo = nil) then
    Exit;
  Result.Address := AValue.Address.Address;
  if not AValue.GetSize(Size) then
    Size := Default(TFpDbgValueSize);
  if AValue.Kind = skArray then
  begin
    if (AValue.TypeInfo.TypeInfo <> nil) and
      (AValue.TypeInfo.TypeInfo.Kind = skChar) and (Size.Size > 0) and
      (Size.Size = AValue.MemberCount) then
    begin
      Result.Kind := ttkCharacters;
      Result.Room := Size.Size;
      Result.RoomIsKnown := True;
    end;
    Exit;
  end;
  if not (AValue.Kind in [skString, skAnsiString, skWideString, skPointer])
    then
    Exit;
  Step := AValue.TypeInfo;
  while (Step is TFpSymbolDwarf) and (Result.Kind = ttkNone) do
  begin
    case UpperCase(Step.Name) of
      'UTF8STRING': Result.CodePage := Utf8Page;
      'ANSISTRING', 'RAWBYTESTRING': Result.Kind := ttkAnsi;
      'UNICODESTRING': Result.Kind := ttkUnicode;
      'WIDESTRING': Result.Kind := ttkWide;
      'SHORTSTRING': Result.Kind := ttkShort;
    end;
    if Step is TFpSymbolDwarfTypePointer then
      Break;
    Step := TTyNamedType(Step).NestedTypeInfo;
  end;
  if (Result.Kind = ttkNone) and (AValue.Kind = skPointer) then
    case TextBehindPointer(AValue.TypeInfo) of
      tcrAnsiText: Result.Kind := ttkAnsi;
      tcrUnicodeText: Result.Kind := ttkUnicode;
      tcrWideText: Result.Kind := ttkWide;
    end;
  if (Result.Kind = ttkNone) and (AValue.Kind = skString) and
    (Size.Size <> FController.CurrentProcess.PointerSize) then
    Result.Kind := ttkShort;
  Result.IsBorrowed := Assigned(AValue.DbgSymbol) and
    (sfParameter in AValue.DbgSymbol.Flags);
  if Result.IsBorrowed and (Result.Kind = ttkWide) then
    Result.Kind := ttkNone;
  if Result.Kind <> ttkShort then
    Exit;
  Result.RoomIsKnown := True;
  if Size.Size > 1 then
    Result.Room := Size.Size - 1
  else if SameText(AValue.TypeInfo.Name, 'ShortString') then
    Result.Room := LongestShort
  else
  begin
    Length_ := 0;
    FController.CurrentProcess.ReadData(Result.Address, 1, Length_);
    Result.Room := Length_;
    Result.RoomIsKnown := False;
  end;
end;

{$IFDEF WINDOWS}
function VirtualAllocEx(AProcess: THandle; APlace: Pointer; ASize: PtrUInt;
  AKind, AProtection: DWORD): Pointer; stdcall; external 'kernel32.dll';

function Allocate(AProcess: TDbgProcess; ASize: Integer;
  ANear: TDBGPtr): TDBGPtr;
var
  Place: TDBGPtr;
  Step: Integer;
begin
  if ANear = 0 then
    Exit(TDBGPtr(PtrUInt(VirtualAllocEx(AProcess.Handle, nil, ASize,
      MEM_COMMIT or MEM_RESERVE, PAGE_READWRITE))));
  Result := 0;
  Place := ANear and not TDBGPtr(ArenaSize - 1);
  for Step := 1 to NearestSteps do
  begin
    if Place <= ArenaSize then
      Exit;
    Dec(Place, ArenaSize);
    Result := TDBGPtr(PtrUInt(VirtualAllocEx(AProcess.Handle,
      Pointer(PtrUInt(Place)), ASize, MEM_COMMIT or MEM_RESERVE,
      PAGE_EXECUTE_READWRITE)));
    if Result <> 0 then
      Exit;
  end;
end;
{$ELSE}
function Allocate(AProcess: TDbgProcess; ASize: Integer;
  ANear: TDBGPtr): TDBGPtr;
begin
  Result := 0;
end;
{$ENDIF}

function TTyProgramTexts.Reserve(ASize: Integer;
  out AAddress: TDBGPtr): Boolean;
begin
  ASize := (ASize + 15) and not 15;
  if ASize > ArenaSize then
  begin
    AAddress := Allocate(FController.CurrentProcess, ASize, 0);
    Exit(AAddress <> 0);
  end;
  if ASize > FArenaLeft then
  begin
    FArena := Allocate(FController.CurrentProcess, ArenaSize, 0);
    FArenaLeft := 0;
    if FArena <> 0 then
      FArenaLeft := ArenaSize;
  end;
  AAddress := FArena;
  Result := ASize <= FArenaLeft;
  if not Result then
    Exit;
  Inc(FArena, ASize);
  Dec(FArenaLeft, ASize);
end;

function TTyProgramTexts.TryPlaceCode(const ABytes: array of Byte;
  out AAddress: TDBGPtr): Boolean;
begin
  AAddress := Allocate(FController.CurrentProcess, Length(ABytes),
    FStopped.GetInstructionPointerRegisterValue);
  Result := (AAddress <> 0) and FController.CurrentProcess.WriteData(
    AAddress, Length(ABytes), ABytes[0]);
end;

function TTyProgramTexts.TryScratch(out AAddress: TDBGPtr): Boolean;
var
  Nothing: array[0..ScratchSize - 1] of Byte;
begin
  FillChar(Nothing, SizeOf(Nothing), 0);
  if FScratch = 0 then
    Reserve(ScratchSize, FScratch);
  AAddress := FScratch;
  Result := (AAddress <> 0) and FController.CurrentProcess.WriteData(
    AAddress, SizeOf(Nothing), Nothing);
end;

function TTyProgramTexts.InCodePage(const AText: string; ACodePage: Word;
  out ABytes: RawByteString; out AReason: string): Boolean;
var
  Back, Wide: UnicodeString;
begin
  AReason := '';
  ABytes := AText;
  if ACodePage = Utf8Page then
    Exit(True);
  Wide := UTF8Decode(AText);
  if Wide = '' then
    Exit(True);
  WideStringManager.Unicode2AnsiMoveProc(PUnicodeChar(Wide), ABytes,
    ACodePage, Length(Wide));
  Back := '';
  WideStringManager.Ansi2UnicodeMoveProc(PChar(ABytes), ACodePage, Back,
    Length(ABytes));
  Result := Back = Wide;
  if not Result then
    AReason := Format(TextNoCharacterFormat, [ACodePage]);
end;

function TTyProgramTexts.TryPlaceText(AKind: TTyTextKind; ACodePage: Word;
  const AText: string; out AAddress: TDBGPtr;
  out AReason: string): Boolean;
var
  Block, Bytes: RawByteString;
  Element, Page: Word;
  Head, Size: Integer;
  Number: Int64;
  Wide: UnicodeString;
begin
  AAddress := 0;
  AReason := '';
  if AText = '' then
    Exit(True);
  Result := CompilerIsKnown(AReason);
  if not Result then
    Exit;
  Element := 1;
  Page := ACodePage;
  if AKind = ttkAnsi then
  begin
    if Page = 0 then
      Page := DefaultCodePage;
    if not InCodePage(AText, Page, Bytes, AReason) then
      Exit(False);
  end
  else
  begin
    Element := 2;
    Page := Utf16Page;
    Wide := UTF8Decode(AText);
    SetLength(Bytes, Length(Wide) * 2);
    Move(Wide[1], Bytes[1], Length(Bytes));
  end;
  Size := FController.CurrentProcess.PointerSize;
  Head := 4 + 2 * Size;
  if Size = 8 then
    Head := 8 + 2 * Size;
  SetLength(Block, Head + Length(Bytes) + 2);
  FillChar(Block[1], Length(Block), 0);
  Move(Page, Block[1], SizeOf(Page));
  Move(Element, Block[3], SizeOf(Element));
  Number := ConstantText;
  Move(Number, Block[Head - 2 * Size + 1], Size);
  Number := Length(Bytes) div Element;
  if AKind = ttkWide then
  begin
    Number := Length(Bytes);
    Move(Number, Block[Head - 4 + 1], 4);
  end
  else
    Move(Number, Block[Head - Size + 1], Size);
  Move(Bytes[1], Block[Head + 1], Length(Bytes));
  Result := Reserve(Length(Block), AAddress) and
    FController.CurrentProcess.WriteData(AAddress, Length(Block), Block[1]);
  if Result then
    Inc(AAddress, Head)
  else
    AReason := TextNotPlaced;
end;

function TTyProgramTexts.WriteRoom(const APlace: TTyTextPlace;
  const AText: string; out AReason: string): Boolean;
var
  Block, Bytes: RawByteString;
begin
  Result := InCodePage(AText, DefaultCodePage, Bytes, AReason);
  if not Result then
    Exit;
  if Length(Bytes) > APlace.Room then
  begin
    AReason := Format(TextRoomUnknownFormat, [Length(Bytes), APlace.Room]);
    if APlace.RoomIsKnown then
      AReason := Format(TextNoRoomFormat, [Length(Bytes), APlace.Room]);
    Exit(False);
  end;
  Block := Bytes;
  if APlace.Kind = ttkShort then
    Block := Chr(Length(Bytes)) + Bytes
  else
  begin
    Block := Bytes + StringOfChar(#0, APlace.Room - Length(Bytes));
  end;
  Result := FController.CurrentProcess.WriteData(APlace.Address,
    Length(Block), Block[1]);
  if not Result then
    AReason := TextNotWritten;
end;

function TTyProgramTexts.TryWrite(const APlace: TTyTextPlace;
  const AText: string; out AReason: string): Boolean;
var
  Answer: TTyCallAnswer;
  Text: TDBGPtr;
begin
  if APlace.Kind in [ttkShort, ttkCharacters] then
    Exit(WriteRoom(APlace, AText, AReason));
  Result := TryPlaceText(APlace.Kind, CodePageIn(APlace), AText, Text,
    AReason);
  if not Result then
    Exit;
  if APlace.IsBorrowed then
  begin
    Result := FController.CurrentProcess.WriteData(APlace.Address,
      FController.CurrentProcess.PointerSize, Text);
    if not Result then
      AReason := TextNotWritten;
    Exit;
  end;
  FCalls.Use(FStopped, nil);
  Answer := FCalls.Read(FCalls.AddressOf(AssignRoutines[APlace.Kind]),
    [APlace.Address, Text], tcrNumber);
  if Answer.Outcome = tcoDone then
    Exit(True);
  Result := (Answer.Outcome in [tcoNotHere, tcoRefused]) and
    (APlace.Kind <> ttkWide) and FController.CurrentProcess.WriteData(
    APlace.Address, FController.CurrentProcess.PointerSize, Text);
  if not Result then
    AReason := CallOutcomeText(Answer.Outcome);
end;

end.
