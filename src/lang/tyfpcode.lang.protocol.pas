unit tyfpcode.lang.protocol;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

const
  ProtocolName = 'tyfpcode-lang';
  ProtocolVersion = 1;
  ProtocolLineTerminator = #10;
  OtherUsesSection = 'other';

type
  TTyLangRequestKind = (lrkUnknown, lrkOpen, lrkChange, lrkClose,
    lrkCompletion, lrkDefinition, lrkOutline, lrkDiagnostics, lrkReferences,
    lrkRename, lrkShutdown, lrkSignature, lrkHover, lrkCompleteCode,
    lrkJump, lrkUnits, lrkAddUnit);

  TTyLangOutcome = (loOk, loEmpty, loUnknown, loContextIncomplete,
    loProtocolError);

  TTyLangRequest = record
    Kind: TTyLangRequestKind;
    Correlation: Int64;
    Path: string;
    DocumentVersion: Int64;
    Line: Integer;
    Column: Integer;
    Prefix: string;
    Text: string;
    Scope: string;
    NewName: string;
    function Encode: string;
  end;

  TTyLangItem = record
    Text: string;
    Detail: string;
    Path: string;
    Line: Integer;
    Column: Integer;
    Depth: Integer;
    Length: Integer;
    Declaration: string;
    Origin: string;
    Fit: Integer;
    TakesParameters: Boolean;
  end;

  TTyLangItems = array of TTyLangItem;

  TTyLangResponse = record
    Outcome: TTyLangOutcome;
    Correlation: Int64;
    DocumentVersion: Int64;
    Reason: string;
    Truncated: Boolean;
    SearchedCount: Integer;
    Items: TTyLangItems;
    function Encode: string;
    procedure AddItem(const AText, ADetail, APath: string;
      ALine, AColumn, ADepth: Integer);
  end;

function RequestKindName(AKind: TTyLangRequestKind): string;
function RequestKindFromName(const AName: string): TTyLangRequestKind;
function OutcomeName(AOutcome: TTyLangOutcome): string;
function OutcomeFromName(const AName: string): TTyLangOutcome;
function DecodeRequest(const ALine: string; out ARequest: TTyLangRequest;
  out AReason: string): Boolean;
function DecodeResponse(const ALine: string; out AResponse: TTyLangResponse;
  out AReason: string): Boolean;

implementation

uses
  fpjson, jsonparser, jsonscanner;

const
  RequestKindNames: array[TTyLangRequestKind] of string =
    ('unknown', 'open', 'change', 'close', 'completion', 'definition',
     'outline', 'diagnostics', 'references', 'rename', 'shutdown',
     'signature', 'hover', 'complete-code', 'jump', 'units', 'add-unit');
  OutcomeNames: array[TTyLangOutcome] of string =
    ('ok', 'empty', 'unknown', 'context-incomplete', 'protocol-error');

function RequestKindName(AKind: TTyLangRequestKind): string;
begin
  Result := RequestKindNames[AKind];
end;

function RequestKindFromName(const AName: string): TTyLangRequestKind;
var
  Kind: TTyLangRequestKind;
begin
  for Kind := Low(TTyLangRequestKind) to High(TTyLangRequestKind) do
    if RequestKindNames[Kind] = AName then
      Exit(Kind);
  Result := lrkUnknown;
end;

function OutcomeName(AOutcome: TTyLangOutcome): string;
begin
  Result := OutcomeNames[AOutcome];
end;

function OutcomeFromName(const AName: string): TTyLangOutcome;
var
  Outcome: TTyLangOutcome;
begin
  for Outcome := Low(TTyLangOutcome) to High(TTyLangOutcome) do
    if OutcomeNames[Outcome] = AName then
      Exit(Outcome);
  Result := loProtocolError;
end;

function TTyLangRequest.Encode: string;
var
  Document: TJSONObject;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('kind', RequestKindName(Kind));
    Document.Add('id', Correlation);
    Document.Add('path', Path);
    Document.Add('version', DocumentVersion);
    Document.Add('line', Line);
    Document.Add('column', Column);
    Document.Add('prefix', Prefix);
    Document.Add('text', Text);
    Document.Add('scope', Scope);
    Document.Add('newname', NewName);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

procedure TTyLangResponse.AddItem(const AText, ADetail, APath: string;
  ALine, AColumn, ADepth: Integer);
begin
  SetLength(Items, Length(Items) + 1);
  Items[High(Items)] := Default(TTyLangItem);
  Items[High(Items)].Text := AText;
  Items[High(Items)].Detail := ADetail;
  Items[High(Items)].Path := APath;
  Items[High(Items)].Line := ALine;
  Items[High(Items)].Column := AColumn;
  Items[High(Items)].Depth := ADepth;
end;

function TTyLangResponse.Encode: string;
var
  Document: TJSONObject;
  Entry: TJSONObject;
  List: TJSONArray;
  Index: Integer;
begin
  Document := TJSONObject.Create;
  try
    Document.Add('outcome', OutcomeName(Outcome));
    Document.Add('id', Correlation);
    Document.Add('version', DocumentVersion);
    Document.Add('reason', Reason);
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
      if Items[Index].Declaration <> '' then
        Entry.Add('declaration', Items[Index].Declaration);
      if Items[Index].Origin <> '' then
        Entry.Add('origin', Items[Index].Origin);
      if Items[Index].Fit <> 0 then
        Entry.Add('fit', Items[Index].Fit);
      if Items[Index].TakesParameters then
        Entry.Add('parameters', True);
      List.Add(Entry);
    end;
    Document.Add('items', List);
    Result := Document.AsJSON;
  finally
    Document.Free;
  end;
end;

function ParseObject(const ALine: string; out ADocument: TJSONObject;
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

function DecodeRequest(const ALine: string; out ARequest: TTyLangRequest;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
begin
  FillChar(ARequest, SizeOf(ARequest), 0);
  ARequest.Path := '';
  ARequest.Prefix := '';
  ARequest.Text := '';
  ARequest.Scope := '';
  ARequest.NewName := '';
  ARequest.Kind := lrkUnknown;
  if not ParseObject(ALine, Document, AReason) then
    Exit(False);
  try
    ARequest.Kind := RequestKindFromName(Document.Get('kind', 'unknown'));
    ARequest.Correlation := Document.Get('id', Int64(0));
    ARequest.Path := Document.Get('path', '');
    ARequest.DocumentVersion := Document.Get('version', Int64(0));
    ARequest.Line := Document.Get('line', 0);
    ARequest.Column := Document.Get('column', 0);
    ARequest.Prefix := Document.Get('prefix', '');
    ARequest.Text := Document.Get('text', '');
    ARequest.Scope := Document.Get('scope', '');
    ARequest.NewName := Document.Get('newname', '');
  finally
    Document.Free;
  end;
  Result := True;
end;

function DecodeResponse(const ALine: string; out AResponse: TTyLangResponse;
  out AReason: string): Boolean;
var
  Document: TJSONObject;
  Entry: TJSONObject;
  List: TJSONArray;
  Index: Integer;
begin
  FillChar(AResponse, SizeOf(AResponse), 0);
  AResponse.Reason := '';
  AResponse.Items := nil;
  AResponse.Outcome := loProtocolError;
  if not ParseObject(ALine, Document, AReason) then
    Exit(False);
  try
    AResponse.Outcome := OutcomeFromName(Document.Get('outcome',
      'protocol-error'));
    AResponse.Correlation := Document.Get('id', Int64(0));
    AResponse.DocumentVersion := Document.Get('version', Int64(0));
    AResponse.Reason := Document.Get('reason', '');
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
          with AResponse.Items[High(AResponse.Items)] do
          begin
            Length := Entry.Get('length', 0);
            Declaration := Entry.Get('declaration', '');
            Origin := Entry.Get('origin', '');
            Fit := Entry.Get('fit', 0);
            TakesParameters := Entry.Get('parameters', False);
          end;
        end;
  finally
    Document.Free;
  end;
  Result := True;
end;

end.
