unit tyfpcode.design.transaction;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.workspaceedit, tyfpcode.design.session;

type
  TTyDesignerTransaction = class
  private
    FLabel: string;
    FStore: TTyDocumentStore;
    FTransaction: TTyWorkspaceEditTransaction;
    function BuildWholeTextEdit(const APath: string;
      const ABeforeText, AAfterText: UnicodeString; ABaseVersion: QWord;
      out AEdit: TTyWorkspaceEdit): Boolean;
  public
    constructor Create(AStore: TTyDocumentStore);
    destructor Destroy; override;
    function BuildEdit(const APath, AAfterText: string;
      ABaseLfmVersion: Int64; const ALabel: string;
      out AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
    function Commit(const APath, AAfterText: string;
      ABaseLfmVersion: Int64; const ALabel: string;
      out ANewVersion: QWord; out AReason: string): Boolean;
    function CommitEdit(const AEdit: TTyWorkspaceEdit;
      const ALabel: string; out AReason: string): Boolean;
    function Undo(out ARestoredVersion: QWord; out AReason: string): Boolean;
    property LabelText: string read FLabel;
  end;

implementation

constructor TTyDesignerTransaction.Create(AStore: TTyDocumentStore);
begin
  inherited Create;
  FStore := AStore;
  FTransaction := TTyWorkspaceEditTransaction.Create(AStore);
end;

destructor TTyDesignerTransaction.Destroy;
begin
  FTransaction.Free;
  inherited Destroy;
end;

function TTyDesignerTransaction.BuildWholeTextEdit(const APath: string;
  const ABeforeText, AAfterText: UnicodeString; ABaseVersion: QWord;
  out AEdit: TTyWorkspaceEdit): Boolean;
begin
  AEdit := Default(TTyWorkspaceEdit);
  SetLength(AEdit.Files, 1);
  AEdit.Files[0].Path := APath;
  AEdit.Files[0].BaseVersion := ABaseVersion;
  SetLength(AEdit.Files[0].Spans, 1);
  AEdit.Files[0].Spans[0].Offset := 1;
  AEdit.Files[0].Spans[0].Length := Length(ABeforeText);
  if AEdit.Files[0].Spans[0].Length <= 0 then
    Exit(False);
  AEdit.Files[0].Spans[0].ExpectedText := ABeforeText;
  AEdit.Files[0].Spans[0].Replacement := AAfterText;
  Result := True;
end;

function TTyDesignerTransaction.BuildEdit(const APath, AAfterText: string;
  ABaseLfmVersion: Int64; const ALabel: string;
  out AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
var
  BeforeText: UnicodeString;
  Document: TTyDocument;
  Stored: Integer;
begin
  AEdit := Default(TTyWorkspaceEdit);
  Result := False;
  if not DesignerLfmIsValid(AAfterText) then
  begin
    AReason := 'the prepared lfm is invalid and was refused.';
    Exit;
  end;
  Document := nil;
  if Assigned(FStore) then
  begin
    Stored := FStore.IndexOfPath(APath);
    if Stored >= 0 then
      Document := FStore.Documents[Stored];
  end;
  if not Assigned(Document) then
  begin
    AReason := 'the lfm document is not open and was refused.';
    Exit;
  end;
  if Int64(Document.Version) <> ABaseLfmVersion then
  begin
    AReason := 'stale LfmDocumentVersion ' + IntToStr(ABaseLfmVersion) +
      ' is behind ' + IntToStr(Int64(Document.Version)) +
      ' and was refused.';
    Exit(False);
  end;
  BeforeText := Document.Text;
  if not BuildWholeTextEdit(APath, BeforeText, UnicodeString(AAfterText),
    Document.Version, AEdit) then
  begin
    AReason := 'the prepared lfm is empty and was refused.';
    Exit;
  end;
  FLabel := ALabel;
  AReason := '';
  Result := True;
end;

function TTyDesignerTransaction.Commit(const APath, AAfterText: string;
  ABaseLfmVersion: Int64; const ALabel: string;
  out ANewVersion: QWord; out AReason: string): Boolean;
var
  Edit: TTyWorkspaceEdit;
  Stored: Integer;
begin
  ANewVersion := 0;
  Result := False;
  if not BuildEdit(APath, AAfterText, ABaseLfmVersion, ALabel, Edit,
    AReason) then
    Exit;
  if not CommitEdit(Edit, ALabel, AReason) then
    Exit(False);
  Stored := FStore.IndexOfPath(APath);
  if Stored >= 0 then
    ANewVersion := FStore.Documents[Stored].Version;
  Result := True;
end;

function TTyDesignerTransaction.CommitEdit(const AEdit: TTyWorkspaceEdit;
  const ALabel: string; out AReason: string): Boolean;
begin
  Result := False;
  if Length(AEdit.Files) = 0 then
  begin
    AReason := 'the workspace edit names no file and was refused.';
    Exit;
  end;
  if not FTransaction.Commit(AEdit, AReason) then
    Exit(False);
  FLabel := ALabel;
  Result := True;
end;

function TTyDesignerTransaction.Undo(out ARestoredVersion: QWord;
  out AReason: string): Boolean;
var
  Stored: Integer;
  Index: Integer;
begin
  ARestoredVersion := 0;
  Result := False;
  if not FTransaction.Undo(AReason) then
    Exit;
  if Assigned(FStore) then
    for Index := 0 to FStore.Count - 1 do
    begin
      Stored := Index;
      if Stored >= 0 then
        ARestoredVersion := FStore.Documents[Stored].Version;
    end;
  AReason := '';
  Result := True;
end;

end.
