unit tyfpcode.app.controller;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.build.diagnostics, tyfpcode.build.directfpc,
  tyfpcode.build.lazbuild,
  tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.process, tyfpcode.core.project, tyfpcode.core.settings,
  tyfpcode.lang.client, tyfpcode.lang.context, tyfpcode.lang.contextbuilder,
  tyfpcode.lang.protocol,
  tyfpcode.core.toolchain, tyfpcode.core.toolchainregistry,
  tyfpcode.run.local, tyfpcode.ui.editorview, tyfpcode.ui.outputview;

const
  ControllerShutdownMarginMs = QWord(500);
  ControllerShutdownDeadlineMs = ProcessStopRequestDeadlineMs +
    ProcessStopForcedDeadlineMs + ControllerShutdownMarginMs;
  AppMessageBuildNeedsDocument =
    'Open a Pascal source file before building.';
  AppMessageBuildWhileBusy =
    'An operation is already running; wait for it to finish.';
  AppMessageOpenWhileBusy =
    'An operation is already running; wait for it to finish.';
  AppMessageRunWhileBusy =
    'An operation is already running; wait for it to finish.';
  AppMessageRunNeedsBuild =
    'Build the current source successfully before running it.';
  AppMessageRunStaleArtifact =
    'The source has changed since the last successful build; build it again ' +
    'before running it.';
  AppMessageRunArtifactMissing =
    'The compiled program is no longer where the build left it: ';
  AppMessageStopDeadlineExceeded =
    'The program did not exit after TyFPCode asked it to stop, so TyFPCode ' +
    'has stopped watching it; it may still be running.';
  AppMessageUnboundToolchain = 'no explicit binding';
  AppMessageReadOnlyEncoding =
    'This file uses an encoding TyFPCode cannot write, so it is open ' +
    'read-only.';
  AppMessageMixedLineEndings =
    'This file mixes line endings, so saving it would change lines you did ' +
    'not edit.';
  AppMessageSaveNeedsDocument =
    'Open a Pascal source file before saving.';
  AppMessageToolchainMissing =
    'No usable FPC compiler was found: ';
  AppMessageUnitDirectoryFailed =
    'The compiler unit output directory could not be created: ';
  AppMessageOpenFailed =
    'The file could not be opened: ';
  AppMessageSaveFailed =
    'The file could not be saved: ';
  AppMessageLazBuildMissing =
    'This project needs lazbuild, and no lazbuild was found beside the ' +
    'bound FPC compiler.';
  AppMessageProjectNeedsUnits =
    'This project declares no files to build.';
  AppMessageLanguageNeedsProject =
    'Open a Lazarus project before using Pascal navigation.';
  AppMessageLanguageUnavailable =
    'Pascal analysis is unavailable: ';
  AppStatusProjectPrefix = 'Project: ';
  AppStatusNothingBuilt = 'not built yet';

type
  TAppOperationState = (aosIdle, aosBuilding, aosRunning, aosStopping);

  TTyUnsavedChoice = (tucSave, tucDiscard, tucCancel);

  ITyAppDialogs = interface
    function AskOpenPath(out APath: string): Boolean;
    function AskSavePath(const ASuggestedPath: string;
      out APath: string): Boolean;
    function AskUnsavedChanges(const APath: string): TTyUnsavedChoice;
    procedure ReportMessage(const AMessage: string);
  end;

  ITyToolchainSource = interface
    function BindToolchain(const AToolchainId: string): Boolean;
    function BoundToolchainId: string;
    function GetWorkspaceId: string;
    function Locate: TFpcToolchain;
    function LocateLazBuild: string;
    procedure SetWorkspaceId(const AValue: string);
    property WorkspaceId: string read GetWorkspaceId write SetWorkspaceId;
  end;

  TFpcToolchainSource = class(TInterfacedObject, ITyToolchainSource)
  private
    FCached: TFpcToolchain;
    FRegistry: TTyToolchainRegistry;
    FResolved: Boolean;
    FSettings: TTyUserSettings;
    FWorkspaceId: string;
  public
    constructor Create; overload;
    constructor Create(ARegistry: TTyToolchainRegistry;
      ASettings: TTyUserSettings); overload;
    function BindToolchain(const AToolchainId: string): Boolean;
    function BoundToolchainId: string;
    function GetWorkspaceId: string;
    function Locate: TFpcToolchain;
    function LocateLazBuild: string;
    procedure SetWorkspaceId(const AValue: string);
    property WorkspaceId: string read GetWorkspaceId write SetWorkspaceId;
  end;

  TAppController = class
  private
    FArtifactPath: string;
    FArtifactPublished: Boolean;
    FBuildSucceeded: Boolean;
    FBuiltVersion: QWord;
    FDialogs: ITyAppDialogs;
    FEditorView: TTyEditorView;
    FExitObserved: Boolean;
    FLastExitCode: Integer;
    FLanguage: TTyLanguageClient;
    FLanguageReason: string;
    FLastStopOutcome: TProcessStopOutcome;
    FOperationState: TAppOperationState;
    FCompletion: TTyLangItems;
    FCompletionPending: Boolean;
    FOutline: TTyLangItems;
    FOutlineForPath: string;
    FOutlineForVersion: QWord;
    FOutputView: TTyOutputView;
    FPrimaryConfigPath: string;
    FProcesses: ITyProcessFactory;
    FProductVersion: string;
    FProject: TTyProject;
    FRunner: ITyProcessRunner;
    FWorkerPath: string;
    FStoppingFrom: TAppOperationState;
    FStore: TTyDocumentStore;
    FToolchains: ITyToolchainSource;
    FToolchainVersion: string;
    function ApproveDiscardingChanges: Boolean;
    function GetArtifactAvailable: Boolean;
    function GetDocument: TTyDocument;
    function GetStatusText: string;
    function InterruptedOperation: TAppOperationState;
    function LoadDocument(const APath: string): Boolean;
    function LanguageScope: string;
    function ModifiedProjectUnitCount: Integer;
    function PlanProjectBuild(out APlan: TBuildPlan): Boolean;
    function ResolveToolchain(out AToolchain: TFpcToolchain): Boolean;
    function SaveAffectedInputs: Boolean;
    function ToolchainBanner(const AToolchain: TFpcToolchain): string;
    function StartRunner(const ASpec: TProcessSpec): Boolean;
    procedure AbandonOperation;
    procedure CompleteOperation;
    procedure ForgetArtifact;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure HandleLanguageResponse(Sender: TObject;
      AKind: TTyLangRequestKind;
      const AResponse: TTyLangResponse);
    procedure RebuildAnalysisContext;
    procedure ReleaseRunner;
    procedure StopActiveOperation;
    procedure RefreshOutlineIfStale;
    procedure SynchroniseMirrors;
  public
    constructor Create(AEditorView: TTyEditorView; AOutputView: TTyOutputView;
      const ADialogs: ITyAppDialogs; const AToolchains: ITyToolchainSource;
      const AProcesses: ITyProcessFactory;
      const AProductVersion, APrimaryConfigPath, AWorkerPath: string);
    destructor Destroy; override;
    function ActivateDocument(AIndex: Integer): Boolean;
    function Build: Boolean;
    function CanBuild: Boolean;
    function CanOpen: Boolean;
    function CanRun: Boolean;
    function CanSave: Boolean;
    function CanStop: Boolean;
    function CloseDocument(AIndex: Integer): Boolean;
    function ConfirmClose: Boolean;
    function LanguageAvailable(out AReason: string): Boolean;
    function GoToDefinition(ALine, AColumn: Integer): Boolean;
    function CompletionPending: Boolean;
    function TakeCompletion: TTyLangItems;
    function RequestCompletion(ALine, AColumn: Integer;
      const APrefix: string): Boolean;
    function RequestOutline: Boolean;
    function RequestReferences(ALine, AColumn: Integer): Boolean;
    function NavigateDiagnostic(ARow: Integer): Boolean;
    function NavigateTo(ALine, AColumn: Integer): Boolean;
    function OpenFile: Boolean; overload;
    function OpenFile(const APath: string): Boolean; overload;
    function OpenProject(const APath: string): Boolean;
    function Run: Boolean;
    function Save: Boolean;
    function SaveAs: Boolean;
    function Stop: Boolean;
    procedure CloseProject;
    procedure Poll;
    property ArtifactAvailable: Boolean read GetArtifactAvailable;
    property ArtifactPath: string read FArtifactPath;
    property BuiltVersion: QWord read FBuiltVersion;
    property Document: TTyDocument read GetDocument;
    property Documents: TTyDocumentStore read FStore;
    property LastExitCode: Integer read FLastExitCode;
    property LastStopOutcome: TProcessStopOutcome read FLastStopOutcome;
    property Outline: TTyLangItems read FOutline;
    property OperationState: TAppOperationState read FOperationState;
    property Project: TTyProject read FProject;
    property StatusText: string read GetStatusText;
    property ToolchainVersion: string read FToolchainVersion;
  end;

implementation

uses
  tyfpcode.lazarus.lpiprovider;

const
  ControllerShutdownPollMs = 10;
  StatusFieldSeparator = '  |  ';
  UnitOutputFolderName = 'lib';

constructor TFpcToolchainSource.Create;
begin
  inherited Create;
end;

constructor TFpcToolchainSource.Create(ARegistry: TTyToolchainRegistry;
  ASettings: TTyUserSettings);
begin
  inherited Create;
  FRegistry := ARegistry;
  FSettings := ASettings;
end;

function TFpcToolchainSource.BindToolchain(
  const AToolchainId: string): Boolean;
begin
  Result := Assigned(FRegistry) and Assigned(FSettings) and
    FRegistry.Contains(AToolchainId);
  if not Result then
    Exit;
  if FWorkspaceId <> '' then
    FSettings.WorkspaceDefaultToolchainId[FWorkspaceId] := AToolchainId
  else
    FSettings.DefaultToolchainId := AToolchainId;
  FSettings.Save;
end;

function TFpcToolchainSource.BoundToolchainId: string;
begin
  Result := '';
  if not Assigned(FSettings) then
    Exit;
  if FWorkspaceId <> '' then
  begin
    Result := FSettings.WorkspaceDefaultToolchainId[FWorkspaceId];
    if Result <> '' then
      Exit;
  end;
  Result := FSettings.DefaultToolchainId;
end;

function TFpcToolchainSource.GetWorkspaceId: string;
begin
  Result := FWorkspaceId;
end;

procedure TFpcToolchainSource.SetWorkspaceId(const AValue: string);
begin
  FWorkspaceId := AValue;
end;

function TFpcToolchainSource.Locate: TFpcToolchain;
var
  Identity: TFpcToolchainIdentity;
begin
  if Assigned(FRegistry) then
  begin
    if (BoundToolchainId <> '') and
      FRegistry.TryFind(BoundToolchainId, Identity) and Identity.IsValid then
      Exit(Identity.Compiler);
    if FRegistry.TryFirstValid(Identity) then
      Exit(Identity.Compiler);
  end;
  if FResolved then
    Exit(FCached);
  Result := TFpcToolchainLocator.Find;
  if Result.IsValid then
  begin
    FCached := Result;
    FResolved := True;
  end;
end;

function TFpcToolchainSource.LocateLazBuild: string;
var
  Identity: TFpcToolchainIdentity;
  Origin: TTyToolchainOrigin;
begin
  if Assigned(FRegistry) then
  begin
    if (BoundToolchainId <> '') and
      FRegistry.TryFind(BoundToolchainId, Identity) and Identity.IsValid and
      (Identity.LazBuildPath <> '') then
      Exit(Identity.LazBuildPath);
    if FRegistry.TryFirstValid(Identity) and
      (Identity.LazBuildPath <> '') then
      Exit(Identity.LazBuildPath);
  end;
  Result := FindLazBuildCandidate(Origin);
  if Result <> '' then
    Result := ExpandFileName(Result);
end;

function IsRootedPath(const APath: string): Boolean;
begin
  Result := (APath <> '') and ((APath[1] = PathDelim) or (APath[1] = '/') or
    (ExtractFileDrive(APath) <> ''));
end;

function OperationName(AState: TAppOperationState): string;
begin
  case AState of
    aosBuilding: Result := 'Building';
    aosRunning: Result := 'Running';
    aosStopping: Result := 'Stopping';
  else
    Result := 'Idle';
  end;
end;

function OperationNoun(AState: TAppOperationState): string;
begin
  case AState of
    aosBuilding: Result := 'Build';
    aosRunning, aosStopping: Result := 'Run';
  else
    Result := 'Operation';
  end;
end;

function CompletionText(AState: TAppOperationState;
  AExitCode: Integer): string;
begin
  Result := OperationNoun(AState) + ' finished with exit code ' +
    IntToStr(AExitCode);
end;

function AbandonmentText(AState: TAppOperationState): string;
begin
  Result := OperationNoun(AState) +
    ' abandoned: no exit was observed within the stop deadline';
end;

constructor TAppController.Create(AEditorView: TTyEditorView;
  AOutputView: TTyOutputView; const ADialogs: ITyAppDialogs;
  const AToolchains: ITyToolchainSource; const AProcesses: ITyProcessFactory;
  const AProductVersion, APrimaryConfigPath, AWorkerPath: string);
var
  Toolchain: TFpcToolchain;
begin
  inherited Create;
  if not Assigned(AEditorView) then
    raise EArgumentNilException.Create('Editor view must be assigned');
  if not Assigned(AOutputView) then
    raise EArgumentNilException.Create('Output view must be assigned');
  if not Assigned(ADialogs) then
    raise EArgumentNilException.Create('Dialogs must be assigned');
  if not Assigned(AToolchains) then
    raise EArgumentNilException.Create('Toolchain source must be assigned');
  if not Assigned(AProcesses) then
    raise EArgumentNilException.Create('Process factory must be assigned');
  FEditorView := AEditorView;
  FOutputView := AOutputView;
  FDialogs := ADialogs;
  FToolchains := AToolchains;
  FProcesses := AProcesses;
  FPrimaryConfigPath := APrimaryConfigPath;
  FWorkerPath := AWorkerPath;
  FLanguage := TTyLanguageClient.Create(AProcesses, AWorkerPath);
  FLanguage.OnResponse := @HandleLanguageResponse;
  FProductVersion := AProductVersion;
  FOperationState := aosIdle;
  FStore := TTyDocumentStore.Create;
  ResolveToolchain(Toolchain);
end;

destructor TAppController.Destroy;
begin
  StopActiveOperation;
  FreeAndNil(FLanguage);
  FreeAndNil(FProject);
  FEditorView.Free;
  FEditorView := nil;
  FOutputView.Free;
  FOutputView := nil;
  FStore.Free;
  FStore := nil;
  FDialogs := nil;
  FToolchains := nil;
  FProcesses := nil;
  inherited Destroy;
end;

function TAppController.ResolveToolchain(
  out AToolchain: TFpcToolchain): Boolean;
begin
  AToolchain := FToolchains.Locate;
  Result := AToolchain.IsValid;
  if Result then
    FToolchainVersion := AToolchain.Version;
end;

function TAppController.CanOpen: Boolean;
begin
  Result := FOperationState = aosIdle;
end;

function TAppController.CanSave: Boolean;
begin
  Result := Assigned(FStore.Active) and FStore.Active.Modified and FStore.Active.CanSave;
end;

function TAppController.CanBuild: Boolean;
begin
  if FOperationState <> aosIdle then
    Exit(False);
  if Assigned(FProject) then
    Exit(FProject.UnitCount > 0);
  Result := Assigned(FStore.Active) and
    (FStore.Active.Encoding <> teUnsupported) and
    not (FStore.Active.Modified and not FStore.Active.CanSave);
end;

function DerivedFpcSourceDirectory(const ACompilerPath: string): string;
var
  Candidate: string;
begin
  Result := '';
  if ACompilerPath = '' then
    Exit;
  Candidate := ExtractFileDir(ExtractFileDir(ExtractFileDir(ACompilerPath)));
  if Candidate = '' then
    Exit;
  Candidate := IncludeTrailingPathDelimiter(Candidate) + 'source';
  if DirectoryExists(Candidate) then
    Result := Candidate;
end;

function DerivedLazarusDirectory(const ALazBuildPath: string): string;
begin
  Result := '';
  if ALazBuildPath = '' then
    Exit;
  Result := IncludeTrailingPathDelimiter(ExtractFileDir(ALazBuildPath));
  if not DirectoryExists(Result) then
    Result := '';
end;

procedure TAppController.RebuildAnalysisContext;
var
  BuildMode: string;
  Context: TTyAnalysisContext;
  Toolchain: TFpcToolchain;
begin
  if not Assigned(FLanguage) then
    Exit;
  Toolchain := FToolchains.Locate;
  BuildMode := '';
  if Assigned(FProject) then
    BuildMode := FProject.DefaultBuildModeName;
  Context := TTyAnalysisContextBuilder.FromProject(FProject, Toolchain,
    BuildMode, DerivedFpcSourceDirectory(Toolchain.Executable),
    DerivedLazarusDirectory(FToolchains.LocateLazBuild));
  FLanguage.SetContext(Context);
  if not Context.IsComplete(FLanguageReason) then
    Exit;
  FLanguageReason := '';
end;

function TAppController.LanguageAvailable(out AReason: string): Boolean;
begin
  AReason := '';
  if not Assigned(FProject) then
  begin
    AReason := AppMessageLanguageNeedsProject;
    Exit(False);
  end;
  if FLanguageReason <> '' then
  begin
    AReason := AppMessageLanguageUnavailable + FLanguageReason;
    Exit(False);
  end;
  Result := True;
end;

function TAppController.LanguageScope: string;
var
  Index: Integer;
begin
  Result := '';
  if not Assigned(FProject) then
    Exit;
  for Index := 0 to FProject.UnitCount - 1 do
  begin
    if not FProject.Units[Index].FileExists then
      Continue;
    if Result = '' then
      Result := FProject.Units[Index].Path
    else
      Result := Result + AnalysisContextPathSeparator +
        FProject.Units[Index].Path;
  end;
end;

procedure TAppController.RefreshOutlineIfStale;
var
  Reason: string;
begin
  if not Assigned(FStore.Active) then
  begin
    if FOutlineForPath <> '' then
    begin
      FOutlineForPath := '';
      SetLength(FOutline, 0);
    end;
    Exit;
  end;
  if not LanguageAvailable(Reason) then
    Exit;
  if SameFileName(FOutlineForPath, FStore.Active.Path) and
    (FOutlineForVersion = FStore.Active.Version) then
    Exit;
  FOutlineForPath := FStore.Active.Path;
  FOutlineForVersion := FStore.Active.Version;
  RequestOutline;
end;

procedure TAppController.SynchroniseMirrors;
var
  Index: Integer;
begin
  if not Assigned(FLanguage) or not Assigned(FProject) then
    Exit;
  for Index := 0 to FStore.Count - 1 do
  begin
    if not FLanguage.HasMirror(FStore[Index].Path) then
    begin
      FLanguage.OpenDocument(FStore[Index].Path, FStore[Index].Version,
        FStore[Index].Text);
      Continue;
    end;
    if FLanguage.CurrentVersion(FStore[Index].Path) =
      Int64(FStore[Index].Version) then
      Continue;
    FLanguage.ChangeDocument(FStore[Index].Path, FStore[Index].Version,
      FStore[Index].Text);
  end;
end;

procedure TAppController.HandleLanguageResponse(Sender: TObject;
  AKind: TTyLangRequestKind; const AResponse: TTyLangResponse);
var
  Index: Integer;
begin
  case AResponse.Outcome of
    loOk:
      begin
        if Length(AResponse.Items) = 0 then
          Exit;
        case AKind of
          lrkOutline: FOutline := AResponse.Items;
          lrkCompletion:
            begin
              FCompletion := AResponse.Items;
              FCompletionPending := True;
            end;
          lrkDefinition:
            if AResponse.Items[0].Path <> '' then
              if Assigned(FStore.Active) and
                (SameFileName(AResponse.Items[0].Path, FStore.Active.Path) or
                 LoadDocument(AResponse.Items[0].Path)) then
                FEditorView.NavigateTo(AResponse.Items[0].Line,
                  AResponse.Items[0].Column);
          lrkReferences:
            for Index := 0 to High(AResponse.Items) do
              FOutputView.AppendLine(Format('%s(%d,%d)',
                [AResponse.Items[Index].Path, AResponse.Items[Index].Line,
                 AResponse.Items[Index].Column]));
        end;
      end;
    loUnknown, loContextIncomplete:
      if AResponse.Reason <> '' then
        FOutputView.AppendLine(AResponse.Reason);
  end;
end;

function TAppController.GoToDefinition(ALine, AColumn: Integer): Boolean;
var
  Reason: string;
begin
  Result := False;
  if not LanguageAvailable(Reason) then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkDefinition, FStore.Active.Path,
    ALine, AColumn, '', '') > 0;
end;

function TAppController.CompletionPending: Boolean;
begin
  Result := FCompletionPending;
end;

function TAppController.TakeCompletion: TTyLangItems;
begin
  Result := FCompletion;
  FCompletionPending := False;
end;

function TAppController.RequestCompletion(ALine, AColumn: Integer;
  const APrefix: string): Boolean;
var
  Reason: string;
begin
  Result := False;
  FCompletionPending := False;
  if not LanguageAvailable(Reason) then
    Exit;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkCompletion, FStore.Active.Path,
    ALine, AColumn, APrefix, '') > 0;
end;

function TAppController.RequestOutline: Boolean;
var
  Reason: string;
begin
  Result := False;
  if not LanguageAvailable(Reason) then
    Exit;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkOutline, FStore.Active.Path, 0, 0,
    '', '') > 0;
end;

function TAppController.RequestReferences(ALine, AColumn: Integer): Boolean;
var
  Reason: string;
begin
  Result := False;
  if not LanguageAvailable(Reason) then
  begin
    FDialogs.ReportMessage(Reason);
    Exit;
  end;
  if not Assigned(FStore.Active) then
    Exit;
  SynchroniseMirrors;
  Result := FLanguage.RequestAt(lrkReferences, FStore.Active.Path,
    ALine, AColumn, '', LanguageScope) > 0;
end;

function TAppController.ModifiedProjectUnitCount: Integer;
var
  Index: Integer;
begin
  Result := 0;
  if not Assigned(FProject) then
    Exit;
  for Index := 0 to FStore.Count - 1 do
    if FStore[Index].Modified and
      (FProject.IndexOfUnitPath(FStore[Index].Path) >= 0) then
      Inc(Result);
end;

function TAppController.CanRun: Boolean;
begin
  if (FOperationState <> aosIdle) or not GetArtifactAvailable then
    Exit(False);
  if Assigned(FProject) then
    Exit(ModifiedProjectUnitCount = 0);
  Result := Assigned(FStore.Active) and
    (FStore.Active.Version = FBuiltVersion);
end;

function TAppController.CanStop: Boolean;
begin
  Result := Assigned(FRunner) and
    ((FOperationState = aosBuilding) or (FOperationState = aosRunning));
end;

function TAppController.GetArtifactAvailable: Boolean;
begin
  Result := FBuildSucceeded and FArtifactPublished;
end;

function TAppController.InterruptedOperation: TAppOperationState;
begin
  if FOperationState = aosStopping then
    Result := FStoppingFrom
  else
    Result := FOperationState;
end;

procedure TAppController.ForgetArtifact;
begin
  FArtifactPath := '';
  FArtifactPublished := False;
  FBuildSucceeded := False;
end;

function TAppController.ToolchainBanner(
  const AToolchain: TFpcToolchain): string;
var
  BoundId: string;
begin
  BoundId := FToolchains.BoundToolchainId;
  if BoundId = '' then
    BoundId := AppMessageUnboundToolchain;
  Result := 'Toolchain: ' + BoundId + ' - FPC ' + AToolchain.Version +
    ' - ' + AToolchain.Executable;
end;

function TAppController.GetStatusText: string;
var
  DocumentField, ToolchainField: string;
begin
  if Assigned(FStore.Active) then
  begin
    DocumentField := FStore.Active.Path;
    if FStore.Active.Modified then
      DocumentField := DocumentField + ' *';
  end
  else
    DocumentField := 'No file open';
  if FToolchainVersion = '' then
    ToolchainField := 'FPC not found'
  else
    ToolchainField := 'FPC ' + FToolchainVersion;
  if FToolchains.BoundToolchainId <> '' then
    ToolchainField := ToolchainField + ' (' + FToolchains.BoundToolchainId +
      ')';
  Result := DocumentField + StatusFieldSeparator + ToolchainField +
    StatusFieldSeparator + OperationName(FOperationState) +
    StatusFieldSeparator + 'TyFPCode ' + FProductVersion;
  if not Assigned(FProject) then
    Exit;
  Result := Result + StatusFieldSeparator + AppStatusProjectPrefix +
    FProject.Title + ' [' + FProject.DefaultBuildModeName + ']';
  if FBuildSucceeded and (FArtifactPath <> '') then
    Result := Result + StatusFieldSeparator + ExtractFileName(FArtifactPath)
  else
    Result := Result + StatusFieldSeparator + AppStatusNothingBuilt;
end;

function TAppController.ApproveDiscardingChanges: Boolean;
begin
  if not Assigned(FStore.Active) or not FStore.Active.Modified then
    Exit(True);
  case FDialogs.AskUnsavedChanges(FStore.Active.Path) of
    tucSave: Result := Save;
    tucDiscard: Result := True;
  else
    Result := False;
  end;
end;

function TAppController.ConfirmClose: Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to FStore.Count - 1 do
  begin
    if not FStore[Index].Modified then
      Continue;
    FStore.Activate(Index);
    FEditorView.BindDocument(FStore.Active);
    if not ApproveDiscardingChanges then
      Exit;
  end;
  Result := True;
end;

function TAppController.ActivateDocument(AIndex: Integer): Boolean;
begin
  Result := FStore.Activate(AIndex);
  if Result then
    FEditorView.BindDocument(FStore.Active);
end;

function TAppController.CloseDocument(AIndex: Integer): Boolean;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= FStore.Count) then
    Exit;
  if FStore[AIndex].Modified then
  begin
    FStore.Activate(AIndex);
    FEditorView.BindDocument(FStore.Active);
    if not ApproveDiscardingChanges then
      Exit;
  end;
  Result := FStore.Close(AIndex);
  if not Result then
    Exit;
  if Assigned(FStore.Active) then
    FEditorView.BindDocument(FStore.Active)
  else
    FEditorView.Unbind;
  ForgetArtifact;
end;

function TAppController.GetDocument: TTyDocument;
begin
  Result := FStore.Active;
end;

function TAppController.LoadDocument(const APath: string): Boolean;
begin
  Result := False;
  try
    FStore.Open(APath);
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(AppMessageOpenFailed + APath + ': ' + E.Message);
      Exit;
    end;
  end;
  FEditorView.BindDocument(FStore.Active);
  if not Assigned(FProject) then
  begin
    ForgetArtifact;
    FBuiltVersion := 0;
    FLastExitCode := 0;
    FLastStopOutcome := psoNone;
    FOutputView.DiagnosticsEnabled := False;
    FOutputView.Clear;
  end;
  if FStore.Active.Encoding = teUnsupported then
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding)
  else if FStore.Active.LineEnding = tleMixed then
    FDialogs.ReportMessage(AppMessageMixedLineEndings);
  Result := True;
end;

function TAppController.OpenFile: Boolean;
var
  Path: string;
begin
  Result := False;
  if not CanOpen then
  begin
    FDialogs.ReportMessage(AppMessageOpenWhileBusy);
    Exit;
  end;
  if not FDialogs.AskOpenPath(Path) then
    Exit;
  Result := LoadDocument(Path);
end;

function TAppController.OpenFile(const APath: string): Boolean;
begin
  Result := False;
  if not CanOpen then
  begin
    FDialogs.ReportMessage(AppMessageOpenWhileBusy);
    Exit;
  end;
  Result := LoadDocument(APath);
end;

function TAppController.Save: Boolean;
begin
  Result := False;
  if not Assigned(FStore.Active) then
  begin
    FDialogs.ReportMessage(AppMessageSaveNeedsDocument);
    Exit;
  end;
  if FStore.Active.Encoding = teUnsupported then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  if not FStore.Active.CanSave then
  begin
    FDialogs.ReportMessage(AppMessageMixedLineEndings);
    Exit;
  end;
  try
    FStore.Active.Save;
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(AppMessageSaveFailed + FStore.Active.Path + ': ' +
        E.Message);
      Exit;
    end;
  end;
  Result := True;
end;

function TAppController.SaveAs: Boolean;
var
  Path: string;
begin
  Result := False;
  if not Assigned(FStore.Active) then
  begin
    FDialogs.ReportMessage(AppMessageSaveNeedsDocument);
    Exit;
  end;
  if FStore.Active.Encoding = teUnsupported then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  if not FStore.Active.CanSave then
  begin
    FDialogs.ReportMessage(AppMessageMixedLineEndings);
    Exit;
  end;
  if not FDialogs.AskSavePath(FStore.Active.Path, Path) then
    Exit;
  try
    FStore.Active.SaveAs(Path);
  except
    on E: Exception do
    begin
      FDialogs.ReportMessage(AppMessageSaveFailed + Path + ': ' + E.Message);
      Exit;
    end;
  end;
  ForgetArtifact;
  FBuiltVersion := 0;
  Result := True;
end;

function TAppController.SaveAffectedInputs: Boolean;
var
  Index, Restore: Integer;
begin
  Result := True;
  if not Assigned(FProject) then
  begin
    if Assigned(FStore.Active) and FStore.Active.Modified then
      Result := Save;
    Exit;
  end;
  Restore := FStore.ActiveIndex;
  for Index := 0 to FStore.Count - 1 do
  begin
    if not FStore[Index].Modified then
      Continue;
    if FProject.IndexOfUnitPath(FStore[Index].Path) < 0 then
      Continue;
    if not ActivateDocument(Index) then
      Exit(False);
    if not Save then
      Exit(False);
  end;
  if (Restore >= 0) and (Restore <> FStore.ActiveIndex) then
    ActivateDocument(Restore);
end;

function TAppController.PlanProjectBuild(out APlan: TBuildPlan): Boolean;
var
  LazBuildPath: string;
begin
  Result := False;
  if FProject.UnitCount = 0 then
  begin
    FDialogs.ReportMessage(AppMessageProjectNeedsUnits);
    Exit;
  end;
  LazBuildPath := FToolchains.LocateLazBuild;
  if LazBuildPath = '' then
  begin
    FDialogs.ReportMessage(AppMessageLazBuildMissing);
    Exit;
  end;
  APlan := TLazBuildPlanner.Plan(LazBuildPath, FProject,
    FProject.DefaultBuildModeName, FPrimaryConfigPath, biBuild);
  Result := True;
end;

function TAppController.Build: Boolean;
var
  Plan: TBuildPlan;
  SourceDirectory, UnitDirectory: string;
  Toolchain: TFpcToolchain;
begin
  Result := False;
  if not Assigned(FProject) and not Assigned(FStore.Active) then
  begin
    FDialogs.ReportMessage(AppMessageBuildNeedsDocument);
    Exit;
  end;
  if FOperationState <> aosIdle then
  begin
    FDialogs.ReportMessage(AppMessageBuildWhileBusy);
    Exit;
  end;
  if Assigned(FStore.Active) and (FStore.Active.Encoding = teUnsupported) and
    not Assigned(FProject) then
  begin
    FDialogs.ReportMessage(AppMessageReadOnlyEncoding);
    Exit;
  end;
  if not SaveAffectedInputs then
    Exit;
  if not ResolveToolchain(Toolchain) then
  begin
    FDialogs.ReportMessage(AppMessageToolchainMissing + Toolchain.ErrorReason);
    Exit;
  end;

  if Assigned(FProject) then
  begin
    if not PlanProjectBuild(Plan) then
      Exit;
  end
  else
  begin
    SourceDirectory := ExtractFileDir(FStore.Active.Path);
    UnitDirectory := IncludeTrailingPathDelimiter(SourceDirectory) +
      UnitOutputFolderName + PathDelim + Toolchain.TargetCpu + '-' +
      Toolchain.TargetOs;
    Plan := TDirectFpcBuildPlanner.Plan(Toolchain.Executable,
      FStore.Active.Path, SourceDirectory, UnitDirectory, biRebuild);
  end;

  if (Plan.UnitOutputPath <> '') and
    not ForceDirectories(Plan.UnitOutputPath) then
  begin
    FDialogs.ReportMessage(AppMessageUnitDirectoryFailed +
      Plan.UnitOutputPath);
    Exit;
  end;

  ForgetArtifact;
  if Assigned(FStore.Active) then
    FBuiltVersion := FStore.Active.Version
  else
    FBuiltVersion := 0;
  FLastExitCode := 0;
  FLastStopOutcome := psoNone;
  FExitObserved := False;
  FOutputView.Clear;
  FOutputView.DiagnosticsEnabled := True;

  FArtifactPath := Plan.ArtifactPath;
  FOutputView.AppendLine(ToolchainBanner(Toolchain));
  FOutputView.AppendLine(Plan.DisplayCommand);

  if not StartRunner(Plan.ProcessSpec) then
    Exit;
  FOperationState := aosBuilding;
  Result := True;
end;

function TAppController.OpenProject(const APath: string): Boolean;
var
  ErrorReason: string;
  Opened: TTyProject;
begin
  Result := TTyLpiProvider.TryOpen(APath, Opened, ErrorReason);
  if not Result then
  begin
    FDialogs.ReportMessage(ErrorReason);
    Exit;
  end;
  FreeAndNil(FProject);
  FProject := Opened;
  ForgetArtifact;
  RebuildAnalysisContext;
  SynchroniseMirrors;
end;

procedure TAppController.CloseProject;
begin
  FreeAndNil(FProject);
  ForgetArtifact;
  SetLength(FOutline, 0);
  RebuildAnalysisContext;
end;

function TAppController.StartRunner(const ASpec: TProcessSpec): Boolean;
begin
  Result := False;
  FRunner := FProcesses.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(ASpec);
  except
    on E: Exception do
    begin
      ReleaseRunner;
      FOutputView.AppendLine(E.Message);
      FDialogs.ReportMessage(E.Message);
      Exit;
    end;
  end;
  Result := True;
end;

function TAppController.Run: Boolean;
var
  Plan: TRunPlan;
begin
  Result := False;
  if FOperationState <> aosIdle then
  begin
    FDialogs.ReportMessage(AppMessageRunWhileBusy);
    Exit;
  end;
  if not GetArtifactAvailable or
    (not Assigned(FProject) and not Assigned(FStore.Active)) then
  begin
    FDialogs.ReportMessage(AppMessageRunNeedsBuild);
    Exit;
  end;
  if Assigned(FProject) then
  begin
    if ModifiedProjectUnitCount > 0 then
    begin
      FDialogs.ReportMessage(AppMessageRunStaleArtifact);
      Exit;
    end;
  end
  else if FStore.Active.Version <> FBuiltVersion then
  begin
    FDialogs.ReportMessage(AppMessageRunStaleArtifact);
    Exit;
  end;
  if not FileExists(FArtifactPath) then
  begin
    FArtifactPublished := False;
    FDialogs.ReportMessage(AppMessageRunArtifactMissing + FArtifactPath);
    Exit;
  end;

  FLastExitCode := 0;
  FLastStopOutcome := psoNone;
  FExitObserved := False;
  FOutputView.DiagnosticsEnabled := False;
  FOutputView.Clear;

  if Assigned(FProject) then
    Plan := TLocalRunPlanner.Plan(FArtifactPath, FProject.Root)
  else
    Plan := TLocalRunPlanner.Plan(FArtifactPath,
      ExtractFileDir(FStore.Active.Path));
  FOutputView.AppendLine(Plan.DisplayCommand);

  if not StartRunner(Plan.ProcessSpec) then
    Exit;
  FOperationState := aosRunning;
  Result := True;
end;

function TAppController.Stop: Boolean;
begin
  Result := False;
  if not CanStop then
    Exit;
  FStoppingFrom := FOperationState;
  FOperationState := aosStopping;
  FRunner.RequestStop;
  Result := True;
end;

procedure TAppController.HandleChunk(Sender: TObject; const AText: UTF8String;
  AIsStdErr: Boolean);
begin
  if AText = ProcessTruncationMarker then
    Exit;
  if AIsStdErr then
    FOutputView.AppendText(AText, tooStandardError)
  else
    FOutputView.AppendText(AText, tooStandardOutput);
end;

procedure TAppController.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExitObserved := True;
  FLastExitCode := AExitCode;
end;

procedure TAppController.CompleteOperation;
begin
  FExitObserved := False;
  if Assigned(FRunner) then
    FLastStopOutcome := FRunner.StopOutcome;
  FOutputView.Flush;
  if InterruptedOperation = aosBuilding then
  begin
    FBuildSucceeded := FLastExitCode = 0;
    FArtifactPublished := (FArtifactPath <> '') and FileExists(FArtifactPath);
  end;
  FOutputView.AppendLine(CompletionText(InterruptedOperation, FLastExitCode));
  FOperationState := aosIdle;
  ReleaseRunner;
end;

procedure TAppController.AbandonOperation;
begin
  FExitObserved := False;
  FLastStopOutcome := psoDeadlineExceeded;
  FOutputView.Flush;
  FOutputView.AppendLine(AbandonmentText(InterruptedOperation));
  FOperationState := aosIdle;
  ReleaseRunner;
  FDialogs.ReportMessage(AppMessageStopDeadlineExceeded);
end;

procedure TAppController.ReleaseRunner;
begin
  if not Assigned(FRunner) then
    Exit;
  FRunner.SetOnChunk(nil);
  FRunner.SetOnExit(nil);
  FRunner := nil;
end;

procedure TAppController.StopActiveOperation;
var
  Deadline: QWord;
begin
  if not Assigned(FRunner) then
    Exit;
  if FRunner.IsRunning then
  begin
    if FOperationState <> aosStopping then
      FRunner.RequestStop;
    Deadline := GetTickCount64 + ControllerShutdownDeadlineMs;
    while FRunner.IsRunning and
      (FRunner.StopOutcome <> psoDeadlineExceeded) and
      (GetTickCount64 < Deadline) do
    begin
      FRunner.Poll;
      Sleep(ControllerShutdownPollMs);
    end;
  end;
  FOperationState := aosIdle;
  ReleaseRunner;
end;

procedure TAppController.Poll;
begin
  if Assigned(FLanguage) then
  begin
    SynchroniseMirrors;
    RefreshOutlineIfStale;
    FLanguage.Poll;
  end;
  if not Assigned(FRunner) then
    Exit;
  FRunner.Poll;
  if FExitObserved then
    CompleteOperation
  else if (FOperationState = aosStopping) and
    (FRunner.StopOutcome = psoDeadlineExceeded) then
    AbandonOperation;
end;

function TAppController.NavigateTo(ALine, AColumn: Integer): Boolean;
begin
  Result := Assigned(FStore.Active);
  if Result then
    FEditorView.NavigateTo(ALine, AColumn);
end;

function TAppController.NavigateDiagnostic(ARow: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  DiagnosticPath: string;
begin
  Result := False;
  if not Assigned(FStore.Active) and not Assigned(FProject) then
    Exit;
  if not FOutputView.TryDiagnosticAt(ARow, Diagnostic) then
    Exit;
  DiagnosticPath := Diagnostic.FileName;
  if DiagnosticPath = '' then
    Exit;
  if not IsRootedPath(DiagnosticPath) then
  begin
    if Assigned(FProject) then
      DiagnosticPath := IncludeTrailingPathDelimiter(FProject.Root) +
        DiagnosticPath
    else
      DiagnosticPath := IncludeTrailingPathDelimiter(
        ExtractFileDir(FStore.Active.Path)) + DiagnosticPath;
  end;
  DiagnosticPath := ExpandFileName(DiagnosticPath);
  if not Assigned(FStore.Active) or
    not SameFileName(DiagnosticPath, FStore.Active.Path) then
  begin
    if not FileExists(DiagnosticPath) then
      Exit;
    try
      FStore.Open(DiagnosticPath);
    except
      on E: Exception do
      begin
        FDialogs.ReportMessage(AppMessageOpenFailed + DiagnosticPath +
          ': ' + E.Message);
        Exit;
      end;
    end;
    if not ActivateDocument(FStore.IndexOfPath(DiagnosticPath)) then
      Exit;
  end;
  FEditorView.NavigateTo(Diagnostic.Line, Diagnostic.Column);
  Result := True;
end;

end.
