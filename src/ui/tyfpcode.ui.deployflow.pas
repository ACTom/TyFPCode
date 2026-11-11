unit tyfpcode.ui.deployflow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Steps, tyControls.Panel,
  tyControls.Button, tyControls.Edit, tyControls.TyLabel,
  tyControls.TreeView, tyControls.Empty, tyControls.Alert,
  tyControls.GearActivityIndicator, tyControls.Dialogs.SelectPath,
  tyfpcode.app.controller, tyfpcode.core.treesurface, tyfpcode.run.deploy,
  tyfpcode.ui.treesurface, tyfpcode.ui.newitemflow,
  tyControls.Types, tyControls.Base;

const
  DeployFlowTabId = 'deploy';
  DeployFlowStepTarget = 0;
  DeployFlowStepReview = 1;
  DeployFlowStepDeploy = 2;
  DeployFlowProjectIcon = 'package';
  DeployFlowOutputIcon = 'file';
  DeployFlowOutputsIcon = 'files';

resourcestring
  DeployFlowTabTitle = 'Deploy';
  DeployFlowNextCaption = 'Next';
  DeployFlowDeployCaption = 'Deploy';
  DeployFlowDoneCaption = 'Done';
  DeployFlowBrowseTitle = 'Choose the deploy destination';
  DeployFlowNeedName = 'Name the deploy target.';
  DeployFlowNeedDestination = 'Choose the destination folder.';
  DeployFlowPrimaryOutputFormat = 'Primary output: %s';
  DeployFlowOutputsNode = 'Outputs';
  DeployFlowDestinationFormat = 'Destination: %s';
  DeployFlowDeployingFormat = 'Deploying to %s...';
  DeployFlowSucceededTitle = 'The deploy finished.';
  DeployFlowSucceededFormat = 'Deployed to %s.';
  DeployFlowNotedTitle = 'The deploy finished, with a note.';
  DeployFlowFailedTitle = 'The deploy failed.';

type
  TTyDeployFlowFrame = class(TFrame, ITyThemedBackground)
    FlowSteps: TTySteps;
    FooterPanel: TTyPanel;
    NextButton: TTyButton;
    BackButton: TTyButton;
    MessageLabel: TTyLabel;
    PagesPanel: TTyPanel;
    TargetPage: TTyPanel;
    TargetNamePanel: TTyPanel;
    TargetNameLabel: TTyLabel;
    TargetNameEdit: TTyEdit;
    DestinationPanel: TTyPanel;
    DestinationLabel: TTyLabel;
    BrowseButton: TTyButton;
    DestinationEdit: TTyEdit;
    ReviewPage: TTyPanel;
    ReviewDestinationLabel: TTyLabel;
    ReviewEmpty: TTyEmpty;
    ReviewTree: TTyTreeView;
    DeployPage: TTyPanel;
    DeployStatusPanel: TTyPanel;
    DeployGear: TTyGearActivityIndicator;
    DeployStatusLabel: TTyLabel;
    OutcomeAlert: TTyAlert;
  private
    FArtifact: TTyArtifact;
    FController: TAppController;
    FFinished: Boolean;
    FHasBuild: Boolean;
    FStep: Integer;
    FTreeSurface: TTyTreeViewSurface;
    FTreeSurfaceRef: ITyTreeSurface;
    FWaiting: Boolean;
    procedure EnterReview;
    procedure HandleBackClick(Sender: TObject);
    procedure HandleBrowseClick(Sender: TObject);
    procedure HandleNextClick(Sender: TObject);
    procedure RenderArtifact;
    procedure BeginWaiting;
    procedure ShowFailure(const AReason: string);
    procedure ShowOutcome;
    procedure ShowStep(AStep: Integer);
    procedure StartDeploy;
    procedure UpdateButtons;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AController: TAppController);
    procedure Reset;
    procedure Refresh;
    property Finished: Boolean read FFinished;
    property Step: Integer read FStep;
    property Waiting: Boolean read FWaiting;
  end;

var
  BrowseDeployFolder: TTyBrowseFolderFunc;

implementation

{$R *.lfm}

function ChooseDeployFolderWithTyControls(const ATitle, AStart: string;
  out AFolder: string): Boolean;
begin
  AFolder := AStart;
  Result := TySelectDirectory(ATitle, '', AFolder);
end;

constructor TTyDeployFlowFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTreeSurface := TTyTreeViewSurface.Create(ReviewTree);
  FTreeSurfaceRef := FTreeSurface;
  NextButton.OnClick := @HandleNextClick;
  BackButton.OnClick := @HandleBackClick;
  BrowseButton.OnClick := @HandleBrowseClick;
  ShowStep(DeployFlowStepTarget);
end;

destructor TTyDeployFlowFrame.Destroy;
begin
  FTreeSurface.Detach;
  FTreeSurface := nil;
  FTreeSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyDeployFlowFrame.Bind(AController: TAppController);
begin
  FController := AController;
end;

procedure TTyDeployFlowFrame.Reset;
begin
  FFinished := False;
  FWaiting := False;
  FHasBuild := False;
  FArtifact := Default(TTyArtifact);
  MessageLabel.Caption := '';
  DeployGear.Active := False;
  DeployStatusLabel.Caption := '';
  OutcomeAlert.Visible := False;
  FTreeSurfaceRef.Clear;
  TargetNameEdit.Text := LocalDeployProviderName;
  DestinationEdit.Text := '';
  if Assigned(FController) then
  begin
    if FController.DeployTarget.Name <> '' then
      TargetNameEdit.Text := FController.DeployTarget.Name;
    DestinationEdit.Text := FController.DeployTarget.DestinationDirectory;
  end;
  if Assigned(FController) and FController.DeployRunning then
  begin
    ShowStep(DeployFlowStepDeploy);
    BeginWaiting;
    Exit;
  end;
  ShowStep(DeployFlowStepTarget);
end;

procedure TTyDeployFlowFrame.ShowStep(AStep: Integer);
begin
  FStep := AStep;
  FlowSteps.StepIndex := AStep;
  TargetPage.Visible := AStep = DeployFlowStepTarget;
  ReviewPage.Visible := AStep = DeployFlowStepReview;
  DeployPage.Visible := AStep = DeployFlowStepDeploy;
  UpdateButtons;
end;

procedure TTyDeployFlowFrame.UpdateButtons;
begin
  case FStep of
    DeployFlowStepReview:
      NextButton.Caption := DeployFlowDeployCaption;
    DeployFlowStepDeploy:
      NextButton.Caption := DeployFlowDoneCaption;
  else
    NextButton.Caption := DeployFlowNextCaption;
  end;
  BackButton.Enabled := (FStep > DeployFlowStepTarget) and not FWaiting and
    not FFinished;
  case FStep of
    DeployFlowStepReview:
      NextButton.Enabled := FHasBuild and not FFinished;
    DeployFlowStepDeploy:
      NextButton.Enabled := not FWaiting and not FFinished;
  else
    NextButton.Enabled := not FFinished;
  end;
end;

procedure TTyDeployFlowFrame.RenderArtifact;
var
  Index, Outputs, Project: Integer;
begin
  FTreeSurfaceRef.BeginUpdate;
  try
    FTreeSurfaceRef.Clear;
    Project := FTreeSurfaceRef.AddNode(TyNoTreeNode,
      ExtractFileName(FArtifact.ProjectPath), DeployFlowProjectIcon, True);
    FTreeSurfaceRef.AddNode(Project, Format(DeployFlowPrimaryOutputFormat,
      [FArtifact.PrimaryOutput]), DeployFlowOutputIcon, False);
    Outputs := FTreeSurfaceRef.AddNode(Project, DeployFlowOutputsNode,
      DeployFlowOutputsIcon, True);
    for Index := 0 to High(FArtifact.OutputPaths) do
      FTreeSurfaceRef.AddNode(Outputs, FArtifact.OutputPaths[Index],
        DeployFlowOutputIcon, False);
  finally
    FTreeSurfaceRef.EndUpdate;
  end;
end;

procedure TTyDeployFlowFrame.EnterReview;
var
  Destination, Reason, Resolved: string;
  Target: TTyDeployTarget;
begin
  Destination := Trim(DestinationEdit.Text);
  FHasBuild := FController.StartupArtifact(FArtifact, Reason);
  if FHasBuild then
  begin
    if FController.CheckDeployDestination(FArtifact, Destination, Resolved,
      Reason) then
      Destination := Resolved
    else
    begin
      FHasBuild := False;
      Destination := '';
    end;
  end;
  Target := Default(TTyDeployTarget);
  Target.Name := Trim(TargetNameEdit.Text);
  Target.DestinationDirectory := Destination;
  FController.SetDeployTarget(Target);
  ReviewDestinationLabel.Caption := Format(DeployFlowDestinationFormat,
    [Destination]);
  if not FHasBuild then
    ReviewEmpty.Description := Reason;
  ReviewEmpty.Visible := not FHasBuild;
  ReviewTree.Visible := FHasBuild;
  if FHasBuild then
    RenderArtifact
  else
    FTreeSurfaceRef.Clear;
  ShowStep(DeployFlowStepReview);
end;

procedure TTyDeployFlowFrame.StartDeploy;
var
  Error: string;
  Operation: TTyDeployOperation;
begin
  OutcomeAlert.Visible := False;
  DeployStatusLabel.Caption := '';
  ShowStep(DeployFlowStepDeploy);
  if not FController.DeployArtifact(FArtifact, Operation, Error) then
  begin
    ShowFailure(Error);
    Exit;
  end;
  if FController.DeployRunning then
  begin
    BeginWaiting;
    Exit;
  end;
  ShowOutcome;
end;

procedure TTyDeployFlowFrame.BeginWaiting;
begin
  FWaiting := True;
  DeployGear.Active := True;
  DeployStatusLabel.Caption := Format(DeployFlowDeployingFormat,
    [FController.DeployTarget.Name]);
  UpdateButtons;
end;

procedure TTyDeployFlowFrame.ShowOutcome;
begin
  FWaiting := False;
  DeployGear.Active := False;
  DeployStatusLabel.Caption := '';
  if FController.LastDeploySucceeded then
  begin
    if FController.LastDeployError <> '' then
    begin
      OutcomeAlert.AlertType := atWarning;
      OutcomeAlert.Message := DeployFlowNotedTitle;
      OutcomeAlert.Description := FController.LastDeployError;
    end
    else
    begin
      OutcomeAlert.AlertType := atSuccess;
      OutcomeAlert.Message := DeployFlowSucceededTitle;
      OutcomeAlert.Description := Format(DeployFlowSucceededFormat,
        [FController.LastDeployOperation.DeployedLocation]);
    end;
  end
  else
  begin
    ShowFailure(FController.LastDeployError);
    Exit;
  end;
  OutcomeAlert.Visible := True;
  UpdateButtons;
end;

procedure TTyDeployFlowFrame.ShowFailure(const AReason: string);
begin
  FWaiting := False;
  DeployGear.Active := False;
  DeployStatusLabel.Caption := '';
  OutcomeAlert.AlertType := atError;
  OutcomeAlert.Message := DeployFlowFailedTitle;
  OutcomeAlert.Description := AReason;
  OutcomeAlert.Visible := True;
  UpdateButtons;
end;

procedure TTyDeployFlowFrame.Refresh;
begin
  if not FWaiting or not Assigned(FController) then
    Exit;
  if FController.DeployRunning then
    Exit;
  ShowOutcome;
end;

procedure TTyDeployFlowFrame.HandleNextClick(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  MessageLabel.Caption := '';
  case FStep of
    DeployFlowStepTarget:
      begin
        if Trim(TargetNameEdit.Text) = '' then
          MessageLabel.Caption := DeployFlowNeedName
        else if Trim(DestinationEdit.Text) = '' then
          MessageLabel.Caption := DeployFlowNeedDestination
        else
          EnterReview;
      end;
    DeployFlowStepReview:
      if FHasBuild then
        StartDeploy;
    DeployFlowStepDeploy:
      begin
        FFinished := True;
        UpdateButtons;
      end;
  end;
end;

procedure TTyDeployFlowFrame.HandleBackClick(Sender: TObject);
begin
  MessageLabel.Caption := '';
  if FStep = DeployFlowStepDeploy then
    ShowStep(DeployFlowStepReview)
  else if FStep = DeployFlowStepReview then
    ShowStep(DeployFlowStepTarget);
end;

procedure TTyDeployFlowFrame.HandleBrowseClick(Sender: TObject);
var
  Chosen: string;
begin
  if BrowseDeployFolder(DeployFlowBrowseTitle, DestinationEdit.Text,
    Chosen) then
    DestinationEdit.Text := Chosen;
end;

function TTyDeployFlowFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

initialization
  BrowseDeployFolder := @ChooseDeployFolderWithTyControls;

end.
