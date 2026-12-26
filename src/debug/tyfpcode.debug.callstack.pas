unit tyfpcode.debug.callstack;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.debug.payload;

type
  TTyStackLineKind = (slkThread, slkFrame, slkExternal, slkSystem);

  TTyStackLine = record
    Kind: TTyStackLineKind;
    Key: string;
    Parent: Integer;
    Thread: Int64;
    Frame: Integer;
    Name: string;
    Place: string;
    CanOpen: Boolean;
    IsOpen: Boolean;
    IsChosen: Boolean;
    HasSource: Boolean;
    IsWaiting: Boolean;
  end;

  TTyStackLines = array of TTyStackLine;
  TTyThreadNumbers = array of Int64;

  TTyFramesOf = function(AThread: Int64;
    out AFrames: TTyDebugFrames): Boolean of object;

  TTyCallStack = class
  private
    FBuilt: TTyStackLines;
    FChosenFrame: Integer;
    FChosenThread: Int64;
    FClosed: TStringList;
    FLines: TTyStackLines;
    FOpened: TStringList;
    FRevision: Integer;
    FShape: Integer;
    FStopped: Int64;
    FThreads: TTyDebugThreads;
    FWanted: TTyThreadNumbers;
    function Add(AKind: TTyStackLineKind; const AKey: string;
      AParent: Integer; AThread: Int64): Integer;
    function OpensByItself(const ALine: TTyStackLine): Boolean;
    procedure AddFrames(AParent: Integer; AThread: Int64;
      const AFrames: TTyDebugFrames);
    procedure AddThread(const AThread: TTyDebugThread; AParent: Integer;
      AFramesOf: TTyFramesOf);
    procedure Settle(AIndex: Integer);
    procedure Take(const ALines: TTyStackLines);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Build(const AThreads: TTyDebugThreads; AStopped,
      AChosenThread: Int64; AChosenFrame: Integer; AFramesOf: TTyFramesOf);
    procedure SetOpen(AIndex: Integer; AIsOpen: Boolean);
    function ChildrenOf(AIndex: Integer): Integer;
    function Child(AIndex, APlace: Integer): Integer;
    function NameOfThread(AThread: Int64): string;
    property Lines: TTyStackLines read FLines;
    property Revision: Integer read FRevision;
    property Shape: Integer read FShape;
    property Wanted: TTyThreadNumbers read FWanted;
  end;

const
  StackRoot = -1;

function NameOfOneThread(const AThread: TTyDebugThread): string;

implementation

resourcestring
  StackMain = 'Main';
  StackThreadFormat = 'Thread %d';
  StackStoppedHere = 'stopped here';
  StackExternal = '[External Code]';
  StackSystem = 'System threads';
  StackWaiting = '...';
  StackPlaceFormat = '%s:%d';
  StackThreadPlaceFormat = '%s  %s:%d';

const
  ThreadKey = 'T';
  FrameKey = 'F';
  ExternalKey = 'X';
  SystemKey = 'S';
  WaitingKey = 'W';

function NameOfOneThread(const AThread: TTyDebugThread): string;
begin
  if AThread.IsMain then
    Exit(StackMain);
  Result := AThread.Name;
  if Result = '' then
    Result := AThread.ClassName_;
  if Result = '' then
    Result := Format(StackThreadFormat, [AThread.Number]);
end;

constructor TTyCallStack.Create;
begin
  inherited Create;
  FOpened := TStringList.Create;
  FClosed := TStringList.Create;
end;

destructor TTyCallStack.Destroy;
begin
  FClosed.Free;
  FOpened.Free;
  inherited Destroy;
end;

procedure TTyCallStack.Clear;
begin
  FThreads := nil;
  FWanted := nil;
  FOpened.Clear;
  FClosed.Clear;
  Take(nil);
end;

function TTyCallStack.Add(AKind: TTyStackLineKind; const AKey: string;
  AParent: Integer; AThread: Int64): Integer;
begin
  Result := Length(FBuilt);
  SetLength(FBuilt, Result + 1);
  FBuilt[Result] := Default(TTyStackLine);
  FBuilt[Result].Kind := AKind;
  FBuilt[Result].Key := AKey;
  FBuilt[Result].Parent := AParent;
  FBuilt[Result].Thread := AThread;
  FBuilt[Result].Frame := -1;
end;

function TTyCallStack.OpensByItself(const ALine: TTyStackLine): Boolean;
begin
  Result := (ALine.Kind = slkThread) and ((ALine.Thread = FStopped) or
    (ALine.Thread = FChosenThread));
end;

procedure TTyCallStack.Settle(AIndex: Integer);
begin
  FBuilt[AIndex].CanOpen := True;
  if OpensByItself(FBuilt[AIndex]) then
    FBuilt[AIndex].IsOpen := FClosed.IndexOf(FBuilt[AIndex].Key) < 0
  else
    FBuilt[AIndex].IsOpen := FOpened.IndexOf(FBuilt[AIndex].Key) >= 0;
end;

procedure TTyCallStack.AddFrames(AParent: Integer; AThread: Int64;
  const AFrames: TTyDebugFrames);
var
  First, Group, Index, Last, Line: Integer;
  HasSource: Boolean;

  procedure AddFrame(AAt, AOwner: Integer);
  begin
    Line := Add(slkFrame, Format('%s%d:%d', [FrameKey, AThread,
      Length(AFrames) - AAt]), AOwner, AThread);
    FBuilt[Line].Frame := AAt;
    FBuilt[Line].Name := AFrames[AAt].FunctionName;
    FBuilt[Line].HasSource := AFrames[AAt].FileName <> '';
    if FBuilt[Line].HasSource then
      FBuilt[Line].Place := ExtractFileName(AFrames[AAt].FileName);
    if FBuilt[Line].HasSource and (AFrames[AAt].Line > 0) then
      FBuilt[Line].Place := Format(StackPlaceFormat, [FBuilt[Line].Place,
        AFrames[AAt].Line]);
    FBuilt[Line].IsChosen := (AThread = FChosenThread) and
      (AAt = FChosenFrame);
  end;

begin
  HasSource := False;
  for Index := 0 to High(AFrames) do
    HasSource := HasSource or (AFrames[Index].FileName <> '');
  First := 0;
  while First <= High(AFrames) do
  begin
    Last := First;
    while HasSource and (AFrames[First].FileName = '') and
      (Last < High(AFrames)) and (AFrames[Last + 1].FileName = '') do
      Inc(Last);
    if Last = First then
      AddFrame(First, AParent)
    else
    begin
      Group := Add(slkExternal, Format('%s%d:%d', [ExternalKey, AThread,
        Length(AFrames) - First]), AParent, AThread);
      FBuilt[Group].Name := StackExternal;
      FBuilt[Group].Place := IntToStr(Last - First + 1);
      Settle(Group);
      for Index := First to Last do
        AddFrame(Index, Group);
    end;
    First := Last + 1;
  end;
end;

procedure TTyCallStack.AddThread(const AThread: TTyDebugThread;
  AParent: Integer; AFramesOf: TTyFramesOf);
var
  Frames: TTyDebugFrames;
  Line, Waiting: Integer;
begin
  Line := Add(slkThread, ThreadKey + IntToStr(AThread.Number), AParent,
    AThread.Number);
  FBuilt[Line].Name := NameOfOneThread(AThread);
  FBuilt[Line].HasSource := AThread.IsOwn;
  if AThread.Number = FStopped then
    FBuilt[Line].Place := StackStoppedHere
  else if AThread.Line > 0 then
    FBuilt[Line].Place := Format(StackThreadPlaceFormat,
      [AThread.FunctionName, ExtractFileName(AThread.FileName),
      AThread.Line]);
  Settle(Line);
  if AFramesOf(AThread.Number, Frames) then
  begin
    AddFrames(Line, AThread.Number, Frames);
    Exit;
  end;
  Waiting := Add(slkFrame, WaitingKey + IntToStr(AThread.Number), Line,
    AThread.Number);
  FBuilt[Waiting].Name := StackWaiting;
  FBuilt[Waiting].IsWaiting := True;
  if FBuilt[Line].IsOpen then
    FWanted := Concat(FWanted, [AThread.Number]);
end;

procedure TTyCallStack.Take(const ALines: TTyStackLines);
var
  Index: Integer;
  IsNew, IsOther: Boolean;
begin
  IsNew := Length(ALines) <> Length(FLines);
  IsOther := IsNew;
  if not IsNew then
    for Index := 0 to High(ALines) do
    begin
      IsNew := IsNew or (ALines[Index].Key <> FLines[Index].Key) or
        (ALines[Index].Parent <> FLines[Index].Parent) or
        (ALines[Index].IsOpen <> FLines[Index].IsOpen);
      IsOther := IsOther or IsNew or
        (ALines[Index].Name <> FLines[Index].Name) or
        (ALines[Index].Place <> FLines[Index].Place) or
        (ALines[Index].IsChosen <> FLines[Index].IsChosen);
    end;
  FLines := ALines;
  if IsNew then
    Inc(FShape);
  if IsOther then
    Inc(FRevision);
end;

procedure Insert_(var AThreads: TTyDebugThreads;
  const AThread: TTyDebugThread);
var
  Place: Integer;
begin
  Place := Length(AThreads);
  if AThread.IsMain then
    Place := 0
  else
    while (Place > 0) and not AThreads[Place - 1].IsMain and
      (CompareText(NameOfOneThread(AThreads[Place - 1]),
      NameOfOneThread(AThread)) > 0) do
      Dec(Place);
  Insert(AThread, AThreads, Place);
end;

procedure TTyCallStack.Build(const AThreads: TTyDebugThreads; AStopped,
  AChosenThread: Int64; AChosenFrame: Integer; AFramesOf: TTyFramesOf);
var
  Foreign, Own: TTyDebugThreads;
  Frames: TTyDebugFrames;
  Group: Integer;
  Stopped, Thread: TTyDebugThread;
begin
  if not AFramesOf(AStopped, Frames) and (FLines <> nil) then
    Exit;
  FThreads := AThreads;
  FStopped := AStopped;
  FChosenThread := AChosenThread;
  FChosenFrame := AChosenFrame;
  FWanted := nil;
  FBuilt := nil;
  Own := nil;
  Foreign := nil;
  Stopped := Default(TTyDebugThread);
  Stopped.Number := AStopped;
  for Thread in AThreads do
    if Thread.Number = AStopped then
      Stopped := Thread
    else if Thread.IsOwn then
      Insert_(Own, Thread)
    else
      Insert_(Foreign, Thread);
  if (Own = nil) and (AChosenThread = AStopped) then
    AddFrames(StackRoot, AStopped, Frames)
  else
  begin
    AddThread(Stopped, StackRoot, AFramesOf);
    for Thread in Own do
      AddThread(Thread, StackRoot, AFramesOf);
    if Foreign <> nil then
    begin
      Group := Add(slkSystem, SystemKey, StackRoot, 0);
      FBuilt[Group].Name := StackSystem;
      FBuilt[Group].Place := IntToStr(Length(Foreign));
      Settle(Group);
      for Thread in Foreign do
        AddThread(Thread, Group, AFramesOf);
    end;
  end;
  Take(FBuilt);
  FBuilt := nil;
end;

procedure TTyCallStack.SetOpen(AIndex: Integer; AIsOpen: Boolean);

  procedure Note(AList: TStringList; const AKey: string; AIsIn: Boolean);
  begin
    if AIsIn and (AList.IndexOf(AKey) < 0) then
      AList.Add(AKey)
    else if not AIsIn and (AList.IndexOf(AKey) >= 0) then
      AList.Delete(AList.IndexOf(AKey));
  end;

begin
  if (AIndex < 0) or (AIndex > High(FLines)) or
    not FLines[AIndex].CanOpen or (FLines[AIndex].IsOpen = AIsOpen) then
    Exit;
  Note(FOpened, FLines[AIndex].Key, AIsOpen);
  Note(FClosed, FLines[AIndex].Key, not AIsOpen);
  FLines[AIndex].IsOpen := AIsOpen;
  Inc(FShape);
  Inc(FRevision);
end;

function TTyCallStack.ChildrenOf(AIndex: Integer): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FLines) do
    if FLines[Index].Parent = AIndex then
      Inc(Result);
end;

function TTyCallStack.Child(AIndex, APlace: Integer): Integer;
begin
  for Result := 0 to High(FLines) do
    if FLines[Result].Parent = AIndex then
    begin
      if APlace = 0 then
        Exit;
      Dec(APlace);
    end;
  Result := StackRoot;
end;

function TTyCallStack.NameOfThread(AThread: Int64): string;
var
  Thread: TTyDebugThread;
begin
  Result := '';
  for Thread in FThreads do
    if Thread.Number = AThread then
      Exit(NameOfOneThread(Thread));
end;

end.
