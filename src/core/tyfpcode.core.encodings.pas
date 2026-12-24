unit tyfpcode.core.encodings;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils;

type
  TTyTextEncoding = (teUtf8, teUtf8Bom, teUnsupported, teUtf16Le, teUtf16Be,
    teCodePage);

  TTyTextCoding = record
    Encoding: TTyTextEncoding;
    CodePage: Word;
    class operator = (const ALeft, ARight: TTyTextCoding): Boolean;
  end;

  TTyTextCodings = array of TTyTextCoding;

const
  CodePageGb18030 = 54936;
  CodePageGbk = 936;
  CodePageAscii = 20127;

function TextCoding(AEncoding: TTyTextEncoding;
  ACodePage: Word = 0): TTyTextCoding;
function SystemCodePage: Word;
function FallbackCodePage: Word;
procedure SetFallbackCodePage(ACodePage: Word);
function DetectCoding(const ABytes: RawByteString;
  ACodePage: Word): TTyTextCoding;
function TryDecodeText(const ABytes: RawByteString;
  const ACoding: TTyTextCoding; out AText: UnicodeString): Boolean;
function TryKeepCoding(const ABytes: RawByteString;
  const ACoding: TTyTextCoding; out AText: UnicodeString): Boolean;
function TryEncodeText(const AText: UnicodeString;
  const ACoding: TTyTextCoding; out ABytes: RawByteString;
  out ALostAt: Integer): Boolean;
function CodingTitle(const ACoding: TTyTextCoding): string;
function CodingId(const ACoding: TTyTextCoding): string;
function TryCodingFromId(const AId: string;
  out ACoding: TTyTextCoding): Boolean;
function OfferedCodings: TTyTextCodings;

resourcestring
  CodingReadOnlyTitle = 'Binary';
  CodingUtf8Title = 'UTF-8';
  CodingUtf8BomTitle = 'UTF-8 BOM';
  CodingUtf16LeTitle = 'UTF-16 LE';
  CodingUtf16BeTitle = 'UTF-16 BE';
  CodingPageFormat = 'Code page %d';

implementation

{$IFDEF WINDOWS}
uses
  Windows;
{$ENDIF}

type
  TTyNamedCodePage = record
    Page: Word;
    Title: string;
  end;

const
  NamedCodePages: array[0..18] of TTyNamedCodePage = (
    (Page: 936; Title: 'GBK'),
    (Page: 54936; Title: 'GB18030'),
    (Page: 950; Title: 'Big5'),
    (Page: 932; Title: 'Shift-JIS'),
    (Page: 949; Title: 'EUC-KR'),
    (Page: 1250; Title: 'Windows-1250'),
    (Page: 1251; Title: 'Windows-1251'),
    (Page: 1252; Title: 'Windows-1252'),
    (Page: 1253; Title: 'Windows-1253'),
    (Page: 1254; Title: 'Windows-1254'),
    (Page: 1255; Title: 'Windows-1255'),
    (Page: 1256; Title: 'Windows-1256'),
    (Page: 1257; Title: 'Windows-1257'),
    (Page: 1258; Title: 'Windows-1258'),
    (Page: 874; Title: 'Windows-874'),
    (Page: 28591; Title: 'ISO 8859-1'),
    (Page: 28605; Title: 'ISO 8859-15'),
    (Page: 20866; Title: 'KOI8-R'),
    (Page: 866; Title: 'DOS 866'));
  CodePagePrefix = 'cp';
  Utf8Id = 'utf-8';
  Utf8BomId = 'utf-8-bom';
  Utf16LeId = 'utf-16le';
  Utf16BeId = 'utf-16be';
  WesternCodePage = 1252;
  Utf8Mark = #$EF#$BB#$BF;
  Utf16LeMark = #$FF#$FE;
  Utf16BeMark = #$FE#$FF;

var
  ChosenFallback: Word = 0;

class operator TTyTextCoding.= (const ALeft,
  ARight: TTyTextCoding): Boolean;
begin
  Result := (ALeft.Encoding = ARight.Encoding) and
    ((ALeft.Encoding <> teCodePage) or (ALeft.CodePage = ARight.CodePage));
end;

function TextCoding(AEncoding: TTyTextEncoding;
  ACodePage: Word): TTyTextCoding;
begin
  Result.Encoding := AEncoding;
  Result.CodePage := ACodePage;
end;

function SystemCodePage: Word;
begin
  {$IFDEF WINDOWS}
  Result := GetACP;
  if Result = CP_UTF8 then
    Result := WesternCodePage;
  {$ELSE}
  Result := WesternCodePage;
  {$ENDIF}
end;

function FallbackCodePage: Word;
begin
  if ChosenFallback <> 0 then
    Result := ChosenFallback
  else
    Result := SystemCodePage;
end;

procedure SetFallbackCodePage(ACodePage: Word);
begin
  ChosenFallback := ACodePage;
end;

function StartsWith(const ABytes, AMark: RawByteString): Boolean;
begin
  Result := (Length(ABytes) >= Length(AMark)) and
    CompareMem(@ABytes[1], @AMark[1], Length(AMark));
end;

function IsStrictUtf8(const ABytes: RawByteString;
  AStartIndex: Integer): Boolean;
var
  Index, Finish, Follow, More: Integer;
  First, Second: Byte;
begin
  Index := AStartIndex;
  Finish := Length(ABytes);
  while Index <= Finish do
  begin
    First := Ord(ABytes[Index]);
    if First <= $7F then
    begin
      Inc(Index);
      Continue;
    end;
    case First of
      $C2..$DF: More := 1;
      $E0..$EF: More := 2;
      $F0..$F4: More := 3;
    else
      Exit(False);
    end;
    if Index + More > Finish then
      Exit(False);
    for Follow := 1 to More do
      if (Ord(ABytes[Index + Follow]) and $C0) <> $80 then
        Exit(False);
    Second := Ord(ABytes[Index + 1]);
    case First of
      $E0: if Second < $A0 then Exit(False);
      $ED: if Second > $9F then Exit(False);
      $F0: if Second < $90 then Exit(False);
      $F4: if Second > $8F then Exit(False);
    end;
    Inc(Index, More + 1);
  end;
  Result := True;
end;

function LooksLikeText(const AText: UnicodeString): Boolean;
var
  Index: Integer;
begin
  for Index := 1 to Length(AText) do
    case Ord(AText[Index]) of
      0..8, 11, 14..25, 27..31, $7F..$9F, $FFFD:
        Exit(False);
    end;
  Result := True;
end;

function BytesOfPage(const AText: UnicodeString;
  ACodePage: Word): RawByteString;
var
  Encoded: RawByteString;
begin
  Encoded := '';
  if AText <> '' then
    {$IFDEF WINDOWS}
    begin
      SetLength(Encoded, WideCharToMultiByte(ACodePage, 0,
        PUnicodeChar(AText), Length(AText), nil, 0, nil, nil));
      WideCharToMultiByte(ACodePage, 0, PUnicodeChar(AText), Length(AText),
        PAnsiChar(Encoded), Length(Encoded), nil, nil);
    end;
    {$ELSE}
    widestringmanager.Unicode2AnsiMoveProc(PUnicodeChar(AText), Encoded,
      ACodePage, Length(AText));
    {$ENDIF}
  SetCodePage(Encoded, CP_ACP, False);
  Result := Encoded;
end;

function TextOfPage(const ABytes: RawByteString;
  ACodePage: Word): UnicodeString;
var
  Decoded: UnicodeString;
begin
  Decoded := '';
  if ABytes <> '' then
    {$IFDEF WINDOWS}
    begin
      SetLength(Decoded, MultiByteToWideChar(ACodePage, 0,
        PAnsiChar(ABytes), Length(ABytes), nil, 0));
      MultiByteToWideChar(ACodePage, 0, PAnsiChar(ABytes), Length(ABytes),
        PUnicodeChar(Decoded), Length(Decoded));
    end;
    {$ELSE}
    widestringmanager.Ansi2UnicodeMoveProc(PAnsiChar(ABytes), ACodePage,
      Decoded, Length(ABytes));
    {$ENDIF}
  Result := Decoded;
end;

function SameBytes(const ALeft, ARight: RawByteString): Boolean;
begin
  Result := (Length(ALeft) = Length(ARight)) and ((ALeft = '') or
    CompareMem(@ALeft[1], @ARight[1], Length(ALeft)));
end;

function Swapped(const AText: UnicodeString): UnicodeString;
var
  Index: Integer;
begin
  Result := AText;
  UniqueString(Result);
  for Index := 1 to Length(Result) do
    Result[Index] := WideChar(SwapEndian(Word(Result[Index])));
end;

function Utf16Text(const ABytes: RawByteString; ABigEndian: Boolean;
  out AText: UnicodeString): Boolean;
var
  Start: Integer;
begin
  AText := '';
  Start := 0;
  if (ABigEndian and StartsWith(ABytes, Utf16BeMark)) or
    (not ABigEndian and StartsWith(ABytes, Utf16LeMark)) then
    Start := 2;
  Result := not Odd(Length(ABytes));
  if not Result then
    Exit;
  SetLength(AText, (Length(ABytes) - Start) div 2);
  if AText <> '' then
    Move(ABytes[Start + 1], AText[1], Length(AText) * 2);
  if ABigEndian then
    AText := Swapped(AText);
end;

function DetectCoding(const ABytes: RawByteString;
  ACodePage: Word): TTyTextCoding;
var
  Text: UnicodeString;
begin
  if StartsWith(ABytes, Utf8Mark) then
    Result := TextCoding(teUtf8Bom)
  else if StartsWith(ABytes, Utf16LeMark) then
    Result := TextCoding(teUtf16Le)
  else if StartsWith(ABytes, Utf16BeMark) then
    Result := TextCoding(teUtf16Be)
  else if IsStrictUtf8(ABytes, 1) and (Pos(#0, ABytes) = 0) then
    Exit(TextCoding(teUtf8))
  else
    Result := TextCoding(teCodePage, ACodePage);
  if not TryDecodeText(ABytes, Result, Text) then
    Result := TextCoding(teUnsupported);
end;

function TryDecodeText(const ABytes: RawByteString;
  const ACoding: TTyTextCoding; out AText: UnicodeString): Boolean;
var
  Start: Integer;
begin
  AText := '';
  Result := False;
  case ACoding.Encoding of
    teUtf8, teUtf8Bom:
      begin
        Start := 1;
        if StartsWith(ABytes, Utf8Mark) then
          Start := Length(Utf8Mark) + 1;
        Result := IsStrictUtf8(ABytes, Start);
        if Result then
          AText := UTF8Decode(UTF8String(Copy(ABytes, Start, MaxInt)));
      end;
    teUtf16Le, teUtf16Be:
      Result := Utf16Text(ABytes, ACoding.Encoding = teUtf16Be, AText);
    teCodePage:
      begin
        AText := TextOfPage(ABytes, ACoding.CodePage);
        Result := LooksLikeText(AText) and
          SameBytes(BytesOfPage(AText, ACoding.CodePage), ABytes);
        if not Result then
          AText := '';
      end;
  end;
end;

function TryKeepCoding(const ABytes: RawByteString;
  const ACoding: TTyTextCoding; out AText: UnicodeString): Boolean;
begin
  AText := '';
  Result := ((ACoding.Encoding <> teUtf16Le) and
    (ACoding.Encoding <> teUtf16Be)) or (ABytes = '') or
    (Pos(#0, ABytes) > 0) or StartsWith(ABytes, Utf16LeMark) or
    StartsWith(ABytes, Utf16BeMark);
  Result := Result and TryDecodeText(ABytes, ACoding, AText);
end;

function FirstDifference(const ALeft, ARight: UnicodeString): Integer;
var
  Shorter: Integer;
begin
  Shorter := Length(ALeft);
  if Length(ARight) < Shorter then
    Shorter := Length(ARight);
  for Result := 1 to Shorter do
    if ALeft[Result] <> ARight[Result] then
      Exit;
  Result := Shorter + 1;
end;

function TryEncodeText(const AText: UnicodeString;
  const ACoding: TTyTextCoding; out ABytes: RawByteString;
  out ALostAt: Integer): Boolean;

  procedure TakeUtf8(const AMark: RawByteString);
  var
    Encoded: UTF8String;
  begin
    Encoded := UTF8Encode(AText);
    SetLength(ABytes, Length(AMark) + Length(Encoded));
    if AMark <> '' then
      Move(AMark[1], ABytes[1], Length(AMark));
    if Encoded <> '' then
      Move(Encoded[1], ABytes[Length(AMark) + 1], Length(Encoded));
  end;

  procedure TakeUtf16(const AMark: RawByteString; const AUnits: UnicodeString);
  begin
    SetLength(ABytes, Length(AMark) + Length(AUnits) * 2);
    Move(AMark[1], ABytes[1], Length(AMark));
    if AUnits <> '' then
      Move(AUnits[1], ABytes[Length(AMark) + 1], Length(AUnits) * 2);
  end;

var
  Again: UnicodeString;
begin
  ABytes := '';
  ALostAt := 0;
  Result := ACoding.Encoding <> teUnsupported;
  case ACoding.Encoding of
    teUtf8: TakeUtf8('');
    teUtf8Bom: TakeUtf8(Utf8Mark);
    teUtf16Le: TakeUtf16(Utf16LeMark, AText);
    teUtf16Be: TakeUtf16(Utf16BeMark, Swapped(AText));
    teCodePage:
      begin
        ABytes := BytesOfPage(AText, ACoding.CodePage);
        Again := TextOfPage(ABytes, ACoding.CodePage);
        Result := Again = AText;
        if not Result then
        begin
          ABytes := '';
          ALostAt := FirstDifference(AText, Again);
        end;
      end;
  end;
end;

function CodingTitle(const ACoding: TTyTextCoding): string;
var
  Index: Integer;
begin
  case ACoding.Encoding of
    teUtf8: Result := CodingUtf8Title;
    teUtf8Bom: Result := CodingUtf8BomTitle;
    teUtf16Le: Result := CodingUtf16LeTitle;
    teUtf16Be: Result := CodingUtf16BeTitle;
    teCodePage:
      begin
        Result := Format(CodingPageFormat, [ACoding.CodePage]);
        for Index := Low(NamedCodePages) to High(NamedCodePages) do
          if NamedCodePages[Index].Page = ACoding.CodePage then
            Result := NamedCodePages[Index].Title;
      end;
  else
    Result := CodingReadOnlyTitle;
  end;
end;

function CodingId(const ACoding: TTyTextCoding): string;
begin
  case ACoding.Encoding of
    teUtf8: Result := Utf8Id;
    teUtf8Bom: Result := Utf8BomId;
    teUtf16Le: Result := Utf16LeId;
    teUtf16Be: Result := Utf16BeId;
    teCodePage: Result := CodePagePrefix + IntToStr(ACoding.CodePage);
  else
    Result := '';
  end;
end;

function TryCodingFromId(const AId: string;
  out ACoding: TTyTextCoding): Boolean;
var
  Page: Integer;
begin
  ACoding := TextCoding(teUnsupported);
  if AId = Utf8Id then
    ACoding := TextCoding(teUtf8)
  else if AId = Utf8BomId then
    ACoding := TextCoding(teUtf8Bom)
  else if AId = Utf16LeId then
    ACoding := TextCoding(teUtf16Le)
  else if AId = Utf16BeId then
    ACoding := TextCoding(teUtf16Be)
  else if (Copy(AId, 1, Length(CodePagePrefix)) = CodePagePrefix) and
    TryStrToInt(Copy(AId, Length(CodePagePrefix) + 1, MaxInt), Page) and
    (Page > 0) and (Page <= High(Word)) then
    ACoding := TextCoding(teCodePage, Page);
  Result := ACoding.Encoding <> teUnsupported;
end;

function OfferedCodings: TTyTextCodings;

  procedure Offer(const ACoding: TTyTextCoding);
  var
    Known: TTyTextCoding;
  begin
    for Known in Result do
      if Known = ACoding then
        Exit;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := ACoding;
  end;

var
  Index: Integer;
begin
  Result := nil;
  Offer(TextCoding(teUtf8));
  Offer(TextCoding(teUtf8Bom));
  Offer(TextCoding(teUtf16Le));
  Offer(TextCoding(teUtf16Be));
  Offer(TextCoding(teCodePage, FallbackCodePage));
  Offer(TextCoding(teCodePage, SystemCodePage));
  for Index := Low(NamedCodePages) to High(NamedCodePages) do
    Offer(TextCoding(teCodePage, NamedCodePages[Index].Page));
end;

end.
