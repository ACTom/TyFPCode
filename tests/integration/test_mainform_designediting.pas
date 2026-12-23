unit test_mainform_designediting;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, LCLType, fpcunit, testregistry,
  test_design_support;

type
  TMainFormDesignEditingTests = class(TTyDesignWindowTestCase)
  private
    function Selected: string;
    function TabUnsaved: Boolean;
    function Has(const APart, AText: string): Boolean;
    function HostWindow: PtrUInt;
    procedure PressAt(AWindow: PtrUInt; AX, AY: Integer);
    procedure PickComponent(const AClassText: string;
      AShift: Boolean = False);
    procedure SaveAll;
  published
    procedure APropertyIsChangedSavedAndTakenBack;
    procedure ASetElementAndASubPropertyAreChanged;
    procedure SeveralComponentsTakeOneValue;
    procedure TheRowsAreColouredByWhatTheyAre;
    procedure AWrongValueIsRefusedWithAReason;
    procedure AnEventIsMadeByADoubleClickOnTheControl;
    procedure AnEventIsChosenRenamedAndCleared;
    procedure AComponentIsPlacedByTwoClicks;
    procedure AComponentIsPlacedByDrawing;
    procedure AComponentWithoutAWindowIsPlacedAndMoved;
    procedure ADoubleClickInThePalettePlacesIntoTheSelection;
    procedure ThePaletteFindsByName;
    procedure DraggingMovesInOneStep;
    procedure HandlesChangeTheSize;
    procedure TheFormItselfIsResized;
    procedure TheBandAndShiftSelect;
    procedure KeysMoveSizeAndWalk;
    procedure DeletingAndUndoingBringsEverythingBack;
    procedure CutCopyAndPasteKeepTheComponent;
    procedure ARenameReachesTheUnit;
    procedure TheTreeSelectsAndIsSelected;
    procedure ComponentsAreDraggedInTheTree;
    procedure MenuItemsAreDraggedInTheTree;
    procedure AControlIsAnchoredInTheAnchorEditor;
    procedure AComponentIsChangedToAnotherClass;
    procedure FavoritesHaveAPageOfTheirOwn;
    procedure ComponentsThatAreNotSeenCanBeHidden;
    procedure AligningAndOrderingFromTheMenu;
    procedure AMenuIsBuiltItemByItem;
    procedure ACollectionIsEditedInItsOwnWindow;
    procedure ADialogOfTheDesignerIsPointedAt;
    procedure WhatADialogAppliesIsSeenAtOnce;
    procedure TheTabOrderIsClicked;
    procedure ATabOfAPageControlIsShown;
    procedure TextTypedInTheLfmChangesTheDesign;
    procedure AMissingClassSaysSoAndOffersTheText;
    procedure AKilledHostComesBackWithTheWork;
    procedure TheDesignerIsRestartedByACommand;
    procedure TheGridOptionsAreRemembered;
  end;

implementation

uses
  Windows, Types, Math, Forms, Graphics, Menus, Clipbrd, Process,
  tyControls.Alert, tyControls.ValueListEditor,
  tyControls.TabSet, tyControls.TabStrip, tyControls.TreeView,
  tyfpcode.app.designer, tyfpcode.app.editortabs, tyfpcode.app.quickpick,
  tyfpcode.design.details,
  tyfpcode.design.scene, tyfpcode.ui.designcanvas, tyfpcode.ui.designmenu,
  tyfpcode.ui.menueditor, tyfpcode.ui.anchoreditor, tyfpcode.ui.changeclass,
  test_support;

type
  TButtonSearch = record
    Buttons: TStringList;
  end;
  PButtonSearch = ^TButtonSearch;

function TMainFormDesignEditingTests.Selected: string;
begin
  Result := JoinNames(Designer.Selection);
end;

function TMainFormDesignEditingTests.TabUnsaved: Boolean;
begin
  Result := (FindOwnedComponent(Form, 'DocumentTabs') as TTyTabSet).
    TabSlotMark(Form.EditorTabs.Active) = tsmModified;
end;

function TMainFormDesignEditingTests.Has(const APart,
  AText: string): Boolean;
begin
  Result := Pos(APart, AText) > 0;
end;

procedure TMainFormDesignEditingTests.PickComponent(
  const AClassText: string; AShift: Boolean);
var
  Group, Item: Integer;
begin
  AssertTrue('the palette offers ' + AClassText,
    Palette.PlaceOf(AClassText, Group, Item));
  Palette.Palette.Expanded[Group] := True;
  Palette.Palette.SelectItem(Group, Item);
  AssertEquals('it is ready to be placed', AClassText, Canvas.ArmedClass);
end;

procedure TMainFormDesignEditingTests.SaveAll;
begin
  AssertTrue('there is something to save', Form.Controller.CanSave);
  AssertTrue('both files are saved', Form.Controller.SaveModule);
  AssertEquals('the lfm on disk', LfmText, LfmOnDisk);
  AssertEquals('the unit on disk', UnitText, UnitOnDisk);
end;

procedure TMainFormDesignEditingTests.APropertyIsChangedSavedAndTakenBack;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  TypeValue('Caption', 'Save it');
  AssertTrue('the text has the caption', Has('Caption = ''Save it''',
    LfmText));
  AssertEquals('and so has the inspector', 'Save it',
    PropertyText('Caption'));
  AssertEquals('the disk does not yet', SampleLfm, LfmOnDisk);
  AssertTrue('the tab shows it is unsaved', TabUnsaved);
  SaveAll;
  Form.Poll;
  AssertFalse('then it is saved', TabUnsaved);
  Key(VK_Z, [ssCtrl]);
  AssertEquals('Undo brings back the very text', SampleLfm, LfmText);
  AssertEquals('and the inspector follows', 'Button1',
    PropertyText('Caption'));
  Key(VK_Z, [ssCtrl, ssShift]);
  AssertTrue('Redo does it again', Has('Caption = ''Save it''', LfmText));
end;

procedure TMainFormDesignEditingTests.ASetElementAndASubPropertyAreChanged;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  Designer.SetExpanded('Anchors', True);
  Designer.SetExpanded('Font', True);
  Settle;
  AssertEquals('an anchor is a row of its own', 'False',
    PropertyText('Anchors.akRight'));
  TypeValue('Anchors.akRight', 'True');
  AssertTrue('it is written', Has('Anchors = [akTop, akLeft, akRight]',
    LfmText));
  AssertEquals('and shown', 'True', PropertyText('Anchors.akRight'));
  TypeValue('Font.Size', '14');
  AssertTrue('the font follows', Has('Font.Height', LfmText));
end;

procedure TMainFormDesignEditingTests.TheRowsAreColouredByWhatTheyAre;
type
  TTyLean = (tlNone, tlRed, tlGreen);
const
  LeanNames: array[TTyLean] of string = ('grey', 'red', 'green');

  function LeanOf(const APath: string; AValue: Boolean): TTyLean;
  var
    Area: TRect;
    Blue, Green, Index, Red, Split, X, Y: Integer;
    Grid: TTyValueListEditor;
    Ground, Pixel: LongWord;
    Ink, ToGreen, ToRed: Int64;
    Picture: Graphics.TBitmap;

    function Beyond(AShift: Integer): Integer;
    begin
      Result := Integer((Pixel shr AShift) and $FF) -
        Integer((Ground shr AShift) and $FF);
    end;

  begin
    Grid := Inspector.RowGrid;
    Index := Grid.DisplayIndexOf(Inspector.RowFor(APath));
    AssertTrue(APath + ' is a row', Index >= 0);
    Grid.TopIndex := Max(0, Index - 2);
    Application.ProcessMessages;
    Area := Grid.ItemRect(Index);
    Split := Area.Left + Grid.Scale96ToFont(Grid.KeyColumnWidth) + 6;
    if AValue then
      Area.Left := Split
    else
      Area.Right := Split;
    Ink := 0;
    ToGreen := 0;
    ToRed := 0;
    Picture := Graphics.TBitmap.Create;
    try
      Picture.PixelFormat := pf32bit;
      Picture.SetSize(Grid.Width, Grid.Height);
      Grid.PaintTo(Picture.Canvas, 0, 0);
      Ground := PLongWord(Picture.ScanLine[Area.Top + 1] +
        (Area.Left + 1) * 4)^;
      for Y := Area.Top to Area.Bottom - 1 do
        for X := Area.Left to Min(Area.Right, Picture.Width) - 1 do
        begin
          Pixel := PLongWord(Picture.ScanLine[Y] + X * 4)^;
          Red := Beyond(16);
          Green := Beyond(8);
          Blue := Beyond(0);
          Inc(Ink, Max(Abs(Red), Max(Abs(Green), Abs(Blue))));
          Inc(ToRed, Red - (Green + Blue) div 2);
          Inc(ToGreen, Green - (Red + Blue) div 2);
        end;
    finally
      Picture.Free;
    end;
    Result := tlNone;
    AssertTrue(APath + ' has ink', Ink > 0);
    if ToRed * 5 > Ink then
      Result := tlRed
    else if ToGreen * 5 > Ink then
      Result := tlGreen;
  end;

  procedure AssertLean(const AMessage, APath: string; ALean: TTyLean;
    AValue: Boolean = False);
  begin
    AssertEquals(AMessage, LeanNames[ALean], LeanNames[LeanOf(APath,
      AValue)]);
  end;

begin
  OpenDesign(SampleLfm, SampleUnit);
  Form.Width := 1200;
  Form.Height := 900;
  Click('Button2');
  Designer.SetExpanded('Font', True);
  Settle;
  Inspector.RowGrid.ItemIndex := -1;
  AssertLean('what points at another component is red', 'Action', tlRed);
  AssertLean('like in Delphi', 'PopupMenu', tlRed);
  AssertLean('what belongs to an object is green', 'Font.Size', tlGreen);
  AssertLean('the object itself is not', 'Font', tlNone);
  AssertLean('nor is a plain property', 'Hint', tlNone);
  AssertLean('nor is a plain property that is changed', 'Caption', tlNone);
  AssertLean('but its value stands out', 'Caption', tlRed, True);
  AssertLean('a value nobody changed does not', 'Cursor', tlNone, True);
  KeepPicture('Rows-dark');
end;

procedure TMainFormDesignEditingTests.SeveralComponentsTakeOneValue;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  Click('Button2', [ssShift]);
  AssertEquals('two are selected', 'Button1,Button2', Selected);
  AssertTrue('their widths differ', drfMixed in RowOf('Width').Flags);
  TypeValue('Width', '90');
  AssertEquals('both are as wide', LineOf(LfmText, 'Width = 75'), -1);
  AssertEquals('and neither is 99', LineOf(LfmText, 'Width = 99'), -1);
  AssertEquals('they are still selected', 'Button1,Button2', Selected);
end;

procedure TMainFormDesignEditingTests.AWrongValueIsRefusedWithAReason;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  TypeValue('Width', 'wide');
  AssertEquals('the text stays', SampleLfm, LfmText);
  AssertEquals('the row shows what holds', '75', PropertyText('Width'));
  AssertTrue('the reason is shown', Canvas.StateAlert.Visible);
  AssertTrue('in words: ' + Canvas.StateAlert.Message,
    Canvas.StateAlert.Message <> '');
end;

procedure TMainFormDesignEditingTests.AnEventIsMadeByADoubleClickOnTheControl;
begin
  OpenDesign(SampleLfm, SampleUnit);
  DoubleClick('Button2');
  AssertTrue('the event is in the text', Has('OnClick = Button2Click',
    LfmText));
  AssertTrue('the method is declared',
    Has('    procedure Button2Click(Sender: TObject);'#10, UnitText));
  AssertTrue('and has a body',
    Has('procedure TForm1.Button2Click(Sender: TObject);'#10'begin'#10,
    UnitText));
  AssertTrue('the window goes to the code', Form.EditorTabs[
    Form.EditorTabs.Active].View = mvCode);
  AssertEquals('of the unit', Designer.UnitPath,
    Form.Controller.Document.Path);
  SaveAll;
end;

procedure TMainFormDesignEditingTests.AnEventIsChosenRenamedAndCleared;
var
  Handlers: TStringArray;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button2');
  ShowEvents;
  AssertEquals('nothing is assigned', '', PropertyText('OnClick'));
  Handlers := Designer.FittingHandlers(Inspector.RowIndexOf('OnClick'));
  AssertEquals('the other handler fits', 'Button1Click',
    JoinNames(Handlers));
  AssertEquals('but not to a key event', '', JoinNames(
    Designer.FittingHandlers(Inspector.RowIndexOf('OnKeyDown'))));
  TypeValue('OnClick', 'Button1Click');
  AssertEquals('it is shared', 'Button1Click', PropertyText('OnClick'));
  TypeValue('OnClick', 'AnyClick');
  AssertTrue('a new name renames the method',
    Has('procedure TForm1.AnyClick(Sender: TObject);', UnitText));
  AssertTrue('for both buttons', not Has('Button1Click', LfmText));
  TypeValue('OnEnter', 'Button2In');
  AssertTrue('an unknown name makes a method',
    Has('procedure TForm1.Button2In(Sender: TObject);', UnitText));
  ModuleSwitch.ItemIndex := 1;
  Settle;
  TypeValue('OnEnter', '');
  AssertFalse('a cleared event takes its empty method along',
    Has('Button2In', UnitText));
  AssertTrue('a method with code stays', Has('Caption := Edit1.Text;',
    UnitText));
end;

procedure TMainFormDesignEditingTests.AComponentIsPlacedByTwoClicks;
begin
  OpenDesign(SampleLfm, SampleUnit);
  PickComponent('TCheckBox');
  MouseDown(50, 70);
  MouseUp(50, 70);
  Settle;
  AssertTrue('it is on the panel under the mouse',
    Has('    object CheckBox1: TCheckBox'#10, LfmText));
  AssertTrue('on the grid of the panel', Has('      Left = 32'#10, LfmText));
  AssertEquals('it is selected', 'CheckBox1', Selected);
  AssertEquals('the palette lets go', '', Canvas.ArmedClass);
  AssertTrue('the class has a field', Has('    CheckBox1: TCheckBox;'#10,
    UnitText));
  PickComponent('TDateTimePicker');
  MouseDown(20, 200);
  MouseUp(20, 200);
  Settle;
  AssertTrue('the unit of a component is used',
    Has('DateTimePicker', Copy(UnitText, 1, Pos('type', UnitText))));
  PickComponent('TSpeedButton', True);
  Canvas.Arm('TSpeedButton', True);
  MouseDown(20, 240);
  MouseUp(20, 240);
  Settle;
  AssertEquals('Shift keeps the component for the next', 'TSpeedButton',
    Canvas.ArmedClass);
  Key(VK_ESCAPE);
  AssertEquals('until Esc', '', Canvas.ArmedClass);
end;

procedure TMainFormDesignEditingTests.AComponentIsPlacedByDrawing;
begin
  OpenDesign(SampleLfm, SampleUnit);
  PickComponent('TMemo');
  Drag(15, 137, 210, 270);
  AssertTrue('a memo', Has('  object Memo1: TMemo'#10'    Left = 16'#10 +
    '    Height = 136'#10'    Top = 136'#10'    Width = 192'#10, LfmText));
end;

procedure TMainFormDesignEditingTests.AComponentWithoutAWindowIsPlacedAndMoved;
begin
  OpenDesign(SampleLfm, SampleUnit);
  PickComponent('TOpenDialog');
  MouseDown(100, 200);
  MouseUp(100, 200);
  Settle;
  AssertTrue('it is written with its place',
    Has('  object OpenDialog1: TOpenDialog'#10'    Left = 104'#10 +
    '    Top = 200'#10, LfmText));
  AssertEquals('and selected', 'OpenDialog1', Selected);
  Click('Timer1');
  AssertEquals('a click on an icon selects it', 'Timer1', Selected);
  AssertEquals('with its properties', '1000', PropertyText('Interval'));
  Drag(330, 210, 354, 234);
  AssertTrue('an icon is moved', Has('  object Timer1: TTimer'#10 +
    '    Left = 344'#10'    Top = 224'#10, LfmText));
end;

procedure TMainFormDesignEditingTests.ADoubleClickInThePalettePlacesIntoTheSelection;
var
  Group, Item: Integer;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Panel1');
  AssertTrue(Palette.PlaceOf('TLabel', Group, Item));
  Palette.Palette.OnItemDblClick(Palette.Palette, Group, Item);
  Settle;
  AssertTrue('the panel gets the label',
    Has('    object Label1: TLabel'#10, LfmText));
  AssertEquals('it is among the recent ones', 'TLabel',
    Palette.Recent[0]);
end;

procedure TMainFormDesignEditingTests.ThePaletteFindsByName;
begin
  OpenDesign(SampleLfm, SampleUnit);
  AssertTrue('hundreds of components: ' +
    IntToStr(Length(Palette.ShownClasses)),
    Length(Palette.ShownClasses) > 400);
  Palette.SearchBox.Text := 'listview';
  Palette.ShowPages;
  AssertTrue('a few are left', Length(Palette.ShownClasses) < 10);
  AssertEquals('Lazarus''s own first', 'TListView',
    Palette.ShownClasses[0]);
  Palette.SearchBox.Text := 'no such thing';
  Palette.ShowPages;
  AssertTrue('nothing is found, and that is said',
    Palette.NothingFound.Visible);
end;

procedure TMainFormDesignEditingTests.DraggingMovesInOneStep;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Drag(250, 80, 262, 140);
  AssertEquals('the button is selected by it', 'Button2', Selected);
  AssertTrue('it stands on the grid', Has('  object Button2: TButton'#10 +
    '    Left = 256'#10'    Height = 25'#10'    Top = 136'#10, LfmText));
  AssertEquals('the inspector shows the place', '256',
    PropertyText('Left'));
  Key(VK_Z, [ssCtrl]);
  AssertEquals('one step takes it back', SampleLfm, LfmText);
  Click('Button1');
  Click('Button2', [ssShift]);
  Drag(250, 80, 258, 88);
  AssertTrue('two move together', Has('    Left = 248'#10 +
    '    Height = 25'#10'    Top = 32'#10, LfmText) and
    Has('    Left = 248'#10'    Height = 25'#10'    Top = 80'#10, LfmText));
end;

procedure TMainFormDesignEditingTests.HandlesChangeTheSize;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  Drag(314, 48, 330, 57);
  AssertTrue('the lower right one takes both sides',
    Has('  object Button1: TButton'#10'    Left = 240'#10 +
    '    Height = 32'#10'    Top = 24'#10'    Width = 88'#10, LfmText));
  Drag(240, 40, 224, 40);
  AssertTrue('the left one keeps the right side',
    Has('    Left = 224'#10'    Height = 32'#10'    Top = 24'#10 +
    '    Width = 104'#10, LfmText));
end;

procedure TMainFormDesignEditingTests.TheFormItselfIsResized;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Form1');
  Drag(399, 299, 439, 331);
  AssertTrue('the form is wider', Has('  Height = 328'#10, LfmText) or
    Has('  Height = 336'#10, LfmText));
  AssertTrue('and higher', Has('  Width = 440'#10, LfmText));
  AssertEquals('the picture as well', 440, Canvas.PictureWidth);
end;

procedure TMainFormDesignEditingTests.TheBandAndShiftSelect;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Drag(230, 10, 360, 110);
  AssertEquals('a band takes both buttons', 'Button1,Button2', Selected);
  Click('Button1', [ssShift]);
  AssertEquals('Shift takes one away', 'Button2', Selected);
  Click('Edit1');
  AssertEquals('a click takes the innermost', 'Edit1', Selected);
  Key(VK_ESCAPE);
  AssertEquals('Esc goes to its parent', 'Panel1', Selected);
  Key(VK_ESCAPE);
  AssertEquals('and on to the form', 'Form1', Selected);
  Drag(20, 60, 200, 110, [ssCtrl]);
  AssertEquals('Ctrl draws a band inside a panel', 'Panel1', Selected);
  Drag(20, 20, 200, 110, [ssCtrl]);
  AssertEquals('around what is in it', 'Edit1', Selected);
end;

procedure TMainFormDesignEditingTests.KeysMoveSizeAndWalk;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  Key(VK_RIGHT, [ssCtrl]);
  AssertEquals('Ctrl moves by one', '241', PropertyText('Left'));
  Key(VK_DOWN, [ssCtrl, ssShift]);
  AssertEquals('with Shift by the grid', '32', PropertyText('Top'));
  Key(VK_RIGHT, [ssShift]);
  AssertEquals('Shift changes the size', '76', PropertyText('Width'));
  Key(VK_DOWN);
  AssertEquals('an arrow walks to the next one below', 'Button2', Selected);
  Key(VK_TAB);
  AssertEquals('Tab to the next', 'Timer1', Selected);
  Key(VK_TAB, [ssShift]);
  AssertEquals('and back', 'Button2', Selected);
end;

procedure TMainFormDesignEditingTests.DeletingAndUndoingBringsEverythingBack;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Panel1');
  Key(VK_DELETE);
  AssertFalse('the panel is gone', Has('Panel1', LfmText));
  AssertFalse('with what was in it', Has('Edit1: TEdit', UnitText));
  AssertFalse('and its field', Has('Panel1: TPanel', UnitText));
  AssertEquals('the form is selected', 'Form1', Selected);
  Key(VK_Z, [ssCtrl]);
  AssertEquals('Undo brings back the text', SampleLfm, LfmText);
  AssertTrue('and the fields', Has('Panel1: TPanel', UnitText) and
    Has('Edit1: TEdit', UnitText));
  AssertTrue('the form is drawn again', Canvas.HasPicture);
end;

procedure TMainFormDesignEditingTests.CutCopyAndPasteKeepTheComponent;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  Key(VK_C, [ssCtrl]);
  AssertTrue('the clipboard has it as text',
    Has('object Button1: TButton', Clipboard.AsText));
  Key(VK_V, [ssCtrl]);
  AssertTrue('a copy with a name of its own',
    Has('object Button3: TButton', LfmText));
  AssertEquals('is selected', 'Button3', Selected);
  AssertTrue('and has a field', Has('Button3: TButton;', UnitText));
  Key(VK_X, [ssCtrl]);
  AssertFalse('cutting takes it away', Has('Button3', LfmText));
  Click('Panel1');
  Key(VK_V, [ssCtrl]);
  AssertTrue('and puts it into the panel',
    Has('    object Button3: TButton'#10, LfmText));
end;

procedure TMainFormDesignEditingTests.ARenameReachesTheUnit;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  TypeValue('Name', 'SaveButton');
  AssertTrue('the text', Has('object SaveButton: TButton', LfmText));
  AssertTrue('the field', Has('    SaveButton: TButton;'#10, UnitText));
  AssertTrue('the handler', Has(
    'procedure TForm1.SaveButtonClick(Sender: TObject);', UnitText));
  AssertTrue('its event', Has('OnClick = SaveButtonClick', LfmText));
  AssertEquals('it is still selected', 'SaveButton', Selected);
  Click('Form1');
  TypeValue('Name', 'MainWindow');
  AssertTrue('a form takes its class along',
    Has('object MainWindow: TMainWindow', LfmText));
  AssertTrue('in the unit too', Has('TMainWindow = class(TForm)',
    UnitText) and Has('  MainWindow: TMainWindow;'#10, UnitText));
  AssertTrue('and its methods', Has(
    'procedure TMainWindow.SaveButtonClick(', UnitText));
end;

procedure TMainFormDesignEditingTests.TheTreeSelectsAndIsSelected;
begin
  OpenDesign(SampleLfm, SampleUnit);
  AssertEquals('everything is in the tree',
    'Form1,Panel1,Edit1,Button1,Button2,Timer1',
    JoinNames(Inspector.TreeNames));
  Click('Edit1');
  AssertEquals('the tree follows the design', 1,
    Inspector.ComponentTree.SelectedCount);
  Click('Button1', [ssShift]);
  AssertEquals('with everything that is selected', 2,
    Inspector.ComponentTree.SelectedCount);
  Inspector.PickInTree('Button2');
  Settle;
  AssertEquals('and the design the tree', 'Button2', Selected);
end;

procedure TMainFormDesignEditingTests.ComponentsAreDraggedInTheTree;
begin
  OpenDesign(SampleLfm, SampleUnit);
  DragInTree('Button1', 'Panel1', 1);
  AssertTrue('dropped on a panel it moves into it', Has(
    '    object Button1: TButton'#10, LfmText));
  AssertEquals('the tree shows where it is',
    'Form1,Panel1,Edit1,Button1,Button2,Timer1',
    JoinNames(Inspector.TreeNames));
  AssertEquals('it is selected', 'Button1', Selected);
  DragInTree('Button1', 'Edit1', 0);
  AssertTrue('dropped above another it stands before it',
    Pos('object Button1', LfmText) < Pos('object Edit1', LfmText));
  DragInTree('Timer1', 'Panel1', 1);
  AssertEquals('what cannot be there stays',
    'Form1,Panel1,Button1,Edit1,Button2,Timer1',
    JoinNames(Inspector.TreeNames));
  Designer.Undo;
  Settle;
  Designer.Undo;
  Settle;
  AssertEquals('each drop is one step of undo', SampleLfm, LfmText);
  KeepPicture('ComponentsAreDraggedInTheTree');
end;

procedure TMainFormDesignEditingTests.MenuItemsAreDraggedInTheTree;
const
  MenuLfm = 'object Form1: TForm1'#10'  Left = 300'#10'  Height = 200'#10 +
    '  Top = 200'#10'  Width = 300'#10'  ClientHeight = 200'#10 +
    '  ClientWidth = 300'#10'  LCLVersion = ''4.4.0.0'''#10 +
    '  object Menu1: TPopupMenu'#10'    Left = 20'#10'    Top = 20'#10 +
    '    object ItemA: TMenuItem'#10'      Caption = ''A'''#10'    end'#10 +
    '    object ItemB: TMenuItem'#10'      Caption = ''B'''#10'    end'#10 +
    '    object ItemC: TMenuItem'#10'      Caption = ''C'''#10'    end'#10 +
    '  end'#10'end'#10;
begin
  OpenDesign(MenuLfm, SampleUnit);
  DragInTree('ItemC', 'ItemA', 0);
  AssertEquals('above another', 'Form1,Menu1,ItemC,ItemA,ItemB',
    JoinNames(Inspector.TreeNames));
  DragInTree('ItemC', 'ItemA', 2);
  AssertEquals('below another', 'Form1,Menu1,ItemA,ItemC,ItemB',
    JoinNames(Inspector.TreeNames));
  DragInTree('ItemB', 'ItemA', 1);
  AssertEquals('into another', 'Form1,Menu1,ItemA,ItemB,ItemC',
    JoinNames(Inspector.TreeNames));
  AssertTrue('as a submenu', Has('      object ItemB: TMenuItem'#10,
    LfmText));
end;

procedure TMainFormDesignEditingTests.AControlIsAnchoredInTheAnchorEditor;
var
  Editor: TTyAnchorEditorFrame;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Editor := Form.DesignDesk.AnchorEditor;
  AssertFalse('it shows when it is asked for', Editor.Visible);
  Click('Button1');
  RunMenu('Anchor Editor');
  AssertTrue('the menu shows it', Editor.Visible);
  AssertTrue('the left side holds', Editor.LeftSwitch.Checked);
  AssertFalse('the right one does not', Editor.RightSwitch.Checked);
  AssertEquals('the parent and the neighbours are offered',
    'Form1,Panel1,Button2', JoinNames(Editor.Targets));
  Editor.LeftTarget.ItemIndex := 2;
  Settle;
  AssertTrue('the left side goes to the panel', Has(
    '    AnchorSideLeft.Control = Panel1'#10 +
    '    AnchorSideLeft.Side = asrBottom'#10, LfmText));
  AssertEquals('to its right side, as one expects of a neighbour', 2,
    Editor.LeftSide.ItemIndex);
  Editor.LeftSpace.Value := 12;
  Settle;
  AssertTrue('with a space', Has('    BorderSpacing.Left = 12'#10, LfmText));
  AssertEquals('the button stands there', 16 + 200 + 12, Designer.Scene.
    Items[DesignSceneIndexOf(Designer.Scene, 'Button1')].Left);
  Editor.RightSwitch.Checked := True;
  Settle;
  AssertTrue('the right side holds too', Has(
    '    Anchors = [akTop, akLeft, akRight]'#10, LfmText));
  KeepPicture('AControlIsAnchoredInTheAnchorEditor-editor');
  Click('Button2');
  AssertEquals('another control shows its own', 0,
    Editor.LeftTarget.ItemIndex);
  Designer.Undo;
  Settle;
  Designer.Undo;
  Settle;
  Designer.Undo;
  Settle;
  AssertEquals('each is one step', SampleLfm, LfmText);
  RunMenu('Anchor Editor');
  AssertFalse('and the menu takes it away', Editor.Visible);
end;

procedure TMainFormDesignEditingTests.AComponentIsChangedToAnotherClass;
var
  Frame: TTyChangeClassFrame;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Frame := Form.DesignDesk.ChangeClass;
  Click('Button1');
  RunMenu('Change Class...');
  AssertTrue('the classes are offered', Frame.Visible);
  AssertFalse('nothing is chosen yet', Frame.ChangeButton.Enabled);
  AssertFalse('a timer is no control', Frame.Pick('TTimer'));
  AssertTrue('a bitmap button is one', Frame.Pick('TBitBtn'));
  KeepPicture('AComponentIsChangedToAnotherClass-offer');
  Frame.ChangeButton.Click;
  Settle;
  AssertFalse('the offer goes', Frame.Visible);
  AssertTrue('the form has the new class', Has(
    '  object Button1: TBitBtn'#10, LfmText));
  AssertTrue('with its handler', Has('    OnClick = Button1Click'#10,
    LfmText));
  AssertTrue('so does the unit', Has('    Button1: TBitBtn;'#10,
    UnitText));
  AssertFalse('and not the old one', Has('Button1: TButton', UnitText));
  AssertTrue('which uses its unit', Has('Buttons', UnitText));
  Designer.Undo;
  Settle;
  AssertEquals('as one step', SampleLfm, LfmText);
end;

procedure TMainFormDesignEditingTests.FavoritesHaveAPageOfTheirOwn;
var
  Kept: string;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Kept := Inspector.Favorites;
  try
    Click('Button1');
    Inspector.PageTabs.TabIndex := 2;
    Settle;
    AssertNotNull('a usual property is there', Inspector.RowFor('Caption'));
    AssertNotNull('and an event', Inspector.RowFor('OnClick'));
    AssertNull('others are not', Inspector.RowFor('ModalResult'));
    ShowProperties;
    Inspector.RowGrid.ItemIndex := Inspector.RowGrid.DisplayIndexOf(
      Inspector.RowFor('ModalResult'));
    Inspector.RowMenu.OnPopup(Inspector.RowMenu);
    AssertEquals('Add to Favorites', Inspector.FavoriteItem.Caption);
    Inspector.FavoriteItem.Click;
    Inspector.PageTabs.TabIndex := 2;
    Settle;
    AssertNotNull('what is added is there', Inspector.RowFor('ModalResult'));
    AssertTrue('and is remembered', Has('ModalResult',
      Form.Settings.DesignFavorites));
    Inspector.RowGrid.ItemIndex := Inspector.RowGrid.DisplayIndexOf(
      Inspector.RowFor('ModalResult'));
    Inspector.RowMenu.OnPopup(Inspector.RowMenu);
    AssertEquals('Remove from Favorites', Inspector.FavoriteItem.Caption);
    Inspector.FavoriteItem.Click;
    AssertNull('and goes again', Inspector.RowFor('ModalResult'));
  finally
    Inspector.Favorites := Kept;
    ShowProperties;
  end;
end;

procedure TMainFormDesignEditingTests.ComponentsThatAreNotSeenCanBeHidden;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Timer1');
  AssertEquals('a timer is selected by its icon', 'Timer1', Selected);
  RunMenu('Show Non-Visual Components');
  AssertFalse('the option is off', Canvas.Options.ShowIcons);
  try
    Click('Timer1');
    AssertEquals('what is hidden is not clicked', 'Form1', Selected);
  finally
    RunMenu('Show Non-Visual Components');
  end;
  Click('Timer1');
  AssertEquals('and is there again', 'Timer1', Selected);
end;

procedure TMainFormDesignEditingTests.AligningAndOrderingFromTheMenu;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  Click('Panel1', [ssShift]);
  RunMenu('Align>Align Tops');
  AssertTrue('the panel is as high as the button', Has(
    '    Left = 16'#10'    Height = 104'#10'    Top = 24'#10, LfmText));
  Click('Button1');
  Click('Button2', [ssShift]);
  RunMenu('Size>Make Same Width');
  AssertEquals('the second is as wide as the first', -1, LineOf(LfmText,
    'Width = 99'));
  Click('Panel1');
  RunMenu('Z-order>Bring to Front');
  AssertTrue('the panel is drawn last', Pos('object Panel1', LfmText) >
    Pos('object Button2', LfmText));
  Click('Button2');
  RunMenu('Change Parent>Panel1: TPanel');
  AssertTrue('the button moves into the panel',
    Has('    object Button2: TButton'#10, LfmText));
end;

procedure TMainFormDesignEditingTests.AMenuIsBuiltItemByItem;
var
  Editor: TTyMenuEditorFrame;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Editor := Form.DesignDesk.MenuEditor;
  AssertFalse('no menu, no menu editor', Editor.Visible);
  PickComponent('TMainMenu');
  MouseDown(200, 200);
  MouseUp(200, 200);
  Settle;
  AssertTrue('a menu brings its editor', Editor.Visible);
  AssertTrue('the form takes the menu', Has('  Menu = MainMenu1'#10,
    LfmText));
  Editor.ItemButton.Click;
  Settle;
  AssertEquals('the new item is selected', 'MenuItem1', Selected);
  TypeValue('Caption', '&File');
  Editor.ChildButton.Click;
  Settle;
  TypeValue('Caption', '&Open...');
  TypeValue('ShortCut', 'Ctrl+O');
  Editor.LineButton.Click;
  Settle;
  Editor.ItemButton.Click;
  Settle;
  TypeValue('Caption', 'E&xit');
  KeepPicture('AMenuIsBuiltItemByItem-items');
  AssertEquals('the items stand in order',
    'MenuItem1,MenuItem2,Separator1,MenuItem3', JoinNames(Editor.Names));
  AssertTrue('and are written like Lazarus writes them',
    Has('    object MenuItem1: TMenuItem'#10 +
    '      Caption = ''&File'''#10 +
    '      object MenuItem2: TMenuItem'#10 +
    '        Caption = ''&Open...'''#10 +
    '        ShortCut = 16463'#10'      end'#10 +
    '      object Separator1: TMenuItem'#10 +
    '        Caption = ''-'''#10'      end'#10, LfmText));
  Editor.UpButton.Click;
  Settle;
  AssertEquals('an item moves up',
    'MenuItem1,MenuItem2,MenuItem3,Separator1', JoinNames(Editor.Names));
  Editor.OutButton.Click;
  Settle;
  AssertEquals('and out of its submenu', 'MenuItem1', JoinNames(
    [Designer.Scene.Items[DesignSceneIndexOf(Designer.Scene,
    'MenuItem1')].Name]));
  AssertEquals('to the menu itself', 'MainMenu1', Designer.Scene.Items[
    DesignSceneIndexOf(Designer.Scene, 'MenuItem3')].ParentName);
  Editor.DeleteButton.Click;
  Settle;
  AssertFalse('and goes', Has('MenuItem3', LfmText));
  Editor.Pick('MenuItem2');
  Settle;
  Editor.ClickButton.Click;
  Settle;
  AssertTrue('its handler is made',
    Has('procedure TForm1.MenuItem2Click(Sender: TObject);', UnitText));
end;

type
  THostWindowSearch = record
    ProcessId: DWORD;
    Found: HWND;
  end;
  PHostWindowSearch = ^THostWindowSearch;

function TakeHostWindow(AWindow: HWND; ASearch: LPARAM): WINBOOL; stdcall;
var
  Owner: DWORD;
  Bounds: TRect;
begin
  Result := True;
  Owner := 0;
  GetWindowThreadProcessId(AWindow, @Owner);
  if (Owner <> PHostWindowSearch(ASearch)^.ProcessId) or
    not IsWindowVisible(AWindow) or not GetWindowRect(AWindow, Bounds) or
    (Bounds.Right <= Bounds.Left) or (Bounds.Left < -20000) then
    Exit;
  PHostWindowSearch(ASearch)^.Found := AWindow;
  Result := False;
end;

function TMainFormDesignEditingTests.HostWindow: PtrUInt;
var
  Deadline: QWord;
  Search: THostWindowSearch;
begin
  Search.ProcessId := Designer.Client.HostProcessId;
  Search.Found := 0;
  Deadline := GetTickCount64 + 60000;
  repeat
    Hold(50);
    EnumWindows(@TakeHostWindow, LPARAM(@Search));
  until (Search.Found <> 0) or (GetTickCount64 >= Deadline);
  Result := Search.Found;
end;

procedure TMainFormDesignEditingTests.PressAt(AWindow: PtrUInt; AX,
  AY: Integer);
var
  Bounds: TRect;
  Before: TPoint;
begin
  Before := Default(TPoint);
  GetCursorPos(Before);
  AssertTrue('the window has a place', GetWindowRect(AWindow, Bounds));
  SetCursorPos(Bounds.Left + AX, Bounds.Top + AY);
  try
    Hold(150);
    PostMessage(AWindow, WM_MOUSEMOVE, 0, MakeLong(AX, AY));
    PostMessage(AWindow, WM_LBUTTONDOWN, MK_LBUTTON, MakeLong(AX, AY));
    PostMessage(AWindow, WM_LBUTTONUP, 0, MakeLong(AX, AY));
    Hold(600);
  finally
    SetCursorPos(Before.X, Before.Y);
  end;
end;

procedure TMainFormDesignEditingTests.ACollectionIsEditedInItsOwnWindow;
const
  StatusLfm = 'object Form1: TForm1'#10'  Left = 300'#10'  Height = 200'#10 +
    '  Top = 200'#10'  Width = 300'#10'  ClientHeight = 200'#10 +
    '  ClientWidth = 300'#10'  object StatusBar1: TStatusBar'#10 +
    '    Left = 0'#10'    Height = 23'#10'    Top = 177'#10 +
    '    Width = 300'#10'    Panels = <>'#10'    SimplePanel = False'#10 +
    '  end'#10'end'#10;
var
  Editor, Tools: HWND;
begin
  OpenDesign(StatusLfm, SampleUnit);
  Click('StatusBar1');
  Inspector.RowGrid.OnEditRow(Inspector.RowGrid,
    Inspector.RowFor('Panels'));
  Editor := HostWindow;
  AssertTrue('the editor of the collection opens', Editor <> 0);
  Settle;
  AssertFalse('it does not keep the designer waiting', Designer.Waiting);
  Tools := FindWindowEx(Editor, 0, 'Window', 'ToolBar1');
  AssertTrue('it has its buttons', Tools <> 0);
  PressAt(Tools, 22, 20);
  Settle;
  AssertTrue('what it adds is in the form', Has('    Panels = <    '#10 +
    '      item'#10, LfmText));
  AssertEquals('and is selected', 'StatusBar1.Panels[0]', Selected);
  TypeValue('Text', 'Ready');
  AssertTrue('its properties are changed in the inspector',
    Has('        Text = ''Ready'''#10, LfmText));
  PostMessage(Editor, WM_CLOSE, 0, 0);
  Hold(300);
  Designer.Undo;
  Settle;
  AssertFalse('and undone', Has('Ready', LfmText));
end;

procedure TMainFormDesignEditingTests.ADialogOfTheDesignerIsPointedAt;
var
  Dialog: HWND;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Edit1');
  Inspector.RowGrid.OnEditRow(Inspector.RowGrid,
    Inspector.RowFor('Font'));
  Dialog := HostWindow;
  AssertTrue('the dialog opens', Dialog <> 0);
  Hold(1500);
  AssertTrue('the designer waits for it', Designer.Waiting);
  AssertTrue('and the canvas says so', Canvas.StateAlert.Visible);
  AssertEquals('An editor of the designer is open in its own window.',
    Canvas.StateAlert.Message);
  AssertEquals('it can be brought to the front', 'Show It',
    Canvas.StateAlert.Actions[0].Caption);
  MouseDown(245, 30);
  MouseUp(245, 30);
  AssertEquals('another component can be selected meanwhile', 'Button1',
    Selected);
  PostMessage(Dialog, WM_CLOSE, 0, 0);
  Settle;
  Hold(500);
  Settle;
  AssertEquals('and is inspected when the dialog closes', 'Button1',
    PropertyText('Name'));
  AssertFalse('the notice goes with the dialog',
    Canvas.StateAlert.Visible);
  AssertEquals('nothing is changed by closing it', SampleLfm, LfmText);
end;

function TakeButton(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Bounds: TRect;
  Caption, Kind: array[0..63] of WideChar;
begin
  Result := True;
  Caption[0] := #0;
  Kind[0] := #0;
  GetWindowTextW(AWindow, @Caption[0], Length(Caption));
  GetClassNameW(AWindow, @Kind[0], Length(Kind));
  if not SameText(string(UnicodeString(PWideChar(@Kind[0]))), 'Button') or
    not IsWindowVisible(AWindow) or not GetWindowRect(AWindow, Bounds) then
    Exit;
  PButtonSearch(AData)^.Buttons.AddObject(Format('%.6d %s', [Bounds.Left +
    100000, UTF8Encode(UnicodeString(PWideChar(@Caption[0])))]),
    TObject(AWindow));
end;

procedure PressButton(ADialog: HWND; const ACaption: string;
  APlace: Integer = 0);
var
  Index: Integer;
  Search: TButtonSearch;
begin
  Search.Buttons := TStringList.Create;
  try
    EnumChildWindows(ADialog, @TakeButton, LPARAM(@Search));
    Search.Buttons.Sort;
    for Index := 0 to Search.Buttons.Count - 1 do
    begin
      if Copy(Search.Buttons[Index], 8, MaxInt) <> ACaption then
        Continue;
      if APlace = 0 then
      begin
        PostMessage(HWND(Search.Buttons.Objects[Index]), BM_CLICK, 0, 0);
        Exit;
      end;
      Dec(APlace);
    end;
    TAssert.Fail('the dialog has a button "' + ACaption + '" among ' +
      Search.Buttons.CommaText);
  finally
    Search.Buttons.Free;
  end;
end;

procedure TMainFormDesignEditingTests.WhatADialogAppliesIsSeenAtOnce;
const
  GridLfm = 'object Form1: TForm1'#10'  Left = 300'#10'  Height = 200'#10 +
    '  Top = 200'#10'  Width = 300'#10'  ClientHeight = 200'#10 +
    '  ClientWidth = 300'#10'  LCLVersion = ''4.4.0.0'''#10 +
    '  object Grid1: TStringGrid'#10'    Left = 8'#10 +
    '    Height = 120'#10'    Top = 8'#10'    Width = 200'#10 +
    '    ColCount = 2'#10'    RowCount = 2'#10'    TabOrder = 0'#10 +
    '    Cells = ('#10'      1'#10'      1'#10'      1'#10 +
    '      ''Hello'''#10'    )'#10'  end'#10'end'#10;
  ApplyPlace = 2;
var
  Before: string;
  Dialog: HWND;
begin
  OpenDesign(GridLfm, SampleUnit);
  Click('Grid1');
  Before := Designer.Frame.FilePath;
  Designer.EditDefault(Rect(0, 0, 800, 600));
  Dialog := HostWindow;
  AssertTrue('the dialog opens', Dialog <> 0);
  Hold(800);
  AssertEquals('the picture stays while nothing is applied', Before,
    Designer.Frame.FilePath);
  PressButton(Dialog, 'Clean');
  PressButton(Dialog, '', ApplyPlace);
  Hold(1500);
  AssertTrue('the dialog is still open', Designer.Waiting);
  AssertTrue('and the form shows what it applied',
    Designer.Frame.FilePath <> Before);
  AssertEquals('the text waits for the dialog to close', GridLfm, LfmText);
  PostMessage(Dialog, WM_CLOSE, 0, 0);
  Settle;
  Hold(300);
  AssertFalse('then the text has it', Has('Hello', LfmText));
  Designer.Undo;
  Settle;
  AssertEquals('as one step', GridLfm, LfmText);
end;

procedure TMainFormDesignEditingTests.TheTabOrderIsClicked;
begin
  OpenDesign(SampleLfm, SampleUnit);
  RunMenu('Tab Order (click the controls in order)');
  AssertTrue('the numbers show', Canvas.Ordering);
  Click('Button2');
  AssertTrue('the first click is the first one', Has(
    '    Caption = ''Button2'''#10'    TabOrder = 0'#10, LfmText));
  Click('Button1');
  AssertTrue('the second the second', Has(
    '    TabOrder = 1'#10, LfmText));
  Key(VK_ESCAPE);
  AssertFalse('Esc ends it', Canvas.Ordering);
end;

procedure TMainFormDesignEditingTests.ATabOfAPageControlIsShown;
var
  Bounds: TRect;
begin
  OpenDesign(SampleLfm, SampleUnit);
  PickComponent('TPageControl');
  Drag(16, 136, 312, 280);
  RunMenu('Add Page');
  Click('PageControl1');
  RunMenu('Add Page');
  AssertTrue('two pages', Has('object TabSheet2: TTabSheet', LfmText));
  AssertTrue(DesignSceneBounds(Designer.Scene, 'PageControl1', Bounds));
  MouseDown(Bounds.Left + 20, Bounds.Top + 8);
  MouseUp(Bounds.Left + 20, Bounds.Top + 8);
  Settle;
  AssertTrue('a click on a tab shows its page',
    Has('ActivePage = TabSheet1', LfmText));
end;

procedure TMainFormDesignEditingTests.TextTypedInTheLfmChangesTheDesign;
var
  Bounds: TRect;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  ModuleSwitch.ItemIndex := 2;
  Form.Poll;
  Form.Controller.CommitDocumentEdit(Form.Controller.Document,
    UTF8Decode(StringReplace(SampleLfm, 'Left = 240', 'Left = 120', [])));
  ModuleSwitch.ItemIndex := 1;
  WaitForDesign;
  AssertTrue(DesignSceneBounds(Designer.Scene, 'Button1', Bounds));
  AssertEquals('the button stands where the text says', 120, Bounds.Left);
  AssertEquals('and is still selected', 'Button1', Selected);
end;

procedure TMainFormDesignEditingTests.AMissingClassSaysSoAndOffersTheText;
begin
  WriteTestFile(Root + 'ghost.lfm', StringReplace(SampleLfm, 'TEdit',
    'TGhostEdit', []));
  WriteTestFile(Root + 'ghost.pas', StringReplace(SampleUnit, 'unit1',
    'ghost', []));
  OpenExisting(Root + 'ghost.pas');
  AssertTrue('the form is refused', Designer.State = tdsRefused);
  AssertTrue('the bar names the class: ' + Canvas.StateAlert.Message,
    Has('TGhostEdit', Canvas.StateAlert.Message));
  AssertEquals('and offers a way on', 'Designer Packages...',
    Canvas.StateAlert.Actions[0].Caption);
  AssertEquals('and another', 'Edit as Text',
    Canvas.StateAlert.Actions[1].Caption);
  Canvas.StateAlert.OnAction(Canvas.StateAlert,
    Canvas.StateAlert.Actions[1]);
  Hold(100);
  AssertTrue('which leads to the text', Form.EditorTabs[
    Form.EditorTabs.Active].View = mvLfm);
end;

procedure TMainFormDesignEditingTests.TheDesignerIsRestartedByACommand;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  TypeValue('Caption', 'Kept');
  Form.OpenQuickPick(qplCommands);
  Form.InvokeQuickPickItemForTest('workbench.restartdesigner');
  Hold(100);
  WaitForDesign;
  AssertTrue('it is back: ' + Designer.Reason, Designer.State = tdsReady);
  AssertEquals('in a new process', 2, Designer.Client.Starts);
  AssertTrue('with the work', Has('Caption = ''Kept''', LfmText));
end;

procedure TMainFormDesignEditingTests.AKilledHostComesBackWithTheWork;
var
  Answer: string;
begin
  OpenDesign(SampleLfm, SampleUnit);
  Click('Button1');
  TypeValue('Caption', 'Kept');
  RunCommand('taskkill', ['/F', '/PID',
    IntToStr(Designer.Client.HostProcessId)], Answer, [poNoConsole]);
  Hold(500);
  WaitForDesign;
  AssertTrue('another host works on', Designer.State = tdsReady);
  AssertEquals('two hosts ran', 2, Designer.Client.Starts);
  AssertTrue('nothing is lost', Has('Caption = ''Kept''', LfmText));
  AssertTrue('the user is told: ' + Canvas.StateAlert.Message,
    Canvas.StateAlert.Visible);
  Click('Button2');
  TypeValue('Caption', 'Works');
  AssertTrue('and it can be used', Has('Caption = ''Works''', LfmText));
end;

procedure TMainFormDesignEditingTests.TheGridOptionsAreRemembered;
begin
  OpenDesign(SampleLfm, SampleUnit);
  AssertTrue('a grid at first', Canvas.Options.ShowGrid and
    Canvas.Options.SnapToGrid);
  RunMenu('Grid and Guide Lines>Snap to Grid');
  AssertFalse('it is off', Canvas.Options.SnapToGrid);
  Click('Button1');
  Canvas.Options := Canvas.Options;
  RunMenu('Grid and Guide Lines>Snap to Guide Lines');
  Drag(250, 30, 253, 47);
  AssertTrue('a drag stops anywhere: ' + PropertyText('Left'),
    PropertyText('Left') = '243');
  AssertTrue('the settings know', Has('1,0,0,8',
    Form.Settings.DesignOptions));
end;

initialization
  RegisterTest(TMainFormDesignEditingTests);
end.
