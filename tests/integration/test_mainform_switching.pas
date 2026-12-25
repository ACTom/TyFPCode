unit test_mainform_switching;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_window_support;

type
  TMainFormSwitchingTests = class(TTyCommandWindowTestCase)
  private
    FWanted: string;
    function HistoryIsWanted: Boolean;
    function LpiOf(const AName: string): string;
    function Projects: string;
    function RepositoryIsRead: Boolean;
    function Tabs: string;
    procedure MakeProject(const AName: string);
    procedure MakeGroup;
    procedure MakeRepository(const AName: string);
  published
    procedure AnotherProjectTakesThePlaceOfTheFirst;
    procedure GitFollowsTheProject;
    procedure TheFirstOneComesBackAsItWas;
    procedure MarksBelongToTheirProject;
    procedure UnsavedFilesCanKeepTheOldProject;
    procedure AProjectThatCannotBeReadChangesNothing;
    procedure FilesOpenedAloneStay;
    procedure AProjectOfTheGroupIsOnlyActivated;
    procedure AProjectOutsideClosesTheGroup;
    procedure ANewProjectJoinsTheOpenGroup;
  end;

implementation

uses
  LCLType, tyfpcode.app.controller, tyfpcode.app.editortabs, test_support;

const
  ProjectText = '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectOptions>'#10'    <Version Value="12"/>'#10'    <Units>'#10 +
    '      <Unit>'#10'        <Filename Value="%0:s.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '      <Unit>'#10'        <Filename Value="%0:sunit.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'</CONFIG>'#10;

function TMainFormSwitchingTests.LpiOf(const AName: string): string;
begin
  Result := Root + AName + PathDelim + AName + '.lpi';
end;

procedure TMainFormSwitchingTests.MakeProject(const AName: string);
begin
  MakeFile(AName + '/' + AName + '.lpi', Format(ProjectText, [AName]));
  MakeFile(AName + '/' + AName + '.lpr', 'program ' + AName + ';'#10 +
    'uses ' + AName + 'unit;'#10'begin'#10'end.'#10);
  MakeFile(AName + '/' + AName + 'unit.pas', 'unit ' + AName + 'unit;'#10 +
    'interface'#10'implementation'#10'end.'#10);
end;

procedure TMainFormSwitchingTests.MakeGroup;
begin
  MakeProject('alpha');
  MakeProject('beta');
  MakeFile('work.lpg', '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10'  <ProjectGroup FileVersion="2">'#10'    <Targets>'#10 +
    '      <Target FileName="alpha/alpha.lpi"/>'#10 +
    '      <Target FileName="beta/beta.lpi"/>'#10'    </Targets>'#10 +
    '  </ProjectGroup>'#10'</CONFIG>'#10);
  AssertTrue('the group opens', Form.OpenDocument(Root + 'work.lpg'));
  Form.Poll;
end;

procedure TMainFormSwitchingTests.MakeRepository(const AName: string);

  procedure Git(const AArguments: array of string);
  var
    Output: UTF8String;
  begin
    AssertEquals('git ' + string.Join(' ', AArguments), 0,
      RunTestGit(Root + AName, AArguments, Output));
  end;

begin
  Git(['init', '--quiet', '--initial-branch=main']);
  Git(['config', 'user.name', 'Fixture']);
  Git(['config', 'user.email', 'fixture@example.invalid']);
  Git(['add', '-A']);
  Git(['commit', '--quiet', '-m', 'work on ' + AName]);
end;

function TMainFormSwitchingTests.Projects: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Form.Controller.Graph.ProjectCount - 1 do
    Result := Result + ExtractFileName(
      Form.Controller.Graph.Projects[Index].Path) + '|';
end;

function TMainFormSwitchingTests.Tabs: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Form.EditorTabs.Count - 1 do
    Result := Result + Form.EditorTabs.Caption(Index) + '|';
end;

function TMainFormSwitchingTests.HistoryIsWanted: Boolean;
begin
  Result := string.Join(',', Form.VcsDesk.HistoryFrame.Titles) = FWanted;
end;

procedure TMainFormSwitchingTests.AnotherProjectTakesThePlaceOfTheFirst;
begin
  MakeProject('alpha');
  MakeProject('beta');
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  AssertTrue(Form.OpenDocument(Root + 'alpha' + PathDelim +
    'alphaunit.pas'));
  Form.Poll;
  AssertEquals('alpha.lpr|alphaunit.pas|', Tabs);
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  Form.Poll;
  AssertEquals('its files are closed', 'beta.lpr|', Tabs);
  AssertEquals('and the project itself', 'beta.lpi|', Projects);
  AssertTrue('the window works in the new folder', SameFileName(
    ExcludeTrailingPathDelimiter(Form.WorkspaceRoot), Root + 'beta'));
end;

procedure TMainFormSwitchingTests.GitFollowsTheProject;
begin
  MakeProject('alpha');
  MakeRepository('alpha');
  MakeProject('beta');
  MakeRepository('beta');
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  FWanted := 'work on alpha';
  Run('workbench.sourcecontrol');
  PollFor('reading the first repository', @RepositoryIsRead);
  Run('workbench.git.history');
  PollFor('its history', @HistoryIsWanted);
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  AssertEquals('the old history is gone', 'beta.lpr|', Tabs);
  AssertEquals('with what it showed', 0,
    Length(Form.VcsDesk.HistoryFrame.Titles));
  PollFor('reading the other repository', @RepositoryIsRead);
  Run('workbench.git.history');
  FWanted := 'work on beta';
  PollFor('the history of the other', @HistoryIsWanted);
end;

procedure TMainFormSwitchingTests.TheFirstOneComesBackAsItWas;
begin
  MakeProject('alpha');
  MakeProject('beta');
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  AssertTrue(Form.OpenDocument(Root + 'alpha' + PathDelim +
    'alphaunit.pas'));
  Form.Poll;
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  Form.Poll;
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  Form.Poll;
  AssertEquals('alpha.lpr|alphaunit.pas|', Tabs);
  AssertEquals('alpha.lpi|', Projects);
end;

procedure TMainFormSwitchingTests.MarksBelongToTheirProject;
begin
  MakeProject('alpha');
  MakeProject('beta');
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  Form.Controller.ToggleBreakpoint(Root + 'alpha' + PathDelim +
    'alpha.lpr', 3);
  Form.Controller.Bookmarks.Put(Root + 'alpha' + PathDelim + 'alpha.lpr',
    2);
  Form.Controller.AddWatch('Count');
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  AssertEquals('no breakpoint of the other', 0,
    Length(Form.Controller.Breakpoints.All));
  AssertEquals('no bookmark', 0, Length(Form.Controller.Bookmarks.All));
  AssertEquals('no watch', 0, Length(Form.Controller.WatchList));
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  AssertEquals('they come back with it', 1,
    Length(Form.Controller.Breakpoints.All));
  AssertEquals(1, Length(Form.Controller.Bookmarks.All));
  AssertEquals(1, Length(Form.Controller.WatchList));
end;

procedure TMainFormSwitchingTests.UnsavedFilesCanKeepTheOldProject;
begin
  MakeProject('alpha');
  MakeProject('beta');
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  Form.Poll;
  Editor.TextInsertAtCarets('{new}', False, False, False);
  Form.Poll;
  Dialogs.UnsavedChoice := tucCancel;
  AssertFalse('it is not opened', Form.OpenDocument(LpiOf('beta')));
  AssertEquals('alpha.lpi|', Projects);
  AssertTrue('nothing is lost', Pos('{new}', EditorText) > 0);
  Dialogs.UnsavedChoice := tucDiscard;
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  AssertEquals('beta.lpi|', Projects);
end;

procedure TMainFormSwitchingTests.AProjectThatCannotBeReadChangesNothing;
begin
  MakeProject('alpha');
  AssertTrue(Form.OpenDocument(LpiOf('alpha')));
  MakeFile('broken/broken.lpi', '<CONFIG><Project');
  AssertFalse(Form.OpenDocument(LpiOf('broken')));
  Form.Poll;
  AssertEquals('alpha.lpi|', Projects);
  AssertEquals('alpha.lpr|', Tabs);
end;

procedure TMainFormSwitchingTests.FilesOpenedAloneStay;
begin
  MakeProject('beta');
  Open('alone.pas', 'unit alone;'#10);
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  Form.Poll;
  AssertEquals('they belong to no project', 'alone.pas|beta.lpr|', Tabs);
  AssertTrue('the folder is that of the project', SameFileName(
    ExcludeTrailingPathDelimiter(Form.WorkspaceRoot), Root + 'beta'));
end;

procedure TMainFormSwitchingTests.AProjectOfTheGroupIsOnlyActivated;
begin
  MakeGroup;
  AssertTrue(Form.OpenDocument(LpiOf('beta')));
  Form.Poll;
  AssertEquals('the group stays', 'alpha.lpi|beta.lpi|', Projects);
  AssertTrue(SameFileName(Form.Controller.ActiveProjectPath,
    LpiOf('beta')));
  AssertTrue(SameFileName(ExcludeTrailingPathDelimiter(
    Form.WorkspaceRoot), ExcludeTrailingPathDelimiter(Root)));
end;

procedure TMainFormSwitchingTests.AProjectOutsideClosesTheGroup;
begin
  MakeGroup;
  MakeProject('gamma');
  AssertTrue(Form.OpenDocument(LpiOf('gamma')));
  Form.Poll;
  AssertEquals('gamma.lpi|', Projects);
  AssertEquals('', Form.Controller.GroupPath);
end;

procedure TMainFormSwitchingTests.ANewProjectJoinsTheOpenGroup;
begin
  MakeGroup;
  MakeProject('gamma');
  Form.OpenCreatedProject(LpiOf('gamma'));
  Form.Poll;
  AssertEquals('alpha.lpi|beta.lpi|gamma.lpi|', Projects);
  AssertTrue('it is in the file', Pos('gamma/gamma.lpi', ReadTestFile(Root +
    'work.lpg')) > 0);
  AssertTrue('and the one to work on', SameFileName(
    Form.Controller.ActiveProjectPath, LpiOf('gamma')));
end;

function TMainFormSwitchingTests.RepositoryIsRead: Boolean;
begin
  Result := Command('workbench.git.history').Enabled;
end;

initialization
  RegisterTest(TMainFormSwitchingTests);
end.
