unit tyfpcode.app.designerpackages;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process;

type
  TTyDesignerPackage = record
    Name: string;
    Path: string;
  end;

  TTyDesignerPackages = array of TTyDesignerPackage;

  TTyDesignerBuildState = (dbsStandard, dbsBuilding, dbsChecking, dbsReady,
    dbsWanted, dbsFailed);

  TTyDesignerPlaces = record
    SourceFolder: string;
    StandardHost: string;
    OutputFolder: string;
    LazBuild: string;
    LazarusFolder: string;
    ConfigFolder: string;
  end;

  TTyDesignerHosts = class
  private
    FChosen: TTyDesignerPackages;
    FErrors: TStringList;
    FLastLine: string;
    FPartial: string;
    FPlaces: TTyDesignerPlaces;
    FProblem: string;
    FProcesses: ITyProcessFactory;
    FRunner: ITyProcessRunner;
    FStandard: TStringList;
    FState: TTyDesignerBuildState;
    function BuildFolder: string;
    function BuiltHost: string;
    function ConfigFolder: string;
    function HostProject: string;
    procedure Fail(const AText: string);
    procedure ForgetOthers;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ReadStandard;
    procedure StartRunner(const AExecutable: string;
      const AArguments: array of string);
    procedure TakeLine(const ALine: string);
    procedure WriteProject;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const APlaces: TTyDesignerPlaces);
    destructor Destroy; override;
    function Installed: TTyDesignerPackages;
    function Read(const APath: string; out APackage: TTyDesignerPackage;
      out AReason: string): Boolean;
    function IsStandard(const AName: string): Boolean;
    function HostPath: string;
    function Busy: Boolean;
    procedure Choose(const APackages: TTyDesignerPackages);
    procedure Build;
    procedure Cancel;
    procedure Poll;
    property Chosen: TTyDesignerPackages read FChosen;
    property Errors: TStringList read FErrors;
    property LastLine: string read FLastLine;
    property Places: TTyDesignerPlaces read FPlaces write FPlaces;
    property Problem: string read FProblem;
    property State: TTyDesignerBuildState read FState;
  end;

function FindDesignerSources(const AFrom: string): string;
function DesignerPackagesToText(const APackages: TTyDesignerPackages): string;
function DesignerPackagesFromText(const AText: string): TTyDesignerPackages;

resourcestring
  DesignerPackagesNoSources = 'The sources of the designer are not beside ' +
    'this copy of TyFPCode, so it cannot be built with other packages.';
  DesignerPackagesNoLazBuild = 'No lazbuild was found, so the designer ' +
    'cannot be built with other packages.';
  DesignerPackagesNotBuilt = 'The designer could not be built with these ' +
    'packages (exit code %d). The one before stays in use.';
  DesignerPackagesNotSound = 'The designer built with these packages did ' +
    'not pass its own check (exit code %d). The one before stays in use.';
  DesignerPackageRunTimeOnly = '%s is a run-time package. Choose the ' +
    'package that Lazarus installs for it; its name often ends in "dt" or ' +
    '"dsgn".';
  DesignerPackageStandard = '%s is already part of the designer.';

implementation

uses
  md5, tyfpcode.core.package, tyfpcode.core.project,
  tyfpcode.lazarus.lpiprovider, tyfpcode.lazarus.lpkprovider;

const
  HostName = 'tyfpcode.designerhost';
  HostFolder = 'worker/designerhost';
  BuiltName = 'tyfpcode-designerhost';
  ReadyName = 'ready';
  RunTimeKind = 'RunTime';
  ErrorsKept = 50;
  OwnPackages: array[0..5] of string = ('tycontrols_dt', 'SynEditDsgn',
    'AllSynEditDsgn', 'LazControlDsgn', 'DateTimeCtrlsDsgn',
    'TurboPowerIProDsgn');

function FindDesignerSources(const AFrom: string): string;
var
  Folder, Parent: string;
begin
  Folder := ExcludeTrailingPathDelimiter(ExpandFileName(AFrom));
  repeat
    if FileExists(Folder + PathDelim + SetDirSeparators(HostFolder + '/' +
      HostName + '.lpi')) then
      Exit(Folder);
    Parent := ExcludeTrailingPathDelimiter(ExtractFilePath(Folder));
    if (Parent = '') or (Parent = Folder) then
      Exit('');
    Folder := Parent;
  until False;
end;

function DesignerPackagesToText(const APackages: TTyDesignerPackages): string;
var
  Package: TTyDesignerPackage;
begin
  Result := '';
  for Package in APackages do
  begin
    if Result <> '' then
      Result := Result + '|';
    Result := Result + Package.Name + '>' + Package.Path;
  end;
end;

function DesignerPackagesFromText(const AText: string): TTyDesignerPackages;
var
  Cut: Integer;
  Part: string;
begin
  Result := nil;
  for Part in AText.Split(['|']) do
  begin
    Cut := Pos('>', Part);
    if Cut < 2 then
      Continue;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)].Name := Copy(Part, 1, Cut - 1);
    Result[High(Result)].Path := Copy(Part, Cut + 1, MaxInt);
  end;
end;

function FileMark(const APath: string): string;
var
  Search: TSearchRec;
begin
  Result := APath;
  if FindFirst(APath, faAnyFile, Search) = 0 then
  begin
    Result := Result + '|' + IntToStr(Search.Size) + '|' +
      FormatDateTime('yyyymmddhhnnss', Search.TimeStamp);
    SysUtils.FindClose(Search);
  end;
end;

procedure WriteText(const APath, AText: string);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if AText <> '' then
      Stream.WriteBuffer(AText[1], Length(AText));
  finally
    Stream.Free;
  end;
end;

function ReadText(const APath: string): string;
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Result <> '' then
      Stream.ReadBuffer(Result[1], Length(Result));
  finally
    Stream.Free;
  end;
end;

procedure RemoveTree(const AFolder: string);
var
  Search: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(AFolder) + '*', faAnyFile,
    Search) = 0 then
  begin
    repeat
      if (Search.Name = '.') or (Search.Name = '..') then
        Continue;
      if Search.Attr and faDirectory <> 0 then
        RemoveTree(IncludeTrailingPathDelimiter(AFolder) + Search.Name)
      else
        SysUtils.DeleteFile(IncludeTrailingPathDelimiter(AFolder) +
          Search.Name);
    until FindNext(Search) <> 0;
    SysUtils.FindClose(Search);
  end;
  RemoveDir(AFolder);
end;

constructor TTyDesignerHosts.Create(const AProcesses: ITyProcessFactory;
  const APlaces: TTyDesignerPlaces);
begin
  inherited Create;
  FProcesses := AProcesses;
  FPlaces := APlaces;
  FErrors := TStringList.Create;
  FStandard := TStringList.Create;
  FStandard.CaseSensitive := False;
end;

destructor TTyDesignerHosts.Destroy;
begin
  Cancel;
  FStandard.Free;
  FErrors.Free;
  inherited Destroy;
end;

function TTyDesignerHosts.HostProject: string;
begin
  Result := IncludeTrailingPathDelimiter(FPlaces.SourceFolder) +
    SetDirSeparators(HostFolder + '/' + HostName + '.lpi');
end;

function TTyDesignerHosts.ConfigFolder: string;
begin
  Result := FPlaces.ConfigFolder;
  if Result = '' then
    Result := DefaultLazarusConfigDirectory;
end;

procedure TTyDesignerHosts.ReadStandard;
var
  Index: Integer;
  Name, Reason: string;
  Project: TTyProject;
begin
  if (FStandard.Count > 0) or (FPlaces.SourceFolder = '') or
    not TTyLpiProvider.TryOpen(HostProject, Project, Reason) then
    Exit;
  try
    for Index := 0 to Project.PackageCount - 1 do
      FStandard.Add(Project.Packages[Index]);
    for Name in OwnPackages do
      FStandard.Add(Name);
  finally
    Project.Free;
  end;
end;

function TTyDesignerHosts.IsStandard(const AName: string): Boolean;
begin
  ReadStandard;
  Result := FStandard.IndexOf(AName) >= 0;
end;

function RegistersComponents(APackage: TTyPackage): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to APackage.FileCount - 1 do
    if APackage.Files[Index].Registers and
      APackage.Files[Index].FileExists and
      (Pos('registercomponents', LowerCase(ReadText(
      APackage.Files[Index].Path))) > 0) then
      Exit(True);
  Result := False;
end;

function TTyDesignerHosts.Installed: TTyDesignerPackages;
var
  Line, Name, Reason: string;
  Links: TTyPackageLinks;
  Lines: TStringList;
  Package: TTyPackage;
  Path: string;
begin
  Result := nil;
  Path := IncludeTrailingPathDelimiter(ConfigFolder) + 'staticpackages.inc';
  if not FileExists(Path) then
    Exit;
  Links := TTyPackageLinks.Create(FPlaces.LazarusFolder, ConfigFolder);
  Lines := TStringList.Create;
  try
    Lines.Text := ReadText(Path);
    for Line in Lines do
    begin
      Name := Trim(StringReplace(Line, ',', '', [rfReplaceAll]));
      if (Name = '') or (Copy(Name, 1, 2) = '//') or IsStandard(Name) then
        Continue;
      Path := Links.Locate(Name);
      if (Path = '') or not TTyLpkProvider.TryOpen(Path, Package, Reason) then
        Continue;
      try
        if not RegistersComponents(Package) then
          Continue;
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)].Name := Package.Name;
        Result[High(Result)].Path := Path;
      finally
        Package.Free;
      end;
    end;
  finally
    Lines.Free;
    Links.Free;
  end;
end;

function TTyDesignerHosts.Read(const APath: string;
  out APackage: TTyDesignerPackage; out AReason: string): Boolean;
var
  Package: TTyPackage;
begin
  APackage := Default(TTyDesignerPackage);
  Result := TTyLpkProvider.TryOpen(APath, Package, AReason);
  if not Result then
    Exit;
  try
    APackage.Name := Package.Name;
    APackage.Path := Package.Path;
    Result := False;
    if IsStandard(Package.Name) then
      AReason := Format(DesignerPackageStandard, [Package.Name])
    else if Copy(Package.PackageKind, 1, Length(RunTimeKind)) = RunTimeKind
    then
      AReason := Format(DesignerPackageRunTimeOnly, [Package.Name])
    else
      Result := True;
  finally
    Package.Free;
  end;
end;

function TTyDesignerHosts.BuildFolder: string;
var
  Marks: string;
  Package: TTyDesignerPackage;
begin
  Marks := FileMark(FPlaces.StandardHost) + #10 + FPlaces.LazarusFolder;
  for Package in FChosen do
    Marks := Marks + #10 + Package.Name + '|' + FileMark(Package.Path);
  Result := IncludeTrailingPathDelimiter(FPlaces.OutputFolder) +
    MD5Print(MD5String(Marks));
end;

function TTyDesignerHosts.BuiltHost: string;
begin
  Result := BuildFolder + PathDelim + BuiltName +
    ExtractFileExt(FPlaces.StandardHost);
end;

function TTyDesignerHosts.HostPath: string;
begin
  Result := FPlaces.StandardHost;
  if (Length(FChosen) > 0) and FileExists(BuildFolder + PathDelim +
    ReadyName) and FileExists(BuiltHost) then
    Result := BuiltHost;
end;

function TTyDesignerHosts.Busy: Boolean;
begin
  Result := FState in [dbsBuilding, dbsChecking];
end;

procedure TTyDesignerHosts.Choose(const APackages: TTyDesignerPackages);
begin
  Cancel;
  FChosen := Copy(APackages);
  FProblem := '';
  FErrors.Clear;
  if Length(FChosen) = 0 then
    FState := dbsStandard
  else if HostPath <> FPlaces.StandardHost then
    FState := dbsReady
  else
    FState := dbsWanted;
end;

procedure TTyDesignerHosts.Fail(const AText: string);
begin
  FProblem := AText;
  FState := dbsFailed;
end;

procedure TTyDesignerHosts.WriteProject;
var
  Folder, Reason, SourceProgram, Text: string;
  Index: Integer;
  Package: TTyDesignerPackage;
  Project: TTyProject;

  function Escaped(const AText: string): string;
  begin
    Result := StringReplace(AText, '&', '&amp;', [rfReplaceAll]);
    Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  end;

  procedure Require(const AName, APath: string);
  begin
    Text := Text + '      <Item>'#10'        <PackageName Value="' +
      Escaped(AName) + '"/>'#10;
    if APath <> '' then
      Text := Text + '        <DefaultFilename Value="' + Escaped(APath) +
        '" Prefer="True"/>'#10;
    Text := Text + '      </Item>'#10;
  end;

  function SearchedFolder(const AFolder: string): string;
  begin
    Result := AFolder;
    if Pos('$', AFolder) > 0 then
      Result := Copy(AFolder, Pos('$', AFolder), MaxInt);
  end;

begin
  if not TTyLpiProvider.TryOpen(HostProject, Project, Reason) then
    raise EInOutError.Create(Reason);
  try
    Text := '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
      '  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
      '    <General>'#10'      <Flags>'#10 +
      '        <MainUnitHasCreateFormStatements Value="False"/>'#10 +
      '        <MainUnitHasTitleStatement Value="False"/>'#10 +
      '      </Flags>'#10'      <Title Value="' + BuiltName + '"/>'#10 +
      '      <ResourceType Value="res"/>'#10'    </General>'#10 +
      '    <BuildModes>'#10 +
      '      <Item Name="Default" Default="True"/>'#10 +
      '      <SharedMatrixOptions Count="1">'#10 +
      '        <Item1 ID="DesignerPackages" Targets="-#project,*" ' +
      'Modes="Default" Type="OutDir" Value="$(ProjPath)../packages/' +
      '$(TargetCPU)-$(TargetOS)-$(LCLWidgetType)/$(PkgName)"/>'#10 +
      '      </SharedMatrixOptions>'#10'    </BuildModes>'#10 +
      '    <RequiredPackages>'#10;
    for Index := 0 to Project.PackageCount - 1 do
      Require(Project.Packages[Index], '');
    for Package in FChosen do
      Require(Package.Name, Package.Path);
    Folder := ExtractFilePath(HostProject);
    Text := Text + '    </RequiredPackages>'#10'    <Units>'#10 +
      '      <Unit>'#10'        <Filename Value="' + HostName + '.lpr"/>'#10 +
      '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
      '    </Units>'#10'  </ProjectOptions>'#10'  <CompilerOptions>'#10 +
      '    <Version Value="11"/>'#10'    <Target>'#10 +
      '      <Filename Value="' + BuiltName + '"/>'#10'    </Target>'#10 +
      '    <SearchPaths>'#10'      <OtherUnitFiles Value="' +
      Escaped(ExcludeTrailingPathDelimiter(Folder));
    for Index := 0 to Project.UnitPathCount - 1 do
      Text := Text + ';' + Escaped(SearchedFolder(
        Project.UnitPaths[Index]));
    Text := Text + '"/>'#10'      <UnitOutputDirectory Value="lib"/>'#10 +
      '    </SearchPaths>'#10'    <Linking>'#10'      <Debugging>'#10 +
      '        <GenerateDebugInfo Value="False"/>'#10 +
      '        <StripSymbols Value="True"/>'#10'      </Debugging>'#10 +
      '    </Linking>'#10'  </CompilerOptions>'#10'</CONFIG>'#10;
  finally
    Project.Free;
  end;
  if not ForceDirectories(BuildFolder) then
    raise EInOutError.Create(BuildFolder);
  WriteText(BuildFolder + PathDelim + HostName + '.lpi', Text);
  SourceProgram := ReadText(Folder + HostName + '.lpr');
  Text := '';
  for Package in FChosen do
    Text := Text + '  ' + Package.Name + ','#10;
  Index := Pos('  Interfaces,', SourceProgram);
  if Index = 0 then
    raise EInOutError.Create(Folder + HostName + '.lpr');
  WriteText(BuildFolder + PathDelim + HostName + '.lpr',
    Copy(SourceProgram, 1, Index - 1) + '  Interfaces,'#10 + Text + '  ' +
    TrimLeft(Copy(SourceProgram, Index + Length('  Interfaces,'), MaxInt)));
  WriteText(BuildFolder + PathDelim + HostName + '.res',
    ReadText(Folder + HostName + '.res'));
end;

procedure TTyDesignerHosts.StartRunner(const AExecutable: string;
  const AArguments: array of string);
var
  Index: Integer;
  Spec: TProcessSpec;
begin
  Spec := Default(TProcessSpec);
  Spec.Executable := AExecutable;
  SetLength(Spec.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Spec.Arguments[Index] := AArguments[Index];
  Spec.WorkingDirectory := BuildFolder;
  FPartial := '';
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(Spec);
end;

procedure TTyDesignerHosts.Build;
var
  Project: string;
begin
  Cancel;
  FProblem := '';
  FErrors.Clear;
  FLastLine := '';
  if Length(FChosen) = 0 then
  begin
    FState := dbsStandard;
    Exit;
  end;
  if FPlaces.SourceFolder = '' then
  begin
    Fail(DesignerPackagesNoSources);
    Exit;
  end;
  if (FPlaces.LazBuild = '') or not FileExists(FPlaces.LazBuild) then
  begin
    Fail(DesignerPackagesNoLazBuild);
    Exit;
  end;
  try
    WriteProject;
    SysUtils.DeleteFile(BuildFolder + PathDelim + ReadyName);
    FState := dbsBuilding;
    Project := BuildFolder + PathDelim + HostName + '.lpi';
    if FPlaces.ConfigFolder <> '' then
      StartRunner(FPlaces.LazBuild, ['--pcp=' + FPlaces.ConfigFolder,
        Project])
    else
      StartRunner(FPlaces.LazBuild, [Project]);
  except
    on E: Exception do
      Fail(E.Message);
  end;
end;

procedure TTyDesignerHosts.Cancel;
begin
  if Assigned(FRunner) then
  begin
    FRunner.SetOnExit(nil);
    FRunner.SetOnChunk(nil);
    FRunner.RequestStop;
    FRunner := nil;
  end;
  if Busy then
    FState := dbsWanted;
end;

procedure TTyDesignerHosts.Poll;
var
  Runner: ITyProcessRunner;
begin
  Runner := FRunner;
  if Assigned(Runner) then
    Runner.Poll;
end;

procedure TTyDesignerHosts.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
var
  Cut: SizeInt;
begin
  FPartial := FPartial + AText;
  Cut := Pos(#10, FPartial);
  while Cut > 0 do
  begin
    TakeLine(TrimRight(Copy(FPartial, 1, Cut - 1)));
    Delete(FPartial, 1, Cut);
    Cut := Pos(#10, FPartial);
  end;
end;

procedure TTyDesignerHosts.TakeLine(const ALine: string);
begin
  if Trim(ALine) = '' then
    Exit;
  FLastLine := ALine;
  if ((Pos('Error:', ALine) > 0) or (Pos('Fatal:', ALine) > 0)) and
    (FErrors.Count < ErrorsKept) then
    FErrors.Add(ALine);
end;

procedure TTyDesignerHosts.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  TakeLine(FPartial);
  FPartial := '';
  FRunner := nil;
  if FState = dbsBuilding then
  begin
    if (AExitCode <> 0) or not FileExists(BuiltHost) then
    begin
      Fail(Format(DesignerPackagesNotBuilt, [AExitCode]));
      Exit;
    end;
    FErrors.Clear;
    FState := dbsChecking;
    try
      StartRunner(BuiltHost, ['--selftest', '--lazarus=' +
        FPlaces.LazarusFolder]);
    except
      on E: Exception do
        Fail(E.Message);
    end;
    Exit;
  end;
  if AExitCode <> 0 then
  begin
    if FLastLine <> '' then
      FErrors.Add(FLastLine);
    Fail(Format(DesignerPackagesNotSound, [AExitCode]));
    Exit;
  end;
  WriteText(BuildFolder + PathDelim + ReadyName, DesignerPackagesToText(
    FChosen));
  FState := dbsReady;
  ForgetOthers;
end;

procedure TTyDesignerHosts.ForgetOthers;
var
  Kept: string;
  Search: TSearchRec;
begin
  Kept := ExtractFileName(BuildFolder);
  if FindFirst(IncludeTrailingPathDelimiter(FPlaces.OutputFolder) + '*',
    faDirectory, Search) <> 0 then
    Exit;
  repeat
    if (Length(Search.Name) = Length(Kept)) and (Search.Name <> Kept) then
      RemoveTree(IncludeTrailingPathDelimiter(FPlaces.OutputFolder) +
        Search.Name);
  until FindNext(Search) <> 0;
  SysUtils.FindClose(Search);
end;

end.
