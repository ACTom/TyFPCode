unit test_outputsurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, fpcunit, testregistry,
  tyControls.Memo, tyfpcode.build.outputsurface, tyfpcode.ui.outputview,
  test_support;

type
  TOutputSurfaceTests = class(TTestCase)
  private
    FForm: TForm;
    FMemo: TTyMemo;
    FSurface: ITyOutputSurface;
    function AppendingMs: Int64;
    procedure AppendBatch(AFirst, ACount: Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AppendingToALongOutputStaysFast;
  end;

implementation

procedure TOutputSurfaceTests.SetUp;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 900, 500);
  FMemo := TTyMemo.Create(FForm);
  FMemo.Parent := FForm;
  FMemo.Align := alClient;
  FMemo.ReadOnly := True;
  FMemo.WordWrap := False;
  FSurface := MakeOutputSurface(FMemo);
end;

procedure TOutputSurfaceTests.TearDown;
begin
  FSurface := nil;
  FForm.Free;
  FForm := nil;
end;

procedure TOutputSurfaceTests.AppendBatch(AFirst, ACount: Integer);
var
  Index: Integer;
begin
  FSurface.BeginUpdate;
  try
    for Index := AFirst to AFirst + ACount - 1 do
      FSurface.AppendRow('(3104) Compiling unit' + IntToStr(Index) + '.pas');
  finally
    FSurface.EndUpdate;
  end;
end;

function TOutputSurfaceTests.AppendingMs: Int64;
var
  Round: Integer;
  Started: QWord;
begin
  TearDown;
  SetUp;
  FForm.Show;
  AppendBatch(0, 8000);
  Application.ProcessMessages;
  Started := GetTickCount64;
  for Round := 0 to 9 do
  begin
    AppendBatch(8000 + Round * 5, 5);
    FSurface.ScrollToEnd;
  end;
  Result := GetTickCount64 - Started;
  AssertEquals('every line is there', 8050, FMemo.Lines.Count);
  AssertEquals('the last line is the last appended',
    '(3104) Compiling unit8049.pas', FMemo.Lines[FMemo.Lines.Count - 1]);
end;

procedure TOutputSurfaceTests.AppendingToALongOutputStaysFast;
var
  Spent: Int64;
begin
  Spent := FastestMs(@AppendingMs, 100);
  AssertTrue('ten batches of five lines after 8000 take under 100 ms: ' +
    IntToStr(Spent) + 'ms', Spent < 100);
end;

initialization
  RegisterTest(TOutputSurfaceTests);
end.
