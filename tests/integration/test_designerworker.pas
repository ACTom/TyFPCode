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
    function HostProcessId: DWord;
    property BadLines: TStringList read FBadLines;
  end;

  TDesignerWorkerTests = class(TTestCase)
  private
    FHarness: TTyDesignerHarness;
    FRoot: string;
    FStartupReason: string;
    function Open(const APath: string;
      out AResponse: TTyDesignerResponse): Boolean;
    function Ask(AVerb: TTyDesignerVerb;
      out AResponse: TTyDesignerResponse): Boolean;
    function WriteForm(const AName, AText: string): string;
    function PayloadText(const AResponse: TTyDesignerResponse): string;
    function JsonNumber(const AText, AKey: string): Integer;
    function JsonText(const AText, AKey: string): string;
    function SceneEntry(const AScene, AName: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AFormOfTyControlsLoadsInTheHost;
    procedure ARichEditActionLoadsInTheHost;
    procedure TheMainFormLoadsAsItsAncestor;
    procedure AFrameLoadsAsItsAncestor;
    procedure AFormWithoutItsUnitSaysWhy;
    procedure AnAncestorTheProfileLacksIsNamed;
    procedure AMissingChildIsNamedNotTheRoot;
    procedure AChangeKeepsTheDeclaredRootClass;
    procedure TheFrameIsRealPixels;
    procedure TheSceneGivesEveryControlItsPlaceInTheImage;
    procedure TheFormNeverShowsOnTheScreen;
    procedure TheInspectorReadsTheRealProperties;
    procedure EveryFormOfTyFPCodeOpensAndDraws;
  end;

implementation

uses
  Windows;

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
  ARequest.DesignRevision := FLast.DesignRevision;
  ARequest.FrameGeneration := FLast.FrameGeneration;
  if ARequest.Verb = dsvOpen then
    ARequest.LfmDocumentVersion := FLast.LfmDocumentVersion + 1
  else
    ARequest.LfmDocumentVersion := FLast.LfmDocumentVersion;
  FRunner.WriteLine(ARequest.Encode);
  repeat
    Result := NextResponse(AResponse);
  until not Result or (AResponse.Correlation = ARequest.Correlation);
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
  FStartupReason := Startup.Reason;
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

procedure TDesignerWorkerTests.ARichEditActionLoadsInTheHost;
var
  Path: string;
  Response: TTyDesignerResponse;
begin
  AssertEquals('the design-time registration runs to its end', '',
    FStartupReason);
  Path := WriteForm('actions.lfm', 'object Form1: TTyForm'#10 +
    '  Left = 0'#10'  Height = 300'#10'  Top = 0'#10'  Width = 400'#10 +
    '  object Actions1: TActionList'#10 +
    '    object Bold1: TTyRichEditBold'#10'      Caption = ''Bold'''#10 +
    '    end'#10'  end'#10'end'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('a rich edit action loads: ' + Response.Reason,
    Response.Outcome = dvoOk);
end;

procedure TDesignerWorkerTests.TheMainFormLoadsAsItsAncestor;
var
  Response: TTyDesignerResponse;
begin
  AssertTrue('the open is answered', Open(RepositoryRoot +
    'ide' + PathDelim + 'tyfpcode.mainform.lfm', Response));
  AssertTrue('TyFPCode''s main form loads: ' + Response.Reason,
    Response.Outcome = dvoOk);
  AssertTrue('as MainForm: ' + Response.Payload,
    Pos('"name":"MainForm"', Response.Payload) > 0);
  AssertTrue('of its declared class: ' + Response.Payload,
    Pos('"class":"TMainForm"', Response.Payload) > 0);
  AssertTrue('with its title bar: ' + Response.Payload,
    Pos('"name":"AppTitleBar"', Response.Payload) > 0);
end;

procedure TDesignerWorkerTests.AFrameLoadsAsItsAncestor;
var
  Response: TTyDesignerResponse;
begin
  AssertTrue('the open is answered', Open(RepositoryRoot + 'src' +
    PathDelim + 'ui' + PathDelim + 'tyfpcode.ui.problemsframe.lfm',
    Response));
  AssertTrue('the Problems frame loads: ' + Response.Reason,
    Response.Outcome = dvoOk);
  AssertTrue('with its tree: ' + Response.Payload,
    Pos('"name":"ProblemsTree"', Response.Payload) > 0);
end;

procedure TDesignerWorkerTests.AFormWithoutItsUnitSaysWhy;
var
  Path: string;
  Response: TTyDesignerResponse;
begin
  Path := WriteForm('lonely.lfm', 'object Lonely: TLonelyForm'#10 +
    '  Width = 200'#10'  Height = 100'#10'end'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('the form is refused', Response.Outcome <> dvoOk);
  AssertTrue('naming the unit it looked for: ' + Response.Reason,
    Pos('the unit declaring TLonelyForm was not found', Response.Reason) > 0);
end;

procedure TDesignerWorkerTests.AnAncestorTheProfileLacksIsNamed;
var
  Path: string;
  Response: TTyDesignerResponse;
begin
  Path := WriteForm('odd.lfm', 'object Odd: TOddForm'#10 +
    '  Width = 200'#10'  Height = 100'#10'end'#10);
  WriteTestFile(FRoot + 'odd.pas', 'unit odd;'#10'interface'#10 +
    'type'#10'  TOddForm = class(TNoSuchBase)'#10'  end;'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('the form is refused', Response.Outcome <> dvoOk);
  AssertTrue('naming the ancestor: ' + Response.Reason,
    Pos('the ancestor TNoSuchBase of TOddForm', Response.Reason) > 0);
end;

procedure TDesignerWorkerTests.AMissingChildIsNamedNotTheRoot;
var
  Path: string;
  Response: TTyDesignerResponse;
begin
  Path := WriteForm('ghost.lfm', 'object Ghostly: TGhostForm'#10 +
    '  Width = 200'#10'  Height = 100'#10 +
    '  object Ghost: TNoSuchControl'#10'  end'#10'end'#10);
  WriteTestFile(FRoot + 'ghost.pas', 'unit ghost;'#10'interface'#10 +
    'uses tyControls.Form;'#10'type'#10 +
    '  TGhostForm = class(TTyForm)'#10'  end;'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('the form is refused', Response.Outcome <> dvoOk);
  AssertTrue('naming the missing child: ' + Response.Reason,
    Pos('missing component class "TNoSuchControl"', Response.Reason) > 0);
end;

procedure TDesignerWorkerTests.AChangeKeepsTheDeclaredRootClass;
var
  Path: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
begin
  Path := WriteForm('kept.lfm', 'object Kept: TKeptForm'#10 +
    '  Width = 200'#10'  Height = 100'#10 +
    '  object Panel1: TTyPanel'#10'    Width = 50'#10'    Height = 20'#10 +
    '  end'#10'end'#10);
  WriteTestFile(FRoot + 'kept.pas', 'unit kept;'#10'interface'#10 +
    'uses tyControls.Form;'#10'type'#10 +
    '  TKeptForm = class(TTyForm)'#10'  end;'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('the form loads: ' + Response.Reason, Response.Outcome = dvoOk);
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvRename;
  Request.Component := 'Panel1';
  Request.NewName := 'Banner';
  AssertTrue('the rename is answered', FHarness.Ask(Request, Response));
  AssertTrue('the rename succeeds: ' + Response.Reason,
    Response.Outcome = dvoOk);
  AssertTrue('the new text keeps the declared root class: ' +
    Response.Payload, Pos('object Kept: TKeptForm', Response.Payload) = 1);
  AssertTrue('and carries the new name: ' + Response.Payload,
    Pos('object Banner: TTyPanel', Response.Payload) > 0);
end;

function TDesignerWorkerTests.PayloadText(
  const AResponse: TTyDesignerResponse): string;
begin
  Result := AResponse.Payload;
  if AResponse.PayloadIsFile then
    Result := string(ReadTestFile(AResponse.Payload));
end;

function TDesignerWorkerTests.JsonNumber(const AText, AKey: string): Integer;
var
  Start, Finish: Integer;
begin
  Start := Pos('"' + AKey + '":', AText);
  AssertTrue('the JSON names ' + AKey + ': ' + AText, Start > 0);
  Start := Start + Length(AKey) + 3;
  Finish := Start;
  while (Finish <= Length(AText)) and (AText[Finish] in ['-', '0'..'9']) do
    Inc(Finish);
  Result := StrToInt(Copy(AText, Start, Finish - Start));
end;

function TDesignerWorkerTests.JsonText(const AText, AKey: string): string;
var
  Start: Integer;
begin
  Start := Pos('"' + AKey + '":"', AText);
  AssertTrue('the JSON names ' + AKey + ': ' + AText, Start > 0);
  Result := Copy(AText, Start + Length(AKey) + 4, MaxInt);
  Result := Copy(Result, 1, Pos('"', Result) - 1);
  Result := StringReplace(Result, '\\', '\', [rfReplaceAll]);
end;

function TDesignerWorkerTests.SceneEntry(const AScene, AName: string): string;
var
  Start: Integer;
begin
  Start := Pos('"name":"' + AName + '"', AScene);
  AssertTrue('the scene lists ' + AName + ': ' + AScene, Start > 0);
  while (Start > 1) and (AScene[Start] <> '{') do
    Dec(Start);
  Result := Copy(AScene, Start, MaxInt);
  Result := Copy(Result, 1, Pos('}', Result));
end;

procedure TDesignerWorkerTests.TheFrameIsRealPixels;
var
  Bytes: RawByteString;
  Colours: TStringList;
  FilePath, Frame: string;
  Height, Index, Width: Integer;
  Response: TTyDesignerResponse;
begin
  AssertTrue('the open is answered', Open(RepositoryRoot + 'src' +
    PathDelim + 'ui' + PathDelim + 'tyfpcode.ui.problemsframe.lfm',
    Response));
  AssertTrue('the frame loads: ' + Response.Reason, Response.Outcome = dvoOk);
  AssertTrue('the frame is answered', Ask(dsvFrame, Response));
  AssertTrue('a frame is drawn: ' + Response.Reason, Response.Outcome = dvoOk);
  Frame := PayloadText(Response);
  AssertTrue('of real pixels: ' + Frame, Pos('"pixels":true', Frame) > 0);
  Width := JsonNumber(Frame, 'width');
  Height := JsonNumber(Frame, 'height');
  FilePath := JsonText(Frame, 'file');
  AssertTrue('in a file the window can read: ' + FilePath,
    FileExists(FilePath));
  Bytes := ReadTestFile(FilePath);
  AssertEquals('four bytes a pixel', Width * Height * 4, Length(Bytes));
  Colours := TStringList.Create;
  try
    Colours.Sorted := True;
    Colours.Duplicates := dupIgnore;
    Index := 1;
    while Index + 3 <= Length(Bytes) do
    begin
      Colours.Add(IntToHex(Ord(Bytes[Index]), 2) +
        IntToHex(Ord(Bytes[Index + 1]), 2) + IntToHex(Ord(Bytes[Index + 2]), 2));
      Inc(Index, 4 * 7);
    end;
    AssertTrue('the controls are drawn, not one flat colour: ' +
      IntToStr(Colours.Count) + ' colours', Colours.Count > 8);
  finally
    Colours.Free;
  end;
end;

procedure TDesignerWorkerTests.TheSceneGivesEveryControlItsPlaceInTheImage;
var
  LabelEntry, PanelEntry, Path, Scene: string;
  Response: TTyDesignerResponse;
begin
  Path := WriteForm('placed.lfm', 'object Form1: TTyForm'#10 +
    '  Left = 300'#10'  Height = 300'#10'  Top = 200'#10'  Width = 400'#10 +
    '  object Panel1: TTyPanel'#10'    Left = 40'#10'    Height = 100'#10 +
    '    Top = 30'#10'    Width = 200'#10 +
    '    object Label1: TTyLabel'#10'      Left = 10'#10'      Height = 20'#10 +
    '      Top = 12'#10'      Width = 80'#10'      Caption = ''Hello'''#10 +
    '    end'#10'  end'#10'end'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('the form loads: ' + Response.Reason, Response.Outcome = dvoOk);
  AssertTrue('the scene is answered', Ask(dsvScene, Response));
  Scene := PayloadText(Response);
  PanelEntry := SceneEntry(Scene, 'Panel1');
  LabelEntry := SceneEntry(Scene, 'Label1');
  AssertEquals('the label sits in the panel: ' + LabelEntry, 'Panel1',
    JsonText(LabelEntry, 'parent'));
  AssertEquals('the panel sits on the form: ' + PanelEntry, 'Form1',
    JsonText(PanelEntry, 'parent'));
  AssertTrue('the image places the label inside the panel: ' + Scene,
    (JsonNumber(LabelEntry, 'x') >= JsonNumber(PanelEntry, 'x') + 10) and
    (JsonNumber(LabelEntry, 'y') >= JsonNumber(PanelEntry, 'y') + 12));
  AssertTrue('below the form''s caption: ' + PanelEntry,
    JsonNumber(PanelEntry, 'y') > 30);
  AssertTrue('the form keeps its own place: ' + Scene,
    (Pos('"left":300', Scene) > 0) and (Pos('"top":200', Scene) > 0));
end;

type
  TTyHostWindowSearch = record
    ProcessId: DWord;
    OnScreen: Integer;
  end;
  PTyHostWindowSearch = ^TTyHostWindowSearch;

function CountHostWindowOnScreen(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Desktop, Overlap, Bounds: TRect;
  Owner: DWord;
  Search: PTyHostWindowSearch;
begin
  Result := True;
  Search := PTyHostWindowSearch(AData);
  Owner := 0;
  GetWindowThreadProcessId(AWindow, @Owner);
  if (Owner <> Search^.ProcessId) or not IsWindowVisible(AWindow) then
    Exit;
  GetWindowRect(AWindow, Bounds);
  Desktop := Classes.Rect(GetSystemMetrics(SM_XVIRTUALSCREEN),
    GetSystemMetrics(SM_YVIRTUALSCREEN),
    GetSystemMetrics(SM_XVIRTUALSCREEN) + GetSystemMetrics(SM_CXVIRTUALSCREEN),
    GetSystemMetrics(SM_YVIRTUALSCREEN) + GetSystemMetrics(SM_CYVIRTUALSCREEN));
  if IntersectRect(Overlap, Bounds, Desktop) then
    Inc(Search^.OnScreen);
end;

procedure TDesignerWorkerTests.TheFormNeverShowsOnTheScreen;
var
  Response: TTyDesignerResponse;
  Search: TTyHostWindowSearch;
begin
  AssertTrue('the open is answered', Open(RepositoryRoot +
    'ide' + PathDelim + 'tyfpcode.mainform.lfm', Response));
  AssertTrue('the form loads: ' + Response.Reason, Response.Outcome = dvoOk);
  AssertTrue('a frame is drawn', Ask(dsvFrame, Response) and
    (Response.Outcome = dvoOk));
  Search.ProcessId := FHarness.HostProcessId;
  Search.OnScreen := 0;
  AssertTrue('the host runs', Search.ProcessId <> 0);
  EnumWindows(@CountHostWindowOnScreen, LPARAM(@Search));
  AssertEquals('no host window is on the user''s screen', 0, Search.OnScreen);
end;

procedure TDesignerWorkerTests.TheInspectorReadsTheRealProperties;
var
  Path: string;
  Request: TTyDesignerRequest;
  Response: TTyDesignerResponse;
  Snapshot: TTyDesignerInspectorSnapshot;
  Index: Integer;
  Reason, Values: string;
begin
  Path := WriteForm('inspected.lfm', 'object Form1: TTyForm'#10 +
    '  Width = 400'#10'  Height = 300'#10 +
    '  object Panel1: TTyPanel'#10'    Left = 40'#10'    Height = 100'#10 +
    '    Top = 30'#10'    Width = 200'#10'    Caption = ''Banner'''#10 +
    '  end'#10'end'#10);
  AssertTrue('the open is answered', Open(Path, Response));
  AssertTrue('the form loads: ' + Response.Reason, Response.Outcome = dvoOk);
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvInspector;
  Request.Component := 'Panel1';
  AssertTrue('the inspector read is answered', FHarness.Ask(Request,
    Response));
  AssertTrue('and succeeds: ' + Response.Reason, Response.Outcome = dvoOk);
  AssertTrue('the snapshot decodes: ' + Reason,
    DecodeDesignerInspectorSnapshot(PayloadText(Response), Snapshot, Reason));
  Values := '';
  for Index := 0 to High(Snapshot.Entries) do
    Values := Values + Snapshot.Entries[Index].Path + '=' +
      Snapshot.Entries[Index].CurrentValue + ';';
  AssertTrue('the real width: ' + Values, Pos('Width=200;', Values) > 0);
  AssertTrue('the real left: ' + Values, Pos('Left=40;', Values) > 0);
  AssertTrue('the real caption: ' + Values, Pos('Caption=Banner;', Values) > 0);
end;

procedure TDesignerWorkerTests.EveryFormOfTyFPCodeOpensAndDraws;
var
  Failures: TStringList;
  Found: TSearchRec;
  Folders: array[0..1] of string;
  Folder: string;
  Opened: Integer;
  Response: TTyDesignerResponse;
begin
  Folders[0] := RepositoryRoot + 'ide' + PathDelim;
  Folders[1] := RepositoryRoot + 'src' + PathDelim + 'ui' + PathDelim;
  Failures := TStringList.Create;
  try
    Opened := 0;
    for Folder in Folders do
      if FindFirst(Folder + '*.lfm', faAnyFile, Found) = 0 then
      try
        repeat
          Inc(Opened);
          if not Open(Folder + Found.Name, Response) or
            (Response.Outcome <> dvoOk) then
            Failures.Add(Found.Name + ': ' + Response.Reason)
          else if not Ask(dsvFrame, Response) or
            (Response.Outcome <> dvoOk) or
            (Pos('"pixels":true', PayloadText(Response)) = 0) then
            Failures.Add(Found.Name + ' draws no picture: ' +
              Response.Reason);
        until FindNext(Found) <> 0;
      finally
        SysUtils.FindClose(Found);
      end;
    AssertTrue('the forms were found', Opened >= 20);
    AssertEquals('every form opens and draws: ' + Failures.Text, 0,
      Failures.Count);
  finally
    Failures.Free;
  end;
end;

initialization
  RegisterTest(TDesignerWorkerTests);
end.
