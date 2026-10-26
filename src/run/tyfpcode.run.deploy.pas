unit tyfpcode.run.deploy;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.buildcontext,
  tyfpcode.core.launchprofile,
  tyfpcode.core.process;

const
  LocalDeployProviderName = 'local-copy';
  DeployNotRunnablePrefix =
    'The artifact is buildable but not runnable in the current environment: ';
  DeployUnknownArtifactPrefix =
    'The launch profile names an artifact that is not known: ';
  DeployArtifactMissingPrefix = 'The artifact file was not found: ';
  DeployDestinationMissingPrefix = 'The deploy destination was not declared: ';
  DeployCopyFailedPrefix = 'The artifact could not be deployed: ';

type
  TTyArtifactKind = (akExecutable, akLibrary, akPackage, akTestBinary,
    akDebugSymbols, akMapFile, akApplicationBundle, akDeployableDirectory);

  TTyArtifact = record
    Id: string;
    Kind: TTyArtifactKind;
    ProjectPath: string;
    BuildRecord: string;
    Platform: string;
    PrimaryOutput: string;
    OutputPaths: array of string;
  end;

  TTyArtifacts = array of TTyArtifact;

  TTyDeployTarget = record
    Name: string;
    Environment: string;
    DestinationDirectory: string;
    Platform: string;
  end;

  TTyDeployOperation = record
    ProviderName: string;
    ArtifactId: string;
    SourceLocation: string;
    DeployedLocation: string;
  end;

  TTyDeployLaunchResult = record
    Launched: Boolean;
    NotRunnable: Boolean;
    DeployedLocation: string;
    Reason: string;
  end;

  IDeployProvider = interface
    function ProviderName: string;
    function CanDeploy(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget): Boolean;
    function Deploy(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget; out AOperation: TTyDeployOperation;
      out AError: string): Boolean;
  end;

  TTyArtifactRegistry = class
  private
    FArtifacts: TTyArtifacts;
    function GetCount: Integer;
    function GetArtifact(AIndex: Integer): TTyArtifact;
  public
    procedure Add(const AArtifact: TTyArtifact);
    procedure Clear;
    function Find(const AId: string): Integer;
    function TryFind(const AId: string; out AArtifact: TTyArtifact): Boolean;
    property Count: Integer read GetCount;
    property Artifacts[AIndex: Integer]: TTyArtifact read GetArtifact; default;
  end;

  TTyLocalDeployProvider = class(TInterfacedObject, IDeployProvider)
  public
    function ProviderName: string;
    function CanDeploy(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget): Boolean;
    function Deploy(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget; out AOperation: TTyDeployOperation;
      out AError: string): Boolean;
  end;

  TTyDeployPipeline = class
  private
    FFactory: ITyProcessFactory;
    FProviders: array of IDeployProvider;
    FRegistry: TTyArtifactRegistry;
    function FindProvider(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget): Integer;
    function LaunchLocation(const ALocation: string;
      const AArguments: array of string; const AWorkingDirectory: string;
      out AError: string): Boolean;
    function ResolveProfileArtifact(const AProfile: TTyLaunchProfile;
      out AArtifact: TTyArtifact; out AError: string): Boolean;
  public
    constructor Create(AFactory: ITyProcessFactory;
      ARegistry: TTyArtifactRegistry);
    procedure AddProvider(const AProvider: IDeployProvider);
    function ExecuteArtifact(const AArtifact: TTyArtifact;
      const ATarget: TTyDeployTarget; const AArguments: array of string;
      const AWorkingDirectory: string;
      out AResult: TTyDeployLaunchResult): Boolean;
    function ExecuteProfile(const AProfile: TTyLaunchProfile;
      const ATarget: TTyDeployTarget;
      out AResult: TTyDeployLaunchResult): Boolean;
  end;

function ArtifactKindName(AKind: TTyArtifactKind): string;
function NewArtifact(const AId: string; AKind: TTyArtifactKind;
  const AProjectPath, ABuildRecord, APlatform, APrimaryOutput: string;
  const AOutputPaths: array of string): TTyArtifact;
function ArtifactFromContext(const AId: string; AKind: TTyArtifactKind;
  const AContext: TTyBuildContext; const APlatform,
  APrimaryOutput: string; const AOutputPaths: array of string): TTyArtifact;
function EmptyDeployTarget: TTyDeployTarget;

implementation

function ArtifactKindName(AKind: TTyArtifactKind): string;
begin
  case AKind of
    akExecutable: Result := 'Executable';
    akLibrary: Result := 'Library';
    akPackage: Result := 'Package';
    akTestBinary: Result := 'TestBinary';
    akDebugSymbols: Result := 'DebugSymbols';
    akMapFile: Result := 'MapFile';
    akApplicationBundle: Result := 'ApplicationBundle';
    akDeployableDirectory: Result := 'DeployableDirectory';
  end;
end;

function NewArtifact(const AId: string; AKind: TTyArtifactKind;
  const AProjectPath, ABuildRecord, APlatform, APrimaryOutput: string;
  const AOutputPaths: array of string): TTyArtifact;
var
  Index: Integer;
begin
  Result := Default(TTyArtifact);
  Result.Id := AId;
  Result.Kind := AKind;
  Result.ProjectPath := AProjectPath;
  Result.BuildRecord := ABuildRecord;
  Result.Platform := APlatform;
  Result.PrimaryOutput := APrimaryOutput;
  SetLength(Result.OutputPaths, Length(AOutputPaths));
  for Index := 0 to High(AOutputPaths) do
    Result.OutputPaths[Index] := AOutputPaths[Index];
end;

function ArtifactFromContext(const AId: string; AKind: TTyArtifactKind;
  const AContext: TTyBuildContext; const APlatform,
  APrimaryOutput: string; const AOutputPaths: array of string): TTyArtifact;
begin
  Result := NewArtifact(AId, AKind, AContext.ProjectPath, AContext.Identity,
    APlatform, APrimaryOutput, AOutputPaths);
end;

function EmptyDeployTarget: TTyDeployTarget;
begin
  Result := Default(TTyDeployTarget);
end;

function TTyArtifactRegistry.GetCount: Integer;
begin
  Result := Length(FArtifacts);
end;

function TTyArtifactRegistry.GetArtifact(AIndex: Integer): TTyArtifact;
begin
  Result := FArtifacts[AIndex];
end;

procedure TTyArtifactRegistry.Add(const AArtifact: TTyArtifact);
begin
  SetLength(FArtifacts, Length(FArtifacts) + 1);
  FArtifacts[High(FArtifacts)] := AArtifact;
end;

procedure TTyArtifactRegistry.Clear;
begin
  SetLength(FArtifacts, 0);
end;

function TTyArtifactRegistry.Find(const AId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FArtifacts) do
    if SameText(FArtifacts[Index].Id, AId) then
      Exit(Index);
  Result := -1;
end;

function TTyArtifactRegistry.TryFind(const AId: string;
  out AArtifact: TTyArtifact): Boolean;
var
  Index: Integer;
begin
  Index := Find(AId);
  Result := Index >= 0;
  if Result then
    AArtifact := FArtifacts[Index]
  else
    AArtifact := Default(TTyArtifact);
end;

function TTyLocalDeployProvider.ProviderName: string;
begin
  Result := LocalDeployProviderName;
end;

function TTyLocalDeployProvider.CanDeploy(const AArtifact: TTyArtifact;
  const ATarget: TTyDeployTarget): Boolean;
begin
  if not SameText(ATarget.Environment, 'local') then
    Exit(False);
  if (AArtifact.Platform <> '') and (ATarget.Platform <> '') and
    not SameText(AArtifact.Platform, ATarget.Platform) then
    Exit(False);
  Result := True;
end;

procedure CopyDeployFile(const ASource, ADestination: string);
var
  Destination: TFileStream;
  Source: TFileStream;
begin
  Source := TFileStream.Create(ASource, fmOpenRead or fmShareDenyWrite);
  try
    Destination := TFileStream.Create(ADestination, fmCreate);
    try
      if Source.Size > 0 then
        Destination.CopyFrom(Source, Source.Size);
    finally
      Destination.Free;
    end;
  finally
    Source.Free;
  end;
end;

procedure CopyDeployTree(const ASourceDirectory,
  ADestinationDirectory: string);
var
  Entry: string;
  Info: TSearchRec;
begin
  if not ForceDirectories(ADestinationDirectory) then
    raise EInOutError.Create(DeployCopyFailedPrefix + ADestinationDirectory);
  if FindFirst(IncludeTrailingPathDelimiter(ASourceDirectory) + '*',
    faAnyFile, Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ASourceDirectory) + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
        CopyDeployTree(Entry, IncludeTrailingPathDelimiter(
          ADestinationDirectory) + Info.Name)
      else
        CopyDeployFile(Entry, IncludeTrailingPathDelimiter(
          ADestinationDirectory) + Info.Name);
    until FindNext(Info) <> 0;
  finally
    FindClose(Info);
  end;
end;

function TTyLocalDeployProvider.Deploy(const AArtifact: TTyArtifact;
  const ATarget: TTyDeployTarget; out AOperation: TTyDeployOperation;
  out AError: string): Boolean;
var
  DestinationDirectory: string;
  DeployedLocation: string;
  SourceLocation: string;
begin
  Result := False;
  AOperation := Default(TTyDeployOperation);
  AError := '';
  if not CanDeploy(AArtifact, ATarget) then
  begin
    AError := DeployNotRunnablePrefix + AArtifact.Id;
    Exit;
  end;
  SourceLocation := AArtifact.PrimaryOutput;
  if (SourceLocation = '') or (not FileExists(SourceLocation) and
    not DirectoryExists(SourceLocation)) then
  begin
    AError := DeployArtifactMissingPrefix + SourceLocation;
    Exit;
  end;
  if ATarget.DestinationDirectory = '' then
  begin
    AError := DeployDestinationMissingPrefix + AArtifact.Id;
    Exit;
  end;
  DestinationDirectory := ExpandFileName(ATarget.DestinationDirectory);
  try
    if not ForceDirectories(DestinationDirectory) then
      raise EInOutError.Create(DestinationDirectory);
    if DirectoryExists(SourceLocation) and
      not FileExists(SourceLocation) then
    begin
      DeployedLocation := IncludeTrailingPathDelimiter(
        DestinationDirectory) + ExtractFileName(
        ExcludeTrailingPathDelimiter(SourceLocation));
      CopyDeployTree(SourceLocation, DeployedLocation);
    end
    else
    begin
      DeployedLocation := IncludeTrailingPathDelimiter(
        DestinationDirectory) + ExtractFileName(SourceLocation);
      CopyDeployFile(SourceLocation, DeployedLocation);
    end;
  except
    on E: Exception do
    begin
      AError := DeployCopyFailedPrefix + E.Message;
      Exit;
    end;
  end;
  AOperation.ProviderName := ProviderName;
  AOperation.ArtifactId := AArtifact.Id;
  AOperation.SourceLocation := SourceLocation;
  AOperation.DeployedLocation := DeployedLocation;
  Result := True;
end;

constructor TTyDeployPipeline.Create(AFactory: ITyProcessFactory;
  ARegistry: TTyArtifactRegistry);
begin
  inherited Create;
  FFactory := AFactory;
  FRegistry := ARegistry;
end;

procedure TTyDeployPipeline.AddProvider(const AProvider: IDeployProvider);
begin
  SetLength(FProviders, Length(FProviders) + 1);
  FProviders[High(FProviders)] := AProvider;
end;

function TTyDeployPipeline.FindProvider(const AArtifact: TTyArtifact;
  const ATarget: TTyDeployTarget): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FProviders) do
    if Assigned(FProviders[Index]) and
      FProviders[Index].CanDeploy(AArtifact, ATarget) then
      Exit(Index);
  Result := -1;
end;

function TTyDeployPipeline.LaunchLocation(const ALocation: string;
  const AArguments: array of string; const AWorkingDirectory: string;
  out AError: string): Boolean;
var
  Index: Integer;
  Runner: ITyProcessRunner;
  Spec: TProcessSpec;
begin
  Result := False;
  AError := '';
  if not Assigned(FFactory) then
  begin
    AError := DeployCopyFailedPrefix + 'no process factory';
    Exit;
  end;
  Spec := Default(TProcessSpec);
  Spec.Executable := ExpandFileName(ALocation);
  SetLength(Spec.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Spec.Arguments[Index] := AArguments[Index];
  if AWorkingDirectory <> '' then
    Spec.WorkingDirectory :=
      ExcludeTrailingPathDelimiter(ExpandFileName(AWorkingDirectory))
  else
    Spec.WorkingDirectory :=
      ExcludeTrailingPathDelimiter(ExtractFileDir(Spec.Executable));
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Runner := FFactory.CreateRunner;
  try
    Runner.Start(Spec);
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit;
    end;
  end;
  Result := True;
end;

function TTyDeployPipeline.ResolveProfileArtifact(
  const AProfile: TTyLaunchProfile; out AArtifact: TTyArtifact;
  out AError: string): Boolean;
var
  Resolved: string;
begin
  Result := False;
  AArtifact := Default(TTyArtifact);
  AError := '';
  if AProfile.ArtifactId <> '' then
  begin
    if not Assigned(FRegistry) then
    begin
      AError := DeployUnknownArtifactPrefix + AProfile.ArtifactId;
      Exit;
    end;
    if not FRegistry.TryFind(AProfile.ArtifactId, AArtifact) then
    begin
      AError := DeployUnknownArtifactPrefix + AProfile.ArtifactId;
      Exit;
    end;
    Result := True;
    Exit;
  end;
  Resolved := ExpandFileName(AProfile.Executable);
  AArtifact := NewArtifact(AProfile.Executable, akExecutable,
    AProfile.ProjectPath, '', '', Resolved, [Resolved]);
  Result := True;
end;

function TTyDeployPipeline.ExecuteArtifact(const AArtifact: TTyArtifact;
  const ATarget: TTyDeployTarget; const AArguments: array of string;
  const AWorkingDirectory: string;
  out AResult: TTyDeployLaunchResult): Boolean;
var
  DeployError: string;
  LaunchError: string;
  LaunchPath: string;
  Operation: TTyDeployOperation;
  ProviderIndex: Integer;
begin
  Result := False;
  AResult := Default(TTyDeployLaunchResult);
  if ATarget.Environment <> '' then
  begin
    ProviderIndex := FindProvider(AArtifact, ATarget);
    if ProviderIndex < 0 then
    begin
      AResult.NotRunnable := True;
      AResult.Reason := DeployNotRunnablePrefix + AArtifact.Id;
      Exit;
    end;
    if not FProviders[ProviderIndex].Deploy(AArtifact, ATarget, Operation,
      DeployError) then
    begin
      AResult.Reason := DeployError;
      if Pos(DeployNotRunnablePrefix, DeployError) = 1 then
        AResult.NotRunnable := True;
      Exit;
    end;
    LaunchPath := Operation.DeployedLocation;
    AResult.DeployedLocation := LaunchPath;
  end
  else
  begin
    LaunchPath := AArtifact.PrimaryOutput;
    AResult.DeployedLocation := LaunchPath;
  end;
  if (LaunchPath = '') or (not FileExists(LaunchPath) and
    not DirectoryExists(LaunchPath)) then
  begin
    AResult.Reason := DeployArtifactMissingPrefix + LaunchPath;
    Exit;
  end;
  if not LaunchLocation(LaunchPath, AArguments, AWorkingDirectory,
    LaunchError) then
  begin
    AResult.Reason := LaunchError;
    Exit;
  end;
  AResult.Launched := True;
  AResult.Reason := '';
  Result := True;
end;

function TTyDeployPipeline.ExecuteProfile(const AProfile: TTyLaunchProfile;
  const ATarget: TTyDeployTarget;
  out AResult: TTyDeployLaunchResult): Boolean;
var
  Artifact: TTyArtifact;
  Candidate: string;
  ResolveError: string;
  WorkDirectory: string;
begin
  Result := False;
  AResult := Default(TTyDeployLaunchResult);
  if not ResolveProfileArtifact(AProfile, Artifact, ResolveError) then
  begin
    AResult.Reason := ResolveError;
    Exit;
  end;
  if AProfile.WorkingDirectory <> '' then
    WorkDirectory := ExpandFileName(AProfile.WorkingDirectory)
  else if Artifact.PrimaryOutput <> '' then
    WorkDirectory :=
      ExcludeTrailingPathDelimiter(ExtractFileDir(
      ExpandFileName(Artifact.PrimaryOutput)))
  else
    WorkDirectory := '';
  if AProfile.ArtifactId = '' then
  begin
    Candidate := AProfile.Executable;
    if (ExtractFileDrive(Candidate) = '') and
      ((Candidate = '') or (Candidate[1] <> PathDelim)) then
      Candidate := IncludeTrailingPathDelimiter(WorkDirectory) + Candidate;
    Candidate := ExpandFileName(Candidate);
    Artifact.PrimaryOutput := Candidate;
    Artifact.Id := Candidate;
    SetLength(Artifact.OutputPaths, 1);
    Artifact.OutputPaths[0] := Candidate;
  end;
  Result := ExecuteArtifact(Artifact, ATarget, AProfile.Arguments,
    WorkDirectory, AResult);
end;

end.
