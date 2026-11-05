unit test_docsources;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_controller,
  tyfpcode.core.process, tyfpcode.doc.sources, tyfpcode.doc.protocol,
  tyfpcode.doc.client;

type
  TDocSourcesTests = class(TTestCase)
  private
    FClient: TTyDocClient;
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FReceived: TStringList;
    FReceivedGenerations: TStringList;
    FReceivedKinds: TStringList;
    function FpdocSample: string;
    function HtmlSample: string;
    function LastWritten: string;
    function WrittenId(AIndex: Integer): Int64;
    function WorkspaceSource: TTyDocSource;
    function CachedSource: TTyDocSource;
    function OnlineExactSource: TTyDocSource;
    function FallbackSource: TTyDocSource;
    function WrittenCount: Integer;
    procedure HandleResponse(Sender: TObject; AKind: TTyDocRequestKind;
      const AResponse: TTyDocResponse);
    procedure Reply(ACorrelation, AGeneration: Int64;
      AOutcome: TTyDocOutcome; const AHash: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ManifestCarriesOriginVersionTierFormatAndHash;
    procedure TierNamesPinThePriorityVocabulary;
    procedure PriorityOrderPinsWorkspaceBeforeCachedBeforeNotFetchedBeforeFallback;
    procedure OnlineTiersResolveToNotFetchedWithoutFetching;
    procedure MismatchWarningSurfacesWhenVersionsDiffer;
    procedure ExactVersionMatchCarriesNoMismatchWarning;
    procedure UnavailableSourceNamesItsTier;
    procedure LookupHitsIndexedSymbolsCaseInsensitively;
    procedure HandWrittenParsersReadEachShippedFormat;
    procedure OversizedSourceDegradesWithoutCorruptingTheActiveGeneration;
    procedure TooManyEntriesRefuseWithoutSwitching;
    procedure StaleGenerationNeverMovesTheActiveIndex;
    procedure DocProtocolNamesItself;
    procedure IndexRequestRoundTripsWithCorrelationAndGeneration;
    procedure ResponseCarriesGenerationHashAndMismatchWarning;
    procedure MalformedLineIsAProtocolError;
    procedure UnknownTierOrFormatRefusesAsAProtocolError;
    procedure FirstIndexRequestReachesTheWorker;
    procedure LookupResponseIsRoutedWithTheKindThatAsked;
    procedure ResponseForASupersededGenerationIsDropped;
    procedure EmptyHashIndexReplyNeverSwitchesTheGeneration;
    procedure DeadWorkerRestartsAndResendsIndexedSources;
    procedure RestartFollowedBySameSourceIndexSwitchesPromptly;
    procedure PollNeverBlocksWhenSilent;
  end;

implementation

const
  FakeDocWorkerPath = 'C:\fake\tyfpcode-docworker.exe';

procedure TDocSourcesTests.SetUp;
begin
  inherited SetUp;
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
  FReceived := TStringList.Create;
  FReceivedGenerations := TStringList.Create;
  FReceivedKinds := TStringList.Create;
  FClient := TTyDocClient.Create(FProcessesRef, FakeDocWorkerPath);
  FClient.OnResponse := @HandleResponse;
end;

procedure TDocSourcesTests.TearDown;
begin
  FClient.Free;
  FClient := nil;
  FReceivedKinds.Free;
  FReceivedGenerations.Free;
  FReceived.Free;
  FProcessesRef := nil;
  FProcesses := nil;
  inherited TearDown;
end;

function TDocSourcesTests.FpdocSample: string;
begin
  Result := '<package name="rtl"><module name="SysUtils">' +
    '<element name="TButton"><short>A button.</short></element>' +
    '<element name="TButton.Click"><short>Clicks it.</short></element>' +
    '</module></package>';
end;

function TDocSourcesTests.HtmlSample: string;
begin
  Result := '<html><head><title>TAction</title></head><body>' +
    '<h1>TAction</h1><p>An action.</p></body></html>';
end;

function TDocSourcesTests.WorkspaceSource: TTyDocSource;
begin
  Result := NewDocSource('src-workspace', 'D:\work\refs\docs',
    '1.0.0', dtWorkspace, dfFpdocXml);
end;

function TDocSourcesTests.CachedSource: TTyDocSource;
begin
  Result := NewDocSource('src-rtl-cached', 'C:\lazarus\docs\chm\rtl.chm',
    '3.2.2', dtCachedOfficial, dfChm);
end;

function TDocSourcesTests.OnlineExactSource: TTyDocSource;
begin
  Result := NewDocSource('src-rtl-online',
    'https://docs.tyfpcode.example/rtl', '3.2.2', dtOnlineExact,
    dfHtml);
end;

function TDocSourcesTests.FallbackSource: TTyDocSource;
begin
  Result := NewDocSource('src-declaration', '', '', dtDeclarationFallback,
    dfDeclaration);
end;

function TDocSourcesTests.WrittenCount: Integer;
begin
  Result := 0;
  if Assigned(FProcesses.LastRunner) then
    Result := FProcesses.LastRunner.Written.Count;
end;

function TDocSourcesTests.LastWritten: string;
begin
  Result := '';
  if WrittenCount > 0 then
    Result := FProcesses.LastRunner.Written[WrittenCount - 1];
end;

function TDocSourcesTests.WrittenId(AIndex: Integer): Int64;
var
  Digits: string;
  Line: string;
  TokenAt: Integer;
begin
  Result := 0;
  Line := FProcesses.LastRunner.Written[AIndex];
  TokenAt := Pos('"id" : ', Line);
  if TokenAt = 0 then
    Exit;
  TokenAt := TokenAt + Length('"id" : ');
  Digits := '';
  while (TokenAt <= Length(Line)) and (Line[TokenAt] in ['0'..'9']) do
  begin
    Digits := Digits + Line[TokenAt];
    Inc(TokenAt);
  end;
  Result := StrToInt64Def(Digits, 0);
end;

procedure TDocSourcesTests.HandleResponse(Sender: TObject;
  AKind: TTyDocRequestKind; const AResponse: TTyDocResponse);
begin
  FReceived.Add(IntToStr(AResponse.Correlation));
  FReceivedKinds.Add(DocRequestKindName(AKind));
  FReceivedGenerations.Add(IntToStr(AResponse.Generation));
end;

procedure TDocSourcesTests.Reply(ACorrelation, AGeneration: Int64;
  AOutcome: TTyDocOutcome; const AHash: string);
var
  Response: TTyDocResponse;
begin
  Response := Default(TTyDocResponse);
  Response.ContentHash := AHash;
  Response.Correlation := ACorrelation;
  Response.Generation := AGeneration;
  Response.Outcome := AOutcome;
  FProcesses.LastRunner.QueueChunk(UTF8String(Response.Encode + #10));
  FClient.Poll;
end;

procedure TDocSourcesTests.ManifestCarriesOriginVersionTierFormatAndHash;
var
  First, Second: TTyDocSource;
begin
  First := NewDocSource('src-rtl', 'C:\lazarus\docs\chm\rtl.chm', '3.2.2',
    dtLocalToolchain, dfChm);
  AssertEquals('the origin travels with the manifest',
    'C:\lazarus\docs\chm\rtl.chm', First.Origin);
  AssertEquals('the version travels with the manifest', '3.2.2',
    First.Version);
  AssertTrue('the tier travels with the manifest',
    First.Tier = dtLocalToolchain);
  AssertTrue('the format travels with the manifest',
    First.Format = dfChm);
  AssertTrue('a fresh manifest is usable', SourceIsUsable(First));
  First.ContentHash := ContentHashOf(FpdocSample);
  Second := NewDocSource('src-rtl', 'C:\lazarus\docs\chm\rtl.chm', '3.2.2',
    dtLocalToolchain, dfChm);
  Second.ContentHash := ContentHashOf(FpdocSample);
  AssertEquals('the same bytes hash the same way', First.ContentHash,
    Second.ContentHash);
  AssertTrue('the hash is not empty', First.ContentHash <> '');
  Second.ContentHash := ContentHashOf(FpdocSample + ' ');
  AssertTrue('different bytes hash differently', First.ContentHash <>
    Second.ContentHash);
end;

procedure TDocSourcesTests.TierNamesPinThePriorityVocabulary;
begin
  AssertEquals('the workspace tier names itself', 'workspace',
    TierName(dtWorkspace));
  AssertEquals('the toolchain tier names itself', 'local-toolchain',
    TierName(dtLocalToolchain));
  AssertEquals('the cached tier names itself', 'cached-official',
    TierName(dtCachedOfficial));
  AssertEquals('the online exact tier names itself', 'online-exact',
    TierName(dtOnlineExact));
  AssertEquals('the online mismatch tier names itself', 'online-mismatch',
    TierName(dtOnlineMismatch));
  AssertEquals('the fallback tier names itself', 'declaration-fallback',
    TierName(dtDeclarationFallback));
  AssertEquals('the not-fetched state names itself', 'not-fetched',
    AvailabilityName(daNotFetched));
  AssertEquals('the unavailable state names itself', 'unavailable',
    AvailabilityName(daUnavailable));
end;

procedure TDocSourcesTests.PriorityOrderPinsWorkspaceBeforeCachedBeforeNotFetchedBeforeFallback;
var
  Chain: TTyDocChain;
  Local: TTyDocSource;
  NewerOnline: TTyDocSource;
  Online: TTyDocSource;
  Ranked: TTyDocSources;
begin
  Chain := TTyDocChain.Create;
  try
    Chain.Register(FallbackSource);
    NewerOnline := NewDocSource('src-rtl-newer',
      'https://docs.tyfpcode.example/rtl', '3.3.1', dtOnlineMismatch,
      dfHtml);
    MarkSourceNotFetched(NewerOnline);
    Chain.Register(NewerOnline);
    Online := OnlineExactSource;
    MarkSourceNotFetched(Online);
    Chain.Register(Online);
    Chain.Register(CachedSource);
    Local := NewDocSource('src-tycontrols',
      'D:\Projects\ty-controls\docs', '3.0.0-RC', dtLocalToolchain,
      dfMarkdown);
    Chain.Register(Local);
    Chain.Register(WorkspaceSource);
    AssertEquals('every registered source stays ranked', 6, Chain.Count);
    Ranked := Chain.Ranked;
    AssertEquals('six sources rank', 6, Length(Ranked));
    AssertTrue('exact workspace ranks first',
      Ranked[0].Tier = dtWorkspace);
    AssertTrue('local toolchain ranks second',
      Ranked[1].Tier = dtLocalToolchain);
    AssertTrue('cached official ranks third',
      Ranked[2].Tier = dtCachedOfficial);
    AssertTrue('not-fetched online exact stays fourth instead of vanishing',
      Ranked[3].Tier = dtOnlineExact);
    AssertTrue('not-fetched online mismatch stays fifth',
      Ranked[4].Tier = dtOnlineMismatch);
    AssertTrue('declaration fallback ranks last',
      Ranked[5].Tier = dtDeclarationFallback);
  finally
    Chain.Free;
  end;
end;

procedure TDocSourcesTests.OnlineTiersResolveToNotFetchedWithoutFetching;
var
  Exact, Mismatch: TTyDocSource;
begin
  Exact := OnlineExactSource;
  Mismatch := NewDocSource('src-rtl-newer',
    'https://docs.tyfpcode.example/rtl', '3.3.1', dtOnlineMismatch,
    dfHtml);
  MarkSourceNotFetched(Exact);
  MarkSourceNotFetched(Mismatch);
  AssertTrue('the exact online tier is not-fetched',
    Exact.Availability = daNotFetched);
  AssertTrue('the mismatched online tier is not-fetched',
    Mismatch.Availability = daNotFetched);
  AssertFalse('a not-fetched source is never usable',
    SourceIsUsable(Exact));
  AssertTrue('the not-fetched reason names the state',
    Pos('not-fetched', Exact.UnavailableReason) > 0);
  AssertTrue('the not-fetched reason names its tier',
    Pos('online-exact', Exact.UnavailableReason) > 0);
  AssertTrue('the mismatch tier names itself too',
    Pos('online-mismatch', Mismatch.UnavailableReason) > 0);
end;

procedure TDocSourcesTests.MismatchWarningSurfacesWhenVersionsDiffer;
var
  Source: TTyDocSource;
  Warning: string;
begin
  Source := CachedSource;
  Source.Version := '3.0.0';
  Warning := MismatchWarningFor('3.2.2', Source);
  AssertTrue('a version mismatch warns', Warning <> '');
  AssertTrue('the warning names the requested version',
    Pos('3.2.2', Warning) > 0);
  AssertTrue('the warning names the found version',
    Pos('3.0.0', Warning) > 0);
end;

procedure TDocSourcesTests.ExactVersionMatchCarriesNoMismatchWarning;
var
  Source: TTyDocSource;
begin
  Source := CachedSource;
  AssertEquals('an exact version match warns nothing', '',
    MismatchWarningFor('3.2.2', Source));
end;

procedure TDocSourcesTests.UnavailableSourceNamesItsTier;
var
  Source: TTyDocSource;
begin
  Source := NewDocSource('src-tycontrols', 'D:\Projects\ty-controls\docs',
    '3.0.0-RC', dtLocalToolchain, dfMarkdown);
  MarkSourceUnavailable(Source,
    'TyControls ships no symbol-addressable API source');
  AssertTrue('the TyControls tier is unavailable',
    Source.Availability = daUnavailable);
  AssertFalse('an unavailable source is never usable',
    SourceIsUsable(Source));
  AssertTrue('the unavailable reason names its tier',
    Pos('local-toolchain', Source.UnavailableReason) > 0);
  AssertTrue('the unavailable reason keeps its detail',
    Pos('no symbol-addressable', Source.UnavailableReason) > 0);
end;

procedure TDocSourcesTests.LookupHitsIndexedSymbolsCaseInsensitively;
var
  Index: TTyDocIndex;
  Reason: string;
begin
  Index := TTyDocIndex.Create;
  try
    AssertTrue('the FPDoc source indexes',
      Index.TryIndex(WorkspaceSource, FpdocSample, 1,
        DocMaxSourceBytesDefault, DocMaxEntryCountDefault, Reason));
    AssertEquals('two elements are indexed', 2, Index.ActiveEntryCount);
    AssertTrue('an exact name hits', Index.FindInActive('TButton'));
    AssertTrue('a qualified member hits',
      Index.FindInActive('TButton.Click'));
    AssertTrue('Pascal lookup ignores case',
      Index.FindInActive('tbutton'));
    AssertFalse('an unindexed name misses',
      Index.FindInActive('TNoSuchThing'));
  finally
    Index.Free;
  end;
end;

procedure TDocSourcesTests.HandWrittenParsersReadEachShippedFormat;
var
  GuideSource: TTyDocSource;
  HtmlSource: TTyDocSource;
  Index: TTyDocIndex;
  Reason: string;
  Stripped: string;
  Xct: string;
begin
  AssertEquals('the HTML title survives parsing', 'TAction',
    ExtractHtmlTitle(HtmlSample));
  Stripped := StripHtmlToText(HtmlSample);
  AssertTrue('stripped HTML keeps its text', Pos('An action.', Stripped) > 0);
  AssertEquals('stripped HTML keeps no tags', 0, Pos('<', Stripped));
  Xct := '< ContentFile="rtl.xct">' + #10 +
    '<Topic Link="/system/tobject.html" Title="TObject"/>' + #10 +
    '<Topic Link="/sysutils/tbutton.html" Title="TButton"/>' + #10;
  AssertEquals('the link tree counts its topics', 2, CountXctTopics(Xct));
  AssertEquals('the guide counts its headings', 2,
    CountMarkdownHeadings('# Button' + #10 + 'text' + #10 + '## Props' +
      #10));
  HtmlSource := NewDocSource('src-lcl', 'C:\lazarus\docs\chm\lcl.chm',
    '4.8.0.0', dtLocalToolchain, dfHtml);
  Index := TTyDocIndex.Create;
  try
    AssertTrue('the CHM-extracted HTML indexes',
      Index.TryIndex(HtmlSource, HtmlSample, 1,
        DocMaxSourceBytesDefault, DocMaxEntryCountDefault, Reason));
    AssertTrue('the HTML title is searchable',
      Index.FindInActive('TAction'));
    GuideSource := NewDocSource('src-guide',
      'D:\Projects\ty-controls\docs\controls\button.md', '3.0.0-RC',
      dtLocalToolchain, dfMarkdown);
    AssertTrue('the Markdown guide indexes',
      Index.TryIndex(GuideSource, '# Button' + #10 + 'text' + #10 +
        '## Props' + #10, 2, DocMaxSourceBytesDefault,
        DocMaxEntryCountDefault, Reason));
    AssertTrue('a guide heading is searchable',
      Index.FindInActive('Button'));
    AssertTrue('a nested heading is searchable',
      Index.FindInActive('Props'));
  finally
    Index.Free;
  end;
end;

procedure TDocSourcesTests.OversizedSourceDegradesWithoutCorruptingTheActiveGeneration;
var
  Good: TTyDocGeneration;
  Index: TTyDocIndex;
  Reason: string;
begin
  Index := TTyDocIndex.Create;
  try
    AssertTrue('the first generation indexes',
      Index.TryIndex(WorkspaceSource, FpdocSample, 1, 65536, 100,
        Reason));
    Good := Index.Active;
    AssertTrue('the refused source is too large',
      not Index.TryIndex(CachedSource, FpdocSample, 2, 16, 100,
        Reason));
    AssertTrue('the refusal names the bound',
      Pos('too-large', Reason) > 0);
    AssertTrue('the refusal names the source',
      Pos('src-rtl-cached', Reason) > 0);
    AssertEquals('the active generation never moves on refusal',
      Good.GenerationId, Index.Active.GenerationId);
    AssertEquals('the active hash survives the refusal', Good.ContentHash,
      Index.Active.ContentHash);
    AssertEquals('the active entries survive the refusal', 2,
      Index.ActiveEntryCount);
  finally
    Index.Free;
  end;
end;

procedure TDocSourcesTests.TooManyEntriesRefuseWithoutSwitching;
var
  FloodSource: TTyDocSource;
  Index: TTyDocIndex;
  Reason: string;
begin
  FloodSource := NewDocSource('src-fcl', 'C:\lazarus\docs\chm\fcl.chm',
    '3.2.2', dtCachedOfficial, dfFpdocXml);
  Index := TTyDocIndex.Create;
  try
    AssertTrue('one generation indexes',
      Index.TryIndex(WorkspaceSource, FpdocSample, 1, 65536, 100,
        Reason));
    AssertTrue('an entry flood is refused',
      not Index.TryIndex(FloodSource, FpdocSample, 2, 65536, 1,
        Reason));
    AssertTrue('the refusal names the bound',
      Pos('too-many-entries', Reason) > 0);
    AssertEquals('the active generation stays', 1,
      Index.Active.GenerationId);
  finally
    Index.Free;
  end;
end;

procedure TDocSourcesTests.StaleGenerationNeverMovesTheActiveIndex;
var
  Index: TTyDocIndex;
  Reason: string;
begin
  Index := TTyDocIndex.Create;
  try
    AssertTrue('the second generation indexes',
      Index.TryIndex(WorkspaceSource, FpdocSample, 2, 65536, 100,
        Reason));
    AssertTrue('an older generation is refused',
      not Index.TryIndex(CachedSource, FpdocSample, 1, 65536, 100,
        Reason));
    AssertTrue('the refusal names the stale generation',
      Pos('stale-generation', Reason) > 0);
    AssertEquals('the active generation stays', 2,
      Index.Active.GenerationId);
  finally
    Index.Free;
  end;
end;

procedure TDocSourcesTests.DocProtocolNamesItself;
begin
  AssertEquals('the documentation protocol names itself', 'tyfpcode-doc',
    DocProtocolName);
  AssertEquals('the documentation protocol carries a version', 1,
    DocProtocolVersion);
end;

procedure TDocSourcesTests.IndexRequestRoundTripsWithCorrelationAndGeneration;
var
  Decoded, Request: TTyDocRequest;
  Reason: string;
begin
  Request := Default(TTyDocRequest);
  Request.Kind := drkIndex;
  Request.Correlation := 5150;
  Request.SourceId := 'src-rtl';
  Request.Origin := 'C:\lazarus\docs\chm\rtl.chm';
  Request.Version := '3.2.2';
  Request.Tier := 'cached-official';
  Request.Format := 'chm';
  Request.Generation := 7;
  Request.Content := 'line one' + #13#10 + 'line two' + #10 + 'line three';
  AssertTrue('an encoded index request decodes',
    DecodeDocRequest(Request.Encode, Decoded, Reason));
  AssertEquals('the kind survives', Ord(drkIndex), Ord(Decoded.Kind));
  AssertEquals('the correlation survives', 5150, Decoded.Correlation);
  AssertEquals('the source survives', 'src-rtl', Decoded.SourceId);
  AssertEquals('the generation survives', 7, Decoded.Generation);
  AssertEquals('every content byte survives', Request.Content,
    Decoded.Content);
  AssertEquals('the framing byte never appears raw', 0,
    Pos(#10, Request.Encode));
end;

procedure TDocSourcesTests.ResponseCarriesGenerationHashAndMismatchWarning;
var
  Decoded, Response: TTyDocResponse;
  Reason: string;
begin
  Response := Default(TTyDocResponse);
  Response.Outcome := doOk;
  Response.Correlation := 5151;
  Response.Generation := 7;
  Response.ContentHash := '9e3779b97f4a7c15';
  Response.MismatchWarning := 'Documentation version "3.0.0" does not ' +
    'match the requested version "3.2.2".';
  Response.AddItem('TButton', 'A button.', 'src-rtl', 0, 0, 0);
  AssertTrue('an encoded response decodes',
    DecodeDocResponse(Response.Encode, Decoded, Reason));
  AssertEquals('the correlation survives', 5151, Decoded.Correlation);
  AssertEquals('the generation survives', 7, Decoded.Generation);
  AssertEquals('the hash survives', '9e3779b97f4a7c15',
    Decoded.ContentHash);
  AssertTrue('the mismatch warning survives',
    Pos('3.0.0', Decoded.MismatchWarning) > 0);
  AssertEquals('the item survives', 'TButton', Decoded.Items[0].Text);
end;

procedure TDocSourcesTests.MalformedLineIsAProtocolError;
var
  Request: TTyDocRequest;
  Reason: string;
begin
  AssertFalse('a line that is not JSON does not decode',
    DecodeDocRequest('this is not json', Request, Reason));
  AssertTrue('and the reason says why', Reason <> '');
  AssertEquals('an unparsed request stays unknown', Ord(drkUnknown),
    Ord(Request.Kind));
end;

procedure TDocSourcesTests.UnknownTierOrFormatRefusesAsAProtocolError;
var
  Reason: string;
  Request: TTyDocRequest;
begin
  Request := Default(TTyDocRequest);
  Request.Kind := drkIndex;
  Request.Tier := 'telepathy';
  Request.Format := 'chm';
  AssertFalse('an unknown tier never validates',
    ValidateDocRequest(Request, Reason));
  AssertTrue('the refusal names the tier',
    Pos('telepathy', Reason) > 0);
  Request.Tier := 'cached-official';
  Request.Format := 'smoke';
  AssertFalse('an unknown format never validates',
    ValidateDocRequest(Request, Reason));
  AssertTrue('the refusal names the format', Pos('smoke', Reason) > 0);
  Request.Format := 'chm';
  AssertTrue('a known tier and format validate',
    ValidateDocRequest(Request, Reason));
end;

procedure TDocSourcesTests.FirstIndexRequestReachesTheWorker;
var
  First, Second: Int64;
begin
  First := FClient.IndexSource(CachedSource, FpdocSample);
  AssertTrue('the first index request is issued', First > 0);
  AssertEquals('and exactly one line reaches the worker', 1,
    WrittenCount);
  AssertTrue('and it is the index',
    Pos('"kind" : "index"', LastWritten) > 0);
  Second := FClient.Lookup('TButton', '3.2.2');
  AssertTrue('both requests are issued', Second > 0);
  AssertTrue('and their ids differ', First <> Second);
end;

procedure TDocSourcesTests.LookupResponseIsRoutedWithTheKindThatAsked;
var
  Correlation: Int64;
begin
  FClient.IndexSource(CachedSource, FpdocSample);
  Correlation := FClient.Lookup('TButton', '3.2.2');
  Reply(Correlation, 0, doOk, '');
  AssertEquals('exactly one response is dispatched', 1, FReceived.Count);
  AssertEquals('and it knows which request it answers', 'lookup',
    FReceivedKinds[0]);
end;

procedure TDocSourcesTests.ResponseForASupersededGenerationIsDropped;
var
  FirstIndex, LookupId, SecondIndex: Int64;
begin
  FirstIndex := FClient.IndexSource(CachedSource, FpdocSample);
  Reply(FirstIndex, 1, doOk, '9e3779b97f4a7c15');
  AssertEquals('the first generation is active', 1,
    FClient.ActiveGeneration);
  LookupId := FClient.Lookup('TButton', '3.2.2');
  SecondIndex := FClient.IndexSource(CachedSource, FpdocSample + ' ');
  Reply(SecondIndex, 2, doOk, 'c2b2ae621c6277a9');
  AssertEquals('the second generation is active', 2,
    FClient.ActiveGeneration);
  Reply(LookupId, 1, doOk, '9e3779b97f4a7c15');
  AssertEquals('a result for the superseded generation never arrives', 2,
    FReceived.Count);
  AssertEquals('and it is counted as dropped', 1, FClient.DroppedStale);
end;

procedure TDocSourcesTests.EmptyHashIndexReplyNeverSwitchesTheGeneration;
var
  Correlation: Int64;
begin
  Correlation := FClient.IndexSource(CachedSource, FpdocSample);
  Reply(Correlation, 3, doOk, '');
  AssertEquals('an empty hash never switches the generation', 0,
    FClient.ActiveGeneration);
  AssertEquals('but the reply itself still arrives', 1, FReceived.Count);
end;

procedure TDocSourcesTests.DeadWorkerRestartsAndResendsIndexedSources;
var
  Index: Integer;
  Opens: Integer;
begin
  FClient.IndexSource(CachedSource, FpdocSample);
  FClient.IndexSource(WorkspaceSource, FpdocSample);
  AssertEquals('two sources are remembered', 2, FClient.SourceCount);
  AssertEquals('no restart yet', 0, FClient.Restarts);
  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  FClient.Lookup('TButton', '3.2.2');
  AssertEquals('the next request restarts the worker', 1,
    FClient.Restarts);
  AssertTrue('and the client is running again', FClient.IsRunning);
  Opens := 0;
  for Index := 0 to FProcesses.LastRunner.Written.Count - 1 do
    if Pos('"kind" : "index"',
      FProcesses.LastRunner.Written[Index]) > 0 then
      Inc(Opens);
  AssertEquals('a restarted worker is told about every indexed source', 2,
    Opens);
  Reply(WrittenId(0), 1, doOk, '9e3779b97f4a7c15');
  AssertEquals('the first resend switches the generation', 1,
    FClient.ActiveGeneration);
  AssertEquals('the hash arrives with the switch', '9e3779b97f4a7c15',
    FClient.ActiveHash);
  AssertEquals('the resend reply is dispatched', 1, FReceived.Count);
  AssertEquals('as the index it answers', 'index', FReceivedKinds[0]);
end;

procedure TDocSourcesTests.RestartFollowedBySameSourceIndexSwitchesPromptly;
var
  FirstIndex, SecondIndex: Int64;
begin
  FirstIndex := FClient.IndexSource(CachedSource, FpdocSample);
  Reply(FirstIndex, 1, doOk, '9e3779b97f4a7c15');
  AssertEquals('the first generation is active', 1,
    FClient.ActiveGeneration);
  FProcesses.LastRunner.QueueExit(1);
  FClient.Poll;
  SecondIndex := FClient.IndexSource(CachedSource, FpdocSample);
  AssertEquals('the worker restarted', 1, FClient.Restarts);
  AssertEquals('the restart resets the generation', 0,
    FClient.ActiveGeneration);
  Reply(SecondIndex, 1, doOk, '9e3779b97f4a7c15');
  AssertEquals('the same source switches promptly after restart', 1,
    FClient.ActiveGeneration);
  AssertEquals('the hash returns with it', '9e3779b97f4a7c15',
    FClient.ActiveHash);
  AssertEquals('no reply was dropped', 0, FClient.DroppedStale);
end;

procedure TDocSourcesTests.PollNeverBlocksWhenSilent;
var
  Index: Integer;
begin
  FClient.IndexSource(CachedSource, FpdocSample);
  for Index := 1 to 50 do
    FClient.Poll;
  AssertEquals('a silent worker dispatches nothing', 0, FReceived.Count);
end;

initialization
  RegisterTest(TDocSourcesTests);

end.
