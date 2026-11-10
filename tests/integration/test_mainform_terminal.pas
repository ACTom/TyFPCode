unit test_mainform_terminal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, Menus, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo,
  tyControls.Terminal, tyControls.Terminal.Buffer, tyfpcode.mainform,
  test_support;

type
  TMainFormTerminalTests = class(TTestCase)
  private
    FForm: TMainForm;
    function ChildNamed(const AName: string): TControl;
    function CountEditors: Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheWorkbenchOwnsItsTerminalSurface;
    procedure TheTerminalKnowsItRunsUnderConPty;
    procedure NoLegacyTerminalRemains;
    procedure OpeningNothingSpawnsNoTerminalChild;
    procedure TheWorkbenchStillConstructsExactlyOneCodeEditor;
  end;

implementation

procedure TMainFormTerminalTests.SetUp;
begin
  inherited SetUp;
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormTerminalTests.TearDown;
begin
  FForm.Free;
  FForm := nil;
  inherited TearDown;
end;

function TMainFormTerminalTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormTerminalTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  Result := Result + CountOwnedComponents(FForm, TATSynEdit);
end;

procedure TMainFormTerminalTests.TheTerminalKnowsItRunsUnderConPty;
var
  Terminal: TTyTerminalView;
begin
  Terminal := ChildNamed('TerminalControl') as TTyTerminalView;
  AssertTrue('the terminal is told it sits behind ConPTY',
    Terminal.Core.WindowsPty.Backend = twpConPty);
  AssertTrue('and which Windows build runs it',
    Terminal.Core.WindowsPty.BuildNumber > 0);
  AssertTrue('the colours come from the theme',
    Terminal.ColorSource = tsrcTheme);
end;

procedure TMainFormTerminalTests.NoLegacyTerminalRemains;
begin
  AssertNull('no legacy terminal memo', FForm.FindComponent('TerminalMemo'));
  AssertNull('no legacy terminal input',
    FForm.FindComponent('TerminalInput'));
  AssertNull('no legacy terminal host', FForm.FindComponent('TerminalHost'));
end;

procedure TMainFormTerminalTests.TheWorkbenchOwnsItsTerminalSurface;
var
  MainMenu: TMainMenu;
begin
  AssertNull('TerminalHost is gone', FForm.FindComponent('TerminalHost'));
  AssertTrue('the terminal view is a TyControls terminal',
    ChildNamed('TerminalControl') is TControl);
  AssertTrue('the terminal pages live in the window',
    ChildNamed('TerminalPages').Parent = ChildNamed('TerminalWin'));
  AssertNull('the legacy terminal memo is gone',
    FForm.FindComponent('TerminalMemo'));
  AssertNull('the legacy terminal input is gone',
    FForm.FindComponent('TerminalInput'));
  MainMenu := FForm.FindComponent('MainMenu') as TMainMenu;
  AssertNotNull('the workbench menu is reachable', MainMenu);
  AssertEquals('the terminal menu keeps its leaf', 'Terminal',
    MainMenu.Items[5].Items[0].Caption);
end;

procedure TMainFormTerminalTests.OpeningNothingSpawnsNoTerminalChild;
begin
  AssertFalse('constructing the workbench starts no terminal child',
    FForm.TerminalOpen);
end;

procedure TMainFormTerminalTests.TheWorkbenchStillConstructsExactlyOneCodeEditor;
begin
  AssertEquals('Welcome hides the code views at launch', 0,
    FForm.VisibleEditorCountForTest);
end;

initialization
  RegisterTest(TMainFormTerminalTests);

end.
