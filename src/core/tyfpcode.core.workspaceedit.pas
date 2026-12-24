unit tyfpcode.core.workspaceedit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.document, tyfpcode.core.encodings, tyfpcode.core.documentstore;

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
    Result: UnicodeString;
    ResultBytes: RawByteString;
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
    function IsAsLeft(const ASnapshot: TTyWorkspaceEditSnapshot): Boolean;
    function StoredAt(const APath: string): Integer;
    procedure ApplyFile(const AFileEdit: TTyWorkspaceFileEdit);
    procedure PutBack(const ASnapshot: TTyWorkspaceEditSnapshot);
  public
    constructor Create(AStore: TTyDocumentStore);
    function Validate(const AEdit: TTyWorkspaceEdit;
      out AReason: string): Boolean;
    function Commit(const AEdit: TTyWorkspaceEdit;
      out AReason: string): Boolean;
    function Undo(out AReason: string): Boolean; overload;
    function Undo(out ALeft: TStringArray;
      out AReason: string): Boolean; overload;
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
  Held: TTyWorkspaceSpanEdits;

  procedure Order(AFirst, ALast: Integer);
  var
    Left, Middle, Right, Write: Integer;
  begin
    if ALast - AFirst < 1 then
      Exit;
    Middle := (AFirst + ALast) div 2;
    Order(AFirst, Middle);
    Order(Middle + 1, ALast);
    for Write := AFirst to ALast do
      Held[Write] := Result[Write];
    Left := AFirst;
    Right := Middle + 1;
    for Write := AFirst to ALast do
      if (Right > ALast) or ((Left <= Middle) and
        (Held[Left].Offset <= Held[Right].Offset)) then
      begin
        Result[Write] := Held[Left];
        Inc(Left);
      end
      else
      begin
        Result[Write] := Held[Right];
        Inc(Right);
      end;
  end;

var
  Index: Integer;
begin
  Result := nil;
  Held := nil;
  SetLength(Result, Length(ASpans));
  SetLength(Held, Length(ASpans));
  for Index := 0 to High(ASpans) do
    Result[Index] := ASpans[Index];
  Order(0, High(Result));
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

function SavedText(const APath: string): UnicodeString;
var
  Document: TTyDocument;
begin
  Result := '';
  if not FileExists(APath) then
    Exit;
  Document := TTyDocument.Load(APath);
  try
    Result := Document.Text;
  finally
    Document.Free;
  end;
end;

function SplicedText(const AText: UnicodeString;
  const ASpans: TTyWorkspaceSpanEdits): UnicodeString;
var
  Index, Read, Total, Write: Integer;

  procedure Take(const AFrom: UnicodeString; AStart, ALength: Integer);
  begin
    if ALength > 0 then
      Move(AFrom[AStart], Result[Write], ALength * SizeOf(WideChar));
    Inc(Write, ALength);
  end;

begin
  Total := System.Length(AText);
  for Index := 0 to High(ASpans) do
    Inc(Total, System.Length(ASpans[Index].Replacement) -
      ASpans[Index].Length);
  Result := '';
  SetLength(Result, Total);
  Read := 1;
  Write := 1;
  for Index := 0 to High(ASpans) do
  begin
    Take(AText, Read, ASpans[Index].Offset - Read);
    Take(ASpans[Index].Replacement, 1,
      System.Length(ASpans[Index].Replacement));
    Read := ASpans[Index].Offset + ASpans[Index].Length;
  end;
  Take(AText, Read, System.Length(AText) - Read + 1);
end;

procedure TTyWorkspaceEditTransaction.ApplyFile(
  const AFileEdit: TTyWorkspaceFileEdit);
var
  Document: TTyDocument;
  Reason: string;
  Snapshot: TTyWorkspaceEditSnapshot;
  Stored: Integer;
  Text: UnicodeString;
begin
  if not BaseTextFor(AFileEdit, Text, Reason) then
    raise EInOutError.Create(Reason);
  Snapshot := Default(TTyWorkspaceEditSnapshot);
  Snapshot.Path := AFileEdit.Path;
  Snapshot.Text := Text;
  Snapshot.HasBytes := ReadFileBytes(AFileEdit.Path,
    Snapshot.OriginalBytes);
  Stored := StoredAt(AFileEdit.Path);
  Text := SplicedText(Text, SortedSpans(AFileEdit.Spans));
  if Stored >= 0 then
  begin
    FStore.Documents[Stored].ReplaceText(Text);
    Snapshot.Result := FStore.Documents[Stored].Text;
  end
  else
  begin
    Document := TTyDocument.Load(AFileEdit.Path);
    try
      Document.SaveExactly(Text);
      Snapshot.ResultBytes := Document.BaseBytes;
    finally
      Document.Free;
    end;
  end;
  SetLength(FSnapshots, Length(FSnapshots) + 1);
  FSnapshots[High(FSnapshots)] := Snapshot;
end;

function TTyWorkspaceEditTransaction.StoredAt(const APath: string): Integer;
begin
  Result := -1;
  if Assigned(FStore) then
    Result := FStore.IndexOfPath(APath);
end;

function TTyWorkspaceEditTransaction.IsAsLeft(
  const ASnapshot: TTyWorkspaceEditSnapshot): Boolean;
var
  Bytes: RawByteString;
  Stored: Integer;
begin
  Stored := StoredAt(ASnapshot.Path);
  if Stored >= 0 then
    Result := (FStore.Documents[Stored].Text = ASnapshot.Result) or
      ((ASnapshot.ResultBytes <> '') and
      (FStore.Documents[Stored].BaseBytes = ASnapshot.ResultBytes) and
      not FStore.Documents[Stored].Modified)
  else if ASnapshot.ResultBytes <> '' then
    Result := ReadFileBytes(ASnapshot.Path, Bytes) and
      (Bytes = ASnapshot.ResultBytes)
  else
    Result := SavedText(ASnapshot.Path) = ASnapshot.Result;
end;

procedure TTyWorkspaceEditTransaction.PutBack(
  const ASnapshot: TTyWorkspaceEditSnapshot);
var
  Document: TTyDocument;
  Stored: Integer;
begin
  Stored := StoredAt(ASnapshot.Path);
  if Stored >= 0 then
    FStore.Documents[Stored].ReplaceText(ASnapshot.Text)
  else if ASnapshot.ResultBytes <> '' then
    WriteFileBytes(ASnapshot.Path, ASnapshot.OriginalBytes)
  else
  begin
    Document := TTyDocument.Load(ASnapshot.Path);
    try
      Document.SaveExactly(ASnapshot.Text);
    finally
      Document.Free;
    end;
  end;
end;

function TTyWorkspaceEditTransaction.Commit(
  const AEdit: TTyWorkspaceEdit; out AReason: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if not Validate(AEdit, AReason) then
    Exit(False);
  FSnapshots := nil;
  try
    for Index := 0 to High(AEdit.Files) do
      ApplyFile(AEdit.Files[Index]);
  except
    on E: Exception do
    begin
      AReason := 'The edit could not be applied: ' + E.Message;
      for Index := High(FSnapshots) downto 0 do
        PutBack(FSnapshots[Index]);
      FSnapshots := nil;
      Exit(False);
    end;
  end;
  FCommitted := True;
  AReason := '';
  Result := True;
end;

function TTyWorkspaceEditTransaction.Undo(out AReason: string): Boolean;
var
  Left: TStringArray;
begin
  Result := Undo(Left, AReason);
end;

function TTyWorkspaceEditTransaction.Undo(out ALeft: TStringArray;
  out AReason: string): Boolean;
var
  Index: Integer;
begin
  ALeft := nil;
  AReason := '';
  Result := FCommitted;
  if not Result then
  begin
    AReason := 'There is no committed edit to undo';
    Exit;
  end;
  for Index := 0 to High(FSnapshots) do
    if IsAsLeft(FSnapshots[Index]) then
      PutBack(FSnapshots[Index])
    else
      Insert(FSnapshots[Index].Path, ALeft, Length(ALeft));
  FSnapshots := nil;
  FCommitted := False;
end;

end.
