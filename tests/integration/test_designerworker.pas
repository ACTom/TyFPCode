unit test_designerworker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.design.protocol, test_support;

type
  TTyDesignerHarness = class
  private
    FBadLines: TStringList;
    FBuffer: string;
    FExited: Boolean;
    FFactory: ITyProcessFactory;
    FLast: TTyDesignerResponse;
    FNextCorrelation: Int64;
    FRunner: ITyProcessRunner;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    function NextResponse(out AResponse: TTyDesignerResponse): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function Start(out AStartup: TTyDesignerResponse): Boolean;
    function Ask(var ARequest: TTyDesignerRequest;
      out AResponse: TTyDesignerResponse): Boolean;
    procedure Stop;
    property BadLines: TStringList read FBadLines;
  end;

  TDesignerWorkerTests = class(TTestCase)
  private
    FHarness: TTyDesignerHarness;
    FRoot: string;
    function Open(const APath: string;
      out AResponse: TTyDesignerResponse): Boolean;
    function Ask(AVerb: TTyDesignerVerb;
      out AResponse: TTyDesignerResponse): Boolean;
    function WriteForm(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AFormOfTyControlsLoadsInTheHost;
  end;

implementation

const
  HostBinaryName = 'tyfpcode-designerhost.exe';
  HostReplyTimeoutMs = QWord(30000);
  HostPollMs = 5;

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
end;

function TTyDesignerHarness.NextResponse(
  out AResponse: TTyDesignerResponse): Boolean;
var
  Cut: Integer;
  Deadline: QWord;
  Line, Reason: string;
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
      if DecodeDesignerResponse(Line, AResponse, Reason) then
      begin
        FLast := AResponse;
        Exit(True);
      end;
      FBadLines.Add(Line);
      Cut := Pos(#10, FBuffer);
    end;
    if Assigned(FRunner) then
      FRunner.Poll;
    Sleep(HostPollMs);
  until FExited or (GetTickCount64 >= Deadline);
  Result := False;
end;

function TTyDesignerHarness.Start(out AStartup: TTyDesignerResponse): Boolean;
var
  Spec: TProcessSpec;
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
  Result := NextResponse(AStartup);
end;

function TTyDesignerHarness.Ask(var ARequest: TTyDesignerRequest;
  out AResponse: TTyDesignerResponse): Boolean;
begin
  Inc(FNextCorrelation);
  ARequest.Correlation := FNextCorrelation;
  ARequest.SessionId := FLast.SessionId;
  ARequest.SessionGeneration := FLast.SessionGeneration;
  if ARequest.Verb <> dsvOpen then
  begin
    ARequest.LfmDocumentVersion := FLast.LfmDocumentVersion;
    ARequest.DesignRevision := FLast.DesignRevision;
    ARequest.FrameGeneration := FLast.FrameGeneration;
  end;
  FRunner.WriteLine(ARequest.Encode);
  repeat
    Result := NextResponse(AResponse);
  until not Result or (AResponse.Correlation = ARequest.Correlation);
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
    Deadline := GetTickCount64 + 5000;
    while FRunner.IsRunning and (GetTickCount64 < Deadline) do
    begin
      FRunner.Poll;
      Sleep(HostPollMs);
    end;
  end;
  FRunner := nil;
end;

procedure TDesignerWorkerTests.SetUp;
var
  Startup: TTyDesignerResponse;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-designer-'));
  FHarness := TTyDesignerHarness.Create;
  AssertTrue('the designer host starts', FHarness.Start(Startup));
  AssertTrue('and says it is ready: ' + Startup.Reason,
    Startup.Outcome = dvoOk);
end;

procedure TDesignerWorkerTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FHarness.Free;
  FHarness := nil;
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 10000, FailedPath);
  inherited TearDown;
  AssertTrue('the designer test tree is removed: ' + FailedPath, Removed);
end;

function TDesignerWorkerTests.WriteForm(const AName, AText: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

function TDesignerWorkerTests.Open(const APath: string;
  out AResponse: TTyDesignerResponse): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvOpen;
  Request.Path := APath;
  Request.LfmDocumentVersion := 1;
  Result := FHarness.Ask(Request, AResponse);
end;

function TDesignerWorkerTests.Ask(AVerb: TTyDesignerVerb;
  out AResponse: TTyDesignerResponse): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Verb := AVerb;
  Result := FHarness.Ask(Request, AResponse);
end;

procedure TDesignerWorkerTests.AFormOfTyControlsLoadsInTheHost;
var
  Path: string;
  Response: TTyDesignerResponse;
begin
  Path := WriteForm('controls.lfm', 'object Form1: TTyForm'#10 +
    '  Left = 0'#10'  Height = 300'#10'  Top = 0'#10'  Width = 400'#10 +
    '  Caption = ''Form1'''#10 +
    '  object Panel1: TTyPanel'#10'    Left = 8'#10'    Height = 100'#10 +
    '    Top = 8'#10'    Width = 200'#10 +
    '    object Label1: TTyLabel'#10'      Left = 4'#10'      Height = 20'#10 +
    '      Top = 4'#10'      Width = 80'#10'      Caption = ''Hello'''#10 +
    '    end'#10'  end'#10 +
    '  object Tree1: TTyTreeView'#10'    Left = 220'#10'    Height = 100'#10 +
    '    Top = 8'#10'    Width = 150'#10'  end'#10 +
    '  object Menu1: TTyPopupMenu'#10 +
    '    object Item1: TMenuItem'#10'      Caption = ''Item'''#10 +
    '    end'#10'  end'#10'end'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('TyControls classes load in the host: ' + Response.Reason,
    Response.Outcome = dvoOk);
  AssertTrue('the scene lists the nested label: ' + Response.Payload,
    Pos('"name":"Label1"', Response.Payload) > 0);
  AssertTrue('and the LCL menu item: ' + Response.Payload,
    Pos('"class":"TMenuItem"', Response.Payload) > 0);
end;

initialization
  RegisterTest(TDesignerWorkerTests);
end.
