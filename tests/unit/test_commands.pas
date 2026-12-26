unit test_commands;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.commandcenter, tyfpcode.app.commands,
  tyfpcode.app.keybindings, tyfpcode.app.keychords, tyfpcode.app.menumodel;

type
  TWorkbenchCommandTests = class(TTestCase)
  published
    procedure EveryCommandIsListedOnce;
    procedure EveryDefaultKeyIsAChordOfItsOwn;
    procedure TheMenuNamesRegisteredCommandsOnly;
    procedure TheMenuOpensAndClosesInPairs;
    procedure NoMenuBeginsOrEndsWithALine;
    procedure ACommandWithoutAMenuIsKnownByName;
  end;

implementation

procedure TWorkbenchCommandTests.EveryCommandIsListedOnce;
var
  Known: TStringList;
  Spec: TTyCommandSpec;
begin
  Known := TStringList.Create;
  try
    Known.Sorted := True;
    for Spec in WorkbenchCommands do
    begin
      AssertEquals(Spec.Id + ' is new', -1, Known.IndexOf(Spec.Id));
      AssertTrue(Spec.Id + ' has a title', Spec.Title <> '');
      AssertTrue(Spec.Id + ' has a category', Spec.Category <> '');
      Known.Add(Spec.Id);
    end;
    AssertTrue('there are many', Known.Count > 90);
  finally
    Known.Free;
  end;
end;

procedure TWorkbenchCommandTests.EveryDefaultKeyIsAChordOfItsOwn;
var
  Chord: string;
  Conflict: TTyConflict;
  Keys: TTyKeybindingRegistry;
  Spec: TTyCommandSpec;
begin
  for Spec in WorkbenchCommands do
    for Chord in Spec.Keys.Split(['|']) do
      if Chord <> '' then
        AssertEquals('the key of ' + Spec.Id, Chord, NormalChord(Chord));
  Keys := TTyKeybindingRegistry.Create;
  try
    RegisterWorkbenchKeys(Keys);
    for Conflict in Keys.ListConflicts do
      Fail(Conflict.Chord + ' is bound to ' + Conflict.WinnerId + ' and ' +
        Conflict.LoserId);
    AssertEquals('Ctrl+S', Keys.ChordOf('workbench.save'));
  finally
    Keys.Free;
  end;
end;

procedure TWorkbenchCommandTests.TheMenuNamesRegisteredCommandsOnly;
var
  Entry: TTyMenuEntry;
  Item: TTyCenterItem;
  Registry: TTyCommandRegistry;
begin
  Registry := TTyCommandRegistry.Create;
  try
    RegisterWorkbenchCommands(Registry);
    for Entry in Concat(WorkbenchMenu, EditorMenu) do
      if Entry.Part = mpCommand then
        AssertTrue(Entry.Id + ' is registered',
          Registry.TryFind(Entry.Id, Item));
  finally
    Registry.Free;
  end;
end;

procedure TWorkbenchCommandTests.TheMenuOpensAndClosesInPairs;
var
  Depth, Tops: Integer;
  Entry: TTyMenuEntry;
begin
  Depth := 0;
  Tops := 0;
  for Entry in WorkbenchMenu do
    case Entry.Part of
      mpOpen:
        begin
          AssertTrue('a menu has a title', Entry.Title <> '');
          if Depth = 0 then
          begin
            Inc(Tops);
            AssertEquals('a menu of the bar has a key of its own', 1,
              Pos('&', Entry.Title));
          end;
          Inc(Depth);
        end;
      mpClose:
        Dec(Depth);
    else
      AssertTrue('an entry is in a menu', Depth > 0);
    end;
  AssertEquals('every menu is closed', 0, Depth);
  AssertEquals('nine menus', 9, Tops);
end;

procedure TWorkbenchCommandTests.NoMenuBeginsOrEndsWithALine;
var
  Before: TTyMenuPart;
  Entry: TTyMenuEntry;
begin
  Before := mpClose;
  for Entry in WorkbenchMenu do
  begin
    if Entry.Part = mpSeparator then
      AssertTrue('a line comes after an entry',
        not (Before in [mpOpen, mpSeparator]));
    if Entry.Part = mpClose then
      AssertTrue('and before one', Before <> mpSeparator);
    Before := Entry.Part;
  end;
end;

procedure TWorkbenchCommandTests.ACommandWithoutAMenuIsKnownByName;
const
  OutsideTheMenu: array[0..7] of string = ('workbench.keepmine',
    'workbench.mergefromdisk', 'workbench.activitybar',
    'workbench.operations', 'workbench.buildcontext',
    'workbench.bindtoolchain', 'workbench.relaunch',
    'workbench.debug.stop');
var
  Entry: TTyMenuEntry;
  Outside, Shown: TStringList;
  Name: string;
  Spec: TTyCommandSpec;
begin
  Outside := TStringList.Create;
  Shown := TStringList.Create;
  try
    for Name in OutsideTheMenu do
      Outside.Add(Name);
    for Entry in WorkbenchMenu do
      if Entry.Part = mpCommand then
        Shown.Add(Entry.Id);
    for Spec in WorkbenchCommands do
      if Outside.IndexOf(Spec.Id) < 0 then
        AssertTrue(Spec.Id + ' has a place in the menu',
          Shown.IndexOf(Spec.Id) >= 0)
      else
        AssertEquals(Spec.Id + ' is not in the menu', -1,
          Shown.IndexOf(Spec.Id));
  finally
    Shown.Free;
    Outside.Free;
  end;
end;

initialization
  RegisterTest(TWorkbenchCommandTests);

end.
