unit test_project_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

procedure CreateTemplateProject(const ATemplateId, AName, AFolder: string);
function InstallFakeCompiler(const AFolder: string;
  const APlatforms: array of string): string;

implementation

uses
  fpcunit, tyfpcode.create.builtin, tyfpcode.create.manifest,
  tyfpcode.create.plan, test_support;

procedure CreateTemplateProject(const ATemplateId, AName, AFolder: string);
var
  Catalog: TTyTemplateCatalog;
  Done: TTyCreationResult;
  Flow: TTyCreationFlow;
  Input, Reason: string;
  Plan: TTyGenerationPlan;
begin
  Input := 'ProjectName';
  if ATemplateId = BuiltinLibraryId then
    Input := 'LibraryName'
  else if ATemplateId = BuiltinPackageId then
    Input := 'PackageName';
  Catalog := TTyTemplateCatalog.Create;
  Flow := TTyCreationFlow.Create(Catalog, nil, nil);
  try
    RegisterBuiltinTemplates(Catalog);
    TAssert.AssertTrue(Flow.SelectTemplate(ATemplateId, Reason));
    TAssert.AssertTrue(Flow.SetInput(Input, AName, Reason));
    Plan := Flow.BuildPlan(Reason);
    try
      TAssert.AssertNotNull(AName + ' is planned: ' + Reason, Plan);
      Done := Flow.CommitPlan(Plan, ExcludeTrailingPathDelimiter(AFolder) +
        '-staging', AFolder, nil);
      TAssert.AssertTrue(AName + ' is created: ' + Done.Error, Done.Success);
    finally
      Plan.Free;
    end;
  finally
    Flow.Free;
    Catalog.Free;
  end;
end;

function InstallFakeCompiler(const AFolder: string;
  const APlatforms: array of string): string;
var
  Bin, Name: string;
begin
  Bin := IncludeTrailingPathDelimiter(AFolder) + SetDirSeparators(
    'fpc/bin/i386-win32/');
  ForceDirectories(Bin);
  for Name in TStringArray.Create('fpc', 'ppc386', 'ppcrossx64',
    'ppcrossa64') do
    WriteTestFile(Bin + Name + '.exe', '');
  for Name in APlatforms do
  begin
    ForceDirectories(IncludeTrailingPathDelimiter(AFolder) +
      SetDirSeparators('fpc/units/' + Name + '/rtl'));
    WriteTestFile(IncludeTrailingPathDelimiter(AFolder) + SetDirSeparators(
      'fpc/units/' + Name + '/rtl/system.ppu'), '');
  end;
  Result := Bin + 'fpc.exe';
end;

end.
