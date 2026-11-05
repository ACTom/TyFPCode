unit test_toolchain_source;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, fpcunit, testregistry,
  tyfpcode.app.controller, tyfpcode.core.settings, tyfpcode.core.toolchain,
  tyfpcode.core.toolchainregistry, test_support;

type
  TToolchainSourceTests = class(TTestCase)
  private
    FOriginalFpc: string;
    FOriginalPath: string;
    FRegistry: TTyToolchainRegistry;
    FRoot: string;
    FSettings: TTyUserSettings;
    FFirstId: string;
    FSecondId: string;
    FSource: ITyToolchainSource;
    function RegisterIdentity(const AId, AVersion: string;
      const AErrorReason: string = ''): string;
    procedure RegisterTwoIdentities;
    procedure SetEnvironment(const AName, AValue: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure NothingIsBoundBeforeAnythingIsChosen;
    procedure LocateReturnsTheBoundToolchain;
    procedure LocateFallsBackToTheFirstValidIdentity;
    procedure BindToolchainRefusesAnIdTheRegistryDoesNotHold;
    procedure BindToolchainPersistsTheChoice;
    procedure RebindingChangesTheNextLocateResult;
    procedure AnEmptyRegistryFallsBackToTheLocator;
    procedure AWorkspaceBindingWinsOverTheUserDefault;
    procedure AnUnboundWorkspaceInheritsTheUserDefault;
  end;

implementation

procedure TToolchainSourceTests.SetEnvironment(const AName, AValue: string);
begin
  if AValue = '' then
    Windows.SetEnvironmentVariable(PChar(AName), nil)
  else
    Windows.SetEnvironmentVariable(PChar(AName), PChar(AValue));
end;

procedure TToolchainSourceTests.SetUp;
begin
  inherited SetUp;
  FOriginalFpc := SysUtils.GetEnvironmentVariable('TYFPCODE_FPC');
  FOriginalPath := SysUtils.GetEnvironmentVariable('PATH');
  FRoot := CreateTestDirectory('tyfpcode-source-');
  FRegistry := TTyToolchainRegistry.Create;
  FSettings := TTyUserSettings.Create(FRoot);
  FSettings.Load;
  FSource := TFpcToolchainSource.Create(FRegistry, FSettings);
end;

procedure TToolchainSourceTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FSource := nil;
  FSettings.Free;
  FSettings := nil;
  FRegistry.Free;
  FRegistry := nil;
  SetEnvironment('TYFPCODE_FPC', FOriginalFpc);
  SetEnvironment('PATH', FOriginalPath);
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the source temp directory is removed: ' + FailedPath, Removed);
end;

function TToolchainSourceTests.RegisterIdentity(const AId, AVersion: string;
  const AErrorReason: string): string;
var
  Identity: TFpcToolchainIdentity;
begin
  Identity := Default(TFpcToolchainIdentity);
  Identity.Id := AId;
  Identity.Fingerprint := 'schema=1' + #10 + 'version=' + AVersion + #10;
  Identity.Compiler.Executable := IncludeTrailingPathDelimiter(FRoot) +
    AId + '.exe';
  Identity.Compiler.Version := AVersion;
  Identity.Compiler.TargetCpu := 'x86_64';
  Identity.Compiler.TargetOs := 'win64';
  Identity.Compiler.ErrorReason := AErrorReason;
  Identity.Origin := ttoSearchPath;
  Result := FRegistry.RegisterIdentity(Identity);
end;

procedure TToolchainSourceTests.NothingIsBoundBeforeAnythingIsChosen;
begin
  RegisterIdentity('fpc-aaaa', '3.2.2');
  AssertEquals('no binding exists before one is chosen', '',
    FSource.BoundToolchainId);
end;

procedure TToolchainSourceTests.LocateReturnsTheBoundToolchain;
begin
  RegisterIdentity('fpc-aaaa', '3.2.2');
  RegisterIdentity('fpc-bbbb', '3.2.4');
  AssertTrue('binding a registered id succeeds',
    FSource.BindToolchain('fpc-bbbb'));
  AssertEquals('locate returns the bound toolchain', '3.2.4',
    FSource.Locate.Version);
end;

procedure TToolchainSourceTests.LocateFallsBackToTheFirstValidIdentity;
begin
  RegisterIdentity('fpc-bad', '3.2.2', 'the probe timed out');
  RegisterIdentity('fpc-good', '3.2.4');
  AssertEquals('an unbound source resolves the first valid identity',
    '3.2.4', FSource.Locate.Version);
  AssertEquals('resolving without a binding records no binding', '',
    FSource.BoundToolchainId);
end;

procedure TToolchainSourceTests.BindToolchainRefusesAnIdTheRegistryDoesNotHold;
begin
  RegisterIdentity('fpc-aaaa', '3.2.2');
  AssertFalse('an unknown id cannot be bound',
    FSource.BindToolchain('fpc-zzzz'));
  AssertEquals('a refused binding writes nothing', '',
    FSource.BoundToolchainId);
end;

procedure TToolchainSourceTests.BindToolchainPersistsTheChoice;
var
  Reloaded: TTyUserSettings;
begin
  RegisterIdentity('fpc-aaaa', '3.2.2');
  AssertTrue('binding succeeds', FSource.BindToolchain('fpc-aaaa'));
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('the settings document reloads', Reloaded.Load);
    AssertEquals('the binding is persisted', 'fpc-aaaa',
      Reloaded.DefaultToolchainId);
  finally
    Reloaded.Free;
  end;
end;

procedure TToolchainSourceTests.RebindingChangesTheNextLocateResult;
begin
  RegisterIdentity('fpc-aaaa', '3.2.2');
  RegisterIdentity('fpc-bbbb', '3.2.4');
  FSource.BindToolchain('fpc-aaaa');
  AssertEquals('the first binding resolves', '3.2.2',
    FSource.Locate.Version);
  FSource.BindToolchain('fpc-bbbb');
  AssertEquals('a rebinding takes effect immediately', '3.2.4',
    FSource.Locate.Version);
end;

procedure TToolchainSourceTests.AnEmptyRegistryFallsBackToTheLocator;
var
  Located: TFpcToolchain;
begin
  SetEnvironment('TYFPCODE_FPC',
    IncludeTrailingPathDelimiter(FRoot) + 'absent-fpc.exe');
  SetEnvironment('PATH', IncludeTrailingPathDelimiter(FRoot) + 'empty');
  Located := FSource.Locate;
  AssertFalse('an empty registry with no compiler resolves nothing',
    Located.IsValid);
  AssertTrue('the locator explains itself: ' + Located.ErrorReason,
    Pos('No valid FPC compiler', Located.ErrorReason) = 1);
end;

procedure TToolchainSourceTests.RegisterTwoIdentities;
begin
  FFirstId := RegisterIdentity('fpc-aaaa', '3.2.2');
  FSecondId := RegisterIdentity('fpc-bbbb', '3.2.4');
end;

procedure TToolchainSourceTests.AWorkspaceBindingWinsOverTheUserDefault;
begin
  RegisterTwoIdentities;
  FSettings.DefaultToolchainId := FFirstId;
  FSettings.WorkspaceDefaultToolchainId['ws-aaaa'] := FSecondId;
  FSource.WorkspaceId := 'ws-aaaa';
  AssertEquals('the workspace binding wins', FSecondId,
    FSource.BoundToolchainId);
end;

procedure TToolchainSourceTests.AnUnboundWorkspaceInheritsTheUserDefault;
begin
  RegisterTwoIdentities;
  FSettings.DefaultToolchainId := FFirstId;
  FSource.WorkspaceId := 'ws-bbbb';
  AssertEquals('an unbound workspace inherits the user default', FFirstId,
    FSource.BoundToolchainId);
end;


initialization
  RegisterTest(TToolchainSourceTests);

end.
