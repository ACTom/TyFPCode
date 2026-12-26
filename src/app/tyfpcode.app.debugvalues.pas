unit tyfpcode.app.debugvalues;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.debug.client, tyfpcode.debug.payload,
  tyfpcode.debug.protocol, tyfpcode.debug.valuetree,
  tyfpcode.lang.symbolindex;

type
  TTyValuePort = class(TInterfacedObject, ITyValueSource)
  private
    FClient: TTyDebugClient;
    FReads: Boolean;
  public
    function AskValues(AVerb: TTyDebugVerb; const APayload: string;
      AFrame: Integer): Int64;
    function TakeValues(ACorrelation: Int64; out ALines: TTyDebugLines;
      out AReason: string): TTyAnswerState;
    function MayReadProperties: Boolean;
  end;

  TTyDebugValues = class
  private
    FAsked: TStringList;
    FAwaited: Integer;
    FFrame: Integer;
    FIsStopped: Boolean;
    FLocals: TTyValueTree;
    FPort: TTyValuePort;
    FPortRef: ITyValueSource;
    FSession: string;
    FSymbols: TTySymbolIndex;
    FText: Int64;
    FTrees: TFPList;
    FUnconfirmed: TTyDebugDeclarations;
    FWaiting: TTyClassPlaces;
    FWatched: TTyValueTree;
    function GetReads: Boolean;
    procedure SetReads(AReads: Boolean);
    procedure AskNames;
    procedure ClearAll(const ANote: string);
    procedure DeclareNames;
    procedure NoteUnknown(const AUnknown: TTyDebugClasses);
    procedure TakeNames;
  public
    constructor Create(ASymbols: TTySymbolIndex);
    destructor Destroy; override;
    procedure Follow(AClient: TTyDebugClient);
    procedure ShowFrame(AFrame: Integer);
    procedure Refresh(AReadAgain: Boolean);
    procedure Poll;
    function NewTree: TTyValueTree;
    procedure FreeTree(var ATree: TTyValueTree);
    procedure AskText(const AExpression: string);
    function TakeText(out AText, AReason: string): Boolean;
    function IsWaiting: Boolean;
    property Frame: Integer read FFrame;
    property Locals: TTyValueTree read FLocals;
    property ReadsProperties: Boolean read GetReads write SetReads;
    property Watched: TTyValueTree read FWatched;
  end;

resourcestring
  DebugValuesIdle = 'No program is being debugged.';
  DebugValuesEnded = 'The program has ended.';

implementation

function TTyValuePort.AskValues(AVerb: TTyDebugVerb; const APayload: string;
  AFrame: Integer): Int64;
begin
  Result := 0;
  if Assigned(FClient) then
    Result := FClient.AskValues(AVerb, APayload, AFrame);
end;

function TTyValuePort.TakeValues(ACorrelation: Int64;
  out ALines: TTyDebugLines; out AReason: string): TTyAnswerState;
begin
  ALines := Default(TTyDebugLines);
  AReason := '';
  Result := tasGone;
  if Assigned(FClient) then
    Result := FClient.TakeValues(ACorrelation, ALines, AReason);
end;

function TTyValuePort.MayReadProperties: Boolean;
begin
  Result := FReads;
end;

constructor TTyDebugValues.Create(ASymbols: TTySymbolIndex);
begin
  inherited Create;
  FSymbols := ASymbols;
  FAsked := TStringList.Create;
  FAsked.Sorted := True;
  FAsked.UseLocale := False;
  FPort := TTyValuePort.Create;
  FPort.FReads := True;
  FPortRef := FPort;
  FTrees := TFPList.Create;
  FLocals := NewTree;
  FWatched := NewTree;
  FWatched.ShowExpressions(nil, True);
  ClearAll(DebugValuesIdle);
end;

destructor TTyDebugValues.Destroy;
begin
  while FTrees.Count > 0 do
  begin
    TTyValueTree(FTrees[0]).Free;
    FTrees.Delete(0);
  end;
  FTrees.Free;
  FAsked.Free;
  FPort.FClient := nil;
  FPortRef := nil;
  inherited Destroy;
end;

function TTyDebugValues.NewTree: TTyValueTree;
begin
  Result := TTyValueTree.Create(FPortRef);
  FTrees.Add(Result);
  if FIsStopped then
    Result.Stop('', FFrame);
end;

procedure TTyDebugValues.FreeTree(var ATree: TTyValueTree);
begin
  if not Assigned(ATree) then
    Exit;
  FTrees.Remove(ATree);
  FreeAndNil(ATree);
end;

function TTyDebugValues.GetReads: Boolean;
begin
  Result := FPort.FReads;
end;

procedure TTyDebugValues.SetReads(AReads: Boolean);
begin
  if FPort.FReads = AReads then
    Exit;
  FPort.FReads := AReads;
  Refresh(False);
end;

procedure TTyDebugValues.Follow(AClient: TTyDebugClient);
begin
  FPort.FClient := AClient;
end;

procedure TTyDebugValues.AskText(const AExpression: string);
var
  Question: TTyDebugQuestion;
begin
  Question := Default(TTyDebugQuestion);
  Question.Expression := AExpression;
  Question.Reads := True;
  Question.Whole := True;
  FText := FPortRef.AskValues(dbgEvaluate, EncodeDebugQuestion(Question),
    FFrame);
end;

function TTyDebugValues.TakeText(out AText, AReason: string): Boolean;
var
  Lines: TTyDebugLines;
  State: TTyAnswerState;
begin
  AText := '';
  AReason := '';
  Result := False;
  if FText = 0 then
    Exit;
  State := FPortRef.TakeValues(FText, Lines, AReason);
  if State = tasWaiting then
    Exit;
  FText := 0;
  Result := State in [tasHere, tasRefused];
  if (State = tasHere) and (Length(Lines.Lines) > 0) then
    AText := Lines.Lines[0].Value;
end;

function TTyDebugValues.IsWaiting: Boolean;
var
  Index: Integer;
begin
  Result := FText <> 0;
  for Index := 0 to FTrees.Count - 1 do
    if TTyValueTree(FTrees[Index]).IsStopped and
      TTyValueTree(FTrees[Index]).IsWaiting then
      Exit(True);
end;

procedure TTyDebugValues.ClearAll(const ANote: string);
var
  Index: Integer;
begin
  FIsStopped := False;
  FFrame := 0;
  FWaiting := nil;
  for Index := 0 to FTrees.Count - 1 do
    TTyValueTree(FTrees[Index]).Clear(ANote);
end;

function RoutineAt(AClient: TTyDebugClient; AFrame: Integer): string;
begin
  Result := AClient.Stop.FileName + ' ' + AClient.Stop.FunctionName;
  if (AFrame = 0) and (AClient.Thread = AClient.Stop.ThreadId) or
    (AFrame > High(AClient.Frames)) then
    Exit;
  Result := AClient.Frames[AFrame].FunctionName;
  if Pos('(', Result) > 0 then
    Result := Copy(Result, 1, Pos('(', Result) - 1);
  Result := AClient.Frames[AFrame].FileName + ' ' + Result;
end;

procedure TTyDebugValues.ShowFrame(AFrame: Integer);
var
  Index: Integer;
begin
  if not Assigned(FPort.FClient) then
    Exit;
  if FPort.FClient.SessionId <> FSession then
  begin
    FSession := FPort.FClient.SessionId;
    FAsked.Clear;
    FAwaited := 0;
    FUnconfirmed := nil;
    FWaiting := nil;
  end;
  DeclareNames;
  FFrame := AFrame;
  FIsStopped := True;
  for Index := 0 to FTrees.Count - 1 do
    TTyValueTree(FTrees[Index]).Stop(RoutineAt(FPort.FClient, AFrame),
      AFrame, FPort.FClient.Thread);
end;

procedure TTyDebugValues.Refresh(AReadAgain: Boolean);
var
  Index: Integer;
begin
  if FIsStopped then
    for Index := 0 to FTrees.Count - 1 do
      TTyValueTree(FTrees[Index]).Refresh(AReadAgain);
end;

procedure TTyDebugValues.NoteUnknown(const AUnknown: TTyDebugClasses);
var
  Place: TTyClassPlace;
  Unknown: TTyDebugClass;
begin
  for Unknown in AUnknown do
  begin
    if FAsked.IndexOf(Unknown.Name) >= 0 then
      Continue;
    FAsked.Add(Unknown.Name);
    Place.Name := Unknown.Name;
    Place.UnitName := Unknown.UnitName_;
    FWaiting := Concat(FWaiting, [Place]);
  end;
end;

procedure TTyDebugValues.AskNames;
begin
  if (FWaiting = nil) or FSymbols.PropertiesPending or
    FSymbols.IsReading or FSymbols.LibraryIsReading then
    Exit;
  FSymbols.AskProperties(FWaiting);
  FWaiting := nil;
end;

procedure TTyDebugValues.DeclareNames;
begin
  if FUnconfirmed = nil then
    Exit;
  FAwaited := FPort.FClient.DeclaredCount + 1;
  FPort.FClient.Declare(FUnconfirmed);
end;

procedure TTyDebugValues.TakeNames;
var
  Declared: TTyDebugDeclarations;
  Found: TTyClassesProperties;
  Index, Place: Integer;
begin
  if not FSymbols.TakeProperties(Found) then
    Exit;
  SetLength(Declared, Length(Found));
  for Index := 0 to High(Found) do
  begin
    Declared[Index].ClassName_ := Found[Index].Name;
    SetLength(Declared[Index].Properties, Length(Found[Index].Properties));
    for Place := 0 to High(Found[Index].Properties) do
    begin
      Declared[Index].Properties[Place].Name :=
        Found[Index].Properties[Place].Name;
      Declared[Index].Properties[Place].TypeName :=
        Found[Index].Properties[Place].TypeName;
      Declared[Index].Properties[Place].Reader :=
        Found[Index].Properties[Place].Reader;
      Declared[Index].Properties[Place].Writer :=
        Found[Index].Properties[Place].Writer;
      Declared[Index].Properties[Place].IsIndexed :=
        Found[Index].Properties[Place].IsIndexed;
    end;
  end;
  FUnconfirmed := Concat(FUnconfirmed, Declared);
  DeclareNames;
  for Index := 0 to FTrees.Count - 1 do
    TTyValueTree(FTrees[Index]).NamesAreKnown;
end;

procedure TTyDebugValues.Poll;
var
  Index: Integer;
begin
  if not FIsStopped then
    Exit;
  case FPort.FClient.State of
    dcsStopped:
      ;
    dcsRunning:
      begin
        FIsStopped := False;
        for Index := 0 to FTrees.Count - 1 do
          TTyValueTree(FTrees[Index]).Go;
        Exit;
      end;
  else
    begin
      ClearAll(DebugValuesEnded);
      Exit;
    end;
  end;
  if FPort.FClient.DeclaredCount >= FAwaited then
    FUnconfirmed := nil;
  TakeNames;
  for Index := 0 to FTrees.Count - 1 do
  begin
    TTyValueTree(FTrees[Index]).Poll;
    NoteUnknown(TTyValueTree(FTrees[Index]).TakeUnknown);
  end;
  AskNames;
end;

end.
