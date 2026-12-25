unit tyfpcode.ui.debugdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, tyControls.Alert, tyfpcode.app.commandcenter, tyfpcode.app.controller,
  tyfpcode.core.linemarks, tyfpcode.debug.payload,
  tyfpcode.debug.valuetree,
  tyfpcode.ui.arrowdrag, tyfpcode.ui.bookmarksframe,
  tyfpcode.ui.breakpointframe,
  tyfpcode.ui.debugframe, tyfpcode.ui.editordesk,
  tyfpcode.ui.evaluateframe, tyfpcode.ui.framedialog,
  tyfpcode.ui.textframe, tyfpcode.ui.valuesframe;

type
  TTyIgnoreEvent = procedure(const AClassName: string) of object;

  TTyDebugDesk = class(TComponent)
  private
    FArrow: TTyArrowDrag;
    FArrowEpoch: Int64;
    FEditorDesk: TTyEditorDesk;
    FBreakpoint: TTyPlacedMark;
    FBreakpoints: TTyPlacedMarks;
    FBreakpointRevision: Integer;
    FController: TAppController;
    FDialog: TTyFrameDialog;
    FFocused: TTyFocusedEditor;
    FFrame: TTyRunDebugFrame;
    FGutterLine: Integer;
    FOnAsk: TNotifyEvent;
    FOnChooseFrame: TTyChosenFrameEvent;
    FOnGo: TTyPlaceEvent;
    FOnIgnore: TTyIgnoreEvent;
    FOnLaunch: TNotifyEvent;
    FOnReveal: TNotifyEvent;
    FProperties: TTyBreakpointFrame;
    FSeenChanges: Integer;
    FSeenHits: string;
    FEvaluate: TTyEvaluateFrame;
    FEvaluateDialog: TTyFrameDialog;
    FEvaluated: TTyValueTree;
    FIsInSight: Boolean;
    FText: TTyTextFrame;
    FTextDialog: TTyFrameDialog;
    FTextEpoch: Int64;
    FTextFrameNumber: Integer;
    FTextThread: Int64;
    FTextMayChange: Boolean;
    FTextOf: string;
    function CaretLine: Integer;
    function CaretWord: string;
    function CanIgnore: Boolean;
    function CurrentException: string;
    function HitsText: string;
    function HasBreakpoint(const APath: string; ALine: Integer): Boolean;
    function TryChosen(out APlace: TTyPlacedMark): Boolean;
    function AcceptProperties: Boolean;
    procedure EditBreakpoint(const APath: string; ALine: Integer);
    procedure HandleAlertAction(Sender: TObject; AAction: TTyAlertAction);
    procedure HandleBreakpointCheck(AIndex: Integer; AChecked: Boolean);
    procedure HandleBreakpointGo(Sender: TObject);
    procedure HandleBreakpointMenu(Sender: TObject);
    procedure HandleBreakpointProperties(Sender: TObject);
    procedure HandleBreakpointRemove(Sender: TObject);
    procedure HandleBreakpointRemoveAll(Sender: TObject);
    procedure HandleArrowBegin(Sender: TObject);
    procedure HandleArrowClick(ALine: Integer);
    procedure HandleArrowDrop(ALine: Integer);
    procedure HandleArrowTarget(ALine: Integer);
    procedure HandleGutterNext(Sender: TObject);
    procedure SetNext(ALine: Integer; AThread: Int64);
    procedure HandleGutterCursor(Sender: TObject);
    procedure HandleGutterEnable(Sender: TObject);
    procedure HandleGutterMenu(Sender: TObject);
    procedure HandleGutterProperties(Sender: TObject);
    procedure HandleGutterToggle(Sender: TObject);
    procedure Attach(AValues: TTyValuesFrame);
    procedure HandleAddWatch(const AExpression: string);
    procedure HandleAsk(Sender: TObject);
    procedure HandleChangeValue(const AExpression, AText: string);
    procedure HandleChooseFrame(AThread: Int64; AFrame: Integer);
    procedure HandleStackOpened(Sender: TObject);
    procedure HandleEvaluateClosed(Sender: TObject);
    procedure HandleOtherType(ASender: TObject; ANode: Integer);
    procedure HandleRefreshValues(Sender: TObject);
    function IsWhereTextIs: Boolean;
    procedure HandleTextChangeClick(Sender: TObject);
    procedure HandleShowText(const AExpression: string;
      ACanChange: Boolean);
    procedure HandleWatchExpression(AIndex: Integer; const AText: string);
    procedure Evaluate;
    procedure ShowTextWhenHere;
    procedure SetEnabled(const APath: string; ALine: Integer;
      AEnabled: Boolean);
    procedure ShowBreakpoints;
    procedure ShowStop;
  public
    constructor Create(AOwner: TComponent; AFocused: TTyFocusedEditor;
      const AEditors: array of TATSynEdit;
      AFrame: TTyRunDebugFrame); reintroduce;
    procedure Bind(AController: TAppController;
      AEditorDesk: TTyEditorDesk);
    procedure Refresh;
    procedure RunCommand(const AId: string);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    procedure SetGutterLine(ALine: Integer);
    property Arrow: TTyArrowDrag read FArrow;
    property Dialog: TTyFrameDialog read FDialog;
    property Properties: TTyBreakpointFrame read FProperties;
    property Evaluation: TTyEvaluateFrame read FEvaluate;
    property EvaluateDialog: TTyFrameDialog read FEvaluateDialog;
    property IsInSight: Boolean read FIsInSight write FIsInSight;
    property TextDialog: TTyFrameDialog read FTextDialog;
    property TextFrame: TTyTextFrame read FText;
    property OnAsk: TNotifyEvent read FOnAsk write FOnAsk;
    property OnChooseFrame: TTyChosenFrameEvent read FOnChooseFrame
      write FOnChooseFrame;
    property OnGo: TTyPlaceEvent read FOnGo write FOnGo;
    property OnIgnore: TTyIgnoreEvent read FOnIgnore write FOnIgnore;
    property OnLaunch: TNotifyEvent read FOnLaunch write FOnLaunch;
    property OnReveal: TNotifyEvent read FOnReveal write FOnReveal;
  end;

const
  DebugDeskCommands: array[0..5] of string = (
    'workbench.debug.evaluate', 'workbench.debug.setnext',
    'workbench.debug.runtocursor', 'workbench.debug.addwatch',
    'workbench.debug.breakpointproperties',
    'workbench.debug.ignoreexception');

resourcestring
  DebugDeskNeedsFile = 'Open a file first.';
  DebugDeskNotStopped = 'The program is not stopped.';
  EvaluateTitle = 'Evaluate/Modify';
  OtherTypeTitle = 'View As';
  OtherTypePrompt = 'The name of the type:';
  DebugDeskIsRunning = 'Pause the program first.';
  BreakpointTitleFormat = 'Breakpoint at %s:%d';
  BreakpointPlaceFormat = '%s:%d';
  BreakpointPassFormat = '  after %d times';
  DebugConditionFailed = 'The condition was not checked';
  DebugExceptionUnnamed = 'Exception';
  DebugDeskNoException = 'The program did not stop at an exception that ' +
    'can be ignored.';

type
  TTyAskType = function(var AType: string): Boolean;

function AskTypeInDialog(var AType: string): Boolean;

var
  AskForType: TTyAskType = @AskTypeInDialog;

implementation

uses
  Forms, Controls, Menus, ATStringProc, tyControls.Dialogs, tyfpcode.debug.breakpointdetail,
  tyfpcode.debug.client;

const
  PropertiesWidth = 440;
  PropertiesHeight = 236;
  SystemException = 'External';
  EvaluateWidth = 580;
  EvaluateHeight = 400;
  TextWidth_ = 560;
  TextHeight_ = 380;

function AskTypeInDialog(var AType: string): Boolean;
begin
  Result := TyInputQuery(OtherTypeTitle, OtherTypePrompt, AType);
end;

constructor TTyDebugDesk.Create(AOwner: TComponent;
  AFocused: TTyFocusedEditor; const AEditors: array of TATSynEdit;
  AFrame: TTyRunDebugFrame);
var
  Editor: TATSynEdit;
begin
  inherited Create(AOwner);
  FFocused := AFocused;
  FFrame := AFrame;
  FBreakpointRevision := -1;
  FSeenChanges := -1;
  FIsInSight := True;
  FFrame.StopAlert.OnAction := @HandleAlertAction;
  FFrame.OnBreakpointCheck := @HandleBreakpointCheck;
  FFrame.OnBreakpointGo := @HandleBreakpointGo;
  FFrame.OnChooseFrame := @HandleChooseFrame;
  FFrame.OnStackOpened := @HandleStackOpened;
  FFrame.BreakpointsMenu.OnPopup := @HandleBreakpointMenu;
  FFrame.GoToItem.OnClick := @HandleBreakpointGo;
  FFrame.PropertiesItem.OnClick := @HandleBreakpointProperties;
  FFrame.RemoveItem.OnClick := @HandleBreakpointRemove;
  FFrame.RemoveAllItem.OnClick := @HandleBreakpointRemoveAll;
  FFrame.GutterMenu.OnPopup := @HandleGutterMenu;
  FFrame.GutterToggleItem.OnClick := @HandleGutterToggle;
  FFrame.GutterEnableItem.OnClick := @HandleGutterEnable;
  FFrame.GutterPropertiesItem.OnClick := @HandleGutterProperties;
  FFrame.GutterCursorItem.OnClick := @HandleGutterCursor;
  FFrame.GutterNextItem.OnClick := @HandleGutterNext;
  FArrow := TTyArrowDrag.Create(Self, AEditors);
  FArrow.OnBegin := @HandleArrowBegin;
  FArrow.OnClick := @HandleArrowClick;
  FArrow.OnDrop := @HandleArrowDrop;
  FArrow.OnTarget := @HandleArrowTarget;
  Attach(FFrame.Locals);
  Attach(FFrame.Watch);
  FFrame.Watch.OnWatchText := @HandleWatchExpression;
  for Editor in AEditors do
  begin
    Editor.PopupGutterBm := FFrame.GutterMenu;
    Editor.PopupGutterNum := FFrame.GutterMenu;
  end;
end;

procedure TTyDebugDesk.Attach(AValues: TTyValuesFrame);
begin
  AValues.OnAddWatch := @HandleAddWatch;
  AValues.OnAsk := @HandleAsk;
  AValues.OnChangeValue := @HandleChangeValue;
  AValues.OnOtherType := @HandleOtherType;
  AValues.OnRefresh := @HandleRefreshValues;
  AValues.OnShowText := @HandleShowText;
end;

procedure TTyDebugDesk.Bind(AController: TAppController;
  AEditorDesk: TTyEditorDesk);
begin
  FController := AController;
  FEditorDesk := AEditorDesk;
  FArrow.OnArrow := @FEditorDesk.ArrowLine;
  FArrow.OnMay := @FController.MayMoveNextTo;
  FFrame.Locals.Bind(FController.DebugValues.Locals);
  FFrame.Watch.Bind(FController.DebugValues.Watched);
  FFrame.BindStack(FController.CallStack);
end;

function TTyDebugDesk.CaretLine: Integer;
var
  Editor: TATSynEdit;
begin
  Result := 0;
  Editor := FFocused();
  if Assigned(Editor) and (Editor.Carets.Count > 0) then
    Result := Editor.Carets[0].PosY + 1;
end;

function IsPart(AChar: WideChar): Boolean;
begin
  case AChar of
    'A'..'Z', 'a'..'z', '0'..'9', '_', '.', '^', '[', ']': Result := True;
  else
    Result := False;
  end;
end;

function TTyDebugDesk.CaretWord: string;
var
  Editor: TATSynEdit;
  First, Last: Integer;
  Line: UnicodeString;
begin
  Result := '';
  Editor := FFocused();
  if not Assigned(Editor) or (Editor.Carets.Count = 0) or
    not Editor.Strings.IsIndexValid(Editor.Carets[0].PosY) then
    Exit;
  Result := Trim(UTF8Encode(Editor.TextSelected));
  if Result <> '' then
    Exit;
  Line := Editor.Strings.Lines[Editor.Carets[0].PosY];
  First := Editor.Carets[0].PosX + 1;
  if First > Length(Line) + 1 then
    Exit;
  Last := First;
  while (First > 1) and IsPart(Line[First - 1]) do
    Dec(First);
  while (Last <= Length(Line)) and IsPart(Line[Last]) do
    Inc(Last);
  Result := UTF8Encode(Copy(Line, First, Last - First));
  while (Result <> '') and (Result[Length(Result)] = '.') do
    SetLength(Result, Length(Result) - 1);
end;

procedure TTyDebugDesk.ShowBreakpoints;
var
  Detail: TTyBreakpointDetail;
  Index: Integer;
  Rows: TTyBreakpointRows;
begin
  FBreakpoints := FController.Breakpoints.All;
  Rows := nil;
  SetLength(Rows, Length(FBreakpoints));
  for Index := 0 to High(FBreakpoints) do
  begin
    Detail := ReadBreakpointDetail(FBreakpoints[Index].Mark.Note);
    Rows[Index].Path := FBreakpoints[Index].Path;
    Rows[Index].Place := Format(BreakpointPlaceFormat, [ExtractFileName(
      FBreakpoints[Index].Path), FBreakpoints[Index].Mark.Line]);
    Rows[Index].Condition := Detail.Condition;
    if Detail.PassCount > 0 then
      Rows[Index].Condition := Trim(Rows[Index].Condition +
        Format(BreakpointPassFormat, [Detail.PassCount]));
    Rows[Index].Hits := FController.BreakpointHits(FBreakpoints[Index].Path,
      FBreakpoints[Index].Mark.Line);
    Rows[Index].IsEnabled := Detail.Enabled;
  end;
  FFrame.ShowBreakpoints(Rows);
end;

function TTyDebugDesk.CurrentException: string;
begin
  Result := '';
  if (FController.DebugState = dcsStopped) and
    (FController.DebugStop.Reason = dsrException) then
    Result := Trim(Copy(FController.DebugStop.ExceptionText, 1,
      Pos(':', FController.DebugStop.ExceptionText + ':') - 1));
end;

function TTyDebugDesk.CanIgnore: Boolean;
begin
  Result := IsValidIdent(CurrentException) and
    not SameText(CurrentException, SystemException);
end;

procedure TTyDebugDesk.ShowStop;
var
  Text, Title: string;
begin
  Text := '';
  Title := '';
  if FController.DebugState = dcsStopped then
    Text := FController.DebugStop.ExceptionText;
  if FController.DebugStop.Reason = dsrException then
  begin
    Title := CurrentException;
    Text := Trim(Copy(Text, Pos(':', Text + ':') + 1, MaxInt));
    if (Title = '') and (FController.DebugState = dcsStopped) then
      Title := DebugExceptionUnnamed;
  end
  else if Text <> '' then
    Title := DebugConditionFailed;
  FFrame.ShowStop(Title, Text, CanIgnore);
end;

function TTyDebugDesk.HitsText: string;
var
  Place: TTyPlacedMark;
begin
  Result := IntToStr(FController.Breakpoints.Revision);
  for Place in FController.Breakpoints.All do
    Result := Result + ' ' + IntToStr(FController.BreakpointHits(Place.Path,
      Place.Mark.Line));
end;

procedure TTyDebugDesk.Refresh;
begin
  if not Assigned(FController) then
    Exit;
  FController.DebugValues.Locals.IsShown := FIsInSight and
    not FFrame.LocalsSection.Collapsed;
  FController.DebugValues.Watched.IsShown := FIsInSight and
    not FFrame.WatchSection.Collapsed;
  if FIsInSight and not FFrame.StackSection.Collapsed then
    FController.AskDebugThreads;
  FFrame.Render;
  if Assigned(FEvaluate) then
    FEvaluate.Values.Render;
  ShowTextWhenHere;
  if (FController.Breakpoints.Revision <> FBreakpointRevision) or
    (FController.DebugChanges <> FSeenChanges) then
  begin
    FBreakpointRevision := FController.Breakpoints.Revision;
    if HitsText <> FSeenHits then
      ShowBreakpoints;
    FSeenHits := HitsText;
  end;
  if FArrow.IsDragging and ((FEditorDesk.ArrowLine = 0) or
    (FController.DebugStopEpoch <> FArrowEpoch)) then
    FArrow.Cancel;
  if FController.DebugChanges <> FSeenChanges then
  begin
    FSeenChanges := FController.DebugChanges;
    ShowStop;
  end;
end;

procedure TTyDebugDesk.HandleAlertAction(Sender: TObject;
  AAction: TTyAlertAction);
begin
  if Assigned(FOnIgnore) and CanIgnore then
    FOnIgnore(CurrentException);
end;

function TTyDebugDesk.TryChosen(out APlace: TTyPlacedMark): Boolean;
var
  Index: Integer;
begin
  Index := FFrame.BreakpointIndex;
  Result := (Index >= 0) and (Index <= High(FBreakpoints));
  APlace := Default(TTyPlacedMark);
  if Result then
    APlace := FBreakpoints[Index];
end;

procedure TTyDebugDesk.SetEnabled(const APath: string; ALine: Integer;
  AEnabled: Boolean);
var
  Detail: TTyBreakpointDetail;
begin
  Detail := FController.BreakpointDetail(APath, ALine);
  Detail.Enabled := AEnabled;
  FController.SetBreakpointDetail(APath, ALine, Detail);
end;

procedure TTyDebugDesk.HandleBreakpointCheck(AIndex: Integer;
  AChecked: Boolean);
begin
  if (AIndex >= 0) and (AIndex <= High(FBreakpoints)) then
    SetEnabled(FBreakpoints[AIndex].Path, FBreakpoints[AIndex].Mark.Line,
      AChecked);
end;

procedure TTyDebugDesk.HandleBreakpointGo(Sender: TObject);
var
  Place: TTyPlacedMark;
begin
  if TryChosen(Place) and Assigned(FOnGo) then
    FOnGo(Place.Path, Place.Mark.Line);
end;

procedure TTyDebugDesk.HandleBreakpointMenu(Sender: TObject);
var
  Place: TTyPlacedMark;
begin
  FFrame.GoToItem.Enabled := TryChosen(Place);
  FFrame.PropertiesItem.Enabled := FFrame.GoToItem.Enabled;
  FFrame.RemoveItem.Enabled := FFrame.GoToItem.Enabled;
  FFrame.RemoveAllItem.Enabled := Length(FBreakpoints) > 0;
end;

procedure TTyDebugDesk.HandleBreakpointProperties(Sender: TObject);
var
  Place: TTyPlacedMark;
begin
  if TryChosen(Place) then
    EditBreakpoint(Place.Path, Place.Mark.Line);
end;

procedure TTyDebugDesk.HandleBreakpointRemove(Sender: TObject);
var
  Place: TTyPlacedMark;
begin
  if TryChosen(Place) then
    FController.RemoveBreakpoint(Place.Path, Place.Mark.Line);
end;

procedure TTyDebugDesk.HandleBreakpointRemoveAll(Sender: TObject);
begin
  FController.RemoveAllBreakpoints;
end;

procedure TTyDebugDesk.EditBreakpoint(const APath: string; ALine: Integer);
begin
  if not Assigned(FProperties) then
  begin
    FProperties := TTyBreakpointFrame.Create(Self);
    FProperties.Name := 'BreakpointFrame';
    FDialog := TTyFrameDialog.CreateFor(Self, FProperties, PropertiesWidth,
      PropertiesHeight);
    FDialog.AnswerWith(FProperties.OkButton, FProperties.CancelButton);
    FDialog.OnAccept := @AcceptProperties;
  end;
  FBreakpoint.Path := APath;
  FBreakpoint.Mark.Line := ALine;
  FProperties.ShowDetail(FController.BreakpointDetail(APath, ALine));
  FDialog.Open(Format(BreakpointTitleFormat, [ExtractFileName(APath),
    ALine]));
end;

function TTyDebugDesk.AcceptProperties: Boolean;
begin
  FController.SetBreakpointDetail(FBreakpoint.Path, FBreakpoint.Mark.Line,
    FProperties.Detail);
  Result := True;
end;

function TTyDebugDesk.HasBreakpoint(const APath: string;
  ALine: Integer): Boolean;
begin
  Result := FController.Breakpoints.HasMark(APath, ALine);
end;

procedure TTyDebugDesk.SetGutterLine(ALine: Integer);
begin
  FGutterLine := ALine;
end;

function LineAt(AEditor: TATSynEdit; const AScreenPlace: TPoint): Integer;
var
  Details: TATEditorPosDetails;
  Place: TPoint;
begin
  Place := AEditor.ScreenToClient(AScreenPlace);
  Result := AEditor.ClientPosToCaretPos(ATPoint(Place.X, Place.Y),
    Details).Y + 1;
  if Details.BelowAllText then
    Result := 0;
end;

procedure TTyDebugDesk.HandleGutterMenu(Sender: TObject);
var
  Editor: TATSynEdit;
  IsLine, Known: Boolean;
begin
  if Sender is TPopupMenu then
  begin
    Editor := FFocused();
    if Assigned(Editor) then
      FGutterLine := LineAt(Editor, TPopupMenu(Sender).PopupPoint);
  end;
  IsLine := Assigned(FController.Document) and (FGutterLine > 0);
  Known := IsLine and HasBreakpoint(FController.Document.Path, FGutterLine);
  FFrame.GutterEnableItem.Enabled := Known;
  FFrame.GutterEnableItem.Checked := Known and FController.BreakpointDetail(
    FController.Document.Path, FGutterLine).Enabled;
  FFrame.GutterToggleItem.Enabled := IsLine;
  FFrame.GutterPropertiesItem.Enabled := IsLine;
  FFrame.GutterNextItem.Enabled := IsLine and
    (FController.DebugState = dcsStopped);
  FFrame.GutterCursorItem.Enabled := IsLine and
    ((FController.DebugState = dcsStopped) or
    not FController.Debugging and FController.CanLaunch);
end;

procedure TTyDebugDesk.HandleGutterToggle(Sender: TObject);
begin
  if Assigned(FController.Document) and (FGutterLine > 0) then
    FController.ToggleBreakpoint(FController.Document.Path, FGutterLine);
end;

procedure TTyDebugDesk.HandleGutterEnable(Sender: TObject);
begin
  if Assigned(FController.Document) and
    HasBreakpoint(FController.Document.Path, FGutterLine) then
    SetEnabled(FController.Document.Path, FGutterLine,
      not FController.BreakpointDetail(FController.Document.Path,
      FGutterLine).Enabled);
end;

procedure TTyDebugDesk.HandleGutterProperties(Sender: TObject);
begin
  if Assigned(FController.Document) and (FGutterLine > 0) then
    EditBreakpoint(FController.Document.Path, FGutterLine);
end;

procedure TTyDebugDesk.HandleGutterCursor(Sender: TObject);
begin
  if not Assigned(FController.Document) or (FGutterLine < 1) then
    Exit;
  if FController.RunToCursor(FController.Document.Path, FGutterLine) and
    not FController.Debugging and Assigned(FOnLaunch) then
    FOnLaunch(Self);
end;

procedure TTyDebugDesk.SetNext(ALine: Integer; AThread: Int64);
begin
  if Assigned(FController.Document) and FController.MoveNextStatement(
    FController.Document.Path, ALine, AThread) and Assigned(FOnAsk) then
    FOnAsk(Self);
end;

procedure TTyDebugDesk.HandleGutterNext(Sender: TObject);
begin
  SetNext(FGutterLine, 0);
end;

procedure TTyDebugDesk.HandleArrowBegin(Sender: TObject);
begin
  FArrowEpoch := FController.DebugStopEpoch;
  FController.AskNextPlaces;
  if Assigned(FOnAsk) then
    FOnAsk(Self);
end;

procedure TTyDebugDesk.HandleArrowClick(ALine: Integer);
begin
  FController.ToggleBreakpoint(FController.Document.Path, ALine);
  FEditorDesk.Refresh;
end;

procedure TTyDebugDesk.HandleArrowDrop(ALine: Integer);
begin
  if FController.DebugStopEpoch = FArrowEpoch then
    SetNext(ALine, FController.DebugStop.ThreadId);
end;

procedure TTyDebugDesk.HandleArrowTarget(ALine: Integer);
begin
  FEditorDesk.TargetLine := ALine;
end;

procedure TTyDebugDesk.HandleWatchExpression(AIndex: Integer;
  const AText: string);
begin
  FController.ChangeWatch(AIndex, AText);
  HandleAsk(Self);
end;

procedure TTyDebugDesk.HandleAsk(Sender: TObject);
begin
  FController.DebugValues.Poll;
  if Assigned(FOnAsk) then
    FOnAsk(Self);
end;

procedure TTyDebugDesk.HandleAddWatch(const AExpression: string);
begin
  FController.AddWatch(AExpression);
  HandleAsk(Self);
end;

procedure TTyDebugDesk.HandleChangeValue(const AExpression, AText: string);
begin
  if FController.DebugState <> dcsStopped then
    Exit;
  FController.ChangeValue(AExpression, AText);
  HandleAsk(Self);
end;

procedure TTyDebugDesk.HandleChooseFrame(AThread: Int64; AFrame: Integer);
begin
  if Assigned(FOnChooseFrame) then
    FOnChooseFrame(AThread, AFrame);
end;

procedure TTyDebugDesk.HandleStackOpened(Sender: TObject);
begin
  FController.RefreshCallStack;
  HandleAsk(Self);
end;

procedure TTyDebugDesk.HandleRefreshValues(Sender: TObject);
begin
  FController.DebugValues.Refresh(True);
  HandleAsk(Self);
end;

procedure TTyDebugDesk.HandleOtherType(ASender: TObject; ANode: Integer);
var
  Chosen: string;
  Generation: Integer;
  Values: TTyValuesFrame;
begin
  Values := ASender as TTyValuesFrame;
  Chosen := Values.Model.Node(ANode).ViewedAs;
  Generation := Values.Model.Generation;
  if AskForType(Chosen) and (Trim(Chosen) <> '') and
    (Values.Model.Generation = Generation) then
  begin
    Values.Model.ViewAs(ANode, Trim(Chosen));
    HandleAsk(Self);
  end;
end;

procedure TTyDebugDesk.HandleShowText(const AExpression: string;
  ACanChange: Boolean);
begin
  FTextOf := AExpression;
  FTextMayChange := ACanChange;
  FTextEpoch := FController.DebugStopEpoch;
  FTextFrameNumber := FController.DebugFrame;
  FTextThread := FController.DebugThread;
  FController.DebugValues.AskText(AExpression);
  HandleAsk(Self);
end;

function TTyDebugDesk.IsWhereTextIs: Boolean;
begin
  Result := (FController.DebugStopEpoch = FTextEpoch) and
    (FController.DebugFrame = FTextFrameNumber) and
    (FController.DebugThread = FTextThread);
end;

procedure TTyDebugDesk.HandleTextChangeClick(Sender: TObject);
begin
  if FText.IsChanged and IsWhereTextIs then
    HandleChangeValue(FTextOf, FText.TypedValue);
  FTextDialog.Finish;
end;

procedure TTyDebugDesk.ShowTextWhenHere;
var
  Reason, Text: string;
begin
  if not FController.DebugValues.TakeText(Text, Reason) then
    Exit;
  if not Assigned(FText) then
  begin
    FText := TTyTextFrame.Create(Self);
    FText.Name := 'ValueTextFrame';
    FTextDialog := TTyFrameDialog.CreateFor(Self, FText, TextWidth_,
      TextHeight_);
    FTextDialog.AnswerWith(nil, FText.CloseButton);
    FText.ChangeButton.OnClick := @HandleTextChangeClick;
  end;
  if Reason <> '' then
    FText.ShowPlain(Reason)
  else
    FText.ShowValue(Text, FTextMayChange and IsWhereTextIs);
  FTextDialog.Open(FTextOf);
end;

procedure TTyDebugDesk.Evaluate;
begin
  if not Assigned(FEvaluate) then
  begin
    FEvaluate := TTyEvaluateFrame.Create(Self);
    FEvaluate.Name := 'EvaluateFrame';
    FEvaluate.OnAddWatch := @HandleAddWatch;
    FEvaluateDialog := TTyFrameDialog.CreateFor(Self, FEvaluate,
      EvaluateWidth, EvaluateHeight);
    FEvaluateDialog.AnswerWith(nil, FEvaluate.CloseButton);
    FEvaluateDialog.OnCancelled := @HandleEvaluateClosed;
    Attach(FEvaluate.Values);
  end;
  if not Assigned(FEvaluated) then
    FEvaluated := FController.DebugValues.NewTree;
  FEvaluate.Values.Widths := FFrame.Locals.Widths;
  FEvaluate.Values.Bind(FEvaluated);
  FEvaluate.Evaluate(CaretWord);
  HandleAsk(Self);
  FEvaluateDialog.Open(EvaluateTitle);
end;

procedure TTyDebugDesk.HandleEvaluateClosed(Sender: TObject);
begin
  if Assigned(FEvaluated) then
    FEvaluated.ShowExpressions(nil, False);
end;

procedure TTyDebugDesk.RunCommand(const AId: string);
begin
  case AId of
    'workbench.debug.runtocursor':
      begin
        FGutterLine := CaretLine;
        HandleGutterCursor(Self);
      end;
    'workbench.debug.setnext':
      SetNext(CaretLine, 0);
    'workbench.debug.addwatch':
      begin
        if Assigned(FOnReveal) then
          FOnReveal(Self);
        FFrame.WatchSection.Collapsed := False;
        if CaretWord <> '' then
          HandleAddWatch(CaretWord)
        else
          FFrame.EditNewWatch;
      end;
    'workbench.debug.evaluate':
      Evaluate;
    'workbench.debug.ignoreexception':
      HandleAlertAction(Self, nil);
    'workbench.debug.breakpointproperties':
      EditBreakpoint(FController.Document.Path, CaretLine);
  end;
end;

procedure TTyDebugDesk.AskCommand(const AId: string;
  var AState: TTyCommandState);

  procedure Need(AHas: Boolean; const AReason: string);
  begin
    if AHas or not AState.Enabled then
      Exit;
    AState.Enabled := False;
    AState.Reason := AReason;
  end;

begin
  if AId = 'workbench.debug.ignoreexception' then
  begin
    Need(CanIgnore, DebugDeskNoException);
    Exit;
  end;
  if AId = 'workbench.debug.evaluate' then
  begin
    Need(FController.DebugState = dcsStopped, DebugDeskNotStopped);
    Exit;
  end;
  if AId <> 'workbench.debug.addwatch' then
    Need(Assigned(FController.Document), DebugDeskNeedsFile);
  if AId = 'workbench.debug.setnext' then
    Need(FController.DebugState = dcsStopped, DebugDeskNotStopped);
  if AId <> 'workbench.debug.runtocursor' then
    Exit;
  if FController.Debugging then
    Need(FController.DebugState = dcsStopped, DebugDeskIsRunning)
  else
    Need(FController.CanLaunch, AppMessageRunNeedsBuild);
end;

end.
