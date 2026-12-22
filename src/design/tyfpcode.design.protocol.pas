unit tyfpcode.design.protocol;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

const
  DesignerProtocolName = 'tyfpcode-designer';
  DesignerProtocolVersion = 2;
  DesignerProtocolLineTerminator = #10;
  TyDesignerProfileKeyPrefix = 'm19profile/v1';

type
  TTyDesignerVerb = (dsvUnknown, dsvOpen, dsvFrame, dsvScene, dsvCatalog,
    dsvInspect, dsvVerbs, dsvChange, dsvPress, dsvCopy, dsvRaise, dsvNotice);

  TTyDesignerOutcome = (dvoUnknown, dvoOk, dvoStale, dvoProtocolError,
    dvoBusy, dvoRefused);

  TTyDesignerRequest = record
    Verb: TTyDesignerVerb;
    Correlation: Int64;
    SessionId: string;
    SessionGeneration: Int64;
    LfmDocumentVersion: Int64;
    DesignRevision: Int64;
    Path: string;
    Components: string;
    Operation: string;
    Name: string;
    Value: string;
    ParentName: string;
    ClassText: string;
    Left: Integer;
    Top: Integer;
    Width: Integer;
    Height: Integer;
    Payload: string;
    UnitText: string;
    Folders: string;
    function Encode: string;
  end;

  TTyDesignerResponse = record
    Outcome: TTyDesignerOutcome;
    Verb: TTyDesignerVerb;
    Correlation: Int64;
    SessionId: string;
    SessionGeneration: Int64;
    LfmDocumentVersion: Int64;
    DesignRevision: Int64;
    Reason: string;
    MissingClass: string;
    Payload: string;
    function Encode: string;
  end;

function DesignerVerbName(AVerb: TTyDesignerVerb): string;
function DesignerVerbFromName(const AName: string): TTyDesignerVerb;
function DesignerOutcomeName(AOutcome: TTyDesignerOutcome): string;
function DesignerOutcomeFromName(const AName: string): TTyDesignerOutcome;
function DecodeDesignerRequest(const ALine: string;
  out ARequest: TTyDesignerRequest; out AReason: string): Boolean;
function DecodeDesignerResponse(const ALine: string;
  out AResponse: TTyDesignerResponse; out AReason: string): Boolean;
function DesignerRequestIsStale(const ARequest: TTyDesignerRequest;
  const ASessionId: string; ASessionGeneration, ALfmVersion,
  ADesignRevision: Int64; out AReason: string): Boolean;
function DesignerProfileKeyIsValid(const AKey: string): Boolean;

implementation

uses
  fpjson, jsonparser, jsonscanner;

const
  DesignerVerbNames: array[TTyDesignerVerb] of string =
    ('unknown', 'open', 'frame', 'scene', 'catalog', 'inspect', 'verbs',
    'change', 'press', 'copy', 'raise', 'notice');
  DesignerOutcomeNames: array[TTyDesignerOutcome] of string =
    ('unknown', 'ok', 'stale', 'protocol-error', 'busy', 'refused');

function DesignerVerbName(AVerb: TTyDesignerVerb): string;
begin
  Result := DesignerVerbNames[AVerb];
end;

function DesignerVerbFromName(const AName: string): TTyDesignerVerb;
begin
  for Result := Low(TTyDesignerVerb) to High(TTyDesignerVerb) do
    if DesignerVerbNames[Result] = AName then
      Exit;
  Result := dsvUnknown;
end;

function DesignerOutcomeName(AOutcome: TTyDesignerOutcome): string;
begin
  Result := DesignerOutcomeNames[AOutcome];
end;

function DesignerOutcomeFromName(const AName: string): TTyDesignerOutcome;
begin
  for Result := Low(TTyDesignerOutcome) to High(TTyDesignerOutcome) do
    if DesignerOutcomeNames[Result] = AName then
      Exit;
  Result := dvoProtocolError;
end;

procedure AddText(ADocument: TJSONObject; const AKey, AValue: string);
begin
  if AValue <> '' then
    ADocument.Add(AKey, AValue);
end;

procedure AddNumber(ADocument: TJSONObject; const AKey: string;
  AValue: Integer);
begin
  if AValue <> 0 then
    ADocument.Add(AKey, AValue);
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
    AddText(Document, 'path', Path);
    AddText(Document, 'components', Components);
    AddText(Document, 'operation', Operation);
    AddText(Document, 'name', Name);
    AddText(Document, 'value', Value);
    AddText(Document, 'parent', ParentName);
    AddText(Document, 'class', ClassText);
    AddNumber(Document, 'left', Left);
    AddNumber(Document, 'top', Top);
    AddNumber(Document, 'width', Width);
    AddNumber(Document, 'height', Height);
    AddText(Document, 'payload', Payload);
    AddText(Document, 'unit', UnitText);
    AddText(Document, 'folders', Folders);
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
    Document.Add('kind', DesignerVerbName(Verb));
    Document.Add('id', Correlation);
    Document.Add('session', SessionId);
    Document.Add('generation', SessionGeneration);
    Document.Add('lfmversion', LfmDocumentVersion);
    Document.Add('design', DesignRevision);
    AddText(Document, 'reason', Reason);
    AddText(Document, 'missing', MissingClass);
    AddText(Document, 'payload', Payload);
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
        Exit;
      end;
    end;
  finally
    Parser.Free;
  end;
  if not (Parsed is TJSONObject) then
  begin
    AReason := 'the line is not a JSON object';
    Parsed.Free;
    Exit;
  end;
  ADocument := TJSONObject(Parsed);
  Result := True;
end;

function DecodeDesignerRequest(const ALine: string;
  out ARequest: TTyDesignerRequest; out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  ARequest := Default(TTyDesignerRequest);
  Result := ParseDesignerObject(ALine, Document, AReason);
  if not Result then
    Exit;
  try
    try
      ARequest.Verb := DesignerVerbFromName(Document.Get('kind', ''));
      ARequest.Correlation := Document.Get('id', Int64(0));
      ARequest.SessionId := Document.Get('session', '');
      ARequest.SessionGeneration := Document.Get('generation', Int64(0));
      ARequest.LfmDocumentVersion := Document.Get('lfmversion', Int64(0));
      ARequest.DesignRevision := Document.Get('design', Int64(0));
      ARequest.Path := Document.Get('path', '');
      ARequest.Components := Document.Get('components', '');
      ARequest.Operation := Document.Get('operation', '');
      ARequest.Name := Document.Get('name', '');
      ARequest.Value := Document.Get('value', '');
      ARequest.ParentName := Document.Get('parent', '');
      ARequest.ClassText := Document.Get('class', '');
      ARequest.Left := Document.Get('left', 0);
      ARequest.Top := Document.Get('top', 0);
      ARequest.Width := Document.Get('width', 0);
      ARequest.Height := Document.Get('height', 0);
      ARequest.Payload := Document.Get('payload', '');
      ARequest.UnitText := Document.Get('unit', '');
      ARequest.Folders := Document.Get('folders', '');
    except
      on E: Exception do
      begin
        AReason := 'the request is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Document.Free;
  end;
end;

function DecodeDesignerResponse(const ALine: string;
  out AResponse: TTyDesignerResponse; out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  AResponse := Default(TTyDesignerResponse);
  Result := ParseDesignerObject(ALine, Document, AReason);
  if not Result then
    Exit;
  try
    try
      AResponse.Outcome := DesignerOutcomeFromName(
        Document.Get('outcome', ''));
      AResponse.Verb := DesignerVerbFromName(Document.Get('kind', ''));
      AResponse.Correlation := Document.Get('id', Int64(0));
      AResponse.SessionId := Document.Get('session', '');
      AResponse.SessionGeneration := Document.Get('generation', Int64(0));
      AResponse.LfmDocumentVersion := Document.Get('lfmversion', Int64(0));
      AResponse.DesignRevision := Document.Get('design', Int64(0));
      AResponse.Reason := Document.Get('reason', '');
      AResponse.MissingClass := Document.Get('missing', '');
      AResponse.Payload := Document.Get('payload', '');
    except
      on E: Exception do
      begin
        AReason := 'the answer is malformed: ' + E.Message;
        Result := False;
      end;
    end;
  finally
    Document.Free;
  end;
end;

function DesignerRequestIsStale(const ARequest: TTyDesignerRequest;
  const ASessionId: string; ASessionGeneration, ALfmVersion,
  ADesignRevision: Int64; out AReason: string): Boolean;

  function Behind(const AWhat: string; AGiven, ACurrent: Int64): Boolean;
  begin
    Result := AGiven < ACurrent;
    if Result then
      AReason := 'stale ' + AWhat + ' ' + IntToStr(AGiven) + ' is behind ' +
        IntToStr(ACurrent) + ' and was refused.';
  end;

begin
  AReason := '';
  if ARequest.SessionId <> ASessionId then
  begin
    AReason := 'stale SessionId "' + ARequest.SessionId +
      '" does not match "' + ASessionId + '" and was refused.';
    Exit(True);
  end;
  Result := Behind('SessionGeneration', ARequest.SessionGeneration,
    ASessionGeneration) or
    Behind('LfmDocumentVersion', ARequest.LfmDocumentVersion, ALfmVersion) or
    Behind('DesignRevision', ARequest.DesignRevision, ADesignRevision);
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

end.
