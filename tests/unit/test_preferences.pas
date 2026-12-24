unit test_preferences;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.options,
  tyfpcode.core.settings, tyfpcode.app.preferences;

type
  TPreferenceTests = class(TTestCase)
  private
    FChanged: string;
    FPreferences: TTyPreferences;
    FRoot: string;
    FSettings: TTyUserSettings;
    FStore: ITyOptionStore;
    procedure NoteChange(const AId: string);
    procedure Restart;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EveryFileOptionKeepsItsFilter;
    procedure EverySettingHasAPageAndAValidDefault;
    procedure ADefaultIsNotWritten;
    procedure AValueComesBackAfterARestart;
    procedure WhatIsOutsideTheLimitsIsRefused;
    procedure RubbishInTheFileCountsAsTheDefault;
    procedure AListIsKeptOnOneLine;
    procedure TheOptionsOfTheDesignerShareTheirOldPlace;
    procedure AChangeIsToldOnce;
    procedure AnUnknownSettingIsAnError;
    procedure WordsFindASetting;
    procedure ALazarusFolderWithoutLazbuildIsTold;
  end;

implementation

uses
  test_support;

procedure TPreferenceTests.EveryFileOptionKeepsItsFilter;
const
  Many = 200;
var
  Book: TTyOptionBook;
  Index: Integer;
begin
  Book := TTyOptionBook.Create;
  try
    for Index := 0 to Many - 1 do
      Book.FileName('file' + IntToStr(Index), 'A file', '',
        'Filter ' + IntToStr(Index));
    for Index := 0 to Many - 1 do
      AssertEquals('Filter ' + IntToStr(Index), Book.Options[Index].Filter);
  finally
    Book.Free;
  end;
end;

procedure TPreferenceTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-preferences-');
  Restart;
end;

procedure TPreferenceTests.TearDown;
var
  FailedPath: string;
begin
  FStore := nil;
  FSettings.Free;
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

procedure TPreferenceTests.NoteChange(const AId: string);
begin
  FChanged := FChanged + AId + ';';
end;

procedure TPreferenceTests.Restart;
begin
  if Assigned(FSettings) then
    FSettings.Save;
  FStore := nil;
  FreeAndNil(FSettings);
  FSettings := TTyUserSettings.Create(FRoot);
  FSettings.Load;
  FPreferences := TTyPreferences.Create(FSettings, ['cmd', 'pwsh']);
  FPreferences.OnChange := @NoteChange;
  FStore := FPreferences;
end;

procedure TPreferenceTests.EverySettingHasAPageAndAValidDefault;
var
  Found: Boolean;
  Ids: TStringList;
  Option: TTyOption;
  Page: TTyOptionPage;
  Reason: string;
begin
  Ids := TStringList.Create;
  try
    for Option in FStore.Options do
    begin
      Found := False;
      for Page in FStore.Pages do
        Found := Found or (Page.Id = Option.Page);
      AssertTrue(Option.Id + ' is on a page', Found);
      AssertTrue(Option.Id + ' has a title', Option.Title <> '');
      AssertTrue('its default is allowed: ' + Option.Id,
        CheckOption(Option, Option.Default, Reason));
      AssertEquals(Option.Id + ' is new', -1, Ids.IndexOf(Option.Id));
      Ids.Add(Option.Id);
      AssertEquals('it has its default', Option.Default,
        FStore.Value(Option.Id));
      AssertTrue(FStore.IsDefault(Option.Id));
    end;
  finally
    Ids.Free;
  end;
end;

procedure TPreferenceTests.ADefaultIsNotWritten;
begin
  FPreferences.Put(PrefFontSize, '14');
  AssertEquals('14', FSettings.Values[PrefFontSize]);
  FPreferences.Put(PrefFontSize, '10');
  AssertEquals('the default leaves no line', '',
    FSettings.Values[PrefFontSize]);
  FPreferences.Toggle(PrefMinimap);
  FPreferences.Reset(PrefMinimap);
  AssertEquals('', FSettings.Values[PrefMinimap]);
end;

procedure TPreferenceTests.AValueComesBackAfterARestart;
begin
  FPreferences.Put(PrefFontSize, '14');
  FPreferences.Put(PrefWrap, WrapAtMargin);
  FPreferences.Put(PrefPairs, OptionOff);
  Restart;
  AssertEquals(14, FPreferences.Number(PrefFontSize));
  AssertEquals(WrapAtMargin, FPreferences.Value(PrefWrap));
  AssertFalse(FPreferences.Flag(PrefPairs));
  AssertFalse('it is marked as changed', FPreferences.IsDefault(PrefPairs));
end;

procedure TPreferenceTests.WhatIsOutsideTheLimitsIsRefused;
var
  Reason: string;
begin
  AssertFalse(FPreferences.SetValue(PrefFontSize, '400', Reason));
  AssertEquals('Type a number between 6 and 48.', Reason);
  AssertFalse(FPreferences.SetValue(PrefFontSize, 'big', Reason));
  AssertEquals('Type a whole number.', Reason);
  AssertFalse(FPreferences.SetValue(PrefWrap, 'sometimes', Reason));
  AssertEquals('Choose one of the values offered.', Reason);
  AssertFalse(FPreferences.SetValue(PrefLazarusFolder, FRoot + 'nowhere',
    Reason));
  AssertEquals('There is no such folder.', Reason);
  AssertEquals('the last good value stays', 10,
    FPreferences.Number(PrefFontSize));
  AssertEquals('and nothing was told', '', FChanged);
end;

procedure TPreferenceTests.RubbishInTheFileCountsAsTheDefault;
begin
  FSettings.Values[PrefFontSize] := '4000';
  FSettings.Values[PrefWrap] := 'sometimes';
  FSettings.Values[PrefPairs] := 'maybe';
  AssertEquals(10, FPreferences.Number(PrefFontSize));
  AssertEquals(WrapOff, FPreferences.Value(PrefWrap));
  AssertTrue(FPreferences.Flag(PrefPairs));
end;

procedure TPreferenceTests.AListIsKeptOnOneLine;
begin
  FPreferences.Put(PrefCrossCompilers, 'C:\a\ppc386.exe'#10'D:\b c\fpc.exe');
  AssertEquals('C:\a\ppc386.exe;D:\b c\fpc.exe', FSettings.CrossCompilers);
  Restart;
  AssertEquals('C:\a\ppc386.exe'#10'D:\b c\fpc.exe',
    FPreferences.Value(PrefCrossCompilers));
end;

procedure TPreferenceTests.TheOptionsOfTheDesignerShareTheirOldPlace;
begin
  AssertTrue(FPreferences.Flag(PrefDesignGrid));
  FPreferences.Put(PrefDesignGridSize, '12');
  AssertEquals('the others keep their defaults', '1,1,1,12,0,0,1',
    FSettings.DesignOptions);
  FSettings.DesignOptions := '0,1,0,8,1,1';
  AssertFalse('an older file is read', FPreferences.Flag(PrefDesignGrid));
  AssertFalse(FPreferences.Flag(PrefDesignSnapGuides));
  AssertTrue('what it lacks has its default',
    FPreferences.Flag(PrefDesignIcons));
  FPreferences.Put(PrefDesignGrid, OptionOn);
  AssertEquals('the sides of the windows stay', '1,1,0,8,1,1,1',
    FSettings.DesignOptions);
end;

procedure TPreferenceTests.AChangeIsToldOnce;
var
  Before: Integer;
begin
  Before := FStore.Revision;
  FPreferences.Put(PrefMinimap, OptionOn);
  FPreferences.Put(PrefMinimap, OptionOn);
  AssertEquals(PrefMinimap + ';', FChanged);
  AssertEquals(Before + 1, FStore.Revision);
end;

procedure TPreferenceTests.AnUnknownSettingIsAnError;
begin
  try
    FPreferences.Value('no.such');
    Fail('refused');
  except
    on E: EArgumentException do
      AssertEquals('There is no setting no.such', E.Message);
  end;
end;

procedure TPreferenceTests.WordsFindASetting;
var
  Option: TTyOption;
  Found: string;
begin
  Found := '';
  for Option in FStore.Options do
    if OptionMatches(Option, 'BRACKET close') then
      Found := Found + Option.Id + ';';
  AssertEquals(PrefPairs + ';', Found);
end;

procedure TPreferenceTests.ALazarusFolderWithoutLazbuildIsTold;
var
  Folder: string;
begin
  AssertEquals('', FPreferences.Remark(PrefLazarusFolder));
  Folder := IncludeTrailingPathDelimiter(FRoot) + 'lazarus';
  AssertTrue(ForceDirectories(Folder));
  FPreferences.Put(PrefLazarusFolder, Folder);
  AssertEquals('(not used: there is no lazbuild in it)',
    FPreferences.Remark(PrefLazarusFolder));
  WriteTestFile(IncludeTrailingPathDelimiter(Folder) + LazbuildProgram,
    'x');
  AssertEquals('', FPreferences.Remark(PrefLazarusFolder));
end;

initialization
  RegisterTest(TPreferenceTests);

end.
