unit tyfpcode.ui.debugframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, tyControls.Frame,
  tyControls.ToolBar, tyControls.GlyphButtons, tyControls.TyLabel,
  tyControls.Accordion, tyControls.ExPanel, tyControls.Alert,
  tyControls.Menu, tyControls.TreeView, tyControls.Columns,
  tyfpcode.debug.payload, tyfpcode.debug.valuetree,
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
  TTyChosenRowEvent = procedure(AIndex: Integer) of object;

  TTyRunDebugFrame = class(TTyFrame)
    DebugToolBar: TTyToolBar;
    StartButton: TTySpeedButton;
    PauseButton: TTySpeedButton;
    StepOverButton: TTySpeedButton;
    StepIntoButton: TTySpeedButton;
    StepOutButton: TTySpeedButton;
    DebugStopButton: TTySpeedButton;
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
  private
    FFrames: TTyDebugFrames;
    FIsFilling: Boolean;
    FLocals: TTyValuesFrame;
    FOnBreakpointCheck: TTyBreakpointCheckEvent;
    FOnBreakpointGo: TNotifyEvent;
    FOnChooseFrame: TTyChosenRowEvent;
    FOnColumns: TNotifyEvent;
    FRows: TTyBreakpointRows;
    FSelectedFrame: Integer;
    FWatch: TTyValuesFrame;
    function AddValues(const AName: string;
      ASection: TTyExPanel): TTyValuesFrame;
    function RowOf(ATree: TTyCustomTreeView; ANode: PTyTreeNode): Integer;
    procedure ChooseFrame(ANode: PTyTreeNode);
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
    procedure ShowFrames(const AFrames: TTyDebugFrames; ASelected: Integer);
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
    property Columns: string read GetColumns write SetColumns;
    property Locals: TTyValuesFrame read FLocals;
    property SelectedFrame: Integer read FSelectedFrame;
    property Watch: TTyValuesFrame read FWatch;
    property OnBreakpointCheck: TTyBreakpointCheckEvent
      read FOnBreakpointCheck write FOnBreakpointCheck;
    property OnBreakpointGo: TNotifyEvent read FOnBreakpointGo
      write FOnBreakpointGo;
    property OnChooseFrame: TTyChosenRowEvent read FOnChooseFrame
      write FOnChooseFrame;
    property OnColumns: TNotifyEvent read FOnColumns write FOnColumns;
  end;

resourcestring
  DebugStackPlaceFormat = '%s:%d';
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
  FLocals := AddValues('LocalsView', LocalsSection);
  FWatch := AddValues('WatchView', WatchSection);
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
end;

procedure TTyRunDebugFrame.Render;
begin
  FLocals.Render;
  FWatch.Render;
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

procedure TTyRunDebugFrame.ShowFrames(const AFrames: TTyDebugFrames;
  ASelected: Integer);
begin
  FFrames := Copy(AFrames);
  FSelectedFrame := ASelected;
  if StackTree.RootNodeCount <> Cardinal(Length(FFrames)) then
    StackTree.RootNodeCount := Length(FFrames);
  StackTree.Invalidate;
end;

function TTyRunDebugFrame.StackCount: Integer;
begin
  Result := Length(FFrames);
end;

function TTyRunDebugFrame.StackCellText(ACol, ARow: Integer): string;
begin
  Result := '';
  if (ARow < 0) or (ARow > High(FFrames)) then
    Exit;
  if ACol = 0 then
    Exit(OneLine(FFrames[ARow].FunctionName));
  Result := ExtractFileName(FFrames[ARow].FileName);
  if FFrames[ARow].Line > 0 then
    Result := Format(DebugStackPlaceFormat, [Result, FFrames[ARow].Line]);
end;

procedure TTyRunDebugFrame.HandleStackText(Sender: TTyCustomTreeView;
  Node: PTyTreeNode; Column: Integer; TextType: TTyVSTTextType;
  var CellText: string);
begin
  CellText := StackCellText(Column, RowOf(Sender, Node));
end;

procedure TTyRunDebugFrame.HandleStackPaint(Sender: TTyCustomTreeView;
  const TargetCanvas: TCanvas; Node: PTyTreeNode; Column: Integer;
  TextType: TTyVSTTextType);
var
  Row: Integer;
begin
  Row := RowOf(Sender, Node);
  if (Row < 0) or (Row > High(FFrames)) then
    Exit;
  if Row = FSelectedFrame then
    TargetCanvas.Font.Style := [fsBold]
  else if FFrames[Row].FileName = '' then
    TargetCanvas.Font.Color := ThemeTokenColor('--inspector-fixed');
end;

procedure TTyRunDebugFrame.ChooseFrame(ANode: PTyTreeNode);
var
  Row: Integer;
begin
  Row := RowOf(StackTree, ANode);
  if (Row >= 0) and (Row <= High(FFrames)) and
    Assigned(FOnChooseFrame) then
    FOnChooseFrame(Row);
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
  for Row := 0 to Count - 1 do
  begin
    Room := Canvas.TextWidth(Text);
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
