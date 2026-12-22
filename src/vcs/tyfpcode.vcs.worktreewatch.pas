unit tyfpcode.vcs.worktreewatch;

{$mode objfpc}{$H+}

interface

type
  TTyWorktreeWatch = class
  private
    FBuffer: Pointer;
    FDirectory: THandle;
    FListening: Boolean;
    FOverlapped: Pointer;
    function Listen: Boolean;
    procedure Close;
  public
    constructor Create(const ARoot: string);
    destructor Destroy; override;
    function Changed: Boolean;
    property Listening: Boolean read FListening;
  end;

function IsRepositoryChurn(const AName: UnicodeString): Boolean;

implementation

uses
  {$IFDEF WINDOWS}Windows,{$ENDIF}
  SysUtils;

const
  WatchBufferBytes = 65536;

function IsRepositoryChurn(const AName: UnicodeString): Boolean;
const
  LockSuffix = '.lock';
  ObjectsPrefix = '.git\objects';
  Repository = '.git';
var
  Lowered: UnicodeString;
begin
  Lowered := UnicodeLowerCase(AName);
  Result := (Lowered = Repository) or
    (Copy(Lowered, 1, Length(ObjectsPrefix)) = ObjectsPrefix) or
    ((Copy(Lowered, 1, Length(Repository) + 1) = Repository + '\') and
    (Copy(Lowered, Length(Lowered) - Length(LockSuffix) + 1,
    Length(LockSuffix)) = LockSuffix));
end;

{$IFDEF WINDOWS}
type
  PNotifyRecord = ^TNotifyRecord;
  TNotifyRecord = record
    NextOffset: DWORD;
    Action: DWORD;
    NameBytes: DWORD;
    Name: array[0..0] of WideChar;
  end;

const
  WatchedChanges = FILE_NOTIFY_CHANGE_FILE_NAME or
    FILE_NOTIFY_CHANGE_DIR_NAME or FILE_NOTIFY_CHANGE_SIZE or
    FILE_NOTIFY_CHANGE_LAST_WRITE;

constructor TTyWorktreeWatch.Create(const ARoot: string);
begin
  inherited Create;
  FDirectory := CreateFileW(PWideChar(UnicodeString(ARoot)),
    FILE_LIST_DIRECTORY, FILE_SHARE_READ or FILE_SHARE_WRITE or
    FILE_SHARE_DELETE, nil, OPEN_EXISTING, FILE_FLAG_BACKUP_SEMANTICS or
    FILE_FLAG_OVERLAPPED, 0);
  if FDirectory = INVALID_HANDLE_VALUE then
    Exit;
  FBuffer := AllocMem(WatchBufferBytes);
  FOverlapped := AllocMem(SizeOf(TOverlapped));
  FListening := Listen;
end;

destructor TTyWorktreeWatch.Destroy;
begin
  Close;
  inherited Destroy;
end;

procedure TTyWorktreeWatch.Close;
var
  Transferred: DWORD;
begin
  if (FDirectory <> 0) and (FDirectory <> INVALID_HANDLE_VALUE) then
  begin
    if FListening then
    begin
      CancelIo(FDirectory);
      Transferred := 0;
      GetOverlappedResult(FDirectory, POverlapped(FOverlapped)^,
        Transferred, True);
    end;
    CloseHandle(FDirectory);
  end;
  FListening := False;
  FDirectory := 0;
  FreeMem(FOverlapped);
  FOverlapped := nil;
  FreeMem(FBuffer);
  FBuffer := nil;
end;

function TTyWorktreeWatch.Listen: Boolean;
begin
  FillChar(FOverlapped^, SizeOf(TOverlapped), 0);
  Result := ReadDirectoryChangesW(FDirectory, FBuffer, WatchBufferBytes,
    True, WatchedChanges, nil, FOverlapped, nil);
end;

function TTyWorktreeWatch.Changed: Boolean;
var
  Entry: PNotifyRecord;
  Name: UnicodeString;
  Transferred: DWORD;
begin
  Result := False;
  while FListening do
  begin
    Transferred := 0;
    if not GetOverlappedResult(FDirectory, POverlapped(FOverlapped)^,
      Transferred, False) then
    begin
      if GetLastError = ERROR_IO_INCOMPLETE then
        Exit;
      FListening := False;
      Break;
    end;
    if Transferred = 0 then
      Result := True
    else
    begin
      Entry := FBuffer;
      while not Result do
      begin
        SetString(Name, PWideChar(@Entry^.Name[0]),
          Entry^.NameBytes div SizeOf(WideChar));
        Result := not IsRepositoryChurn(Name);
        if Entry^.NextOffset = 0 then
          Break;
        Entry := PNotifyRecord(PByte(Entry) + Entry^.NextOffset);
      end;
    end;
    FListening := Listen;
  end;
  Result := True;
end;
{$ELSE}
constructor TTyWorktreeWatch.Create(const ARoot: string);
begin
  inherited Create;
end;

destructor TTyWorktreeWatch.Destroy;
begin
  inherited Destroy;
end;

procedure TTyWorktreeWatch.Close;
begin
end;

function TTyWorktreeWatch.Listen: Boolean;
begin
  Result := False;
end;

function TTyWorktreeWatch.Changed: Boolean;
begin
  Result := True;
end;
{$ENDIF}

end.
