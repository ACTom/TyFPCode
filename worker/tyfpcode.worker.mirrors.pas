unit tyfpcode.worker.mirrors;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, CodeCache;

type
  TTyMirror = record
    Path: string;
    Version: Int64;
    Buffer: TCodeBuffer;
  end;

  TTyMirrorSet = class
  private
    FMirrors: array of TTyMirror;
    function GetCount: Integer;
    function GetMirror(AIndex: Integer): TTyMirror;
  public
    function IndexOfPath(const APath: string): Integer;
    function Apply(const APath: string; AVersion: Int64;
      const AText: string; out AReason: string): Boolean;
    function BufferFor(const APath: string; out ABuffer: TCodeBuffer;
      out AVersion: Int64): Boolean;
    function Close(const APath: string): Boolean;
    procedure Clear;
    property Count: Integer read GetCount;
    property Mirrors[AIndex: Integer]: TTyMirror read GetMirror; default;
  end;

implementation

uses
  CodeToolManager;

function TTyMirrorSet.GetCount: Integer;
begin
  Result := Length(FMirrors);
end;

function TTyMirrorSet.GetMirror(AIndex: Integer): TTyMirror;
begin
  Result := FMirrors[AIndex];
end;

function TTyMirrorSet.IndexOfPath(const APath: string): Integer;
var
  Index: Integer;
  Wanted: string;
begin
  Wanted := ExpandFileName(APath);
  for Index := 0 to High(FMirrors) do
    if SameFileName(FMirrors[Index].Path, Wanted) then
      Exit(Index);
  Result := -1;
end;

function TTyMirrorSet.Apply(const APath: string; AVersion: Int64;
  const AText: string; out AReason: string): Boolean;
var
  Buffer: TCodeBuffer;
  Index: Integer;
  Resolved: string;
begin
  AReason := '';
  Resolved := ExpandFileName(APath);
  Index := IndexOfPath(Resolved);

  if Index >= 0 then
  begin
    if AVersion < FMirrors[Index].Version then
    begin
      AReason := Format(
        'a version %d mirror arrived after version %d and was ignored: %s',
        [AVersion, FMirrors[Index].Version, Resolved]);
      Exit(False);
    end;
    FMirrors[Index].Buffer.Source := AText;
    FMirrors[Index].Version := AVersion;
    Exit(True);
  end;

  Buffer := CodeToolBoss.CreateFile(Resolved);
  if Buffer = nil then
  begin
    AReason := 'the worker could not create a mirror for ' + Resolved;
    Exit(False);
  end;
  Buffer.Source := AText;

  SetLength(FMirrors, Length(FMirrors) + 1);
  FMirrors[High(FMirrors)].Path := Resolved;
  FMirrors[High(FMirrors)].Version := AVersion;
  FMirrors[High(FMirrors)].Buffer := Buffer;
  Result := True;
end;

function TTyMirrorSet.BufferFor(const APath: string;
  out ABuffer: TCodeBuffer; out AVersion: Int64): Boolean;
var
  Index: Integer;
begin
  ABuffer := nil;
  AVersion := 0;
  Index := IndexOfPath(APath);
  Result := Index >= 0;
  if not Result then
    Exit;
  ABuffer := FMirrors[Index].Buffer;
  AVersion := FMirrors[Index].Version;
end;

function TTyMirrorSet.Close(const APath: string): Boolean;
var
  Index, Shift: Integer;
begin
  Index := IndexOfPath(APath);
  Result := Index >= 0;
  if not Result then
    Exit;
  for Shift := Index to High(FMirrors) - 1 do
    FMirrors[Shift] := FMirrors[Shift + 1];
  SetLength(FMirrors, Length(FMirrors) - 1);
end;

procedure TTyMirrorSet.Clear;
begin
  SetLength(FMirrors, 0);
end;

end.
