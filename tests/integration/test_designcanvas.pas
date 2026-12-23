unit test_designcanvas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, fpcunit, testregistry,
  tyfpcode.design.scene, tyfpcode.ui.designcanvas, test_support;

type
  TDesignCanvasTests = class(TTestCase)
  private
    FCanvas: TTyDesignCanvasFrame;
    FForm: TForm;
    FRoot: string;
    FSelections: TStringList;
    function WritePicture(AWidth, AHeight: Integer): TTyDesignFrame;
    function SampleScene: TTyDesignScene;
    procedure HandleSelect(Sender: TObject; const AName: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure APictureFillsTheCanvas;
    procedure AClickSelectsTheControlUnderIt;
    procedure AStaleFrameSaysSoUntilTheNextArrives;
    procedure PreparingADesignMovesNothingAndEndsWithThePicture;
    procedure AShortFileIsRefused;
  end;

implementation

uses
  tyControls.Alert;

procedure TDesignCanvasTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-canvas-'));
  FSelections := TStringList.Create;
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 800, 600);
  FCanvas := TTyDesignCanvasFrame.Create(FForm);
  FCanvas.Parent := FForm;
  FCanvas.Align := alClient;
  FCanvas.OnSelect := @HandleSelect;
end;

procedure TDesignCanvasTests.TearDown;
var
  FailedPath: string;
begin
  FForm.Free;
  FForm := nil;
  FSelections.Free;
  FSelections := nil;
  RemoveTestTree(FRoot, GetTickCount64 + 5000, FailedPath);
  inherited TearDown;
end;

procedure TDesignCanvasTests.HandleSelect(Sender: TObject;
  const AName: string);
begin
  FSelections.Add(AName);
end;

function TDesignCanvasTests.WritePicture(AWidth,
  AHeight: Integer): TTyDesignFrame;
var
  Bytes: RawByteString;
  Index: Integer;
begin
  SetLength(Bytes, AWidth * AHeight * 4);
  for Index := 0 to AWidth * AHeight - 1 do
  begin
    Bytes[Index * 4 + 1] := AnsiChar(Index mod 256);
    Bytes[Index * 4 + 2] := #$80;
    Bytes[Index * 4 + 3] := #$40;
    Bytes[Index * 4 + 4] := #$FF;
  end;
  Result := Default(TTyDesignFrame);
  Result.Width := AWidth;
  Result.Height := AHeight;
  Result.Pixels := True;
  Result.FilePath := FRoot + 'frame.bgra';
  WriteTestFile(Result.FilePath, Bytes);
end;

function TDesignCanvasTests.SampleScene: TTyDesignScene;
begin
  Result := Default(TTyDesignScene);
  Result.RootName := 'Form1';
  Result.RootClass := 'TTyForm';
  Result.Width := 120;
  Result.Height := 90;
  SetLength(Result.Items, 1);
  Result.Items[0].Name := 'Panel1';
  Result.Items[0].ClassName := 'TTyPanel';
  Result.Items[0].ParentName := 'Form1';
  Result.Items[0].X := 10;
  Result.Items[0].Y := 20;
  Result.Items[0].Width := 50;
  Result.Items[0].Height := 30;
  Result.Items[0].Visible := True;
  Result.Items[0].IsControl := True;
end;

procedure TDesignCanvasTests.APictureFillsTheCanvas;
var
  Reason: string;
begin
  AssertTrue('the picture loads: ' + Reason,
    FCanvas.ShowPicture(WritePicture(120, 90), Reason));
  AssertTrue('the canvas holds a picture', FCanvas.HasPicture);
  AssertEquals('as wide as the frame', 120, FCanvas.PictureWidth);
  AssertEquals('as high as the frame', 90, FCanvas.PictureHeight);
  AssertTrue('the surface makes room for it: ' +
    IntToStr(FCanvas.CanvasSurface.Width),
    (FCanvas.CanvasSurface.Width >= 120) and
    (FCanvas.CanvasSurface.Height >= 90));
end;

procedure TDesignCanvasTests.AClickSelectsTheControlUnderIt;
var
  Reason: string;
begin
  AssertTrue('the picture loads',
    FCanvas.ShowPicture(WritePicture(120, 90), Reason));
  FCanvas.ShowScene(SampleScene);
  AssertEquals('a click on the panel picks it', 'Panel1',
    FCanvas.ClickAt(20, 30));
  AssertEquals('which is now selected', 'Panel1', FCanvas.Selected);
  AssertEquals('and the window hears of it', 'Panel1',
    Trim(FSelections.Text));
  AssertEquals('a click beside it picks the form', 'Form1',
    FCanvas.ClickAt(100, 80));
  AssertEquals('a click outside the picture picks nothing', '',
    FCanvas.ClickAt(500, 500));
  AssertEquals('and keeps the selection', 'Form1', FCanvas.Selected);
end;

procedure TDesignCanvasTests.AStaleFrameSaysSoUntilTheNextArrives;
var
  Reason: string;
begin
  AssertTrue('the picture loads',
    FCanvas.ShowPicture(WritePicture(120, 90), Reason));
  FCanvas.MarkStale;
  AssertTrue('the old frame is marked stale', FCanvas.Stale);
  AssertTrue('and the canvas says so', FCanvas.StateAlert.Visible and
    (FCanvas.StateAlert.Message = DesignCanvasStaleText));
  AssertTrue('the next frame loads',
    FCanvas.ShowPicture(WritePicture(120, 90), Reason));
  AssertFalse('and is no longer stale', FCanvas.Stale);
  AssertFalse('so the notice goes', FCanvas.StateAlert.Visible);
end;

procedure TDesignCanvasTests.PreparingADesignMovesNothingAndEndsWithThePicture;
var
  Before: TRect;
  Reason: string;
begin
  Before := FCanvas.CanvasScroll.BoundsRect;
  FCanvas.ShowPreparing('Preparing the design of unit1...');
  AssertTrue('the gear turns', FCanvas.PreparingGear.Visible and
    FCanvas.PreparingGear.Active);
  AssertEquals('the canvas names what it prepares',
    'Preparing the design of unit1...', FCanvas.PreparingLabel.Caption);
  AssertTrue('where it can be read', FCanvas.PreparingLabel.Visible);
  AssertEquals('the canvas keeps its top', Before.Top,
    FCanvas.CanvasScroll.Top);
  AssertEquals('and its height', Before.Bottom - Before.Top,
    FCanvas.CanvasScroll.Height);
  AssertTrue('the picture loads',
    FCanvas.ShowPicture(WritePicture(120, 90), Reason));
  AssertFalse('the picture takes the place of the gear',
    FCanvas.PreparingGear.Visible or FCanvas.PreparingGear.Active);
  AssertFalse('and of the text', FCanvas.PreparingLabel.Visible);
end;

procedure TDesignCanvasTests.AShortFileIsRefused;
var
  Frame: TTyDesignFrame;
  Reason: string;
begin
  Frame := WritePicture(20, 20);
  Frame.Width := 40;
  AssertFalse('a file smaller than its frame is refused',
    FCanvas.ShowPicture(Frame, Reason));
  AssertTrue('naming the file: ' + Reason, Pos('frame.bgra', Reason) > 0);
  AssertFalse('and no picture is shown', FCanvas.HasPicture);
end;

initialization
  RegisterTest(TDesignCanvasTests);
end.
