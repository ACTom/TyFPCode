unit tyfpcode.ui.problemsframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, tyControls.TreeView,
  tyControls.Edit, tyControls.Panel, tyControls.GlyphButtons,
  tyControls.CheckBox, tyControls.Popover, tyControls.Icons.Lucide,
  tyControls.Menu, Menus,
  tyfpcode.build.diagnostics, tyfpcode.core.treesurface,
  tyfpcode.ui.treesurface, tyfpcode.ui.problemsview, tyControls.Frame;

const
  ProblemsProducerFpc = 'FPC';
  ProblemsLifecycleBuild = 'Build';

type
  TTyProblemsFrame = class(TTyFrame)
    FilterBar: TTyPanel;
    FilterButton: TTySpeedButton;
    FilterEdit: TTyEdit;
    FilterOptions: TTyPanel;
    ErrorsCheck: TTyCheckBox;
    WarningsCheck: TTyCheckBox;
    NotesCheck: TTyCheckBox;
    ProjectCheck: TTyCheckBox;
    ContextCheck: TTyCheckBox;
    ProducerCheck: TTyCheckBox;
    LifecycleCheck: TTyCheckBox;
    ProblemsTree: TTyTreeView;
    FilterPopover: TTyPopover;
    ProblemsMenu: TTyPopupMenu;
    GoItem: TMenuItem;
    CopyItem: TMenuItem;
    AddUnitItem: TMenuItem;
  private
    FChanging: Integer;
    FOnFilterChange: TNotifyEvent;
    FSurface: TTyVirtualTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTyProblemsView;
    procedure HandleFilterButtonClick(Sender: TObject);
    procedure HandleOptionChange(Sender: TObject);
    procedure FilterChanged;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Filter: TTyProblemsFilter;
    function RowAt(ANode: PTyTreeNode): Integer;
    function SelectedRow: Integer;
    procedure ChooseSeverities(AChoice: Integer);
    procedure ChooseOption(ACheck: TTyCheckBox; AChecked: Boolean);
    property Surface: TTyVirtualTreeSurface read FSurface;
    property View: TTyProblemsView read FView;
    property OnFilterChange: TNotifyEvent read FOnFilterChange
      write FOnFilterChange;
  end;

implementation

{$R *.lfm}

constructor TTyProblemsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FilterButton.IconFont := TyLucideFont;
  FilterButton.OnClick := @HandleFilterButtonClick;
  FilterEdit.OnChange := @HandleOptionChange;
  ErrorsCheck.OnChange := @HandleOptionChange;
  WarningsCheck.OnChange := @HandleOptionChange;
  NotesCheck.OnChange := @HandleOptionChange;
  ProjectCheck.OnChange := @HandleOptionChange;
  ContextCheck.OnChange := @HandleOptionChange;
  ProducerCheck.OnChange := @HandleOptionChange;
  LifecycleCheck.OnChange := @HandleOptionChange;
  FSurface := TTyVirtualTreeSurface.Create(ProblemsTree);
  FSurfaceRef := FSurface;
  FView := TTyProblemsView.Create(FSurfaceRef);
end;

destructor TTyProblemsFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTyProblemsFrame.Filter: TTyProblemsFilter;
begin
  Result := Default(TTyProblemsFilter);
  if ErrorsCheck.Checked then
    Result.Severities := Result.Severities + [cdsError, cdsFatal];
  if WarningsCheck.Checked then
    Result.Severities := Result.Severities + [cdsWarning];
  if NotesCheck.Checked then
    Result.Severities := Result.Severities + [cdsHint, cdsNote];
  Result.ProjectOnly := ProjectCheck.Checked;
  Result.BuildContextOnly := ContextCheck.Checked;
  Result.ProducerOnly := ProducerCheck.Checked;
  Result.LifecycleOnly := LifecycleCheck.Checked;
  Result.ProducerName := ProblemsProducerFpc;
  Result.LifecycleName := ProblemsLifecycleBuild;
  Result.Text := FilterEdit.Text;
end;

function TTyProblemsFrame.RowAt(ANode: PTyTreeNode): Integer;
begin
  Result := FView.RowForNode(FSurface.NodeOf(ANode));
end;

function TTyProblemsFrame.SelectedRow: Integer;
begin
  Result := -1;
  if Assigned(ProblemsTree.Selected) then
    Result := RowAt(ProblemsTree.Selected);
end;

procedure TTyProblemsFrame.FilterChanged;
begin
  if (FChanging = 0) and Assigned(FOnFilterChange) then
    FOnFilterChange(Self);
end;

procedure TTyProblemsFrame.HandleOptionChange(Sender: TObject);
begin
  FilterChanged;
end;

procedure TTyProblemsFrame.ChooseSeverities(AChoice: Integer);
begin
  Inc(FChanging);
  try
    ErrorsCheck.Checked := AChoice <> 2;
    WarningsCheck.Checked := AChoice <> 1;
    NotesCheck.Checked := (AChoice <> 1) and (AChoice <> 2);
  finally
    Dec(FChanging);
  end;
  FilterChanged;
end;

procedure TTyProblemsFrame.ChooseOption(ACheck: TTyCheckBox; AChecked: Boolean);
begin
  Inc(FChanging);
  try
    ACheck.Checked := AChecked;
  finally
    Dec(FChanging);
  end;
  FilterChanged;
end;

procedure TTyProblemsFrame.HandleFilterButtonClick(Sender: TObject);
begin
  if FilterPopover.Showing then
    FilterPopover.Hide
  else if FilterButton.IsVisible and FilterButton.HandleAllocated then
    FilterPopover.ShowFor(FilterButton);
end;

end.
