unit tyfpcode.core.lexsql;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTySqlLexer = class(TTyLineLexer)
  public
    function Name: string; override;
    function LineComment: UnicodeString; override;
    function Tokenize(const ALine: UnicodeString; AStateIn: Integer;
      out AStateOut: Integer): TTyTokens; override;
  end;

implementation

const
  SqlStateCode = 0;
  SqlStateBlockComment = 1;

  SqlKeywordText = ' ABSOLUTE ACTION ADD ALL ALLOCATE ALTER AND ANY ARE AS ' +
    'ASC ASSERTION AT AUTHORIZATION AVG BEGIN BETWEEN BIT BIT_LENGTH BOTH BY ' +
    'CASCADE CASCADED CASE CAST CATALOG CHAR CHARACTER CHAR_LENGTH ' +
    'CHARACTER_LENGTH CHECK CLOSE COALESCE COLLATE COLLATION COLUMN COMMIT ' +
    'CONNECT CONNECTION CONSTRAINT CONSTRAINTS CONTINUE CONVERT CORRESPONDING ' +
    'COUNT CREATE CROSS CURRENT CURRENT_DATE CURRENT_TIME CURRENT_TIMESTAMP ' +
    'CURRENT_USER CURSOR DATE DAY DEALLOCATE DEC DECIMAL DECLARE DEFAULT ' +
    'DEFERRABLE DEFERRED DELETE DESC DESCRIBE DESCRIPTOR DIAGNOSTICS ' +
    'DISCONNECT DISTINCT DOMAIN DOUBLE DROP ELSE END END-EXEC ESCAPE EXCEPT ' +
    'EXCEPTION EXEC EXECUTE EXISTS EXTERNAL EXTRACT FALSE FETCH FIRST FLOAT FOR ' +
    'FOREIGN FOUND FROM FULL GET GLOBAL GO GOTO GRANT GROUP HAVING HOUR ' +
    'IDENTITY IMMEDIATE IN INDICATOR INITIALLY INNER INPUT INSENSITIVE INSERT ' +
    'INT INTEGER INTERSECT INTERVAL INTO IS ISOLATION JOIN KEY LANGUAGE LAST ' +
    'LEADING LEFT LEVEL LIKE LOCAL LOWER MATCH MAX MIN MINUTE MODULE MONTH ' +
    'NAMES NATIONAL NATURAL NCHAR NEXT NO NOT NULL NULLIF NUMERIC OCTET_LENGTH ' +
    'OF ON ONLY OPEN OPTION OR ORDER OUTER OUTPUT OVERLAPS PAD PARTIAL ' +
    'POSITION PRECISION PREPARE PRESERVE PRIMARY PRIOR PRIVILEGES PROCEDURE ' +
    'PUBLIC READ REAL REFERENCES RELATIVE RESTRICT REVOKE RIGHT ROLLBACK ROWS ' +
    'SCHEMA SCROLL SECOND SECTION SELECT SESSION SESSION_USER SET SIZE ' +
    'SMALLINT SOME SPACE SQL SQLCODE SQLERROR SQLSTATE SUBSTRING SUM ' +
    'SYSTEM_USER TABLE TEMPORARY THEN TIME TIMESTAMP TIMEZONE_HOUR ' +
    'TIMEZONE_MINUTE TO TRAILING TRANSACTION TRANSLATE TRANSLATION TRIM TRUE ' +
    'UNION UNIQUE UNKNOWN UPDATE UPPER USAGE USER USING VALUE VALUES VARCHAR ' +
    'VARYING VIEW WHEN WHENEVER WHERE WITH WORK WRITE YEAR ZONE LIMIT OFFSET ' +
    'RETURNING AUTOINCREMENT IF REPLACE RETURNS BLOB TEXT BOOLEAN VARIABLE ' +
    'SUSPEND BLOCK DO TRIGGER INDEX GENERATOR SEQUENCE ';

function TTySqlLexer.LineComment: UnicodeString;
begin
  Result := '--';
end;

function TTySqlLexer.Name: string;
begin
  Result := 'SQL';
end;

function IsSqlKeyword(const AWord: UnicodeString): Boolean;
begin
  Result := (AWord <> '') and
    (System.Pos(' ' + UpperCase(UTF8Encode(AWord)) + ' ', SqlKeywordText) > 0);
end;

function TTySqlLexer.Tokenize(const ALine: UnicodeString; AStateIn: Integer;
  out AStateOut: Integer): TTyTokens;
var
  Builder: TTyTokenBuilder;
  Len, Pos, Start, State: Integer;
  Closer: WideChar;

  function At(AIndex: Integer): WideChar;
  begin
    if (AIndex >= 1) and (AIndex <= Len) then
      Result := ALine[AIndex]
    else
      Result := #0;
  end;

  procedure ReadBlockComment;
  begin
    Start := Pos;
    while (Pos <= Len) and not ((ALine[Pos] = '*') and (At(Pos + 1) = '/')) do
      Inc(Pos);
    if Pos <= Len then
    begin
      Inc(Pos, 2);
      State := SqlStateCode;
    end;
    Builder.Add(tkComment, Start, Pos - Start);
  end;

begin
  Builder := Default(TTyTokenBuilder);
  Len := Length(ALine);
  Pos := 1;
  State := AStateIn;
  if State = SqlStateBlockComment then
    ReadBlockComment;
  while Pos <= Len do
  begin
    Start := Pos;
    if IsBlank(ALine[Pos]) then
    begin
      while IsBlank(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkText, Start, Pos - Start);
    end
    else if (ALine[Pos] = '-') and (At(Pos + 1) = '-') then
    begin
      Builder.Add(tkComment, Pos, Len - Pos + 1);
      Pos := Len + 1;
    end
    else if (ALine[Pos] = '/') and (At(Pos + 1) = '*') then
    begin
      State := SqlStateBlockComment;
      ReadBlockComment;
    end
    else if ALine[Pos] = '''' then
    begin
      Inc(Pos);
      while Pos <= Len do
      begin
        if ALine[Pos] = '''' then
        begin
          if At(Pos + 1) = '''' then
            Inc(Pos, 2)
          else
            Break;
        end
        else
          Inc(Pos);
      end;
      if Pos <= Len then
        Inc(Pos);
      Builder.Add(tkString, Start, Pos - Start);
    end
    else if CharInSet(ALine[Pos], ['"', '[', '`']) then
    begin
      case ALine[Pos] of
        '[': Closer := ']';
      else
        Closer := ALine[Pos];
      end;
      Inc(Pos);
      while (Pos <= Len) and (ALine[Pos] <> Closer) do
        Inc(Pos);
      if Pos <= Len then
        Inc(Pos);
      Builder.Add(tkIdentifier, Start, Pos - Start);
    end
    else if ((ALine[Pos] = ':') or (ALine[Pos] = '@')) and
      IsIdentifierStart(At(Pos + 1)) then
    begin
      Inc(Pos);
      while IsIdentifierPart(At(Pos)) do
        Inc(Pos);
      Builder.Add(tkVariable, Start, Pos - Start);
    end
    else if ALine[Pos] = '?' then
    begin
      Inc(Pos);
      Builder.Add(tkVariable, Start, 1);
    end
    else if IsAsciiDigit(ALine[Pos]) or
      ((ALine[Pos] = '.') and IsAsciiDigit(At(Pos + 1))) then
    begin
      while IsAsciiDigit(At(Pos)) or (At(Pos) = '.') do
        Inc(Pos);
      if CharInSet(At(Pos), ['e', 'E']) and IsAsciiDigit(At(Pos + 1)) then
      begin
        Inc(Pos);
        while IsAsciiDigit(At(Pos)) do
          Inc(Pos);
      end;
      Builder.Add(tkNumber, Start, Pos - Start);
    end
    else if IsIdentifierStart(ALine[Pos]) then
    begin
      while IsIdentifierPart(At(Pos)) or (At(Pos) = '$') do
        Inc(Pos);
      if IsSqlKeyword(Copy(ALine, Start, Pos - Start)) then
        Builder.Add(tkKeyword, Start, Pos - Start)
      else
        Builder.Add(tkIdentifier, Start, Pos - Start);
    end
    else
    begin
      Inc(Pos);
      Builder.Add(tkSymbol, Start, 1);
    end;
  end;
  AStateOut := State;
  Result := Builder.Done;
end;

initialization
  RegisterLineLexer(TTySqlLexer.Create, ['.sql']);
end.
