unit test_extsdktemplate;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.ext.sdktemplate;

type
  TExtSdkTemplateTests = class(TTestCase)
  private
    FRoot: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ScaffoldStagesThreeFilesWithNamespacedUnit;
    procedure CommitWritesStagedFiles;
    procedure LateFailureRollsBackToIdenticalBytes;
  end;

implementation

procedure TExtSdkTemplateTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-sdk-');
end;

procedure TExtSdkTemplateTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the sdk template temp directory is removed: ' +
    FailedPath, Removed);
end;

procedure TExtSdkTemplateTests.ScaffoldStagesThreeFilesWithNamespacedUnit;
var
  Template: TTyExtSdkTemplate;
begin
  Template := TTyExtSdkTemplate.Create;
  try
    Template.SetIdentity('demo-ext', 'TyFPCode', '1.0.0');
    Template.Stage;
    AssertEquals('scaffold stages three files', 3, Template.PlanCount);
    AssertTrue('unit carries the namespace',
      Pos('demo-ext', Template.PlanPath(0)) > 0);
    AssertTrue('unit content carries the namespace',
      Pos('demo-ext', Template.PlanContent(0)) > 0);
  finally
    Template.Free;
  end;
end;

procedure TExtSdkTemplateTests.CommitWritesStagedFiles;
var
  Reason: string;
  Target: string;
  Template: TTyExtSdkTemplate;
begin
  Target := IncludeTrailingPathDelimiter(FRoot) + 'commit';
  Template := TTyExtSdkTemplate.Create;
  try
    Template.SetIdentity('demo-ext', 'TyFPCode', '1.0.0');
    Template.Stage;
    AssertTrue('commit writes staged files',
      Template.CommitTo(Target, Reason));
    AssertTrue('the unit lands',
      FileExists(IncludeTrailingPathDelimiter(Target) +
        Template.PlanPath(0)));
    AssertEquals('every staged file lands', Template.PlanCount,
      Template.CommittedCount(Target));
  finally
    Template.Free;
  end;
end;

procedure TExtSdkTemplateTests.LateFailureRollsBackToIdenticalBytes;
var
  Reason: string;
  Target: string;
  Template: TTyExtSdkTemplate;
begin
  Target := IncludeTrailingPathDelimiter(FRoot) + 'rollback';
  AssertTrue('create the rollback target',
    ForceDirectories(Target));
  Template := TTyExtSdkTemplate.Create;
  try
    Template.SetIdentity('demo-ext', 'TyFPCode', '1.0.0');
    Template.Stage;
    AssertFalse('a late failure never commits',
      Template.TryCommitWithFailure(Target, 1, Reason));
    AssertTrue('rollback names the failure',
      Pos('rolled back', LowerCase(Reason)) > 0);
    AssertEquals('rollback restores identical bytes', 0,
      Template.CommittedCount(Target));
  finally
    Template.Free;
  end;
end;

initialization
  RegisterTest(TExtSdkTemplateTests);

end.
