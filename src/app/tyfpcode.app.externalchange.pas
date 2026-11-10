unit tyfpcode.app.externalchange;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.multiview.reconcile;

type
  TTyExternalChangeKind = (eckNone, eckChanged, eckMergeable, eckConflict,
    eckDeleted);

  TTyExternalChange = record
    Kind: TTyExternalChangeKind;
    Path: string;
    ConflictLine: Integer;
  end;

  TTyDiskStamp = record
    Exists: Boolean;
    Size: Int64;
    Modified: Int64;
  end;

  TTyWatchEntry = record
    Document: TTyDocument;
    Path: string;
    Stamp: TTyDiskStamp;
    Bytes: RawByteString;
    BaseBytes: RawByteString;
    Version: QWord;
    Modified: Boolean;
    Change: TTyExternalChange;
    Valid: Boolean;
  end;

  TTyKeptEntry = record
    Path: string;
    Stamp: TTyDiskStamp;
  end;

  TTyExternalChangeWatcher = class
  private
    FEntries: array of TTyWatchEntry;
    FKept: array of TTyKeptEntry;
    FReads: Integer;
    FReconciler: TTyReconciler;
    function FindEntry(ADocument: TTyDocument): Integer;
    function FindKept(const APath: string): Integer;
    procedure DropKept(AIndex: Integer);
  public
    constructor Create;
    destructor Destroy; override;
    function Check(ADocument: TTyDocument): TTyExternalChange;
    procedure Keep(ADocument: TTyDocument);
    function KeepIsCurrent(ADocument: TTyDocument): Boolean;
    procedure ForgetKeep(ADocument: TTyDocument);
    procedure Forget(ADocument: TTyDocument);
    property ReadCount: Integer read FReads;
  end;

function DiskStampChanged(const AOld, ANew: TTyDiskStamp): Boolean;
function ReadDiskStamp(const APath: string): TTyDiskStamp;
function NoExternalChange: TTyExternalChange;
function TryReadDiskBytes(const APath: string;
  out ABytes: RawByteString): Boolean;

implementation

uses
  {$IFDEF WINDOWS}Windows{$ELSE}BaseUnix{$ENDIF};

function DiskStampChanged(const AOld, ANew: TTyDiskStamp): Boolean;
begin
  if AOld.Exists <> ANew.Exists then
    Exit(True);
  if not AOld.Exists then
    Exit(False);
  Result := (AOld.Size <> ANew.Size) or (AOld.Modified <> ANew.Modified);
end;

function ReadDiskStamp(const APath: string): TTyDiskStamp;
{$IFDEF WINDOWS}
var
  Data: WIN32_FILE_ATTRIBUTE_DATA;
begin
  Result.Exists := False;
  Result.Size := 0;
  Result.Modified := 0;
  if not GetFileAttributesExW(PWideChar(UnicodeString(APath)),
    GetFileExInfoStandard, @Data) then
    Exit;
  if (Data.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
    Exit;
  Result.Exists := True;
  Result.Size := (Int64(Data.nFileSizeHigh) shl 32) or Data.nFileSizeLow;
  Result.Modified := (Int64(Data.ftLastWriteTime.dwHighDateTime) shl 32) or
    Data.ftLastWriteTime.dwLowDateTime;
end;
{$ELSE}
var
  Info: Stat;
begin
  Result.Exists := False;
  Result.Size := 0;
  Result.Modified := 0;
  if fpStat(PChar(UTF8String(APath)), Info) <> 0 then
    Exit;
  if fpS_ISDIR(Info.st_mode) then
    Exit;
  Result.Exists := True;
  Result.Size := Info.st_size;
  Result.Modified := Int64(Info.st_mtime) * 10000000;
end;
{$ENDIF}

function NoExternalChange: TTyExternalChange;
begin
  Result.Kind := eckNone;
  Result.Path := '';
  Result.ConflictLine := 0;
end;

function TryReadDiskBytes(const APath: string;
  out ABytes: RawByteString): Boolean;
var
  Stream: TFileStream;
begin
  ABytes := '';
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(ABytes, Stream.Size);
      if Stream.Size > 0 then
        Stream.ReadBuffer(ABytes[1], Stream.Size);
    finally
      Stream.Free;
    end;
  except
    ABytes := '';
    Exit(False);
  end;
  Result := True;
end;

constructor TTyExternalChangeWatcher.Create;
begin
  inherited Create;
  FReconciler := TTyReconciler.Create;
end;

destructor TTyExternalChangeWatcher.Destroy;
begin
  FReconciler.Free;
  inherited Destroy;
end;

function TTyExternalChangeWatcher.FindEntry(ADocument: TTyDocument): Integer;
begin
  for Result := 0 to High(FEntries) do
    if FEntries[Result].Document = ADocument then
      Exit;
  Result := -1;
end;

function TTyExternalChangeWatcher.FindKept(const APath: string): Integer;
begin
  for Result := 0 to High(FKept) do
    if SameFileName(FKept[Result].Path, APath) then
      Exit;
  Result := -1;
end;

procedure TTyExternalChangeWatcher.DropKept(AIndex: Integer);
var
  Moved: Integer;
begin
  for Moved := AIndex to High(FKept) - 1 do
    FKept[Moved] := FKept[Moved + 1];
  SetLength(FKept, Length(FKept) - 1);
end;

function TTyExternalChangeWatcher.Check(
  ADocument: TTyDocument): TTyExternalChange;
var
  Index, KeptIndex: Integer;
  Fresh: Boolean;
  Outcome: TTyReconcileResult;
  Stamp: TTyDiskStamp;
begin
  Result := NoExternalChange;
  if not Assigned(ADocument) or (ADocument.Path = '') then
    Exit;
  Stamp := ReadDiskStamp(ADocument.Path);
  KeptIndex := FindKept(ADocument.Path);
  if KeptIndex >= 0 then
  begin
    if not DiskStampChanged(FKept[KeptIndex].Stamp, Stamp) then
      Exit;
    DropKept(KeptIndex);
  end;
  Index := FindEntry(ADocument);
  if Index < 0 then
  begin
    SetLength(FEntries, Length(FEntries) + 1);
    Index := High(FEntries);
    FEntries[Index].Document := ADocument;
    FEntries[Index].Valid := False;
  end;
  Fresh := not FEntries[Index].Valid or
    not SameFileName(FEntries[Index].Path, ADocument.Path) or
    DiskStampChanged(FEntries[Index].Stamp, Stamp);
  if not Fresh and (FEntries[Index].Version = ADocument.Version) and
    (FEntries[Index].Modified = ADocument.Modified) and
    (FEntries[Index].BaseBytes = ADocument.BaseBytes) then
    Exit(FEntries[Index].Change);
  if (Fresh or (FEntries[Index].BaseBytes <> ADocument.BaseBytes)) and
    Stamp.Exists then
  begin
    Inc(FReads);
    if not TryReadDiskBytes(ADocument.Path, FEntries[Index].Bytes) then
    begin
      FEntries[Index].Valid := False;
      Exit;
    end;
  end;
  if not Stamp.Exists then
    Result.Kind := eckDeleted
  else if FEntries[Index].Bytes = ADocument.BaseBytes then
    Result.Kind := eckNone
  else if not ADocument.Modified then
    Result.Kind := eckChanged
  else
  begin
    Outcome := FReconciler.Reconcile(ADocument, ADocument.BaseBytes,
      FEntries[Index].Bytes);
    if Outcome.Status = rsMerged then
      Result.Kind := eckMergeable
    else
    begin
      Result.Kind := eckConflict;
      if Length(Outcome.Hunks) > 0 then
        Result.ConflictLine := Outcome.Hunks[0].Line;
    end;
  end;
  if Result.Kind <> eckNone then
    Result.Path := ADocument.Path;
  FEntries[Index].Path := ADocument.Path;
  FEntries[Index].Stamp := Stamp;
  FEntries[Index].BaseBytes := ADocument.BaseBytes;
  FEntries[Index].Version := ADocument.Version;
  FEntries[Index].Modified := ADocument.Modified;
  FEntries[Index].Change := Result;
  FEntries[Index].Valid := True;
end;

procedure TTyExternalChangeWatcher.Keep(ADocument: TTyDocument);
var
  Index, KeptIndex: Integer;
  Stamp: TTyDiskStamp;
begin
  if not Assigned(ADocument) or (ADocument.Path = '') then
    Exit;
  Index := FindEntry(ADocument);
  if (Index >= 0) and FEntries[Index].Valid and
    SameFileName(FEntries[Index].Path, ADocument.Path) then
    Stamp := FEntries[Index].Stamp
  else
    Stamp := ReadDiskStamp(ADocument.Path);
  KeptIndex := FindKept(ADocument.Path);
  if KeptIndex < 0 then
  begin
    SetLength(FKept, Length(FKept) + 1);
    KeptIndex := High(FKept);
    FKept[KeptIndex].Path := ADocument.Path;
  end;
  FKept[KeptIndex].Stamp := Stamp;
end;

function TTyExternalChangeWatcher.KeepIsCurrent(
  ADocument: TTyDocument): Boolean;
var
  KeptIndex: Integer;
begin
  Result := False;
  if not Assigned(ADocument) then
    Exit;
  KeptIndex := FindKept(ADocument.Path);
  Result := (KeptIndex >= 0) and not DiskStampChanged(
    FKept[KeptIndex].Stamp, ReadDiskStamp(ADocument.Path));
end;

procedure TTyExternalChangeWatcher.ForgetKeep(ADocument: TTyDocument);
var
  KeptIndex: Integer;
begin
  if not Assigned(ADocument) then
    Exit;
  KeptIndex := FindKept(ADocument.Path);
  if KeptIndex >= 0 then
    DropKept(KeptIndex);
end;

procedure TTyExternalChangeWatcher.Forget(ADocument: TTyDocument);
var
  Index, Moved: Integer;
begin
  ForgetKeep(ADocument);
  Index := FindEntry(ADocument);
  if Index < 0 then
    Exit;
  for Moved := Index to High(FEntries) - 1 do
    FEntries[Moved] := FEntries[Moved + 1];
  SetLength(FEntries, Length(FEntries) - 1);
end;

end.
