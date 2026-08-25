unit test_mainform_layout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry,
  tyControls.StatusBar,
  tyfpcode.mainform;

type
  TMainFormLayoutTests = class(TTestCase)
  private
    FForm: TMainForm;
    function BottomsReported(const AClaim, ALower, AUpper: string): string;
    function CaptionsReported: string;
    function ChildBottom(const AName: string): Integer;
    function ChildNamed(const AName: string): TControl;
    function ChildTop(const AName: string): Integer;
    function TopsReported(const AClaim, AUpper, ALower: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure CommandBarFollowsTheTitleBar;
    procedure StatusBarAnchorsTheBottomOfTheWorkbench;
    procedure OutputHostSitsAboveTheStatusBar;
    procedure NamingForTestsPaintsNoCaption;
  end;

implementation

const
  TitleBarName = 'AppTitleBar';
  CommandBarName = 'CommandBar';
  StatusBarName = 'StatusBarControl';
  OutputHostName = 'OutputHost';
  OutputSplitterName = 'OutputSplitter';

function TMainFormLayoutTests.ChildNamed(const AName: string): TControl;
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

function TMainFormLayoutTests.ChildTop(const AName: string): Integer;
begin
  Result := ChildNamed(AName).Top;
end;

function TMainFormLayoutTests.ChildBottom(const AName: string): Integer;
var
  Child: TControl;
begin
  Child := ChildNamed(AName);
  Result := Child.Top + Child.Height;
end;

function TMainFormLayoutTests.TopsReported(const AClaim, AUpper,
  ALower: string): string;
begin
  Result := AClaim + ': ' + AUpper + ' top ' + IntToStr(ChildTop(AUpper)) +
    ', ' + ALower + ' top ' + IntToStr(ChildTop(ALower));
end;

function TMainFormLayoutTests.BottomsReported(const AClaim, ALower,
  AUpper: string): string;
begin
  Result := AClaim + ': ' + ALower + ' bottom ' +
    IntToStr(ChildBottom(ALower)) + ', ' + AUpper + ' bottom ' +
    IntToStr(ChildBottom(AUpper));
end;

function TMainFormLayoutTests.CaptionsReported: string;
begin
  Result := CommandBarName + '=[' + ChildNamed(CommandBarName).Caption +
    '] ' + StatusBarName + '=[' + ChildNamed(StatusBarName).Caption +
    '] ' + OutputHostName + '=[' + ChildNamed(OutputHostName).Caption +
    '] ' + OutputSplitterName + '=[' +
    ChildNamed(OutputSplitterName).Caption + ']';
end;

procedure TMainFormLayoutTests.SetUp;
begin
  inherited SetUp;
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormLayoutTests.TearDown;
begin
  FForm.Free;
  FForm := nil;
  inherited TearDown;
end;

procedure TMainFormLayoutTests.CommandBarFollowsTheTitleBar;
begin
  AssertTrue(TopsReported('the command bar is ordered below the title bar',
    TitleBarName, CommandBarName),
    ChildTop(TitleBarName) < ChildTop(CommandBarName));
end;

procedure TMainFormLayoutTests.StatusBarAnchorsTheBottomOfTheWorkbench;
begin
  AssertTrue('the status bar keeps a themed height of ' +
    IntToStr(ChildNamed(StatusBarName).Height),
    ChildNamed(StatusBarName).Height > 0);
  AssertTrue(BottomsReported('the status bar is ordered below the output host',
    StatusBarName, OutputHostName),
    ChildBottom(StatusBarName) > ChildBottom(OutputHostName));
end;

procedure TMainFormLayoutTests.OutputHostSitsAboveTheStatusBar;
begin
  AssertTrue(BottomsReported('the output host is ordered below its splitter',
    OutputHostName, OutputSplitterName),
    ChildBottom(OutputHostName) > ChildBottom(OutputSplitterName));
end;

procedure TMainFormLayoutTests.NamingForTestsPaintsNoCaption;
begin
  AssertEquals('naming a workbench child for tests must not caption it',
    CommandBarName + '=[] ' + StatusBarName + '=[] ' + OutputHostName +
    '=[] ' + OutputSplitterName + '=[]', CaptionsReported);
  AssertTrue('the status bar still reports its own text, not its name: ' +
    (ChildNamed(StatusBarName) as TTyStatusBar).SimpleText,
    ((ChildNamed(StatusBarName) as TTyStatusBar).SimpleText <> '') and
    ((ChildNamed(StatusBarName) as TTyStatusBar).SimpleText <> StatusBarName));
end;

initialization
  RegisterTest(TMainFormLayoutTests);

end.
