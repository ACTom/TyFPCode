unit tyfpcode.ui.codehints;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Types, ATSynEdit, ATStringProc,
  tyfpcode.app.completion,
  tyfpcode.app.controller, tyfpcode.app.preferences, tyfpcode.core.lexer,
  tyfpcode.create.snippet, tyfpcode.lang.protocol,
  tyfpcode.debug.valuetree, tyfpcode.ui.completionframe,
  tyfpcode.ui.hintframe, tyfpcode.ui.valuetip;

type
  TTyEditorTokenFunc = function(AEditor: TATSynEdit; ALine, AX: Integer;
    out AToken: TTyToken): Boolean of object;
  TTyEditorDoFunc = function(AEditor: TATSynEdit): Boolean of object;
  TTyActiveEditorFunc = function: TATSynEdit of object;
  TTyHintReasonEvent = procedure(const AReason: string) of object;

  TTyCodeHints = class(TComponent)
  private
    FAccepting: Boolean;
    FAcceptWanted: Boolean;
    FAskedTyped: string;
    FAskAgainAt: QWord;
    FAskAt: QWord;
    FNarrows: Boolean;
    FAskTries: Integer;
    FCallStamp: string;
    FListStamp: string;
    FInfoStamp: string;
    FAuto: Boolean;
    FCall: TTyHintFrame;
    FCallEditor: TATSynEdit;
    FCallLine: Integer;
    FCallStart: Integer;
    FCallPick: Integer;
    FCallAt: QWord;
    FCallAgainAt: QWord;
    FCallTries: Integer;
    FCheckAt: QWord;
    FCheckEditor: TATSynEdit;
    FCodeEditor: TATSynEdit;
    FController: TAppController;
    FEditor: TATSynEdit;
    FHost: TWinControl;
    FInfo: TTyHintFrame;
    FInfoAt: QWord;
    FInfoEditor: TATSynEdit;
    FInfoLine: Integer;
    FInfoStart: Integer;
    FInfoStop: Integer;
    FInfoValue: string;
    FInfoWord: string;
    FInfoAsked: Boolean;
    FLeaving: Boolean;
    FLeftLine: Integer;
    FLeftStart: Integer;
    FLine: Integer;
    FList: TTyCompletionFrame;
    FModel: TTyCompletionModel;
    FMoved: Boolean;
    FOnActiveEditor: TTyActiveEditorFunc;
    FOnExpandSnippet: TTyEditorDoFunc;
    FOnReason: TTyHintReasonEvent;
    FOnToken: TTyEditorTokenFunc;
    FOnWake: TNotifyEvent;
    FOpenAt: QWord;
    FPreferences: TTyPreferences;
    FRoutines: TStringArray;
    FSeenPath: string;
    FSeenVersion: QWord;
    FSession: Boolean;
    FShownAt: QWord;
    FSnippets: TTySnippetCatalog;
    FStart: Integer;
    FTip: TTyValueTipFrame;
    FTipModel: TTyValueTree;
    FTipLine: Integer;
    FTipStamp: string;
    FTipStart: Integer;
    FTrouble: string;
    FTroubleEditor: TATSynEdit;
    FTroubleLine: Integer;
    FTroubleStart: Integer;
    FTroubleStop: Integer;
    FWaiting: Boolean;
    function AcceptsNow: Boolean;
    function Before(AEditor: TATSynEdit): string;
    function Behind(AEditor: TATSynEdit): string;
    function CaretOf(AEditor: TATSynEdit): TPoint;
    function Inside(AEditor: TATSynEdit): string;
    function InText(AEditor: TATSynEdit; ALine, AX: Integer): Boolean;
    function IsPascal: Boolean;
    function NameUpTo(AEditor: TATSynEdit; ALine, AStop: Integer): string;
    function WordAt(AEditor: TATSynEdit; ALine, AX: Integer; out AStart,
      AStop: Integer): string;
    procedure Accept(ABrackets: Boolean);
    function LineAt(AIndex: Integer): UnicodeString;
    procedure OfferNear(const ACaret: TPoint);
    procedure AskCompletion;
    procedure AskSignature(AEditor: TATSynEdit);
    procedure BeginSession(AEditor: TATSynEdit; AAuto: Boolean);
    procedure CheckSyntax;
    procedure ClearTrouble;
    procedure FollowCall;
    procedure HandleAccept(Sender: TObject);
    procedure NoteDocument;
    procedure OfferWords;
    procedure PlaceBeside(AFrame: TControl; AEditor: TATSynEdit; ALine,
      AX: Integer; AAbove: Boolean);
    procedure SendSignature;
    function IsTyped(const AChoice: TTyChoice): Boolean;
    function LinesBefore(AEditor: TATSynEdit): string;
    function StampOf(AEditor: TATSynEdit): string;
    function InSight(AEditor: TATSynEdit; ALine: Integer): Boolean;
    procedure AcceptEverywhere(const AText: string);
    procedure FollowEditors;
    procedure ShowCall;
    procedure HandleTipAsk(Sender: TObject);
    procedure HandleTipEscape(Sender: TObject);
    procedure ShowInfoAt(const AHead, ANote, APlace: string);
    procedure ShowTip(const AExpression: string);
    procedure FollowTip;
    procedure ShowList(AKeepsRow: Boolean);
    procedure NarrowNow;
    procedure TakeCompletion;
    procedure TakeCode;
    function LanguageReady: Boolean;
    procedure TakeHover;
    procedure TakeSignature;
    procedure TakeTrouble;
    procedure Wake;
  public
    constructor Create(AOwner: TComponent; AHost: TWinControl;
      AController: TAppController; APreferences: TTyPreferences;
      ASnippets: TTySnippetCatalog); reintroduce;
    destructor Destroy; override;
    function HandleKey(var AKey: Word; AShift: TShiftState): Boolean;
    function ListOpen: Boolean;
    procedure BeforeTyping(AEditor: TATSynEdit; const AText: string);
    procedure AfterTyping(AEditor: TATSynEdit; const AText: string);
    procedure AfterErasing(AEditor: TATSynEdit);
    procedure CaretMoved(AEditor: TATSynEdit);
    procedure EditorLeft(AEditor: TATSynEdit);
    procedure HideAll;
    procedure HideInfo;
    procedure HideTip;
    function TipTakesEscape: Boolean;
    procedure HideList;
    procedure MouseOver(AEditor: TATSynEdit; AX, AY: Integer);
    procedure Poll;
    procedure ShowInfo(AEditor: TATSynEdit);
    procedure ShowParameters(AEditor: TATSynEdit);
    procedure CompleteCode(AEditor: TATSynEdit);
    procedure Suggest(AEditor: TATSynEdit);
    property Call: TTyHintFrame read FCall;
    property Info: TTyHintFrame read FInfo;
    property List: TTyCompletionFrame read FList;
    property Tip: TTyValueTipFrame read FTip;
    property Trouble: string read FTrouble;
    property OnActiveEditor: TTyActiveEditorFunc read FOnActiveEditor
      write FOnActiveEditor;
    property OnExpandSnippet: TTyEditorDoFunc read FOnExpandSnippet
      write FOnExpandSnippet;
    property OnReason: TTyHintReasonEvent read FOnReason write FOnReason;
    property OnToken: TTyEditorTokenFunc read FOnToken write FOnToken;
    property OnWake: TNotifyEvent read FOnWake write FOnWake;
  end;

resourcestring
  HintPlaceFormat = '%s, line %d';
  HintRoutineFormat = '%d of %d:  %s';
  HintValueFormat = '%s = %s';
  HintNothingToComplete = 'There is nothing to complete here.';

implementation

uses
  LCLType, Graphics, Math, tyfpcode.app.parameters,
  tyfpcode.lang.contextbuilder, tyfpcode.lang.nearnames,
  tyfpcode.lang.symbolscan,
  tyfpcode.debug.client, tyfpcode.debug.payload,
  tyfpcode.ui.editorchange, tyfpcode.ui.theme,
  ATSynEdit_Commands, ATSynEdit_LineParts, ATSynEdit_Markers;

const
  JustOpenedMs = 150;
  AskAgainMs = 300;
  CallWaitMs = 60;
  CallTries = 3;
  UsesLines = 80;
  FurthestCallLines = 40;
  WordsAround = 1500;
  ShortestWord = 3;
  AcceptingSigns = ['.', '(', ')', '[', ']', ';', ',', ':', '+', '-', '*',
    '/', '=', '<', '>', '^', '@', ' '];
  TroubleTag = 7101;

function IsWordChar(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= '0') and (AChar <= '9')) or (AChar = '_');
end;

constructor TTyCodeHints.Create(AOwner: TComponent; AHost: TWinControl;
  AController: TAppController; APreferences: TTyPreferences;
  ASnippets: TTySnippetCatalog);
begin
  inherited Create(AOwner);
  FHost := AHost;
  FController := AController;
  FPreferences := APreferences;
  FSnippets := ASnippets;
  FModel := TTyCompletionModel.Create;
  FLeftLine := -1;
  FList := TTyCompletionFrame.Create(AOwner);
  FList.Name := 'CompletionFrame';
  FList.Visible := False;
  FList.Parent := AHost;
  FList.OnAccept := @HandleAccept;
  FCall := TTyHintFrame.Create(AOwner);
  FCall.Name := 'ParameterHint';
  FCall.Visible := False;
  FCall.Parent := AHost;
  FInfo := TTyHintFrame.Create(AOwner);
  FInfo.Name := 'QuickInfo';
  FInfo.Visible := False;
  FInfo.Parent := AHost;
  FTip := TTyValueTipFrame.Create(AOwner);
  FTip.Name := 'ValueTip';
  FTip.Visible := False;
  FTip.Parent := AHost;
  FTip.Values.OnAsk := @HandleTipAsk;
  FTip.Values.OnEscape := @HandleTipEscape;
end;

destructor TTyCodeHints.Destroy;
begin
  FModel.Free;
  inherited Destroy;
end;

procedure TTyCodeHints.Wake;
begin
  if Assigned(FOnWake) then
    FOnWake(Self);
end;

function TTyCodeHints.CaretOf(AEditor: TATSynEdit): TPoint;
begin
  Result := Point(0, -1);
  if Assigned(AEditor) and (AEditor.Carets.Count > 0) and
    AEditor.Strings.IsIndexValid(AEditor.Carets[0].PosY) then
    Result := Point(AEditor.Carets[0].PosX, AEditor.Carets[0].PosY);
end;

function TTyCodeHints.LinesBefore(AEditor: TATSynEdit): string;
var
  Index, Last: Integer;
begin
  Result := '';
  Last := CaretOf(AEditor).Y;
  for Index := Max(0, Last - UsesLines) to Last - 1 do
    Result := Result + UTF8Encode(AEditor.Strings.Lines[Index]) + #10;
  Result := Result + Before(AEditor);
end;

function TTyCodeHints.Before(AEditor: TATSynEdit): string;
var
  Caret: TPoint;
begin
  Caret := CaretOf(AEditor);
  Result := '';
  if Caret.Y >= 0 then
    Result := UTF8Encode(Copy(AEditor.Strings.Lines[Caret.Y], 1, Caret.X));
end;

function TTyCodeHints.Behind(AEditor: TATSynEdit): string;
var
  Caret: TPoint;
begin
  Caret := CaretOf(AEditor);
  Result := '';
  if Caret.Y >= 0 then
    Result := UTF8Encode(Copy(AEditor.Strings.Lines[Caret.Y], Caret.X + 1,
      MaxInt));
end;

function TTyCodeHints.InText(AEditor: TATSynEdit; ALine,
  AX: Integer): Boolean;
var
  Token: TTyToken;
begin
  Result := (AX > 0) and Assigned(FOnToken) and
    FOnToken(AEditor, ALine, AX - 1, Token) and
    (Token.Kind in [tkComment, tkString, tkDirective, tkNumber]);
end;

function TTyCodeHints.IsPascal: Boolean;
begin
  Result := Assigned(FController.Document) and
    IsPascalSourcePath(FController.Document.Path);
end;

function TTyCodeHints.WordAt(AEditor: TATSynEdit; ALine, AX: Integer;
  out AStart, AStop: Integer): string;
var
  Line: UnicodeString;
begin
  Result := '';
  AStart := AX;
  AStop := AX;
  if not AEditor.Strings.IsIndexValid(ALine) then
    Exit;
  Line := AEditor.Strings.Lines[ALine];
  if AX > Length(Line) then
    Exit;
  while (AStart > 0) and IsWordChar(Line[AStart]) do
    Dec(AStart);
  while (AStop < Length(Line)) and IsWordChar(Line[AStop + 1]) do
    Inc(AStop);
  Result := UTF8Encode(Copy(Line, AStart + 1, AStop - AStart));
end;

function TTyCodeHints.NameUpTo(AEditor: TATSynEdit; ALine,
  AStop: Integer): string;
var
  Line: UnicodeString;
  Start: Integer;
begin
  Line := AEditor.Strings.Lines[ALine];
  Start := AStop;
  while (Start > 0) and (IsWordChar(Line[Start]) or
    ((Line[Start] = '.') and (Start > 1) and
    IsWordChar(Line[Start - 1]))) do
    Dec(Start);
  Result := UTF8Encode(Copy(Line, Start + 1, AStop - Start));
end;

procedure TTyCodeHints.PlaceBeside(AFrame: TControl; AEditor: TATSynEdit;
  ALine, AX: Integer; AAbove: Boolean);
var
  Left_, LineHeight, Room, Top_: Integer;
  Place: TATPoint;
begin
  Place := AEditor.CaretPosToClientPos(Point(AX, ALine));
  LineHeight := AEditor.TextCharSize.Y;
  Left_ := EnsureRange(AEditor.Left + Place.X, 0,
    Max(0, FHost.ClientWidth - AFrame.Width));
  Room := FHost.ClientHeight;
  if AAbove then
  begin
    Top_ := AEditor.Top + Place.Y - AFrame.Height - 2;
    if Top_ < 0 then
      Top_ := AEditor.Top + Place.Y + LineHeight + 2;
  end
  else
  begin
    Top_ := AEditor.Top + Place.Y + LineHeight + 2;
    if (Top_ + AFrame.Height > Room) and
      (AEditor.Top + Place.Y - AFrame.Height - 2 >= 0) then
      Top_ := AEditor.Top + Place.Y - AFrame.Height - 2;
  end;
  Top_ := EnsureRange(Top_, 0, Max(0, Room - AFrame.Height));
  AFrame.SetBounds(Left_, Top_, AFrame.Width, AFrame.Height);
  if AFrame.Visible then
    Exit;
  AFrame.Visible := True;
  AFrame.BringToFront;
end;

function TTyCodeHints.ListOpen: Boolean;
begin
  Result := FList.Visible;
end;

procedure TTyCodeHints.HideList;
begin
  FList.Visible := False;
  FSession := False;
  FWaiting := False;
  FAskAt := 0;
  FNarrows := False;
  FOpenAt := 0;
  FMoved := False;
  FController.ForgetAnswer(lrkCompletion);
end;

procedure TTyCodeHints.HideInfo;
begin
  FInfo.Visible := False;
  FInfoAt := 0;
  FInfoAsked := False;
  FInfoWord := '';
  FController.ForgetAnswer(lrkHover);
end;

procedure TTyCodeHints.HideAll;
begin
  HideList;
  HideInfo;
  HideTip;
  FCall.Visible := False;
  FRoutines := nil;
  FCallAt := 0;
  FCallTries := 0;
  FController.ForgetAnswer(lrkSignature);
end;

procedure TTyCodeHints.EditorLeft(AEditor: TATSynEdit);
begin
  FLeaving := True;
  Wake;
end;

procedure TTyCodeHints.HandleAccept(Sender: TObject);
begin
  FAcceptWanted := True;
  Wake;
end;

procedure TTyCodeHints.BeginSession(AEditor: TATSynEdit; AAuto: Boolean);
var
  Caret: TPoint;
  Reason, Trigger: string;
begin
  NoteDocument;
  Caret := CaretOf(AEditor);
  if Caret.Y < 0 then
    Exit;
  FEditor := AEditor;
  FAuto := AAuto;
  FMoved := False;
  FAskTries := CallTries;
  FLine := Caret.Y;
  FStart := Caret.X - Length(UTF8Decode(TypedWord(Before(AEditor))));
  FSession := True;
  FWaiting := False;
  FModel.Open(IsMemberAccess(Before(AEditor)));
  if IsPascal then
    OfferNear(Caret);
  if IsPascal and not InUsesClause(LinesBefore(AEditor)) then
  begin
    if FPreferences.Flag(PrefHintKeywords) then
      FModel.OfferKeywords;
    if FPreferences.Flag(PrefHintSnippets) then
      for Trigger in FSnippets.Triggers do
        FModel.OfferSnippet(Trigger, FSnippets.DescriptionOf(Trigger));
  end;
  if IsPascal and FController.LanguageAvailable(Reason) then
    AskCompletion
  else
  begin
    OfferWords;
    if not AAuto and (FModel.Narrow(TypedWord(Before(AEditor))) = 0) and
      Assigned(FOnReason) then
      FOnReason(Reason);
  end;
  ShowList(False);
end;

function TTyCodeHints.LineAt(AIndex: Integer): UnicodeString;
begin
  Result := FEditor.Strings.Lines[AIndex];
end;

function KindTextOf(AKind: TTySymbolKind): string;
begin
  case AKind of
    sykClass, sykRecord, sykInterface, sykType: Result := 'Type';
    sykRoutine, sykMethod: Result := 'Procedure';
    sykProperty: Result := 'Property';
    sykConstant, sykEnumValue: Result := 'Const';
  else
    Result := 'Var';
  end;
end;

procedure TTyCodeHints.OfferNear(const ACaret: TPoint);

  procedure OfferOf(const AOwner: string; ANearness: TTyNearness);
  var
    Symbol: TTyScannedSymbol;
  begin
    for Symbol in FController.Symbols.DeclaredIn(
      FController.Document.Path, AOwner) do
      FModel.OfferNear(Symbol.Name, '', KindTextOf(Symbol.Kind), ANearness,
        Symbol.TakesParameters);
  end;

var
  Head: string;
  Near: TTyNearName;
  Place: TTyNearPlace;
begin
  if not Assigned(FController.Document) then
    Exit;
  Head := Before(FEditor);
  if FModel.MembersOnly and not SameText(TypedWord(Copy(Head, 1,
    Length(Head) - Length(TypedWord(Head)) - 1)), 'self') then
    Exit;
  Place := NamesNear(@LineAt, ACaret.Y, ACaret.X);
  if not FModel.MembersOnly then
    for Near in Place.Names do
      FModel.OfferNear(Near.Name, Near.Declaration, KindTextOf(Near.Kind),
        nnLocal, Near.TakesParameters);
  if Place.Owner <> '' then
    OfferOf(Place.Owner, nnMember);
  if not FModel.MembersOnly and not InUsesClause(LinesBefore(FEditor)) then
    OfferOf('', nnUnit);
end;

procedure TTyCodeHints.AskCompletion;
var
  Caret: TPoint;
begin
  Caret := CaretOf(FEditor);
  FAskAt := 0;
  FAskedTyped := TypedWord(Before(FEditor));
  FWaiting := True;
  FAskAgainAt := GetTickCount64 + AskAgainMs;
  FController.AskLanguage(lrkCompletion, Caret.Y + 1,
    Caret.X + 1, FAskedTyped);
  Wake;
end;

procedure TTyCodeHints.OfferWords;
var
  First, Index, Last, Place, Start: Integer;
  Known: TStringList;
  Line: UnicodeString;
  Word: string;
begin
  First := Max(0, FLine - WordsAround);
  Last := Min(FEditor.Strings.Count - 1, FLine + WordsAround);
  Known := TStringList.Create;
  try
    Known.Sorted := True;
    Known.Duplicates := dupIgnore;
    for Index := First to Last do
    begin
      Line := FEditor.Strings.Lines[Index];
      Place := 1;
      while Place <= Length(Line) do
      begin
        if not IsWordChar(Line[Place]) then
        begin
          Inc(Place);
          Continue;
        end;
        Start := Place;
        while (Place <= Length(Line)) and IsWordChar(Line[Place]) do
          Inc(Place);
        if (Place - Start < ShortestWord) or
          ((Line[Start] >= '0') and (Line[Start] <= '9')) or
          ((Index = FLine) and (Start = FStart + 1)) then
          Continue;
        Known.Add(UTF8Encode(Copy(Line, Start, Place - Start)));
      end;
    end;
    for Word in Known do
      FModel.OfferWord(Word);
  finally
    Known.Free;
  end;
end;

function TTyCodeHints.IsTyped(const AChoice: TTyChoice): Boolean;
var
  Typed: string;
begin
  Typed := TypedWord(Before(FEditor));
  Result := (AChoice.Source <> tcsSnippet) and ((AChoice.Text = Typed) or
    ((AChoice.Source = tcsKeyword) and SameText(AChoice.Text, Typed)));
end;

procedure TTyCodeHints.ShowList(AKeepsRow: Boolean);
var
  After, Chosen: TTyChoice;
  Count: Integer;
  Kept: string;
begin
  Kept := '';
  Chosen := Default(TTyChoice);
  if FList.Visible and FList.TryChosen(Chosen) and AKeepsRow and FMoved then
    Kept := Chosen.Text;
  Count := FModel.Narrow(TypedWord(Before(FEditor)));
  if (Count = 0) or ((Count = 1) and IsTyped(FModel.Shown[0])) then
  begin
    FList.Visible := False;
    Exit;
  end;
  FList.ShowChoices(FModel.Shown, Kept);
  FList.TryChosen(After);
  FMoved := (Kept <> '') and (After.Text = Kept);
  if not FList.Visible or (AKeepsRow and (After.Text <> Chosen.Text)) then
    FShownAt := GetTickCount64;
  PlaceBeside(FList, FEditor, FLine, FStart, False);
  FListStamp := StampOf(FEditor);
end;

procedure TTyCodeHints.NarrowNow;
begin
  if FNarrows and FSession then
    ShowList(False);
  FNarrows := False;
end;

procedure TTyCodeHints.TakeCompletion;
var
  Answer: TTyLangResponse;
begin
  NarrowNow;
  if FSession and (FAskAt > 0) and (GetTickCount64 >= FAskAt) then
    AskCompletion;
  if FSession and FWaiting and
    not FController.AnswerIsComing(lrkCompletion) then
  begin
    if GetTickCount64 < FAskAgainAt then
      Exit;
    if TypedWord(Before(FEditor)) <> FAskedTyped then
      FAskTries := CallTries;
    if FAskTries > 0 then
    begin
      Dec(FAskTries);
      AskCompletion;
      Exit;
    end;
    FWaiting := False;
    OfferWords;
    ShowList(True);
    Exit;
  end;
  if not FController.TakeAnswer(lrkCompletion, Answer) or not FSession then
    Exit;
  FWaiting := False;
  FModel.TakeAnswer(Answer.Items, Answer.Truncated);
  ShowList(True);
  if Answer.Truncated and
    (TypedWord(Before(FEditor)) <> FAskedTyped) then
    AskCompletion;
  if not FAuto and not FList.Visible and (Answer.Reason <> '') and
    Assigned(FOnReason) then
    FOnReason(Answer.Reason);
end;

procedure TTyCodeHints.Suggest(AEditor: TATSynEdit);
begin
  if not Assigned(AEditor) then
    Exit;
  HideInfo;
  FLeftLine := -1;
  FOpenAt := 0;
  BeginSession(AEditor, False);
end;

function TTyCodeHints.AcceptsNow: Boolean;
var
  Chosen: TTyChoice;
begin
  Result := FList.TryChosen(Chosen) and
    (FPreferences.Flag(PrefHintEnter) or FMoved) and
    not IsTyped(Chosen) and
    (not FAuto or FMoved or (GetTickCount64 - FShownAt >= JustOpenedMs));
end;

procedure TTyCodeHints.AcceptEverywhere(const AText: string);
var
  Editor: TATSynEdit;
  Index: Integer;
begin
  Editor := FEditor;
  FModel.NoteChosen(AText);
  FAccepting := True;
  try
    Editor.Strings.BeginUndoGroup;
    try
      for Index := 1 to Length(UTF8Decode(TypedWord(Before(Editor)))) do
        Editor.DoCommand(cCommand_KeyBackspace, TATCommandInvoke.Internal);
      Editor.TextInsertAtCarets(UTF8Decode(AText), False, False, False);
    finally
      Editor.Strings.EndUndoGroup;
    end;
  finally
    FAccepting := False;
  end;
  HideList;
end;

function TTyCodeHints.StampOf(AEditor: TATSynEdit): string;
begin
  Result := Format('%d:%d:%d:%d:%d', [AEditor.LineTop,
    AEditor.ScrollHorz.SmoothPos, AEditor.ClientWidth, AEditor.ClientHeight,
    AEditor.Left]);
end;

function TTyCodeHints.InSight(AEditor: TATSynEdit; ALine: Integer): Boolean;
var
  Top_: Integer;
begin
  Top_ := AEditor.CaretPosToClientPos(Point(0, ALine)).Y;
  Result := AEditor.Visible and (ALine >= AEditor.LineTop) and
    (Top_ >= 0) and (Top_ + AEditor.TextCharSize.Y div 2 <
    AEditor.ClientHeight);
end;

procedure TTyCodeHints.FollowEditors;
begin
  if FList.Visible and (StampOf(FEditor) <> FListStamp) then
    if InSight(FEditor, FLine) then
    begin
      PlaceBeside(FList, FEditor, FLine, FStart, False);
      FListStamp := StampOf(FEditor);
    end
    else
      HideList;
  if FCall.Visible and (StampOf(FCallEditor) <> FCallStamp) then
    if InSight(FCallEditor, CaretOf(FCallEditor).Y) then
      ShowCall
    else
      FCall.Visible := False;
  if FInfo.Visible and (StampOf(FInfoEditor) <> FInfoStamp) then
    HideInfo;
end;

procedure TTyCodeHints.Accept(ABrackets: Boolean);
var
  Chosen: TTyChoice;
  Editor: TATSynEdit;
  Insertion: TTyInsertion;
  Shift, After: TPoint;
  Start, Stop: Integer;
begin
  NarrowNow;
  if not FList.Visible or not FList.TryChosen(Chosen) then
    Exit;
  Editor := FEditor;
  if Editor.Carets.Count > 1 then
  begin
    AcceptEverywhere(Chosen.Text);
    Exit;
  end;
  WordAt(Editor, FLine, CaretOf(Editor).X, Start, Stop);
  Insertion := InsertionOf(Chosen, Before(Editor),
    UTF8Encode(Copy(Editor.Strings.Lines[FLine], Stop + 1, MaxInt)),
    ABrackets and FPreferences.Flag(PrefHintBrackets));
  FModel.NoteChosen(Chosen.Text);
  HideList;
  FAccepting := True;
  try
    Editor.Strings.BeginUndoGroup;
    try
      Editor.Strings.TextReplaceRange(FStart, FLine, Stop, FLine,
        UTF8Decode(Insertion.Text), Shift, After, False);
    finally
      Editor.Strings.EndUndoGroup;
    end;
    Editor.DoCaretSingle(FStart + Length(UTF8Decode(Insertion.Text)) -
      Insertion.CaretBack, FLine);
    Editor.Modified := True;
    Editor.DoEventChange(FLine);
    Editor.Update(True);
    if Insertion.IsSnippet and Assigned(FOnExpandSnippet) then
      FOnExpandSnippet(Editor);
  finally
    FAccepting := False;
  end;
  FLeftLine := FLine;
  FLeftStart := FStart;
  if Insertion.OpensParameters and FPreferences.Flag(PrefHintParameters)
    then
    AskSignature(Editor);
end;

procedure TTyCodeHints.BeforeTyping(AEditor: TATSynEdit;
  const AText: string);
begin
  HideInfo;
  if FMoved then
    NarrowNow;
  if not FList.Visible or not FMoved or (AEditor <> FEditor) or
    (Length(AText) <> 1) or not (AText[1] in AcceptingSigns) then
    Exit;
  Accept(False);
end;

procedure TTyCodeHints.AfterTyping(AEditor: TATSynEdit;
  const AText: string);
var
  Caret: TPoint;
begin
  if FAccepting then
    Exit;
  Caret := CaretOf(AEditor);
  if (Caret.Y < 0) or (AEditor.Carets.Count > 1) then
    Exit;
  if (AText = '(') or (AText = ',') or ((AText = ')') and
    (FRoutines <> nil)) then
    if FPreferences.Flag(PrefHintParameters) and IsPascal and
      not InText(AEditor, Caret.Y, Caret.X) then
    begin
      FCallEditor := AEditor;
      FCallAt := GetTickCount64 + CallWaitMs;
      Wake;
    end;
  if FSession and (AEditor = FEditor) then
    Exit;
  if (Caret.Y = FLeftLine) and (Caret.X - Length(UTF8Decode(TypedWord(
    Before(AEditor)))) = FLeftStart) then
    Exit;
  FLeftLine := -1;
  if not FPreferences.Flag(PrefHintCompletion) or
    not OpensByItself(Before(AEditor),
    FPreferences.Number(PrefHintLetters)) or
    InText(AEditor, Caret.Y, Caret.X) then
  begin
    FOpenAt := 0;
    Exit;
  end;
  FEditor := AEditor;
  FOpenAt := GetTickCount64 +
    QWord(FPreferences.Number(PrefHintDelay));
  Wake;
end;

procedure TTyCodeHints.AfterErasing(AEditor: TATSynEdit);
begin
  FOpenAt := 0;
end;

procedure TTyCodeHints.CaretMoved(AEditor: TATSynEdit);
var
  Caret: TPoint;
begin
  if FAccepting then
    Exit;
  Caret := CaretOf(AEditor);
  if AEditor = FCallEditor then
    FollowCall;
  if FSession and (AEditor = FEditor) then
  begin
    if (Caret.Y <> FLine) or (Caret.X < FStart) or
      (Caret.X - Length(UTF8Decode(TypedWord(Before(AEditor)))) <> FStart)
      then
    begin
      HideList;
      Exit;
    end;
    if FModel.Truncated and (TypedWord(Before(AEditor)) <> FAskedTyped) then
      FAskAt := GetTickCount64 +
        QWord(FPreferences.Number(PrefHintDelay));
    FNarrows := True;
    Wake;
  end;
end;

procedure TTyCodeHints.NoteDocument;
begin
  if not Assigned(FController.Document) then
    Exit;
  if not SameFileName(FController.Document.Path, FSeenPath) then
  begin
    FSeenPath := FController.Document.Path;
    FSeenVersion := FController.Document.Version;
    FCheckAt := 0;
    HideAll;
    ClearTrouble;
    Exit;
  end;
  if FController.Document.Version = FSeenVersion then
    Exit;
  FSeenVersion := FController.Document.Version;
  ClearTrouble;
  FCheckAt := 0;
  if not FPreferences.Flag(PrefHintSyntax) or not IsPascal or
    not Assigned(FOnActiveEditor) then
    Exit;
  FCheckEditor := FOnActiveEditor();
  if Assigned(FCheckEditor) then
    FCheckAt := GetTickCount64 +
      QWord(FPreferences.Number(PrefHintSyntaxDelay));
end;

function TTyCodeHints.HandleKey(var AKey: Word;
  AShift: TShiftState): Boolean;
var
  Chosen: TTyChoice;
begin
  Result := True;
  NarrowNow;
  if FTip.Visible and not (AKey in [VK_SHIFT, VK_CONTROL, VK_MENU]) then
  begin
    HideTip;
    if AKey = VK_ESCAPE then
    begin
      AKey := 0;
      Exit;
    end;
  end;
  if (AKey = VK_ESCAPE) and (AShift = []) then
  begin
    if not FList.Visible and not FCall.Visible and not FInfo.Visible then
    begin
      HideList;
      Exit(False);
    end;
    AKey := 0;
    if FList.Visible then
    begin
      FLeftLine := FLine;
      FLeftStart := FStart;
      HideList;
    end
    else
      HideAll;
    Exit;
  end;
  if FInfo.Visible and not (AKey in [VK_SHIFT, VK_CONTROL, VK_MENU]) then
    HideInfo;
  if (AShift = []) and FList.Visible then
  begin
    case AKey of
      VK_UP: FList.MoveSelection(-1);
      VK_DOWN: FList.MoveSelection(1);
      VK_PRIOR: FList.MoveSelection(-CompletionPageRows);
      VK_NEXT: FList.MoveSelection(CompletionPageRows);
      VK_RETURN:
        if AcceptsNow then
          Accept(True)
        else
        begin
          HideList;
          Exit(False);
        end;
      VK_TAB:
        if FList.TryChosen(Chosen) and IsTyped(Chosen) then
        begin
          HideList;
          Exit(False);
        end
        else
          Accept(True);
    else
      Exit(False);
    end;
    if AKey in [VK_UP, VK_DOWN, VK_PRIOR, VK_NEXT] then
      FMoved := True;
    AKey := 0;
    Exit;
  end;
  if (AShift = []) and FCall.Visible and (Length(FRoutines) > 1) and
    (AKey in [VK_UP, VK_DOWN]) then
  begin
    if AKey = VK_UP then
      FCallPick := (FCallPick + High(FRoutines)) mod Length(FRoutines)
    else
      FCallPick := (FCallPick + 1) mod Length(FRoutines);
    AKey := 0;
    ShowCall;
    Exit;
  end;
  Result := False;
end;

procedure TTyCodeHints.AskSignature(AEditor: TATSynEdit);
var
  Caret: TPoint;
begin
  NoteDocument;
  FCallAt := 0;
  Caret := CaretOf(AEditor);
  if Caret.Y < 0 then
    Exit;
  FCallEditor := AEditor;
  FCallTries := CallTries;
  SendSignature;
end;

procedure TTyCodeHints.SendSignature;
var
  Caret: TPoint;
begin
  Caret := CaretOf(FCallEditor);
  if Caret.Y < 0 then
    Exit;
  FCallAgainAt := GetTickCount64 + AskAgainMs;
  FController.AskLanguage(lrkSignature, Caret.Y + 1,
    Caret.X + 1, '');
  Wake;
end;

function TTyCodeHints.LanguageReady: Boolean;
var
  Reason: string;
begin
  Result := FController.LanguageAvailable(Reason);
  if not Result and Assigned(FOnReason) then
    FOnReason(Reason);
end;

procedure TTyCodeHints.ShowParameters(AEditor: TATSynEdit);
begin
  if Assigned(AEditor) and LanguageReady then
    AskSignature(AEditor);
end;

procedure TTyCodeHints.CompleteCode(AEditor: TATSynEdit);
var
  Caret: TPoint;
begin
  Caret := CaretOf(AEditor);
  if (Caret.Y < 0) or not LanguageReady then
    Exit;
  NoteDocument;
  HideAll;
  FCodeEditor := AEditor;
  FController.AskLanguage(lrkCompleteCode, Caret.Y + 1,
    Caret.X + 1, '');
  Wake;
end;

procedure TTyCodeHints.TakeCode;
var
  Answer: TTyLangResponse;
  Line: Integer;
begin
  if not FController.TakeAnswer(lrkCompleteCode, Answer) then
    Exit;
  if Length(Answer.Items) = 0 then
  begin
    if Assigned(FOnReason) then
      if Answer.Reason = '' then
        FOnReason(HintNothingToComplete)
      else
        FOnReason(Answer.Reason);
    Exit;
  end;
  FAccepting := True;
  try
    TakeEditorText(FCodeEditor, UTF8Decode(Answer.Items[0].Text));
    Line := Answer.Items[0].Line - 1;
    if FCodeEditor.Strings.IsIndexValid(Line) then
      FCodeEditor.DoGotoPos(Point(Answer.Items[0].Column - 1, Line),
        Point(-1, -1), 5, 5, True, TATEditorActionIfFolded.Unfold);
  finally
    FAccepting := False;
  end;
end;

procedure TTyCodeHints.TakeSignature;
var
  Answer: TTyLangResponse;
  Index: Integer;
  Line: UnicodeString;
begin
  if (FCallTries > 0) and not FController.AnswerIsComing(lrkSignature) then
  begin
    if GetTickCount64 >= FCallAgainAt then
    begin
      Dec(FCallTries);
      SendSignature;
    end;
    Exit;
  end;
  if not FController.TakeAnswer(lrkSignature, Answer) then
    Exit;
  FCallTries := 0;
  FRoutines := nil;
  if (Length(Answer.Items) = 0) or
    not FCallEditor.Strings.IsIndexValid(Answer.Items[0].Line - 1) then
  begin
    FCall.Visible := False;
    Exit;
  end;
  SetLength(FRoutines, Length(Answer.Items));
  for Index := 0 to High(FRoutines) do
    FRoutines[Index] := Answer.Items[Index].Text;
  FCallLine := Answer.Items[0].Line - 1;
  Line := FCallEditor.Strings.Lines[FCallLine];
  FCallStart := Answer.Items[0].Column;
  while (FCallStart <= Length(Line)) and (Line[FCallStart] <> '(') and
    (Line[FCallStart] <> '[') do
    Inc(FCallStart);
  FCallPick := FittingRoutine(FRoutines, Answer.Items[0].Depth, 0);
  FollowCall;
end;

function TTyCodeHints.Inside(AEditor: TATSynEdit): string;
var
  Caret: TPoint;
  Index: Integer;
begin
  Result := '';
  Caret := CaretOf(AEditor);
  for Index := FCallLine to Caret.Y do
  begin
    if Index > FCallLine then
      Result := Result + #10;
    Result := Result + UTF8Encode(AEditor.Strings.Lines[Index]);
  end;
  Result := Copy(Result, Length(UTF8Encode(Copy(
    AEditor.Strings.Lines[FCallLine], 1, FCallStart))) + 1,
    Length(Result) - Length(UTF8Encode(Copy(
    AEditor.Strings.Lines[FCallLine], 1, FCallStart))) -
    Length(Behind(AEditor)));
end;

procedure TTyCodeHints.FollowCall;
var
  Caret: TPoint;
  Parameter: Integer;
begin
  if FRoutines = nil then
    Exit;
  Caret := CaretOf(FCallEditor);
  if (Caret.Y < FCallLine) or (Caret.Y > FCallLine + FurthestCallLines) or
    ((Caret.Y = FCallLine) and (Caret.X < FCallStart)) or
    not FCallEditor.Strings.IsIndexValid(FCallLine) or
    not ParameterAt(Inside(FCallEditor), Parameter) then
  begin
    FRoutines := nil;
    FCall.Visible := False;
    Exit;
  end;
  FCallPick := FittingRoutine(FRoutines, Parameter, FCallPick);
  ShowCall;
end;

procedure TTyCodeHints.ShowCall;
var
  Head: string;
  Lead, Parameter: Integer;
  Parts: TTyParameterParts;
  Strong: TTyParameterPart;
begin
  if not ParameterAt(Inside(FCallEditor), Parameter) then
    Exit;
  Head := FRoutines[FCallPick];
  Parts := ParametersOf(Head);
  Strong := Default(TTyParameterPart);
  if Parameter <= High(Parts) then
    Strong := Parts[Parameter];
  Lead := 0;
  if Length(FRoutines) > 1 then
  begin
    Lead := Length(Head);
    Head := Format(HintRoutineFormat, [FCallPick + 1, Length(FRoutines),
      Head]);
    Lead := Length(Head) - Lead;
  end;
  FCall.ShowHint_(Head, Strong.Start + Lead, Strong.Length, '', '');
  PlaceBeside(FCall, FCallEditor, CaretOf(FCallEditor).Y,
    Max(0, CaretOf(FCallEditor).X - 1), True);
  FCallStamp := StampOf(FCallEditor);
end;

procedure TTyCodeHints.MouseOver(AEditor: TATSynEdit; AX, AY: Integer);
var
  Details: TATEditorPosDetails;
  Place: TPoint;
  Start, Stop: Integer;
  Word: string;
begin
  Place := AEditor.ClientPosToCaretPos(ATPoint(AX, AY), Details);
  Word := '';
  Start := 0;
  Stop := 0;
  if (Place.Y >= 0) and not Details.EndOfWrappedLine and
    AEditor.Strings.IsIndexValid(Place.Y) and
    (Place.X <= AEditor.Strings.LinesLen[Place.Y]) then
    Word := WordAt(AEditor, Place.Y, Place.X, Start, Stop);
  if (Word <> '') and (FInfoEditor = AEditor) and (FInfoLine = Place.Y) and
    (FInfoStart = Start) and (FInfoWord = Word) then
    Exit;
  HideInfo;
  if (Word = '') or not FPreferences.Flag(PrefHintInfo) then
    Exit;
  FInfoEditor := AEditor;
  FInfoLine := Place.Y;
  FInfoStart := Start;
  FInfoStop := Stop;
  FInfoWord := Word;
  FInfoAt := GetTickCount64 + QWord(FPreferences.Number(PrefHintInfoDelay));
end;

procedure TTyCodeHints.ShowInfo(AEditor: TATSynEdit);
var
  Caret: TPoint;
begin
  if not Assigned(AEditor) then
    Exit;
  NoteDocument;
  HideInfo;
  HideList;
  Caret := CaretOf(AEditor);
  if Caret.Y < 0 then
    Exit;
  FInfoWord := WordAt(AEditor, Caret.Y, Caret.X, FInfoStart, FInfoStop);
  if FInfoWord = '' then
    Exit;
  FInfoEditor := AEditor;
  FInfoLine := Caret.Y;
  FInfoAt := 1;
  Wake;
end;

procedure TTyCodeHints.ShowInfoAt(const AHead, ANote, APlace: string);
begin
  FInfo.ShowHint_(AHead, 0, 0, ANote, APlace);
  PlaceBeside(FInfo, FInfoEditor, FInfoLine, FInfoStart, False);
  FInfoStamp := StampOf(FInfoEditor);
end;

procedure TTyCodeHints.HideTip;
var
  HadFocus: Boolean;
begin
  if not FTip.Visible then
    Exit;
  HadFocus := FTip.Values.HasFocusInside;
  FTip.Visible := False;
  FTipModel.ShowExpressions(nil, False);
  if HadFocus and Assigned(FInfoEditor) and FInfoEditor.CanSetFocus then
    FInfoEditor.SetFocus;
end;

function TTyCodeHints.TipTakesEscape: Boolean;
begin
  Result := FTip.Visible and not FTip.Values.ValuesTree.IsEditing;
end;

procedure TTyCodeHints.HandleTipAsk(Sender: TObject);
begin
  FController.DebugValues.Poll;
  Wake;
end;

procedure TTyCodeHints.HandleTipEscape(Sender: TObject);
begin
  HideTip;
end;

procedure TTyCodeHints.ShowTip(const AExpression: string);
begin
  if not Assigned(FTipModel) then
  begin
    FTipModel := FController.DebugValues.NewTree;
    FTip.Values.Bind(FTipModel);
  end;
  FTipModel.ShowExpressions([AExpression], False);
  FTipModel.Open(FTipModel.Roots[0], True);
  FTip.Begin_;
  PlaceBeside(FTip, FInfoEditor, FInfoLine, FInfoStart, False);
  FTipLine := FInfoLine;
  FTipStamp := StampOf(FInfoEditor);
  FTipStart := FInfoStart;
  HandleTipAsk(Self);
end;

procedure TTyCodeHints.FollowTip;
begin
  if not FTip.Visible then
    Exit;
  FTip.Values.Render;
  if FTip.FitHeight then
    PlaceBeside(FTip, FInfoEditor, FTipLine, FTipStart, False);
  if (FController.DebugState <> dcsStopped) or
    (StampOf(FInfoEditor) <> FTipStamp) or
    FTip.IsLeft((FInfoWord <> '') and (FInfoLine = FTipLine) and
    (FInfoStart = FTipStart)) then
    HideTip;
end;

procedure TTyCodeHints.TakeHover;
var
  Answer: TTyLangResponse;
  Place: string;
  Value: TTyDebugVariable;
begin
  if (FInfoAt > 0) and (GetTickCount64 >= FInfoAt) then
  begin
    FInfoAt := 0;
    if FList.Visible or not FInfoEditor.Strings.IsIndexValid(FInfoLine) then
      Exit;
    if (FTrouble <> '') and (FTroubleEditor = FInfoEditor) and
      (FTroubleLine = FInfoLine) and (FTroubleStart <= FInfoStop) and
      (FTroubleStop >= FInfoStart) then
    begin
      ShowInfoAt(FTrouble, '', '');
      Exit;
    end;
    if InText(FInfoEditor, FInfoLine, FInfoStart + 1) then
      Exit;
    if FController.DebugState = dcsStopped then
    begin
      FInfoValue := NameUpTo(FInfoEditor, FInfoLine, FInfoStop);
      FInfoAsked := FController.PeekValue(FInfoValue);
    end
    else
      FInfoAsked := IsPascal and FController.AskLanguage(lrkHover,
        FInfoLine + 1, FInfoStart + 1, '');
    if FInfoAsked then
      Wake;
    Exit;
  end;
  if not FInfoAsked then
    Exit;
  if FController.TakePeek(FInfoValue, Value) then
  begin
    FInfoAsked := False;
    if Value.Number > 0 then
      ShowTip(FInfoValue)
    else if (Value.Value <> '') and not Value.Waits then
      ShowInfoAt(Format(HintValueFormat, [FInfoValue, Value.Value]), '',
        '');
    Exit;
  end;
  if not FController.TakeAnswer(lrkHover, Answer) then
    Exit;
  FInfoAsked := False;
  if Length(Answer.Items) = 0 then
    Exit;
  Place := '';
  if Answer.Items[0].Path <> '' then
    Place := Format(HintPlaceFormat, [ExtractFileName(
      Answer.Items[0].Path), Answer.Items[0].Line]);
  ShowInfoAt(Answer.Items[0].Text, Answer.Items[0].Detail, Place);
end;

procedure TTyCodeHints.ClearTrouble;
begin
  if (FTrouble <> '') and Assigned(FTroubleEditor) then
  begin
    FTroubleEditor.Attribs.DeleteWithTag(TroubleTag);
    FTroubleEditor.Update;
  end;
  FTrouble := '';
  FController.ForgetAnswer(lrkDiagnostics);
end;

procedure TTyCodeHints.CheckSyntax;
var
  Reason: string;
begin
  if (FCheckAt = 0) or (GetTickCount64 < FCheckAt) then
    Exit;
  FCheckAt := 0;
  if FController.LanguageAvailable(Reason) and IsPascal then
    FController.AskLanguage(lrkDiagnostics, 1, 1, '');
end;

procedure TTyCodeHints.TakeTrouble;
var
  Answer: TTyLangResponse;
  Look: TATLinePart;
  Tags: TATMarkerTags;
  Word: string;
begin
  if not FController.TakeAnswer(lrkDiagnostics, Answer) then
    Exit;
  ClearTrouble;
  if (Length(Answer.Items) = 0) or not Assigned(FCheckEditor) or
    not Assigned(FController.Document) or
    not SameFileName(Answer.Items[0].Path, FController.Document.Path) or
    not FCheckEditor.Strings.IsIndexValid(Answer.Items[0].Line - 1) then
    Exit;
  FTroubleEditor := FCheckEditor;
  FTroubleLine := Answer.Items[0].Line - 1;
  FTrouble := Answer.Items[0].Text;
  FTroubleStart := Answer.Items[0].Column - 1;
  Word := WordAt(FTroubleEditor, FTroubleLine, FTroubleStart, FTroubleStart,
    FTroubleStop);
  if Word = '' then
    FTroubleStop := FTroubleStart + 1;
  InitLinePart(Look);
  Look.ColorFont := clNone;
  Look.ColorBG := clNone;
  Look.ColorBorder := ThemeTokenColor('--danger');
  Look.BorderDown := TATLineStyle.Wave;
  Tags.Init(TroubleTag, 0);
  FTroubleEditor.Attribs.Add(Point(FTroubleStart, FTroubleLine),
    Point(FTroubleStop - FTroubleStart, 0), Tags, @Look);
  FTroubleEditor.Update;
end;

procedure TTyCodeHints.Poll;
begin
  if FAcceptWanted then
  begin
    FAcceptWanted := False;
    FLeaving := False;
    Accept(True);
    if FEditor.CanSetFocus then
      FEditor.SetFocus;
  end;
  if FLeaving then
  begin
    FLeaving := False;
    if not FTip.Visible or not FTip.Values.HasFocusInside then
      HideAll;
  end;
  NoteDocument;
  if (FOpenAt > 0) and (GetTickCount64 >= FOpenAt) then
  begin
    FOpenAt := 0;
    if OpensByItself(Before(FEditor), FPreferences.Number(
      PrefHintLetters)) then
      BeginSession(FEditor, True);
  end;
  TakeCompletion;
  if (FCallAt > 0) and (GetTickCount64 >= FCallAt) then
    AskSignature(FCallEditor);
  if Assigned(FCallEditor) then
    TakeSignature;
  if Assigned(FInfoEditor) then
    TakeHover;
  if Assigned(FCodeEditor) then
    TakeCode;
  CheckSyntax;
  TakeTrouble;
  FollowEditors;
  FollowTip;
end;

end.
