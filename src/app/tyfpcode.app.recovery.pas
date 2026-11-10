unit tyfpcode.app.recovery;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils, tyfpcode.core.documentstore, tyfpcode.core.journal;

const
  RecoveryMessageFileMissing =
    'The file this unsaved work belongs to is no longer on disk.';
  RecoveryMessageFileUnchanged =
    'The file is unchanged; this unsaved work can be recovered directly.';
  RecoveryMessageFileChanged =
    'The file changed on disk after this work was journalled.';
  RecoveryMessageIdentical =
    'This work is already saved; the journal outlived a clean save.';

resourcestring
  RecoveryDeltaMoreFormat = '%d unsaved lines more';
  RecoveryDeltaFewerFormat = '%d unsaved lines fewer';
  RecoveryDeltaSame = 'same line count';

type
  TTyRecoveryState = (trsFileMissing, trsFileUnchanged, trsFileChanged,
    trsIdentical);

  TTyRecoveryRow = record
    DocumentPath: string;
    JournalPath: string;
    WorkspaceId: string;
    SnapshotUnix: Int64;
    BaseSizeBytes: Int64;
    BaseStampUnix: Int64;
    DiskSizeBytes: Int64;
    DiskModifiedUnix: Int64;
    LineDelta: Integer;
    FirstDifferingLine: Integer;
    State: TTyRecoveryState;
    Text: UnicodeString;
    function NeedsAction: Boolean;
  end;

  TTyRecoveryRows = array of TTyRecoveryRow;

  TTyRecoveryModel = class
  private
    FRows: TTyRecoveryRows;
    function GetRow(AIndex: Integer): TTyRecoveryRow;
    function GetRowCount: Integer;
    procedure RemoveRow(AIndex: Integer);
  public
    function Discard(AIndex: Integer): Boolean;
    function Recover(AIndex: Integer; AStore: TTyDocumentStore): Boolean;
    function RowsArray: TTyRecoveryRows;
    function SaveElsewhere(AIndex: Integer;
      const ATargetPath: string): Boolean;
    procedure Scan(const AStateDirectory, AWorkspaceId: string);
    property RowCount: Integer read GetRowCount;
    property Rows[AIndex: Integer]: TTyRecoveryRow read GetRow; default;
  end;

function RecoveryStateMessage(AState: TTyRecoveryState): string;
function RecoveryDeltaText(ALineDelta: Integer): string;

implementation

uses
  DateUtils;

type
  TUnicodeLines = array of UnicodeString;

function TTyRecoveryRow.NeedsAction: Boolean;
begin
  Result := State <> trsIdentical;
end;

function RecoveryStateMessage(AState: TTyRecoveryState): string;
begin
  case AState of
    trsFileMissing: Result := RecoveryMessageFileMissing;
    trsFileUnchanged: Result := RecoveryMessageFileUnchanged;
    trsFileChanged: Result := RecoveryMessageFileChanged;
  else
    Result := RecoveryMessageIdentical;
  end;
end;

function RecoveryDeltaText(ALineDelta: Integer): string;
begin
  if ALineDelta > 0 then
    Exit(Format(RecoveryDeltaMoreFormat, [ALineDelta]));
  if ALineDelta < 0 then
    Exit(Format(RecoveryDeltaFewerFormat, [-ALineDelta]));
  Result := RecoveryDeltaSame;
end;

function ReadWholeFile(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  if not FileExists(APath) then
    Exit;
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  except
    on E: Exception do
      Exit;
  end;
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

function SplitTextLines(const AText: UnicodeString): TUnicodeLines;
var
  I, Start: Integer;

  procedure Append(const ALine: UnicodeString);
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := ALine;
  end;

begin
  SetLength(Result, 0);
  Start := 1;
  I := 1;
  while I <= Length(AText) do
  begin
    if (AText[I] = #13) or (AText[I] = #10) then
    begin
      Append(Copy(AText, Start, I - Start));
      if (AText[I] = #13) and (I < Length(AText)) and
        (AText[I + 1] = #10) then
        Inc(I);
      Inc(I);
      Start := I;
    end
    else
      Inc(I);
  end;
  if Start <= Length(AText) then
    Append(Copy(AText, Start, Length(AText) - Start + 1));
end;

procedure CompareTexts(const ALeft, ARight: UnicodeString;
  out ALineDelta, AFirstDiffering: Integer);
var
  I: Integer;
  Left, Right: TUnicodeLines;
begin
  Left := SplitTextLines(ALeft);
  Right := SplitTextLines(ARight);
  ALineDelta := Length(Left) - Length(Right);
  AFirstDiffering := 0;
  for I := 0 to High(Left) do
  begin
    if I > High(Right) then
    begin
      AFirstDiffering := I + 1;
      Exit;
    end;
    if Left[I] <> Right[I] then
    begin
      AFirstDiffering := I + 1;
      Exit;
    end;
  end;
  if Length(Right) > Length(Left) then
    AFirstDiffering := Length(Left) + 1;
end;

procedure TTyRecoveryModel.Scan(const AStateDirectory,
  AWorkspaceId: string);
var
  DiskBytes: RawByteString;
  DiskText: UnicodeString;
  Entries: TTyJournalEntries;
  I: Integer;
  Info: TSearchRec;
  Row: TTyRecoveryRow;
begin
  SetLength(FRows, 0);
  Entries := TTyJournalScan.Scan(AStateDirectory);
  for I := 0 to High(Entries) do
  begin
    Row := Default(TTyRecoveryRow);
    Row.DocumentPath := Entries[I].DocumentPath;
    Row.JournalPath := Entries[I].JournalPath;
    Row.WorkspaceId := AWorkspaceId;
    Row.SnapshotUnix := Entries[I].SnapshotUnix;
    Row.Text := Entries[I].Text;
    Row.BaseSizeBytes := Entries[I].BaseSizeBytes;
    Row.BaseStampUnix := Entries[I].BaseStampUnix;
    if not FileExists(Row.DocumentPath) then
      Row.State := trsFileMissing
    else
    begin
      if FindFirst(Row.DocumentPath, faAnyFile, Info) = 0 then
      begin
        Row.DiskSizeBytes := Info.Size;
        Row.DiskModifiedUnix := DateTimeToUnix(FileDateToDateTime(Info.Time));
        FindClose(Info);
      end;
      DiskBytes := ReadWholeFile(Row.DocumentPath);
      DiskText := UnicodeString(UTF8String(DiskBytes));
      CompareTexts(Row.Text, DiskText, Row.LineDelta,
        Row.FirstDifferingLine);
      if Row.Text = DiskText then
        Row.State := trsIdentical
      else if (Row.DiskSizeBytes = Row.BaseSizeBytes) and
        (Row.DiskModifiedUnix = Row.BaseStampUnix) then
        Row.State := trsFileUnchanged
      else
        Row.State := trsFileChanged;
    end;
    SetLength(FRows, Length(FRows) + 1);
    FRows[High(FRows)] := Row;
  end;
end;

function TTyRecoveryModel.GetRowCount: Integer;
begin
  Result := Length(FRows);
end;

function TTyRecoveryModel.RowsArray: TTyRecoveryRows;
begin
  Result := FRows;
end;

function TTyRecoveryModel.GetRow(AIndex: Integer): TTyRecoveryRow;
begin
  Result := Default(TTyRecoveryRow);
  if (AIndex < 0) or (AIndex >= Length(FRows)) then
    Exit;
  Result := FRows[AIndex];
end;

procedure TTyRecoveryModel.RemoveRow(AIndex: Integer);
var
  I: Integer;
begin
  for I := AIndex to High(FRows) - 1 do
    FRows[I] := FRows[I + 1];
  SetLength(FRows, Length(FRows) - 1);
end;

function TTyRecoveryModel.Recover(AIndex: Integer;
  AStore: TTyDocumentStore): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= Length(FRows)) then
    Exit;
  if not Assigned(AStore) then
    Exit;
  Index := AStore.IndexOfPath(FRows[AIndex].DocumentPath);
  if Index < 0 then
  begin
    try
      Index := AStore.Open(FRows[AIndex].DocumentPath);
    except
      on E: Exception do
        Exit;
    end;
  end;
  AStore[Index].ReplaceText(FRows[AIndex].Text);
  AStore.Activate(Index);
  if FileExists(FRows[AIndex].JournalPath) then
    SysUtils.DeleteFile(FRows[AIndex].JournalPath);
  RemoveRow(AIndex);
  Result := True;
end;

function TTyRecoveryModel.Discard(AIndex: Integer): Boolean;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= Length(FRows)) then
    Exit;
  if FileExists(FRows[AIndex].JournalPath) then
    SysUtils.DeleteFile(FRows[AIndex].JournalPath);
  RemoveRow(AIndex);
  Result := True;
end;

function TTyRecoveryModel.SaveElsewhere(AIndex: Integer;
  const ATargetPath: string): Boolean;
var
  Bytes: RawByteString;
  Stream: TFileStream;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= Length(FRows)) then
    Exit;
  if ATargetPath = '' then
    Exit;
  if SameText(ExpandFileName(ATargetPath),
    ExpandFileName(FRows[AIndex].DocumentPath)) then
    Exit;
  Bytes := RawByteString(UTF8String(FRows[AIndex].Text));
  try
    Stream := TFileStream.Create(ATargetPath, fmCreate);
  except
    on E: Exception do
      Exit;
  end;
  try
    if Length(Bytes) > 0 then
      Stream.WriteBuffer(Bytes[1], Length(Bytes));
  finally
    Stream.Free;
  end;
  Result := True;
end;

end.
