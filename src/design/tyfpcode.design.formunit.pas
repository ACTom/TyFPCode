unit tyfpcode.design.formunit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyUnitTokenKind = (utkIdentifier, utkNumber, utkString, utkSymbol);

  TTyUnitToken = record
    Kind: TTyUnitTokenKind;
    Start: Integer;
    Length: Integer;
  end;

  TTyUnitTokens = array of TTyUnitToken;

  TTyClassPlace = record
    NameIndex: Integer;
    HeaderEnd: Integer;
    AncestorIndex: Integer;
    EndIndex: Integer;
  end;

  TTyFieldPlace = record
    First: Integer;
    NameIndex: Integer;
    NameCount: Integer;
    Last: Integer;
  end;

  TTyMethodPlace = record
    First: Integer;
    NameIndex: Integer;
    Semicolon: Integer;
    Last: Integer;
  end;

  TTyBodyPlace = record
    First: Integer;
    ClassIndex: Integer;
    NameIndex: Integer;
    BeginIndex: Integer;
    EndIndex: Integer;
    Last: Integer;
    HasDeclarations: Boolean;
  end;

  TTyFieldPlaces = array of TTyFieldPlace;
  TTyMethodPlaces = array of TTyMethodPlace;
  TTyBodyPlaces = array of TTyBodyPlace;

  TTyCreatedForm = record
    Name: string;
    ClassText: string;
  end;

  TTyCreatedForms = array of TTyCreatedForm;

  TTyFormUnit = class
  private
    FLineEnd: UnicodeString;
    FProblem: string;
    FText: UnicodeString;
    FTokens: TTyUnitTokens;
    procedure Scan;
    procedure Replace(AStart, ALength: Integer; const AText: UnicodeString);
    function Is_(AIndex: Integer; const AWord: string): Boolean;
    function OneOf(AIndex: Integer; const AWords: array of string): Boolean;
    function Word_(AIndex: Integer): string;
    function TokenEnd(AIndex: Integer): Integer;
    function LineStart(AOffset: Integer): Integer;
    function LineStop(AOffset: Integer): Integer;
    function NextLine(AOffset: Integer): Integer;
    function IndentOf(AOffset: Integer): UnicodeString;
    function OnOneLine(AFrom, ATo: Integer): Boolean;
    function SkipTo(AIndex: Integer; const AWord: string): Integer;
    function SkipBlock(AIndex: Integer): Integer;
    function SkipTypeBody(AIndex: Integer): Integer;
    function OpensTypeBody(AIndex: Integer): Boolean;
    function SkipHeading(AIndex: Integer; out AHasBody: Boolean): Integer;
    function SkipRoutine(AIndex: Integer; out ABody: TTyBodyPlace): Integer;
    function FindClass(const AClass: string; out APlace: TTyClassPlace): Boolean;
    function SectionEnd(const AClass: TTyClassPlace; AFrom: Integer): Integer;
    function IsPublishedSection(AIndex: Integer): Boolean;
    procedure ReadSection(AFrom, ATo: Integer; var AFields: TTyFieldPlaces;
      var AMethods: TTyMethodPlaces);
    procedure ReadDesignerSection(const AClass: TTyClassPlace;
      out AFields: TTyFieldPlaces; out AMethods: TTyMethodPlaces);
    procedure ReadPublished(const AClass: TTyClassPlace;
      out AFields: TTyFieldPlaces; out AMethods: TTyMethodPlaces);
    function Bodies: TTyBodyPlaces;
    function FindBody(const AClass, AName: string;
      out ABody: TTyBodyPlace): Boolean;
    function SectionIndex(const AWord: string): Integer;
    function UsesAfter(ASection: Integer): Integer;
    function UsesUnit(AUses: Integer; const AUnit: string): Boolean;
    procedure AppendUsedUnit(AUses: Integer; const AUnit: string);
    function CreatedForm(AIndex: Integer; out AClass,
      AName: Integer): Boolean;
    function ApplicationValue(const AName: string; out AFirst,
      AStop: Integer): Boolean;
    function UnitNameAt(var AIndex: Integer): string;
    procedure TakeOut(AFirst, AStop: Integer);
    function RemoveUsedUnit(AUses: Integer; const AUnit: string): Boolean;
    procedure InsertMember(const AClass: TTyClassPlace; AAfter: Integer;
      const ALine: string);
    procedure RemoveLines(AFrom, ATo: Integer);
    function HasVariableOfType(const AName, AType: string): Boolean;
    procedure RenameOwn(const AClass, AOld, ANew: string);
    procedure RenameAll(const AOld, ANew: string);
    function Fail(const AText: string): Boolean;
  public
    constructor Create(const AText: UnicodeString);
    function AncestorOf(const AClass: string): string;
    function UnitHeading: string;
    function SetUnitHeading(const AName: string): Boolean;
    function UsedUnits: TStringArray;
    function FieldNames(const AClass: string): TStringArray;
    function AddField(const AClass, AName, AType: string): Boolean;
    function RemoveField(const AClass, AName: string): Boolean;
    function RenameField(const AClass, AOld, ANew: string): Boolean;
    function AddMethod(const AClass, AName, ASignature: string): Boolean;
    function FindMethod(const AClass, AName: string; out ALine,
      AColumn: Integer): Boolean;
    function FittingMethods(const AClass, ASignature: string): TStringArray;
    function RemoveEmptyMethod(const AClass, AName: string): Boolean;
    function RenameMethod(const AClass, AOld, ANew: string): Boolean;
    function AddUnit(const AUnit: string): Boolean;
    function AddProgramUnit(const AUnit: string): Boolean;
    function AddCreateForm(const AClass, AName: string): Boolean;
    function RenameCreatedForm(const AOld, ANew: string): Boolean;
    function RemoveProgramUnit(const AUnit: string): Boolean;
    function RemoveCreateForm(const AName: string): Boolean;
    function LinkResources: Boolean;
    function CreatedForms: TTyCreatedForms;
    function SetCreatedForms(const AForms: TTyCreatedForms): Boolean;
    function SetApplicationValue(const AName, AValue: string): Boolean;
    function UnitTitle: string;
    function RenameForm(const AOld, ANew: string): Boolean;
    property Problem: string read FProblem;
    property Text: UnicodeString read FText;
  end;

function EventParameters(const ASignature: string): string;

implementation

const
  UsesColumns = 80;

  RoutineWords: array[0..4] of string = ('procedure', 'function',
    'constructor', 'destructor', 'operator');
  VisibilityWords: array[0..4] of string = ('private', 'protected', 'public',
    'published', 'strict');
  DirectiveWords: array[0..25] of string = ('abstract', 'alias', 'assembler',
    'cdecl', 'cppdecl', 'deprecated', 'dispid', 'dynamic', 'experimental',
    'export', 'final', 'inline', 'interrupt', 'message', 'noreturn',
    'nostackframe', 'overload', 'override', 'pascal', 'platform', 'register',
    'reintroduce', 'safecall', 'static', 'stdcall', 'virtual');
  UnitEndWords: array[0..2] of string = ('initialization', 'finalization',
    'begin');

procedure Append(var AList: TStringArray; const AText: string);
begin
  SetLength(AList, Length(AList) + 1);
  AList[High(AList)] := AText;
end;

function IsWordStart(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or (AChar = '_') or (AChar = '&') or
    (AChar > #127);
end;

function IsWordPart(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= '0') and (AChar <= '9')) or (AChar = '_') or (AChar > #127);
end;

function IsSpace(AChar: WideChar): Boolean;
begin
  Result := AChar <= ' ';
end;

type
  TTyParameter = record
    Modifier: string;
    Name: string;
    TypeText: string;
  end;

  TTyParameters = array of TTyParameter;

function WrittenType(const AType: string): string;
begin
  Result := Trim(AType);
  if SameText(Result, 'LongInt') then
    Result := 'Integer'
  else if SameText(Result, 'AnsiString') then
    Result := 'string'
  else if SameText(Result, 'TGraphicsColor') then
    Result := 'TColor';
end;

function ReadSignature(const ASignature: string; out AIsFunction: Boolean;
  out AResult: string): TTyParameters;
var
  Close, Colon, Cut, Open: Integer;
  Names, Part, Rest, TypeText, WordText: string;
  Parameter: TTyParameter;
begin
  Result := nil;
  AResult := '';
  Rest := Trim(ASignature);
  AIsFunction := SameText(Copy(Rest, 1, 8), 'function');
  Open := Pos('(', Rest);
  Close := LastDelimiter(')', Rest);
  if (Open = 0) or (Close < Open) then
  begin
    Open := Length(Rest) + 1;
    Close := Open;
    if AIsFunction then
      Close := Pos(':', Rest) - 1;
  end;
  if AIsFunction then
  begin
    AResult := Copy(Rest, Close + 1, MaxInt);
    Colon := Pos(':', AResult);
    AResult := WrittenType(StringReplace(Copy(AResult, Colon + 1, MaxInt), ';',
      '', [rfReplaceAll]));
  end;
  Rest := Copy(Rest, Open + 1, Close - Open - 1);
  while Trim(Rest) <> '' do
  begin
    Cut := Pos(';', Rest);
    if Cut = 0 then
      Cut := Length(Rest) + 1;
    Part := Trim(Copy(Rest, 1, Cut - 1));
    Delete(Rest, 1, Cut);
    Parameter := Default(TTyParameter);
    Cut := Pos(' ', Part);
    if Cut > 0 then
    begin
      WordText := LowerCase(Copy(Part, 1, Cut - 1));
      if (WordText = 'var') or (WordText = 'const') or (WordText = 'out') or
        (WordText = 'constref') then
      begin
        Parameter.Modifier := WordText;
        Part := Trim(Copy(Part, Cut + 1, MaxInt));
      end;
    end;
    Colon := Pos(':', Part);
    if Colon > 0 then
    begin
      Names := Copy(Part, 1, Colon - 1);
      TypeText := Copy(Part, Colon + 1, MaxInt);
      Cut := Pos('=', TypeText);
      if Cut > 0 then
        TypeText := Copy(TypeText, 1, Cut - 1);
    end
    else
    begin
      Names := Part;
      TypeText := '';
    end;
    Parameter.TypeText := WrittenType(TypeText);
    repeat
      Cut := Pos(',', Names);
      if Cut = 0 then
        Cut := Length(Names) + 1;
      Parameter.Name := Trim(Copy(Names, 1, Cut - 1));
      Delete(Names, 1, Cut);
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Parameter;
    until Trim(Names) = '';
  end;
end;

function EventParameters(const ASignature: string): string;
var
  Index: Integer;
  IsFunction: Boolean;
  Parameters: TTyParameters;
  ResultType: string;
begin
  Result := '';
  Parameters := ReadSignature(ASignature, IsFunction, ResultType);
  for Index := 0 to High(Parameters) do
  begin
    if Index > 0 then
      if (Parameters[Index].Modifier = Parameters[Index - 1].Modifier) and
        (Parameters[Index].TypeText <> '') and
        SameText(Parameters[Index].TypeText, Parameters[Index - 1].TypeText)
      then
        Result := Result + ', '
      else
      begin
        if Parameters[Index - 1].TypeText <> '' then
          Result := Result + ': ' + Parameters[Index - 1].TypeText;
        Result := Result + '; ';
        if Parameters[Index].Modifier <> '' then
          Result := Result + Parameters[Index].Modifier + ' ';
      end
    else if Parameters[Index].Modifier <> '' then
      Result := Parameters[Index].Modifier + ' ';
    Result := Result + Parameters[Index].Name;
  end;
  if Length(Parameters) > 0 then
  begin
    if Parameters[High(Parameters)].TypeText <> '' then
      Result := Result + ': ' + Parameters[High(Parameters)].TypeText;
    Result := '(' + Result + ')';
  end;
  if IsFunction then
    Result := Result + ': ' + ResultType;
end;

function SameSignature(const AFirst, ASecond: string): Boolean;
var
  First, Second: TTyParameters;
  FirstResult, SecondResult: string;
  FirstFunction, SecondFunction: Boolean;
  Index: Integer;
begin
  First := ReadSignature(AFirst, FirstFunction, FirstResult);
  Second := ReadSignature(ASecond, SecondFunction, SecondResult);
  Result := (FirstFunction = SecondFunction) and
    SameText(FirstResult, SecondResult) and (Length(First) = Length(Second));
  if not Result then
    Exit;
  for Index := 0 to High(First) do
    if (First[Index].Modifier <> Second[Index].Modifier) or
      not SameText(First[Index].TypeText, Second[Index].TypeText) then
      Exit(False);
end;

constructor TTyFormUnit.Create(const AText: UnicodeString);
var
  Cut: Integer;
begin
  inherited Create;
  FText := AText;
  Cut := Pos(#10, AText);
  if (Cut > 1) and (AText[Cut - 1] = #13) then
    FLineEnd := #13#10
  else if Cut > 0 then
    FLineEnd := #10
  else
    FLineEnd := UnicodeString(LineEnding);
  Scan;
end;

procedure TTyFormUnit.Scan;
var
  Count, Index, Limit, Start: Integer;

  procedure Add(AKind: TTyUnitTokenKind);
  begin
    if Count = Length(FTokens) then
      SetLength(FTokens, 2 * Count + 64);
    FTokens[Count].Kind := AKind;
    FTokens[Count].Start := Start;
    FTokens[Count].Length := Index - Start;
    Inc(Count);
  end;

begin
  Count := 0;
  Index := 1;
  Limit := Length(FText);
  while Index <= Limit do
  begin
    Start := Index;
    if IsSpace(FText[Index]) then
      Inc(Index)
    else if FText[Index] = '{' then
    begin
      while (Index <= Limit) and (FText[Index] <> '}') do
        Inc(Index);
      Inc(Index);
    end
    else if (FText[Index] = '(') and (Index < Limit) and
      (FText[Index + 1] = '*') then
    begin
      Inc(Index, 2);
      while (Index < Limit) and
        not ((FText[Index] = '*') and (FText[Index + 1] = ')')) do
        Inc(Index);
      Inc(Index, 2);
    end
    else if (FText[Index] = '/') and (Index < Limit) and
      (FText[Index + 1] = '/') then
      while (Index <= Limit) and (FText[Index] <> #10) do
        Inc(Index)
    else if FText[Index] = '''' then
    begin
      Inc(Index);
      while (Index <= Limit) and (FText[Index] <> '''') and
        (FText[Index] <> #10) do
        Inc(Index);
      Inc(Index);
      Add(utkString);
    end
    else if IsWordStart(FText[Index]) then
    begin
      Inc(Index);
      while (Index <= Limit) and IsWordPart(FText[Index]) do
        Inc(Index);
      Add(utkIdentifier);
    end
    else if (FText[Index] >= '0') and (FText[Index] <= '9') then
    begin
      while (Index <= Limit) and IsWordPart(FText[Index]) do
        Inc(Index);
      Add(utkNumber);
    end
    else
    begin
      Inc(Index);
      Add(utkSymbol);
    end;
  end;
  SetLength(FTokens, Count);
end;

procedure TTyFormUnit.Replace(AStart, ALength: Integer;
  const AText: UnicodeString);
begin
  FText := Copy(FText, 1, AStart - 1) + AText +
    Copy(FText, AStart + ALength, MaxInt);
  Scan;
end;

function TTyFormUnit.Is_(AIndex: Integer; const AWord: string): Boolean;
var
  Index: Integer;
  Letter: WideChar;
begin
  Result := (AIndex >= 0) and (AIndex <= High(FTokens)) and
    (FTokens[AIndex].Length = Length(AWord)) and
    (FTokens[AIndex].Kind in [utkIdentifier, utkSymbol]);
  if not Result then
    Exit;
  for Index := 1 to Length(AWord) do
  begin
    Letter := FText[FTokens[AIndex].Start + Index - 1];
    if (Letter >= 'A') and (Letter <= 'Z') then
      Letter := WideChar(Ord(Letter) + 32);
    if Letter <> WideChar(LowerCase(AWord[Index])) then
      Exit(False);
  end;
end;

function TTyFormUnit.OneOf(AIndex: Integer;
  const AWords: array of string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(AWords) do
    if Is_(AIndex, AWords[Index]) then
      Exit(True);
  Result := False;
end;

function TTyFormUnit.Word_(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex > High(FTokens)) then
    Exit('');
  Result := string(Copy(FText, FTokens[AIndex].Start, FTokens[AIndex].Length));
end;

function TTyFormUnit.TokenEnd(AIndex: Integer): Integer;
begin
  Result := FTokens[AIndex].Start + FTokens[AIndex].Length;
end;

function TTyFormUnit.LineStart(AOffset: Integer): Integer;
begin
  Result := AOffset;
  while (Result > 1) and (FText[Result - 1] <> #10) do
    Dec(Result);
end;

function TTyFormUnit.LineStop(AOffset: Integer): Integer;
begin
  Result := AOffset;
  while (Result <= Length(FText)) and (FText[Result] <> #10) do
    Inc(Result);
  if (Result > 1) and (Result > AOffset) and (FText[Result - 1] = #13) then
    Dec(Result);
end;

function TTyFormUnit.NextLine(AOffset: Integer): Integer;
begin
  Result := AOffset;
  while (Result <= Length(FText)) and (FText[Result] <> #10) do
    Inc(Result);
  Inc(Result);
  if Result > Length(FText) + 1 then
    Result := Length(FText) + 1;
end;

function TTyFormUnit.IndentOf(AOffset: Integer): UnicodeString;
var
  Index, Start: Integer;
begin
  Start := LineStart(AOffset);
  Index := Start;
  while (Index <= Length(FText)) and
    ((FText[Index] = ' ') or (FText[Index] = #9)) do
    Inc(Index);
  Result := Copy(FText, Start, Index - Start);
end;

function TTyFormUnit.OnOneLine(AFrom, ATo: Integer): Boolean;
var
  Index: Integer;
begin
  for Index := AFrom to ATo - 1 do
    if FText[Index] = #10 then
      Exit(False);
  Result := True;
end;

function TTyFormUnit.SkipTo(AIndex: Integer; const AWord: string): Integer;
var
  Depth: Integer;
begin
  Depth := 0;
  Result := AIndex;
  while Result <= High(FTokens) do
  begin
    if (Depth = 0) and Is_(Result, AWord) then
      Exit;
    if OneOf(Result, ['(', '[']) then
      Inc(Depth)
    else if OneOf(Result, [')', ']']) then
      Dec(Depth);
    Inc(Result);
  end;
end;

function TTyFormUnit.SkipBlock(AIndex: Integer): Integer;
var
  Depth: Integer;
begin
  Depth := 0;
  Result := AIndex;
  while Result <= High(FTokens) do
  begin
    if OneOf(Result, ['begin', 'asm', 'case', 'try', 'record']) and
      not Is_(Result - 1, '.') then
      Inc(Depth)
    else if Is_(Result, 'end') and not Is_(Result - 1, '.') then
    begin
      Dec(Depth);
      if Depth <= 0 then
        Exit;
    end;
    Inc(Result);
  end;
end;

function TTyFormUnit.OpensTypeBody(AIndex: Integer): Boolean;
var
  After: Integer;
begin
  Result := False;
  if not OneOf(AIndex, ['record', 'object', 'class', 'interface',
    'objcclass', 'dispinterface']) then
    Exit;
  if not (OneOf(AIndex - 1, ['=', ':', 'packed', 'bitpacked']) or
    (Is_(AIndex, 'record') and Is_(AIndex - 1, 'of'))) then
    Exit;
  if Is_(AIndex, 'record') then
    Exit(True);
  After := AIndex + 1;
  if OneOf(After, [';', 'of']) then
    Exit;
  while OneOf(After, ['abstract', 'sealed']) do
    Inc(After);
  if Is_(After, '(') then
  begin
    After := SkipTo(After + 1, ')') + 1;
    if Is_(After, ';') then
      Exit;
  end;
  Result := True;
end;

function TTyFormUnit.SkipTypeBody(AIndex: Integer): Integer;
begin
  Result := AIndex + 1;
  while Result <= High(FTokens) do
  begin
    if OpensTypeBody(Result) then
      Result := SkipTypeBody(Result)
    else if Is_(Result, 'end') then
      Exit;
    Inc(Result);
  end;
end;

function TTyFormUnit.SkipHeading(AIndex: Integer;
  out AHasBody: Boolean): Integer;
begin
  AHasBody := True;
  Result := SkipTo(AIndex, ';') + 1;
  while Result <= High(FTokens) do
  begin
    if OneOf(Result, ['forward', 'external']) then
      AHasBody := False
    else if not OneOf(Result, DirectiveWords) then
      Exit;
    Result := SkipTo(Result, ';') + 1;
  end;
end;

function TTyFormUnit.SkipRoutine(AIndex: Integer;
  out ABody: TTyBodyPlace): Integer;
var
  HasBody: Boolean;
  Inner: TTyBodyPlace;
begin
  ABody := Default(TTyBodyPlace);
  ABody.First := AIndex;
  ABody.ClassIndex := -1;
  ABody.BeginIndex := -1;
  Result := AIndex;
  if Is_(Result, 'class') then
    Inc(Result);
  Inc(Result);
  ABody.NameIndex := Result;
  while Is_(ABody.NameIndex + 1, '.') do
  begin
    ABody.ClassIndex := ABody.NameIndex;
    Inc(ABody.NameIndex, 2);
  end;
  Result := SkipHeading(Result, HasBody);
  ABody.Last := Result - 1;
  if not HasBody then
    Exit;
  while Result <= High(FTokens) do
  begin
    if OneOf(Result, ['begin', 'asm']) then
    begin
      ABody.BeginIndex := Result;
      Result := SkipBlock(Result);
      ABody.EndIndex := Result;
      if Is_(Result + 1, ';') then
        Inc(Result);
      ABody.Last := Result;
      Exit(Result + 1);
    end;
    ABody.HasDeclarations := True;
    if OneOf(Result, ['implementation', 'initialization', 'finalization']) then
      Exit;
    if OpensTypeBody(Result) then
      Result := SkipTypeBody(Result) + 1
    else if OneOf(Result, RoutineWords) and
      not OneOf(Result - 1, ['=', ':', 'to', 'class']) then
      Result := SkipRoutine(Result, Inner)
    else
      Inc(Result);
  end;
end;

function TTyFormUnit.FindClass(const AClass: string;
  out APlace: TTyClassPlace): Boolean;
var
  Index, Next: Integer;
begin
  APlace := Default(TTyClassPlace);
  Result := False;
  for Index := 0 to High(FTokens) - 2 do
  begin
    if not Is_(Index, AClass) or not Is_(Index + 1, '=') or
      not Is_(Index + 2, 'class') then
      Continue;
    Next := Index + 3;
    if OneOf(Next, [';', 'of']) then
      Continue;
    APlace.NameIndex := Index;
    APlace.AncestorIndex := -1;
    APlace.HeaderEnd := Index + 2;
    while OneOf(Next, ['abstract', 'sealed']) do
    begin
      APlace.HeaderEnd := Next;
      Inc(Next);
    end;
    if Is_(Next, '(') then
    begin
      APlace.AncestorIndex := Next + 1;
      while Is_(APlace.AncestorIndex + 1, '.') do
        Inc(APlace.AncestorIndex, 2);
      APlace.HeaderEnd := SkipTo(Next + 1, ')');
      if Is_(APlace.HeaderEnd + 1, ';') then
      begin
        APlace.EndIndex := APlace.HeaderEnd + 1;
        Exit(True);
      end;
    end;
    APlace.EndIndex := SkipTypeBody(Index + 2);
    Exit(APlace.EndIndex <= High(FTokens));
  end;
end;

function TTyFormUnit.IsPublishedSection(AIndex: Integer): Boolean;
begin
  Result := Is_(AIndex, 'published');
end;

function TTyFormUnit.SectionEnd(const AClass: TTyClassPlace;
  AFrom: Integer): Integer;
begin
  Result := AFrom;
  while Result < AClass.EndIndex do
  begin
    if OpensTypeBody(Result) then
      Result := SkipTypeBody(Result)
    else if OneOf(Result, VisibilityWords) and
      not OneOf(Result + 1, [':', ',', '(', '=']) and
      not OneOf(Result - 1, ['procedure', 'function', ',']) then
      Exit;
    Inc(Result);
  end;
  Result := AClass.EndIndex;
end;

procedure TTyFormUnit.ReadSection(AFrom, ATo: Integer;
  var AFields: TTyFieldPlaces; var AMethods: TTyMethodPlaces);
var
  Field: TTyFieldPlace;
  Index, Next: Integer;
  Method: TTyMethodPlace;
begin
  Index := AFrom;
  while Index < ATo do
  begin
    if OneOf(Index, RoutineWords) or
      (Is_(Index, 'class') and OneOf(Index + 1, RoutineWords)) then
    begin
      Method := Default(TTyMethodPlace);
      Method.First := Index;
      Method.NameIndex := Index + 1;
      if Is_(Index, 'class') then
        Inc(Method.NameIndex);
      Method.Semicolon := SkipTo(Index, ';');
      Next := Method.Semicolon + 1;
      while OneOf(Next, DirectiveWords) and (Next < ATo) do
        Next := SkipTo(Next, ';') + 1;
      Method.Last := Next - 1;
      SetLength(AMethods, Length(AMethods) + 1);
      AMethods[High(AMethods)] := Method;
      Index := Next;
      Continue;
    end;
    if OneOf(Index, ['property', 'type', 'const', 'generic', 'class']) then
    begin
      Next := Index;
      while (Next < ATo) and not Is_(Next, ';') do
      begin
        if OpensTypeBody(Next) then
          Next := SkipTypeBody(Next);
        Inc(Next);
      end;
      Index := Next + 1;
      Continue;
    end;
    if (FTokens[Index].Kind <> utkIdentifier) or Is_(Index, 'var') then
    begin
      Inc(Index);
      Continue;
    end;
    Field := Default(TTyFieldPlace);
    Field.First := Index;
    Field.NameIndex := Index;
    Field.NameCount := 1;
    Next := Index + 1;
    while Is_(Next, ',') do
    begin
      Inc(Field.NameCount);
      Inc(Next, 2);
    end;
    if not Is_(Next, ':') then
    begin
      Inc(Index);
      Continue;
    end;
    while (Next < ATo) and not Is_(Next, ';') do
    begin
      if OpensTypeBody(Next) then
        Next := SkipTypeBody(Next);
      Inc(Next);
      if Is_(Next, '(') then
        Next := SkipTo(Next + 1, ')');
    end;
    Field.Last := Next;
    SetLength(AFields, Length(AFields) + 1);
    AFields[High(AFields)] := Field;
    Index := Next + 1;
  end;
end;

procedure TTyFormUnit.ReadDesignerSection(const AClass: TTyClassPlace;
  out AFields: TTyFieldPlaces; out AMethods: TTyMethodPlaces);
begin
  AFields := nil;
  AMethods := nil;
  ReadSection(AClass.HeaderEnd + 1, SectionEnd(AClass, AClass.HeaderEnd + 1),
    AFields, AMethods);
end;

procedure TTyFormUnit.ReadPublished(const AClass: TTyClassPlace;
  out AFields: TTyFieldPlaces; out AMethods: TTyMethodPlaces);
var
  From, Stop: Integer;
begin
  ReadDesignerSection(AClass, AFields, AMethods);
  From := SectionEnd(AClass, AClass.HeaderEnd + 1);
  while From < AClass.EndIndex do
  begin
    Stop := SectionEnd(AClass, From + 1);
    if IsPublishedSection(From) then
      ReadSection(From + 1, Stop, AFields, AMethods);
    From := Stop;
  end;
end;

function TTyFormUnit.SectionIndex(const AWord: string): Integer;
begin
  Result := 0;
  while (Result <= High(FTokens)) and not (Is_(Result, AWord) and
    not OneOf(Result - 1, ['=', '.', ':'])) do
    Inc(Result);
  if Result > High(FTokens) then
    Result := -1;
end;

function TTyFormUnit.Bodies: TTyBodyPlaces;
var
  Body: TTyBodyPlace;
  Index: Integer;
begin
  Result := nil;
  Index := SectionIndex('implementation');
  if Index < 0 then
    Exit;
  while Index <= High(FTokens) do
  begin
    if OneOf(Index, UnitEndWords) then
      Exit;
    if OpensTypeBody(Index) then
      Index := SkipTypeBody(Index) + 1
    else if (OneOf(Index, RoutineWords) and
      not OneOf(Index - 1, ['=', ':', 'to'])) or
      (Is_(Index, 'class') and OneOf(Index + 1, RoutineWords)) then
    begin
      Index := SkipRoutine(Index, Body);
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Body;
    end
    else
      Inc(Index);
  end;
end;

function TTyFormUnit.FindBody(const AClass, AName: string;
  out ABody: TTyBodyPlace): Boolean;
var
  Body: TTyBodyPlace;
begin
  for Body in Bodies do
    if (Body.ClassIndex >= 0) and Is_(Body.ClassIndex, AClass) and
      Is_(Body.NameIndex, AName) and (Body.BeginIndex >= 0) then
    begin
      ABody := Body;
      Exit(True);
    end;
  ABody := Default(TTyBodyPlace);
  Result := False;
end;

function TTyFormUnit.Fail(const AText: string): Boolean;
begin
  FProblem := AText;
  Result := False;
end;

function TTyFormUnit.AncestorOf(const AClass: string): string;
var
  Place: TTyClassPlace;
begin
  Result := '';
  if not FindClass(AClass, Place) then
    Exit;
  if Place.AncestorIndex < 0 then
    Result := 'TObject'
  else
    Result := Word_(Place.AncestorIndex);
end;

function TTyFormUnit.UsesAfter(ASection: Integer): Integer;
begin
  Result := -1;
  if (ASection >= 0) and Is_(ASection + 1, 'uses') then
    Result := ASection + 1;
end;

function TTyFormUnit.UnitNameAt(var AIndex: Integer): string;
begin
  Result := Word_(AIndex);
  Inc(AIndex);
  while Is_(AIndex, '.') do
  begin
    Result := Result + '.' + Word_(AIndex + 1);
    Inc(AIndex, 2);
  end;
end;

function TTyFormUnit.UnitHeading: string;
var
  Index: Integer;
begin
  Result := '';
  Index := 1;
  if Is_(0, 'unit') then
    Result := UnitNameAt(Index);
end;

function TTyFormUnit.SetUnitHeading(const AName: string): Boolean;
var
  Index: Integer;
begin
  Result := UnitHeading <> '';
  if not Result then
    Exit;
  Index := 1;
  UnitNameAt(Index);
  Dec(Index);
  Replace(FTokens[1].Start, FTokens[Index].Start + FTokens[Index].Length -
    FTokens[1].Start, UTF8Decode(AName));
end;

function TTyFormUnit.UsedUnits: TStringArray;

  procedure Collect(AUses: Integer);
  var
    Index: Integer;
  begin
    if AUses < 0 then
      Exit;
    Index := AUses + 1;
    while (Index <= High(FTokens)) and not Is_(Index, ';') do
    begin
      Append(Result, UnitNameAt(Index));
      while (Index <= High(FTokens)) and not OneOf(Index, [',', ';']) do
        Inc(Index);
      if Is_(Index, ',') then
        Inc(Index);
    end;
  end;

begin
  Result := nil;
  Collect(UsesAfter(SectionIndex('interface')));
  Collect(UsesAfter(SectionIndex('implementation')));
end;

function TTyFormUnit.FieldNames(const AClass: string): TStringArray;
var
  Field: TTyFieldPlace;
  Fields: TTyFieldPlaces;
  Index: Integer;
  Methods: TTyMethodPlaces;
  Place: TTyClassPlace;
begin
  Result := nil;
  if not FindClass(AClass, Place) then
    Exit;
  ReadPublished(Place, Fields, Methods);
  for Field in Fields do
    for Index := 0 to Field.NameCount - 1 do
      Append(Result, Word_(Field.NameIndex + 2 * Index));
end;

procedure TTyFormUnit.InsertMember(const AClass: TTyClassPlace;
  AAfter: Integer; const ALine: string);
var
  Indent: UnicodeString;
  Next, Offset: Integer;
begin
  Offset := TokenEnd(AAfter);
  if AAfter > AClass.HeaderEnd then
    Indent := IndentOf(FTokens[AAfter].Start)
  else
    Indent := IndentOf(FTokens[AClass.NameIndex].Start) + '  ';
  Next := AAfter + 1;
  if Is_(AClass.EndIndex, ';') then
  begin
    Replace(Offset, 0, FLineEnd + Indent + UnicodeString(ALine) + FLineEnd +
      IndentOf(FTokens[AClass.NameIndex].Start) + 'end');
    Exit;
  end;
  if (Next <= High(FTokens)) and OnOneLine(Offset, FTokens[Next].Start) then
  begin
    Replace(Offset, FTokens[Next].Start - Offset, FLineEnd + Indent +
      UnicodeString(ALine) + FLineEnd +
      IndentOf(FTokens[AClass.NameIndex].Start));
    Exit;
  end;
  Replace(LineStop(Offset), 0, FLineEnd + Indent + UnicodeString(ALine));
end;

procedure TTyFormUnit.RemoveLines(AFrom, ATo: Integer);
var
  Start: Integer;
begin
  Start := LineStart(AFrom);
  Replace(Start, NextLine(ATo) - Start, '');
end;

function TTyFormUnit.AddField(const AClass, AName, AType: string): Boolean;
var
  After: Integer;
  Fields: TTyFieldPlaces;
  Methods: TTyMethodPlaces;
  Name: string;
  Place: TTyClassPlace;
begin
  FProblem := '';
  if not FindClass(AClass, Place) then
    Exit(Fail('the unit declares no class ' + AClass + '.'));
  for Name in FieldNames(AClass) do
    if SameText(Name, AName) then
      Exit(True);
  ReadDesignerSection(Place, Fields, Methods);
  After := Place.HeaderEnd;
  if Length(Fields) > 0 then
    After := Fields[High(Fields)].Last;
  InsertMember(Place, After, AName + ': ' + AType + ';');
  Result := True;
end;

function TTyFormUnit.RemoveField(const AClass, AName: string): Boolean;
var
  Field: TTyFieldPlace;
  Fields: TTyFieldPlaces;
  From, Index, NameIndex, Stop: Integer;
  Methods: TTyMethodPlaces;
  Place: TTyClassPlace;
begin
  FProblem := '';
  if not FindClass(AClass, Place) then
    Exit(Fail('the unit declares no class ' + AClass + '.'));
  ReadPublished(Place, Fields, Methods);
  for Field in Fields do
    for Index := 0 to Field.NameCount - 1 do
    begin
      NameIndex := Field.NameIndex + 2 * Index;
      if not Is_(NameIndex, AName) then
        Continue;
      if Field.NameCount = 1 then
      begin
        RemoveLines(FTokens[Field.First].Start, TokenEnd(Field.Last));
        Exit(True);
      end;
      From := FTokens[NameIndex].Start;
      if Index < Field.NameCount - 1 then
        Stop := FTokens[NameIndex + 2].Start
      else
      begin
        From := FTokens[NameIndex - 1].Start;
        Stop := TokenEnd(NameIndex);
      end;
      Replace(From, Stop - From, '');
      Exit(True);
    end;
  Result := Fail(AClass + ' declares no published field ' + AName + '.');
end;

function TTyFormUnit.HasVariableOfType(const AName, AType: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FTokens) - 2 do
    if Is_(Index, AName) and Is_(Index + 1, ':') and Is_(Index + 2, AType) then
      Exit(True);
  Result := False;
end;

procedure TTyFormUnit.RenameOwn(const AClass, AOld, ANew: string);
var
  Index: Integer;
  Owner: string;
begin
  for Index := High(FTokens) downto 0 do
  begin
    if not Is_(Index, AOld) then
      Continue;
    if Is_(Index - 1, '.') then
    begin
      Owner := Word_(Index - 2);
      if not SameText(Owner, 'Self') and not SameText(Owner, AClass) and
        not HasVariableOfType(Owner, AClass) then
        Continue;
    end;
    FText := Copy(FText, 1, FTokens[Index].Start - 1) + UnicodeString(ANew) +
      Copy(FText, TokenEnd(Index), MaxInt);
  end;
  Scan;
end;

procedure TTyFormUnit.RenameAll(const AOld, ANew: string);
var
  Index: Integer;
begin
  for Index := High(FTokens) downto 0 do
    if Is_(Index, AOld) then
      FText := Copy(FText, 1, FTokens[Index].Start - 1) + UnicodeString(ANew) +
        Copy(FText, TokenEnd(Index), MaxInt);
  Scan;
end;

function TTyFormUnit.RenameField(const AClass, AOld, ANew: string): Boolean;
var
  Name: string;
begin
  FProblem := '';
  if AncestorOf(AClass) = '' then
    Exit(Fail('the unit declares no class ' + AClass + '.'));
  for Name in FieldNames(AClass) do
    if SameText(Name, AOld) then
    begin
      RenameOwn(AClass, AOld, ANew);
      Exit(True);
    end;
  Result := Fail(AClass + ' declares no published field ' + AOld + '.');
end;

function TTyFormUnit.AddMethod(const AClass, AName,
  ASignature: string): Boolean;
var
  After, Index, Offset: Integer;
  Body: TTyBodyPlace;
  Fields: TTyFieldPlaces;
  Heading, Kind: string;
  Lines: UnicodeString;
  Method: TTyMethodPlace;
  Methods: TTyMethodPlaces;
  Place: TTyClassPlace;
begin
  FProblem := '';
  if not FindClass(AClass, Place) then
    Exit(Fail('the unit declares no class ' + AClass + '.'));
  if SectionIndex('implementation') < 0 then
    Exit(Fail('the unit has no implementation to write ' + AName + ' in.'));
  Kind := 'procedure ';
  if SameText(Copy(Trim(ASignature), 1, 8), 'function') then
    Kind := 'function ';
  Heading := EventParameters(ASignature) + ';';
  ReadPublished(Place, Fields, Methods);
  for Method in Methods do
    if Is_(Method.NameIndex, AName) then
      Exit(True);
  ReadDesignerSection(Place, Fields, Methods);
  After := Place.HeaderEnd;
  if Length(Methods) > 0 then
    After := Methods[High(Methods)].Last
  else if Length(Fields) > 0 then
    After := Fields[High(Fields)].Last;
  InsertMember(Place, After, Kind + AName + Heading);
  Lines := UnicodeString(Kind + AClass + '.' + AName + Heading) + FLineEnd +
    'begin' + FLineEnd + FLineEnd + 'end;' + FLineEnd;
  Offset := 0;
  for Body in Bodies do
    if (Body.ClassIndex >= 0) and Is_(Body.ClassIndex, AClass) then
      Offset := NextLine(TokenEnd(Body.Last));
  if Offset > 0 then
  begin
    Replace(Offset, 0, FLineEnd + Lines);
    Exit(True);
  end;
  Index := SectionIndex('implementation') + 1;
  while Index <= High(FTokens) do
  begin
    if OpensTypeBody(Index) then
      Index := SkipTypeBody(Index)
    else if OneOf(Index, ['procedure', 'function', 'constructor',
      'destructor']) and not OneOf(Index - 1, ['=', ':', 'to']) then
    begin
      Index := SkipRoutine(Index, Body);
      Continue;
    end
    else if OneOf(Index, UnitEndWords) or
      (Is_(Index, 'end') and Is_(Index + 1, '.')) then
    begin
      Replace(LineStart(FTokens[Index].Start), 0, Lines + FLineEnd);
      Exit(True);
    end;
    Inc(Index);
  end;
  Result := Fail('the unit has no end to write ' + AName + ' before.');
end;

function TTyFormUnit.FindMethod(const AClass, AName: string; out ALine,
  AColumn: Integer): Boolean;
var
  Body: TTyBodyPlace;
  Index, Offset: Integer;
begin
  ALine := 0;
  AColumn := 0;
  Result := FindBody(AClass, AName, Body);
  if not Result then
    Exit;
  Offset := NextLine(TokenEnd(Body.BeginIndex));
  ALine := 1;
  for Index := 1 to Offset - 1 do
    if FText[Index] = #10 then
      Inc(ALine);
  AColumn := Length(IndentOf(Offset)) + 1;
end;

function TTyFormUnit.FittingMethods(const AClass,
  ASignature: string): TStringArray;
var
  Fields: TTyFieldPlaces;
  Index: Integer;
  Method: TTyMethodPlace;
  Methods: TTyMethodPlaces;
  Place: TTyClassPlace;
  Written: string;
begin
  Result := nil;
  if not FindClass(AClass, Place) then
    Exit;
  ReadPublished(Place, Fields, Methods);
  for Method in Methods do
  begin
    if not OneOf(Method.First, ['procedure', 'function']) then
      Continue;
    Written := Word_(Method.First) + ' ';
    for Index := Method.NameIndex + 1 to Method.Semicolon - 1 do
      Written := Written + Word_(Index) + ' ';
    Written := StringReplace(Written, ' :', ':', [rfReplaceAll]);
    if SameSignature(Written, ASignature) then
      Append(Result, Word_(Method.NameIndex));
  end;
end;

function TTyFormUnit.RemoveEmptyMethod(const AClass, AName: string): Boolean;
var
  Body: TTyBodyPlace;
  Fields: TTyFieldPlaces;
  Index, Start, Stop: Integer;
  Method: TTyMethodPlace;
  Methods: TTyMethodPlaces;
  Place: TTyClassPlace;
begin
  FProblem := '';
  if not FindClass(AClass, Place) then
    Exit(Fail('the unit declares no class ' + AClass + '.'));
  if not FindBody(AClass, AName, Body) then
    Exit(Fail(AClass + '.' + AName + ' has no body.'));
  if Body.HasDeclarations or (Body.EndIndex <> Body.BeginIndex + 1) then
    Exit(Fail(AClass + '.' + AName + ' holds code.'));
  for Index := TokenEnd(Body.BeginIndex) to FTokens[Body.EndIndex].Start - 1 do
    if not IsSpace(FText[Index]) then
      Exit(Fail(AClass + '.' + AName + ' holds a comment.'));
  Start := LineStart(FTokens[Body.First].Start);
  Stop := NextLine(TokenEnd(Body.Last));
  if (Stop <= Length(FText)) and (LineStop(Stop) = Stop) then
    Stop := NextLine(Stop);
  Replace(Start, Stop - Start, '');
  FindClass(AClass, Place);
  ReadPublished(Place, Fields, Methods);
  for Method in Methods do
    if Is_(Method.NameIndex, AName) then
    begin
      RemoveLines(FTokens[Method.First].Start, TokenEnd(Method.Last));
      Break;
    end;
  Result := True;
end;

function TTyFormUnit.RenameMethod(const AClass, AOld, ANew: string): Boolean;
var
  Body: TTyBodyPlace;
begin
  FProblem := '';
  if not FindBody(AClass, AOld, Body) then
    Exit(Fail(AClass + '.' + AOld + ' has no body.'));
  RenameOwn(AClass, AOld, ANew);
  Result := True;
end;

function TTyFormUnit.RemoveUsedUnit(AUses: Integer;
  const AUnit: string): Boolean;
var
  After, Before, Index, Start: Integer;
begin
  Result := False;
  if AUses < 0 then
    Exit;
  Index := AUses + 1;
  while (Index <= High(FTokens)) and not Is_(Index, ';') do
  begin
    Before := Index;
    if SameText(UnitNameAt(Index), AUnit) then
    begin
      After := Index;
      while (After <= High(FTokens)) and not OneOf(After, [',', ';']) do
        Inc(After);
      if Is_(After, ',') then
        Replace(FTokens[Before].Start, FTokens[After + 1].Start -
          FTokens[Before].Start, '')
      else if Before > AUses + 1 then
        Replace(FTokens[Before - 1].Start, FTokens[After].Start -
          FTokens[Before - 1].Start, '')
      else
      begin
        Start := LineStart(FTokens[AUses].Start);
        Replace(Start, NextLine(TokenEnd(After)) - Start, '');
      end;
      Exit(True);
    end;
    while (Index <= High(FTokens)) and not OneOf(Index, [',', ';']) do
      Inc(Index);
    if Is_(Index, ',') then
      Inc(Index);
  end;
end;

function TTyFormUnit.AddUnit(const AUnit: string): Boolean;
var
  Clause, Index, Section, Stop: Integer;
begin
  FProblem := '';
  Section := SectionIndex('interface');
  if Section < 0 then
    Exit(Fail('the unit has no interface to name ' + AUnit + ' in.'));
  Clause := UsesAfter(Section);
  if UsesUnit(Clause, AUnit) then
    Exit(True);
  RemoveUsedUnit(UsesAfter(SectionIndex('implementation')), AUnit);
  Section := SectionIndex('interface');
  Clause := UsesAfter(Section);
  if Clause < 0 then
  begin
    Replace(LineStop(TokenEnd(Section)), 0, FLineEnd + FLineEnd + 'uses' +
      FLineEnd + '  ' + UnicodeString(AUnit) + ';' + FLineEnd);
    Index := SectionIndex('interface');
    Stop := FTokens[SkipTo(Index, ';')].Start + 1;
    Stop := NextLine(NextLine(Stop));
    if (Stop <= Length(FText)) and (LineStop(Stop) = Stop) then
      Replace(Stop, NextLine(Stop) - Stop, '');
    Exit(True);
  end;
  AppendUsedUnit(Clause, AUnit);
  Result := True;
end;

function TTyFormUnit.UsesUnit(AUses: Integer; const AUnit: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if AUses < 0 then
    Exit;
  Index := AUses + 1;
  while (Index <= High(FTokens)) and not Is_(Index, ';') do
  begin
    if SameText(UnitNameAt(Index), AUnit) then
      Exit(True);
    while (Index <= High(FTokens)) and not OneOf(Index, [',', ';']) do
      Inc(Index);
    if Is_(Index, ',') then
      Inc(Index);
  end;
end;

procedure TTyFormUnit.AppendUsedUnit(AUses: Integer; const AUnit: string);
var
  Last, Stop: Integer;
  Separator: UnicodeString;
begin
  Stop := SkipTo(AUses, ';');
  Last := TokenEnd(Stop - 1);
  Stop := FTokens[Stop].Start;
  if Pos('{$', Copy(FText, Last, Stop - Last)) = 0 then
    Stop := Last;
  Separator := ', ';
  if Stop - LineStart(Stop) + Length(AUnit) + 3 > UsesColumns then
    Separator := ',' + FLineEnd + '  ';
  Replace(Stop, 0, Separator + UnicodeString(AUnit));
end;

function TTyFormUnit.AddProgramUnit(const AUnit: string): Boolean;
var
  Clause, Stop: Integer;
begin
  FProblem := '';
  if not OneOf(0, ['program', 'library']) then
    Exit(Fail('the project file is no program to name ' + AUnit + ' in.'));
  Stop := SkipTo(0, ';');
  if Stop > High(FTokens) then
    Exit(Fail('the program has no heading to name ' + AUnit + ' under.'));
  Clause := UsesAfter(Stop);
  if UsesUnit(Clause, AUnit) then
    Exit(True);
  if Clause >= 0 then
    AppendUsedUnit(Clause, AUnit)
  else
    Replace(LineStop(TokenEnd(Stop)), 0, FLineEnd + FLineEnd + 'uses' +
      FLineEnd + '  ' + UnicodeString(AUnit) + ';');
  Result := True;
end;

function TTyFormUnit.LinkResources: Boolean;
var
  Clause, Stop: Integer;
begin
  FProblem := '';
  Result := OneOf(0, ['program', 'library']);
  if not Result or (Pos('.res}', LowerCase(UTF8Encode(FText))) > 0) then
    Exit;
  Stop := SkipTo(0, ';');
  Clause := UsesAfter(Stop);
  if Clause >= 0 then
    Stop := SkipTo(Clause, ';');
  Result := Stop <= High(FTokens);
  if Result then
    Replace(LineStop(TokenEnd(Stop)), 0, FLineEnd + FLineEnd +
      '{$R *.res}');
end;

function TTyFormUnit.CreatedForm(AIndex: Integer; out AClass,
  AName: Integer): Boolean;
begin
  AClass := AIndex + 2;
  AName := AIndex + 2;
  Result := Is_(AIndex, 'createform') and Is_(AIndex + 1, '(');
  if not Result then
    Exit;
  while Is_(AClass + 1, '.') do
    Inc(AClass, 2);
  Result := Is_(AClass + 1, ',');
  AName := AClass + 2;
  while Is_(AName + 1, '.') do
    Inc(AName, 2);
  Result := Result and Is_(AName + 1, ')');
end;

function TTyFormUnit.AddCreateForm(const AClass, AName: string): Boolean;
var
  ClassIndex, Index, Last, NameIndex, Run: Integer;
  Line: UnicodeString;
begin
  FProblem := '';
  Last := -1;
  Run := -1;
  for Index := 0 to High(FTokens) do
    if CreatedForm(Index, ClassIndex, NameIndex) then
    begin
      if Is_(NameIndex, AName) then
        Exit(True);
      Last := Index;
    end
    else if Is_(Index, 'run') and Is_(Index - 1, '.') and
      Is_(Index - 2, 'application') and (Run < 0) then
      Run := Index - 2;
  Line := UnicodeString('Application.CreateForm(' + AClass + ', ' + AName +
    ');');
  if Last >= 0 then
  begin
    Index := SkipTo(Last, ';');
    if Index > High(FTokens) then
      Index := High(FTokens);
    Run := FTokens[Last].Start;
    Replace(LineStop(TokenEnd(Index)), 0, FLineEnd + IndentOf(Run) + Line);
    Exit(True);
  end;
  if Run < 0 then
    Exit(Fail('the program does not run the application, so ' + AName +
      ' is not created at its start.'));
  Run := FTokens[Run].Start;
  Replace(LineStart(Run), 0, IndentOf(Run) + Line + FLineEnd);
  Result := True;
end;

function TTyFormUnit.UnitTitle: string;
var
  Index: Integer;
begin
  Result := '';
  if not OneOf(0, ['unit', 'program', 'library']) then
    Exit;
  Index := 1;
  Result := UnitNameAt(Index);
end;

function TTyFormUnit.RemoveProgramUnit(const AUnit: string): Boolean;
var
  Stop: Integer;
begin
  FProblem := '';
  if not OneOf(0, ['program', 'library']) then
    Exit(Fail('the project file is no program to take ' + AUnit +
      ' out of.'));
  Stop := SkipTo(0, ';');
  Result := (Stop <= High(FTokens)) and
    RemoveUsedUnit(UsesAfter(Stop), AUnit);
  if not Result then
    Fail('the program does not name ' + AUnit + '.');
end;

procedure TTyFormUnit.TakeOut(AFirst, AStop: Integer);
begin
  if (Trim(UTF8Encode(Copy(FText, LineStart(FTokens[AFirst].Start),
    FTokens[AFirst].Start - LineStart(FTokens[AFirst].Start)))) = '') and
    (Trim(UTF8Encode(Copy(FText, TokenEnd(AStop),
    LineStop(TokenEnd(AStop)) - TokenEnd(AStop)))) = '') then
    RemoveLines(FTokens[AFirst].Start, TokenEnd(AStop))
  else
    Replace(FTokens[AFirst].Start, TokenEnd(AStop) - FTokens[AFirst].Start,
      '');
end;

function TTyFormUnit.RemoveCreateForm(const AName: string): Boolean;
var
  ClassIndex, First, Index, NameIndex, Stop: Integer;
begin
  FProblem := '';
  for Index := 0 to High(FTokens) do
  begin
    if not CreatedForm(Index, ClassIndex, NameIndex) or
      not Is_(NameIndex, AName) then
      Continue;
    First := Index;
    while Is_(First - 1, '.') do
      Dec(First, 2);
    Stop := SkipTo(Index, ';');
    if Stop > High(FTokens) then
      Stop := High(FTokens);
    TakeOut(First, Stop);
    Exit(True);
  end;
  Result := Fail('the program does not create ' + AName + '.');
end;

function TTyFormUnit.CreatedForms: TTyCreatedForms;
var
  ClassIndex, Index, NameIndex: Integer;
  Form: TTyCreatedForm;
begin
  Result := nil;
  for Index := 0 to High(FTokens) do
    if CreatedForm(Index, ClassIndex, NameIndex) then
    begin
      Form.ClassText := Word_(ClassIndex);
      Form.Name := Word_(NameIndex);
      Result := Concat(Result, [Form]);
    end;
end;

function TTyFormUnit.SetCreatedForms(const AForms: TTyCreatedForms):
  Boolean;
var
  ClassIndex, Index, NameIndex, Number: Integer;
  Form, Kept: TTyCreatedForm;
  Wanted: Boolean;
begin
  for Form in CreatedForms do
  begin
    Wanted := False;
    for Kept in AForms do
      Wanted := Wanted or SameText(Kept.Name, Form.Name);
    if not Wanted and not RemoveCreateForm(Form.Name) then
      Exit(False);
  end;
  for Form in AForms do
    if not AddCreateForm(Form.ClassText, Form.Name) then
      Exit(False);
  Number := High(AForms);
  for Index := High(FTokens) downto 0 do
    if CreatedForm(Index, ClassIndex, NameIndex) and (Number >= 0) then
    begin
      if not Is_(NameIndex, AForms[Number].Name) then
        Replace(FTokens[ClassIndex].Start, TokenEnd(NameIndex) -
          FTokens[ClassIndex].Start, UnicodeString(AForms[Number].ClassText +
          ', ' + AForms[Number].Name));
      Dec(Number);
    end;
  Result := True;
end;

function TTyFormUnit.ApplicationValue(const AName: string; out AFirst,
  AStop: Integer): Boolean;
var
  Index: Integer;
begin
  AFirst := -1;
  AStop := -1;
  Result := False;
  for Index := 0 to High(FTokens) - 5 do
    if Is_(Index, 'application') and Is_(Index + 1, '.') and
      Is_(Index + 2, AName) and Is_(Index + 3, ':') and
      Is_(Index + 4, '=') then
    begin
      AFirst := Index;
      AStop := SkipTo(Index, ';');
      Exit(AStop <= High(FTokens));
    end;
end;

function TTyFormUnit.SetApplicationValue(const AName,
  AValue: string): Boolean;
var
  First, Index, Stop: Integer;
  Line: UnicodeString;
begin
  FProblem := '';
  if ApplicationValue(AName, First, Stop) then
  begin
    if AValue = '' then
      TakeOut(First, Stop)
    else
      Replace(FTokens[First + 5].Start, FTokens[Stop].Start -
        FTokens[First + 5].Start, UTF8Decode(AValue));
    Exit(True);
  end;
  if AValue = '' then
    Exit(True);
  for Index := 0 to High(FTokens) - 2 do
    if Is_(Index, 'application') and Is_(Index + 1, '.') and
      Is_(Index + 2, 'initialize') then
    begin
      First := FTokens[Index].Start;
      Line := UTF8Decode('Application.' + AName + ':=' + AValue + ';');
      Replace(LineStart(First), 0, IndentOf(First) + Line + FLineEnd);
      Exit(True);
    end;
  Result := Fail('the program does not initialize the application, so ' +
    AName + ' is not set at its start.');
end;

function TTyFormUnit.RenameCreatedForm(const AOld, ANew: string): Boolean;
var
  ClassIndex, Index, NameIndex: Integer;
begin
  FProblem := '';
  Result := False;
  for Index := High(FTokens) downto 0 do
    if CreatedForm(Index, ClassIndex, NameIndex) and
      Is_(NameIndex, AOld) then
    begin
      Replace(FTokens[NameIndex].Start, FTokens[NameIndex].Length,
        UnicodeString(ANew));
      if Is_(ClassIndex, 'T' + AOld) then
        Replace(FTokens[ClassIndex].Start, FTokens[ClassIndex].Length,
          UnicodeString('T' + ANew));
      Result := True;
    end;
  if not Result then
    Fail('the program does not create ' + AOld + '.');
end;

function TTyFormUnit.RenameForm(const AOld, ANew: string): Boolean;
begin
  FProblem := '';
  if AncestorOf('T' + AOld) = '' then
    Exit(Fail('the unit declares no class T' + AOld + '.'));
  RenameAll('T' + AOld, 'T' + ANew);
  RenameAll(AOld, ANew);
  Result := True;
end;

end.
