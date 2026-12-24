unit test_autosave;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.autosave,
  tyfpcode.core.document, tyfpcode.core.documentstore;

type
  TAutoSaveTests = class(TTestCase)
  private
    FRoot: string;
    FSaves: TTyAutoSave;
    FStore: TTyDocumentStore;
    function Open(const AName: string): TTyDocument;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AFileRestsBeforeItIsSaved;
    procedure ARefusedVersionIsLeftAlone;
    procedure WhatIsSavedIsForgotten;
  end;

implementation

uses
  test_support;

procedure TAutoSaveTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-autosave-'));
  FStore := TTyDocumentStore.Create;
  FSaves := TTyAutoSave.Create;
end;

procedure TAutoSaveTests.TearDown;
var
  FailedPath: string;
begin
  FreeAndNil(FSaves);
  FreeAndNil(FStore);
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

function TAutoSaveTests.Open(const AName: string): TTyDocument;
begin
  WriteTestFile(FRoot + AName, 'one'#10);
  Result := FStore[FStore.Open(FRoot + AName)];
end;

procedure TAutoSaveTests.AFileRestsBeforeItIsSaved;
var
  First, Second: TTyDocument;
begin
  First := Open('a.txt');
  Second := Open('b.txt');
  First.ReplaceText('two'#10);
  FSaves.Look(FStore, 1000);
  AssertFalse('not at once', FSaves.Rested(First, 1000, 500));
  AssertFalse('an unchanged file never', FSaves.Rested(Second, 9000, 500));
  First.ReplaceText('three'#10);
  FSaves.Look(FStore, 1400);
  AssertFalse('each change starts the pause again',
    FSaves.Rested(First, 1600, 500));
  FSaves.Look(FStore, 1900);
  AssertTrue('then it is time', FSaves.Rested(First, 1900, 500));
end;

procedure TAutoSaveTests.ARefusedVersionIsLeftAlone;
var
  Document: TTyDocument;
begin
  Document := Open('a.txt');
  Document.ReplaceText('two'#10);
  FSaves.Look(FStore, 1000);
  AssertTrue(FSaves.Wants(Document));
  FSaves.Refuse(Document);
  FSaves.Look(FStore, 2000);
  AssertFalse('it is not tried on and on', FSaves.Wants(Document));
  AssertFalse(FSaves.Rested(Document, 9000, 500));
  Document.ReplaceText('three'#10);
  FSaves.Look(FStore, 3000);
  AssertTrue('the next change is', FSaves.Wants(Document));
end;

procedure TAutoSaveTests.WhatIsSavedIsForgotten;
var
  Document: TTyDocument;
begin
  Document := Open('a.txt');
  Document.ReplaceText('two'#10);
  FSaves.Look(FStore, 1000);
  FSaves.Refuse(Document);
  Document.Save;
  FSaves.Look(FStore, 2000);
  AssertFalse('there is nothing to save', FSaves.Wants(Document));
  Document.ReplaceText('three'#10);
  FSaves.Look(FStore, 3000);
  AssertTrue(FSaves.Wants(Document));
  AssertFalse('and the pause is a new one',
    FSaves.Rested(Document, 3000, 500));
end;

initialization
  RegisterTest(TAutoSaveTests);

end.
