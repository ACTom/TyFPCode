unit tyfpcode.ui.commandmenu;

{$mode objfpc}{$H+}

interface

uses
  Classes, Menus, tyControls.Menu, tyfpcode.app.commandcenter,
  tyfpcode.app.keybindings, tyfpcode.app.menumodel;

type
  TTyMenuFillEvent = procedure(const AList: string;
    out AItems: TTyMenuListItems) of object;
  TTyMenuListEvent = procedure(const AList, AId: string) of object;

  TTyCommandItem = class(TTyMenuItem)
  private
    FCommandId: string;
    FListId: string;
  public
    property CommandId: string read FCommandId;
    property ListId: string read FListId;
  end;

  TTyCommandMenu = class(TComponent)
  private
    FCommands: TTyCommandRegistry;
    FKeys: TTyKeybindingRegistry;
    FOnFill: TTyMenuFillEvent;
    FOnPick: TTyMenuListEvent;
    FOnState: TNotifyEvent;
    function NewItem(AParent: TMenuItem; const ACaption: string):
      TTyCommandItem;
    procedure FillList(AParent: TTyCommandItem);
    procedure HandleCommand(Sender: TObject);
    procedure HandleOpen(Sender: TObject);
    procedure HandlePick(Sender: TObject);
    procedure ShowState(AItem: TTyCommandItem);
  public
    constructor Create(AOwner: TComponent; ACommands: TTyCommandRegistry;
      AKeys: TTyKeybindingRegistry); reintroduce;
    procedure Build(ARoot: TMenuItem; const AEntries: TTyMenuEntries);
    procedure Refresh(AParent: TMenuItem);
    property OnFill: TTyMenuFillEvent read FOnFill write FOnFill;
    property OnPick: TTyMenuListEvent read FOnPick write FOnPick;
    property OnState: TNotifyEvent read FOnState write FOnState;
  end;

function ChordShortCut(const AChord: string): TShortCut;

resourcestring
  MenuListEmpty = '(None)';

implementation

uses
  SysUtils, tyfpcode.app.keychords, tyfpcode.ui.icons;

function ChordShortCut(const AChord: string): TShortCut;
var
  Key: Word;
  Shift: TShiftState;
begin
  if TryParseChord(AChord, Key, Shift) then
    Result := ShortCut(Key, Shift)
  else
    Result := 0;
end;

function Plain(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&&', [rfReplaceAll]);
end;

constructor TTyCommandMenu.Create(AOwner: TComponent;
  ACommands: TTyCommandRegistry; AKeys: TTyKeybindingRegistry);
begin
  inherited Create(AOwner);
  FCommands := ACommands;
  FKeys := AKeys;
end;

function TTyCommandMenu.NewItem(AParent: TMenuItem;
  const ACaption: string): TTyCommandItem;
begin
  Result := TTyCommandItem.Create(Self);
  Result.Caption := ACaption;
  AParent.Add(Result);
end;

procedure TTyCommandMenu.Build(ARoot: TMenuItem;
  const AEntries: TTyMenuEntries);
var
  Entry: TTyMenuEntry;
  Item: TTyCommandItem;
  Parent: TMenuItem;
begin
  Parent := ARoot;
  TyFPCodeMenuIcons.BeginUpdate;
  try
    for Entry in AEntries do
      case Entry.Part of
        mpOpen:
          begin
            Item := NewItem(Parent, Entry.Title);
            Item.OnClick := @HandleOpen;
            Parent := Item;
          end;
        mpClose:
          Parent := Parent.Parent;
        mpCommand:
          begin
            Item := NewItem(Parent, Entry.Id);
            Item.FCommandId := Entry.Id;
            Item.OnClick := @HandleCommand;
            ShowState(Item);
          end;
        mpSeparator:
          NewItem(Parent, '-');
        mpList:
          begin
            TTyCommandItem(Parent).FListId := Entry.Id;
            FillList(TTyCommandItem(Parent));
          end;
      end;
  finally
    TyFPCodeMenuIcons.EndUpdate;
  end;
end;

procedure TTyCommandMenu.ShowState(AItem: TTyCommandItem);
var
  Command: TTyCenterItem;
begin
  FCommands.Refresh(AItem.CommandId);
  if not FCommands.TryFind(AItem.CommandId, Command) then
    Exit;
  AItem.Caption := Plain(Command.Title);
  AItem.Enabled := Command.Enabled and FCommands.IsBound(AItem.CommandId);
  AItem.Checked := Command.Checked;
  AItem.Hint := Command.Reason;
  AItem.ShortCut := ChordShortCut(FKeys.ChordOf(AItem.CommandId));
  AItem.ImageIndex := TyFPCodeMenuIcons.IndexOf(Command.Icon);
end;

procedure TTyCommandMenu.FillList(AParent: TTyCommandItem);
var
  Entry: TTyMenuListItem;
  Item: TTyCommandItem;
  Items: TTyMenuListItems;
begin
  Items := nil;
  if Assigned(FOnFill) then
    FOnFill(AParent.ListId, Items);
  AParent.Clear;
  for Entry in Items do
  begin
    Item := NewItem(AParent, Plain(Entry.Title));
    Item.FCommandId := Entry.Id;
    Item.FListId := AParent.ListId;
    Item.Hint := Entry.Hint;
    Item.Checked := Entry.Checked;
    Item.OnClick := @HandlePick;
  end;
  if Length(Items) = 0 then
    NewItem(AParent, MenuListEmpty).Enabled := False;
end;

procedure TTyCommandMenu.Refresh(AParent: TMenuItem);
var
  Index: Integer;
  Item: TTyCommandItem;
begin
  if Assigned(FOnState) then
    FOnState(Self);
  for Index := 0 to AParent.Count - 1 do
  begin
    if not (AParent[Index] is TTyCommandItem) then
      Continue;
    Item := TTyCommandItem(AParent[Index]);
    if Item.CommandId <> '' then
      ShowState(Item);
  end;
end;

procedure TTyCommandMenu.HandleOpen(Sender: TObject);
begin
  if TTyCommandItem(Sender).ListId <> '' then
    FillList(TTyCommandItem(Sender))
  else
    Refresh(TTyCommandItem(Sender));
end;

procedure TTyCommandMenu.HandleCommand(Sender: TObject);
begin
  FCommands.Run(TTyCommandItem(Sender).CommandId);
end;

procedure TTyCommandMenu.HandlePick(Sender: TObject);
begin
  if Assigned(FOnPick) then
    FOnPick(TTyCommandItem(Sender).ListId, TTyCommandItem(Sender).CommandId);
end;

end.
