unit test_designprofile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.profile;

type
  TDesignerProfileTests = class(TTestCase)
  published
    procedure PackageOrderNormalizes;
    procedure EmptySetKeepsTheBaseKey;
    procedure MalformedKeyRefusesByFieldName;
    procedure ChangedSetNeedsRebuildWhileIdenticalDoesNot;
  end;

implementation

const
  ProfileBaseKey = 'm19profile/v1|os=win64|cpu=x86_64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4|opts=-MObjFPC -Scghi -O1 -gw3 -gl -l -vewnhibq -dLCL -dLCLwin32';

procedure TDesignerProfileTests.PackageOrderNormalizes;
var
  FirstKey, SecondKey: string;
  Reason: string;
begin
  AssertTrue('the ordered pairs fingerprint',
    TTyDesignerProfileBuilder.FingerprintFor(ProfileBaseKey,
      ['aaa@1', 'mmm@2', 'zzz@3'], FirstKey, Reason));
  AssertTrue('the shuffled pairs fingerprint',
    TTyDesignerProfileBuilder.FingerprintFor(ProfileBaseKey,
      ['zzz@3', 'aaa@1', 'mmm@2'], SecondKey, Reason));
  AssertEquals('either order fingerprints identically', FirstKey,
    SecondKey);
  AssertTrue('the packages render sorted',
    Pos('pkgs=aaa@1,mmm@2,zzz@3', FirstKey) > 0);
end;

procedure TDesignerProfileTests.EmptySetKeepsTheBaseKey;
var
  Key: string;
  Reason: string;
begin
  AssertTrue('the empty set fingerprints',
    TTyDesignerProfileBuilder.FingerprintFor(ProfileBaseKey, [],
      Key, Reason));
  AssertEquals('the empty set keeps the base key', ProfileBaseKey, Key);
end;

procedure TDesignerProfileTests.MalformedKeyRefusesByFieldName;
var
  BrokenKey: string;
  Pairs: TStringList;
  Reason: string;
begin
  Pairs := nil;
  BrokenKey := 'm19profile/v1|os=win64|widgetset=win32|fpc=3.2.2|lazarus=4.8|pkgs=tycontrols@1|opts=-O1';
  AssertFalse('a key without cpu refuses',
    TTyDesignerProfileBuilder.ParseFingerprint(BrokenKey, Pairs,
      Reason));
  AssertTrue('the refusal names the field', Pos('cpu', Reason) > 0);
  AssertTrue('a refused parse leaves no list', Pairs = nil);
end;

procedure TDesignerProfileTests.ChangedSetNeedsRebuildWhileIdenticalDoesNot;
begin
  AssertFalse('the identical set needs no rebuild',
    TTyDesignerProfileBuilder.NeedsRebuild(ProfileBaseKey,
      ['tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4'],
      ProfileBaseKey));
  AssertTrue('the changed set needs a rebuild',
    TTyDesignerProfileBuilder.NeedsRebuild(ProfileBaseKey,
      ['tycontrols@9bb358fd62488a14aefbf9c4bad59e2f12e45ed4',
       'atflatcontrols@a11815006f884f20625ba3aacedf18ef1f72ecf7'],
      ProfileBaseKey));
end;

initialization
  RegisterTest(TDesignerProfileTests);

end.
