unit tyfpcode.ui.explorerframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, tyControls.TreeView, tyControls.ShellTreeView,
  tyControls.FileSystem, tyControls.TyLabel,
  tyControls.Types, tyControls.Base;

type
  TTyOpenPathEvent = procedure(Sender: TObject; const APath: string) of object;

  TTyExplorerFrame = class(TFrame, ITyThemedBackground)
    FilesEmptyLabel: TTyLabel;
    FilesTree: TTyShellTreeView;
  private
    FFolder: string;
    FOnOpenFile: TTyOpenPathEvent;
    procedure HandleAddItem(Sender: TObject; const ABasePath: string;
      const AEntry: TTyFsEntry; var ACanAdd: Boolean);
    procedure HandleNodeActivate(Sender: TTyCustomTreeView; Node: PTyTreeNode);
    procedure Activate(Node: PTyTreeNode);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    procedure ShowFolder(const AFolder: string);
    procedure RefreshFolder;
    procedure OpenSelectedForTest;
    property Folder: string read FFolder;
    property OnOpenFile: TTyOpenPathEvent read FOnOpenFile write FOnOpenFile;
  end;

implementation

{$R *.lfm}

function IsVersionControlFolder(const AName: string): Boolean;
begin
  Result := SameText(AName, '.git') or SameText(AName, '.svn') or
    SameText(AName, '.hg');
end;

constructor TTyExplorerFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FilesTree.OnAddItem := @HandleAddItem;
  FilesTree.OnNodeDblClick := @HandleNodeActivate;
end;

procedure TTyExplorerFrame.HandleAddItem(Sender: TObject;
  const ABasePath: string; const AEntry: TTyFsEntry; var ACanAdd: Boolean);
begin
  if IsVersionControlFolder(AEntry.Name) then
    ACanAdd := False;
end;

procedure TTyExplorerFrame.ShowFolder(const AFolder: string);
var
  Wanted: string;
  RootNode: PTyTreeNode;
begin
  Wanted := '';
  if (AFolder <> '') and DirectoryExists(AFolder) then
    Wanted := ExcludeTrailingPathDelimiter(ExpandFileName(AFolder));
  FFolder := Wanted;
  FilesEmptyLabel.Visible := Wanted = '';
  FilesTree.Visible := Wanted <> '';
  if Wanted = '' then
    Exit;
  FilesTree.Root := Wanted;
  RootNode := FilesTree.GetFirst;
  if RootNode <> nil then
    FilesTree.Expanded[RootNode] := True;
end;

procedure TTyExplorerFrame.RefreshFolder;
begin
  if FFolder <> '' then
    FilesTree.UpdateView;
end;

procedure TTyExplorerFrame.Activate(Node: PTyTreeNode);
var
  Path: string;
begin
  if Node = nil then
    Exit;
  Path := FilesTree.GetPathFromNode(Node);
  if Path = '' then
    Exit;
  if DirectoryExists(Path) then
  begin
    FilesTree.Expanded[Node] := not FilesTree.Expanded[Node];
    Exit;
  end;
  if FileExists(Path) and Assigned(FOnOpenFile) then
    FOnOpenFile(Self, Path);
end;

procedure TTyExplorerFrame.HandleNodeActivate(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  Activate(Node);
end;

procedure TTyExplorerFrame.OpenSelectedForTest;
begin
  Activate(FilesTree.FocusedNode);
end;

function TTyExplorerFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
