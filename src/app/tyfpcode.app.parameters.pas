unit tyfpcode.app.parameters;

{$mode objfpc}{$H+}

interface

type
  TTyParameterPart = record
    Start: Integer;
    Length: Integer;
  end;

  TTyParameterParts = array of TTyParameterPart;

function ParameterAt(const AInside: string; out AIndex: Integer): Boolean;
function ParametersOf(const ADeclaration: string): TTyParameterParts;
function FittingRoutine(const ADeclarations: array of string; AIndex,
  AWanted: Integer): Integer;

implementation

uses
  SysUtils;

function ParameterAt(const AInside: string; out AIndex: Integer): Boolean;
var
  Depth, Index: Integer;
begin
  AIndex := 0;
  Depth := 0;
  Index := 1;
  while Index <= Length(AInside) do
  begin
    case AInside[Index] of
      '''':
        begin
          Inc(Index);
          while (Index <= Length(AInside)) and
            not (AInside[Index] in ['''', #10]) do
            Inc(Index);
        end;
      '{':
        while (Index <= Length(AInside)) and (AInside[Index] <> '}') do
          Inc(Index);
      '/':
        if Copy(AInside, Index, 2) = '//' then
          while (Index <= Length(AInside)) and (AInside[Index] <> #10) do
            Inc(Index);
      '(', '[':
        Inc(Depth);
      ')', ']':
        begin
          Dec(Depth);
          if Depth < 0 then
            Exit(False);
        end;
      ',':
        if Depth = 0 then
          Inc(AIndex);
      ';':
        if Depth = 0 then
          Exit(False);
    end;
    Inc(Index);
  end;
  Result := True;
end;

function ParametersOf(const ADeclaration: string): TTyParameterParts;
var
  Depth, Index, Open, Start: Integer;
  InType: Boolean;

  procedure Take(AStop: Integer);
  var
    Part: TTyParameterPart;
  begin
    while (Start < AStop) and (ADeclaration[Start] = ' ') do
      Inc(Start);
    Part.Start := Start;
    Part.Length := AStop - Start;
    if Part.Length > 0 then
      Result := Concat(Result, [Part]);
    Start := AStop + 1;
  end;

begin
  Result := nil;
  Open := Pos('(', ADeclaration);
  if (Open = 0) or ((Pos('[', ADeclaration) > 0) and
    (Pos('[', ADeclaration) < Open)) then
    Open := Pos('[', ADeclaration);
  if Open = 0 then
    Exit;
  Start := Open + 1;
  Depth := 0;
  InType := False;
  for Index := Open + 1 to Length(ADeclaration) do
    case ADeclaration[Index] of
      '(', '[':
        Inc(Depth);
      ')', ']':
        begin
          Dec(Depth);
          if Depth < 0 then
          begin
            Take(Index);
            Exit;
          end;
        end;
      ':':
        InType := True;
      ',':
        if (Depth = 0) and not InType then
          Take(Index);
      ';':
        if Depth = 0 then
        begin
          Take(Index);
          InType := False;
        end;
    end;
end;

function FittingRoutine(const ADeclarations: array of string; AIndex,
  AWanted: Integer): Integer;
begin
  if (AWanted >= 0) and (AWanted <= High(ADeclarations)) and
    (Length(ParametersOf(ADeclarations[AWanted])) > AIndex) then
    Exit(AWanted);
  for Result := 0 to High(ADeclarations) do
    if Length(ParametersOf(ADeclarations[Result])) > AIndex then
      Exit;
  Result := AWanted;
  if (Result < 0) or (Result > High(ADeclarations)) then
    Result := 0;
end;

end.
