unit test_fakedesigner_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.design.protocol, test_controller;

type
  TTyFakeDesignerHost = class
  private
    FAnswered: Integer;
    FFactory: TFakeProcessFactory;
    FRunner: TFakeProcessRunner;
    FScene: string;
  public
    constructor Create(AFactory: TFakeProcessFactory; const AScene: string);
    function NextRequest(out ARequest: TTyDesignerRequest): Boolean;
    procedure Answer(const ARequest: TTyDesignerRequest;
      AOutcome: TTyDesignerOutcome; const APayload: string;
      const AReason: string = '');
    procedure AnswerPlainly(const ARequest: TTyDesignerRequest);
    procedure AnswerAll;
    procedure Die(AExitCode: Integer);
    property Scene: string read FScene write FScene;
  end;

implementation

uses
  tyfpcode.design.details;

constructor TTyFakeDesignerHost.Create(AFactory: TFakeProcessFactory;
  const AScene: string);
begin
  inherited Create;
  FFactory := AFactory;
  FScene := AScene;
end;

function TTyFakeDesignerHost.NextRequest(
  out ARequest: TTyDesignerRequest): Boolean;
var
  Reason: string;
begin
  if FRunner <> FFactory.LastRunner then
  begin
    FRunner := FFactory.LastRunner;
    FAnswered := 0;
  end;
  Result := Assigned(FRunner) and (FRunner.Written.Count > FAnswered);
  if not Result then
    Exit;
  if not DecodeDesignerRequest(FRunner.Written[FAnswered], ARequest,
    Reason) then
    raise Exception.Create('the window wrote a line no host reads: ' +
      Reason);
  Inc(FAnswered);
end;

procedure TTyFakeDesignerHost.Answer(const ARequest: TTyDesignerRequest;
  AOutcome: TTyDesignerOutcome; const APayload, AReason: string);
var
  Response: TTyDesignerResponse;
begin
  Response := Default(TTyDesignerResponse);
  Response.Verb := ARequest.Verb;
  Response.Correlation := ARequest.Correlation;
  Response.Outcome := AOutcome;
  Response.SessionId := ARequest.SessionId;
  Response.SessionGeneration := ARequest.SessionGeneration;
  Response.LfmDocumentVersion := ARequest.LfmDocumentVersion;
  Response.DesignRevision := ARequest.DesignRevision + 1;
  Response.Payload := APayload;
  Response.Reason := AReason;
  FRunner.QueueChunk(Response.Encode + DesignerProtocolLineTerminator);
end;

procedure TTyFakeDesignerHost.AnswerPlainly(
  const ARequest: TTyDesignerRequest);
begin
  case ARequest.Verb of
    dsvOpen: Answer(ARequest, dvoOk, FScene);
    dsvCatalog:
      Answer(ARequest, dvoOk, EncodeDesignComponents(
        Default(TTyDesignComponents)));
    dsvFrame:
      Answer(ARequest, dvoOk, '{"width":0,"height":0,"pixels":false}');
    dsvInspect:
      Answer(ARequest, dvoOk, EncodeDesignRows(Default(TTyDesignRows)));
    dsvVerbs: Answer(ARequest, dvoOk, EncodeDesignVerbs(nil));
  else
    Answer(ARequest, dvoRefused, '', 'the fake host changes nothing.');
  end;
end;

procedure TTyFakeDesignerHost.AnswerAll;
var
  Request: TTyDesignerRequest;
begin
  while NextRequest(Request) do
    AnswerPlainly(Request);
end;

procedure TTyFakeDesignerHost.Die(AExitCode: Integer);
begin
  FFactory.LastRunner.QueueExit(AExitCode);
end;

end.
