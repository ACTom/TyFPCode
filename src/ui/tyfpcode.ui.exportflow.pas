unit tyfpcode.ui.exportflow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Steps, tyControls.Panel,
  tyControls.Button, tyControls.TyLabel, tyControls.TreeView,
  tyfpcode.app.controller, tyfpcode.core.treesurface,
  tyfpcode.create.plan, tyfpcode.ui.treesurface,
  tyfpcode.ui.creationplanview,
  tyControls.Types, tyControls.Base;

const
  ExportFlowTabId = 'export-lazarus';
  ExportFlowStepReview = 0;
  ExportFlowStepExport = 1;

resourcestring
  ExportFlowTabTitle = 'Export as Lazarus Template';
  ExportFlowNextCaption = 'Next';
  ExportFlowExportCaption = 'Export';
  ExportFlowNoProject = 'Open a project to export it as a Lazarus template.';
  ExportFlowNoPlanFormat = 'The export plan could not be built: %s';
  ExportFlowReadyFormat = '%d file(s) will be written to %s.';

type
  TTyExportFlowFrame = class(TFrame, ITyThemedBackground)
    FlowSteps: TTySteps;
    FooterPanel: TTyPanel;
    NextButton: TTyButton;
    BackButton: TTyButton;
    MessageLabel: TTyLabel;
    PreviewTree: TTyTreeView;
  private
    FController: TAppController;
    FFinished: Boolean;
    FPlan: TTyGenerationPlan;
    FPlanSurface: TTyTreeViewSurface;
    FPlanSurfaceRef: ITyTreeSurface;
    FPlanView: TTyCreationPlanView;
    FStep: Integer;
    FTargetDir: string;
    procedure CommitNow;
    procedure DropPlan;
    procedure HandleBackClick(Sender: TObject);
    procedure HandleNextClick(Sender: TObject);
    procedure Preview;
    procedure ShowStep(AStep: Integer);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AController: TAppController);
    procedure Reset;
    property Finished: Boolean read FFinished;
    property Step: Integer read FStep;
  end;

implementation

{$R *.lfm}

constructor TTyExportFlowFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPlanSurface := TTyTreeViewSurface.Create(PreviewTree);
  FPlanSurfaceRef := FPlanSurface;
  FPlanView := TTyCreationPlanView.Create(FPlanSurfaceRef);
  NextButton.OnClick := @HandleNextClick;
  BackButton.OnClick := @HandleBackClick;
  ShowStep(ExportFlowStepReview);
end;

destructor TTyExportFlowFrame.Destroy;
begin
  DropPlan;
  FPlanView.Free;
  FPlanView := nil;
  FPlanSurface.Detach;
  FPlanSurface := nil;
  FPlanSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyExportFlowFrame.Bind(AController: TAppController);
begin
  FController := AController;
end;

procedure TTyExportFlowFrame.Reset;
begin
  DropPlan;
  FFinished := False;
  MessageLabel.Caption := '';
  FPlanSurfaceRef.Clear;
  ShowStep(ExportFlowStepReview);
end;

procedure TTyExportFlowFrame.DropPlan;
begin
  FreeAndNil(FPlan);
end;

procedure TTyExportFlowFrame.ShowStep(AStep: Integer);
begin
  FStep := AStep;
  FlowSteps.StepIndex := AStep;
  if AStep = ExportFlowStepExport then
    NextButton.Caption := ExportFlowExportCaption
  else
    NextButton.Caption := ExportFlowNextCaption;
  BackButton.Enabled := (AStep > ExportFlowStepReview) and not FFinished;
  NextButton.Enabled := not FFinished;
end;

procedure TTyExportFlowFrame.Preview;
var
  Error: string;
  ProjectRoot, ProjectTitle: string;
begin
  if not Assigned(FController.Project) then
  begin
    MessageLabel.Caption := ExportFlowNoProject;
    Exit;
  end;
  ProjectRoot := FController.Project.Root;
  ProjectTitle := Trim(FController.Project.Title);
  if (ProjectRoot = '') or (ProjectTitle = '') then
  begin
    MessageLabel.Caption := ExportFlowNoProject;
    Exit;
  end;
  FTargetDir := IncludeTrailingPathDelimiter(ExtractFilePath(
    ExcludeTrailingPathDelimiter(ProjectRoot))) + 'export-target';
  DropPlan;
  FPlan := FController.BuildExportPlan(ProjectRoot, ProjectTitle, '',
    FTargetDir, Error);
  if FPlan = nil then
  begin
    MessageLabel.Caption := Format(ExportFlowNoPlanFormat, [Error]);
    Exit;
  end;
  FPlanView.Render(FPlan);
  MessageLabel.Caption := Format(ExportFlowReadyFormat,
    [FPlan.FileCount, FTargetDir]);
  ShowStep(ExportFlowStepExport);
end;

procedure TTyExportFlowFrame.CommitNow;
var
  Error, StagingDir, ProjectRoot: string;
begin
  if (FPlan = nil) or FFinished or not Assigned(FController.Project) then
    Exit;
  ProjectRoot := FController.Project.Root;
  StagingDir := IncludeTrailingPathDelimiter(ExtractFilePath(
    ExcludeTrailingPathDelimiter(ProjectRoot))) + 'export-staging';
  if FController.CommitExportPlan(FPlan, StagingDir, FTargetDir, Error) then
  begin
    FFinished := True;
    ShowStep(FStep);
  end
  else
    MessageLabel.Caption := Error;
end;

procedure TTyExportFlowFrame.HandleNextClick(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  if FStep = ExportFlowStepReview then
    Preview
  else
    CommitNow;
end;

procedure TTyExportFlowFrame.HandleBackClick(Sender: TObject);
begin
  if FStep = ExportFlowStepExport then
  begin
    DropPlan;
    FPlanSurfaceRef.Clear;
    MessageLabel.Caption := '';
    ShowStep(ExportFlowStepReview);
  end;
end;

function TTyExportFlowFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
