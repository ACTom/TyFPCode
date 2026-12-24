unit tyfpcode.ui.blameframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Graphics, tyControls.Frame,
  tyControls.Grid, tyControls.Columns, tyControls.ScrollBar,
  tyControls.Empty, tyControls.Painter, tyfpcode.app.repository,
  tyfpcode.ui.codelines, tyfpcode.ui.differenceframe;

type
  TTyBlamedCommitEvent = procedure(const APath, ACommit: string) of object;

  TTyBlameFrame = class(TTyFrame)
    LinesGrid: TTyDrawGrid;
    TextBar: TTyScrollBar;
    Message_: TTyEmpty;
  private
    FBlamed: TTyBlamed;
    FLines: TTyCodeLines;
    FLook: TTyCodeLook;
    FOnCommit: TTyBlamedCommitEvent;
    FOnOpen: TTyOpenLineEvent;
    FSeen: QWord;
    function LineAt(ALine: Integer): UnicodeString;
    procedure Fit;
    procedure HandleDrawCell(Sender: TObject; ACol, ARow: Integer;
      const ARect: TRect; APainter: TTyPainter; var AHandled: Boolean);
    procedure HandleGridMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure HandleGridDblClick(Sender: TObject);
    procedure HandleGridMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure HandleGridResize(Sender: TObject);
    procedure HandleTextBarChange(Sender: TObject);
    procedure Render;
    procedure Say(const AText: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ABlamed: TTyBlamed);
    procedure ChooseCommitAt(ALine: Integer);
    procedure GoToLine(ALine: Integer);
    procedure Poll;
    procedure SetCodeFont(const AName: string; ASize: Integer);
    function NoteAt(ALine: Integer): string;
    property Blamed: TTyBlamed read FBlamed;
    property OnCommit: TTyBlamedCommitEvent read FOnCommit write FOnCommit;
    property OnOpen: TTyOpenLineEvent read FOnOpen write FOnOpen;
  end;

resourcestring
  BlameReading = 'Reading who changed each line...';
  BlameEmpty = 'The file is empty.';
  BlameNotCommitted = 'Not committed yet';
  BlameNoteFormat = '%s  %s  %s';

implementation

uses
  Forms, LCLType, LCLIntf, tyfpcode.core.lexer, tyfpcode.ui.theme,
  tyfpcode.vcs.gitlog;

{$R *.lfm}

const
  ColNote = 0;
  ColNumber = 1;
  ColText = 2;
  NoteWidth = 300;
  NumberWidth = 52;

constructor TTyBlameFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLines := TTyCodeLines.Create;
  FLook := TTyCodeLook.Create;
  LinesGrid.OnDrawCell := @HandleDrawCell;
  LinesGrid.OnMouseMove := @HandleGridMouseMove;
  LinesGrid.OnDblClick := @HandleGridDblClick;
  LinesGrid.OnMouseDown := @HandleGridMouseDown;
  LinesGrid.OnResize := @HandleGridResize;
  TextBar.OnChange := @HandleTextBarChange;
end;

destructor TTyBlameFrame.Destroy;
begin
  FLook.Free;
  FLines.Free;
  inherited Destroy;
end;

procedure TTyBlameFrame.SetCodeFont(const AName: string; ASize: Integer);
begin
  FLook.Renew(AName, ASize);
  LinesGrid.Font.Name := AName;
  LinesGrid.Font.Size := ASize;
  LinesGrid.DefaultRowHeight := ASize * 2;
  LinesGrid.Invalidate;
end;

function TTyBlameFrame.LineAt(ALine: Integer): UnicodeString;
begin
  Result := FBlamed.Blame.Lines[ALine].Text;
end;

procedure TTyBlameFrame.Say(const AText: string);
begin
  Message_.Description := AText;
  Message_.Visible := AText <> '';
  LinesGrid.Visible := AText = '';
  TextBar.Visible := False;
end;

procedure TTyBlameFrame.Bind(ABlamed: TTyBlamed);
begin
  if ABlamed = FBlamed then
    Exit;
  FBlamed := ABlamed;
  FSeen := High(QWord);
  LinesGrid.RowCount := 0;
  Poll;
end;

procedure TTyBlameFrame.Poll;
begin
  if not Assigned(FBlamed) or (FBlamed.Revision = FSeen) then
    Exit;
  FSeen := FBlamed.Revision;
  Render;
end;

procedure TTyBlameFrame.Render;
begin
  if FBlamed.Failure <> '' then
    Say(FBlamed.Failure)
  else if not FBlamed.Ready then
    Say(BlameReading)
  else if Length(FBlamed.Blame.Lines) = 0 then
    Say(BlameEmpty)
  else
  begin
    Say('');
    FLines.Show(LineLexerForFile(FBlamed.Path),
      Length(FBlamed.Blame.Lines), @LineAt);
    LinesGrid.RowCount := Length(FBlamed.Blame.Lines);
    Fit;
  end;
  LinesGrid.Invalidate;
end;

procedure TTyBlameFrame.Fit;
var
  Room, Shown: Integer;
begin
  Room := MulDiv(LinesGrid.ClientWidth, 96, ScreenInfo.PixelsPerInchX) -
    NoteWidth - NumberWidth - 18;
  if Room < 40 then
    Room := 40;
  LinesGrid.ColWidths[ColNote] := NoteWidth;
  LinesGrid.ColWidths[ColNumber] := NumberWidth;
  LinesGrid.ColWidths[ColText] := Room;
  Shown := Room div ((FLook.FontSize * 3 + 2) div 4 + 1);
  TextBar.PageSize := Shown;
  TextBar.Max := Shown;
  if FLines.Longest + 2 > Shown then
    TextBar.Max := FLines.Longest + 2;
  TextBar.Visible := FLines.Longest + 2 > Shown;
  if not TextBar.Visible then
    TextBar.Position := 0;
end;

function TTyBlameFrame.NoteAt(ALine: Integer): string;
var
  Commit: TTyCommit;
begin
  Result := '';
  if not Assigned(FBlamed) or (ALine < 0) or
    (ALine > High(FBlamed.Blame.Lines)) then
    Exit;
  if FBlamed.Blame.Lines[ALine].Commit = NoCommitYet then
    Exit(BlameNotCommitted);
  Commit := CommitOf(FBlamed.Blame, FBlamed.Blame.Lines[ALine].Commit);
  Result := Format(BlameNoteFormat, [FormatDateTime('yyyy"-"mm"-"dd',
    Commit.Time), Commit.Author, Commit.Subject]);
end;

procedure TTyBlameFrame.HandleGridMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  Note: string;
begin
  Note := '';
  if LinesGrid.CellAt(X, Y).Col = ColNote then
    Note := NoteAt(LinesGrid.CellAt(X, Y).Row);
  if LinesGrid.Hint <> Note then
  begin
    LinesGrid.Hint := Note;
    Application.CancelHint;
  end;
end;

procedure TTyBlameFrame.HandleDrawCell(Sender: TObject; ACol,
  ARow: Integer; const ARect: TRect; APainter: TTyPainter;
  var AHandled: Boolean);
var
  Edge: TRect;
begin
  AHandled := True;
  if not Assigned(FBlamed) or (ARow > High(FBlamed.Blame.Lines)) then
    Exit;
  FLook.Fill(APainter, ARect, ThemeTokenColor('--code-bg'));
  if (ARow > 0) and FBlamed.Blame.Lines[ARow].StartsBlock then
  begin
    Edge := ARect;
    Edge.Bottom := Edge.Top + 1;
    FLook.Fill(APainter, Edge, ThemeTokenColor('--code-gutter-separator'));
  end;
  case ACol of
    ColNote:
      if FBlamed.Blame.Lines[ARow].StartsBlock or
        (ARow = LinesGrid.TopRow) then
        FLook.DrawPlain(APainter, ARect, NoteAt(ARow), True, taLeftJustify);
    ColNumber:
      FLook.DrawNumber(APainter, ARect, ARow + 1);
    ColText:
      FLook.DrawLine(APainter, ARect, FLines, ARow, TextBar.Position, nil,
        clNone);
  end;
end;

procedure TTyBlameFrame.ChooseCommitAt(ALine: Integer);
begin
  if Assigned(FBlamed) and (ALine >= 0) and
    (ALine <= High(FBlamed.Blame.Lines)) and
    (FBlamed.Blame.Lines[ALine].Commit <> NoCommitYet) and
    Assigned(FOnCommit) then
    FOnCommit(FBlamed.Path, FBlamed.Blame.Lines[ALine].Commit);
end;

procedure TTyBlameFrame.GoToLine(ALine: Integer);
begin
  if (ALine > 0) and (ALine <= LinesGrid.RowCount) then
    LinesGrid.TopRow := ALine - 1;
end;

procedure TTyBlameFrame.HandleGridMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (LinesGrid.CellAt(X, Y).Col = ColNote) then
    ChooseCommitAt(LinesGrid.CellAt(X, Y).Row);
end;

procedure TTyBlameFrame.HandleGridDblClick(Sender: TObject);
var
  Place: TPoint;
begin
  Place := LinesGrid.ScreenToClient(Mouse.CursorPos);
  if (LinesGrid.CellAt(Place.X, Place.Y).Col <> ColNote) and
    (LinesGrid.CellAt(Place.X, Place.Y).Row >= 0) and
    Assigned(FOnOpen) and Assigned(FBlamed) then
    FOnOpen(FBlamed.Path, LinesGrid.CellAt(Place.X, Place.Y).Row + 1);
end;

procedure TTyBlameFrame.HandleGridResize(Sender: TObject);
begin
  Fit;
end;

procedure TTyBlameFrame.HandleTextBarChange(Sender: TObject);
begin
  LinesGrid.Invalidate;
end;

end.
