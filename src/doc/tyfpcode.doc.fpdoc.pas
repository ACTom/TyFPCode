unit tyfpcode.doc.fpdoc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.core.process,
  tyfpcode.doc.symbolid, tyfpcode.doc.sources;

type
  TTyFpdocNames = array of string;

  TTyFpdocNode = record
    Name: string;
    UnitName: string;
    PackageName: string;
    ShortText: UnicodeString;
    Description: UnicodeString;
    ErrorsText: UnicodeString;
    SeeAlso: TTyFpdocNames;
  end;

  TTyFpdocDiagnosticKind = (fdkMissingDocumentation, fdkOrphanedElement,
    fdkDuplicateMapping, fdkBrokenReference, fdkBuildError);

  TTyFpdocDiagnostic = record
    NodeName: string;
    Kind: TTyFpdocDiagnosticKind;
    MessageText: string;
    Target: string;
  end;

  TTyFpdocDiagnostics = array of TTyFpdocDiagnostic;

  TTyFpdocCoverage = record
    UnitName: string;
    TotalSymbols: Integer;
    DocumentedSymbols: Integer;
    UndocumentedNames: TTyFpdocNames;
  end;

  TTyFpdocDocument = class
  private
    FDocument: TTyDocument;
    FSymbols: TTySymbolIds;
    function IndexOfSymbol(const AQualifiedName: string): Integer;
    function ReplaceChildText(const AQualifiedName, ATag: string;
      const AText: UnicodeString; out AError: string): Boolean;
  public
    constructor Create(ADocument: TTyDocument);
    procedure RegisterSymbol(const AId: TTySymbolId);
    function FindNode(const AQualifiedName: string;
      out ANode: TTyFpdocNode): Boolean;
    function FindSymbol(const ANodeName: string;
      out AId: TTySymbolId): Boolean;
    function NodeCount: Integer;
    function InsertSkeleton(const AId: TTySymbolId;
      out AError: string): Boolean;
    function SetShortText(const AQualifiedName, AShortText: string;
      out AError: string): Boolean;
    function SetDescriptionText(const AQualifiedName,
      ADescription: string; out AError: string): Boolean;
    function SetErrorsText(const AQualifiedName, AErrorsText: string;
      out AError: string): Boolean;
    function AddSeeAlso(const AQualifiedName, ATarget: string;
      out AError: string): Boolean;
    function RenderPreview(const AQualifiedName: string;
      out APreview: string; out AError: string): Boolean;
    function Diagnose: TTyFpdocDiagnostics;
    function CoverageForUnit(const AUnitName: string;
      out ACoverage: TTyFpdocCoverage; out AError: string): Boolean;
    property Document: TTyDocument read FDocument;
  end;

  TTyFpdocBuild = class
  private
    FExitCode: Integer;
    FExitObserved: Boolean;
    FFactory: ITyProcessFactory;
    FFailures: TTyFpdocDiagnostics;
    FNodes: TTyFpdocNames;
    FPending: UTF8String;
    FRunner: ITyProcessRunner;
    FTranscript: UTF8String;
    function IndexOfNode(const AQualifiedName: string): Integer;
    procedure HandleChunk(Sender: TObject; const AText: UTF8String;
      AIsStdErr: Boolean);
    procedure HandleExit(Sender: TObject; AExitCode: Integer);
    procedure ScanLine(const ALine: string; AIsStdErr: Boolean);
  public
    constructor Create(AFactory: ITyProcessFactory);
    procedure RegisterNode(const AQualifiedName: string);
    function Start(const AExecutable: string;
      const AArguments: array of string; const AWorkingDirectory: string;
      out AError: string): Boolean;
    procedure Poll;
    procedure RequestStop;
    function Running: Boolean;
    function Transcript: UTF8String;
    function Failures: TTyFpdocDiagnostics;
    function ExitObserved: Boolean;
    function ExitCode: Integer;
  end;

implementation

type
  TTyFpdocSpan = record
    Name: string;
    UnitName: string;
    PackageName: string;
    OpenAt: Integer;
    TagEnd: Integer;
    CloseAt: Integer;
    Inner: UnicodeString;
    ShortText: UnicodeString;
    Description: UnicodeString;
    ErrorsText: UnicodeString;
    SeeAlso: TTyFpdocNames;
  end;

  TTyFpdocSpans = array of TTyFpdocSpan;

  TTyFpdocModule = record
    Name: string;
    OpenAt: Integer;
    CloseAt: Integer;
  end;

  TTyFpdocModules = array of TTyFpdocModule;

function FindToken(const AText: UnicodeString; const AToken: string;
  AFrom: Integer): Integer;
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

function FindChar(const AText: UnicodeString; AChar: WideChar;
  AFrom: Integer): Integer;
var
  Index: Integer;
begin
  for Index := AFrom to Length(AText) do
    if AText[Index] = AChar then
      Exit(Index);
  Result := 0;
end;

function TagBoundaryOk(const ALowered: UnicodeString;
  AAfterOpen: Integer): Boolean;
var
  Next: WideChar;
begin
  if AAfterOpen > Length(ALowered) then
    Exit(False);
  Next := ALowered[AAfterOpen];
  Result := Next in [' ', #9, #10, #13, '/', '>'];
end;

function FindOpenTag(const ALowered: UnicodeString; const ATag: string;
  AFrom: Integer): Integer;
var
  Found: Integer;
begin
  Found := AFrom;
  repeat
    Found := FindToken(ALowered, ATag, Found);
    if Found = 0 then
      Exit(0);
    if TagBoundaryOk(ALowered, Found + Length(ATag)) then
      Exit(Found);
    Found := Found + 1;
  until False;
end;

function AttributeValue(const AText, ALowered: UnicodeString;
  ATagOpen, ATagEnd: Integer; const AName: string): string;
var
  Cursor, ValueEnd, ValueStart: Integer;
  LoweredName: string;
begin
  Result := '';
  LoweredName := LowerCase(AName);
  Cursor := FindToken(ALowered, LoweredName, ATagOpen);
  while (Cursor > 0) and (Cursor < ATagEnd) do
  begin
    Cursor := Cursor + Length(LoweredName);
    while (Cursor < ATagEnd) and (ALowered[Cursor] in [' ', #9]) do
      Inc(Cursor);
    if (Cursor < ATagEnd) and (ALowered[Cursor] = '=') then
    begin
      Inc(Cursor);
      while (Cursor < ATagEnd) and (ALowered[Cursor] in [' ', #9]) do
        Inc(Cursor);
      if (Cursor < ATagEnd) and (AText[Cursor] = '"') then
      begin
        ValueStart := Cursor + 1;
        ValueEnd := FindChar(AText, '"', ValueStart);
        if (ValueEnd > 0) and (ValueEnd < ATagEnd) then
          Exit(string(Copy(AText, ValueStart, ValueEnd - ValueStart)));
      end;
      Exit('');
    end;
    Cursor := FindToken(ALowered, LoweredName, Cursor);
  end;
end;

function ChildRange(const ALowered: UnicodeString; const ATag: string;
  AInnerAt: Integer; out AContentAt, AContentEnd: Integer): Boolean;
var
  CloseAt, OpenAt, OpenEnd: Integer;
begin
  AContentAt := 0;
  AContentEnd := 0;
  OpenAt := FindOpenTag(ALowered, '<' + ATag, 1);
  if OpenAt = 0 then
    Exit(False);
  OpenEnd := FindChar(ALowered, '>', OpenAt);
  if OpenEnd = 0 then
    Exit(False);
  CloseAt := FindToken(ALowered, '</' + ATag + '>', OpenEnd);
  if CloseAt = 0 then
    Exit(False);
  AContentAt := AInnerAt + OpenEnd;
  AContentEnd := AInnerAt + CloseAt - 1;
  Result := True;
end;

function ChildText(const AText: UnicodeString; const ATag: string;
  const AInner: UnicodeString; AInnerAt: Integer;
  out AContent: UnicodeString): Boolean;
var
  ContentAt, ContentEnd: Integer;
  Lowered: UnicodeString;
begin
  Lowered := LowerCase(AInner);
  if not ChildRange(Lowered, ATag, AInnerAt, ContentAt, ContentEnd) then
  begin
    AContent := '';
    Exit(False);
  end;
  AContent := Trim(Copy(AText, ContentAt, ContentEnd - ContentAt));
  Result := True;
end;

function LinkTargets(const AText: UnicodeString;
  const AInner: UnicodeString; AInnerAt: Integer): TTyFpdocNames;
var
  CloseAt, LinkAt, LinkEnd: Integer;
  Lowered, SeeLowered: UnicodeString;
  SeeContentAt, SeeContentEnd: Integer;
  Target: string;
begin
  Result := nil;
  Lowered := LowerCase(AText);
  SeeLowered := LowerCase(AInner);
  if not ChildRange(SeeLowered, 'seealso', AInnerAt, SeeContentAt,
    SeeContentEnd) then
    Exit;
  LinkAt := SeeContentAt;
  while True do
  begin
    LinkAt := FindOpenTag(Lowered, '<link', LinkAt);
    if (LinkAt = 0) or (LinkAt >= SeeContentEnd) then
      Exit;
    LinkEnd := FindChar(Lowered, '>', LinkAt);
    if (LinkEnd = 0) or (LinkEnd > SeeContentEnd) then
      Exit;
    Target := AttributeValue(AText, Lowered, LinkAt, LinkEnd, 'id');
    if Target <> '' then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Target;
    end;
    CloseAt := FindToken(Lowered, '</link>', LinkEnd);
    if (CloseAt > 0) and (CloseAt < SeeContentEnd) then
      LinkAt := CloseAt + Length('</link>')
    else
      LinkAt := LinkEnd + 1;
  end;
end;

function FpdocEscape(const AText: UnicodeString): UnicodeString;
begin
  Result := AText;
  Result := StringReplace(Result, UnicodeString('&'),
    UnicodeString('&amp;'), [rfReplaceAll]);
  Result := StringReplace(Result, UnicodeString('<'),
    UnicodeString('&lt;'), [rfReplaceAll]);
  Result := StringReplace(Result, UnicodeString('>'),
    UnicodeString('&gt;'), [rfReplaceAll]);
  Result := StringReplace(Result, UnicodeString('"'),
    UnicodeString('&quot;'), [rfReplaceAll]);
end;

function FpdocUnescape(const AText: UnicodeString): UnicodeString;
begin
  Result := AText;
  Result := StringReplace(Result, UnicodeString('&lt;'),
    UnicodeString('<'), [rfReplaceAll]);
  Result := StringReplace(Result, UnicodeString('&gt;'),
    UnicodeString('>'), [rfReplaceAll]);
  Result := StringReplace(Result, UnicodeString('&quot;'),
    UnicodeString('"'), [rfReplaceAll]);
  Result := StringReplace(Result, UnicodeString('&amp;'),
    UnicodeString('&'), [rfReplaceAll]);
end;

function JoinSeeAlso(const ANames: TTyFpdocNames): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ANames) do
  begin
    if Result <> '' then
      Result := Result + ', ';
    Result := Result + ANames[Index];
  end;
end;

function ModuleBefore(const AModules: TTyFpdocModules;
  APosition: Integer): Integer;
var
  Found, Index: Integer;
begin
  Found := -1;
  for Index := 0 to High(AModules) do
    if (AModules[Index].OpenAt < APosition) and
      ((Found < 0) or (AModules[Index].OpenAt > AModules[Found].OpenAt)) then
      Found := Index;
  Result := Found;
end;

function PackageBefore(const AText, ALowered: UnicodeString;
  APosition: Integer): string;
var
  Cursor, Found, TagEnd: Integer;
begin
  Result := '';
  Cursor := 1;
  Found := 0;
  while True do
  begin
    Cursor := FindOpenTag(ALowered, '<package', Cursor);
    if (Cursor = 0) or (Cursor >= APosition) then
      Break;
    Found := Cursor;
    Cursor := Cursor + 1;
  end;
  if Found = 0 then
    Exit;
  TagEnd := FindChar(ALowered, '>', Found);
  if TagEnd = 0 then
    Exit;
  Result := AttributeValue(AText, ALowered, Found, TagEnd, 'name');
end;

procedure ParseFpdoc(const AText: UnicodeString; out ASpans: TTyFpdocSpans;
  out AModules: TTyFpdocModules; out APackageClose: Integer);
var
  CloseAt, Cursor, ModuleClose, ModuleEnd, ModuleAt, ModuleSlot: Integer;
  Lowered: UnicodeString;
  Span: TTyFpdocSpan;
begin
  ASpans := nil;
  AModules := nil;
  Lowered := LowerCase(AText);
  Cursor := 1;
  while True do
  begin
    ModuleAt := FindOpenTag(Lowered, '<module', Cursor);
    if ModuleAt = 0 then
      Break;
    ModuleEnd := FindChar(Lowered, '>', ModuleAt);
    if ModuleEnd = 0 then
      Break;
    ModuleClose := FindToken(Lowered, '</module>', ModuleEnd);
    if ModuleClose = 0 then
      Break;
    ModuleSlot := Length(AModules);
    SetLength(AModules, ModuleSlot + 1);
    AModules[ModuleSlot].Name := AttributeValue(AText, Lowered, ModuleAt,
      ModuleEnd, 'name');
    AModules[ModuleSlot].OpenAt := ModuleAt;
    AModules[ModuleSlot].CloseAt := ModuleClose;
    Cursor := ModuleClose + 1;
  end;
  APackageClose := FindToken(Lowered, '</package>', 1);
  Cursor := 1;
  while True do
  begin
    Cursor := FindOpenTag(Lowered, '<element', Cursor);
    if Cursor = 0 then
      Break;
    Span := Default(TTyFpdocSpan);
    Span.OpenAt := Cursor;
    Span.TagEnd := FindChar(Lowered, '>', Cursor);
    if Span.TagEnd = 0 then
      Break;
    Span.Name := AttributeValue(AText, Lowered, Cursor, Span.TagEnd,
      'name');
    CloseAt := FindToken(Lowered, '</element>', Span.TagEnd);
    if CloseAt = 0 then
      Break;
    Span.CloseAt := CloseAt;
    Span.Inner := Copy(AText, Span.TagEnd + 1, CloseAt - Span.TagEnd - 1);
    ChildText(AText, 'short', Span.Inner, Span.TagEnd + 1,
      Span.ShortText);
    ChildText(AText, 'descr', Span.Inner, Span.TagEnd + 1,
      Span.Description);
    ChildText(AText, 'errors', Span.Inner, Span.TagEnd + 1,
      Span.ErrorsText);
    Span.SeeAlso := LinkTargets(AText, Span.Inner, Span.TagEnd + 1);
    ModuleSlot := ModuleBefore(AModules, Cursor);
    if ModuleSlot >= 0 then
      Span.UnitName := AModules[ModuleSlot].Name;
    Span.PackageName := PackageBefore(AText, Lowered, Cursor);
    Span.ShortText := FpdocUnescape(Span.ShortText);
    Span.Description := FpdocUnescape(Span.Description);
    Span.ErrorsText := FpdocUnescape(Span.ErrorsText);
    SetLength(ASpans, Length(ASpans) + 1);
    ASpans[High(ASpans)] := Span;
    Cursor := CloseAt + Length('</element>');
  end;
end;

function LineIndentOf(const AText: UnicodeString;
  APosition: Integer): UnicodeString;
var
  Cursor: Integer;
begin
  Cursor := APosition;
  while (Cursor > 1) and (AText[Cursor - 1] in [' ', #9]) do
    Dec(Cursor);
  Result := Copy(AText, Cursor, APosition - Cursor);
end;

function BackOverIndent(const AText: UnicodeString;
  APosition: Integer): Integer;
begin
  Result := APosition;
  while (Result > 1) and (AText[Result - 1] in [' ', #9]) do
    Dec(Result);
end;

function SpanToNode(const ASpan: TTyFpdocSpan): TTyFpdocNode;
begin
  Result := Default(TTyFpdocNode);
  Result.Name := ASpan.Name;
  Result.UnitName := ASpan.UnitName;
  Result.PackageName := ASpan.PackageName;
  Result.ShortText := ASpan.ShortText;
  Result.Description := ASpan.Description;
  Result.ErrorsText := ASpan.ErrorsText;
  Result.SeeAlso := ASpan.SeeAlso;
end;

function IndexOfSpan(const ASpans: TTyFpdocSpans;
  const AQualifiedName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(ASpans) do
    if SameText(ASpans[Index].Name, AQualifiedName) then
      Exit(Index);
  Result := -1;
end;

function IndexOfName(const ANames: TTyFpdocNames;
  const AQualifiedName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(ANames) do
    if SameText(ANames[Index], AQualifiedName) then
      Exit(Index);
  Result := -1;
end;

constructor TTyFpdocDocument.Create(ADocument: TTyDocument);
begin
  inherited Create;
  FDocument := ADocument;
end;

procedure TTyFpdocDocument.RegisterSymbol(const AId: TTySymbolId);
var
  Slot: Integer;
begin
  Slot := IndexOfSymbol(AId.QualifiedPascalName);
  if Slot >= 0 then
  begin
    FSymbols[Slot] := AId;
    Exit;
  end;
  SetLength(FSymbols, Length(FSymbols) + 1);
  FSymbols[High(FSymbols)] := AId;
end;

function TTyFpdocDocument.IndexOfSymbol(
  const AQualifiedName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSymbols) do
    if SameText(FSymbols[Index].QualifiedPascalName, AQualifiedName) then
      Exit(Index);
  Result := -1;
end;

function TTyFpdocDocument.FindNode(const AQualifiedName: string;
  out ANode: TTyFpdocNode): Boolean;
var
  Modules: TTyFpdocModules;
  PackageClose: Integer;
  Slot: Integer;
  Spans: TTyFpdocSpans;
begin
  ANode := Default(TTyFpdocNode);
  ParseFpdoc(UnicodeString(FDocument.Text), Spans, Modules, PackageClose);
  Slot := IndexOfSpan(Spans, AQualifiedName);
  if Slot < 0 then
    Exit(False);
  ANode := SpanToNode(Spans[Slot]);
  Result := True;
end;

function TTyFpdocDocument.FindSymbol(const ANodeName: string;
  out AId: TTySymbolId): Boolean;
var
  Node: TTyFpdocNode;
  Slot: Integer;
begin
  AId := Default(TTySymbolId);
  if not FindNode(ANodeName, Node) then
    Exit(False);
  Slot := IndexOfSymbol(Node.Name);
  if Slot < 0 then
    Exit(False);
  AId := FSymbols[Slot];
  Result := True;
end;

function TTyFpdocDocument.NodeCount: Integer;
var
  Modules: TTyFpdocModules;
  PackageClose: Integer;
  Spans: TTyFpdocSpans;
begin
  ParseFpdoc(UnicodeString(FDocument.Text), Spans, Modules, PackageClose);
  Result := Length(Spans);
end;

function ElementBlock(const AElementIndent, AChildIndent: UnicodeString;
  const AQualifiedName: string): UnicodeString;
begin
  Result := AElementIndent + '<element name="' +
    UnicodeString(AQualifiedName) + '">' + #10 + AChildIndent +
    '<short></short>' + #10 + AChildIndent + '<descr></descr>' + #10 +
    AElementIndent + '</element>' + #10;
end;

function TTyFpdocDocument.InsertSkeleton(const AId: TTySymbolId;
  out AError: string): Boolean;
var
  Block: UnicodeString;
  ChildIndent, CloseIndent, ElementIndent: UnicodeString;
  Index: Integer;
  InsertAt, ModuleSlot: Integer;
  Modules: TTyFpdocModules;
  PackageClose: Integer;
  PackageName: string;
  Spans: TTyFpdocSpans;
  Text: UnicodeString;
begin
  if AId.QualifiedPascalName = '' then
  begin
    AError := 'The symbol names no identifier.';
    Exit(False);
  end;
  Text := UnicodeString(FDocument.Text);
  ParseFpdoc(Text, Spans, Modules, PackageClose);
  if IndexOfSpan(Spans, AId.QualifiedPascalName) >= 0 then
  begin
    AError := 'The FPDoc node "' + AId.QualifiedPascalName +
      '" already exists.';
    Exit(False);
  end;
  ModuleSlot := -1;
  for Index := 0 to High(Modules) do
    if SameText(Modules[Index].Name, AId.UnitName) then
    begin
      ModuleSlot := Index;
      Break;
    end;
  if ModuleSlot >= 0 then
  begin
    CloseIndent := LineIndentOf(Text, Modules[ModuleSlot].CloseAt);
    ElementIndent := CloseIndent + '  ';
    ChildIndent := ElementIndent + '  ';
    Block := ElementBlock(ElementIndent, ChildIndent,
      AId.QualifiedPascalName);
    InsertAt := BackOverIndent(Text, Modules[ModuleSlot].CloseAt);
    Text := Copy(Text, 1, InsertAt - 1) + Block +
      Copy(Text, InsertAt, MaxInt);
    FDocument.ReplaceText(Text);
    AError := '';
    Exit(True);
  end;
  if PackageClose > 0 then
  begin
    CloseIndent := LineIndentOf(Text, PackageClose);
    Block := CloseIndent + '  <module name="' +
      UnicodeString(AId.UnitName) + '">' + #10 +
      ElementBlock(CloseIndent + '    ', CloseIndent + '      ',
        AId.QualifiedPascalName) + CloseIndent + '  </module>' + #10;
    InsertAt := BackOverIndent(Text, PackageClose);
    Text := Copy(Text, 1, InsertAt - 1) + Block +
      Copy(Text, InsertAt, MaxInt);
    FDocument.ReplaceText(Text);
    AError := '';
    Exit(True);
  end;
  PackageName := AId.PackageId;
  if PackageName = '' then
    PackageName := 'workspace';
  if Text <> '' then
    if Text[Length(Text)] <> #10 then
      Text := Text + #10;
  Block := '<package name="' + UnicodeString(PackageName) + '">' + #10 +
    '  <module name="' + UnicodeString(AId.UnitName) + '">' + #10 +
    ElementBlock('    ', '      ', AId.QualifiedPascalName) +
    '  </module>' + #10 + '</package>' + #10;
  FDocument.ReplaceText(Text + Block);
  AError := '';
  Result := True;
end;

function TTyFpdocDocument.ReplaceChildText(const AQualifiedName,
  ATag: string; const AText: UnicodeString; out AError: string): Boolean;
var
  ContentAt, ContentEnd: Integer;
  FullText: UnicodeString;
  InnerAt: Integer;
  Lowered: UnicodeString;
  Modules: TTyFpdocModules;
  PackageClose: Integer;
  Slot: Integer;
  Spans: TTyFpdocSpans;
begin
  FullText := UnicodeString(FDocument.Text);
  ParseFpdoc(FullText, Spans, Modules, PackageClose);
  Slot := IndexOfSpan(Spans, AQualifiedName);
  if Slot < 0 then
  begin
    AError := 'There is no FPDoc node for "' + AQualifiedName + '".';
    Exit(False);
  end;
  Lowered := LowerCase(Spans[Slot].Inner);
  InnerAt := Spans[Slot].TagEnd + 1;
  if ChildRange(Lowered, ATag, InnerAt, ContentAt, ContentEnd) then
  begin
    FullText := Copy(FullText, 1, ContentAt - 1) + FpdocEscape(AText) +
      Copy(FullText, ContentEnd, MaxInt);
    FDocument.ReplaceText(FullText);
    AError := '';
    Exit(True);
  end;
  FullText := Copy(FullText, 1, Spans[Slot].TagEnd) + #10 +
    LineIndentOf(FullText, Spans[Slot].OpenAt) + '  <' +
    UnicodeString(ATag) + '>' + FpdocEscape(AText) + '</' +
    UnicodeString(ATag) + '>' +
    Copy(FullText, Spans[Slot].TagEnd + 1, MaxInt);
  FDocument.ReplaceText(FullText);
  AError := '';
  Result := True;
end;

function TTyFpdocDocument.SetShortText(const AQualifiedName,
  AShortText: string; out AError: string): Boolean;
begin
  Result := ReplaceChildText(AQualifiedName, 'short',
    UnicodeString(AShortText), AError);
end;

function TTyFpdocDocument.SetDescriptionText(const AQualifiedName,
  ADescription: string; out AError: string): Boolean;
begin
  Result := ReplaceChildText(AQualifiedName, 'descr',
    UnicodeString(ADescription), AError);
end;

function TTyFpdocDocument.SetErrorsText(const AQualifiedName,
  AErrorsText: string; out AError: string): Boolean;
begin
  Result := ReplaceChildText(AQualifiedName, 'errors',
    UnicodeString(AErrorsText), AError);
end;

function TTyFpdocDocument.AddSeeAlso(const AQualifiedName,
  ATarget: string; out AError: string): Boolean;
var
  CloseAt, ContentAt, ContentEnd, SeeEnd: Integer;
  FullText: UnicodeString;
  Indent: UnicodeString;
  InnerAt: Integer;
  Lowered: UnicodeString;
  Modules: TTyFpdocModules;
  PackageClose: Integer;
  Slot: Integer;
  Spans: TTyFpdocSpans;
  Target: string;
begin
  FullText := UnicodeString(FDocument.Text);
  ParseFpdoc(FullText, Spans, Modules, PackageClose);
  Slot := IndexOfSpan(Spans, AQualifiedName);
  if Slot < 0 then
  begin
    AError := 'There is no FPDoc node for "' + AQualifiedName + '".';
    Exit(False);
  end;
  for Target in Spans[Slot].SeeAlso do
    if SameText(Target, ATarget) then
    begin
      AError := '';
      Exit(True);
    end;
  Lowered := LowerCase(Spans[Slot].Inner);
  InnerAt := Spans[Slot].TagEnd + 1;
  Indent := LineIndentOf(FullText, Spans[Slot].OpenAt) + '  ';
  if ChildRange(Lowered, 'seealso', InnerAt, ContentAt, ContentEnd) then
  begin
    SeeEnd := ContentEnd;
    FullText := Copy(FullText, 1, SeeEnd - 1) + '<link id="' +
      UnicodeString(ATarget) + '"/>' +
      Copy(FullText, SeeEnd, MaxInt);
    FDocument.ReplaceText(FullText);
    AError := '';
    Exit(True);
  end;
  CloseAt := BackOverIndent(FullText, Spans[Slot].CloseAt);
  FullText := Copy(FullText, 1, CloseAt - 1) + Indent +
    '<seealso><link id="' + UnicodeString(ATarget) + '"/></seealso>' +
    #10 + Copy(FullText, CloseAt, MaxInt);
  FDocument.ReplaceText(FullText);
  AError := '';
  Result := True;
end;

function TTyFpdocDocument.RenderPreview(const AQualifiedName: string;
  out APreview: string; out AError: string): Boolean;
var
  Node: TTyFpdocNode;
  Preview: UnicodeString;
begin
  APreview := '';
  if not FindNode(AQualifiedName, Node) then
  begin
    AError := 'There is no FPDoc node for "' + AQualifiedName + '".';
    Exit(False);
  end;
  Preview := UnicodeString(Node.Name);
  if Trim(string(StripHtmlToText(string(Node.ShortText)))) <> '' then
    Preview := Preview + #10 +
      UnicodeString(StripHtmlToText(string(Node.ShortText)));
  if Trim(string(StripHtmlToText(string(Node.Description)))) <> '' then
    Preview := Preview + #10 +
      UnicodeString(StripHtmlToText(string(Node.Description)));
  if Trim(string(StripHtmlToText(string(Node.ErrorsText)))) <> '' then
    Preview := Preview + #10 + 'Errors: ' +
      UnicodeString(StripHtmlToText(string(Node.ErrorsText)));
  if Length(Node.SeeAlso) > 0 then
    Preview := Preview + #10 + 'See also: ' +
      UnicodeString(JoinSeeAlso(Node.SeeAlso));
  APreview := string(Preview);
  AError := '';
  Result := True;
end;

function TTyFpdocDocument.Diagnose: TTyFpdocDiagnostics;
var
  Counts: array of Integer;
  Diagnostic: TTyFpdocDiagnostic;
  Index, NameIndex: Integer;
  Modules: TTyFpdocModules;
  Names: TTyFpdocNames;
  PackageClose: Integer;
  Spans: TTyFpdocSpans;
  Target: string;
begin
  Result := nil;
  ParseFpdoc(UnicodeString(FDocument.Text), Spans, Modules, PackageClose);
  Names := nil;
  Counts := nil;
  for Index := 0 to High(Spans) do
  begin
    NameIndex := IndexOfName(Names, Spans[Index].Name);
    if NameIndex < 0 then
    begin
      NameIndex := Length(Names);
      SetLength(Names, NameIndex + 1);
      SetLength(Counts, NameIndex + 1);
      Names[NameIndex] := Spans[Index].Name;
      Counts[NameIndex] := 0;
    end;
    Counts[NameIndex] := Counts[NameIndex] + 1;
  end;
  for NameIndex := 0 to High(Names) do
    if Counts[NameIndex] > 1 then
    begin
      Diagnostic := Default(TTyFpdocDiagnostic);
      Diagnostic.NodeName := Names[NameIndex];
      Diagnostic.Kind := fdkDuplicateMapping;
      Diagnostic.MessageText := 'The FPDoc node "' + Names[NameIndex] +
        '" is documented more than once.';
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Diagnostic;
    end;
  for Index := 0 to High(Spans) do
  begin
    if IndexOfSymbol(Spans[Index].Name) >= 0 then
      Continue;
    if IndexOfSpan(Copy(Spans, 0, Index), Spans[Index].Name) >= 0 then
      Continue;
    Diagnostic := Default(TTyFpdocDiagnostic);
    Diagnostic.NodeName := Spans[Index].Name;
    Diagnostic.Kind := fdkOrphanedElement;
    Diagnostic.MessageText := 'The FPDoc node "' + Spans[Index].Name +
      '" documents no registered symbol.';
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Diagnostic;
  end;
  for Index := 0 to High(Spans) do
    for Target in Spans[Index].SeeAlso do
      if (IndexOfSpan(Spans, Target) < 0) and
        (IndexOfSymbol(Target) < 0) then
      begin
        Diagnostic := Default(TTyFpdocDiagnostic);
        Diagnostic.NodeName := Spans[Index].Name;
        Diagnostic.Kind := fdkBrokenReference;
        Diagnostic.MessageText := 'The FPDoc node "' +
          Spans[Index].Name + '" links to unknown "' + Target + '".';
        Diagnostic.Target := Target;
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Diagnostic;
      end;
  for Index := 0 to High(FSymbols) do
    if IndexOfSpan(Spans, FSymbols[Index].QualifiedPascalName) < 0 then
    begin
      Diagnostic := Default(TTyFpdocDiagnostic);
      Diagnostic.NodeName := FSymbols[Index].QualifiedPascalName;
      Diagnostic.Kind := fdkMissingDocumentation;
      Diagnostic.MessageText := 'The symbol "' +
        FSymbols[Index].QualifiedPascalName +
        '" has no FPDoc documentation.';
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Diagnostic;
    end;
end;

function TTyFpdocDocument.CoverageForUnit(const AUnitName: string;
  out ACoverage: TTyFpdocCoverage; out AError: string): Boolean;
var
  Index: Integer;
  Node: TTyFpdocNode;
begin
  ACoverage := Default(TTyFpdocCoverage);
  ACoverage.UnitName := AUnitName;
  for Index := 0 to High(FSymbols) do
  begin
    if not SameText(FSymbols[Index].UnitName, AUnitName) then
      Continue;
    ACoverage.TotalSymbols := ACoverage.TotalSymbols + 1;
    if FindNode(FSymbols[Index].QualifiedPascalName, Node) and
      ((Trim(string(Node.ShortText)) <> '') or
      (Trim(string(Node.Description)) <> '')) then
      ACoverage.DocumentedSymbols := ACoverage.DocumentedSymbols + 1
    else
    begin
      SetLength(ACoverage.UndocumentedNames,
        Length(ACoverage.UndocumentedNames) + 1);
      ACoverage.UndocumentedNames[High(ACoverage.UndocumentedNames)] :=
        FSymbols[Index].QualifiedPascalName;
    end;
  end;
  if ACoverage.TotalSymbols = 0 then
  begin
    AError := 'There is no symbol registered for unit "' + AUnitName +
      '".';
    Exit(False);
  end;
  AError := '';
  Result := True;
end;

constructor TTyFpdocBuild.Create(AFactory: ITyProcessFactory);
begin
  inherited Create;
  FFactory := AFactory;
end;

procedure TTyFpdocBuild.RegisterNode(const AQualifiedName: string);
begin
  if IndexOfNode(AQualifiedName) >= 0 then
    Exit;
  SetLength(FNodes, Length(FNodes) + 1);
  FNodes[High(FNodes)] := AQualifiedName;
end;

function TTyFpdocBuild.IndexOfNode(const AQualifiedName: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FNodes) do
    if SameText(FNodes[Index], AQualifiedName) then
      Exit(Index);
  Result := -1;
end;

function TTyFpdocBuild.Start(const AExecutable: string;
  const AArguments: array of string; const AWorkingDirectory: string;
  out AError: string): Boolean;
var
  Index: Integer;
  Spec: TProcessSpec;
begin
  if Running then
  begin
    AError := '';
    Exit(True);
  end;
  if AExecutable = '' then
  begin
    AError := 'The fpdoc build names no executable.';
    Exit(False);
  end;
  Spec := Default(TProcessSpec);
  Spec.Executable := AExecutable;
  SetLength(Spec.Arguments, Length(AArguments));
  for Index := 0 to High(AArguments) do
    Spec.Arguments[Index] := AArguments[Index];
  Spec.WorkingDirectory := AWorkingDirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  FTranscript := '';
  FFailures := nil;
  FPending := '';
  FExitObserved := False;
  FExitCode := 0;
  FRunner := FFactory.CreateRunner;
  FRunner.SetOnChunk(@HandleChunk);
  FRunner.SetOnExit(@HandleExit);
  try
    FRunner.Start(Spec);
  except
    on E: Exception do
    begin
      FRunner := nil;
      AError := E.Message;
      Exit(False);
    end;
  end;
  AError := '';
  Result := True;
end;

procedure TTyFpdocBuild.Poll;
begin
  if Assigned(FRunner) then
    FRunner.Poll;
end;

procedure TTyFpdocBuild.RequestStop;
begin
  if Running then
    FRunner.RequestStop;
end;

function TTyFpdocBuild.Running: Boolean;
begin
  Result := Assigned(FRunner) and FRunner.IsRunning;
end;

function TTyFpdocBuild.Transcript: UTF8String;
begin
  Result := FTranscript;
end;

function TTyFpdocBuild.Failures: TTyFpdocDiagnostics;
begin
  Result := FFailures;
end;

function TTyFpdocBuild.ExitObserved: Boolean;
begin
  Result := FExitObserved;
end;

function TTyFpdocBuild.ExitCode: Integer;
begin
  Result := FExitCode;
end;

function BuildLineBreakAt(const AText: UTF8String): Integer;
var
  Index: Integer;
begin
  for Index := 1 to Length(AText) do
    if AText[Index] = #10 then
      Exit(Index);
  Result := 0;
end;

procedure TTyFpdocBuild.ScanLine(const ALine: string;
  AIsStdErr: Boolean);
var
  Best: string;
  Failure: TTyFpdocDiagnostic;
  Index: Integer;
begin
  if Pos('Error', ALine) = 0 then
    Exit;
  Best := '';
  for Index := 0 to High(FNodes) do
    if (Pos(FNodes[Index], ALine) > 0) and
      (Length(FNodes[Index]) > Length(Best)) then
      Best := FNodes[Index];
  Failure := Default(TTyFpdocDiagnostic);
  Failure.NodeName := Best;
  Failure.Kind := fdkBuildError;
  Failure.MessageText := ALine;
  SetLength(FFailures, Length(FFailures) + 1);
  FFailures[High(FFailures)] := Failure;
end;

procedure TTyFpdocBuild.HandleChunk(Sender: TObject;
  const AText: UTF8String; AIsStdErr: Boolean);
var
  BreakAt: Integer;
  Line: UTF8String;
begin
  FTranscript := FTranscript + AText;
  FPending := FPending + AText;
  repeat
    BreakAt := BuildLineBreakAt(FPending);
    if BreakAt = 0 then
      Exit;
    Line := Copy(FPending, 1, BreakAt - 1);
    Delete(FPending, 1, BreakAt);
    if (Line <> '') and (Line[Length(Line)] = #13) then
      Delete(Line, Length(Line), 1);
    ScanLine(string(Line), AIsStdErr);
  until False;
end;

procedure TTyFpdocBuild.HandleExit(Sender: TObject; AExitCode: Integer);
var
  Trailing: UTF8String;
begin
  FExitObserved := True;
  FExitCode := AExitCode;
  Trailing := FPending;
  FPending := '';
  if (Trailing <> '') and (Trailing[Length(Trailing)] = #13) then
    Delete(Trailing, Length(Trailing), 1);
  if Trailing <> '' then
    ScanLine(string(Trailing), True);
end;

end.
