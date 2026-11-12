unit tyfpcode.core.treesurface;

{$mode objfpc}{$H+}

interface

type
  TTyTreeNodeId = Integer;
  TTyTreeNodeIds = array of TTyTreeNodeId;

  ITyTreeSurface = interface
    ['{6C1B0F6E-4C7A-4E0F-9C1D-2A6E9B3F7D21}']
    procedure BeginUpdate;
    procedure Clear;
    function AddNode(AParent: TTyTreeNodeId; const AText, AIcon: string;
      AExpanded: Boolean): TTyTreeNodeId;
    procedure EndUpdate;
    function SelectedNode: TTyTreeNodeId;
    procedure EmphasiseNode(ANode: TTyTreeNodeId);
  end;

const
  TyNoTreeNode = -1;

implementation

end.
