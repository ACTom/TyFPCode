unit test_designcatalog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.catalog;

type
  TDesignerCatalogTests = class(TTestCase)
  published
    procedure CatalogListsButtonWithDefaultBounds;
    procedure UnavailableClassRefusesNamingThePackage;
    procedure UnknownClassRefusesByName;
    procedure UnitAndPackageActionForUnavailableEntry;
    procedure MissingClassResolvesToAnAction;
    procedure QueuedGenerationNamesTheSwitch;
    procedure LocalLpkNamesTheInstall;
  end;

implementation

procedure TDesignerCatalogTests.CatalogListsButtonWithDefaultBounds;
var
  Catalog: TTyDesignerCatalog;
  Entry: TTyDesignerCatalogEntry;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    AssertTrue('the button is listed', Catalog.FindClass('TATButton', Entry));
    AssertEquals('the category names the profile', 'TyControls', Entry.Category);
    AssertEquals('the default width is real', 160, Entry.DefaultWidth);
    AssertEquals('the default height is real', 40, Entry.DefaultHeight);
    AssertTrue('the button is available', Entry.Available);
  finally
    Catalog.Free;
  end;
end;

procedure TDesignerCatalogTests.UnavailableClassRefusesNamingThePackage;
var
  Catalog: TTyDesignerCatalog;
  Reason: string;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    AssertFalse('the missing package refuses', Catalog.ValidateCreate('TATChart', Reason));
    AssertTrue('the refusal names the package', Pos('atflatcontrols-charts', Reason) > 0);
  finally
    Catalog.Free;
  end;
end;

procedure TDesignerCatalogTests.UnknownClassRefusesByName;
var
  Catalog: TTyDesignerCatalog;
  Reason: string;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    AssertFalse('an unknown class refuses', Catalog.ValidateCreate('TNoSuchClass', Reason));
    AssertTrue('the refusal names the class', Pos('TNoSuchClass', Reason) > 0);
  finally
    Catalog.Free;
  end;
end;

procedure TDesignerCatalogTests.UnitAndPackageActionForUnavailableEntry;
var
  Catalog: TTyDesignerCatalog;
  Entry: TTyDesignerCatalogEntry;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    AssertTrue('the chart is listed', Catalog.FindClass('TATChart', Entry));
    AssertTrue('the chart names its unit', Entry.UnitName <> '');
    AssertTrue('the chart names its package',
      Pos('atflatcontrols-charts', Entry.PackageId) > 0);
    AssertTrue('the chart resolves to its package action',
      Pos('Install', Catalog.ActionForClass('TATChart')) > 0);
  finally
    Catalog.Free;
  end;
end;

procedure TDesignerCatalogTests.MissingClassResolvesToAnAction;
var
  Catalog: TTyDesignerCatalog;
  Entry: TTyDesignerCatalogEntry;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    AssertTrue('the button is listed', Catalog.FindClass('TATButton', Entry));
    AssertEquals('the button names its unit', 'ATButtons', Entry.UnitName);
    AssertEquals('the button names its package', 'atflatcontrols',
      Entry.PackageId);
    AssertTrue('a missing class resolves to an action',
      Catalog.ActionForClass('TNoSuchClass') <> '');
    AssertTrue('the action names the class',
      Pos('TNoSuchClass', Catalog.ActionForClass('TNoSuchClass')) > 0);
    AssertEquals('an available class needs no action', '',
      Catalog.ActionForClass('TATButton'));
  finally
    Catalog.Free;
  end;
end;

procedure TDesignerCatalogTests.QueuedGenerationNamesTheSwitch;
var
  Catalog: TTyDesignerCatalog;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    AssertTrue('a queued generation names the switch for its class',
      Pos('switch',
        LowerCase(Catalog.ResolvePlanFor('TChartWidget',
          ['m19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=chart@rev1|opts=-O1'],
          []))) > 0);
    AssertTrue('the plan names the class',
      Pos('TChartWidget',
        Catalog.ResolvePlanFor('TChartWidget',
          ['m19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=chart@rev1|opts=-O1'],
          [])) > 0);
  finally
    Catalog.Free;
  end;
end;

procedure TDesignerCatalogTests.LocalLpkNamesTheInstall;
var
  Catalog: TTyDesignerCatalog;
  Plan: string;
begin
  Catalog := TTyDesignerCatalog.Create;
  try
    Plan := Catalog.ResolvePlanFor('TChartWidget', [],
      ['D:\pkgs\chart.lpk']);
    AssertTrue('a local lpk names the install',
      Pos('install', LowerCase(Plan)) > 0);
    AssertTrue('the plan names the class',
      Pos('TChartWidget', Plan) > 0);
    Plan := Catalog.ResolvePlanFor('TGhostWidget', [], []);
    AssertTrue('a truly unknown class names the catalog addition',
      Pos('TGhostWidget', Plan) > 0);
  finally
    Catalog.Free;
  end;
end;

initialization
  RegisterTest(TDesignerCatalogTests);

end.
