unit tyfpcode.core.journal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document;

const
  JournalFolderName = 'journal';
  JournalFileExtension = '.journal';
  JournalDebounceMs = QWord(2000);
  JournalSchemaLine = 'schema=1';
  JournalPathKey = 'path=';
  JournalSnapshotKey = 'snapshot=';
  JournalBaseSizeKey = 'basesize=';
  JournalBaseStampKey = 'basestamp=';
  JournalTextKey = 'text=';
  JournalLineCount = 6;

type
  TTyJournalEntry = record
    BaseSizeBytes: Int64;
    BaseStampUnix: Int64;
    DocumentPath: string;
    JournalPath: string;
    SnapshotUnix: Int64;
    Text: UnicodeString;
  end;

  TTyJournalEntries = array of TTyJournalEntry;

  TTyJournalScan = class
  public
    class function Scan(const AStateDirectory: string): TTyJournalEntries;
      static;
  end;

  TTyJournal = class
  private
    FFolder: string;
    FPendingDirty: array of Boolean;
    FPendingPaths: TStringList;
    FPendingSince: array of QWord;
    FPendingTexts: array of UnicodeString;
    function IndexOfPending(const APath: string): Integer;
    function JournalPathFor(const ADocumentPath: string): string;
    procedure WriteEntry(const ADocumentPath, AEncodedText: string);
  public
    constructor Create(const AStateDirectory: string);
    destructor Destroy; override;
    function PendingCount: Integer;
    procedure Discard(ADocument: TTyDocument);
    procedure Flush(ANowTicks: QWord);
    procedure NoteDocument(ADocument: TTyDocument);
  end;

function JournalNameForPath(const ADocumentPath: string): string;
procedure ObserveDiskBaseline(const APath: string;
  out ASizeBytes, AStampUnix: Int64);

implementation

uses
  DateUtils;

const
  Fnv1aOffsetBasis = QWord($CBF29CE484222325);
  Fnv1aPrime = QWord($00000100000001B3);
  HexDigits = '0123456789abcdef';

{$PUSH}{$Q-}{$R-}
function Fnv1a64(const AText: string): QWord;
var
  I: Integer;
begin
  Result := Fnv1aOffsetBasis;
  for I := 1 to Length(AText) do
  begin
    Result := Result xor QWord(Byte(AText[I]));
    Result := Result * Fnv1aPrime;
  end;
end;
{$POP}

function JournalNameForPath(const ADocumentPath: string): string;
begin
  Result := LowerCase(IntToHex(Int64(Fnv1a64(
    LowerCase(ExpandFileName(ADocumentPath)))), 16)) + JournalFileExtension;
end;

procedure ObserveDiskBaseline(const APath: string;
  out ASizeBytes, AStampUnix: Int64);
var
  Info: TSearchRec;
begin
  ASizeBytes := -1;
  AStampUnix := -1;
  if FindFirst(APath, faAnyFile, Info) <> 0 then
    Exit;
  try
    ASizeBytes := Info.Size;
    AStampUnix := DateTimeToUnix(FileDateToDateTime(Info.Time));
  finally
    FindClose(Info);
  end;
end;

function EncodeJournalText(const AText: UnicodeString): string;
var
  I: Integer;
  Source: UTF8String;
  Value: Byte;
begin
  Source := UTF8String(AText);
  SetLength(Result, Length(Source) * 2);
  for I := 1 to Length(Source) do
  begin
    Value := Byte(Source[I]);
    Result[I * 2 - 1] := HexDigits[(Value shr 4) + 1];
    Result[I * 2] := HexDigits[(Value and $0F) + 1];
  end;
end;

function DecodeHexDigit(AChar: Char; out AValue: Byte): Boolean;
begin
  Result := True;
  case AChar of
    '0'..'9': AValue := Ord(AChar) - Ord('0');
    'a'..'f': AValue := Ord(AChar) - Ord('a') + 10;
    'A'..'F': AValue := Ord(AChar) - Ord('A') + 10;
  else
    AValue := 0;
    Result := False;
  end;
end;

function TryDecodeJournalText(const AEncoded: string;
  out AText: UnicodeString): Boolean;
var
  Decoded: UTF8String;
  HighNibble, LowNibble: Byte;
  I: Integer;
begin
  AText := '';
  Result := (Length(AEncoded) mod 2) = 0;
  if not Result then
    Exit;
  SetLength(Decoded, Length(AEncoded) div 2);
  for I := 1 to Length(Decoded) do
  begin
    if not DecodeHexDigit(AEncoded[I * 2 - 1], HighNibble) or
      not DecodeHexDigit(AEncoded[I * 2], LowNibble) then
      Exit(False);
    Decoded[I] := AnsiChar((HighNibble shl 4) or LowNibble);
  end;
  AText := UnicodeString(Decoded);
end;

class function TTyJournalScan.Scan(
  const AStateDirectory: string): TTyJournalEntries;
var
  Entry: TTyJournalEntry;
  Folder: string;
  Info: TSearchRec;
  Lines: TStringList;
  Recognised: Boolean;
begin
  SetLength(Result, 0);
  if AStateDirectory = '' then
    Exit;
  Folder := IncludeTrailingPathDelimiter(
    IncludeTrailingPathDelimiter(AStateDirectory) + JournalFolderName);
  if not DirectoryExists(Folder) then
    Exit;
  if FindFirst(Folder + '*' + JournalFileExtension, faAnyFile, Info) <> 0 then
    Exit;
  try
    repeat
      if (Info.Attr and faDirectory) <> 0 then
        Continue;
      Entry := Default(TTyJournalEntry);
      Recognised := False;
      Lines := TStringList.Create;
      try
        try
          Lines.LoadFromFile(Folder + Info.Name);
          Recognised := (Lines.Count >= JournalLineCount) and
            (Lines[0] = JournalSchemaLine);
        except
          on E: Exception do
            Recognised := False;
        end;
        if Recognised then
        begin
          Entry.JournalPath := Folder + Info.Name;
          Entry.DocumentPath := Copy(Lines[1], Length(JournalPathKey) + 1,
            Length(Lines[1]));
          Entry.SnapshotUnix := StrToInt64Def(Copy(Lines[2],
            Length(JournalSnapshotKey) + 1, Length(Lines[2])), 0);
          Entry.BaseSizeBytes := StrToInt64Def(Copy(Lines[3],
            Length(JournalBaseSizeKey) + 1, Length(Lines[3])), -1);
          Entry.BaseStampUnix := StrToInt64Def(Copy(Lines[4],
            Length(JournalBaseStampKey) + 1, Length(Lines[4])), -1);
          Recognised := TryDecodeJournalText(Copy(Lines[5],
            Length(JournalTextKey) + 1, Length(Lines[5])), Entry.Text) and
            (Entry.DocumentPath <> '') and (Entry.SnapshotUnix > 0);
        end;
      finally
        Lines.Free;
      end;
      if Recognised then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Entry;
      end;
    until FindNext(Info) <> 0;
  finally
    FindClose(Info);
  end;
end;

constructor TTyJournal.Create(const AStateDirectory: string);
begin
  inherited Create;
  FFolder := IncludeTrailingPathDelimiter(
    IncludeTrailingPathDelimiter(AStateDirectory) + JournalFolderName);
  FPendingPaths := TStringList.Create;
end;

destructor TTyJournal.Destroy;
begin
  FPendingPaths.Free;
  SetLength(FPendingDirty, 0);
  SetLength(FPendingSince, 0);
  SetLength(FPendingTexts, 0);
  inherited Destroy;
end;

function TTyJournal.PendingCount: Integer;
begin
  Result := FPendingPaths.Count;
end;

function TTyJournal.IndexOfPending(const APath: string): Integer;
var
  I: Integer;
begin
  for I := 0 to FPendingPaths.Count - 1 do
    if SameText(FPendingPaths[I], APath) then
      Exit(I);
  Result := -1;
end;

function TTyJournal.JournalPathFor(const ADocumentPath: string): string;
begin
  Result := FFolder + JournalNameForPath(ADocumentPath);
end;

procedure TTyJournal.NoteDocument(ADocument: TTyDocument);
var
  Existing: Integer;
begin
  if not Assigned(ADocument) or (ADocument.Path = '') then
    Exit;
  Existing := IndexOfPending(ADocument.Path);
  if not ADocument.Modified then
  begin
    if Existing >= 0 then
      Discard(ADocument);
    Exit;
  end;
  if Existing < 0 then
  begin
    FPendingPaths.Add(ADocument.Path);
    Existing := FPendingPaths.Count - 1;
    SetLength(FPendingDirty, FPendingPaths.Count);
    SetLength(FPendingSince, FPendingPaths.Count);
    SetLength(FPendingTexts, FPendingPaths.Count);
    FPendingSince[Existing] := GetTickCount64;
    FPendingTexts[Existing] := ADocument.Text;
    FPendingDirty[Existing] := True;
    Exit;
  end;
  if FPendingTexts[Existing] = ADocument.Text then
    Exit;
  FPendingTexts[Existing] := ADocument.Text;
  FPendingDirty[Existing] := True;
end;

procedure TTyJournal.WriteEntry(const ADocumentPath, AEncodedText: string);
var
  BaseSizeBytes, BaseStampUnix: Int64;
  Lines: TStringList;
  TemporaryPath, Target: string;
begin
  if not ForceDirectories(FFolder) then
    RaiseLastOSError;
  Target := JournalPathFor(ADocumentPath);
  TemporaryPath := Target + '.new';
  ObserveDiskBaseline(ADocumentPath, BaseSizeBytes, BaseStampUnix);
  Lines := TStringList.Create;
  try
    Lines.Add(JournalSchemaLine);
    Lines.Add(JournalPathKey + ADocumentPath);
    Lines.Add(JournalSnapshotKey + IntToStr(DateTimeToUnix(Now)));
    Lines.Add(JournalBaseSizeKey + IntToStr(BaseSizeBytes));
    Lines.Add(JournalBaseStampKey + IntToStr(BaseStampUnix));
    Lines.Add(JournalTextKey + AEncodedText);
    if FileExists(TemporaryPath) then
      SysUtils.DeleteFile(TemporaryPath);
    Lines.SaveToFile(TemporaryPath);
  finally
    Lines.Free;
  end;
  if FileExists(Target) then
    SysUtils.DeleteFile(Target);
  if not RenameFile(TemporaryPath, Target) then
    RaiseLastOSError;
end;

procedure TTyJournal.Flush(ANowTicks: QWord);
var
  I: Integer;
begin
  for I := 0 to FPendingPaths.Count - 1 do
  begin
    if not FPendingDirty[I] then
      Continue;
    if ANowTicks < FPendingSince[I] + JournalDebounceMs then
      Continue;
    WriteEntry(FPendingPaths[I], EncodeJournalText(FPendingTexts[I]));
    FPendingDirty[I] := False;
    FPendingSince[I] := ANowTicks;
  end;
end;

procedure TTyJournal.Discard(ADocument: TTyDocument);
var
  Existing, I: Integer;
  Target: string;
begin
  if not Assigned(ADocument) or (ADocument.Path = '') then
    Exit;
  Target := JournalPathFor(ADocument.Path);
  if FileExists(Target) then
    SysUtils.DeleteFile(Target);
  Existing := IndexOfPending(ADocument.Path);
  if Existing < 0 then
    Exit;
  FPendingPaths.Delete(Existing);
  for I := Existing to FPendingPaths.Count - 1 do
  begin
    FPendingDirty[I] := FPendingDirty[I + 1];
    FPendingSince[I] := FPendingSince[I + 1];
    FPendingTexts[I] := FPendingTexts[I + 1];
  end;
  SetLength(FPendingDirty, FPendingPaths.Count);
  SetLength(FPendingSince, FPendingPaths.Count);
  SetLength(FPendingTexts, FPendingPaths.Count);
end;

end.
