unit tyfpcode.lang.rename;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.document, tyfpcode.core.encodings, tyfpcode.core.documentstore,
  tyfpcode.core.find, tyfpcode.core.workspaceedit,
  tyfpcode.lang.protocol;

type
  TTyRenameEditBuilder = class
  public
    class function BuildEdit(const AResponse: TTyLangResponse;
      const ANewName: UnicodeString; AStore: TTyDocumentStore;
      out AEdit: TTyWorkspaceEdit; out AReason: string): Boolean; static;
    class function ValidNewName(const ANewName: UnicodeString): Boolean;
      static;
  end;

implementation

function IsNameStart(AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= 'A') and (AChar <= 'Z')) or (AChar = '_');
end;

function IsNamePart(AChar: WideChar): Boolean;
begin
  Result := IsNameStart(AChar) or
    ((AChar >= '0') and (AChar <= '9'));
end;

function SameName(const AOne, AOther: UnicodeString): Boolean;
begin
  Result := WideSameText(AOne, AOther);
end;

class function TTyRenameEditBuilder.ValidNewName(
  const ANewName: UnicodeString): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if System.Length(ANewName) = 0 then
    Exit;
  if not IsNameStart(ANewName[1]) then
    Exit;
  for Index := 2 to System.Length(ANewName) do
    if not IsNamePart(ANewName[Index]) then
      Exit;
  Result := True;
end;

function BaseTextFor(const APath: string; AStore: TTyDocumentStore;
  out AText: UnicodeString; out AVersion: QWord;
  out AReason: string): Boolean;
var
  Document: TTyDocument;
  Stored: Integer;
begin
  Result := False;
  if Assigned(AStore) then
  begin
    Stored := AStore.IndexOfPath(APath);
    if Stored >= 0 then
    begin
      AText := AStore.Documents[Stored].Text;
      AVersion := AStore.Documents[Stored].Version;
      AReason := '';
      Exit(True);
    end;
  end;
  if not FileExists(APath) then
  begin
    AReason := 'An occurrence names a file that was not found: ' + APath;
    Exit(False);
  end;
  try
    Document := TTyDocument.Load(APath);
  except
    on E: Exception do
    begin
      AReason := 'An occurrence names a file that was not found: ' + APath;
      Exit(False);
    end;
  end;
  try
    if Document.Encoding = teUnsupported then
    begin
      AReason := 'An occurrence names a file with an unsupported encoding: ' +
        APath;
      Exit(False);
    end;
    AText := Document.Text;
    AVersion := 0;
  finally
    Document.Free;
  end;
  AReason := '';
  Result := True;
end;

function IndexOfEditFile(const AEdit: TTyWorkspaceEdit;
  const APath: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(AEdit.Files) do
    if SameFileName(AEdit.Files[Index].Path, APath) then
      Exit(Index);
  Result := -1;
end;

class function TTyRenameEditBuilder.BuildEdit(
  const AResponse: TTyLangResponse; const ANewName: UnicodeString;
  AStore: TTyDocumentStore; out AEdit: TTyWorkspaceEdit;
  out AReason: string): Boolean;
var
  FileIndex: Integer;
  Index: Integer;
  OldName: UnicodeString;
  Offset: Integer;
  Span: TTyWorkspaceSpanEdit;
  Text: UnicodeString;
  Version: QWord;
begin
  AEdit := Default(TTyWorkspaceEdit);
  Result := False;
  if AResponse.Outcome <> loOk then
  begin
    AReason := AResponse.Reason;
    if AReason = '' then
      AReason := 'The rename produced no occurrences';
    Exit(False);
  end;
  if AResponse.SearchedCount = 0 then
  begin
    AReason := 'The rename cannot commit because nothing was searched';
    Exit(False);
  end;
  if not ValidNewName(ANewName) then
  begin
    AReason := 'The replacement is not a valid Pascal identifier';
    Exit(False);
  end;
  OldName := '';
  for Index := 0 to High(AResponse.Items) do
  begin
    if AResponse.Items[Index].Length <= 0 then
    begin
      AReason := 'An occurrence without a span refuses the rename: ' +
        AResponse.Items[Index].Path;
      Exit(False);
    end;
    if not BaseTextFor(AResponse.Items[Index].Path, AStore, Text, Version,
      AReason) then
      Exit(False);
    Offset := OffsetForPosition(Text, AResponse.Items[Index].Line,
      AResponse.Items[Index].Column);
    if (Offset < 1) or (Offset + AResponse.Items[Index].Length - 1 >
      System.Length(Text)) then
    begin
      AReason := 'An occurrence reaches outside its file: ' +
        AResponse.Items[Index].Path;
      Exit(False);
    end;
    FileIndex := IndexOfEditFile(AEdit, AResponse.Items[Index].Path);
    if FileIndex < 0 then
    begin
      SetLength(AEdit.Files, Length(AEdit.Files) + 1);
      FileIndex := High(AEdit.Files);
      AEdit.Files[FileIndex].Path := AResponse.Items[Index].Path;
      AEdit.Files[FileIndex].BaseVersion := Version;
    end;
    Span.Offset := Offset;
    Span.Length := AResponse.Items[Index].Length;
    Span.ExpectedText := Copy(Text, Offset, AResponse.Items[Index].Length);
    if OldName = '' then
      OldName := Span.ExpectedText;
    if not ValidNewName(Span.ExpectedText) or
      not SameName(Span.ExpectedText, OldName) then
    begin
      AReason := 'An occurrence does not hold the name: ' +
        AResponse.Items[Index].Path;
      Exit(False);
    end;
    Span.Replacement := ANewName;
    SetLength(AEdit.Files[FileIndex].Spans,
      Length(AEdit.Files[FileIndex].Spans) + 1);
    AEdit.Files[FileIndex].Spans[High(AEdit.Files[FileIndex].Spans)] :=
      Span;
  end;
  AReason := '';
  Result := True;
end;

end.
