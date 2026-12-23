unit tyfpcode.ui.changeclass;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.TyLabel,
  tyControls.Button, tyControls.GlyphButtons, tyControls.TreeView,
  tyControls.TreeSelect, tyfpcode.app.designer;

type
  TTyChangeClassFrame = class(TTyFrame)
    WhatLabel: TTyLabel;
    ClassPick: TTyTreeSelect;
    ChangeButton: TTyButton;
    CloseButton: TTySpeedButton;
    procedure ChangeButtonClick(Sender: TObject);
    procedure ClassPickChange(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
  private
    FDesigner: TTyDesigner;
    FName: string;
    FOnClose: TNotifyEvent;
    function ChosenClass: string;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(ADesigner: TTyDesigner);
    procedure Unbind;
    procedure Offer;
    procedure ShowParts(AParts: TTyDesignerParts);
    function Pick(const AClassText: string): Boolean;
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
  end;

resourcestring
  ChangeClassOf = 'Change %s to';

implementation

{$R *.lfm}

uses
  tyControls.Icons.Lucide, tyfpcode.design.details;

constructor TTyChangeClassFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CloseButton.IconFont := TyLucideFont;
  ClassPick.Tree.Options := ClassPick.Tree.Options + [toIncrementalSearch];
end;

procedure TTyChangeClassFrame.Bind(ADesigner: TTyDesigner);
begin
  FDesigner := ADesigner;
end;

procedure TTyChangeClassFrame.Unbind;
begin
  FDesigner := nil;
  FName := '';
end;

procedure TTyChangeClassFrame.Offer;
var
  Item: TTyDesignComponent;
  Page: string;
  PageNode: TTyTreeNodeItem;
  Pages: TStringList;
  Place: Integer;
begin
  FName := FDesigner.Primary;
  WhatLabel.Caption := Format(ChangeClassOf, [FName]);
  Pages := TStringList.Create;
  ClassPick.Items.BeginUpdate;
  try
    ClassPick.Items.Clear;
    for Item in FDesigner.ClassesToChangeTo do
    begin
      Page := Item.Page;
      Place := Pages.IndexOf(Page);
      if Place < 0 then
      begin
        PageNode := ClassPick.Items.AddChild(nil, Page);
        Place := Pages.AddObject(Page, PageNode);
      end;
      ClassPick.Items.AddChild(TTyTreeNodeItem(Pages.Objects[Place]),
        Item.ClassText);
    end;
  finally
    ClassPick.Items.EndUpdate;
    Pages.Free;
  end;
  ClassPick.SelectedNode := nil;
  ChangeButton.Enabled := False;
end;

function TTyChangeClassFrame.ChosenClass: string;
var
  Item: TTyTreeNodeItem;
begin
  Result := '';
  if not Assigned(ClassPick.SelectedNode) then
    Exit;
  Item := ClassPick.Tree.NodeItem[ClassPick.SelectedNode];
  if Assigned(Item) and (Item.Level > 0) then
    Result := Item.Text;
end;

function TTyChangeClassFrame.Pick(const AClassText: string): Boolean;
var
  Node: PTyTreeNode;
begin
  Node := ClassPick.Tree.GetFirst;
  while Assigned(Node) do
  begin
    if (ClassPick.Tree.NodeItem[Node].Level > 0) and
      SameText(ClassPick.Tree.NodeItem[Node].Text, AClassText) then
    begin
      ClassPick.SelectedNode := Node;
      Exit(True);
    end;
    Node := ClassPick.Tree.GetNext(Node);
  end;
  Result := False;
end;

procedure TTyChangeClassFrame.ClassPickChange(Sender: TObject);
begin
  ChangeButton.Enabled := ChosenClass <> '';
end;

procedure TTyChangeClassFrame.ChangeButtonClick(Sender: TObject);
begin
  if Assigned(FDesigner) and (ChosenClass <> '') then
    FDesigner.ChangeClass(FName, ChosenClass);
  CloseButtonClick(Self);
end;

procedure TTyChangeClassFrame.CloseButtonClick(Sender: TObject);
begin
  if Assigned(FOnClose) then
    FOnClose(Self);
end;

procedure TTyChangeClassFrame.ShowParts(AParts: TTyDesignerParts);
begin
  if Visible and (AParts * [tdpSelection, tdpState] <> []) and
    not SameText(FDesigner.Primary, FName) then
    CloseButtonClick(Self);
end;

end.
