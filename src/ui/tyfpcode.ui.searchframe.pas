unit tyfpcode.ui.searchframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, LCLType, tyControls.TreeView,
  tyControls.Edit, tyControls.Panel, tyControls.GlyphButtons,
  tyControls.Icons.Lucide, tyfpcode.core.find, tyfpcode.core.treesurface,
  tyfpcode.ui.treesurface, tyfpcode.ui.searchview,
  tyControls.Types, tyControls.Base;

type
  TTySearchFrame = class(TFrame, ITyThemedBackground)
    QueryPanel: TTyPanel;
    QueryEdit: TTyEdit;
    CaseButton: TTySpeedButton;
    WordButton: TTySpeedButton;
    ResultsTree: TTyTreeView;
  private
    FOnSearch: TNotifyEvent;
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTySearchView;
    procedure HandleOptionClick(Sender: TObject);
    procedure HandleQueryKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure RunSearch;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Options: TTyFindOptions;
    function TryHitAt(ANode: PTyTreeNode; out APath: string;
      out ALine, AColumn: Integer): Boolean;
    property OnSearch: TNotifyEvent read FOnSearch write FOnSearch;
    property View: TTySearchView read FView;
  end;

implementation

{$R *.lfm}

constructor TTySearchFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CaseButton.IconFont := TyLucideFont;
  WordButton.IconFont := TyLucideFont;
  CaseButton.OnClick := @HandleOptionClick;
  WordButton.OnClick := @HandleOptionClick;
  QueryEdit.OnKeyDown := @HandleQueryKeyDown;
  FSurface := TTyTreeViewSurface.Create(ResultsTree);
  FSurfaceRef := FSurface;
  FView := TTySearchView.Create(FSurfaceRef);
end;

destructor TTySearchFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

function TTySearchFrame.Options: TTyFindOptions;
begin
  Result := [];
  if CaseButton.Down then
    Include(Result, tfoCaseSensitive);
  if WordButton.Down then
    Include(Result, tfoWholeWord);
end;

procedure TTySearchFrame.RunSearch;
begin
  if Assigned(FOnSearch) then
    FOnSearch(Self);
end;

procedure TTySearchFrame.HandleOptionClick(Sender: TObject);
begin
  if QueryEdit.Text <> '' then
    RunSearch;
end;

procedure TTySearchFrame.HandleQueryKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    RunSearch;
  end;
end;

function TTySearchFrame.TryHitAt(ANode: PTyTreeNode; out APath: string;
  out ALine, AColumn: Integer): Boolean;
begin
  Result := FView.TryHitForNode(FSurface.NodeOf(ANode), APath, ALine, AColumn);
end;

function TTySearchFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
