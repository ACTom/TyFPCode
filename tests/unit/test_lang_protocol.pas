unit test_lang_protocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.protocol;

type
  TLangProtocolTests = class(TTestCase)
  published
    procedure LangDirectoryLinksIntoTheSuite;
    procedure RequestRoundTripsThroughText;
    procedure ResponseCarriesItsCorrelationId;
    procedure ResponseCarriesTheDocumentVersionItUsed;
    procedure OutcomeDistinguishesEmptyFromUnknown;
    procedure AMalformedLineDecodesToAProtocolError;
    procedure ATruncatedLineDecodesToAProtocolError;
    procedure TextWithNewlinesSurvivesEncoding;
    procedure TextWithNonAsciiSurvivesEncoding;
    procedure AnEncodedLineNeverContainsARawNewline;
    procedure ItemsRoundTripWithTheirPositions;
    procedure ItemSpansRoundTripWithTheirLengths;
    procedure RenameKindRoundTripsWithItsNewName;
    procedure AnUnknownKindNameDecodesToUnknownNotAnError;
  end;

implementation

procedure TLangProtocolTests.LangDirectoryLinksIntoTheSuite;
begin
  AssertEquals('The protocol names itself', 'tyfpcode-lang', ProtocolName);
  AssertEquals('The protocol carries a version', 1, ProtocolVersion);
end;

procedure TLangProtocolTests.RequestRoundTripsThroughText;
var
  Decoded, Request: TTyLangRequest;
  Reason: string;
begin
  FillChar(Request, SizeOf(Request), 0);
  Request.Kind := lrkCompletion;
  Request.Correlation := 4242;
  Request.Path := 'D:\work\demo\unit1.pas';
  Request.DocumentVersion := 17;
  Request.Line := 12;
  Request.Column := 5;
  Request.Prefix := 'Wan';

  AssertTrue('an encoded request decodes',
    DecodeRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the kind survives', Ord(lrkCompletion), Ord(Decoded.Kind));
  AssertEquals('the correlation survives', 4242, Decoded.Correlation);
  AssertEquals('the path survives', Request.Path, Decoded.Path);
  AssertEquals('the version survives', 17, Decoded.DocumentVersion);
  AssertEquals('the line survives', 12, Decoded.Line);
  AssertEquals('the column survives', 5, Decoded.Column);
  AssertEquals('the prefix survives', 'Wan', Decoded.Prefix);
end;

procedure TLangProtocolTests.ResponseCarriesItsCorrelationId;
var
  Decoded, Response: TTyLangResponse;
  Reason: string;
begin
  FillChar(Response, SizeOf(Response), 0);
  Response.Outcome := loOk;
  Response.Correlation := 99;
  AssertTrue('an encoded response decodes',
    DecodeResponse(Response.Encode, Decoded, Reason));
  AssertEquals('the correlation survives', 99, Decoded.Correlation);
end;

procedure TLangProtocolTests.ResponseCarriesTheDocumentVersionItUsed;
var
  Decoded, Response: TTyLangResponse;
  Reason: string;
begin
  FillChar(Response, SizeOf(Response), 0);
  Response.Outcome := loOk;
  Response.DocumentVersion := 23;
  AssertTrue('an encoded response decodes',
    DecodeResponse(Response.Encode, Decoded, Reason));
  AssertEquals('the version it answered for survives', 23,
    Decoded.DocumentVersion);
end;

procedure TLangProtocolTests.OutcomeDistinguishesEmptyFromUnknown;
var
  DecodedEmpty, DecodedUnknown: TTyLangResponse;
  Empty, Unknown: TTyLangResponse;
  Reason: string;
begin
  FillChar(Empty, SizeOf(Empty), 0);
  Empty.Outcome := loEmpty;
  FillChar(Unknown, SizeOf(Unknown), 0);
  Unknown.Outcome := loUnknown;
  Unknown.Reason := 'no analysis context';

  AssertTrue('an empty response decodes',
    DecodeResponse(Empty.Encode, DecodedEmpty, Reason));
  AssertTrue('an unknown response decodes',
    DecodeResponse(Unknown.Encode, DecodedUnknown, Reason));

  AssertEquals('empty stays empty', Ord(loEmpty), Ord(DecodedEmpty.Outcome));
  AssertEquals('unknown stays unknown', Ord(loUnknown),
    Ord(DecodedUnknown.Outcome));
  AssertTrue('they are not the same answer',
    DecodedEmpty.Outcome <> DecodedUnknown.Outcome);
  AssertEquals('unknown carries its reason', 'no analysis context',
    DecodedUnknown.Reason);
  AssertEquals('empty carries no reason', '', DecodedEmpty.Reason);
end;

procedure TLangProtocolTests.AMalformedLineDecodesToAProtocolError;
var
  Request: TTyLangRequest;
  Reason: string;
begin
  AssertFalse('a line that is not JSON does not decode',
    DecodeRequest('this is not json', Request, Reason));
  AssertTrue('and the reason says why', Reason <> '');
  AssertEquals('an unparsed request stays unknown', Ord(lrkUnknown),
    Ord(Request.Kind));
end;

procedure TLangProtocolTests.ATruncatedLineDecodesToAProtocolError;
var
  Request: TTyLangRequest;
  Reason: string;
begin
  AssertFalse('a truncated object does not decode',
    DecodeRequest('{"kind":"completion","id":1,"pa', Request, Reason));
  AssertTrue('and the reason says why', Reason <> '');
end;

procedure TLangProtocolTests.TextWithNewlinesSurvivesEncoding;
var
  Decoded, Request: TTyLangRequest;
  Reason: string;
  Source: string;
begin
  Source := 'unit demo;' + #13#10 + 'interface' + #13#10 + 'implementation' +
    #10 + 'end.' + #13#10;
  FillChar(Request, SizeOf(Request), 0);
  Request.Kind := lrkOpen;
  Request.Text := Source;

  AssertTrue('a request carrying source decodes',
    DecodeRequest(Request.Encode, Decoded, Reason));
  AssertEquals('every byte of the source survives', Source, Decoded.Text);
end;

procedure TLangProtocolTests.TextWithNonAsciiSurvivesEncoding;
var
  Decoded, Request: TTyLangRequest;
  Reason: string;
  Source: string;
begin
  Source := 'unit demo;' + #13#10 + '// ' + #$E7#$BC#$96#$E8#$AF#$91 +
    ' and caf' + #$C3#$A9 + #13#10;
  FillChar(Request, SizeOf(Request), 0);
  Request.Kind := lrkOpen;
  Request.Text := Source;

  AssertTrue('a request carrying non-ASCII decodes',
    DecodeRequest(Request.Encode, Decoded, Reason));
  AssertEquals('every byte survives', Source, Decoded.Text);
end;

procedure TLangProtocolTests.AnEncodedLineNeverContainsARawNewline;
var
  Request: TTyLangRequest;
  Encoded: string;
begin
  FillChar(Request, SizeOf(Request), 0);
  Request.Kind := lrkOpen;
  Request.Text := 'line one' + #13#10 + 'line two' + #10 + 'line three';
  Encoded := Request.Encode;
  AssertEquals('the framing byte never appears raw', 0, Pos(#10, Encoded));
  AssertEquals('nor does a raw carriage return', 0, Pos(#13, Encoded));
end;

procedure TLangProtocolTests.ItemsRoundTripWithTheirPositions;
var
  Decoded, Response: TTyLangResponse;
  Reason: string;
begin
  FillChar(Response, SizeOf(Response), 0);
  Response.Outcome := loOk;
  Response.AddItem('Wanted', 'function', 'D:\work\a.pas', 10, 14, 0);
  Response.AddItem('PlainWanted', 'function', 'D:\work\b.pas', 22, 3, 1);

  AssertTrue('a response with items decodes',
    DecodeResponse(Response.Encode, Decoded, Reason));
  AssertEquals('both items survive', 2, Length(Decoded.Items));
  AssertEquals('the first name survives', 'Wanted', Decoded.Items[0].Text);
  AssertEquals('its line survives', 10, Decoded.Items[0].Line);
  AssertEquals('its column survives', 14, Decoded.Items[0].Column);
  AssertEquals('the second path survives', 'D:\work\b.pas',
    Decoded.Items[1].Path);
  AssertEquals('its depth survives', 1, Decoded.Items[1].Depth);
end;

procedure TLangProtocolTests.ItemSpansRoundTripWithTheirLengths;
var
  Decoded, Response: TTyLangResponse;
  Reason: string;
begin
  FillChar(Response, SizeOf(Response), 0);
  Response.Outcome := loOk;
  Response.AddItem('Wanted', 'function', 'D:\work\a.pas', 10, 14, 0);
  Response.Items[0].Length := 6;
  Response.AddItem('Other', 'variable', 'D:\work\b.pas', 22, 3, 0);
  Response.Items[1].Length := 5;

  AssertTrue('a response with spans decodes',
    DecodeResponse(Response.Encode, Decoded, Reason));
  AssertEquals('both items survive', 2, Length(Decoded.Items));
  AssertEquals('the first span length survives', 6,
    Decoded.Items[0].Length);
  AssertEquals('the second span length survives', 5,
    Decoded.Items[1].Length);
end;

procedure TLangProtocolTests.RenameKindRoundTripsWithItsNewName;
var
  Decoded, Request: TTyLangRequest;
  Reason: string;
begin
  FillChar(Request, SizeOf(Request), 0);
  Request.Kind := lrkRename;
  Request.Correlation := 77;
  Request.Path := 'D:\work\demo\unit1.pas';
  Request.DocumentVersion := 4;
  Request.Line := 9;
  Request.Column := 11;
  Request.NewName := 'Renamed';

  AssertTrue('a rename request decodes',
    DecodeRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the rename kind survives', Ord(lrkRename),
    Ord(Decoded.Kind));
  AssertEquals('the new name survives', 'Renamed', Decoded.NewName);
  AssertEquals('the caret line survives', 9, Decoded.Line);
  AssertEquals('the caret column survives', 11, Decoded.Column);
end;

procedure TLangProtocolTests.AnUnknownKindNameDecodesToUnknownNotAnError;
var
  Request: TTyLangRequest;
  Reason: string;
begin
  AssertTrue('a well-formed line with an unknown kind still decodes',
    DecodeRequest('{"kind":"telepathy","id":7}', Request, Reason));
  AssertEquals('the kind is unknown', Ord(lrkUnknown), Ord(Request.Kind));
  AssertEquals('the correlation is still usable', 7, Request.Correlation);
end;

initialization
  RegisterTest(TLangProtocolTests);

end.
