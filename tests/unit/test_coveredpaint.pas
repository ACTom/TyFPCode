unit test_coveredpaint;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Forms, fpcunit, testregistry,
  tyControls.Panel, tyfpcode.ui.coveredpaint, tyfpcode.ui.outlineframe;

type
  TCountingFrame = class(TTyOutlineFrame)
  public
    Paints: Integer;
    procedure Paint; override;
  end;

  TCoveredPaintTests = class(TTestCase)
  private
    FCover: TTyPanel;
    FForm: TForm;
    FHolder: TTyPanel;
    FPaints: Integer;
    procedure NotePaint(Sender: TObject);
    procedure Repaint;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure APanelNothingOfWhichShowsIsNotPainted;
    procedure ACoveredFrameIsNotPaintedEither;
    procedure APanelThatShowsAgainIsPainted;
    procedure GuardingTwiceChangesNothing;
    procedure AFreedPanelTakesItsGuardAlong;
  end;

implementation

procedure TCountingFrame.Paint;
begin
  Inc(Paints);
  inherited Paint;
end;

procedure TCoveredPaintTests.SetUp;
begin
  inherited SetUp;
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(40, 40, 320, 240);
  FHolder := TTyPanel.Create(FForm);
  FHolder.Parent := FForm;
  FHolder.Align := alClient;
  FHolder.OnPaint := @NotePaint;
  FCover := TTyPanel.Create(FForm);
  FCover.Parent := FHolder;
  FCover.Align := alClient;
  SkipCoveredPaintsIn(FForm);
  FForm.FormStyle := fsStayOnTop;
  FForm.Show;
  Application.ProcessMessages;
  FPaints := 0;
end;

procedure TCoveredPaintTests.TearDown;
begin
  FreeAndNil(FForm);
  inherited TearDown;
end;

procedure TCoveredPaintTests.NotePaint(Sender: TObject);
begin
  Inc(FPaints);
end;

procedure TCoveredPaintTests.Repaint;
begin
  FHolder.Invalidate;
  FHolder.Update;
end;

procedure TCoveredPaintTests.APanelNothingOfWhichShowsIsNotPainted;
begin
  FForm.Width := FForm.Width + 60;
  Application.ProcessMessages;
  AssertEquals('the cover follows its holder', FHolder.Width, FCover.Width);
  AssertEquals('a resize leaves a covered panel alone', 0, FPaints);
end;

procedure TCoveredPaintTests.ACoveredFrameIsNotPaintedEither;
var
  Frame: TCountingFrame;
begin
  Frame := TCountingFrame.Create(FForm);
  Frame.Parent := FCover;
  Frame.Align := alClient;
  SkipCoveredPaintsIn(FForm);
  Application.ProcessMessages;
  Frame.Paints := 0;
  FForm.Width := FForm.Width + 60;
  Application.ProcessMessages;
  AssertEquals('the tree on it follows', Frame.Width,
    Frame.OutlineTree.Width);
  AssertEquals('a resize leaves a covered frame alone', 0, Frame.Paints);
end;

procedure TCoveredPaintTests.APanelThatShowsAgainIsPainted;
begin
  FCover.Align := alNone;
  FCover.Width := FHolder.Width div 2;
  Application.ProcessMessages;
  AssertTrue('the part that comes into view is painted', FPaints > 0);
end;

procedure TCoveredPaintTests.GuardingTwiceChangesNothing;
var
  Owned: Integer;
begin
  Owned := FHolder.ComponentCount;
  SkipCoveredPaintsIn(FForm);
  AssertEquals('one guard is enough', Owned, FHolder.ComponentCount);
end;

procedure TCoveredPaintTests.AFreedPanelTakesItsGuardAlong;
begin
  FreeAndNil(FCover);
  Application.ProcessMessages;
  FPaints := 0;
  Repaint;
  AssertTrue('the holder shows and is painted', FPaints > 0);
end;

initialization
  RegisterTest(TCoveredPaintTests);

end.
