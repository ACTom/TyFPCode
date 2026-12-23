unit tyfpcode.ui.anchoreditor;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.GlyphButtons, tyControls.ToggleSwitch,
  tyControls.ComboBox, tyControls.Segmented, tyControls.SpinEdit,
  tyfpcode.design.scene, tyfpcode.app.designer;

type
  TTyAnchorEditorFrame = class(TTyFrame)
    HeadBar: TTyPanel;
    HeadLabel: TTyLabel;
    AroundLabel: TTyLabel;
    AroundSpin: TTySpinEdit;
    CloseButton: TTySpeedButton;
    LeftRow: TTyPanel;
    LeftSwitch: TTyToggleSwitch;
    LeftTarget: TTyComboBox;
    LeftSide: TTySegmented;
    LeftSpace: TTySpinEdit;
    TopRow: TTyPanel;
    TopSwitch: TTyToggleSwitch;
    TopTarget: TTyComboBox;
    TopSide: TTySegmented;
    TopSpace: TTySpinEdit;
    RightRow: TTyPanel;
    RightSwitch: TTyToggleSwitch;
    RightTarget: TTyComboBox;
    RightSide: TTySegmented;
    RightSpace: TTySpinEdit;
    BottomRow: TTyPanel;
    BottomSwitch: TTyToggleSwitch;
    BottomTarget: TTyComboBox;
    BottomSide: TTySegmented;
    BottomSpace: TTySpinEdit;
    procedure AroundSpinValueChange(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure SideChange(Sender: TObject);
    procedure SpaceValueChange(Sender: TObject);
    procedure SwitchChange(Sender: TObject);
    procedure TargetChange(Sender: TObject);
  private
    FDesigner: TTyDesigner;
    FOnClose: TNotifyEvent;
    FShowing: Boolean;
    FTargets: TStringArray;
    procedure Apply(AEdge: TTyAnchorEdge);
    procedure ShowAnchors;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(ADesigner: TTyDesigner);
    procedure Unbind;
    procedure ShowParts(AParts: TTyDesignerParts);
    function SwitchOf(AEdge: TTyAnchorEdge): TTyToggleSwitch;
    function TargetOf(AEdge: TTyAnchorEdge): TTyComboBox;
    function SideOf(AEdge: TTyAnchorEdge): TTySegmented;
    function SpaceOf(AEdge: TTyAnchorEdge): TTySpinEdit;
    property Targets: TStringArray read FTargets;
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
  end;

resourcestring
  AnchorEditorOf = 'Anchors of %s';
  AnchorEditorNobody = 'Anchors: select a control';
  AnchorEditorNoTarget = '(none)';

implementation

{$R *.lfm}

uses
  tyControls.Icons.Lucide, tyfpcode.design.details;

const
  SideOfPlace: array[0..2] of Integer = (0, 2, 1);
  PlaceOfSide: array[0..2] of Integer = (0, 2, 1);

constructor TTyAnchorEditorFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CloseButton.IconFont := TyLucideFont;
end;

procedure TTyAnchorEditorFrame.Bind(ADesigner: TTyDesigner);
begin
  FDesigner := ADesigner;
end;

procedure TTyAnchorEditorFrame.Unbind;
begin
  FDesigner := nil;
end;

function TTyAnchorEditorFrame.SwitchOf(AEdge: TTyAnchorEdge): TTyToggleSwitch;
begin
  case AEdge of
    tneLeft: Result := LeftSwitch;
    tneTop: Result := TopSwitch;
    tneRight: Result := RightSwitch;
  else
    Result := BottomSwitch;
  end;
end;

function TTyAnchorEditorFrame.TargetOf(AEdge: TTyAnchorEdge): TTyComboBox;
begin
  case AEdge of
    tneLeft: Result := LeftTarget;
    tneTop: Result := TopTarget;
    tneRight: Result := RightTarget;
  else
    Result := BottomTarget;
  end;
end;

function TTyAnchorEditorFrame.SideOf(AEdge: TTyAnchorEdge): TTySegmented;
begin
  case AEdge of
    tneLeft: Result := LeftSide;
    tneTop: Result := TopSide;
    tneRight: Result := RightSide;
  else
    Result := BottomSide;
  end;
end;

function TTyAnchorEditorFrame.SpaceOf(AEdge: TTyAnchorEdge): TTySpinEdit;
begin
  case AEdge of
    tneLeft: Result := LeftSpace;
    tneTop: Result := TopSpace;
    tneRight: Result := RightSpace;
  else
    Result := BottomSpace;
  end;
end;

procedure TTyAnchorEditorFrame.ShowParts(AParts: TTyDesignerParts);
begin
  if Visible and (AParts * [tdpScene, tdpSelection, tdpState] <> []) then
    ShowAnchors;
end;

procedure TTyAnchorEditorFrame.ShowAnchors;
var
  Edge: TTyAnchorEdge;
  Index: Integer;
  Item: TTyDesignSceneItem;
  Known: Boolean;
  Target: string;
begin
  if not Assigned(FDesigner) then
    Exit;
  FShowing := True;
  try
    Known := FDesigner.SelectedControl(Item);
    HeadLabel.Caption := AnchorEditorNobody;
    if Known then
      HeadLabel.Caption := Format(AnchorEditorOf,
        [JoinNames(FDesigner.Selection).Replace(',', ', ')]);
    FTargets := FDesigner.AnchorTargets;
    AroundSpin.Enabled := Known;
    AroundSpin.Value := Item.Around;
    for Edge in TTyAnchorEdge do
    begin
      TargetOf(Edge).Items.BeginUpdate;
      try
        TargetOf(Edge).Items.Clear;
        TargetOf(Edge).Items.Add(AnchorEditorNoTarget);
        for Target in FTargets do
          TargetOf(Edge).Items.Add(Target);
      finally
        TargetOf(Edge).Items.EndUpdate;
      end;
      Index := 0;
      if Known and (Item.Anchors[Edge].ToName <> '') then
        Index := TargetOf(Edge).Items.IndexOf(Item.Anchors[Edge].ToName);
      TargetOf(Edge).ItemIndex := Index;
      SwitchOf(Edge).Checked := Known and Item.Anchors[Edge].Held;
      SideOf(Edge).ItemIndex := PlaceOfSide[Item.Anchors[Edge].Side mod 3];
      SpaceOf(Edge).Value := Item.Anchors[Edge].Space;
      SwitchOf(Edge).Enabled := Known;
      TargetOf(Edge).Enabled := Known;
      SideOf(Edge).Enabled := Known and (Index > 0);
      SpaceOf(Edge).Enabled := Known;
    end;
  finally
    FShowing := False;
  end;
end;

procedure TTyAnchorEditorFrame.Apply(AEdge: TTyAnchorEdge);
var
  Anchor: TTyDesignAnchor;
begin
  if FShowing or not Assigned(FDesigner) then
    Exit;
  Anchor.Held := SwitchOf(AEdge).Checked;
  Anchor.ToName := '';
  if TargetOf(AEdge).ItemIndex > 0 then
    Anchor.ToName := FTargets[TargetOf(AEdge).ItemIndex - 1];
  Anchor.Side := 0;
  if SideOf(AEdge).ItemIndex >= 0 then
    Anchor.Side := SideOfPlace[SideOf(AEdge).ItemIndex];
  Anchor.Space := SpaceOf(AEdge).Value;
  FDesigner.Anchor(AEdge, Anchor);
end;

procedure TTyAnchorEditorFrame.SwitchChange(Sender: TObject);
begin
  Apply(TTyAnchorEdge(TComponent(Sender).Tag));
end;

procedure TTyAnchorEditorFrame.TargetChange(Sender: TObject);
var
  Edge: TTyAnchorEdge;
  Item: TTyDesignSceneItem;
  Nearest: Integer;
begin
  if FShowing or not Assigned(FDesigner) or
    not FDesigner.SelectedControl(Item) then
    Exit;
  Edge := TTyAnchorEdge(TComponent(Sender).Tag);
  if (TargetOf(Edge).ItemIndex > 0) and (Item.Anchors[Edge].ToName = '') then
  begin
    Nearest := 2 * Ord((Edge in [tneLeft, tneTop]) =
      (TargetOf(Edge).ItemIndex > 1));
    FShowing := True;
    try
      SideOf(Edge).ItemIndex := Nearest;
      SwitchOf(Edge).Checked := True;
    finally
      FShowing := False;
    end;
  end;
  Apply(Edge);
end;

procedure TTyAnchorEditorFrame.SideChange(Sender: TObject);
begin
  Apply(TTyAnchorEdge(TComponent(Sender).Tag));
end;

procedure TTyAnchorEditorFrame.SpaceValueChange(Sender: TObject);
begin
  Apply(TTyAnchorEdge(TComponent(Sender).Tag));
end;

procedure TTyAnchorEditorFrame.AroundSpinValueChange(Sender: TObject);
begin
  if not FShowing and Assigned(FDesigner) then
    FDesigner.SpaceAround(AroundSpin.Value);
end;

procedure TTyAnchorEditorFrame.CloseButtonClick(Sender: TObject);
begin
  if Assigned(FOnClose) then
    FOnClose(Self);
end;

end.
