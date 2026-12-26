unit tyfpcode.debug.valuetree;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.debug.protocol, tyfpcode.debug.payload;

type
  ITyValueSource = interface
    ['{0E6C1E0B-6A0E-4B86-9E1C-2C7B8E1F5A41}']
    function AskValues(AVerb: TTyDebugVerb; const APayload: string;
      AFrame: Integer): Int64;
    function TakeValues(ACorrelation: Int64; out ALines: TTyDebugLines;
      out AReason: string): TTyAnswerState;
    function MayReadProperties: Boolean;
  end;

  TTyNodeIds = array of Integer;

  TTyValueNode = record
    Parent: Integer;
    Children: TTyNodeIds;
    Line: TTyDebugVariable;
    Path: string;
    Place: Integer;
    IsOpen: Boolean;
    IsKnown: Boolean;
    IsFresh: Boolean;
    HasChanged: Boolean;
    ViewedAs: string;
    IsNew: Boolean;
  end;

  TTyNodeState = record
    Asked: Int64;
    Named: Int64;
    Last: string;
    HasLast: Boolean;
    Calls: Boolean;
    Wanted: Boolean;
    NeedsNames: Boolean;
  end;

  TTyValueTree = class
  private
    FExpressions: TStringArray;
    FFrame: Integer;
    FThread: Int64;
    FGeneration: Integer;
    FHasExpressions: Boolean;
    FIsShown: Boolean;
    FIsStopped: Boolean;
    FNodes: array of TTyValueNode;
    FNote: string;
    FOffersNew: Boolean;
    FOpenPaths: TStringList;
    FReadAsked: Int64;
    FReadNodes: TTyNodeIds;
    FReadAgain: Boolean;
    FRevision: Integer;
    FRoots: TTyNodeIds;
    FRootsAsked: Int64;
    FRootsDue: Boolean;
    FRoutine: string;
    FShapes: Integer;
    FSight: TTyNodeIds;
    FSource: ITyValueSource;
    FStates: array of TTyNodeState;
    FUnknown: TTyDebugClasses;
    FViews: TStringList;
    function Add(AParent: Integer; const ALine: TTyDebugVariable): Integer;
    function KeyOf(const APath: string): string;
    procedure AskChildren(ANode: Integer);
    procedure AskOpen(const ANodes: TTyNodeIds);
    procedure AskReads;
    procedure AskNamed(ANode: Integer);
    procedure AskRoots;
    procedure Changed;
    procedure Fill(ANode: Integer; const ALine: TTyDebugVariable);
    procedure Merge(AParent: Integer; const ALines: TTyDebugVariables);
    procedure NoteUnknown(const AUnknown: TTyDebugClasses);
    procedure Refused(ANode: Integer; const AReason: string);
    procedure Reshaped;
    procedure ShowRootExpressions;
    procedure Stale(const ANodes: TTyNodeIds);
    procedure TakeChildren(ANode: Integer);
    procedure TakeNamed(ANode: Integer);
    procedure TakeReads;
    procedure TakeRoots;
  public
    constructor Create(const ASource: ITyValueSource);
    destructor Destroy; override;
    procedure ShowExpressions(const AExpressions: TStringArray;
      AOffersNew: Boolean);
    procedure Stop(const ARoutine: string; AFrame: Integer;
      AThread: Int64 = 0);
    procedure Refresh(AReadAgain: Boolean);
    procedure Go;
    procedure Clear(const ANote: string);
    procedure Open(ANode: Integer; AIsOpen: Boolean);
    procedure ReadNow(ANode: Integer);
    procedure ViewAs(ANode: Integer; const AType: string);
    procedure CallOnce(ANode: Integer);
    procedure SetSight(const ANodes: TTyNodeIds);
    procedure NamesAreKnown;
    procedure Poll;
    function TakeUnknown: TTyDebugClasses;
    function ChildrenOf(ANode: Integer): TTyNodeIds;
    function Node(ANode: Integer): TTyValueNode;
    function CanOpen(ANode: Integer): Boolean;
    function IsWaiting: Boolean;
    property Frame: Integer read FFrame;
    property Generation: Integer read FGeneration;
    property IsShown: Boolean read FIsShown write FIsShown;
    property IsStopped: Boolean read FIsStopped;
    property Note: string read FNote;
    property Revision: Integer read FRevision;
    property Roots: TTyNodeIds read FRoots;
    property Shapes: Integer read FShapes;
  end;

const
  RootNode = -1;
  ReadsAtOnce = 10;

implementation

const
  PathMark = #1;
  KeyMark = #2;

constructor TTyValueTree.Create(const ASource: ITyValueSource);
begin
  inherited Create;
  FSource := ASource;
  FOpenPaths := TStringList.Create;
  FOpenPaths.Sorted := True;
  FOpenPaths.Duplicates := dupIgnore;
  FOpenPaths.UseLocale := False;
  FViews := TStringList.Create;
  FViews.NameValueSeparator := KeyMark;
  FViews.UseLocale := False;
  FIsShown := True;
end;

destructor TTyValueTree.Destroy;
begin
  FViews.Free;
  FOpenPaths.Free;
  inherited Destroy;
end;

procedure TTyValueTree.Changed;
begin
  Inc(FRevision);
end;

procedure TTyValueTree.Reshaped;
begin
  Inc(FShapes);
  Changed;
end;

function TTyValueTree.KeyOf(const APath: string): string;
begin
  if FHasExpressions then
    Result := APath
  else
    Result := FRoutine + PathMark + PathMark + APath;
end;

function TTyValueTree.Add(AParent: Integer;
  const ALine: TTyDebugVariable): Integer;
begin
  Result := Length(FNodes);
  SetLength(FNodes, Result + 1);
  SetLength(FStates, Result + 1);
  FNodes[Result] := Default(TTyValueNode);
  FStates[Result] := Default(TTyNodeState);
  FNodes[Result].Parent := AParent;
  FNodes[Result].Path := ALine.Name;
  if AParent <> RootNode then
    FNodes[Result].Path := FNodes[AParent].Path + PathMark + ALine.Name;
  FNodes[Result].Line := ALine;
  FNodes[Result].IsOpen := FOpenPaths.IndexOf(
    KeyOf(FNodes[Result].Path)) >= 0;
  FNodes[Result].ViewedAs := FViews.Values[KeyOf(FNodes[Result].Path)];
end;

function TTyValueTree.Node(ANode: Integer): TTyValueNode;
begin
  Result := Default(TTyValueNode);
  if (ANode >= 0) and (ANode <= High(FNodes)) then
    Result := FNodes[ANode];
end;

function TTyValueTree.ChildrenOf(ANode: Integer): TTyNodeIds;
begin
  if ANode = RootNode then
    Result := FRoots
  else
    Result := FNodes[ANode].Children;
end;

function TTyValueTree.CanOpen(ANode: Integer): Boolean;
begin
  Result := (FNodes[ANode].Line.Number > 0) or
    (Length(FNodes[ANode].Children) > 0);
end;

function TTyValueTree.IsWaiting: Boolean;
var
  Index: Integer;
begin
  Result := (FRootsAsked <> 0) or (FReadAsked <> 0);
  if not Result then
    for Index := 0 to High(FStates) do
      if (FStates[Index].Asked <> 0) or (FStates[Index].Named <> 0) then
        Exit(True);
end;

procedure TTyValueTree.Stale(const ANodes: TTyNodeIds);
var
  Index: Integer;
begin
  for Index in ANodes do
  begin
    FNodes[Index].IsFresh := False;
    FNodes[Index].IsKnown := False;
    FStates[Index].Asked := 0;
    FStates[Index].Named := 0;
    Stale(FNodes[Index].Children);
  end;
end;

procedure TTyValueTree.ShowRootExpressions;
var
  Before: TTyNodeIds;
  Expression: string;
  Found, Index, Place: Integer;
  Line: TTyDebugVariable;

  procedure AddRoot(const AName: string; AIsNew: Boolean);
  begin
    Line := Default(TTyDebugVariable);
    Line.Name := AName;
    Line.Expression := AName;
    Found := Add(RootNode, Line);
    FNodes[Found].IsNew := AIsNew;
  end;

begin
  Before := Copy(FRoots);
  FRoots := nil;
  SetLength(FRoots, Length(FExpressions));
  for Index := 0 to High(FExpressions) do
  begin
    Expression := FExpressions[Index];
    Found := -1;
    for Place := 0 to High(Before) do
      if (Before[Place] >= 0) and not FNodes[Before[Place]].IsNew and
        (FNodes[Before[Place]].Line.Name = Expression) then
      begin
        Found := Before[Place];
        Before[Place] := -1;
        Break;
      end;
    if Found < 0 then
    begin
      AddRoot(Expression, False);
      FStates[Found].Calls := FIsStopped;
    end;
    FRoots[Index] := Found;
  end;
  if FOffersNew then
  begin
    AddRoot('', True);
    FRoots := Concat(FRoots, [Found]);
  end;
  FRootsDue := FIsStopped;
  Reshaped;
end;

procedure TTyValueTree.ShowExpressions(const AExpressions: TStringArray;
  AOffersNew: Boolean);
begin
  FHasExpressions := True;
  FOffersNew := AOffersNew;
  FExpressions := Copy(AExpressions);
  ShowRootExpressions;
end;

procedure TTyValueTree.Stop(const ARoutine: string; AFrame: Integer;
  AThread: Int64);
var
  Index: Integer;
  IsElsewhere: Boolean;
begin
  IsElsewhere := (AFrame <> FFrame) or (AThread <> FThread);
  FNote := '';
  FIsStopped := True;
  FFrame := AFrame;
  FThread := AThread;
  if not FHasExpressions and (ARoutine <> FRoutine) then
  begin
    FNodes := nil;
    FStates := nil;
    FRoots := nil;
    FSight := nil;
    FRoutine := ARoutine;
    Inc(FGeneration);
    Reshaped;
  end;
  Refresh(False);
  if IsElsewhere then
    for Index := 0 to High(FStates) do
      FStates[Index].HasLast := False;
end;

procedure TTyValueTree.Refresh(AReadAgain: Boolean);
var
  Index: Integer;
begin
  for Index := 0 to High(FNodes) do
    if FNodes[Index].IsFresh and not FNodes[Index].Line.Waits then
    begin
      FStates[Index].Last := FNodes[Index].Line.Value;
      FStates[Index].HasLast := True;
    end;
  Stale(FRoots);
  FReadAgain := AReadAgain;
  FReadAsked := 0;
  FRootsAsked := 0;
  FRootsDue := True;
  if AReadAgain then
    for Index in FRoots do
      FStates[Index].Calls := True;
  Changed;
end;

procedure TTyValueTree.Go;
begin
  if not FIsStopped then
    Exit;
  Refresh(False);
  FIsStopped := False;
  FRootsDue := False;
end;

procedure TTyValueTree.Clear(const ANote: string);
begin
  Inc(FGeneration);
  FNodes := nil;
  FStates := nil;
  FRoots := nil;
  FSight := nil;
  FReadAsked := 0;
  FRootsAsked := 0;
  FRootsDue := False;
  FIsStopped := False;
  FRoutine := '';
  FNote := ANote;
  FOpenPaths.Clear;
  FViews.Clear;
  if FHasExpressions then
    ShowRootExpressions;
  Reshaped;
end;

procedure TTyValueTree.Open(ANode: Integer; AIsOpen: Boolean);
var
  At: Integer;
  Key: string;
begin
  if FNodes[ANode].IsOpen = AIsOpen then
    Exit;
  FNodes[ANode].IsOpen := AIsOpen;
  Key := KeyOf(FNodes[ANode].Path);
  At := FOpenPaths.IndexOf(Key);
  if AIsOpen then
    FOpenPaths.Add(Key)
  else if At >= 0 then
    FOpenPaths.Delete(At);
  Changed;
end;

procedure TTyValueTree.ReadNow(ANode: Integer);
begin
  if not FNodes[ANode].Line.Waits then
    Exit;
  if FNodes[ANode].Parent = RootNode then
  begin
    FStates[ANode].Calls := True;
    FRootsDue := True;
  end
  else
    FStates[ANode].Wanted := True;
  Changed;
end;

procedure TTyValueTree.CallOnce(ANode: Integer);
begin
  FStates[ANode].Calls := True;
end;

procedure TTyValueTree.ViewAs(ANode: Integer; const AType: string);
var
  Key: string;
begin
  Key := KeyOf(FNodes[ANode].Path);
  if FViews.IndexOfName(Key) >= 0 then
    FViews.Delete(FViews.IndexOfName(Key));
  if AType <> '' then
    FViews.Values[Key] := AType;
  FNodes[ANode].ViewedAs := AType;
  if FNodes[ANode].Parent <> RootNode then
    FNodes[FNodes[ANode].Parent].IsKnown := False
  else
  begin
    FNodes[ANode].IsFresh := False;
    FRootsDue := True;
  end;
  FNodes[ANode].IsKnown := False;
  Changed;
end;

procedure TTyValueTree.SetSight(const ANodes: TTyNodeIds);
begin
  FSight := Copy(ANodes);
end;

procedure TTyValueTree.NoteUnknown(const AUnknown: TTyDebugClasses);
begin
  FUnknown := Concat(FUnknown, AUnknown);
end;

function TTyValueTree.TakeUnknown: TTyDebugClasses;
begin
  Result := FUnknown;
  FUnknown := nil;
end;

procedure TTyValueTree.NamesAreKnown;
var
  Index: Integer;
begin
  for Index := 0 to High(FStates) do
    if FStates[Index].NeedsNames then
    begin
      FStates[Index].NeedsNames := False;
      if (FNodes[Index].Parent = RootNode) and FNodes[Index].Line.Failed then
      begin
        FNodes[Index].IsFresh := False;
        FRootsDue := True;
      end
      else
        FNodes[Index].IsKnown := False;
    end;
end;

procedure TTyValueTree.Fill(ANode: Integer; const ALine: TTyDebugVariable);
var
  Kept: TTyDebugVariable;
begin
  Kept := FNodes[ANode].Line;
  FNodes[ANode].Line := ALine;
  FNodes[ANode].IsFresh := True;
  if ALine.Waits then
  begin
    if FStates[ANode].HasLast then
    begin
      FNodes[ANode].Line.Value := Kept.Value;
      FNodes[ANode].Line.TypeName := Kept.TypeName;
      FNodes[ANode].Line.Number := 0;
    end;
    FNodes[ANode].IsFresh := False;
    Exit;
  end;
  FNodes[ANode].HasChanged := FStates[ANode].HasLast and
    (FStates[ANode].Last <> ALine.Value);
end;

procedure TTyValueTree.Merge(AParent: Integer;
  const ALines: TTyDebugVariables);
var
  Before, After: TTyNodeIds;
  Found, Index, Place: Integer;
  IsSame: Boolean;
begin
  Before := Copy(ChildrenOf(AParent));
  After := nil;
  SetLength(After, Length(ALines));
  IsSame := Length(Before) = Length(ALines);
  for Index := 0 to High(ALines) do
  begin
    Found := -1;
    if (Index <= High(Before)) and
      (FNodes[Before[Index]].Line.Name = ALines[Index].Name) and
      (FNodes[Before[Index]].Line.Kind = ALines[Index].Kind) then
      Found := Before[Index]
    else
    begin
      IsSame := False;
      for Place in Before do
        if (FNodes[Place].Line.Name = ALines[Index].Name) and
          (FNodes[Place].Line.Kind = ALines[Index].Kind) then
        begin
          Found := Place;
          Break;
        end;
    end;
    if Found < 0 then
      Found := Add(AParent, ALines[Index]);
    Fill(Found, ALines[Index]);
    FNodes[Found].Place := Index;
    FNodes[Found].IsKnown := False;
    FStates[Found].Asked := 0;
    FStates[Found].Named := 0;
    if (FNodes[Found].ViewedAs <> '') and not ALines[Index].Waits then
      AskNamed(Found);
    After[Index] := Found;
  end;
  if AParent = RootNode then
    FRoots := After
  else
    FNodes[AParent].Children := After;
  if IsSame then
    Changed
  else
    Reshaped;
end;

procedure TTyValueTree.Refused(ANode: Integer; const AReason: string);
begin
  FNodes[ANode].Line.Value := AReason;
  FNodes[ANode].Line.Failed := True;
  FNodes[ANode].Line.Number := 0;
  FNodes[ANode].Line.CanChange := False;
  FNodes[ANode].Children := nil;
  FNodes[ANode].IsFresh := True;
  FNodes[ANode].IsKnown := True;
  Reshaped;
end;

procedure TTyValueTree.AskNamed(ANode: Integer);
var
  Question: TTyDebugQuestion;
begin
  Question := Default(TTyDebugQuestion);
  Question.Expression := FNodes[ANode].Line.Expression;
  Question.AsType := FNodes[ANode].ViewedAs;
  Question.Reads := FSource.MayReadProperties or FStates[ANode].Calls;
  Question.Calls := FStates[ANode].Calls;
  FStates[ANode].Calls := False;
  FStates[ANode].Named := FSource.AskValues(dbgEvaluate,
    EncodeDebugQuestion(Question), FFrame);
end;

procedure TTyValueTree.AskRoots;
var
  Index: Integer;
begin
  if not FRootsDue then
    Exit;
  if FHasExpressions then
  begin
    FRootsDue := False;
    for Index in FRoots do
      if not FNodes[Index].IsNew and not FNodes[Index].IsFresh and
        (FStates[Index].Named = 0) then
        AskNamed(Index);
    Exit;
  end;
  if FRootsAsked = 0 then
    FRootsAsked := FSource.AskValues(dbgVariables, '', FFrame);
  FRootsDue := FRootsAsked = 0;
end;

procedure TTyValueTree.AskChildren(ANode: Integer);
var
  Opening: TTyDebugOpening;
begin
  Opening := Default(TTyDebugOpening);
  Opening.Number := FNodes[ANode].Line.Number;
  FStates[ANode].Asked := FSource.AskValues(dbgOpen,
    EncodeDebugOpening(Opening), FFrame);
end;

procedure TTyValueTree.AskOpen(const ANodes: TTyNodeIds);
var
  Index: Integer;
begin
  for Index in ANodes do
    if FNodes[Index].IsOpen then
    begin
      if FNodes[Index].IsFresh and not FNodes[Index].IsKnown and
        (FNodes[Index].Line.Number > 0) and
        (FStates[Index].Asked = 0) and (FStates[Index].Named = 0) then
        AskChildren(Index);
      AskOpen(FNodes[Index].Children);
    end;
end;

procedure TTyValueTree.AskReads;
var
  Index, Parent_: Integer;
  MayRead: Boolean;
  Opening: TTyDebugOpening;
begin
  if FReadAsked <> 0 then
    Exit;
  MayRead := FSource.MayReadProperties;
  Parent_ := RootNode;
  Opening := Default(TTyDebugOpening);
  Opening.Again := FReadAgain;
  FReadNodes := nil;
  for Index in FSight do
  begin
    if (Index > High(FNodes)) or not FNodes[Index].Line.Waits or
      (FNodes[Index].Parent = RootNode) or
      not FNodes[FNodes[Index].Parent].IsKnown or
      not (MayRead or FStates[Index].Wanted) or
      ((Parent_ <> RootNode) and (FNodes[Index].Parent <> Parent_)) then
      Continue;
    Parent_ := FNodes[Index].Parent;
    if FStates[Index].Wanted then
      Opening.Again := True;
    FReadNodes := Concat(FReadNodes, [Index]);
    SetLength(Opening.Chosen, Length(Opening.Chosen) + 1);
    Opening.Chosen[High(Opening.Chosen)] := FNodes[Index].Place;
    if Length(FReadNodes) = ReadsAtOnce then
      Break;
  end;
  if FReadNodes = nil then
    Exit;
  Opening.Number := FNodes[Parent_].Line.Number;
  FReadAsked := FSource.AskValues(dbgRead, EncodeDebugOpening(Opening),
    FFrame);
end;

procedure TTyValueTree.TakeRoots;
var
  Lines: TTyDebugLines;
  Reason: string;
begin
  if FRootsAsked = 0 then
    Exit;
  case FSource.TakeValues(FRootsAsked, Lines, Reason) of
    tasHere:
      begin
        FRootsAsked := 0;
        FNote := '';
        Merge(RootNode, Lines.Lines);
      end;
    tasRefused:
      begin
        FRootsAsked := 0;
        FRoots := nil;
        FNote := Reason;
        Reshaped;
      end;
    tasGone:
      FRootsAsked := 0;
  end;
end;

procedure TTyValueTree.TakeNamed(ANode: Integer);
var
  Before, Line: TTyDebugVariable;
  Lines: TTyDebugLines;
  Reason: string;
begin
  case FSource.TakeValues(FStates[ANode].Named, Lines, Reason) of
    tasHere:
      begin
        FStates[ANode].Named := 0;
        FStates[ANode].NeedsNames := False;
        if Length(Lines.Lines) = 0 then
          Exit;
        Before := FNodes[ANode].Line;
        Line := Lines.Lines[0];
        Line.Name := Before.Name;
        Line.Kind := Before.Kind;
        Line.Expression := Before.Expression;
        Line.IsParameter := Before.IsParameter;
        if FNodes[ANode].ViewedAs <> '' then
          Line.TypeName := Before.TypeName;
        Fill(ANode, Line);
        FNodes[ANode].IsKnown := False;
        if Line.Number = 0 then
          FNodes[ANode].Children := nil;
        Reshaped;
      end;
    tasRefused:
      begin
        FStates[ANode].Named := 0;
        FStates[ANode].NeedsNames := Length(Lines.Unknown) > 0;
        NoteUnknown(Lines.Unknown);
        Refused(ANode, Reason);
      end;
    tasGone:
      FStates[ANode].Named := 0;
  end;
end;

procedure TTyValueTree.TakeChildren(ANode: Integer);
var
  Index: Integer;
  Lines: TTyDebugLines;
  Reason: string;
begin
  case FSource.TakeValues(FStates[ANode].Asked, Lines, Reason) of
    tasHere:
      begin
        FStates[ANode].Asked := 0;
        FNodes[ANode].IsKnown := True;
        FStates[ANode].NeedsNames := Length(Lines.Unknown) > 0;
        NoteUnknown(Lines.Unknown);
        for Index := 0 to High(Lines.Lines) do
          if Lines.Lines[Index].Kind = dlkInherited then
            Lines.Lines[Index].Value := '';
        Merge(ANode, Lines.Lines);
      end;
    tasRefused:
      begin
        FStates[ANode].Asked := 0;
        FNodes[ANode].IsKnown := True;
        FNodes[ANode].Children := nil;
        FNodes[ANode].Line.Number := 0;
        FNodes[ANode].Line.Value := Reason;
        FNodes[ANode].Line.Failed := True;
        Reshaped;
      end;
    tasGone:
      FStates[ANode].Asked := 0;
  end;
end;

procedure TTyValueTree.TakeReads;
var
  Index: Integer;
  Lines: TTyDebugLines;
  Reason: string;
begin
  if FReadAsked = 0 then
    Exit;
  case FSource.TakeValues(FReadAsked, Lines, Reason) of
    tasHere:
      begin
        FReadAsked := 0;
        for Index := 0 to High(FReadNodes) do
          if Index <= High(Lines.Lines) then
          begin
            if not Lines.Lines[Index].Waits then
              FStates[FReadNodes[Index]].Wanted := False;
            Fill(FReadNodes[Index], Lines.Lines[Index]);
          end;
        Reshaped;
      end;
    tasRefused:
      begin
        FReadAsked := 0;
        for Index in FReadNodes do
        begin
          FStates[Index].Wanted := False;
          FNodes[Index].Line.Waits := False;
          Refused(Index, Reason);
        end;
      end;
    tasGone:
      FReadAsked := 0;
  end;
end;

procedure TTyValueTree.Poll;
var
  Index: Integer;
begin
  if not FIsStopped then
    Exit;
  TakeRoots;
  for Index := 0 to High(FNodes) do
    if FStates[Index].Named <> 0 then
      TakeNamed(Index)
    else if FStates[Index].Asked <> 0 then
      TakeChildren(Index);
  TakeReads;
  if not FIsShown then
    Exit;
  AskRoots;
  AskOpen(FRoots);
  AskReads;
end;

end.
