unit tyfpcode.lang.tryblocks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.nearnames;

function SameTryBlock(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer): Boolean;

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
    FOpen: array of TTyOpenBlock;
    procedure Take(const AWord: string);
  public
    function Path: string;
    procedure Read(const ALine: UnicodeString; ALexer: TTyLineLexer;
      var AState: Integer);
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
begin
  for Token in ALexer.Tokenize(ALine, AState, AState) do
    if Token.Kind in [tkKeyword, tkIdentifier] then
      Take(LowerCase(UTF8Encode(Copy(ALine, Token.Start, Token.Length))));
end;

function TTyBlockReader.Path: string;
var
  Block: TTyOpenBlock;
begin
  Result := '';
  for Block in FOpen do
    if Block.Number > 0 then
      Result := Result + IntToStr(Block.Number) +
        BoolToStr(Block.IsHandler, 'h', 'b');
end;

function SameTryBlock(AReadLine: TTyLineReader; ALineCount, AFrom,
  ATo: Integer): Boolean;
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
        Start := Reader.Path;
      Reader.Read(AReadLine(Index), Lexer, State);
    end;
    if First = Last then
      Start := Reader.Path;
    Result := Start = Reader.Path;
  finally
    Reader.Free;
    Lexer.Free;
  end;
end;

end.
