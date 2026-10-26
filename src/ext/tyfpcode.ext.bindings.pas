unit tyfpcode.ext.bindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtBindings = class
  private
    FCommands: array of string;
    FExtensionId: string;
    FProviders: array of string;
    function SanitizedId: string;
    function SortedLines(const AValues: array of string): TStringList;
  public
    procedure SetIdentity(const AId: string);
    procedure AddCommand(const ACommandId: string);
    procedure AddProvider(const AEndpoint: string);
    function Generate: string;
  end;

implementation

procedure TTyExtBindings.SetIdentity(const AId: string);
begin
  FExtensionId := AId;
end;

procedure TTyExtBindings.AddCommand(const ACommandId: string);
begin
  SetLength(FCommands, Length(FCommands) + 1);
  FCommands[High(FCommands)] := ACommandId;
end;

procedure TTyExtBindings.AddProvider(const AEndpoint: string);
begin
  SetLength(FProviders, Length(FProviders) + 1);
  FProviders[High(FProviders)] := AEndpoint;
end;

function TTyExtBindings.SanitizedId: string;
var
  Index: Integer;
begin
  Result := FExtensionId;
  for Index := 1 to Length(Result) do
    if Result[Index] in ['-', '.', ' '] then
      Result[Index] := '_';
end;

function TTyExtBindings.SortedLines(
  const AValues: array of string): TStringList;
var
  Index: Integer;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;
  for Index := 0 to High(AValues) do
    if Trim(AValues[Index]) <> '' then
      Result.Add(AValues[Index]);
end;

function TTyExtBindings.Generate: string;
var
  Commands: TStringList;
  Index: Integer;
  Lines: TStringList;
  Providers: TStringList;
  GeneratedUnit: string;
begin
  GeneratedUnit := SanitizedId + '_bindings';
  Commands := SortedLines(FCommands);
  Providers := SortedLines(FProviders);
  Lines := TStringList.Create;
  try
    Lines.Add('unit ' + GeneratedUnit + ';');
    Lines.Add('interface');
    Lines.Add('const');
    Lines.Add('  ' + SanitizedId + '_Protocol = ''tyfpcode-ext 1'';');
    Lines.Add('  ' + SanitizedId + '_Hello = ''HELLO ' +
      FExtensionId + ' host-1 1.0'';');
    Lines.Add('  ' + SanitizedId + '_Lease = ''LEASE ' +
      FExtensionId + ' host-1'';');
    for Index := 0 to Commands.Count - 1 do
      Lines.Add('  ' + SanitizedId + '_Command_' +
        IntToStr(Index + 1) + ' = ''' + Commands[Index] + ''';');
    for Index := 0 to Providers.Count - 1 do
      Lines.Add('  ' + SanitizedId + '_Provider_' +
        IntToStr(Index + 1) + ' = ''' + Providers[Index] + ''';');
    Lines.Add('implementation');
    Lines.Add('end.');
    Result := Lines.Text;
  finally
    Lines.Free;
    Commands.Free;
    Providers.Free;
  end;
end;

end.
