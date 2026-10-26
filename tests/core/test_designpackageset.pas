unit test_designpackageset;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.design.packageset, tyfpcode.design.profile;

type
  TDesignerPackageSetTests = class(TTestCase)
  private
    FRoot: string;
    function FilePath(const AName: string): string;
    procedure WriteLpk(const APath, AName, AUnit: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure MissingLpkRefusesNamingThePath;
    procedure DesignTimeClassReachesCatalogFeedWhileRuntimeDoesNot;
    procedure RemovingUnknownNameRefuses;
    procedure PairsSortByName;
  end;

implementation

const
  PackageSetBaseKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

procedure TDesignerPackageSetTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode designpackageset ');
end;

procedure TDesignerPackageSetTests.TearDown;
var
  FailedPath: string;
begin
  AssertTrue('The package tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TDesignerPackageSetTests.FilePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

procedure TDesignerPackageSetTests.WriteLpk(const APath, AName,
  AUnit: string);
begin
  WriteTestFile(APath,
    '<?xml version="1.0" encoding="UTF-8"?>' + #13#10 +
    '<CONFIG>' + #13#10 +
    '  <Package Version="4">' + #13#10 +
    '    <Name Value="' + AName + '"/>' + #13#10 +
    '    <Type Value="RunTime"/>' + #13#10 +
    '    <Files Count="1">' + #13#10 +
    '      <Item1>' + #13#10 +
    '        <Filename Value="' + LowerCase(AUnit) + '.pas"/>' + #13#10 +
    '        <UnitName Value="' + AUnit + '"/>' + #13#10 +
    '      </Item1>' + #13#10 +
    '    </Files>' + #13#10 +
    '    <RequiredPkgs Count="0">' + #13#10 +
    '    </RequiredPkgs>' + #13#10 +
    '  </Package>' + #13#10 +
    '</CONFIG>' + #13#10);
end;

procedure TDesignerPackageSetTests.MissingLpkRefusesNamingThePath;
var
  Missing: string;
  Reason: string;
  Set_: TTyDesignerPackageSet;
begin
  Set_ := TTyDesignerPackageSet.Create;
  try
    Missing := FilePath('no-such.lpk');
    AssertFalse('a missing lpk refuses',
      Set_.AddLocal(Missing, 'rev1', Reason));
    AssertTrue('the refusal names the path', Pos(Missing, Reason) > 0);
  finally
    Set_.Free;
  end;
end;

procedure TDesignerPackageSetTests.DesignTimeClassReachesCatalogFeedWhileRuntimeDoesNot;
var
  Feed: TStringList;
  Reason: string;
  RuntimeLpk: string;
  Set_: TTyDesignerPackageSet;
begin
  RuntimeLpk := FilePath('runtime.lpk');
  WriteLpk(RuntimeLpk, 'RuntimePkg', 'RuntimeUnit');
  Set_ := TTyDesignerPackageSet.Create;
  try
    AssertTrue('the fixture lpk adds',
      Set_.AddLocal(LpkFixturePath('minimal.lpk'), 'rev-min', Reason));
    AssertTrue('the runtime lpk adds',
      Set_.AddLocal(RuntimeLpk, 'rev-rt', Reason));
    AssertTrue('the fixture marks design-time',
      Set_.MarkDesignTime('TestPkg', Reason));
    AssertTrue('the runtime marks runtime',
      Set_.MarkRuntime('RuntimePkg', Reason));
    AssertTrue('the design class registers',
      Set_.AddClass('TestPkg', 'TDesignWidget', Reason));
    AssertTrue('the runtime class registers',
      Set_.AddClass('RuntimePkg', 'TRuntimeOnly', Reason));
    Feed := Set_.CatalogClasses;
    try
      AssertTrue('the design class reaches the feed',
        Feed.IndexOf('TDesignWidget') >= 0);
      AssertTrue('the runtime class never reaches the feed',
        Feed.IndexOf('TRuntimeOnly') < 0);
    finally
      Feed.Free;
    end;
  finally
    Set_.Free;
  end;
end;

procedure TDesignerPackageSetTests.RemovingUnknownNameRefuses;
var
  Reason: string;
  Set_: TTyDesignerPackageSet;
begin
  Set_ := TTyDesignerPackageSet.Create;
  try
    AssertFalse('removing an unknown name refuses',
      Set_.Remove('NoSuchPkg', Reason));
    AssertTrue('the refusal names the package',
      Pos('NoSuchPkg', Reason) > 0);
  finally
    Set_.Free;
  end;
end;

procedure TDesignerPackageSetTests.PairsSortByName;
var
  AlphaLpk: string;
  Fingerprint: string;
  Pairs: TStringList;
  Reason: string;
  Set_: TTyDesignerPackageSet;
begin
  AlphaLpk := FilePath('alpha.lpk');
  WriteLpk(AlphaLpk, 'AlphaPkg', 'AlphaUnit');
  Set_ := TTyDesignerPackageSet.Create;
  try
    AssertTrue('the fixture lpk adds',
      Set_.AddLocal(LpkFixturePath('minimal.lpk'), 'rev-t', Reason));
    AssertTrue('the alpha lpk adds',
      Set_.AddLocal(AlphaLpk, 'rev-a', Reason));
    Pairs := Set_.DesiredPairs;
    try
      AssertEquals('two pairs', 2, Pairs.Count);
      AssertEquals('the alpha pair sorts first', 'AlphaPkg@rev-a',
        Pairs[0]);
      AssertEquals('the test pair sorts second', 'TestPkg@rev-t',
        Pairs[1]);
    finally
      Pairs.Free;
    end;
    Pairs := Set_.DesiredPairs;
    try
      AssertTrue('the pairs fingerprint',
        TTyDesignerProfileBuilder.FingerprintFor(PackageSetBaseKey,
          [Pairs[0], Pairs[1]], Fingerprint, Reason));
      AssertTrue('the fingerprint renders sorted',
        Pos('pkgs=AlphaPkg@rev-a,TestPkg@rev-t', Fingerprint) > 0);
    finally
      Pairs.Free;
    end;
  finally
    Set_.Free;
  end;
end;

initialization
  RegisterTest(TDesignerPackageSetTests);

end.
