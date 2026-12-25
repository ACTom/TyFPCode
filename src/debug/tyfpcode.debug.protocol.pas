unit tyfpcode.debug.protocol;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

const
  DebugProtocolName = 'tyfpcode-debug';
  DebugProtocolVersion = 1;
  DebugProtocolLineTerminator = #10;
  TyDebugFrameInlineLimit = 4096;

type
  TTyDebugVerb = (dbgUnknown, dbgLaunch, dbgBreak, dbgContinue, dbgStack,
    dbgVariables, dbgEvaluate, dbgTerminate, dbgPause, dbgStepOver,
    dbgStepInto, dbgStepOut, dbgBreakpoints, dbgRunTo, dbgSetValue,
    dbgExceptions, dbgOpen, dbgRead, dbgDeclared, dbgThreads, dbgMoveTo,
    dbgPlaces);

  TTyDebugEvent = (dbeNone, dbeStopped, dbeExited, dbeBreakpoints,
    dbeRunToFailed);

  TTyDebugOutcome = (dbgUnknownOutcome, dbgOk, dbgStale, dbgProtocolError);

  TTyDebugRequest = record
    Verb: TTyDebugVerb;
    Correlation: Int64;
    SessionId: string;
    StopEpoch: Int64;
    ProcessId: Int64;
    ThreadId: Int64;
    FrameId: Int64;
    Payload: string;
    PayloadIsFile: Boolean;
  end;

  TTyDebugResponse = record
    Outcome: TTyDebugOutcome;
    Correlation: Int64;
    SessionId: string;
    StopEpoch: Int64;
    ProcessId: Int64;
    ThreadId: Int64;
    FrameId: Int64;
    Reason: string;
    Payload: string;
    PayloadIsFile: Boolean;
    Event: TTyDebugEvent;
  end;

  TTyDebugProtocol = class
    class function EncodeRequest(const ARequest: TTyDebugRequest): string;
    class function DecodeRequest(const ALine: string;
      out ARequest: TTyDebugRequest; out AReason: string): Boolean;
    class function EncodeResponse(const AResponse: TTyDebugResponse): string;
    class function DecodeResponse(const ALine: string;
      out AResponse: TTyDebugResponse; out AReason: string): Boolean;
    class function IsStaleResult(const AResult: TTyDebugRequest;
      const ACurrentSessionId: string; ACurrentEpoch: Int64;
      out AReason: string): Boolean;
    class function PayloadUsesFile(APayloadBytes: Int64): Boolean;
  end;

function DebugVerbName(AVerb: TTyDebugVerb): string;
function DebugVerbFromName(const AName: string): TTyDebugVerb;
function DebugOutcomeName(AOutcome: TTyDebugOutcome): string;
function DebugOutcomeFromName(const AName: string): TTyDebugOutcome;

implementation

uses
  fpjson, jsonparser, jsonscanner;

const
  DebugVerbNames: array[TTyDebugVerb] of string =
    ('unknown', 'launch', 'break', 'continue', 'stack',
    'variables', 'evaluate', 'terminate', 'pause', 'step-over', 'step-into',
    'step-out', 'breakpoints', 'run-to', 'set-value', 'exceptions',
    'open', 'read', 'declared', 'threads', 'move-to',
    'places');
  DebugEventNames: array[TTyDebugEvent] of string =
    ('', 'stopped', 'exited', 'breakpoints',
    'run-to-failed');
  DebugOutcomeNames: array[TTyDebugOutcome] of string =
    ('unknown', 'ok', 'stale', 'protocol-error');

function DebugVerbName(AVerb: TTyDebugVerb): string;
begin
  Result := DebugVerbNames[AVerb];
end;

function DebugVerbFromName(const AName: string): TTyDebugVerb;
var
  Verb: TTyDebugVerb;
begin
  for Verb := Low(TTyDebugVerb) to High(TTyDebugVerb) do
    if DebugVerbNames[Verb] = AName then
      Exit(Verb);
  Result := dbgUnknown;
end;

function DebugEventFromName(const AName: string): TTyDebugEvent;
var
  Event: TTyDebugEvent;
begin
  for Event := Low(TTyDebugEvent) to High(TTyDebugEvent) do
    if DebugEventNames[Event] = AName then
      Exit(Event);
  Result := dbeNone;
end;

function DebugOutcomeName(AOutcome: TTyDebugOutcome): string;
begin
  Result := DebugOutcomeNames[AOutcome];
end;

function DebugOutcomeFromName(const AName: string): TTyDebugOutcome;
var
  Outcome: TTyDebugOutcome;
begin
  for Outcome := Low(TTyDebugOutcome) to High(TTyDebugOutcome) do
    if DebugOutcomeNames[Outcome] = AName then
      Exit(Outcome);
  Result := dbgProtocolError;
end;

function GetString(ADocument: TJSONObject; const AKey: string): string;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtString) then
    Result := Found.AsString
  else
    Result := '';
end;

function GetInt(ADocument: TJSONObject; const AKey: string): Int64;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  if Assigned(Found) and (Found.JSONType = jtNumber) then
    Result := Found.AsInt64
  else
    Result := 0;
end;

function GetFlag(ADocument: TJSONObject; const AKey: string): Boolean;
var
  Found: TJSONData;
begin
  Found := ADocument.Find(AKey);
  Result := Assigned(Found) and (Found.JSONType = jtBoolean) and
    Found.AsBoolean;
end;

class function TTyDebugProtocol.EncodeRequest(
  const ARequest: TTyDebugRequest): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', DebugVerbName(ARequest.Verb));
    Document.Add('id', ARequest.Correlation);
    Document.Add('session', ARequest.SessionId);
    Document.Add('epoch', ARequest.StopEpoch);
    Document.Add('process', ARequest.ProcessId);
    Document.Add('thread', ARequest.ThreadId);
    Document.Add('frame', ARequest.FrameId);
    Document.Add('payload', ARequest.Payload);
    Document.Add('payloadisfile', ARequest.PayloadIsFile);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

class function TTyDebugProtocol.DecodeRequest(const ALine: string;
  out ARequest: TTyDebugRequest; out AReason: string): Boolean;
var
  Document: TJSONData;
  Kind: string;
begin
  ARequest := Default(TTyDebugRequest);
  AReason := '';
  Result := False;
  try
    Document := GetJSON(ALine);
  except
    on E: Exception do
    begin
      AReason := 'the debug request line is malformed and was refused.';
      Exit;
    end;
  end;
  try
    if not (Document is TJSONObject) then
    begin
      AReason := 'the debug request is not an object and was refused.';
      Exit;
    end;
    Kind := GetString(TJSONObject(Document), 'kind');
    ARequest.Verb := DebugVerbFromName(Kind);
    if ARequest.Verb = dbgUnknown then
    begin
      AReason := 'the debug verb "' + Kind + '" is unknown and was refused.';
      Exit;
    end;
    ARequest.Correlation := GetInt(TJSONObject(Document), 'id');
    ARequest.SessionId := GetString(TJSONObject(Document), 'session');
    ARequest.StopEpoch := GetInt(TJSONObject(Document), 'epoch');
    ARequest.ProcessId := GetInt(TJSONObject(Document), 'process');
    ARequest.ThreadId := GetInt(TJSONObject(Document), 'thread');
    ARequest.FrameId := GetInt(TJSONObject(Document), 'frame');
    ARequest.Payload := GetString(TJSONObject(Document), 'payload');
    ARequest.PayloadIsFile := GetFlag(TJSONObject(Document),
      'payloadisfile');
    Result := True;
  finally
    Document.Free;
  end;
end;

class function TTyDebugProtocol.EncodeResponse(
  const AResponse: TTyDebugResponse): string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('outcome', DebugOutcomeName(AResponse.Outcome));
    Document.Add('id', AResponse.Correlation);
    Document.Add('session', AResponse.SessionId);
    Document.Add('epoch', AResponse.StopEpoch);
    Document.Add('process', AResponse.ProcessId);
    Document.Add('thread', AResponse.ThreadId);
    Document.Add('frame', AResponse.FrameId);
    Document.Add('reason', AResponse.Reason);
    Document.Add('payload', AResponse.Payload);
    Document.Add('payloadisfile', AResponse.PayloadIsFile);
    if AResponse.Event <> dbeNone then
      Document.Add('event', DebugEventNames[AResponse.Event]);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

class function TTyDebugProtocol.DecodeResponse(const ALine: string;
  out AResponse: TTyDebugResponse; out AReason: string): Boolean;
var
  Document: TJSONData;
begin
  AResponse := Default(TTyDebugResponse);
  AReason := '';
  Result := False;
  try
    Document := GetJSON(ALine);
  except
    on E: Exception do
    begin
      AReason := 'the debug response line is malformed and was refused.';
      Exit;
    end;
  end;
  try
    if not (Document is TJSONObject) then
    begin
      AReason := 'the debug response is not an object and was refused.';
      Exit;
    end;
    AResponse.Outcome := DebugOutcomeFromName(
      GetString(TJSONObject(Document), 'outcome'));
    AResponse.Correlation := GetInt(TJSONObject(Document), 'id');
    AResponse.SessionId := GetString(TJSONObject(Document), 'session');
    AResponse.StopEpoch := GetInt(TJSONObject(Document), 'epoch');
    AResponse.ProcessId := GetInt(TJSONObject(Document), 'process');
    AResponse.ThreadId := GetInt(TJSONObject(Document), 'thread');
    AResponse.FrameId := GetInt(TJSONObject(Document), 'frame');
    AResponse.Reason := GetString(TJSONObject(Document), 'reason');
    AResponse.Payload := GetString(TJSONObject(Document), 'payload');
    AResponse.PayloadIsFile := GetFlag(TJSONObject(Document),
      'payloadisfile');
    AResponse.Event := DebugEventFromName(
      GetString(TJSONObject(Document), 'event'));
    Result := True;
  finally
    Document.Free;
  end;
end;

class function TTyDebugProtocol.IsStaleResult(
  const AResult: TTyDebugRequest; const ACurrentSessionId: string;
  ACurrentEpoch: Int64; out AReason: string): Boolean;
begin
  if AResult.SessionId <> ACurrentSessionId then
  begin
    AReason := 'stale SessionId "' + AResult.SessionId +
      '" does not match "' + ACurrentSessionId + '" and was refused.';
    Exit(True);
  end;
  if AResult.StopEpoch <> ACurrentEpoch then
  begin
    AReason := 'stale StopEpoch ' + IntToStr(AResult.StopEpoch) +
      ' does not match ' + IntToStr(ACurrentEpoch) + ' and was refused.';
    Exit(True);
  end;
  AReason := '';
  Result := False;
end;

class function TTyDebugProtocol.PayloadUsesFile(
  APayloadBytes: Int64): Boolean;
begin
  Result := APayloadBytes > TyDebugFrameInlineLimit;
end;

end.
