unit tyfpcode.ui.tasksframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Menus, tyControls.ListView,
  tyControls.TreeView, tyControls.Splitter, tyControls.Empty,
  tyControls.Menu, tyControls.DropButtons, tyControls.Panel,
  tyControls.GlyphButtons, tyControls.Icons.Lucide, tyfpcode.core.listsurface,
  tyfpcode.core.treesurface, tyfpcode.ui.listsurface,
  tyfpcode.ui.treesurface, tyfpcode.ui.tasksview,
  tyControls.Types, tyControls.Base;

resourcestring
  TasksEmptyDescription =
    'No tasks are defined. Add .tyfpcode\tasks.json to this folder to ' +
    'define them.';

type
  TTyTaskToolEvent = procedure(const AName: string) of object;

  TTyTasksFrame = class(TFrame, ITyThemedBackground)
    ActionsBar: TTyPanel;
    RunButton: TTySpeedButton;
    StopButton: TTySpeedButton;
    MoreButton: TTyMenuButton;
    TasksList: TTyListView;
    TaskSplitter: TTySplitter;
    TaskDetails: TTyTreeView;
    TasksEmpty: TTyEmpty;
    TaskMenu: TTyPopupMenu;
    RunItem: TMenuItem;
    RerunItem: TMenuItem;
    StopItem: TMenuItem;
    TrustItem: TMenuItem;
    PreviewItem: TMenuItem;
    DefinitionItem: TMenuItem;
    HistoryItem: TMenuItem;
    OutputItem: TMenuItem;
    NavigateItem: TMenuItem;
    GroupItem: TMenuItem;
    MoreMenu: TTyPopupMenu;
    HooksItem: TMenuItem;
    ToolsItem: TMenuItem;
    GroupsItem: TMenuItem;
    RunToolItem: TMenuItem;
    ReloadItem: TMenuItem;
  private
    FListSurface: TTyListViewSurface;
    FListSurfaceRef: ITyListSurface;
    FOnRunTool: TTyTaskToolEvent;
    FOnTaskSelect: TNotifyEvent;
    FSelecting: Integer;
    FToolNames: array of string;
    FTreeSurface: TTyTreeViewSurface;
    FTreeSurfaceRef: ITyTreeSurface;
    FView: TTyTasksView;
    procedure HandleMenuPopup(Sender: TObject);
    procedure HandleSelectItem(Sender: TObject; AIndex: Integer;
      ASelected: Boolean);
    procedure HandleToolClick(Sender: TObject);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function SelectedTaskName: string;
    function SelectTask(const AName: string): Boolean;
    procedure ClearSelection;
    procedure SetTools(const ANames: array of string);
    procedure ShowTasks(AHasTasks: Boolean; const AReason: string);
    function ToolItemCount: Integer;
    function ToolItemAt(AIndex: Integer): TMenuItem;
    property OnRunTool: TTyTaskToolEvent read FOnRunTool write FOnRunTool;
    property OnTaskSelect: TNotifyEvent read FOnTaskSelect
      write FOnTaskSelect;
    property View: TTyTasksView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyTasksFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  RunButton.IconFont := TyLucideFont;
  StopButton.IconFont := TyLucideFont;
  FListSurface := TTyListViewSurface.Create(TasksList);
  FListSurfaceRef := FListSurface;
  FTreeSurface := TTyTreeViewSurface.Create(TaskDetails);
  FTreeSurfaceRef := FTreeSurface;
  FView := TTyTasksView.Create(FListSurfaceRef, FTreeSurfaceRef);
  TasksList.OnSelectItem := @HandleSelectItem;
  TaskMenu.OnPopup := @HandleMenuPopup;
end;

destructor TTyTasksFrame.Destroy;
begin
  TasksList.OnSelectItem := nil;
  FView.Free;
  FView := nil;
  FListSurface.Detach;
  FListSurface := nil;
  FListSurfaceRef := nil;
  FTreeSurface.Detach;
  FTreeSurface := nil;
  FTreeSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyTasksFrame.HandleSelectItem(Sender: TObject; AIndex: Integer;
  ASelected: Boolean);
begin
  if (FSelecting > 0) or not ASelected then
    Exit;
  if Assigned(FOnTaskSelect) then
    FOnTaskSelect(Self);
end;

procedure TTyTasksFrame.HandleMenuPopup(Sender: TObject);
var
  Hit: Integer;
  Point: TPoint;
begin
  Point := TasksList.ScreenToClient(TaskMenu.PopupPoint);
  Hit := TasksList.GetItemAt(Point.X, Point.Y);
  if (Hit >= 0) and (Hit <> TasksList.ItemIndex) then
    TasksList.ItemIndex := Hit;
end;

procedure TTyTasksFrame.HandleToolClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := (Sender as TMenuItem).Tag;
  if (Index >= 0) and (Index <= High(FToolNames)) and
    Assigned(FOnRunTool) then
    FOnRunTool(FToolNames[Index]);
end;

function TTyTasksFrame.SelectedTaskName: string;
begin
  Result := FView.TaskNameForRow(FListSurface.SelectedRow);
end;

function TTyTasksFrame.SelectTask(const AName: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  Inc(FSelecting);
  try
    for Index := 0 to TasksList.Items.Count - 1 do
      if SameText(FView.TaskNameForRow(Index), AName) then
      begin
        FListSurface.SelectRow(Index);
        Exit(True);
      end;
    FListSurface.SelectRow(TyNoListRow);
  finally
    Dec(FSelecting);
  end;
end;

procedure TTyTasksFrame.ClearSelection;
begin
  Inc(FSelecting);
  try
    FListSurface.SelectRow(TyNoListRow);
  finally
    Dec(FSelecting);
  end;
end;

procedure TTyTasksFrame.SetTools(const ANames: array of string);
var
  Index: Integer;
  Item: TMenuItem;
begin
  RunToolItem.Clear;
  SetLength(FToolNames, Length(ANames));
  for Index := 0 to High(ANames) do
  begin
    FToolNames[Index] := ANames[Index];
    Item := TMenuItem.Create(RunToolItem);
    Item.Caption := ANames[Index];
    Item.Tag := Index;
    Item.OnClick := @HandleToolClick;
    RunToolItem.Add(Item);
  end;
  RunToolItem.Enabled := Length(ANames) > 0;
end;

function TTyTasksFrame.ToolItemCount: Integer;
begin
  Result := RunToolItem.Count;
end;

function TTyTasksFrame.ToolItemAt(AIndex: Integer): TMenuItem;
begin
  Result := RunToolItem.Items[AIndex];
end;

procedure TTyTasksFrame.ShowTasks(AHasTasks: Boolean; const AReason: string);
begin
  TasksList.Visible := AHasTasks;
  TaskSplitter.Visible := AHasTasks;
  TaskDetails.Visible := AHasTasks;
  TasksEmpty.Visible := not AHasTasks;
  if AReason <> '' then
    TasksEmpty.Description := AReason
  else
    TasksEmpty.Description := TasksEmptyDescription;
end;

function TTyTasksFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
