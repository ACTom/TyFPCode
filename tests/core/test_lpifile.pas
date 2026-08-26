unit test_lpifile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lazarus.lpifile;

type
  TLpiFileTests = class(TTestCase)
  published
    procedure LazarusDirectoryLinksIntoBothProjects;
  end;

implementation

procedure TLpiFileTests.LazarusDirectoryLinksIntoBothProjects;
begin
  AssertTrue('The src/lazarus unit must link into the test project',
    LpiFileUnitLinked);
end;

initialization
  RegisterTest(TLpiFileTests);

end.
