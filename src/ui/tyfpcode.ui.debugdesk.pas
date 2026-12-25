unit tyfpcode.ui.debugdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, tyControls.ValueListEditor,
  tyControls.Alert, tyfpcode.app.commandcenter, tyfpcode.app.controller,
  tyfpcode.core.linemarks, tyfpcode.debug.payload,
  tyfpcode.ui.bookmarksframe, tyfpcode.ui.breakpointframe,
  tyfpcode.ui.debugframe, tyfpcode.ui.editordesk,
  tyfpcode.ui.framedialog;

type
  TTyIgnoreEvent = procedure(const AClassName: string) of object;

  TTyDebugDesk = class(TComponent)
  private
    FBreakpoint: TTyPlacedMark;
    FBreakpoints: TTyPlacedMarks;
    FBreakpointRevision: Integer;
    FController: TAppController;
    FDialog: TTyFrameDialog;
    FFocused: TTyFocusedEditor;
    FFrame: TTyRunDebugFrame;
    FGutterLine: Integer;
    FOnGo: TTyPlaceEvent;
    FOnIgnore: TTyIgnoreEvent;
    FOnLaunch: TNotifyEvent;
    FProperties: TTyBreakpointFrame;
    FSeenChanges: Integer;
    FSeenWatches: Integer;
    function CaretLine: Integer;
    function CaretWord: string;
    function CanIgnore: Boolean;
    function CurrentException: string;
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
    procedure HandleGutterCursor(Sender: TObject);
    procedure HandleGutterEnable(Sender: TObject);
    procedure HandleGutterMenu(Sender: TObject);
    procedure HandleGutterProperties(Sender: TObject);
    procedure HandleGutterToggle(Sender: TObject);
    procedure HandleVariableChanging(Sender: TObject; ARow: TTyValueRow;
      var AText: string; var AAllow: Boolean);
    procedure HandleWatchExpression(AIndex: Integer; const AText: string);
    procedure HandleWatchValue(AIndex: Integer; const AText: string);
    procedure SetEnabled(const APath: string; ALine: Integer;
      AEnabled: Boolean);
    procedure ShowBreakpoints;
    procedure ShowStop;
    procedure ShowWatches;
  public
    constructor Create(AOwner: TComponent; AFocused: TTyFocusedEditor;
      const AEditors: array of TATSynEdit;
      AFrame: TTyRunDebugFrame); reintroduce;
    procedure Bind(AController: TAppController);
    procedure Refresh;
    procedure RunCommand(const AId: string);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    procedure SetGutterLine(ALine: Integer);
    property Dialog: TTyFrameDialog read FDialog;
    property Properties: TTyBreakpointFrame read FProperties;
    property OnGo: TTyPlaceEvent read FOnGo write FOnGo;
    property OnIgnore: TTyIgnoreEvent read FOnIgnore write FOnIgnore;
    property OnLaunch: TNotifyEvent read FOnLaunch write FOnLaunch;
  end;

const
  DebugDeskCommands: array[0..3] of string = (
    'workbench.debug.runtocursor', 'workbench.debug.addwatch',
    'workbench.debug.breakpointproperties',
    'workbench.debug.ignoreexception');

resourcestring
  DebugDeskNeedsFile = 'Open a file first.';
  DebugDeskIsRunning = 'Pause the program first.';
  BreakpointTitleFormat = 'Breakpoint at %s:%d';
  BreakpointPlaceFormat = '%s:%d';
  BreakpointConditionFormat = '  when %s';
  BreakpointPassFormat = '  after %d times';
  DebugConditionFailed = 'The condition was not checked';
  DebugExceptionUnnamed = 'Exception';
  DebugDeskNoException = 'The program did not stop at an exception that ' +
    'can be ignored.';

implementation

uses
  Forms, Controls, Menus, ATStringProc, tyfpcode.debug.breakpointdetail,
  tyfpcode.debug.client;

const
  PropertiesWidth = 440;
  PropertiesHeight = 236;
  SystemException = 'External';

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
  FSeenWatches := -1;
  FFrame.StopAlert.OnAction := @HandleAlertAction;
  FFrame.OnBreakpointCheck := @HandleBreakpointCheck;
  FFrame.BreakpointsList.OnDblClick := @HandleBreakpointGo;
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
  FFrame.OnWatchExpression := @HandleWatchExpression;
  FFrame.OnWatchValue := @HandleWatchValue;
  FFrame.VariablesEditor.OnValueChanging := @HandleVariableChanging;
  for Editor in AEditors do
  begin
    Editor.PopupGutterBm := FFrame.GutterMenu;
    Editor.PopupGutterNum := FFrame.GutterMenu;
  end;
end;

procedure TTyDebugDesk.Bind(AController: TAppController);
begin
  FController := AController;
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

function BreakpointText(const APlace: TTyPlacedMark): string;
var
  Detail: TTyBreakpointDetail;
begin
  Detail := ReadBreakpointDetail(APlace.Mark.Note);
  Result := Format(BreakpointPlaceFormat, [ExtractFileName(APlace.Path),
    APlace.Mark.Line]);
  if Detail.Condition <> '' then
    Result := Result + Format(BreakpointConditionFormat,
      [Detail.Condition]);
  if Detail.PassCount > 0 then
    Result := Result + Format(BreakpointPassFormat, [Detail.PassCount]);
end;

procedure TTyDebugDesk.ShowBreakpoints;
var
  Checked: array of Boolean;
  Index: Integer;
  Texts: TStringArray;
begin
  FBreakpoints := FController.Breakpoints.All;
  Texts := nil;
  Checked := nil;
  SetLength(Texts, Length(FBreakpoints));
  SetLength(Checked, Length(FBreakpoints));
  for Index := 0 to High(FBreakpoints) do
  begin
    Texts[Index] := BreakpointText(FBreakpoints[Index]);
    Checked[Index] := ReadBreakpointDetail(
      FBreakpoints[Index].Mark.Note).Enabled;
  end;
  FFrame.ShowBreakpoints(Texts, Checked);
end;

procedure TTyDebugDesk.ShowWatches;
var
  Index: Integer;
  Rows: TTyWatchRows;
  Watch: TTyDebugWatch;
begin
  Rows := nil;
  SetLength(Rows, Length(FController.WatchList));
  for Index := 0 to High(Rows) do
  begin
    Watch := FController.WatchAt(Index);
    Rows[Index].Expression := Watch.Expression;
    Rows[Index].Value := Watch.Value.Value;
    Rows[Index].TypeName := Watch.Value.TypeName;
    if Watch.Error <> '' then
      Rows[Index].Value := Watch.Error;
  end;
  FFrame.ShowWatches(Rows, FController.DebugState = dcsStopped);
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

procedure TTyDebugDesk.Refresh;
begin
  if not Assigned(FController) then
    Exit;
  FFrame.Poll;
  if FController.Breakpoints.Revision <> FBreakpointRevision then
  begin
    FBreakpointRevision := FController.Breakpoints.Revision;
    ShowBreakpoints;
  end;
  if (FController.DebugChanges <> FSeenChanges) or
    (FController.WatchRevision <> FSeenWatches) then
  begin
    FSeenChanges := FController.DebugChanges;
    FSeenWatches := FController.WatchRevision;
    ShowWatches;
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
  Index := FFrame.BreakpointsList.ItemIndex;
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
end;

procedure TTyDebugDesk.HandleGutterMenu(Sender: TObject);
var
  Editor: TATSynEdit;
  Known: Boolean;
begin
  if Sender is TPopupMenu then
  begin
    Editor := FFocused();
    if Assigned(Editor) then
      FGutterLine := LineAt(Editor, TPopupMenu(Sender).PopupPoint);
  end;
  Known := Assigned(FController.Document) and (FGutterLine > 0) and
    HasBreakpoint(FController.Document.Path, FGutterLine);
  FFrame.GutterEnableItem.Enabled := Known;
  FFrame.GutterEnableItem.Checked := Known and FController.BreakpointDetail(
    FController.Document.Path, FGutterLine).Enabled;
  FFrame.GutterCursorItem.Enabled := Assigned(FController.Document) and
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

procedure TTyDebugDesk.HandleVariableChanging(Sender: TObject;
  ARow: TTyValueRow; var AText: string; var AAllow: Boolean);
begin
  AAllow := False;
  if (FController.DebugState = dcsStopped) and (AText <> ARow.Value) then
    FController.ChangeValue(ARow.Key, AText);
end;

procedure TTyDebugDesk.HandleWatchExpression(AIndex: Integer;
  const AText: string);
begin
  FController.ChangeWatch(AIndex, AText);
end;

procedure TTyDebugDesk.HandleWatchValue(AIndex: Integer;
  const AText: string);
begin
  if AIndex <= High(FController.WatchList) then
    FController.ChangeValue(FController.WatchList[AIndex], AText);
end;

procedure TTyDebugDesk.RunCommand(const AId: string);
begin
  case AId of
    'workbench.debug.runtocursor':
      begin
        FGutterLine := CaretLine;
        HandleGutterCursor(Self);
      end;
    'workbench.debug.addwatch':
      if CaretWord <> '' then
        FController.AddWatch(CaretWord)
      else
        FFrame.EditNewWatch;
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
  if AId <> 'workbench.debug.addwatch' then
    Need(Assigned(FController.Document), DebugDeskNeedsFile);
  if AId <> 'workbench.debug.runtocursor' then
    Exit;
  if FController.Debugging then
    Need(FController.DebugState = dcsStopped, DebugDeskIsRunning)
  else
    Need(FController.CanLaunch, AppMessageRunNeedsBuild);
end;

end.
