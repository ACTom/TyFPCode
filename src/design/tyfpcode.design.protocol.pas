unit tyfpcode.design.protocol;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

const
  DesignerProtocolName = 'tyfpcode-designer';
  DesignerProtocolVersion = 1;
  DesignerProtocolLineTerminator = #10;
  TyDesignerFrameInlineLimit = 4096;
  TyDesignerProfileKeyPrefix = 'm19profile/v1';

type
  TTyDesignerVerb = (dsvUnknown, dsvOpen, dsvFrame, dsvScene, dsvSelect,
    dsvMove, dsvSetProp, dsvPrepare, dsvRestart, dsvProfile,
    dsvCreate, dsvDelete, dsvResize, dsvGesture, dsvInspector,
    dsvRename, dsvEvents, dsvAssignEvent);

  TTyDesignerOutcome = (dvoUnknown, dvoOk, dvoStale, dvoProtocolError);

  TTyDesignerRequest = record
    Verb: TTyDesignerVerb;
    Correlation: Int64;
    SessionId: string;
    SessionGeneration: Int64;
    LfmDocumentVersion: Int64;
    DesignRevision: Int64;
    FrameGeneration: Int64;
    Path: string;
    Component: string;
    PropertyName: string;
    PropertyValue: string;
    DeltaX: Integer;
    DeltaY: Integer;
    Width: Integer;
    Height: Integer;
    GestureId: string;
    Operation: string;
    ParentName: string;
    NewName: string;
    EventName: string;
    HandlerName: string;
    Payload: string;
    PayloadIsFile: Boolean;
    ProfileKey: string;
    function Encode: string;
  end;

  TTyDesignerResponse = record
    Outcome: TTyDesignerOutcome;
    Correlation: Int64;
    SessionId: string;
    SessionGeneration: Int64;
    LfmDocumentVersion: Int64;
    DesignRevision: Int64;
    FrameGeneration: Int64;
    Reason: string;
    Payload: string;
    PayloadIsFile: Boolean;
    function Encode: string;
  end;

  TTyDesignerSelection = record
    SessionId: string;
    SessionGeneration: Int64;
    DesignRevision: Int64;
    PrimaryObject: string;
    SelectedObjects: array of string;
    SelectionOrigin: string;
    function Encode: string;
  end;

  TTyDesignerInspectorEntry = record
    Path: string;
    Kind: string;
    CurrentValue: string;
    ReadOnlyReason: string;
  end;

  TTyDesignerInspectorSnapshot = record
    Component: string;
    DesignRevision: Int64;
    Entries: array of TTyDesignerInspectorEntry;
    function Encode: string;
  end;

  TTyDesignerEventEntry = record
    EventName: string;
    HandlerName: string;
    IsEmpty: Boolean;
  end;

  TTyDesignerEventList = record
    Component: string;
    DesignRevision: Int64;
    Entries: array of TTyDesignerEventEntry;
    function Encode: string;
  end;

  TTyDesignerProtocol = class
    class function EncodeRequest(const ARequest: TTyDesignerRequest): string;
    class function EncodeResponse(const AResponse: TTyDesignerResponse): string;
    class function DecodeRequest(const ALine: string;
      out ARequest: TTyDesignerRequest; out AReason: string): Boolean;
    class function DecodeResponse(const ALine: string;
      out AResponse: TTyDesignerResponse; out AReason: string): Boolean;
    class function IsStaleRequest(const ARequest: TTyDesignerRequest;
      const ACurrentSessionId: string; ACurrentSessionGeneration,
      ACurrentLfmVersion, ACurrentDesignRevision,
      ACurrentFrameGeneration: Int64; out AReason: string): Boolean;
    class function PayloadUsesFile(APayloadBytes: Int64): Boolean;
    class function ProfileKeyIsValid(const AKey: string): Boolean;
  end;

function DesignerVerbName(AVerb: TTyDesignerVerb): string;
function DesignerVerbFromName(const AName: string): TTyDesignerVerb;
function DesignerOutcomeName(AOutcome: TTyDesignerOutcome): string;
function DesignerOutcomeFromName(const AName: string): TTyDesignerOutcome;
function DecodeDesignerRequest(const ALine: string;
  out ARequest: TTyDesignerRequest; out AReason: string): Boolean;
function DecodeDesignerResponse(const ALine: string;
  out AResponse: TTyDesignerResponse; out AReason: string): Boolean;
function DecodeDesignerSelection(const ALine: string;
  out ASelection: TTyDesignerSelection; out AReason: string): Boolean;
function DecodeDesignerInspectorSnapshot(const ALine: string;
  out ASnapshot: TTyDesignerInspectorSnapshot; out AReason: string): Boolean;
function DecodeDesignerEventList(const ALine: string;
  out AEventList: TTyDesignerEventList; out AReason: string): Boolean;
function DesignerSceneChildParentName(const AChildJson,
  ARootName: string): string;
function DesignerRequestIsStale(const ARequest: TTyDesignerRequest;
  const ACurrentSessionId: string; ACurrentSessionGeneration,
  ACurrentLfmVersion, ACurrentDesignRevision,
  ACurrentFrameGeneration: Int64; out AReason: string): Boolean;
function DesignerPayloadUsesFile(APayloadBytes: Int64): Boolean;
function DesignerProfileKeyIsValid(const AKey: string): Boolean;

implementation

uses
  fpjson, jsonparser, jsonscanner;

const
  DesignerVerbNames: array[TTyDesignerVerb] of string =
    ('unknown', 'open', 'frame', 'scene', 'select', 'move', 'setprop',
    'prepare', 'restart', 'profile',
    'create', 'delete', 'resize', 'gesture', 'inspector',
    'rename', 'events', 'assignevent');
  DesignerOutcomeNames: array[TTyDesignerOutcome] of string =
    ('unknown', 'ok', 'stale', 'protocol-error');

function DesignerVerbName(AVerb: TTyDesignerVerb): string;
begin
  Result := DesignerVerbNames[AVerb];
end;

function DesignerVerbFromName(const AName: string): TTyDesignerVerb;
var
  Verb: TTyDesignerVerb;
begin
  for Verb := Low(TTyDesignerVerb) to High(TTyDesignerVerb) do
    if DesignerVerbNames[Verb] = AName then
      Exit(Verb);
  Result := dsvUnknown;
end;

function DesignerOutcomeName(AOutcome: TTyDesignerOutcome): string;
begin
  Result := DesignerOutcomeNames[AOutcome];
end;

function DesignerOutcomeFromName(const AName: string): TTyDesignerOutcome;
var
  Outcome: TTyDesignerOutcome;
begin
  for Outcome := Low(TTyDesignerOutcome) to High(TTyDesignerOutcome) do
    if DesignerOutcomeNames[Outcome] = AName then
      Exit(Outcome);
  Result := dvoProtocolError;
end;

function TTyDesignerRequest.Encode: string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', DesignerVerbName(Verb));
    Document.Add('id', Correlation);
    Document.Add('session', SessionId);
    Document.Add('generation', SessionGeneration);
    Document.Add('lfmversion', LfmDocumentVersion);
    Document.Add('design', DesignRevision);
    Document.Add('frame', FrameGeneration);
    Document.Add('path', Path);
    Document.Add('component', Component);
    Document.Add('prop', PropertyName);
    Document.Add('value', PropertyValue);
    Document.Add('dx', DeltaX);
    Document.Add('dy', DeltaY);
    Document.Add('width', Width);
    Document.Add('height', Height);
    Document.Add('gesture', GestureId);
    Document.Add('operation', Operation);
    Document.Add('parent', ParentName);
    Document.Add('newname', NewName);
    Document.Add('event', EventName);
    Document.Add('handler', HandlerName);
    Document.Add('payload', Payload);
    Document.Add('payloadisfile', PayloadIsFile);
    Document.Add('profile', ProfileKey);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function TTyDesignerSelection.Encode: string;
var
  Document: TJSONObject;
  Names: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', 'selection');
    Document.Add('session', SessionId);
    Document.Add('generation', SessionGeneration);
    Document.Add('design', DesignRevision);
    Document.Add('primary', PrimaryObject);
    Names := TJSONArray.Create;
    for Index := 0 to High(SelectedObjects) do
      Names.Add(SelectedObjects[Index]);
    Document.Add('objects', Names);
    Document.Add('origin', SelectionOrigin);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function TTyDesignerInspectorSnapshot.Encode: string;
var
  Document: TJSONObject;
  Rows: TJSONArray;
  Row: TJSONObject;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', 'inspector');
    Document.Add('component', Component);
    Document.Add('design', DesignRevision);
    Rows := TJSONArray.Create;
    for Index := 0 to High(Entries) do
    begin
      Row := TJSONObject.Create;
      Row.Add('path', Entries[Index].Path);
      Row.Add('kind', Entries[Index].Kind);
      Row.Add('value', Entries[Index].CurrentValue);
      Row.Add('readonly', Entries[Index].ReadOnlyReason);
      Rows.Add(Row);
    end;
    Document.Add('entries', Rows);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function TTyDesignerResponse.Encode: string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('outcome', DesignerOutcomeName(Outcome));
    Document.Add('id', Correlation);
    Document.Add('session', SessionId);
    Document.Add('generation', SessionGeneration);
    Document.Add('lfmversion', LfmDocumentVersion);
    Document.Add('design', DesignRevision);
    Document.Add('frame', FrameGeneration);
    Document.Add('reason', Reason);
    Document.Add('payload', Payload);
    Document.Add('payloadisfile', PayloadIsFile);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function ParseDesignerObject(const ALine: string;
  out ADocument: TJSONObject; out AReason: string): Boolean;
var
  Parser: TJSONParser;
  Parsed: TJSONData;
begin
  ADocument := nil;
  AReason := '';
  Result := False;
  if Trim(ALine) = '' then
  begin
    AReason := 'the line is empty';
    Exit;
  end;
  Parser := TJSONParser.Create(ALine, [joUTF8]);
  try
    try
      Parsed := Parser.Parse;
    except
      on E: Exception do
      begin
        AReason := 'the line is not valid JSON: ' + E.Message;
        Exit(False);
      end;
    end;
    if not (Parsed is TJSONObject) then
    begin
      AReason := 'the line is not a JSON object';
      Parsed.Free;
      Exit(False);
    end;
    ADocument := TJSONObject(Parsed);
  finally
    Parser.Free;
  end;
  Result := True;
end;

function DecodeDesignerRequest(const ALine: string;
  out ARequest: TTyDesignerRequest; out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  ARequest := Default(TTyDesignerRequest);
  ARequest.Verb := dsvUnknown;
  if not ParseDesignerObject(ALine, Document, AReason) then
    Exit(False);
  try
    ARequest.Verb := DesignerVerbFromName(Document.Get('kind', 'unknown'));
    ARequest.Correlation := Document.Get('id', Int64(0));
    ARequest.SessionId := Document.Get('session', '');
    ARequest.SessionGeneration := Document.Get('generation', Int64(0));
    ARequest.LfmDocumentVersion := Document.Get('lfmversion', Int64(0));
    ARequest.DesignRevision := Document.Get('design', Int64(0));
    ARequest.FrameGeneration := Document.Get('frame', Int64(0));
    ARequest.Path := Document.Get('path', '');
    ARequest.Component := Document.Get('component', '');
    ARequest.PropertyName := Document.Get('prop', '');
    ARequest.PropertyValue := Document.Get('value', '');
    ARequest.DeltaX := Document.Get('dx', 0);
    ARequest.DeltaY := Document.Get('dy', 0);
    ARequest.Width := Document.Get('width', 0);
    ARequest.Height := Document.Get('height', 0);
    ARequest.GestureId := Document.Get('gesture', '');
    ARequest.Operation := Document.Get('operation', '');
    ARequest.ParentName := Document.Get('parent', '');
    ARequest.NewName := Document.Get('newname', '');
    ARequest.EventName := Document.Get('event', '');
    ARequest.HandlerName := Document.Get('handler', '');
    ARequest.Payload := Document.Get('payload', '');
    ARequest.PayloadIsFile := Document.Get('payloadisfile', False);
    ARequest.ProfileKey := Document.Get('profile', '');
  finally
    Document.Free;
  end;
  Result := True;
end;

function DecodeDesignerResponse(const ALine: string;
  out AResponse: TTyDesignerResponse; out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  AResponse := Default(TTyDesignerResponse);
  AResponse.Outcome := dvoProtocolError;
  if not ParseDesignerObject(ALine, Document, AReason) then
    Exit(False);
  try
    AResponse.Outcome := DesignerOutcomeFromName(Document.Get('outcome',
      'protocol-error'));
    AResponse.Correlation := Document.Get('id', Int64(0));
    AResponse.SessionId := Document.Get('session', '');
    AResponse.SessionGeneration := Document.Get('generation', Int64(0));
    AResponse.LfmDocumentVersion := Document.Get('lfmversion', Int64(0));
    AResponse.DesignRevision := Document.Get('design', Int64(0));
    AResponse.FrameGeneration := Document.Get('frame', Int64(0));
    AResponse.Reason := Document.Get('reason', '');
    AResponse.Payload := Document.Get('payload', '');
    AResponse.PayloadIsFile := Document.Get('payloadisfile', False);
  finally
    Document.Free;
  end;
  Result := True;
end;

function DecodeDesignerSelection(const ALine: string;
  out ASelection: TTyDesignerSelection; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Names: TJSONArray;
  Index: Integer;
begin
  ASelection := Default(TTyDesignerSelection);
  if not ParseDesignerObject(ALine, Document, AReason) then
    Exit(False);
  try
    ASelection.SessionId := Document.Get('session', '');
    ASelection.SessionGeneration := Document.Get('generation', Int64(0));
    ASelection.DesignRevision := Document.Get('design', Int64(0));
    ASelection.PrimaryObject := Document.Get('primary', '');
    ASelection.SelectionOrigin := Document.Get('origin', '');
    SetLength(ASelection.SelectedObjects, 0);
    if Assigned(Document.Find('objects')) and
      (Document.Find('objects') is TJSONArray) then
    begin
      Names := TJSONArray(Document.Find('objects'));
      SetLength(ASelection.SelectedObjects, Names.Count);
      for Index := 0 to Names.Count - 1 do
        ASelection.SelectedObjects[Index] := Names.Strings[Index];
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

function DecodeDesignerInspectorSnapshot(const ALine: string;
  out ASnapshot: TTyDesignerInspectorSnapshot; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Rows: TJSONArray;
  Row: TJSONObject;
  Index: Integer;
begin
  ASnapshot := Default(TTyDesignerInspectorSnapshot);
  if not ParseDesignerObject(ALine, Document, AReason) then
    Exit(False);
  try
    ASnapshot.Component := Document.Get('component', '');
    ASnapshot.DesignRevision := Document.Get('design', Int64(0));
    SetLength(ASnapshot.Entries, 0);
    if Assigned(Document.Find('entries')) and
      (Document.Find('entries') is TJSONArray) then
    begin
      Rows := TJSONArray(Document.Find('entries'));
      SetLength(ASnapshot.Entries, Rows.Count);
      for Index := 0 to Rows.Count - 1 do
        if Rows.Items[Index] is TJSONObject then
        begin
          Row := TJSONObject(Rows.Items[Index]);
          ASnapshot.Entries[Index].Path := Row.Get('path', '');
          ASnapshot.Entries[Index].Kind := Row.Get('kind', '');
          ASnapshot.Entries[Index].CurrentValue := Row.Get('value', '');
          ASnapshot.Entries[Index].ReadOnlyReason :=
            Row.Get('readonly', '');
        end;
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

function TTyDesignerEventList.Encode: string;
var
  Document: TJSONObject;
  Rows: TJSONArray;
  Row: TJSONObject;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', 'events');
    Document.Add('component', Component);
    Document.Add('design', DesignRevision);
    Rows := TJSONArray.Create;
    for Index := 0 to High(Entries) do
    begin
      Row := TJSONObject.Create;
      Row.Add('event', Entries[Index].EventName);
      Row.Add('handler', Entries[Index].HandlerName);
      Row.Add('empty', Entries[Index].IsEmpty);
      Rows.Add(Row);
    end;
    Document.Add('entries', Rows);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function DecodeDesignerEventList(const ALine: string;
  out AEventList: TTyDesignerEventList; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Rows: TJSONArray;
  Row: TJSONObject;
  Index: Integer;
begin
  AEventList := Default(TTyDesignerEventList);
  if not ParseDesignerObject(ALine, Document, AReason) then
    Exit(False);
  try
    AEventList.Component := Document.Get('component', '');
    AEventList.DesignRevision := Document.Get('design', Int64(0));
    SetLength(AEventList.Entries, 0);
    if Assigned(Document.Find('entries')) and
      (Document.Find('entries') is TJSONArray) then
    begin
      Rows := TJSONArray(Document.Find('entries'));
      SetLength(AEventList.Entries, Rows.Count);
      for Index := 0 to Rows.Count - 1 do
        if Rows.Items[Index] is TJSONObject then
        begin
          Row := TJSONObject(Rows.Items[Index]);
          AEventList.Entries[Index].EventName := Row.Get('event', '');
          AEventList.Entries[Index].HandlerName := Row.Get('handler', '');
          AEventList.Entries[Index].IsEmpty := Row.Get('empty', True);
        end;
    end;
  finally
    Document.Free;
  end;
  Result := True;
end;

function DesignerSceneChildParentName(const AChildJson,
  ARootName: string): string;
var
  Document: TJSONObject;
  Reason: string;
begin
  Result := ARootName;
  if not ParseDesignerObject(AChildJson, Document, Reason) then
    Exit;
  try
    Result := Document.Get('parent', ARootName);
    if Result = '' then
      Result := ARootName;
  finally
    Document.Free;
  end;
end;

function DesignerRequestIsStale(const ARequest: TTyDesignerRequest;
  const ACurrentSessionId: string; ACurrentSessionGeneration,
  ACurrentLfmVersion, ACurrentDesignRevision,
  ACurrentFrameGeneration: Int64; out AReason: string): Boolean;
begin
  AReason := '';
  if ARequest.SessionId <> ACurrentSessionId then
  begin
    AReason := 'stale SessionId "' + ARequest.SessionId +
      '" does not match "' + ACurrentSessionId + '" and was refused.';
    Exit(True);
  end;
  if ARequest.SessionGeneration < ACurrentSessionGeneration then
  begin
    AReason := 'stale SessionGeneration ' +
      IntToStr(ARequest.SessionGeneration) + ' is behind ' +
      IntToStr(ACurrentSessionGeneration) + ' and was refused.';
    Exit(True);
  end;
  if ARequest.LfmDocumentVersion < ACurrentLfmVersion then
  begin
    AReason := 'stale LfmDocumentVersion ' +
      IntToStr(ARequest.LfmDocumentVersion) + ' is behind ' +
      IntToStr(ACurrentLfmVersion) + ' and was refused.';
    Exit(True);
  end;
  if ARequest.DesignRevision < ACurrentDesignRevision then
  begin
    AReason := 'stale DesignRevision ' +
      IntToStr(ARequest.DesignRevision) + ' is behind ' +
      IntToStr(ACurrentDesignRevision) + ' and was refused.';
    Exit(True);
  end;
  if ARequest.FrameGeneration < ACurrentFrameGeneration then
  begin
    AReason := 'stale FrameGeneration ' +
      IntToStr(ARequest.FrameGeneration) + ' is behind ' +
      IntToStr(ACurrentFrameGeneration) + ' and was refused.';
    Exit(True);
  end;
  Result := False;
end;

function DesignerPayloadUsesFile(APayloadBytes: Int64): Boolean;
begin
  Result := APayloadBytes > TyDesignerFrameInlineLimit;
end;

function OrderedProfileMarks(const AKey: string; out AReason: string): Boolean;
var
  PrefixMark: Integer;
  OsMark: Integer;
  CpuMark: Integer;
  WidgetMark: Integer;
  FpcMark: Integer;
  LazarusMark: Integer;
  PackagesMark: Integer;
  OptionsMark: Integer;
begin
  AReason := '';
  Result := False;
  if Copy(AKey, 1, Length(TyDesignerProfileKeyPrefix) + 1) <>
    TyDesignerProfileKeyPrefix + '|' then
  begin
    AReason := 'the profile key does not start with m19profile/v1';
    Exit;
  end;
  PrefixMark := Length(TyDesignerProfileKeyPrefix) + 1;
  OsMark := Pos('|os=', AKey);
  CpuMark := Pos('|cpu=', AKey);
  WidgetMark := Pos('|widgetset=', AKey);
  FpcMark := Pos('|fpc=', AKey);
  LazarusMark := Pos('|lazarus=', AKey);
  PackagesMark := Pos('|pkgs=', AKey);
  OptionsMark := Pos('|opts=', AKey);
  if (OsMark <> PrefixMark) or (CpuMark <= OsMark) or
    (WidgetMark <= CpuMark) or (FpcMark <= WidgetMark) or
    (LazarusMark <= FpcMark) or (PackagesMark <= LazarusMark) or
    (OptionsMark <= PackagesMark) then
  begin
    AReason := 'the profile key does not carry the eight fields in order';
    Exit;
  end;
  Result := True;
end;

function DesignerProfileKeyIsValid(const AKey: string): Boolean;
var
  Reason: string;
begin
  Result := OrderedProfileMarks(AKey, Reason);
end;

class function TTyDesignerProtocol.EncodeRequest(
  const ARequest: TTyDesignerRequest): string;
begin
  Result := ARequest.Encode;
end;

class function TTyDesignerProtocol.EncodeResponse(
  const AResponse: TTyDesignerResponse): string;
begin
  Result := AResponse.Encode;
end;

class function TTyDesignerProtocol.DecodeRequest(const ALine: string;
  out ARequest: TTyDesignerRequest; out AReason: string): Boolean;
begin
  Result := DecodeDesignerRequest(ALine, ARequest, AReason);
end;

class function TTyDesignerProtocol.DecodeResponse(const ALine: string;
  out AResponse: TTyDesignerResponse; out AReason: string): Boolean;
begin
  Result := DecodeDesignerResponse(ALine, AResponse, AReason);
end;

class function TTyDesignerProtocol.IsStaleRequest(
  const ARequest: TTyDesignerRequest; const ACurrentSessionId: string;
  ACurrentSessionGeneration, ACurrentLfmVersion, ACurrentDesignRevision,
  ACurrentFrameGeneration: Int64; out AReason: string): Boolean;
begin
  Result := DesignerRequestIsStale(ARequest, ACurrentSessionId,
    ACurrentSessionGeneration, ACurrentLfmVersion, ACurrentDesignRevision,
    ACurrentFrameGeneration, AReason);
end;

class function TTyDesignerProtocol.PayloadUsesFile(
  APayloadBytes: Int64): Boolean;
begin
  Result := DesignerPayloadUsesFile(APayloadBytes);
end;

class function TTyDesignerProtocol.ProfileKeyIsValid(
  const AKey: string): Boolean;
begin
  Result := DesignerProfileKeyIsValid(AKey);
end;

end.
