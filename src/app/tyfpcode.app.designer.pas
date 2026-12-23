unit tyfpcode.app.designer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, tyfpcode.core.process,
  tyfpcode.design.protocol, tyfpcode.design.client, tyfpcode.design.details,
  tyfpcode.design.scene, tyfpcode.design.layout,
  tyfpcode.app.projectunits;

type
  TTyDesignerState = (tdsClosed, tdsLoading, tdsReady, tdsRefused,
    tdsStopped);

  TTyDesignerPart = (tdpState, tdpPicture, tdpScene, tdpSelection, tdpRows,
    tdpCatalog, tdpVerbs, tdpWaiting, tdpMessage);
  TTyDesignerParts = set of TTyDesignerPart;

  ITyDesignerDocuments = interface
    ['{5D9C2E0B-40B4-4C1E-9A56-3C2F0E5C1D77}']
    function Version(const APath: string): QWord;
    function Read(const APath: string; out AText: string): Boolean;
    procedure Write(const APath, AText: string);
    function CanUndo(const APath: string): Boolean;
    function CanRedo(const APath: string): Boolean;
    procedure Undo(const APath: string);
    procedure Redo(const APath: string);
    function Folders(const APath: string): TStringArray;
    function LazarusFolder: string;
    function Frames(const AUnitPath: string): TTyProjectForms;
    procedure NeedPackage(const AUnitPath, AName, AComponentUnit: string);
    function UnitOfType(const AType, AComponentUnit,
      APackage: string): string;
  end;

  TTyDesignerPartsEvent = procedure(Sender: TObject;
    AParts: TTyDesignerParts) of object;
  TTyDesignerPlaceEvent = procedure(Sender: TObject; const APath: string;
    ALine, AColumn: Integer) of object;
  TTyDesignerTextEvent = procedure(Sender: TObject;
    const AText: string) of object;

  TTyDesignerStep = (tdtForward, tdtBackward);
  TTyTreeDrop = (ttdBefore, ttdInside, ttdAfter);
  TTyDesignComponentList = array of TTyDesignComponent;

  TTyDesignerLeft = record
    LfmPath: string;
    UnitPath: string;
    LfmText: string;
    Version: QWord;
  end;

  TTyDesigner = class
  private
    FCatalog: TTyDesignComponents;
    FCatalogAsked: Boolean;
    FChanges: array of TTyDesignerRequest;
    FClient: TTyDesignerClient;
    FDocuments: ITyDesignerDocuments;
    FExpanded: TStringList;
    FFrame: TTyDesignFrame;
    FFrames: TTyProjectForms;
    FInFlight: Boolean;
    FInFlightSince: QWord;
    FKnownVersion: QWord;
    FLeft: TTyDesignerLeft;
    FLfmPath: string;
    FLfmText: string;
    FLosses: Integer;
    FMessage: string;
    FMissingClass: string;
    FNewHandlers: TStringList;
    FOnCopied: TTyDesignerTextEvent;
    FOpensDialog: Boolean;
    FOnParts: TTyDesignerPartsEvent;
    FOnShowPlace: TTyDesignerPlaceEvent;
    FPendingParts: TTyDesignerParts;
    FReadOnlyReason: string;
    FReason: string;
    FRetryAt: QWord;
    FRows: TTyDesignRows;
    FScene: TTyDesignScene;
    FSelection: TStringArray;
    FSentSelection: string;
    FShowAfter: string;
    FShowing: Boolean;
    FState: TTyDesignerState;
    FUnitPath: string;
    FVerbs: TTyDesignVerbs;
    FVerbsFor: string;
    function UnitOfClass(const AClassText: string;
      out APackage: string): string;
    function GetCanChange: Boolean;
    function GetPrimary: string;
    function GetWaiting: Boolean;
    procedure AddMissingHandlers;
    procedure NoteNewHandlers(const ABefore, AAfter: string);
    procedure AskCatalog;
    procedure AskAboutSelection;
    function InspectedNames: string;
    procedure AskAboutForm;
    procedure AskFrame;
    procedure CommitLeft(const AChange: TTyDesignChange;
      const ARequest: TTyDesignerRequest);
    procedure ClearMessage;
    procedure Commit(const AChange: TTyDesignChange;
      const ARequest: TTyDesignerRequest);
    procedure DropMissingSelection;
    procedure FollowInUnit(const ABefore, AAfter: string;
      const AChange: TTyDesignChange; const ARequest: TTyDesignerRequest);
    procedure HandleAnswer(Sender: TObject;
      const ARequest: TTyDesignerRequest;
      const AResponse: TTyDesignerResponse);
    procedure HandleLost(Sender: TObject);
    procedure LoadText(const AText: string);
    procedure Note(AParts: TTyDesignerParts);
    procedure Queue(const ARequest: TTyDesignerRequest);
    procedure SendNext;
    procedure SetState(AState: TTyDesignerState; const AReason: string);
    procedure ShowHandler(const AName: string);
    procedure TakeScene(const APayload: string);
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ADocuments: ITyDesignerDocuments; const AHostPath,
      ASessionId: string);
    destructor Destroy; override;
    procedure Open(const ALfmPath, AUnitPath: string);
    procedure Close;
    procedure Restart(ASafeMode: Boolean);
    procedure UseHost(const APath: string);
    procedure Warm;
    procedure Poll;
    procedure FlushParts;

    procedure Select(const ANames: array of string);
    procedure ToggleSelected(const AName: string);
    procedure SelectParent;
    procedure SelectNext(AStep: TTyDesignerStep);
    procedure SelectAll;
    procedure SelectWithin(const AArea: TRect; const AParent: string;
      AAdd: Boolean);
    function IsSelected(const AName: string): Boolean;
    function SelectionItems: TTyDesignPlaces;

    procedure MoveSelection(ADeltaX, ADeltaY, AGrow, ATall: Integer);
    procedure PlaceComponents(const APlaces: TTyDesignPlaces;
      const ALabel: string);
    procedure Arrange(ACommand: TTyLayoutCommand; AGrid: Integer);
    procedure ScaleSelection(APercent: Integer);
    procedure Reorder(const ATo: string);
    procedure MoveToParent(const AParent: string;
      const APlaces: TTyDesignPlaces);
    function CanDrop(const ANames: array of string; const ATarget: string;
      ADrop: TTyTreeDrop): Boolean;
    procedure Drop(const ANames: array of string; const ATarget: string;
      ADrop: TTyTreeDrop);
    function SelectedControl(out AItem: TTyDesignSceneItem): Boolean;
    function AnchorTargets: TStringArray;
    procedure Anchor(AEdge: TTyAnchorEdge; const AAnchor: TTyDesignAnchor);
    procedure SpaceAround(AValue: Integer);
    function ClassesToChangeTo: TTyDesignComponentList;
    procedure ChangeClass(const AName, AClassText: string);
    procedure SetTabOrder(const ANames: TStringArray);
    procedure Delete_;
    procedure CopySelection(ACut: Boolean);
    procedure Paste(const AText: string);
    procedure AddComponent(const AClassText, AParent: string;
      AMargin: Integer);
    procedure CreateComponent(const AClassText, AParent: string;
      ALeft, ATop, AWidth, AHeight: Integer);
    procedure Rename(const AName, ANewName: string);
    procedure SetProperty(const APath, AValue: string);
    procedure ResetProperty(const APath: string);
    procedure EditProperty(const APath: string; const ADesk: TRect);
    procedure SetEvent(const APath, AHandler: string);
    procedure OpenEvent(const APath: string);
    procedure RunVerb(const AAction: string; const ADesk: TRect);
    procedure AddMenuItem(const AParent, ACaption: string; APlace: Integer);
    procedure MoveMenuItem(const AName, AParent: string; APlace: Integer);
    procedure EditDefault(const ADesk: TRect);
    procedure Press(const AName: string; AX, AY: Integer);
    procedure RaiseDialog;
    procedure SetExpanded(const APath: string; AExpanded: Boolean);
    function FittingHandlers(AIndex: Integer): TStringArray;
    function NewHandlerName(const APath: string): string;

    function CanUndo: Boolean;
    function CanRedo: Boolean;
    procedure Undo;
    procedure Redo;
    function WaitedMs: QWord;

    property OpensDialog: Boolean read FOpensDialog;
    property CanChange: Boolean read GetCanChange;
    property Catalog: TTyDesignComponents read FCatalog;
    property Client: TTyDesignerClient read FClient;
    property Expanded: TStringList read FExpanded;
    property Frame: TTyDesignFrame read FFrame;
    property Frames: TTyProjectForms read FFrames;
    property LfmPath: string read FLfmPath;
    property LfmText: string read FLfmText;
    property Message: string read FMessage;
    property MissingClass: string read FMissingClass;
    property Primary: string read GetPrimary;
    property ReadOnlyReason: string read FReadOnlyReason;
    property Reason: string read FReason;
    property Rows: TTyDesignRows read FRows;
    property Scene: TTyDesignScene read FScene;
    property Showing: Boolean read FShowing write FShowing;
    property Selection: TStringArray read FSelection;
    property State: TTyDesignerState read FState;
    property UnitPath: string read FUnitPath;
    property Verbs: TTyDesignVerbs read FVerbs;
    property Waiting: Boolean read GetWaiting;
    property OnCopied: TTyDesignerTextEvent read FOnCopied write FOnCopied;
    property OnParts: TTyDesignerPartsEvent read FOnParts write FOnParts;
    property OnShowPlace: TTyDesignerPlaceEvent read FOnShowPlace
      write FOnShowPlace;
  end;

resourcestring
  DesignerNotStarted = 'The designer could not be started: %s';
  DesignerStoppedOnce =
    'The designer stopped while it worked on this form (exit code %d).';
  DesignerStoppedAgain = 'The designer stopped again on this form (exit ' +
    'code %d). It is not started a third time on its own.';
  DesignerUnresolvedReferences = 'The form refers to %s, which was not ' +
    'found. It is shown but not changed, because a change would lose the ' +
    'reference.';
  DesignerDialogElsewhere = 'A dialog of the designer is still open for ' +
    'another form. This form is loaded when it closes.';
  DesignerTextMovedOn =
    'The lfm was edited in the meantime; "%s" was not carried out.';

implementation

uses
  tyfpcode.design.lfmtext, tyfpcode.design.formunit;

const
  LossesAllowed = 1;
  DialogOperations = '|edit|verb|default|';
  RetryMs = 300;
  DroppedIndent = 8;
  CutMark = 'cut';

constructor TTyDesigner.Create(const AProcesses: ITyProcessFactory;
  const ADocuments: ITyDesignerDocuments; const AHostPath,
  ASessionId: string);
begin
  inherited Create;
  FDocuments := ADocuments;
  FExpanded := TStringList.Create;
  FNewHandlers := TStringList.Create;
  FNewHandlers.CaseSensitive := False;
  FExpanded.CaseSensitive := False;
  FClient := TTyDesignerClient.Create(AProcesses, AHostPath, ASessionId);
  FClient.OnAnswer := @HandleAnswer;
  FClient.OnLost := @HandleLost;
end;

destructor TTyDesigner.Destroy;
begin
  FOnParts := nil;
  FClient.Free;
  FNewHandlers.Free;
  FExpanded.Free;
  FDocuments := nil;
  inherited Destroy;
end;

procedure TTyDesigner.Note(AParts: TTyDesignerParts);
begin
  FPendingParts := FPendingParts + AParts;
end;

procedure TTyDesigner.FlushParts;
var
  Parts: TTyDesignerParts;
begin
  if FPendingParts = [] then
    Exit;
  Parts := FPendingParts;
  FPendingParts := [];
  if Assigned(FOnParts) then
    FOnParts(Self, Parts);
end;

procedure TTyDesigner.SetState(AState: TTyDesignerState;
  const AReason: string);
begin
  if (FState = AState) and (FReason = AReason) then
    Exit;
  FState := AState;
  FReason := AReason;
  Note([tdpState]);
end;

function TTyDesigner.GetPrimary: string;
begin
  Result := '';
  if Length(FSelection) > 0 then
    Result := FSelection[0];
end;

function TTyDesigner.GetCanChange: Boolean;
begin
  Result := (FState = tdsReady) and (FReadOnlyReason = '');
end;

function TTyDesigner.GetWaiting: Boolean;
begin
  Result := FInFlight;
end;

function TTyDesigner.WaitedMs: QWord;
begin
  Result := 0;
  if FInFlight then
    Result := GetTickCount64 - FInFlightSince;
end;

procedure TTyDesigner.Open(const ALfmPath, AUnitPath: string);
var
  Text: string;
begin
  if SameFileName(FLfmPath, ALfmPath) and (FState <> tdsClosed) then
    Exit;
  if FInFlight and (FLfmPath <> '') then
  begin
    FLeft.LfmPath := FLfmPath;
    FLeft.UnitPath := FUnitPath;
    FLeft.LfmText := FLfmText;
    FLeft.Version := FKnownVersion;
  end;
  FLfmPath := ALfmPath;
  FUnitPath := AUnitPath;
  FState := tdsLoading;
  FReason := '';
  Note([tdpState]);
  FLosses := 0;
  FSelection := nil;
  FScene := Default(TTyDesignScene);
  FFrame := Default(TTyDesignFrame);
  FRows := Default(TTyDesignRows);
  FVerbs := nil;
  FMessage := '';
  FFrames := FDocuments.Frames(AUnitPath);
  Note([tdpPicture, tdpScene, tdpSelection, tdpRows, tdpVerbs, tdpCatalog]);
  if not FDocuments.Read(ALfmPath, Text) then
  begin
    SetState(tdsRefused, 'The lfm could not be read.');
    Exit;
  end;
  LoadText(Text);
end;

procedure TTyDesigner.Close;
begin
  FLfmPath := '';
  FUnitPath := '';
  FLfmText := '';
  FChanges := nil;
  FSelection := nil;
  SetState(tdsClosed, '');
end;

procedure TTyDesigner.LoadText(const AText: string);
var
  Request: TTyDesignerRequest;
  UnitText: string;
begin
  FLfmText := AText;
  FKnownVersion := FDocuments.Version(FLfmPath);
  FChanges := nil;
  FInFlight := False;
  FReadOnlyReason := '';
  FMissingClass := '';
  if FState <> tdsReady then
    SetState(tdsLoading, '');
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvOpen;
  Request.Path := FLfmPath;
  Request.Payload := AText;
  UnitText := '';
  if FUnitPath <> '' then
    FDocuments.Read(FUnitPath, UnitText);
  Request.UnitText := UnitText;
  Request.Folders := JoinNames(FDocuments.Folders(FLfmPath));
  if not FClient.IsRunning then
    FClient.LazarusFolder := FDocuments.LazarusFolder;
  FClient.LfmVersion := Int64(FKnownVersion);
  FClient.Send(Request);
  AskCatalog;
end;

procedure TTyDesigner.Restart(ASafeMode: Boolean);
var
  Text: string;
begin
  FClient.Stop;
  FClient.SafeMode := ASafeMode;
  FCatalog := Default(TTyDesignComponents);
  FCatalogAsked := False;
  FLosses := 0;
  if (FLfmPath = '') or not FDocuments.Read(FLfmPath, Text) then
    Exit;
  FState := tdsClosed;
  LoadText(Text);
end;

procedure TTyDesigner.UseHost(const APath: string);
begin
  if SameFileName(FClient.HostPath, APath) then
    Exit;
  FClient.Stop;
  FClient.HostPath := APath;
  Restart(False);
end;

procedure TTyDesigner.AskCatalog;
var
  Request: TTyDesignerRequest;
begin
  if FCatalogAsked then
    Exit;
  FCatalogAsked := True;
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvCatalog;
  FClient.Send(Request);
end;

procedure TTyDesigner.Warm;
begin
  if FClient.IsRunning then
    Exit;
  FClient.LazarusFolder := FDocuments.LazarusFolder;
  AskCatalog;
end;

procedure TTyDesigner.HandleLost(Sender: TObject);
begin
  FInFlight := False;
  FChanges := nil;
  FCatalog := Default(TTyDesignComponents);
  FCatalogAsked := False;
  if FLfmPath = '' then
    Exit;
  Inc(FLosses);
  Note([tdpWaiting]);
  if FClient.Failure <> '' then
  begin
    SetState(tdsStopped, Format(DesignerNotStarted, [FClient.Failure]));
    Exit;
  end;
  if FLosses > LossesAllowed then
  begin
    SetState(tdsStopped, Format(DesignerStoppedAgain, [FClient.ExitCode]));
    Exit;
  end;
  FMessage := Format(DesignerStoppedOnce, [FClient.ExitCode]);
  Note([tdpMessage]);
  SetState(tdsLoading, '');
  LoadText(FLfmText);
end;

function TTyDesigner.InspectedNames: string;
begin
  Result := JoinNames(FSelection);
  if Result = '' then
    Result := FScene.RootName;
end;

procedure TTyDesigner.AskAboutForm;
begin
  if Length(FChanges) > 0 then
    Exit;
  AskFrame;
  AskAboutSelection;
end;

procedure TTyDesigner.AskFrame;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvFrame;
  FClient.Send(Request);
end;

procedure TTyDesigner.AskAboutSelection;
var
  Request: TTyDesignerRequest;
begin
  if FState <> tdsReady then
    Exit;
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvInspect;
  Request.Components := InspectedNames;
  Request.Value := FExpanded.CommaText;
  FClient.Send(Request);
  FVerbs := nil;
  FVerbsFor := '';
  if Length(FSelection) <> 1 then
    Exit;
  Request.Verb := dsvVerbs;
  FClient.Send(Request);
end;

procedure TTyDesigner.TakeScene(const APayload: string);
var
  Problem: string;
  Scene_: TTyDesignScene;
begin
  if not DecodeDesignScene(APayload, Scene_, Problem) then
    Exit;
  FScene := Scene_;
  DropMissingSelection;
  Note([tdpScene]);
end;

procedure TTyDesigner.DropMissingSelection;
var
  Count, Index: Integer;
  Name: string;
begin
  Count := 0;
  for Index := 0 to High(FSelection) do
  begin
    Name := FSelection[Index];
    if Pos('[', Name) > 0 then
      Name := Copy(Name, 1, Pos('.', Name) - 1);
    if SameText(Name, FScene.RootName) or
      (DesignSceneIndexOf(FScene, Name) >= 0) then
    begin
      FSelection[Count] := FSelection[Index];
      Inc(Count);
    end;
  end;
  if Count = Length(FSelection) then
    Exit;
  SetLength(FSelection, Count);
  Note([tdpSelection]);
end;

function ChangeRequest(const AOperation: string;
  const ANames: TStringArray): TTyDesignerRequest;
begin
  Result := Default(TTyDesignerRequest);
  Result.Verb := dsvChange;
  Result.Operation := AOperation;
  Result.Components := JoinNames(ANames);
end;

procedure TTyDesigner.HandleAnswer(Sender: TObject;
  const ARequest: TTyDesignerRequest; const AResponse: TTyDesignerResponse);
var
  Change: TTyDesignChange;
  Frame_: TTyDesignFrame;
  IsChange: Boolean;
  Problem: string;
  Text: string;
begin
  IsChange := ARequest.Verb in [dsvChange, dsvPress, dsvCopy];
  if IsChange and (ARequest.Path <> FLfmPath) then
  begin
    if (AResponse.Outcome = dvoOk) and (AResponse.Payload <> '') and
      (ARequest.Path = FLeft.LfmPath) and
      DecodeDesignChange(AResponse.Payload, Change, Problem) then
      CommitLeft(Change, ARequest);
    FLeft := Default(TTyDesignerLeft);
    Exit;
  end;
  if IsChange then
  begin
    FInFlight := False;
    Note([tdpWaiting]);
  end;
  if ARequest.Verb = dsvCatalog then
  begin
    FCatalogAsked := DecodeDesignComponents(AResponse.Payload, FCatalog,
      Problem);
    if FCatalogAsked then
      Note([tdpCatalog]);
    Exit;
  end;
  if ARequest.Verb = dsvOpen then
  begin
    if ARequest.Path <> FLfmPath then
      Exit;
    if AResponse.Outcome = dvoOk then
    begin
      if AResponse.Reason <> '' then
      begin
        FReadOnlyReason := Format(DesignerUnresolvedReferences,
          [StringReplace(AResponse.Reason, ',', ', ', [rfReplaceAll])]);
        Note([tdpMessage]);
      end;
      TakeScene(AResponse.Payload);
      SetState(tdsReady, '');
      AddMissingHandlers;
      if Length(FSelection) = 0 then
      begin
        FSelection := [FScene.RootName];
        Note([tdpSelection]);
      end;
      AskAboutForm;
    end
    else if AResponse.Outcome = dvoBusy then
    begin
      FRetryAt := GetTickCount64 + RetryMs;
      FMessage := DesignerDialogElsewhere;
      Note([tdpMessage]);
    end
    else if AResponse.Outcome <> dvoStale then
    begin
      FMissingClass := AResponse.MissingClass;
      SetState(tdsRefused, AResponse.Reason);
    end;
    Exit;
  end;
  if FState <> tdsReady then
    Exit;
  if AResponse.Outcome in [dvoRefused, dvoProtocolError] then
  begin
    if IsChange then
    begin
      FMessage := AResponse.Reason;
      Note([tdpMessage]);
      AskAboutForm;
    end;
    SendNext;
    Exit;
  end;
  if AResponse.Outcome <> dvoOk then
  begin
    if (AResponse.Outcome = dvoBusy) and (FRetryAt = 0) then
      FRetryAt := GetTickCount64 + RetryMs;
    SendNext;
    Exit;
  end;
  case ARequest.Verb of
    dsvFrame:
      if DecodeDesignFrame(AResponse.Payload, Frame_, Problem) then
      begin
        FFrame := Frame_;
        Note([tdpPicture]);
      end;
    dsvInspect:
      if (ARequest.Components = InspectedNames) and
        DecodeDesignRows(AResponse.Payload, FRows, Problem) then
        Note([tdpRows]);
    dsvVerbs:
      if DecodeDesignVerbs(AResponse.Payload, FVerbs, Problem) then
      begin
        FVerbsFor := ARequest.Components;
        Note([tdpVerbs]);
      end;
    dsvCopy:
      begin
        Text := AResponse.Payload;
        if (Text <> '') and Assigned(FOnCopied) then
          FOnCopied(Self, Text);
        if (ARequest.Value = CutMark) and (Text <> '') then
          Queue(ChangeRequest('delete', SplitNames(ARequest.Components)));
      end;
    dsvChange, dsvPress, dsvUnknown:
      if (AResponse.Payload <> '') and
        DecodeDesignChange(AResponse.Payload, Change, Problem) then
        Commit(Change, ARequest);
  end;
  SendNext;
end;

procedure TTyDesigner.CommitLeft(const AChange: TTyDesignChange;
  const ARequest: TTyDesignerRequest);
var
  Current: string;
  ShownUnit: string;
begin
  if not AChange.Changed or not FDocuments.Read(FLeft.LfmPath, Current) or
    (FDocuments.Version(FLeft.LfmPath) <> FLeft.Version) then
    Exit;
  FDocuments.Write(FLeft.LfmPath, AChange.Lfm);
  ShownUnit := FUnitPath;
  FUnitPath := FLeft.UnitPath;
  try
    FollowInUnit(FLeft.LfmText, AChange.Lfm, AChange, ARequest);
  finally
    FUnitPath := ShownUnit;
  end;
end;

procedure TTyDesigner.ClearMessage;
begin
  if FMessage = '' then
    Exit;
  FMessage := '';
  Note([tdpMessage]);
end;

procedure TTyDesigner.Commit(const AChange: TTyDesignChange;
  const ARequest: TTyDesignerRequest);
var
  Before: string;
  Current: string;
begin
  if FDocuments.Version(FLfmPath) <> FKnownVersion then
  begin
    FMessage := Format(DesignerTextMovedOn, [AChange.LabelText]);
    Note([tdpMessage]);
    if FDocuments.Read(FLfmPath, Current) then
      LoadText(Current);
    Exit;
  end;
  if AChange.Changed then
  begin
    Before := FLfmText;
    FLfmText := AChange.Lfm;
    FDocuments.Write(FLfmPath, FLfmText);
    FKnownVersion := FDocuments.Version(FLfmPath);
    FClient.LfmVersion := Int64(FKnownVersion);
    FollowInUnit(Before, FLfmText, AChange, ARequest);
  end
  else if Length(AChange.Methods) > 0 then
    FollowInUnit(FLfmText, FLfmText, AChange, ARequest);
  FLosses := 0;
  ClearMessage;
  if (Length(AChange.Selection) > 0) and ((ARequest.Verb = dsvUnknown) or
    (JoinNames(FSelection) = FSentSelection)) then
    FSelection := AChange.Selection;
  TakeScene(AChange.Scene);
  Note([tdpSelection]);
  AskAboutForm;
  if AChange.ShowMethod <> '' then
    ShowHandler(AChange.ShowMethod)
  else if (FShowAfter <> '') and (ARequest.Operation = 'event') then
    ShowHandler(FShowAfter);
  FShowAfter := '';
end;

function TTyDesigner.UnitOfClass(const AClassText: string;
  out APackage: string): string;
var
  Index: Integer;
begin
  APackage := '';
  for Index := 0 to High(FFrames) do
    if SameText(FFrames[Index].ClassText, AClassText) then
      Exit(FFrames[Index].UnitText);
  for Index := 0 to High(FCatalog.Items) do
    if SameText(FCatalog.Items[Index].ClassText, AClassText) then
    begin
      APackage := FCatalog.Items[Index].PackageText;
      Exit(FCatalog.Items[Index].UnitText);
    end;
  Result := '';
end;

function HandlersIn(const AText: string): TStringList;
var
  Cut, Dot: Integer;
  Line, Name, Value: string;
  Lines: TStringList;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := False;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;
  Lines := TStringList.Create;
  try
    Lines.Text := AText;
    for Line in Lines do
    begin
      Cut := Pos(' = ', Line);
      if Cut = 0 then
        Continue;
      Name := Trim(Copy(Line, 1, Cut - 1));
      Dot := LastDelimiter('.', Name);
      Value := Trim(Copy(Line, Cut + 3, MaxInt));
      if SameText(Copy(Name, Dot + 1, 2), 'On') and IsValidIdent(Value) and
        not SameText(Value, 'True') and not SameText(Value, 'False') then
        Result.Add(Value);
    end;
  finally
    Lines.Free;
  end;
end;

function OneChanged(ABefore, AAfter: TStrings; out AFrom,
  ATo: string): Boolean;
var
  Name: string;
begin
  AFrom := '';
  ATo := '';
  Result := ABefore.Count = AAfter.Count;
  for Name in ABefore do
    if AAfter.IndexOf(Name) < 0 then
      if AFrom = '' then
        AFrom := Name
      else
        Exit(False);
  for Name in AAfter do
    if ABefore.IndexOf(Name) < 0 then
      ATo := Name;
  Result := Result and (AFrom <> '') and (ATo <> '');
end;

function SeemsRenamed(const ABefore, AAfter: TTyLfmFields; out AFrom,
  ATo: string): Boolean;
var
  Index, Places: Integer;
begin
  Result := False;
  AFrom := '';
  ATo := '';
  if Length(ABefore) <> Length(AAfter) then
    Exit;
  Places := 0;
  for Index := 0 to High(ABefore) do
    if not SameText(ABefore[Index].Name, AAfter[Index].Name) then
    begin
      Inc(Places);
      AFrom := ABefore[Index].Name;
      ATo := AAfter[Index].Name;
      if not SameText(ABefore[Index].ClassText, AAfter[Index].ClassText) then
        Exit;
    end;
  Result := Places = 1;
end;

function FirstName(const ANames: string): string;
var
  Names: TStringArray;
begin
  Names := SplitNames(ANames);
  Result := '';
  if Length(Names) > 0 then
    Result := Names[0];
end;

procedure TTyDesigner.FollowInUnit(const ABefore, AAfter: string;
  const AChange: TTyDesignChange; const ARequest: TTyDesignerRequest);
var
  AfterFields, BeforeFields: TTyLfmFields;
  FormClass, OldName, Package, RootName, UnitName_, UnitText: string;
  FormUnit: TTyFormUnit;
  Handler: string;
  Index: Integer;
  NewHandlers, OldHandlers: TStringList;

  function Known(const AFields: TTyLfmFields; const AName,
    AClassText: string): Boolean;
  var
    Place: Integer;
  begin
    for Place := 0 to High(AFields) do
      if SameText(AFields[Place].Name, AName) and
        SameText(AFields[Place].ClassText, AClassText) then
        Exit(True);
    Result := False;
  end;

  procedure UseUnit(const AName: string);
  var
    Owner, Package_, Unit_: string;
    Place: Integer;
  begin
    Unit_ := AName;
    if Pos(DesignUnknownUnit, AName) = 1 then
    begin
      Owner := '';
      Place := DesignSceneIndexOf(FScene, FirstName(ARequest.Components));
      if Place >= 0 then
        Owner := FScene.Items[Place].ClassName;
      Unit_ := UnitOfClass(Owner, Package_);
      Unit_ := FDocuments.UnitOfType(Copy(AName,
        Length(DesignUnknownUnit) + 1, MaxInt), Unit_, Package_);
    end;
    if Unit_ <> '' then
      FormUnit.AddUnit(Unit_);
  end;

begin
  if (FUnitPath = '') or not FDocuments.Read(FUnitPath, UnitText) or
    not LfmRoot(AAfter, RootName, FormClass) then
    Exit;
  FormUnit := TTyFormUnit.Create(UTF8Decode(UnitText));
  try
    if (ARequest.Operation = 'rename') and AChange.Changed then
    begin
      OldName := ARequest.Components;
      if LfmRoot(ABefore, OldName, FormClass) and
        SameText(OldName, ARequest.Components) then
        FormUnit.RenameForm(OldName, ARequest.Value)
      else
        FormUnit.RenameField(FormClass, ARequest.Components, ARequest.Value);
      LfmRoot(AAfter, RootName, FormClass);
    end;
    for Index := 0 to High(AChange.Renames) do
      FormUnit.RenameMethod(FormClass, AChange.Renames[Index].FromName,
        AChange.Renames[Index].ToName);
    BeforeFields := LfmFields(ABefore);
    AfterFields := LfmFields(AAfter);
    if (ARequest.Operation = '') and
      SeemsRenamed(BeforeFields, AfterFields, OldName, UnitName_) then
    begin
      FormUnit.RenameField(FormClass, OldName, UnitName_);
      BeforeFields := AfterFields;
    end;
    if ARequest.Operation <> 'rename' then
      for Index := 0 to High(BeforeFields) do
        if not Known(AfterFields, BeforeFields[Index].Name,
          BeforeFields[Index].ClassText) then
          FormUnit.RemoveField(FormClass, BeforeFields[Index].Name);
    for Index := 0 to High(AfterFields) do
      if not Known(BeforeFields, AfterFields[Index].Name,
        AfterFields[Index].ClassText) then
      begin
        FormUnit.AddField(FormClass, AfterFields[Index].Name,
          AfterFields[Index].ClassText);
        UnitName_ := UnitOfClass(AfterFields[Index].ClassText, Package);
        if UnitName_ <> '' then
          FormUnit.AddUnit(UnitName_);
        if Package <> '' then
          FDocuments.NeedPackage(FUnitPath, Package, UnitName_);
      end;
    for Index := 0 to High(AChange.Methods) do
    begin
      FormUnit.AddMethod(FormClass, AChange.Methods[Index].Name,
        AChange.Methods[Index].Signature);
      for UnitName_ in AChange.Methods[Index].Units do
        UseUnit(UnitName_);
    end;
    for UnitName_ in AChange.Units do
      FormUnit.AddUnit(UnitName_);
    OldHandlers := HandlersIn(ABefore);
    NewHandlers := HandlersIn(AAfter);
    try
      if (ARequest.Operation = '') and
        OneChanged(OldHandlers, NewHandlers, OldName, UnitName_) then
        FormUnit.RenameMethod(FormClass, OldName, UnitName_);
      for Handler in OldHandlers do
        if NewHandlers.IndexOf(Handler) < 0 then
          FormUnit.RemoveEmptyMethod(FormClass, Handler);
    finally
      NewHandlers.Free;
      OldHandlers.Free;
    end;
    if UTF8Encode(FormUnit.Text) <> UnitText then
      FDocuments.Write(FUnitPath, UTF8Encode(FormUnit.Text));
  finally
    FormUnit.Free;
  end;
end;

procedure TTyDesigner.ShowHandler(const AName: string);
var
  Column, Line: Integer;
  FormClass, RootName, UnitText: string;
  FormUnit: TTyFormUnit;
begin
  if not Assigned(FOnShowPlace) or
    not FDocuments.Read(FUnitPath, UnitText) or
    not LfmRoot(FLfmText, RootName, FormClass) then
    Exit;
  FormUnit := TTyFormUnit.Create(UTF8Decode(UnitText));
  try
    if FormUnit.FindMethod(FormClass, AName, Line, Column) then
      FOnShowPlace(Self, FUnitPath, Line, Column);
  finally
    FormUnit.Free;
  end;
end;

procedure TTyDesigner.Queue(const ARequest: TTyDesignerRequest);
begin
  if not CanChange then
    Exit;
  if (ARequest.Operation = 'bounds') and (Length(FChanges) > 0) and
    (FChanges[High(FChanges)].Operation = 'bounds') and
    (FChanges[High(FChanges)].Components = ARequest.Components) then
    FChanges[High(FChanges)] := ARequest
  else
  begin
    SetLength(FChanges, Length(FChanges) + 1);
    FChanges[High(FChanges)] := ARequest;
  end;
  SendNext;
end;

procedure TTyDesigner.SendNext;
var
  Index: Integer;
  Request: TTyDesignerRequest;
begin
  if FInFlight or (Length(FChanges) = 0) or (FState <> tdsReady) then
    Exit;
  Request := FChanges[0];
  for Index := 0 to High(FChanges) - 1 do
    FChanges[Index] := FChanges[Index + 1];
  SetLength(FChanges, Length(FChanges) - 1);
  FInFlight := True;
  FInFlightSince := GetTickCount64;
  FSentSelection := JoinNames(FSelection);
  FOpensDialog := Pos('|' + Request.Operation + '|', DialogOperations) > 0;
  Note([tdpWaiting]);
  Request.Path := FLfmPath;
  FClient.Send(Request);
end;

procedure TTyDesigner.Poll;
var
  Text: string;
begin
  FClient.Poll;
  if (FRetryAt > 0) and (GetTickCount64 >= FRetryAt) then
  begin
    FRetryAt := 0;
    if (FState = tdsLoading) and FDocuments.Read(FLfmPath, Text) then
      LoadText(Text)
    else if FState = tdsReady then
      AskAboutForm;
  end;
  if FShowing and (FLfmPath <> '') and (FState <> tdsClosed) and
    (FRetryAt = 0) and not FInFlight and (FDocuments.Version(FLfmPath) <> FKnownVersion) and
    FDocuments.Read(FLfmPath, Text) then
    if Text <> FLfmText then
    begin
      FLosses := 0;
      LoadText(Text);
    end
    else
    begin
      FKnownVersion := FDocuments.Version(FLfmPath);
      FClient.LfmVersion := Int64(FKnownVersion);
    end;
  FlushParts;
end;

function TTyDesigner.IsSelected(const AName: string): Boolean;
var
  Name: string;
begin
  for Name in FSelection do
    if SameText(Name, AName) then
      Exit(True);
  Result := False;
end;

procedure TTyDesigner.Select(const ANames: array of string);
var
  Index: Integer;
  Same: Boolean;
begin
  Same := Length(ANames) = Length(FSelection);
  for Index := 0 to High(ANames) do
    Same := Same and SameText(ANames[Index], FSelection[Index]);
  if Same then
    Exit;
  SetLength(FSelection, Length(ANames));
  for Index := 0 to High(ANames) do
    FSelection[Index] := ANames[Index];
  Note([tdpSelection]);
  ClearMessage;
  AskAboutSelection;
  FlushParts;
end;

procedure TTyDesigner.ToggleSelected(const AName: string);
var
  Name: string;
  Names: TStringArray;
begin
  Names := nil;
  for Name in FSelection do
    if not SameText(Name, AName) and not SameText(Name, FScene.RootName) then
      Names := Concat(Names, [Name]);
  if not IsSelected(AName) then
    Names := Concat(Names, [AName]);
  if Length(Names) = 0 then
    Names := [FScene.RootName];
  Select(Names);
end;

procedure TTyDesigner.SelectParent;
var
  Index: Integer;
begin
  Index := DesignSceneIndexOf(FScene, Primary);
  if (Index >= 0) and (FScene.Items[Index].ParentName <> '') then
    Select([FScene.Items[Index].ParentName])
  else
    Select([FScene.RootName]);
end;

procedure TTyDesigner.SelectNext(AStep: TTyDesignerStep);
var
  Count, Index, Place: Integer;
begin
  Count := Length(FScene.Items);
  if Count = 0 then
    Exit;
  Place := DesignSceneIndexOf(FScene, Primary);
  for Index := 1 to Count do
  begin
    if AStep = tdtForward then
      Place := (Place + 1) mod Count
    else if Place <= 0 then
      Place := Count - 1
    else
      Dec(Place);
    if (FScene.Items[Place].IsControl and FScene.Items[Place].Visible) or
      FScene.Items[Place].IsIcon then
    begin
      Select([FScene.Items[Place].Name]);
      Exit;
    end;
  end;
end;

procedure TTyDesigner.SelectAll;
var
  Index: Integer;
  Names: TStringArray;
begin
  Names := nil;
  for Index := 0 to High(FScene.Items) do
    if (FScene.Items[Index].IsControl or FScene.Items[Index].IsIcon) and
      (Pos('.', FScene.Items[Index].Name) = 0) then
      Names := Concat(Names, [FScene.Items[Index].Name]);
  if Length(Names) > 0 then
    Select(Names);
end;

procedure TTyDesigner.SelectWithin(const AArea: TRect;
  const AParent: string; AAdd: Boolean);
var
  Index: Integer;
  Item: TTyDesignSceneItem;
  Names: TStringArray;
begin
  Names := nil;
  if AAdd and not SameText(Primary, FScene.RootName) then
    Names := Copy(FSelection);
  for Index := 0 to High(FScene.Items) do
  begin
    Item := FScene.Items[Index];
    if not ((Item.IsControl and Item.Visible and
      SameText(Item.ParentName, AParent)) or (Item.IsIcon and
      SameText(AParent, FScene.RootName))) then
      Continue;
    if (Item.X < AArea.Right) and (Item.X + Item.Width > AArea.Left) and
      (Item.Y < AArea.Bottom) and (Item.Y + Item.Height > AArea.Top) and
      not (AAdd and IsSelected(Item.Name)) then
      Names := Concat(Names, [Item.Name]);
  end;
  if Length(Names) = 0 then
    Names := [AParent];
  Select(Names);
end;

function TTyDesigner.SelectionItems: TTyDesignPlaces;
var
  Index: Integer;
  Name: string;
  Place: TTyDesignPlace;
begin
  Result := nil;
  for Name in FSelection do
  begin
    Index := DesignSceneIndexOf(FScene, Name);
    if Index < 0 then
      Continue;
    if not FScene.Items[Index].IsControl and
      not FScene.Items[Index].IsIcon then
      Continue;
    Place.Name := FScene.Items[Index].Name;
    Place.Left := FScene.Items[Index].Left;
    Place.Top := FScene.Items[Index].Top;
    Place.Width := FScene.Items[Index].Width;
    Place.Height := FScene.Items[Index].Height;
    Result := Concat(Result, [Place]);
  end;
end;

procedure TTyDesigner.PlaceComponents(const APlaces: TTyDesignPlaces;
  const ALabel: string);
var
  Index: Integer;
  Names: TStringArray;
  Request: TTyDesignerRequest;
begin
  if (Length(APlaces) = 0) or not CanChange then
    Exit;
  SetLength(Names, Length(APlaces));
  for Index := 0 to High(APlaces) do
  begin
    Names[Index] := APlaces[Index].Name;
    DesignSceneMove(FScene, APlaces[Index].Name, APlaces[Index].Left,
      APlaces[Index].Top, APlaces[Index].Width, APlaces[Index].Height);
  end;
  Note([tdpScene]);
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvChange;
  Request.Operation := 'bounds';
  Request.Components := JoinNames(Names);
  Request.Value := ALabel;
  Request.Payload := EncodeDesignPlaces(APlaces);
  Queue(Request);
  FlushParts;
end;

procedure TTyDesigner.MoveSelection(ADeltaX, ADeltaY, AGrow,
  ATall: Integer);
var
  Index: Integer;
  Places: TTyDesignPlaces;
begin
  Places := SelectionItems;
  if (Length(Places) = 0) and SameText(Primary, FScene.RootName) and
    ((AGrow <> 0) or (ATall <> 0)) then
  begin
    SetLength(Places, 1);
    Places[0].Name := FScene.RootName;
    Places[0].Width := FScene.Width;
    Places[0].Height := FScene.Height;
  end;
  for Index := 0 to High(Places) do
  begin
    Inc(Places[Index].Left, ADeltaX);
    Inc(Places[Index].Top, ADeltaY);
    Inc(Places[Index].Width, AGrow);
    Inc(Places[Index].Height, ATall);
    if Places[Index].Width < 0 then
      Places[Index].Width := 0;
    if Places[Index].Height < 0 then
      Places[Index].Height := 0;
  end;
  if (AGrow <> 0) or (ATall <> 0) then
    PlaceComponents(Places, 'Resize')
  else
    PlaceComponents(Places, 'Move');
end;

procedure TTyDesigner.Arrange(ACommand: TTyLayoutCommand; AGrid: Integer);
var
  Height, Index, Width: Integer;
  Places: TTyDesignPlaces;
begin
  Places := SelectionItems;
  if Length(Places) = 0 then
    Exit;
  Width := FScene.Width;
  Height := FScene.Height;
  Index := DesignSceneIndexOf(FScene, Places[0].Name);
  Index := DesignSceneIndexOf(FScene, FScene.Items[Index].ParentName);
  if Index >= 0 then
  begin
    Width := FScene.Items[Index].Width;
    Height := FScene.Items[Index].Height;
  end;
  PlaceComponents(ArrangePlaces(Places, ACommand, Width, Height, AGrid),
    LayoutCommandText(ACommand) + ':');
end;

procedure TTyDesigner.ScaleSelection(APercent: Integer);
begin
  PlaceComponents(ScalePlaces(SelectionItems, APercent), 'Scale');
end;

procedure TTyDesigner.Reorder(const ATo: string);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('order', FSelection);
  Request.Value := ATo;
  Queue(Request);
end;

procedure TTyDesigner.MoveToParent(const AParent: string;
  const APlaces: TTyDesignPlaces);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('parent', FSelection);
  Request.ParentName := AParent;
  Request.Payload := EncodeDesignPlaces(APlaces);
  Queue(Request);
end;

function DropParent(const AScene: TTyDesignScene; const ATarget: string;
  ADrop: TTyTreeDrop): string;
var
  Index: Integer;
begin
  if ADrop = ttdInside then
    Exit(ATarget);
  Index := DesignSceneIndexOf(AScene, ATarget);
  if Index < 0 then
    Exit('');
  Result := AScene.Items[Index].ParentName;
  if Result = '' then
    Result := AScene.RootName;
end;

function OutermostOf(const AScene: TTyDesignScene;
  const ANames: array of string): TStringArray;
var
  Covered: Boolean;
  Name, Other: string;
begin
  Result := nil;
  for Name in ANames do
  begin
    Covered := False;
    for Other in ANames do
      Covered := Covered or (not SameText(Name, Other) and
        DesignSceneInside(AScene, Name, Other));
    if not Covered then
      Result := Concat(Result, [Name]);
  end;
end;

function TTyDesigner.CanDrop(const ANames: array of string;
  const ATarget: string; ADrop: TTyTreeDrop): Boolean;
var
  Item, Parent, Target: TTyDesignSceneItem;
  Name, ParentName: string;
  ParentPlace, Place: Integer;

  function StandsIn: string;
  begin
    Result := Item.ParentName;
    if Result = '' then
      Result := FScene.RootName;
  end;

begin
  Result := False;
  ParentName := DropParent(FScene, ATarget, ADrop);
  if not CanChange or (Length(ANames) = 0) or (ParentName = '') or
    (Pos('.', ParentName) > 0) then
    Exit;
  Parent := Default(TTyDesignSceneItem);
  ParentPlace := DesignSceneIndexOf(FScene, ParentName);
  if ParentPlace >= 0 then
    Parent := FScene.Items[ParentPlace]
  else
    Parent.Container := SameText(ParentName, FScene.RootName);
  Target := Default(TTyDesignSceneItem);
  if ADrop <> ttdInside then
    Target := FScene.Items[DesignSceneIndexOf(FScene, ATarget)];
  for Name in OutermostOf(FScene, ANames) do
  begin
    Place := DesignSceneIndexOf(FScene, Name);
    if (Place < 0) or (Pos('.', Name) > 0) or
      DesignSceneInside(FScene, ParentName, Name) or
      SameText(Name, ATarget) then
      Exit;
    Item := FScene.Items[Place];
    if Item.Inherited_ and not SameText(StandsIn, ParentName) then
      Exit;
    if Item.IsMenuItem then
    begin
      if (Length(ANames) > 1) or not (Parent.IsMenu or Parent.IsMenuItem) then
        Exit;
    end
    else if (ADrop <> ttdInside) and
      ((Target.IsControl <> Item.IsControl) or Target.IsMenuItem) then
      Exit
    else if Item.IsControl and not Parent.Container then
      Exit
    else if not Item.IsControl and ((ADrop = ttdInside) or
      not SameText(ParentName, FScene.RootName)) then
      Exit
    else if (ADrop = ttdInside) and SameText(StandsIn, ParentName) then
      Exit;
  end;
  Result := True;
end;

procedure TTyDesigner.Drop(const ANames: array of string;
  const ATarget: string; ADrop: TTyTreeDrop);
var
  Bounds, Inside: TRect;
  Child: string;
  Index, Place: Integer;
  Item: TTyDesignSceneItem;
  Moved: TTyDesignPlace;
  Name, ParentName: string;
  Names: TStringArray;
  Places: TTyDesignPlaces;
  Request: TTyDesignerRequest;
begin
  if not CanDrop(ANames, ATarget, ADrop) then
    Exit;
  ParentName := DropParent(FScene, ATarget, ADrop);
  Names := OutermostOf(FScene, ANames);
  Item := FScene.Items[DesignSceneIndexOf(FScene, Names[0])];
  if Item.IsMenuItem then
  begin
    Place := MaxInt;
    if ADrop <> ttdInside then
    begin
      Place := 0;
      for Child in DesignSceneChildren(FScene, ParentName) do
        if SameText(Child, ATarget) then
          Break
        else if not SameText(Child, Names[0]) then
          Inc(Place);
      Inc(Place, Ord(ADrop = ttdAfter));
    end;
    MoveMenuItem(Names[0], ParentName, Place);
    Exit;
  end;
  if not DesignSceneBounds(FScene, ParentName, Inside) then
    Inside := Rect(0, 0, FScene.Width, FScene.Height);
  Places := nil;
  for Name in Names do
  begin
    Index := DesignSceneIndexOf(FScene, Name);
    Item := FScene.Items[Index];
    Moved.Name := Item.Name;
    Moved.Left := Item.X - Inside.Left;
    Moved.Top := Item.Y - Inside.Top;
    Moved.Width := Item.Width;
    Moved.Height := Item.Height;
    Bounds := Rect(Moved.Left, Moved.Top, Moved.Left + 1, Moved.Top + 1);
    if (Bounds.Left < 0) or (Bounds.Top < 0) or
      (Bounds.Right >= Inside.Right - Inside.Left) or
      (Bounds.Bottom >= Inside.Bottom - Inside.Top) then
    begin
      Moved.Left := DroppedIndent * (Length(Places) + 1);
      Moved.Top := Moved.Left;
    end;
    Places := Concat(Places, [Moved]);
  end;
  Request := ChangeRequest('place', Names);
  Request.ParentName := ParentName;
  Request.Payload := EncodeDesignPlaces(Places);
  if ADrop <> ttdInside then
    Request.Name := ATarget;
  if ADrop = ttdBefore then
    Request.Value := 'before';
  Queue(Request);
end;

function TTyDesigner.SelectedControl(
  out AItem: TTyDesignSceneItem): Boolean;
var
  Index: Integer;
begin
  AItem := Default(TTyDesignSceneItem);
  Index := DesignSceneIndexOf(FScene, Primary);
  Result := CanChange and (Index >= 0) and FScene.Items[Index].IsControl;
  if Result then
    AItem := FScene.Items[Index];
end;

function TTyDesigner.AnchorTargets: TStringArray;
var
  Index: Integer;
  Item: TTyDesignSceneItem;
begin
  Result := nil;
  if not SelectedControl(Item) then
    Exit;
  Result := [Item.ParentName];
  if Item.ParentName = '' then
    Result := [FScene.RootName];
  for Index := 0 to High(FScene.Items) do
    if FScene.Items[Index].IsControl and
      SameText(FScene.Items[Index].ParentName, Item.ParentName) and
      not IsSelected(FScene.Items[Index].Name) then
      Result := Concat(Result, [FScene.Items[Index].Name]);
end;

procedure TTyDesigner.Anchor(AEdge: TTyAnchorEdge;
  const AAnchor: TTyDesignAnchor);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('anchor', FSelection);
  Request.Name := IntToStr(Ord(AEdge));
  Request.Payload := EncodeDesignAnchor(AAnchor);
  Queue(Request);
end;

procedure TTyDesigner.SpaceAround(AValue: Integer);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('anchor', FSelection);
  Request.Name := 'around';
  Request.Value := IntToStr(AValue);
  Queue(Request);
end;

function TTyDesigner.ClassesToChangeTo: TTyDesignComponentList;
var
  Index: Integer;
  Item: TTyDesignSceneItem;
begin
  Result := nil;
  Index := DesignSceneIndexOf(FScene, Primary);
  if not CanChange or (Index < 0) or (Length(FSelection) <> 1) then
    Exit;
  Item := FScene.Items[Index];
  if Item.Inherited_ or Item.Inline_ or Item.IsMenuItem or
    (Pos('.', Item.Name) > 0) then
    Exit;
  for Index := 0 to High(FCatalog.Items) do
    if (FCatalog.Items[Index].Page <> '') and
      (FCatalog.Items[Index].IsControl = Item.IsControl) and
      not SameText(FCatalog.Items[Index].ClassText, Item.ClassName) then
      Result := Concat(Result, [FCatalog.Items[Index]]);
end;

procedure TTyDesigner.ChangeClass(const AName, AClassText: string);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('class', [AName]);
  Request.ClassText := AClassText;
  Queue(Request);
end;

procedure TTyDesigner.SetTabOrder(const ANames: TStringArray);
begin
  Queue(ChangeRequest('taborder', ANames));
end;

procedure TTyDesigner.Delete_;
begin
  if (Length(FSelection) = 0) or SameText(Primary, FScene.RootName) then
    Exit;
  Queue(ChangeRequest('delete', FSelection));
end;

procedure TTyDesigner.CopySelection(ACut: Boolean);
var
  Request: TTyDesignerRequest;
begin
  if (FState <> tdsReady) or (Length(FSelection) = 0) or
    SameText(Primary, FScene.RootName) then
    Exit;
  Request := ChangeRequest('', FSelection);
  Request.Verb := dsvCopy;
  if ACut then
    Request.Value := CutMark;
  SetLength(FChanges, Length(FChanges) + 1);
  FChanges[High(FChanges)] := Request;
  SendNext;
end;

procedure TTyDesigner.Paste(const AText: string);
var
  Request: TTyDesignerRequest;
begin
  if (Pos('object ', AText) = 0) and (Pos('inline ', AText) = 0) then
    Exit;
  Request := ChangeRequest('paste', nil);
  Request.ParentName := Primary;
  Request.Payload := AText;
  Queue(Request);
end;

procedure TTyDesigner.AddComponent(const AClassText, AParent: string;
  AMargin: Integer);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('create', nil);
  Request.ClassText := AClassText;
  Request.ParentName := AParent;
  Request.Left := AMargin;
  Request.Top := AMargin;
  Request.Value := DesignPlaceAnywhere;
  Queue(Request);
end;

procedure TTyDesigner.CreateComponent(const AClassText, AParent: string;
  ALeft, ATop, AWidth, AHeight: Integer);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('create', nil);
  Request.ClassText := AClassText;
  Request.ParentName := AParent;
  Request.Left := ALeft;
  Request.Top := ATop;
  Request.Width := AWidth;
  Request.Height := AHeight;
  Queue(Request);
end;

procedure TTyDesigner.Rename(const AName, ANewName: string);
var
  Request: TTyDesignerRequest;
begin
  if AName = ANewName then
    Exit;
  Request := ChangeRequest('rename', [AName]);
  Request.Value := ANewName;
  Queue(Request);
end;

procedure TTyDesigner.SetProperty(const APath, AValue: string);
var
  Request: TTyDesignerRequest;
begin
  if SameText(APath, 'Name') and (Pos('[', Primary) = 0) then
  begin
    Rename(Primary, AValue);
    Exit;
  end;
  Request := ChangeRequest('set', FSelection);
  Request.Name := APath;
  Request.Value := AValue;
  Queue(Request);
end;

procedure TTyDesigner.ResetProperty(const APath: string);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('reset', FSelection);
  Request.Name := APath;
  Queue(Request);
end;

procedure SetDesk(var ARequest: TTyDesignerRequest; const ADesk: TRect);
begin
  ARequest.Left := ADesk.Left;
  ARequest.Top := ADesk.Top;
  ARequest.Width := ADesk.Right - ADesk.Left;
  ARequest.Height := ADesk.Bottom - ADesk.Top;
end;

procedure TTyDesigner.EditProperty(const APath: string; const ADesk: TRect);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('edit', FSelection);
  Request.Name := APath;
  SetDesk(Request, ADesk);
  Queue(Request);
end;

function TTyDesigner.FittingHandlers(AIndex: Integer): TStringArray;
var
  FormClass, RootName, UnitText: string;
  FormUnit: TTyFormUnit;
begin
  Result := nil;
  if (FUnitPath = '') or not FDocuments.Read(FUnitPath, UnitText) or
    not LfmRoot(FLfmText, RootName, FormClass) then
    Exit;
  FormUnit := TTyFormUnit.Create(UTF8Decode(UnitText));
  try
    Result := FormUnit.FittingMethods(FormClass,
      FRows.Rows[AIndex].Signature);
  finally
    FormUnit.Free;
  end;
end;

procedure TTyDesigner.SetEvent(const APath, AHandler: string);
var
  Current: string;
  Index: Integer;
  Known: Boolean;
  Name: string;
  Request: TTyDesignerRequest;
begin
  Current := '';
  Known := False;
  for Index := 0 to High(FRows.Rows) do
    if (FRows.Rows[Index].Kind = drkEvent) and
      SameText(DesignRowPath(FRows, Index), APath) then
    begin
      Current := FRows.Rows[Index].Value;
      for Name in FittingHandlers(Index) do
        Known := Known or SameText(Name, AHandler);
    end;
  if Current = AHandler then
    Exit;
  if (AHandler <> '') and not Known and (Current <> '') then
  begin
    Request := ChangeRequest('renamemethod', FSelection);
    Request.Name := Current;
    Request.Value := AHandler;
    Queue(Request);
    Exit;
  end;
  Request := ChangeRequest('event', FSelection);
  Request.Name := APath;
  Request.Value := AHandler;
  if (AHandler <> '') and not Known then
    FShowAfter := AHandler;
  Queue(Request);
end;

function TTyDesigner.NewHandlerName(const APath: string): string;
var
  Event: string;
begin
  Event := APath;
  if Pos('.', Event) > 0 then
    Delete(Event, 1, LastDelimiter('.', Event));
  if SameText(Copy(Event, 1, 2), 'On') then
    Delete(Event, 1, 2);
  if SameText(Primary, FScene.RootName) then
    Result := 'Form' + Event
  else
    Result := StringReplace(Primary, '.', '', [rfReplaceAll]) + Event;
end;

procedure TTyDesigner.OpenEvent(const APath: string);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('edit', FSelection);
  Request.Name := APath;
  Queue(Request);
end;

procedure TTyDesigner.AddMenuItem(const AParent, ACaption: string;
  APlace: Integer);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('menuadd', nil);
  Request.ParentName := AParent;
  Request.Name := ACaption;
  Request.Value := IntToStr(APlace);
  Queue(Request);
end;

procedure TTyDesigner.MoveMenuItem(const AName, AParent: string;
  APlace: Integer);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('menumove', [AName]);
  Request.ParentName := AParent;
  Request.Value := IntToStr(APlace);
  Queue(Request);
end;

procedure TTyDesigner.RunVerb(const AAction: string; const ADesk: TRect);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('verb', FSelection);
  Request.Value := AAction;
  SetDesk(Request, ADesk);
  Queue(Request);
end;

procedure TTyDesigner.EditDefault(const ADesk: TRect);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('default', FSelection);
  SetDesk(Request, ADesk);
  Queue(Request);
end;

procedure TTyDesigner.Press(const AName: string; AX, AY: Integer);
var
  Request: TTyDesignerRequest;
begin
  Request := ChangeRequest('', [AName]);
  Request.Verb := dsvPress;
  Request.Left := AX;
  Request.Top := AY;
  Queue(Request);
end;

procedure TTyDesigner.RaiseDialog;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvRaise;
  FClient.Send(Request);
end;

procedure TTyDesigner.SetExpanded(const APath: string; AExpanded: Boolean);
var
  Index: Integer;
begin
  Index := FExpanded.IndexOf(APath);
  if AExpanded = (Index >= 0) then
    Exit;
  if AExpanded then
    FExpanded.Add(APath)
  else
    FExpanded.Delete(Index);
  if AExpanded then
    AskAboutSelection;
end;

function TTyDesigner.CanUndo: Boolean;
begin
  Result := (FLfmPath <> '') and FDocuments.CanUndo(FLfmPath);
end;

function TTyDesigner.CanRedo: Boolean;
begin
  Result := (FLfmPath <> '') and FDocuments.CanRedo(FLfmPath);
end;

procedure TTyDesigner.AddMissingHandlers;
var
  FormClass, RootName, UnitName_, UnitText: string;
  FormUnit: TTyFormUnit;
  Index: Integer;
begin
  if FNewHandlers.Count = 0 then
    Exit;
  if (FUnitPath = '') or not FDocuments.Read(FUnitPath, UnitText) or
    not LfmRoot(FLfmText, RootName, FormClass) then
    Exit;
  FormUnit := TTyFormUnit.Create(UTF8Decode(UnitText));
  try
    for Index := 0 to High(FScene.Handlers) do
    begin
      if FNewHandlers.IndexOf(FScene.Handlers[Index].Name) < 0 then
        Continue;
      FormUnit.AddMethod(FormClass, FScene.Handlers[Index].Name,
        FScene.Handlers[Index].Signature);
      for UnitName_ in SplitNames(FScene.Handlers[Index].Units) do
        FormUnit.AddUnit(UnitName_);
    end;
    if UTF8Encode(FormUnit.Text) <> UnitText then
      FDocuments.Write(FUnitPath, UTF8Encode(FormUnit.Text));
  finally
    FormUnit.Free;
  end;
  FNewHandlers.Clear;
end;

procedure TTyDesigner.NoteNewHandlers(const ABefore, AAfter: string);
var
  Handler: string;
  NewHandlers, OldHandlers: TStringList;
begin
  OldHandlers := HandlersIn(ABefore);
  NewHandlers := HandlersIn(AAfter);
  try
    FNewHandlers.Clear;
    for Handler in NewHandlers do
      if OldHandlers.IndexOf(Handler) < 0 then
        FNewHandlers.Add(Handler);
  finally
    NewHandlers.Free;
    OldHandlers.Free;
  end;
end;

procedure TTyDesigner.Undo;
var
  After, Before: string;
begin
  if not CanUndo or FInFlight then
    Exit;
  Before := FLfmText;
  FDocuments.Undo(FLfmPath);
  if not FDocuments.Read(FLfmPath, After) then
    Exit;
  FollowInUnit(Before, After, Default(TTyDesignChange),
    Default(TTyDesignerRequest));
  LoadText(After);
  NoteNewHandlers(Before, After);
end;

procedure TTyDesigner.Redo;
var
  After, Before: string;
begin
  if not CanRedo or FInFlight then
    Exit;
  Before := FLfmText;
  FDocuments.Redo(FLfmPath);
  if not FDocuments.Read(FLfmPath, After) then
    Exit;
  FollowInUnit(Before, After, Default(TTyDesignChange),
    Default(TTyDesignerRequest));
  LoadText(After);
  NoteNewHandlers(Before, After);
end;

end.
