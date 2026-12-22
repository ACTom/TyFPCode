unit test_designscene;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.scene;

type
  TDesignSceneTests = class(TTestCase)
  private
    function SamplePayload: string;
  published
    procedure ASceneDecodesItsRootAndControls;
    procedure AClickFindsTheDeepestControlUnderIt;
    procedure AHiddenControlIsNotHit;
    procedure AClickOnTheFormItselfFindsTheRoot;
    procedure ABrokenSceneSaysWhy;
    procedure AFrameDecodesItsPictureFile;
    procedure AComponentWithoutAWindowIsAnIcon;
    procedure ADropFindsTheContainerUnderIt;
    procedure MovingAControlTakesItsChildrenAlong;
    procedure TheTabOrderIsFollowed;
  end;

implementation

function TDesignSceneTests.SamplePayload: string;
begin
  Result := '{"design":3,"frame":4,"revision":3,"root":{"class":"TMainForm",' +
    '"name":"MainForm","left":180,"top":90,' +
    '"width":400,"height":300},"children":[' +
    '{"class":"TTyPanel","name":"Panel1","parent":"MainForm","left":40,' +
    '"top":30,"width":200,"height":100,"x":48,"y":61,"visible":true,' +
    '"z":0,"container":true,"tab":1},' +
    '{"class":"TTyLabel","name":"Label1","parent":"Panel1","left":10,' +
    '"top":12,"width":80,"height":20,"x":58,"y":73,"visible":true,"z":0},' +
    '{"class":"TTyButton","name":"Hidden1","parent":"Panel1","left":100,' +
    '"top":12,"width":80,"height":20,"x":148,"y":73,"visible":false,"z":1},' +
    '{"class":"TTyPopupMenu","name":"Menu1","left":300,"top":200},' +
    '{"class":"TMenuItem","name":"Item1","parent":"Menu1"},' +
    '{"class":"TEdit","name":"Edit1","parent":"MainForm","left":300,' +
    '"top":30,"width":60,"height":20,"x":300,"y":30,"visible":true,"z":1,' +
    '"tab":0}],"handlers":[["Button1Click","procedure(Sender: TObject)",' +
    '"Classes"]]}';
end;

procedure TDesignSceneTests.ASceneDecodesItsRootAndControls;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue('the scene decodes: ' + Reason, DecodeDesignScene(SamplePayload,
    Scene, Reason));
  AssertEquals('the root keeps its name', 'MainForm', Scene.RootName);
  AssertEquals('and its declared class', 'TMainForm', Scene.RootClass);
  AssertEquals('the picture is the form''s size', 400, Scene.Width);
  AssertEquals('every component is listed', 6, Length(Scene.Items));
  AssertEquals('and every handler', 'Button1Click', Scene.Handlers[0].Name);
  AssertEquals('with what it needs', 'Classes', Scene.Handlers[0].Units);
  AssertEquals('the label knows its parent', 'Panel1',
    Scene.Items[1].ParentName);
  AssertEquals('and its place in the picture', 58, Scene.Items[1].X);
  AssertFalse('a menu is no control', Scene.Items[3].IsControl);
end;

procedure TDesignSceneTests.AClickFindsTheDeepestControlUnderIt;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue('the scene decodes', DecodeDesignScene(SamplePayload, Scene,
    Reason));
  AssertEquals('a click on the label picks the label, not its panel',
    'Label1', DesignSceneHit(Scene, 60, 80));
  AssertEquals('a click beside it picks the panel', 'Panel1',
    DesignSceneHit(Scene, 50, 120));
end;

procedure TDesignSceneTests.AHiddenControlIsNotHit;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue('the scene decodes', DecodeDesignScene(SamplePayload, Scene,
    Reason));
  AssertEquals('a hidden button lets the click reach its panel', 'Panel1',
    DesignSceneHit(Scene, 150, 80));
end;

procedure TDesignSceneTests.AClickOnTheFormItselfFindsTheRoot;
var
  Bounds: TRect;
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue('the scene decodes', DecodeDesignScene(SamplePayload, Scene,
    Reason));
  AssertEquals('a click on bare form picks the form', 'MainForm',
    DesignSceneHit(Scene, 350, 250));
  AssertEquals('a click outside the picture picks nothing', '',
    DesignSceneHit(Scene, 500, 250));
  AssertTrue('the root has bounds', DesignSceneBounds(Scene, 'MainForm',
    Bounds));
  AssertEquals('the whole picture', 400, Bounds.Right);
  AssertTrue('the label has bounds', DesignSceneBounds(Scene, 'Label1',
    Bounds));
  AssertEquals('where the scene put it', 58, Bounds.Left);
  AssertEquals('as wide as it is', 138, Bounds.Right);
end;

procedure TDesignSceneTests.ABrokenSceneSaysWhy;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertFalse('text that is no scene is refused', DecodeDesignScene(
    'not json', Scene, Reason));
  AssertTrue('and says so: ' + Reason, Pos('scene', Reason) > 0);
  AssertFalse('a scene without a root is refused', DecodeDesignScene(
    '{"children":[]}', Scene, Reason));
end;

procedure TDesignSceneTests.AFrameDecodesItsPictureFile;
var
  Frame: TTyDesignFrame;
  Reason: string;
begin
  AssertTrue('the frame decodes: ' + Reason, DecodeDesignFrame(
    '{"design":3,"frame":4,"revision":3,"width":400,"height":300,' +
    '"format":"BGRA","bytes":480000,"pixels":true,' +
    '"file":"C:\\Temp\\tyfpcode-designer\\d-1-3-4.bgra"}', Frame, Reason));
  AssertTrue('it carries pixels', Frame.Pixels);
  AssertEquals('in this file', 'C:\Temp\tyfpcode-designer\d-1-3-4.bgra',
    Frame.FilePath);
  AssertEquals('this wide', 400, Frame.Width);
  AssertEquals('and this high', 300, Frame.Height);
  AssertTrue('a descriptor without pixels decodes too', DecodeDesignFrame(
    '{"width":10,"height":10,"pixels":false}', Frame, Reason));
  AssertFalse('and says it has none', Frame.Pixels);
end;

procedure TDesignSceneTests.AComponentWithoutAWindowIsAnIcon;
var
  Bounds: TRect;
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue(DecodeDesignScene(SamplePayload, Scene, Reason));
  AssertTrue('the menu is shown', Scene.Items[3].IsIcon);
  AssertFalse('what is in it is not', Scene.Items[4].IsIcon);
  AssertTrue(DesignSceneBounds(Scene, 'Menu1', Bounds));
  AssertEquals('at its place', 300, Bounds.Left);
  AssertEquals('a click on it picks it', 'Menu1',
    DesignSceneHit(Scene, 310, 210));
end;

procedure TDesignSceneTests.ADropFindsTheContainerUnderIt;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue(DecodeDesignScene(SamplePayload, Scene, Reason));
  AssertEquals('over a label, its panel takes it', 'Panel1',
    DesignSceneContainer(Scene, 60, 80, []));
  AssertEquals('over an edit, the form', 'MainForm',
    DesignSceneContainer(Scene, 310, 35, []));
  AssertEquals('a panel cannot take itself', 'MainForm',
    DesignSceneContainer(Scene, 60, 80, ['Panel1']));
end;

procedure TDesignSceneTests.MovingAControlTakesItsChildrenAlong;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue(DecodeDesignScene(SamplePayload, Scene, Reason));
  DesignSceneMove(Scene, 'Panel1', 50, 34, 210, 100);
  AssertEquals('the panel moves', 58, Scene.Items[0].X);
  AssertEquals('and grows', 210, Scene.Items[0].Width);
  AssertEquals('the label moves with it', 68, Scene.Items[1].X);
  AssertEquals('at the same place in it', 10, Scene.Items[1].Left);
  AssertEquals('the edit stays', 300, Scene.Items[5].X);
end;

procedure TDesignSceneTests.TheTabOrderIsFollowed;
var
  Reason: string;
  Scene: TTyDesignScene;
begin
  AssertTrue(DecodeDesignScene(SamplePayload, Scene, Reason));
  AssertEquals('the edit is first', 5, DesignSceneNextTab(Scene, 'MainForm',
    []));
  AssertEquals('then the panel', 0, DesignSceneNextTab(Scene, 'MainForm',
    ['Edit1']));
  AssertEquals('then nothing', -1, DesignSceneNextTab(Scene, 'MainForm',
    ['Edit1', 'Panel1']));
end;

initialization
  RegisterTest(TDesignSceneTests);
end.
