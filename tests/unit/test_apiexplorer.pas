unit test_apiexplorer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.lang.protocol, tyfpcode.doc.sources,
  tyfpcode.doc.explorer;

type
  TApiExplorerTests = class(TTestCase)
  private
    function NewExplorer: TTyApiExplorer;
    function RefsOutline: TTyLangItems;
    function MovedRefsOutline: TTyLangItems;
    function OtherOutline: TTyLangItems;
    function MixedOutline: TTyLangItems;
    function TwinOutline: TTyLangItems;
    function FirstSharedOutline: TTyLangItems;
    function SecondSharedOutline: TTyLangItems;
    function DefinitionAt(const APath: string; ALine,
      AColumn: Integer): TTyLangResponse;
    function WorkspaceSource: TTyDocSource;
    function ExplorerSourcePath: string;
    function HasQualified(const ANodes: TTyApiNodes;
      const AQualified: string): Boolean;
    function CommandByName(const ACommands: TTyApiCommands;
      const AName: string): TTyApiCommand;
  published
    procedure WorkspacePackageProjectsToMemberDepth;
    procedure MemberCarriesSignatureVisibilityInheritanceAndLinks;
    procedure DocumentedMemberCarriesDocLinkDocumentationAndExample;
    procedure DefinitionTargetsJoinTheGraphWithoutAParser;
    procedure SearchFindsAcrossUnits;
    procedure SearchRanksExactBeforeSubstringAndPrefersActiveContext;
    procedure SearchPrefersRecencyAmongEquals;
    procedure DisabledCommandsStayVisibleWithTheirReason;
    procedure TwinNavigationByPositionLandsOnTheRightTwin;
    procedure AmbiguousQualifiedNavigationRefusesInsteadOfDefaulting;
    procedure SameNamedUnitsAcrossPackagesStayDistinct;
    procedure DetailLessMemberCarriesEmptyVisibility;
    procedure ExplorerBuildsNoSecondParserOrTypeIndex;
    procedure RefreshUnitOutlineReplacesMovedMembersWithoutDuplicating;
    procedure TheRevisionMovesOnlyWhenTheGraphIsWritten;
    procedure RefreshUnitOutlineKeepsTheUnitNode;
    procedure RefreshUnitOutlineKeepsOtherUnits;
    procedure RefreshUnitOutlineKeepsSameNamedUnitInOtherPackage;
  end;

implementation

uses
  test_support;

const
  DeclPath = 'D:\work\refs\refs_target.pas';
  OtherPath = 'D:\work\other\other_unit.pas';
  PackageId = 'pkg-refs';
  PackageVersion = '1.0.0';
  PackageRoot = 'D:\work\refs';
  OtherPackageId = 'pkg-other';
  OtherPackageVersion = '2.0.0';
  OtherPackageRoot = 'D:\work\other';
  FirstSharedPath = 'D:\work\refs\shared_unit.pas';
  SecondSharedPath = 'D:\work\other\shared_unit.pas';

function TApiExplorerTests.NewExplorer: TTyApiExplorer;
begin
  Result := TTyApiExplorer.Create;
  Result.AddPackage(PackageId, PackageVersion, PackageRoot);
  Result.AddPackage(OtherPackageId, OtherPackageVersion,
    OtherPackageRoot);
end;

function TApiExplorerTests.RefsOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TRefsTarget', 'Type(TObject)', DeclPath, 4, 5, 0);
  Answer.AddItem('TRefsTarget.Wanted',
    'public procedure Wanted(AValue: Integer)', DeclPath, 10, 14, 1);
  Result := Answer.Items;
end;

function TApiExplorerTests.MovedRefsOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TRefsTarget', 'Type(TObject)', DeclPath, 14, 5, 0);
  Answer.AddItem('TRefsTarget.Wanted',
    'public procedure Wanted(AValue: Integer)', DeclPath, 20, 14, 1);
  Result := Answer.Items;
end;

function TApiExplorerTests.OtherOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TOtherScope', 'Type(TObject)', OtherPath, 3, 4, 0);
  Answer.AddItem('TOtherScope.Wanted',
    'public procedure Wanted(AValue: Integer)', OtherPath, 5, 8, 0);
  Result := Answer.Items;
end;

function TApiExplorerTests.MixedOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TRefsTarget', 'Type(TObject)', DeclPath, 4, 5, 0);
  Answer.AddItem('TRefsTarget.Wanted',
    'public procedure Wanted(AValue: Integer)', DeclPath, 10, 14, 1);
  Answer.AddItem('TRefsTarget.WantedExtra',
    'public procedure WantedExtra', DeclPath, 20, 14, 1);
  Answer.AddItem('TRefsTarget.UnwantedHelper',
    'public procedure UnwantedHelper', DeclPath, 30, 14, 1);
  Result := Answer.Items;
end;

function TApiExplorerTests.TwinOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TOver', 'Type(TObject)', DeclPath, 4, 5, 0);
  Answer.AddItem('TOver.Twin', 'public procedure Twin', DeclPath,
    10, 14, 1);
  Answer.AddItem('TOver.Twin', 'public procedure Twin', DeclPath,
    20, 14, 1);
  Result := Answer.Items;
end;

function TApiExplorerTests.FirstSharedOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TFirstScope', 'Type(TObject)', FirstSharedPath,
    4, 5, 0);
  Answer.AddItem('TFirstScope.Wanted',
    'public procedure Wanted', FirstSharedPath, 10, 14, 1);
  Result := Answer.Items;
end;

function TApiExplorerTests.SecondSharedOutline: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TSecondScope', 'Type(TObject)', SecondSharedPath,
    4, 5, 0);
  Answer.AddItem('TSecondScope.Wanted',
    'public procedure Wanted', SecondSharedPath, 10, 14, 1);
  Result := Answer.Items;
end;

function TApiExplorerTests.DefinitionAt(const APath: string; ALine,
  AColumn: Integer): TTyLangResponse;
begin
  Result := Default(TTyLangResponse);
  Result.Outcome := loOk;
  Result.AddItem(ExtractFileName(APath), '', APath, ALine, AColumn, 0);
end;

function TApiExplorerTests.WorkspaceSource: TTyDocSource;
begin
  Result := NewDocSource('src-workspace', 'D:\work\refs\docs',
    '1.0.0', dtWorkspace, dfFpdocXml);
end;

function TApiExplorerTests.ExplorerSourcePath: string;
begin
  Result := ExpandFileName(RepositoryRoot + 'src' + PathDelim + 'doc' + PathDelim +
    'tyfpcode.doc.explorer.pas');
end;

function TApiExplorerTests.HasQualified(const ANodes: TTyApiNodes;
  const AQualified: string): Boolean;
var
  Node: TTyApiNode;
begin
  for Node in ANodes do
    if SameText(Node.QualifiedName, AQualified) then
      Exit(True);
  Result := False;
end;

function TApiExplorerTests.CommandByName(const ACommands: TTyApiCommands;
  const AName: string): TTyApiCommand;
var
  Command: TTyApiCommand;
begin
  for Command in ACommands do
    if Command.Name = AName then
      Exit(Command);
  Result := Default(TTyApiCommand);
  Result.Name := '';
  Result.Enabled := False;
  Result.DisabledReason := 'missing command ' + AName;
end;

procedure TApiExplorerTests.WorkspacePackageProjectsToMemberDepth;
var
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    AssertTrue('the workspace package projects',
      Explorer.FindNode(PackageId, Node));
    AssertTrue('the package node names its kind',
      Node.Kind = akPackage);
    AssertTrue('the unit projects',
      Explorer.FindNode('refs_target', Node));
    AssertTrue('the unit node names its kind', Node.Kind = akUnit);
    AssertTrue('the type projects',
      Explorer.FindNode('TRefsTarget', Node));
    AssertTrue('the type node names its kind', Node.Kind = akType);
    AssertTrue('the member projects to full depth',
      Explorer.FindNode('TRefsTarget.Wanted', Node));
    AssertTrue('the member node names its kind',
      Node.Kind = akMember);
    AssertEquals('the member keeps its unit', 'refs_target',
      Node.UnitName);
    AssertEquals('the member keeps its package', PackageId,
      Node.PackageId);
    AssertTrue('the graph holds every level',
      Explorer.NodeCount >= 4);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.MemberCarriesSignatureVisibilityInheritanceAndLinks;
var
  Explorer: TTyApiExplorer;
  MemberNode, TypeNode: TTyApiNode;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    AssertTrue('the member projects',
      Explorer.FindNode('TRefsTarget.Wanted', MemberNode));
    AssertTrue('the signature names the member',
      Pos('Wanted', MemberNode.Signature) > 0);
    AssertTrue('the signature carries its parameters',
      Pos('AValue', MemberNode.Signature) > 0);
    AssertEquals('the visibility travels with the member', 'public',
      MemberNode.Visibility);
    AssertEquals('the declaration path is kept', DeclPath,
      MemberNode.DeclarationPath);
    AssertEquals('the declaration line is kept', 10,
      MemberNode.DeclarationLine);
    AssertEquals('the declaration column is kept', 14,
      MemberNode.DeclarationColumn);
    AssertTrue('the source link is kept',
      MemberNode.SourcePath <> '');
    AssertTrue('the type projects',
      Explorer.FindNode('TRefsTarget', TypeNode));
    AssertEquals('the inheritance travels with the type', 'TObject',
      TypeNode.BaseType);
    AssertTrue('the type carries a visibility', TypeNode.Visibility <> '');
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.DocumentedMemberCarriesDocLinkDocumentationAndExample;
var
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.RegisterDocumentation(WorkspaceSource,
      'TRefsTarget.Wanted', 'Does the wanted thing.', 'Wanted(42);');
    AssertTrue('the documented member projects',
      Explorer.FindNode('TRefsTarget.Wanted', Node));
    AssertTrue('the member keeps its signature',
      Pos('Wanted', Node.Signature) > 0);
    AssertTrue('the member carries a doc link',
      Pos('doc:', Node.DocLink) > 0);
    AssertTrue('the doc link names its source',
      Pos('src-workspace', Node.DocLink) > 0);
    AssertTrue('the doc link names the symbol',
      Pos('TRefsTarget.Wanted', Node.DocLink) > 0);
    AssertTrue('the member is marked documented',
      Node.HasDocumentation);
    AssertTrue('the documentation travels with the member',
      Pos('Does the wanted thing', Node.Documentation) > 0);
    AssertTrue('the member is marked with an example',
      Node.HasExample);
    AssertTrue('the example travels with the member',
      Pos('Wanted(42)', Node.Example) > 0);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.DefinitionTargetsJoinTheGraphWithoutAParser;
var
  Definition: TTyLangResponse;
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
begin
  Explorer := NewExplorer;
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    Explorer.IngestDefinition('Wanted', Definition, RefsOutline);
    AssertTrue('a definition target joins the graph',
      Explorer.FindNode('TRefsTarget.Wanted', Node));
    AssertTrue('the joined node names its kind',
      Node.Kind = akMember);
    AssertEquals('the joined node keeps its declaration path', DeclPath,
      Node.DeclarationPath);
    AssertEquals('the joined node keeps its unit', 'refs_target',
      Node.UnitName);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.SearchFindsAcrossUnits;
var
  Explorer: TTyApiExplorer;
  Results: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.AddUnitOutline(OtherPackageId, 'other_unit',
      OtherPath, OtherOutline);
    Results := Explorer.Search('Wanted');
    AssertTrue('search finds the first unit member',
      HasQualified(Results, 'TRefsTarget.Wanted'));
    AssertTrue('search finds the second unit member',
      HasQualified(Results, 'TOtherScope.Wanted'));
    AssertEquals('both units answer the same query', 2, Length(Results));
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.SearchRanksExactBeforeSubstringAndPrefersActiveContext;
var
  Explorer: TTyApiExplorer;
  Results: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, MixedOutline);
    Results := Explorer.Search('Wanted');
    AssertEquals('an exact short name ranks first', 'TRefsTarget.Wanted',
      Results[0].QualifiedName);
    AssertEquals('a substring ranks last', 'TRefsTarget.UnwantedHelper',
      Results[High(Results)].QualifiedName);
    Results := Explorer.Search('member:Wanted');
    AssertTrue('a kind-typed query keeps members',
      HasQualified(Results, 'TRefsTarget.Wanted'));
    AssertFalse('a kind-typed member query hides the type',
      HasQualified(Results, 'TRefsTarget'));
    Results := Explorer.Search('type:TRefsTarget');
    AssertTrue('a kind-typed type query finds the type',
      HasQualified(Results, 'TRefsTarget'));
  finally
    Explorer.Free;
  end;
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.AddUnitOutline(OtherPackageId, 'other_unit',
      OtherPath, OtherOutline);
    Explorer.SetActiveContext('other_unit', 'TOtherScope.Wanted');
    Results := Explorer.Search('Wanted');
    AssertEquals('the active context ranks first', 'TOtherScope.Wanted',
      Results[0].QualifiedName);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.SearchPrefersRecencyAmongEquals;
var
  Explorer: TTyApiExplorer;
  Results: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.AddUnitOutline(OtherPackageId, 'other_unit',
      OtherPath, OtherOutline);
    Explorer.NoteVisit('TOtherScope.Wanted');
    Results := Explorer.Search('Wanted');
    AssertEquals('the recent visit ranks first', 'TOtherScope.Wanted',
      Results[0].QualifiedName);
    Explorer.NoteVisit('TRefsTarget.Wanted');
    Results := Explorer.Search('Wanted');
    AssertEquals('the newer visit overtakes', 'TRefsTarget.Wanted',
      Results[0].QualifiedName);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.DisabledCommandsStayVisibleWithTheirReason;
var
  Commands: TTyApiCommands;
  Explorer: TTyApiExplorer;
  Error: string;
  Command: TTyApiCommand;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    AssertTrue('an undocumented member still offers commands',
      Explorer.CommandsFor('TRefsTarget.Wanted', Commands, Error));
    AssertEquals('every navigation command stays listed', 4,
      Length(Commands));
    Command := CommandByName(Commands, 'Go to Declaration');
    AssertTrue('a declared member navigates', Command.Enabled);
    Command := CommandByName(Commands, 'Show Documentation');
    AssertFalse('missing documentation disables without hiding',
      Command.Enabled);
    AssertTrue('the disabled documentation names its reason',
      Pos('There is no documentation for "TRefsTarget.Wanted".',
        Command.DisabledReason) > 0);
    Command := CommandByName(Commands, 'Show Example');
    AssertFalse('a missing example disables without hiding',
      Command.Enabled);
    AssertTrue('the disabled example names its reason',
      Pos('There is no example for "TRefsTarget.Wanted".',
        Command.DisabledReason) > 0);
    AssertTrue('a package still offers commands',
      Explorer.CommandsFor(PackageId, Commands, Error));
    AssertEquals('a package lists every command too', 4,
      Length(Commands));
    Command := CommandByName(Commands, 'Go to Declaration');
    AssertFalse('a package has nowhere to navigate', Command.Enabled);
    AssertTrue('the package reason names the missing declaration',
      Pos('There is no declaration for', Command.DisabledReason) > 0);
    AssertFalse('an unknown symbol offers no commands',
      Explorer.CommandsFor('Unknown.Thing', Commands, Error));
    AssertTrue('the unknown refusal names the symbol',
      Pos('Unknown.Thing', Error) > 0);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.TwinNavigationByPositionLandsOnTheRightTwin;
var
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
  Twins: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, TwinOutline);
    Twins := Explorer.FindNodes('TOver.Twin');
    AssertEquals('overloaded twins stay distinct', 2, Length(Twins));
    AssertTrue('the first twin lands by position',
      Explorer.FindNodeAt('TOver.Twin', DeclPath, 10, 14, Node));
    AssertEquals('the first twin keeps its line', 10,
      Node.DeclarationLine);
    AssertTrue('the second twin lands by position',
      Explorer.FindNodeAt('TOver.Twin', DeclPath, 20, 14, Node));
    AssertEquals('the second twin keeps its line', 20,
      Node.DeclarationLine);
    AssertFalse('a missing position navigates nowhere',
      Explorer.FindNodeAt('TOver.Twin', DeclPath, 99, 1, Node));
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.AmbiguousQualifiedNavigationRefusesInsteadOfDefaulting;
var
  Commands: TTyApiCommands;
  Error: string;
  Explorer: TTyApiExplorer;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, TwinOutline);
    AssertFalse('an ambiguous qualified name never defaults',
      Explorer.CommandsFor('TOver.Twin', Commands, Error));
    AssertEquals('an ambiguous name lists no silent commands', 0,
      Length(Commands));
    AssertTrue('the refusal explains the choice',
      Pos('needs a qualified choice', Error) > 0);
    AssertTrue('the refusal names the first declaration',
      Pos('10', Error) > 0);
    AssertTrue('the refusal names the second declaration',
      Pos('20', Error) > 0);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.SameNamedUnitsAcrossPackagesStayDistinct;
var
  Explorer: TTyApiExplorer;
  Index: Integer;
  Node: TTyApiNode;
  Units: TTyApiNodes;
  FirstFound, SecondFound: Boolean;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'shared_unit',
      FirstSharedPath, FirstSharedOutline);
    Explorer.AddUnitOutline(OtherPackageId, 'shared_unit',
      SecondSharedPath, SecondSharedOutline);
    Units := Explorer.FindNodes('shared_unit');
    AssertEquals('same-named units stay distinct', 2, Length(Units));
    FirstFound := False;
    SecondFound := False;
    for Index := 0 to High(Units) do
    begin
      AssertTrue('every shared unit names its kind',
        Units[Index].Kind = akUnit);
      if (Units[Index].PackageId = PackageId) and
        SameFileName(Units[Index].DeclarationPath, FirstSharedPath) then
        FirstFound := True;
      if (Units[Index].PackageId = OtherPackageId) and
        SameFileName(Units[Index].DeclarationPath, SecondSharedPath) then
        SecondFound := True;
    end;
    AssertTrue('the first package keeps its unit', FirstFound);
    AssertTrue('the second package keeps its unit', SecondFound);
    AssertTrue('the first member keeps its package',
      Explorer.FindNode('TFirstScope.Wanted', Node));
    AssertEquals('the first member package is kept', PackageId,
      Node.PackageId);
    AssertTrue('the second member keeps its package',
      Explorer.FindNode('TSecondScope.Wanted', Node));
    AssertEquals('the second member package is kept', OtherPackageId,
      Node.PackageId);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.DetailLessMemberCarriesEmptyVisibility;
var
  Definition: TTyLangResponse;
  EmptyOutline: TTyLangItems;
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
begin
  Explorer := NewExplorer;
  try
    Definition := DefinitionAt('D:\work\refs\lonely.pas', 7, 3);
    EmptyOutline := nil;
    Explorer.IngestDefinition('LonelyProc', Definition, EmptyOutline);
    AssertTrue('a detail-less member still projects',
      Explorer.FindNode('LonelyProc', Node));
    AssertEquals('unknown visibility stays empty, never public', '',
      Node.Visibility);
    AssertEquals('the signature degrades to the qualified name',
      'LonelyProc', Node.Signature);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.ExplorerBuildsNoSecondParserOrTypeIndex;
var
  Lowered: string;
  Lines: TStringList;
  SourcePath: string;
begin
  SourcePath := ExplorerSourcePath;
  AssertTrue('the explorer source exists at ' + SourcePath,
    FileExists(SourcePath));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(SourcePath);
    Lowered := LowerCase(Lines.Text);
    AssertEquals('the explorer names no CodeTools unit', 0,
      Pos('codetool', Lowered));
    AssertEquals('the explorer names no Pascal parser unit', 0,
      Pos('pasparser', Lowered));
    AssertEquals('the explorer names no FCL parser unit', 0,
      Pos('pparser', Lowered));
    AssertEquals('the explorer names no syntax tree unit', 0,
      Pos('pastree', Lowered));
    AssertTrue('the explorer aggregates outline answers',
      Pos('ttylangitems', Lowered) > 0);
    AssertTrue('the explorer aggregates definition answers',
      Pos('ttylangresponse', Lowered) > 0);
    AssertTrue('the explorer consumes doc sources',
      Pos('ttydocsource', Lowered) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TApiExplorerTests.TheRevisionMovesOnlyWhenTheGraphIsWritten;
var
  Count: Integer;
  Explorer: TTyApiExplorer;
  Before: Int64;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Before := Explorer.Revision;
    Count := Explorer.NodeCount;
    Explorer.Search('Wanted');
    Explorer.NoteVisit('TRefsTarget.Wanted');
    AssertEquals('a search leaves the revision alone', Before,
      Explorer.Revision);
    Explorer.RefreshUnitOutline(PackageId, 'refs_target',
      DeclPath, MovedRefsOutline);
    AssertEquals('the moved outline has as many nodes', Count,
      Explorer.NodeCount);
    AssertTrue('and still moves the revision', Explorer.Revision > Before);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.RefreshUnitOutlineReplacesMovedMembersWithoutDuplicating;
var
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
  Results: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.RefreshUnitOutline(PackageId, 'refs_target',
      DeclPath, MovedRefsOutline);
    Results := Explorer.Search('Wanted');
    AssertEquals('a moved member answers once', 1, Length(Results));
    AssertTrue('the moved member is found',
      Explorer.FindNode('TRefsTarget.Wanted', Node));
    AssertEquals('the moved member carries the new line', 20,
      Node.DeclarationLine);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.RefreshUnitOutlineKeepsTheUnitNode;
var
  Explorer: TTyApiExplorer;
  Node: TTyApiNode;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.RefreshUnitOutline(PackageId, 'refs_target',
      DeclPath, MovedRefsOutline);
    AssertTrue('the unit container survives a refresh',
      Explorer.FindNode('refs_target', Node));
    AssertTrue('the survivor is the unit node', Node.Kind = akUnit);
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.RefreshUnitOutlineKeepsOtherUnits;
var
  Explorer: TTyApiExplorer;
  Results: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'refs_target',
      DeclPath, RefsOutline);
    Explorer.AddUnitOutline(PackageId, 'other_unit',
      OtherPath, OtherOutline);
    Explorer.RefreshUnitOutline(PackageId, 'refs_target',
      DeclPath, MovedRefsOutline);
    Results := Explorer.Search('Wanted');
    AssertTrue('the other unit member survives the refresh',
      HasQualified(Results, 'TOtherScope.Wanted'));
    AssertTrue('the refreshed member survives beside it',
      HasQualified(Results, 'TRefsTarget.Wanted'));
  finally
    Explorer.Free;
  end;
end;

procedure TApiExplorerTests.RefreshUnitOutlineKeepsSameNamedUnitInOtherPackage;
var
  Explorer: TTyApiExplorer;
  Results: TTyApiNodes;
begin
  Explorer := NewExplorer;
  try
    Explorer.AddUnitOutline(PackageId, 'shared_unit',
      FirstSharedPath, FirstSharedOutline);
    Explorer.AddUnitOutline(OtherPackageId, 'shared_unit',
      SecondSharedPath, SecondSharedOutline);
    Explorer.RefreshUnitOutline(PackageId, 'shared_unit',
      FirstSharedPath, FirstSharedOutline);
    Results := Explorer.Search('Wanted');
    AssertTrue('the same-named unit in the other package survives',
      HasQualified(Results, 'TSecondScope.Wanted'));
    AssertTrue('the refreshed unit survives beside it',
      HasQualified(Results, 'TFirstScope.Wanted'));
  finally
    Explorer.Free;
  end;
end;

initialization
  RegisterTest(TApiExplorerTests);

end.
