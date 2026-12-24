unit tyfpcode.ui.newitemflow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Steps, tyControls.Panel,
  tyControls.Button, tyControls.Edit, tyControls.TyLabel, tyControls.ScrollBox,
  tyControls.ListGroupPanel, tyControls.TreeView,
  tyControls.AdvancedComboBox,
  tyControls.Dialogs.SelectPath, tyfpcode.app.controller,
  tyfpcode.core.treesurface, tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.ui.treesurface, tyfpcode.ui.creationplanview, tyControls.Frame;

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

  TTyNewItemFlowFrame = class(TTyFrame)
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
    FFolderTyped: Boolean;
    FItemFolder: string;
    FProjectsFolder: string;
    FProposedInputs: string;
    FSeenRevision: Integer;
    FSettingFolder: Boolean;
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
    function InputsText: string;
    function InputValue(AIndex: Integer): string;
    procedure DropPlan;
    procedure EnterDetails;
    procedure EnterPreview;
    procedure CreateNow;
    function FreeName(const AName: string): string;
    procedure HandleFolderChange(Sender: TObject);
    procedure HandleNameChange(Sender: TObject);
    procedure ProposeFolder;
    procedure PutFolder(const AFolder: string);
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
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AController: TAppController;
      const AStagingRoot, ADefaultFolder: string);
    procedure Reset(const ADefaultFolder: string);
    procedure Follow(const AFolder: string);
    procedure ChooseTemplate(const ATemplateId: string);
    function CreateAtOnce(const ATemplateId: string): Boolean;
    function InputChoice(const AName: string): TTyAdvancedComboBox;
    function InputEdit(const AName: string): TTyEdit;
    function InputCount: Integer;
    property ChosenId: string read FChosenId;
    property Finished: Boolean read FFinished;
    property ProjectsFolder: string read FProjectsFolder
      write FProjectsFolder;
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
  TargetFolderEdit.OnChange := @HandleFolderChange;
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
  if Trim(TargetFolderEdit.Text) <> '' then
    Exit;
  FItemFolder := ADefaultFolder;
  PutFolder(ADefaultFolder);
end;

procedure TTyNewItemFlowFrame.PutFolder(const AFolder: string);
begin
  FSettingFolder := True;
  try
    TargetFolderEdit.Text := AFolder;
  finally
    FSettingFolder := False;
  end;
end;

procedure TTyNewItemFlowFrame.HandleFolderChange(Sender: TObject);
begin
  if not FSettingFolder then
    FFolderTyped := True;
end;

procedure TTyNewItemFlowFrame.HandleNameChange(Sender: TObject);
begin
  ProposeFolder;
end;

function TTyNewItemFlowFrame.FreeName(const AName: string): string;
var
  Number: Integer;
begin
  Result := AName;
  Number := 2;
  while (FProjectsFolder <> '') and DirectoryExists(
    IncludeTrailingPathDelimiter(FProjectsFolder) + Result) do
  begin
    Result := AName + IntToStr(Number);
    Inc(Number);
  end;
end;

procedure TTyNewItemFlowFrame.ProposeFolder;
var
  Manifest: TTyTemplateManifest;
begin
  if FFolderTyped or not Assigned(FController) then
    Exit;
  Manifest := FController.TemplateCatalog.FindById(FChosenId);
  if Assigned(Manifest) and (Manifest.AssetKind = takProject) and
    (FProjectsFolder <> '') and (FInputEdits.Count > 0) then
    PutFolder(IncludeTrailingPathDelimiter(FProjectsFolder) +
      Trim(InputValue(0)))
  else
    PutFolder(FItemFolder);
end;

procedure TTyNewItemFlowFrame.Reset(const ADefaultFolder: string);
begin
  DropPlan;
  ClearInputs;
  FBuiltFor := '';
  FChosenId := '';
  FFinished := False;
  FBlocked := False;
  FFolderTyped := False;
  FItemFolder := ADefaultFolder;
  FSeenRevision := FController.ProjectRevision;
  PutFolder(ADefaultFolder);
  DetailsMessageLabel.Caption := '';
  PreviewStatusLabel.Caption := '';
  DescriptionLabel.Caption := '';
  TemplateMessageLabel.Caption := '';
  LoadTemplates;
  ShowStep(NewItemStepTemplate);
end;

procedure TTyNewItemFlowFrame.Follow(const AFolder: string);
var
  AsProposed, Moved: Boolean;
begin
  if FFinished or not Assigned(FController) then
    Exit;
  Moved := AFolder <> FItemFolder;
  if not Moved and (FSeenRevision = FController.ProjectRevision) then
    Exit;
  FItemFolder := AFolder;
  FSeenRevision := FController.ProjectRevision;
  if FStep = NewItemStepPreview then
  begin
    if not Moved or FFolderTyped then
      Exit;
    DropPlan;
    ShowStep(NewItemStepDetails);
  end;
  AsProposed := InputsText = FProposedInputs;
  ProposeFolder;
  LoadTemplates;
  if FChosenId <> '' then
    ChooseTemplate(FChosenId);
  if not AsProposed then
    Exit;
  FBuiltFor := '';
  if (FStep = NewItemStepDetails) and (FChosenId <> '') then
    EnterDetails;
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
  FController.SuggestNames(Trim(TargetFolderEdit.Text));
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
  Choice: TTyAdvancedComboBox;
  Edit: TTyEdit;
  Index, Row: Integer;
  Input: TControl;
  Parameter: TTyTemplateParameter;
  Prompt: TTyLabel;

  procedure AddChoices;
  var
    Cut, Place: Integer;
  begin
    for Place := 0 to High(Parameter.Choices) do
    begin
      Cut := LastDelimiter('.', Parameter.Choices[Place]);
      Choice.AddItem(Copy(Parameter.Choices[Place], Cut + 1, MaxInt),
        Copy(Parameter.Choices[Place], 1, Cut - 1), -1);
      if Parameter.Choices[Place] = Parameter.DefaultValue then
        Choice.ItemIndex := Place;
    end;
  end;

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
    if Parameter.InputKind = tikChoice then
    begin
      Choice := TTyAdvancedComboBox.Create(Self);
      Choice.Parent := InputsBox;
      AddChoices;
      Input := Choice;
    end
    else
    begin
      Edit := TTyEdit.Create(Self);
      Edit.Parent := InputsBox;
      Edit.Text := Parameter.DefaultValue;
      if (Row = 0) and (AManifest.AssetKind = takProject) then
      begin
        Edit.Text := FreeName(Parameter.DefaultValue);
        Edit.OnChange := @HandleNameChange;
      end;
      Input := Edit;
    end;
    Input.SetBounds(164, 8 + Row * RowHeight, 260, 28);
    Input.Anchors := [akLeft, akTop, akRight];
    FInputControls.Add(Prompt);
    FInputControls.Add(Input);
    FInputEdits.AddObject(Parameter.Name, Input);
    Inc(Row);
  end;
  FBuiltFor := AManifest.TemplateId;
  FProposedInputs := InputsText;
end;

function TTyNewItemFlowFrame.InputEdit(const AName: string): TTyEdit;
var
  Slot: Integer;
begin
  Slot := FInputEdits.IndexOf(AName);
  if (Slot < 0) or not (FInputEdits.Objects[Slot] is TTyEdit) then
    Exit(nil);
  Result := TTyEdit(FInputEdits.Objects[Slot]);
end;

function TTyNewItemFlowFrame.InputChoice(
  const AName: string): TTyAdvancedComboBox;
var
  Slot: Integer;
begin
  Slot := FInputEdits.IndexOf(AName);
  if (Slot < 0) or
    not (FInputEdits.Objects[Slot] is TTyAdvancedComboBox) then
    Exit(nil);
  Result := TTyAdvancedComboBox(FInputEdits.Objects[Slot]);
end;

function TTyNewItemFlowFrame.InputValue(AIndex: Integer): string;
var
  Choice: TTyAdvancedComboBox;
begin
  if FInputEdits.Objects[AIndex] is TTyEdit then
    Exit(TTyEdit(FInputEdits.Objects[AIndex]).Text);
  Choice := TTyAdvancedComboBox(FInputEdits.Objects[AIndex]);
  if Choice.ItemIndex < 0 then
    Exit('');
  Result := Choice.SubtitleOf(Choice.ItemIndex) + '.' +
    Choice.TitleOf(Choice.ItemIndex);
end;

function TTyNewItemFlowFrame.InputsText: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to FInputEdits.Count - 1 do
    Result := Result + InputValue(Index) + #10;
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
    FController.SuggestNames(Trim(TargetFolderEdit.Text));
  if FBuiltFor <> FChosenId then
    BuildInputs(Manifest);
  ProposeFolder;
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
      InputValue(Index), Error) then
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

function TTyNewItemFlowFrame.CreateAtOnce(
  const ATemplateId: string): Boolean;
begin
  ChooseTemplate(ATemplateId);
  if FChosenId = ATemplateId then
    EnterDetails;
  if FStep = NewItemStepDetails then
    EnterPreview;
  if FStep = NewItemStepPreview then
    CreateNow;
  Result := FFinished;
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

initialization
  BrowseNewItemFolder := @ChooseFolderWithTyControls;

end.
