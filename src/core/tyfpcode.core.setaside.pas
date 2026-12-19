unit tyfpcode.core.setaside;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  SetAsideSuffix = '.old';
  SetAsideNameLimit = 99;

type
  TTySetAside = record
    Path: string;
    Failed: Boolean;
    Reason: string;
  end;

resourcestring
  SetAsideRenameFailedFormat = 'The running %s could not be moved aside: %s';
  SetAsideNoFreeNameFormat =
    'The running %s could not be moved aside: every name up to %s is taken';

function ArtifactInUse(const APath: string): Boolean;
function SetAsideArtifact(const APath: string): TTySetAside;
function RestoreSetAside(const AArtifactPath: string;
  const ASetAside: TTySetAside): Boolean;
function RemoveSetAsideCopies(const AArtifactPath: string): Integer;

implementation

function SetAsideName(const AArtifactPath: string; AIndex: Integer): string;
begin
  Result := AArtifactPath + SetAsideSuffix;
  if AIndex > 1 then
    Result := Result + IntToStr(AIndex);
end;

function IsSetAsideTail(const ATail: string): Boolean;
var
  Index: Integer;
begin
  Result := True;
  for Index := 1 to Length(ATail) do
    if not (ATail[Index] in ['0'..'9']) then
      Exit(False);
end;

function ArtifactInUse(const APath: string): Boolean;
var
  Handle: THandle;
begin
  Result := False;
  if not FileExists(APath) then
    Exit;
  Handle := FileOpen(APath, fmOpenWrite or fmShareDenyNone);
  if Handle = feInvalidHandle then
    Exit(True);
  FileClose(Handle);
end;

function SetAsideArtifact(const APath: string): TTySetAside;
var
  Candidate: string;
  Index: Integer;
begin
  Result := Default(TTySetAside);
  if not ArtifactInUse(APath) then
    Exit;
  for Index := 1 to SetAsideNameLimit do
  begin
    Candidate := SetAsideName(APath, Index);
    if FileExists(Candidate) and not DeleteFile(Candidate) then
      Continue;
    if RenameFile(APath, Candidate) then
      Result.Path := Candidate
    else
    begin
      Result.Failed := True;
      Result.Reason := Format(SetAsideRenameFailedFormat,
        [APath, SysErrorMessage(GetLastOSError)]);
    end;
    Exit;
  end;
  Result.Failed := True;
  Result.Reason := Format(SetAsideNoFreeNameFormat,
    [APath, SetAsideName(APath, SetAsideNameLimit)]);
end;

function RestoreSetAside(const AArtifactPath: string;
  const ASetAside: TTySetAside): Boolean;
begin
  Result := (ASetAside.Path <> '') and not FileExists(AArtifactPath) and
    FileExists(ASetAside.Path) and RenameFile(ASetAside.Path, AArtifactPath);
end;

function RemoveSetAsideCopies(const AArtifactPath: string): Integer;
var
  Found: TSearchRec;
  Folder, Stem: string;
begin
  Result := 0;
  if not FileExists(AArtifactPath) then
    Exit;
  Folder := ExtractFilePath(AArtifactPath);
  Stem := ExtractFileName(AArtifactPath) + SetAsideSuffix;
  if FindFirst(AArtifactPath + SetAsideSuffix + '*', faAnyFile, Found) <> 0 then
    Exit;
  try
    repeat
      if (Found.Attr and faDirectory) <> 0 then
        Continue;
      if not SameText(Copy(Found.Name, 1, Length(Stem)), Stem) then
        Continue;
      if not IsSetAsideTail(Copy(Found.Name, Length(Stem) + 1, MaxInt)) then
        Continue;
      if DeleteFile(Folder + Found.Name) then
        Inc(Result);
    until FindNext(Found) <> 0;
  finally
    FindClose(Found);
  end;
end;

end.
