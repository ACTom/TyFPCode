unit test_mainform_symbols;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_window_support;

type
  TMainFormSymbolsTests = class(TTyCommandWindowTestCase)
  private
    FTold: string;
    FWanted: string;
    function FirstIsWanted: Boolean;
    function SymbolsAreRead: Boolean;
    function TextHasWanted: Boolean;
    function UnitsAreRead: Boolean;
    procedure MakeShapes;
    procedure NoteTold(const AText: string);
    procedure OpenDrawing;
    procedure TypeQuery(const AText: string);
  published
    procedure GoToSymbolOpensThePlace;
    procedure GoToSymbolSaysWhatIsMissing;
    procedure TheCommandCenterFindsSymbolsOfOtherFiles;
    procedure TheUnitThatDeclaresTheNameComesFirst;
    procedure TheUnitIsAddedInOneUndoStep;
    procedure CtrlEnterTakesTheOtherSection;
    procedure UnitsInUseAreNotOffered;
    procedure WithoutAnAnswerTheReasonIsTold;
    procedure AProblemOffersTheMissingUnit;
  end;

implementation

uses
  Forms, LCLType, tyControls.Edit, tyControls.TreeView,
  tyfpcode.app.controller, tyfpcode.app.quickpick,
  tyfpcode.ui.problemsframe,
  tyfpcode.ui.quickpickframe;

const
  Drawing = 'unit drawing;'#10#10'interface'#10#10'uses'#10 +
    '  Classes;'#10#10'type'#10'  TDrawing = class(TShape)'#10'  end;'#10 +
    #10'implementation'#10#10'procedure Go;'#10'begin'#10 +
    '  TShape.Create;'#10'end;'#10#10'end.'#10;

procedure TMainFormSymbolsTests.MakeShapes;
begin
  MakeFile('shapes.pas', 'unit Shapes;'#10'interface'#10'type'#10 +
    '  TShape = class'#10'    procedure Draw;'#10'  end;'#10 +
    'implementation'#10'procedure TShape.Draw;'#10'begin'#10'end;'#10 +
    'end.'#10);
  MakeFile('shapelists.pas', 'unit ShapeLists;'#10'interface'#10 +
    'type TShapeList = class end;'#10'implementation'#10'end.'#10);
end;

function TMainFormSymbolsTests.SymbolsAreRead: Boolean;
begin
  Result := (Length(Form.Controller.Symbols.Find('TShape')) > 0) and
    (Length(Form.Controller.Symbols.UsedBy(
    Form.Controller.Document.Path)) > 0) and
    not Form.Controller.Symbols.IsReading;
end;

function TMainFormSymbolsTests.UnitsAreRead: Boolean;
begin
  Result := Form.Controller.Symbols.LibraryKnown;
end;

function TMainFormSymbolsTests.FirstIsWanted: Boolean;
begin
  Result := Pos(FWanted, PickTitles) = 1;
end;

function TMainFormSymbolsTests.TextHasWanted: Boolean;
begin
  Result := Pos(FWanted, EditorText) > 0;
end;

procedure TMainFormSymbolsTests.OpenDrawing;
begin
  MakeShapes;
  Open('drawing.pas', Drawing);
  PollFor('reading the folder', @SymbolsAreRead);
end;

procedure TMainFormSymbolsTests.TypeQuery(const AText: string);
begin
  (Form.FindComponent('QuickPickFrame') as TTyQuickPickFrame)
    .QueryEdit.Text := AText;
end;

procedure TMainFormSymbolsTests.GoToSymbolOpensThePlace;
begin
  OpenDrawing;
  ShowWindow;
  Press(Ord('T'), [ssCtrl]);
  AssertTrue('Ctrl+T opens the box', Form.QuickPickShowing);
  TypeQuery('tsha');
  AssertEquals('the shorter match first', 'TShape|TShapeList|', PickTitles);
  AssertEquals('where it stands', 'Shapes:4',
    Form.QuickPickDetailsForTest[0]);
  PicturePicks('gaps-symbols');
  TypeQuery('shape.dr');
  AssertEquals('a member', 'TShape.Draw|', PickTitles);
  Pick(Root + 'shapes.pas:5:15');
  AssertEquals('it opens the file', 'shapes.pas',
    ExtractFileName(Form.Controller.Document.Path));
  AssertEquals('at the line', 4, Editor.Carets[0].PosY);
  AssertEquals('and column', 14, Editor.Carets[0].PosX);
  Run('workbench.back');
  AssertEquals('and there is a way back', 'drawing.pas',
    ExtractFileName(Form.Controller.Document.Path));
end;

procedure TMainFormSymbolsTests.GoToSymbolSaysWhatIsMissing;
begin
  OpenDrawing;
  Run('workbench.gotosymbol');
  PollFor('reading the folder again', @SymbolsAreRead);
  Form.Poll;
  AssertEquals('nothing is typed', 'Type a name. Class.Member looks ' +
    'inside a class.|', PickTitles);
  TypeQuery('nosuchthing');
  AssertEquals('nothing matches', 'No symbol matches.|', PickTitles);
end;

procedure TMainFormSymbolsTests.TheCommandCenterFindsSymbolsOfOtherFiles;
begin
  OpenDrawing;
  Run('workbench.commandcenter');
  TypeQuery('ws:tsl');
  AssertEquals('by its humps', 'TShapeList|', PickTitles);
  AssertEquals('with its unit', 'Workspace symbol (ShapeLists):3',
    Form.QuickPickDetailsForTest[0]);
  Pick(Root + 'shapelists.pas');
  AssertEquals('it opens the file', 'shapelists.pas',
    ExtractFileName(Form.Controller.Document.Path));
  AssertEquals('at the line', 2, Editor.Carets[0].PosY);
end;

procedure TMainFormSymbolsTests.TheUnitThatDeclaresTheNameComesFirst;
begin
  OpenDrawing;
  ShowWindow;
  Put(9, 22);
  Press(VK_F11, [ssAlt]);
  AssertTrue('Alt+F11 opens the box', Form.QuickPickShowing);
  AssertEquals('by the name at the caret', 'Shapes',
    Form.QuickPickTitlesForTest[0]);
  AssertEquals('it says why', 'declares TShape',
    Form.QuickPickDetailsForTest[0]);
  PollFor('reading the units of the compiler', @UnitsAreRead);
  Form.Poll;
  PicturePicks('gaps-units');
  TypeQuery('sysut');
  AssertEquals('a unit of the library', 'SysUtils',
    Form.QuickPickTitlesForTest[0]);
  TypeQuery('TStringBuilder');
  AssertEquals('by what is typed, not by the caret', 'SysUtils',
    Form.QuickPickTitlesForTest[0]);
end;

procedure TMainFormSymbolsTests.TheUnitIsAddedInOneUndoStep;
begin
  OpenDrawing;
  Put(9, 22);
  Run('workbench.addunit');
  Pick('Shapes');
  FWanted := 'uses'#10'  Classes, Shapes;'#10;
  PollFor('adding the unit to the interface', @TextHasWanted);
  AssertEquals('the caret stays at its text', 8, Editor.Carets[0].PosY);
  Run('editor.undo');
  Form.Poll;
  AssertEquals('one step takes it back', Drawing, EditorText);
  Put(16, 5);
  Run('workbench.addunit');
  Pick('Shapes');
  FWanted := 'implementation'#10#10'uses Shapes;'#10;
  PollFor('adding the unit to the implementation', @TextHasWanted);
end;

procedure TMainFormSymbolsTests.CtrlEnterTakesTheOtherSection;
var
  Pressed: Word;
begin
  OpenDrawing;
  ShowWindow;
  Put(16, 5);
  Run('workbench.addunit');
  Pressed := VK_RETURN;
  (Form.FindComponent('QuickPickFrame') as TTyQuickPickFrame)
    .QueryEdit.OnKeyDown(nil, Pressed, [ssCtrl]);
  FWanted := 'uses'#10'  Classes, Shapes;'#10;
  PollFor('adding the unit to the interface', @TextHasWanted);
end;

procedure TMainFormSymbolsTests.UnitsInUseAreNotOffered;
var
  Title: string;
begin
  OpenDrawing;
  Run('workbench.addunit');
  TypeQuery('');
  PollFor('reading the units of the compiler', @UnitsAreRead);
  Form.Poll;
  for Title in Form.QuickPickTitlesForTest do
  begin
    AssertFalse('not one in use', SameText(Title, 'Classes'));
    AssertFalse('nor the file itself', SameText(Title, 'drawing'));
  end;
end;

procedure TMainFormSymbolsTests.NoteTold(const AText: string);
begin
  FTold := AText;
end;

procedure TMainFormSymbolsTests.WithoutAnAnswerTheReasonIsTold;
var
  Item: TTyPickItem;
begin
  Open('notes.txt', 'nothing to parse'#10);
  Form.SymbolDesk.OnSay := @NoteTold;
  Form.SymbolDesk.PrepareUnitsFor('TShape');
  Item := Default(TTyPickItem);
  Item.Id := 'Shapes';
  Form.SymbolDesk.Choose(qplUnits, Item, False);
  AssertEquals('it does not stay silent', AppMessageLanguageNeedsProject,
    FTold);
end;

procedure TMainFormSymbolsTests.AProblemOffersTheMissingUnit;
var
  Problems: TTyProblemsFrame;
begin
  OpenDrawing;
  Problems := Form.FindComponent('ProblemsFrame') as TTyProblemsFrame;
  Form.StageOutputLineForTest('drawing.pas(16,3) Error: Identifier not ' +
    'found "TShape"');
  Form.StageOutputLineForTest('drawing.pas(15,1) Error: Something else');
  Form.Poll;
  Problems.ProblemsTree.Selected := Problems.ProblemsTree.GetFirstChild(
    Problems.ProblemsTree.GetFirst);
  Problems.ProblemsMenu.OnPopup(Problems.ProblemsMenu);
  AssertTrue('the menu goes there', Problems.GoItem.Enabled);
  AssertTrue('and offers the unit', Problems.AddUnitItem.Enabled);
  Problems.AddUnitItem.OnClick(Problems.AddUnitItem);
  AssertEquals('the caret goes to the problem', 15,
    Editor.Carets[0].PosY);
  AssertEquals('the unit that declares it', 'Shapes',
    Form.QuickPickTitlesForTest[0]);
  Pick('Shapes');
  FWanted := 'implementation'#10#10'uses Shapes;'#10;
  PollFor('adding the unit where the problem is', @TextHasWanted);
end;

initialization
  RegisterTest(TMainFormSymbolsTests);
end.
