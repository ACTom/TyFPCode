unit test_extprovider;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.provider;

type
  TExtProviderTests = class(TTestCase)
  published
    procedure RegistrationRoutesByLeaseGeneration;
    procedure OldGenerationAnswersDiscard;
  end;

implementation

procedure TExtProviderTests.RegistrationRoutesByLeaseGeneration;
var
  Provider: TTyExtensionProvider;
  Reason: string;
begin
  Provider := TTyExtensionProvider.Create;
  try
    Provider.RegisterEndpoint('hover', 2);
    Provider.SetActiveGeneration(2);
    AssertTrue('the current lease generation routes',
      Provider.TryRoute('hover', 2, Reason));
    AssertFalse('a stale lease generation never routes',
      Provider.TryRoute('hover', 1, Reason));
    AssertTrue('the discard names the generation',
      Pos('generation', LowerCase(Reason)) > 0);
  finally
    Provider.Free;
  end;
end;

procedure TExtProviderTests.OldGenerationAnswersDiscard;
var
  Provider: TTyExtensionProvider;
  Reason: string;
begin
  Provider := TTyExtensionProvider.Create;
  try
    Provider.RegisterEndpoint('hover', 2);
    Provider.SetActiveGeneration(2);
    AssertTrue('the current answer completes',
      Provider.TryComplete('hover', 2, Reason));
    AssertFalse('an old generation answer discards',
      Provider.TryComplete('hover', 1, Reason));
    AssertTrue('the discard is explicit',
      Pos('discarded', LowerCase(Reason)) > 0);
  finally
    Provider.Free;
  end;
end;

initialization
  RegisterTest(TExtProviderTests);

end.
