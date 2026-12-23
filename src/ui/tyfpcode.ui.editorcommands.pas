unit tyfpcode.ui.editorcommands;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, ATSynEdit, tyfpcode.app.commandcenter,
  tyfpcode.ui.designdesk;

type
  TTyDesignDeskFunc = function: TTyDesignDesk of object;
  TTyEditorFunc = function: TATSynEdit of object;
  TTyMarkFunc = function: UnicodeString of object;

  TTyEditorCommands = class
  private
    FForm: TCustomForm;
    FDesign: TTyDesignDeskFunc;
    FEditor: TTyEditorFunc;
    FMark: TTyMarkFunc;
    function AskEditor(AEditor: TATSynEdit; ACommand: Integer;
      out AReason: string): Boolean;
    function AskField(AField: TWinControl; ACommand: Integer;
      out AReason: string): Boolean;
    function AskDesign(ACommand: Integer; out AReason: string): Boolean;
    function RunInField(AField: TWinControl; ACommand: Integer): Boolean;
    procedure RunInDesign(ACommand: Integer);
    procedure ToggleComment(AEditor: TATSynEdit);
  public
    constructor Create(AForm: TCustomForm; ACommands: TTyCommandRegistry;
      AEditor: TTyEditorFunc; ADesign: TTyDesignDeskFunc;
      AMark: TTyMarkFunc);
    procedure Run(const AId: string);
    procedure Ask(const AId: string; var AState: TTyCommandState);
  end;

procedure InstallEditorKeys(AEditor: TATSynEdit);

resourcestring
  EditNeedsText = 'Nothing that can be edited has the focus.';
  EditReadOnly = 'The text cannot be changed.';
  EditNothingToUndo = 'There is nothing to undo.';
  EditNothingToRedo = 'There is nothing to redo.';
  EditNothingSelected = 'Nothing is selected.';
  EditOnlyInCode = 'Available in the code editor.';
  EditNoLineComment = 'This kind of file has no comments of one line.';

implementation

uses
  Math, SysUtils, LCLType, tyControls.Edit, tyControls.Memo, tyControls.Terminal,
  ATStringProc, ATSynEdit_Commands, ATSynEdit_Keymap,
  ATSynEdit_Keymap_Init, ATSynEdit_Carets, tyfpcode.core.linecomment,
  tyfpcode.ui.editorchange;

type
  TTyEditorCommand = record
    Id: string;
    Command: Integer;
  end;

const
  CommandToggleComment = -1;
  EditorCommands: array[0..17] of TTyEditorCommand = (
    (Id: 'editor.undo'; Command: cCommand_Undo),
    (Id: 'editor.redo'; Command: cCommand_Redo),
    (Id: 'editor.cut'; Command: cCommand_ClipboardCut),
    (Id: 'editor.copy'; Command: cCommand_ClipboardCopy),
    (Id: 'editor.paste'; Command: cCommand_ClipboardPaste),
    (Id: 'editor.selectall'; Command: cCommand_SelectAll),
    (Id: 'editor.togglecomment'; Command: CommandToggleComment),
    (Id: 'editor.indent'; Command: cCommand_TextIndent),
    (Id: 'editor.unindent'; Command: cCommand_TextUnindent),
    (Id: 'editor.duplicateline'; Command: cCommand_TextDuplicateLine),
    (Id: 'editor.deleteline'; Command: cCommand_TextDeleteLine),
    (Id: 'editor.movelineup'; Command: cCommand_MoveSelectionUp),
    (Id: 'editor.movelinedown'; Command: cCommand_MoveSelectionDown),
    (Id: 'editor.uppercase'; Command: cCommand_TextCaseUpper),
    (Id: 'editor.lowercase'; Command: cCommand_TextCaseLower),
    (Id: 'editor.zoomin'; Command: cCommand_ZoomIn),
    (Id: 'editor.zoomout'; Command: cCommand_ZoomOut),
    (Id: 'editor.zoomreset'; Command: cCommand_ZoomReset));
  ReadingCommands: array[0..4] of Integer = (cCommand_ClipboardCopy,
    cCommand_SelectAll, cCommand_ZoomIn, cCommand_ZoomOut,
    cCommand_ZoomReset);

var
  EditorKeys: TATKeymap = nil;

function CommandOf(const AId: string): Integer;
var
  Entry: TTyEditorCommand;
begin
  for Entry in EditorCommands do
    if Entry.Id = AId then
      Exit(Entry.Command);
  Result := 0;
end;

function IsReading(ACommand: Integer): Boolean;
var
  Command: Integer;
begin
  for Command in ReadingCommands do
    if Command = ACommand then
      Exit(True);
  Result := False;
end;

function IsForFields(ACommand: Integer): Boolean;
begin
  case ACommand of
    cCommand_Undo, cCommand_Redo, cCommand_ClipboardCut,
    cCommand_ClipboardCopy, cCommand_ClipboardPaste, cCommand_SelectAll:
      Result := True;
  else
    Result := False;
  end;
end;

procedure InstallEditorKeys(AEditor: TATSynEdit);
var
  Entry: TTyEditorCommand;
  Index: Integer;
begin
  if not Assigned(EditorKeys) then
  begin
    EditorKeys := TATKeymap.Create;
    InitKeymapFull(EditorKeys);
    for Entry in EditorCommands do
    begin
      Index := EditorKeys.IndexOf(Entry.Command);
      if Index < 0 then
        Continue;
      EditorKeys[Index].Keys1.Clear;
      EditorKeys[Index].Keys2.Clear;
    end;
    Index := EditorKeys.IndexOf(cCommand_ToggleWordWrap);
    if Index >= 0 then
      EditorKeys[Index].Keys1.Clear;
  end;
  AEditor.Keymap := EditorKeys;
end;

constructor TTyEditorCommands.Create(AForm: TCustomForm;
  ACommands: TTyCommandRegistry; AEditor: TTyEditorFunc;
  ADesign: TTyDesignDeskFunc; AMark: TTyMarkFunc);
var
  Entry: TTyEditorCommand;
begin
  inherited Create;
  FForm := AForm;
  FEditor := AEditor;
  FDesign := ADesign;
  FMark := AMark;
  for Entry in EditorCommands do
    ACommands.Bind(Entry.Id, @Run, @Ask);
end;

function TTyEditorCommands.AskEditor(AEditor: TATSynEdit;
  ACommand: Integer; out AReason: string): Boolean;
begin
  AReason := '';
  if AEditor.ModeReadOnly and not IsReading(ACommand) then
    AReason := EditReadOnly
  else
    case ACommand of
      cCommand_Undo:
        if AEditor.UndoCount = 0 then
          AReason := EditNothingToUndo;
      cCommand_Redo:
        if AEditor.RedoCount = 0 then
          AReason := EditNothingToRedo;
      cCommand_TextCaseUpper, cCommand_TextCaseLower:
        if not AEditor.Carets.IsSelection then
          AReason := EditNothingSelected;
      CommandToggleComment:
        if FMark() = '' then
          AReason := EditNoLineComment;
    end;
  Result := AReason = '';
end;

function TTyEditorCommands.AskField(AField: TWinControl; ACommand: Integer;
  out AReason: string): Boolean;
var
  CanRedo, CanUndo, ReadOnly, Selected: Boolean;
begin
  AReason := '';
  CanUndo := False;
  CanRedo := False;
  ReadOnly := False;
  Selected := False;
  if AField is TTyCustomEdit then
  begin
    CanUndo := TTyCustomEdit(AField).CanUndo;
    CanRedo := TTyCustomEdit(AField).CanRedo;
    ReadOnly := TTyCustomEdit(AField).ReadOnly;
    Selected := TTyCustomEdit(AField).SelLength > 0;
  end
  else if AField is TTyMemo then
  begin
    CanUndo := TTyMemo(AField).CanUndo;
    CanRedo := TTyMemo(AField).CanRedo;
    ReadOnly := TTyMemo(AField).ReadOnly;
    Selected := TTyMemo(AField).SelLength > 0;
  end
  else if AField is TTyTerminalView then
    Selected := TTyTerminalView(AField).HasSelection;
  if not IsForFields(ACommand) then
    AReason := EditOnlyInCode
  else
    case ACommand of
      cCommand_Undo:
        if not CanUndo then
          AReason := EditNothingToUndo;
      cCommand_Redo:
        if not CanRedo then
          AReason := EditNothingToRedo;
      cCommand_ClipboardCut:
        if ReadOnly or (AField is TTyTerminalView) then
          AReason := EditReadOnly
        else if not Selected then
          AReason := EditNothingSelected;
      cCommand_ClipboardCopy:
        if not Selected then
          AReason := EditNothingSelected;
      cCommand_ClipboardPaste:
        if ReadOnly then
          AReason := EditReadOnly;
    end;
  Result := AReason = '';
end;

function TTyEditorCommands.AskDesign(ACommand: Integer;
  out AReason: string): Boolean;
begin
  AReason := '';
  if not IsForFields(ACommand) then
    AReason := EditOnlyInCode;
  Result := AReason = '';
end;

procedure TTyEditorCommands.Ask(const AId: string;
  var AState: TTyCommandState);
var
  Command: Integer;
  Focus: TWinControl;
begin
  Command := CommandOf(AId);
  Focus := FForm.ActiveControl;
  if (Focus is TTyCustomEdit) or (Focus is TTyMemo) or
    (Focus is TTyTerminalView) then
    AState.Enabled := AskField(Focus, Command, AState.Reason)
  else if Assigned(FDesign()) then
    AState.Enabled := AskDesign(Command, AState.Reason)
  else if Assigned(FEditor()) then
    AState.Enabled := AskEditor(FEditor(), Command, AState.Reason)
  else
  begin
    AState.Enabled := False;
    AState.Reason := EditNeedsText;
  end;
end;

function TTyEditorCommands.RunInField(AField: TWinControl;
  ACommand: Integer): Boolean;
begin
  Result := True;
  if AField is TTyCustomEdit then
    case ACommand of
      cCommand_Undo: TTyCustomEdit(AField).Undo;
      cCommand_Redo: TTyCustomEdit(AField).Redo;
      cCommand_ClipboardCut: TTyCustomEdit(AField).CutToClipboard;
      cCommand_ClipboardCopy: TTyCustomEdit(AField).CopyToClipboard;
      cCommand_ClipboardPaste: TTyCustomEdit(AField).PasteFromClipboard;
      cCommand_SelectAll: TTyCustomEdit(AField).SelectAll;
    end
  else if AField is TTyMemo then
    case ACommand of
      cCommand_Undo: TTyMemo(AField).Undo;
      cCommand_Redo: TTyMemo(AField).Redo;
      cCommand_ClipboardCut: TTyMemo(AField).CutToClipboard;
      cCommand_ClipboardCopy: TTyMemo(AField).CopyToClipboard;
      cCommand_ClipboardPaste: TTyMemo(AField).PasteFromClipboard;
      cCommand_SelectAll: TTyMemo(AField).SelectAll;
    end
  else if AField is TTyTerminalView then
    case ACommand of
      cCommand_ClipboardCopy: TTyTerminalView(AField).CopyToClipboard;
      cCommand_ClipboardPaste: TTyTerminalView(AField).PasteFromClipboard;
      cCommand_SelectAll: TTyTerminalView(AField).SelectAll;
    end
  else
    Result := False;
end;

procedure TTyEditorCommands.RunInDesign(ACommand: Integer);
begin
  case ACommand of
    cCommand_Undo: FDesign().HandleKey(VK_Z, [ssCtrl]);
    cCommand_Redo: FDesign().HandleKey(VK_Z, [ssCtrl, ssShift]);
    cCommand_ClipboardCut: FDesign().HandleKey(VK_X, [ssCtrl]);
    cCommand_ClipboardCopy: FDesign().HandleKey(VK_C, [ssCtrl]);
    cCommand_ClipboardPaste: FDesign().HandleKey(VK_V, [ssCtrl]);
    cCommand_SelectAll: FDesign().HandleKey(VK_A, [ssCtrl]);
  end;
end;

procedure TTyEditorCommands.ToggleComment(AEditor: TATSynEdit);
var
  First, Index, Last, Line, Next: Integer;
  Lines: TTyTextLines;
  Selected: Boolean;
  X1, X2, Y1, Y2: Integer;
begin
  Next := 0;
  AEditor.Strings.BeginUndoGroup;
  try
    for Index := 0 to AEditor.Carets.Count - 1 do
    begin
      AEditor.Carets[Index].GetRange(X1, Y1, X2, Y2, Selected);
      First := AEditor.Carets[Index].PosY;
      Last := First;
      if Selected then
      begin
        First := Y1;
        Last := Y2;
        if (X2 = 0) and (Last > First) then
          Dec(Last);
      end;
      First := Max(First, Next);
      if (First > Last) or not AEditor.Strings.IsIndexValid(First) or
        not AEditor.Strings.IsIndexValid(Last) then
        Continue;
      Next := Last + 1;
      Lines := nil;
      SetLength(Lines, Last - First + 1);
      for Line := 0 to High(Lines) do
        Lines[Line] := AEditor.Strings.Lines[First + Line];
      ReplaceEditorLines(AEditor, First, ToggleLineComment(Lines, FMark()));
    end;
  finally
    AEditor.Strings.EndUndoGroup;
  end;
end;

procedure TTyEditorCommands.Run(const AId: string);
var
  Command: Integer;
  Focus: TWinControl;
begin
  Command := CommandOf(AId);
  Focus := FForm.ActiveControl;
  if Assigned(Focus) and RunInField(Focus, Command) then
    Exit;
  if Assigned(FDesign()) then
    RunInDesign(Command)
  else if not Assigned(FEditor()) then
    Exit
  else if Command = CommandToggleComment then
    ToggleComment(FEditor())
  else
    FEditor().DoCommand(Command, TATCommandInvoke.MenuMain);
end;

finalization
  FreeAndNil(EditorKeys);

end.
