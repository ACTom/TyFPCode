unit tyfpcode.ui.editordesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, tyfpcode.app.commandcenter,
  tyfpcode.app.controller, tyfpcode.core.document,
  tyfpcode.core.linemarks,
  tyfpcode.ui.bookmarksframe, tyfpcode.ui.editorfolds,
  tyfpcode.ui.editormarks;

type
  TTyFocusedEditor = function: TATSynEdit of object;

  TTyEditorDesk = class(TComponent)
  private
    FBookmarksFrame: TTyBookmarksFrame;
    FController: TAppController;
    FEditors: array of TATSynEdit;
    FSeenDocument: TTyDocument;
    FSeenModified: Boolean;
    FFocused: TTyFocusedEditor;
    FFolds: TTyEditorFolds;
    FMarks: TTyEditorMarks;
    FOnGo: TTyPlaceEvent;
    FTargetLine: Integer;
    procedure SetTargetLine(ALine: Integer);
    function CaretLine: Integer;
    procedure Go(const APlace: TTyPlacedMark);
    procedure HandleOpenBookmark(const APath: string; ALine: Integer);
    procedure NoteSaved;
    procedure StepBookmark(AForward: Boolean);
  public
    constructor Create(AOwner: TComponent;
      const AEditors: array of TATSynEdit;
      AFocused: TTyFocusedEditor); reintroduce;
    destructor Destroy; override;
    procedure Bind(AController: TAppController);
    procedure Refresh;
    function ArrowLine: Integer;
    procedure RunCommand(const AId: string);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    property BookmarksFrame: TTyBookmarksFrame read FBookmarksFrame;
    property Folds: TTyEditorFolds read FFolds;
    property OnGo: TTyPlaceEvent read FOnGo write FOnGo;
    property TargetLine: Integer read FTargetLine write SetTargetLine;
  end;

const
  EditorDeskCommands: array[0..8] of string = (
    'editor.fold', 'editor.unfold', 'editor.foldall', 'editor.foldroutines',
    'editor.unfoldall', 'workbench.bookmark.toggle',
    'workbench.bookmark.next', 'workbench.bookmark.previous',
    'workbench.bookmark.clear');
  BookmarkSetPrefix = 'workbench.bookmark.set';
  BookmarkGoPrefix = 'workbench.bookmark.go';

resourcestring
  EditorDeskNeedsFile = 'Open a file first.';
  EditorDeskNeedsBookmark = 'There is no bookmark.';
  EditorDeskNoSuchBookmark = 'This bookmark is not set.';
  EditorDeskNothingToFold = 'There is nothing to fold here.';

implementation

uses
  tyfpcode.core.lexer, tyfpcode.debug.client, tyfpcode.ui.editorlook;

constructor TTyEditorDesk.Create(AOwner: TComponent;
  const AEditors: array of TATSynEdit; AFocused: TTyFocusedEditor);
var
  Index: Integer;
begin
  inherited Create(AOwner);
  FFocused := AFocused;
  SetLength(FEditors, Length(AEditors));
  for Index := 0 to High(AEditors) do
    FEditors[Index] := AEditors[Index];
  FFolds := TTyEditorFolds.Create(AEditors);
  FMarks := TTyEditorMarks.Create(AEditors);
  FBookmarksFrame := TTyBookmarksFrame.Create(AOwner);
  FBookmarksFrame.Name := 'BookmarksFrame';
  FBookmarksFrame.OnOpen := @HandleOpenBookmark;
end;

destructor TTyEditorDesk.Destroy;
begin
  FMarks.Free;
  FFolds.Free;
  inherited Destroy;
end;

procedure TTyEditorDesk.Bind(AController: TAppController);
begin
  FController := AController;
  FBookmarksFrame.Bind(AController.Bookmarks);
end;

procedure TTyEditorDesk.NoteSaved;
var
  Editor: TATSynEdit;
begin
  if (FSeenDocument = FController.Document) and FSeenModified and
    not FSeenDocument.Modified then
    for Editor in FEditors do
      if Editor.Visible then
        MarkLineChangesSaved(Editor);
  FSeenDocument := FController.Document;
  FSeenModified := FSeenDocument.Modified;
end;

function TTyEditorDesk.ArrowLine: Integer;
begin
  Result := 0;
  if Assigned(FController) and Assigned(FController.Document) and
    (FController.DebugState = dcsStopped) and
    SameFileName(FController.DebugStop.FileName,
    FController.Document.Path) then
    Result := FController.DebugStop.Line;
end;

procedure TTyEditorDesk.SetTargetLine(ALine: Integer);
begin
  if FTargetLine = ALine then
    Exit;
  FTargetLine := ALine;
  Refresh;
end;

procedure TTyEditorDesk.Refresh;
var
  Path: string;
begin
  if not Assigned(FController) then
    Exit;
  FBookmarksFrame.Poll;
  if not Assigned(FController.Document) then
    Exit;
  NoteSaved;
  Path := FController.Document.Path;
  FMarks.Show(Path, FController.Breakpoints.MarksOf(Path),
    FController.Bookmarks.MarksOf(Path), ArrowLine,
    FTargetLine);
  FFolds.Follow(Path, FController.Document.Text, LineLexerForFile(Path));
end;

function TTyEditorDesk.CaretLine: Integer;
var
  Editor: TATSynEdit;
begin
  Result := 1;
  Editor := FFocused();
  if Assigned(Editor) and (Editor.Carets.Count > 0) then
    Result := Editor.Carets[0].PosY + 1;
end;

procedure TTyEditorDesk.Go(const APlace: TTyPlacedMark);
begin
  HandleOpenBookmark(APlace.Path, APlace.Mark.Line);
end;

procedure TTyEditorDesk.HandleOpenBookmark(const APath: string;
  ALine: Integer);
begin
  if Assigned(FOnGo) then
    FOnGo(APath, ALine);
end;

procedure TTyEditorDesk.StepBookmark(AForward: Boolean);
var
  Place: TTyPlacedMark;
begin
  if FController.TryBookmarkStep(CaretLine, AForward, Place) then
    Go(Place);
end;

function NumberOf(const AId, APrefix: string; out ANumber: Integer): Boolean;
begin
  Result := (Copy(AId, 1, Length(APrefix)) = APrefix) and
    TryStrToInt(Copy(AId, Length(APrefix) + 1, MaxInt), ANumber);
end;

procedure TTyEditorDesk.RunCommand(const AId: string);
var
  Number: Integer;
  Place: TTyPlacedMark;
begin
  case AId of
    'editor.fold': FFolds.Fold(FFocused());
    'editor.unfold': FFolds.Unfold(FFocused());
    'editor.foldall': FFolds.FoldAll(FFocused());
    'editor.foldroutines': FFolds.FoldRoutines(FFocused());
    'editor.unfoldall': FFolds.UnfoldAll(FFocused());
    'workbench.bookmark.toggle': FController.ToggleBookmark(CaretLine);
    'workbench.bookmark.next': StepBookmark(True);
    'workbench.bookmark.previous': StepBookmark(False);
    'workbench.bookmark.clear': FController.Bookmarks.RemoveAll;
  else
    if NumberOf(AId, BookmarkSetPrefix, Number) then
      FController.ToggleBookmark(CaretLine, Number)
    else if NumberOf(AId, BookmarkGoPrefix, Number) and
      FController.Bookmarks.TryTag(Number, Place) then
      Go(Place);
  end;
  Refresh;
end;

procedure TTyEditorDesk.AskCommand(const AId: string;
  var AState: TTyCommandState);

  procedure Need(AHolds: Boolean; const AReason: string);
  begin
    if not AHolds and AState.Enabled then
    begin
      AState.Enabled := False;
      AState.Reason := AReason;
    end;
  end;

var
  Number: Integer;
  Place: TTyPlacedMark;
  Shown: TATSynEdit;
begin
  if not Assigned(FController) then
    Exit;
  Shown := FFocused();
  case AId of
    'workbench.bookmark.next', 'workbench.bookmark.previous',
    'workbench.bookmark.clear':
      Need(FController.Bookmarks.Count > 0, EditorDeskNeedsBookmark);
  else
    if NumberOf(AId, BookmarkGoPrefix, Number) then
      Need(FController.Bookmarks.TryTag(Number, Place),
        EditorDeskNoSuchBookmark)
    else
    begin
      Need(Assigned(FController.Document) and Assigned(Shown) and
        Shown.Visible, EditorDeskNeedsFile);
      if Copy(AId, 1, 7) = 'editor.' then
        Need(FFolds.CanFold(Shown), EditorDeskNothingToFold);
    end;
  end;
end;

end.
