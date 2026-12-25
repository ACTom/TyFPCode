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
  UserSettingsCrossCompilersKey = 'cross.compilers';
  UserSettingsProjectsFolderKey = 'projects.folder';
  UserSettingsProjectChoicePrefix = 'project.choice:';
  UserSettingsWorkspaceSuffix = '.default-toolchain-id';
  UserSettingsRecentPrefix = 'recent.';
  UserSettingsRecentLimit = 10;
  UserSettingsTemporarySuffix = '.new';
  UserSettingsLayoutBottomPageKey = 'layout.bottom-page';
  UserSettingsLayoutBottomCollapsedKey = 'layout.bottom-collapsed';
  UserSettingsLayoutLeftCollapsedKey = 'layout.left-collapsed';
  UserSettingsLayoutRightCollapsedKey = 'layout.right-collapsed';
  UserSettingsLayoutToolWindowKey = 'layout.shell.v3';
  UserSettingsLayoutExplorerSectionsKey = 'layout.explorer-sections';
  UserSettingsDebugColumnsKey = 'layout.debug-columns';
  UserSettingsDebugWidthKey = 'layout.debug-width';
  DebugTextKeys: array[0..1] of string = (UserSettingsDebugColumnsKey,
    UserSettingsDebugWidthKey);
  UserSettingsLayoutBottomPageDefault = 'output';
  UserSettingsThemeKey = 'appearance.theme';
  UserSettingsDesignOptionsKey = 'designer.options';
  UserSettingsDesignPackagesKey = 'designer.packages';
  UserSettingsDesignFavoritesKey = 'designer.favorites';

type
  TTyUserSettings = class
  private
    FEntries: TStringList;
    FKnown: TStringList;
    FMet: TStringArray;
    FStamp: string;
    FLoadFailure: string;
    FPath: string;
    FRoot: string;
    function GetDefaultToolchainId: string;
    function GetRecentFiles: TStringList;
    function GetWorkspaceDefaultToolchainId(
      const AWorkspaceId: string): string;
    function GetLayoutBottomPage: string;
    function GetLayoutBottomCollapsed: Boolean;
    function GetLayoutLeftCollapsed: Boolean;
    function GetLayoutRightCollapsed: Boolean;
    function GetToolWindowLayout: string;
    function GetExplorerSections: string;
    function GetDebugText(AIndex: Integer): string;
    function GetDesignOptions: string;
    function GetDesignFavorites: string;
    function GetDesignPackages: string;
    function GetTheme: string;
    function LayoutCollapsedValue(const AKey: string): Boolean;
    function Merge(out AKeys: TStringArray): Boolean;
    procedure SetLayoutBottomPage(const AValue: string);
    procedure SetLayoutBottomCollapsed(AValue: Boolean);
    procedure SetLayoutLeftCollapsed(AValue: Boolean);
    procedure SetLayoutRightCollapsed(AValue: Boolean);
    procedure SetToolWindowLayout(const AValue: string);
    procedure SetExplorerSections(const AValue: string);
    procedure SetDebugText(AIndex: Integer; const AValue: string);
    procedure SetDesignOptions(const AValue: string);
    procedure SetDesignFavorites(const AValue: string);
    procedure SetDesignPackages(const AValue: string);
    function GetText(const AKey: string): string;
    procedure StoreText(const AKey, AValue: string);
    procedure SetTheme(const AValue: string);
    function GetCrossCompilers: string;
    function GetProjectChoice(const APath: string): string;
    function GetProjectsFolder: string;
    procedure SetCrossCompilers(const AValue: string);
    procedure SetProjectChoice(const APath, AValue: string);
    procedure SetProjectsFolder(const AValue: string);
    procedure StoreLayoutCollapsed(const AKey: string; AValue: Boolean);
    procedure SetDefaultToolchainId(const AValue: string);
    procedure SetWorkspaceDefaultToolchainId(const AWorkspaceId,
      AValue: string);
  public
    constructor Create(const ARootDirectory: string);
    destructor Destroy; override;
    function Load: Boolean;
    procedure NoteRecentFile(const APath: string);
    procedure Save;
    function TakeChanges(out AKeys: TStringArray): Boolean;
    property DefaultToolchainId: string read GetDefaultToolchainId
      write SetDefaultToolchainId;
    property LayoutBottomPage: string read GetLayoutBottomPage
      write SetLayoutBottomPage;
    property LayoutBottomCollapsed: Boolean read GetLayoutBottomCollapsed
      write SetLayoutBottomCollapsed;
    property LayoutLeftCollapsed: Boolean read GetLayoutLeftCollapsed
      write SetLayoutLeftCollapsed;
    property LayoutRightCollapsed: Boolean read GetLayoutRightCollapsed
      write SetLayoutRightCollapsed;
    property ToolWindowLayout: string read GetToolWindowLayout
      write SetToolWindowLayout;
    property ExplorerSections: string read GetExplorerSections
      write SetExplorerSections;
    property DebugColumns: string index 0 read GetDebugText
      write SetDebugText;
    property DebugWidth: string index 1 read GetDebugText
      write SetDebugText;
    property DesignOptions: string read GetDesignOptions
      write SetDesignOptions;
    property DesignFavorites: string read GetDesignFavorites
      write SetDesignFavorites;
    property DesignPackages: string read GetDesignPackages
      write SetDesignPackages;
    property CrossCompilers: string read GetCrossCompilers
      write SetCrossCompilers;
    property ProjectChoice[const APath: string]: string
      read GetProjectChoice write SetProjectChoice;
    property ProjectsFolder: string read GetProjectsFolder
      write SetProjectsFolder;
    property Theme: string read GetTheme write SetTheme;
    property RecentFiles: TStringList read GetRecentFiles;
    property WorkspaceDefaultToolchainId[const AWorkspaceId: string]:
      string read GetWorkspaceDefaultToolchainId
      write SetWorkspaceDefaultToolchainId;
    property Values[const AKey: string]: string read GetText
      write StoreText;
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

function StampOnDisk(const APath: string): string;
var
  Found: TSearchRec;
begin
  Result := '';
  if SysUtils.FindFirst(APath, faAnyFile, Found) <> 0 then
    Exit;
  {$IFDEF WINDOWS}
  Result := IntToStr(Int64(Found.FindData.ftLastWriteTime)) + ':' +
    IntToStr(Found.Size);
  {$ELSE}
  Result := IntToStr(Found.Time) + ':' + IntToStr(Found.Size);
  {$ENDIF}
  SysUtils.FindClose(Found);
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
  FKnown := TStringList.Create;
  FEntries.NameValueSeparator := '=';
end;

destructor TTyUserSettings.Destroy;
begin
  FKnown.Free;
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
  if (APath = '') or SameFileName(APath, FPath) then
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

function TTyUserSettings.GetLayoutBottomPage: string;
begin
  Result := FEntries.Values[UserSettingsLayoutBottomPageKey];
  if Result = '' then
    Result := UserSettingsLayoutBottomPageDefault;
end;

procedure TTyUserSettings.SetLayoutBottomPage(const AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
  begin
    FEntries.Values[UserSettingsLayoutBottomPageKey] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(UserSettingsLayoutBottomPageKey);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.LayoutCollapsedValue(const AKey: string): Boolean;
var
  Raw: string;
begin
  Raw := FEntries.Values[AKey];
  Result := (Raw = '1') or (Raw = 'true');
end;

procedure TTyUserSettings.StoreLayoutCollapsed(const AKey: string;
  AValue: Boolean);
begin
  if AValue then
    FEntries.Values[AKey] := '1'
  else
    FEntries.Values[AKey] := '0';
end;

function TTyUserSettings.GetLayoutBottomCollapsed: Boolean;
begin
  Result := LayoutCollapsedValue(UserSettingsLayoutBottomCollapsedKey);
end;

procedure TTyUserSettings.SetLayoutBottomCollapsed(AValue: Boolean);
begin
  StoreLayoutCollapsed(UserSettingsLayoutBottomCollapsedKey, AValue);
end;

function TTyUserSettings.GetLayoutLeftCollapsed: Boolean;
begin
  Result := LayoutCollapsedValue(UserSettingsLayoutLeftCollapsedKey);
end;

procedure TTyUserSettings.SetLayoutLeftCollapsed(AValue: Boolean);
begin
  StoreLayoutCollapsed(UserSettingsLayoutLeftCollapsedKey, AValue);
end;

function TTyUserSettings.GetLayoutRightCollapsed: Boolean;
begin
  Result := LayoutCollapsedValue(UserSettingsLayoutRightCollapsedKey);
end;

procedure TTyUserSettings.SetLayoutRightCollapsed(AValue: Boolean);
begin
  StoreLayoutCollapsed(UserSettingsLayoutRightCollapsedKey, AValue);
end;

function TTyUserSettings.GetDesignOptions: string;
begin
  Result := FEntries.Values[UserSettingsDesignOptionsKey];
end;

procedure TTyUserSettings.SetDesignOptions(const AValue: string);
begin
  StoreText(UserSettingsDesignOptionsKey, AValue);
end;

function TTyUserSettings.GetDesignFavorites: string;
begin
  Result := FEntries.Values[UserSettingsDesignFavoritesKey];
end;

procedure TTyUserSettings.SetDesignFavorites(const AValue: string);
begin
  StoreText(UserSettingsDesignFavoritesKey, AValue);
end;

function TTyUserSettings.GetDesignPackages: string;
begin
  Result := FEntries.Values[UserSettingsDesignPackagesKey];
end;

procedure TTyUserSettings.SetDesignPackages(const AValue: string);
begin
  StoreText(UserSettingsDesignPackagesKey, AValue);
end;

function TTyUserSettings.GetCrossCompilers: string;
begin
  Result := FEntries.Values[UserSettingsCrossCompilersKey];
end;

procedure TTyUserSettings.SetCrossCompilers(const AValue: string);
begin
  StoreText(UserSettingsCrossCompilersKey, AValue);
end;

function TTyUserSettings.GetProjectsFolder: string;
begin
  Result := FEntries.Values[UserSettingsProjectsFolderKey];
end;

procedure TTyUserSettings.SetProjectsFolder(const AValue: string);
begin
  StoreText(UserSettingsProjectsFolderKey, AValue);
end;

function ProjectChoiceKey(const APath: string): string;
begin
  Result := UserSettingsProjectChoicePrefix + StringReplace(
    UTF8Encode(WideLowerCase(UTF8Decode(APath))), '=', '?', [rfReplaceAll]);
end;

function TTyUserSettings.GetProjectChoice(const APath: string): string;
begin
  Result := FEntries.Values[ProjectChoiceKey(APath)];
end;

procedure TTyUserSettings.SetProjectChoice(const APath, AValue: string);
begin
  StoreText(ProjectChoiceKey(APath), AValue);
end;

function TTyUserSettings.GetText(const AKey: string): string;
begin
  Result := FEntries.Values[AKey];
end;

procedure TTyUserSettings.StoreText(const AKey, AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
  begin
    FEntries.Values[AKey] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(AKey);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.GetTheme: string;
begin
  Result := FEntries.Values[UserSettingsThemeKey];
end;

procedure TTyUserSettings.SetTheme(const AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
  begin
    FEntries.Values[UserSettingsThemeKey] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(UserSettingsThemeKey);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.GetToolWindowLayout: string;
begin
  Result := FEntries.Values[UserSettingsLayoutToolWindowKey];
end;

procedure TTyUserSettings.SetToolWindowLayout(const AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
  begin
    FEntries.Values[UserSettingsLayoutToolWindowKey] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(UserSettingsLayoutToolWindowKey);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.GetDebugText(AIndex: Integer): string;
begin
  Result := GetText(DebugTextKeys[AIndex]);
end;

procedure TTyUserSettings.SetDebugText(AIndex: Integer;
  const AValue: string);
begin
  StoreText(DebugTextKeys[AIndex], AValue);
end;

function TTyUserSettings.GetExplorerSections: string;
begin
  Result := FEntries.Values[UserSettingsLayoutExplorerSectionsKey];
end;

procedure TTyUserSettings.SetExplorerSections(const AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
  begin
    FEntries.Values[UserSettingsLayoutExplorerSectionsKey] := AValue;
    Exit;
  end;
  Existing := FEntries.IndexOfName(UserSettingsLayoutExplorerSectionsKey);
  if Existing >= 0 then
    FEntries.Delete(Existing);
end;

function TTyUserSettings.Load: Boolean;
begin
  FEntries.Clear;
  FKnown.Clear;
  FLoadFailure := '';
  FStamp := StampOnDisk(FPath);
  if not FileExists(FPath) then
    Exit(True);
  try
    FEntries.LoadFromFile(FPath);
    FKnown.Assign(FEntries);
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

procedure PutEntry(AEntries: TStringList; const AKey, AValue: string);
var
  Existing: Integer;
begin
  if AValue <> '' then
    AEntries.Values[AKey] := AValue
  else
  begin
    Existing := AEntries.IndexOfName(AKey);
    if Existing >= 0 then
      AEntries.Delete(Existing);
  end;
end;

function TTyUserSettings.Merge(out AKeys: TStringArray): Boolean;
var
  Found, Merged, Names: TStringList;
  Index: Integer;
  Name: string;

  procedure Collect(AEntries: TStringList);
  var
    Entry: Integer;
  begin
    for Entry := 0 to AEntries.Count - 1 do
      if (AEntries.Names[Entry] <> '') and
        (Names.IndexOf(AEntries.Names[Entry]) < 0) then
        Names.Add(AEntries.Names[Entry]);
  end;

begin
  AKeys := nil;
  Result := True;
  if not FileExists(FPath) then
    Exit;
  Found := TStringList.Create;
  Merged := TStringList.Create;
  Names := TStringList.Create;
  try
    try
      Found.LoadFromFile(FPath);
    except
      on EStreamError do
        Exit(False);
    end;
    if Found.Text = FKnown.Text then
      Exit;
    Merged.Assign(Found);
    Collect(FKnown);
    Collect(FEntries);
    Collect(Found);
    for Index := 0 to Names.Count - 1 do
    begin
      Name := Names[Index];
      if FEntries.Values[Name] <> FKnown.Values[Name] then
        PutEntry(Merged, Name, FEntries.Values[Name]);
      if Merged.Values[Name] <> FEntries.Values[Name] then
        AKeys := Concat(AKeys, [Name]);
    end;
    FEntries.Assign(Merged);
    FKnown.Assign(Found);
  finally
    Names.Free;
    Merged.Free;
    Found.Free;
  end;
end;

function TTyUserSettings.TakeChanges(out AKeys: TStringArray): Boolean;
var
  Found: TStringArray;
  Stamp: string;
begin
  Stamp := StampOnDisk(FPath);
  if (Stamp <> FStamp) and Merge(Found) then
  begin
    FStamp := Stamp;
    FMet := Concat(FMet, Found);
  end;
  AKeys := FMet;
  FMet := nil;
  Result := AKeys <> nil;
end;

procedure TTyUserSettings.Save;
var
  Found: TStringArray;
  TemporaryPath: string;
begin
  if not ForceDirectories(FRoot) then
    RaiseLastOSError;
  if Merge(Found) then
    FMet := Concat(FMet, Found);
  if FEntries.Values[UserSettingsSchemaKey] = '' then
    FEntries.Values[UserSettingsSchemaKey] := UserSettingsSchemaValue;
  TemporaryPath := FPath + UserSettingsTemporarySuffix;
  if FileExists(TemporaryPath) then
    SysUtils.DeleteFile(TemporaryPath);
  FEntries.SaveToFile(TemporaryPath);
  ReplaceSettingsDocument(TemporaryPath, FPath);
  FKnown.Assign(FEntries);
  FStamp := StampOnDisk(FPath);
end;

end.
