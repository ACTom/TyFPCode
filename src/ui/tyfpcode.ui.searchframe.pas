unit tyfpcode.ui.searchframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, LCLType, tyControls.TreeView,
  tyControls.Edit, tyControls.Panel, tyControls.Button,
  tyControls.GlyphButtons, tyControls.TyLabel, tyControls.LinkLabel,
  tyControls.Icons.Lucide, tyfpcode.core.find, tyfpcode.core.treesurface,
  tyfpcode.core.workspacesearch, tyfpcode.ui.treesurface,
  tyfpcode.ui.searchview, tyControls.Frame;

type
  TTyHitIndexes = array of Integer;

  TTySearchFrame = class(TTyFrame)
    QueryPanel: TTyPanel;
    ReplaceToggle: TTySpeedButton;
    QueryEdit: TTyEdit;
    CaseButton: TTySpeedButton;
    WordButton: TTySpeedButton;
    PatternButton: TTySpeedButton;
    ReplacePanel: TTyPanel;
    ReplaceEdit: TTyEdit;
    ReplaceButton: TTyButton;
    MasksPanel: TTyPanel;
    MasksEdit: TTyEdit;
    ResultsTree: TTyTreeView;
    OutcomePanel: TTyPanel;
    OutcomeLabel: TTyLabel;
    UndoLink: TTyLinkLabel;
  private
    FFilling: Boolean;
    FLeftOut: TStringList;
    FLeavesOut: Boolean;
    FWaits: Boolean;
    FOnReplace: TNotifyEvent;
    FOnSearch: TNotifyEvent;
    FOnUndo: TNotifyEvent;
    FReport: TTyWorkspaceSearchReport;
    FSurface: TTyTreeViewSurface;
    FSurfaceRef: ITyTreeSurface;
    FView: TTySearchView;
    function KeyOf(AHit: Integer): string;
    procedure HandleChecked(Sender: TTyCustomTreeView; Node: PTyTreeNode);
    procedure HandleOptionClick(Sender: TObject);
    procedure HandleQueryKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure AddOutcome(const AText: string);
    procedure HandleReplaceChange(Sender: TObject);
    procedure HandleReplaceClick(Sender: TObject);
    procedure HandleToggleClick(Sender: TObject);
    procedure HandleUndoClick(Sender: TObject);
    procedure MarkChecks;
    procedure RunSearch;
    procedure ShowButton;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Chosen: TTyHitIndexes;
    function Options: TTyFindOptions;
    function TryHitAt(ANode: PTyTreeNode; out APath: string;
      out ALine, AColumn: Integer): Boolean;
    function Wish: TTySearchWish;
    procedure HideOutcome;
    procedure ShowOutcome(const AText: string; ACanUndo: Boolean);
    procedure ShowReplace(AShown: Boolean);
    procedure Forget;
    procedure AwaitReport;
    procedure LeaveOutTheRest;
    procedure ShowReport(const AReport: TTyWorkspaceSearchReport;
      const ANeedle: UnicodeString);
    property OnReplace: TNotifyEvent read FOnReplace write FOnReplace;
    property OnSearch: TNotifyEvent read FOnSearch write FOnSearch;
    property OnUndo: TNotifyEvent read FOnUndo write FOnUndo;
    property Report: TTyWorkspaceSearchReport read FReport;
    property View: TTySearchView read FView;
  end;

resourcestring
  SearchReplaceFormat = 'Replace %d';
  SearchReplaceNone = 'Replace';

implementation

{$R *.lfm}

constructor TTySearchFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLeftOut := TStringList.Create;
  FLeftOut.Sorted := True;
  FLeftOut.Duplicates := dupIgnore;
  ReplaceToggle.IconFont := TyLucideFont;
  CaseButton.IconFont := TyLucideFont;
  WordButton.IconFont := TyLucideFont;
  PatternButton.IconFont := TyLucideFont;
  ReplaceToggle.OnClick := @HandleToggleClick;
  CaseButton.OnClick := @HandleOptionClick;
  WordButton.OnClick := @HandleOptionClick;
  PatternButton.OnClick := @HandleOptionClick;
  QueryEdit.OnKeyDown := @HandleQueryKeyDown;
  MasksEdit.OnKeyDown := @HandleQueryKeyDown;
  ReplaceEdit.OnKeyDown := @HandleQueryKeyDown;
  ReplaceEdit.OnChange := @HandleReplaceChange;
  ReplaceButton.OnClick := @HandleReplaceClick;
  UndoLink.OnClick := @HandleUndoClick;
  ResultsTree.OnChecked := @HandleChecked;
  FSurface := TTyTreeViewSurface.Create(ResultsTree);
  FSurfaceRef := FSurface;
  FView := TTySearchView.Create(FSurfaceRef);
  ShowReplace(False);
  HideOutcome;
end;

destructor TTySearchFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  FLeftOut.Free;
  inherited Destroy;
end;

function TTySearchFrame.Options: TTyFindOptions;
begin
  Result := [];
  if CaseButton.Down then
    Include(Result, tfoCaseSensitive);
  if WordButton.Down then
    Include(Result, tfoWholeWord);
  if PatternButton.Down then
    Include(Result, tfoPattern);
end;

function TTySearchFrame.Wish: TTySearchWish;
begin
  Result.Needle := UTF8Decode(QueryEdit.Text);
  Result.Options := Options;
  Result.Masks := MasksEdit.Text;
  Result.Replaces := ReplacePanel.Visible;
  Result.Replacement := UTF8Decode(ReplaceEdit.Text);
end;

procedure TTySearchFrame.ShowReplace(AShown: Boolean);
begin
  ReplacePanel.Visible := AShown;
  ReplacePanel.Top := QueryPanel.Top + QueryPanel.Height;
  if AShown then
    ReplaceToggle.GlyphName := 'chevron-down'
  else
    ReplaceToggle.GlyphName := 'chevron-right';
end;

procedure TTySearchFrame.RunSearch;
begin
  HideOutcome;
  FLeavesOut := False;
  if Assigned(FOnSearch) then
    FOnSearch(Self);
end;

procedure TTySearchFrame.HandleToggleClick(Sender: TObject);
begin
  ShowReplace(not ReplacePanel.Visible);
  if ReplacePanel.Visible and ReplaceEdit.CanSetFocus then
    ReplaceEdit.SetFocus;
  if QueryEdit.Text <> '' then
    RunSearch;
end;

procedure TTySearchFrame.HandleOptionClick(Sender: TObject);
begin
  if QueryEdit.Text <> '' then
    RunSearch;
end;

procedure TTySearchFrame.HandleReplaceChange(Sender: TObject);
begin
  if ReplacePanel.Visible and (FWaits or (Length(FReport.Results) > 0)) then
    RunSearch;
end;

procedure TTySearchFrame.HandleQueryKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    if Sender = QueryEdit then
      FLeftOut.Clear;
    RunSearch;
  end;
end;

procedure TTySearchFrame.HandleReplaceClick(Sender: TObject);
begin
  if not FWaits and (Length(Chosen) > 0) and Assigned(FOnReplace) then
    FOnReplace(Self);
end;

procedure TTySearchFrame.HandleUndoClick(Sender: TObject);
begin
  if Assigned(FOnUndo) then
    FOnUndo(Self);
end;

procedure TTySearchFrame.HideOutcome;
begin
  OutcomePanel.Visible := False;
end;

procedure TTySearchFrame.ShowOutcome(const AText: string;
  ACanUndo: Boolean);
begin
  OutcomeLabel.Caption := AText;
  UndoLink.Visible := ACanUndo;
  OutcomePanel.Visible := True;
end;

function TTySearchFrame.KeyOf(AHit: Integer): string;
begin
  Result := Format('%s:%d:%d', [FReport.Results[AHit].Path,
    FReport.Results[AHit].Line, FReport.Results[AHit].Column]);
end;

procedure TTySearchFrame.Forget;
begin
  FLeftOut.Clear;
  HideOutcome;
  ShowReport(Default(TTyWorkspaceSearchReport), '');
end;

procedure TTySearchFrame.AwaitReport;
begin
  FWaits := True;
  ShowButton;
end;

procedure TTySearchFrame.LeaveOutTheRest;
begin
  FLeavesOut := True;
end;

procedure TTySearchFrame.AddOutcome(const AText: string);
begin
  if OutcomePanel.Visible and UndoLink.Visible then
    ShowOutcome(OutcomeLabel.Caption + ' ' + AText, True)
  else
    ShowOutcome(AText, False);
end;

procedure TTySearchFrame.ShowReport(
  const AReport: TTyWorkspaceSearchReport; const ANeedle: UnicodeString);
var
  Hit: Integer;
begin
  FWaits := False;
  FReport := AReport;
  FView.Render(AReport, ANeedle);
  if AReport.Problem <> '' then
    AddOutcome(AReport.Problem)
  else if AReport.Cut then
    AddOutcome(Format(SearchCutFormat, [Length(AReport.Results)]));
  if FLeavesOut then
    for Hit := 0 to High(FReport.Results) do
      FLeftOut.Add(KeyOf(Hit));
  FLeavesOut := False;
  MarkChecks;
  ShowButton;
end;

procedure TTySearchFrame.MarkChecks;
var
  Hit, Node: Integer;
  Item: TTyTreeNodeItem;
begin
  if FReport.Replaces then
    ResultsTree.Options := ResultsTree.Options + [toCheckSupport,
      toAutoTristateTracking]
  else
    ResultsTree.Options := ResultsTree.Options - [toCheckSupport,
      toAutoTristateTracking];
  if not FReport.Replaces then
    Exit;
  FFilling := True;
  ResultsTree.Items.BeginUpdate;
  try
    for Node := 0 to FSurface.Count - 1 do
    begin
      Item := FSurface.ItemOf(Node);
      Hit := FView.HitOf(Node);
      if Hit < 0 then
        Item.CheckType := ctTriStateCheckBox
      else
        Item.CheckType := ctCheckBox;
      if (Hit >= 0) and (FLeftOut.IndexOf(KeyOf(Hit)) >= 0) then
        Item.CheckState := csUnchecked
      else
        Item.CheckState := csChecked;
    end;
  finally
    ResultsTree.Items.EndUpdate;
    FFilling := False;
  end;
end;

procedure TTySearchFrame.HandleChecked(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
var
  Child, Hit: Integer;
  At: Integer;
begin
  if FFilling then
    Exit;
  for Child := 0 to FSurface.Count - 1 do
  begin
    Hit := FView.HitOf(Child);
    if Hit < 0 then
      Continue;
    At := FLeftOut.IndexOf(KeyOf(Hit));
    if FSurface.IsChecked(Child) then
    begin
      if At >= 0 then
        FLeftOut.Delete(At);
    end
    else if At < 0 then
      FLeftOut.Add(KeyOf(Hit));
  end;
  ShowButton;
end;

function TTySearchFrame.Chosen: TTyHitIndexes;
var
  Hit: Integer;
begin
  Result := nil;
  if not FReport.Replaces then
    Exit;
  for Hit := 0 to High(FReport.Results) do
    if FLeftOut.IndexOf(KeyOf(Hit)) < 0 then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Hit;
    end;
end;

procedure TTySearchFrame.ShowButton;
var
  Count: Integer;
begin
  Count := Length(Chosen);
  ReplaceButton.Enabled := (Count > 0) and not FWaits;
  if Count > 0 then
    ReplaceButton.Caption := Format(SearchReplaceFormat, [Count])
  else
    ReplaceButton.Caption := SearchReplaceNone;
end;

function TTySearchFrame.TryHitAt(ANode: PTyTreeNode; out APath: string;
  out ALine, AColumn: Integer): Boolean;
begin
  Result := FView.TryHitForNode(FSurface.NodeOf(ANode), APath, ALine, AColumn);
end;

end.
