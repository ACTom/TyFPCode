unit tyfpcode.ui.editorfolds;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, tyfpcode.core.backgroundjob,
  tyfpcode.core.folds, tyfpcode.core.lexer, tyfpcode.core.linemarks;

const
  FoldRestMs = QWord(250);
  FoldAtOnceLength = 16384;

type
  TTyKnownFolds = record
    Folds: TTyFolds;
    Path: string;
    Text: UnicodeString;
  end;

  TTyEditorFolds = class
  private type
    TFoldedEditor = record
      Applied: UnicodeString;
      Editor: TATSynEdit;
      Fresh: Boolean;
      Heads: TTyLineMarks;
      Lines: TObject;
      Path: string;
      Ranges: Integer;
    end;
  private
    FAskedPath: string;
    FAskedText: UnicodeString;
    FDueAt: QWord;
    FEditors: array of TFoldedEditor;
    FEnabled: Boolean;
    FFolds: TTyFolds;
    FFoldsPath: string;
    FFoldsText: UnicodeString;
    FKnown: array[0..15] of TTyKnownFolds;
    FNextKnown: Integer;
    FJobs: TTyBackgroundJobs;
    procedure Apply(AIndex: Integer);
    procedure Ask(const APath: string; const AText: UnicodeString;
      ALexer: TTyLineLexer);
    procedure Capture(AIndex: Integer; const AText: UnicodeString);
    procedure OpenAtCaret(AIndex: Integer);
    procedure Renew(AEditor: TATSynEdit);
    procedure SetEnabled(AValue: Boolean);
    procedure ShowPlain(AIndex: Integer);
    procedure Remember;
    function Recall(const APath: string;
      const AText: UnicodeString): Boolean;
    procedure TakeAnswer;
    procedure WantFolds(const APath: string; const AText: UnicodeString;
      ALexer: TTyLineLexer);
  public
    constructor Create(const AEditors: array of TATSynEdit);
    destructor Destroy; override;
    procedure Follow(const APath: string; const AText: UnicodeString;
      ALexer: TTyLineLexer);
    procedure Fold(AEditor: TATSynEdit);
    procedure Unfold(AEditor: TATSynEdit);
    procedure FoldAll(AEditor: TATSynEdit);
    procedure FoldRoutines(AEditor: TATSynEdit);
    procedure UnfoldAll(AEditor: TATSynEdit);
    function CanFold(AEditor: TATSynEdit): Boolean;
    function FoldedLines(AEditor: TATSynEdit): TTyLineMarkArray;
    function IsCurrent: Boolean;
    property Enabled: Boolean read FEnabled write SetEnabled;
  end;

implementation

uses
  ATSynEdit_Carets, ATSynEdit_Ranges, ATStrings;

const
  FirstFoldTag = 1;

type
  TTyFoldJob = class(TTyJob)
  public
    Folds: TTyFolds;
    Lexer: TTyLineLexer;
    Path: string;
    Text: UnicodeString;
    procedure Run; override;
  end;

procedure TTyFoldJob.Run;
begin
  Folds := FindFolds(Lexer, Text, @StillWanted);
end;

constructor TTyEditorFolds.Create(const AEditors: array of TATSynEdit);
var
  Index: Integer;
begin
  inherited Create;
  FEnabled := True;
  FJobs := TTyBackgroundJobs.Create;
  SetLength(FEditors, Length(AEditors));
  for Index := 0 to High(AEditors) do
  begin
    FEditors[Index].Editor := AEditors[Index];
    FEditors[Index].Heads := TTyLineMarks.Create;
    AEditors[Index].OptFoldStyle := TATEditorFoldStyle.FromEndOfLine;
  end;
end;

destructor TTyEditorFolds.Destroy;
var
  Index: Integer;
begin
  FJobs.Free;
  for Index := 0 to High(FEditors) do
    FEditors[Index].Heads.Free;
  inherited Destroy;
end;

procedure TTyEditorFolds.SetEnabled(AValue: Boolean);
var
  Index: Integer;
begin
  if AValue = FEnabled then
    Exit;
  FEnabled := AValue;
  for Index := 0 to High(FEditors) do
  begin
    FEditors[Index].Editor.OptFoldEnabled := AValue;
    FEditors[Index].Fresh := True;
    if not AValue then
    begin
      ShowPlain(Index);
      Renew(FEditors[Index].Editor);
    end;
  end;
  FFoldsPath := '';
  FAskedPath := '';
end;

function TTyEditorFolds.IsCurrent: Boolean;
begin
  Result := not FJobs.Pending and (FDueAt = 0);
end;

procedure TTyEditorFolds.ShowPlain(AIndex: Integer);
var
  Editor: TATSynEdit;
  Line: Integer;
begin
  Editor := FEditors[AIndex].Editor;
  Editor.Fold.Clear;
  Editor.Fold.ClearLineIndexer(Editor.Strings.Count);
  for Line := 0 to Editor.Strings.Count - 1 do
    if Editor.Strings.LinesHidden[Line, Editor.EditorIndex] or
      (Editor.Strings.LinesFoldFrom[Line, Editor.EditorIndex] > 0) then
    begin
      Editor.Strings.LinesHidden[Line, Editor.EditorIndex] := False;
      Editor.Strings.LinesFoldFrom[Line, Editor.EditorIndex] := 0;
    end;
end;

procedure TTyEditorFolds.Renew(AEditor: TATSynEdit);
begin
  AEditor.UpdateWrapInfo(True, False);
  AEditor.UpdateScrollbars(True);
  AEditor.Update;
end;

procedure TTyEditorFolds.Capture(AIndex: Integer;
  const AText: UnicodeString);
var
  Changed: Boolean;
  Editor: TATSynEdit;
  Heads, Known: TTyLineMarkArray;
  Index: Integer;
  Range: PATFoldRange;
begin
  Editor := FEditors[AIndex].Editor;
  if Editor.Fold.Count = 0 then
  begin
    FEditors[AIndex].Fresh := FEditors[AIndex].Ranges > 0;
    Exit;
  end;
  Heads := nil;
  for Index := 0 to Editor.Fold.Count - 1 do
  begin
    Range := Editor.Fold.ItemPtr(Index);
    if not Range^.Folded then
      Continue;
    if not Editor.Strings.IsIndexValid(Range^.Y + 1) or
      not Editor.Strings.LinesHidden[Range^.Y + 1, Editor.EditorIndex] then
    begin
      FEditors[AIndex].Fresh := True;
      Exit;
    end;
    SetLength(Heads, Length(Heads) + 1);
    Heads[High(Heads)].Line := Range^.Y + 1;
  end;
  Known := FEditors[AIndex].Heads.MarksOf(FEditors[AIndex].Path);
  Changed := Length(Known) <> Length(Heads);
  for Index := 0 to High(Heads) do
    Changed := Changed or (Known[Index].Line <> Heads[Index].Line);
  if Changed then
  begin
    FEditors[AIndex].Heads.RemoveAll(FEditors[AIndex].Path);
    for Index := 0 to High(Heads) do
      FEditors[AIndex].Heads.Put(FEditors[AIndex].Path, Heads[Index].Line);
  end;
  FEditors[AIndex].Heads.Follow(FEditors[AIndex].Path, AText);
end;

procedure TTyEditorFolds.Apply(AIndex: Integer);
var
  Editor: TATSynEdit;
  Found: TTyFold;
  Heads: TTyLineMarkArray;
  Index, Range: Integer;
begin
  Editor := FEditors[AIndex].Editor;
  FEditors[AIndex].Heads.Follow(FFoldsPath, FFoldsText);
  Heads := FEditors[AIndex].Heads.MarksOf(FFoldsPath);
  FEditors[AIndex].Applied := FFoldsText;
  FEditors[AIndex].Fresh := False;
  ShowPlain(AIndex);
  for Found in FFolds do
    if Found.Last <= Editor.Strings.Count then
      Editor.Fold.Add(Found.Column, Found.First - 1, 1, Found.Last - 1,
        False, '', FirstFoldTag + Ord(Found.Kind));
  FEditors[AIndex].Ranges := Editor.Fold.Count;
  for Index := High(Heads) downto 0 do
  begin
    Range := Editor.Fold.FindRangeWithPlusAtLine(Heads[Index].Line - 1);
    if Range >= 0 then
      Editor.DoRangeFold(Range);
  end;
  if Length(Heads) > 0 then
    Renew(Editor)
  else
    Editor.Update;
end;

procedure TTyEditorFolds.OpenAtCaret(AIndex: Integer);
var
  Editor: TATSynEdit;
begin
  Editor := FEditors[AIndex].Editor;
  if (Editor.Carets.Count = 0) or
    not Editor.Strings.IsIndexValid(Editor.Carets[0].PosY) or
    not Editor.Strings.LinesHidden[Editor.Carets[0].PosY,
    Editor.EditorIndex] then
    Exit;
  Editor.DoUnfoldLine(Editor.Carets[0].PosY);
  Renew(Editor);
  Editor.DoGotoCaret(TATCaretEdge.Top);
end;

procedure TTyEditorFolds.Ask(const APath: string;
  const AText: UnicodeString; ALexer: TTyLineLexer);
var
  Job: TTyFoldJob;
begin
  FDueAt := 0;
  Job := TTyFoldJob.Create;
  Job.Lexer := ALexer;
  Job.Path := APath;
  Job.Text := AText;
  FJobs.Start(Job);
end;

procedure TTyEditorFolds.TakeAnswer;
var
  Job: TTyJob;
begin
  if not FJobs.TryTake(Job) then
    Exit;
  FFolds := TTyFoldJob(Job).Folds;
  FFoldsPath := TTyFoldJob(Job).Path;
  FFoldsText := TTyFoldJob(Job).Text;
  Job.Free;
  Remember;
end;

procedure TTyEditorFolds.Remember;
var
  Index: Integer;
begin
  for Index := 0 to High(FKnown) do
    if FKnown[Index].Path = FFoldsPath then
    begin
      FKnown[Index].Folds := FFolds;
      FKnown[Index].Text := FFoldsText;
      Exit;
    end;
  FKnown[FNextKnown].Path := FFoldsPath;
  FKnown[FNextKnown].Folds := FFolds;
  FKnown[FNextKnown].Text := FFoldsText;
  FNextKnown := (FNextKnown + 1) mod Length(FKnown);
end;

function TTyEditorFolds.Recall(const APath: string;
  const AText: UnicodeString): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FKnown) do
    if (FKnown[Index].Path = APath) and
      (FKnown[Index].Text = AText) then
    begin
      FFolds := FKnown[Index].Folds;
      FFoldsPath := APath;
      FFoldsText := AText;
      Exit(True);
    end;
  Result := False;
end;

procedure TTyEditorFolds.WantFolds(const APath: string;
  const AText: UnicodeString; ALexer: TTyLineLexer);
var
  Opened: Boolean;
begin
  if (FAskedPath <> APath) or
    (Pointer(FAskedText) <> Pointer(AText)) then
  begin
    Opened := FAskedPath <> APath;
    FDueAt := GetTickCount64;
    if not Opened then
      Inc(FDueAt, FoldRestMs);
    FAskedPath := APath;
    FAskedText := AText;
    FJobs.Forget;
    if Recall(APath, AText) then
      FDueAt := 0
    else if Opened and (Length(AText) <= FoldAtOnceLength) then
    begin
      FDueAt := 0;
      FFolds := FindFolds(ALexer, AText, nil);
      FFoldsPath := APath;
      FFoldsText := AText;
      Remember;
    end;
  end;
  if (FDueAt > 0) and (GetTickCount64 >= FDueAt) then
    Ask(APath, AText, ALexer);
end;

procedure TTyEditorFolds.Follow(const APath: string;
  const AText: UnicodeString; ALexer: TTyLineLexer);
var
  Index: Integer;
begin
  if not FEnabled then
    Exit;
  TakeAnswer;
  WantFolds(APath, AText, ALexer);
  for Index := 0 to High(FEditors) do
  begin
    if not FEditors[Index].Editor.Visible then
      Continue;
    if (FEditors[Index].Path <> APath) or
      (FEditors[Index].Lines <> FEditors[Index].Editor.Strings) then
    begin
      FEditors[Index].Path := APath;
      FEditors[Index].Lines := FEditors[Index].Editor.Strings;
      FEditors[Index].Fresh := True;
      FEditors[Index].Editor.Fold.Clear;
      FEditors[Index].Editor.Fold.ClearLineIndexer(
        FEditors[Index].Editor.Strings.Count);
    end
    else if not FEditors[Index].Fresh then
      Capture(Index, AText);
    if (FFoldsPath = APath) and (Pointer(FFoldsText) = Pointer(AText)) and
      (FEditors[Index].Fresh or
      (Pointer(FEditors[Index].Applied) <> Pointer(AText))) then
      Apply(Index);
    if not FEditors[Index].Fresh then
      OpenAtCaret(Index);
  end;
end;

function TTyEditorFolds.FoldedLines(
  AEditor: TATSynEdit): TTyLineMarkArray;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to High(FEditors) do
    if FEditors[Index].Editor = AEditor then
      Result := FEditors[Index].Heads.MarksOf(FEditors[Index].Path);
end;

function TTyEditorFolds.CanFold(AEditor: TATSynEdit): Boolean;
begin
  Result := FEnabled and Assigned(AEditor) and (AEditor.Fold.Count > 0) and
    (AEditor.Carets.Count > 0);
end;

procedure TTyEditorFolds.Fold(AEditor: TATSynEdit);
var
  Best, Index, Line: Integer;
  Range: PATFoldRange;
begin
  if not CanFold(AEditor) then
    Exit;
  Line := AEditor.Carets[0].PosY;
  Best := -1;
  for Index := 0 to AEditor.Fold.Count - 1 do
  begin
    Range := AEditor.Fold.ItemPtr(Index);
    if not Range^.Folded and (Range^.Y <= Line) and (Range^.Y2 >= Line) then
      Best := Index;
  end;
  if Best < 0 then
    Exit;
  Line := AEditor.Fold.ItemPtr(Best)^.Y;
  AEditor.DoRangeFold(Best);
  AEditor.DoCaretSingle(AEditor.Carets[0].PosX, Line);
  Renew(AEditor);
end;

procedure TTyEditorFolds.Unfold(AEditor: TATSynEdit);
var
  Range: Integer;
begin
  if not CanFold(AEditor) then
    Exit;
  Range := AEditor.Fold.FindRangeWithPlusAtLine(AEditor.Carets[0].PosY);
  if (Range < 0) or not AEditor.Fold.ItemPtr(Range)^.Folded then
    Exit;
  AEditor.DoRangeUnfold(Range);
  Renew(AEditor);
end;

procedure TTyEditorFolds.FoldAll(AEditor: TATSynEdit);
var
  Index: Integer;
begin
  if not CanFold(AEditor) then
    Exit;
  for Index := AEditor.Fold.Count - 1 downto 0 do
    AEditor.DoRangeFold(Index);
  Renew(AEditor);
end;

procedure TTyEditorFolds.FoldRoutines(AEditor: TATSynEdit);
var
  Index: Integer;
begin
  if not CanFold(AEditor) then
    Exit;
  for Index := AEditor.Fold.Count - 1 downto 0 do
    if AEditor.Fold.ItemPtr(Index)^.Tag = FirstFoldTag +
      Ord(fokRoutine) then
      AEditor.DoRangeFold(Index);
  Renew(AEditor);
end;

procedure TTyEditorFolds.UnfoldAll(AEditor: TATSynEdit);
var
  Index: Integer;
begin
  if not CanFold(AEditor) then
    Exit;
  for Index := 0 to AEditor.Fold.Count - 1 do
    AEditor.DoRangeUnfold(Index);
  Renew(AEditor);
end;

end.
