unit tyfpcode.multiview.reconcile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document;

type
  TTyReconcileStatus = (rsMerged, rsConflict, rsCancelled);

  TTyReconcileHunk = record
    Reason: UnicodeString;
    Line: Integer;
    Base: UnicodeString;
    Local: UnicodeString;
    Remote: UnicodeString;
  end;

  TTyReconcileHunks = array of TTyReconcileHunk;

  TTyReconcileResult = record
    Status: TTyReconcileStatus;
    MergedText: UnicodeString;
    Hunks: TTyReconcileHunks;
  end;

  TTyReconciler = class
  public
    function Reconcile(ADocument: TTyDocument;
      const ABaseBytes: RawByteString;
      const ARemoteBytes: RawByteString): TTyReconcileResult;
    function ReconcileTexts(const ABase: UnicodeString;
      const ALocal: UnicodeString;
      const ARemote: UnicodeString): TTyReconcileResult;
    function Cancel: TTyReconcileResult;
    function NeedsReconciliation(ADocument: TTyDocument): Boolean;
    procedure Commit(ADocument: TTyDocument;
      const AResult: TTyReconcileResult);
  end;

type
  ETyReconcileError = class(Exception);

  TTyTextLines = array of UnicodeString;

implementation

function NormalizeEndings(const AText: UnicodeString): UnicodeString;
var
  ReadIndex, WriteIndex: Integer;
begin
  Result := '';
  if Length(AText) = 0 then
    Exit;
  SetLength(Result, Length(AText));
  ReadIndex := 1;
  WriteIndex := 1;
  while ReadIndex <= Length(AText) do
  begin
    if AText[ReadIndex] = #13 then
    begin
      Result[WriteIndex] := #10;
      Inc(WriteIndex);
      Inc(ReadIndex);
      if (ReadIndex <= Length(AText)) and (AText[ReadIndex] = #10) then
        Inc(ReadIndex);
    end
    else
    begin
      Result[WriteIndex] := AText[ReadIndex];
      Inc(WriteIndex);
      Inc(ReadIndex);
    end;
  end;
  SetLength(Result, WriteIndex - 1);
end;

function SplitLines(const AText: UnicodeString): TTyTextLines;
var
  Cursor, Start: Integer;
  LineText: UnicodeString;
begin
  Result := nil;
  if AText = '' then
    Exit;
  Start := 1;
  for Cursor := 1 to Length(AText) + 1 do
    if (Cursor > Length(AText)) or (AText[Cursor] = #10) then
    begin
      if (Cursor > Length(AText)) and (Cursor = Start) then
        Break;
      LineText := Copy(AText, Start, Cursor - Start);
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := LineText;
      Start := Cursor + 1;
    end;
end;

function JoinLines(const ALines: TTyTextLines): UnicodeString;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ALines) do
    Result := Result + ALines[Index] + #10;
end;

function DecodeSide(const ABytes: RawByteString): UnicodeString;
var
  Payload: RawByteString;
  Utf8Payload: UTF8String;
begin
  Payload := ABytes;
  if (Length(Payload) >= 3) and (Ord(Payload[1]) = $EF) and
    (Ord(Payload[2]) = $BB) and (Ord(Payload[3]) = $BF) then
    Payload := Copy(Payload, 4, MaxInt);
  Utf8Payload := UTF8String(Payload);
  Result := NormalizeEndings(UTF8Decode(Utf8Payload));
end;

function LineAt(const ALines: TTyTextLines;
  AIndex: Integer): UnicodeString;
begin
  if AIndex <= High(ALines) then
    Result := ALines[AIndex]
  else
    Result := '';
end;

procedure AppendLine(var ALines: TTyTextLines; const ALine: UnicodeString);
begin
  SetLength(ALines, Length(ALines) + 1);
  ALines[High(ALines)] := ALine;
end;

function SidesEqual(APresentA: Boolean; const ATextA: UnicodeString;
  APresentB: Boolean; const ATextB: UnicodeString): Boolean;
begin
  if APresentA <> APresentB then
    Exit(False);
  if not APresentA then
    Exit(True);
  Result := ATextA = ATextB;
end;

function TTyReconciler.Reconcile(ADocument: TTyDocument;
  const ABaseBytes: RawByteString;
  const ARemoteBytes: RawByteString): TTyReconcileResult;
begin
  Result := ReconcileTexts(DecodeSide(ABaseBytes),
    NormalizeEndings(ADocument.Text), DecodeSide(ARemoteBytes));
end;

function TTyReconciler.ReconcileTexts(const ABase: UnicodeString;
  const ALocal: UnicodeString;
  const ARemote: UnicodeString): TTyReconcileResult;
var
  BaseLines, LocalLines, RemoteLines, MergedLines: TTyTextLines;
  BasePresent, LocalPresent, RemotePresent: Boolean;
  Hunk: TTyReconcileHunk;
  LineIndex, LineCount: Integer;
begin
  BaseLines := SplitLines(NormalizeEndings(ABase));
  LocalLines := SplitLines(NormalizeEndings(ALocal));
  RemoteLines := SplitLines(NormalizeEndings(ARemote));
  MergedLines := nil;
  Result.Status := rsMerged;
  Result.MergedText := '';
  Result.Hunks := nil;
  LineCount := Length(BaseLines);
  if Length(LocalLines) > LineCount then
    LineCount := Length(LocalLines);
  if Length(RemoteLines) > LineCount then
    LineCount := Length(RemoteLines);
  for LineIndex := 0 to LineCount - 1 do
  begin
    BasePresent := LineIndex <= High(BaseLines);
    LocalPresent := LineIndex <= High(LocalLines);
    RemotePresent := LineIndex <= High(RemoteLines);
    if SidesEqual(LocalPresent, LineAt(LocalLines, LineIndex),
      RemotePresent, LineAt(RemoteLines, LineIndex)) then
    begin
      if LocalPresent then
        AppendLine(MergedLines, LocalLines[LineIndex]);
      Continue;
    end;
    if SidesEqual(BasePresent, LineAt(BaseLines, LineIndex),
      LocalPresent, LineAt(LocalLines, LineIndex)) then
    begin
      if RemotePresent then
        AppendLine(MergedLines, RemoteLines[LineIndex]);
      Continue;
    end;
    if SidesEqual(BasePresent, LineAt(BaseLines, LineIndex),
      RemotePresent, LineAt(RemoteLines, LineIndex)) then
    begin
      if LocalPresent then
        AppendLine(MergedLines, LocalLines[LineIndex]);
      Continue;
    end;
    Hunk.Reason := 'overlapping-edit';
    Hunk.Line := LineIndex + 1;
    Hunk.Base := LineAt(BaseLines, LineIndex);
    Hunk.Local := LineAt(LocalLines, LineIndex);
    Hunk.Remote := LineAt(RemoteLines, LineIndex);
    SetLength(Result.Hunks, Length(Result.Hunks) + 1);
    Result.Hunks[High(Result.Hunks)] := Hunk;
  end;
  if Length(Result.Hunks) > 0 then
  begin
    Result.Status := rsConflict;
    Exit;
  end;
  Result.MergedText := JoinLines(MergedLines);
end;

function TTyReconciler.Cancel: TTyReconcileResult;
begin
  Result.Status := rsCancelled;
  Result.MergedText := '';
  Result.Hunks := nil;
end;

function TTyReconciler.NeedsReconciliation(ADocument: TTyDocument): Boolean;
begin
  Result := ADocument.Modified and ADocument.ExternallyChanged;
end;

procedure TTyReconciler.Commit(ADocument: TTyDocument;
  const AResult: TTyReconcileResult);
begin
  if AResult.Status <> rsMerged then
    raise ETyReconcileError.Create(
      'the reconciliation has no merged text to commit');
  ADocument.ReplaceText(AResult.MergedText);
  ADocument.SaveOverwritingExternalChanges;
end;

end.
