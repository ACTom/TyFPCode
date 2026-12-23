unit test_designerharness;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.process, tyfpcode.design.protocol,
  tyfpcode.design.details, tyfpcode.design.scene;

type
  TTyDesignerHarness = class
  private
    FUnaware: Boolean;
    FBadLines: TStringList;
    FBuffer: string;
    FChange: TTyDesignChange;
    FExited: Boolean;
    FExitCode: Integer;
    FFactory: ITyProcessFactory;
    FLast: TTyDesignerResponse;
    FLfm: string;
    FNextCorrelation: Int64;
    FReason: string;
    FRunner: ITyProcessRunner;
    FScene: TTyDesignScene;
    FStartupReason: string;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    function NextResponse(out AResponse: TTyDesignerResponse): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Start: Boolean;
    function Ask(ARequest: TTyDesignerRequest;
      out AResponse: TTyDesignerResponse): Boolean;
    function AskFor(AVerb: TTyDesignerVerb;
      out AResponse: TTyDesignerResponse): Boolean;
    function Open(const ALfm: string; const APath: string = '';
      const AUnitText: string = ''; const AFolders: string = ''): Boolean;
    function Change(const AOperation, AComponents: string;
      const AName: string = ''; const AValue: string = ''): Boolean;
    function ChangeAs(ARequest: TTyDesignerRequest): Boolean;
    function Place(const AName: string; ALeft, ATop, AWidth,
      AHeight: Integer): Boolean;
    function AddTo(const AClassText, AParent: string): Boolean;
    function CreateOn(const AClassText, AParent: string; ALeft,
      ATop: Integer): Boolean;
    function Catalog(out AItems: TTyDesignComponents): Boolean;
    function Rows(const AComponents: string; out ARows: TTyDesignRows;
      const AExpanded: string = ''): Boolean;
    function ValueOf(const AComponents, APath: string): string;
    procedure Stop;
    property Unaware: Boolean read FUnaware write FUnaware;
    function HostProcessId: DWord;
    property BadLines: TStringList read FBadLines;
    property Exited: Boolean read FExited;
    property ExitCode: Integer read FExitCode;
    property LastChange: TTyDesignChange read FChange;
    property Lfm: string read FLfm;
    property Reason: string read FReason;
    property Response: TTyDesignerResponse read FLast;
    property Scene: TTyDesignScene read FScene;
    property StartupReason: string read FStartupReason;
  end;

implementation

const
  HostBinaryName = 'tyfpcode-designerhost.exe';
  HostReplyTimeoutMs = QWord(60000);
  HostPollMs = 2;

constructor TTyDesignerHarness.Create;
begin
  inherited Create;
  FFactory := TProcessSessionFactory.Create;
  FBadLines := TStringList.Create;
end;

destructor TTyDesignerHarness.Destroy;
begin
  Stop;
  FRunner := nil;
  FFactory := nil;
  FBadLines.Free;
  inherited Destroy;
end;

procedure TTyDesignerHarness.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
begin
  if AIsStdErr then
    FBadLines.Add('stderr: ' + string(AText))
  else
    FBuffer := FBuffer + string(AText);
end;

procedure TTyDesignerHarness.HandleExit(Sender: TObject; AExitCode: Integer);
begin
  FExited := True;
  FExitCode := AExitCode;
end;

function TTyDesignerHarness.NextResponse(
  out AResponse: TTyDesignerResponse): Boolean;
var
  Cut: Integer;
  Deadline: QWord;
  Line, Problem: string;
begin
  AResponse := Default(TTyDesignerResponse);
  Deadline := GetTickCount64 + HostReplyTimeoutMs;
  repeat
    Cut := Pos(#10, FBuffer);
    while Cut > 0 do
    begin
      Line := StringReplace(Copy(FBuffer, 1, Cut - 1), #13, '',
        [rfReplaceAll]);
      Delete(FBuffer, 1, Cut);
      if DecodeDesignerResponse(Line, AResponse, Problem) then
      begin
        FLast := AResponse;
        Exit(True);
      end;
      FBadLines.Add(Line);
      Cut := Pos(#10, FBuffer);
    end;
    if Assigned(FRunner) then
      FRunner.Poll;
    if Pos(#10, FBuffer) = 0 then
      Sleep(HostPollMs);
  until (FExited and (Pos(#10, FBuffer) = 0)) or
    (GetTickCount64 >= Deadline);
  Result := False;
end;

function TTyDesignerHarness.Start: Boolean;
var
  Spec: TProcessSpec;
  Startup: TTyDesignerResponse;
begin
  Spec := Default(TProcessSpec);
  Spec.Executable := ExtractFilePath(ParamStr(0)) + HostBinaryName;
  Spec.Arguments := ['--session=designer-test', '--generation=1'];
  Spec.WorkingDirectory := ExtractFileDir(Spec.Executable);
  Spec.KeepInputOpen := True;
  FRunner := FFactory.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  FRunner.Start(Spec);
  Result := NextResponse(Startup) and (Startup.Outcome = dvoOk);
  FStartupReason := Startup.Reason;
end;

function TTyDesignerHarness.Ask(ARequest: TTyDesignerRequest;
  out AResponse: TTyDesignerResponse): Boolean;
begin
  Inc(FNextCorrelation);
  ARequest.Correlation := FNextCorrelation;
  ARequest.SessionId := FLast.SessionId;
  ARequest.SessionGeneration := FLast.SessionGeneration;
  if not Unaware then
    ARequest.DesignRevision := FLast.DesignRevision;
  if ARequest.Verb = dsvOpen then
    ARequest.LfmDocumentVersion := FLast.LfmDocumentVersion + 1
  else
    ARequest.LfmDocumentVersion := FLast.LfmDocumentVersion;
  FRunner.WriteLine(ARequest.Encode);
  repeat
    Result := NextResponse(AResponse);
  until not Result or (AResponse.Correlation = ARequest.Correlation);
  FReason := AResponse.Reason;
  if not Result then
    FReason := 'the host did not answer; it exited: ' +
      BoolToStr(FExited, True) + ', code ' + IntToStr(FExitCode);
end;

function TTyDesignerHarness.AskFor(AVerb: TTyDesignerVerb;
  out AResponse: TTyDesignerResponse): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := AVerb;
  Result := Ask(Request, AResponse) and (AResponse.Outcome = dvoOk);
end;

function TTyDesignerHarness.Open(const ALfm, APath, AUnitText,
  AFolders: string): Boolean;
var
  Answer: TTyDesignerResponse;
  Problem: string;
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvOpen;
  Request.Path := APath;
  Request.Payload := ALfm;
  Request.UnitText := AUnitText;
  Request.Folders := AFolders;
  FLfm := ALfm;
  Result := Ask(Request, Answer) and (Answer.Outcome = dvoOk);
  if Result then
  begin
    Result := DecodeDesignScene(Answer.Payload, FScene, Problem);
    if not Result then
      FReason := Problem;
  end;
end;

function TTyDesignerHarness.ChangeAs(ARequest: TTyDesignerRequest): Boolean;
var
  Answer: TTyDesignerResponse;
  Problem: string;
begin
  ARequest.Verb := dsvChange;
  FChange := Default(TTyDesignChange);
  Result := Ask(ARequest, Answer) and (Answer.Outcome = dvoOk);
  if not Result then
    Exit;
  Result := DecodeDesignChange(Answer.Payload, FChange, Problem);
  if Result and FChange.Changed then
    FLfm := FChange.Lfm;
  if Result then
    Result := DecodeDesignScene(FChange.Scene, FScene, Problem);
  if not Result then
    FReason := Problem;
end;

function TTyDesignerHarness.Change(const AOperation, AComponents, AName,
  AValue: string): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Operation := AOperation;
  Request.Components := AComponents;
  Request.Name := AName;
  Request.Value := AValue;
  Result := ChangeAs(Request);
end;

function TTyDesignerHarness.Place(const AName: string; ALeft, ATop, AWidth,
  AHeight: Integer): Boolean;
var
  Places: TTyDesignPlaces;
  Request: TTyDesignerRequest;
begin
  SetLength(Places, 1);
  Places[0].Name := AName;
  Places[0].Left := ALeft;
  Places[0].Top := ATop;
  Places[0].Width := AWidth;
  Places[0].Height := AHeight;
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'bounds';
  Request.Components := AName;
  Request.Payload := EncodeDesignPlaces(Places);
  Result := ChangeAs(Request);
end;

function TTyDesignerHarness.CreateOn(const AClassText, AParent: string;
  ALeft, ATop: Integer): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'create';
  Request.ClassText := AClassText;
  Request.ParentName := AParent;
  Request.Left := ALeft;
  Request.Top := ATop;
  Result := ChangeAs(Request);
end;

function TTyDesignerHarness.AddTo(const AClassText,
  AParent: string): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'create';
  Request.ClassText := AClassText;
  Request.ParentName := AParent;
  Request.Left := 8;
  Request.Top := 8;
  Request.Value := DesignPlaceAnywhere;
  Result := ChangeAs(Request);
end;

function TTyDesignerHarness.Catalog(
  out AItems: TTyDesignComponents): Boolean;
var
  Answer: TTyDesignerResponse;
  Problem: string;
begin
  Result := AskFor(dsvCatalog, Answer) and
    DecodeDesignComponents(Answer.Payload, AItems, Problem);
end;

function TTyDesignerHarness.Rows(const AComponents: string;
  out ARows: TTyDesignRows; const AExpanded: string): Boolean;
var
  Answer: TTyDesignerResponse;
  Problem: string;
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvInspect;
  Request.Components := AComponents;
  Request.Value := AExpanded;
  Result := Ask(Request, Answer) and (Answer.Outcome = dvoOk) and
    DecodeDesignRows(Answer.Payload, ARows, Problem);
end;

function TTyDesignerHarness.ValueOf(const AComponents,
  APath: string): string;
var
  Found: TTyDesignRows;
  Index: Integer;
begin
  Result := '(no such row)';
  if not Rows(AComponents, Found, APath) then
    Exit(FReason);
  for Index := 0 to High(Found.Rows) do
    if SameText(DesignRowPath(Found, Index), APath) then
      Exit(Found.Rows[Index].Value);
end;

function TTyDesignerHarness.HostProcessId: DWord;
begin
  Result := 0;
  if Assigned(FRunner) then
    Result := FRunner.OwnedProcessId;
end;

procedure TTyDesignerHarness.Stop;
var
  Deadline: QWord;
begin
  if not Assigned(FRunner) then
    Exit;
  if FRunner.IsRunning then
  begin
    FRunner.RequestStop;
    Deadline := GetTickCount64 + 60000;
    while FRunner.IsRunning and (GetTickCount64 < Deadline) do
    begin
      FRunner.Poll;
      Sleep(HostPollMs);
    end;
  end;
  FRunner := nil;
end;

end.
