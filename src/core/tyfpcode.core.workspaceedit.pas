unit tyfpcode.core.workspaceedit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.document, tyfpcode.core.documentstore;

type
  TTyWorkspaceSpanEdit = record
    Offset: Integer;
    Length: Integer;
    ExpectedText: UnicodeString;
    Replacement: UnicodeString;
  end;

  TTyWorkspaceSpanEdits = array of TTyWorkspaceSpanEdit;

  TTyWorkspaceFileEdit = record
    Path: string;
    BaseVersion: QWord;
    Spans: array of TTyWorkspaceSpanEdit;
  end;

  TTyWorkspaceFileEdits = array of TTyWorkspaceFileEdit;

  TTyWorkspaceEdit = record
    Files: TTyWorkspaceFileEdits;
  end;

  TTyWorkspaceEditSnapshot = record
    Path: string;
    Text: UnicodeString;
    OriginalBytes: RawByteString;
    HasBytes: Boolean;
  end;

  TTyWorkspaceEditTransaction = class
  private
    FCommitted: Boolean;
    FSnapshots: array of TTyWorkspaceEditSnapshot;
    FStore: TTyDocumentStore;
    function BaseTextFor(const AFileEdit: TTyWorkspaceFileEdit;
      out AText: UnicodeString; out AReason: string): Boolean;
    function ValidateFile(const AFileEdit: TTyWorkspaceFileEdit;
      out AReason: string): Boolean;
    procedure TakeSnapshot(const APath: string; const AText: UnicodeString);
  public
    constructor Create(AStore: TTyDocumentStore);
    function Validate(const AEdit: TTyWorkspaceEdit;
      out AReason: string): Boolean;
    function Commit(const AEdit: TTyWorkspaceEdit;
      out AReason: string): Boolean;
    function Undo(out AReason: string): Boolean;
    property Committed: Boolean read FCommitted;
  end;

implementation

constructor TTyWorkspaceEditTransaction.Create(AStore: TTyDocumentStore);
begin
  inherited Create;
  FStore := AStore;
end;

function ReadFileBytes(const APath: string; out ABytes: RawByteString
  ): Boolean;
var
  Stream: TFileStream;
begin
  Result := False;
  ABytes := '';
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  except
    on E: Exception do
      Exit(False);
  end;
  try
    SetLength(ABytes, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(ABytes[1], Stream.Size);
  finally
    Stream.Free;
  end;
  Result := True;
end;

procedure WriteFileBytes(const APath: string;
  const ABytes: RawByteString);
var
  Stream: TFileStream;
  Temporary: string;
begin
  Temporary := APath + '.new';
  Stream := TFileStream.Create(Temporary, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
  if FileExists(APath) then
    SysUtils.DeleteFile(APath);
  if not RenameFile(Temporary, APath) then
    raise EInOutError.Create('The file could not be replaced');
end;

function SortedSpans(const ASpans: array of TTyWorkspaceSpanEdit
  ): TTyWorkspaceSpanEdits;
var
  Held: TTyWorkspaceSpanEdit;
  Index, Taken: Integer;
begin
  Result := nil;
  SetLength(Result, Length(ASpans));
  for Index := 0 to High(ASpans) do
    Result[Index] := ASpans[Index];
  for Taken := 1 to High(Result) do
  begin
    Held := Result[Taken];
    Index := Taken;
    while (Index > 0) and (Held.Offset < Result[Index - 1].Offset) do
    begin
      Result[Index] := Result[Index - 1];
      Dec(Index);
    end;
    Result[Index] := Held;
  end;
end;

function TTyWorkspaceEditTransaction.BaseTextFor(
  const AFileEdit: TTyWorkspaceFileEdit; out AText: UnicodeString;
  out AReason: string): Boolean;
var
  Document: TTyDocument;
  Stored: Integer;
begin
  Result := False;
  if Assigned(FStore) then
  begin
    Stored := FStore.IndexOfPath(AFileEdit.Path);
    if Stored >= 0 then
    begin
      if FStore.Documents[Stored].Version <> AFileEdit.BaseVersion then
      begin
        AReason := 'The file changed since the edit was computed: ' +
          AFileEdit.Path;
        Exit(False);
      end;
      AText := FStore.Documents[Stored].Text;
      AReason := '';
      Exit(True);
    end;
  end;
  if not FileExists(AFileEdit.Path) then
  begin
    AReason := 'The edit names a file that was not found: ' +
      AFileEdit.Path;
    Exit(False);
  end;
  try
    Document := TTyDocument.Load(AFileEdit.Path);
  except
    on E: Exception do
    begin
      AReason := 'The edit names a file that was not found: ' +
        AFileEdit.Path;
      Exit(False);
    end;
  end;
  try
    if Document.Encoding = teUnsupported then
    begin
      AReason := 'The edit names a file with an unsupported encoding: ' +
        AFileEdit.Path;
      Exit(False);
    end;
    AText := Document.Text;
  finally
    Document.Free;
  end;
  AReason := '';
  Result := True;
end;

function TTyWorkspaceEditTransaction.ValidateFile(
  const AFileEdit: TTyWorkspaceFileEdit; out AReason: string): Boolean;
var
  Index: Integer;
  Ordered: TTyWorkspaceSpanEdits;
  Text: UnicodeString;
begin
  Result := False;
  if not BaseTextFor(AFileEdit, Text, AReason) then
    Exit(False);
  Ordered := SortedSpans(AFileEdit.Spans);
  for Index := 0 to High(Ordered) do
  begin
    if Ordered[Index].Length <= 0 then
    begin
      AReason := 'The edit names an empty span in file: ' +
        AFileEdit.Path;
      Exit(False);
    end;
    if (Ordered[Index].Offset < 1) or
      (Ordered[Index].Offset + Ordered[Index].Length - 1 >
        System.Length(Text)) then
    begin
      AReason := 'The edit reaches outside the file: ' + AFileEdit.Path;
      Exit(False);
    end;
    if Copy(Text, Ordered[Index].Offset, Ordered[Index].Length) <>
      Ordered[Index].ExpectedText then
    begin
      AReason := 'The edit no longer matches the file: ' + AFileEdit.Path;
      Exit(False);
    end;
    if (Index > 0) and (Ordered[Index].Offset <
      Ordered[Index - 1].Offset + Ordered[Index - 1].Length) then
    begin
      AReason := 'The edits overlap in file: ' + AFileEdit.Path;
      Exit(False);
    end;
  end;
  AReason := '';
  Result := True;
end;

function TTyWorkspaceEditTransaction.Validate(
  const AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(AEdit.Files) do
    if not ValidateFile(AEdit.Files[Index], AReason) then
      Exit(False);
  AReason := '';
  Result := True;
end;

procedure TTyWorkspaceEditTransaction.TakeSnapshot(const APath: string;
  const AText: UnicodeString);
var
  Snapshot: TTyWorkspaceEditSnapshot;
begin
  Snapshot.Path := APath;
  Snapshot.Text := AText;
  Snapshot.HasBytes := ReadFileBytes(APath, Snapshot.OriginalBytes);
  if not Snapshot.HasBytes then
    Snapshot.OriginalBytes := '';
  SetLength(FSnapshots, Length(FSnapshots) + 1);
  FSnapshots[High(FSnapshots)] := Snapshot;
end;

function SplicedText(const AText: UnicodeString;
  const ASpans: TTyWorkspaceSpanEdits): UnicodeString;
var
  Index: Integer;
begin
  Result := AText;
  for Index := High(ASpans) downto 0 do
    Result := Copy(Result, 1, ASpans[Index].Offset - 1) +
      ASpans[Index].Replacement +
      Copy(Result, ASpans[Index].Offset + ASpans[Index].Length,
        System.Length(Result) - ASpans[Index].Offset -
        ASpans[Index].Length + 1);
end;

function TTyWorkspaceEditTransaction.Commit(
  const AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
var
  Document: TTyDocument;
  Index: Integer;
  Stored: Integer;
  Text: UnicodeString;
begin
  Result := False;
  if not Validate(AEdit, AReason) then
    Exit(False);
  try
    for Index := 0 to High(AEdit.Files) do
    begin
      if not BaseTextFor(AEdit.Files[Index], Text, AReason) then
        Exit(False);
      TakeSnapshot(AEdit.Files[Index].Path, Text);
      Stored := -1;
      if Assigned(FStore) then
        Stored := FStore.IndexOfPath(AEdit.Files[Index].Path);
      if Stored >= 0 then
        FStore.Documents[Stored].ReplaceText(
          SplicedText(Text, SortedSpans(AEdit.Files[Index].Spans)))
      else
      begin
        Document := TTyDocument.Load(AEdit.Files[Index].Path);
        try
          Document.ReplaceText(
            SplicedText(Text, SortedSpans(AEdit.Files[Index].Spans)));
          Document.Save;
        finally
          Document.Free;
        end;
      end;
    end;
  except
    on E: Exception do
    begin
      AReason := 'The edit could not be applied: ' + E.Message;
      Exit(False);
    end;
  end;
  FCommitted := True;
  AReason := '';
  Result := True;
end;

function TTyWorkspaceEditTransaction.Undo(out AReason: string): Boolean;
var
  Index: Integer;
  Stored: Integer;
begin
  Result := False;
  if not FCommitted then
  begin
    AReason := 'There is no committed edit to undo';
    Exit(False);
  end;
  for Index := 0 to High(FSnapshots) do
  begin
    Stored := -1;
    if Assigned(FStore) then
      Stored := FStore.IndexOfPath(FSnapshots[Index].Path);
    if Stored >= 0 then
      FStore.Documents[Stored].ReplaceText(FSnapshots[Index].Text)
    else if FSnapshots[Index].HasBytes then
      WriteFileBytes(FSnapshots[Index].Path,
        FSnapshots[Index].OriginalBytes)
    else
      WriteFileBytes(FSnapshots[Index].Path,
        RawByteString(UTF8Encode(FSnapshots[Index].Text)));
  end;
  SetLength(FSnapshots, 0);
  FCommitted := False;
  AReason := '';
  Result := True;
end;

end.
