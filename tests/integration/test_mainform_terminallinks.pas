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
  private
    FKept: TKeptSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EveryPercentEscapeStaysVerbatimAndNavigates;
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
    procedure FileLinkWithBarePercentStaysVerbatimNavigates;
    procedure FileLinkWithTrailingPercentStaysVerbatimNavigates;
    procedure FileLinkWithPercent4AStaysVerbatimNavigates;
    procedure FileLinkWithPercent4BStaysVerbatimNavigates;
    procedure FileLinkWithPercent4CStaysVerbatimNavigates;
    procedure FileLinkWithPercent4DStaysVerbatimNavigates;
    procedure FileLinkWithPercent4EStaysVerbatimNavigates;
    procedure FileLinkWithPercent4FStaysVerbatimNavigates;
  end;

implementation

procedure TMainFormTerminalLinkTests.SetUp;
begin
  inherited SetUp;
  FKept := TKeptSettings.Create;
end;

procedure TMainFormTerminalLinkTests.TearDown;
begin
  FKept.PutBack;
  FreeAndNil(FKept);
  inherited TearDown;
end;

procedure TMainFormTerminalLinkTests.EveryPercentEscapeStaysVerbatimAndNavigates;
const
  EscapeHex: array[0..188] of string = (
    '3A', '2F', '23', '3F', '00', '25', '42', '43', '44', '45', '46', '47',
    '48', '49', '50', '51', '52', '53', '54', '55', '56', '57', '58', '59',
    '5A', '5B', '5C', '5D', '5E', '60', '61', '62', '63', '64', '65', '66',
    '67', '68', '69', '6A', '6B', '6C', '6D', '6E', '6F', '70', '71', '72',
    '73', '74', '75', '76', '77', '78', '79', '7A', '7B', '7C', '7D', '7F',
    '80', '81', '82', '83', '84', '85', '86', '87', '88', '89', '8A', '8B',
    '8C', '8D', '8E', '8F', '90', '91', '92', '93', '94', '95', '96', '97',
    '98', '99', '9A', '9B', '9C', '9D', '9E', '9F', 'A0', 'A1', 'A2', 'A3',
    'A4', 'A5', 'A6', 'A7', 'A8', 'A9', 'AA', 'AB', 'AC', 'AD', 'AE', 'AF',
    'B0', 'B1', 'B2', 'B3', 'B4', 'B5', 'B6', 'B7', 'B8', 'B9', 'BA', 'BB',
    'BC', 'BD', 'BE', 'BF', 'C0', 'C1', 'C2', 'C3', 'C4', 'C5', 'C6', 'C7',
    'C8', 'C9', 'CA', 'CB', 'CC', 'CD', 'CE', 'CF', 'D0', 'D1', 'D2', 'D3',
    'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'DA', 'DB', 'DC', 'DD', 'DE', 'DF',
    'E0', 'E1', 'E2', 'E3', 'E4', 'E5', 'E6', 'E7', 'E8', 'E9', 'EA', 'EB',
    'EC', 'ED', 'EE', 'EF', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7',
    'F8', 'F9', 'FA', 'FB', 'FC', 'FD', 'FE', 'FF', '40');
var
  QueuedForm: TQueuedTerminalMainForm;
  View: tyControls.Terminal.TTyTerminalView;
  Root: string;
  TargetPath: string;
  LinkText: string;
  Tag: string;
  Hex: string;
  EscapeIndex: Integer;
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
  Root := '';
  QueuedForm := TQueuedTerminalMainForm.Create(nil);
  try
    Dialogs := TFakeAppDialogs.Create;
    DialogsRef := Dialogs;
    QueuedForm.SetDialogsForTest(DialogsRef);
    Root := CreateTestDirectory('tyfpcode toolwin link ');
    View := QueuedForm.FindComponent('TerminalControl') as tyControls.Terminal.TTyTerminalView;
    AssertNotNull('the terminal view is reachable', View);
    AssertTrue('the terminal wires its link gesture',
      Assigned(View.OnLinkActivate));
    View.AllowNonHttpLinks := True;
    Editor := QueuedForm.FindComponent('CodeEditor') as TATSynEdit;
    AssertNotNull('the code editor is reachable', Editor);
    for EscapeIndex := Low(EscapeHex) to High(EscapeHex) do
    begin
      Hex := EscapeHex[EscapeIndex];
      Tag := 'openme-percent' + LowerCase(Hex);
      TargetPath := IncludeTrailingPathDelimiter(Root) + 'my%' + Hex +
        'linktarget.pas';
      WriteTestFile(TargetPath,
        'unit linktarget;'#10'interface'#10'implementation'#10'end.'#10);
      AssertTrue(Hex + ': the link fixture exists', FileExists(TargetPath));
      LinkText := 'file://' + StringReplace(TargetPath, ' ', '%20',
        [rfReplaceAll]) + ':1:1';
      QueuedForm.WriteTerminalOutputForTest(#27'[2J'#27'[3J'#27'[H');
      QueuedForm.WriteTerminalOutputForTest('see ' + #27']8;;' + LinkText +
        #27'\' + Tag + #27']8;;' + #27'\' + ' here'#13#10);
      BufferLines := TStringList.Create;
      try
        BufferLines.Text := QueuedForm.TerminalControlTextForTest;
        LinkRow := -1;
        for ScanRow := 0 to BufferLines.Count - 1 do
          if Pos(Tag, BufferLines[ScanRow]) > 0 then
          begin
            LinkRow := ScanRow;
            Break;
          end;
        AssertTrue(Hex + ': the file link reaches the terminal buffer',
          LinkRow >= 0);
        AssertTrue(Hex + ': the file link row is visible', LinkRow < View.Rows);
        LinkCol := Pos(Tag, BufferLines[LinkRow]) - 1;
      finally
        BufferLines.Free;
      end;
      ClickX := View.CellRect(LinkCol, LinkRow).Left + 2;
      ClickY := View.CellRect(LinkCol, LinkRow).Top + 2;
      TTyControlAccess(View).MouseDown(mbLeft, [ssLeft, ssCtrl], ClickX, ClickY);
      TTyControlAccess(View).MouseUp(mbLeft, [ssCtrl], ClickX, ClickY);
      Report := QueuedForm.TerminalLastLinkReportForTest;
      AssertTrue(Hex + ': ctrl click reports the file link; ' + Report,
        Pos('Link file: ' + LinkText, Report) > 0);
      AssertTrue(Hex + ': the active document is the link target; ' +
        QueuedForm.Controller.Documents.Active.Path,
        SameText(TargetPath, QueuedForm.Controller.Documents.Active.Path));
      AssertEquals(Hex + ': the open seam records the verbatim target',
        TargetPath + ':1:1', QueuedForm.TerminalLastLinkOpenForTest);
      AssertEquals(Hex + ': the location seam reads back the file location',
        TargetPath + ':1:1', QueuedForm.TerminalLastLinkLocationForTest);
      AssertEquals(Hex + ': the caret lands on the link line', 0,
        Editor.Carets[0].PosY);
      AssertEquals(Hex + ': the caret lands on the link column', 0,
        Editor.Carets[0].PosX);
      AssertEquals(Hex + ': a clean open reports nothing', '',
        Dialogs.Messages.Text);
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

initialization
  RegisterTest(TMainFormTerminalLinkTests);

end.
