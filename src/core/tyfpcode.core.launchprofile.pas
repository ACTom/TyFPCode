unit tyfpcode.core.launchprofile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  LaunchProfilesFileName = 'launch-profiles.json';
  LaunchProfilesSchema = 1;

type
  TTyLaunchEnvironment = record
    Name: string;
    Value: string;
  end;

  TTyLaunchProfile = record
    Name: string;
    ProjectPath: string;
    ConfigurationName: string;
    Executable: string;
    ArtifactId: string;
    Arguments: array of string;
    WorkingDirectory: string;
    Environment: array of TTyLaunchEnvironment;
    NewConsoleWindow: Boolean;
  end;

  TTyLaunchProfiles = array of TTyLaunchProfile;

  TTyLaunchProfileStore = class
  private
    FPath: string;
    FProfiles: TTyLaunchProfiles;
    function GetCount: Integer;
    function GetProfile(AIndex: Integer): TTyLaunchProfile;
  public
    constructor Create(const ASidecarPath: string);
    function Find(const AName: string): Integer;
    function Load(out AErrorReason: string): Boolean;
    function Save(out AErrorReason: string): Boolean;
    function TryFind(const AName: string;
      out AProfile: TTyLaunchProfile): Boolean;
    procedure Add(const AProfile: TTyLaunchProfile);
    procedure Clear;
    property Count: Integer read GetCount;
    property Path: string read FPath;
    property Profiles[AIndex: Integer]: TTyLaunchProfile read GetProfile;
  end;

function LaunchProfileSidecarPath(const AWorkspaceRoot: string): string;

implementation

uses
  fpjson, jsonparser;

const
  SidecarReadFailurePrefix =
    'The launch profiles document could not be read: ';
  SidecarWriteFailurePrefix =
    'The launch profiles document could not be written: ';

function LaunchProfileSidecarPath(const AWorkspaceRoot: string): string;
begin
  Result := IncludeTrailingPathDelimiter(AWorkspaceRoot) + '.tyfpcode' +
    PathDelim + LaunchProfilesFileName;
end;

constructor TTyLaunchProfileStore.Create(const ASidecarPath: string);
begin
  inherited Create;
  FPath := ASidecarPath;
end;

function TTyLaunchProfileStore.GetCount: Integer;
begin
  Result := Length(FProfiles);
end;

function TTyLaunchProfileStore.GetProfile(
  AIndex: Integer): TTyLaunchProfile;
begin
  Result := FProfiles[AIndex];
end;

function TTyLaunchProfileStore.Find(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FProfiles) do
    if SameText(FProfiles[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyLaunchProfileStore.TryFind(const AName: string;
  out AProfile: TTyLaunchProfile): Boolean;
var
  Index: Integer;
begin
  Index := Find(AName);
  Result := Index >= 0;
  if Result then
    AProfile := FProfiles[Index]
  else
    AProfile := Default(TTyLaunchProfile);
end;

procedure TTyLaunchProfileStore.Add(const AProfile: TTyLaunchProfile);
begin
  SetLength(FProfiles, Length(FProfiles) + 1);
  FProfiles[High(FProfiles)] := AProfile;
end;

procedure TTyLaunchProfileStore.Clear;
begin
  SetLength(FProfiles, 0);
end;

function ReadSidecarText(const APath: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure WriteSidecarText(const APath, AText: string);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(AText) > 0 then
      Stream.WriteBuffer(AText[1], Length(AText));
  finally
    Stream.Free;
  end;
end;

function JsonString(ADocument: TJSONObject; const AKey: string): string;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtString) then
    Result := Found.AsString
  else
    Result := '';
end;

function JsonFlag(ADocument: TJSONObject; const AKey: string): Boolean;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  Result := Assigned(Found) and (Found.JSONType = jtBoolean) and
    Found.AsBoolean;
end;

function ProfileToJson(const AProfile: TTyLaunchProfile): TJSONObject;
var
  Entry: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  Result := TJSONObject.Create;
  Result.Add('name', AProfile.Name);
  Result.Add('project', AProfile.ProjectPath);
  Result.Add('configuration', AProfile.ConfigurationName);
  Result.Add('executable', AProfile.Executable);
  Result.Add('artifactId', AProfile.ArtifactId);
  List := TJSONArray.Create;
  for Index := 0 to High(AProfile.Arguments) do
    List.Add(AProfile.Arguments[Index]);
  Result.Add('arguments', List);
  Result.Add('workingDirectory', AProfile.WorkingDirectory);
  List := TJSONArray.Create;
  for Index := 0 to High(AProfile.Environment) do
  begin
    Entry := TJSONObject.Create;
    Entry.Add('name', AProfile.Environment[Index].Name);
    Entry.Add('value', AProfile.Environment[Index].Value);
    List.Add(Entry);
  end;
  Result.Add('environment', List);
  Result.Add('newConsoleWindow', AProfile.NewConsoleWindow);
end;

function JsonToProfile(AEntry: TJSONData;
  out AProfile: TTyLaunchProfile): Boolean;
var
  Arguments: TJSONData;
  Entry: TJSONObject;
  Environment: TJSONData;
  Index: Integer;
  Pair: TJSONObject;
begin
  Result := False;
  if not (AEntry is TJSONObject) then
    Exit;
  Entry := TJSONObject(AEntry);
  AProfile := Default(TTyLaunchProfile);
  AProfile.Name := JsonString(Entry, 'name');
  AProfile.ProjectPath := JsonString(Entry, 'project');
  AProfile.ConfigurationName := JsonString(Entry, 'configuration');
  AProfile.Executable := JsonString(Entry, 'executable');
  AProfile.ArtifactId := JsonString(Entry, 'artifactId');
  Arguments := Entry.Find('arguments');
  if Assigned(Arguments) and (Arguments.JSONType = jtArray) then
  begin
    SetLength(AProfile.Arguments, TJSONArray(Arguments).Count);
    for Index := 0 to TJSONArray(Arguments).Count - 1 do
      if TJSONArray(Arguments).Items[Index].JSONType = jtString then
        AProfile.Arguments[Index] :=
          TJSONArray(Arguments).Items[Index].AsString
      else
        AProfile.Arguments[Index] := '';
  end;
  AProfile.WorkingDirectory := JsonString(Entry, 'workingDirectory');
  Environment := Entry.Find('environment');
  if Assigned(Environment) and (Environment.JSONType = jtArray) then
  begin
    SetLength(AProfile.Environment, TJSONArray(Environment).Count);
    for Index := 0 to TJSONArray(Environment).Count - 1 do
    begin
      AProfile.Environment[Index].Name := '';
      AProfile.Environment[Index].Value := '';
      if TJSONArray(Environment).Items[Index] is TJSONObject then
      begin
        Pair := TJSONObject(TJSONArray(Environment).Items[Index]);
        AProfile.Environment[Index].Name := JsonString(Pair, 'name');
        AProfile.Environment[Index].Value := JsonString(Pair, 'value');
      end;
    end;
  end;
  AProfile.NewConsoleWindow := JsonFlag(Entry, 'newConsoleWindow');
  Result := True;
end;

function TTyLaunchProfileStore.Load(out AErrorReason: string): Boolean;
var
  Document: TJSONData;
  Entry: TJSONData;
  Index: Integer;
  Profile: TTyLaunchProfile;
  ProfileList: TJSONData;
begin
  Clear;
  AErrorReason := '';
  Result := False;
  if not FileExists(FPath) then
    Exit(True);
  try
    Document := GetJSON(ReadSidecarText(FPath));
  except
    on E: Exception do
    begin
      AErrorReason := SidecarReadFailurePrefix + FPath + ' - ' + E.Message;
      Exit(False);
    end;
  end;
  try
    if not (Document is TJSONObject) then
    begin
      AErrorReason := SidecarReadFailurePrefix + FPath +
        ' - the document is not an object';
      Exit(False);
    end;
    ProfileList := TJSONObject(Document).Find('profiles');
    if not Assigned(ProfileList) then
      Exit(True);
    if not (ProfileList is TJSONArray) then
    begin
      AErrorReason := SidecarReadFailurePrefix + FPath +
        ' - the profiles entry is not a list';
      Exit(False);
    end;
    for Index := 0 to TJSONArray(ProfileList).Count - 1 do
    begin
      Entry := TJSONArray(ProfileList).Items[Index];
      if not JsonToProfile(Entry, Profile) then
      begin
        AErrorReason := SidecarReadFailurePrefix + FPath +
          ' - a profile entry is not an object';
        Exit(False);
      end;
      Add(Profile);
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

function TTyLaunchProfileStore.Save(out AErrorReason: string): Boolean;
var
  Directory: string;
  Document: TJSONObject;
  Index: Integer;
  List: TJSONArray;
  Temporary: string;
begin
  AErrorReason := '';
  Result := False;
  Document := TJSONObject.Create;
  try
    Document.Add('schema', LaunchProfilesSchema);
    List := TJSONArray.Create;
    for Index := 0 to High(FProfiles) do
      List.Add(ProfileToJson(FProfiles[Index]));
    Document.Add('profiles', List);
    try
      Directory := ExtractFileDir(FPath);
      if (Directory <> '') and not ForceDirectories(Directory) then
        raise EInOutError.Create('The sidecar directory could not be made');
      Temporary := FPath + '.new';
      WriteSidecarText(Temporary, Document.AsJSON);
      if not RenameFile(Temporary, FPath) then
        raise EInOutError.Create('The sidecar could not be replaced');
    except
      on E: Exception do
      begin
        AErrorReason := SidecarWriteFailurePrefix + FPath + ' - ' +
          E.Message;
        Exit(False);
      end;
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

end.
