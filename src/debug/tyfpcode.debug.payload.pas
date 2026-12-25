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
    dsrPause, dsrException, dsrCursor);

  TTyDebugBreakpointState = (dbsUnknown, dbsVerified, dbsPending, dbsFailed);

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

  TTyDebugVariable = record
    Name: string;
    TypeName: string;
    Value: string;
    IsParameter: Boolean;
  end;

  TTyDebugVariables = array of TTyDebugVariable;

  TTyDebugBreakpointLine = record
    Line: Integer;
    State: TTyDebugBreakpointState;
    Condition: string;
    PassCount: Integer;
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
function EncodeDebugVariables(const AVariables: TTyDebugVariables): string;
function DecodeDebugVariables(const AText: string;
  out AVariables: TTyDebugVariables; out AReason: string): Boolean;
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
    'cursor');
  BreakpointStateNames: array[TTyDebugBreakpointState] of string =
    ('unknown', 'verified', 'pending', 'failed');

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

function EncodeDebugVariables(const AVariables: TTyDebugVariables): string;
var
  Document, Item: TJSONObject;
  Variables: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Variables := TJSONArray.Create;
    for Index := 0 to High(AVariables) do
    begin
      Item := TJSONObject.Create;
      Item.Add('name', Utf8Safe(AVariables[Index].Name));
      Item.Add('type', Utf8Safe(AVariables[Index].TypeName));
      Item.Add('value', Utf8Safe(AVariables[Index].Value));
      Item.Add('parameter', AVariables[Index].IsParameter);
      Variables.Add(Item);
    end;
    Document.Add('variables', Variables);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDebugVariables(const AText: string;
  out AVariables: TTyDebugVariables; out AReason: string): Boolean;
var
  Document, Item: TJSONObject;
  Variables: TJSONArray;
  Index: Integer;
begin
  AVariables := nil;
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
    Result := ListOf(Document, 'variables', Variables, AReason);
    if not Result then
      Exit;
    SetLength(AVariables, Variables.Count);
    for Index := 0 to Variables.Count - 1 do
    begin
      Item := ItemObject(Variables, Index);
      if not Assigned(Item) then
        Continue;
      AVariables[Index].Name := TextOf(Item, 'name');
      AVariables[Index].TypeName := TextOf(Item, 'type');
      AVariables[Index].Value := TextOf(Item, 'value');
      AVariables[Index].IsParameter := FlagOf(Item, 'parameter');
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
begin
  AValue := Default(TTyDebugValue);
  Result := ParseObject(AText, Document, AReason);
  if not Result then
    Exit;
  try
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
