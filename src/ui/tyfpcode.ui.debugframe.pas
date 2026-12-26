unit tyfpcode.ui.debugframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, tyControls.Frame,
  tyControls.ToolBar, tyControls.GlyphButtons, tyControls.TyLabel,
  tyControls.Accordion, tyControls.ExPanel, tyControls.Alert,
  tyControls.Menu, tyControls.TreeView, tyControls.Columns,
  tyfpcode.debug.callstack, tyfpcode.debug.valuetree,
  tyfpcode.ui.valuesframe;

type
  TTyBreakpointRow = record
    Place: string;
    Path: string;
    Condition: string;
    Hits: Integer;
    IsEnabled: Boolean;
  end;

  TTyBreakpointRows = array of TTyBreakpointRow;

  TTyBreakpointCheckEvent = procedure(AIndex: Integer;
    AChecked: Boolean) of object;
  TTyChosenFrameEvent = procedure(AThread: Int64;
    AFrame: Integer) of object;

  TTyRunDebugFrame = class(TTyFrame)
    DebugToolBar: TTyToolBar;
    StartButton: TTySpeedButton;
    PauseButton: TTySpeedButton;
    StepOverButton: TTySpeedButton;
    StepIntoButton: TTySpeedButton;
    StepOutButton: TTySpeedButton;
    DebugStopButton: TTySpeedButton;
    RestartButton: TTySpeedButton;
    StateLabel: TTyLabel;
    StopAlert: TTyAlert;
    DebugSections: TTyAccordion;
    LocalsSection: TTyExPanel;
    WatchSection: TTyExPanel;
    StackSection: TTyExPanel;
    StackTree: TTyTreeView;
    BreakpointsSection: TTyExPanel;
    BreakpointsTree: TTyTreeView;
    BreakpointsMenu: TTyPopupMenu;
    GoToItem: TMenuItem;
    PropertiesItem: TMenuItem;
    BreakpointLine: TMenuItem;
    RemoveItem: TMenuItem;
    RemoveAllItem: TMenuItem;
    GutterMenu: TTyPopupMenu;
    GutterToggleItem: TMenuItem;
    GutterEnableItem: TMenuItem;
    GutterPropertiesItem: TMenuItem;
    GutterLine: TMenuItem;
    GutterCursorItem: TMenuItem;
    GutterNextItem: TMenuItem;
  private
    FFocusedKey: string;
    FIsFilling: Boolean;
    FLocals: TTyValuesFrame;
    FOnBreakpointCheck: TTyBreakpointCheckEvent;
    FOnBreakpointGo: TNotifyEvent;
    FOnChooseFrame: TTyChosenFrameEvent;
    FOnStackOpened: TNotifyEvent;
    FOnColumns: TNotifyEvent;
    FRows: TTyBreakpointRows;
    FStack: TTyCallStack;
    FStackRevision: Integer;
    FStackShape: Integer;
    FWatch: TTyValuesFrame;
    function AddValues(const AName: string;
      ASection: TTyExPanel): TTyValuesFrame;
    function RowOf(ATree: TTyCustomTreeView; ANode: PTyTreeNode): Integer;
    function GetSelectedFrame: Integer;
    function LineOf(ANode: PTyTreeNode): Integer;
    function LevelOf(ALine: Integer): Integer;
    procedure ChooseFrame(ANode: PTyTreeNode);
    procedure HandleInitStackLine(Sender: TTyCustomTreeView; ParentNode,
      Node: PTyTreeNode; var InitStates: TTyNodeInitStates);
    procedure HandleInitStackLines(Sender: TTyCustomTreeView;
      Node: PTyTreeNode; var ChildCount: Cardinal);
    procedure HandleStackExpanding(Sender: TTyCustomTreeView;
      Node: PTyTreeNode; var Allowed: Boolean);
    procedure HandleStackCollapsed(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleStackFocus(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure RebuildStack;
    procedure RenderStack;
    procedure FitTree(ATree: TTyTreeView; AColumn: Integer);
    procedure HandleBreakpointChecked(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleBreakpointDblClick(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleBreakpointText(Sender: TTyCustomTreeView;
      Node: PTyTreeNode; Column: Integer; TextType: TTyVSTTextType;
      var CellText: string);
    procedure HandleColumns(Sender: TObject);
    procedure HandleHeaderDblClick(Sender: TObject);
    procedure HandleInitBreakpoint(Sender: TTyCustomTreeView; ParentNode,
      Node: PTyTreeNode; var InitStates: TTyNodeInitStates);
    procedure HandleRowHint(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; var HintText: string);
    procedure HandleStackDblClick(Sender: TTyCustomTreeView;
      Node: PTyTreeNode);
    procedure HandleStackKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleStackPaint(Sender: TTyCustomTreeView;
      const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
      TextType: TTyVSTTextType);
    procedure HandleStackText(Sender: TTyCustomTreeView; Node: PTyTreeNode;
      Column: Integer; TextType: TTyVSTTextType; var CellText: string);
    procedure HandleTreeColumn(Sender: TTyCustomTreeView; Column: Integer);
    function GetColumns: string;
    procedure SetColumns(const AColumns: string);
  public
    constructor Create(AOwner: TComponent); override;
    procedure ShowState(const AText: string; AActive, ARunning,
      AStopped: Boolean);
    procedure BindStack(AStack: TTyCallStack);
    procedure ShowBreakpoints(const ARows: TTyBreakpointRows);
    procedure ShowStop(const ATitle, AText: string; ACanIgnore: Boolean);
    procedure EditNewWatch;
    procedure Render;
    function FirstTree: TTyTreeView;
    function BreakpointIndex: Integer;
    function BreakpointCellText(ACol, ARow: Integer): string;
    procedure SelectBreakpoint(AIndex: Integer);
    procedure CheckBreakpoint(AIndex: Integer; AChecked: Boolean);
    function StackCellText(ACol, ARow: Integer): string;
    function StackCount: Integer;
    function StackNode(ALine: Integer): PTyTreeNode;
    property Columns: string read GetColumns write SetColumns;
    property Locals: TTyValuesFrame read FLocals;
    property SelectedFrame: Integer read GetSelectedFrame;
    property Stack: TTyCallStack read FStack;
    property Watch: TTyValuesFrame read FWatch;
    property OnBreakpointCheck: TTyBreakpointCheckEvent
      read FOnBreakpointCheck write FOnBreakpointCheck;
    property OnBreakpointGo: TNotifyEvent read FOnBreakpointGo
      write FOnBreakpointGo;
    property OnChooseFrame: TTyChosenFrameEvent read FOnChooseFrame
      write FOnChooseFrame;
    property OnStackOpened: TNotifyEvent read FOnStackOpened
      write FOnStackOpened;
    property OnColumns: TNotifyEvent read FOnColumns write FOnColumns;
  end;

resourcestring
  DebugIgnoreException = 'Ignore';
  DebugIgnoreExceptionHint = 'Go on, and never stop at %s again. The ' +
    'settings of the debugger list these classes.';

implementation

uses
  LCLType, tyControls.Icons.Lucide, tyfpcode.ui.theme;

const
  CellPadding = 14;
  CheckRoom = 24;
  WidthMark = ';';

{$R *.lfm}

function OneLine(const AText: string): string;
begin
  Result := StringReplace(StringReplace(AText, #13#10, ' ', [rfReplaceAll]),
    #10, ' ', [rfReplaceAll]);
end;

constructor TTyRunDebugFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  StartButton.IconFont := TyLucideFont;
  PauseButton.IconFont := TyLucideFont;
  StepOverButton.IconFont := TyLucideFont;
  StepIntoButton.IconFont := TyLucideFont;
  StepOutButton.IconFont := TyLucideFont;
  DebugStopButton.IconFont := TyLucideFont;
  RestartButton.IconFont := TyLucideFont;
  FLocals := AddValues('LocalsView', LocalsSection);
  FWatch := AddValues('WatchView', WatchSection);
  FStackShape := -1;
  FStackRevision := -1;
  StackTree.OnInitNode := @HandleInitStackLine;
  StackTree.OnInitChildren := @HandleInitStackLines;
  StackTree.OnExpanding := @HandleStackExpanding;
  StackTree.OnCollapsed := @HandleStackCollapsed;
  StackTree.OnFocusChanged := @HandleStackFocus;
  StackTree.OnGetTextWithType := @HandleStackText;
  StackTree.OnPaintText := @HandleStackPaint;
  StackTree.OnNodeDblClick := @HandleStackDblClick;
  StackTree.OnKeyDown := @HandleStackKey;
  StackTree.OnGetHint := @HandleRowHint;
  StackTree.OnDblClick := @HandleHeaderDblClick;
  StackTree.OnColumnResized := @HandleTreeColumn;
  BreakpointsTree.OnGetTextWithType := @HandleBreakpointText;
  BreakpointsTree.OnInitNode := @HandleInitBreakpoint;
  BreakpointsTree.OnChecked := @HandleBreakpointChecked;
  BreakpointsTree.OnNodeDblClick := @HandleBreakpointDblClick;
  BreakpointsTree.OnGetHint := @HandleRowHint;
  BreakpointsTree.OnDblClick := @HandleHeaderDblClick;
  BreakpointsTree.OnColumnResized := @HandleTreeColumn;
  ShowStop('', '', False);
  ShowState('', False, False, False);
end;

function TTyRunDebugFrame.AddValues(const AName: string;
  ASection: TTyExPanel): TTyValuesFrame;
begin
  Result := TTyValuesFrame.Create(Self);
  Result.Name := AName;
  Result.Parent := ASection;
  Result.Align := alClient;
  Result.OnColumns := @HandleColumns;
end;

function TTyRunDebugFrame.RowOf(ATree: TTyCustomTreeView;
  ANode: PTyTreeNode): Integer;
begin
  Result := -1;
  if Assigned(ANode) and (ANode <> ATree.RootNode) then
    Result := ANode^.Index;
end;

procedure TTyRunDebugFrame.ShowStop(const ATitle, AText: string;
  ACanIgnore: Boolean);
var
  Ignore: TTyAlertAction;
begin
  StopAlert.Actions.Clear;
  if ACanIgnore then
  begin
    Ignore := StopAlert.Actions.Add;
    Ignore.Caption := DebugIgnoreException;
    Ignore.Hint := Format(DebugIgnoreExceptionHint, [ATitle]);
  end;
  StopAlert.Message := ATitle;
  StopAlert.Description := OneLine(AText);
  StopAlert.Hint := AText;
  StopAlert.Visible := ATitle <> '';
end;

procedure TTyRunDebugFrame.ShowState(const AText: string; AActive, ARunning,
  AStopped: Boolean);
begin
  StateLabel.Caption := AText;
  StartButton.Enabled := not AActive or AStopped;
  PauseButton.Enabled := ARunning;
  StepOverButton.Enabled := AStopped;
  StepIntoButton.Enabled := AStopped;
  StepOutButton.Enabled := AStopped;
  DebugStopButton.Enabled := AActive;
  RestartButton.Enabled := AActive;
end;

procedure TTyRunDebugFrame.Render;
begin
  FLocals.Render;
  FWatch.Render;
  RenderStack;
end;

function TTyRunDebugFrame.FirstTree: TTyTreeView;
begin
  if not LocalsSection.Collapsed and FLocals.ValuesTree.Visible then
    Result := FLocals.ValuesTree
  else if not WatchSection.Collapsed then
    Result := FWatch.ValuesTree
  else if not StackSection.Collapsed then
    Result := StackTree
  else
    Result := BreakpointsTree;
end;

procedure TTyRunDebugFrame.EditNewWatch;
begin
  WatchSection.Collapsed := False;
  FWatch.EditNewWatch;
end;

procedure TTyRunDebugFrame.ShowBreakpoints(const ARows: TTyBreakpointRows);
var
  Chosen: Integer;
begin
  Chosen := BreakpointIndex;
  FRows := Copy(ARows);
  FIsFilling := True;
  try
    BreakpointsTree.BeginUpdate;
    BreakpointsTree.RootNodeCount := 0;
    BreakpointsTree.RootNodeCount := Length(FRows);
    BreakpointsTree.EndUpdate;
  finally
    FIsFilling := False;
  end;
  if Chosen > High(FRows) then
    Chosen := High(FRows);
  SelectBreakpoint(Chosen);
end;

procedure TTyRunDebugFrame.HandleInitBreakpoint(Sender: TTyCustomTreeView;
  ParentNode, Node: PTyTreeNode; var InitStates: TTyNodeInitStates);
begin
  BreakpointsTree.CheckType[Node] := ctCheckBox;
  if (RowOf(Sender, Node) >= 0) and (RowOf(Sender, Node) <= High(FRows)) and
    FRows[RowOf(Sender, Node)].IsEnabled then
    BreakpointsTree.CheckState[Node] := csChecked;
end;

function TTyRunDebugFrame.BreakpointIndex: Integer;
begin
  Result := RowOf(BreakpointsTree, BreakpointsTree.FocusedNode);
end;

function NodeAt(ATree: TTyTreeView; AIndex: Integer): PTyTreeNode;
begin
  Result := nil;
  if AIndex < 0 then
    Exit;
  Result := ATree.GetFirst;
  while Assigned(Result) and (AIndex > 0) do
  begin
    Result := ATree.GetNextSibling(Result);
    Dec(AIndex);
  end;
end;

procedure TTyRunDebugFrame.SelectBreakpoint(AIndex: Integer);
var
  Node: PTyTreeNode;
begin
  Node := NodeAt(BreakpointsTree, AIndex);
  BreakpointsTree.ClearSelection;
  BreakpointsTree.FocusedNode := Node;
  if Assigned(Node) then
    BreakpointsTree.NodeSelected[Node] := True;
end;

procedure TTyRunDebugFrame.CheckBreakpoint(AIndex: Integer;
  AChecked: Boolean);
var
  Node: PTyTreeNode;
begin
  Node := NodeAt(BreakpointsTree, AIndex);
  if Assigned(Node) and (BreakpointsTree.Checked[Node] <> AChecked) then
    BreakpointsTree.ToggleCheck(Node);
end;

procedure TTyRunDebugFrame.HandleBreakpointChecked(
  Sender: TTyCustomTreeView; Node: PTyTreeNode);
var
  Row: Integer;
begin
  Row := RowOf(Sender, Node);
  if FIsFilling or (Row < 0) or (Row > High(FRows)) or
    (FRows[Row].IsEnabled = BreakpointsTree.Checked[Node]) then
    Exit;
  FRows[Row].IsEnabled := BreakpointsTree.Checked[Node];
  if Assigned(FOnBreakpointCheck) then
    FOnBreakpointCheck(Row, FRows[Row].IsEnabled);
end;

procedure TTyRunDebugFrame.HandleBreakpointDblClick(
  Sender: TTyCustomTreeView; Node: PTyTreeNode);
begin
  if Assigned(FOnBreakpointGo) then
    FOnBreakpointGo(Self);
end;

function TTyRunDebugFrame.BreakpointCellText(ACol, ARow: Integer): string;
begin
  Result := '';
  if (ARow < 0) or (ARow > High(FRows)) then
    Exit;
  case ACol of
    0: Result := FRows[ARow].Place;
    1: Result := FRows[ARow].Condition;
    2:
      if FRows[ARow].Hits > 0 then
        Result := IntToStr(FRows[ARow].Hits);
  end;
end;

procedure TTyRunDebugFrame.HandleBreakpointText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; TextType: TTyVSTTextType;
  var CellText: string);
begin
  CellText := BreakpointCellText(Column, RowOf(Sender, Node));
end;

type
  PLineIndex = ^Integer;

procedure TTyRunDebugFrame.BindStack(AStack: TTyCallStack);
begin
  FStack := AStack;
  FStackShape := -1;
  RenderStack;
end;

function TTyRunDebugFrame.LineOf(ANode: PTyTreeNode): Integer;
begin
  Result := StackRoot;
  if Assigned(ANode) and (ANode <> StackTree.RootNode) then
    Result := PLineIndex(StackTree.GetNodeData(ANode))^;
end;

function TTyRunDebugFrame.LevelOf(ALine: Integer): Integer;
begin
  Result := 0;
  while FStack.Lines[ALine].Parent <> StackRoot do
  begin
    ALine := FStack.Lines[ALine].Parent;
    Inc(Result);
  end;
end;

function TTyRunDebugFrame.StackNode(ALine: Integer): PTyTreeNode;
begin
  Result := StackTree.GetFirstVisibleNoInit;
  while Assigned(Result) do
  begin
    StackTree.InitNode(Result);
    if LineOf(Result) = ALine then
      Exit;
    Result := StackTree.GetNextVisibleNoInit(Result);
  end;
end;

procedure TTyRunDebugFrame.RebuildStack;
var
  Index, Left_, Top_: Integer;
  IsLevelled: Boolean;
  Chosen: string;
  Found: PTyTreeNode;
begin
  Chosen := FFocusedKey;
  Left_ := StackTree.ScrolledLeft;
  Top_ := StackTree.ScrolledTop;
  IsLevelled := False;
  for Index := 0 to High(FStack.Lines) do
    IsLevelled := IsLevelled or FStack.Lines[Index].CanOpen;
  FIsFilling := True;
  StackTree.BeginUpdate;
  try
    StackTree.ShowRoot := IsLevelled;
    StackTree.RootNodeCount := 0;
    StackTree.RootNodeCount := FStack.ChildrenOf(StackRoot);
    for Index := 0 to High(FStack.Lines) do
      if (Chosen <> '') and (FStack.Lines[Index].Key = Chosen) then
      begin
        Found := StackNode(Index);
        if not Assigned(Found) then
          Break;
        StackTree.FocusedNode := Found;
        StackTree.NodeSelected[Found] := True;
        Break;
      end;
  finally
    StackTree.EndUpdate;
    FIsFilling := False;
  end;
  StackTree.ScrolledLeft := Left_;
  StackTree.ScrolledTop := Top_;
end;

procedure TTyRunDebugFrame.RenderStack;
begin
  if not Assigned(FStack) then
    Exit;
  if FStackShape <> FStack.Shape then
  begin
    FStackShape := FStack.Shape;
    RebuildStack;
  end
  else if FStackRevision <> FStack.Revision then
    StackTree.Invalidate;
  FStackRevision := FStack.Revision;
end;

procedure TTyRunDebugFrame.HandleInitStackLine(Sender: TTyCustomTreeView;
  ParentNode, Node: PTyTreeNode; var InitStates: TTyNodeInitStates);
var
  Line: Integer;
begin
  Line := FStack.Child(LineOf(ParentNode), Node^.Index);
  PLineIndex(StackTree.GetNodeData(Node))^ := Line;
  if (Line < 0) or not FStack.Lines[Line].CanOpen then
    Exit;
  Include(InitStates, ivsHasChildren);
  if FStack.Lines[Line].IsOpen then
    Include(InitStates, ivsExpanded);
end;

procedure TTyRunDebugFrame.HandleInitStackLines(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; var ChildCount: Cardinal);
begin
  ChildCount := FStack.ChildrenOf(LineOf(Node));
end;

procedure TTyRunDebugFrame.HandleStackExpanding(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; var Allowed: Boolean);
begin
  if FIsFilling then
    Exit;
  FStack.SetOpen(LineOf(Node), True);
  FStackShape := FStack.Shape;
  if Assigned(FOnStackOpened) then
    FOnStackOpened(Self);
end;

procedure TTyRunDebugFrame.HandleStackCollapsed(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  if FIsFilling then
    Exit;
  FStack.SetOpen(LineOf(Node), False);
  FStackShape := FStack.Shape;
end;

procedure TTyRunDebugFrame.HandleStackFocus(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  if FIsFilling then
    Exit;
  FFocusedKey := '';
  if (LineOf(Node) >= 0) and (LineOf(Node) < StackCount) then
    FFocusedKey := FStack.Lines[LineOf(Node)].Key;
end;

function TTyRunDebugFrame.StackCount: Integer;
begin
  Result := 0;
  if Assigned(FStack) then
    Result := Length(FStack.Lines);
end;

function TTyRunDebugFrame.GetSelectedFrame: Integer;
var
  Index: Integer;
begin
  Result := -1;
  for Index := 0 to StackCount - 1 do
    if FStack.Lines[Index].IsChosen then
      Exit(FStack.Lines[Index].Frame);
end;

function TTyRunDebugFrame.StackCellText(ACol, ARow: Integer): string;
begin
  Result := '';
  if (ARow < 0) or (ARow >= StackCount) then
    Exit;
  if ACol = 0 then
    Exit(OneLine(FStack.Lines[ARow].Name));
  Result := OneLine(FStack.Lines[ARow].Place);
end;

procedure TTyRunDebugFrame.HandleStackText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; TextType: TTyVSTTextType;
  var CellText: string);
begin
  CellText := StackCellText(Column, LineOf(Node));
end;

procedure TTyRunDebugFrame.HandleStackPaint(Sender: TTyCustomTreeView;
  const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
  TextType: TTyVSTTextType);
var
  Line: Integer;
begin
  Line := LineOf(Node);
  if (Line < 0) or (Line >= StackCount) then
    Exit;
  if FStack.Lines[Line].IsChosen then
    TargetCanvas.Font.Style := [fsBold]
  else if not FStack.Lines[Line].HasSource then
    TargetCanvas.Font.Color := ThemeTokenColor('--inspector-fixed');
end;

procedure TTyRunDebugFrame.ChooseFrame(ANode: PTyTreeNode);
var
  Line: Integer;
begin
  Line := LineOf(ANode);
  if (Line < 0) or (Line >= StackCount) or
    FStack.Lines[Line].IsWaiting then
    Exit;
  if FStack.Lines[Line].Kind in [slkExternal, slkSystem] then
  begin
    StackTree.Expanded[ANode] := not StackTree.Expanded[ANode];
    Exit;
  end;
  if Assigned(FOnChooseFrame) then
    FOnChooseFrame(FStack.Lines[Line].Thread, FStack.Lines[Line].Frame);
end;

procedure TTyRunDebugFrame.HandleStackDblClick(Sender: TTyCustomTreeView;
  Node: PTyTreeNode);
begin
  ChooseFrame(Node);
end;

procedure TTyRunDebugFrame.HandleStackKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then
    Exit;
  Key := 0;
  ChooseFrame(StackTree.FocusedNode);
end;

procedure TTyRunDebugFrame.HandleRowHint(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; var HintText: string);
var
  Row: Integer;
begin
  HintText := '';
  Row := RowOf(Sender, Node);
  if Sender = StackTree then
    Row := LineOf(Node);
  if (Row < 0) or (Column < 0) then
    Exit;
  if Sender = StackTree then
    HintText := StackCellText(Column, Row)
  else
    HintText := BreakpointCellText(Column, Row);
  if (Column = 0) and (Sender = BreakpointsTree) and
    (Row <= High(FRows)) then
    HintText := FRows[Row].Path;
  Canvas.Font := StackTree.Font;
  if (Sender = StackTree) and (Canvas.TextWidth(HintText) <=
    MulDiv(StackTree.Header.Columns[Column].Width, Font.PixelsPerInch,
    96) - CellPadding) then
    HintText := '';
end;

procedure TTyRunDebugFrame.FitTree(ATree: TTyTreeView; AColumn: Integer);
var
  Count, Room, Row, Widest: Integer;

  function Text: string;
  begin
    if ATree = StackTree then
      Result := StackCellText(AColumn, Row)
    else
      Result := BreakpointCellText(AColumn, Row);
  end;

begin
  Canvas.Font := ATree.Font;
  Widest := Canvas.TextWidth(ATree.Header.Columns[AColumn].Text);
  Count := ATree.RootNodeCount;
  if ATree = StackTree then
    Count := StackCount;
  for Row := 0 to Count - 1 do
  begin
    Room := Canvas.TextWidth(Text);
    if (ATree = StackTree) and (AColumn = 0) then
      Room := Room + (LevelOf(Row) + Ord(StackTree.ShowRoot)) *
        StackTree.Indent;
    if (ATree = BreakpointsTree) and (AColumn = 0) then
      Room := Room + CheckRoom;
    if Room > Widest then
      Widest := Room;
  end;
  ATree.Header.Columns[AColumn].Width := MulDiv(Widest + CellPadding, 96,
    Font.PixelsPerInch);
  HandleColumns(ATree);
end;

procedure TTyRunDebugFrame.HandleHeaderDblClick(Sender: TObject);
var
  Column: Integer;
  Part: TTyTreeHitPart;
  Place: TPoint;
  Tree: TTyTreeView;
begin
  Tree := Sender as TTyTreeView;
  Place := Tree.ScreenToClient(Mouse.CursorPos);
  if Tree.GetHeaderHitAt(Place.X, Place.Y, Part, Column) and
    (Part = hpHeaderDivider) then
    FitTree(Tree, Column);
end;

procedure TTyRunDebugFrame.HandleTreeColumn(Sender: TTyCustomTreeView;
  Column: Integer);
begin
  HandleColumns(Sender);
end;

procedure TTyRunDebugFrame.HandleColumns(Sender: TObject);
begin
  if Assigned(FOnColumns) then
    FOnColumns(Self);
end;

function WidthsOf(ATree: TTyTreeView): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to ATree.Header.Columns.Count - 1 do
  begin
    if Index > 0 then
      Result := Result + ',';
    Result := Result + IntToStr(ATree.Header.Columns[Index].Width);
  end;
end;

procedure ApplyWidths(ATree: TTyTreeView; const AWidths: string);
var
  Index, Width_: Integer;
  Parts: TStringArray;
begin
  Parts := AWidths.Split([',']);
  if Length(Parts) <> ATree.Header.Columns.Count then
    Exit;
  for Index := 0 to High(Parts) do
    if TryStrToInt(Parts[Index], Width_) and (Width_ > 0) then
      ATree.Header.Columns[Index].Width := Width_;
end;

function TTyRunDebugFrame.GetColumns: string;
begin
  Result := FLocals.Widths + WidthMark + FWatch.Widths + WidthMark +
    WidthsOf(StackTree) + WidthMark + WidthsOf(BreakpointsTree);
end;

procedure TTyRunDebugFrame.SetColumns(const AColumns: string);
var
  Parts: TStringArray;
begin
  Parts := AColumns.Split([WidthMark]);
  if Length(Parts) <> 4 then
    Exit;
  FLocals.Widths := Parts[0];
  FWatch.Widths := Parts[1];
  ApplyWidths(StackTree, Parts[2]);
  ApplyWidths(BreakpointsTree, Parts[3]);
end;

end.
