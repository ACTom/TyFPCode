unit tyfpcode.ui.editorlook;

{$mode objfpc}{$H+}

interface

uses
  ATSynEdit, tyfpcode.app.preferences;

procedure ApplyEditorPreferences(AEditor: TATSynEdit;
  APreferences: TTyPreferences; const APath: string);
function NeedsTabs(const APath: string): Boolean;
procedure ForgetLineChanges(AEditor: TATSynEdit);
procedure MarkLineChangesSaved(AEditor: TATSynEdit);

implementation

uses
  SysUtils, ATStringProc;

const
  NoMargin = 2000;
  DefaultPairs = '([{';

function NeedsTabs(const APath: string): Boolean;
begin
  Result := Pos('makefile', LowerCase(ExtractFileName(APath))) = 1;
end;

function NumbersStyle(const AValue: string): TATEditorNumbersStyle;
begin
  case AValue of
    LineNumbersAll: Result := TATEditorNumbersStyle.All;
    LineNumbersTenth: Result := TATEditorNumbersStyle.Each10th;
    LineNumbersNone: Result := TATEditorNumbersStyle.None;
  else
    Result := TATEditorNumbersStyle.Each5th;
  end;
end;

function WrapStyle(const AValue: string): TATEditorWrapMode;
begin
  case AValue of
    WrapAtWindow: Result := TATEditorWrapMode.ModeOn;
    WrapAtMargin: Result := TATEditorWrapMode.AtWindowOrMargin;
  else
    Result := TATEditorWrapMode.ModeOff;
  end;
end;

procedure ApplyWhiteSpace(AEditor: TATSynEdit; const AValue: string);
begin
  AEditor.OptUnprintedVisible := AValue <> WhiteSpaceNone;
  AEditor.OptUnprintedSpaces := True;
  AEditor.OptUnprintedEnds := False;
  AEditor.OptUnprintedSpacesTrailing := AValue = WhiteSpaceTrailing;
  AEditor.OptUnprintedSpacesOnlyInSelection :=
    AValue = WhiteSpaceSelection;
end;

procedure ApplyEditorPreferences(AEditor: TATSynEdit;
  APreferences: TTyPreferences; const APath: string);
begin
  AEditor.Font.Name := APreferences.Value(PrefFont);
  AEditor.Font.Size := APreferences.Number(PrefFontSize);
  AEditor.OptSpacingBottom := APreferences.Number(PrefLineSpacing);
  AEditor.OptNumbersStyle := NumbersStyle(
    APreferences.Value(PrefLineNumbers));
  AEditor.OptShowCurLine := APreferences.Flag(PrefCurrentLine);
  ApplyWhiteSpace(AEditor, APreferences.Value(PrefWhiteSpace));
  AEditor.OptShowIndentLines := APreferences.Flag(PrefIndentGuides);
  AEditor.OptMarginRight := NoMargin;
  if APreferences.Number(PrefMargin) > 0 then
    AEditor.OptMarginRight := APreferences.Number(PrefMargin);
  AEditor.OptWrapMode := WrapStyle(APreferences.Value(PrefWrap));
  AEditor.OptMinimapVisible := APreferences.Flag(PrefMinimap);
  AEditor.OptShowFontLigatures := APreferences.Flag(PrefLigatures);
  AEditor.OptCaretBlinkEnabled := APreferences.Flag(PrefCaretBlink);
  AEditor.OptLastLineOnTop := APreferences.Flag(PrefScrollPastEnd);
  AEditor.OptTabSize := APreferences.Number(PrefTabSize);
  AEditor.OptIndentSize := APreferences.Number(PrefTabSize);
  AEditor.OptTabSpaces := APreferences.Flag(PrefTabSpaces) and
    not NeedsTabs(APath);
  AEditor.OptAutoIndent := APreferences.Flag(PrefAutoIndent);
  AEditor.OptAutoPairChars := '';
  if APreferences.Flag(PrefPairs) then
    AEditor.OptAutoPairChars := DefaultPairs;
  AEditor.OptCopyLinesIfNoSel := APreferences.Flag(PrefCopyLine);
  AEditor.OptCutLinesIfNoSel := APreferences.Flag(PrefCopyLine);
  AEditor.OptMouseWheelZooms := APreferences.Flag(PrefWheelZoom);
  AEditor.Update(True);
end;

procedure ForgetLineChanges(AEditor: TATSynEdit);
var
  Line: Integer;
begin
  for Line := 0 to AEditor.Strings.Count - 1 do
    AEditor.Strings.LinesState[Line] := TATLineState.None;
end;

procedure MarkLineChangesSaved(AEditor: TATSynEdit);
var
  Line: Integer;
begin
  for Line := 0 to AEditor.Strings.Count - 1 do
    if AEditor.Strings.LinesState[Line] <> TATLineState.None then
      AEditor.Strings.LinesState[Line] := TATLineState.Saved;
  AEditor.Update;
end;

end.
