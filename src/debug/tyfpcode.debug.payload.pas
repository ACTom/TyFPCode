unit tyfpcode.debug.payload;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  DebugValueTextLimit = 4096;
  DebugValueCutMarker = ' ...';

type
  TTyDebugStopReason = (dsrUnknown, dsrEntry, dsrBreakpoint, dsrStep,
    dsrPause, dsrException, dsrCursor, dsrMoved);

  TTyDebugBreakpointState = (dbsUnknown, dbsVerified, dbsPending, dbsFailed);

  TTyAnswerState = (tasWaiting, tasHere, tasRefused, tasGone);

  TTyDebugLaunch = record
    ExecutablePath: string;
    Arguments: TStringArray;
    WorkingDirectory: string;
    OutputPath: string;
    Environment: TStringArray;
  end;

  TTyDebugStop = record
    Reason: TTyDebugStopReason;
    ThreadId: Int64;
    FileName: string;
    Line: Integer;
    FunctionName: string;
    ExceptionText: string;
  end;

  TTyDebugFrame = record
    Index: Integer;
    FunctionName: string;
    FileName: string;
    Line: Integer;
  end;

  TTyDebugFrames = array of TTyDebugFrame;

  TTyDebugThread = record
    Number: Int64;
    Name: string;
    ClassName_: string;
    FunctionName: string;
    FileName: string;
    Line: Integer;
    IsMain: Boolean;
    IsOwn: Boolean;
    IsStopped: Boolean;
  end;

  TTyDebugThreads = array of TTyDebugThread;

  TTyDebugMove = record
    FileName: string;
    Line: Integer;
    CrossesTry: Boolean;
    CrossesHandler: Boolean;
  end;

  TTyDebugPlaces = record
    Lines: array of Integer;
    IsNarrow: Boolean;
  end;

  TTyDebugLineKind = (dlkValue, dlkProperties, dlkInherited, dlkProperty,
    dlkElements);

  TTyDebugVariable = record
    Name: string;
    TypeName: string;
    Value: string;
    IsParameter: Boolean;
    Kind: TTyDebugLineKind;
    RealType: string;
    Ancestors: TStringArray;
    Expression: string;
    Number: Integer;
    Count: Integer;
    CanChange: Boolean;
    Waits: Boolean;
    Failed: Boolean;
  end;

  TTyDebugVariables = array of TTyDebugVariable;

  TTyDebugClass = record
    Name: string;
    UnitName_: string;
  end;

  TTyDebugClasses = array of TTyDebugClass;

  TTyDebugLines = record
    Lines: TTyDebugVariables;
    Unknown: TTyDebugClasses;
  end;

  TTyDebugQuestion = record
    Expression: string;
    AsType: string;
    Reads: Boolean;
    Calls: Boolean;
    Whole: Boolean;
  end;

  TTyDebugOpening = record
    Number: Integer;
    First: Integer;
    Count: Integer;
    Again: Boolean;
    Chosen: array of Integer;
  end;

  TTyDebugProperty = record
    Name: string;
    TypeName: string;
    Reader: string;
    Writer: string;
    IsIndexed: Boolean;
  end;

  TTyDebugProperties = array of TTyDebugProperty;

  TTyDebugDeclaration = record
    ClassName_: string;
    Properties: TTyDebugProperties;
  end;

  TTyDebugDeclarations = array of TTyDebugDeclaration;

  TTyDebugBreakpointLine = record
    Line: Integer;
    State: TTyDebugBreakpointState;
    Condition: string;
    PassCount: Integer;
    Hits: Integer;
  end;

  TTyDebugBreakpointLines = array of TTyDebugBreakpointLine;

  TTyDebugBreakpointSet = record
    FileName: string;
    Lines: TTyDebugBreakpointLines;
  end;

  TTyDebugExceptions = record
    Stop: Boolean;
    Ignored: TStringArray;
  end;

  TTyDebugAssignment = record
    Expression: string;
    Value: string;
  end;

  TTyDebugValue = record
    Value: string;
    TypeName: string;
  end;

function Utf8Safe(const AText: string): string;
function DebugStopReasonName(AReason: TTyDebugStopReason): string;
function DebugBreakpointStateName(AState: TTyDebugBreakpointState): string;
function EncodeDebugLaunch(const ALaunch: TTyDebugLaunch): string;
function DecodeDebugLaunch(const AText: string; out ALaunch: TTyDebugLaunch;
  out AReason: string): Boolean;
function EncodeDebugStop(const AStop: TTyDebugStop): string;
function DecodeDebugStop(const AText: string; out AStop: TTyDebugStop;
  out AReason: string): Boolean;
function EncodeDebugFrames(const AFrames: TTyDebugFrames): string;
function DecodeDebugFrames(const AText: string; out AFrames: TTyDebugFrames;
  out AReason: string): Boolean;
function EncodeDebugThreads(const AThreads: TTyDebugThreads): string;
function DecodeDebugThreads(const AText: string;
  out AThreads: TTyDebugThreads; out AReason: string): Boolean;
function EncodeDebugMove(const AMove: TTyDebugMove): string;
function DecodeDebugMove(const AText: string; out AMove: TTyDebugMove;
  out AReason: string): Boolean;
function EncodeDebugPlaces(const APlaces: TTyDebugPlaces): string;
function DecodeDebugPlaces(const AText: string;
  out APlaces: TTyDebugPlaces; out AReason: string): Boolean;
function EncodeDebugVariables(const AVariables: TTyDebugVariables): string;
function DecodeDebugVariables(const AText: string;
  out AVariables: TTyDebugVariables; out AReason: string): Boolean;
function EncodeDebugLines(const ALines: TTyDebugLines): string;
function DecodeDebugLines(const AText: string; out ALines: TTyDebugLines;
  out AReason: string): Boolean;
function EncodeDebugQuestion(const AQuestion: TTyDebugQuestion): string;
function DecodeDebugQuestion(const AText: string;
  out AQuestion: TTyDebugQuestion; out AReason: string): Boolean;
function EncodeDebugOpening(const AOpening: TTyDebugOpening): string;
function DecodeDebugOpening(const AText: string;
  out AOpening: TTyDebugOpening; out AReason: string): Boolean;
function EncodeDebugDeclarations(
  const ADeclarations: TTyDebugDeclarations): string;
function DecodeDebugDeclarations(const AText: string;
  out ADeclarations: TTyDebugDeclarations; out AReason: string): Boolean;
function EncodeDebugBreakpointSet(
  const ABreakpoints: TTyDebugBreakpointSet): string;
function DecodeDebugBreakpointSet(const AText: string;
  out ABreakpoints: TTyDebugBreakpointSet; out AReason: string): Boolean;
function EncodeDebugValue(const AValue: TTyDebugValue): string;
function DecodeDebugValue(const AText: string; out AValue: TTyDebugValue;
  out AReason: string): Boolean;
function EncodeDebugExceptions(const AExceptions: TTyDebugExceptions
  ): string;
function DecodeDebugExceptions(const AText: string;
  out AExceptions: TTyDebugExceptions; out AReason: string): Boolean;
function EncodeDebugAssignment(const AExpression, AValue: string): string;
function DecodeDebugAssignment(const AText: string;
  out AAssignment: TTyDebugAssignment; out AReason: string): Boolean;
function EncodeDebugExitCode(ACode: Integer): string;
function DecodeDebugExitCode(const AText: string; out ACode: Integer;
  out AReason: string): Boolean;

implementation

uses
  fpjson, jsonparser, jsonscanner;

resourcestring
  DebugPayloadMalformed = 'the debug payload is not valid JSON: ';
  DebugPayloadNotObject = 'the debug payload is not a JSON object.';
  DebugPayloadNoList = 'the debug payload has no "%s" list.';

const
  StopReasonNames: array[TTyDebugStopReason] of string =
    ('unknown', 'entry', 'breakpoint', 'step', 'pause', 'exception',
    'cursor', 'moved');
  BreakpointStateNames: array[TTyDebugBreakpointState] of string =
    ('unknown', 'verified', 'pending', 'failed');
  LineKindNames: array[TTyDebugLineKind] of string =
    ('value', 'properties', 'inherited', 'property', 'elements');

function Utf8Safe(const AText: string): string;
var
  Index, Length_, Need, Step: Integer;
  Lead: Byte;
  Valid: Boolean;
begin
  Result := '';
  Length_ := Length(AText);
  Index := 1;
  while Index <= Length_ do
  begin
    Lead := Byte(AText[Index]);
    if Lead < $80 then
      Need := 0
    else if (Lead and $E0) = $C0 then
      Need := 1
    else if (Lead and $F0) = $E0 then
      Need := 2
    else if (Lead and $F8) = $F0 then
      Need := 3
    else
      Need := -1;
    Valid := (Need >= 0) and (Index + Need <= Length_);
    if Valid then
      for Step := 1 to Need do
        if (Byte(AText[Index + Step]) and $C0) <> $80 then
          Valid := False;
    if Valid then
    begin
      Result := Result + Copy(AText, Index, Need + 1);
      Inc(Index, Need + 1);
    end
    else
    begin
      Result := Result + '?';
      Inc(Index);
    end;
  end;
end;

function DebugStopReasonName(AReason: TTyDebugStopReason): string;
begin
  Result := StopReasonNames[AReason];
end;

function DebugBreakpointStateName(AState: TTyDebugBreakpointState): string;
begin
  Result := BreakpointStateNames[AState];
end;

function StopReasonFromName(const AName: string): TTyDebugStopReason;
var
  Reason: TTyDebugStopReason;
begin
  for Reason := Low(TTyDebugStopReason) to High(TTyDebugStopReason) do
    if StopReasonNames[Reason] = AName then
      Exit(Reason);
  Result := dsrUnknown;
end;

function BreakpointStateFromName(const AName: string): TTyDebugBreakpointState;
var
  State: TTyDebugBreakpointState;
begin
  for State := Low(TTyDebugBreakpointState) to High(TTyDebugBreakpointState) do
    if BreakpointStateNames[State] = AName then
      Exit(State);
  Result := dbsUnknown;
end;

function ParseObject(const AText: string; out AObject: TJSONObject;
  out AReason: string): Boolean;
var
  Parsed: TJSONData;
begin
  AObject := nil;
  AReason := '';
  Result := False;
  try
    Parsed := GetJSON(AText);
  except
    on E: Exception do
    begin
      AReason := DebugPayloadMalformed + E.Message;
      Exit;
    end;
  end;
  if not (Parsed is TJSONObject) then
  begin
    Parsed.Free;
    AReason := DebugPayloadNotObject;
    Exit;
  end;
  AObject := TJSONObject(Parsed);
  Result := True;
end;

function TextOf(AObject: TJSONObject; const AKey: string): string;
var
  Found: TJSONData;
begin
  Found := AObject.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtString) then
    Result := Found.AsString
  else
    Result := '';
end;

function NumberOf(AObject: TJSONObject; const AKey: string): Int64;
var
  Found: TJSONData;
begin
  Found := AObject.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtNumber) then
    Result := Found.AsInt64
  else
    Result := 0;
end;

function FlagOf(AObject: TJSONObject; const AKey: string): Boolean;
var
  Found: TJSONData;
begin
  Found := AObject.Find(AKey);
  Result := Assigned(Found) and (Found.JSONType = jtBoolean) and
    Found.AsBoolean;
end;

function ListOf(AObject: TJSONObject; const AKey: string;
  out AList: TJSONArray; out AReason: string): Boolean;
var
  Found: TJSONData;
begin
  Found := AObject.Find(AKey);
  Result := Assigned(Found) and (Found.JSONType = jtArray);
  if Result then
    AList := TJSONArray(Found)
  else
  begin
    AList := nil;
    AReason := Format(DebugPayloadNoList, [AKey]);
  end;
end;

function ItemObject(AList: TJSONArray; AIndex: Integer): TJSONObject;
begin
  if AList.Items[AIndex] is TJSONObject then
    Result := TJSONObject(AList.Items[AIndex])
  else
    Result := nil;
end;

function EncodeDebugLaunch(const ALaunch: TTyDebugLaunch): string;
var
  Document: TJSONObject;
  Arguments, Environment: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('program', ALaunch.ExecutablePath);
    Arguments := TJSONArray.Create;
    for Index := 0 to High(ALaunch.Arguments) do
      Arguments.Add(ALaunch.Arguments[Index]);
    Document.Add('arguments', Arguments);
    Document.Add('cwd', ALaunch.WorkingDirectory);
    Document.Add('output', ALaunch.OutputPath);
    Environment := TJSONArray.Create;
    for Index := 0 to High(ALaunch.Environment) do
      Environment.Add(ALaunch.Environment[Index]);
    Document.Add('environment', Environment);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugLaunch(const AText: string; out ALaunch: TTyDebugLaunch;
  out AReason: string): Boolean;
var
  Arguments, Environment: TJSONArray;
  Document: TJSONObject;
  Index: Integer;
begin
  ALaunch := Default(TTyDebugLaunch);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'arguments', Arguments, AReason);
    if not Result then
      Exit;
    ALaunch.ExecutablePath := TextOf(Document, 'program');
    SetLength(ALaunch.Arguments, Arguments.Count);
    for Index := 0 to Arguments.Count - 1 do
      if Arguments.Items[Index].JSONType = jtString then
        ALaunch.Arguments[Index] := Arguments.Items[Index].AsString;
    ALaunch.WorkingDirectory := TextOf(Document, 'cwd');
    ALaunch.OutputPath := TextOf(Document, 'output');
    Result := ListOf(Document, 'environment', Environment, AReason);
    if not Result then
      Exit;
    SetLength(ALaunch.Environment, Environment.Count);
    for Index := 0 to Environment.Count - 1 do
      if Environment.Items[Index].JSONType = jtString then
        ALaunch.Environment[Index] := Environment.Items[Index].AsString;
  finally
    Document.Free;
  end;
end;

function EncodeDebugStop(const AStop: TTyDebugStop): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('reason', StopReasonNames[AStop.Reason]);
    Document.Add('thread', AStop.ThreadId);
    Document.Add('file', Utf8Safe(AStop.FileName));
    Document.Add('line', AStop.Line);
    Document.Add('function', Utf8Safe(AStop.FunctionName));
    Document.Add('exception', Utf8Safe(AStop.ExceptionText));
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugStop(const AText: string; out AStop: TTyDebugStop;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  AStop := Default(TTyDebugStop);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    AStop.Reason := StopReasonFromName(TextOf(Document, 'reason'));
    AStop.ThreadId := NumberOf(Document, 'thread');
    AStop.FileName := TextOf(Document, 'file');
    AStop.Line := NumberOf(Document, 'line');
    AStop.FunctionName := TextOf(Document, 'function');
    AStop.ExceptionText := TextOf(Document, 'exception');
  finally
    Document.Free;
  end;
end;

function EncodeDebugFrames(const AFrames: TTyDebugFrames): string;
var
  Document, Item: TJSONObject;
  Frames: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Frames := TJSONArray.Create;
    for Index := 0 to High(AFrames) do
    begin
      Item := TJSONObject.Create;
      Item.Add('index', AFrames[Index].Index);
      Item.Add('function', Utf8Safe(AFrames[Index].FunctionName));
      Item.Add('file', Utf8Safe(AFrames[Index].FileName));
      Item.Add('line', AFrames[Index].Line);
      Frames.Add(Item);
    end;
    Document.Add('frames', Frames);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugFrames(const AText: string; out AFrames: TTyDebugFrames;
  out AReason: string): Boolean;
var
  Document, Item: TJSONObject;
  Frames: TJSONArray;
  Index: Integer;
begin
  AFrames := nil;
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'frames', Frames, AReason);
    if not Result then
      Exit;
    SetLength(AFrames, Frames.Count);
    for Index := 0 to Frames.Count - 1 do
    begin
      Item := ItemObject(Frames, Index);
      if not Assigned(Item) then
        Continue;
      AFrames[Index].Index := NumberOf(Item, 'index');
      AFrames[Index].FunctionName := TextOf(Item, 'function');
      AFrames[Index].FileName := TextOf(Item, 'file');
      AFrames[Index].Line := NumberOf(Item, 'line');
    end;
  finally
    Document.Free;
  end;
end;

function EncodeDebugThreads(const AThreads: TTyDebugThreads): string;
var
  Document, Item: TJSONObject;
  List: TJSONArray;
  Thread: TTyDebugThread;
begin
  Document := TJSONObject.Create;
  try
    List := TJSONArray.Create;
    for Thread in AThreads do
    begin
      Item := TJSONObject.Create;
      Item.Add('number', Thread.Number);
      Item.Add('name', Utf8Safe(Thread.Name));
      Item.Add('class', Utf8Safe(Thread.ClassName_));
      Item.Add('function', Utf8Safe(Thread.FunctionName));
      Item.Add('file', Utf8Safe(Thread.FileName));
      Item.Add('line', Thread.Line);
      Item.Add('main', Thread.IsMain);
      Item.Add('own', Thread.IsOwn);
      Item.Add('stopped', Thread.IsStopped);
      List.Add(Item);
    end;
    Document.Add('threads', List);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugThreads(const AText: string;
  out AThreads: TTyDebugThreads; out AReason: string): Boolean;
var
  Document, Item: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  AThreads := nil;
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'threads', List, AReason);
    if not Result then
      Exit;
    SetLength(AThreads, List.Count);
    for Index := 0 to List.Count - 1 do
    begin
      Item := ItemObject(List, Index);
      if not Assigned(Item) then
        Continue;
      AThreads[Index].Number := NumberOf(Item, 'number');
      AThreads[Index].Name := TextOf(Item, 'name');
      AThreads[Index].ClassName_ := TextOf(Item, 'class');
      AThreads[Index].FunctionName := TextOf(Item, 'function');
      AThreads[Index].FileName := TextOf(Item, 'file');
      AThreads[Index].Line := NumberOf(Item, 'line');
      AThreads[Index].IsMain := FlagOf(Item, 'main');
      AThreads[Index].IsOwn := FlagOf(Item, 'own');
      AThreads[Index].IsStopped := FlagOf(Item, 'stopped');
    end;
  finally
    Document.Free;
  end;
end;

function EncodeDebugMove(const AMove: TTyDebugMove): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('file', Utf8Safe(AMove.FileName));
    Document.Add('line', AMove.Line);
    Document.Add('crosses', AMove.CrossesTry);
    Document.Add('handler', AMove.CrossesHandler);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugMove(const AText: string; out AMove: TTyDebugMove;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  AMove := Default(TTyDebugMove);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    AMove.FileName := TextOf(Document, 'file');
    AMove.Line := NumberOf(Document, 'line');
    AMove.CrossesTry := FlagOf(Document, 'crosses');
    AMove.CrossesHandler := FlagOf(Document, 'handler');
  finally
    Document.Free;
  end;
end;

function EncodeDebugPlaces(const APlaces: TTyDebugPlaces): string;
var
  Document: TJSONObject;
  Line: Integer;
  List: TJSONArray;
begin
  Document := TJSONObject.Create;
  try
    List := TJSONArray.Create;
    for Line in APlaces.Lines do
      List.Add(Line);
    Document.Add('lines', List);
    Document.Add('narrow', APlaces.IsNarrow);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugPlaces(const AText: string;
  out APlaces: TTyDebugPlaces; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  APlaces := Default(TTyDebugPlaces);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'lines', List, AReason);
    if not Result then
      Exit;
    SetLength(APlaces.Lines, List.Count);
    for Index := 0 to List.Count - 1 do
      if List.Items[Index].JSONType = jtNumber then
        APlaces.Lines[Index] := List.Items[Index].AsInteger;
    APlaces.IsNarrow := FlagOf(Document, 'narrow');
  finally
    Document.Free;
  end;
end;

function LineKindFromName(const AName: string): TTyDebugLineKind;
var
  Kind: TTyDebugLineKind;
begin
  for Kind := Low(TTyDebugLineKind) to High(TTyDebugLineKind) do
    if LineKindNames[Kind] = AName then
      Exit(Kind);
  Result := dlkValue;
end;

function TextList(const ATexts: TStringArray): TJSONArray;
var
  Text: string;
begin
  Result := TJSONArray.Create;
  for Text in ATexts do
    Result.Add(Utf8Safe(Text));
end;

function LineObject(const ALine: TTyDebugVariable): TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.Add('name', Utf8Safe(ALine.Name));
  Result.Add('type', Utf8Safe(ALine.TypeName));
  Result.Add('value', Utf8Safe(ALine.Value));
  Result.Add('parameter', ALine.IsParameter);
  if ALine.Kind <> dlkValue then
    Result.Add('kind', LineKindNames[ALine.Kind]);
  if ALine.RealType <> '' then
    Result.Add('real', Utf8Safe(ALine.RealType));
  if Length(ALine.Ancestors) > 0 then
    Result.Add('ancestors', TextList(ALine.Ancestors));
  if ALine.Expression <> '' then
    Result.Add('expression', Utf8Safe(ALine.Expression));
  if ALine.Number <> 0 then
    Result.Add('number', ALine.Number);
  if ALine.Count <> 0 then
    Result.Add('count', ALine.Count);
  if ALine.CanChange then
    Result.Add('change', True);
  if ALine.Waits then
    Result.Add('waits', True);
  if ALine.Failed then
    Result.Add('failed', True);
end;

function LineOf(AItem: TJSONObject): TTyDebugVariable;
var
  Index: Integer;
  Names: TJSONArray;
  Reason_: string;
begin
  Result := Default(TTyDebugVariable);
  Result.Name := TextOf(AItem, 'name');
  Result.TypeName := TextOf(AItem, 'type');
  Result.Value := TextOf(AItem, 'value');
  Result.IsParameter := FlagOf(AItem, 'parameter');
  Result.Kind := LineKindFromName(TextOf(AItem, 'kind'));
  Result.RealType := TextOf(AItem, 'real');
  Result.Expression := TextOf(AItem, 'expression');
  Result.Number := NumberOf(AItem, 'number');
  Result.Count := NumberOf(AItem, 'count');
  Result.CanChange := FlagOf(AItem, 'change');
  Result.Waits := FlagOf(AItem, 'waits');
  Result.Failed := FlagOf(AItem, 'failed');
  if not ListOf(AItem, 'ancestors', Names, Reason_) then
    Exit;
  SetLength(Result.Ancestors, Names.Count);
  for Index := 0 to Names.Count - 1 do
    if Names.Items[Index].JSONType = jtString then
      Result.Ancestors[Index] := Names.Items[Index].AsString;
end;

function EncodeDebugVariables(const AVariables: TTyDebugVariables): string;
var
  Lines: TTyDebugLines;
begin
  Lines := Default(TTyDebugLines);
  Lines.Lines := AVariables;
  Result := EncodeDebugLines(Lines);
end;

function DecodeDebugVariables(const AText: string;
  out AVariables: TTyDebugVariables; out AReason: string): Boolean;
var
  Lines: TTyDebugLines;
begin
  Result := DecodeDebugLines(AText, Lines, AReason);
  AVariables := Lines.Lines;
end;

function EncodeDebugLines(const ALines: TTyDebugLines): string;
var
  Document, Item: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  Document := TJSONObject.Create;
  try
    List := TJSONArray.Create;
    for Index := 0 to High(ALines.Lines) do
      List.Add(LineObject(ALines.Lines[Index]));
    Document.Add('variables', List);
    if Length(ALines.Unknown) > 0 then
    begin
      List := TJSONArray.Create;
      for Index := 0 to High(ALines.Unknown) do
      begin
        Item := TJSONObject.Create;
        Item.Add('class', Utf8Safe(ALines.Unknown[Index].Name));
        Item.Add('unit', Utf8Safe(ALines.Unknown[Index].UnitName_));
        List.Add(Item);
      end;
      Document.Add('unknown', List);
    end;
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugLines(const AText: string; out ALines: TTyDebugLines;
  out AReason: string): Boolean;
var
  Document, Item: TJSONObject;
  Index: Integer;
  List: TJSONArray;
  Reason_: string;
begin
  ALines := Default(TTyDebugLines);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'variables', List, AReason);
    if not Result then
      Exit;
    SetLength(ALines.Lines, List.Count);
    for Index := 0 to List.Count - 1 do
    begin
      Item := ItemObject(List, Index);
      if Assigned(Item) then
        ALines.Lines[Index] := LineOf(Item);
    end;
    if not ListOf(Document, 'unknown', List, Reason_) then
      Exit;
    SetLength(ALines.Unknown, List.Count);
    for Index := 0 to List.Count - 1 do
    begin
      Item := ItemObject(List, Index);
      if not Assigned(Item) then
        Continue;
      ALines.Unknown[Index].Name := TextOf(Item, 'class');
      ALines.Unknown[Index].UnitName_ := TextOf(Item, 'unit');
    end;
  finally
    Document.Free;
  end;
end;

function EncodeDebugQuestion(const AQuestion: TTyDebugQuestion): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('expression', AQuestion.Expression);
    Document.Add('as', AQuestion.AsType);
    Document.Add('reads', AQuestion.Reads);
    Document.Add('calls', AQuestion.Calls);
    Document.Add('whole', AQuestion.Whole);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugQuestion(const AText: string;
  out AQuestion: TTyDebugQuestion; out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  AQuestion := Default(TTyDebugQuestion);
  AReason := '';
  Result := True;
  AQuestion.Expression := AText;
  if Copy(AText, 1, 1) <> '{' then
    Exit;
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    AQuestion.Expression := TextOf(Document, 'expression');
    AQuestion.AsType := TextOf(Document, 'as');
    AQuestion.Reads := FlagOf(Document, 'reads');
    AQuestion.Calls := FlagOf(Document, 'calls');
    AQuestion.Whole := FlagOf(Document, 'whole');
  finally
    Document.Free;
  end;
end;

function EncodeDebugOpening(const AOpening: TTyDebugOpening): string;
var
  Document: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('number', AOpening.Number);
    Document.Add('first', AOpening.First);
    Document.Add('count', AOpening.Count);
    Document.Add('again', AOpening.Again);
    List := TJSONArray.Create;
    for Index in AOpening.Chosen do
      List.Add(Index);
    Document.Add('chosen', List);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugOpening(const AText: string;
  out AOpening: TTyDebugOpening; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  AOpening := Default(TTyDebugOpening);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'chosen', List, AReason);
    if not Result then
      Exit;
    AOpening.Number := NumberOf(Document, 'number');
    AOpening.First := NumberOf(Document, 'first');
    AOpening.Count := NumberOf(Document, 'count');
    AOpening.Again := FlagOf(Document, 'again');
    SetLength(AOpening.Chosen, List.Count);
    for Index := 0 to List.Count - 1 do
      if List.Items[Index].JSONType = jtNumber then
        AOpening.Chosen[Index] := List.Items[Index].AsInteger;
  finally
    Document.Free;
  end;
end;

function EncodeDebugDeclarations(
  const ADeclarations: TTyDebugDeclarations): string;
var
  Document, Item, Named: TJSONObject;
  Index, Place: Integer;
  List, Names: TJSONArray;
begin
  Document := TJSONObject.Create;
  try
    List := TJSONArray.Create;
    for Index := 0 to High(ADeclarations) do
    begin
      Item := TJSONObject.Create;
      Item.Add('class', Utf8Safe(ADeclarations[Index].ClassName_));
      Names := TJSONArray.Create;
      for Place := 0 to High(ADeclarations[Index].Properties) do
      begin
        Named := TJSONObject.Create;
        Named.Add('name', Utf8Safe(
          ADeclarations[Index].Properties[Place].Name));
        Named.Add('type', Utf8Safe(
          ADeclarations[Index].Properties[Place].TypeName));
        Named.Add('reader', Utf8Safe(
          ADeclarations[Index].Properties[Place].Reader));
        Named.Add('writer', Utf8Safe(
          ADeclarations[Index].Properties[Place].Writer));
        Named.Add('indexed',
          ADeclarations[Index].Properties[Place].IsIndexed);
        Names.Add(Named);
      end;
      Item.Add('properties', Names);
      List.Add(Item);
    end;
    Document.Add('classes', List);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugDeclarations(const AText: string;
  out ADeclarations: TTyDebugDeclarations; out AReason: string): Boolean;
var
  Document, Item, Named: TJSONObject;
  Index, Place: Integer;
  List, Names: TJSONArray;
  Reason_: string;
begin
  ADeclarations := nil;
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'classes', List, AReason);
    if not Result then
      Exit;
    SetLength(ADeclarations, List.Count);
    for Index := 0 to List.Count - 1 do
    begin
      Item := ItemObject(List, Index);
      if not Assigned(Item) then
        Continue;
      ADeclarations[Index].ClassName_ := TextOf(Item, 'class');
      if not ListOf(Item, 'properties', Names, Reason_) then
        Continue;
      SetLength(ADeclarations[Index].Properties, Names.Count);
      for Place := 0 to Names.Count - 1 do
      begin
        Named := ItemObject(Names, Place);
        if not Assigned(Named) then
          Continue;
        ADeclarations[Index].Properties[Place].Name :=
          TextOf(Named, 'name');
        ADeclarations[Index].Properties[Place].TypeName :=
          TextOf(Named, 'type');
        ADeclarations[Index].Properties[Place].Reader :=
          TextOf(Named, 'reader');
        ADeclarations[Index].Properties[Place].Writer :=
          TextOf(Named, 'writer');
        ADeclarations[Index].Properties[Place].IsIndexed :=
          FlagOf(Named, 'indexed');
      end;
    end;
  finally
    Document.Free;
  end;
end;

function EncodeDebugBreakpointSet(
  const ABreakpoints: TTyDebugBreakpointSet): string;
var
  Document, Item: TJSONObject;
  Lines: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('file', ABreakpoints.FileName);
    Lines := TJSONArray.Create;
    for Index := 0 to High(ABreakpoints.Lines) do
    begin
      Item := TJSONObject.Create;
      Item.Add('line', ABreakpoints.Lines[Index].Line);
      Item.Add('state', BreakpointStateNames[ABreakpoints.Lines[Index].State]);
      if ABreakpoints.Lines[Index].Condition <> '' then
        Item.Add('condition', Utf8Safe(ABreakpoints.Lines[Index].Condition));
      if ABreakpoints.Lines[Index].PassCount > 0 then
        Item.Add('pass', ABreakpoints.Lines[Index].PassCount);
      if ABreakpoints.Lines[Index].Hits > 0 then
        Item.Add('hits', ABreakpoints.Lines[Index].Hits);
      Lines.Add(Item);
    end;
    Document.Add('lines', Lines);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugBreakpointSet(const AText: string;
  out ABreakpoints: TTyDebugBreakpointSet; out AReason: string): Boolean;
var
  Document, Item: TJSONObject;
  Lines: TJSONArray;
  Index: Integer;
begin
  ABreakpoints := Default(TTyDebugBreakpointSet);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'lines', Lines, AReason);
    if not Result then
      Exit;
    ABreakpoints.FileName := TextOf(Document, 'file');
    SetLength(ABreakpoints.Lines, Lines.Count);
    for Index := 0 to Lines.Count - 1 do
    begin
      Item := ItemObject(Lines, Index);
      if not Assigned(Item) then
        Continue;
      ABreakpoints.Lines[Index].Line := NumberOf(Item, 'line');
      ABreakpoints.Lines[Index].State :=
        BreakpointStateFromName(TextOf(Item, 'state'));
      ABreakpoints.Lines[Index].Condition := TextOf(Item, 'condition');
      ABreakpoints.Lines[Index].PassCount := NumberOf(Item, 'pass');
      ABreakpoints.Lines[Index].Hits := NumberOf(Item, 'hits');
    end;
  finally
    Document.Free;
  end;
end;

function EncodeDebugExceptions(
  const AExceptions: TTyDebugExceptions): string;
var
  Document: TJSONObject;
  List: TJSONArray;
  Name: string;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('stop', AExceptions.Stop);
    List := TJSONArray.Create;
    for Name in AExceptions.Ignored do
      List.Add(Name);
    Document.Add('ignored', List);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugExceptions(const AText: string;
  out AExceptions: TTyDebugExceptions; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Index: Integer;
  List: TJSONArray;
begin
  AExceptions := Default(TTyDebugExceptions);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'ignored', List, AReason);
    if not Result then
      Exit;
    AExceptions.Stop := Document.Get('stop', True);
    SetLength(AExceptions.Ignored, List.Count);
    for Index := 0 to List.Count - 1 do
      if List[Index].JSONType = jtString then
        AExceptions.Ignored[Index] := List[Index].AsString;
  finally
    Document.Free;
  end;
end;

function EncodeDebugAssignment(const AExpression, AValue: string): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('expression', AExpression);
    Document.Add('value', AValue);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugAssignment(const AText: string;
  out AAssignment: TTyDebugAssignment; out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  AAssignment := Default(TTyDebugAssignment);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    AAssignment.Expression := TextOf(Document, 'expression');
    AAssignment.Value := TextOf(Document, 'value');
  finally
    Document.Free;
  end;
end;

function EncodeDebugValue(const AValue: TTyDebugValue): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('value', Utf8Safe(AValue.Value));
    Document.Add('type', Utf8Safe(AValue.TypeName));
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugValue(const AText: string; out AValue: TTyDebugValue;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
  Lines: TTyDebugLines;
begin
  AValue := Default(TTyDebugValue);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    if Assigned(Document.Find('variables')) then
    begin
      Result := DecodeDebugLines(AText, Lines, AReason);
      if not Result or (Length(Lines.Lines) = 0) then
        Exit;
      AValue.Value := Lines.Lines[0].Value;
      AValue.TypeName := Lines.Lines[0].TypeName;
      Exit;
    end;
    AValue.Value := TextOf(Document, 'value');
    AValue.TypeName := TextOf(Document, 'type');
  finally
    Document.Free;
  end;
end;

function EncodeDebugExitCode(ACode: Integer): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('exitcode', ACode);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugExitCode(const AText: string; out ACode: Integer;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  ACode := 0;
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    ACode := NumberOf(Document, 'exitcode');
  finally
    Document.Free;
  end;
end;

end.
