unit tyfpcode.core.settings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  UserSettingsFileName = 'user-settings.cfg';
  UserSettingsSchemaKey = 'schema';
  UserSettingsSchemaValue = '1';
  UserSettingsDefaultToolchainKey = 'default-toolchain-id';
  UserSettingsWorkspacePrefix = 'workspace.';
  UserSettingsWorkspaceSuffix = '.default-toolchain-id';
  UserSettingsRecentPrefix = 'recent.';
  UserSettingsRecentLimit = 10;
  UserSettingsTemporarySuffix = '.new';

type
  TTyUserSettings = class
  private
    FEntries: TStringList;
    FLoadFailure: string;
    FPath: string;
    FRoot: string;
    function GetDefaultToolchainId: string;
    function GetRecentFiles: TStringList;
    function GetWorkspaceDefaultToolchainId(
      const AWorkspaceId: string): string;
    procedure SetDefaultToolchainId(const AValue: string);
    procedure SetWorkspaceDefaultToolchainId(const AWorkspaceId,
      AValue: string);
  public
    constructor Create(const ARootDirectory: string);
    destructor Destroy; override;
    function Load: Boolean;
    procedure NoteRecentFile(const APath: string);
    procedure Save;
    property DefaultToolchainId: string read GetDefaultToolchainId
      write SetDefaultToolchainId;
    property RecentFiles: TStringList read GetRecentFiles;
    property WorkspaceDefaultToolchainId[const AWorkspaceId: string]:
      string read GetWorkspaceDefaultToolchainId
      write SetWorkspaceDefaultToolchainId;
    property LoadFailure: string read FLoadFailure;
    property Path: string read FPath;
  end;

function TyFPCodeUserDataDirectory: string;

implementation

uses
  {$IFDEF WINDOWS}Windows{$ELSE}BaseUnix{$ENDIF};

const
  {$IFDEF WINDOWS}
  MoveFileWriteThroughFlag = $00000008;
  {$ENDIF}
  SettingsFailurePrefix = 'The user settings document could not be read: ';

function TyFPCodeUserDataDirectory: string;
begin
  Result := IncludeTrailingPathDelimiter(GetAppConfigDir(False));
end;

procedure ReplaceSettingsDocument(const ATemporaryPath,
  ADestination: string);
begin
  {$IFDEF WINDOWS}
  if not MoveFileExW(PWideChar(UnicodeString(ATemporaryPath)),
    PWideChar(UnicodeString(ADestination)),
    MOVEFILE_REPLACE_EXISTING or MoveFileWriteThroughFlag) then
    RaiseLastOSError;
  {$ELSE}
  if not RenameFile(ATemporaryPath, ADestination) then
    RaiseLastOSError;
  {$ENDIF}
end;

constructor TTyUserSettings.Create(const ARootDirectory: string);
begin
  inherited Create;
  FRoot := IncludeTrailingPathDelimiter(ARootDirectory);
  FPath := FRoot + UserSettingsFileName;
  FEntries := TStringList.Create;
  FEntries.NameValueSeparator := '=';
end;

destructor TTyUserSettings.Destroy;
begin
  FEntries.Free;
  inherited Destroy;
end;

function TTyUserSettings.GetDefaultToolchainId: string;
begin
  Result := FEntries.Values[UserSettingsDefaultToolchainKey];
end;

procedure TTyUserSettings.SetDefaultToolchainId(const AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
  begin
    FEntries.Values[UserSettingsDefaultToolchainKey] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(UserSettingsDefaultToolchainKey);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.GetRecentFiles: TStringList;
var
  I: Integer;
  Value: string;
begin
  Result := TStringList.Create;
  for I := 0 to UserSettingsRecentLimit - 1 do
  begin
    Value := FEntries.Values[UserSettingsRecentPrefix + IntToStr(I)];
    if Value = '' then
      Break;
    Result.Add(Value);
  end;
end;

procedure TTyUserSettings.NoteRecentFile(const APath: string);
var
  Existing: Integer;
  I: Integer;
  Recent: TStringList;
begin
  if APath = '' then
    Exit;
  Recent := GetRecentFiles;
  try
    Existing := Recent.IndexOf(APath);
    if Existing >= 0 then
      Recent.Delete(Existing);
    Recent.Insert(0, APath);
    while Recent.Count > UserSettingsRecentLimit do
      Recent.Delete(Recent.Count - 1);
    for I := 0 to Recent.Count - 1 do
      FEntries.Values[UserSettingsRecentPrefix + IntToStr(I)] := Recent[I];
  finally
    Recent.Free;
  end;
end;

function TTyUserSettings.GetWorkspaceDefaultToolchainId(
  const AWorkspaceId: string): string;
begin
  if AWorkspaceId = '' then
    Exit('');
  Result := FEntries.Values[UserSettingsWorkspacePrefix + AWorkspaceId +
    UserSettingsWorkspaceSuffix];
end;

procedure TTyUserSettings.SetWorkspaceDefaultToolchainId(const AWorkspaceId,
  AValue: string);
var
  Existing: Integer;
  Key: string;
begin
  if AWorkspaceId = '' then
    Exit;
  Key := UserSettingsWorkspacePrefix + AWorkspaceId +
    UserSettingsWorkspaceSuffix;
  if AValue <> '' then
  begin
    FEntries.Values[Key] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(Key);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.Load: Boolean;
begin
  FEntries.Clear;
  FLoadFailure := '';
  if not FileExists(FPath) then
    Exit(True);
  try
    FEntries.LoadFromFile(FPath);
  except
    on E: Exception do
    begin
      FEntries.Clear;
      FLoadFailure := SettingsFailurePrefix + E.Message;
      Exit(False);
    end;
  end;
  Result := True;
end;

procedure TTyUserSettings.Save;
var
  TemporaryPath: string;
begin
  if not ForceDirectories(FRoot) then
    RaiseLastOSError;
  if FEntries.Values[UserSettingsSchemaKey] = '' then
    FEntries.Values[UserSettingsSchemaKey] := UserSettingsSchemaValue;
  TemporaryPath := FPath + UserSettingsTemporarySuffix;
  if FileExists(TemporaryPath) then
    SysUtils.DeleteFile(TemporaryPath);
  FEntries.SaveToFile(TemporaryPath);
  ReplaceSettingsDocument(TemporaryPath, FPath);
end;

end.
