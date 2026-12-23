unit tyfpcode.ui.keyboardframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.Button, tyControls.SearchBox,
  tyControls.HotKey, tyControls.ListView, tyfpcode.app.keyassign,
  tyfpcode.app.keybindings, tyfpcode.core.listsurface,
  tyfpcode.ui.listsurface;

type
  TTyKeyboardFrame = class(TTyFrame)
    FilterRow: TTyPanel;
    FilterBox: TTySearchBox;
    ResetAllButton: TTyButton;
    CommandsList: TTyListView;
    AssignPanel: TTyPanel;
    CommandLabel: TTyLabel;
    KeyRow: TTyPanel;
    KeyEdit: TTyHotKey;
    AssignButton: TTyButton;
    RemoveKeyButton: TTyButton;
    ResetKeyButton: TTyButton;
    ConflictLabel: TTyLabel;
  private
    FAssignments: TTyKeyAssignments;
    FIds: TStringArray;
    FKeys: TTyKeybindingRegistry;
    FOnChange: TNotifyEvent;
    FSelected: string;
    FSurface: TTyListViewSurface;
    FSurfaceRef: ITyListSurface;
    function Chord: string;
    procedure Changed;
    procedure Fill;
    procedure HandleAssignClick(Sender: TObject);
    procedure HandleFilter(Sender: TObject);
    procedure HandleKeyChange(Sender: TObject);
    procedure HandleRemoveClick(Sender: TObject);
    procedure HandleResetAllClick(Sender: TObject);
    procedure HandleResetClick(Sender: TObject);
    procedure HandleSelectItem(Sender: TObject; AIndex: Integer;
      ASelected: Boolean);
    procedure TakeSelection;
    procedure ShowCommand;
    procedure ShowConflict;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Refill;
    procedure Bind(AAssignments: TTyKeyAssignments;
      AKeys: TTyKeybindingRegistry);
    procedure Filter(const AText: string);
    function Select(const AId: string): Boolean;
    property Ids: TStringArray read FIds;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property Surface: TTyListViewSurface read FSurface;
  end;

resourcestring
  KeyboardChanged = 'Changed';
  KeyboardConflictFormat = '%s is taken by %s. The one with your own key ' +
    'comes first.';
  KeyboardNoCommand = 'Select a command to give it a key.';
  KeyboardTypes = '%s is needed for typing. Add Ctrl or Alt, or take a ' +
    'function key.';

implementation

{$R *.lfm}

uses
  Menus, tyfpcode.app.commands, tyfpcode.app.keychords;

function TitleOf(const ASpec: TTyCommandSpec): string;
begin
  Result := ASpec.Category + ': ' + ASpec.Title;
end;

function MatchesWords(const AText, AQuery: string): Boolean;
var
  Word: string;
begin
  for Word in LowerCase(AQuery).Split([' ']) do
    if (Word <> '') and (Pos(Word, LowerCase(AText)) = 0) then
      Exit(False);
  Result := True;
end;

constructor TTyKeyboardFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyListViewSurface.Create(CommandsList);
  FSurfaceRef := FSurface;
  CommandsList.OnSelectItem := @HandleSelectItem;
  FilterBox.OnInvokeSearch := @HandleFilter;
  KeyEdit.OnChange := @HandleKeyChange;
  AssignButton.OnClick := @HandleAssignClick;
  RemoveKeyButton.OnClick := @HandleRemoveClick;
  ResetKeyButton.OnClick := @HandleResetClick;
  ResetAllButton.OnClick := @HandleResetAllClick;
end;

destructor TTyKeyboardFrame.Destroy;
begin
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyKeyboardFrame.Bind(AAssignments: TTyKeyAssignments;
  AKeys: TTyKeybindingRegistry);
begin
  FAssignments := AAssignments;
  FKeys := AKeys;
  Fill;
  ShowCommand;
end;

procedure TTyKeyboardFrame.Fill;
var
  Marks, Shown: string;
  Row, Wanted: Integer;
  Spec: TTyCommandSpec;
begin
  FIds := nil;
  Wanted := -1;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for Spec in WorkbenchCommands do
    begin
      Shown := FKeys.ChordOf(Spec.Id);
      if not MatchesWords(TitleOf(Spec) + ' ' + Shown + ' ' + Spec.Id,
        FilterBox.Text) then
        Continue;
      Marks := '';
      if FAssignments.IsChanged(Spec.Id) then
        Marks := KeyboardChanged;
      Row := FSurface.AddRow([TitleOf(Spec), Shown, Marks], '', True);
      FIds := Concat(FIds, [Spec.Id]);
      if Spec.Id = FSelected then
        Wanted := Row;
    end;
    if Wanted >= 0 then
      FSurface.SelectRow(Wanted);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyKeyboardFrame.HandleFilter(Sender: TObject);
begin
  Fill;
end;

procedure TTyKeyboardFrame.Filter(const AText: string);
begin
  FilterBox.Text := AText;
  Fill;
end;

function TTyKeyboardFrame.Select(const AId: string): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FIds) do
    if FIds[Index] = AId then
    begin
      FSurface.SelectRow(Index);
      TakeSelection;
      Exit(True);
    end;
  Result := False;
end;

procedure TTyKeyboardFrame.HandleSelectItem(Sender: TObject;
  AIndex: Integer; ASelected: Boolean);
begin
  if ASelected and Assigned(FAssignments) then
    TakeSelection;
end;

procedure TTyKeyboardFrame.TakeSelection;
var
  Row: Integer;
begin
  Row := FSurface.SelectedRow;
  if (Row < 0) or (Row > High(FIds)) or (FIds[Row] = FSelected) then
    Exit;
  FSelected := FIds[Row];
  ShowCommand;
end;

function TTyKeyboardFrame.Chord: string;
var
  Key: Word;
  Shift: TShiftState;
begin
  ShortCutToKey(KeyEdit.HotKey, Key, Shift);
  Result := ChordText(Key, Shift);
end;

procedure TTyKeyboardFrame.ShowCommand;
var
  Key: Word;
  Shift: TShiftState;
  Spec: TTyCommandSpec;
begin
  CommandLabel.Caption := KeyboardNoCommand;
  for Spec in WorkbenchCommands do
    if Spec.Id = FSelected then
      CommandLabel.Caption := TitleOf(Spec);
  if TryParseChord(FKeys.ChordOf(FSelected), Key, Shift) then
    KeyEdit.HotKey := ShortCut(Key, Shift)
  else
    KeyEdit.HotKey := 0;
  KeyEdit.Enabled := FSelected <> '';
  RemoveKeyButton.Enabled := FKeys.ChordOf(FSelected) <> '';
  ResetKeyButton.Enabled := (FSelected <> '') and
    FAssignments.IsChanged(FSelected);
  ShowConflict;
end;

procedure TTyKeyboardFrame.ShowConflict;
var
  Names: string;
  Rival: string;
  Spec: TTyCommandSpec;
begin
  AssignButton.Enabled := (FSelected <> '') and IsCommandChord(Chord) and
    (Chord <> FKeys.ChordOf(FSelected));
  if (Chord <> '') and not IsCommandChord(Chord) then
  begin
    ConflictLabel.Caption := Format(KeyboardTypes, [Chord]);
    Exit;
  end;
  Names := '';
  if FSelected <> '' then
    for Rival in FAssignments.Rivals(FSelected, Chord) do
      for Spec in WorkbenchCommands do
        if Spec.Id = Rival then
        begin
          if Names <> '' then
            Names := Names + ', ';
          Names := Names + TitleOf(Spec);
        end;
  if Names = '' then
    ConflictLabel.Caption := ''
  else
    ConflictLabel.Caption := Format(KeyboardConflictFormat, [Chord, Names]);
end;

procedure TTyKeyboardFrame.HandleKeyChange(Sender: TObject);
begin
  if Assigned(FAssignments) then
    ShowConflict;
end;

procedure TTyKeyboardFrame.Refill;
begin
  if not Assigned(FAssignments) then
    Exit;
  Fill;
  ShowCommand;
end;

procedure TTyKeyboardFrame.Changed;
begin
  Fill;
  ShowCommand;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TTyKeyboardFrame.HandleAssignClick(Sender: TObject);
begin
  if FAssignments.Assign(FSelected, Chord) then
    Changed;
end;

procedure TTyKeyboardFrame.HandleRemoveClick(Sender: TObject);
begin
  FAssignments.Remove(FSelected);
  Changed;
end;

procedure TTyKeyboardFrame.HandleResetClick(Sender: TObject);
begin
  FAssignments.Reset(FSelected);
  Changed;
end;

procedure TTyKeyboardFrame.HandleResetAllClick(Sender: TObject);
begin
  FAssignments.ResetAll;
  Changed;
end;

end.
