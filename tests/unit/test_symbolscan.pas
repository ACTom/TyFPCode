unit test_symbolscan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.symbolscan,
  test_support;

type
  TSymbolScanTests = class(TTestCase)
  private
    function ReadPart(const AName: string; out APath: string;
      out AText: UnicodeString): Boolean;
    function Shown(const ALines: array of string;
      AInterfaceOnly: Boolean = False): string;
  published
    procedure AUnitGivesItsDeclarationsWithTheirPlaces;
    procedure ClassesGiveTheirMembers;
    procedure PropertiesNameTheirReadFunctions;
    procedure RecordsWithVariantsAndNestedOnes;
    procedure ForwardAndShortClasses;
    procedure GenericsAndHelpers;
    procedure BodiesAreSteppedOver;
    procedure TheInterfaceAloneStopsThere;
    procedure AProgramHasNoInterface;
    procedure IncludedDeclarationsNameTheirFile;
    procedure UsedUnitsKeepTheirSpelling;
    procedure ConditionsTheFileDecidesAreFollowed;
    procedure ABodyInTheInterfaceIsSteppedOver;
    procedure BrokenTextEnds;
    procedure EveryUnitOfOursNamesItself;
    procedure ItIsFast;
  end;

implementation

const
  KindNames: array[TTySymbolKind] of string = ('unit', 'class', 'record',
    'interface', 'type', 'value', 'routine', 'method', 'property', 'field',
    'const', 'var');

function TSymbolScanTests.Shown(const ALines: array of string;
  AInterfaceOnly: Boolean): string;
var
  Line, Text: string;
  Symbol: TTyScannedSymbol;
begin
  Text := '';
  for Line in ALines do
    Text := Text + Line + #10;
  Result := '';
  for Symbol in ScanSymbols(UTF8Decode(Text), AInterfaceOnly).Symbols do
  begin
    Result := Result + IntToStr(Symbol.Line) + ' ' + KindNames[Symbol.Kind] +
      ' ';
    if Symbol.Owner <> '' then
      Result := Result + Symbol.Owner + '.';
    Result := Result + Symbol.Name;
    if not Symbol.InInterface then
      Result := Result + '-';
    Result := Result + '|';
  end;
end;

procedure TSymbolScanTests.AUnitGivesItsDeclarationsWithTheirPlaces;
begin
  AssertEquals('1 unit My.Unit1|5 const One|6 const Two|' +
    '8 type TColour|8 value clRed|8 value clBlue|9 type TName|' +
    '10 type TEvent|11 type TSet|13 var A|13 var B|14 var C|' +
    '16 const Hello|17 routine DoIt|18 routine Answer|',
    Shown([
    'unit My.Unit1;',
    'interface',
    'uses Classes, SysUtils;',
    'const',
    '  One = 1;',
    '  Two: array[0..1] of Integer = (1, 2);',
    'type',
    '  TColour = (clRed, clBlue = 5);',
    '  TName = type string;',
    '  TEvent = procedure(Sender: TObject; A: Integer) of object;',
    '  TSet = set of TColour;',
    'var',
    '  A, B: Integer;',
    '  C: record X: Integer; end;',
    'resourcestring',
    '  Hello = ''a; b'';',
    'procedure DoIt(const AName: string; var B: Integer); overload; inline;',
    'function Answer: Integer; stdcall; external ''x'' name ''y'';',
    'implementation',
    'end.'], True));
end;

procedure TSymbolScanTests.ClassesGiveTheirMembers;
begin
  AssertEquals('1 unit a|4 class TA|6 field TA.FA|6 field TA.FB|' +
    '7 field TA.FOnX|8 method TA.Get|10 method TA.Create|' +
    '11 method TA.Make|12 property TA.Items|13 property TA.Name|' +
    '15 const TA.Limit|18 interface IA|20 method IA.Go|' +
    '22 routine Last|',
    Shown([
    'unit a;',
    'interface',
    'type',
    '  TA = class(TObject, IA)',
    '  strict private',
    '    FA, FB: Integer;',
    '    FOnX: procedure(A: Integer) of object;',
    '    function Get(AIndex: Integer): string; virtual; abstract;',
    '  public',
    '    constructor Create; override;',
    '    class function Make: TA; static;',
    '    property Items[AIndex: Integer]: string read Get; default;',
    '    property Name;',
    '    const',
    '      Limit = 5;',
    '  end;',
    '',
    '  IA = interface(IUnknown)',
    '    [''{00000000-0000-0000-0000-000000000000}'']',
    '    procedure Go;',
    '  end;',
    'procedure Last;',
    'implementation',
    'end.']));
end;

procedure TSymbolScanTests.PropertiesNameTheirReadFunctions;
var
  Found: TTyScannedProperty;
  Text: string;
begin
  Text := '';
  for Found in ScanSymbols('unit u; interface type TA = class ' +
    'property Plain: Integer read FPlain write SetPlain default 3; ' +
    'property Items[AIndex: Integer; const B: string]: specialize ' +
    'TList<Integer> read GetItem; default; ' +
    'property Deep: string read FPlace.Name; ' +
    'property Fifth: Integer index 5 read GetOne write SetOne; ' +
    'property Caption; property Only: Integer write FOnly; ' +
    'property Hidden: unit1.TB read GetHidden stored IsIt; end; ' +
    'TC = class(TA) property Last: Char read FLast; end; ' +
    'implementation end.').Properties do
  begin
    Text := Text + Found.Owner + '.' + Found.Name;
    if Found.IsIndexed then
      Text := Text + '[]';
    Text := Text + ':' + Found.TypeName + '=' + Found.Reader;
    if Found.Writer <> '' then
      Text := Text + '/' + Found.Writer;
    Text := Text + '|';
  end;
  AssertEquals('TA.Plain:Integer=FPlain/SetPlain|' +
    'TA.Items[]:specialize TList<Integer>=GetItem|' +
    'TA.Deep:string=FPlace.Name|TA.Fifth:Integer=GetOne(5)/SetOne(5)|' +
    'TA.Hidden:unit1.TB=GetHidden|' +
    'TC.Last:Char=FLast|', Text);
end;

procedure TSymbolScanTests.RecordsWithVariantsAndNestedOnes;
begin
  AssertEquals('1 unit a|4 record TR|5 field TR.X|5 field TR.Y|' +
    '6 field TR.Sub|7 field TR.Kind|8 field TR.A|9 field TR.B|' +
    '9 field TR.C|11 type TNext|',
    Shown([
    'unit a;',
    'interface',
    'type',
    '  TR = packed record',
    '    X, Y: Integer;',
    '    Sub: record Inner: Byte; end;',
    '    case Kind: Boolean of',
    '      False: (A: Integer);',
    '      True: (B: Byte; case Byte of 0, One: (C: Byte); 2: ());',
    '  end;',
    '  TNext = Integer;',
    'implementation',
    'end.']));
end;

procedure TSymbolScanTests.ForwardAndShortClasses;
begin
  AssertEquals('1 unit a|5 class TClassOf|6 class EA|7 class TA|' +
    '8 field TA.F|',
    Shown([
    'unit a;',
    'interface',
    'type',
    '  TA = class;',
    '  TClassOf = class of TA;',
    '  EA = class(Exception);',
    '  TA = class',
    '    F: Integer;',
    '  end;',
    'implementation',
    'end.']));
end;

procedure TSymbolScanTests.GenericsAndHelpers;
begin
  AssertEquals('1 unit a|4 class TList|5 field TList.FItems|' +
    '6 method TList.Add|8 class THelp|9 method THelp.Do_|' +
    '11 type TInts|12 class TSealed|13 field TSealed.F|',
    Shown([
    'unit a;',
    'interface',
    'type',
    '  generic TList<T: class; U> = class(TObject)',
    '    FItems: array of T;',
    '    procedure Add(const AItem: T);',
    '  end;',
    '  THelp = class helper for TObject',
    '    procedure Do_;',
    '  end;',
    '  TInts = specialize TList<Integer, Byte>;',
    '  TSealed = class sealed(TObject)',
    '    F: Integer;',
    '  end;',
    'implementation',
    'end.']));
end;

procedure TSymbolScanTests.BodiesAreSteppedOver;
begin
  AssertEquals('1 unit a|2 routine Early|5 class TLocal-|6 field TLocal.F-|' +
    '8 var G-|15 routine Outer-|34 routine Later-|35 routine Tail-|',
    Shown([
    'unit a; interface',
    'procedure Early;',
    'implementation',
    'type',
    '  TLocal = class',
    '    F: Integer;',
    '  end;',
    'var G: Integer;',
    'procedure TLocal.Go;',
    'var V: record A: Integer; end;',
    'begin',
    '  case V.A of 1: begin end; end;',
    '  Self.End;',
    'end;',
    'procedure Outer(A: Integer);',
    'type',
    '  TInner = record',
    '    X: Integer;',
    '  end;',
    'const C = 1;',
    '  function Nested: Integer;',
    '  begin',
    '    try',
    '      Result := 1;',
    '    finally',
    '    end;',
    '  end;',
    'begin',
    '  Nested;',
    'end;',
    'procedure Early;',
    'begin',
    'end;',
    'function Later: Integer; forward;',
    'procedure Tail; assembler;',
    'asm',
    '  nop',
    'end;',
    'initialization',
    '  X := 1;',
    'end.']).Replace('31 routine Early-|', ''));
end;

procedure TSymbolScanTests.TheInterfaceAloneStopsThere;
begin
  AssertEquals('1 unit a|2 routine P|', Shown([
    'unit a; interface',
    'procedure P;',
    'implementation',
    'procedure Q;',
    'begin',
    'end;',
    'end.'], True));
end;

procedure TSymbolScanTests.AProgramHasNoInterface;
begin
  AssertEquals('1 unit a|3 var X-|4 routine P-|', Shown([
    'program a;',
    'uses b;',
    'var X: Integer;',
    'procedure P;',
    'begin',
    'end;',
    'begin',
    '  P;',
    'end.']));
end;

function TSymbolScanTests.ReadPart(const AName: string; out APath: string;
  out AText: UnicodeString): Boolean;
begin
  APath := 'x/' + AName;
  case AName of
    'heads.inc': AText := '{$I consts.inc}'#10'procedure FromHeads;'#10;
    'consts.inc': AText := 'const'#10'  Deep = 1;'#10;
    'itself.inc': AText := '{$I itself.inc}'#10;
  else
    AText := '';
  end;
  Result := AText <> '';
end;

procedure TSymbolScanTests.IncludedDeclarationsNameTheirFile;
var
  Scanned: TTyScannedUnit;
  Symbol: TTyScannedSymbol;
  Text: string;
begin
  Scanned := ScanSymbols('unit a;'#10'interface'#10'{$I heads.inc}'#10 +
    '{$I missing.inc}{$I+}{$I %DATE%}(*$include ''itself.inc''*)'#10 +
    'procedure Own;'#10'implementation'#10'end.', False, @ReadPart);
  Text := '';
  for Symbol in Scanned.Symbols do
    if Symbol.Source = 0 then
      Text := Text + Format('a:%d %s|', [Symbol.Line, Symbol.Name])
    else
      Text := Text + Format('%s:%d %s|', [
        Scanned.Includes[Symbol.Source - 1], Symbol.Line, Symbol.Name]);
  AssertEquals('each has the file and line it stands on',
    'a:1 a|x/consts.inc:2 Deep|x/heads.inc:2 FromHeads|a:5 Own|', Text);
end;

procedure TSymbolScanTests.ConditionsTheFileDecidesAreFollowed;
begin
  AssertEquals('1 unit a|5 const Read|8 const Either|9 const Or_|' +
    '12 const Unless|18 const Perhaps1|18 const Perhaps2|', Shown([
    'unit a; interface',
    '{$define heads}{$undef bodies}',
    'const',
    '{$ifdef heads}',
    '  Read = 1;',
    '{$else} Left = 1; {$ifdef other} Left2 = 2; {$endif}{$endif}',
    '{$ifdef bodies} Skipped = 1;{$endif}',
    '{$ifdef windows} Either = 1; {$else}',
    '  Or_ = 1;',
    '{$endif}',
    '{$ifndef bodies}',
    '  Unless = 1;',
    '{$endif}',
    '{$ifndef heads}',
    '  Never = 1;',
    '{$endif}',
    '{$ifdef unknown}{$define maybe}{$endif}',
    '{$ifdef maybe}Perhaps1 = 1; {$else}Perhaps2 = 1; {$endif}',
    'implementation',
    'end.']));
end;

procedure TSymbolScanTests.ABodyInTheInterfaceIsSteppedOver;
begin
  AssertEquals('1 unit a|2 routine P|6 const After|', Shown([
    'unit a; interface',
    'procedure P;',
    'begin',
    '  case x of 1: begin end; end;',
    'end;',
    'const After = 1;',
    'implementation',
    'end.']));
end;

procedure TSymbolScanTests.UsedUnitsKeepTheirSpelling;
begin
  AssertEquals('both clauses', 'SysUtils,My.Unit,b,Last', string.Join(',',
    ScanSymbols('unit a; interface uses SysUtils, My.Unit, b in ''x/b.pas'';'
    + ' implementation uses Last; end.').UsedUnits));
end;

procedure TSymbolScanTests.BrokenTextEnds;
const
  Texts: array[0..9] of string = ('', 'unit', 'unit a', 'unit a; type T',
    'unit a; interface type T =', 'unit a; interface type T = class(',
    'unit a; interface type T = class procedure', 'unit a; interface const X',
    'unit a; implementation procedure', 'unit a; interface type T = (a, b');
var
  Text: string;
begin
  for Text in Texts do
    ScanSymbols(UTF8Decode(Text));
  AssertEquals('what is whole is found', '1 unit a|2 routine P|', Shown([
    'unit a; interface',
    'procedure P;',
    'type T = class']).Replace('3 class T|', ''));
end;

procedure TSymbolScanTests.EveryUnitOfOursNamesItself;
var
  Files, Routines: Integer;
  Folder: string;
  Info: TSearchRec;
  Scanned: TTyScannedUnit;
  Symbol: TTyScannedSymbol;
begin
  Files := 0;
  Routines := 0;
  for Folder in TStringArray.Create('src/core/', 'src/ui/', 'src/app/') do
  begin
    if FindFirst(IncludeTrailingPathDelimiter(RepositoryRoot) + Folder +
      '*.pas', faAnyFile, Info) = 0 then
      repeat
        Scanned := ScanSymbols(UTF8Decode(ReadTestFile(
          IncludeTrailingPathDelimiter(RepositoryRoot) + Folder +
          Info.Name)));
        AssertEquals('the unit', ChangeFileExt(Info.Name, ''),
          Scanned.UnitName);
        for Symbol in Scanned.Symbols do
        begin
          AssertTrue(Info.Name + ': ' + Symbol.Name + ' is a name',
            IsValidIdent(Symbol.Name, True));
          if Symbol.Kind = sykRoutine then
            Inc(Routines);
        end;
        Inc(Files);
      until FindNext(Info) <> 0;
    FindClose(Info);
  end;
  AssertTrue('the units were read', Files > 100);
  AssertTrue('they have routines', Routines > 300);
end;

procedure TSymbolScanTests.ItIsFast;
var
  Scanned: TTyScannedUnit;
  Since: QWord;
  Text: UnicodeString;
begin
  Text := UTF8Decode(ReadTestFile(IncludeTrailingPathDelimiter(
    RepositoryRoot) + 'ide/tyfpcode.mainform.pas'));
  Since := GetTickCount64;
  Scanned := ScanSymbols(Text);
  Since := GetTickCount64 - Since;
  AssertTrue('the main form has many symbols',
    Length(Scanned.Symbols) > 1000);
  AssertTrue(Format('it takes %d ms', [Since]), Since < 400);
end;

initialization
  RegisterTest(TSymbolScanTests);
end.
