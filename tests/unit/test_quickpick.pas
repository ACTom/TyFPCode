unit test_quickpick;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.commandcenter,
  tyfpcode.app.quickpick, tyfpcode.build.platforms,
  tyfpcode.core.buildcontext, tyfpcode.core.listsurface,
  tyfpcode.ui.quickpickview, test_list_support;

type
  TQuickPickTests = class(TTestCase)
  private
    function CenterItem(AKind: TTyCenterItemKind; const AId, ATitle,
      ACategory: string): TTyCenterItem;
    function PickItem(const AId, ATitle, ADetail: string;
      AEnabled, ACurrent: Boolean): TTyPickItem;
    function IndexOfId(const AItems: TTyPickItems; const AId: string): Integer;
  published
    procedure CenterItemsKeepTheirOrder;
    procedure ADisabledItemCarriesItsReason;
    procedure QuickOpenKeepsOnlyFiles;
    procedure TheFilterIgnoresCase;
    procedure TheCurrentItemIsSelected;
    procedure ContextItemsListProjectsModesAndTargets;
    procedure ATypedTargetIsOffered;
    procedure LaunchItemsListStartupAndProfiles;
    procedure ToolchainItemsMarkTheBoundOne;
  end;

implementation

function TQuickPickTests.CenterItem(AKind: TTyCenterItemKind; const AId,
  ATitle, ACategory: string): TTyCenterItem;
begin
  Result := Default(TTyCenterItem);
  Result.Kind := AKind;
  Result.Id := AId;
  Result.Title := ATitle;
  Result.Category := ACategory;
  Result.Enabled := True;
end;

function TQuickPickTests.PickItem(const AId, ATitle, ADetail: string;
  AEnabled, ACurrent: Boolean): TTyPickItem;
begin
  Result := Default(TTyPickItem);
  Result.Id := AId;
  Result.Title := ATitle;
  Result.Detail := ADetail;
  Result.Enabled := AEnabled;
  Result.Current := ACurrent;
end;

function TQuickPickTests.IndexOfId(const AItems: TTyPickItems;
  const AId: string): Integer;
begin
  for Result := 0 to High(AItems) do
    if AItems[Result].Id = AId then
      Exit;
  Result := -1;
end;

procedure TQuickPickTests.CenterItemsKeepTheirOrder;
var
  Items: TTyCenterItems;
  Picks: TTyPickItems;
begin
  Items := nil;
  SetLength(Items, 4);
  Items[0] := CenterItem(cikCommand, 'workbench.build', 'Build', 'Build');
  Items[1] := CenterItem(cikDocument, 'C:\work\a.pas', 'C:\work\a.pas',
    'Document');
  Items[2] := CenterItem(cikDocumentSymbol, 'C:\work\a.pas', 'DoSave',
    'Document symbol');
  Items[2].Line := 12;
  Items[3] := CenterItem(cikSetting, 'setting:layout.bottom-page',
    'layout.bottom-page', 'Setting');
  Items[3].Detail := 'layout';
  Picks := CenterPickItems(Items);
  AssertEquals('one pick per item', 4, Length(Picks));
  AssertEquals('the command first', 'Build', Picks[0].Title);
  AssertEquals('then the document', 'C:\work\a.pas', Picks[1].Title);
  AssertEquals('then the symbol', 'DoSave', Picks[2].Title);
  AssertEquals('then the setting', 'layout.bottom-page', Picks[3].Title);
  AssertEquals('the id is the item''s', 'workbench.build', Picks[0].Id);
  AssertEquals('the tag is the item''s index', 2, Picks[2].Tag);
  AssertEquals('the category is the detail', 'Build', Picks[0].Detail);
  AssertEquals('a symbol adds its line, not its path', 'Document symbol:12',
    Picks[2].Detail);
  AssertEquals('a setting adds its group', 'Setting (layout)',
    Picks[3].Detail);
  AssertTrue('the kind picks the icon',
    (Picks[0].Icon <> '') and (Picks[0].Icon <> Picks[1].Icon));
  AssertTrue('an enabled item stays enabled', Picks[0].Enabled);
end;

procedure TQuickPickTests.ADisabledItemCarriesItsReason;
var
  Items: TTyCenterItems;
  Picks: TTyPickItems;
begin
  Items := nil;
  SetLength(Items, 1);
  Items[0] := CenterItem(cikCommand, 'workbench.build', 'Build', 'Build');
  Items[0].Enabled := False;
  Items[0].Reason := 'Open a document first.';
  Picks := CenterPickItems(Items);
  AssertEquals('the disabled command lists', 1, Length(Picks));
  AssertFalse('and stays disabled', Picks[0].Enabled);
  AssertEquals('its detail says why', 'Build - Open a document first.',
    Picks[0].Detail);
  AssertEquals('its title is unchanged', 'Build', Picks[0].Title);
end;

procedure TQuickPickTests.QuickOpenKeepsOnlyFiles;
var
  Items: TTyCenterItems;
  Picks: TTyPickItems;
begin
  Items := nil;
  SetLength(Items, 7);
  Items[0] := CenterItem(cikCommand, 'workbench.open', 'Open', 'File');
  Items[1] := CenterItem(cikDocument, 'a.pas', 'a.pas', 'Document');
  Items[2] := CenterItem(cikDocumentSymbol, 'a.pas', 'DoSave',
    'Document symbol');
  Items[3] := CenterItem(cikRecent, 'b.pas', 'b.pas', 'Recent');
  Items[4] := CenterItem(cikProjectFile, 'c.pas', 'c.pas', 'Project file');
  Items[5] := CenterItem(cikLayout, 'output', 'Output', 'Layout');
  Items[6] := CenterItem(cikWorkspaceFile, 'd.txt', 'd.txt',
    'Workspace file');
  Picks := QuickOpenPickItems(Items);
  AssertEquals('four files list', 4, Length(Picks));
  AssertEquals('the document', 'a.pas', Picks[0].Title);
  AssertEquals('the recent file', 'b.pas', Picks[1].Title);
  AssertEquals('the project file', 'c.pas', Picks[2].Title);
  AssertEquals('the workspace file', 'd.txt', Picks[3].Title);
  AssertEquals('the tag points back at the source item', 6, Picks[3].Tag);
end;

procedure TQuickPickTests.TheFilterIgnoresCase;
var
  Items: TTyPickItems;
  Kept: TTyPickItems;
begin
  Items := nil;
  SetLength(Items, 3);
  Items[0] := PickItem('build', 'Build', 'Build', True, False);
  Items[1] := PickItem('open', 'Open', 'File', True, False);
  Items[2] := PickItem('save', 'Save', 'File', True, False);
  Items[2].Tag := 2;
  Kept := FilterPickItems(Items, 'BUILD');
  AssertEquals('the title matches whatever its case', 1, Length(Kept));
  AssertEquals('Build', Kept[0].Title);
  Kept := FilterPickItems(Items, 'file');
  AssertEquals('the detail matches too', 2, Length(Kept));
  AssertEquals('in order', 'Open', Kept[0].Title);
  AssertEquals('the tag survives the filter', 2, Kept[1].Tag);
  AssertEquals('an empty query keeps every item', 3,
    Length(FilterPickItems(Items, '')));
  AssertEquals('nothing matches', 0,
    Length(FilterPickItems(Items, 'zzz')));
end;

procedure TQuickPickTests.TheCurrentItemIsSelected;
var
  Chosen: TTyPickItem;
  Items: TTyPickItems;
  Surface: TRecordingListSurface;
  SurfaceRef: ITyListSurface;
  View: TTyQuickPickView;
begin
  Surface := TRecordingListSurface.Create;
  SurfaceRef := Surface;
  View := TTyQuickPickView.Create(SurfaceRef);
  try
    Items := nil;
    SetLength(Items, 3);
    Items[0] := PickItem('debug', 'Debug', 'Build mode', True, False);
    Items[1] := PickItem('release', 'Release', 'Build mode', True, True);
    Items[2] := PickItem('target', 'x86_64-win64', 'Target', True, False);
    Items[0].Icon := 'settings';
    View.Render(Items);
    AssertEquals('every item is a row', 3, Surface.Count);
    AssertEquals('the title is the first column', 'Debug',
      Surface.TextOf(0, 0));
    AssertEquals('the detail is the second', 'Build mode',
      Surface.TextOf(0, 1));
    AssertEquals('the icon reaches the row', 'settings', Surface.IconOf(0));
    AssertEquals('the current item is selected', 1, Surface.Selected);
    AssertTrue('so it is the one chosen', View.TrySelected(Chosen));
    AssertEquals('release', Chosen.Id);
    Items[0].Enabled := False;
    Items[1].Current := False;
    View.Render(Items);
    AssertFalse('a disabled item is drawn disabled', Surface.EnabledOf(0));
    AssertEquals('without a current item the first enabled one is selected',
      1, Surface.Selected);
    AssertTrue('an id selects its row', View.TrySelectId('target'));
    AssertEquals('the target row', 2, Surface.Selected);
    View.Render(nil);
    AssertEquals('no items, no rows', 0, Surface.Count);
    AssertFalse('and nothing to choose', View.TrySelected(Chosen));
  finally
    View.Free;
    SurfaceRef := nil;
  end;
end;

function Offered: TTyPlatforms;
begin
  SetLength(Result, 2);
  Result[0].Cpu := 'x86_64';
  Result[0].Os := 'win64';
  Result[1].Cpu := 'i386';
  Result[1].Os := 'linux';
end;

procedure TQuickPickTests.ContextItemsListProjectsModesAndTargets;
var
  Items: TTyPickItems;
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  Items := BuildContextPickItems(['C:\w\alpha.lpi', 'C:\w\beta.lpi'],
    'C:\w\beta.lpi', ['Debug', 'Release'], 'Release', Offered, Target, '');
  AssertTrue('the first project lists', IndexOfId(Items, 'project:C:\w\alpha.lpi') >= 0);
  AssertEquals('the second project is current', True,
    Items[IndexOfId(Items, 'project:C:\w\beta.lpi')].Current);
  AssertEquals('the first project is not', False,
    Items[IndexOfId(Items, 'project:C:\w\alpha.lpi')].Current);
  AssertEquals('a project reads Activate', 'Activate',
    Items[IndexOfId(Items, 'project:C:\w\alpha.lpi')].Detail);
  AssertEquals('a project is titled by its file', 'alpha.lpi',
    Items[IndexOfId(Items, 'project:C:\w\alpha.lpi')].Title);
  AssertTrue('the project default mode lists', IndexOfId(Items, 'mode:') >= 0);
  AssertEquals('the default mode is not current while a mode is', False,
    Items[IndexOfId(Items, 'mode:')].Current);
  AssertEquals('the debug mode lists', 'Build mode',
    Items[IndexOfId(Items, 'mode:Debug')].Detail);
  AssertEquals('the active mode is current', True,
    Items[IndexOfId(Items, 'mode:Release')].Current);
  AssertEquals('the default target is current without one', True,
    Items[IndexOfId(Items, 'target:')].Current);
  AssertEquals('a target reads Target', 'Target',
    Items[IndexOfId(Items, 'target:x86_64-win64')].Detail);
  AssertEquals('by the name people know', 'Windows 64-bit',
    Items[IndexOfId(Items, 'target:x86_64-win64')].Title);
  AssertEquals('what has no compiler is not offered', -1,
    IndexOfId(Items, 'target:aarch64-darwin'));
  Target.TargetCpu := 'i386';
  Target.TargetOs := 'linux';
  Items := BuildContextPickItems([], '', [], '', Offered, Target,
    '');
  AssertEquals('the active target is current', True,
    Items[IndexOfId(Items, 'target:i386-linux')].Current);
  AssertEquals('so the default is not', False,
    Items[IndexOfId(Items, 'target:')].Current);
  Items := BuildContextPickItems([], '', ['Debug'], '', Offered, Target,
    '');
  AssertEquals('with no mode active the default mode is current', True,
    Items[IndexOfId(Items, 'mode:')].Current);
end;

procedure TQuickPickTests.ATypedTargetIsOffered;
var
  Items: TTyPickItems;
  Target: TTyBuildTarget;
begin
  Target := Default(TTyBuildTarget);
  Items := BuildContextPickItems([], '', [], '', Offered, Target,
    'riscv64-linux');
  AssertTrue('the typed target lists',
    IndexOfId(Items, 'target:riscv64-linux') >= 0);
  AssertEquals('under Target', 'Target',
    Items[IndexOfId(Items, 'target:riscv64-linux')].Detail);
  Items := BuildContextPickItems([], '', [], '', Offered, Target,
    'hello');
  AssertEquals('a word adds nothing', 4, Length(Items));
  Items := BuildContextPickItems([], '', [], '', Offered, Target,
    'i386-linux');
  AssertEquals('a listed target is not offered twice', 4, Length(Items));
  Items := BuildContextPickItems([], '', [], '', Offered, Target,
    'a-b-c');
  AssertEquals('three parts add nothing', 4, Length(Items));
  Items := BuildContextPickItems([], '', [], '', Offered, Target,
    '-linux');
  AssertEquals('a missing cpu adds nothing', 4, Length(Items));
end;

procedure TQuickPickTests.LaunchItemsListStartupAndProfiles;
var
  Items: TTyPickItems;
begin
  Items := LaunchPickItems(['C:\w\alpha.lpi', 'C:\w\beta.lpi'],
    'C:\w\alpha.lpi', ['debug-run', 'release-run'], 'release-run');
  AssertEquals('two projects and two profiles', 4, Length(Items));
  AssertEquals('startup:C:\w\alpha.lpi', Items[0].Id);
  AssertEquals('Startup project', Items[0].Detail);
  AssertEquals('the startup project is current', True, Items[0].Current);
  AssertEquals('the other is not', False, Items[1].Current);
  AssertEquals('profile:debug-run', Items[2].Id);
  AssertEquals('Launch profile', Items[2].Detail);
  AssertEquals('the active profile is current', True, Items[3].Current);
  AssertEquals('the other profile is not', False, Items[2].Current);
end;

procedure TQuickPickTests.ToolchainItemsMarkTheBoundOne;
var
  Items: TTyPickItems;
begin
  Items := ToolchainPickItems(['fpc-3.2.2', 'fpc-3.2.0'], 'fpc-3.2.0');
  AssertEquals('two toolchains', 2, Length(Items));
  AssertEquals('toolchain:fpc-3.2.2', Items[0].Id);
  AssertEquals('Toolchain', Items[0].Detail);
  AssertEquals('the bound one is current', True, Items[1].Current);
  AssertEquals('the other is not', False, Items[0].Current);
  Items := ToolchainPickItems(['fpc-3.2.2'], 'gone');
  AssertEquals('a bound id the registry lacks stays inspectable', 2,
    Length(Items));
  AssertEquals('and current', True, Items[1].Current);
end;

initialization
  RegisterTest(TQuickPickTests);

end.
