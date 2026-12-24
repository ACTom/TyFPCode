unit test_mainform_output;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Menus, fpcunit, testregistry,
  tyControls.ComboBox, tyControls.ToolWindows,
  tyfpcode.app.controller, tyfpcode.app.operations,
  tyfpcode.build.outputchannels, tyfpcode.core.launchprofile,
  tyfpcode.core.settings, tyfpcode.mainform,
  test_support, test_mainform_support;

type
  TMainFormOutputTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    function Combo: TTyComboBox;
    procedure ChooseFromMenu(const ATop, ACaption: string);
    procedure OpenBuildModes;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheOutputTabHasAChannelChooser;
    procedure ChoosingAChannelShowsItsRows;
    procedure TheChooserFollowsACommand;
    procedure ProblemsKeepReadingBuildWhileAnotherChannelIsShown;
    procedure ALanguageRefusalShowsTheLanguageChannel;
  end;

implementation

procedure TMainFormOutputTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-outputchannels-'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  while FForm.Controller.Documents.Count > 0 do
    AssertTrue('a restored document closes',
      FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1));
end;

procedure TMainFormOutputTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  if FRoot <> '' then
  begin
    Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
    FRoot := '';
    AssertTrue('the output test tree is removed: ' + FailedPath, Removed);
  end;
  inherited TearDown;
end;

function TMainFormOutputTests.Combo: TTyComboBox;
begin
  Result := FForm.OutputChannelCombo;
  AssertNotNull('the workbench holds the output channel chooser', Result);
end;

procedure TMainFormOutputTests.ChooseFromMenu(const ATop,
  ACaption: string);
var
  Item: TMenuItem;
  Menu: TMainMenu;
begin
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Item := Menu.Items.Find(ATop).Find(ACaption);
  AssertNotNull(ATop + ' has an item called ' + ACaption, Item);
  Item.Click;
  FForm.Poll;
end;

procedure TMainFormOutputTests.OpenBuildModes;
begin
  CopyTestFile(LpiFixturePath('build_modes.lpi'), FRoot + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), FRoot + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), FRoot + 'helper.pas');
  AssertTrue('the project opens',
    FForm.OpenDocument(FRoot + 'build_modes.lpi'));
  AssertTrue('a unit opens', FForm.OpenDocument(FRoot + 'helper.pas'));
end;

procedure TMainFormOutputTests.TheOutputTabHasAChannelChooser;
var
  Channel: TTyOutputChannel;
  OutputWin: TTyToolWindow;
begin
  OutputWin := FindOwnedComponent(FForm, 'OutputWin') as TTyToolWindow;
  AssertNotNull('the output window exists', OutputWin);
  AssertTrue('the chooser sits in the output actions row',
    Combo.Parent = OutputWin.EnsureActions);
  AssertEquals('five channels are listed', 5, Combo.Items.Count);
  for Channel := Low(TTyOutputChannel) to High(TTyOutputChannel) do
    AssertEquals('the captions follow the enum', OutputChannelCaption(Channel),
      Combo.Items[Ord(Channel)]);
  AssertEquals('Build is selected', 0, Combo.ItemIndex);
  AssertTrue('the list is read-only', Combo.Style = csDropDownList);
end;

procedure TMainFormOutputTests.ChoosingAChannelShowsItsRows;
var
  Channels: TTyOutputChannels;
begin
  Channels := FForm.Controller.OutputChannels;
  Channels.View(tocBuild).AppendLine('a build row');
  Channels.View(tocRun).AppendLine('a run row');
  AssertTrue('build rows show first',
    Pos('a build row', FForm.OutputTextForTest) > 0);
  AssertEquals('no run row shows yet', 0,
    Pos('a run row', FForm.OutputTextForTest));

  Combo.ItemIndex := Ord(tocRun);

  AssertEquals('choosing Run shows the Run channel', Ord(tocRun),
    Ord(Channels.Shown));
  AssertTrue('the run row shows', Pos('a run row',
    FForm.OutputTextForTest) > 0);
  AssertEquals('the build row is gone from the view', 0,
    Pos('a build row', FForm.OutputTextForTest));

  Combo.ItemIndex := Ord(tocBuild);
  AssertTrue('choosing Build brings its row back', Pos('a build row',
    FForm.OutputTextForTest) > 0);
end;

procedure TMainFormOutputTests.TheChooserFollowsACommand;
var
  Deadline: QWord;
  Profile: TTyLaunchProfile;
  ProjectPath: string;
begin
  ProjectPath := FRoot + 'demo.lpi';
  WriteTestFile(ProjectPath, '<?xml version="1.0"?>' + #13#10);
  Profile := Default(TTyLaunchProfile);
  Profile.Name := 'demo';
  Profile.ProjectPath := ProjectPath;
  Profile.Executable := GetEnvironmentVariable('ComSpec');
  SetLength(Profile.Arguments, 2);
  Profile.Arguments[0] := '/c';
  Profile.Arguments[1] := 'exit 0';
  Profile.WorkingDirectory := ExcludeTrailingPathDelimiter(FRoot);
  AssertEquals('the chooser starts on Build', 0, Combo.ItemIndex);

  AssertTrue('the profile runs',
    FForm.Controller.RunProfile(Profile, nil));

  AssertEquals('the chooser reads Run', Ord(tocRun), Combo.ItemIndex);
  AssertEquals('the controller shows Run', Ord(tocRun),
    Ord(FForm.Controller.OutputChannels.Shown));
  Deadline := GetTickCount64 + 60000;
  while (FForm.Controller.OperationState <> aosIdle) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(20);
  end;
  AssertTrue('the program finished',
    FForm.Controller.OperationState = aosIdle);
end;

procedure TMainFormOutputTests.
  ProblemsKeepReadingBuildWhileAnotherChannelIsShown;
var
  Before: string;
begin
  OpenBuildModes;
  FForm.StageOutputLineForTest('helper.pas(2,1) Error: First failure');
  FForm.Poll;
  Before := FForm.StatusItemText(siProblems);
  AssertTrue('the first problem is counted', Before <> '');

  Combo.ItemIndex := Ord(tocRun);
  FForm.StageOutputLineForTest('helper.pas(5,3) Error: Second failure');
  FForm.Poll;

  AssertEquals('Run is still the shown channel', Ord(tocRun),
    Ord(FForm.Controller.OutputChannels.Shown));
  AssertTrue('the second problem is counted as well: ' +
    FForm.StatusItemText(siProblems),
    FForm.StatusItemText(siProblems) <> Before);
  AssertTrue('the earlier problem survives the other channel',
    Pos('2', FForm.StatusItemText(siProblems)) > 0);
  AssertEquals('the staged line is a build row', 2,
    FForm.Controller.OutputChannels.View(tocBuild).RowCount);
end;

procedure TMainFormOutputTests.ALanguageRefusalShowsTheLanguageChannel;
begin
  AssertEquals('the chooser starts on Build', 0, Combo.ItemIndex);
  WriteTestFile(FRoot + 'notes.txt', 'words'#10);
  AssertTrue('a file that is not Pascal opens',
    FForm.OpenDocument(FRoot + 'notes.txt'));

  ChooseFromMenu('&Search', 'Go to Definition');

  AssertEquals('the chooser reads Language', Ord(tocLanguage),
    Combo.ItemIndex);
  AssertTrue('the refusal shows in the output',
    Pos(AppMessageLanguageNeedsProject, FForm.OutputTextForTest) > 0);
  AssertEquals('the refusal is a language row', 1,
    FForm.Controller.OutputChannels.View(tocLanguage).RowCount);
  AssertEquals('the build channel holds nothing', 0,
    FForm.Controller.OutputChannels.View(tocBuild).RowCount);
end;

initialization
  RegisterTest(TMainFormOutputTests);

end.
