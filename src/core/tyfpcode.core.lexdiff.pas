unit tyfpcode.core.lexdiff;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyDiffLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

function TTyDiffLexer.Name: string;
begin
  Result := 'Diff';
end;

function StartsWith(const ALine, APrefix: UnicodeString): Boolean;
begin
  Result := Copy(ALine, 1, Length(APrefix)) = APrefix;
end;

function TTyDiffLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Kind: TTyTokenKind;
begin
  Builder := Default(TTyTokenBuilder);
  if StartsWith(ALine, '+++') or StartsWith(ALine, '---') then
    Kind := tkHeading
  else if StartsWith(ALine, '@@') then
    Kind := tkDirective
  else if StartsWith(ALine, 'diff ') or StartsWith(ALine, 'index ') then
    Kind := tkKeyword
  else if StartsWith(ALine, '+') then
    Kind := tkInserted
  else if StartsWith(ALine, '-') then
    Kind := tkDeleted
  else
    Kind := tkText;
  Builder.Add(Kind, 1, Length(ALine));
  AStateOut := 0;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTyDiffLexer.Create, ['.diff', '.patch']);
end.
