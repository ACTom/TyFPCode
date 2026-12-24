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
  Controls, Math, ATStrings, ATSynEdit_Scrollbar, tyControls.ScrollBar,
  tyfpcode.ui.editorlook,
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

  TTyKeptText = class
  public
    Owner: TObject;
    Lines: TATStrings;
    Column: Integer;
    Line: Integer;
    EndColumn: Integer;
    EndLine: Integer;
    TopLine: Integer;
    destructor Destroy; override;
  end;

  TATSynEditSurface = class(TInterfacedObject, ITyTextSurface, ITyKeptTexts)
  private
    FEditor: TATSynEdit;
    FKept: TFPList;
    FOwnLines: TATStrings;
    FShown: TTyKeptText;
    FOnChange: TNotifyEvent;
    FPreviousOnChange: TNotifyEvent;
    procedure EditorChanged(Sender: TObject);
    procedure Fill(const AText: UnicodeString);
    function KeptFor(AOwner: TObject): Integer;
    function NewLines: TATStrings;
    procedure NotePlace;
    procedure RestorePlace;
  public
    constructor Create(AEditor: TATSynEdit);
    destructor Destroy; override;
    procedure ShowText(AOwner: TObject; const AText: UnicodeString);
    procedure ForgetText(AOwner: TObject);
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
  FKept := TFPList.Create;
  FOwnLines := FEditor.Strings;
end;

destructor TATSynEditSurface.Destroy;
var
  Index: Integer;
begin
  if Assigned(FEditor) then
  begin
    FEditor.OnChange := FPreviousOnChange;
    if FKept.Count > 0 then
    begin
      FEditor.Strings := nil;
      FEditor.UpdateWrapInfo(True, False);
    end;
  end;
  for Index := 0 to FKept.Count - 1 do
    TTyKeptText(FKept[Index]).Free;
  FKept.Free;
  FEditor := nil;
  inherited Destroy;
end;

destructor TTyKeptText.Destroy;
begin
  Lines.Free;
  inherited Destroy;
end;

procedure TATSynEditSurface.Fill(const AText: UnicodeString);
begin
  FEditor.Text := AText;
  FEditor.Strings.ClearUndo;
  ForgetLineChanges(FEditor);
end;

function TATSynEditSurface.KeptFor(AOwner: TObject): Integer;
begin
  for Result := 0 to FKept.Count - 1 do
    if TTyKeptText(FKept[Result]).Owner = AOwner then
      Exit;
  Result := -1;
end;

function TATSynEditSurface.NewLines: TATStrings;
begin
  Result := TATStrings.Create(FEditor.OptUndoLimit);
  Result.OnGetCaretsArray := FOwnLines.OnGetCaretsArray;
  Result.OnGetMarkersArray := FOwnLines.OnGetMarkersArray;
  Result.OnGetAttribsArray := FOwnLines.OnGetAttribsArray;
  Result.OnSetCaretsArray := FOwnLines.OnSetCaretsArray;
  Result.OnSetMarkersArray := FOwnLines.OnSetMarkersArray;
  Result.OnSetAttribsArray := FOwnLines.OnSetAttribsArray;
  Result.OnProgress := FOwnLines.OnProgress;
  Result.OnChangeEx := FOwnLines.OnChangeEx;
  Result.OnChangeLog := FOwnLines.OnChangeLog;
  Result.OnUndoTooLongLine := FOwnLines.OnUndoTooLongLine;
  Result.OnUnfoldLine := FOwnLines.OnUnfoldLine;
  Result.UndoLimit := FOwnLines.UndoLimit;
end;

procedure TATSynEditSurface.NotePlace;
begin
  if not Assigned(FShown) or (FEditor.Carets.Count = 0) then
    Exit;
  FShown.Column := FEditor.Carets[0].PosX;
  FShown.Line := FEditor.Carets[0].PosY;
  FShown.EndColumn := FEditor.Carets[0].EndX;
  FShown.EndLine := FEditor.Carets[0].EndY;
  FShown.TopLine := FEditor.LineTop;
end;

procedure TATSynEditSurface.RestorePlace;
begin
  FEditor.DoCaretSingle(FShown.Column, FShown.Line, FShown.EndColumn,
    FShown.EndLine);
  FEditor.LineTop := FShown.TopLine;
end;

procedure TATSynEditSurface.ShowText(AOwner: TObject;
  const AText: UnicodeString);
var
  Index: Integer;
  IsNew: Boolean;
begin
  NotePlace;
  Index := KeptFor(AOwner);
  IsNew := Index < 0;
  if IsNew then
  begin
    FShown := TTyKeptText.Create;
    FShown.Owner := AOwner;
    FShown.Lines := NewLines;
    FKept.Add(FShown);
  end
  else
    FShown := TTyKeptText(FKept[Index]);
  FEditor.Strings := FShown.Lines;
  FEditor.ModeReadOnly := False;
  if IsNew then
  begin
    Fill(AText);
    Exit;
  end;
  if not HoldSameLines(FEditor.Text, AText) then
    Fill(AText)
  else
  begin
    FEditor.Markers.Clear;
    FEditor.Attribs.Clear;
    FEditor.UpdateWrapInfo(True, False);
  end;
  if not FEditor.Strings.IsIndexValid(FShown.Line) then
    FShown.Line := FEditor.Strings.Count - 1;
  RestorePlace;
  FEditor.Update;
end;

procedure TATSynEditSurface.ForgetText(AOwner: TObject);
var
  Index: Integer;
begin
  Index := KeptFor(AOwner);
  if Index < 0 then
    Exit;
  if FShown = TTyKeptText(FKept[Index]) then
  begin
    FShown := nil;
    FEditor.Strings := nil;
    FEditor.ModeReadOnly := True;
    FEditor.UpdateWrapInfo(True, False);
    FEditor.DoCaretSingle(0, 0);
  end;
  TTyKeptText(FKept[Index]).Free;
  FKept.Delete(Index);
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
  Fill(AText);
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
  Fill(AText);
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
