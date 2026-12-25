unit tyfpcode.lang.nearnames;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.symbolscan;

type
  TTyNearName = record
    Name: string;
    Kind: TTySymbolKind;
    Declaration: string;
    TakesParameters: Boolean;
  end;

  TTyNearNames = array of TTyNearName;

  TTyNearPlace = record
    Owner: string;
    Names: TTyNearNames;
  end;

  TTyLineReader = function(AIndex: Integer): UnicodeString of object;

const
  FurthestHeading = 6000;

function NamesNear(AReadLine: TTyLineReader; ALine,
  AColumn: Integer): TTyNearPlace;

implementation

uses
  tyfpcode.core.lexer, tyfpcode.core.lexpascal;

const
  RoutineWords = ' procedure function constructor destructor operator ';
  BlockWords = ' begin case try asm ';
  SectionWords = ' var threadvar const resourcestring type label ';
  UnitWords = ' unit program library interface implementation ' +
    'initialization finalization ';
  ModifierWords = ' const var out constref ';
  NoBodyWords = ' forward external ';
  DirectiveWords = ' overload inline static virtual abstract override ' +
    'reintroduce dynamic cdecl stdcall register pascal safecall winapi ' +
    'message forward external assembler nostackframe platform deprecated ' +
    'experimental unimplemented varargs export far near public alias ' +
    'interrupt local iocheck final ';
  SelfName = 'Self';
  ResultName = 'Result';

type
  TTyNearToken = record
    Kind: TTyTokenKind;
    Text: string;
    Low: string;
    Apart: Boolean;
  end;

  TTyNearScope = record
    First: Integer;
    Depth: Integer;
  end;

  TTyNearReader = class
  private
    FAt: Integer;
    FCount: Integer;
    FKnown: Integer;
    FNames: TTyNearNames;
    FOwner: string;
    FScopes: array of TTyNearScope;
    FTokens: array of TTyNearToken;
    function Done: Boolean;
    function InBody: Boolean;
    function Is_(const AWord: string): Boolean;
    function IsName: Boolean;
    function OneOf(const AWords: string): Boolean;
    function OpensRoutine: Boolean;
    function TypeText(const AStops: string): string;
    procedure Add(const AName, AType: string; AKind: TTySymbolKind);
    procedure CloseScope;
    procedure ReadBody;
    procedure ReadConstant;
    procedure ReadHeading;
    procedure ReadParameters;
    procedure ReadSection;
    procedure ReadType;
    procedure ReadVariables(const AStops: string);
    procedure SkipDirectives(out AHasBody: Boolean);
    procedure SkipPast(const AWord: string);
  public
    procedure Take(const ALine: UnicodeString; ALexer: TTyLineLexer;
      var AState: Integer);
    function Run: TTyNearPlace;
  end;

function Holds(const AWords, AWord: string): Boolean; inline;
begin
  Result := (AWord <> '') and (Pos(' ' + AWord + ' ', AWords) > 0);
end;

procedure TTyNearReader.Take(const ALine: UnicodeString;
  ALexer: TTyLineLexer; var AState: Integer);
var
  Ended, Index: Integer;
  Token: TTyToken;

  procedure Put(AKind: TTyTokenKind; AStart, ALength: Integer);
  begin
    if FCount = Length(FTokens) then
      SetLength(FTokens, FCount * 2 + 256);
    FTokens[FCount].Kind := AKind;
    FTokens[FCount].Text := UTF8Encode(Copy(ALine, AStart, ALength));
    FTokens[FCount].Low := '';
    if AKind in [tkKeyword, tkIdentifier, tkSymbol] then
      FTokens[FCount].Low := LowerCase(FTokens[FCount].Text);
    FTokens[FCount].Apart := AStart > Ended;
    Ended := AStart + ALength;
    Inc(FCount);
  end;

begin
  Ended := 0;
  for Token in ALexer.Tokenize(ALine, AState, AState) do
    case Token.Kind of
      tkKeyword, tkIdentifier, tkString, tkNumber:
        Put(Token.Kind, Token.Start, Token.Length);
      tkSymbol:
        for Index := 0 to Token.Length - 1 do
          Put(tkSymbol, Token.Start + Index, 1);
    end;
end;

function TTyNearReader.Done: Boolean;
begin
  Result := FAt >= FCount;
end;

function TTyNearReader.Is_(const AWord: string): Boolean;
begin
  Result := not Done and (FTokens[FAt].Low = AWord);
end;

function TTyNearReader.IsName: Boolean;
begin
  Result := not Done and (FTokens[FAt].Kind = tkIdentifier);
end;

function TTyNearReader.OneOf(const AWords: string): Boolean;
begin
  Result := not Done and Holds(AWords, FTokens[FAt].Low);
end;

function TTyNearReader.OpensRoutine: Boolean;
begin
  Result := OneOf(RoutineWords) and ((FAt = 0) or
    not Holds(' = : of to ( , ', FTokens[FAt - 1].Low));
end;

function TTyNearReader.InBody: Boolean;
begin
  Result := (FScopes <> nil) and (FScopes[High(FScopes)].Depth > 0);
end;

procedure TTyNearReader.Add(const AName, AType: string;
  AKind: TTySymbolKind);
begin
  if AName = '' then
    Exit;
  if FKnown = Length(FNames) then
    SetLength(FNames, FKnown * 2 + 32);
  FNames[FKnown].Name := AName;
  FNames[FKnown].Kind := AKind;
  FNames[FKnown].Declaration := AName;
  FNames[FKnown].TakesParameters := (AKind = sykRoutine) and Is_('(');
  if AType <> '' then
    FNames[FKnown].Declaration := AName + ': ' + AType;
  Inc(FKnown);
end;

procedure TTyNearReader.CloseScope;
begin
  if FScopes = nil then
    Exit;
  FKnown := FScopes[High(FScopes)].First;
  SetLength(FScopes, Length(FScopes) - 1);
end;

procedure TTyNearReader.SkipPast(const AWord: string);
begin
  TypeText(' ' + AWord + ' ');
  if Is_(AWord) then
    Inc(FAt);
end;

function TTyNearReader.TypeText(const AStops: string): string;
var
  Depth, Records: Integer;
begin
  Result := '';
  Depth := 0;
  Records := 0;
  while not Done do
  begin
    if (Depth = 0) and (Records = 0) and (OneOf(AStops) or
      Is_('begin') or Is_('implementation')) then
      Exit;
    if Is_('(') or Is_('[') then
      Inc(Depth)
    else if (Is_(')') or Is_(']')) and (Depth > 0) then
      Dec(Depth)
    else if Is_('record') then
      Inc(Records)
    else if Is_('end') then
    begin
      if Records = 0 then
        Exit;
      Dec(Records);
    end;
    if (Result <> '') and FTokens[FAt].Apart then
      Result := Result + ' ';
    Result := Result + FTokens[FAt].Text;
    Inc(FAt);
  end;
end;

procedure TTyNearReader.ReadVariables(const AStops: string);
var
  First, Index: Integer;
  Text: string;
begin
  First := FKnown;
  while IsName do
  begin
    Add(FTokens[FAt].Text, '', sykVariable);
    Inc(FAt);
    if Is_(',') then
      Inc(FAt);
  end;
  if not Is_(':') then
    Exit;
  Inc(FAt);
  Text := TypeText(AStops + ' = ');
  for Index := First to FKnown - 1 do
    FNames[Index].Declaration := FNames[Index].Name + ': ' + Text;
  if Is_('=') then
    TypeText(AStops);
end;

procedure TTyNearReader.ReadParameters;
begin
  Inc(FAt);
  while not Done and not Is_(')') do
    if OneOf(ModifierWords) then
      Inc(FAt)
    else if IsName then
    begin
      ReadVariables(' ; ) ');
      if Is_(';') then
        Inc(FAt);
    end
    else
      Inc(FAt);
  Inc(FAt);
end;

procedure TTyNearReader.SkipDirectives(out AHasBody: Boolean);
begin
  AHasBody := True;
  while OneOf(DirectiveWords) do
  begin
    if OneOf(NoBodyWords) then
      AHasBody := False;
    SkipPast(';');
  end;
end;

procedure TTyNearReader.ReadHeading;
var
  HasBody, IsFunction: Boolean;
  Name, Owner: string;
  Scope: TTyNearScope;
begin
  IsFunction := Is_('function');
  Inc(FAt);
  Name := '';
  Owner := '';
  while not Done and ((FTokens[FAt].Kind = tkIdentifier) or
    (FTokens[FAt].Kind = tkKeyword)) do
  begin
    if Name <> '' then
      if Owner = '' then
        Owner := Name
      else
        Owner := Owner + '.' + Name;
    Name := FTokens[FAt].Text;
    Inc(FAt);
    if Is_('<') then
    begin
      while not Done and not Is_('>') do
        Inc(FAt);
      Inc(FAt);
    end;
    if not Is_('.') then
      Break;
    Inc(FAt);
  end;
  if FScopes = nil then
    FOwner := Owner
  else
    Add(Name, '', sykRoutine);
  Scope.First := FKnown;
  Scope.Depth := 0;
  SetLength(FScopes, Length(FScopes) + 1);
  FScopes[High(FScopes)] := Scope;
  if (Owner <> '') and (Length(FScopes) = 1) then
    Add(SelfName, Owner, sykVariable);
  if Is_('(') then
    ReadParameters;
  if Is_(':') then
  begin
    Inc(FAt);
    Name := TypeText(' ; ');
    if IsFunction then
      Add(ResultName, Name, sykVariable);
  end;
  SkipPast(';');
  SkipDirectives(HasBody);
  if not HasBody then
    CloseScope;
end;

procedure TTyNearReader.ReadConstant;
var
  Name, Text: string;
begin
  Name := FTokens[FAt].Text;
  Text := '';
  Inc(FAt);
  if Is_(':') then
  begin
    Inc(FAt);
    Text := TypeText(' = ; ');
  end;
  Add(Name, Text, sykConstant);
  SkipPast(';');
end;

procedure TTyNearReader.ReadType;
begin
  Add(FTokens[FAt].Text, '', sykType);
  SkipPast(';');
end;

procedure TTyNearReader.ReadSection;
var
  Section: string;
begin
  Section := FTokens[FAt].Low;
  Inc(FAt);
  while IsName do
    case Section of
      'const', 'resourcestring': ReadConstant;
      'type': ReadType;
    else
      ReadVariables(' ; ');
      if Is_(';') then
        Inc(FAt)
      else if not Is_(':') then
        Exit;
    end;
end;

procedure TTyNearReader.ReadBody;
begin
  if (FAt > 0) and (FTokens[FAt - 1].Low = '.') then
  begin
  end
  else if OneOf(BlockWords) then
    Inc(FScopes[High(FScopes)].Depth)
  else if Is_('end') then
  begin
    Dec(FScopes[High(FScopes)].Depth);
    if FScopes[High(FScopes)].Depth = 0 then
      CloseScope;
  end;
  Inc(FAt);
end;

function TTyNearReader.Run: TTyNearPlace;
var
  Index, Kept: Integer;
  Known: TStringList;
begin
  Result := Default(TTyNearPlace);
  while not Done do
    if InBody then
      ReadBody
    else if OpensRoutine then
      ReadHeading
    else if FScopes = nil then
      Inc(FAt)
    else if OneOf(SectionWords) then
      ReadSection
    else if Is_('begin') or Is_('asm') then
    begin
      Inc(FScopes[High(FScopes)].Depth);
      Inc(FAt);
    end
    else
      Inc(FAt);
  if FScopes = nil then
    Exit;
  Result.Owner := FOwner;
  SetLength(FNames, FKnown);
  Known := TStringList.Create;
  try
    Known.UseLocale := False;
    Known.Sorted := True;
    Kept := FKnown;
    for Index := FKnown - 1 downto 0 do
      if Known.IndexOf(LowerCase(FNames[Index].Name)) < 0 then
      begin
        Known.Add(LowerCase(FNames[Index].Name));
        Dec(Kept);
        FNames[Kept] := FNames[Index];
      end;
  finally
    Known.Free;
  end;
  Result.Names := Copy(FNames, Kept, FKnown - Kept);
end;

function FirstWord(const ALine: UnicodeString; out ANext: string): string;
var
  Index: Integer;

  function Word: string;
  var
    Start: Integer;
  begin
    while (Index <= Length(ALine)) and (ALine[Index] = ' ') do
      Inc(Index);
    Start := Index;
    while (Index <= Length(ALine)) and (Ord(ALine[Index]) < 128) and
      (Char(ALine[Index]) in ['A'..'Z', 'a'..'z']) do
      Inc(Index);
    Result := LowerCase(UTF8Encode(Copy(ALine, Start, Index - Start)));
  end;

begin
  Index := 1;
  Result := Word;
  ANext := Word;
end;

function HeadingAbove(AReadLine: TTyLineReader; ALine: Integer): Integer;
var
  Index, Last: Integer;
  Line: UnicodeString;
  Next, Word: string;
begin
  Result := -1;
  Last := ALine - FurthestHeading;
  if Last < 0 then
    Last := 0;
  for Index := ALine downto Last do
  begin
    Line := AReadLine(Index);
    if (Line = '') or (Line[1] <= ' ') then
      Continue;
    Word := FirstWord(Line, Next);
    if Holds(RoutineWords, Word) or ((Word = 'class') and
      Holds(RoutineWords, Next)) then
      Exit(Index);
    if Holds(UnitWords, Word) then
      Exit;
  end;
end;

function WithoutLastWord(const ALine: UnicodeString): UnicodeString;
var
  Last: Integer;
begin
  Last := Length(ALine);
  while (Last > 0) and ((Ord(ALine[Last]) > 127) or
    (Char(ALine[Last]) in ['A'..'Z', 'a'..'z', '0'..'9', '_'])) do
    Dec(Last);
  Result := Copy(ALine, 1, Last);
end;

function NamesNear(AReadLine: TTyLineReader; ALine,
  AColumn: Integer): TTyNearPlace;
var
  First, Index, State: Integer;
  Lexer: TTyLineLexer;
  Reader: TTyNearReader;
begin
  Result := Default(TTyNearPlace);
  First := HeadingAbove(AReadLine, ALine);
  if First < 0 then
    Exit;
  Lexer := LineLexerForFile('a.pas');
  State := 0;
  Reader := TTyNearReader.Create;
  try
    for Index := First to ALine - 1 do
      Reader.Take(AReadLine(Index), Lexer, State);
    Reader.Take(WithoutLastWord(Copy(AReadLine(ALine), 1, AColumn)),
      Lexer, State);
    Result := Reader.Run;
  finally
    Reader.Free;
  end;
end;

end.
