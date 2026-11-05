unit test_designstructure;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.structure;

type
  TDesignerStructureTests = class(TTestCase)
  published
    procedure TreeBuildsParentChild;
    procedure SearchFindsAcrossNameClassCaption;
    procedure SearchEmptyReturnsAll;
    procedure RebindDropsDeadNodesAndReparentsOrphans;
    procedure DuplicateNameKeepsFirst;
  end;

implementation

const
  StructureTreePayload =
    '{"design":3,"frame":5,"revision":3,' +
    '"root":{"class":"TTyForm","name":"M19Form","width":480,' +
    '"height":320},"children":[' +
    '{"class":"TATButton","name":"M19Button","caption":"Run",' +
    '"left":24,"top":24,"width":160,"height":40,"parent":"M19Form"},' +
    '{"class":"TATButton","name":"M19Button2","caption":"Stop",' +
    '"left":24,"top":80,"width":160,"height":40}]}';
  StructureSearchPayload =
    '{"design":3,"frame":5,"revision":3,' +
    '"root":{"class":"TTyForm","name":"M19Form","width":480,' +
    '"height":320},"children":[' +
    '{"class":"TATButton","name":"M19Button","caption":"Run Tests",' +
    '"left":24,"top":24,"width":160,"height":40},' +
    '{"class":"TATChart","name":"Chart1","caption":"Coverage",' +
    '"left":200,"top":24,"width":200,"height":150}]}';
  StructureRebindPayload =
    '{"design":3,"frame":5,"revision":3,' +
    '"root":{"class":"TTyForm","name":"M19Form","width":480,' +
    '"height":320},"children":[' +
    '{"class":"TPanel","name":"Panel1","caption":"",' +
    '"left":8,"top":8,"width":300,"height":200,"parent":"M19Form"},' +
    '{"class":"TATButton","name":"M19Button","caption":"Run",' +
    '"left":24,"top":24,"width":160,"height":40,"parent":"Panel1"}]}';
  StructureDuplicatePayload =
    '{"design":3,"frame":5,"revision":3,' +
    '"root":{"class":"TTyForm","name":"M19Form","width":480,' +
    '"height":320},"children":[' +
    '{"class":"TATButton","name":"M19Button","caption":"First",' +
    '"left":24,"top":24,"width":160,"height":40},' +
    '{"class":"TATChart","name":"M19Button","caption":"Second",' +
    '"left":24,"top":80,"width":200,"height":150}]}';

procedure TDesignerStructureTests.TreeBuildsParentChild;
var
  Structure: TTyDesignerStructure;
  Children: TStringList;
  Node: TTyDesignerStructureNode;
begin
  Structure := TTyDesignerStructure.Create;
  try
    Structure.BuildFromScene('M19Form', 'TTyForm',
      StructureTreePayload);
    AssertEquals('the root plus two children load', 3, Structure.Count);
    AssertEquals('the root name survives', 'M19Form', Structure.RootName);
    AssertTrue('the explicit child is found',
      Structure.FindByName('M19Button', Node));
    AssertEquals('the explicit child keeps its parent', 'M19Form',
      Node.ParentName);
    AssertTrue('the parentless child is found',
      Structure.FindByName('M19Button2', Node));
    AssertEquals('the parentless child defaults to the root', 'M19Form',
      Node.ParentName);
    Children := Structure.ChildrenOf('M19Form');
    try
      AssertEquals('both children hang under the root', 2, Children.Count);
      AssertTrue('the first child is listed',
        Children.IndexOf('M19Button') >= 0);
      AssertTrue('the second child is listed',
        Children.IndexOf('M19Button2') >= 0);
    finally
      Children.Free;
    end;
    Children := Structure.ChildrenOf('M19Button');
    try
      AssertEquals('a leaf has no children', 0, Children.Count);
    finally
      Children.Free;
    end;
  finally
    Structure.Free;
  end;
end;

procedure TDesignerStructureTests.SearchFindsAcrossNameClassCaption;
var
  Structure: TTyDesignerStructure;
  Found: TStringList;
begin
  Structure := TTyDesignerStructure.Create;
  try
    Structure.BuildFromScene('M19Form', 'TTyForm',
      StructureSearchPayload);
    Found := Structure.SearchByText('run');
    try
      AssertEquals('the caption match is the only hit', 1, Found.Count);
      AssertEquals('the caption hit names the button', 'M19Button',
        Found[0]);
    finally
      Found.Free;
    end;
    Found := Structure.SearchByText('tatchart');
    try
      AssertEquals('the class match is the only hit', 1, Found.Count);
      AssertEquals('the class hit names the chart', 'Chart1', Found[0]);
    finally
      Found.Free;
    end;
    Found := Structure.SearchByText('CHART1');
    try
      AssertEquals('the name match survives casing', 1, Found.Count);
      AssertEquals('the name hit names the chart', 'Chart1', Found[0]);
    finally
      Found.Free;
    end;
  finally
    Structure.Free;
  end;
end;

procedure TDesignerStructureTests.SearchEmptyReturnsAll;
var
  Structure: TTyDesignerStructure;
  Found: TStringList;
begin
  Structure := TTyDesignerStructure.Create;
  try
    Structure.BuildFromScene('M19Form', 'TTyForm',
      StructureSearchPayload);
    Found := Structure.SearchByText('');
    try
      AssertEquals('an empty query returns every name', 3, Found.Count);
      AssertTrue('the root is listed', Found.IndexOf('M19Form') >= 0);
      AssertTrue('the button is listed',
        Found.IndexOf('M19Button') >= 0);
      AssertTrue('the chart is listed', Found.IndexOf('Chart1') >= 0);
    finally
      Found.Free;
    end;
  finally
    Structure.Free;
  end;
end;

procedure TDesignerStructureTests.RebindDropsDeadNodesAndReparentsOrphans;
var
  Structure: TTyDesignerStructure;
  Children: TStringList;
  Node: TTyDesignerStructureNode;
begin
  Structure := TTyDesignerStructure.Create;
  try
    Structure.BuildFromScene('M19Form', 'TTyForm',
      StructureRebindPayload);
    Structure.Rebind(['M19Form', 'M19Button']);
    AssertEquals('the deleted panel is gone', 2, Structure.Count);
    AssertFalse('the panel name no longer resolves',
      Structure.FindByName('Panel1', Node));
    AssertTrue('the orphaned button stays',
      Structure.FindByName('M19Button', Node));
    AssertEquals('the orphan rejoins the root', 'M19Form',
      Node.ParentName);
    Children := Structure.ChildrenOf('M19Form');
    try
      AssertEquals('the root adopts the orphan', 1, Children.Count);
      AssertEquals('the adopted child is the button', 'M19Button',
        Children[0]);
    finally
      Children.Free;
    end;
    Structure.Rebind(['M19Button']);
    AssertTrue('the root is never dropped',
      Structure.FindByName('M19Form', Node));
    AssertEquals('only the root plus the button stay', 2, Structure.Count);
  finally
    Structure.Free;
  end;
end;

procedure TDesignerStructureTests.DuplicateNameKeepsFirst;
var
  Structure: TTyDesignerStructure;
  Node: TTyDesignerStructureNode;
begin
  Structure := TTyDesignerStructure.Create;
  try
    Structure.BuildFromScene('M19Form', 'TTyForm',
      StructureDuplicatePayload);
    AssertEquals('the second namesake is ignored', 2, Structure.Count);
    AssertTrue('the shared name still resolves',
      Structure.FindByName('M19Button', Node));
    AssertEquals('the first class wins', 'TATButton', Node.ClassName);
    AssertEquals('the first caption wins', 'First', Node.CaptionText);
  finally
    Structure.Free;
  end;
end;

initialization
  RegisterTest(TDesignerStructureTests);

end.
