unit test_designhistory;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.history;

type
  TDesignerHistoryTests = class(TTestCase)
  published
    procedure MoveThenUndoThenRedoRestoresExactTexts;
    procedure CreatePlusDeleteCarryTheirLabels;
    procedure ExternalLfmClearsRedo;
    procedure EmptyUndoRefusesByName;
    procedure TwoFileUndoRestoresBothTexts;
  end;

implementation

procedure TDesignerHistoryTests.MoveThenUndoThenRedoRestoresExactTexts;
var
  History: TTyDesignerHistory;
  LabelText, Text: string;
  Version: QWord;
  Reason: string;
begin
  History := TTyDesignerHistory.Create;
  try
    History.PushCommitted('Move M19Button', 'before-text', 'after-text', 3);
    AssertTrue('undo steps back', History.UndoText(LabelText, Text, Version, Reason));
    AssertEquals('the undo label names the move', 'Move M19Button', LabelText);
    AssertEquals('the before text returns', 'before-text', Text);
    AssertTrue('redo steps forward', History.RedoText(LabelText, Text, Version, Reason));
    AssertEquals('the after text returns', 'after-text', Text);
    AssertEquals('the label survives redo', 'Move M19Button', LabelText);
  finally
    History.Free;
  end;
end;

procedure TDesignerHistoryTests.CreatePlusDeleteCarryTheirLabels;
var
  History: TTyDesignerHistory;
  LabelText, Text: string;
  Version: QWord;
  Reason: string;
begin
  History := TTyDesignerHistory.Create;
  try
    History.PushCommitted('Create M19Button2', 'empty-form', 'with-button', 5);
    History.PushCommitted('Delete M19Button2', 'with-button', 'empty-form', 6);
    AssertTrue('undo removes the delete', History.UndoText(LabelText, Text, Version, Reason));
    AssertEquals('the delete label returns', 'Delete M19Button2', LabelText);
    AssertEquals('the button returns', 'with-button', Text);
    AssertTrue('undo removes the create', History.UndoText(LabelText, Text, Version, Reason));
    AssertEquals('the create label returns', 'Create M19Button2', LabelText);
    AssertEquals('the empty form returns', 'empty-form', Text);
  finally
    History.Free;
  end;
end;

procedure TDesignerHistoryTests.ExternalLfmClearsRedo;
var
  History: TTyDesignerHistory;
  LabelText, Text: string;
  Version: QWord;
  Reason: string;
begin
  History := TTyDesignerHistory.Create;
  try
    History.PushCommitted('Set M19Button.Caption', 'before-text', 'after-text', 7);
    AssertTrue('undo steps back', History.UndoText(LabelText, Text, Version, Reason));
    History.ClearOnExternalLfm;
    AssertFalse('redo is gone after raw lfm moves', History.CanRedo);
    AssertFalse('redo refuses', History.RedoText(LabelText, Text, Version, Reason));
  finally
    History.Free;
  end;
end;

procedure TDesignerHistoryTests.EmptyUndoRefusesByName;
var
  History: TTyDesignerHistory;
  LabelText, Text: string;
  Version: QWord;
  Reason: string;
begin
  History := TTyDesignerHistory.Create;
  try
    AssertFalse('empty undo refuses', History.UndoText(LabelText, Text, Version, Reason));
    AssertTrue('the refusal says why', Pos('undo', Reason) > 0);
    AssertFalse('empty redo refuses', History.RedoText(LabelText, Text, Version, Reason));
  finally
    History.Free;
  end;
end;

procedure TDesignerHistoryTests.TwoFileUndoRestoresBothTexts;
var
  History: TTyDesignerHistory;
  LabelText, LfmText, SecondPath, SecondText: string;
  Version: QWord;
  Reason: string;
begin
  History := TTyDesignerHistory.Create;
  try
    History.PushCommittedTwoFiles('Create M19ButtonClick',
      'lfm-before', 'lfm-after', 9, 'unit1.pas', 'pas-before',
      'pas-after');
    AssertTrue('two-file undo steps back', History.UndoTwoFiles(
      LabelText, LfmText, Version, SecondPath, SecondText, Reason));
    AssertEquals('the label names the event', 'Create M19ButtonClick',
      LabelText);
    AssertEquals('the lfm before text returns', 'lfm-before', LfmText);
    AssertEquals('the second path is the pascal unit', 'unit1.pas',
      SecondPath);
    AssertEquals('the pascal before text returns', 'pas-before',
      SecondText);
    AssertTrue('two-file redo steps forward', History.RedoTwoFiles(
      LabelText, LfmText, Version, SecondPath, SecondText, Reason));
    AssertEquals('the lfm after text returns', 'lfm-after', LfmText);
    AssertEquals('the pascal after text returns', 'pas-after',
      SecondText);
  finally
    History.Free;
  end;
end;

initialization
  RegisterTest(TDesignerHistoryTests);

end.
