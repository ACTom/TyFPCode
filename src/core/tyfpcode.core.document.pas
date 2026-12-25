unit tyfpcode.core.document;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.encodings;

type
  TTyLineEnding = (tleLf, tleCrLf, tleCr, tleMixed, tleNone);

  TTyDocument = class
  private
    FPath: string;
    FGivenText: UnicodeString;
    FText: UnicodeString;
    FVersion: QWord;
    FSavedVersion: QWord;
    FChosen: Boolean;
    FCoding: TTyTextCoding;
    FLineEnding: TTyLineEnding;
    FOriginalBytes: RawByteString;
    function BytesOf(const AText: UnicodeString): RawByteString;
    function GetEncoding: TTyTextEncoding;
    function GetModified: Boolean;
    function GetCanSave: Boolean;
    function SerializeText: RawByteString;
    procedure ReadBytes(const ABytes: RawByteString);
    procedure Take(const ABytes: RawByteString;
      const ACoding: TTyTextCoding);
    procedure LoadFromDisk;
    procedure WriteThrough;
    procedure WriteAtomically(const APath: string;
      const ABytes: RawByteString);
  public
    class function Load(const APath: string): TTyDocument;
    function ExternallyChanged: Boolean;
    procedure Reload;
    procedure DiscardAndReload;
    procedure ReplaceText(const AText: UnicodeString);
    function TookText(const AText: UnicodeString): Boolean;
    procedure Save;
    procedure SaveOverwritingExternalChanges;
    procedure SaveRecreatingMissingFile;
    procedure SaveAs(const APath: string);
    procedure SaveText(const AText: UnicodeString);
    function ReadAs(const ACoding: TTyTextCoding;
      out AReason: string): Boolean;
    procedure WriteAs(const ACoding: TTyTextCoding);
    procedure TakeBackCoding(const ACoding: TTyTextCoding; AChosen: Boolean;
      AVersion: QWord);
    procedure SetLineEnding(AEnding: TTyLineEnding);
    property Path: string read FPath;
    property Text: UnicodeString read FText;
    property Version: QWord read FVersion;
    property BaseBytes: RawByteString read FOriginalBytes;
    property Modified: Boolean read GetModified;
    property CanSave: Boolean read GetCanSave;
    property Coding: TTyTextCoding read FCoding;
    property CodingChosen: Boolean read FChosen;
    property Encoding: TTyTextEncoding read GetEncoding;
    property LineEnding: TTyLineEnding read FLineEnding;
  end;

resourcestring
  DocumentNotInCodingFormat = 'The file is not %s.';
  DocumentLostCharacterFormat = '%s has no character for "%s" in line %d. ' +
    'Save the file with another encoding.';

implementation

uses
  {$IFDEF WINDOWS}Windows{$ELSE}BaseUnix{$ENDIF};

type
  ETyDocumentError = class(Exception);

  TOwningHandleStream = class(THandleStream)
  public
    destructor Destroy; override;
  end;

var
  TempFileSerial: LongInt;

const
  {$IFDEF WINDOWS}
  MOVEFILE_WRITE_THROUGH_FLAG = $00000008;
  {$ENDIF}

destructor TOwningHandleStream.Destroy;
begin
  FileClose(Handle);
  inherited Destroy;
end;

function ReadAllBytes(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    if Stream.Size > High(Integer) then
      raise ETyDocumentError.Create('Document is too large');
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then
      Stream.ReadBuffer(Result[1], Length(Result));
  finally
    Stream.Free;
  end;
end;

function IsPlainAscii(const ABytes: RawByteString): Boolean;
var
  Index: Integer;
begin
  for Index := 1 to Length(ABytes) do
    if Ord(ABytes[Index]) > 127 then
      Exit(False);
  Result := True;
end;

function CharacterAt(const AText: UnicodeString; AOffset: Integer): string;
var
  Units: Integer;
begin
  Units := 1;
  if (Ord(AText[AOffset]) and $FC00 = $D800) and
    (AOffset < Length(AText)) then
    Units := 2;
  Result := UTF8Encode(Copy(AText, AOffset, Units));
end;

function LineAt(const AText: UnicodeString; AOffset: Integer): Integer;
var
  Index: Integer;
begin
  Result := 1;
  for Index := 1 to AOffset - 1 do
    if (AText[Index] = #10) or ((AText[Index] = #13) and
      (AText[Index + 1] <> #10)) then
      Inc(Result);
end;

function DetectLineEnding(const AText: UnicodeString): TTyLineEnding;
var
  I: Integer;
  HasLf, HasCrLf, HasCr: Boolean;
  KindCount: Integer;
begin
  HasLf := False;
  HasCrLf := False;
  HasCr := False;
  I := 1;
  while I <= Length(AText) do
  begin
    if AText[I] = #13 then
    begin
      if (I < Length(AText)) and (AText[I + 1] = #10) then
      begin
        HasCrLf := True;
        Inc(I, 2);
      end
      else
      begin
        HasCr := True;
        Inc(I);
      end;
    end
    else if AText[I] = #10 then
    begin
      HasLf := True;
      Inc(I);
    end
    else
      Inc(I);
  end;

  KindCount := Ord(HasLf) + Ord(HasCrLf) + Ord(HasCr);
  if KindCount = 0 then
    Exit(tleNone);
  if KindCount > 1 then
    Exit(tleMixed);
  if HasCrLf then
    Exit(tleCrLf);
  if HasCr then
    Exit(tleCr);
  Result := tleLf;
end;

function LineFeedsAs(const AText, AEnding: UnicodeString): UnicodeString;
var
  Left, LineFeeds, Run: SizeInt;
  Read, Write: PWideChar;
begin
  LineFeeds := 0;
  Read := PWideChar(AText);
  Left := Length(AText);
  Run := IndexWord(Read^, Left, 10);
  while Run >= 0 do
  begin
    Inc(LineFeeds);
    Inc(Read, Run + 1);
    Dec(Left, Run + 1);
    Run := IndexWord(Read^, Left, 10);
  end;
  if LineFeeds = 0 then
    Exit(AText);
  SetLength(Result, Length(AText) + LineFeeds * (Length(AEnding) - 1));
  Write := PWideChar(Result);
  Read := PWideChar(AText);
  Left := Length(AText);
  Run := IndexWord(Read^, Left, 10);
  while Run >= 0 do
  begin
    Move(Read^, Write^, Run * SizeOf(WideChar));
    Inc(Write, Run);
    Move(AEnding[1], Write^, Length(AEnding) * SizeOf(WideChar));
    Inc(Write, Length(AEnding));
    Inc(Read, Run + 1);
    Dec(Left, Run + 1);
    Run := IndexWord(Read^, Left, 10);
  end;
  Move(Read^, Write^, Left * SizeOf(WideChar));
end;

function ConvertLineEndings(const AText: UnicodeString;
  const ALineEnding: TTyLineEnding): UnicodeString;
var
  Changes, Endings: Integer;
  Ending: UnicodeString;
  Finish, Read, RunStart, Write: PWideChar;

  function EndingLengthAt(AAt: PWideChar): Integer;
  begin
    if (AAt^ = #13) and ((AAt + 1)^ = #10) then
      Result := 2
    else
      Result := Ord((AAt^ = #13) or (AAt^ = #10));
  end;

  procedure CopyRun;
  begin
    if Read > RunStart then
    begin
      Move(RunStart^, Write^, (Read - RunStart) * SizeOf(WideChar));
      Inc(Write, Read - RunStart);
    end;
  end;

var
  Found, Kept: Integer;
begin
  case ALineEnding of
    tleCrLf: Ending := #13#10;
    tleCr: Ending := #13;
  else
    Ending := #10;
  end;
  if AText = '' then
    Exit('');
  if IndexWord(AText[1], Length(AText), 13) < 0 then
  begin
    if Ending = #10 then
      Exit(AText);
    Exit(LineFeedsAs(AText, Ending));
  end;
  Changes := 0;
  Endings := 0;
  Kept := 0;
  Read := PWideChar(AText);
  Finish := Read + Length(AText);
  while Read < Finish do
    if Read^ > #13 then
    begin
      Inc(Read);
      Inc(Kept);
    end
    else
    begin
      Found := EndingLengthAt(Read);
      if Found = 0 then
      begin
        Inc(Read);
        Inc(Kept);
        Continue;
      end;
      Inc(Endings);
      if (Found <> Length(Ending)) or (Read^ <> Ending[1]) then
        Inc(Changes);
      Inc(Read, Found);
    end;
  if Changes = 0 then
    Exit(AText);
  SetLength(Result, Kept + Endings * Length(Ending));
  Write := PWideChar(Result);
  Read := PWideChar(AText);
  RunStart := Read;
  while Read < Finish do
  begin
    if Read^ > #13 then
      Found := 0
    else
      Found := EndingLengthAt(Read);
    if Found = 0 then
    begin
      Inc(Read);
      Continue;
    end;
    CopyRun;
    Move(Ending[1], Write^, Length(Ending) * SizeOf(WideChar));
    Inc(Write, Length(Ending));
    Inc(Read, Found);
    RunStart := Read;
  end;
  CopyRun;
end;

procedure TTyDocument.Take(const ABytes: RawByteString;
  const ACoding: TTyTextCoding);
begin
  FOriginalBytes := ABytes;
  FCoding := ACoding;
  FGivenText := '';
  if not TryDecodeText(ABytes, ACoding, FText) then
  begin
    FCoding := TextCoding(teUnsupported);
    FText := '';
  end;
  FLineEnding := DetectLineEnding(FText);
end;

function TTyDocument.ReadAs(const ACoding: TTyTextCoding;
  out AReason: string): Boolean;
var
  Decoded: UnicodeString;
begin
  AReason := '';
  Result := TryDecodeText(FOriginalBytes, ACoding, Decoded);
  if not Result then
  begin
    AReason := Format(DocumentNotInCodingFormat, [CodingTitle(ACoding)]);
    Exit;
  end;
  Take(FOriginalBytes, ACoding);
  FChosen := True;
  Inc(FVersion);
  FSavedVersion := FVersion;
end;

procedure TTyDocument.WriteAs(const ACoding: TTyTextCoding);
begin
  if FCoding.Encoding = teUnsupported then
    raise ETyDocumentError.Create('Unsupported document encoding is read-only');
  FChosen := True;
  if FCoding = ACoding then
    Exit;
  FCoding := ACoding;
  Inc(FVersion);
end;

procedure TTyDocument.TakeBackCoding(const ACoding: TTyTextCoding;
  AChosen: Boolean; AVersion: QWord);
begin
  FCoding := ACoding;
  FChosen := AChosen;
  FVersion := AVersion;
end;

procedure TTyDocument.SetLineEnding(AEnding: TTyLineEnding);
begin
  if FCoding.Encoding = teUnsupported then
    raise ETyDocumentError.Create('Unsupported document encoding is read-only');
  if (AEnding = FLineEnding) or (AEnding in [tleMixed, tleNone]) then
    Exit;
  FLineEnding := AEnding;
  FText := ConvertLineEndings(FText, AEnding);
  FGivenText := '';
  Inc(FVersion);
end;

class function TTyDocument.Load(const APath: string): TTyDocument;
begin
  Result := TTyDocument.Create;
  try
    Result.FPath := ExpandFileName(APath);
    Result.ReadBytes(ReadAllBytes(Result.FPath));
  except
    Result.Free;
    raise;
  end;
end;

procedure TTyDocument.ReadBytes(const ABytes: RawByteString);
var
  Found: TTyTextCoding;
  Decoded: UnicodeString;
begin
  Found := DetectCoding(ABytes, FallbackCodePage);
  if FChosen and ((Found.Encoding in [teCodePage, teUnsupported]) or
    ((Found.Encoding = teUtf8) and (IsPlainAscii(ABytes) or
    ((FCoding.Encoding = teCodePage) and (FOriginalBytes <> '') and
    (DetectCoding(FOriginalBytes, 0).Encoding = teUtf8) and
    not IsPlainAscii(FOriginalBytes))))) and
    TryKeepCoding(ABytes, FCoding, Decoded) then
    Found := FCoding;
  Take(ABytes, Found);
end;

function TTyDocument.GetEncoding: TTyTextEncoding;
begin
  Result := FCoding.Encoding;
end;

function TTyDocument.GetModified: Boolean;
begin
  Result := FVersion <> FSavedVersion;
end;

function TTyDocument.GetCanSave: Boolean;
begin
  Result := (FCoding.Encoding <> teUnsupported) and
    not (GetModified and (FLineEnding = tleMixed));
end;

procedure TTyDocument.Reload;
begin
  if GetModified then
    raise ETyDocumentError.Create('the document has unsaved changes: ' +
      FPath);
  LoadFromDisk;
end;

procedure TTyDocument.DiscardAndReload;
begin
  LoadFromDisk;
end;

procedure TTyDocument.LoadFromDisk;
begin
  ReadBytes(ReadAllBytes(FPath));
  Inc(FVersion);
  FSavedVersion := FVersion;
end;

procedure TTyDocument.ReplaceText(const AText: UnicodeString);
begin
  if FCoding.Encoding = teUnsupported then
    raise ETyDocumentError.Create('Unsupported document encoding is read-only');
  if FLineEnding = tleMixed then
    FText := AText
  else
    FText := ConvertLineEndings(AText, FLineEnding);
  FGivenText := AText;
  Inc(FVersion);
end;

function TTyDocument.TookText(const AText: UnicodeString): Boolean;
begin
  Result := (AText <> '') and (Pointer(AText) = Pointer(FGivenText));
end;

function TTyDocument.BytesOf(const AText: UnicodeString): RawByteString;
var
  LostAt: Integer;
begin
  if TryEncodeText(AText, FCoding, Result, LostAt) then
    Exit;
  raise ETyDocumentError.CreateFmt(DocumentLostCharacterFormat,
    [CodingTitle(FCoding), CharacterAt(AText, LostAt),
    LineAt(AText, LostAt)]);
end;

function TTyDocument.SerializeText: RawByteString;
begin
  if not GetCanSave then
    raise ETyDocumentError.Create('Document cannot be serialized without loss');
  Result := BytesOf(ConvertLineEndings(FText, FLineEnding));
end;

procedure TTyDocument.SaveText(const AText: UnicodeString);
begin
  if FCoding.Encoding = teUnsupported then
    raise ETyDocumentError.Create('Unsupported document encoding is read-only');
  if ExternallyChanged then
    raise ETyDocumentError.Create(
      'The file changed on disk since it was opened: ' + FPath);
  if FLineEnding = tleMixed then
    WriteAtomically(FPath, BytesOf(AText))
  else
    WriteAtomically(FPath, BytesOf(ConvertLineEndings(AText, FLineEnding)));
  LoadFromDisk;
end;

function NextSiblingTempPath(const ADestination: string): string;
var
  DirectoryName, FileName: string;
  Serial: LongInt;
begin
  DirectoryName := ExtractFileDir(ADestination);
  FileName := ExtractFileName(ADestination);
  Serial := InterlockedIncrement(TempFileSerial);
  Result := IncludeTrailingPathDelimiter(DirectoryName) + '.' + FileName +
    '.tyfpcode-' + IntToStr(GetProcessID) + '-' + IntToStr(Serial) + '.tmp';
end;

function CreateExclusiveSiblingTemp(const ADestination: string;
  out ATemporaryPath: string): TStream;
var
  Handle: THandle;
  ErrorCode: Integer;
  {$IFNDEF WINDOWS}
  TemporaryUtf8: UTF8String;
  {$ENDIF}
begin
  repeat
    ATemporaryPath := NextSiblingTempPath(ADestination);
    {$IFDEF WINDOWS}
    Handle := CreateFileW(PWideChar(UnicodeString(ATemporaryPath)),
      GENERIC_WRITE, 0, nil, CREATE_NEW, FILE_ATTRIBUTE_NORMAL, 0);
    if Handle <> INVALID_HANDLE_VALUE then
      Exit(TOwningHandleStream.Create(Handle));
    ErrorCode := GetLastOSError;
    if (ErrorCode <> ERROR_FILE_EXISTS) and
      (ErrorCode <> ERROR_ALREADY_EXISTS) then
      RaiseLastOSError(ErrorCode);
    {$ELSE}
    TemporaryUtf8 := UTF8Encode(UnicodeString(ATemporaryPath));
    Handle := fpOpen(TemporaryUtf8, O_WRONLY or O_CREAT or O_EXCL, &666);
    if Handle <> feInvalidHandle then
      Exit(TOwningHandleStream.Create(Handle));
    ErrorCode := fpGetErrNo;
    if ErrorCode <> ESysEEXIST then
      RaiseLastOSError(ErrorCode);
    {$ENDIF}
  until False;
end;

procedure ReplaceDestination(const ATemporaryPath, ADestination: string);
{$IFNDEF WINDOWS}
var
  TemporaryUtf8, DestinationUtf8: UTF8String;
{$ENDIF}
begin
  {$IFDEF WINDOWS}
  if not MoveFileExW(PWideChar(UnicodeString(ATemporaryPath)),
    PWideChar(UnicodeString(ADestination)),
    MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH_FLAG) then
    RaiseLastOSError;
  {$ELSE}
  TemporaryUtf8 := UTF8Encode(UnicodeString(ATemporaryPath));
  DestinationUtf8 := UTF8Encode(UnicodeString(ADestination));
  if fpRename(PChar(TemporaryUtf8), PChar(DestinationUtf8)) <> 0 then
    RaiseLastOSError;
  {$ENDIF}
end;

procedure TTyDocument.WriteAtomically(const APath: string;
  const ABytes: RawByteString);
var
  TemporaryPath: string;
  Stream: TStream;
begin
  Stream := CreateExclusiveSiblingTemp(APath, TemporaryPath);
  try
    try
      if Length(ABytes) > 0 then
        Stream.WriteBuffer(ABytes[1], Length(ABytes));
    finally
      Stream.Free;
    end;
    ReplaceDestination(TemporaryPath, APath);
  finally
    if FileExists(TemporaryPath) then
      SysUtils.DeleteFile(TemporaryPath);
  end;
end;

function TTyDocument.ExternallyChanged: Boolean;
var
  Stream: TFileStream;
  OnDisk: RawByteString;
begin
  Result := False;
  if FPath = '' then
    Exit;
  if not FileExists(FPath) then
    Exit(True);
  try
    Stream := TFileStream.Create(FPath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(OnDisk, Stream.Size);
      if Stream.Size > 0 then
        Stream.ReadBuffer(OnDisk[1], Stream.Size);
    finally
      Stream.Free;
    end;
  except
    Exit(True);
  end;
  Result := OnDisk <> FOriginalBytes;
end;

procedure TTyDocument.WriteThrough;
var
  BytesToWrite: RawByteString;
begin
  BytesToWrite := SerializeText;
  WriteAtomically(FPath, BytesToWrite);
  FOriginalBytes := BytesToWrite;
  FSavedVersion := FVersion;
end;

procedure TTyDocument.Save;
begin
  if not GetCanSave then
    raise ETyDocumentError.Create('Document is read-only');
  if not GetModified then
    Exit;
  if ExternallyChanged then
    raise ETyDocumentError.Create(
      'The file changed on disk since it was opened: ' + FPath);

  WriteThrough;
end;

procedure TTyDocument.SaveOverwritingExternalChanges;
begin
  if not GetCanSave then
    raise ETyDocumentError.Create('Document is read-only');
  if not GetModified then
    Exit;

  WriteThrough;
end;

procedure TTyDocument.SaveRecreatingMissingFile;
begin
  if not GetCanSave then
    raise ETyDocumentError.Create('Document is read-only');
  if not GetModified and FileExists(FPath) then
    Exit;

  WriteThrough;
end;

procedure TTyDocument.SaveAs(const APath: string);
var
  BytesToWrite: RawByteString;
  DestinationPath: string;
begin
  DestinationPath := ExpandFileName(APath);
  if not GetCanSave then
    raise ETyDocumentError.Create('Document is read-only');
  if SameFileName(DestinationPath, FPath) then
  begin
    Save;
    Exit;
  end;

  if GetModified then
    BytesToWrite := SerializeText
  else
    BytesToWrite := FOriginalBytes;
  WriteAtomically(DestinationPath, BytesToWrite);
  FPath := DestinationPath;
  FOriginalBytes := BytesToWrite;
  FSavedVersion := FVersion;
end;

end.
