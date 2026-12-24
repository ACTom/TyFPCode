unit test_design_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Types, Forms, fpcunit, tyControls.Segmented,
  tyfpcode.core.settings, tyfpcode.mainform, tyfpcode.app.designer,
  tyfpcode.app.editortabs, tyfpcode.design.details,
  tyfpcode.ui.designcanvas, tyfpcode.ui.objectinspector,
  tyfpcode.ui.componentpalette, tyfpcode.ui.optionsframe;

type
  TTyDesignWindowTestCase = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    procedure MakeWindow;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
    procedure Restart; virtual;
    procedure AssertTidy(AOptions: TTyOptionsFrame; const AWhere: string);
    function DialogOf(AFrame: TControl): TCustomForm;
    function Canvas: TTyDesignCanvasFrame;
    function Designer: TTyDesigner;
    function Inspector: TTyObjectInspectorFrame;
    function Palette: TTyComponentPaletteFrame;
    function ModuleSwitch: TTySegmented;
    function LfmText: string;
    function UnitText: string;
    function LfmOnDisk: string;
    function UnitOnDisk: string;
    function LineOf(const AText, ALine: string): Integer;
    function PropertyText(const APath: string): string;
    function RowOf(const APath: string): TTyDesignRow;
    procedure Click(const AName: string; AShift: TShiftState = [];
      AButton: TMouseButton = mbLeft);
    procedure DoubleClick(const AName: string);
    procedure Drag(AFromX, AFromY, AToX, AToY: Integer;
      AShift: TShiftState = []);
    procedure Hold(AMilliseconds: Integer);
    procedure KeepPicture(const AName: string);
    procedure KeepPictureOf(AControl: TWinControl; const AName: string);
    procedure KeepPictureOf(AControl: TWinControl; const AName: string;
      const AInFront: array of TWinControl);
    procedure Key(AKey: Word; AShift: TShiftState = []);
    procedure MouseDown(AX, AY: Integer; AShift: TShiftState = [];
      AButton: TMouseButton = mbLeft);
    procedure MouseMove(AX, AY: Integer; AShift: TShiftState = []);
    procedure MouseUp(AX, AY: Integer; AShift: TShiftState = [];
      AButton: TMouseButton = mbLeft);
    procedure OpenDesign(const ALfm, AUnit: RawByteString;
      const AName: string = 'unit1');
    procedure OpenExisting(const APath: string);
    procedure RunMenu(const APath: string);
    procedure DragInTree(const AName, ATarget: string; AThird: Integer);
    procedure Settle;
    procedure ShowEvents;
    procedure ShowProperties;
    procedure TypeValue(const APath, AText: string);
    procedure WaitForDesign;
    property Form: TMainForm read FForm;
    property Root: string read FRoot;
  end;

const
  DesignTimeoutMs = QWord(60000);

  SampleLfm =
    'object Form1: TForm1'#10 +
    '  Left = 300'#10 +
    '  Height = 300'#10 +
    '  Top = 200'#10 +
    '  Width = 400'#10 +
    '  Caption = ''Form1'''#10 +
    '  ClientHeight = 300'#10 +
    '  ClientWidth = 400'#10 +
    '  LCLVersion = ''4.4.0.0'''#10 +
    '  object Panel1: TPanel'#10 +
    '    Left = 16'#10 +
    '    Height = 104'#10 +
    '    Top = 16'#10 +
    '    Width = 200'#10 +
    '    Caption = ''Panel1'''#10 +
    '    ClientHeight = 104'#10 +
    '    ClientWidth = 200'#10 +
    '    TabOrder = 0'#10 +
    '    object Edit1: TEdit'#10 +
    '      Left = 16'#10 +
    '      Height = 23'#10 +
    '      Top = 16'#10 +
    '      Width = 80'#10 +
    '      TabOrder = 0'#10 +
    '      Text = ''Edit1'''#10 +
    '    end'#10 +
    '  end'#10 +
    '  object Button1: TButton'#10 +
    '    Left = 240'#10 +
    '    Height = 25'#10 +
    '    Top = 24'#10 +
    '    Width = 75'#10 +
    '    Caption = ''Button1'''#10 +
    '    OnClick = Button1Click'#10 +
    '    TabOrder = 1'#10 +
    '  end'#10 +
    '  object Button2: TButton'#10 +
    '    Left = 240'#10 +
    '    Height = 25'#10 +
    '    Top = 72'#10 +
    '    Width = 99'#10 +
    '    Caption = ''Button2'''#10 +
    '    TabOrder = 2'#10 +
    '  end'#10 +
    '  object Timer1: TTimer'#10 +
    '    Left = 320'#10 +
    '    Top = 200'#10 +
    '  end'#10 +
    'end'#10;

  SampleUnit =
    'unit unit1;'#10 +
    #10 +
    '{$mode objfpc}{$H+}'#10 +
    #10 +
    'interface'#10 +
    #10 +
    'uses'#10 +
    '  Classes, SysUtils, Forms, Controls, StdCtrls, ExtCtrls;'#10 +
    #10 +
    'type'#10 +
    '  TForm1 = class(TForm)'#10 +
    '    Panel1: TPanel;'#10 +
    '    Edit1: TEdit;'#10 +
    '    Button1: TButton;'#10 +
    '    Button2: TButton;'#10 +
    '    Timer1: TTimer;'#10 +
    '    procedure Button1Click(Sender: TObject);'#10 +
    '  end;'#10 +
    #10 +
    'var'#10 +
    '  Form1: TForm1;'#10 +
    #10 +
    'implementation'#10 +
    #10 +
    '{$R *.lfm}'#10 +
    #10 +
    'procedure TForm1.Button1Click(Sender: TObject);'#10 +
    'begin'#10 +
    '  Caption := Edit1.Text;'#10 +
    'end;'#10 +
    #10 +
    'end.'#10;

implementation

uses
  Graphics, Menus, tyControls.TreeView,
  tyControls.ValueListEditor, tyfpcode.core.document, tyfpcode.design.scene,
  tyfpcode.ui.framedialog, tyfpcode.ui.optionrow, test_support;

type
  TTyControlAccess = class(TControl);
  TTyTreeAccess = class(TTyTreeView);

procedure TTyDesignWindowTestCase.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-designform-'));
  MakeWindow;
end;

type
  TTyExceptionCatcher = class
  public
    Told: string;
    procedure Catch(Sender: TObject; E: Exception);
  end;

procedure TTyExceptionCatcher.Catch(Sender: TObject; E: Exception);
var
  Frame: Integer;
begin
  if Told <> '' then
    Exit;
  Told := Format('%s: %s at %p', [E.ClassName, E.Message, ExceptAddr]);
  for Frame := 0 to ExceptFrameCount - 1 do
    Told := Told + Format(' %p', [ExceptFrames[Frame]]);
end;

procedure TTyDesignWindowTestCase.MakeWindow;
var
  Catcher: TTyExceptionCatcher;
  Told: string;
begin
  Catcher := TTyExceptionCatcher.Create;
  try
    Application.OnException := @Catcher.Catch;
    FForm := TMainForm.Create(nil);
    Application.OnException := nil;
    Told := Catcher.Told;
  finally
    Application.OnException := nil;
    Catcher.Free;
  end;
  AssertEquals('the window opens without an exception', '', Told);
end;

procedure TTyDesignWindowTestCase.Restart;
begin
  FreeAndNil(FForm);
  MakeWindow;
end;

procedure TTyDesignWindowTestCase.TearDown;
var
  FailedPath, StateDirectory: string;
  Removed: Boolean;
begin
  KeepPicture(TestName);
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
  inherited TearDown;
  AssertTrue('the design form test tree is removed: ' + FailedPath, Removed);
end;

procedure TTyDesignWindowTestCase.KeepPicture(const AName: string);
begin
  if Assigned(FForm) and FForm.Visible then
    KeepPictureOf(FForm, AName);
end;

function TTyDesignWindowTestCase.DialogOf(AFrame: TControl): TCustomForm;
begin
  AssertNotNull('the page is there', AFrame);
  Result := GetParentForm(AFrame);
  AssertTrue('it has a window of its own', Result <> Form);
end;

procedure TTyDesignWindowTestCase.AssertTidy(AOptions: TTyOptionsFrame;
  const AWhere: string);
var
  Ids: TStringArray;
  Index, Other: Integer;
  Part: TControl;
  Place: TRect;
  Row: TTyOptionRowFrame;

  function Named(AAt: Integer): string;
  begin
    Result := AWhere + ': ' + Ids[AAt];
  end;

begin
  Ids := AOptions.ShownIds;
  for Index := 0 to High(Ids) do
  begin
    Row := AOptions.RowOf(Ids[Index]);
    AssertTrue(Named(Index) + ' stays within the page', (Row.Left >= 0) and
      (Row.Left + Row.Width <= Row.Parent.ClientWidth));
    for Other := 0 to Row.ControlCount - 1 do
    begin
      Part := Row.Controls[Other];
      if Part.Visible then
        AssertTrue(Format('%s holds its %s %d,%d %dx%d in %dx%d',
          [Named(Index), Part.Name, Part.Left, Part.Top, Part.Width,
          Part.Height, Row.Width, Row.Height]), (Part.Left >= 0) and
          (Part.Top >= 0) and (Part.Left + Part.Width <= Row.Width) and
          (Part.Top + Part.Height <= Row.Height));
    end;
    if Index = 0 then
      Continue;
    AssertTrue(Named(Index) + ' comes after the one before', (Row.Top >
      AOptions.RowOf(Ids[Index - 1]).Top) or ((Row.Top =
      AOptions.RowOf(Ids[Index - 1]).Top) and (Row.Left >
      AOptions.RowOf(Ids[Index - 1]).Left)));
    for Other := 0 to Index - 1 do
      AssertFalse(Named(Index) + ' lies over ' + Ids[Other],
        IntersectRect(Place, Row.BoundsRect,
        AOptions.RowOf(Ids[Other]).BoundsRect));
  end;
end;

procedure TTyDesignWindowTestCase.KeepPictureOf(AControl: TWinControl;
  const AName: string);
begin
  KeepPictureOf(AControl, AName, []);
end;

procedure TTyDesignWindowTestCase.KeepPictureOf(AControl: TWinControl;
  const AName: string; const AInFront: array of TWinControl);
var
  Folder: string;
  Front: TWinControl;
  Place: TPoint;
  Picture: Graphics.TBitmap;
  Portable: TPortableNetworkGraphic;
  X, Y: Integer;
begin
  Folder := SysUtils.GetEnvironmentVariable('TYFPCODE_TEST_PICTURES');
  if Folder = '' then
    Exit;
  Picture := Graphics.TBitmap.Create;
  Portable := TPortableNetworkGraphic.Create;
  try
    Picture.PixelFormat := pf32bit;
    Picture.SetSize(AControl.Width, AControl.Height);
    AControl.PaintTo(Picture.Canvas, 0, 0);
    for Front in AInFront do
      if Front.Visible then
      begin
        Place := AControl.ScreenToClient(Front.ClientToScreen(Point(0, 0)));
        Front.PaintTo(Picture.Canvas, Place.X, Place.Y);
      end;
    for Y := 0 to Picture.Height - 1 do
      for X := 0 to Picture.Width - 1 do
        PLongWord(Picture.ScanLine[Y] + X * 4)^ :=
          PLongWord(Picture.ScanLine[Y] + X * 4)^ or LongWord($FF000000);
    Portable.Assign(Picture);
    Portable.SaveToFile(IncludeTrailingPathDelimiter(Folder) + AName +
      '.png');
  finally
    Portable.Free;
    Picture.Free;
  end;
end;

function TTyDesignWindowTestCase.Canvas: TTyDesignCanvasFrame;
begin
  Result := FForm.DesignCanvas;
end;

function TTyDesignWindowTestCase.Designer: TTyDesigner;
begin
  AssertNotNull('the window has a designer', FForm.DesignDesk);
  Result := FForm.DesignDesk.Designer;
end;

function TTyDesignWindowTestCase.Inspector: TTyObjectInspectorFrame;
begin
  Result := FForm.InspectorFrame;
end;

function TTyDesignWindowTestCase.Palette: TTyComponentPaletteFrame;
begin
  Result := FForm.PaletteFrame;
end;

function TTyDesignWindowTestCase.ModuleSwitch: TTySegmented;
begin
  Result := FForm.FindComponent('ModuleSwitch') as TTySegmented;
  AssertNotNull('the window has a module switch', Result);
end;

function TTyDesignWindowTestCase.LfmText: string;
begin
  Result := StringReplace(UTF8Encode(FForm.Controller.DocumentOfPath(
    Designer.LfmPath).Text), #13, '', [rfReplaceAll]);
end;

function TTyDesignWindowTestCase.UnitText: string;
begin
  Result := StringReplace(UTF8Encode(FForm.Controller.DocumentOfPath(
    Designer.UnitPath).Text), #13, '', [rfReplaceAll]);
end;

function TTyDesignWindowTestCase.LfmOnDisk: string;
begin
  Result := StringReplace(ReadTestFile(Designer.LfmPath), #13, '',
    [rfReplaceAll]);
end;

function TTyDesignWindowTestCase.UnitOnDisk: string;
begin
  Result := StringReplace(ReadTestFile(Designer.UnitPath), #13, '',
    [rfReplaceAll]);
end;

function TTyDesignWindowTestCase.LineOf(const AText,
  ALine: string): Integer;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := AText;
    for Result := 0 to Lines.Count - 1 do
      if Trim(Lines[Result]) = ALine then
        Exit;
    Result := -1;
  finally
    Lines.Free;
  end;
end;

procedure TTyDesignWindowTestCase.Hold(AMilliseconds: Integer);
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + QWord(AMilliseconds);
  repeat
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(5);
  until GetTickCount64 >= Deadline;
end;

procedure TTyDesignWindowTestCase.WaitForDesign;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DesignTimeoutMs;
  while not (Designer.State in [tdsReady, tdsRefused, tdsStopped]) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(5);
  end;
  Settle;
end;

procedure TTyDesignWindowTestCase.Settle;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DesignTimeoutMs;
  repeat
    FForm.Poll;
    Application.ProcessMessages;
    if not Designer.Waiting and (Designer.Client.PendingCount = 0) then
      Break;
    Sleep(5);
  until GetTickCount64 >= Deadline;
  FForm.Poll;
  Application.ProcessMessages;
  AssertEquals('the designer answered everything', 0,
    Designer.Client.PendingCount);
end;

procedure TTyDesignWindowTestCase.OpenExisting(const APath: string);
begin
  FForm.Show;
  AssertTrue('the form unit opens', FForm.OpenDocument(APath));
  FForm.Poll;
  AssertTrue('as a module tab', FForm.EditorTabs[FForm.EditorTabs.Active].Kind =
    etkModule);
  ModuleSwitch.ItemIndex := 1;
  FForm.Poll;
  WaitForDesign;
end;

procedure TTyDesignWindowTestCase.OpenDesign(const ALfm,
  AUnit: RawByteString; const AName: string);
begin
  WriteTestFile(FRoot + AName + '.lfm', ALfm);
  WriteTestFile(FRoot + AName + '.pas', AUnit);
  OpenExisting(FRoot + AName + '.pas');
  AssertTrue('the form opens in the designer: ' + Designer.Reason,
    Designer.State = tdsReady);
end;

procedure TTyDesignWindowTestCase.MouseDown(AX, AY: Integer;
  AShift: TShiftState; AButton: TMouseButton);
var
  Place: TPoint;
begin
  Place := Canvas.SurfacePoint(AX, AY);
  if AButton = mbLeft then
    Include(AShift, ssLeft)
  else
    Include(AShift, ssRight);
  TTyControlAccess(Canvas.CanvasSurface).MouseDown(AButton, AShift, Place.X,
    Place.Y);
end;

procedure TTyDesignWindowTestCase.MouseMove(AX, AY: Integer;
  AShift: TShiftState);
var
  Place: TPoint;
begin
  Place := Canvas.SurfacePoint(AX, AY);
  TTyControlAccess(Canvas.CanvasSurface).MouseMove(AShift, Place.X, Place.Y);
end;

procedure TTyDesignWindowTestCase.MouseUp(AX, AY: Integer;
  AShift: TShiftState; AButton: TMouseButton);
var
  Place: TPoint;
begin
  Place := Canvas.SurfacePoint(AX, AY);
  TTyControlAccess(Canvas.CanvasSurface).MouseUp(AButton, AShift, Place.X,
    Place.Y);
end;

procedure TTyDesignWindowTestCase.Drag(AFromX, AFromY, AToX, AToY: Integer;
  AShift: TShiftState);
begin
  MouseDown(AFromX, AFromY, AShift);
  MouseMove((AFromX + AToX) div 2, (AFromY + AToY) div 2,
    AShift + [ssLeft]);
  MouseMove(AToX, AToY, AShift + [ssLeft]);
  MouseUp(AToX, AToY, AShift);
  Settle;
end;

procedure TTyDesignWindowTestCase.Click(const AName: string;
  AShift: TShiftState; AButton: TMouseButton);
var
  Bounds: TRect;
begin
  AssertTrue('the design places ' + AName, DesignSceneBounds(Designer.Scene,
    AName, Bounds));
  MouseDown(Bounds.Left + 3, Bounds.Top + 3, AShift, AButton);
  MouseUp(Bounds.Left + 3, Bounds.Top + 3, AShift, AButton);
  Settle;
end;

procedure TTyDesignWindowTestCase.DoubleClick(const AName: string);
begin
  Click(AName);
  TTyControlAccess(Canvas.CanvasSurface).DblClick;
  Settle;
end;

procedure TTyDesignWindowTestCase.Key(AKey: Word; AShift: TShiftState);
var
  Pressed: Word;
begin
  Pressed := AKey;
  Canvas.CanvasSurface.OnKeyDown(Canvas.CanvasSurface, Pressed, AShift);
  AssertEquals('the canvas takes the key', 0, Pressed);
  Settle;
end;

function TTyDesignWindowTestCase.RowOf(const APath: string): TTyDesignRow;
var
  Index: Integer;
begin
  Index := Inspector.RowIndexOf(APath);
  AssertTrue('the inspector has a row ' + APath, Index >= 0);
  Result := Designer.Rows.Rows[Index];
end;

function TTyDesignWindowTestCase.PropertyText(const APath: string): string;
begin
  Result := RowOf(APath).Value;
end;

procedure TTyDesignWindowTestCase.ShowEvents;
begin
  Inspector.PageTabs.TabIndex := 1;
end;

procedure TTyDesignWindowTestCase.ShowProperties;
begin
  Inspector.PageTabs.TabIndex := 0;
end;

procedure TTyDesignWindowTestCase.TypeValue(const APath, AText: string);
var
  Row: TTyValueRow;
begin
  Row := Inspector.RowFor(APath);
  AssertNotNull('the inspector shows ' + APath, Row);
  Inspector.RowGrid.SetRowValue(Row, AText);
  Settle;
end;

procedure TTyDesignWindowTestCase.RunMenu(const APath: string);
var
  Index: Integer;
  Item: TMenuItem;
  Part, Rest: string;
begin
  Canvas.ComponentMenu.OnPopup(Canvas.ComponentMenu);
  Item := Canvas.ComponentMenu.Items;
  Rest := APath;
  while Rest <> '' do
  begin
    Index := Pos('>', Rest);
    if Index = 0 then
      Index := Length(Rest) + 1;
    Part := Copy(Rest, 1, Index - 1);
    Delete(Rest, 1, Index);
    for Index := 0 to Item.Count - 1 do
      if Item.Items[Index].Caption = Part then
        Break
      else if Index = Item.Count - 1 then
        Fail('the menu has no "' + Part + '"');
    Item := Item.Items[Index];
  end;
  AssertTrue('"' + APath + '" can be chosen', Item.Enabled);
  Item.Click;
  Settle;
end;

procedure TTyDesignWindowTestCase.DragInTree(const AName,
  ATarget: string; AThird: Integer);
var
  From, Onto: TRect;
  Tree: TTyTreeAccess;

  function RowOfName(const AText: string): TRect;
  var
    Node: PTyTreeNode;
  begin
    Result := Rect(0, 0, 0, 0);
    Node := Tree.GetFirst;
    while Assigned(Node) do
    begin
      if Pos(AText + ':', Tree.NodeItem[Node].Text) = 1 then
      begin
        AssertTrue(AText + ' is in view', Tree.GetCellRect(Node,
          Tree.Header.MainColumn, Result));
        Exit;
      end;
      Node := Tree.GetNext(Node);
    end;
    Fail('the tree shows ' + AText);
  end;

begin
  Tree := TTyTreeAccess(Inspector.ComponentTree);
  From := RowOfName(AName);
  Onto := RowOfName(ATarget);
  Tree.MouseDown(mbLeft, [ssLeft], 80, (From.Top + From.Bottom) div 2);
  Tree.MouseMove([ssLeft], 84, (From.Top + From.Bottom) div 2 + 6);
  Tree.MouseMove([ssLeft], 84, Onto.Top + (Onto.Bottom - Onto.Top) *
    (2 * AThird + 1) div 6);
  Tree.MouseUp(mbLeft, [], 84, Onto.Top + (Onto.Bottom - Onto.Top) *
    (2 * AThird + 1) div 6);
  Application.ProcessMessages;
  Settle;
end;

initialization
  ShowFrameDialog := @ShowWithoutWaiting;

end.
