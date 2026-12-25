unit test_symbolindex;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.symbolindex,
  test_support;

type
  TSymbolIndexTests = class(TTestCase)
  private
    FFolder: string;
    FIndex: TTySymbolIndex;
    procedure Await(ALibraryToo: Boolean = False);
    procedure Give(const AName, AText: string);
    function Found(const AQuery: string): string;
    function Offered(const AOffers: TTyUnitOffers): string;
    function SearchingMs: Int64;
    procedure ReadFolder;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheBestMatchComesFirst;
    procedure ADotLooksInsideAClass;
    procedure OnlyChangedFilesAreReadAgain;
    procedure AnIncludedPartCountsForItsUnit;
    procedure AnOpenDocumentCountsInsteadOfItsFile;
    procedure UnitsAreFoundByWhatTheyDeclare;
    procedure UnitsAreFoundByTheirName;
    procedure TheLibraryIsKeptOnDisk;
    procedure PropertiesComeFromTheUnitOfTheirClass;
    procedure ASpoiledCacheIsReadAnew;
    procedure LowerCaseUnitsAreSpelledAsTheyAreUsed;
    procedure AFileThatGoesTakesItsSymbolsAlong;
    procedure SearchingOurOwnUnitsIsQuick;
  end;

implementation

const
  WaitMs = 10000;

procedure TSymbolIndexTests.SetUp;
begin
  FFolder := IncludeTrailingPathDelimiter(CreateTestDirectory('symbolindex'));
  FIndex := TTySymbolIndex.Create(FFolder + 'cache' + PathDelim + 'units');
end;

procedure TSymbolIndexTests.TearDown;
var
  Reason: string;
begin
  FreeAndNil(FIndex);
  AssertTrue('the test tree is removed',
    RemoveTestTree(FFolder, GetTickCount64 + 5000, Reason));
end;

procedure TSymbolIndexTests.Await(ALibraryToo: Boolean);
var
  Since: QWord;
begin
  Since := GetTickCount64;
  repeat
    FIndex.Poll;
    if not FIndex.IsReading and
      (not ALibraryToo or not FIndex.LibraryIsReading) then
      Exit;
    Sleep(2);
  until GetTickCount64 > Since + WaitMs;
  Fail('the index was not read in time');
end;

procedure TSymbolIndexTests.Give(const AName, AText: string);
begin
  ForceDirectories(ExtractFileDir(FFolder + AName));
  WriteTestFile(FFolder + AName, AText);
end;

procedure TSymbolIndexTests.ReadFolder;
begin
  FIndex.SetWorkspace([UnitSource(FFolder, '', '')]);
  Await;
end;

function TSymbolIndexTests.Found(const AQuery: string): string;
var
  Symbol: TTyFoundSymbol;
begin
  Result := '';
  for Symbol in FIndex.Find(AQuery) do
  begin
    if Result <> '' then
      Result := Result + ' ';
    if Symbol.Owner <> '' then
      Result := Result + Symbol.Owner + '.';
    Result := Result + Format('%s@%s:%d', [Symbol.Name,
      ExtractFileName(Symbol.Path), Symbol.Line]);
  end;
end;

function TSymbolIndexTests.Offered(const AOffers: TTyUnitOffers): string;
var
  Offer: TTyUnitOffer;
begin
  Result := '';
  for Offer in AOffers do
    Result := Trim(Result + ' ' + Offer.Name);
end;

procedure TSymbolIndexTests.TheBestMatchComesFirst;
begin
  Give('one.pas', 'unit one; interface'#10'procedure ReadFileNow;'#10 +
    'procedure ReadFile;'#10'procedure RunForms;'#10 +
    'procedure Spreadfile;'#10'implementation'#10'end.');
  ReadFolder;
  AssertEquals('start, humps, middle; the shorter first',
    'ReadFile@one.pas:3 ReadFileNow@one.pas:2 Spreadfile@one.pas:5',
    Found('readf'));
  AssertEquals('humps', 'ReadFile@one.pas:3 RunForms@one.pas:4 ' +
    'ReadFileNow@one.pas:2', Found('rf'));
  AssertEquals('nothing typed, nothing found', '', Found(' '));
end;

procedure TSymbolIndexTests.ADotLooksInsideAClass;
begin
  Give('one.pas', 'unit one; interface'#10'type'#10'TShape = class'#10 +
    'procedure Draw;'#10'end;'#10'TOther = class'#10'procedure Draw;'#10 +
    'end;'#10'procedure Draw;'#10'implementation'#10'end.');
  ReadFolder;
  AssertEquals('of that class', 'TShape.Draw@one.pas:4', Found('tsh.dr'));
  AssertEquals('of the unit', 'Draw@one.pas:9', Found('one.draw'));
  AssertEquals('all of a class', 'TOther.Draw@one.pas:7', Found('other.'));
end;

procedure TSymbolIndexTests.OnlyChangedFilesAreReadAgain;
begin
  Give('one.pas', 'unit one; interface procedure One; implementation end.');
  Give('two.pas', 'unit two; interface procedure Two; implementation end.');
  ReadFolder;
  AssertEquals('both are read', 2, FIndex.ReadCount);
  Give('two.pas', 'unit two; interface procedure Three; implementation '
    + 'end.');
  FIndex.RefreshWorkspace;
  Await;
  AssertEquals('then the changed one', 3, FIndex.ReadCount);
  AssertEquals('it counts', 'Three@two.pas:1', Found('three'));
  AssertEquals('the other stays', 'one@one.pas:1 One@one.pas:1',
    Found('one'));
end;

function TSymbolIndexTests.SearchingMs: Int64;
var
  Found_, Index: Integer;
  Since: QWord;
begin
  Since := GetTickCount64;
  Found_ := 0;
  for Index := 1 to 10 do
    Inc(Found_, Length(FIndex.Find('t')));
  Result := (GetTickCount64 - Since) div 10;
  AssertEquals('a full list each time', 10 * SymbolLimit, Found_);
end;

procedure TSymbolIndexTests.SearchingOurOwnUnitsIsQuick;
const
  Folders: array[0..8] of string = ('src/core', 'src/app', 'src/ui',
    'src/lang', 'src/term', 'src/vcs', 'src/design', 'tests/unit', 'ide');
var
  Index: Integer;
  Sources: TTyUnitSources;
  Spent: Int64;
begin
  Sources := nil;
  SetLength(Sources, Length(Folders));
  for Index := 0 to High(Folders) do
    Sources[Index] := UnitSource(IncludeTrailingPathDelimiter(
      RepositoryRoot) + SetDirSeparators(Folders[Index]), '', '');
  FIndex.SetWorkspace(Sources);
  Await;
  AssertTrue('hundreds of units: ' + IntToStr(FIndex.ReadCount),
    FIndex.ReadCount > 250);
  Spent := FastestMs(@SearchingMs, 60);
  AssertTrue(Format('a search takes %d ms', [Spent]), Spent < 60);
end;

procedure TSymbolIndexTests.AFileThatGoesTakesItsSymbolsAlong;
begin
  Give('one.pas', 'unit one; interface procedure Lone; implementation end.');
  ReadFolder;
  AssertEquals('it is there', 'Lone@one.pas:1', Found('lone'));
  DeleteFile(FFolder + 'one.pas');
  FIndex.RefreshWorkspace;
  Await;
  AssertEquals('it is gone', '', Found('lone'));
end;

procedure TSymbolIndexTests.AnIncludedPartCountsForItsUnit;
begin
  Give('one.pas', 'unit one; interface'#10'{$I part.inc}'#10 +
    'implementation'#10'end.');
  Give('parts/part.inc', #10'procedure Inside;'#10);
  FIndex.SetWorkspace([UnitSource(FFolder, '', FFolder + 'nowhere;' +
    FFolder + 'parts'), UnitSource(FFolder + 'nowhere', '', '')]);
  Await;
  AssertEquals('at its own place', 'Inside@part.inc:2', Found('inside'));
  AssertEquals('of the unit', 'one',
    Offered(FIndex.UnitsDeclaring('inside')));
  Give('parts/part.inc', 'procedure InsideMore;'#10);
  FIndex.RefreshWorkspace;
  Await;
  AssertEquals('a changed part is read again', 'InsideMore@part.inc:1',
    Found('inside'));
end;

procedure TSymbolIndexTests.AnOpenDocumentCountsInsteadOfItsFile;
var
  Since: QWord;

  procedure Show(const AText: UnicodeString; AOpen: Boolean = True);
  begin
    Since := GetTickCount64;
    repeat
      FIndex.BeginDocuments;
      if AOpen then
        FIndex.NoteDocument(FFolder + 'one.pas', AText);
      FIndex.EndDocuments;
      FIndex.Poll;
      Sleep(2);
    until GetTickCount64 > Since + 2 * DocumentRestMs;
  end;

const
  Edited: UnicodeString =
    'unit one; interface uses Two; procedure Typed; implementation end.';
begin
  Give('one.pas', 'unit one; interface procedure Saved; implementation '
    + 'end.');
  ReadFolder;
  Show(Edited);
  AssertEquals('what was typed', 'Typed@one.pas:1', Found('typed'));
  AssertEquals('not what was saved', '', Found('saved'));
  AssertEquals('it names what it uses', 'Two',
    string.Join(' ', FIndex.UsedBy(FFolder + 'one.pas')));
  Show('', False);
  AssertEquals('closed, the file counts', 'Saved@one.pas:1',
    Found('saved'));
end;

procedure TSymbolIndexTests.UnitsAreFoundByWhatTheyDeclare;
begin
  Give('one.pas', 'unit one; interface type TInk = (inRed); implementation '
    + 'procedure Hidden; begin end; end.');
  Give('app.lpr', 'program app; type TInk = Integer; begin end.');
  Give('lib/inks.pas', 'unit Inks; interface type TInk = class '
    + 'procedure Dry; end; implementation end.');
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', '', '')]);
  ReadFolder;
  Await(True);
  AssertEquals('the workspace first, no program', 'one Inks',
    Offered(FIndex.UnitsDeclaring('TINK')));
  AssertEquals('a value of an enumeration', 'one',
    Offered(FIndex.UnitsDeclaring('inRed')));
  AssertEquals('not what is hidden', '',
    Offered(FIndex.UnitsDeclaring('Hidden')));
  AssertEquals('not a member', '', Offered(FIndex.UnitsDeclaring('Dry')));
  AssertEquals('no part of a name', '',
    Offered(FIndex.UnitsDeclaring('TIn')));
end;

procedure TSymbolIndexTests.UnitsAreFoundByTheirName;
begin
  Give('one.pas', 'unit My.Classes; interface implementation end.');
  Give('lib/classes.pp', 'unit Classes; interface implementation end.');
  Give('lib/other.pp', 'unit Other; interface implementation end.');
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', 'classes.pp;other.pp;' +
    'missing.pp', '')]);
  ReadFolder;
  Await(True);
  AssertEquals('by what is typed', 'Classes My.Classes',
    Offered(FIndex.UnitsMatching('cla')));
  AssertEquals('all of them, the workspace first', 'My.Classes Classes ' +
    'Other',
    Offered(FIndex.UnitsMatching('')));
end;

procedure TSymbolIndexTests.TheLibraryIsKeptOnDisk;
begin
  Give('lib/a.pas', 'unit A; interface const Kept = 1; implementation end.');
  Give('lib/b.pas', 'program b; begin end.');
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', '', '')]);
  Await(True);
  AssertEquals('both are read', 2, FIndex.ReadCount);
  FreeAndNil(FIndex);
  FIndex := TTySymbolIndex.Create(FFolder + 'cache' + PathDelim + 'units');
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', '', '')]);
  Await(True);
  AssertEquals('the next start reads none', 0, FIndex.ReadCount);
  AssertEquals('and knows the same', 'A',
    Offered(FIndex.UnitsDeclaring('kept')));
end;

procedure TSymbolIndexTests.PropertiesComeFromTheUnitOfTheirClass;
var
  Classes_: TTyClassPlaces;
  Told: TTyClassesProperties;
  Since: QWord;
begin
  Give('main.lpr', 'program Main; type TD = class(TA) property Mine: Byte ' +
    'read FMine; end; begin end.');
  Give('lib/a.pas', 'unit A; interface {$I part.inc} implementation end.');
  Give('inc/part.inc', 'type TA = class property Far: Integer read ' +
    'GetFar; end; TB = class property Other: Integer read FOther; end;');
  FIndex.SetWorkspace([UnitSource(FFolder, 'main.lpr', '')]);
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', '', FFolder + 'inc')]);
  Await(True);
  SetLength(Classes_, 3);
  Classes_[0].Name := 'TD';
  Classes_[0].UnitName := 'MAIN';
  Classes_[1].Name := 'TA';
  Classes_[1].UnitName := 'A';
  Classes_[2].Name := 'TObject';
  Classes_[2].UnitName := 'System';
  FIndex.AskProperties(Classes_);
  Since := GetTickCount64;
  while not FIndex.TakeProperties(Told) and
    (GetTickCount64 < Since + WaitMs) do
    Sleep(2);
  AssertEquals('one answer for each class', 3, Length(Told));
  AssertEquals('TD', Told[0].Name);
  AssertEquals('Mine', Told[0].Properties[0].Name);
  AssertEquals('only its own', 1, Length(Told[1].Properties));
  AssertEquals('from an included file', 'GetFar',
    Told[1].Properties[0].Reader);
  AssertEquals('an unknown unit has none', 0, Length(Told[2].Properties));
  AssertFalse(FIndex.PropertiesPending);
end;

procedure TSymbolIndexTests.ASpoiledCacheIsReadAnew;
begin
  Give('lib/a.pas', 'unit A; interface const Kept = 1; implementation end.');
  Give('cache/units', 'tyfpcode-units 1'#13'x'#9#13#0#13'some');
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', '', '')]);
  Await(True);
  AssertEquals('it is known all the same', 'A',
    Offered(FIndex.UnitsDeclaring('kept')));
end;

procedure TSymbolIndexTests.LowerCaseUnitsAreSpelledAsTheyAreUsed;
begin
  Give('lib/sysutils.pp', 'unit sysutils; interface implementation end.');
  Give('lib/a.pas', 'unit a; interface uses SysUtils; implementation end.');
  Give('lib/b.pas', 'unit b; interface uses SysUtils; implementation end.');
  Give('lib/c.pas', 'unit c; interface uses Sysutils; implementation end.');
  FIndex.SetLibrary([UnitSource(FFolder + 'lib', '', '')]);
  Await(True);
  AssertEquals('as most write it', 'SysUtils',
    Offered(FIndex.UnitsMatching('sys')));
end;

initialization
  RegisterTest(TSymbolIndexTests);
end.
