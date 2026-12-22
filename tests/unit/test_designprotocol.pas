unit test_designprotocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.protocol;

type
  TDesignerProtocolTests = class(TTestCase)
  private
    function Sample: TTyDesignerRequest;
  published
    procedure EveryVerbAndOutcomeHasANameOfItsOwn;
    procedure ARequestComesBackAsItWas;
    procedure AResponseComesBackAsItWas;
    procedure TextKeepsItsLineEndsAndLetters;
    procedure ALineNeverHoldsARawLineEnd;
    procedure WhatIsLeftOutIsNotWritten;
    procedure ABrokenLineSaysWhy;
    procedure AnUnknownVerbIsNoError;
    procedure AStaleRequestSaysWhatIsBehind;
    procedure AFreshRequestIsNeverRefused;
    procedure AProfileKeyNamesItsPartsInOrder;
  end;

implementation

const
  ProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|' +
    'fpc=3.2.2|lazarus=4.4|pkgs=tycontrols@0e2f47580|opts=-O1';

function TDesignerProtocolTests.Sample: TTyDesignerRequest;
begin
  Result := Default(TTyDesignerRequest);
  Result.Verb := dsvChange;
  Result.Correlation := 4242;
  Result.SessionId := 'session-1';
  Result.SessionGeneration := 3;
  Result.LfmDocumentVersion := 7;
  Result.DesignRevision := 11;
  Result.Path := 'D:\work\demo\unit1.lfm';
  Result.Components := 'Button1,Edit1';
  Result.Operation := 'set';
  Result.Name := 'Font.Size';
  Result.Value := '14';
  Result.ParentName := 'Panel1';
  Result.ClassText := 'TButton';
  Result.Left := -8;
  Result.Top := 16;
  Result.Width := 75;
  Result.Height := 25;
  Result.Payload := 'object Form1: TForm1'#13#10'end'#13#10;
  Result.UnitText := 'unit unit1;';
  Result.Folders := 'C:\a\,C:\b\';
end;

procedure TDesignerProtocolTests.EveryVerbAndOutcomeHasANameOfItsOwn;
var
  Outcome: TTyDesignerOutcome;
  Verb: TTyDesignerVerb;
begin
  for Verb := Low(TTyDesignerVerb) to High(TTyDesignerVerb) do
    AssertTrue(DesignerVerbName(Verb) + ' is found by its name',
      DesignerVerbFromName(DesignerVerbName(Verb)) = Verb);
  for Outcome := Low(TTyDesignerOutcome) to High(TTyDesignerOutcome) do
    AssertTrue(DesignerOutcomeName(Outcome) + ' is found by its name',
      DesignerOutcomeFromName(DesignerOutcomeName(Outcome)) = Outcome);
end;

procedure TDesignerProtocolTests.ARequestComesBackAsItWas;
var
  Back: TTyDesignerRequest;
  Reason: string;
begin
  AssertTrue('the line is read', DecodeDesignerRequest(Sample.Encode, Back,
    Reason));
  AssertTrue('its verb', Back.Verb = dsvChange);
  AssertEquals('its number', Int64(4242), Back.Correlation);
  AssertEquals('its session', 'session-1', Back.SessionId);
  AssertEquals('its generation', Int64(3), Back.SessionGeneration);
  AssertEquals('its document version', Int64(7), Back.LfmDocumentVersion);
  AssertEquals('its design', Int64(11), Back.DesignRevision);
  AssertEquals('its path', 'D:\work\demo\unit1.lfm', Back.Path);
  AssertEquals('its components', 'Button1,Edit1', Back.Components);
  AssertEquals('its operation', 'set', Back.Operation);
  AssertEquals('its property', 'Font.Size', Back.Name);
  AssertEquals('its value', '14', Back.Value);
  AssertEquals('its parent', 'Panel1', Back.ParentName);
  AssertEquals('its class', 'TButton', Back.ClassText);
  AssertEquals('its place', '-8,16,75,25', Format('%d,%d,%d,%d',
    [Back.Left, Back.Top, Back.Width, Back.Height]));
  AssertEquals('its text', Sample.Payload, Back.Payload);
  AssertEquals('its unit', 'unit unit1;', Back.UnitText);
  AssertEquals('its folders', 'C:\a\,C:\b\', Back.Folders);
end;

procedure TDesignerProtocolTests.AResponseComesBackAsItWas;
var
  Back, Given: TTyDesignerResponse;
  Reason: string;
begin
  Given := Default(TTyDesignerResponse);
  Given.Verb := dsvOpen;
  Given.Outcome := dvoRefused;
  Given.Correlation := 9;
  Given.SessionId := 'session-1';
  Given.SessionGeneration := 2;
  Given.LfmDocumentVersion := 5;
  Given.DesignRevision := 6;
  Given.Reason := 'no such class';
  Given.MissingClass := 'TGhost';
  Given.Payload := '{"a":1}';
  AssertTrue('the line is read', DecodeDesignerResponse(Given.Encode, Back,
    Reason));
  AssertTrue('its verb', Back.Verb = dsvOpen);
  AssertTrue('its outcome', Back.Outcome = dvoRefused);
  AssertEquals('its number', Int64(9), Back.Correlation);
  AssertEquals('its generation', Int64(2), Back.SessionGeneration);
  AssertEquals('its document version', Int64(5), Back.LfmDocumentVersion);
  AssertEquals('its design', Int64(6), Back.DesignRevision);
  AssertEquals('its reason', 'no such class', Back.Reason);
  AssertEquals('the class it misses', 'TGhost', Back.MissingClass);
  AssertEquals('its payload', '{"a":1}', Back.Payload);
end;

procedure TDesignerProtocolTests.TextKeepsItsLineEndsAndLetters;
var
  Back, Given: TTyDesignerRequest;
  Reason: string;
begin
  Given := Sample;
  Given.Payload := 'Caption = '#$E7#$AA#$97#$E4#$BD#$93' "x\y"'#13#10#9'end';
  AssertTrue(DecodeDesignerRequest(Given.Encode, Back, Reason));
  AssertEquals('letters of any language come back', Given.Payload,
    Back.Payload);
end;

procedure TDesignerProtocolTests.ALineNeverHoldsARawLineEnd;
begin
  AssertEquals('one request, one line', 0, Pos(#10, Sample.Encode));
  AssertEquals('without a return either', 0, Pos(#13, Sample.Encode));
end;

procedure TDesignerProtocolTests.WhatIsLeftOutIsNotWritten;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvFrame;
  AssertEquals('an empty request is short', 0, Pos('payload',
    Request.Encode));
  AssertEquals('and names no parent', 0, Pos('parent', Request.Encode));
end;

procedure TDesignerProtocolTests.ABrokenLineSaysWhy;
var
  Back: TTyDesignerRequest;
  Reason: string;
begin
  AssertFalse('an empty line', DecodeDesignerRequest('', Back, Reason));
  AssertTrue('is called empty: ' + Reason, Pos('empty', Reason) > 0);
  AssertFalse('text that is no JSON', DecodeDesignerRequest('hello', Back,
    Reason));
  AssertTrue('is called so: ' + Reason, Pos('JSON', Reason) > 0);
  AssertFalse('a list', DecodeDesignerRequest('[1]', Back, Reason));
  AssertTrue('is no object: ' + Reason, Pos('object', Reason) > 0);
end;

procedure TDesignerProtocolTests.AnUnknownVerbIsNoError;
var
  Back: TTyDesignerRequest;
  Reason: string;
begin
  AssertTrue('a verb of tomorrow is read', DecodeDesignerRequest(
    '{"kind":"teleport","id":3}', Back, Reason));
  AssertTrue('as unknown', Back.Verb = dsvUnknown);
end;

procedure TDesignerProtocolTests.AStaleRequestSaysWhatIsBehind;
var
  Reason: string;
begin
  AssertTrue('another session', DesignerRequestIsStale(Sample, 'other', 3, 7,
    11, Reason));
  AssertTrue('by name: ' + Reason, Pos('SessionId', Reason) > 0);
  AssertTrue('an old generation', DesignerRequestIsStale(Sample,
    'session-1', 4, 7, 11, Reason));
  AssertTrue('by name: ' + Reason, Pos('SessionGeneration 3', Reason) > 0);
  AssertTrue('an old document', DesignerRequestIsStale(Sample, 'session-1',
    3, 8, 11, Reason));
  AssertTrue('by name: ' + Reason, Pos('LfmDocumentVersion 7', Reason) > 0);
  AssertTrue('an old design', DesignerRequestIsStale(Sample, 'session-1', 3,
    7, 12, Reason));
  AssertTrue('by name: ' + Reason, Pos('DesignRevision 11', Reason) > 0);
end;

procedure TDesignerProtocolTests.AFreshRequestIsNeverRefused;
var
  Reason: string;
begin
  AssertFalse('the same versions pass', DesignerRequestIsStale(Sample,
    'session-1', 3, 7, 11, Reason));
  AssertFalse('newer ones as well', DesignerRequestIsStale(Sample,
    'session-1', 2, 6, 10, Reason));
  AssertEquals('without a reason', '', Reason);
end;

procedure TDesignerProtocolTests.AProfileKeyNamesItsPartsInOrder;
begin
  AssertTrue('a whole key', DesignerProfileKeyIsValid(ProfileKey));
  AssertFalse('another prefix', DesignerProfileKeyIsValid('x' + ProfileKey));
  AssertFalse('a part missing', DesignerProfileKeyIsValid(StringReplace(
    ProfileKey, '|cpu=x86_64', '', [])));
  AssertFalse('nothing', DesignerProfileKeyIsValid(''));
end;

initialization
  RegisterTest(TDesignerProtocolTests);
end.
