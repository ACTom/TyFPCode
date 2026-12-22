unit tyfpcode.create.builtin;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.core.documentstore;

const
  BuiltinTemplateVersion = '1.0';
  BuiltinConsoleId = 'builtin.console';
  BuiltinLibraryId = 'builtin.library';
  BuiltinPackageId = 'builtin.package';
  BuiltinTestProjectId = 'builtin.test-project';
  BuiltinEmptyProjectId = 'builtin.empty';
  BuiltinUnitId = 'builtin.unit';
  BuiltinUnitWithTestId = 'builtin.unit-with-test';
  BuiltinVisualApplicationId = 'builtin.tycontrols-application';
  BuiltinVisualFormId = 'builtin.form';
  BuiltinDesignerHostRefusal =
    'Visual templates require a Designer Host, which is not available in this row (Ruling 103).';

type
  TTyPostActionDecision = (padPresentationOnly, padRequiresAuthorization,
    padRefused);

  TTyBuiltinPostActionPolicy = class
  public
    class function IsScriptTarget(const ATarget: string): Boolean;
    class function Decide(const AKind, ATarget: string
      ): TTyPostActionDecision;
    class function IsPresentationOnly(const AKind,
      ATarget: string): Boolean;
    class function RequiresAuthorization(const AKind,
      ATarget: string): Boolean;
  end;

  ITyGraphApplyTarget = interface
    ['{3F2A8B1C-4D5E-4A6B-9B7C-8D9E0F1A2B3C}']
    procedure AddUnit(const ARelPath, AUnitName: string);
    procedure AddDependency(const APackageId, AVersion: string);
  end;

  TTyMemoryGraphTarget = class(TInterfacedObject, ITyGraphApplyTarget)
  private
    FUnitPaths: TStringList;
    FUnitNames: TStringList;
    FPackageIds: TStringList;
    FPackageVersions: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddUnit(const ARelPath, AUnitName: string);
    procedure AddDependency(const APackageId, AVersion: string);
    function UnitCount: Integer;
    function DependencyCount: Integer;
    function UnitPath(AIndex: Integer): string;
    function UnitName(AIndex: Integer): string;
    function PackageId(AIndex: Integer): string;
    function PackageVersion(AIndex: Integer): string;
  end;

  TTyGraphApplyResult = record
    Success: Boolean;
    AppliedGraphEdits: Integer;
    PendingGraphEdits: Integer;
    AppliedDependencies: Integer;
    PendingDependencies: Integer;
    FailedRelPath: string;
    Error: string;
  end;

  TTyBuiltinGraphApplier = class
  public
    function Apply(const APlan: TTyGenerationPlan;
      ATarget: ITyGraphApplyTarget): TTyGraphApplyResult;
  end;

  ITyCreatedDocumentOpener = interface
    ['{7A1B4C2D-8E3F-4A5B-9C6D-1E2F3A4B5C6D}']
    procedure OpenDocument(const AFullPath: string);
  end;

  TTyTemplateManifestArray = array of TTyTemplateManifest;

  TTyCreationResult = record
    Success: Boolean;
    StepsCommitted: Integer;
    StepsRolledBack: Integer;
    FailedSeq: Integer;
    GraphApplied: Integer;
    GraphPending: Integer;
    DependenciesApplied: Integer;
    DependenciesPending: Integer;
    OpenedDocuments: Integer;
    AuthorizationPending: Integer;
    RefusedPostActions: Integer;
    Error: string;
    JournalPath: string;
  end;

  TTyCreationFlow = class
  private
    FCatalog: TTyTemplateCatalog;
    FGraphTarget: ITyGraphApplyTarget;
    FOpener: ITyCreatedDocumentOpener;
    FSelected: TTyTemplateManifest;
    FInputs: array of TTyResolvedParameter;
    function FindInput(const AName: string): Integer;
  public
    constructor Create(ACatalog: TTyTemplateCatalog;
      AGraphTarget: ITyGraphApplyTarget;
      AOpener: ITyCreatedDocumentOpener);
    function SelectTemplate(const ATemplateId: string;
      out AError: string): Boolean;
    function SearchTemplates(const AQuery: string
      ): TTyTemplateManifestArray;
    function SetInput(const AName, AValue: string;
      out AError: string): Boolean;
    function BuildPlan(out AError: string): TTyGenerationPlan;
    function PreviewPlan(const APlan: TTyGenerationPlan): TStringList;
    function CommitPlan(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string;
      ADocuments: TTyDocumentStore): TTyCreationResult;
    function Selected: TTyTemplateManifest;
    function InputCount: Integer;
    function Input(AIndex: Integer): TTyResolvedParameter;
  end;

procedure RegisterBuiltinTemplates(ACatalog: TTyTemplateCatalog);

implementation

type
  TTyResolvedArray = array of TTyResolvedParameter;

function RelToNative(const ARelPath: string): string;
var
  Index: Integer;
begin
  Result := ARelPath;
  for Index := 1 to Length(Result) do
    if (Result[Index] = '\') or (Result[Index] = '/') then
      Result[Index] := PathDelim;
end;

function ValueOf(const AEffective: TTyResolvedArray;
  const AName, ADefault: string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(AEffective) do
    if SameText(AEffective[Index].Name, AName) then
      Exit(AEffective[Index].Value);
  Result := ADefault;
end;

procedure EmitConsole(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  Project: string;
begin
  Project := ValueOf(AEffective, 'ProjectName', 'MyConsole');
  APlan.AddTextFile(Project + '.lpr', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'program ' + Project + ';' + #13#10 +
    'uses' + #13#10 +
    '  mainunit;' + #13#10 +
    'begin' + #13#10 +
    '  WriteLn(''Hello'');' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('mainunit.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit mainunit;' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('readme.md', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '# ' + Project + #13#10 +
    'Created from the Console Project template.' + #13#10);
  APlan.AddGraphEdit('mainunit.pas', 'mainunit');
  APlan.AddPostAction(PostActionOpenDocument, Project + '.lpr');
end;

procedure EmitLibrary(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  LibraryName: string;
begin
  LibraryName := ValueOf(AEffective, 'LibraryName', 'MyLibrary');
  APlan.AddTextFile(LibraryName + '.lpr', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'library ' + LibraryName + ';' + #13#10 +
    'uses' + #13#10 +
    '  libunit;' + #13#10 +
    'begin' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('libunit.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit libunit;' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('readme.md', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '# ' + LibraryName + #13#10 +
    'Created from the Library Project template.' + #13#10);
  APlan.AddGraphEdit('libunit.pas', 'libunit');
  APlan.AddPostAction(PostActionOpenDocument, LibraryName + '.lpr');
end;

procedure EmitPackage(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  PackageName: string;
begin
  PackageName := ValueOf(AEffective, 'PackageName', 'MyPackage');
  APlan.AddTextFile(PackageName + '.lpk', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '<?xml version="1.0" encoding="UTF-8"?>' + #13#10 +
    '<CONFIG>' + #13#10 +
    '  <Package Version="4" Name="' + PackageName + '"/>' + #13#10 +
    '</CONFIG>' + #13#10);
  APlan.AddTextFile(PackageName + '.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit ' + PackageName + ';' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('readme.md', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '# ' + PackageName + #13#10 +
    'Created from the Package Project template.' + #13#10);
  APlan.AddGraphEdit(PackageName + '.pas', PackageName);
  APlan.AddDependency('FCL', '');
  APlan.AddPostAction(PostActionOpenDocument, PackageName + '.pas');
end;

procedure EmitTestProject(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  Project: string;
begin
  Project := ValueOf(AEffective, 'ProjectName', 'MyTest');
  APlan.AddTextFile(Project + '.lpr', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'program ' + Project + ';' + #13#10 +
    'uses' + #13#10 +
    '  testunit;' + #13#10 +
    'begin' + #13#10 +
    '  WriteLn(''Tests'');' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('testunit.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit testunit;' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils, fpcunit, testregistry;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('readme.md', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '# ' + Project + #13#10 +
    'Created from the Test Project template.' + #13#10);
  APlan.AddGraphEdit('testunit.pas', 'testunit');
  APlan.AddDependency('FPCUnit', '');
  APlan.AddPostAction(PostActionOpenDocument, Project + '.lpr');
end;

procedure EmitEmpty(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  Project: string;
begin
  Project := ValueOf(AEffective, 'ProjectName', 'MyProject');
  APlan.AddDirectory('src');
  APlan.AddTextFile('readme.md', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '# ' + Project + #13#10 +
    'Created from the Empty Project template.' + #13#10);
  APlan.AddPostAction(PostActionOpenDocument, 'readme.md');
end;

procedure EmitUnit(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  ClassName: string;
  UnitName: string;
begin
  UnitName := ValueOf(AEffective, 'UnitName', 'MyUnit');
  ClassName := ValueOf(AEffective, 'ClassName', 'TMyClass');
  APlan.AddTextFile(UnitName + '.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit ' + UnitName + ';' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10 +
    'type' + #13#10 +
    '  ' + ClassName + ' = class(TObject)' + #13#10 +
    '  end;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddGraphEdit(UnitName + '.pas', UnitName);
  APlan.AddPostAction(PostActionOpenDocument, UnitName + '.pas');
end;

procedure EmitUnitWithTest(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  UnitName: string;
begin
  UnitName := ValueOf(AEffective, 'UnitName', 'MyUnit');
  APlan.AddTextFile(UnitName + '.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit ' + UnitName + ';' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils;' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('test_' + UnitName + '.pas',
    PlanTextEncodingUtf8, PlanLineEndingCrlf,
    'unit test_' + UnitName + ';' + #13#10 +
    'interface' + #13#10 +
    'uses Classes, SysUtils, fpcunit, ' + UnitName + ';' + #13#10 +
    'implementation' + #13#10 +
    'end.' + #13#10);
  APlan.AddGraphEdit(UnitName + '.pas', UnitName);
  APlan.AddGraphEdit('test_' + UnitName + '.pas',
    'test_' + UnitName);
  APlan.AddPostAction(PostActionOpenDocument, UnitName + '.pas');
end;

procedure EmitVisualApplication(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  Project: string;
begin
  Project := ValueOf(AEffective, 'ProjectName', 'MyApp');
  APlan.AddTextFile(Project + '.lpi', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    '<?xml version="1.0" encoding="UTF-8"?>' + #13#10 +
    '<CONFIG>' + #13#10 +
    '  <ProjectOptions>' + #13#10 +
    '    <Version Value="12"/>' + #13#10 +
    '    <General>' + #13#10 +
    '      <Title Value="' + Project + '"/>' + #13#10 +
    '    </General>' + #13#10 +
    '    <BuildModes Count="1">' + #13#10 +
    '      <Item1 Name="Default" Default="True"/>' + #13#10 +
    '    </BuildModes>' + #13#10 +
    '    <RequiredPackages Count="1">' + #13#10 +
    '      <Item1><PackageName Value="tycontrols"/></Item1>' +
    #13#10 +
    '    </RequiredPackages>' + #13#10 +
    '    <Units Count="2">' + #13#10 +
    '      <Unit0>' + #13#10 +
    '        <Filename Value="' + Project + '.lpr"/>' + #13#10 +
    '        <IsPartOfProject Value="True"/>' + #13#10 +
    '      </Unit0>' + #13#10 +
    '      <Unit1>' + #13#10 +
    '        <Filename Value="unit1.pas"/>' + #13#10 +
    '        <IsPartOfProject Value="True"/>' + #13#10 +
    '        <UnitName Value="unit1"/>' + #13#10 +
    '      </Unit1>' + #13#10 +
    '    </Units>' + #13#10 +
    '  </ProjectOptions>' + #13#10 +
    '  <CompilerOptions>' + #13#10 +
    '    <Version Value="11"/>' + #13#10 +
    '    <Target>' + #13#10 +
    '      <Filename Value="' + Project + '"/>' + #13#10 +
    '    </Target>' + #13#10 +
    '  </CompilerOptions>' + #13#10 +
    '</CONFIG>' + #13#10);
  APlan.AddTextFile(Project + '.lpr', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'program ' + Project + ';' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    #13#10 +
    'uses' + #13#10 +
    '  Interfaces,' + #13#10 +
    '  Forms,' + #13#10 +
    '  tyControls.Form,' + #13#10 +
    '  unit1 in ''unit1.pas'';' + #13#10 +
    #13#10 +
    '{$R *.res}' + #13#10 +
    #13#10 +
    'begin' + #13#10 +
    '  Application.Initialize;' + #13#10 +
    '  Application.CreateForm(TForm1, Form1);' + #13#10 +
    '  Application.Run;' + #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('unit1.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit unit1;' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    #13#10 +
    'interface' + #13#10 +
    #13#10 +
    'uses' + #13#10 +
    '  Classes, SysUtils, Forms, tyControls.Form;' + #13#10 +
    #13#10 +
    'type' + #13#10 +
    '  TForm1 = class(TTyForm)' + #13#10 +
    '  end;' + #13#10 +
    #13#10 +
    'var' + #13#10 +
    '  Form1: TForm1;' + #13#10 +
    #13#10 +
    'implementation' + #13#10 +
    #13#10 +
    '{$R *.lfm}' + #13#10 +
    #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile('unit1.lfm', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'object Form1: TForm1' + #13#10 +
    '  Left = 100' + #13#10 +
    '  Height = 320' + #13#10 +
    '  Top = 100' + #13#10 +
    '  Width = 480' + #13#10 +
    '  Caption = ''' + Project + '''' + #13#10 +
    '  ClientHeight = 320' + #13#10 +
    '  ClientWidth = 480' + #13#10 +
    'end' + #13#10);
  APlan.AddGraphEdit('unit1.pas', 'unit1');
  APlan.AddDependency('tycontrols', '');
  APlan.AddPostAction(PostActionOpenDocument, Project + '.lpr');
  APlan.AddPostAction(PostActionOpenDesigner, 'unit1.pas');
end;

procedure EmitVisualForm(const APlan: TTyGenerationPlan;
  const AEffective: TTyResolvedArray);
var
  UnitName: string;
begin
  UnitName := ValueOf(AEffective, 'UnitName', 'MyForm');
  APlan.AddTextFile(UnitName + '.pas', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'unit ' + UnitName + ';' + #13#10 +
    '{$mode objfpc}{$H+}' + #13#10 +
    #13#10 +
    'interface' + #13#10 +
    #13#10 +
    'uses' + #13#10 +
    '  Classes, SysUtils, Forms, tyControls.Form;' + #13#10 +
    #13#10 +
    'type' + #13#10 +
    '  TForm1 = class(TTyForm)' + #13#10 +
    '  end;' + #13#10 +
    #13#10 +
    'var' + #13#10 +
    '  Form1: TForm1;' + #13#10 +
    #13#10 +
    'implementation' + #13#10 +
    #13#10 +
    '{$R *.lfm}' + #13#10 +
    #13#10 +
    'end.' + #13#10);
  APlan.AddTextFile(UnitName + '.lfm', PlanTextEncodingUtf8,
    PlanLineEndingCrlf,
    'object Form1: TForm1' + #13#10 +
    '  Left = 100' + #13#10 +
    '  Height = 320' + #13#10 +
    '  Top = 100' + #13#10 +
    '  Width = 480' + #13#10 +
    '  Caption = ''' + UnitName + '''' + #13#10 +
    '  ClientHeight = 320' + #13#10 +
    '  ClientWidth = 480' + #13#10 +
    'end' + #13#10);
  APlan.AddGraphEdit(UnitName + '.pas', UnitName);
  APlan.AddPostAction(PostActionOpenDesigner, UnitName + '.pas');
end;

class function TTyBuiltinPostActionPolicy.IsScriptTarget(
  const ATarget: string): Boolean;
var
  Extension: string;
begin
  Extension := LowerCase(ExtractFileExt(ATarget));
  Result := (Extension = '.sh') or (Extension = '.bash') or
    (Extension = '.bat') or (Extension = '.cmd') or
    (Extension = '.ps1');
end;

class function TTyBuiltinPostActionPolicy.Decide(const AKind,
  ATarget: string): TTyPostActionDecision;
begin
  if SameText(AKind, 'Initialize') or SameText(AKind, 'Init') then
    Exit(padRefused);
  if SameText(AKind, PostActionOpenDocument) or
    SameText(AKind, PostActionOpenDesigner) or
    SameText(AKind, PostActionShowDocumentation) then
  begin
    if IsScriptTarget(ATarget) then
      Exit(padRequiresAuthorization);
    Exit(padPresentationOnly);
  end;
  if SameText(AKind, PostActionInstallPackage) or
    SameText(AKind, PostActionRestoreDependencies) or
    SameText(AKind, PostActionRunTask) or
    SameText(AKind, PostActionBuildProject) then
    Exit(padRequiresAuthorization);
  if IsScriptTarget(ATarget) then
    Exit(padRefused);
  Result := padRefused;
end;

class function TTyBuiltinPostActionPolicy.IsPresentationOnly(
  const AKind, ATarget: string): Boolean;
begin
  Result := Decide(AKind, ATarget) = padPresentationOnly;
end;

class function TTyBuiltinPostActionPolicy.RequiresAuthorization(
  const AKind, ATarget: string): Boolean;
begin
  Result := Decide(AKind, ATarget) = padRequiresAuthorization;
end;

constructor TTyMemoryGraphTarget.Create;
begin
  inherited Create;
  FUnitPaths := TStringList.Create;
  FUnitNames := TStringList.Create;
  FPackageIds := TStringList.Create;
  FPackageVersions := TStringList.Create;
end;

destructor TTyMemoryGraphTarget.Destroy;
begin
  FUnitPaths.Free;
  FUnitNames.Free;
  FPackageIds.Free;
  FPackageVersions.Free;
  inherited Destroy;
end;

procedure TTyMemoryGraphTarget.AddUnit(const ARelPath,
  AUnitName: string);
begin
  FUnitPaths.Add(ARelPath);
  FUnitNames.Add(AUnitName);
end;

procedure TTyMemoryGraphTarget.AddDependency(const APackageId,
  AVersion: string);
begin
  FPackageIds.Add(APackageId);
  FPackageVersions.Add(AVersion);
end;

function TTyMemoryGraphTarget.UnitCount: Integer;
begin
  Result := FUnitPaths.Count;
end;

function TTyMemoryGraphTarget.DependencyCount: Integer;
begin
  Result := FPackageIds.Count;
end;

function TTyMemoryGraphTarget.UnitPath(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FUnitPaths.Count) then
    Exit('');
  Result := FUnitPaths[AIndex];
end;

function TTyMemoryGraphTarget.UnitName(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FUnitNames.Count) then
    Exit('');
  Result := FUnitNames[AIndex];
end;

function TTyMemoryGraphTarget.PackageId(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FPackageIds.Count) then
    Exit('');
  Result := FPackageIds[AIndex];
end;

function TTyMemoryGraphTarget.PackageVersion(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= FPackageVersions.Count) then
    Exit('');
  Result := FPackageVersions[AIndex];
end;

function TTyBuiltinGraphApplier.Apply(const APlan: TTyGenerationPlan;
  ATarget: ITyGraphApplyTarget): TTyGraphApplyResult;
var
  Index: Integer;
begin
  Result := Default(TTyGraphApplyResult);
  if (APlan = nil) or not APlan.IsResolved then
  begin
    Result.Success := False;
    Result.Error := 'Generation plan is not resolved.';
    Exit;
  end;
  if ATarget = nil then
  begin
    Result.Success := True;
    Result.AppliedGraphEdits := 0;
    Result.PendingGraphEdits := APlan.GraphEditCount;
    Result.AppliedDependencies := 0;
    Result.PendingDependencies := APlan.DependencyCount;
    Exit;
  end;
  try
    for Index := 0 to APlan.GraphEditCount - 1 do
    begin
      Result.FailedRelPath := APlan.GraphEdits[Index].RelPath;
      ATarget.AddUnit(APlan.GraphEdits[Index].RelPath,
        APlan.GraphEdits[Index].UnitName);
      Inc(Result.AppliedGraphEdits);
    end;
    Result.FailedRelPath := '';
  except
    on E: Exception do
    begin
      Result.Success := False;
      Result.Error := E.Message;
      Result.PendingGraphEdits :=
        APlan.GraphEditCount - Result.AppliedGraphEdits;
      Result.PendingDependencies := APlan.DependencyCount;
      Exit;
    end;
  end;
  try
    for Index := 0 to APlan.DependencyCount - 1 do
    begin
      Result.FailedRelPath := APlan.Dependencies[Index].PackageId;
      ATarget.AddDependency(APlan.Dependencies[Index].PackageId,
        APlan.Dependencies[Index].Version);
      Inc(Result.AppliedDependencies);
    end;
    Result.FailedRelPath := '';
  except
    on E: Exception do
    begin
      Result.Success := False;
      Result.Error := E.Message;
      Result.PendingGraphEdits := 0;
      Result.PendingDependencies :=
        APlan.DependencyCount - Result.AppliedDependencies;
      Exit;
    end;
  end;
  Result.Success := True;
  Result.PendingGraphEdits := 0;
  Result.PendingDependencies := 0;
end;

type
  TGraphCommittingCommitter = class(TTyPlanCommitter)
  private
    FAppliedDependencies: Integer;
    FAppliedGraphEdits: Integer;
    FGraphTarget: ITyGraphApplyTarget;
  public
    constructor Create(AGraphTarget: ITyGraphApplyTarget);
    function AppliedDependencies: Integer;
    function AppliedGraphEdits: Integer;
    function ApplyGraphEdits(const APlan: TTyGenerationPlan;
      out AError, AFailedRelPath: string): Boolean; override;
  end;

constructor TGraphCommittingCommitter.Create(
  AGraphTarget: ITyGraphApplyTarget);
begin
  inherited Create;
  FGraphTarget := AGraphTarget;
end;

function TGraphCommittingCommitter.AppliedDependencies: Integer;
begin
  Result := FAppliedDependencies;
end;

function TGraphCommittingCommitter.AppliedGraphEdits: Integer;
begin
  Result := FAppliedGraphEdits;
end;

function TGraphCommittingCommitter.ApplyGraphEdits(
  const APlan: TTyGenerationPlan;
  out AError, AFailedRelPath: string): Boolean;
var
  Applier: TTyBuiltinGraphApplier;
  Applied: TTyGraphApplyResult;
begin
  if FGraphTarget = nil then
  begin
    AError := '';
    AFailedRelPath := '';
    Exit(True);
  end;
  Applier := TTyBuiltinGraphApplier.Create;
  try
    Applied := Applier.Apply(APlan, FGraphTarget);
  finally
    Applier.Free;
  end;
  FAppliedGraphEdits := Applied.AppliedGraphEdits;
  FAppliedDependencies := Applied.AppliedDependencies;
  if Applied.Success then
  begin
    AError := '';
    AFailedRelPath := '';
    Exit(True);
  end;
  AFailedRelPath := Applied.FailedRelPath;
  if AFailedRelPath = '' then
    AFailedRelPath := 'graph';
  AError := 'Could not apply graph changes for "' + AFailedRelPath +
    '" (graph:apply-failed): ' + Applied.Error;
  Result := False;
end;

constructor TTyCreationFlow.Create(ACatalog: TTyTemplateCatalog;
  AGraphTarget: ITyGraphApplyTarget;
  AOpener: ITyCreatedDocumentOpener);
begin
  inherited Create;
  FCatalog := ACatalog;
  FGraphTarget := AGraphTarget;
  FOpener := AOpener;
  FSelected := nil;
  SetLength(FInputs, 0);
end;

function TTyCreationFlow.FindInput(const AName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FInputs) do
    if SameText(FInputs[Index].Name, AName) then
      Exit(Index);
  Result := -1;
end;

function TTyCreationFlow.SelectTemplate(const ATemplateId: string;
  out AError: string): Boolean;
var
  Manifest: TTyTemplateManifest;
begin
  if FCatalog = nil then
  begin
    AError := 'No template catalog.';
    Exit(False);
  end;
  Manifest := FCatalog.FindById(ATemplateId);
  if Manifest = nil then
  begin
    AError := 'Unknown template "' + ATemplateId + '".';
    Exit(False);
  end;
  if not Manifest.IsAvailable then
  begin
    AError := Manifest.UnavailableReason;
    Exit(False);
  end;
  FSelected := Manifest;
  SetLength(FInputs, 0);
  AError := '';
  Result := True;
end;

function TTyCreationFlow.SearchTemplates(const AQuery: string
  ): TTyTemplateManifestArray;
var
  Index: Integer;
  Manifest: TTyTemplateManifest;
  Query: string;
begin
  Result := nil;
  if FCatalog = nil then
    Exit;
  Query := Trim(LowerCase(AQuery));
  for Index := 0 to FCatalog.Count - 1 do
  begin
    Manifest := FCatalog.Manifests[Index];
    if (Query = '') or
      (Pos(Query, LowerCase(Manifest.DisplayName)) > 0) or
      (Pos(Query, LowerCase(Manifest.TemplateId)) > 0) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Manifest;
    end;
  end;
end;

function TTyCreationFlow.SetInput(const AName, AValue: string;
  out AError: string): Boolean;
var
  Resolved: TTyResolvedParameter;
  Slot: Integer;
begin
  if FSelected = nil then
  begin
    AError := 'No template selected.';
    Exit(False);
  end;
  if not FSelected.TryResolveValue(AName, AValue, Resolved, AError) then
    Exit(False);
  Slot := FindInput(AName);
  if Slot >= 0 then
    FInputs[Slot] := Resolved
  else
  begin
    SetLength(FInputs, Length(FInputs) + 1);
    FInputs[High(FInputs)] := Resolved;
  end;
  AError := '';
  Result := True;
end;

function TTyCreationFlow.BuildPlan(out AError: string): TTyGenerationPlan;
var
  Effective: TTyResolvedArray;
  Index: Integer;
  Param: TTyTemplateParameter;
  Plan: TTyGenerationPlan;
  Resolved: TTyResolvedParameter;
  Slot: Integer;
begin
  Effective := nil;
  Result := nil;
  if FSelected = nil then
  begin
    AError := 'No template selected.';
    Exit;
  end;
  if not FSelected.IsAvailable then
  begin
    AError := FSelected.UnavailableReason;
    Exit;
  end;
  SetLength(Effective, 0);
  for Index := 0 to FSelected.ParameterCount - 1 do
  begin
    Param := FSelected.Parameters[Index];
    Slot := FindInput(Param.Name);
    if Slot >= 0 then
    begin
      SetLength(Effective, Length(Effective) + 1);
      Effective[High(Effective)] := FInputs[Slot];
    end
    else if Param.DefaultValue <> '' then
    begin
      if not FSelected.TryResolveValue(Param.Name,
        Param.DefaultValue, Resolved, AError) then
        Exit;
      SetLength(Effective, Length(Effective) + 1);
      Effective[High(Effective)] := Resolved;
    end
    else if not FSelected.TryResolveValue(Param.Name, '',
      Resolved, AError) then
      Exit;
  end;
  Plan := TTyGenerationPlan.Create(FSelected.TemplateId,
    FSelected.TemplateVersion, FSelected.Source);
  try
    for Index := 0 to High(Effective) do
      Plan.AddResolvedParameter(Effective[Index]);
    if SameText(FSelected.TemplateId, BuiltinConsoleId) then
      EmitConsole(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinLibraryId) then
      EmitLibrary(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinPackageId) then
      EmitPackage(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinTestProjectId) then
      EmitTestProject(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinEmptyProjectId) then
      EmitEmpty(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinUnitId) then
      EmitUnit(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinUnitWithTestId) then
      EmitUnitWithTest(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinVisualApplicationId) then
      EmitVisualApplication(Plan, Effective)
    else if SameText(FSelected.TemplateId, BuiltinVisualFormId) then
      EmitVisualForm(Plan, Effective)
    else
    begin
      AError := 'Template "' + FSelected.TemplateId +
        '" has no built-in emitter.';
      Plan.Free;
      Exit;
    end;
    Plan.Resolve;
    AError := '';
    Result := Plan;
  except
    on E: Exception do
    begin
      Plan.Free;
      AError := E.Message;
      Result := nil;
    end;
  end;
end;

function TTyCreationFlow.PreviewPlan(
  const APlan: TTyGenerationPlan): TStringList;
begin
  if APlan = nil then
    Exit(TStringList.Create);
  Result := APlan.Preview;
end;

function TTyCreationFlow.CommitPlan(const APlan: TTyGenerationPlan;
  const AStagingDir, ATargetDir: string;
  ADocuments: TTyDocumentStore): TTyCreationResult;
var
  Committer: TGraphCommittingCommitter;
  Decision: TTyPostActionDecision;
  FileResult: TTyCommitResult;
  Full: string;
  Index: Integer;
  RefusedKind, RefusedTarget: string;
begin
  Result := Default(TTyCreationResult);
  RefusedKind := '';
  RefusedTarget := '';
  if APlan <> nil then
    for Index := 0 to APlan.PostActionCount - 1 do
      if TTyBuiltinPostActionPolicy.Decide(
        APlan.PostActions[Index].Kind,
        APlan.PostActions[Index].Target) = padRefused then
      begin
        if Result.RefusedPostActions = 0 then
        begin
          RefusedKind := APlan.PostActions[Index].Kind;
          RefusedTarget := APlan.PostActions[Index].Target;
        end;
        Inc(Result.RefusedPostActions);
      end;
  if Result.RefusedPostActions > 0 then
  begin
    Result.Success := False;
    Result.Error := 'Post action "' + RefusedKind + '" on "' +
      RefusedTarget + '" is refused.';
    Exit;
  end;
  Committer := TGraphCommittingCommitter.Create(FGraphTarget);
  try
    FileResult := Committer.Commit(APlan, AStagingDir, ATargetDir,
      ADocuments);
    Result.GraphApplied := Committer.AppliedGraphEdits;
    Result.DependenciesApplied := Committer.AppliedDependencies;
    if APlan <> nil then
    begin
      Result.GraphPending :=
        APlan.GraphEditCount - Committer.AppliedGraphEdits;
      Result.DependenciesPending :=
        APlan.DependencyCount - Committer.AppliedDependencies;
    end;
  finally
    Committer.Free;
  end;
  Result.StepsCommitted := FileResult.StepsCommitted;
  Result.StepsRolledBack := FileResult.StepsRolledBack;
  Result.FailedSeq := FileResult.FailedSeq;
  Result.JournalPath := FileResult.JournalPath;
  if not FileResult.Success then
  begin
    Result.Success := False;
    Result.Error := FileResult.Error;
    Exit;
  end;
  Result.OpenedDocuments := 0;
  Result.AuthorizationPending := 0;
  for Index := 0 to APlan.PostActionCount - 1 do
  begin
    Decision := TTyBuiltinPostActionPolicy.Decide(
      APlan.PostActions[Index].Kind,
      APlan.PostActions[Index].Target);
    if Decision = padPresentationOnly then
    begin
      if Assigned(FOpener) then
      begin
        Full := IncludeTrailingPathDelimiter(ATargetDir) +
          RelToNative(APlan.PostActions[Index].Target);
        FOpener.OpenDocument(Full);
      end;
      Inc(Result.OpenedDocuments);
    end
    else if Decision = padRequiresAuthorization then
      Inc(Result.AuthorizationPending)
    else
      Inc(Result.RefusedPostActions);
  end;
  if Result.RefusedPostActions > 0 then
  begin
    Result.Success := False;
    Result.Error := 'A post action is refused after commit.';
    Exit;
  end;
  Result.Success := True;
end;

function TTyCreationFlow.Selected: TTyTemplateManifest;
begin
  Result := FSelected;
end;

function TTyCreationFlow.InputCount: Integer;
begin
  Result := Length(FInputs);
end;

function TTyCreationFlow.Input(AIndex: Integer): TTyResolvedParameter;
begin
  if (AIndex < 0) or (AIndex >= Length(FInputs)) then
    Exit(Default(TTyResolvedParameter));
  Result := FInputs[AIndex];
end;

procedure AddBuiltinParam(AManifest: TTyTemplateManifest;
  const AName: string; AKind: TTyTemplateInputKind;
  const ADefault, ADisplay: string);
begin
  AManifest.AddParameter(AName, AKind, ADefault, ADisplay, True, True);
end;

procedure RegisterBuiltinTemplates(ACatalog: TTyTemplateCatalog);
var
  Manifest: TTyTemplateManifest;
begin
  if ACatalog = nil then
    Exit;
  Manifest := TTyTemplateManifest.Create(BuiltinConsoleId,
    'Console Project', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takProject);
  Manifest.SetDescription('Creates a console project.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'ProjectName', tikPascalIdentifier,
    'MyConsole', 'Project name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinLibraryId,
    'Library Project', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takProject);
  Manifest.SetDescription('Creates a library project.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'LibraryName', tikPascalIdentifier,
    'MyLibrary', 'Library name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinPackageId,
    'Package Project', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takProject);
  Manifest.SetDescription('Creates a package project.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'PackageName', tikPascalIdentifier,
    'MyPackage', 'Package name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinTestProjectId,
    'Test Project', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takProject);
  Manifest.SetDescription('Creates a test project.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'ProjectName', tikPascalIdentifier,
    'MyTest', 'Project name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinEmptyProjectId,
    'Empty Project', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takProject);
  Manifest.SetDescription('Creates an empty project.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'ProjectName', tikPascalIdentifier,
    'MyProject', 'Project name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinUnitId,
    'Pascal Unit', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takItem);
  Manifest.SetDescription('Creates a Pascal unit.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'UnitName', tikUnitName, 'MyUnit',
    'Unit name');
  AddBuiltinParam(Manifest, 'ClassName', tikClassName, 'TMyClass',
    'Main class');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinUnitWithTestId,
    'Unit with Test', TemplateSourceBuiltin, BuiltinTemplateVersion,
    takItem);
  Manifest.SetDescription('Creates a unit with its test.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'UnitName', tikUnitName, 'MyUnit',
    'Unit name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinVisualApplicationId,
    'TyControls Application', TemplateSourceBuiltin,
    BuiltinTemplateVersion, takProject);
  Manifest.SetDescription('Creates a TyControls application.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'ProjectName', tikPascalIdentifier,
    'MyApp', 'Project name');
  ACatalog.Register(Manifest);
  Manifest := TTyTemplateManifest.Create(BuiltinVisualFormId,
    'Form', TemplateSourceBuiltin, BuiltinTemplateVersion, takItem);
  Manifest.SetDescription('Creates a form.');
  Manifest.SetAuthor('TyFPCode');
  Manifest.SetLicense('MIT');
  AddBuiltinParam(Manifest, 'UnitName', tikUnitName, 'MyForm',
    'Unit name');
  ACatalog.Register(Manifest);
end;

end.
