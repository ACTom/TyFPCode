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
    AssertNotNull(AProjectFile + ' must declare ' + AName, Node);
    Result := TDOMElement(Node).GetAttribute('Value');
    if Result = '' then
      Result := '0';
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
begin
  Expected := ProjectVersion(RepositoryRoot + 'app' + PathDelim +
    'tyfpcode.lpi');
  AssertEquals('the test project follows the application', Expected,
    ProjectVersion(TestsDirectory + 'tyfpcode.tests.lpi'));
  if FindFirst(RepositoryRoot + 'worker' + PathDelim + '*.lpi', faAnyFile,
    Search) = 0 then
    try
      repeat
        AssertEquals(Search.Name + ' follows the application', Expected,
          ProjectVersion(RepositoryRoot + 'worker' + PathDelim + Search.Name));
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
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
