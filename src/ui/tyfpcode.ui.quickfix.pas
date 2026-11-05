unit tyfpcode.ui.quickfix;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.documentstore, tyfpcode.core.workspaceedit;

type
  TTyQuickFixBinding = record
    StableIdentity: string;
    FixId: string;
    Edit: TTyWorkspaceEdit;
  end;

  TTyProblemQuickFixRegistry = class
  private
    FBindings: array of TTyQuickFixBinding;
    function IndexOf(const AStableIdentity, AFixId: string): Integer;
  public
    procedure BindFixEdit(const AStableIdentity, AFixId: string;
      const AEdit: TTyWorkspaceEdit);
    function TryPreviewFix(const AStableIdentity, AFixId: string;
      out AEdit: TTyWorkspaceEdit): Boolean;
    function ApplyFix(const AStableIdentity, AFixId: string;
      AStore: TTyDocumentStore; out AReason: string): Boolean;
    function BindingCount: Integer;
  end;

implementation

function CopiedEdit(const AEdit: TTyWorkspaceEdit): TTyWorkspaceEdit;
var
  FileIndex: Integer;
  SpanIndex: Integer;
begin
  Result := Default(TTyWorkspaceEdit);
  SetLength(Result.Files, Length(AEdit.Files));
  for FileIndex := 0 to High(AEdit.Files) do
  begin
    Result.Files[FileIndex].Path := AEdit.Files[FileIndex].Path;
    Result.Files[FileIndex].BaseVersion := AEdit.Files[FileIndex].BaseVersion;
    SetLength(Result.Files[FileIndex].Spans,
      Length(AEdit.Files[FileIndex].Spans));
    for SpanIndex := 0 to High(AEdit.Files[FileIndex].Spans) do
      Result.Files[FileIndex].Spans[SpanIndex] :=
        AEdit.Files[FileIndex].Spans[SpanIndex];
  end;
end;

function TTyProblemQuickFixRegistry.IndexOf(const AStableIdentity,
  AFixId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FBindings) do
    if (FBindings[Index].StableIdentity = AStableIdentity) and
      (FBindings[Index].FixId = AFixId) then
      Exit(Index);
  Result := -1;
end;

procedure TTyProblemQuickFixRegistry.BindFixEdit(const AStableIdentity,
  AFixId: string; const AEdit: TTyWorkspaceEdit);
var
  Index: Integer;
begin
  Index := IndexOf(AStableIdentity, AFixId);
  if Index < 0 then
  begin
    SetLength(FBindings, Length(FBindings) + 1);
    Index := High(FBindings);
    FBindings[Index].StableIdentity := AStableIdentity;
    FBindings[Index].FixId := AFixId;
  end;
  FBindings[Index].Edit := CopiedEdit(AEdit);
end;

function TTyProblemQuickFixRegistry.TryPreviewFix(const AStableIdentity,
  AFixId: string; out AEdit: TTyWorkspaceEdit): Boolean;
var
  Index: Integer;
begin
  Index := IndexOf(AStableIdentity, AFixId);
  if Index < 0 then
    Exit(False);
  AEdit := CopiedEdit(FBindings[Index].Edit);
  Result := True;
end;

function TTyProblemQuickFixRegistry.ApplyFix(const AStableIdentity,
  AFixId: string; AStore: TTyDocumentStore; out AReason: string): Boolean;
var
  Index: Integer;
  Transaction: TTyWorkspaceEditTransaction;
begin
  Result := False;
  Index := IndexOf(AStableIdentity, AFixId);
  if Index < 0 then
  begin
    AReason := 'The problem offers no such fix: ' + AFixId;
    Exit(False);
  end;
  Transaction := TTyWorkspaceEditTransaction.Create(AStore);
  try
    Result := Transaction.Commit(FBindings[Index].Edit, AReason);
  finally
    Transaction.Free;
  end;
end;

function TTyProblemQuickFixRegistry.BindingCount: Integer;
begin
  Result := Length(FBindings);
end;

end.
