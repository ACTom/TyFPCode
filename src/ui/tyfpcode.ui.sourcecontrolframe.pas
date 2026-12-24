unit tyfpcode.ui.sourcecontrolframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Menus, tyControls.TreeView,
  tyControls.Memo, tyControls.Button, tyControls.Menu, tyControls.Panel,
  tyControls.GlyphButtons, tyControls.ActivityIndicator,
  tyfpcode.core.treesurface, tyfpcode.ui.treesurface,
  tyfpcode.ui.sourcecontrolview, tyControls.Frame;

type
  TTySourceControlCommand = procedure(const AId: string) of object;

  TTySourceControlFrame = class(TTyFrame)
    RepositoryBar: TTyPanel;
    BranchButton: TTySpeedButton;
    BusyIndicator: TTyActivityIndicator;
    FetchButton: TTySpeedButton;
    PullButton: TTySpeedButton;
    PushButton: TTySpeedButton;
    HistoryButton: TTySpeedButton;
    MessageMemo: TTyMemo;
    CommitButton: TTyButton;
    ChangesTree: TTyTreeView;
    ChangesMenu: TTyPopupMenu;
    StageItem: TMenuItem;
    UnstageItem: TMenuItem;
    OpenMergeItem: TMenuItem;
    FirstLine: TMenuItem;
    OpenChangesItem: TMenuItem;
    OpenFileItem: TMenuItem;
    SecondLine: TMenuItem;
    FileHistoryItem: TMenuItem;
    BlameItem: TMenuItem;
  private
    FOnCommand: TTySourceControlCommand;
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTySourceControlView;
    procedure HandleBarClick(Sender: TObject);
    procedure HandleMenuPopup(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function TrySelected(out APath: string; out AStaged: Boolean): Boolean;
    function TryPathAt(ANode: PTyTreeNode; out APath: string;
      out AStaged: Boolean): Boolean;
    function IsConflictAt(ANode: PTyTreeNode): Boolean;
    function IsSelectedConflict: Boolean;
    procedure ShowBranch(const AText: string; AHasRepository,
      ABusy: Boolean);
    property OnCommand: TTySourceControlCommand read FOnCommand
      write FOnCommand;
    property View: TTySourceControlView read FView;
  end;

implementation

uses
  tyControls.Icons.Lucide;

{$R *.lfm}

constructor TTySourceControlFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyTreeViewSurface.Create(ChangesTree);
  FSurfaceRef := FSurface;
  FView := TTySourceControlView.Create(FSurfaceRef);
  ChangesMenu.OnPopup := @HandleMenuPopup;
  BranchButton.IconFont := TyLucideFont;
  FetchButton.IconFont := TyLucideFont;
  PullButton.IconFont := TyLucideFont;
  PushButton.IconFont := TyLucideFont;
  HistoryButton.IconFont := TyLucideFont;
  BranchButton.OnClick := @HandleBarClick;
  FetchButton.OnClick := @HandleBarClick;
  PullButton.OnClick := @HandleBarClick;
  PushButton.OnClick := @HandleBarClick;
  HistoryButton.OnClick := @HandleBarClick;
  ShowBranch('', False, False);
end;

procedure TTySourceControlFrame.HandleBarClick(Sender: TObject);
begin
  if not Assigned(FOnCommand) then
    Exit;
  if Sender = BranchButton then
    FOnCommand('workbench.git.branch')
  else if Sender = FetchButton then
    FOnCommand('workbench.git.fetch')
  else if Sender = PullButton then
    FOnCommand('workbench.git.pull')
  else if Sender = PushButton then
    FOnCommand('workbench.git.push')
  else if Sender = HistoryButton then
    FOnCommand('workbench.git.history');
end;

procedure TTySourceControlFrame.ShowBranch(const AText: string;
  AHasRepository, ABusy: Boolean);
begin
  RepositoryBar.Visible := AHasRepository;
  BranchButton.Caption := AText;
  BranchButton.Enabled := not ABusy;
  FetchButton.Enabled := not ABusy;
  PullButton.Enabled := not ABusy;
  PushButton.Enabled := not ABusy;
  BusyIndicator.Active := ABusy;
  BusyIndicator.Visible := ABusy;
end;

destructor TTySourceControlFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTySourceControlFrame.TryPathAt(ANode: PTyTreeNode;
  out APath: string; out AStaged: Boolean): Boolean;
begin
  Result := FView.TryPathForNode(FSurface.NodeOf(ANode), APath, AStaged);
end;

function TTySourceControlFrame.TrySelected(out APath: string;
  out AStaged: Boolean): Boolean;
begin
  Result := TryPathAt(ChangesTree.Selected, APath, AStaged);
end;

function TTySourceControlFrame.IsConflictAt(ANode: PTyTreeNode): Boolean;
begin
  Result := FView.IsConflictNode(FSurface.NodeOf(ANode));
end;

function TTySourceControlFrame.IsSelectedConflict: Boolean;
begin
  Result := IsConflictAt(ChangesTree.Selected);
end;

procedure TTySourceControlFrame.HandleMenuPopup(Sender: TObject);
var
  Path: string;
  Staged, Found: Boolean;
begin
  Found := TrySelected(Path, Staged);
  StageItem.Visible := Found and not Staged;
  UnstageItem.Visible := Found and Staged;
  OpenMergeItem.Visible := Found and IsSelectedConflict;
  FirstLine.Visible := Found;
  OpenChangesItem.Visible := Found and not IsSelectedConflict;
  OpenFileItem.Visible := Found;
  SecondLine.Visible := Found;
  FileHistoryItem.Visible := Found;
  BlameItem.Visible := Found;
end;

end.
