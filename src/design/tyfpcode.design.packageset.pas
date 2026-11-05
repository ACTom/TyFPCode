unit tyfpcode.design.packageset;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.package;

type
  TTyDesignerPackageEntry = record
    Name: string;
    Revision: string;
    Path: string;
    IsDesignTime: Boolean;
    Package: TTyPackage;
    Classes: array of string;
  end;

  TTyDesignerPackageSet = class
  private
    FEntries: array of TTyDesignerPackageEntry;
    function IndexOfName(const AName: string): Integer;
    function PairNameOf(const APair: string): string;
    procedure InsertSortedPair(AList: TStringList; const APair: string);
    procedure InsertSortedUnique(AList: TStringList;
      const AValue: string);
  public
    constructor Create;
    destructor Destroy; override;
    function AddLocal(const APath, ARevision: string;
      out AReason: string): Boolean;
    function MarkDesignTime(const AName: string;
      out AReason: string): Boolean;
    function MarkRuntime(const AName: string;
      out AReason: string): Boolean;
    function AddClass(const APackageName, AClassName: string;
      out AReason: string): Boolean;
    function Remove(const AName: string; out AReason: string): Boolean;
    function DesiredPairs: TStringList;
    function CatalogClasses: TStringList;
    function Count: Integer;
  end;

implementation

uses
  tyfpcode.lazarus.lpkprovider;

constructor TTyDesignerPackageSet.Create;
begin
  inherited Create;
end;

destructor TTyDesignerPackageSet.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FEntries) do
    FEntries[Index].Package.Free;
  inherited Destroy;
end;

function TTyDesignerPackageSet.IndexOfName(
  const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FEntries) do
    if FEntries[Index].Name = AName then
      Exit(Index);
  Result := -1;
end;

function TTyDesignerPackageSet.PairNameOf(
  const APair: string): string;
var
  AtMark: Integer;
begin
  AtMark := Pos('@', APair);
  if AtMark <= 0 then
    Exit(APair);
  Result := Copy(APair, 1, AtMark - 1);
end;

procedure TTyDesignerPackageSet.InsertSortedPair(AList: TStringList;
  const APair: string);
var
  InsertAt: Integer;
begin
  InsertAt := 0;
  while InsertAt < AList.Count do
  begin
    if PairNameOf(APair) < PairNameOf(AList[InsertAt]) then
      Break;
    if (PairNameOf(APair) = PairNameOf(AList[InsertAt])) and
      (APair < AList[InsertAt]) then
      Break;
    Inc(InsertAt);
  end;
  AList.Insert(InsertAt, APair);
end;

procedure TTyDesignerPackageSet.InsertSortedUnique(AList: TStringList;
  const AValue: string);
var
  InsertAt: Integer;
begin
  if AList.IndexOf(AValue) >= 0 then
    Exit;
  InsertAt := 0;
  while (InsertAt < AList.Count) and (AList[InsertAt] < AValue) do
    Inc(InsertAt);
  AList.Insert(InsertAt, AValue);
end;

function TTyDesignerPackageSet.AddLocal(const APath, ARevision: string;
  out AReason: string): Boolean;
var
  EntryName: string;
  Opened: TTyPackage;
  OpenReason: string;
begin
  Result := False;
  if ARevision = '' then
  begin
    AReason := 'the revision for "' + APath +
      '" is missing and was refused.';
    Exit;
  end;
  if not TTyLpkProvider.TryOpen(APath, Opened, OpenReason) then
  begin
    AReason := 'the package file "' + APath +
      '" could not be opened: ' + OpenReason + ' and was refused.';
    Exit;
  end;
  EntryName := Opened.Name;
  if EntryName = '' then
    EntryName := ChangeFileExt(ExtractFileName(APath), '');
  if IndexOfName(EntryName) >= 0 then
  begin
    Opened.Free;
    AReason := 'the package "' + EntryName +
      '" is already in the set and was refused.';
    Exit;
  end;
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[High(FEntries)].Name := EntryName;
  FEntries[High(FEntries)].Revision := ARevision;
  FEntries[High(FEntries)].Path := APath;
  FEntries[High(FEntries)].IsDesignTime := False;
  FEntries[High(FEntries)].Package := Opened;
  AReason := '';
  Result := True;
end;

function TTyDesignerPackageSet.MarkDesignTime(const AName: string;
  out AReason: string): Boolean;
var
  Index: Integer;
begin
  Index := IndexOfName(AName);
  if Index < 0 then
  begin
    AReason := 'the package "' + AName +
      '" is unknown and was refused.';
    Exit(False);
  end;
  FEntries[Index].IsDesignTime := True;
  AReason := '';
  Result := True;
end;

function TTyDesignerPackageSet.MarkRuntime(const AName: string;
  out AReason: string): Boolean;
var
  Index: Integer;
begin
  Index := IndexOfName(AName);
  if Index < 0 then
  begin
    AReason := 'the package "' + AName +
      '" is unknown and was refused.';
    Exit(False);
  end;
  FEntries[Index].IsDesignTime := False;
  AReason := '';
  Result := True;
end;

function TTyDesignerPackageSet.AddClass(const APackageName,
  AClassName: string; out AReason: string): Boolean;
var
  Index: Integer;
  Held: Integer;
begin
  Index := IndexOfName(APackageName);
  if Index < 0 then
  begin
    AReason := 'the package "' + APackageName +
      '" is unknown and was refused.';
    Exit(False);
  end;
  if AClassName = '' then
  begin
    AReason := 'the class name for package "' + APackageName +
      '" is missing and was refused.';
    Exit(False);
  end;
  for Held := 0 to High(FEntries[Index].Classes) do
    if FEntries[Index].Classes[Held] = AClassName then
    begin
      AReason := '';
      Exit(True);
    end;
  SetLength(FEntries[Index].Classes,
    Length(FEntries[Index].Classes) + 1);
  FEntries[Index].Classes[High(FEntries[Index].Classes)] := AClassName;
  AReason := '';
  Result := True;
end;

function TTyDesignerPackageSet.Remove(const AName: string;
  out AReason: string): Boolean;
var
  Found: Integer;
  Index: Integer;
begin
  Found := IndexOfName(AName);
  if Found < 0 then
  begin
    AReason := 'the package "' + AName +
      '" is unknown and was refused.';
    Exit(False);
  end;
  FEntries[Found].Package.Free;
  for Index := Found to High(FEntries) - 1 do
    FEntries[Index] := FEntries[Index + 1];
  SetLength(FEntries, Length(FEntries) - 1);
  AReason := '';
  Result := True;
end;

function TTyDesignerPackageSet.DesiredPairs: TStringList;
var
  Index: Integer;
begin
  Result := TStringList.Create;
  try
    for Index := 0 to High(FEntries) do
      InsertSortedPair(Result,
        FEntries[Index].Name + '@' + FEntries[Index].Revision);
  except
    Result.Free;
    raise;
  end;
end;

function TTyDesignerPackageSet.CatalogClasses: TStringList;
var
  ClassIndex: Integer;
  Index: Integer;
begin
  Result := TStringList.Create;
  try
    for Index := 0 to High(FEntries) do
      if FEntries[Index].IsDesignTime then
        for ClassIndex := 0 to High(FEntries[Index].Classes) do
          InsertSortedUnique(Result,
            FEntries[Index].Classes[ClassIndex]);
  except
    Result.Free;
    raise;
  end;
end;

function TTyDesignerPackageSet.Count: Integer;
begin
  Result := Length(FEntries);
end;

end.
