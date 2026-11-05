unit test_templatemanifest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.create.manifest;

type
  TTemplateManifestTests = class(TTestCase)
  published
    procedure SameNameConflictStaysVisible;
    procedure StableIdSelectsAcrossRenames;
    procedure ClassNameInputRefusesANonIdentifier;
    procedure SecretReferencePersistsNoValue;
    procedure ResolvedValuesKeepTheirInputKind;
    procedure DefaultsVisibilityAndLocalization;
  end;

implementation

procedure TTemplateManifestTests.SameNameConflictStaysVisible;
var
  Catalog: TTyTemplateCatalog;
  First: TTyTemplateManifest;
  Second: TTyTemplateManifest;
begin
  Catalog := TTyTemplateCatalog.Create;
  try
    First := TTyTemplateManifest.Create('tpl.console.a', 'Console Project',
      TemplateSourceBuiltin, '1.0', takProject);
    Catalog.Register(First);
    Second := TTyTemplateManifest.Create('tpl.console.b',
      'Console Project', TemplateSourceUserLocal, '1.0', takProject);
    Catalog.Register(Second);
    AssertEquals('both same-named templates are kept', 2, Catalog.Count);
    AssertTrue('the shared display name is reported as conflicted',
      Catalog.HasConflict('Console Project'));
    AssertTrue('the conflict count is visible', Catalog.ConflictCount > 0);
    AssertTrue('the first source stays reachable by stable ID',
      Catalog.FindById('tpl.console.a') = First);
    AssertTrue('the second source stays reachable by stable ID',
      Catalog.FindById('tpl.console.b') = Second);
  finally
    Catalog.Free;
  end;
end;

procedure TTemplateManifestTests.StableIdSelectsAcrossRenames;
var
  Catalog: TTyTemplateCatalog;
  Manifest: TTyTemplateManifest;
begin
  Catalog := TTyTemplateCatalog.Create;
  try
    Manifest := TTyTemplateManifest.Create('tpl.console', 'Console App',
      TemplateSourceBuiltin, '1.0', takProject);
    Catalog.Register(Manifest);
    Catalog.Pin('tpl.console');
    Manifest.SetDisplayName('Console Application');
    AssertTrue('the stable ID still selects after the rename',
      Catalog.FindById('tpl.console') = Manifest);
    AssertEquals('the renamed display name travels with the ID',
      'Console Application', Catalog.FindById('tpl.console').DisplayName);
    AssertTrue('the pin follows the stable ID across the rename',
      Catalog.Pinned = Manifest);
  finally
    Catalog.Free;
  end;
end;

procedure TTemplateManifestTests.ClassNameInputRefusesANonIdentifier;
var
  Error: string;
  Manifest: TTyTemplateManifest;
begin
  Manifest := TTyTemplateManifest.Create('tpl.unit', 'Unit',
    TemplateSourceBuiltin, '1.0', takItem);
  try
    Manifest.AddParameter('MainClass', tikClassName, 'TMain', 'Main class',
      True, True);
    AssertFalse('a leading digit is not a class name',
      Manifest.TryValidateValue('MainClass', '1Bad', Error));
    AssertTrue('the refusal names the problem',
      Pos('valid Pascal class name', Error) > 0);
    AssertFalse('a dash is not a class name',
      Manifest.TryValidateValue('MainClass', 'My-Class', Error));
    AssertTrue('a well-formed class name validates',
      Manifest.TryValidateValue('MainClass', 'TMain', Error));
  finally
    Manifest.Free;
  end;
end;

procedure TTemplateManifestTests.SecretReferencePersistsNoValue;
var
  Error: string;
  Manifest: TTyTemplateManifest;
  Resolved: TTyResolvedParameter;
begin
  Manifest := TTyTemplateManifest.Create('tpl.app', 'App',
    TemplateSourceBuiltin, '1.0', takProject);
  try
    Manifest.AddParameter('ApiToken', tikSecretReference, '', 'API token',
      False, True);
    AssertTrue('a vault reference validates',
      Manifest.TryValidateValue('ApiToken', 'vault:api-token', Error));
    AssertTrue('the reference resolves for planning',
      Manifest.TryResolveValue('ApiToken', 'vault:api-token', Resolved,
        Error));
    AssertEquals('the resolved reference travels as a reference',
      'vault:api-token', Resolved.Value);
    AssertEquals('no secret value persists into shared manifests', '',
      Manifest.PersistedValueFor('ApiToken', 'vault:api-token'));
    AssertEquals('even a raw value persists nothing', '',
      Manifest.PersistedValueFor('ApiToken', 'hunter2'));
  finally
    Manifest.Free;
  end;
end;

procedure TTemplateManifestTests.ResolvedValuesKeepTheirInputKind;
var
  Error: string;
  Manifest: TTyTemplateManifest;
  Resolved: TTyResolvedParameter;
begin
  Manifest := TTyTemplateManifest.Create('tpl.unit', 'Unit',
    TemplateSourceBuiltin, '1.0', takItem);
  try
    Manifest.AddParameter('MainClass', tikClassName, 'TMain', 'Main class',
      True, True);
    AssertTrue('the class name resolves',
      Manifest.TryResolveValue('MainClass', 'TMain', Resolved, Error));
    AssertTrue('the input kind travels through planning',
      Resolved.InputKind = tikClassName);
    AssertEquals('the value travels with its kind', 'TMain',
      Resolved.Value);
    AssertFalse('a non-identifier resolves to nothing',
      Manifest.TryResolveValue('MainClass', '1Bad', Resolved, Error));
  finally
    Manifest.Free;
  end;
end;

procedure TTemplateManifestTests.DefaultsVisibilityAndLocalization;
var
  Manifest: TTyTemplateManifest;
begin
  Manifest := TTyTemplateManifest.Create('tpl.unit', 'Unit',
    TemplateSourceBuiltin, '1.0', takItem);
  try
    Manifest.AddParameter('UnitName', tikUnitName, 'MyUnit', 'Unit name',
      True, False);
    Manifest.SetDescription('Creates a unit');
    Manifest.SetLocalizedDisplayName('de', 'Unitvorlage');
    AssertEquals('the default value is stored', 'MyUnit',
      Manifest.Parameters[0].DefaultValue);
    AssertFalse('the visibility flag is stored',
      Manifest.Parameters[0].Visible);
    AssertEquals('the localized display name resolves', 'Unitvorlage',
      Manifest.LocalizedDisplayName('de'));
    AssertEquals('an unknown locale falls back to the display name',
      'Unit', Manifest.LocalizedDisplayName('fr'));
  finally
    Manifest.Free;
  end;
end;

initialization
  RegisterTest(TTemplateManifestTests);

end.
