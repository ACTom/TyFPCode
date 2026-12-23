unit test_mainform_idle;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry, tyControls.Segmented,
  tyfpcode.core.settings, tyfpcode.mainform, tyfpcode.app.editortabs,
  test_support;

type
  TMainFormIdleTests = class(TTestCase)
  private
    FFlips: TStringList;
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    procedure NoteFlip(Sender: TObject);
    procedure OpenFormUnit;
    procedure OpenProjectOfUnits(ACount: Integer);
    function ProcessorMsPerPoll(APolls: Integer): Double;
    function ProcessorMs: Double;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ADesignTabLeavesTheCodeEditorAloneBetweenPolls;
    procedure AnIdlePollOfALargeProjectIsCheap;
    procedure TypingIntoALargeUnitIsCheap;
  end;

implementation

uses
  Windows, Math, ATSynEdit, ATSynEdit_Commands;

const
  MeasuredRounds = 5;
  IdleUnitCount = 120;
  IdlePollBudgetMs = 1.5;
  TypedCharacters = 40;
  TypingBudgetMs = 8.0;

procedure TMainFormIdleTests.SetUp;
begin
  inherited SetUp;
  FFlips := TStringList.Create;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-idle-'));
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormIdleTests.TearDown;
var
  FailedPath, StateDirectory: string;
  Removed: Boolean;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FreeAndNil(FForm);
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
  FreeAndNil(FFlips);
  inherited TearDown;
  AssertTrue('the idle test tree is removed: ' + FailedPath, Removed);
end;

procedure TMainFormIdleTests.NoteFlip(Sender: TObject);
begin
  FFlips.Add(TControl(Sender).Name + ' ' +
    BoolToStr(TControl(Sender).Visible, 'shown', 'hidden'));
end;

procedure TMainFormIdleTests.OpenFormUnit;
begin
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.lfm',
    FRoot + 'tyfpcode.mainform.lfm');
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.pas',
    FRoot + 'tyfpcode.mainform.pas');
  AssertTrue('the form unit opens',
    FForm.OpenDocument(FRoot + 'tyfpcode.mainform.pas'));
  FForm.Poll;
end;

procedure TMainFormIdleTests.OpenProjectOfUnits(ACount: Integer);
var
  Index: Integer;
  Name, UnitList: string;
begin
  UnitList := '';
  for Index := 0 to ACount do
  begin
    if Index = 0 then
      Name := 'idle.lpr'
    else
    begin
      Name := Format('idleunit%d.pas', [Index]);
      WriteTestFile(FRoot + Name, RawByteString(Format(
        'unit idleunit%d;'#10'interface'#10'implementation'#10'end.'#10,
        [Index])));
    end;
    UnitList := UnitList + Format(
      '      <Unit%d><Filename Value="%s"/><IsPartOfProject Value="True"/>' +
      '</Unit%d>'#10, [Index, Name, Index]);
  end;
  WriteTestFile(FRoot + 'idle.lpr', 'program idle;'#10'begin'#10'end.'#10);
  WriteTestFile(FRoot + 'idle.lpi', RawByteString(
    '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
    '    <General><MainUnit Value="0"/></General>'#10 +
    '    <Units Count="' + IntToStr(ACount + 1) + '">'#10 + UnitList +
    '    </Units>'#10'  </ProjectOptions>'#10'</CONFIG>'#10));
  AssertTrue('the project opens', FForm.OpenDocument(FRoot + 'idle.lpi'));
  AssertTrue('the unit opens',
    FForm.OpenDocument(FRoot + 'idleunit1.pas'));
end;

function TMainFormIdleTests.ProcessorMs: Double;
var
  Created, Exited, Kernel, User: TFileTime;
begin
  GetThreadTimes(GetCurrentThread, Created, Exited, Kernel, User);
  Result := (QWord(Kernel) + QWord(User)) / 10000.0;
end;

function TMainFormIdleTests.ProcessorMsPerPoll(APolls: Integer): Double;
var
  Before: Double;
  Index: Integer;
begin
  Before := ProcessorMs;
  for Index := 1 to APolls do
    FForm.Poll;
  Result := (ProcessorMs - Before) / APolls;
end;

procedure TMainFormIdleTests.ADesignTabLeavesTheCodeEditorAloneBetweenPolls;
var
  Editor, DesignCanvas: TControl;
begin
  OpenFormUnit;
  (FForm.FindComponent('ModuleSwitch') as TTySegmented).ItemIndex := 1;
  FForm.Poll;
  Editor := FForm.FindComponent('CodeEditor') as TControl;
  DesignCanvas := FForm.FindComponent('DesignCanvas') as TControl;
  AssertTrue('the design canvas shows', DesignCanvas.Visible);
  AssertFalse('the code editor gives way to it', Editor.Visible);
  Editor.AddHandlerOnVisibleChanged(@NoteFlip);
  DesignCanvas.AddHandlerOnVisibleChanged(@NoteFlip);
  try
    FForm.Poll;
    FForm.Poll;
  finally
    Editor.RemoveHandlerOnVisibleChanged(@NoteFlip);
    DesignCanvas.RemoveHandlerOnVisibleChanged(@NoteFlip);
  end;
  AssertEquals('two polls of an open design show and hide nothing', '',
    Trim(FFlips.CommaText));
end;

procedure TMainFormIdleTests.AnIdlePollOfALargeProjectIsCheap;
var
  Round: Integer;
  Spent: Double;
begin
  OpenProjectOfUnits(IdleUnitCount);
  ProcessorMsPerPoll(20);
  Spent := MaxDouble;
  for Round := 1 to MeasuredRounds do
    Spent := Min(Spent, ProcessorMsPerPoll(200));
  AssertTrue(Format('an idle poll of %d units takes %.2f ms of processor ' +
    'time, over the %.2f ms budget', [IdleUnitCount, Spent, IdlePollBudgetMs]),
    Spent <= IdlePollBudgetMs);
end;

procedure TMainFormIdleTests.TypingIntoALargeUnitIsCheap;
var
  Before, Spent: Double;
  Editor: TATSynEdit;
  Index, Round: Integer;
begin
  OpenFormUnit;
  Editor := FForm.FindComponent('CodeEditor') as TATSynEdit;
  Editor.DoCaretSingle(0, 40);
  Spent := MaxDouble;
  for Round := 1 to MeasuredRounds do
  begin
    Before := ProcessorMs;
    for Index := 1 to TypedCharacters do
    begin
      Editor.DoCommand(cCommand_TextInsert, TATCommandInvoke.Internal, 'x');
      FForm.Poll;
    end;
    Spent := Min(Spent, (ProcessorMs - Before) / TypedCharacters);
  end;
  AssertEquals('every character lands',
    UnicodeString(StringOfChar('x', MeasuredRounds * TypedCharacters)),
    Copy(Editor.Strings.Lines[40], 1, MeasuredRounds * TypedCharacters));
  AssertTrue(Format('a character typed into %d lines takes %.2f ms of ' +
    'processor time before painting, over the %.2f ms budget',
    [Editor.Strings.Count, Spent, TypingBudgetMs]), Spent <= TypingBudgetMs);
end;

initialization
  RegisterTest(TMainFormIdleTests);

end.
