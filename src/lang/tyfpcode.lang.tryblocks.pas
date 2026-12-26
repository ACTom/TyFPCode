unit tyfpcode.lang.tryblocks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.nearnames;

function SameTryBlock(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer): Boolean;
function SameHandler(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer): Boolean;
function BeginsStatement(AReadLine: TTyLineReader; ALineCount,
  ALine: Integer): Boolean;

implementation

uses
  tyfpcode.core.lexer, tyfpcode.core.lexpascal;

type
  TTyOpenBlock = record
    Number: Integer;
    IsHandler: Boolean;
  end;

  TTyBlockReader = class
  private
    FCount: Integer;
    FFirst: string;
    FLast: string;
    FOpen: array of TTyOpenBlock;
    procedure Take(const AWord: string);
  public
    function Path(AHandlersOnly: Boolean): string;
    procedure Read(const ALine: UnicodeString; ALexer: TTyLineLexer;
      var AState: Integer);
    property FirstWord: string read FFirst;
    property LastWord: string read FLast;
  end;

procedure TTyBlockReader.Take(const AWord: string);
begin
  case AWord of
    'begin', 'case', 'asm', 'try':
      begin
        SetLength(FOpen, Length(FOpen) + 1);
        FOpen[High(FOpen)] := Default(TTyOpenBlock);
        if AWord <> 'try' then
          Exit;
        Inc(FCount);
        FOpen[High(FOpen)].Number := FCount;
      end;
    'except', 'finally':
      if FOpen <> nil then
        FOpen[High(FOpen)].IsHandler := True;
    'end':
      if FOpen <> nil then
        SetLength(FOpen, Length(FOpen) - 1);
  end;
end;

procedure TTyBlockReader.Read(const ALine: UnicodeString;
  ALexer: TTyLineLexer; var AState: Integer);
var
  Token: TTyToken;
  Word_: string;
begin
  FFirst := '';
  for Token in ALexer.Tokenize(ALine, AState, AState) do
  begin
    Word_ := Trim(LowerCase(UTF8Encode(Copy(ALine, Token.Start,
      Token.Length))));
    if (Word_ = '') or (Token.Kind in [tkComment, tkDirective]) then
      Continue;
    if FFirst = '' then
      FFirst := Word_;
    FLast := Word_;
    if Token.Kind = tkSymbol then
      FLast := Word_[Length(Word_)];
    if Token.Kind in [tkKeyword, tkIdentifier] then
      Take(Word_);
  end;
end;

function TTyBlockReader.Path(AHandlersOnly: Boolean): string;
var
  Block: TTyOpenBlock;
begin
  Result := '';
  for Block in FOpen do
    if (Block.Number > 0) and (Block.IsHandler or not AHandlersOnly) then
      Result := Result + IntToStr(Block.Number) +
        BoolToStr(Block.IsHandler, 'h', 'b');
end;

function IsOnePlace(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer; AHandlersOnly: Boolean): Boolean;
var
  First, Index, Last, State: Integer;
  Lexer: TTyPascalLexer;
  Reader: TTyBlockReader;
  Start: string;
begin
  First := AFrom;
  Last := ATo;
  if First > Last then
  begin
    First := ATo;
    Last := AFrom;
  end;
  Result := (First >= 0) and (Last < ALineCount);
  if not Result then
    Exit;
  State := 0;
  Lexer := TTyPascalLexer.Create;
  Reader := TTyBlockReader.Create;
  try
    for Index := 0 to Last - 1 do
    begin
      if Index = First then
        Start := Reader.Path(AHandlersOnly);
      Reader.Read(AReadLine(Index), Lexer, State);
    end;
    if First = Last then
      Start := Reader.Path(AHandlersOnly);
    Result := Start = Reader.Path(AHandlersOnly);
  finally
    Reader.Free;
    Lexer.Free;
  end;
end;

function SameTryBlock(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer): Boolean;
begin
  Result := IsOnePlace(AReadLine, ALineCount, AFrom, ATo, False);
end;

function SameHandler(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer): Boolean;
begin
  Result := IsOnePlace(AReadLine, ALineCount, AFrom, ATo, True);
end;

function BeginsStatement(AReadLine: TTyLineReader; ALineCount,
  ALine: Integer): Boolean;
const
  Before = ' ; : begin try finally except repeat then else do of asm end ';
  AtStart = ' end until else except finally begin ';
var
  Index, State: Integer;
  Lexer: TTyPascalLexer;
  Reader: TTyBlockReader;
begin
  Result := (ALine >= 0) and (ALine < ALineCount);
  if not Result then
    Exit;
  State := 0;
  Lexer := TTyPascalLexer.Create;
  Reader := TTyBlockReader.Create;
  try
    for Index := 0 to ALine - 1 do
      Reader.Read(AReadLine(Index), Lexer, State);
    Result := (Reader.LastWord = '') or
      (Pos(' ' + Reader.LastWord + ' ', Before) > 0);
    Reader.Read(AReadLine(ALine), Lexer, State);
    Result := Result or (Pos(' ' + Reader.FirstWord + ' ', AtStart) > 0);
  finally
    Reader.Free;
    Lexer.Free;
  end;
end;

end.
