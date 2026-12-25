unit tyfpcode.ui.valuetip;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, tyControls.Frame, tyControls.Panel,
  tyfpcode.ui.valuesframe;

type
  TTyValueTipFrame = class(TTyFrame)
    BackPanel: TTyPanel;
  private
    FAwaySince: QWord;
    FValues: TTyValuesFrame;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Begin_;
    function FitHeight: Boolean;
    function IsLeft(AIsOverWord: Boolean): Boolean;
    property Values: TTyValuesFrame read FValues;
  end;

const
  TipLeavesMs = QWord(600);

implementation

uses
  Math, tyControls.TreeView;

const
  TipEdge = 4;
  TipWidths = '150,170,125';
  FewestRows = 3;
  MostRows = 14;

{$R *.lfm}

constructor TTyValueTipFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FValues := TTyValuesFrame.Create(Self);
  FValues.Name := 'TipValues';
  FValues.Parent := BackPanel;
  FValues.Align := alClient;
  FValues.BorderSpacing.Around := TipEdge;
  FValues.Widths := TipWidths;
end;

function TTyValueTipFrame.FitHeight: Boolean;
var
  Node: PTyTreeNode;
  Rows, Wanted: Integer;
  Tree: TTyTreeView;
begin
  Tree := FValues.ValuesTree;
  Rows := 0;
  Node := Tree.GetFirstVisibleNoInit;
  while Assigned(Node) and (Rows < MostRows) do
  begin
    Tree.InitNode(Node);
    Inc(Rows);
    Node := Tree.GetNextVisibleNoInit(Node);
  end;
  Rows := Max(Rows, FewestRows);
  Wanted := Tree.Header.Height + Rows * Tree.DefaultNodeHeight +
    4 * TipEdge;
  Result := Height <> Wanted;
  if Result then
    Height := Wanted;
end;

procedure TTyValueTipFrame.Begin_;
begin
  FAwaySince := 0;
end;

function TTyValueTipFrame.IsLeft(AIsOverWord: Boolean): Boolean;
var
  Place: TPoint;
begin
  Result := False;
  Place := ScreenToClient(Mouse.CursorPos);
  if AIsOverWord or FValues.HasFocusInside or
    PtInRect(ClientRect, Place) then
  begin
    FAwaySince := 0;
    Exit;
  end;
  if FAwaySince = 0 then
    FAwaySince := GetTickCount64;
  Result := GetTickCount64 - FAwaySince >= TipLeavesMs;
end;

end.
