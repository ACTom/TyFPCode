unit test_designprotocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.protocol;

type
  TDesignerProtocolTests = class(TTestCase)
  published
    procedure ProtocolNamesItselfAndLocksInlineLimit;
    procedure OpenRoundTripsWithSessionAndVersions;
    procedure FrameRoundTripsWithRevisions;
    procedure SceneRoundTripsWithRevisions;
    procedure SelectRoundTripsWithComponent;
    procedure MoveRoundTripsWithDelta;
    procedure SetPropRoundTripsWithNameAndValue;
    procedure PrepareRoundTripsWithBaseVersionAndPayload;
    procedure RestartRoundTripsWithGeneration;
    procedure ProfileRoundTripsWithM19Key;
    procedure ResponseRoundTripsWithAllRevisions;
    procedure MalformedLineRefusesAsProtocolError;
    procedure TruncatedLineRefusesAsProtocolError;
    procedure UnknownVerbDecodesToUnknownNotAnError;
    procedure StaleSessionGenerationRefusesByName;
    procedure StaleLfmVersionRefusesByName;
    procedure StaleDesignRevisionRefusesByName;
    procedure StaleFrameGenerationRefusesByName;
    procedure FreshRevisionsNeverRefuse;
    procedure LargePayloadRequiresFileReference;
    procedure ProfileKeyShapeRequiresM19Prefix;
    procedure EncodedLineNeverContainsARawNewline;
    procedure CreateRoundTripsWithClassAndParent;
    procedure DeleteRoundTripsWithComponent;
    procedure ResizeRoundTripsWithSize;
    procedure GestureRoundTripsWithIdAndOperation;
    procedure InspectorRoundTripsWithVerb;
    procedure OldLineWithoutGestureFieldsStillDecodes;
    procedure SelectionRoundTripsWithPrimary;
    procedure InspectorSnapshotRoundTripsWithEntries;
    procedure StaleCreateRefusesByName;
    procedure RenameRoundTripsWithNewName;
    procedure EventsRoundTripsWithVerb;
    procedure AssignEventRoundTripsWithHandler;
    procedure OldLineWithoutEventFieldsStillDecodes;
    procedure EventListRoundTripsWithEntries;
    procedure SceneChildWithoutParentDefaultsToRoot;
    procedure StaleRenameRefusesByName;
  end;

implementation

const
  ValidProfileKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

function SampleRequest(AVerb: TTyDesignerVerb): TTyDesignerRequest;
begin
  Result := Default(TTyDesignerRequest);
  Result.Verb := AVerb;
  Result.Correlation := 4242;
  Result.SessionId := 'session-1';
  Result.SessionGeneration := 3;
  Result.LfmDocumentVersion := 7;
  Result.DesignRevision := 11;
  Result.FrameGeneration := 13;
  Result.Path := 'D:\work\demo\unit1.lfm';
  Result.Component := 'M19Button';
  Result.PropertyName := 'Left';
  Result.PropertyValue := '24';
  Result.DeltaX := 8;
  Result.DeltaY := 12;
  Result.Payload := 'frame-bytes';
  Result.PayloadIsFile := False;
  Result.ProfileKey := ValidProfileKey;
end;

procedure TDesignerProtocolTests.ProtocolNamesItselfAndLocksInlineLimit;
begin
  AssertEquals('the protocol names itself', 'tyfpcode-designer', DesignerProtocolName);
  AssertEquals('the protocol carries a version', 1, DesignerProtocolVersion);
  AssertEquals('the frame inline limit is locked', 4096, TyDesignerFrameInlineLimit);
  AssertEquals('the profile prefix is locked', 'm19profile/v1', TyDesignerProfileKeyPrefix);
end;

procedure TDesignerProtocolTests.OpenRoundTripsWithSessionAndVersions;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvOpen);
  AssertTrue('an encoded open decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the verb survives', Ord(dsvOpen), Ord(Decoded.Verb));
  AssertEquals('the correlation survives', Int64(4242), Decoded.Correlation);
  AssertEquals('the session survives', 'session-1', Decoded.SessionId);
  AssertEquals('the generation survives', Int64(3), Decoded.SessionGeneration);
  AssertEquals('the lfm version survives', Int64(7), Decoded.LfmDocumentVersion);
  AssertEquals('the design revision survives', Int64(11), Decoded.DesignRevision);
  AssertEquals('the frame generation survives', Int64(13), Decoded.FrameGeneration);
  AssertEquals('the path survives', 'D:\work\demo\unit1.lfm', Decoded.Path);
end;

procedure TDesignerProtocolTests.FrameRoundTripsWithRevisions;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvFrame);
  Request.Payload := 'width=480;height=320;format=BGRA';
  AssertTrue('an encoded frame decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the frame verb survives', Ord(dsvFrame), Ord(Decoded.Verb));
  AssertEquals('the design revision survives', Int64(11), Decoded.DesignRevision);
  AssertEquals('the frame generation survives', Int64(13), Decoded.FrameGeneration);
  AssertEquals('the payload survives', 'width=480;height=320;format=BGRA', Decoded.Payload);
  AssertFalse('a small payload stays inline', Decoded.PayloadIsFile);
end;

procedure TDesignerProtocolTests.SceneRoundTripsWithRevisions;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvScene);
  Request.Payload := 'root=TTyForm;children=1';
  AssertTrue('an encoded scene decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the scene verb survives', Ord(dsvScene), Ord(Decoded.Verb));
  AssertEquals('the payload survives', 'root=TTyForm;children=1', Decoded.Payload);
end;

procedure TDesignerProtocolTests.SelectRoundTripsWithComponent;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvSelect);
  AssertTrue('an encoded select decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the select verb survives', Ord(dsvSelect), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
end;

procedure TDesignerProtocolTests.MoveRoundTripsWithDelta;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvMove);
  AssertTrue('an encoded move decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the move verb survives', Ord(dsvMove), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the dx survives', 8, Decoded.DeltaX);
  AssertEquals('the dy survives', 12, Decoded.DeltaY);
end;

procedure TDesignerProtocolTests.SetPropRoundTripsWithNameAndValue;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvSetProp);
  AssertTrue('an encoded setprop decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the setprop verb survives', Ord(dsvSetProp), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the property name survives', 'Left', Decoded.PropertyName);
  AssertEquals('the property value survives', '24', Decoded.PropertyValue);
  AssertEquals('the wire name is setprop', 'setprop', DesignerVerbName(dsvSetProp));
end;

procedure TDesignerProtocolTests.PrepareRoundTripsWithBaseVersionAndPayload;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvPrepare);
  Request.Payload := 'object M19Form: TTyForm' + #13#10 + 'end' + #13#10;
  AssertTrue('an encoded prepare decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the prepare verb survives', Ord(dsvPrepare), Ord(Decoded.Verb));
  AssertEquals('the base lfm version survives', Int64(7), Decoded.LfmDocumentVersion);
  AssertEquals('every byte of the lfm survives', Request.Payload, Decoded.Payload);
end;

procedure TDesignerProtocolTests.RestartRoundTripsWithGeneration;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvRestart);
  AssertTrue('an encoded restart decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the restart verb survives', Ord(dsvRestart), Ord(Decoded.Verb));
  AssertEquals('the session survives', 'session-1', Decoded.SessionId);
  AssertEquals('the generation survives', Int64(3), Decoded.SessionGeneration);
end;

procedure TDesignerProtocolTests.ProfileRoundTripsWithM19Key;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvProfile);
  AssertTrue('an encoded profile decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the profile verb survives', Ord(dsvProfile), Ord(Decoded.Verb));
  AssertEquals('the profile key survives', ValidProfileKey, Decoded.ProfileKey);
  AssertTrue('the key validates', DesignerProfileKeyIsValid(Decoded.ProfileKey));
end;

procedure TDesignerProtocolTests.ResponseRoundTripsWithAllRevisions;
var
  Decoded, Response: TTyDesignerResponse;
  Reason: string;
begin
  Response := Default(TTyDesignerResponse);
  Response.Outcome := dvoOk;
  Response.Correlation := 99;
  Response.SessionId := 'session-1';
  Response.SessionGeneration := 4;
  Response.LfmDocumentVersion := 8;
  Response.DesignRevision := 12;
  Response.FrameGeneration := 14;
  Response.Payload := 'scene-bytes';
  Response.PayloadIsFile := False;
  AssertTrue('an encoded response decodes', DecodeDesignerResponse(Response.Encode, Decoded, Reason));
  AssertEquals('the outcome survives', Ord(dvoOk), Ord(Decoded.Outcome));
  AssertEquals('the correlation survives', Int64(99), Decoded.Correlation);
  AssertEquals('the session survives', 'session-1', Decoded.SessionId);
  AssertEquals('the generation survives', Int64(4), Decoded.SessionGeneration);
  AssertEquals('the lfm version survives', Int64(8), Decoded.LfmDocumentVersion);
  AssertEquals('the design revision survives', Int64(12), Decoded.DesignRevision);
  AssertEquals('the frame generation survives', Int64(14), Decoded.FrameGeneration);
  AssertEquals('the payload survives', 'scene-bytes', Decoded.Payload);
end;

procedure TDesignerProtocolTests.MalformedLineRefusesAsProtocolError;
var
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Reason: string;
begin
  AssertFalse('a line that is not JSON does not decode', DecodeDesignerRequest('this is not json', Request, Reason));
  AssertTrue('and the reason says why', Reason <> '');
  AssertEquals('an unparsed request stays unknown', Ord(dsvUnknown), Ord(Request.Verb));
  AssertFalse('a response line that is not JSON does not decode', DecodeDesignerResponse('this is not json', Response, Reason));
  AssertTrue('and the response reason says why', Reason <> '');
  AssertEquals('an unparsed response is a protocol error', Ord(dvoProtocolError), Ord(Response.Outcome));
end;

procedure TDesignerProtocolTests.TruncatedLineRefusesAsProtocolError;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  AssertFalse('a truncated object does not decode', DecodeDesignerRequest('{"kind":"open","id":1,"se', Request, Reason));
  AssertTrue('and the reason says why', Reason <> '');
end;

procedure TDesignerProtocolTests.UnknownVerbDecodesToUnknownNotAnError;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  AssertTrue('a well-formed line with an unknown verb still decodes', DecodeDesignerRequest('{"kind":"telepathy","id":7}', Request, Reason));
  AssertEquals('the verb is unknown', Ord(dsvUnknown), Ord(Request.Verb));
  AssertEquals('the correlation is still usable', Int64(7), Request.Correlation);
end;

procedure TDesignerProtocolTests.StaleSessionGenerationRefusesByName;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvPrepare);
  Request.SessionGeneration := 2;
  AssertTrue('an older generation is stale', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertTrue('the refusal says stale', Pos('stale', Reason) > 0);
  AssertTrue('the refusal names SessionGeneration', Pos('SessionGeneration', Reason) > 0);
end;

procedure TDesignerProtocolTests.StaleLfmVersionRefusesByName;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvPrepare);
  Request.LfmDocumentVersion := 6;
  AssertTrue('an older lfm version is stale', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertTrue('the refusal says stale', Pos('stale', Reason) > 0);
  AssertTrue('the refusal names LfmDocumentVersion', Pos('LfmDocumentVersion', Reason) > 0);
end;

procedure TDesignerProtocolTests.StaleDesignRevisionRefusesByName;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvFrame);
  Request.DesignRevision := 9;
  AssertTrue('an older design revision is stale', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertTrue('the refusal says stale', Pos('stale', Reason) > 0);
  AssertTrue('the refusal names DesignRevision', Pos('DesignRevision', Reason) > 0);
end;

procedure TDesignerProtocolTests.StaleFrameGenerationRefusesByName;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvFrame);
  Request.FrameGeneration := 10;
  AssertTrue('an older frame generation is stale', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertTrue('the refusal says stale', Pos('stale', Reason) > 0);
  AssertTrue('the refusal names FrameGeneration', Pos('FrameGeneration', Reason) > 0);
end;

procedure TDesignerProtocolTests.FreshRevisionsNeverRefuse;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvPrepare);
  AssertFalse('matching revisions are fresh', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertFalse('a newer lfm version is not stale', DesignerRequestIsStale(Request, 'session-1', 3, 6, 11, 13, Reason));
  AssertTrue('a mismatched session refuses by name', DesignerRequestIsStale(Request, 'session-2', 3, 7, 11, 13, Reason));
  AssertTrue('the session refusal names SessionId', Pos('SessionId', Reason) > 0);
end;

procedure TDesignerProtocolTests.LargePayloadRequiresFileReference;
begin
  AssertFalse('133 bytes stay inline', DesignerPayloadUsesFile(133));
  AssertFalse('4096 bytes stay inline', DesignerPayloadUsesFile(4096));
  AssertTrue('4097 bytes need a file', DesignerPayloadUsesFile(4097));
  AssertTrue('a real frame needs a file', DesignerPayloadUsesFile(1920000));
  AssertEquals('the class helper agrees', DesignerPayloadUsesFile(4096), TTyDesignerProtocol.PayloadUsesFile(4096));
  AssertEquals('the class helper agrees on large', DesignerPayloadUsesFile(1920000), TTyDesignerProtocol.PayloadUsesFile(1920000));
end;

procedure TDesignerProtocolTests.ProfileKeyShapeRequiresM19Prefix;
begin
  AssertTrue('the M19 base key validates', DesignerProfileKeyIsValid(ValidProfileKey));
  AssertTrue('the class helper agrees', TTyDesignerProtocol.ProfileKeyIsValid(ValidProfileKey));
  AssertFalse('an empty key never validates', DesignerProfileKeyIsValid(''));
  AssertFalse('a key without the prefix never validates', DesignerProfileKeyIsValid('os=win64|cpu=x86_64'));
  AssertFalse('a truncated key never validates', DesignerProfileKeyIsValid('m19profile/v1|os=win64'));
end;

procedure TDesignerProtocolTests.EncodedLineNeverContainsARawNewline;
var
  Request: TTyDesignerRequest;
  Encoded: string;
begin
  Request := SampleRequest(dsvPrepare);
  Request.Payload := 'line one' + #13#10 + 'line two' + #10 + 'line three';
  Encoded := Request.Encode;
  AssertEquals('the framing byte never appears raw', 0, Pos(#10, Encoded));
  AssertEquals('nor does a raw carriage return', 0, Pos(#13, Encoded));
end;

procedure TDesignerProtocolTests.CreateRoundTripsWithClassAndParent;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvCreate);
  Request.Component := 'M19Button2';
  Request.PropertyValue := 'TATButton';
  Request.ParentName := 'M19Form';
  AssertTrue('an encoded create decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the create verb survives', Ord(dsvCreate), Ord(Decoded.Verb));
  AssertEquals('the component name survives', 'M19Button2', Decoded.Component);
  AssertEquals('the class name survives', 'TATButton', Decoded.PropertyValue);
  AssertEquals('the parent name survives', 'M19Form', Decoded.ParentName);
  AssertEquals('the wire name is create', 'create', DesignerVerbName(dsvCreate));
end;

procedure TDesignerProtocolTests.DeleteRoundTripsWithComponent;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvDelete);
  Request.Component := 'M19Button2';
  AssertTrue('an encoded delete decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the delete verb survives', Ord(dsvDelete), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button2', Decoded.Component);
  AssertEquals('the wire name is delete', 'delete', DesignerVerbName(dsvDelete));
end;

procedure TDesignerProtocolTests.ResizeRoundTripsWithSize;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvResize);
  Request.Component := 'M19Button';
  Request.Width := 200;
  Request.Height := 60;
  AssertTrue('an encoded resize decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the resize verb survives', Ord(dsvResize), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the width survives', 200, Decoded.Width);
  AssertEquals('the height survives', 60, Decoded.Height);
  AssertEquals('the wire name is resize', 'resize', DesignerVerbName(dsvResize));
end;

procedure TDesignerProtocolTests.GestureRoundTripsWithIdAndOperation;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvGesture);
  Request.GestureId := 'gesture-9';
  Request.Operation := 'move';
  AssertTrue('an encoded gesture decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the gesture verb survives', Ord(dsvGesture), Ord(Decoded.Verb));
  AssertEquals('the gesture id survives', 'gesture-9', Decoded.GestureId);
  AssertEquals('the operation survives', 'move', Decoded.Operation);
  AssertEquals('the wire name is gesture', 'gesture', DesignerVerbName(dsvGesture));
end;

procedure TDesignerProtocolTests.InspectorRoundTripsWithVerb;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvInspector);
  Request.Component := 'M19Button';
  AssertTrue('an encoded inspector decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the inspector verb survives', Ord(dsvInspector), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the wire name is inspector', 'inspector', DesignerVerbName(dsvInspector));
end;

procedure TDesignerProtocolTests.OldLineWithoutGestureFieldsStillDecodes;
var
  Decoded: TTyDesignerRequest;
  Reason: string;
begin
  AssertTrue('a 0.2.0 line without gesture fields still decodes',
    DecodeDesignerRequest('{"kind":"move","id":5,"component":"M19Button","dx":8,"dy":12}', Decoded, Reason));
  AssertEquals('the verb decodes', Ord(dsvMove), Ord(Decoded.Verb));
  AssertEquals('the missing gesture id defaults', '', Decoded.GestureId);
  AssertEquals('the missing operation defaults', '', Decoded.Operation);
  AssertEquals('the missing parent defaults', '', Decoded.ParentName);
  AssertEquals('the missing width defaults', 0, Decoded.Width);
  AssertEquals('the missing height defaults', 0, Decoded.Height);
end;

procedure TDesignerProtocolTests.SelectionRoundTripsWithPrimary;
var
  Decoded, Selection: TTyDesignerSelection;
  Reason: string;
begin
  Selection := Default(TTyDesignerSelection);
  Selection.SessionId := 'session-1';
  Selection.SessionGeneration := 3;
  Selection.DesignRevision := 11;
  Selection.PrimaryObject := 'M19Button';
  SetLength(Selection.SelectedObjects, 2);
  Selection.SelectedObjects[0] := 'M19Button';
  Selection.SelectedObjects[1] := 'M19Form';
  Selection.SelectionOrigin := 'canvas';
  AssertTrue('an encoded selection decodes', DecodeDesignerSelection(Selection.Encode, Decoded, Reason));
  AssertEquals('the session survives', 'session-1', Decoded.SessionId);
  AssertEquals('the primary survives', 'M19Button', Decoded.PrimaryObject);
  AssertEquals('both objects survive', 2, Length(Decoded.SelectedObjects));
  AssertEquals('the second object survives', 'M19Form', Decoded.SelectedObjects[1]);
  AssertEquals('the origin survives', 'canvas', Decoded.SelectionOrigin);
end;

procedure TDesignerProtocolTests.InspectorSnapshotRoundTripsWithEntries;
var
  Decoded, Snapshot: TTyDesignerInspectorSnapshot;
  Reason: string;
begin
  Snapshot := Default(TTyDesignerInspectorSnapshot);
  Snapshot.Component := 'M19Button';
  Snapshot.DesignRevision := 11;
  SetLength(Snapshot.Entries, 2);
  Snapshot.Entries[0].Path := 'Caption';
  Snapshot.Entries[0].Kind := 'text';
  Snapshot.Entries[0].CurrentValue := 'Button';
  Snapshot.Entries[0].ReadOnlyReason := '';
  Snapshot.Entries[1].Path := 'Left';
  Snapshot.Entries[1].Kind := 'number';
  Snapshot.Entries[1].CurrentValue := '24';
  Snapshot.Entries[1].ReadOnlyReason := '';
  AssertTrue('an encoded snapshot decodes', DecodeDesignerInspectorSnapshot(Snapshot.Encode, Decoded, Reason));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the revision survives', Int64(11), Decoded.DesignRevision);
  AssertEquals('both entries survive', 2, Length(Decoded.Entries));
  AssertEquals('the first path survives', 'Caption', Decoded.Entries[0].Path);
  AssertEquals('the second value survives', '24', Decoded.Entries[1].CurrentValue);
end;

procedure TDesignerProtocolTests.StaleCreateRefusesByName;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvCreate);
  Request.LfmDocumentVersion := 6;
  AssertTrue('an older lfm version is stale for create', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertTrue('the refusal names LfmDocumentVersion', Pos('LfmDocumentVersion', Reason) > 0);
end;

procedure TDesignerProtocolTests.RenameRoundTripsWithNewName;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvRename);
  Request.Component := 'M19Button';
  Request.NewName := 'M19Accept';
  AssertTrue('an encoded rename decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the rename verb survives', Ord(dsvRename), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the new name survives', 'M19Accept', Decoded.NewName);
  AssertEquals('the wire name is rename', 'rename', DesignerVerbName(dsvRename));
end;

procedure TDesignerProtocolTests.EventsRoundTripsWithVerb;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvEvents);
  Request.Component := 'M19Button';
  AssertTrue('an encoded events read decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the events verb survives', Ord(dsvEvents), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the wire name is events', 'events', DesignerVerbName(dsvEvents));
end;

procedure TDesignerProtocolTests.AssignEventRoundTripsWithHandler;
var
  Decoded, Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvAssignEvent);
  Request.Component := 'M19Button';
  Request.EventName := 'OnClick';
  Request.HandlerName := 'M19ButtonClick';
  AssertTrue('an encoded assign decodes', DecodeDesignerRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the assign verb survives', Ord(dsvAssignEvent), Ord(Decoded.Verb));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the event survives', 'OnClick', Decoded.EventName);
  AssertEquals('the handler survives', 'M19ButtonClick', Decoded.HandlerName);
  AssertEquals('the wire name is assignevent', 'assignevent', DesignerVerbName(dsvAssignEvent));
end;

procedure TDesignerProtocolTests.OldLineWithoutEventFieldsStillDecodes;
var
  Decoded: TTyDesignerRequest;
  Reason: string;
begin
  AssertTrue('a 0.2.1 line without event fields still decodes',
    DecodeDesignerRequest('{"kind":"setprop","id":5,"component":"M19Button","prop":"Caption","value":"Go"}', Decoded, Reason));
  AssertEquals('the verb decodes', Ord(dsvSetProp), Ord(Decoded.Verb));
  AssertEquals('the missing new name defaults', '', Decoded.NewName);
  AssertEquals('the missing event defaults', '', Decoded.EventName);
  AssertEquals('the missing handler defaults', '', Decoded.HandlerName);
end;

procedure TDesignerProtocolTests.EventListRoundTripsWithEntries;
var
  Decoded, EventList: TTyDesignerEventList;
  Reason: string;
begin
  EventList := Default(TTyDesignerEventList);
  EventList.Component := 'M19Button';
  EventList.DesignRevision := 11;
  SetLength(EventList.Entries, 2);
  EventList.Entries[0].EventName := 'OnClick';
  EventList.Entries[0].HandlerName := '';
  EventList.Entries[0].IsEmpty := True;
  EventList.Entries[1].EventName := 'OnEnter';
  EventList.Entries[1].HandlerName := 'M19ButtonEnter';
  EventList.Entries[1].IsEmpty := False;
  AssertTrue('an encoded event list decodes', DecodeDesignerEventList(EventList.Encode, Decoded, Reason));
  AssertEquals('the component survives', 'M19Button', Decoded.Component);
  AssertEquals('the revision survives', Int64(11), Decoded.DesignRevision);
  AssertEquals('both entries survive', 2, Length(Decoded.Entries));
  AssertEquals('the first event survives', 'OnClick', Decoded.Entries[0].EventName);
  AssertTrue('the first event is empty', Decoded.Entries[0].IsEmpty);
  AssertEquals('the second handler survives', 'M19ButtonEnter', Decoded.Entries[1].HandlerName);
end;

procedure TDesignerProtocolTests.SceneChildWithoutParentDefaultsToRoot;
begin
  AssertEquals('a child without a parent belongs to the root', 'M19Form',
    DesignerSceneChildParentName('{"class":"TATButton","name":"M19Button","left":24}', 'M19Form'));
  AssertEquals('a child with a parent keeps it', 'Panel1',
    DesignerSceneChildParentName('{"class":"TATButton","name":"M19Button","parent":"Panel1"}', 'M19Form'));
  AssertEquals('a malformed child falls back to the root', 'M19Form',
    DesignerSceneChildParentName('not json', 'M19Form'));
end;

procedure TDesignerProtocolTests.StaleRenameRefusesByName;
var
  Request: TTyDesignerRequest;
  Reason: string;
begin
  Request := SampleRequest(dsvRename);
  Request.LfmDocumentVersion := 6;
  AssertTrue('an older lfm version is stale for rename', DesignerRequestIsStale(Request, 'session-1', 3, 7, 11, 13, Reason));
  AssertTrue('the refusal names LfmDocumentVersion', Pos('LfmDocumentVersion', Reason) > 0);
end;

initialization
  RegisterTest(TDesignerProtocolTests);

end.
