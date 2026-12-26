unit tyfpcode.ui.editormarks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Types, ATSynEdit, tyfpcode.core.linemarks;

const
  EditorMarkBreakpoint = 1;
  EditorMarkCurrent = 2;
  EditorMarkBookmark = 4;
  EditorMarkMuted = 8;
  EditorMarkTarget = 16;
  EditorMarkNumberShift = 8;
  EditorMarkTag = 7301;

type
  TTyEditorMarks = class
  private
    FEditors: array of TATSynEdit;
    FShown: string;
    FSigns: Integer;
    procedure Apply(AEditor: TATSynEdit; const AKinds: array of Integer);
    function FlagOf(const ARect: TRect): TRect;
    procedure DrawFlag(ACanvas: TCanvas; const ARect: TRect;
      ANotched: Boolean);
    procedure DrawNumber(ACanvas: TCanvas; const ARect: TRect;
      ANumber: Integer);
    procedure HandleColor(Sender: TObject; ABookmarkKind: Integer;
      var AColor: TColor);
    procedure HandleDraw(Sender: TObject; C: TCanvas; ALineIndex: Integer;
      const ARect: TRect; ABookmarkKind: Word; var AHandled: Boolean);
  public
    constructor Create(const AEditors: array of TATSynEdit);
    procedure Show(const APath: string; const ABreakpoints,
      ABookmarks: TTyLineMarkArray; ACurrentLine: Integer;
      ATargetLine: Integer = 0);
  end;

implementation

uses
  ATSynEdit_Bookmarks, tyfpcode.debug.breakpointdetail,
  tyfpcode.ui.theme;

const
  BreakpointColour = TColor($3333E5);
  CurrentFillColour = TColor($33CCFF);
  CurrentLineColour = TColor($1A99CC);
  BookmarkColour = TColor($D07A2E);

constructor TTyEditorMarks.Create(const AEditors: array of TATSynEdit);
var
  Index: Integer;
begin
  inherited Create;
  SetLength(FEditors, Length(AEditors));
  for Index := 0 to High(AEditors) do
  begin
    FEditors[Index] := AEditors[Index];
    FEditors[Index].OnDrawBookmarkIcon := @HandleDraw;
    FEditors[Index].OnCalcBookmarkColor := @HandleColor;
  end;
end;

function TTyEditorMarks.FlagOf(const ARect: TRect): TRect;
begin
  Result := ARect;
  InflateRect(Result, 0, -((ARect.Bottom - ARect.Top) div 8));
  Inc(Result.Left, 2);
  Result.Right := Result.Left + (Result.Bottom - Result.Top) * 3 div 4;
end;

procedure TTyEditorMarks.DrawFlag(ACanvas: TCanvas; const ARect: TRect;
  ANotched: Boolean);
var
  Box: TRect;
  Tail: array[0..4] of TPoint;
begin
  Box := FlagOf(ARect);
  ACanvas.Brush.Color := BookmarkColour;
  ACanvas.Pen.Color := BookmarkColour;
  Tail[0] := Point(Box.Left, Box.Top);
  Tail[1] := Point(Box.Right, Box.Top);
  Tail[2] := Point(Box.Right, Box.Bottom);
  Tail[3] := Point((Box.Left + Box.Right) div 2,
    Box.Bottom - (Box.Bottom - Box.Top) div 4 * Ord(ANotched));
  Tail[4] := Point(Box.Left, Box.Bottom);
  ACanvas.Polygon(Tail);
end;

procedure TTyEditorMarks.DrawNumber(ACanvas: TCanvas; const ARect: TRect;
  ANumber: Integer);
var
  Box: TRect;
  Kept: TFont;
  Size: TSize;
  Text: string;
begin
  Box := FlagOf(ARect);
  Text := IntToStr(ANumber);
  Kept := TFont.Create;
  try
    Kept.Assign(ACanvas.Font);
    ACanvas.Font.Color := clWhite;
    ACanvas.Font.Style := [fsBold];
    ACanvas.Font.Height := -((Box.Bottom - Box.Top) * 4 div 5);
    Size := ACanvas.TextExtent(Text);
    ACanvas.Brush.Style := bsClear;
    ACanvas.TextOut((Box.Left + Box.Right - Size.cx) div 2 + 1,
      (Box.Top + Box.Bottom - Size.cy) div 2, Text);
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Font.Assign(Kept);
  finally
    Kept.Free;
  end;
end;

procedure TTyEditorMarks.HandleDraw(Sender: TObject; C: TCanvas;
  ALineIndex: Integer; const ARect: TRect; ABookmarkKind: Word;
  var AHandled: Boolean);
var
  Arrow: array[0..2] of TPoint;
  Centre, Number, Radius, Room: Integer;
begin
  if (ABookmarkKind and (EditorMarkBreakpoint or EditorMarkCurrent or
    EditorMarkTarget or EditorMarkBookmark)) = 0 then
    Exit;
  AHandled := True;
  Radius := (ARect.Bottom - ARect.Top) div 3;
  Centre := (ARect.Top + ARect.Bottom) div 2;
  Number := (ABookmarkKind shr EditorMarkNumberShift) and $0F - 1;
  if (ABookmarkKind and EditorMarkBookmark) <> 0 then
    DrawFlag(C, ARect, Number < 0);
  if (ABookmarkKind and EditorMarkBreakpoint) <> 0 then
  begin
    Room := Radius;
    if (ABookmarkKind and EditorMarkBookmark) <> 0 then
      Room := Radius * 3 div 4;
    C.Brush.Color := BreakpointColour;
    C.Pen.Color := BreakpointColour;
    if (ABookmarkKind and EditorMarkMuted) <> 0 then
      C.Brush.Color := ThemeTokenColor('--code-gutter-bg');
    C.Ellipse(ARect.Left + 2 + Radius - Room, Centre - Room,
      ARect.Left + 2 + Radius + Room, Centre + Room);
  end;
  if ((ABookmarkKind and EditorMarkBookmark) <> 0) and (Number >= 0) then
    DrawNumber(C, ARect, Number);
  if (ABookmarkKind and (EditorMarkCurrent or EditorMarkTarget)) <> 0 then
  begin
    Arrow[0] := Point(ARect.Left + 2, Centre - Radius);
    Arrow[1] := Point(ARect.Left + 2 + 2 * Radius, Centre);
    Arrow[2] := Point(ARect.Left + 2, Centre + Radius);
    C.Brush.Color := CurrentFillColour;
    if (ABookmarkKind and EditorMarkTarget) <> 0 then
      C.Brush.Color := ThemeTokenColor('--code-gutter-bg');
    C.Pen.Color := CurrentLineColour;
    C.Polygon(Arrow);
  end;
end;

procedure TTyEditorMarks.HandleColor(Sender: TObject;
  ABookmarkKind: Integer; var AColor: TColor);
begin
  if (ABookmarkKind and (EditorMarkCurrent or EditorMarkTarget)) <> 0 then
  begin
    if ActiveProductTheme = ptDark then
      AColor := TColor($19464C)
    else
      AColor := TColor($BEF7FF);
  end
  else if (ABookmarkKind and (EditorMarkBreakpoint or
    EditorMarkBookmark)) <> 0 then
    AColor := clNone;
end;

procedure TTyEditorMarks.Apply(AEditor: TATSynEdit;
  const AKinds: array of Integer);
var
  Line: Integer;
  Touched: Boolean;
begin
  Touched := False;
  while AEditor.BookmarkDeleteByTag(EditorMarkTag) do
    Touched := True;
  for Line := 1 to High(AKinds) do
    if AKinds[Line] <> 0 then
    begin
      AEditor.BookmarkSetForLine(Line - 1, AKinds[Line], '',
        TATBookmarkAutoDelete.ByOption, False, EditorMarkTag);
      Touched := True;
    end;
  if Touched then
    AEditor.Update;
end;

procedure TTyEditorMarks.Show(const APath: string; const ABreakpoints,
  ABookmarks: TTyLineMarkArray; ACurrentLine, ATargetLine: Integer);
var
  Editor: TATSynEdit;
  Kinds: array of Integer;
  Mark: TTyLineMark;
  Signature: string;

  procedure Take(ALine, AKind: Integer);
  begin
    if ALine < 1 then
      Exit;
    if ALine > High(Kinds) then
      SetLength(Kinds, ALine + 1);
    Kinds[ALine] := Kinds[ALine] or AKind;
    Signature := Signature + ',' + IntToStr(ALine) + ':' + IntToStr(AKind);
  end;

  function SignsAreThere: Boolean;
  var
    Each: TATSynEdit;
  begin
    for Each in FEditors do
      if Each.Strings.Bookmarks.Count < FSigns then
        Exit(False);
    Result := True;
  end;

begin
  Kinds := nil;
  Signature := APath + '|' + IntToStr(FEditors[0].Strings.Count);
  for Mark in ABreakpoints do
    if ReadBreakpointDetail(Mark.Note).Enabled then
      Take(Mark.Line, EditorMarkBreakpoint)
    else
      Take(Mark.Line, EditorMarkBreakpoint or EditorMarkMuted);
  for Mark in ABookmarks do
    Take(Mark.Line, EditorMarkBookmark or ((Mark.Tag + 1) shl
      EditorMarkNumberShift));
  Take(ACurrentLine, EditorMarkCurrent);
  Take(ATargetLine, EditorMarkTarget);
  if (Signature = FShown) and SignsAreThere then
    Exit;
  FShown := Signature;
  for Editor in FEditors do
    Apply(Editor, Kinds);
  FSigns := FEditors[0].Strings.Bookmarks.Count;
end;

end.
