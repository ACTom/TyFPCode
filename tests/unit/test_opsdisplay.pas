unit test_opsdisplay;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.display;

type
  TOpsDisplayTests = class(TTestCase)
  published
    procedure OffScreenGeometryRecoversVisibly;
    procedure VisibleGeometryStaysPut;
    procedure UnknownDockingActionRefuses;
    procedure KeyboardCoversEveryRegisteredAction;
  end;

implementation

procedure TOpsDisplayTests.OffScreenGeometryRecoversVisibly;
var
  Display: TTyOpsDisplay;
  NewLeft, NewTop: Integer;
  Report: string;
begin
  Display := TTyOpsDisplay.Create;
  try
    AssertTrue('off-screen geometry coordinates',
      Display.RecoverGeometry(-5000, -5000, 800, 600, 0, 0, 1920, 1080,
        NewLeft, NewTop, Report));
    AssertTrue('the verdict names recovery',
      Pos('recover', LowerCase(Report)) > 0);
    AssertTrue('the recovered left is on the monitor',
      (NewLeft >= 0) and (NewLeft < 1920));
    AssertTrue('the recovered top is on the monitor',
      (NewTop >= 0) and (NewTop < 1080));
  finally
    Display.Free;
  end;
end;

procedure TOpsDisplayTests.VisibleGeometryStaysPut;
var
  Display: TTyOpsDisplay;
  NewLeft, NewTop: Integer;
  Report: string;
begin
  Display := TTyOpsDisplay.Create;
  try
    AssertTrue('visible geometry coordinates',
      Display.RecoverGeometry(100, 100, 800, 600, 0, 0, 1920, 1080,
        NewLeft, NewTop, Report));
    AssertEquals('the left stays put', 100, NewLeft);
    AssertEquals('the top stays put', 100, NewTop);
    AssertTrue('the verdict names visible',
      Pos('visible', LowerCase(Report)) > 0);
  finally
    Display.Free;
  end;
end;

procedure TOpsDisplayTests.UnknownDockingActionRefuses;
var
  Display: TTyOpsDisplay;
  Report: string;
begin
  Display := TTyOpsDisplay.Create;
  try
    AssertFalse('unknown docking actions refuse',
      Display.ActivateDockAction('frobnicate', Report));
    AssertTrue('the refusal names the action',
      Pos('frobnicate', LowerCase(Report)) > 0);
  finally
    Display.Free;
  end;
end;

procedure TOpsDisplayTests.KeyboardCoversEveryRegisteredAction;
var
  Display: TTyOpsDisplay;
  Index: Integer;
  Report: string;
begin
  Display := TTyOpsDisplay.Create;
  try
    AssertEquals('six docking actions', 6, Display.DockActionCount);
    AssertTrue('keyboard covers all actions', Display.KeyboardCoversAll);
    for Index := 0 to Display.DockActionCount - 1 do
      AssertTrue('action ' + Display.DockActionId(Index) + ' activates',
        Display.ActivateDockAction(Display.DockActionId(Index), Report));
  finally
    Display.Free;
  end;
end;

initialization
  RegisterTest(TOpsDisplayTests);

end.
