unit tyfpcode.lang.symbolscan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTySymbolKind = (sykUnit, sykClass, sykRecord, sykInterface, sykType,
    sykEnumValue, sykRoutine, sykMethod, sykProperty, sykField, sykConstant,
    sykVariable);

  TTyScannedSymbol = record
    Name: string;
    Owner: string;
    Kind: TTySymbolKind;
    Line: Integer;
    Column: Integer;
    Source: Integer;
    InInterface: Boolean;
    TakesParameters: Boolean;
  end;

  TTyScannedSymbols = array of TTyScannedSymbol;

  TTyScannedProperty = record
    Name: string;
    Owner: string;
    TypeName: string;
    Reader: string;
    Writer: string;
    IsIndexed: Boolean;
  end;

  TTyScannedProperties = array of TTyScannedProperty;

  TTyScannedUnit = record
    UnitName: string;
    IsUnit: Boolean;
    Symbols: TTyScannedSymbols;
    Properties: TTyScannedProperties;
    Includes: TStringArray;
    UsedUnits: TStringArray;
  end;

  TTyIncludeReader = function(const AName: string; out APath: string;
    out AText: UnicodeString): Boolean of object;

function ScanSymbols(const AText: UnicodeString;
  AInterfaceOnly: Boolean = False;
  AInclude: TTyIncludeReader = nil): TTyScannedUnit;

const
  DeepestInclude = 8;
  SymbolIcons: array[TTySymbolKind] of string = ('file-code', 'box',
    'table-properties', 'plug', 'type', 'list', 'square-function',
    'square-function', 'wrench', 'tag', 'pi', 'variable');

implementation

uses
  tyfpcode.core.lexer, tyfpcode.core.lexpascal;

type
  TTyScanToken = record
    Kind: TTyTokenKind;
    Start: Integer;
    Length: Integer;
    Line: Integer;
    Column: Integer;
    Source: Integer;
    Low: string;
  end;

  TTyBranch = (tbRead, tbSkipped, tbPerhaps);

  TTyCondition = record
    Branch: TTyBranch;
    Others: TTyBranch;
    Outside: TTyBranch;
  end;

  TTySymbolScanner = class
  private
    FAt: Integer;
    FBranch: TTyBranch;
    FConditions: array of TTyCondition;
    FCount: Integer;
    FDefined: TStringList;
    FInclude: TTyIncludeReader;
    FInInterface: Boolean;
    FInterfaceOnly: Boolean;
    FKnown: Integer;
    FLexer: TTyLineLexer;
    FResult: TTyScannedUnit;
    FTexts: array of UnicodeString;
    FTokens: array of TTyScanToken;
    function Done: Boolean;
    function Is_(const AWord: string): Boolean;
    function IsName: Boolean;
    function NextIs(const AWord: string): Boolean;
    function Raw: string;
    function QualifiedName(out ALast: Integer; out ADotted: Boolean): string;
    procedure Add(const AName, AOwner: string; AKind: TTySymbolKind;
      AToken: Integer);
    procedure AddTokens(const ALine: UnicodeString; ASource, AStart,
      ALine_, ADepth: Integer; var AState: Integer; out AStops: Boolean);
    procedure Read(ASource, ADepth: Integer; out AStops: Boolean);
    procedure ReadInclude(const AName: string; ADepth: Integer;
      out AStops: Boolean);
    procedure ReadDirective(const ADirective: UnicodeString;
      ADepth: Integer; out AStops: Boolean);
    procedure ReadDirectives(const AText: UnicodeString; ADepth: Integer;
      out AStops: Boolean);
    procedure Define(const AName: string; ADefined: Boolean);
    procedure OpenCondition(ABranch: TTyBranch);
    procedure TurnCondition(AIsLast: Boolean);
    procedure CloseCondition;
    function BranchFor(const AName: string; ADefined: Boolean): TTyBranch;
    procedure ScanUses;
    procedure ScanConstants(AKind: TTySymbolKind);
    procedure ScanDeclarations;
    procedure ScanEnum;
    procedure ScanHeading;
    procedure ScanMembers(const AOwner: string);
    procedure ScanProperty(const AOwner: string);
    procedure ScanRoutine;
    procedure ScanStructure(const AName: string; AToken: Integer;
      AKind: TTySymbolKind);
    procedure ScanType;
    procedure ScanTypes;
    procedure ScanVariables;
    procedure SkipBlock;
    procedure SkipBody;
    procedure SkipGeneric;
    procedure SkipPast(const AWord: string);
    procedure SkipRecord;
    procedure SkipTypeOf;
    procedure Step;
  public
    constructor Create(const AText: UnicodeString; AInterfaceOnly: Boolean;
      AInclude: TTyIncludeReader);
    destructor Destroy; override;
    function Run: TTyScannedUnit;
  end;

const
  SectionWords = ' type const var threadvar resourcestring label uses ' +
    'exports procedure function constructor destructor operator class ' +
    'interface implementation initialization finalization begin property ' +
    'generic ';
  VisibilityWords = ' private protected public published strict automated ';
  PropertyWords = ' read write index stored default nodefault implements ' +
    'dispid readonly writeonly ';
  RoutineWords = ' procedure function constructor destructor operator ';

function OneOf(const AWord, AWords: string): Boolean; inline;
begin
  Result := (AWord <> '') and (Pos(' ' + AWord + ' ', AWords) > 0);
end;

constructor TTySymbolScanner.Create(const AText: UnicodeString;
  AInterfaceOnly: Boolean; AInclude: TTyIncludeReader);
begin
  inherited Create;
  SetLength(FTexts, 1);
  FTexts[0] := AText;
  FInclude := AInclude;
  FDefined := TStringList.Create;
  FDefined.UseLocale := False;
  FDefined.Sorted := True;
  FInterfaceOnly := AInterfaceOnly;
  FLexer := LineLexerForFile('a.pas');
end;

destructor TTySymbolScanner.Destroy;
begin
  FDefined.Free;
  inherited Destroy;
end;

procedure SplitDirective(const ADirective: UnicodeString; out AWord,
  ARest: string);
var
  First, Last: Integer;
begin
  First := 1;
  Last := Length(ADirective);
  while (First <= Last) and (ADirective[First] <> '$') do
    Inc(First);
  while (Last > First) and ((ADirective[Last] = '}') or
    (ADirective[Last] = '*') or (ADirective[Last] = ')')) do
    Dec(Last);
  ARest := UTF8Encode(Copy(ADirective, First + 1, Last - First));
  First := 1;
  while (First <= Length(ARest)) and
    (ARest[First] in ['A'..'Z', 'a'..'z']) do
    Inc(First);
  AWord := LowerCase(Copy(ARest, 1, First - 1));
  ARest := Trim(Copy(ARest, First, MaxInt));
end;

function FirstWord(const AText: string): string;
var
  Last: Integer;
begin
  Last := 1;
  while (Last <= Length(AText)) and
    (AText[Last] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
    Inc(Last);
  Result := LowerCase(Copy(AText, 1, Last - 1));
end;

procedure TTySymbolScanner.Define(const AName: string; ADefined: Boolean);
var
  At: Integer;
begin
  if (AName = '') or (FBranch = tbSkipped) then
    Exit;
  if FDefined.Find(AName, At) then
    FDefined.Delete(At);
  if FBranch = tbPerhaps then
    FDefined.AddObject(AName, TObject(PtrInt(Ord(tbPerhaps))))
  else if ADefined then
    FDefined.AddObject(AName, TObject(PtrInt(Ord(tbRead))))
  else
    FDefined.AddObject(AName, TObject(PtrInt(Ord(tbSkipped))));
end;

function TTySymbolScanner.BranchFor(const AName: string;
  ADefined: Boolean): TTyBranch;
var
  At: Integer;
begin
  Result := tbPerhaps;
  if not FDefined.Find(AName, At) then
    Exit;
  Result := TTyBranch(PtrInt(FDefined.Objects[At]));
  if not ADefined and (Result <> tbPerhaps) then
    Result := TTyBranch(1 - Ord(Result));
end;

function Within(AOutside, ABranch: TTyBranch): TTyBranch;
begin
  if (AOutside = tbSkipped) or (ABranch = tbSkipped) then
    Result := tbSkipped
  else if (AOutside = tbPerhaps) or (ABranch = tbPerhaps) then
    Result := tbPerhaps
  else
    Result := tbRead;
end;

procedure TTySymbolScanner.OpenCondition(ABranch: TTyBranch);
begin
  SetLength(FConditions, Length(FConditions) + 1);
  with FConditions[High(FConditions)] do
  begin
    Outside := FBranch;
    Branch := ABranch;
    case ABranch of
      tbRead: Others := tbSkipped;
      tbSkipped: Others := tbRead;
    else
      Others := tbPerhaps;
    end;
    FBranch := Within(Outside, Branch);
  end;
end;

procedure TTySymbolScanner.TurnCondition(AIsLast: Boolean);
begin
  if FConditions = nil then
    Exit;
  with FConditions[High(FConditions)] do
  begin
    Branch := Others;
    if not AIsLast and (Others = tbRead) then
    begin
      Branch := tbPerhaps;
      Others := tbPerhaps;
    end;
    FBranch := Within(Outside, Branch);
  end;
end;

procedure TTySymbolScanner.CloseCondition;
begin
  if FConditions = nil then
    Exit;
  FBranch := FConditions[High(FConditions)].Outside;
  SetLength(FConditions, Length(FConditions) - 1);
end;

function IncludedName(const ARest: string): string;
begin
  Result := ARest;
  if (Length(Result) > 1) and (Result[1] = '''') then
    Result := Copy(Result, 2, Pos('''', Copy(Result, 2, MaxInt)) - 1);
  if (Result <> '') and (Result[1] in ['%', '+', '-']) then
    Result := '';
end;

procedure TTySymbolScanner.ReadDirective(const ADirective: UnicodeString;
  ADepth: Integer; out AStops: Boolean);
var
  Rest, Word: string;
begin
  AStops := False;
  SplitDirective(ADirective, Word, Rest);
  case Word of
    'define': Define(FirstWord(Rest), True);
    'undef': Define(FirstWord(Rest), False);
    'ifdef': OpenCondition(BranchFor(FirstWord(Rest), True));
    'ifndef': OpenCondition(BranchFor(FirstWord(Rest), False));
    'if', 'ifopt', 'ifc': OpenCondition(tbPerhaps);
    'else', 'elsec': TurnCondition(True);
    'elseif', 'elifdef', 'elifndef', 'elifc': TurnCondition(False);
    'endif', 'ifend', 'endc': CloseCondition;
    'i', 'include':
      if FBranch <> tbSkipped then
        ReadInclude(IncludedName(Rest), ADepth, AStops);
  end;
end;

procedure TTySymbolScanner.ReadDirectives(const AText: UnicodeString;
  ADepth: Integer; out AStops: Boolean);
var
  First, Last: Integer;
begin
  AStops := False;
  First := 1;
  while (First <= Length(AText)) and not AStops do
  begin
    Last := First;
    while (Last < Length(AText)) and (AText[Last] <> '}') and
      ((AText[Last] <> '*') or (AText[Last + 1] <> ')')) do
      Inc(Last);
    if AText[Last] = '*' then
      Inc(Last);
    ReadDirective(Copy(AText, First, Last - First + 1), ADepth, AStops);
    First := Last + 1;
  end;
end;

procedure TTySymbolScanner.ReadInclude(const AName: string;
  ADepth: Integer; out AStops: Boolean);
var
  Path: string;
  Text: UnicodeString;
begin
  AStops := False;
  if not Assigned(FInclude) or (ADepth >= DeepestInclude) or
    (AName = '') or not FInclude(AName, Path, Text) then
    Exit;
  SetLength(FTexts, Length(FTexts) + 1);
  FTexts[High(FTexts)] := Text;
  SetLength(FResult.Includes, Length(FResult.Includes) + 1);
  FResult.Includes[High(FResult.Includes)] := Path;
  Read(High(FTexts), ADepth + 1, AStops);
end;

procedure TTySymbolScanner.AddTokens(const ALine: UnicodeString; ASource,
  AStart, ALine_, ADepth: Integer; var AState: Integer; out AStops: Boolean);

  procedure Take(AKind: TTyTokenKind; AColumn, ALength: Integer;
    const ALow: string);
  begin
    if FCount = Length(FTokens) then
      SetLength(FTokens, FCount * 2 + 256);
    FTokens[FCount].Kind := AKind;
    FTokens[FCount].Start := AStart + AColumn - 1;
    FTokens[FCount].Length := ALength;
    FTokens[FCount].Line := ALine_;
    FTokens[FCount].Column := AColumn;
    FTokens[FCount].Source := ASource;
    FTokens[FCount].Low := ALow;
    Inc(FCount);
  end;

var
  Index: Integer;
  Token: TTyToken;
  Word: string;
begin
  AStops := False;
  for Token in FLexer.Tokenize(ALine, AState, AState) do
  begin
    if (FBranch = tbSkipped) and (Token.Kind <> tkDirective) then
      Continue;
    case Token.Kind of
      tkKeyword:
        begin
          Word := LowerCase(UTF8Encode(Copy(ALine, Token.Start,
            Token.Length)));
          Take(tkKeyword, Token.Start, Token.Length, Word);
          if FInterfaceOnly and (Word = 'implementation') then
          begin
            AStops := True;
            Exit;
          end;
        end;
      tkIdentifier:
        Take(tkIdentifier, Token.Start, Token.Length, '');
      tkSymbol:
        for Index := 0 to Token.Length - 1 do
          Take(tkSymbol, Token.Start + Index, 1,
            UTF8Encode(ALine[Token.Start + Index]));
      tkString, tkNumber:
        Take(Token.Kind, Token.Start, Token.Length, '');
      tkDirective:
        begin
          ReadDirectives(Copy(ALine, Token.Start, Token.Length), ADepth,
            AStops);
          if AStops then
            Exit;
        end;
    end;
  end;
end;

procedure TTySymbolScanner.Read(ASource, ADepth: Integer;
  out AStops: Boolean);
var
  Finish, Line, Start, State, Stop: Integer;
  Text: UnicodeString;
begin
  AStops := False;
  Text := FTexts[ASource];
  Finish := Length(Text);
  Start := 1;
  Line := 0;
  State := 0;
  while Start <= Finish do
  begin
    Stop := Start;
    while (Stop <= Finish) and (Text[Stop] <> #10) and
      (Text[Stop] <> #13) do
      Inc(Stop);
    Inc(Line);
    AddTokens(Copy(Text, Start, Stop - Start), ASource, Start, Line, ADepth,
      State, AStops);
    if AStops then
      Exit;
    if (Stop < Finish) and (Text[Stop] = #13) and
      (Text[Stop + 1] = #10) then
      Inc(Stop);
    Start := Stop + 1;
  end;
end;

function TTySymbolScanner.Done: Boolean;
begin
  Result := FAt >= FCount;
end;

procedure TTySymbolScanner.Step;
begin
  Inc(FAt);
end;

function TTySymbolScanner.Is_(const AWord: string): Boolean;
begin
  Result := (FAt < FCount) and (FTokens[FAt].Low = AWord);
end;

function TTySymbolScanner.NextIs(const AWord: string): Boolean;
begin
  Result := (FAt + 1 < FCount) and (FTokens[FAt + 1].Low = AWord);
end;

function TTySymbolScanner.IsName: Boolean;
begin
  Result := (FAt < FCount) and (FTokens[FAt].Kind = tkIdentifier);
end;

function TTySymbolScanner.Raw: string;
begin
  Result := UTF8Encode(Copy(FTexts[FTokens[FAt].Source],
    FTokens[FAt].Start, FTokens[FAt].Length));
  if (Result <> '') and (Result[1] = '&') then
    Delete(Result, 1, 1);
end;

procedure TTySymbolScanner.Add(const AName, AOwner: string;
  AKind: TTySymbolKind; AToken: Integer);
begin
  if AName = '' then
    Exit;
  if FKnown = Length(FResult.Symbols) then
    SetLength(FResult.Symbols, FKnown * 2 + 64);
  FResult.Symbols[FKnown].Name := AName;
  FResult.Symbols[FKnown].Owner := AOwner;
  FResult.Symbols[FKnown].Kind := AKind;
  FResult.Symbols[FKnown].Line := FTokens[AToken].Line;
  FResult.Symbols[FKnown].Column := FTokens[AToken].Column;
  FResult.Symbols[FKnown].Source := FTokens[AToken].Source;
  FResult.Symbols[FKnown].InInterface := FInInterface;
  FResult.Symbols[FKnown].TakesParameters := (AKind in [sykRoutine,
    sykMethod]) and Is_('(');
  Inc(FKnown);
end;

procedure TTySymbolScanner.SkipGeneric;
var
  Depth: Integer;
begin
  if not Is_('<') then
    Exit;
  Depth := 0;
  while not Done do
  begin
    if Is_('<') then
      Inc(Depth)
    else if Is_('>') then
      Dec(Depth)
    else if Is_(';') and (Depth = 1) and not NextIs('>') and
      (FAt + 1 < FCount) and (FTokens[FAt + 1].Kind = tkKeyword) then
      Exit;
    Step;
    if Depth = 0 then
      Exit;
  end;
end;

function TTySymbolScanner.QualifiedName(out ALast: Integer;
  out ADotted: Boolean): string;
begin
  Result := '';
  ADotted := False;
  ALast := FAt;
  while IsName or ((Result <> '') and not Done and
    (FTokens[FAt].Kind = tkKeyword)) do
  begin
    ALast := FAt;
    Result := Raw;
    Step;
    SkipGeneric;
    if not Is_('.') then
      Exit;
    ADotted := True;
    Step;
  end;
end;

procedure TTySymbolScanner.SkipPast(const AWord: string);
var
  Depth: Integer;
begin
  Depth := 0;
  while not Done do
  begin
    if Is_('(') or Is_('[') then
      Inc(Depth)
    else if Is_(')') or Is_(']') then
    begin
      if Depth > 0 then
        Dec(Depth);
    end
    else if (Depth = 0) and Is_(AWord) then
    begin
      Step;
      Exit;
    end
    else if (Depth = 0) and Is_('record') then
    begin
      SkipRecord;
      Continue;
    end
    else if OneOf(FTokens[FAt].Low, ' implementation initialization ' +
      'finalization ') then
      Exit;
    Step;
  end;
end;

procedure TTySymbolScanner.SkipRecord;
var
  Depth: Integer;
begin
  Depth := 0;
  while not Done do
  begin
    if Is_('record') then
      Inc(Depth)
    else if Is_('end') then
      Dec(Depth)
    else if Is_('implementation') then
      Exit;
    Step;
    if Depth = 0 then
      Exit;
  end;
end;

procedure TTySymbolScanner.SkipTypeOf;
begin
  SkipPast(';');
end;

procedure TTySymbolScanner.ScanEnum;
var
  Depth: Integer;
begin
  Step;
  while not Done and not Is_(')') do
  begin
    if IsName then
      Add(Raw, '', sykEnumValue, FAt);
    Depth := 0;
    while not Done do
    begin
      if Is_('(') then
        Inc(Depth)
      else if Is_(')') then
      begin
        if Depth = 0 then
          Break;
        Dec(Depth);
      end
      else if Is_(',') and (Depth = 0) then
      begin
        Step;
        Break;
      end
      else if Is_(';') then
        Exit;
      Step;
    end;
  end;
  SkipPast(';');
end;

procedure TTySymbolScanner.ScanProperty(const AOwner: string);
var
  Found: TTyScannedProperty;
  Place: string;

  function IsRead: Boolean;
  begin
    Result := not Done and SameText(Raw, 'read');
  end;

  function Words: string;
  begin
    Result := '';
    while not Done and not Is_(';') and
      not OneOf(LowerCase(Raw), PropertyWords) do
    begin
      if (Result <> '') and IsName and
        (Result[Length(Result)] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
        Result := Result + ' ';
      Result := Result + Raw;
      Step;
    end;
  end;

begin
  Add(Raw, AOwner, sykProperty, FAt);
  Found := Default(TTyScannedProperty);
  Found.Name := Raw;
  Found.Owner := AOwner;
  Step;
  Found.IsIndexed := Is_('[');
  if Found.IsIndexed then
  begin
    while not Done and not Is_(']') do
      Step;
    if not Done then
      Step;
  end;
  if not Is_(':') then
    Exit;
  Step;
  Found.TypeName := Words;
  Place := '';
  while not Done and not Is_(';') and not IsRead do
    if SameText(Raw, 'index') then
    begin
      Step;
      Place := '(' + Words + ')';
    end
    else
      Step;
  if not IsRead then
    Exit;
  Step;
  Found.Reader := Words + Place;
  if not Done and SameText(Raw, 'write') then
  begin
    Step;
    Found.Writer := Words + Place;
  end;
  FResult.Properties := Concat(FResult.Properties, [Found]);
end;

procedure TTySymbolScanner.ScanMembers(const AOwner: string);
var
  Depth, First, LabelDepth, Last: Integer;
  Dotted, InVariant: Boolean;
  Name: string;
begin
  Depth := 0;
  LabelDepth := 0;
  InVariant := False;
  while not Done do
  begin
    if Is_('end') then
    begin
      Step;
      if Is_(';') then
        Step;
      Exit;
    end;
    if OneOf(FTokens[FAt].Low, ' implementation initialization ') then
      Exit;
    if OneOf(FTokens[FAt].Low, RoutineWords) then
    begin
      Step;
      Name := QualifiedName(Last, Dotted);
      if not Dotted then
        Add(Name, AOwner, sykMethod, Last);
      SkipPast(';');
    end
    else if Is_('property') then
    begin
      Step;
      if IsName then
        ScanProperty(AOwner);
      SkipPast(';');
    end
    else if Is_('case') then
    begin
      Step;
      if IsName and NextIs(':') then
        Add(Raw, AOwner, sykField, FAt);
      while not Done and not Is_('of') do
        Step;
      InVariant := True;
      LabelDepth := Depth;
    end
    else if InVariant and Is_('(') then
    begin
      Inc(Depth);
      Step;
    end
    else if InVariant and Is_(')') then
    begin
      Dec(Depth);
      if LabelDepth > Depth then
        LabelDepth := Depth;
      Step;
    end
    else if Is_('[') then
    begin
      while not Done and not Is_(']') do
        Step;
      Step;
    end
    else if IsName and (not InVariant or (Depth > LabelDepth)) then
    begin
      First := FAt;
      Name := Raw;
      if NextIs(',') then
      begin
        Add(Name, AOwner, sykField, FAt);
        Inc(FAt, 2);
      end
      else if NextIs(':') then
      begin
        Add(Name, AOwner, sykField, FAt);
        Inc(FAt, 2);
        while not Done and not Is_(';') and not Is_('end') and
          not Is_(')') do
          if Is_('record') then
            SkipRecord
          else if Is_('(') then
          begin
            while not Done and not Is_(')') do
              Step;
            Step;
          end
          else
            Step;
      end
      else if NextIs('=') then
      begin
        Inc(FAt, 2);
        if Is_('packed') then
          Step;
        if Is_('class') or Is_('record') or Is_('object') or
          Is_('interface') then
          ScanStructure(AOwner + '.' + Name, First, sykClass)
        else
        begin
          Add(Name, AOwner, sykConstant, First);
          SkipPast(';');
        end;
      end
      else
        Step;
    end
    else
      Step;
  end;
end;

procedure TTySymbolScanner.ScanStructure(const AName: string;
  AToken: Integer; AKind: TTySymbolKind);
var
  Dot: Integer;
begin
  Step;
  if Is_(';') then
  begin
    Step;
    Exit;
  end;
  Dot := LastDelimiter('.', AName);
  Add(Copy(AName, Dot + 1, MaxInt), Copy(AName, 1, Dot - 1), AKind, AToken);
  if Is_('of') then
  begin
    SkipPast(';');
    Exit;
  end;
  while IsName or Is_('for') or Is_('.') do
  begin
    if NextIs(':') or NextIs(',') or NextIs('=') then
      Break;
    Step;
  end;
  if Is_('(') then
  begin
    while not Done and not Is_(')') do
      Step;
    Step;
  end;
  while IsName and not NextIs(':') and not NextIs(',') and
    not NextIs('=') or Is_('for') or Is_('.') do
    Step;
  if Is_(';') then
  begin
    Step;
    Exit;
  end;
  ScanMembers(AName);
end;

procedure TTySymbolScanner.ScanType;
var
  First: Integer;
  Name: string;
begin
  First := FAt;
  Name := Raw;
  Step;
  SkipGeneric;
  if not Is_('=') then
  begin
    SkipPast(';');
    Exit;
  end;
  Step;
  while Is_('packed') or Is_('type') do
    Step;
  if Is_('class') or Is_('object') then
    ScanStructure(Name, First, sykClass)
  else if Is_('interface') or Is_('dispinterface') then
    ScanStructure(Name, First, sykInterface)
  else if Is_('record') then
    ScanStructure(Name, First, sykRecord)
  else
  begin
    Add(Name, '', sykType, First);
    if Is_('(') then
      ScanEnum
    else
      SkipTypeOf;
  end;
end;

procedure TTySymbolScanner.ScanTypes;
begin
  while not Done do
    if IsName then
      ScanType
    else if Is_('generic') or Is_('[') or Is_(']') or Is_(';') or
      (FTokens[FAt].Kind in [tkString, tkNumber]) then
      Step
    else
      Exit;
end;

procedure TTySymbolScanner.ScanConstants(AKind: TTySymbolKind);
begin
  while IsName do
  begin
    Add(Raw, '', AKind, FAt);
    SkipPast(';');
  end;
end;

procedure TTySymbolScanner.ScanVariables;
begin
  while IsName do
  begin
    Add(Raw, '', sykVariable, FAt);
    Step;
    if Is_(',') then
      Step
    else
      SkipPast(';');
  end;
end;

procedure TTySymbolScanner.SkipBlock;
var
  Depth: Integer;
begin
  Depth := 0;
  repeat
    if Is_('begin') or Is_('case') or Is_('try') or Is_('asm') then
      Inc(Depth)
    else if Is_('end') then
      Dec(Depth);
    Step;
  until Done or (Depth = 0) or Is_('implementation');
end;

procedure TTySymbolScanner.SkipBody;
var
  Depth, Waiting: Integer;
begin
  Waiting := 1;
  Depth := 0;
  while not Done and (Waiting > 0) do
  begin
    if Depth = 0 then
    begin
      if OneOf(FTokens[FAt].Low, ' implementation initialization ' +
        'finalization ') then
        Exit;
      if Is_('begin') or Is_('asm') then
        Depth := 1
      else if Is_('record') then
      begin
        SkipRecord;
        Continue;
      end
      else if OneOf(FTokens[FAt].Low, RoutineWords) and (FAt > 0) and
        not OneOf(FTokens[FAt - 1].Low, ' = : to , ( ') then
      begin
        Inc(Waiting);
        Step;
        SkipPast(';');
        while IsName and NextIs(';') do
        begin
          if SameText(Raw, 'forward') or SameText(Raw, 'external') then
            Dec(Waiting);
          Inc(FAt, 2);
        end;
        Continue;
      end;
    end
    else if (FAt > 0) and (FTokens[FAt - 1].Low = '.') then
    begin
    end
    else if Is_('begin') or Is_('case') or Is_('try') or Is_('asm') then
      Inc(Depth)
    else if Is_('end') then
    begin
      Dec(Depth);
      if Depth = 0 then
        Dec(Waiting);
    end;
    Step;
  end;
  if Is_(';') then
    Step;
end;

procedure TTySymbolScanner.ScanRoutine;
var
  Dotted, HasBody: Boolean;
  Last: Integer;
  Name: string;
begin
  Step;
  Name := QualifiedName(Last, Dotted);
  if not Dotted then
    Add(Name, '', sykRoutine, Last);
  SkipPast(';');
  HasBody := not FInInterface;
  while IsName and not Done do
  begin
    if SameText(Raw, 'forward') or SameText(Raw, 'external') then
      HasBody := False;
    SkipPast(';');
  end;
  while Is_('inline') or Is_('overload') or Is_('static') or
    Is_('virtual') or Is_('abstract') or Is_('override') do
    SkipPast(';');
  if HasBody then
    SkipBody;
end;

procedure TTySymbolScanner.ScanUses;
var
  Name: string;
begin
  Step;
  while not Done and not Is_(';') do
  begin
    Name := '';
    while not Done and not Is_(',') and not Is_(';') and not Is_('in') do
    begin
      Name := Name + Raw;
      Step;
    end;
    while not Done and not Is_(',') and not Is_(';') do
      Step;
    if Is_(',') then
      Step;
    if Name = '' then
      Continue;
    SetLength(FResult.UsedUnits, Length(FResult.UsedUnits) + 1);
    FResult.UsedUnits[High(FResult.UsedUnits)] := Name;
  end;
  Step;
end;

procedure TTySymbolScanner.ScanHeading;
var
  First: Integer;
begin
  if not (Is_('unit') or Is_('program') or Is_('library') or
    (IsName and SameText(Raw, 'package'))) then
    Exit;
  FResult.IsUnit := Is_('unit');
  Step;
  First := FAt;
  while not Done and not Is_(';') and not Is_('(') do
  begin
    FResult.UnitName := FResult.UnitName + Raw;
    Step;
  end;
  if First < FCount then
  begin
    FInInterface := True;
    Add(FResult.UnitName, '', sykUnit, First);
  end;
  FInInterface := False;
  SkipPast(';');
end;

procedure TTySymbolScanner.ScanDeclarations;
var
  Started: Integer;
begin
  while not Done do
  begin
    Started := FAt;
    if Is_('interface') then
    begin
      FInInterface := True;
      Step;
    end
    else if Is_('implementation') then
    begin
      FInInterface := False;
      Step;
    end
    else if FInInterface and (Is_('begin') or Is_('asm')) then
      SkipBlock
    else if Is_('initialization') or Is_('finalization') or
      Is_('begin') then
      Exit
    else if Is_('type') then
    begin
      Step;
      ScanTypes;
    end
    else if Is_('const') or Is_('resourcestring') then
    begin
      Step;
      ScanConstants(sykConstant);
    end
    else if Is_('var') or Is_('threadvar') then
    begin
      Step;
      ScanVariables;
    end
    else if Is_('uses') then
      ScanUses
    else if Is_('label') or Is_('exports') or Is_('property') then
      SkipPast(';')
    else if OneOf(FTokens[FAt].Low, RoutineWords) then
      ScanRoutine
    else
      Step;
    if FAt = Started then
      Step;
  end;
end;

function TTySymbolScanner.Run: TTyScannedUnit;
var
  Stops: Boolean;
begin
  Read(0, 0, Stops);
  ScanHeading;
  if not FResult.IsUnit then
    FInInterface := False;
  ScanDeclarations;
  SetLength(FResult.Symbols, FKnown);
  Result := FResult;
end;

function ScanSymbols(const AText: UnicodeString;
  AInterfaceOnly: Boolean; AInclude: TTyIncludeReader): TTyScannedUnit;
var
  Scanner: TTySymbolScanner;
begin
  Scanner := TTySymbolScanner.Create(AText, AInterfaceOnly, AInclude);
  try
    Result := Scanner.Run;
  finally
    Scanner.Free;
  end;
end;

end.
