unit tyfpcode.app.externalchange;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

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

end.
