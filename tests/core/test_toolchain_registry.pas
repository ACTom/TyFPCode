unit test_toolchain_registry;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.toolchain, tyfpcode.core.toolchainregistry;

type
  TToolchainRegistryTests = class(TTestCase)
  private
    FRegistry: TTyToolchainRegistry;
    function IdentityFor(const AId, AVersion: string;
      const AErrorReason: string = ''): TFpcToolchainIdentity;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RegisteringAnIdentityReturnsItsId;
    procedure RegisteringTheSameIdTwiceKeepsOneEntry;
    procedure ADifferentIdAddsASecondIdentityBesideTheFirst;
    procedure RegisteringNeverOverwritesAStoredIdentity;
    procedure TryFindReportsFalseForAnUnknownId;
    procedure TryFirstValidSkipsInvalidIdentities;
    procedure ClearEmptiesTheRegistry;
    procedure RegisteringAnIdentityWithoutAnIdRaises;
  end;

implementation

const
  StoredExecutablePrefix = 'C:\toolchains\';

function TToolchainRegistryTests.IdentityFor(const AId, AVersion: string;
  const AErrorReason: string): TFpcToolchainIdentity;
begin
  Result := Default(TFpcToolchainIdentity);
  Result.Id := AId;
  Result.Fingerprint := 'schema=1' + #10 + 'version=' + AVersion + #10;
  Result.Compiler.Executable := StoredExecutablePrefix + AId + '\fpc.exe';
  Result.Compiler.Version := AVersion;
  Result.Compiler.TargetCpu := 'x86_64';
  Result.Compiler.TargetOs := 'win64';
  Result.Compiler.ErrorReason := AErrorReason;
  Result.Origin := ttoSearchPath;
end;

procedure TToolchainRegistryTests.SetUp;
begin
  inherited SetUp;
  FRegistry := TTyToolchainRegistry.Create;
end;

procedure TToolchainRegistryTests.TearDown;
begin
  FRegistry.Free;
  FRegistry := nil;
  inherited TearDown;
end;

procedure TToolchainRegistryTests.RegisteringAnIdentityReturnsItsId;
begin
  AssertEquals('registration returns the identity id', 'fpc-aaaa',
    FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2')));
  AssertEquals('the registry holds one identity', 1, FRegistry.Count);
  AssertTrue('the registry contains the registered id',
    FRegistry.Contains('fpc-aaaa'));
  AssertEquals('the identity is reachable by position', 'fpc-aaaa',
    FRegistry[0].Id);
end;

procedure TToolchainRegistryTests.RegisteringTheSameIdTwiceKeepsOneEntry;
begin
  FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2'));
  AssertEquals('re-registering returns the same id', 'fpc-aaaa',
    FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2')));
  AssertEquals('an unchanged fingerprint adds no second entry', 1,
    FRegistry.Count);
end;

procedure TToolchainRegistryTests.ADifferentIdAddsASecondIdentityBesideTheFirst;
var
  First: TFpcToolchainIdentity;
begin
  FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2'));
  FRegistry.RegisterIdentity(IdentityFor('fpc-bbbb', '3.2.4'));
  AssertEquals('a changed fingerprint mints a second entry', 2,
    FRegistry.Count);
  AssertTrue('the original identity is still stored',
    FRegistry.TryFind('fpc-aaaa', First));
  AssertEquals('the original identity is unchanged', '3.2.2',
    First.Compiler.Version);
  AssertEquals('the original identity keeps its position', 0,
    FRegistry.IndexOf('fpc-aaaa'));
  AssertEquals('the new identity follows it', 1,
    FRegistry.IndexOf('fpc-bbbb'));
end;

procedure TToolchainRegistryTests.RegisteringNeverOverwritesAStoredIdentity;
var
  Impostor, Stored: TFpcToolchainIdentity;
begin
  FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2'));
  Impostor := IdentityFor('fpc-aaaa', '9.9.9');
  Impostor.Compiler.Executable := 'C:\elsewhere\fpc.exe';
  AssertEquals('a colliding registration returns the stored id', 'fpc-aaaa',
    FRegistry.RegisterIdentity(Impostor));
  AssertTrue('the stored identity is still reachable',
    FRegistry.TryFind('fpc-aaaa', Stored));
  AssertEquals('an id never changes meaning', '3.2.2',
    Stored.Compiler.Version);
  AssertEquals('an id never changes executable',
    StoredExecutablePrefix + 'fpc-aaaa\fpc.exe', Stored.Compiler.Executable);
end;

procedure TToolchainRegistryTests.TryFindReportsFalseForAnUnknownId;
var
  Found: TFpcToolchainIdentity;
begin
  FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2'));
  AssertFalse('an unknown id is not found',
    FRegistry.TryFind('fpc-zzzz', Found));
  AssertEquals('a failed lookup yields an empty identity', '', Found.Id);
  AssertFalse('an unknown id is not contained',
    FRegistry.Contains('fpc-zzzz'));
  AssertEquals('an unknown id has no position', -1,
    FRegistry.IndexOf('fpc-zzzz'));
end;

procedure TToolchainRegistryTests.TryFirstValidSkipsInvalidIdentities;
var
  Found: TFpcToolchainIdentity;
begin
  AssertFalse('an empty registry has no valid identity',
    FRegistry.TryFirstValid(Found));
  FRegistry.RegisterIdentity(IdentityFor('fpc-bad', '3.2.2',
    'the probe timed out'));
  AssertFalse('an invalid identity does not resolve',
    FRegistry.TryFirstValid(Found));
  FRegistry.RegisterIdentity(IdentityFor('fpc-good', '3.2.2'));
  AssertTrue('a valid identity resolves', FRegistry.TryFirstValid(Found));
  AssertEquals('the first valid identity wins', 'fpc-good', Found.Id);
end;

procedure TToolchainRegistryTests.ClearEmptiesTheRegistry;
begin
  FRegistry.RegisterIdentity(IdentityFor('fpc-aaaa', '3.2.2'));
  FRegistry.Clear;
  AssertEquals('clearing empties the registry', 0, FRegistry.Count);
  AssertFalse('a cleared registry contains nothing',
    FRegistry.Contains('fpc-aaaa'));
end;

procedure TToolchainRegistryTests.RegisteringAnIdentityWithoutAnIdRaises;
var
  Raised: string;
begin
  Raised := '';
  try
    FRegistry.RegisterIdentity(Default(TFpcToolchainIdentity));
  except
    on E: Exception do
      Raised := E.Message;
  end;
  AssertEquals('an identity without an id is refused by name',
    'A Toolchain identity without an ID cannot be registered.', Raised);
  AssertEquals('a refused registration stores nothing', 0, FRegistry.Count);
end;

initialization
  RegisterTest(TToolchainRegistryTests);

end.
