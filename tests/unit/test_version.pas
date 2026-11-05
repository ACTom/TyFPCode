unit test_version;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  TVersionTests = class(TTestCase)
  private
    function ProjectVersion(const AProjectFile: string): string;
  published
    procedure TheBinaryReportsTheVersionItsProjectFileDeclares;
    procedure EveryProjectFileDeclaresTheSameVersion;
    procedure TheFullVersionNamesItsRevisionAndDependencies;
  end;

implementation

uses
  Laz2_DOM, Laz2_XMLRead, tyfpcode.core.version, test_support;

function TVersionTests.ProjectVersion(const AProjectFile: string): string;
var
  Document: TXMLDocument;
  Info: TDOMNode;

  function Field(const AName: string): string;
  var
    Node: TDOMNode;
  begin
    Node := Info.FindNode(AName);
    Result := '0';
    if Assigned(Node) then
      Result := TDOMElement(Node).GetAttribute('Value');
  end;

begin
  ReadXMLFile(Document, AProjectFile);
  try
    Info := Document.DocumentElement.FindNode('ProjectOptions').FindNode(
      'VersionInfo');
    AssertNotNull(AProjectFile + ' must declare version information', Info);
    Result := Field('MajorVersionNr') + '.' + Field('MinorVersionNr') + '.' +
      Field('RevisionNr') + '.' + Field('BuildNr');
  finally
    Document.Free;
  end;
end;

procedure TVersionTests.TheBinaryReportsTheVersionItsProjectFileDeclares;
begin
  AssertEquals('the running binary reads its version from its own resource',
    ProjectVersion(TestsDirectory + 'tyfpcode.tests.lpi'), TyFPCodeVersion);
end;

procedure TVersionTests.EveryProjectFileDeclaresTheSameVersion;
var
  Expected: string;
  Search: TSearchRec;
  Checked: Integer;
begin
  Checked := 0;
  Expected := ProjectVersion(RepositoryRoot + 'ide' + PathDelim +
    'tyfpcode.lpi');
  AssertEquals('the test project follows the application', Expected,
    ProjectVersion(TestsDirectory + 'tyfpcode.tests.lpi'));
  if FindFirst(RepositoryRoot + 'worker' + PathDelim + '*', faDirectory,
    Search) = 0 then
    try
      repeat
        if (Search.Name <> '.') and (Search.Name <> '..') then
        begin
          Inc(Checked);
          AssertEquals(Search.Name + ' follows the application', Expected,
            ProjectVersion(RepositoryRoot + 'worker' + PathDelim + Search.Name +
            PathDelim + 'tyfpcode.' + Search.Name + '.lpi'));
        end;
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
  AssertEquals('all eight workers were checked', 8, Checked);
end;

procedure TVersionTests.TheFullVersionNamesItsRevisionAndDependencies;
var
  Full: string;
begin
  Full := TyFPCodeFullVersion;
  AssertEquals('the version leads', 1, Pos(TyFPCodeVersion + ' (git ', Full));
  AssertTrue('the dependency fingerprint is named: ' + Full,
    Pos('; dependencies ', Full) > 0);
end;

initialization
  RegisterTest(TVersionTests);
end.
