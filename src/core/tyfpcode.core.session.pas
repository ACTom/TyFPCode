unit tyfpcode.core.session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.documentstore;

const
  SessionFileName = 'session.cfg';
  SessionSchemaKey = 'schema';
  SessionSchemaValue = '1';
  SessionActiveKey = 'active';
  SessionGroupPrefix = 'group.';
  SessionPathPrefix = 'open.';
  SessionProjectKey = 'project';
  SessionNotePrefix = 'note.';
  SessionNoteBookmark = 'bookmark';
  SessionNoteBreakpoint = 'breakpoint';
  SessionNoteEncoding = 'encoding';
  SessionNoteWatch = 'watch';
  SessionTemporarySuffix = '.new';

type
  TTySession = class
  private
    FActiveIndex: Integer;
    FGroups: TStringList;
    FNotes: TStringList;
    FPaths: TStringList;
    FPath: string;
    FProjectPath: string;
    FRoot: string;
    function GetCount: Integer;
    function GetGroup(AIndex: Integer): string;
    function GetGroupCount: Integer;
    function GetPath(AIndex: Integer): string;
  public
    constructor Create(const AStateDirectory: string);
    destructor Destroy; override;
    function Load: Boolean;
    function Restore(AStore: TTyDocumentStore;
      ADropped: TStringList): Integer;
    procedure Capture(AStore: TTyDocumentStore);
    procedure CaptureProject(const AProjectPath: string; AGroups: TStrings);
    procedure CaptureNotes(const AKind: string;
      const ANotes: array of string);
    function NotesOf(const AKind: string): TStringArray;
    procedure Save;
    property ActiveIndex: Integer read FActiveIndex;
    property Count: Integer read GetCount;
    property GroupCount: Integer read GetGroupCount;
    property Groups[AIndex: Integer]: string read GetGroup;
    property Paths[AIndex: Integer]: string read GetPath; default;
    property ProjectPath: string read FProjectPath;
    property StatePath: string read FPath;
  end;

implementation

constructor TTySession.Create(const AStateDirectory: string);
begin
  inherited Create;
  FRoot := IncludeTrailingPathDelimiter(AStateDirectory);
  FPath := FRoot + SessionFileName;
  FPaths := TStringList.Create;
  FGroups := TStringList.Create;
  FNotes := TStringList.Create;
  FActiveIndex := -1;
end;

destructor TTySession.Destroy;
begin
  FGroups.Free;
  FNotes.Free;
  FPaths.Free;
  inherited Destroy;
end;

function TTySession.GetCount: Integer;
begin
  Result := FPaths.Count;
end;

function TTySession.GetGroupCount: Integer;
begin
  Result := FGroups.Count;
end;

function TTySession.GetGroup(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FGroups.Count) then
    Exit('');
  Result := FGroups[AIndex];
end;

procedure TTySession.CaptureProject(const AProjectPath: string;
  AGroups: TStrings);
begin
  FProjectPath := AProjectPath;
  FGroups.Clear;
  if Assigned(AGroups) then
    FGroups.AddStrings(AGroups);
end;

procedure TTySession.CaptureNotes(const AKind: string;
  const ANotes: array of string);
var
  Index: Integer;
  Prefix: string;
begin
  Prefix := SessionNotePrefix + AKind + '.';
  for Index := FNotes.Count - 1 downto 0 do
    if Copy(FNotes[Index], 1, Length(Prefix)) = Prefix then
      FNotes.Delete(Index);
  for Index := 0 to High(ANotes) do
    FNotes.Add(Prefix + IntToStr(Index) + '=' + ANotes[Index]);
end;

function TTySession.NotesOf(const AKind: string): TStringArray;
var
  Index: Integer;
  Prefix: string;
begin
  Result := nil;
  Prefix := SessionNotePrefix + AKind + '.';
  for Index := 0 to FNotes.Count - 1 do
    if Copy(FNotes[Index], 1, Length(Prefix)) = Prefix then
      Insert(Copy(FNotes[Index], Pos('=', FNotes[Index]) + 1, MaxInt),
        Result, Length(Result));
end;

function TTySession.GetPath(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FPaths.Count) then
    Exit('');
  Result := FPaths[AIndex];
end;

procedure TTySession.Capture(AStore: TTyDocumentStore);
var
  I: Integer;
begin
  FPaths.Clear;
  for I := 0 to AStore.Count - 1 do
    FPaths.Add(AStore[I].Path);
  FActiveIndex := AStore.ActiveIndex;
end;

function TTySession.Load: Boolean;
var
  Entries: TStringList;
  I: Integer;
  Value: string;
begin
  FPaths.Clear;
  FGroups.Clear;
  FNotes.Clear;
  FProjectPath := '';
  FActiveIndex := -1;
  if not FileExists(FPath) then
    Exit(True);
  Entries := TStringList.Create;
  try
    Entries.NameValueSeparator := '=';
    try
      Entries.LoadFromFile(FPath);
    except
      on E: Exception do
        Exit(False);
    end;
    I := 0;
    repeat
      Value := Entries.Values[SessionPathPrefix + IntToStr(I)];
      if Value = '' then
        Break;
      FPaths.Add(Value);
      Inc(I);
    until False;
    I := 0;
    repeat
      Value := Entries.Values[SessionGroupPrefix + IntToStr(I)];
      if Value = '' then
        Break;
      FGroups.Add(Value);
      Inc(I);
    until False;
    FProjectPath := Entries.Values[SessionProjectKey];
    for I := 0 to Entries.Count - 1 do
      if Copy(Entries[I], 1, Length(SessionNotePrefix)) =
        SessionNotePrefix then
        FNotes.Add(Entries[I]);
    if not TryStrToInt(Entries.Values[SessionActiveKey], FActiveIndex) then
      FActiveIndex := -1;
  finally
    Entries.Free;
  end;
  Result := True;
end;

procedure TTySession.Save;
var
  Entries: TStringList;
  I: Integer;
  TemporaryPath: string;
begin
  if not ForceDirectories(FRoot) then
    RaiseLastOSError;
  Entries := TStringList.Create;
  try
    Entries.NameValueSeparator := '=';
    Entries.Values[SessionSchemaKey] := SessionSchemaValue;
    for I := 0 to FPaths.Count - 1 do
      Entries.Values[SessionPathPrefix + IntToStr(I)] := FPaths[I];
    Entries.Values[SessionActiveKey] := IntToStr(FActiveIndex);
    for I := 0 to FGroups.Count - 1 do
      Entries.Values[SessionGroupPrefix + IntToStr(I)] := FGroups[I];
    Entries.Values[SessionProjectKey] := FProjectPath;
    Entries.AddStrings(FNotes);
    TemporaryPath := FPath + SessionTemporarySuffix;
    if FileExists(TemporaryPath) then
      SysUtils.DeleteFile(TemporaryPath);
    Entries.SaveToFile(TemporaryPath);
  finally
    Entries.Free;
  end;
  if FileExists(FPath) then
    SysUtils.DeleteFile(FPath);
  if not RenameFile(TemporaryPath, FPath) then
    RaiseLastOSError;
end;

function TTySession.Restore(AStore: TTyDocumentStore;
  ADropped: TStringList): Integer;
var
  ActiveTarget: Integer;
  I: Integer;
  Opened: Integer;
begin
  Result := 0;
  ActiveTarget := -1;
  for I := 0 to FPaths.Count - 1 do
  begin
    if not FileExists(FPaths[I]) then
    begin
      if Assigned(ADropped) then
        ADropped.Add(FPaths[I]);
      Continue;
    end;
    Opened := -1;
    try
      Opened := AStore.Open(FPaths[I]);
      Inc(Result);
    except
      on E: Exception do
        if Assigned(ADropped) then
          ADropped.Add(FPaths[I]);
    end;
    if (I = FActiveIndex) and (Opened >= 0) then
      ActiveTarget := Opened;
  end;
  if ActiveTarget >= 0 then
    AStore.Activate(ActiveTarget);
end;

end.
