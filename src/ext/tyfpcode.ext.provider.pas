unit tyfpcode.ext.provider;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtEndpoint = record
    Name: string;
    Generation: Int64;
  end;

  TTyExtensionProvider = class
  private
    FActiveGeneration: Int64;
    FEndpoints: array of TTyExtEndpoint;
    function IndexOfEndpoint(const AName: string): Integer;
  public
    procedure RegisterEndpoint(const AName: string; AGeneration: Int64);
    procedure SetActiveGeneration(AGeneration: Int64);
    function TryRoute(const AEndpoint: string; ALeaseGeneration: Int64;
      out AReason: string): Boolean;
    function TryComplete(const AEndpoint: string; AAnswerGeneration: Int64;
      out AReason: string): Boolean;
    property ActiveGeneration: Int64 read FActiveGeneration;
  end;

implementation

function TTyExtensionProvider.IndexOfEndpoint(
  const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FEndpoints) do
    if FEndpoints[Index].Name = AName then
      Exit(Index);
  Result := -1;
end;

procedure TTyExtensionProvider.RegisterEndpoint(const AName: string;
  AGeneration: Int64);
var
  At: Integer;
begin
  At := IndexOfEndpoint(AName);
  if At >= 0 then
  begin
    FEndpoints[At].Generation := AGeneration;
    Exit;
  end;
  At := Length(FEndpoints);
  SetLength(FEndpoints, At + 1);
  FEndpoints[At].Name := AName;
  FEndpoints[At].Generation := AGeneration;
end;

procedure TTyExtensionProvider.SetActiveGeneration(AGeneration: Int64);
begin
  FActiveGeneration := AGeneration;
end;

function TTyExtensionProvider.TryRoute(const AEndpoint: string;
  ALeaseGeneration: Int64; out AReason: string): Boolean;
var
  At: Integer;
begin
  At := IndexOfEndpoint(AEndpoint);
  if At < 0 then
  begin
    AReason := 'unknown provider "' + AEndpoint + '" was refused.';
    Exit(False);
  end;
  if ALeaseGeneration <> FActiveGeneration then
  begin
    AReason := 'stale lease generation ' + IntToStr(ALeaseGeneration) +
      ' does not match ' + IntToStr(FActiveGeneration) +
      ' and was discarded.';
    Exit(False);
  end;
  if FEndpoints[At].Generation <> FActiveGeneration then
  begin
    AReason := 'endpoint "' + AEndpoint + '" generation ' +
      IntToStr(FEndpoints[At].Generation) + ' does not match active ' +
      IntToStr(FActiveGeneration) + ' and was discarded.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

function TTyExtensionProvider.TryComplete(const AEndpoint: string;
  AAnswerGeneration: Int64; out AReason: string): Boolean;
var
  At: Integer;
begin
  At := IndexOfEndpoint(AEndpoint);
  if At < 0 then
  begin
    AReason := 'unknown provider "' + AEndpoint + '" was refused.';
    Exit(False);
  end;
  if AAnswerGeneration <> FActiveGeneration then
  begin
    AReason := 'old generation answer ' + IntToStr(AAnswerGeneration) +
      ' does not match ' + IntToStr(FActiveGeneration) +
      ' and was discarded.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

end.
