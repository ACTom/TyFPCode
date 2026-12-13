unit tyfpcode.ui.editorview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, ATSynEdit_Carets,
  tyfpcode.core.textsurface;

function MakeEditorView(AEditor: TATSynEdit): TTyEditorView;
function MakeTextSurface(AEditor: TATSynEdit): ITyTextSurface;
procedure InstallEditorScrollbars(AEditor: TATSynEdit);

implementation

uses
  Controls, Math, ATSynEdit_Scrollbar, tyControls.ScrollBar,
  tyfpcode.ui.theme;

type
  TTyEditorScrollbar = class(TATEditorScrollbarBase)
  private
    FBar: TTyScrollBar;
    FLastPixel: Int64;
    FScale: Int64;
    procedure PositionChanged(Sender: TObject);
  protected
    function GetControl: TControl; override;
    function GetPosition: Int64; override;
  public
    constructor Create(AEditor: TATSynEdit; AKind: TTyScrollBarKind);
    destructor Destroy; override;
    procedure Update(const AMax, ASmallChange, APageSize, APosition: Int64;
      AIndentCorner: Boolean); override;
  end;

  TATSynEditSurface = class(TInterfacedObject, ITyTextSurface)
  private
    FEditor: TATSynEdit;
    FOnChange: TNotifyEvent;
    FPreviousOnChange: TNotifyEvent;
    procedure EditorChanged(Sender: TObject);
  public
    constructor Create(AEditor: TATSynEdit);
    destructor Destroy; override;
    function GetText: UnicodeString;
    function GetSelectedText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure ReplaceTextKeepingView(const AText: UnicodeString);
    procedure SetReadOnly(AReadOnly: Boolean);
    procedure SetOnChange(AOnChange: TNotifyEvent);
    procedure SetCaretPosition(AColumn, ALine: Integer);
  end;

constructor TTyEditorScrollbar.Create(AEditor: TATSynEdit;
  AKind: TTyScrollBarKind);
begin
  inherited Create;
  FScale := 1;
  FBar := TTyScrollBar.Create(AEditor);
  FBar.Controller := EditorScrollbarTheme;
  FBar.Kind := AKind;
  FBar.AnimationsEnabled := False;
  FBar.OnChange := @PositionChanged;
end;

destructor TTyEditorScrollbar.Destroy;
begin
  FBar.Free;
  inherited Destroy;
end;

function TTyEditorScrollbar.GetControl: TControl;
begin
  Result := FBar;
end;

function TTyEditorScrollbar.GetPosition: Int64;
begin
  if FBar.Position = FBar.Max then
    Result := FLastPixel
  else
    Result := FBar.Position * FScale;
end;

procedure TTyEditorScrollbar.PositionChanged(Sender: TObject);
begin
  DoChange;
end;

procedure TTyEditorScrollbar.Update(const AMax, ASmallChange, APageSize,
  APosition: Int64; AIndentCorner: Boolean);
begin
  FLastPixel := Max(0, AMax - APageSize);
  FScale := AMax div (High(Integer) div 2) + 1;
  FBar.Max := FLastPixel div FScale + Ord(FLastPixel mod FScale <> 0);
  FBar.PageSize := Max(1, APageSize div FScale);
  FBar.SmallChange := Max(1, ASmallChange div FScale);
  if APosition >= FLastPixel then
    FBar.Position := FBar.Max
  else
    FBar.Position := APosition div FScale;
  if AIndentCorner then
    FBar.BorderSpacing.Right := FBar.Height
  else
    FBar.BorderSpacing.Right := 0;
end;

procedure InstallEditorScrollbars(AEditor: TATSynEdit);
begin
  AEditor.ScrollbarImplVert := TTyEditorScrollbar.Create(AEditor, sbVertical);
  AEditor.ScrollbarImplHorz := TTyEditorScrollbar.Create(AEditor, sbHorizontal);
  AEditor.OptScrollbarsNew := True;
end;

constructor TATSynEditSurface.Create(AEditor: TATSynEdit);
begin
  inherited Create;
  if not Assigned(AEditor) then
    raise EArgumentNilException.Create('Editor must be assigned');
  FEditor := AEditor;
  FPreviousOnChange := FEditor.OnChange;
end;

destructor TATSynEditSurface.Destroy;
begin
  if Assigned(FEditor) then
    FEditor.OnChange := FPreviousOnChange;
  FEditor := nil;
  inherited Destroy;
end;

function TATSynEditSurface.GetText: UnicodeString;
begin
  Result := FEditor.Text;
end;

function TATSynEditSurface.GetSelectedText: UnicodeString;
begin
  Result := FEditor.TextSelected;
end;

procedure TATSynEditSurface.SetText(const AText: UnicodeString);
begin
  FEditor.Text := AText;
end;

procedure TATSynEditSurface.ReplaceTextKeepingView(const AText: UnicodeString);
var
  Column, Line, LastLine, TopLine: Integer;
begin
  Column := 0;
  Line := 0;
  if FEditor.Carets.Count > 0 then
  begin
    Column := FEditor.Carets[0].PosX;
    Line := FEditor.Carets[0].PosY;
  end;
  TopLine := FEditor.LineTop;
  FEditor.Text := AText;
  LastLine := FEditor.Strings.Count - 1;
  if LastLine < 0 then
    LastLine := 0;
  if Line > LastLine then
    Line := LastLine;
  if TopLine > LastLine then
    TopLine := LastLine;
  if not FEditor.Strings.IsIndexValid(Line) then
    Column := 0
  else if Column > Length(FEditor.Strings.Lines[Line]) then
    Column := Length(FEditor.Strings.Lines[Line]);
  FEditor.DoCaretSingle(Column, Line);
  FEditor.LineTop := TopLine;
end;

procedure TATSynEditSurface.SetReadOnly(AReadOnly: Boolean);
begin
  FEditor.ModeReadOnly := AReadOnly;
end;

procedure TATSynEditSurface.SetOnChange(AOnChange: TNotifyEvent);
begin
  FOnChange := AOnChange;
  if Assigned(FOnChange) then
    FEditor.OnChange := @EditorChanged
  else
    FEditor.OnChange := FPreviousOnChange;
end;

procedure TATSynEditSurface.SetCaretPosition(AColumn, ALine: Integer);
begin
  FEditor.DoCaretSingle(AColumn, ALine);
  FEditor.DoGotoCaret(TATCaretEdge.Top);
end;

procedure TATSynEditSurface.EditorChanged(Sender: TObject);
begin
  if Assigned(FPreviousOnChange) then
    FPreviousOnChange(Sender);
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function MakeTextSurface(AEditor: TATSynEdit): ITyTextSurface;
begin
  Result := TATSynEditSurface.Create(AEditor);
end;

function MakeEditorView(AEditor: TATSynEdit): TTyEditorView;
begin
  Result := TTyEditorView.Create(MakeTextSurface(AEditor));
end;

end.
