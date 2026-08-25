unit test_mainform_startcenter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo,
  tyfpcode.mainform, test_support;

type
  TTyControlAccess = class(TControl);

  TMainFormStartCenterTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    function ChildNamed(const AName: string): TControl;
    function CountEditors: Integer;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheStartCenterIsVisibleWhenTheWorkbenchOpens;
    procedure OpeningAPascalFileHidesTheStartCenter;
    procedure TheStartCenterButtonBringsItBack;
    procedure AWorkbenchWithNoToolchainStillOpensAndEditsPascal;
    procedure TheWorkbenchStillConstructsExactlyOneCodeEditor;
  end;

implementation

const
  StartCenterHostName = 'StartCenterHost';
  StartCenterButtonName = 'StartCenterButton';

procedure TMainFormStartCenterTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-workbench-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormStartCenterTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FForm.Free;
  FForm := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the workbench temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormStartCenterTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FForm.FindComponent(AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormStartCenterTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is TATSynEdit then
      Inc(Result);
end;

function TMainFormStartCenterTests.WriteSource(const AName,
  AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMainFormStartCenterTests.TheStartCenterIsVisibleWhenTheWorkbenchOpens;
begin
  AssertTrue('the start center greets the user on launch',
    ChildNamed(StartCenterHostName).Visible);
  AssertEquals('the start center host paints no name as a caption', '',
    ChildNamed(StartCenterHostName).Caption);
  AssertEquals('the start center button keeps its own caption',
    'Start Center', ChildNamed(StartCenterButtonName).Caption);
end;

procedure TMainFormStartCenterTests.OpeningAPascalFileHidesTheStartCenter;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('hello.lpr',
    'program hello;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  AssertFalse('opening a file dismisses the start center',
    ChildNamed(StartCenterHostName).Visible);
end;

procedure TMainFormStartCenterTests.TheStartCenterButtonBringsItBack;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('hello.lpr',
    'program hello;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  AssertFalse('the start center is dismissed',
    ChildNamed(StartCenterHostName).Visible);
  TTyControlAccess(ChildNamed(StartCenterButtonName)).Click;
  AssertTrue('the start center is recoverable',
    ChildNamed(StartCenterHostName).Visible);
  TTyControlAccess(ChildNamed(StartCenterButtonName)).Click;
  AssertFalse('the start center toggles back off',
    ChildNamed(StartCenterHostName).Visible);
end;

procedure TMainFormStartCenterTests.AWorkbenchWithNoToolchainStillOpensAndEditsPascal;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('readable.pas',
    'unit readable;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('a Pascal file opens with the start center on screen',
    FForm.OpenDocument(SourcePath));
  AssertNotNull('a document is bound', FForm.Controller.Document);
  AssertEquals('the whole file is available for reading', 4,
    Length(FForm.Controller.Document.Text) -
    Length(StringReplace(string(FForm.Controller.Document.Text), #10, '',
    [rfReplaceAll])));
  FForm.Controller.Document.ReplaceText(
    'unit readable;'#13#10'interface'#13#10'implementation'#13#10#13#10'end.'#13#10);
  AssertTrue('the document accepts an edit without any toolchain',
    FForm.Controller.Document.Modified);
  AssertTrue('the edited document can be saved without any toolchain',
    FForm.Controller.CanSave);
end;

procedure TMainFormStartCenterTests.TheWorkbenchStillConstructsExactlyOneCodeEditor;
var
  I: Integer;
  Memos: Integer;
begin
  AssertEquals('the workbench constructs exactly one ATSynEdit', 1,
    CountEditors);
  Memos := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is TTyMemo then
      Inc(Memos);
  AssertEquals('output and the start center are both TyControls memos', 2,
    Memos);
end;

initialization
  RegisterTest(TMainFormStartCenterTests);

end.
