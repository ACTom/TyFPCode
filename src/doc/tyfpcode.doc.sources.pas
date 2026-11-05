unit tyfpcode.doc.sources;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  DocMaxSourceBytesDefault = 8 * 1024 * 1024;
  DocMaxEntryCountDefault = 200000;

type
  TTyDocTier = (dtWorkspace, dtLocalToolchain, dtCachedOfficial,
    dtOnlineExact, dtOnlineMismatch, dtDeclarationFallback);

  TTyDocFormat = (dfChm, dfHtml, dfXct, dfFpdocXml, dfMarkdown,
    dfDeclaration, dfNone);

  TTyDocAvailability = (daAvailable, daNotFetched, daUnavailable);

  TTyDocSource = record
    SourceId: string;
    Origin: string;
    Version: string;
    Tier: TTyDocTier;
    Format: TTyDocFormat;
    ContentHash: string;
    Availability: TTyDocAvailability;
    UnavailableReason: string;
  end;

  TTyDocSources = array of TTyDocSource;
  TTyDocEntryNames = array of string;

  TTyDocGeneration = record
    GenerationId: Int64;
    SourceId: string;
    ContentHash: string;
    EntryCount: Integer;
    IsValid: Boolean;
  end;

  TTyDocChain = class
  private
    FSources: TTyDocSources;
    function GetCount: Integer;
    function GetSource(AIndex: Integer): TTyDocSource;
  public
    procedure Register(const ASource: TTyDocSource);
    function Ranked: TTyDocSources;
    function TryFirstUsable(out ASource: TTyDocSource): Boolean;
    property Count: Integer read GetCount;
    property Sources[AIndex: Integer]: TTyDocSource read GetSource;
      default;
  end;

  TTyDocIndex = class
  private
    FActive: TTyDocGeneration;
    FActiveNames: TTyDocEntryNames;
    FActiveSource: TTyDocSource;
    function EntriesFor(const ASource: TTyDocSource;
      const AContent: string): TTyDocEntryNames;
    function GetActiveEntryCount: Integer;
  public
    function TryIndex(const ASource: TTyDocSource; const AContent: string;
      AGenerationId: Int64; AMaxBytes, AMaxEntries: Integer;
      out AReason: string): Boolean;
    function FindInActive(const ASymbol: string): Boolean;
    function ActiveEntryName(AIndex: Integer): string;
    property Active: TTyDocGeneration read FActive;
    property ActiveEntryCount: Integer read GetActiveEntryCount;
    property ActiveSource: TTyDocSource read FActiveSource;
  end;

function TierName(ATier: TTyDocTier): string;
function TierFromName(const AName: string): TTyDocTier;
function TierIsKnown(const AName: string): Boolean;
function FormatName(AFormat: TTyDocFormat): string;
function FormatFromName(const AName: string): TTyDocFormat;
function FormatIsKnown(const AName: string): Boolean;
function AvailabilityName(AValue: TTyDocAvailability): string;
function AvailabilityFromName(const AName: string): TTyDocAvailability;
function NewDocSource(const ASourceId, AOrigin, AVersion: string;
  ATier: TTyDocTier; AFormat: TTyDocFormat): TTyDocSource;
function SourceIsUsable(const ASource: TTyDocSource): Boolean;
procedure MarkSourceNotFetched(var ASource: TTyDocSource);
procedure MarkSourceUnavailable(var ASource: TTyDocSource;
  const ADetail: string);
function MismatchWarningFor(const AWantedVersion: string;
  const ASource: TTyDocSource): string;
function ContentHashOf(const AContent: string): string;
function ExtractFpdocElementNames(const AContent: string): TTyDocEntryNames;
function ExtractXctTitles(const AContent: string): TTyDocEntryNames;
function ExtractHtmlTitle(const AHtml: string): string;
function ExtractHtmlHeadings(const AHtml: string): TTyDocEntryNames;
function ExtractMarkdownHeadings(const AContent: string): TTyDocEntryNames;
function StripHtmlToText(const AHtml: string): string;
function CountXctTopics(const AContent: string): Integer;
function CountMarkdownHeadings(const AContent: string): Integer;

implementation

const
  TierNames: array[TTyDocTier] of string = ('workspace', 'local-toolchain',
    'cached-official', 'online-exact', 'online-mismatch',
    'declaration-fallback');
  FormatNames: array[TTyDocFormat] of string = ('chm', 'html', 'xct',
    'fpdoc-xml', 'markdown', 'declaration', 'none');
  AvailabilityNames: array[TTyDocAvailability] of string = ('available',
    'not-fetched', 'unavailable');

function TierName(ATier: TTyDocTier): string;
begin
  Result := TierNames[ATier];
end;

function TierFromName(const AName: string): TTyDocTier;
var
  Tier: TTyDocTier;
begin
  for Tier := Low(TTyDocTier) to High(TTyDocTier) do
    if TierNames[Tier] = AName then
      Exit(Tier);
  Result := dtDeclarationFallback;
end;

function TierIsKnown(const AName: string): Boolean;
var
  Tier: TTyDocTier;
begin
  for Tier := Low(TTyDocTier) to High(TTyDocTier) do
    if TierNames[Tier] = AName then
      Exit(True);
  Result := False;
end;

function FormatName(AFormat: TTyDocFormat): string;
begin
  Result := FormatNames[AFormat];
end;

function FormatFromName(const AName: string): TTyDocFormat;
var
  Format: TTyDocFormat;
begin
  for Format := Low(TTyDocFormat) to High(TTyDocFormat) do
    if FormatNames[Format] = AName then
      Exit(Format);
  Result := dfNone;
end;

function FormatIsKnown(const AName: string): Boolean;
var
  Format: TTyDocFormat;
begin
  for Format := Low(TTyDocFormat) to High(TTyDocFormat) do
    if FormatNames[Format] = AName then
      Exit(True);
  Result := False;
end;

function AvailabilityName(AValue: TTyDocAvailability): string;
begin
  Result := AvailabilityNames[AValue];
end;

function AvailabilityFromName(const AName: string): TTyDocAvailability;
var
  Value: TTyDocAvailability;
begin
  for Value := Low(TTyDocAvailability) to High(TTyDocAvailability) do
    if AvailabilityNames[Value] = AName then
      Exit(Value);
  Result := daUnavailable;
end;

function NewDocSource(const ASourceId, AOrigin, AVersion: string;
  ATier: TTyDocTier; AFormat: TTyDocFormat): TTyDocSource;
begin
  Result := Default(TTyDocSource);
  Result.SourceId := ASourceId;
  Result.Origin := AOrigin;
  Result.Version := AVersion;
  Result.Tier := ATier;
  Result.Format := AFormat;
  Result.Availability := daAvailable;
end;

function SourceIsUsable(const ASource: TTyDocSource): Boolean;
begin
  Result := ASource.Availability = daAvailable;
end;

procedure MarkSourceNotFetched(var ASource: TTyDocSource);
begin
  ASource.Availability := daNotFetched;
  ASource.UnavailableReason := 'Online documentation is not-fetched for ' +
    'tier "' + TierName(ASource.Tier) + '"; no fetch was attempted.';
end;

procedure MarkSourceUnavailable(var ASource: TTyDocSource;
  const ADetail: string);
begin
  ASource.Availability := daUnavailable;
  ASource.UnavailableReason := ADetail + ' [tier "' +
    TierName(ASource.Tier) + '"]';
end;

function MismatchWarningFor(const AWantedVersion: string;
  const ASource: TTyDocSource): string;
begin
  Result := '';
  if ASource.Version = '' then
    Exit;
  if SameText(AWantedVersion, ASource.Version) then
    Exit;
  Result := 'Documentation version "' + ASource.Version +
    '" does not match the requested version "' + AWantedVersion + '".';
end;

{$PUSH}{$Q-}{$R-}
function ContentHashOf(const AContent: string): string;
const
  OffsetBasis: QWord = 14695981039346656037;
  Prime: QWord = 1099511628211;
var
  Hash: QWord;
  Index: Integer;
begin
  Hash := OffsetBasis;
  for Index := 1 to Length(AContent) do
  begin
    Hash := Hash xor Byte(AContent[Index]);
    Hash := Hash * Prime;
  end;
  Result := LowerCase(IntToHex(Hash, 16));
end;
{$POP}

function FindToken(const AText, AToken: string; AFrom: Integer): Integer;
var
  Relative: Integer;
begin
  if AFrom < 1 then
    AFrom := 1;
  if AFrom > Length(AText) then
    Exit(0);
  Relative := Pos(AToken, Copy(AText, AFrom, Length(AText) - AFrom + 1));
  if Relative = 0 then
    Exit(0);
  Result := AFrom + Relative - 1;
end;

function FindChar(const AText: string; AChar: Char; AFrom: Integer): Integer;
var
  Index: Integer;
begin
  for Index := AFrom to Length(AText) do
    if AText[Index] = AChar then
      Exit(Index);
  Result := 0;
end;

function SplitLines(const AContent: string): TTyDocEntryNames;
var
  Index: Integer;
  Start: Integer;
begin
  Result := nil;
  Start := 1;
  for Index := 1 to Length(AContent) + 1 do
    if (Index > Length(AContent)) or (AContent[Index] = #10) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Copy(AContent, Start, Index - Start);
      Start := Index + 1;
    end;
end;

function StripLineEnding(const ALine: string): string;
begin
  if (ALine <> '') and (ALine[Length(ALine)] = #13) then
    Result := Copy(ALine, 1, Length(ALine) - 1)
  else
    Result := ALine;
end;

function CollectQuotedAttribute(const AContent, ATagOpen,
  AAttribute: string): TTyDocEntryNames;
var
  Cursor: Integer;
  Lowered: string;
  NameBegin, NameEnd, TagEnd: Integer;
begin
  Result := nil;
  Lowered := LowerCase(AContent);
  Cursor := 1;
  while Cursor <= Length(Lowered) do
  begin
    Cursor := FindToken(Lowered, ATagOpen, Cursor);
    if Cursor = 0 then
      Exit;
    TagEnd := FindChar(Lowered, '>', Cursor);
    if TagEnd = 0 then
      Exit;
    NameBegin := FindToken(Lowered, AAttribute + '="', Cursor);
    if (NameBegin > 0) and (NameBegin < TagEnd) then
    begin
      NameBegin := NameBegin + Length(AAttribute) + 2;
      NameEnd := FindChar(AContent, '"', NameBegin);
      if (NameEnd > 0) and (NameEnd <= TagEnd) then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Copy(AContent, NameBegin,
          NameEnd - NameBegin);
      end;
    end;
    Cursor := TagEnd + 1;
  end;
end;

function ExtractFpdocElementNames(const AContent: string): TTyDocEntryNames;
begin
  Result := CollectQuotedAttribute(AContent, '<element', 'name');
end;

function ExtractXctTitles(const AContent: string): TTyDocEntryNames;
begin
  Result := CollectQuotedAttribute(AContent, '<topic', 'title');
end;

function ExtractTagText(const AHtml, ATag: string;
  var ACursor: Integer): string;
var
  CloseTag: string;
  Lowered: string;
  OpenAt, OpenEnd, CloseAt: Integer;
begin
  Result := '';
  Lowered := LowerCase(AHtml);
  OpenAt := FindToken(Lowered, '<' + ATag, ACursor);
  if OpenAt = 0 then
  begin
    ACursor := 0;
    Exit;
  end;
  OpenEnd := FindChar(Lowered, '>', OpenAt);
  if OpenEnd = 0 then
  begin
    ACursor := 0;
    Exit;
  end;
  CloseTag := '</' + ATag;
  CloseAt := FindToken(Lowered, CloseTag, OpenEnd);
  if CloseAt = 0 then
  begin
    ACursor := 0;
    Exit;
  end;
  Result := Trim(StripHtmlToText(Copy(AHtml, OpenEnd + 1,
    CloseAt - OpenEnd - 1)));
  ACursor := CloseAt + Length(CloseTag);
end;

function ExtractHtmlTitle(const AHtml: string): string;
var
  Cursor: Integer;
begin
  Cursor := 1;
  Result := ExtractTagText(AHtml, 'title', Cursor);
end;

function ExtractHtmlHeadings(const AHtml: string): TTyDocEntryNames;
var
  Cursor: Integer;
  Heading: string;
  Level: Integer;
begin
  Result := nil;
  for Level := 1 to 2 do
  begin
    Cursor := 1;
    while Cursor > 0 do
    begin
      Heading := ExtractTagText(AHtml, 'h' + IntToStr(Level), Cursor);
      if (Cursor = 0) and (Heading = '') then
        Break;
      if Heading <> '' then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Heading;
      end;
      if Cursor = 0 then
        Break;
    end;
  end;
end;

function ExtractMarkdownHeadings(const AContent: string): TTyDocEntryNames;
var
  Hashes: Integer;
  Line: string;
  Lines: TTyDocEntryNames;
  Text: string;
begin
  Result := nil;
  Lines := SplitLines(AContent);
  for Line in Lines do
  begin
    Text := TrimLeft(StripLineEnding(Line));
    if (Text = '') or (Text[1] <> '#') then
      Continue;
    Hashes := 1;
    while (Hashes < Length(Text)) and (Text[Hashes + 1] = '#') do
      Inc(Hashes);
    Text := Trim(Copy(Text, Hashes + 1, Length(Text) - Hashes));
    if Text = '' then
      Continue;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Text;
  end;
end;

function StripHtmlToText(const AHtml: string): string;
var
  Entity: string;
  Index: Integer;
  InTag: Boolean;
  Plain: string;
begin
  Plain := '';
  InTag := False;
  Index := 1;
  while Index <= Length(AHtml) do
  begin
    if AHtml[Index] = '<' then
      InTag := True
    else if AHtml[Index] = '>' then
      InTag := False
    else if not InTag then
      Plain := Plain + AHtml[Index];
    Inc(Index);
  end;
  Entity := Plain;
  Entity := StringReplace(Entity, '&lt;', '<', [rfReplaceAll]);
  Entity := StringReplace(Entity, '&gt;', '>', [rfReplaceAll]);
  Entity := StringReplace(Entity, '&quot;', '"', [rfReplaceAll]);
  Entity := StringReplace(Entity, '&nbsp;', ' ', [rfReplaceAll]);
  Result := StringReplace(Entity, '&amp;', '&', [rfReplaceAll]);
end;

function CountXctTopics(const AContent: string): Integer;
var
  Line: string;
  Lines: TTyDocEntryNames;
begin
  Result := 0;
  Lines := SplitLines(AContent);
  for Line in Lines do
    if Pos('Link="', StripLineEnding(Line)) > 0 then
      Inc(Result);
end;

function CountMarkdownHeadings(const AContent: string): Integer;
var
  Line: string;
  Lines: TTyDocEntryNames;
  Trimmed: string;
begin
  Result := 0;
  Lines := SplitLines(AContent);
  for Line in Lines do
  begin
    Trimmed := TrimLeft(StripLineEnding(Line));
    if (Trimmed <> '') and (Trimmed[1] = '#') then
      Inc(Result);
  end;
end;

function TTyDocChain.GetCount: Integer;
begin
  Result := Length(FSources);
end;

function TTyDocChain.GetSource(AIndex: Integer): TTyDocSource;
begin
  if (AIndex < 0) or (AIndex >= Length(FSources)) then
    Exit(Default(TTyDocSource));
  Result := FSources[AIndex];
end;

procedure TTyDocChain.Register(const ASource: TTyDocSource);
begin
  SetLength(FSources, Length(FSources) + 1);
  FSources[High(FSources)] := ASource;
end;

function TTyDocChain.Ranked: TTyDocSources;
var
  Index: Integer;
  Tier: TTyDocTier;
begin
  Result := nil;
  for Tier := Low(TTyDocTier) to High(TTyDocTier) do
    for Index := 0 to High(FSources) do
      if FSources[Index].Tier = Tier then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := FSources[Index];
      end;
end;

function TTyDocChain.TryFirstUsable(out ASource: TTyDocSource): Boolean;
var
  Candidate: TTyDocSource;
begin
  for Candidate in Ranked do
    if SourceIsUsable(Candidate) then
    begin
      ASource := Candidate;
      Exit(True);
    end;
  ASource := Default(TTyDocSource);
  Result := False;
end;

function TTyDocIndex.GetActiveEntryCount: Integer;
begin
  Result := Length(FActiveNames);
end;

function EntryIndexOf(const AValue: string;
  const AValues: TTyDocEntryNames): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(AValues) do
    if SameText(AValues[Index], AValue) then
      Exit(Index);
  Result := -1;
end;

function TTyDocIndex.EntriesFor(const ASource: TTyDocSource;
  const AContent: string): TTyDocEntryNames;
var
  Heading: string;
  Headings: TTyDocEntryNames;
  Title: string;
begin
  case ASource.Format of
    dfFpdocXml:
      Result := ExtractFpdocElementNames(AContent);
    dfXct:
      Result := ExtractXctTitles(AContent);
    dfHtml, dfChm:
      begin
        Result := nil;
        Title := ExtractHtmlTitle(AContent);
        if Title <> '' then
        begin
          SetLength(Result, 1);
          Result[0] := Title;
        end;
        Headings := ExtractHtmlHeadings(AContent);
        for Heading in Headings do
          if EntryIndexOf(Heading, Result) < 0 then
          begin
            SetLength(Result, Length(Result) + 1);
            Result[High(Result)] := Heading;
          end;
      end;
    dfMarkdown:
      Result := ExtractMarkdownHeadings(AContent);
  else
    Result := nil;
  end;
end;

function TTyDocIndex.TryIndex(const ASource: TTyDocSource;
  const AContent: string; AGenerationId: Int64; AMaxBytes,
  AMaxEntries: Integer; out AReason: string): Boolean;
var
  Generation: TTyDocGeneration;
  Names: TTyDocEntryNames;
begin
  AReason := '';
  if Length(AContent) > AMaxBytes then
  begin
    AReason := 'too-large: source "' + ASource.SourceId + '" exceeds ' +
      IntToStr(AMaxBytes) + ' bytes and was not indexed.';
    Exit(False);
  end;
  Names := EntriesFor(ASource, AContent);
  if Length(Names) > AMaxEntries then
  begin
    AReason := 'too-many-entries: source "' + ASource.SourceId +
      '" declares ' + IntToStr(Length(Names)) + ' entries beyond ' +
      IntToStr(AMaxEntries) + ' and was not indexed.';
    Exit(False);
  end;
  if FActive.IsValid and (AGenerationId <= FActive.GenerationId) then
  begin
    AReason := 'stale-generation: generation ' + IntToStr(AGenerationId) +
      ' arrived after generation ' + IntToStr(FActive.GenerationId) +
      ' and was ignored.';
    Exit(False);
  end;
  Generation := Default(TTyDocGeneration);
  Generation.GenerationId := AGenerationId;
  Generation.SourceId := ASource.SourceId;
  Generation.ContentHash := ContentHashOf(AContent);
  Generation.EntryCount := Length(Names);
  Generation.IsValid := True;
  FActive := Generation;
  FActiveNames := Names;
  FActiveSource := ASource;
  Result := True;
end;

function TTyDocIndex.FindInActive(const ASymbol: string): Boolean;
begin
  Result := EntryIndexOf(ASymbol, FActiveNames) >= 0;
end;

function TTyDocIndex.ActiveEntryName(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= Length(FActiveNames)) then
    Exit('');
  Result := FActiveNames[AIndex];
end;

end.
