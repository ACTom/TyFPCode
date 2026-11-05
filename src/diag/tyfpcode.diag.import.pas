unit tyfpcode.diag.import;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDiagImporter = class
    function ImportGprof(const ALine: string; out AProvider, AFunc: string;
      out ASamples: Integer; out AThread: string): Boolean;
    function ImportCallgrind(const ALine: string; out AProvider,
      AFunc: string; out ACost: Integer): Boolean;
    function ImportCrash(const ALine: string; out AProvider, AStack,
      AModule: string): Boolean;
  end;

implementation

function TTyDiagImporter.ImportGprof(const ALine: string; out AProvider,
  AFunc: string; out ASamples: Integer; out AThread: string): Boolean;
var
  Rest, SamplesText: string;
  FirstSpace, LastSpace: Integer;
begin
  Result := False;
  AProvider := '';
  AFunc := '';
  ASamples := 0;
  AThread := '';
  if Copy(ALine, 1, 6) <> 'gprof ' then
    Exit;
  Rest := Trim(Copy(ALine, 7, Length(ALine)));
  FirstSpace := Pos(' ', Rest);
  LastSpace := LastDelimiter(' ', Rest);
  if (FirstSpace = 0) or (LastSpace = 0) or (LastSpace <= FirstSpace) then
  begin
    if FirstSpace > 0 then
    begin
      AProvider := 'gprof';
      AFunc := Copy(Rest, 1, FirstSpace - 1);
      SamplesText := Trim(Copy(Rest, FirstSpace + 1, Length(Rest)));
      ASamples := StrToIntDef(SamplesText, 0);
      Result := AFunc <> '';
    end;
    Exit;
  end;
  AProvider := 'gprof';
  AFunc := Copy(Rest, 1, FirstSpace - 1);
  SamplesText := Trim(Copy(Rest, LastSpace + 1, Length(Rest)));
  ASamples := StrToIntDef(SamplesText, 0);
  Result := AFunc <> '';
end;

function TTyDiagImporter.ImportCallgrind(const ALine: string; out AProvider,
  AFunc: string; out ACost: Integer): Boolean;
var
  Rest: string;
  Split: Integer;
begin
  Result := False;
  AProvider := '';
  AFunc := '';
  ACost := 0;
  if Copy(ALine, 1, 10) <> 'callgrind ' then
    Exit;
  Rest := Trim(Copy(ALine, 11, Length(ALine)));
  Split := LastDelimiter(' ', Rest);
  if Split = 0 then
    Exit;
  AProvider := 'callgrind';
  AFunc := Copy(Rest, 1, Split - 1);
  ACost := StrToIntDef(Trim(Copy(Rest, Split + 1, Length(Rest))), 0);
  Result := AFunc <> '';
end;

function TTyDiagImporter.ImportCrash(const ALine: string; out AProvider,
  AStack, AModule: string): Boolean;
var
  Rest: string;
  InPos: Integer;
begin
  Result := False;
  AProvider := '';
  AStack := '';
  AModule := '';
  if Copy(ALine, 1, 7) <> 'crash: ' then
    Exit;
  Rest := Trim(Copy(ALine, 8, Length(ALine)));
  InPos := Pos(' in ', Rest);
  if InPos = 0 then
    Exit;
  AProvider := 'crash';
  AStack := Trim(Copy(Rest, 1, InPos - 1));
  AModule := Trim(Copy(Rest, InPos + 4, Length(Rest)));
  Result := (AStack <> '') and (AModule <> '');
end;

end.
