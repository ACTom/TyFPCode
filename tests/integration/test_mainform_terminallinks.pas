unit test_mainform_terminallinks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, fpcunit, testregistry,
  ATSynEdit, tyControls.Terminal,
  tyfpcode.app.controller, tyfpcode.mainform,
  test_controller, test_support, test_mainform_support;

type
  TTyControlAccess = class(TControl);

  TMainFormTerminalLinkTests = class(TTestCase)
  published
    procedure FileLinkWithLineColumnOpensAndNavigates;
    procedure FileLinkWithBadSuffixOpensWholeFile;
    procedure FileLinkWithMixedColonParenOpensWholeFile;
    procedure FileLinkWithReverseMixOpensWholeFile;
    procedure FileLinkWithParenLocationOpensAndNavigates;
    procedure FileLinkWithBadParenOpensWholeFile;
    procedure FileLinkWithBareParenLocationOpensAndNavigates;
    procedure FileLinkWithBareWordOpensNothing;
    procedure FileLinkWithUncParenLocationOpensAndNavigates;
    procedure FileLinkWithSingleBackslashOpensNothing;
    procedure FileLinkWithFileSchemeUncParenLocationOpensAndNavigates;
    procedure FileLinkWithFileSchemeDriveHostOpensVerbatim;
    procedure FileLinkWithSpaceParenLocationOpensAndNavigates;
    procedure FileLinkWithInnerSpaceParenOpensAndNavigates;
    procedure FileLinkWithSpaceColonLocationOpensAndNavigates;
    procedure FileLinkWithInnerSpaceColonOpensAndNavigates;
    procedure FileLinkWithStackedParenOpensWholeFile;
    procedure FileLinkWithTripleColonOpensWholeFile;
    procedure FileLinkWithFourSegmentOpensWholeFile;
    procedure FileLinkWithFiveSegmentOpensWholeFile;
    procedure FileLinkWithSixSegmentOpensWholeFile;
    procedure FileLinkWithSevenSegmentOpensWholeFile;
    procedure FileLinkWithQuerySuffixNavigates;
    procedure FileLinkWithPercent20Navigates;
    procedure FileLinkWithPercent2DNavigates;
    procedure FileLinkWithPercent2BNavigates;
    procedure FileLinkWithPercent3AStaysVerbatimNavigates;
    procedure FileLinkWithPercent2FStaysVerbatimNavigates;
    procedure FileLinkWithPercent23StaysVerbatimNavigates;
    procedure FileLinkWithPercent3FStaysVerbatimNavigates;
    procedure FileLinkWithPercent00StaysVerbatimNavigates;
    procedure FileLinkWithPercent25StaysVerbatimNavigates;
    procedure FileLinkWithBarePercentStaysVerbatimNavigates;
    procedure FileLinkWithTrailingPercentStaysVerbatimNavigates;
    procedure FileLinkWithPercent42StaysVerbatimNavigates;
    procedure FileLinkWithPercent43StaysVerbatimNavigates;
    procedure FileLinkWithPercent44StaysVerbatimNavigates;
    procedure FileLinkWithPercent45StaysVerbatimNavigates;
    procedure FileLinkWithPercent46StaysVerbatimNavigates;
    procedure FileLinkWithPercent47StaysVerbatimNavigates;
    procedure FileLinkWithPercent48StaysVerbatimNavigates;
    procedure FileLinkWithPercent49StaysVerbatimNavigates;
    procedure FileLinkWithPercent4AStaysVerbatimNavigates;
    procedure FileLinkWithPercent4BStaysVerbatimNavigates;
    procedure FileLinkWithPercent4CStaysVerbatimNavigates;
    procedure FileLinkWithPercent4DStaysVerbatimNavigates;
    procedure FileLinkWithPercent4EStaysVerbatimNavigates;
    procedure FileLinkWithPercent4FStaysVerbatimNavigates;
    procedure FileLinkWithPercent50StaysVerbatimNavigates;
    procedure FileLinkWithPercent51StaysVerbatimNavigates;
    procedure FileLinkWithPercent52StaysVerbatimNavigates;
    procedure FileLinkWithPercent53StaysVerbatimNavigates;
    procedure FileLinkWithPercent54StaysVerbatimNavigates;
    procedure FileLinkWithPercent55StaysVerbatimNavigates;
    procedure FileLinkWithPercent56StaysVerbatimNavigates;
    procedure FileLinkWithPercent57StaysVerbatimNavigates;
    procedure FileLinkWithPercent58StaysVerbatimNavigates;
    procedure FileLinkWithPercent59StaysVerbatimNavigates;
    procedure FileLinkWithPercent5AStaysVerbatimNavigates;
    procedure FileLinkWithPercent5BStaysVerbatimNavigates;
    procedure FileLinkWithPercent5CStaysVerbatimNavigates;
    procedure FileLinkWithPercent5DStaysVerbatimNavigates;
    procedure FileLinkWithPercent5EStaysVerbatimNavigates;
    procedure FileLinkWithPercent60StaysVerbatimNavigates;
    procedure FileLinkWithPercent61StaysVerbatimNavigates;
    procedure FileLinkWithPercent62StaysVerbatimNavigates;
    procedure FileLinkWithPercent63StaysVerbatimNavigates;
    procedure FileLinkWithPercent64StaysVerbatimNavigates;
    procedure FileLinkWithPercent65StaysVerbatimNavigates;
    procedure FileLinkWithPercent66StaysVerbatimNavigates;
    procedure FileLinkWithPercent67StaysVerbatimNavigates;
    procedure FileLinkWithPercent68StaysVerbatimNavigates;
    procedure FileLinkWithPercent69StaysVerbatimNavigates;
    procedure FileLinkWithPercent6AStaysVerbatimNavigates;
    procedure FileLinkWithPercent6BStaysVerbatimNavigates;
    procedure FileLinkWithPercent6CStaysVerbatimNavigates;
    procedure FileLinkWithPercent6DStaysVerbatimNavigates;
    procedure FileLinkWithPercent6EStaysVerbatimNavigates;
    procedure FileLinkWithPercent6FStaysVerbatimNavigates;
    procedure FileLinkWithPercent70StaysVerbatimNavigates;
    procedure FileLinkWithPercent71StaysVerbatimNavigates;
    procedure FileLinkWithPercent72StaysVerbatimNavigates;
    procedure FileLinkWithPercent73StaysVerbatimNavigates;
    procedure FileLinkWithPercent74StaysVerbatimNavigates;
    procedure FileLinkWithPercent75StaysVerbatimNavigates;
    procedure FileLinkWithPercent76StaysVerbatimNavigates;
    procedure FileLinkWithPercent77StaysVerbatimNavigates;
    procedure FileLinkWithPercent78StaysVerbatimNavigates;
    procedure FileLinkWithPercent79StaysVerbatimNavigates;
    procedure FileLinkWithPercent7AStaysVerbatimNavigates;
    procedure FileLinkWithPercent7BStaysVerbatimNavigates;
    procedure FileLinkWithPercent7CStaysVerbatimNavigates;
    procedure FileLinkWithPercent7DStaysVerbatimNavigates;
    procedure FileLinkWithPercent7FStaysVerbatimNavigates;
    procedure FileLinkWithPercent80StaysVerbatimNavigates;
    procedure FileLinkWithPercent81StaysVerbatimNavigates;
    procedure FileLinkWithPercent82StaysVerbatimNavigates;
    procedure FileLinkWithPercent83StaysVerbatimNavigates;
    procedure FileLinkWithPercent84StaysVerbatimNavigates;
    procedure FileLinkWithPercent85StaysVerbatimNavigates;
    procedure FileLinkWithPercent86StaysVerbatimNavigates;
    procedure FileLinkWithPercent87StaysVerbatimNavigates;
    procedure FileLinkWithPercent88StaysVerbatimNavigates;
    procedure FileLinkWithPercent89StaysVerbatimNavigates;
    procedure FileLinkWithPercent8AStaysVerbatimNavigates;
    procedure FileLinkWithPercent8BStaysVerbatimNavigates;
    procedure FileLinkWithPercent8CStaysVerbatimNavigates;
    procedure FileLinkWithPercent8DStaysVerbatimNavigates;
    procedure FileLinkWithPercent8EStaysVerbatimNavigates;
    procedure FileLinkWithPercent8FStaysVerbatimNavigates;
    procedure FileLinkWithPercent90StaysVerbatimNavigates;
    procedure FileLinkWithPercent91StaysVerbatimNavigates;
    procedure FileLinkWithPercent92StaysVerbatimNavigates;
    procedure FileLinkWithPercent93StaysVerbatimNavigates;
    procedure FileLinkWithPercent94StaysVerbatimNavigates;
    procedure FileLinkWithPercent95StaysVerbatimNavigates;
    procedure FileLinkWithPercent96StaysVerbatimNavigates;
    procedure FileLinkWithPercent97StaysVerbatimNavigates;
    procedure FileLinkWithPercent98StaysVerbatimNavigates;
    procedure FileLinkWithPercent99StaysVerbatimNavigates;
    procedure FileLinkWithPercent9AStaysVerbatimNavigates;
    procedure FileLinkWithPercent9BStaysVerbatimNavigates;
    procedure FileLinkWithPercent9CStaysVerbatimNavigates;
    procedure FileLinkWithPercent9DStaysVerbatimNavigates;
    procedure FileLinkWithPercent9EStaysVerbatimNavigates;
    procedure FileLinkWithPercent9FStaysVerbatimNavigates;
    procedure FileLinkWithPercentA0StaysVerbatimNavigates;
    procedure FileLinkWithPercentA1StaysVerbatimNavigates;
    procedure FileLinkWithPercentA2StaysVerbatimNavigates;
    procedure FileLinkWithPercentA3StaysVerbatimNavigates;
    procedure FileLinkWithPercentA4StaysVerbatimNavigates;
    procedure FileLinkWithPercentA5StaysVerbatimNavigates;
    procedure FileLinkWithPercentA6StaysVerbatimNavigates;
    procedure FileLinkWithPercentA7StaysVerbatimNavigates;
    procedure FileLinkWithPercentA8StaysVerbatimNavigates;
    procedure FileLinkWithPercentA9StaysVerbatimNavigates;
    procedure FileLinkWithPercentAAStaysVerbatimNavigates;
    procedure FileLinkWithPercentABStaysVerbatimNavigates;
    procedure FileLinkWithPercentACStaysVerbatimNavigates;
    procedure FileLinkWithPercentADStaysVerbatimNavigates;
    procedure FileLinkWithPercentAEStaysVerbatimNavigates;
    procedure FileLinkWithPercentAFStaysVerbatimNavigates;
    procedure FileLinkWithPercentB0StaysVerbatimNavigates;
    procedure FileLinkWithPercentB1StaysVerbatimNavigates;
    procedure FileLinkWithPercentB2StaysVerbatimNavigates;
    procedure FileLinkWithPercentB3StaysVerbatimNavigates;
    procedure FileLinkWithPercentB4StaysVerbatimNavigates;
    procedure FileLinkWithPercentB5StaysVerbatimNavigates;
    procedure FileLinkWithPercentB6StaysVerbatimNavigates;
    procedure FileLinkWithPercentB7StaysVerbatimNavigates;
    procedure FileLinkWithPercentB8StaysVerbatimNavigates;
    procedure FileLinkWithPercentB9StaysVerbatimNavigates;
    procedure FileLinkWithPercentBAStaysVerbatimNavigates;
    procedure FileLinkWithPercentBBStaysVerbatimNavigates;
    procedure FileLinkWithPercentBCStaysVerbatimNavigates;
    procedure FileLinkWithPercentBDStaysVerbatimNavigates;
    procedure FileLinkWithPercentBEStaysVerbatimNavigates;
    procedure FileLinkWithPercentBFStaysVerbatimNavigates;
    procedure FileLinkWithPercentC0StaysVerbatimNavigates;
    procedure FileLinkWithPercentC1StaysVerbatimNavigates;
    procedure FileLinkWithPercentC2StaysVerbatimNavigates;
    procedure FileLinkWithPercentC3StaysVerbatimNavigates;
    procedure FileLinkWithPercentC4StaysVerbatimNavigates;
    procedure FileLinkWithPercentC5StaysVerbatimNavigates;
    procedure FileLinkWithPercentC6StaysVerbatimNavigates;
    procedure FileLinkWithPercentC7StaysVerbatimNavigates;
    procedure FileLinkWithPercentC8StaysVerbatimNavigates;
    procedure FileLinkWithPercentC9StaysVerbatimNavigates;
    procedure FileLinkWithPercentCAStaysVerbatimNavigates;
    procedure FileLinkWithPercentCBStaysVerbatimNavigates;
    procedure FileLinkWithPercentCCStaysVerbatimNavigates;
    procedure FileLinkWithPercentCDStaysVerbatimNavigates;
    procedure FileLinkWithPercentCEStaysVerbatimNavigates;
    procedure FileLinkWithPercentCFStaysVerbatimNavigates;
    procedure FileLinkWithPercentD0StaysVerbatimNavigates;
    procedure FileLinkWithPercentD1StaysVerbatimNavigates;
    procedure FileLinkWithPercentD2StaysVerbatimNavigates;
    procedure FileLinkWithPercentD3StaysVerbatimNavigates;
    procedure FileLinkWithPercentD4StaysVerbatimNavigates;
    procedure FileLinkWithPercentD5StaysVerbatimNavigates;
    procedure FileLinkWithPercentD6StaysVerbatimNavigates;
    procedure FileLinkWithPercentD7StaysVerbatimNavigates;
    procedure FileLinkWithPercentD8StaysVerbatimNavigates;
    procedure FileLinkWithPercentD9StaysVerbatimNavigates;
    procedure FileLinkWithPercentDAStaysVerbatimNavigates;
    procedure FileLinkWithPercentDBStaysVerbatimNavigates;
    procedure FileLinkWithPercentDCStaysVerbatimNavigates;
    procedure FileLinkWithPercentDDStaysVerbatimNavigates;
    procedure FileLinkWithPercentDEStaysVerbatimNavigates;
    procedure FileLinkWithPercentDFStaysVerbatimNavigates;
    procedure FileLinkWithPercentE0StaysVerbatimNavigates;
    procedure FileLinkWithPercentE1StaysVerbatimNavigates;
    procedure FileLinkWithPercentE2StaysVerbatimNavigates;
    procedure FileLinkWithPercentE3StaysVerbatimNavigates;
    procedure FileLinkWithPercentE4StaysVerbatimNavigates;
    procedure FileLinkWithPercentE5StaysVerbatimNavigates;
    procedure FileLinkWithPercentE6StaysVerbatimNavigates;
    procedure FileLinkWithPercentE7StaysVerbatimNavigates;
    procedure FileLinkWithPercentE8StaysVerbatimNavigates;
    procedure FileLinkWithPercentE9StaysVerbatimNavigates;
    procedure FileLinkWithPercentEAStaysVerbatimNavigates;
    procedure FileLinkWithPercentEBStaysVerbatimNavigates;
    procedure FileLinkWithPercentECStaysVerbatimNavigates;
    procedure FileLinkWithPercentEDStaysVerbatimNavigates;
    procedure FileLinkWithPercentEEStaysVerbatimNavigates;
    procedure FileLinkWithPercentEFStaysVerbatimNavigates;
    procedure FileLinkWithPercentF0StaysVerbatimNavigates;
    procedure FileLinkWithPercentF1StaysVerbatimNavigates;
    procedure FileLinkWithPercentF2StaysVerbatimNavigates;
    procedure FileLinkWithPercentF3StaysVerbatimNavigates;
    procedure FileLinkWithPercentF4StaysVerbatimNavigates;
    procedure FileLinkWithPercentF5StaysVerbatimNavigates;
    procedure FileLinkWithPercentF6StaysVerbatimNavigates;
    procedure FileLinkWithPercentF7StaysVerbatimNavigates;
    procedure FileLinkWithPercentF8StaysVerbatimNavigates;
    procedure FileLinkWithPercentF9StaysVerbatimNavigates;
    procedure FileLinkWithPercentFAStaysVerbatimNavigates;
    procedure FileLinkWithPercentFBStaysVerbatimNavigates;
    procedure FileLinkWithPercentFCStaysVerbatimNavigates;
    procedure FileLinkWithPercentFDStaysVerbatimNavigates;
    procedure FileLinkWithPercentFEStaysVerbatimNavigates;
    procedure FileLinkWithPercentFFStaysVerbatimNavigates;
    procedure FileLinkWithPercent40StaysVerbatimNavigates;
  end;

implementation

procedure TMainFormTerminalLinkTests.FileLinkWithLineColumnOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3:2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0257-loc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0257-loc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0257-loc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the full link target',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithBadSuffixOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':abc';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0257-bad' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0257-bad', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0257-bad', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':abc', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':abc', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithMixedColonParenOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3(2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0264-mix' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0264-mix', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0264-mix', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':3(2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':3(2)', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithReverseMixOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(3):2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0265-revmix' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0265-revmix', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0265-revmix', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + '(3):2', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + '(3):2', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0258-paren' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0258-paren', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0258-paren', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the full link target',
      TargetPath + '(3,2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithBadParenOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(abc)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0258-badparen' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0258-badparen', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0258-badparen', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + '(abc)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + '(abc)', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithBareParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  OriginalDir: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    OriginalDir := GetCurrentDir;
    AssertTrue('the working directory points at the fixture',
      SetCurrentDir(Root));
    try
      LinkText := 'linktarget.pas(3,2)';
      View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
      AssertNotNull('the terminal view is reachable', View);
      AssertTrue('the terminal wires its link gesture',
        Assigned(View.OnLinkActivate));
      View.AllowNonHttpLinks := True;
      QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
        #27'\openme-0259-bare' + #27']8;;' + #27'\' + ' here'#13#10);
      BufferLines := TStringList.Create;
      try
        BufferLines.Text := QueuedForm.TerminalControlTextForTest;
        LinkRow := -1;
        for ScanRow := 0 to BufferLines.Count - 1 do
          if Pos('openme-0259-bare', BufferLines[ScanRow]) > 0 then
          begin
            LinkRow := ScanRow;
            Break;
          end;
        AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
        AssertTrue('the file link row is visible', LinkRow < View.Rows);
        LinkCol := Pos('openme-0259-bare', BufferLines[LinkRow]) - 1;
      finally
        BufferLines.Free;
      end;
      ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
      ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
      TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
      TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
      Report := QueuedForm.TerminalLastLinkReportForTest;
      AssertTrue('ctrl click reports the file link; ' + Report,
        Pos('Link file: ' + LinkText, Report) > 0);
      AssertTrue('ctrl click opens the file document',
        Assigned(QueuedForm.Controller.Documents.Active));
      AssertTrue('the active document is the link target; ' +
        QueuedForm.Controller.Documents.Active.Path,
        SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
      AssertEquals('the open seam records the full link target',
        LinkText, QueuedForm.TerminalLastLinkOpenForTest);
      AssertEquals('the location seam reads back the file location',
        'linktarget.pas:3:2', QueuedForm.TerminalLastLinkLocationForTest);
      Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
      AssertNotNull('the code editor is reachable', Editor);
      AssertEquals('the caret lands on the link line', 2,
        Editor.Carets[0].PosY);
      AssertEquals('the caret lands on the link column', 1,
        Editor.Carets[0].PosX);
      AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
    finally
      AssertTrue('the working directory restores',
        SetCurrentDir(OriginalDir));
    end;
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithBareWordOpensNothing;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  OriginalDir: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget';
    WriteTestFile(TargetPath, 'bare'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    OriginalDir := GetCurrentDir;
    AssertTrue('the working directory points at the fixture',
      SetCurrentDir(Root));
    try
      LinkText := 'linktarget';
      View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
      AssertNotNull('the terminal view is reachable', View);
      AssertTrue('the terminal wires its link gesture',
        Assigned(View.OnLinkActivate));
      View.AllowNonHttpLinks := True;
      QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
        #27'\openme-0259-bareword' + #27']8;;' + #27'\' + ' here'#13#10);
      BufferLines := TStringList.Create;
      try
        BufferLines.Text := QueuedForm.TerminalControlTextForTest;
        LinkRow := -1;
        for ScanRow := 0 to BufferLines.Count - 1 do
          if Pos('openme-0259-bareword', BufferLines[ScanRow]) > 0 then
          begin
            LinkRow := ScanRow;
            Break;
          end;
        AssertTrue('the bare word reaches the terminal buffer', LinkRow >= 0);
        AssertTrue('the bare word row is visible', LinkRow < View.Rows);
        LinkCol := Pos('openme-0259-bareword', BufferLines[LinkRow]) - 1;
      finally
        BufferLines.Free;
      end;
      ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
      ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
      TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
      TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
      Report := QueuedForm.TerminalLastLinkReportForTest;
      AssertTrue('ctrl click reports the bare word; ' + Report,
        Pos('Link none: ' + LinkText, Report) > 0);
      AssertEquals('the open seam stays empty', '',
        QueuedForm.TerminalLastLinkOpenForTest);
      AssertEquals('the location seam stays empty', '',
        QueuedForm.TerminalLastLinkLocationForTest);
      AssertFalse('no document opens for the bare word',
        Assigned(QueuedForm.Controller.Documents.Active));
      AssertEquals('a bare word reports nothing extra', '', Dialogs.Messages.Text);
    finally
      AssertTrue('the working directory restores',
        SetCurrentDir(OriginalDir));
    end;
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithUncParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0260-unc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0260-unc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0260-unc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithSpaceParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + ' (3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0262-spaceparen' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0262-spaceparen', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0262-spaceparen', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithInnerSpaceParenOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + '(3, 2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0262-innerspace' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0262-innerspace', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0262-innerspace', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithSpaceColonLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + ' :3:2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0263-spacecolon' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0263-spacecolon', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0263-spacecolon', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithInnerSpaceColonOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    LinkText := ExtendedPath + ':3 : 2';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0263-innerspace' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0263-innerspace', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0263-innerspace', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the full link target',
      LinkText, QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithFileSchemeUncParenLocationOpensAndNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ExtendedPath: string;
  ForwardPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ExtendedPath := '\\?\' + TargetPath;
    AssertTrue('the extended fixture exists', FileExists(ExtendedPath));
    ForwardPath := StringReplace(TargetPath, '\', '/', [rfReplaceAll]);
    LinkText := 'file://?/' + ForwardPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0261-fileunc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0261-fileunc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0261-fileunc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the remapped target',
      ExtendedPath + '(3,2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ExtendedPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithFileSchemeDriveHostOpensVerbatim;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  ForwardPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    ForwardPath := StringReplace(TargetPath, '\', '/', [rfReplaceAll]);
    LinkText := 'file://' + ForwardPath + '(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0261-filedrive' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0261-filedrive', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0261-filedrive', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('the open seam records the verbatim target',
      ForwardPath + '(3,2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      ForwardPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      Pos('linktarget.pas', QueuedForm.Controller.Documents.Active.Path) > 0);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithSingleBackslashOpensNothing;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := '\share\linktarget.pas(3,2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0260-single' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0260-single', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the single backslash link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the single backslash link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0260-single', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the single backslash link; ' + Report,
      Pos('Link none: ' + LinkText, Report) > 0);
    AssertEquals('the open seam stays empty', '',
      QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertFalse('no document opens for the single backslash link',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertEquals('a single backslash link reports nothing extra', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithStackedParenOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + '(3)(2)';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0266-stacked' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0266-stacked', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0266-stacked', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + '(3)(2)', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + '(3)(2)', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithTripleColonOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3:2:4';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0267-triple' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0267-triple', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0267-triple', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':3:2:4', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':3:2:4', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithFourSegmentOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0268-four' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0268-four', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0268-four', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithFiveSegmentOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4:5';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0292-fivesegment' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0292-fivesegment', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0292-fivesegment', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4:5', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4:5', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithSixSegmentOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4:5:6';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0293-sixsegment' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0293-sixsegment', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0293-sixsegment', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4:5:6', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4:5:6', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithSevenSegmentOpensWholeFile;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':1:2:3:4:5:6:7';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0294-sevensegment' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0294-sevensegment', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0294-sevensegment', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertEquals('the open seam records the whole target',
      TargetPath + ':1:2:3:4:5:6:7', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam stays empty', '',
      QueuedForm.TerminalLastLinkLocationForTest);
    AssertTrue('the refusal names the whole target: ' + Dialogs.Messages.Text,
      Pos(TargetPath + ':1:2:3:4:5:6:7', Dialogs.Messages.Text) > 0);
    AssertFalse('no document opens for the suffixed path',
      Assigned(QueuedForm.Controller.Documents.Active));
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithQuerySuffixNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    LinkText := 'file://' + TargetPath + ':3:2?x=1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0269-query' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0269-query', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0269-query', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the full link target',
      TargetPath + ':3:2?x=1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':3:2', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 2,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 1,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent20Navigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0270-percent20' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0270-percent20', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0270-percent20', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the decoded target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent2DNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my-linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(StringReplace(TargetPath, ' ', '%20',
      [rfReplaceAll]), '-', '%2D', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0271-percent2d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0271-percent2d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0271-percent2d', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the decoded target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent2BNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my+linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(StringReplace(TargetPath, ' ', '%20',
      [rfReplaceAll]), '+', '%2B', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0272-percent2b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0272-percent2b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0272-percent2b', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the decoded target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent3AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%3Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0273-percent3a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0273-percent3a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0273-percent3a', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent2FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%2Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0274-percent2f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0274-percent2f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0274-percent2f', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent23StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%23linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0275-percent23' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0275-percent23', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0275-percent23', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent3FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%3Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0276-percent3f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0276-percent3f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0276-percent3f', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent00StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%00linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0277-percent00' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0277-percent00', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0277-percent00', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent25StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%25linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0278-percent25' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0278-percent25', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0278-percent25', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithBarePercentStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0279-barepercent' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0279-barepercent', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0279-barepercent', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithTrailingPercentStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'mytrail%.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0280-trailingpercent' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0280-trailingpercent', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0280-trailingpercent', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent42StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%42linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0281-percent42' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0281-percent42', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0281-percent42', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent43StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%43linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0282-percent43' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0282-percent43', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0282-percent43', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent44StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%44linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0283-percent44' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0283-percent44', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0283-percent44', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent45StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%45linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0284-percent45' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0284-percent45', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0284-percent45', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent46StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%46linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0285-percent46' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0285-percent46', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0285-percent46', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent47StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%47linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0286-percent47' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0286-percent47', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0286-percent47', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent48StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%48linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0287-percent48' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0287-percent48', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0287-percent48', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent49StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%49linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0288-percent49' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0288-percent49', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0288-percent49', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent4AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0289-percent4A' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0289-percent4A', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0289-percent4A', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent4BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0290-percent4B' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0290-percent4B', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0290-percent4B', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent4CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0291-percent4C' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0291-percent4C', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0291-percent4C', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent4DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0296-percent4D' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0296-percent4D', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0296-percent4D', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent4EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0297-percent4E' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0297-percent4E', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0297-percent4E', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent4FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%4Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0298-percent4F' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0298-percent4F', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0298-percent4F', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent50StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%50linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0299-percent50' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0299-percent50', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0299-percent50', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent51StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%51linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0300-percent51' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0300-percent51', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0300-percent51', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent52StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%52linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0301-percent52' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0301-percent52', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0301-percent52', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent53StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%53linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0309-percent53' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0309-percent53', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0309-percent53', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent54StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%54linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0310-percent54' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0310-percent54', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0310-percent54', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent55StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%55linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0311-percent55' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0311-percent55', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0311-percent55', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent56StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%56linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0312-percent56' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0312-percent56', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0312-percent56', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent57StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%57linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0313-percent57' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0313-percent57', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0313-percent57', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent58StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%58linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0315-percent58' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0315-percent58', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0315-percent58', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent59StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%59linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0316-percent59' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0316-percent59', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0316-percent59', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent5AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0317-percent5a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0317-percent5a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0317-percent5a', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent5BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0318-percent5b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0318-percent5b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0318-percent5b', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent5CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0319-percent5c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0319-percent5c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0319-percent5c', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent5DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0320-percent5d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0320-percent5d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0320-percent5d', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent5EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%5Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0321-percent5e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0321-percent5e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0321-percent5e', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent60StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%60linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0322-percent60' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0322-percent60', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0322-percent60', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent61StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%61linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent61' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent61', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent61', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent62StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%62linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent62' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent62', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent62', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent63StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%63linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent63' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent63', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent63', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent64StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%64linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent64' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent64', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent64', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent65StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%65linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent65' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent65', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent65', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent66StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%66linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0323-percent66' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0323-percent66', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0323-percent66', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent67StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%67linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent67' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent67', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent67', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent68StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%68linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent68' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent68', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent68', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent69StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%69linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent69' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent69', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent69', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent6AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent6a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent6a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent6a', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent6BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent6b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent6b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent6b', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent6CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0324-percent6c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0324-percent6c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0324-percent6c', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent6DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent6d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent6d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent6d', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent6EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent6e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent6e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent6e', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent6FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%6Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent6f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent6f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent6f', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent70StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%70linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent70' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent70', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent70', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent71StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%71linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent71' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent71', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent71', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent72StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%72linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0325-percent72' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0325-percent72', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0325-percent72', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent73StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%73linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent73' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent73', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent73', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent74StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%74linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent74' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent74', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent74', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent75StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%75linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent75' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent75', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent75', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent76StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%76linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent76' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent76', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent76', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent77StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%77linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent77' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent77', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent77', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent78StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%78linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0326-percent78' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0326-percent78', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0326-percent78', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent79StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%79linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent79' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent79', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent79', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent7AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7a', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent7BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7b', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent7CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7c', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent7DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0327-percent7d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0327-percent7d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0327-percent7d', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent7FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%7Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent7f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent7f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent7f', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent80StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%80linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent80' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent80', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent80', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent81StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%81linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent81' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent81', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent81', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent82StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%82linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent82' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent82', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent82', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent83StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%83linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent83' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent83', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent83', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent84StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%84linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0328-percent84' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0328-percent84', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0328-percent84', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent85StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%85linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent85' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent85', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent85', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent86StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%86linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent86' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent86', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent86', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent87StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%87linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent87' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent87', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent87', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent88StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%88linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent88' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent88', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent88', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent89StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%89linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent89' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent89', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent89', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent8AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0329-percent8a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0329-percent8a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0329-percent8a', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent8BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8b', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent8CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8c', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent8DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8d', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent8EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8e', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent8FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%8Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent8f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent8f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent8f', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent90StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%90linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0330-percent90' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0330-percent90', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0330-percent90', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent91StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%91linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent91' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent91', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent91', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent92StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%92linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent92' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent92', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent92', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent93StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%93linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent93' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent93', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent93', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent94StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%94linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent94' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent94', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent94', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent95StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%95linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent95' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent95', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent95', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent96StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%96linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0331-percent96' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0331-percent96', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0331-percent96', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent97StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%97linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent97' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent97', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent97', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent98StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%98linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent98' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent98', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent98', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent99StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%99linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent99' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent99', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent99', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent9AStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Alinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent9a' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent9a', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent9a', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent9BStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Blinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent9b' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent9b', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent9b', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent9CStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Clinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0332-percent9c' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0332-percent9c', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0332-percent9c', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent9DStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Dlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percent9d' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percent9d', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percent9d', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent9EStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Elinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percent9e' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percent9e', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percent9e', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent9FStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%9Flinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percent9f' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percent9f', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percent9f', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percenta0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percenta0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percenta0', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percenta1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percenta1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percenta1', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0333-percenta2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0333-percenta2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0333-percenta2', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta3', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta4', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta5', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta6', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta7', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0334-percenta8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0334-percenta8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0334-percenta8', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentA9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%A9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percenta9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percenta9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percenta9', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentAAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentaa' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentaa', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentaa', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentABStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%ABlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentab' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentab', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentab', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentACStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentac' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentac', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentac', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentADStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%ADlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentad' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentad', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentad', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentAEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0335-percentae' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0335-percentae', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0335-percentae', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentAFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%AFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentaf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentaf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentaf', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb0', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb1', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb2', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb3', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0336-percentb4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0336-percentb4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0336-percentb4', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb5', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb6', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb7', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb8', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentB9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%B9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentb9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentb9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentb9', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentBAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0337-percentba' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0337-percentba', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0337-percentba', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentBBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbb', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentBCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentBDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbd', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentBEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbe' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbe', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbe', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentBFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%BFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentbf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentbf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentbf', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0338-percentc0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0338-percentc0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0338-percentc0', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc1', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc2', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc3', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc4', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc5', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0339-percentc6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0339-percentc6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0339-percentc6', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentc7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentc7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentc7', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentc8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentc8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentc8', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentC9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%C9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentc9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentc9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentc9', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentCAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentca' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentca', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentca', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentCBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentcb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentcb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentcb', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentCCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0340-percentcc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0340-percentcc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0340-percentcc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentCDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentcd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentcd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentcd', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentCEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentce' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentce', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentce', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentCFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%CFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentcf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentcf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentcf', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentd0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentd0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentd0', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentd1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentd1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentd1', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0341-percentd2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0341-percentd2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0341-percentd2', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd3', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd4', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd5', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd6', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd7', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0342-percentd8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0342-percentd8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0342-percentd8', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentD9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%D9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentd9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentd9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentd9', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentDAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentda' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentda', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentda', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentDBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentdb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentdb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentdb', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentDCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentdc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentdc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentdc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentDDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentdd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentdd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentdd', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentDEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0343-percentde' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0343-percentde', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0343-percentde', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentDFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%DFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percentdf' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percentdf', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percentdf', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente0', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente1', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente2', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente3', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0344-percente4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0344-percente4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0344-percente4', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente5', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente6', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente7', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente8', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentE9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%E9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percente9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percente9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percente9', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentEAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0345-percentea' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0345-percentea', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0345-percentea', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentEBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percenteb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percenteb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percenteb', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentECStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentec' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentec', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentec', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentEDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percented' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percented', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percented', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentEEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentee' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentee', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentee', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentEFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%EFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentef' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentef', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentef', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF0StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F0linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0346-percentf0' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0346-percentf0', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0346-percentf0', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF1StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F1linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf1' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf1', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf1', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF2StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F2linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf2' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf2', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf2', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF3StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F3linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf3' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf3', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf3', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF4StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F4linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf4' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf4', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf4', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF5StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F5linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf5' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf5', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf5', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF6StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F6linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0347-percentf6' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0347-percentf6', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0347-percentf6', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF7StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F7linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentf7' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentf7', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentf7', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF8StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F8linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentf8' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentf8', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentf8', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentF9StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%F9linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentf9' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentf9', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentf9', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentFAStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FAlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentfa' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentfa', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentfa', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentFBStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FBlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentfb' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentfb', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentfb', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentFCStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FClinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0348-percentfc' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0348-percentfc', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0348-percentfc', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentFDStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FDlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percentfd' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percentfd', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percentfd', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentFEStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FElinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percentfe' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percentfe', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percentfe', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercentFFStaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%FFlinktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percentff' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percentff', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percentff', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

procedure TMainFormTerminalLinkTests.FileLinkWithPercent40StaysVerbatimNavigates;
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  EncodedPath: string;
  LinkText: string;
  BufferLines: TStringList;
  LinkCol: Integer;
  LinkRow: Integer;
  ScanRow: Integer;
  ClickX: Integer;
  ClickY: Integer;
  Report: string;
  FailedPath: string;
  Dialogs: TFakeAppDialogs;
  DialogsRef: ITyAppDialogs;
  Editor: TATSynEdit;
begin
  SetLength(QueuedTerminalProviders, 0);
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := '';
    TargetPath := '';
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%40linktarget.pas';
    WriteTestFile(TargetPath,
      'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
    AssertTrue('the link fixture exists', FileExists(TargetPath));
    EncodedPath := StringReplace(TargetPath, ' ', '%20', [rfReplaceAll]);
    LinkText := 'file://' + EncodedPath + ':1:1';
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
      #27'\openme-0349-percent40' + #27']8;;' + #27'\' + ' here'#13#10);
    BufferLines := TStringList.Create;
    try
      BufferLines.Text := QueuedForm.TerminalControlTextForTest;
      LinkRow := -1;
      for ScanRow := 0 to BufferLines.Count - 1 do
        if Pos('openme-0349-percent40', BufferLines[ScanRow]) > 0 then
        begin
          LinkRow := ScanRow;
          Break;
        end;
      AssertTrue('the file link reaches the terminal buffer', LinkRow >= 0);
      AssertTrue('the file link row is visible', LinkRow < View.Rows);
      LinkCol := Pos('openme-0349-percent40', BufferLines[LinkRow]) - 1;
    finally
      BufferLines.Free;
    end;
    ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
    ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
    TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
    TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
    Report := QueuedForm.TerminalLastLinkReportForTest;
    AssertTrue('ctrl click reports the file link; ' + Report,
      Pos('Link file: ' + LinkText, Report) > 0);
    AssertTrue('ctrl click opens the file document',
      Assigned(QueuedForm.Controller.Documents.Active));
    AssertTrue('the active document is the link target; ' +
      QueuedForm.Controller.Documents.Active.Path,
      SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
    AssertEquals('the open seam records the verbatim target',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
    AssertEquals('the location seam reads back the file location',
      TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    AssertEquals('the caret lands on the link line', 0,
      Editor.Carets[0].PosY);
    AssertEquals('the caret lands on the link column', 0,
      Editor.Carets[0].PosX);
    AssertEquals('a clean open reports nothing', '', Dialogs.Messages.Text);
  finally
    QueuedForm.Free;
    SetLength(QueuedTerminalProviders, 0);
    if Root <> '' then
      if not RemoveTestTree(Root, GetTickCount64 +
        TestTreeRemovalDeadlineMs, FailedPath) then
        Fail('the fixture tree is removed: ' + FailedPath);
  end;
end;

initialization
  RegisterTest(TMainFormTerminalLinkTests);

end.
