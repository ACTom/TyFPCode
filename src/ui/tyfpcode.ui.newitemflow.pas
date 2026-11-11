unit tyfpcode.ui.newitemflow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Steps, tyControls.Panel,
  tyControls.Button, tyControls.Edit, tyControls.TyLabel,
  tyControls.ScrollBox, tyControls.ListGroupPanel, tyControls.TreeView,
  tyControls.Dialogs.SelectPath, tyfpcode.app.controller,
  tyfpcode.core.treesurface, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.ui.treesurface, tyfpcode.ui.creationplanview,
  tyControls.Types, tyControls.Base;

const
  NewItemTabId = 'new-item';
  NewItemStepTemplate = 0;
  NewItemStepDetails = 1;
  NewItemStepPreview = 2;

resourcestring
  NewItemTabTitle = 'New Item';
  NewItemNextCaption = 'Next';
  NewItemCreateCaption = 'Create';
  NewItemNoTarget = 'Choose a target folder.';
  NewItemBrowseTitle = 'Choose the target folder';
  NewItemUnavailableSuffix = ' (unavailable)';
  NewItemConflictsFormat =
    '%d conflict(s) in the plan: Create stays disabled.';
  NewItemReadyFormat = '%d file(s) will be written into %s.';
  NewItemNoPlan = 'The plan could not be built: %s';

type
  TTyBrowseFolderFunc = function(const ATitle, AStart: string;
    out AFolder: string): Boolean;

  TTyNewItemFlowFrame = class(TFrame, ITyThemedBackground)
    FlowSteps: TTySteps;
    FooterPanel: TTyPanel;
    NextButton: TTyButton;
    BackButton: TTyButton;
    PagesPanel: TTyPanel;
    TemplatePage: TTyPanel;
    TemplateMessageLabel: TTyLabel;
    TemplateGroups: TTyListGroupPanel;
    DetailsPage: TTyPanel;
    DescriptionLabel: TTyLabel;
    TargetPanel: TTyPanel;
    TargetFolderLabel: TTyLabel;
    BrowseButton: TTyButton;
    TargetFolderEdit: TTyEdit;
    DetailsMessageLabel: TTyLabel;
    InputsBox: TTyScrollBox;
    PreviewPage: TTyPanel;
    PreviewStatusLabel: TTyLabel;
    PreviewTree: TTyTreeView;
  private
    FBlocked: Boolean;
    FBuiltFor: string;
    FChoosing: Boolean;
    FChosenId: string;
    FController: TAppController;
    FFinished: Boolean;
    FGroups: TTyTemplateGroups;
    FInputControls: TList;
    FInputEdits: TStringList;
    FPlan: TTyGenerationPlan;
    FPlanSurface: TTyTreeViewSurface;
    FPlanSurfaceRef: ITyTreeSurface;
    FPlanView: TTyCreationPlanView;
    FStagingRoot: string;
    FStep: Integer;
    procedure BuildInputs(AManifest: TTyTemplateManifest);
    procedure ClearInputs;
    procedure DropPlan;
    procedure EnterDetails;
    procedure EnterPreview;
    procedure CreateNow;
    procedure HandleBackClick(Sender: TObject);
    procedure HandleBrowseClick(Sender: TObject);
    procedure HandleItemClick(Sender: TObject; AGroupIndex,
      AItemIndex: Integer);
    procedure HandleNextClick(Sender: TObject);
    procedure LoadTemplates;
    procedure ShowChoice(const ATemplateId: string);
    procedure ShowStep(AStep: Integer);
    procedure UpdateButtons;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AController: TAppController;
      const AStagingRoot, ADefaultFolder: string);
    procedure Reset(const ADefaultFolder: string);
    procedure ChooseTemplate(const ATemplateId: string);
    function InputEdit(const AName: string): TTyEdit;
    function InputCount: Integer;
    property ChosenId: string read FChosenId;
    property Finished: Boolean read FFinished;
    property StagingRoot: string read FStagingRoot;
    property Step: Integer read FStep;
  end;

var
  BrowseNewItemFolder: TTyBrowseFolderFunc;

implementation

{$R *.lfm}

function ChooseFolderWithTyControls(const ATitle, AStart: string;
  out AFolder: string): Boolean;
begin
  AFolder := AStart;
  Result := TySelectDirectory(ATitle, '', AFolder);
end;

constructor TTyNewItemFlowFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FInputControls := TList.Create;
  FInputEdits := TStringList.Create;
  FInputEdits.CaseSensitive := True;
  FPlanSurface := TTyTreeViewSurface.Create(PreviewTree);
  FPlanSurfaceRef := FPlanSurface;
  FPlanView := TTyCreationPlanView.Create(FPlanSurfaceRef);
  TemplateGroups.OnItemClick := @HandleItemClick;
  NextButton.OnClick := @HandleNextClick;
  BackButton.OnClick := @HandleBackClick;
  BrowseButton.OnClick := @HandleBrowseClick;
  ShowStep(NewItemStepTemplate);
end;

destructor TTyNewItemFlowFrame.Destroy;
begin
  DropPlan;
  FPlanView.Free;
  FPlanView := nil;
  FPlanSurface.Detach;
  FPlanSurface := nil;
  FPlanSurfaceRef := nil;
  FInputEdits.Free;
  FInputEdits := nil;
  FInputControls.Free;
  FInputControls := nil;
  inherited Destroy;
end;

procedure TTyNewItemFlowFrame.Bind(AController: TAppController;
  const AStagingRoot, ADefaultFolder: string);
begin
  FController := AController;
  FStagingRoot := AStagingRoot;
  if Trim(TargetFolderEdit.Text) = '' then
    TargetFolderEdit.Text := ADefaultFolder;
end;

procedure TTyNewItemFlowFrame.Reset(const ADefaultFolder: string);
begin
  DropPlan;
  ClearInputs;
  FBuiltFor := '';
  FChosenId := '';
  FFinished := False;
  FBlocked := False;
  TargetFolderEdit.Text := ADefaultFolder;
  DetailsMessageLabel.Caption := '';
  PreviewStatusLabel.Caption := '';
  DescriptionLabel.Caption := '';
  TemplateMessageLabel.Caption := '';
  LoadTemplates;
  ShowStep(NewItemStepTemplate);
end;

procedure TTyNewItemFlowFrame.LoadTemplates;
var
  Group, Item: Integer;
  ItemCaption: string;
  Slot: Integer;
begin
  TemplateGroups.Clear;
  FGroups := nil;
  if not Assigned(FController) then
    Exit;
  FGroups := GroupTemplatesByCategory(FController.TemplateCatalog);
  for Group := 0 to High(FGroups) do
  begin
    Slot := TemplateGroups.AddGroup(FGroups[Group].Caption);
    for Item := 0 to High(FGroups[Group].Templates) do
    begin
      ItemCaption := FGroups[Group].Templates[Item].DisplayName;
      if not FGroups[Group].Templates[Item].IsAvailable then
        ItemCaption := ItemCaption + NewItemUnavailableSuffix;
      TemplateGroups.AddItem(Slot, ItemCaption);
    end;
    TemplateGroups.Expanded[Slot] := True;
  end;
end;

procedure TTyNewItemFlowFrame.ChooseTemplate(const ATemplateId: string);
var
  Error: string;
  Group, Item: Integer;
begin
  if not Assigned(FController) then
    Exit;
  if (FChosenId <> ATemplateId) and (FStep <> NewItemStepTemplate) then
  begin
    DropPlan;
    ShowStep(NewItemStepTemplate);
  end;
  if FController.SelectTemplate(ATemplateId, Error) then
    FChosenId := ATemplateId
  else
    FChosenId := '';
  ShowChoice(ATemplateId);
  FChoosing := True;
  try
    for Group := 0 to High(FGroups) do
      for Item := 0 to High(FGroups[Group].Templates) do
        if FGroups[Group].Templates[Item].TemplateId = ATemplateId then
          TemplateGroups.SelectItem(Group, Item);
  finally
    FChoosing := False;
  end;
  UpdateButtons;
end;

procedure TTyNewItemFlowFrame.HandleItemClick(Sender: TObject; AGroupIndex,
  AItemIndex: Integer);
var
  Error: string;
begin
  if FChoosing then
    Exit;
  if (AGroupIndex < 0) or (AGroupIndex > High(FGroups)) then
    Exit;
  if (AItemIndex < 0) or (AItemIndex > High(FGroups[AGroupIndex].Templates))
  then
    Exit;
  if Assigned(FController) and FController.SelectTemplate(
    FGroups[AGroupIndex].Templates[AItemIndex].TemplateId, Error) then
    FChosenId := FGroups[AGroupIndex].Templates[AItemIndex].TemplateId
  else
    FChosenId := '';
  ShowChoice(FGroups[AGroupIndex].Templates[AItemIndex].TemplateId);
  UpdateButtons;
end;

procedure TTyNewItemFlowFrame.ShowChoice(const ATemplateId: string);
var
  Manifest: TTyTemplateManifest;
begin
  TemplateMessageLabel.Caption := '';
  if not Assigned(FController) then
    Exit;
  Manifest := FController.TemplateCatalog.FindById(ATemplateId);
  if (Manifest <> nil) and not Manifest.IsAvailable then
    TemplateMessageLabel.Caption := Manifest.UnavailableReason;
end;

procedure TTyNewItemFlowFrame.ClearInputs;
var
  Index: Integer;
begin
  for Index := FInputControls.Count - 1 downto 0 do
    TControl(FInputControls[Index]).Free;
  FInputControls.Clear;
  FInputEdits.Clear;
end;

procedure TTyNewItemFlowFrame.BuildInputs(AManifest: TTyTemplateManifest);
const
  RowHeight = 36;
var
  Edit: TTyEdit;
  Index, Row: Integer;
  Parameter: TTyTemplateParameter;
  Prompt: TTyLabel;
begin
  ClearInputs;
  Row := 0;
  for Index := 0 to AManifest.ParameterCount - 1 do
  begin
    Parameter := AManifest.Parameters[Index];
    if not Parameter.Visible then
      Continue;
    Prompt := TTyLabel.Create(Self);
    Prompt.Parent := InputsBox;
    if Parameter.DisplayName <> '' then
      Prompt.Caption := Parameter.DisplayName
    else
      Prompt.Caption := Parameter.Name;
    Prompt.SetBounds(8, 8 + Row * RowHeight, 150, 28);
    Edit := TTyEdit.Create(Self);
    Edit.Parent := InputsBox;
    Edit.Text := Parameter.DefaultValue;
    Edit.SetBounds(164, 8 + Row * RowHeight, 260, 28);
    Edit.Anchors := [akLeft, akTop, akRight];
    FInputControls.Add(Prompt);
    FInputControls.Add(Edit);
    FInputEdits.AddObject(Parameter.Name, Edit);
    Inc(Row);
  end;
  FBuiltFor := AManifest.TemplateId;
end;

function TTyNewItemFlowFrame.InputEdit(const AName: string): TTyEdit;
var
  Slot: Integer;
begin
  Slot := FInputEdits.IndexOf(AName);
  if Slot < 0 then
    Exit(nil);
  Result := TTyEdit(FInputEdits.Objects[Slot]);
end;

function TTyNewItemFlowFrame.InputCount: Integer;
begin
  Result := FInputEdits.Count;
end;

procedure TTyNewItemFlowFrame.DropPlan;
begin
  FreeAndNil(FPlan);
  FBlocked := False;
end;

procedure TTyNewItemFlowFrame.ShowStep(AStep: Integer);
begin
  FStep := AStep;
  FlowSteps.StepIndex := AStep;
  TemplatePage.Visible := AStep = NewItemStepTemplate;
  DetailsPage.Visible := AStep = NewItemStepDetails;
  PreviewPage.Visible := AStep = NewItemStepPreview;
  if AStep = NewItemStepPreview then
    NextButton.Caption := NewItemCreateCaption
  else
    NextButton.Caption := NewItemNextCaption;
  UpdateButtons;
end;

procedure TTyNewItemFlowFrame.UpdateButtons;
begin
  BackButton.Enabled := (FStep > NewItemStepTemplate) and not FFinished;
  case FStep of
    NewItemStepTemplate:
      NextButton.Enabled := (FChosenId <> '') and not FFinished;
    NewItemStepDetails:
      NextButton.Enabled := not FFinished;
  else
    NextButton.Enabled := not FBlocked and not FFinished;
  end;
end;

procedure TTyNewItemFlowFrame.EnterDetails;
var
  Manifest: TTyTemplateManifest;
begin
  Manifest := FController.TemplateCatalog.FindById(FChosenId);
  if Manifest = nil then
    Exit;
  if FBuiltFor <> FChosenId then
    BuildInputs(Manifest);
  DescriptionLabel.Caption := Manifest.Description;
  DetailsMessageLabel.Caption := '';
  ShowStep(NewItemStepDetails);
end;

procedure TTyNewItemFlowFrame.EnterPreview;
var
  Error: string;
  Index: Integer;
  Target: string;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  Target := Trim(TargetFolderEdit.Text);
  if Target = '' then
  begin
    DetailsMessageLabel.Caption := NewItemNoTarget;
    Exit;
  end;
  for Index := 0 to FInputEdits.Count - 1 do
    if not FController.SetTemplateInput(FInputEdits[Index],
      TTyEdit(FInputEdits.Objects[Index]).Text, Error) then
    begin
      DetailsMessageLabel.Caption := Error;
      Exit;
    end;
  DropPlan;
  FPlan := FController.BuildCreationPlan(Error);
  if FPlan = nil then
  begin
    DetailsMessageLabel.Caption := Format(NewItemNoPlan, [Error]);
    Exit;
  end;
  Validator := TTyPlanValidator.Create;
  try
    Validation := Validator.Validate(FPlan, Target);
  finally
    Validator.Free;
  end;
  FBlocked := (FPlan.ConflictCount > 0) or not Validation.IsValid;
  FPlanView.Render(FPlan, Validation.Violations);
  if FBlocked then
    PreviewStatusLabel.Caption := Format(NewItemConflictsFormat,
      [FPlan.ConflictCount + Length(Validation.Violations)])
  else
    PreviewStatusLabel.Caption := Format(NewItemReadyFormat,
      [FPlan.FileCount, Target]);
  DetailsMessageLabel.Caption := '';
  ShowStep(NewItemStepPreview);
end;

procedure TTyNewItemFlowFrame.CreateNow;
var
  Done: Boolean;
  Error, Staging: string;
  Stager: TTyPlanStager;
begin
  if (FPlan = nil) or FBlocked or FFinished then
    Exit;
  Staging := IncludeTrailingPathDelimiter(FStagingRoot) + 'new-item-' +
    IntToStr(GetTickCount64);
  Done := False;
  Error := '';
  Stager := TTyPlanStager.Create;
  try
    try
      Done := FController.CommitCreationPlan(FPlan, Staging,
        Trim(TargetFolderEdit.Text), Error);
    finally
      Stager.DiscardStaging(Staging);
      RemoveDir(ExcludeTrailingPathDelimiter(FStagingRoot));
    end;
  finally
    Stager.Free;
  end;
  if Done then
  begin
    FFinished := True;
    UpdateButtons;
  end
  else
    PreviewStatusLabel.Caption := Error;
end;

procedure TTyNewItemFlowFrame.HandleNextClick(Sender: TObject);
begin
  if not Assigned(FController) then
    Exit;
  case FStep of
    NewItemStepTemplate:
      if FChosenId <> '' then
        EnterDetails;
    NewItemStepDetails:
      EnterPreview;
  else
    CreateNow;
  end;
end;

procedure TTyNewItemFlowFrame.HandleBackClick(Sender: TObject);
begin
  if FStep = NewItemStepPreview then
  begin
    DropPlan;
    ShowStep(NewItemStepDetails);
  end
  else if FStep = NewItemStepDetails then
    ShowStep(NewItemStepTemplate);
end;

procedure TTyNewItemFlowFrame.HandleBrowseClick(Sender: TObject);
var
  Chosen: string;
begin
  if BrowseNewItemFolder(NewItemBrowseTitle, TargetFolderEdit.Text,
    Chosen) then
    TargetFolderEdit.Text := Chosen;
end;

function TTyNewItemFlowFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

initialization
  BrowseNewItemFolder := @ChooseFolderWithTyControls;

end.
