unit tyfpcode.doc.help;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.doc.symbolid, tyfpcode.doc.sources,
  tyfpcode.build.diagnostics;

type
  TTyHelpFallback = (hfDeclaration, hfSource, hfInheritedMembers,
    hfRelatedApi, hfTextSearch);
  TTyHelpFallbacks = set of TTyHelpFallback;

  TTyHelpDocument = record
    IsOpen: Boolean;
    Source: TTyDocSource;
    SymbolName: string;
    Title: string;
    RawContent: string;
    RenderedContent: string;
    TargetApplicability: string;
    FallbackReason: string;
    MismatchWarning: string;
  end;

  TTyDiagnosticBasis = (dbNone, dbStableCode, dbNormalizedMatch);

  TTyDiagnosticHelp = record
    OriginalText: string;
    Explanation: string;
    Basis: TTyDiagnosticBasis;
    BasisDetail: string;
    ToolchainVersion: string;
    HasHelp: Boolean;
  end;

  TTyHelpContent = record
    Source: TTyDocSource;
    SymbolName: string;
    Content: string;
  end;

  TTyHelpQuery = class
  public
    function WantedVersionFor(const ASymbol: TTySymbolId): string;
    function RankedSources(const ASymbol: TTySymbolId;
      const AChain: TTyDocChain): TTyDocSources;
  end;

  TTyHelpSession = class
  private
    FActive: TTyHelpDocument;
    FActiveSymbol: TTySymbolId;
    FChoiceSources: TTyDocSources;
    FChoiceText: string;
    FContents: array of TTyHelpContent;
    FContentRenders: Integer;
    FFallbackReason: string;
    FFallbackSources: TTyDocSources;
    FFallbacks: TTyHelpFallbacks;
    FHasActive: Boolean;
    FHasActiveSymbol: Boolean;
    FHasChoice: Boolean;
    FLastRanked: TTyDocSources;
    FQuery: TTyHelpQuery;
    function ChoiceForSources(const ASymbol: TTySymbolId;
      const ASources: TTyDocSources): string;
    function ChoiceForSymbols(const ACaretText: string;
      const ACandidates: TTySymbolIds): string;
    function DocumentedSources(const ASymbol: TTySymbolId;
      const ARanked: TTyDocSources): TTyDocSources;
    function DocumentedContent(const ASourceId, ASymbolName: string;
      out AContent: string): Boolean;
    function FallbackErrorFor(const ASymbol: TTySymbolId): string;
    function IndexOfContent(const ASourceId,
      ASymbolName: string): Integer;
    function IndexOfSource(const ASources: TTyDocSources;
      const ASourceId: string): Integer;
    function SourceForSwitch(const ASourceId: string;
      out ASource: TTyDocSource): Boolean;
    function TargetApplicabilityFor(
      const ASymbol: TTySymbolId): string;
    procedure ClearOutcome;
    procedure OpenDocumented(const ASymbol: TTySymbolId;
      const ASource: TTyDocSource; const AContent: string);
  public
    constructor Create;
    destructor Destroy; override;
    procedure RegisterContent(const ASource: TTyDocSource;
      const ASymbolName, AContent: string);
    function OpenSymbol(const ASymbol: TTySymbolId;
      const AChain: TTyDocChain; out AError: string): Boolean;
    function OpenCandidates(const ACaretText: string;
      const ACandidates: TTySymbolIds; const AChain: TTyDocChain;
      out AError: string): Boolean;
    function ChooseSource(const ASourceId: string;
      out AError: string): Boolean;
    function SwitchTo(const ASourceId: string;
      out AError: string): Boolean;
    function RenderForDisplay(const ARawContent: string): string;
    function ExplainDiagnostic(const ADiagnostic: TCompilerDiagnostic;
      const AToolchainVersion: string): TTyDiagnosticHelp;
    function HasActive: Boolean;
    function Active: TTyHelpDocument;
    function HasChoice: Boolean;
    function ChoiceText: string;
    function ChoiceSources: TTyDocSources;
    function Fallbacks: TTyHelpFallbacks;
    function FallbackReason: string;
    function FallbackSources: TTyDocSources;
    function ContentRenders: Integer;
  end;

function HelpFallbackName(AFallback: TTyHelpFallback): string;
function NormalizeDiagnosticText(const AMessage: string): string;
function TryExtractStableCode(const AMessage: string;
  out ACode: string): Boolean;
function ExplainDiagnosticHelp(const ADiagnostic: TCompilerDiagnostic;
  const AToolchainVersion: string): TTyDiagnosticHelp;

implementation

type
  TTyStableHelp = record
    Code: string;
    Explanation: string;
  end;

  TTyNormalizedHelp = record
    Fragment: string;
    Explanation: string;
  end;

const
  HelpFallbackNames: array[TTyHelpFallback] of string = ('declaration',
    'source', 'inherited-members', 'related-api', 'text-search');
  StableHelps: array[0..2] of TTyStableHelp = (
    (Code: 'E2003'; Explanation: 'Undeclared identifier. Check the ' +
      'spelling of the identifier, add the declaring unit to the ' +
      'uses clause, and check the scope where the identifier is ' +
      'declared.'),
    (Code: 'E2010'; Explanation: 'Incompatible types. Check the ' +
      'expected and actual types at the reported position and convert ' +
      'explicitly where the language requires it.'),
    (Code: 'H2077'; Explanation: 'Value assigned to a variable is ' +
      'never used. Remove the assignment or use the value.'));
  NormalizedHelps: array[0..2] of TTyNormalizedHelp = (
    (Fragment: 'identifier not found'; Explanation: 'The compiler ' +
      'could not find the identifier. Check the spelling, the uses ' +
      'clause, and the scope where the identifier is declared.'),
    (Fragment: 'undeclared identifier'; Explanation: 'The compiler ' +
      'met an identifier with no declaration in scope. Check the ' +
      'spelling, the uses clause, and the scope where the ' +
      'identifier is declared.'),
    (Fragment: 'syntax error'; Explanation: 'The compiler could not ' +
      'parse the program text at the reported position. Check the ' +
      'statement before the reported position for a missing ' +
      'semicolon, bracket, or keyword.'));

function HelpFallbackName(AFallback: TTyHelpFallback): string;
begin
  Result := HelpFallbackNames[AFallback];
end;

function NormalizeDiagnosticText(const AMessage: string): string;
var
  C: Char;
  Collapsed: string;
  InQuote: Boolean;
  Index: Integer;
  Plain: string;
  PrevSpace: Boolean;
begin
  Plain := '';
  InQuote := False;
  for Index := 1 to Length(AMessage) do
  begin
    if AMessage[Index] = '"' then
      InQuote := not InQuote
    else if not InQuote then
      Plain := Plain + AMessage[Index];
  end;
  Collapsed := '';
  PrevSpace := True;
  for Index := 1 to Length(Plain) do
  begin
    C := Plain[Index];
    if C in [' ', #9, #13, #10] then
    begin
      if not PrevSpace then
        Collapsed := Collapsed + ' ';
      PrevSpace := True;
      Continue;
    end;
    if (C >= 'A') and (C <= 'Z') then
      C := Chr(Ord(C) + 32);
    Collapsed := Collapsed + C;
    PrevSpace := False;
  end;
  Result := Collapsed;
end;

function IsCodeLetter(const AChar: Char): Boolean;
begin
  Result := UpCase(AChar) in ['E', 'F', 'H', 'N', 'W'];
end;

function IsDigit(const AChar: Char): Boolean;
begin
  Result := (AChar >= '0') and (AChar <= '9');
end;

function IsCodeBoundary(const AChar: Char): Boolean;
begin
  Result := not (((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= 'a') and (AChar <= 'z')) or IsDigit(AChar) or
    (AChar = '_'));
end;

function TryExtractStableCode(const AMessage: string;
  out ACode: string): Boolean;
var
  Index: Integer;
begin
  ACode := '';
  for Index := 1 to Length(AMessage) - 4 do
  begin
    if not IsCodeLetter(AMessage[Index]) then
      Continue;
    if not IsDigit(AMessage[Index + 1]) then
      Continue;
    if not IsDigit(AMessage[Index + 2]) then
      Continue;
    if not IsDigit(AMessage[Index + 3]) then
      Continue;
    if not IsDigit(AMessage[Index + 4]) then
      Continue;
    if (Index > 1) and not IsCodeBoundary(AMessage[Index - 1]) then
      Continue;
    if (Index + 5 <= Length(AMessage)) and
      not IsCodeBoundary(AMessage[Index + 5]) then
      Continue;
    ACode := UpCase(AMessage[Index]) +
      Copy(AMessage, Index + 1, 4);
    Exit(True);
  end;
  Result := False;
end;

function ToolchainSuffix(const AToolchainVersion: string): string;
begin
  if AToolchainVersion = '' then
    Result := 'at unknown toolchain'
  else
    Result := 'at toolchain ' + AToolchainVersion;
end;

function ExplainDiagnosticHelp(const ADiagnostic: TCompilerDiagnostic;
  const AToolchainVersion: string): TTyDiagnosticHelp;
var
  Code: string;
  Index: Integer;
  Normalized: string;
begin
  Result := Default(TTyDiagnosticHelp);
  Result.OriginalText := ADiagnostic.RawLine;
  Result.ToolchainVersion := AToolchainVersion;
  Result.Basis := dbNone;
  if TryExtractStableCode(ADiagnostic.MessageText, Code) then
    for Index := 0 to High(StableHelps) do
      if StableHelps[Index].Code = Code then
      begin
        Result.Basis := dbStableCode;
        Result.Explanation := StableHelps[Index].Explanation;
        Result.BasisDetail := 'stable-code ' + Code + ' ' +
          ToolchainSuffix(AToolchainVersion);
        Result.HasHelp := True;
        Exit;
      end;
  Normalized := NormalizeDiagnosticText(ADiagnostic.MessageText);
  for Index := 0 to High(NormalizedHelps) do
    if Pos(NormalizedHelps[Index].Fragment, Normalized) > 0 then
    begin
      Result.Basis := dbNormalizedMatch;
      Result.Explanation := NormalizedHelps[Index].Explanation;
      Result.BasisDetail := 'normalized "' +
        NormalizedHelps[Index].Fragment + '" ' +
        ToolchainSuffix(AToolchainVersion);
      Result.HasHelp := True;
      Exit;
    end;
  Result.BasisDetail := 'no stable code and no normalized match ' +
    ToolchainSuffix(AToolchainVersion);
end;

constructor TTyHelpSession.Create;
begin
  inherited Create;
  FQuery := TTyHelpQuery.Create;
end;

destructor TTyHelpSession.Destroy;
begin
  FQuery.Free;
  inherited Destroy;
end;

function TTyHelpQuery.WantedVersionFor(
  const ASymbol: TTySymbolId): string;
begin
  if ASymbol.PackageId <> '' then
    Result := ASymbol.PackageVersion
  else
    Result := ASymbol.CompilerVersion;
end;

function TTyHelpQuery.RankedSources(const ASymbol: TTySymbolId;
  const AChain: TTyDocChain): TTyDocSources;
begin
  Result := nil;
  if not Assigned(AChain) then
    Exit;
  if ASymbol.QualifiedPascalName = '' then
    Exit;
  Result := AChain.Ranked;
end;

procedure TTyHelpSession.ClearOutcome;
begin
  FHasActive := False;
  FActive := Default(TTyHelpDocument);
  FHasChoice := False;
  FChoiceSources := nil;
  FChoiceText := '';
  FFallbacks := [];
  FFallbackReason := '';
  FFallbackSources := nil;
end;

function TTyHelpSession.IndexOfContent(const ASourceId,
  ASymbolName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FContents) do
    if SameText(FContents[Index].Source.SourceId, ASourceId) and
      SameText(FContents[Index].SymbolName, ASymbolName) then
      Exit(Index);
  Result := -1;
end;

function TTyHelpSession.IndexOfSource(const ASources: TTyDocSources;
  const ASourceId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(ASources) do
    if SameText(ASources[Index].SourceId, ASourceId) then
      Exit(Index);
  Result := -1;
end;

function TTyHelpSession.DocumentedContent(const ASourceId,
  ASymbolName: string; out AContent: string): Boolean;
var
  Slot: Integer;
begin
  Slot := IndexOfContent(ASourceId, ASymbolName);
  if Slot < 0 then
  begin
    AContent := '';
    Exit(False);
  end;
  AContent := FContents[Slot].Content;
  Result := True;
end;

function TTyHelpSession.DocumentedSources(const ASymbol: TTySymbolId;
  const ARanked: TTyDocSources): TTyDocSources;
var
  Content: string;
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to High(ARanked) do
  begin
    if not SourceIsUsable(ARanked[Index]) then
      Continue;
    if not DocumentedContent(ARanked[Index].SourceId,
      ASymbol.QualifiedPascalName, Content) then
      Continue;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := ARanked[Index];
  end;
end;

function TTyHelpSession.TargetApplicabilityFor(
  const ASymbol: TTySymbolId): string;
var
  Target: string;
begin
  Result := '';
  if ASymbol.CompilerVersion <> '' then
    Result := 'compiler ' + ASymbol.CompilerVersion;
  if ASymbol.LazarusVersion <> '' then
  begin
    if Result <> '' then
      Result := Result + '; ';
    Result := Result + 'lazarus ' + ASymbol.LazarusVersion;
  end;
  Target := ASymbol.TargetCpu;
  if ASymbol.TargetOs <> '' then
  begin
    if Target <> '' then
      Target := Target + '-';
    Target := Target + ASymbol.TargetOs;
  end;
  if ASymbol.WidgetSet <> '' then
  begin
    if Target <> '' then
      Target := Target + '-';
    Target := Target + ASymbol.WidgetSet;
  end;
  if Target <> '' then
  begin
    if Result <> '' then
      Result := Result + '; ';
    Result := Result + 'target ' + Target;
  end;
  if ASymbol.Locale <> '' then
  begin
    if Result <> '' then
      Result := Result + '; ';
    Result := Result + 'locale ' + ASymbol.Locale;
  end;
  if Result = '' then
    Result := 'unknown target';
end;

function TTyHelpSession.ChoiceForSources(const ASymbol: TTySymbolId;
  const ASources: TTyDocSources): string;
var
  Index: Integer;
  Listing: string;
begin
  Listing := '';
  for Index := 0 to High(ASources) do
  begin
    if Listing <> '' then
      Listing := Listing + '; ';
    Listing := Listing + ASources[Index].SourceId + ' (' +
      TierName(ASources[Index].Tier) + ')';
  end;
  Result := 'The symbol "' + ASymbol.QualifiedPascalName +
    '" needs a qualified choice: ' + Listing + '.';
end;

function TTyHelpSession.ChoiceForSymbols(const ACaretText: string;
  const ACandidates: TTySymbolIds): string;
var
  Index: Integer;
  Listing: string;
begin
  Listing := '';
  for Index := 0 to High(ACandidates) do
  begin
    if Listing <> '' then
      Listing := Listing + '; ';
    Listing := Listing + ACandidates[Index].QualifiedPascalName +
      ' at ' + ExtractFileName(ACandidates[Index].DeclarationPath) +
      ' ' + IntToStr(ACandidates[Index].DeclarationLine) + ':' +
      IntToStr(ACandidates[Index].DeclarationColumn);
  end;
  Result := 'The caret "' + ACaretText +
    '" needs a qualified choice: ' + Listing + '.';
end;

function TTyHelpSession.FallbackErrorFor(
  const ASymbol: TTySymbolId): string;
begin
  Result := 'There is no documentation for "' +
    ASymbol.QualifiedPascalName + '"; fallback offers declaration, ' +
    'source, inherited-members, related-api, text-search.';
end;

procedure TTyHelpSession.OpenDocumented(const ASymbol: TTySymbolId;
  const ASource: TTyDocSource; const AContent: string);
begin
  FActive := Default(TTyHelpDocument);
  FActive.IsOpen := True;
  FActive.Source := ASource;
  FActive.SymbolName := ASymbol.QualifiedPascalName;
  FActive.Title := ASymbol.QualifiedPascalName;
  FActive.RawContent := AContent;
  FActive.RenderedContent := RenderForDisplay(AContent);
  FActive.TargetApplicability := TargetApplicabilityFor(ASymbol);
  FActive.MismatchWarning := MismatchWarningFor(
    FQuery.WantedVersionFor(ASymbol), ASource);
  if ASource.Tier = dtDeclarationFallback then
    FActive.FallbackReason := 'Declaration fallback for "' +
      ASymbol.QualifiedPascalName +
      '"; no versioned documentation was found.'
  else
    FActive.FallbackReason := '';
  FHasActive := True;
end;

function TTyHelpSession.SourceForSwitch(const ASourceId: string;
  out ASource: TTyDocSource): Boolean;
var
  Content: string;
  Index: Integer;
begin
  for Index := 0 to High(FLastRanked) do
    if SameText(FLastRanked[Index].SourceId, ASourceId) then
    begin
      if not DocumentedContent(ASourceId,
        FActiveSymbol.QualifiedPascalName, Content) then
        Exit(False);
      if not SourceIsUsable(FLastRanked[Index]) then
        Exit(False);
      ASource := FLastRanked[Index];
      Exit(True);
    end;
  ASource := Default(TTyDocSource);
  Result := False;
end;

procedure TTyHelpSession.RegisterContent(const ASource: TTyDocSource;
  const ASymbolName, AContent: string);
var
  Slot: Integer;
begin
  Slot := IndexOfContent(ASource.SourceId, ASymbolName);
  if Slot < 0 then
  begin
    Slot := Length(FContents);
    SetLength(FContents, Slot + 1);
  end;
  FContents[Slot].Source := ASource;
  FContents[Slot].SymbolName := ASymbolName;
  FContents[Slot].Content := AContent;
end;

function TTyHelpSession.OpenSymbol(const ASymbol: TTySymbolId;
  const AChain: TTyDocChain; out AError: string): Boolean;
var
  Content: string;
  Documented: TTyDocSources;
  Ranked: TTyDocSources;
begin
  ClearOutcome;
  FActiveSymbol := ASymbol;
  FHasActiveSymbol := True;
  if ASymbol.QualifiedPascalName = '' then
  begin
    AError := 'The caret names no identifier.';
    Exit(False);
  end;
  Ranked := FQuery.RankedSources(ASymbol, AChain);
  FLastRanked := Ranked;
  FFallbackSources := Ranked;
  Documented := DocumentedSources(ASymbol, Ranked);
  if Length(Documented) = 1 then
  begin
    DocumentedContent(Documented[0].SourceId,
      ASymbol.QualifiedPascalName, Content);
    OpenDocumented(ASymbol, Documented[0], Content);
    AError := '';
    Exit(True);
  end;
  if Length(Documented) > 1 then
  begin
    FChoiceSources := Documented;
    FChoiceText := ChoiceForSources(ASymbol, Documented);
    FHasChoice := True;
    AError := FChoiceText;
    Exit(False);
  end;
  FFallbacks := [hfDeclaration, hfSource, hfInheritedMembers,
    hfRelatedApi, hfTextSearch];
  FFallbackReason := 'No documentation for "' +
    ASymbol.QualifiedPascalName + '" in ' + IntToStr(Length(Ranked)) +
    ' ranked sources; fallback offers declaration, source, ' +
    'inherited-members, related-api, text-search in chain order.';
  AError := FallbackErrorFor(ASymbol);
  Result := False;
end;

function TTyHelpSession.OpenCandidates(const ACaretText: string;
  const ACandidates: TTySymbolIds; const AChain: TTyDocChain;
  out AError: string): Boolean;
begin
  ClearOutcome;
  FHasActiveSymbol := False;
  if Length(ACandidates) = 0 then
  begin
    AError := 'There is no definition at the caret for "' +
      ACaretText + '".';
    Exit(False);
  end;
  if Length(ACandidates) = 1 then
  begin
    Result := OpenSymbol(ACandidates[0], AChain, AError);
    Exit;
  end;
  FChoiceText := ChoiceForSymbols(ACaretText, ACandidates);
  FHasChoice := True;
  AError := FChoiceText;
  Result := False;
end;

function TTyHelpSession.ChooseSource(const ASourceId: string;
  out AError: string): Boolean;
var
  Content: string;
  Slot: Integer;
begin
  if not FHasChoice or (Length(FChoiceSources) = 0) then
  begin
    AError := 'There is no qualified choice to choose from.';
    Exit(False);
  end;
  Slot := IndexOfSource(FChoiceSources, ASourceId);
  if Slot < 0 then
  begin
    AError := 'There is no qualified source "' + ASourceId +
      '" for "' + FActiveSymbol.QualifiedPascalName + '".';
    Exit(False);
  end;
  DocumentedContent(FChoiceSources[Slot].SourceId,
    FActiveSymbol.QualifiedPascalName, Content);
  OpenDocumented(FActiveSymbol, FChoiceSources[Slot], Content);
  FHasChoice := False;
  FChoiceSources := nil;
  FChoiceText := '';
  AError := '';
  Result := True;
end;

function TTyHelpSession.SwitchTo(const ASourceId: string;
  out AError: string): Boolean;
var
  Content: string;
  Source: TTyDocSource;
begin
  if not FHasActive or not FHasActiveSymbol then
  begin
    AError := 'There is no open documentation to switch.';
    Exit(False);
  end;
  if not SourceForSwitch(ASourceId, Source) then
  begin
    AError := 'There is no documented source "' + ASourceId +
      '" for "' + FActiveSymbol.QualifiedPascalName + '".';
    Exit(False);
  end;
  DocumentedContent(Source.SourceId,
    FActiveSymbol.QualifiedPascalName, Content);
  OpenDocumented(FActiveSymbol, Source, Content);
  AError := '';
  Result := True;
end;

function TTyHelpSession.RenderForDisplay(
  const ARawContent: string): string;
begin
  Inc(FContentRenders);
  Result := StripHtmlToText(ARawContent);
end;

function TTyHelpSession.ExplainDiagnostic(
  const ADiagnostic: TCompilerDiagnostic;
  const AToolchainVersion: string): TTyDiagnosticHelp;
begin
  Result := ExplainDiagnosticHelp(ADiagnostic, AToolchainVersion);
end;

function TTyHelpSession.HasActive: Boolean;
begin
  Result := FHasActive;
end;

function TTyHelpSession.Active: TTyHelpDocument;
begin
  Result := FActive;
end;

function TTyHelpSession.HasChoice: Boolean;
begin
  Result := FHasChoice;
end;

function TTyHelpSession.ChoiceText: string;
begin
  Result := FChoiceText;
end;

function TTyHelpSession.ChoiceSources: TTyDocSources;
begin
  Result := FChoiceSources;
end;

function TTyHelpSession.Fallbacks: TTyHelpFallbacks;
begin
  Result := FFallbacks;
end;

function TTyHelpSession.FallbackReason: string;
begin
  Result := FFallbackReason;
end;

function TTyHelpSession.FallbackSources: TTyDocSources;
begin
  Result := FFallbackSources;
end;

function TTyHelpSession.ContentRenders: Integer;
begin
  Result := FContentRenders;
end;

end.
