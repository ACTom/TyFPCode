unit tyfpcode.ui.differenceframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Graphics, StdCtrls, tyControls.Frame,
  tyControls.Panel, tyControls.TyLabel, tyControls.GlyphButtons,
  tyControls.Grid, tyControls.Columns, tyControls.ScrollBar,
  tyControls.Empty, tyControls.Painter, tyfpcode.app.repository,
  tyfpcode.ui.codelines, tyfpcode.vcs.comparison;

type
  TTyOpenLineEvent = procedure(const APath: string; ALine: Integer) of object;
  TTyChangeEvent = procedure(ADifference: TTyDifference;
    AChange: Integer) of object;

  TTyDifferenceFrame = class(TTyFrame)
    Bar: TTyPanel;
    TitleLabel: TTyLabel;
    CountLabel: TTyLabel;
    PreviousButton: TTySpeedButton;
    NextButton: TTySpeedButton;
    StageButton: TTySpeedButton;
    OpenButton: TTySpeedButton;
    LinesGrid: TTyDrawGrid;
    TextBar: TTyScrollBar;
    Message_: TTyEmpty;
  private
    FChange: Integer;
    FDifference: TTyDifference;
    FLeft: TTyCodeLines;
    FLook: TTyCodeLook;
    FOnOpen: TTyOpenLineEvent;
    FOnStage: TTyChangeEvent;
    FPartsChange: array[0..1] of TTyCodeParts;
    FPartsRow: Integer;
    FRight: TTyCodeLines;
    FSeen: QWord;
    function LeftLine(ALine: Integer): UnicodeString;
    function RightLine(ALine: Integer): UnicodeString;
    function PartsOf(ARow, ASide: Integer): TTyCodeParts;
    function RowTone(const ARow: TTyComparedRow; ASide: Integer): string;
    procedure Fit;
    procedure HandleDrawCell(Sender: TObject; ACol, ARow: Integer;
      const ARect: TRect; APainter: TTyPainter; var AHandled: Boolean);
    procedure HandleGridDblClick(Sender: TObject);
    procedure HandleGridKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleGridMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleGridResize(Sender: TObject);
    procedure HandleNextClick(Sender: TObject);
    procedure HandleOpenClick(Sender: TObject);
    procedure HandlePreviousClick(Sender: TObject);
    procedure HandleStageClick(Sender: TObject);
    procedure HandleTextBarChange(Sender: TObject);
    procedure OpenAt(ARow: Integer);
    procedure Render;
    procedure Say(const AText: string);
    procedure ShowChange(AChange: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ADifference: TTyDifference);
    procedure Poll;
    procedure SetCodeFont(const AName: string; ASize: Integer);
    procedure Step(AForward: Boolean);
    function CanStep(AForward: Boolean): Boolean;
    function RowTexts: string;
    property Change: Integer read FChange;
    property Difference: TTyDifference read FDifference;
    property OnOpen: TTyOpenLineEvent read FOnOpen write FOnOpen;
    property OnStage: TTyChangeEvent read FOnStage write FOnStage;
  end;

resourcestring
  DifferenceReading = 'Reading the file...';
  DifferenceNone = 'There is no difference.';
  DifferenceLineEnds = 'Only the line ends differ.';
  DifferenceBinary = 'The file is not text, so its lines cannot be compared.';
  DifferenceCountFormat = 'Change %d of %d';
  DifferenceCountOne = '1 change';
  DifferenceCountMany = '%d changes';
  DifferenceSideFormat = '%s  -  %s';
  DifferenceSideHead = 'last commit';
  DifferenceSideIndex = 'index';
  DifferenceSideWorkingTree = 'working tree';
  DifferenceSideNothing = 'nothing';
  DifferenceStage = 'Stage Change';
  DifferenceUnstage = 'Unstage Change';
  DifferenceTitleFormat = '%s:  %s  >  %s';

implementation

uses
  Forms, LCLType, LCLIntf, tyControls.Icons.Lucide,
  tyfpcode.core.lexer, tyfpcode.ui.theme;

{$R *.lfm}

const
  ColLeftNumber = 0;
  ColLeftText = 1;
  ColRightNumber = 2;
  ColRightText = 3;
  NumberWidth = 52;
  RowsAbove = 6;

constructor TTyDifferenceFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLeft := TTyCodeLines.Create;
  FRight := TTyCodeLines.Create;
  FLook := TTyCodeLook.Create;
  FChange := NoChange;
  FPartsRow := -1;
  PreviousButton.IconFont := TyLucideFont;
  NextButton.IconFont := TyLucideFont;
  StageButton.IconFont := TyLucideFont;
  OpenButton.IconFont := TyLucideFont;
  LinesGrid.OnDrawCell := @HandleDrawCell;
  LinesGrid.OnDblClick := @HandleGridDblClick;
  LinesGrid.OnKeyDown := @HandleGridKeyDown;
  LinesGrid.OnMouseDown := @HandleGridMouseDown;
  LinesGrid.OnResize := @HandleGridResize;
  PreviousButton.OnClick := @HandlePreviousClick;
  NextButton.OnClick := @HandleNextClick;
  StageButton.OnClick := @HandleStageClick;
  OpenButton.OnClick := @HandleOpenClick;
  TextBar.OnChange := @HandleTextBarChange;
end;

destructor TTyDifferenceFrame.Destroy;
begin
  FLook.Free;
  FRight.Free;
  FLeft.Free;
  inherited Destroy;
end;

procedure TTyDifferenceFrame.SetCodeFont(const AName: string;
  ASize: Integer);
begin
  FLook.Renew(AName, ASize);
  LinesGrid.Font.Name := AName;
  LinesGrid.Font.Size := ASize;
  LinesGrid.DefaultRowHeight := ASize * 2;
  LinesGrid.Invalidate;
end;

function TTyDifferenceFrame.LeftLine(ALine: Integer): UnicodeString;
begin
  Result := LineText(FDifference.Comparison.Left, ALine);
end;

function TTyDifferenceFrame.RightLine(ALine: Integer): UnicodeString;
begin
  Result := LineText(FDifference.Comparison.Right, ALine);
end;

procedure TTyDifferenceFrame.Bind(ADifference: TTyDifference);
begin
  if ADifference = FDifference then
    Exit;
  FDifference := ADifference;
  FChange := NoChange;
  FSeen := High(QWord);
  FLeft.Show(nil, 0, @LeftLine);
  FRight.Show(nil, 0, @RightLine);
  LinesGrid.RowCount := 0;
  Poll;
end;

procedure TTyDifferenceFrame.Say(const AText: string);
begin
  Message_.Description := AText;
  Message_.Visible := AText <> '';
  LinesGrid.Visible := AText = '';
  TextBar.Visible := False;
end;

function SideName(const ARevision: string; AMissing: Boolean): string;
begin
  if AMissing or (ARevision = RevisionNothing) then
    Result := DifferenceSideNothing
  else if ARevision = RevisionHead then
    Result := DifferenceSideHead
  else if ARevision = RevisionIndex then
    Result := DifferenceSideIndex
  else if ARevision = RevisionWorkingTree then
    Result := DifferenceSideWorkingTree
  else
    Result := Copy(ARevision, 1, 8);
end;

procedure TTyDifferenceFrame.Poll;
begin
  if not Assigned(FDifference) or (FDifference.Revision = FSeen) then
    Exit;
  FSeen := FDifference.Revision;
  Render;
end;

procedure TTyDifferenceFrame.Render;
var
  Changes, FirstRow: Integer;
  Lexer: TTyLineLexer;
begin
  FPartsRow := -1;
  TitleLabel.Caption := Format(DifferenceTitleFormat, [FDifference.Spec.Path,
    SideName(FDifference.Spec.Left, FDifference.Left.Missing),
    SideName(FDifference.Spec.Right, FDifference.Right.Missing)]);
  Changes := Length(FDifference.Comparison.Changes);
  if StageButton.Visible <>
    (FDifference.CanStage or FDifference.CanUnstage) then
  begin
    StageButton.Visible := not StageButton.Visible;
    StageButton.Left := OpenButton.Left - 1;
  end;
  if FDifference.CanUnstage then
    StageButton.Caption := DifferenceUnstage
  else
    StageButton.Caption := DifferenceStage;
  PreviousButton.Enabled := Changes > 0;
  NextButton.Enabled := Changes > 0;
  CountLabel.Caption := '';
  if FDifference.Failure <> '' then
    Say(FDifference.Failure)
  else if not FDifference.Ready then
    Say(DifferenceReading)
  else if FDifference.Comparison.Left.Binary or
    FDifference.Comparison.Right.Binary then
    Say(DifferenceBinary)
  else if (Changes = 0) and FDifference.Comparison.LineEndsDiffer then
    Say(DifferenceLineEnds)
  else if Changes = 0 then
    Say(DifferenceNone)
  else
  begin
    Say('');
    Lexer := LineLexerForFile(FDifference.Spec.Path);
    FLeft.Show(Lexer, Length(FDifference.Comparison.Left.Lines), @LeftLine);
    FRight.Show(Lexer, Length(FDifference.Comparison.Right.Lines),
      @RightLine);
    FirstRow := LinesGrid.TopRow;
    LinesGrid.RowCount := Length(FDifference.Comparison.Rows);
    Fit;
    if FChange = NoChange then
      ShowChange(0)
    else
    begin
      if FChange >= Changes then
        FChange := Changes - 1;
      LinesGrid.TopRow := FirstRow;
      ShowChange(FChange);
    end;
  end;
  LinesGrid.Invalidate;
end;

procedure TTyDifferenceFrame.Fit;
var
  Column, Room, Shown: Integer;
  Longest: Integer;
begin
  if LinesGrid.Header.Columns.Count < 4 then
    Exit;
  Room := MulDiv(LinesGrid.ClientWidth, 96, ScreenInfo.PixelsPerInchX) -
    2 * NumberWidth - 18;
  if Room < 40 then
    Room := 40;
  for Column := ColLeftNumber to ColRightText do
    if Column in [ColLeftNumber, ColRightNumber] then
      LinesGrid.ColWidths[Column] := NumberWidth
    else
      LinesGrid.ColWidths[Column] := Room div 2;
  Longest := FLeft.Longest;
  if FRight.Longest > Longest then
    Longest := FRight.Longest;
  Shown := Room div 2 div ((FLook.FontSize * 3 + 2) div 4 + 1);
  TextBar.PageSize := Shown;
  if Longest + 2 > Shown then
    TextBar.Max := Longest + 2
  else
    TextBar.Max := Shown;
  TextBar.Visible := Longest + 2 > Shown;
  if not TextBar.Visible then
    TextBar.Position := 0;
end;

function TTyDifferenceFrame.RowTone(const ARow: TTyComparedRow;
  ASide: Integer): string;
begin
  if ARow.Change = NoChange then
    Exit('--code-bg');
  if ASide = 0 then
  begin
    Result := '--diff-removed-bg';
    if ARow.Left = NoLine then
      Result := '--diff-empty-bg';
  end
  else
  begin
    Result := '--diff-added-bg';
    if ARow.Right = NoLine then
      Result := '--diff-empty-bg';
  end;
end;

function TTyDifferenceFrame.PartsOf(ARow, ASide: Integer): TTyCodeParts;
var
  Found: array[0..1] of TTyTextParts;
  Index, Side: Integer;
  Row: TTyComparedRow;
begin
  Row := FDifference.Comparison.Rows[ARow];
  if (Row.Left = NoLine) or (Row.Right = NoLine) then
    Exit(nil);
  if FPartsRow <> ARow then
  begin
    FPartsRow := ARow;
    ChangedParts(FLeft.Text(Row.Left), FRight.Text(Row.Right), Found[0],
      Found[1]);
    for Side := 0 to 1 do
    begin
      FPartsChange[Side] := nil;
      SetLength(FPartsChange[Side], Length(Found[Side]));
      for Index := 0 to High(Found[Side]) do
      begin
        FPartsChange[Side][Index].Start := Found[Side][Index].Start;
        FPartsChange[Side][Index].Length := Found[Side][Index].Length;
      end;
    end;
  end;
  Result := FPartsChange[ASide];
end;

procedure TTyDifferenceFrame.HandleDrawCell(Sender: TObject; ACol,
  ARow: Integer; const ARect: TRect; APainter: TTyPainter;
  var AHandled: Boolean);
var
  Line, Side: Integer;
  Lines: TTyCodeLines;
  Mark: TRect;
  Parts: TTyCodeParts;
  Row: TTyComparedRow;
  Tone: string;
begin
  AHandled := True;
  if not Assigned(FDifference) or
    (ARow > High(FDifference.Comparison.Rows)) then
    Exit;
  Row := FDifference.Comparison.Rows[ARow];
  Side := Ord(ACol >= ColRightNumber);
  FLook.Fill(APainter, ARect, ThemeTokenColor(RowTone(Row, Side)));
  Line := Row.Left;
  Lines := FLeft;
  Tone := '--diff-removed-word-bg';
  if Side = 1 then
  begin
    Line := Row.Right;
    Lines := FRight;
    Tone := '--diff-added-word-bg';
  end;
  if ACol in [ColLeftNumber, ColRightNumber] then
  begin
    if Line <> NoLine then
      FLook.DrawNumber(APainter, ARect, Line + 1);
    if (Row.Change <> NoChange) and (Row.Change = FChange) then
    begin
      Mark := ARect;
      Mark.Right := Mark.Left + APainter.Scale(3);
      FLook.Fill(APainter, Mark, ThemeTokenColor('--accent'));
    end;
    Exit;
  end;
  if Line = NoLine then
    Exit;
  Parts := nil;
  if Row.Change <> NoChange then
    Parts := PartsOf(ARow, Side);
  FLook.DrawLine(APainter, ARect, Lines, Line, TextBar.Position, Parts,
    ThemeTokenColor(Tone));
end;

procedure TTyDifferenceFrame.ShowChange(AChange: Integer);
var
  First, Last: Integer;
begin
  if not Assigned(FDifference) or (AChange < 0) or
    (AChange > High(FDifference.Comparison.Changes)) then
    Exit;
  FChange := AChange;
  First := RowOfChange(FDifference.Comparison, AChange);
  Last := First;
  while (Last < High(FDifference.Comparison.Rows)) and
    (FDifference.Comparison.Rows[Last + 1].Change = AChange) do
    Inc(Last);
  if (First < LinesGrid.TopRow) or
    (Last >= LinesGrid.TopRow + LinesGrid.VisibleRowCount) then
  begin
    if First > RowsAbove then
      LinesGrid.TopRow := First - RowsAbove
    else
      LinesGrid.TopRow := 0;
  end;
  CountLabel.Caption := Format(DifferenceCountFormat, [AChange + 1,
    Length(FDifference.Comparison.Changes)]);
  LinesGrid.Invalidate;
end;

function TTyDifferenceFrame.CanStep(AForward: Boolean): Boolean;
begin
  Result := Assigned(FDifference) and FDifference.Ready and
    (Length(FDifference.Comparison.Changes) > 0);
  if Result and AForward then
    Result := FChange < High(FDifference.Comparison.Changes)
  else if Result then
    Result := FChange > 0;
end;

procedure TTyDifferenceFrame.Step(AForward: Boolean);
begin
  if not CanStep(AForward) then
    Exit;
  if AForward then
    ShowChange(FChange + 1)
  else
    ShowChange(FChange - 1);
end;

procedure TTyDifferenceFrame.HandleNextClick(Sender: TObject);
begin
  Step(True);
end;

procedure TTyDifferenceFrame.HandlePreviousClick(Sender: TObject);
begin
  Step(False);
end;

procedure TTyDifferenceFrame.HandleStageClick(Sender: TObject);
begin
  if Assigned(FOnStage) and Assigned(FDifference) and
    (FChange <> NoChange) then
    FOnStage(FDifference, FChange);
end;

procedure TTyDifferenceFrame.OpenAt(ARow: Integer);
var
  Line: Integer;
begin
  if not Assigned(FOnOpen) or not Assigned(FDifference) then
    Exit;
  Line := 0;
  if (ARow >= 0) and (ARow <= High(FDifference.Comparison.Rows)) then
  begin
    while (ARow > 0) and
      (FDifference.Comparison.Rows[ARow].Right = NoLine) do
      Dec(ARow);
    Line := FDifference.Comparison.Rows[ARow].Right;
    if Line = NoLine then
      Line := 0;
  end;
  FOnOpen(FDifference.Spec.Path, Line + 1);
end;

procedure TTyDifferenceFrame.HandleOpenClick(Sender: TObject);
begin
  if Assigned(FDifference) and (FChange <> NoChange) then
    OpenAt(RowOfChange(FDifference.Comparison, FChange))
  else
    OpenAt(-1);
end;

procedure TTyDifferenceFrame.HandleGridMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Row: Integer;
begin
  Row := LinesGrid.CellAt(X, Y).Row;
  if Assigned(FDifference) and (Row >= 0) and
    (Row <= High(FDifference.Comparison.Rows)) and
    (FDifference.Comparison.Rows[Row].Change <> NoChange) then
    ShowChange(FDifference.Comparison.Rows[Row].Change);
end;

procedure TTyDifferenceFrame.HandleGridDblClick(Sender: TObject);
var
  Place: TPoint;
begin
  Place := LinesGrid.ScreenToClient(Mouse.CursorPos);
  OpenAt(LinesGrid.CellAt(Place.X, Place.Y).Row);
end;

procedure TTyDifferenceFrame.HandleGridKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    HandleOpenClick(nil);
  end
  else if (Key in [VK_LEFT, VK_RIGHT]) and (Shift = []) then
  begin
    TextBar.Position := TextBar.Position + 4 * (2 * Ord(Key = VK_RIGHT) - 1);
    Key := 0;
  end;
end;

procedure TTyDifferenceFrame.HandleGridResize(Sender: TObject);
begin
  Fit;
end;

procedure TTyDifferenceFrame.HandleTextBarChange(Sender: TObject);
begin
  LinesGrid.Invalidate;
end;

function TTyDifferenceFrame.RowTexts: string;
var
  Row: TTyComparedRow;
begin
  Result := '';
  if not Assigned(FDifference) or not LinesGrid.Visible then
    Exit(Message_.Description);
  for Row in FDifference.Comparison.Rows do
    if Row.Change <> NoChange then
      Result := Result + UTF8Encode(FLeft.Text(Row.Left)) + '>' +
        UTF8Encode(FRight.Text(Row.Right)) + '|';
end;

end.
