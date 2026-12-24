unit tyfpcode.test.sources;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.backgroundjob;

type
  TTyTestRunnerKind = (trkNone, trkConsole, trkWindow);

  TTyTestPlace = record
    Suite: string;
    Name: string;
    Path: string;
    Line: Integer;
    LastLine: Integer;
  end;

  TTyTestPlaces = array of TTyTestPlace;

  TTyTestClass = record
    Name: string;
    Ancestor: string;
    Path: string;
    Methods: TTyTestPlaces;
  end;

  TTyTestClasses = array of TTyTestClass;

  TTyTestUnit = record
    Classes: TTyTestClasses;
    Registered: TStringArray;
  end;

  TTyTestUnits = array of TTyTestUnit;

  TTyTestSourceJob = class(TTyJob)
  private
    FFound: TTyTestPlaces;
    FKey: string;
    FPaths: TStringArray;
  public
    constructor Create(const AKey: string; const APaths: TStringArray);
    procedure Run; override;
    property Found: TTyTestPlaces read FFound;
    property Key: string read FKey;
  end;

function ScanTests(const AText: UnicodeString;
  const APath: string): TTyTestUnit;
function RegisteredTests(const AUnits: TTyTestUnits): TTyTestPlaces;
function TestRunnerOf(const AProgram: UnicodeString): TTyTestRunnerKind;

implementation

uses
  tyfpcode.core.lexer, tyfpcode.core.lexpascal,
  tyfpcode.lang.symbolindex;

type
  TTyWord = record
    Text: string;
    Line: Integer;
  end;

  TTyWords = array of TTyWord;

  TTyTestScanner = class
  private
    FAt: Integer;
    FOpenClass: Integer;
    FOpenMethod: Integer;
    FPath: string;
    FUnit: TTyTestUnit;
    FWords: TTyWords;
    function Has(AAhead: Integer; const AText: string): Boolean;
    function Word_(AAhead: Integer): string;
    procedure EndPlace(ALine: Integer);
    procedure ReadClass;
    procedure ReadPlace;
    procedure ReadRegistered;
    procedure SkipParentheses;
  public
    constructor Create(const AText: UnicodeString; const APath: string);
    function Scan: TTyTestUnit;
  end;

const
  TestAncestor = 'TTestCase';
  DeepestClass = 30;

function WordsOf(const AText: UnicodeString): TTyWords;
var
  Count, Index, Line, State: Integer;
  Encoded: string;
  Lexer: TTyPascalLexer;
  Lines: TStringArray;
  Text: UnicodeString;
  Token: TTyToken;

  procedure Take(const AWord: UnicodeString);
  begin
    if Count = Length(Result) then
      SetLength(Result, Count * 2 + 256);
    Result[Count].Text := UTF8Encode(AWord);
    Result[Count].Line := Line + 1;
    Inc(Count);
  end;

begin
  Result := nil;
  Count := 0;
  State := 0;
  Lexer := TTyPascalLexer.Create;
  try
    Encoded := UTF8Encode(AText);
    Lines := Encoded.Split([#10]);
    for Line := 0 to High(Lines) do
    begin
      Text := UTF8Decode(Lines[Line]);
      for Token in Lexer.Tokenize(Text, State, State) do
        if Token.Kind in [tkIdentifier, tkKeyword] then
          Take(Copy(Text, Token.Start, Token.Length))
        else if Token.Kind = tkSymbol then
          for Index := Token.Start to Token.Start + Token.Length - 1 do
            Take(Text[Index]);
    end;
  finally
    Lexer.Free;
  end;
  SetLength(Result, Count);
end;

constructor TTyTestScanner.Create(const AText: UnicodeString;
  const APath: string);
begin
  inherited Create;
  FWords := WordsOf(AText);
  FPath := APath;
end;

function TTyTestScanner.Word_(AAhead: Integer): string;
begin
  Result := '';
  if FAt + AAhead <= High(FWords) then
    Result := FWords[FAt + AAhead].Text;
end;

function TTyTestScanner.Has(AAhead: Integer; const AText: string): Boolean;
begin
  Result := SameText(Word_(AAhead), AText);
end;

procedure TTyTestScanner.SkipParentheses;
var
  Depth: Integer;
begin
  Depth := 0;
  repeat
    if Has(0, '(') then
      Inc(Depth)
    else if Has(0, ')') then
      Dec(Depth);
    Inc(FAt);
  until (Depth = 0) or (FAt > High(FWords));
end;

procedure TTyTestScanner.ReadClass;
var
  Depth: Integer;
  Found: TTyTestClass;
  IsPublished: Boolean;
  Method: TTyTestPlace;
begin
  Found := Default(TTyTestClass);
  Found.Name := Word_(0);
  Found.Path := FPath;
  Inc(FAt, 3);
  if Has(0, ';') or Has(0, 'of') then
    Exit;
  while Has(0, 'abstract') or Has(0, 'sealed') do
    Inc(FAt);
  if Has(0, '(') then
  begin
    Found.Ancestor := Word_(1);
    SkipParentheses;
  end;
  if Has(0, ';') then
    Exit;
  IsPublished := True;
  Depth := 1;
  while (Depth > 0) and (FAt <= High(FWords)) do
  begin
    if Has(0, 'end') then
      Dec(Depth)
    else if Has(0, 'record') or (Has(0, 'class') and Has(-1, '=') and
      not Has(1, ';') and not Has(1, 'of')) then
      Inc(Depth)
    else if (Depth = 1) and (Has(0, 'private') or Has(0, 'protected') or
      Has(0, 'public')) then
      IsPublished := False
    else if (Depth = 1) and Has(0, 'published') then
      IsPublished := True
    else if (Depth = 1) and IsPublished and Has(0, 'procedure') and
      not Has(-1, 'class') and Has(2, ';') then
    begin
      Method.Suite := Found.Name;
      Method.Name := Word_(1);
      Method.Path := FPath;
      Method.Line := FWords[FAt].Line;
      Method.LastLine := Method.Line;
      Found.Methods := Concat(Found.Methods, [Method]);
    end;
    Inc(FAt);
  end;
  FUnit.Classes := Concat(FUnit.Classes, [Found]);
end;

procedure TTyTestScanner.EndPlace(ALine: Integer);
begin
  if FOpenClass >= 0 then
    FUnit.Classes[FOpenClass].Methods[FOpenMethod].LastLine := ALine;
  FOpenClass := -1;
end;

procedure TTyTestScanner.ReadPlace;
var
  Method, Owner_: Integer;
begin
  EndPlace(FWords[FAt].Line - 1);
  for Owner_ := 0 to High(FUnit.Classes) do
    if SameText(FUnit.Classes[Owner_].Name, Word_(1)) then
      for Method := 0 to High(FUnit.Classes[Owner_].Methods) do
        if SameText(FUnit.Classes[Owner_].Methods[Method].Name,
          Word_(3)) then
        begin
          FUnit.Classes[Owner_].Methods[Method].Line := FWords[FAt].Line;
          FOpenClass := Owner_;
          FOpenMethod := Method;
        end;
end;

procedure TTyTestScanner.ReadRegistered;
var
  Stop: Integer;
begin
  Inc(FAt);
  Stop := FAt;
  SkipParentheses;
  while Stop < FAt do
  begin
    if IsValidIdent(FWords[Stop].Text) then
      FUnit.Registered := Concat(FUnit.Registered, [FWords[Stop].Text]);
    Inc(Stop);
  end;
end;

function TTyTestScanner.Scan: TTyTestUnit;
begin
  FAt := 0;
  FOpenClass := -1;
  while FAt <= High(FWords) do
  begin
    if Has(1, '=') and Has(2, 'class') then
      ReadClass
    else if (Has(0, 'procedure') or Has(0, 'function') or
      Has(0, 'constructor') or Has(0, 'destructor')) and Has(2, '.') then
    begin
      ReadPlace;
      Inc(FAt);
    end
    else if Has(0, 'initialization') then
    begin
      EndPlace(FWords[FAt].Line - 1);
      Inc(FAt);
    end
    else if (Has(0, 'RegisterTest') or Has(0, 'RegisterTests')) and
      Has(1, '(') then
      ReadRegistered
    else
      Inc(FAt);
  end;
  if FWords <> nil then
    EndPlace(FWords[High(FWords)].Line);
  Result := FUnit;
end;

function ScanTests(const AText: UnicodeString;
  const APath: string): TTyTestUnit;
var
  Scanner: TTyTestScanner;
begin
  Scanner := TTyTestScanner.Create(AText, APath);
  try
    Result := Scanner.Scan;
  finally
    Scanner.Free;
  end;
end;

function TryClass(const AUnits: TTyTestUnits; const AName: string;
  out AClass: TTyTestClass): Boolean;
var
  Unit_: TTyTestUnit;
begin
  for Unit_ in AUnits do
    for AClass in Unit_.Classes do
      if SameText(AClass.Name, AName) then
        Exit(True);
  AClass := Default(TTyTestClass);
  Result := False;
end;

function EndsWithTestCase(const AName: string): Boolean;
begin
  Result := SameText(Copy(AName, Length(AName) - Length('TestCase') + 1,
    MaxInt), 'TestCase');
end;

function MethodsOf(const AUnits: TTyTestUnits; const AName: string;
  out AMethods: TTyTestPlaces): Boolean;
var
  Depth, Known: Integer;
  Found: TTyTestClass;
  Method: TTyTestPlace;
  Name: string;
begin
  AMethods := nil;
  Name := AName;
  for Depth := 1 to DeepestClass do
  begin
    if SameText(Name, TestAncestor) then
      Exit(True);
    if not TryClass(AUnits, Name, Found) then
      Exit(EndsWithTestCase(Name));
    for Method in Found.Methods do
    begin
      Known := High(AMethods);
      while (Known >= 0) and
        not SameText(AMethods[Known].Name, Method.Name) do
        Dec(Known);
      if Known < 0 then
      begin
        AMethods := Concat(AMethods, [Method]);
        AMethods[High(AMethods)].Suite := AName;
      end;
    end;
    Name := Found.Ancestor;
  end;
  Result := False;
end;

function RegisteredTests(const AUnits: TTyTestUnits): TTyTestPlaces;
var
  Methods: TTyTestPlaces;
  Name: string;
  Found: TTyTestClass;
  Unit_: TTyTestUnit;
begin
  Result := nil;
  for Unit_ in AUnits do
    for Name in Unit_.Registered do
      if TryClass(AUnits, Name, Found) and
        MethodsOf(AUnits, Found.Name, Methods) then
        Result := Concat(Result, Methods);
end;

function TestRunnerOf(const AProgram: UnicodeString): TTyTestRunnerKind;
var
  Word: TTyWord;
begin
  Result := trkNone;
  for Word in WordsOf(AProgram) do
    if SameText(Word.Text, 'consoletestrunner') then
      Exit(trkConsole)
    else if SameText(Word.Text, 'guitestrunner') then
      Result := trkWindow;
end;

constructor TTyTestSourceJob.Create(const AKey: string;
  const APaths: TStringArray);
begin
  inherited Create;
  FKey := AKey;
  FPaths := Copy(APaths);
end;

procedure TTyTestSourceJob.Run;
var
  Path: string;
  Text: UnicodeString;
  Units: TTyTestUnits;
begin
  Units := nil;
  for Path in FPaths do
  begin
    if not StillWanted then
      Exit;
    if ReadSource(Path, Text) and
      ((Pos('registertest', LowerCase(Text)) > 0) or
      (Pos('testcase', LowerCase(Text)) > 0)) then
      Units := Concat(Units, [ScanTests(Text, Path)]);
  end;
  FFound := RegisteredTests(Units);
end;

end.
