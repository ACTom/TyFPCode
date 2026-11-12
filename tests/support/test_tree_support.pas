unit test_tree_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.treesurface;

type
  TRecordingTreeSurface = class(TInterfacedObject, ITyTreeSurface)
  private
    FCount: Integer;
    FEmphasised: array of Boolean;
    FExpanded: array of Boolean;
    FIcons: array of string;
    FParents: array of TTyTreeNodeId;
    FSelected: TTyTreeNodeId;
    FTexts: array of string;
    FUpdateCount: Integer;
    FUpdateDepth: Integer;
    procedure CheckNode(ANode: TTyTreeNodeId);
  public
    constructor Create;
    procedure BeginUpdate;
    procedure Clear;
    function AddNode(AParent: TTyTreeNodeId; const AText, AIcon: string;
      AExpanded: Boolean): TTyTreeNodeId;
    procedure EndUpdate;
    function SelectedNode: TTyTreeNodeId;
    procedure EmphasiseNode(ANode: TTyTreeNodeId);
    function EmphasisedOf(ANode: TTyTreeNodeId): Boolean;
    function ParentOf(ANode: TTyTreeNodeId): TTyTreeNodeId;
    function TextOf(ANode: TTyTreeNodeId): string;
    function IconOf(ANode: TTyTreeNodeId): string;
    function ExpandedOf(ANode: TTyTreeNodeId): Boolean;
    function ChildrenOf(ANode: TTyTreeNodeId): TTyTreeNodeIds;
    function FindText(const AText: string): TTyTreeNodeId;
    procedure Select(ANode: TTyTreeNodeId);
    property Count: Integer read FCount;
    property UpdateCount: Integer read FUpdateCount;
    property UpdateDepth: Integer read FUpdateDepth;
  end;

function RenderedTexts(ARecorder: TRecordingTreeSurface): TStringArray;

implementation

constructor TRecordingTreeSurface.Create;
begin
  inherited Create;
  FSelected := TyNoTreeNode;
end;

procedure TRecordingTreeSurface.CheckNode(ANode: TTyTreeNodeId);
begin
  if (ANode < 0) or (ANode >= FCount) then
    raise Exception.CreateFmt('No tree node %d among %d.', [ANode, FCount]);
end;

procedure TRecordingTreeSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
  Inc(FUpdateCount);
end;

procedure TRecordingTreeSurface.Clear;
begin
  FCount := 0;
  FSelected := TyNoTreeNode;
end;

function TRecordingTreeSurface.AddNode(AParent: TTyTreeNodeId;
  const AText, AIcon: string; AExpanded: Boolean): TTyTreeNodeId;
begin
  if AParent <> TyNoTreeNode then
    CheckNode(AParent);
  if FCount = Length(FTexts) then
  begin
    SetLength(FTexts, FCount + 16);
    SetLength(FIcons, FCount + 16);
    SetLength(FParents, FCount + 16);
    SetLength(FExpanded, FCount + 16);
    SetLength(FEmphasised, FCount + 16);
  end;
  FTexts[FCount] := AText;
  FIcons[FCount] := AIcon;
  FParents[FCount] := AParent;
  FExpanded[FCount] := AExpanded;
  FEmphasised[FCount] := False;
  Result := FCount;
  Inc(FCount);
end;

procedure TRecordingTreeSurface.EndUpdate;
begin
  if FUpdateDepth = 0 then
    raise Exception.Create('EndUpdate without BeginUpdate.');
  Dec(FUpdateDepth);
end;

function TRecordingTreeSurface.SelectedNode: TTyTreeNodeId;
begin
  Result := FSelected;
end;

procedure TRecordingTreeSurface.EmphasiseNode(ANode: TTyTreeNodeId);
begin
  CheckNode(ANode);
  FEmphasised[ANode] := True;
end;

function TRecordingTreeSurface.EmphasisedOf(ANode: TTyTreeNodeId): Boolean;
begin
  CheckNode(ANode);
  Result := FEmphasised[ANode];
end;

function TRecordingTreeSurface.ParentOf(ANode: TTyTreeNodeId): TTyTreeNodeId;
begin
  CheckNode(ANode);
  Result := FParents[ANode];
end;

function TRecordingTreeSurface.TextOf(ANode: TTyTreeNodeId): string;
begin
  CheckNode(ANode);
  Result := FTexts[ANode];
end;

function TRecordingTreeSurface.IconOf(ANode: TTyTreeNodeId): string;
begin
  CheckNode(ANode);
  Result := FIcons[ANode];
end;

function TRecordingTreeSurface.ExpandedOf(ANode: TTyTreeNodeId): Boolean;
begin
  CheckNode(ANode);
  Result := FExpanded[ANode];
end;

function TRecordingTreeSurface.ChildrenOf(ANode: TTyTreeNodeId): TTyTreeNodeIds;
var
  Index, Found: Integer;
begin
  Result := nil;
  Found := 0;
  for Index := 0 to FCount - 1 do
    if FParents[Index] = ANode then
    begin
      SetLength(Result, Found + 1);
      Result[Found] := Index;
      Inc(Found);
    end;
end;

function TRecordingTreeSurface.FindText(const AText: string): TTyTreeNodeId;
var
  Index: Integer;
begin
  for Index := 0 to FCount - 1 do
    if FTexts[Index] = AText then
      Exit(Index);
  Result := TyNoTreeNode;
end;

procedure TRecordingTreeSurface.Select(ANode: TTyTreeNodeId);
begin
  if ANode <> TyNoTreeNode then
    CheckNode(ANode);
  FSelected := ANode;
end;

function RenderedTexts(ARecorder: TRecordingTreeSurface): TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, ARecorder.Count);
  for Index := 0 to ARecorder.Count - 1 do
    Result[Index] := ARecorder.TextOf(Index);
end;

end.
