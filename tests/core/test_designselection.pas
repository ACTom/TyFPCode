unit test_designselection;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.selection;

type
  TDesignerSelectionTests = class(TTestCase)
  published
    procedure PrimarySurvivesMultiSelect;
    procedure EscMovesToTheRoot;
    procedure TabCyclesInSceneOrder;
    procedure RebindKeepsOnlyLiveNames;
  end;

implementation

procedure TDesignerSelectionTests.PrimarySurvivesMultiSelect;
var
  Model: TTyDesignerSelectionModel;
begin
  Model := TTyDesignerSelectionModel.Create;
  try
    Model.SetSingle('M19Button', 'canvas');
    Model.ToggleMulti('M19Button2', 'canvas');
    AssertEquals('the primary stays', 'M19Button', Model.Primary);
    AssertEquals('both names stay', 2, Model.Count);
    AssertTrue('the second name is present', Model.Contains('M19Button2'));
  finally
    Model.Free;
  end;
end;

procedure TDesignerSelectionTests.EscMovesToTheRoot;
var
  Model: TTyDesignerSelectionModel;
begin
  Model := TTyDesignerSelectionModel.Create;
  try
    Model.SetSingle('M19Button', 'canvas');
    AssertTrue('esc moves to the parent', Model.MoveToParent('M19Button', 'M19Form'));
    AssertEquals('the parent is selected', 'M19Form', Model.Primary);
    AssertFalse('an unknown child refuses', Model.MoveToParent('Missing', 'M19Form'));
  finally
    Model.Free;
  end;
end;

procedure TDesignerSelectionTests.TabCyclesInSceneOrder;
var
  Model: TTyDesignerSelectionModel;
  Position: Integer;
  Name: string;
begin
  Model := TTyDesignerSelectionModel.Create;
  try
    Model.SetSingle('M19Button', 'canvas');
    Model.ToggleMulti('M19Button2', 'canvas');
    Position := -1;
    Model.Traverse(Position, Name);
    AssertEquals('the first name comes first', 'M19Button', Name);
    Model.Traverse(Position, Name);
    AssertEquals('the second name comes second', 'M19Button2', Name);
    Model.Traverse(Position, Name);
    AssertEquals('traversal wraps', 'M19Button', Name);
  finally
    Model.Free;
  end;
end;

procedure TDesignerSelectionTests.RebindKeepsOnlyLiveNames;
var
  Model: TTyDesignerSelectionModel;
begin
  Model := TTyDesignerSelectionModel.Create;
  try
    Model.SetSingle('M19Button', 'canvas');
    Model.ToggleMulti('M19Button2', 'canvas');
    Model.Rebind(['M19Button']);
    AssertEquals('only the live name stays', 1, Model.Count);
    AssertEquals('the live name is the button', 'M19Button', Model.Primary);
  finally
    Model.Free;
  end;
end;

initialization
  RegisterTest(TDesignerSelectionTests);

end.
