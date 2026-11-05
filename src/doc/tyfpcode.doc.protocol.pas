unit tyfpcode.doc.protocol;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils, tyfpcode.doc.sources;

const
  DocProtocolName = 'tyfpcode-doc';
  DocProtocolVersion = 1;
  DocProtocolLineTerminator = #10;

type
  TTyDocRequestKind = (drkUnknown, drkIndex, drkLookup, drkSearch,
    drkShutdown);

  TTyDocOutcome = (doOk, doEmpty, doUnknown, doSourceUnavailable,
    doProtocolError);

  TTyDocRequest = record
    Kind: TTyDocRequestKind;
    Correlation: Int64;
    SourceId: string;
    SymbolName: string;
    Query: string;
    WantedVersion: string;
    Generation: Int64;
    Tier: string;
    Format: string;
    Origin: string;
    Version: string;
    Content: string;
    function Encode: string;
  end;

  TTyDocItem = record
    Text: string;
    Detail: string;
    Path: string;
    Line: Integer;
    Column: Integer;
    Depth: Integer;
    Length: Integer;
  end;

  TTyDocItems = array of TTyDocItem;

  TTyDocResponse = record
    Outcome: TTyDocOutcome;
    Correlation: Int64;
    Generation: Int64;
    Reason: string;
    ContentHash: string;
    MismatchWarning: string;
    Truncated: Boolean;
    SearchedCount: Integer;
    Items: TTyDocItems;
    function Encode: string;
    procedure AddItem(const AText, ADetail, APath: string;
      ALine, AColumn, ADepth: Integer);
  end;

function DocRequestKindName(AKind: TTyDocRequestKind): string;
function DocRequestKindFromName(const AName: string): TTyDocRequestKind;
function DocOutcomeName(AOutcome: TTyDocOutcome): string;
function DocOutcomeFromName(const AName: string): TTyDocOutcome;
function DecodeDocRequest(const ALine: string; out ARequest: TTyDocRequest;
  out AReason: string): Boolean;
function DecodeDocResponse(const ALine: string;
  out AResponse: TTyDocResponse; out AReason: string): Boolean;
function ValidateDocRequest(const ARequest: TTyDocRequest;
  out AReason: string): Boolean;

implementation

uses
  fpjson, jsonparser, jsonscanner;

const
  DocRequestKindNames: array[TTyDocRequestKind] of string =
    ('unknown', 'index', 'lookup', 'search', 'shutdown');
  DocOutcomeNames: array[TTyDocOutcome] of string =
    ('ok', 'empty', 'unknown', 'source-unavailable', 'protocol-error');

function DocRequestKindName(AKind: TTyDocRequestKind): string;
begin
  Result := DocRequestKindNames[AKind];
end;

function DocRequestKindFromName(const AName: string): TTyDocRequestKind;
var
  Kind: TTyDocRequestKind;
begin
  for Kind := Low(TTyDocRequestKind) to High(TTyDocRequestKind) do
    if DocRequestKindNames[Kind] = AName then
      Exit(Kind);
  Result := drkUnknown;
end;

function DocOutcomeName(AOutcome: TTyDocOutcome): string;
begin
  Result := DocOutcomeNames[AOutcome];
end;

function DocOutcomeFromName(const AName: string): TTyDocOutcome;
var
  Outcome: TTyDocOutcome;
begin
  for Outcome := Low(TTyDocOutcome) to High(TTyDocOutcome) do
    if DocOutcomeNames[Outcome] = AName then
      Exit(Outcome);
  Result := doProtocolError;
end;

function TTyDocRequest.Encode: string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', DocRequestKindName(Kind));
    Document.Add('id', Correlation);
    Document.Add('source', SourceId);
    Document.Add('symbol', SymbolName);
    Document.Add('query', Query);
    Document.Add('wantversion', WantedVersion);
    Document.Add('generation', Generation);
    Document.Add('tier', Tier);
    Document.Add('format', Format);
    Document.Add('origin', Origin);
    Document.Add('version', Version);
    Document.Add('content', Content);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

procedure TTyDocResponse.AddItem(const AText, ADetail, APath: string;
  ALine, AColumn, ADepth: Integer);
begin
  SetLength(Items, Length(Items) + 1);
  Items[High(Items)].Text := AText;
  Items[High(Items)].Detail := ADetail;
  Items[High(Items)].Path := APath;
  Items[High(Items)].Line := ALine;
  Items[High(Items)].Column := AColumn;
  Items[High(Items)].Depth := ADepth;
end;

function TTyDocResponse.Encode: string;
var
  Document: TJSONObject;
  Entry: TJSONObject;
  List: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('outcome', DocOutcomeName(Outcome));
    Document.Add('id', Correlation);
    Document.Add('generation', Generation);
    Document.Add('reason', Reason);
    Document.Add('hash', ContentHash);
    Document.Add('warning', MismatchWarning);
    Document.Add('truncated', Truncated);
    Document.Add('searched', SearchedCount);
    List := TJSONArray.Create;
    for Index := 0 to High(Items) do
    begin
      Entry := TJSONObject.Create;
      Entry.Add('text', Items[Index].Text);
      Entry.Add('detail', Items[Index].Detail);
      Entry.Add('path', Items[Index].Path);
      Entry.Add('line', Items[Index].Line);
      Entry.Add('column', Items[Index].Column);
      Entry.Add('depth', Items[Index].Depth);
      Entry.Add('length', Items[Index].Length);
      List.Add(Entry);
    end;
    Document.Add('items', List);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function ParseDocObject(const ALine: string; out ADocument: TJSONObject;
  out AReason: string): Boolean;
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

function DecodeDocRequest(const ALine: string; out ARequest: TTyDocRequest;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  ARequest := Default(TTyDocRequest);
  ARequest.Kind := drkUnknown;
  if not ParseDocObject(ALine, Document, AReason) then
    Exit(False);
  try
    ARequest.Kind := DocRequestKindFromName(Document.Get('kind',
      'unknown'));
    ARequest.Correlation := Document.Get('id', Int64(0));
    ARequest.SourceId := Document.Get('source', '');
    ARequest.SymbolName := Document.Get('symbol', '');
    ARequest.Query := Document.Get('query', '');
    ARequest.WantedVersion := Document.Get('wantversion', '');
    ARequest.Generation := Document.Get('generation', Int64(0));
    ARequest.Tier := Document.Get('tier', '');
    ARequest.Format := Document.Get('format', '');
    ARequest.Origin := Document.Get('origin', '');
    ARequest.Version := Document.Get('version', '');
    ARequest.Content := Document.Get('content', '');
  finally
    Document.Free;
  end;
  Result := True;
end;

function DecodeDocResponse(const ALine: string;
  out AResponse: TTyDocResponse; out AReason: string): Boolean;
var
  Document: TJSONObject;
  Entry: TJSONObject;
  List: TJSONArray;
  Index: Integer;
begin
  AResponse := Default(TTyDocResponse);
  AResponse.Outcome := doProtocolError;
  if not ParseDocObject(ALine, Document, AReason) then
    Exit(False);
  try
    AResponse.Outcome := DocOutcomeFromName(Document.Get('outcome',
      'protocol-error'));
    AResponse.Correlation := Document.Get('id', Int64(0));
    AResponse.Generation := Document.Get('generation', Int64(0));
    AResponse.Reason := Document.Get('reason', '');
    AResponse.ContentHash := Document.Get('hash', '');
    AResponse.MismatchWarning := Document.Get('warning', '');
    AResponse.Truncated := Document.Get('truncated', False);
    AResponse.SearchedCount := Document.Get('searched', 0);
    List := Document.Get('items', TJSONArray(nil));
    if Assigned(List) then
      for Index := 0 to List.Count - 1 do
        if List.Items[Index] is TJSONObject then
        begin
          Entry := TJSONObject(List.Items[Index]);
          AResponse.AddItem(Entry.Get('text', ''), Entry.Get('detail', ''),
            Entry.Get('path', ''), Entry.Get('line', 0),
            Entry.Get('column', 0), Entry.Get('depth', 0));
          AResponse.Items[High(AResponse.Items)].Length :=
            Entry.Get('length', 0);
        end;
  finally
    Document.Free;
  end;
  Result := True;
end;

function ValidateDocRequest(const ARequest: TTyDocRequest;
  out AReason: string): Boolean;
begin
  AReason := '';
  if ARequest.Kind = drkUnknown then
  begin
    AReason := 'the worker does not understand that request kind';
    Exit(False);
  end;
  if (ARequest.Kind = drkIndex) and not TierIsKnown(ARequest.Tier) then
  begin
    AReason := 'unknown documentation tier "' + ARequest.Tier + '"';
    Exit(False);
  end;
  if (ARequest.Kind = drkIndex) and not FormatIsKnown(ARequest.Format) then
  begin
    AReason := 'unknown documentation format "' + ARequest.Format + '"';
    Exit(False);
  end;
  Result := True;
end;

end.
