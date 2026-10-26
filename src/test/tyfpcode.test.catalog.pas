unit tyfpcode.test.catalog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyTestEntry = record
    TestId: string;
    ProjectPath: string;
    ContainerName: string;
    SuiteName: string;
    MethodName: string;
  end;

  TTyTestVariant = record
    TestId: string;
    ContextKey: string;
    LastResult: string;
    HasResult: Boolean;
  end;

  TTyTestContainer = record
    ProjectPath: string;
    ContainerName: string;
    ContextKey: string;
  end;

  TTyTestCatalog = class
  private
    FContainers: array of TTyTestContainer;
    FTests: array of TTyTestEntry;
    FVariants: array of TTyTestVariant;
    function IndexOfTest(const ATestId: string): Integer;
    function IndexOfVariant(const ATestId, AContext: string): Integer;
    function MakeTestId(const AProject, AContainer, ASuite,
      AMethod: string): string;
  public
    function RegisterContainer(const AProject, AContainer,
      ABuildContext: string): string;
    function RegisterTest(const AProject, AContainer, ASuite, AMethod,
      ABuildContext: string): string;
    function FindTest(const ATestId: string;
      out AEntry: TTyTestEntry): Boolean;
    function HasVariant(const ATestId, AContext: string): Boolean;
    function VariantCount(const ATestId: string): Integer;
    function VariantFor(const ATestId, AContext: string): Integer;
    function TryVariant(const ATestId, AContext: string;
      out AReason: string): Boolean;
    procedure NoteResult(const ATestId, AContext, AResult: string);
    function ResultFor(const ATestId, AContext: string): string;
    function TestCount: Integer;
  end;

implementation

function TTyTestCatalog.MakeTestId(const AProject, AContainer, ASuite,
  AMethod: string): string;
begin
  Result := AProject + '|' + AContainer + '|' + ASuite + '.' + AMethod;
end;

function TTyTestCatalog.IndexOfTest(const ATestId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTests) do
    if FTests[Index].TestId = ATestId then
      Exit(Index);
  Result := -1;
end;

function TTyTestCatalog.IndexOfVariant(const ATestId,
  AContext: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FVariants) do
    if (FVariants[Index].TestId = ATestId) and
      (FVariants[Index].ContextKey = AContext) then
      Exit(Index);
  Result := -1;
end;

function TTyTestCatalog.RegisterContainer(const AProject, AContainer,
  ABuildContext: string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(FContainers) do
    if (FContainers[Index].ProjectPath = AProject) and
      (FContainers[Index].ContainerName = AContainer) and
      (FContainers[Index].ContextKey = ABuildContext) then
      Exit(AProject + '|' + AContainer + '|' + ABuildContext);
  SetLength(FContainers, Length(FContainers) + 1);
  FContainers[High(FContainers)].ProjectPath := AProject;
  FContainers[High(FContainers)].ContainerName := AContainer;
  FContainers[High(FContainers)].ContextKey := ABuildContext;
  Result := AProject + '|' + AContainer + '|' + ABuildContext;
end;

function TTyTestCatalog.RegisterTest(const AProject, AContainer, ASuite,
  AMethod, ABuildContext: string): string;
var
  Slot: Integer;
  TestId: string;
begin
  TestId := MakeTestId(AProject, AContainer, ASuite, AMethod);
  if IndexOfTest(TestId) < 0 then
  begin
    Slot := Length(FTests);
    SetLength(FTests, Slot + 1);
    FTests[Slot].TestId := TestId;
    FTests[Slot].ProjectPath := AProject;
    FTests[Slot].ContainerName := AContainer;
    FTests[Slot].SuiteName := ASuite;
    FTests[Slot].MethodName := AMethod;
  end;
  if IndexOfVariant(TestId, ABuildContext) < 0 then
  begin
    Slot := Length(FVariants);
    SetLength(FVariants, Slot + 1);
    FVariants[Slot].TestId := TestId;
    FVariants[Slot].ContextKey := ABuildContext;
    FVariants[Slot].LastResult := '';
    FVariants[Slot].HasResult := False;
  end;
  RegisterContainer(AProject, AContainer, ABuildContext);
  Result := TestId;
end;

function TTyTestCatalog.FindTest(const ATestId: string;
  out AEntry: TTyTestEntry): Boolean;
var
  At: Integer;
begin
  At := IndexOfTest(ATestId);
  Result := At >= 0;
  if Result then
    AEntry := FTests[At]
  else
    AEntry := Default(TTyTestEntry);
end;

function TTyTestCatalog.HasVariant(const ATestId, AContext: string): Boolean;
begin
  Result := IndexOfVariant(ATestId, AContext) >= 0;
end;

function TTyTestCatalog.VariantCount(const ATestId: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FVariants) do
    if FVariants[Index].TestId = ATestId then
      Inc(Result);
end;

function TTyTestCatalog.VariantFor(const ATestId, AContext: string): Integer;
begin
  Result := IndexOfVariant(ATestId, AContext);
end;

function TTyTestCatalog.TryVariant(const ATestId, AContext: string;
  out AReason: string): Boolean;
begin
  Result := IndexOfVariant(ATestId, AContext) >= 0;
  if Result then
    AReason := ''
  else
    AReason := 'the test "' + ATestId + '" has no variant and was refused.';
end;

procedure TTyTestCatalog.NoteResult(const ATestId, AContext,
  AResult: string);
var
  At: Integer;
begin
  At := IndexOfVariant(ATestId, AContext);
  if At < 0 then
    Exit;
  FVariants[At].LastResult := AResult;
  FVariants[At].HasResult := True;
end;

function TTyTestCatalog.ResultFor(const ATestId, AContext: string): string;
var
  At: Integer;
begin
  At := IndexOfVariant(ATestId, AContext);
  if At < 0 then
    Exit('');
  Result := FVariants[At].LastResult;
end;

function TTyTestCatalog.TestCount: Integer;
begin
  Result := Length(FTests);
end;

end.
