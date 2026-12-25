unit tyfpcode.app.completion;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.match, tyfpcode.lang.protocol;

type
  TTyChoiceSource = (tcsWorker, tcsKeyword, tcsSnippet, tcsWord, tcsNear);
  TTyNearness = (nnLocal, nnMember, nnUnit, nnLanguage, nnFar);

  TTyChoice = record
    Text: string;
    Kind: string;
    Declaration: string;
    Origin: string;
    Source: TTyChoiceSource;
    Level: Integer;
    Fit: Integer;
    Nearness: TTyNearness;
    Overloads: Integer;
    TakesParameters: Boolean;
  end;

  TTyChoices = array of TTyChoice;

  TTyInsertion = record
    Text: string;
    CaretBack: Integer;
    OpensParameters: Boolean;
    IsSnippet: Boolean;
  end;

  TTyCompletionModel = class
  private
    FAnswer: TTyChoices;
    FLocal: TTyChoices;
    FMembersOnly: Boolean;
    FNear: TTyChoices;
    FNearNames: TStringList;
    FRecent: TStringList;
    FShown: TTyChoices;
    FTruncated: Boolean;
    function NearnessOf(const AChoice: TTyChoice): TTyNearness;
    function RecentPlace(const AText: string): Integer;
    procedure AddLocal(const AText, ADeclaration: string;
      ASource: TTyChoiceSource);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Open(AMembersOnly: Boolean);
    procedure OfferNear(const AText, ADeclaration, AKind: string;
      ANearness: TTyNearness; ATakesParameters: Boolean = False);
    procedure OfferKeywords;
    procedure OfferSnippet(const ATrigger, ADescription: string);
    procedure OfferWord(const AWord: string);
    procedure TakeAnswer(const AItems: TTyLangItems; ATruncated: Boolean);
    function Narrow(const ATyped: string): Integer;
    procedure NoteChosen(const AText: string);
    property MembersOnly: Boolean read FMembersOnly;
    property Shown: TTyChoices read FShown;
    property Truncated: Boolean read FTruncated;
  end;

const
  FurthestChoices = 1000;
  RememberedChoices = 50;

resourcestring
  KindKeyword = 'Keyword';
  KindSnippet = 'Snippet';
  KindWord = 'Word';

function InsertionOf(const AChoice: TTyChoice; const ABefore,
  AAfter: string; ABrackets: Boolean): TTyInsertion;
function OpensByItself(const ABefore: string; ALetters: Integer): Boolean;
function IsMemberAccess(const ABefore: string): Boolean;
function InUsesClause(const ABefore: string): Boolean;
function TypedWord(const ABefore: string): string;

implementation

const
  Letters = ['A'..'Z', 'a'..'z', '_'];
  WordParts = Letters + ['0'..'9'];
  UnknownFit = 1;

  Keywords: array[0..84] of string = (
    'absolute', 'abstract', 'and', 'array', 'as', 'asm', 'begin', 'case',
    'class', 'const', 'constructor', 'default', 'destructor', 'dispinterface',
    'div', 'do', 'downto', 'dynamic', 'else', 'end', 'except', 'exports',
    'external', 'false', 'file', 'finalization', 'finally', 'for', 'forward',
    'function', 'generic', 'goto', 'if', 'implementation', 'in', 'inherited',
    'initialization', 'inline', 'interface', 'is', 'label', 'library', 'mod',
    'nil', 'not', 'object', 'of', 'on', 'operator', 'or', 'out', 'overload',
    'override', 'packed', 'private', 'procedure', 'program', 'property',
    'protected', 'public', 'published', 'raise', 'record', 'reintroduce',
    'repeat', 'resourcestring', 'set', 'shl', 'shr', 'specialize', 'string',
    'then', 'threadvar', 'to', 'true', 'try', 'type', 'unit', 'until', 'uses',
    'var', 'virtual', 'while', 'with', 'xor');
  Declaring: array[0..12] of string = ('procedure', 'function',
    'constructor', 'destructor', 'operator', 'program', 'unit', 'library',
    'label', 'var', 'threadvar', 'type', 'resourcestring');
  Headings: array[0..6] of string = ('procedure', 'function', 'constructor',
    'destructor', 'property', 'uses', 'operator');

function OneOf(const AText: string; const AList: array of string): Boolean;
var
  Item: string;
begin
  for Item in AList do
    if SameText(Item, AText) then
      Exit(True);
  Result := False;
end;

function TypedWord(const ABefore: string): string;
var
  Start: Integer;
begin
  Start := Length(ABefore);
  while (Start > 0) and (ABefore[Start] in WordParts) do
    Dec(Start);
  Result := Copy(ABefore, Start + 1, Length(ABefore));
end;

function WithoutWord(const ABefore: string): string;
begin
  Result := Copy(ABefore, 1, Length(ABefore) - Length(TypedWord(ABefore)));
end;

function FirstWord(const ALine: string): string;
var
  Start, Stop: Integer;
begin
  Start := 1;
  while (Start <= Length(ALine)) and not (ALine[Start] in WordParts) do
    Inc(Start);
  Stop := Start;
  while (Stop <= Length(ALine)) and (ALine[Stop] in WordParts) do
    Inc(Stop);
  Result := Copy(ALine, Start, Stop - Start);
  if SameText(Result, 'class') then
    Result := FirstWord(Copy(ALine, Stop, Length(ALine)));
end;

function IsMemberAccess(const ABefore: string): Boolean;
var
  Head: string;
begin
  Head := TrimRight(WithoutWord(ABefore));
  Result := (Length(Head) > 1) and (Head[Length(Head)] = '.') and
    (Head[Length(Head) - 1] in WordParts + [')', ']', '^', ' ']);
end;

function InUsesClause(const ABefore: string): Boolean;
var
  Index, Start: Integer;

  procedure SkipTo(const AEnd: string);
  begin
    while (Index <= Length(ABefore)) and
      (Copy(ABefore, Index, Length(AEnd)) <> AEnd) do
      Inc(Index);
    Inc(Index, Length(AEnd) - 1);
  end;

begin
  Result := False;
  Index := 1;
  while Index <= Length(ABefore) do
  begin
    case ABefore[Index] of
      '{': SkipTo('}');
      '/':
        if Copy(ABefore, Index, 2) = '//' then
          SkipTo(#10);
      '(':
        if Copy(ABefore, Index, 2) = '(*' then
          SkipTo('*)');
      ';': Result := False;
    else
      if ABefore[Index] in WordParts then
      begin
        Start := Index;
        while (Index < Length(ABefore)) and
          (ABefore[Index + 1] in WordParts) do
          Inc(Index);
        if (Index < Length(ABefore)) and
          SameText(Copy(ABefore, Start, Index - Start + 1), 'uses') then
          Result := True;
      end;
    end;
    Inc(Index);
  end;
end;

function OpensByItself(const ABefore: string; ALetters: Integer): Boolean;
var
  Head, Previous, Typed: string;
begin
  Typed := TypedWord(ABefore);
  Head := WithoutWord(ABefore);
  if Typed = '' then
  begin
    Previous := TypedWord(Copy(Head, 1, Length(Head) - 1));
    Result := (Length(Head) > 1) and (Head[Length(Head)] = '.') and
      (Head[Length(Head) - 1] in WordParts + [')', ']', '^']) and
      not ((Previous <> '') and (Previous[1] in ['0'..'9']));
    Exit;
  end;
  Result := (Length(Typed) >= ALetters) and (Typed[1] in Letters) and
    not ((Head <> '') and (Head[Length(Head)] in ['#', '$', '%']));
  if not Result then
    Exit;
  Previous := TypedWord(TrimRight(Head));
  Result := (Previous = '') or (TrimRight(Head) = Head) or
    not OneOf(Previous, Declaring);
end;

function InsertionOf(const AChoice: TTyChoice; const ABefore,
  AAfter: string; ABrackets: Boolean): TTyInsertion;
var
  Head: string;
begin
  Result := Default(TTyInsertion);
  Result.Text := AChoice.Text;
  Result.IsSnippet := AChoice.Source = tcsSnippet;
  if not AChoice.TakesParameters or not ABrackets then
    Exit;
  Head := TrimRight(WithoutWord(ABefore));
  if (Copy(TrimLeft(AAfter), 1, 1) = '(') or
    ((Head <> '') and (Head[Length(Head)] = '@')) or
    OneOf(FirstWord(ABefore), Headings) then
    Exit;
  Result.Text := AChoice.Text + '()';
  Result.CaretBack := 1;
  Result.OpensParameters := True;
end;

constructor TTyCompletionModel.Create;
begin
  inherited Create;
  FRecent := TStringList.Create;
  FNearNames := TStringList.Create;
  FNearNames.UseLocale := False;
  FNearNames.Sorted := True;
end;

destructor TTyCompletionModel.Destroy;
begin
  FNearNames.Free;
  FRecent.Free;
  inherited Destroy;
end;

procedure TTyCompletionModel.Open(AMembersOnly: Boolean);
begin
  FMembersOnly := AMembersOnly;
  FAnswer := nil;
  FLocal := nil;
  FNear := nil;
  FNearNames.Clear;
  FShown := nil;
  FTruncated := False;
end;

procedure TTyCompletionModel.OfferNear(const AText, ADeclaration,
  AKind: string; ANearness: TTyNearness; ATakesParameters: Boolean);
var
  Choice: TTyChoice;
begin
  if FNearNames.IndexOf(LowerCase(AText)) >= 0 then
    Exit;
  Choice := Default(TTyChoice);
  Choice.Text := AText;
  Choice.Declaration := ADeclaration;
  Choice.Kind := AKind;
  Choice.Source := tcsNear;
  Choice.Fit := UnknownFit;
  Choice.Nearness := ANearness;
  Choice.TakesParameters := ATakesParameters;
  FNearNames.AddObject(LowerCase(AText), TObject(PtrInt(Ord(ANearness))));
  SetLength(FNear, Length(FNear) + 1);
  FNear[High(FNear)] := Choice;
end;

function TTyCompletionModel.NearnessOf(const AChoice: TTyChoice): TTyNearness;
var
  Place: Integer;
begin
  case AChoice.Source of
    tcsKeyword, tcsSnippet: Result := nnLanguage;
  else
    Result := nnFar;
    if FNearNames.Find(LowerCase(AChoice.Text), Place) then
      Result := TTyNearness(PtrInt(FNearNames.Objects[Place]));
  end;
end;

procedure TTyCompletionModel.AddLocal(const AText, ADeclaration: string;
  ASource: TTyChoiceSource);
var
  Choice: TTyChoice;
begin
  Choice := Default(TTyChoice);
  Choice.Text := AText;
  Choice.Declaration := ADeclaration;
  Choice.Source := ASource;
  Choice.Fit := UnknownFit;
  case ASource of
    tcsKeyword: Choice.Kind := KindKeyword;
    tcsSnippet: Choice.Kind := KindSnippet;
  else
    Choice.Kind := KindWord;
  end;
  FLocal := Concat(FLocal, [Choice]);
end;

procedure TTyCompletionModel.OfferKeywords;
var
  Word: string;
begin
  if FMembersOnly then
    Exit;
  for Word in Keywords do
    AddLocal(Word, '', tcsKeyword);
end;

procedure TTyCompletionModel.OfferSnippet(const ATrigger,
  ADescription: string);
begin
  if not FMembersOnly then
    AddLocal(ATrigger, ADescription, tcsSnippet);
end;

procedure TTyCompletionModel.OfferWord(const AWord: string);
begin
  AddLocal(AWord, '', tcsWord);
end;

procedure TTyCompletionModel.TakeAnswer(const AItems: TTyLangItems;
  ATruncated: Boolean);
var
  Choice: TTyChoice;
  Index: Integer;
  Item: TTyLangItem;
  Known: TStringList;
begin
  FTruncated := ATruncated;
  FAnswer := nil;
  SetLength(FAnswer, Length(AItems));
  Index := 0;
  Known := TStringList.Create;
  try
    Known.Sorted := True;
    Known.CaseSensitive := False;
    for Item in AItems do
    begin
      if Known.IndexOf(Item.Text) >= 0 then
      begin
        with FAnswer[PtrInt(Known.Objects[Known.IndexOf(Item.Text)])] do
        begin
          Inc(Overloads);
          TakesParameters := TakesParameters or Item.TakesParameters;
        end;
        Continue;
      end;
      Choice := Default(TTyChoice);
      Choice.Text := Item.Text;
      Choice.Kind := Item.Detail;
      Choice.Declaration := Item.Declaration;
      Choice.Origin := Item.Origin;
      Choice.Source := tcsWorker;
      Choice.Level := Item.Depth;
      Choice.Fit := Item.Fit;
      Choice.TakesParameters := Item.TakesParameters;
      FAnswer[Index] := Choice;
      Known.AddObject(Item.Text, TObject(PtrInt(Index)));
      Inc(Index);
    end;
  finally
    Known.Free;
  end;
  SetLength(FAnswer, Index);
end;

function TTyCompletionModel.RecentPlace(const AText: string): Integer;
begin
  Result := FRecent.IndexOf(AText);
  if Result < 0 then
    Result := RememberedChoices;
end;

type
  TTyRanked = record
    Choice: TTyChoice;
    Match: TTyMatchKind;
    Whole: Boolean;
    Recent: Integer;
  end;

  TTyRankedChoices = array of TTyRanked;

function ComesBefore(const AFirst, ASecond: TTyRanked): Boolean;
begin
  if AFirst.Match <> ASecond.Match then
    Exit(AFirst.Match > ASecond.Match);
  if AFirst.Whole <> ASecond.Whole then
    Exit(AFirst.Whole);
  if AFirst.Choice.Nearness <> ASecond.Choice.Nearness then
    Exit(AFirst.Choice.Nearness < ASecond.Choice.Nearness);
  if AFirst.Choice.Fit <> ASecond.Choice.Fit then
    Exit(AFirst.Choice.Fit > ASecond.Choice.Fit);
  if AFirst.Recent <> ASecond.Recent then
    Exit(AFirst.Recent < ASecond.Recent);
  if AFirst.Choice.Source <> ASecond.Choice.Source then
    Exit(AFirst.Choice.Source < ASecond.Choice.Source);
  if AFirst.Choice.Level <> ASecond.Choice.Level then
    Exit(AFirst.Choice.Level < ASecond.Choice.Level);
  Result := CompareText(AFirst.Choice.Text, ASecond.Choice.Text) < 0;
end;

procedure SortRanked(var ARanked: TTyRankedChoices; ACount: Integer);
var
  Buffer: TTyRankedChoices;

  procedure Sort(AFrom, ATo: Integer);
  var
    First, Middle, Place, Second: Integer;
  begin
    if ATo - AFrom < 1 then
      Exit;
    Middle := (AFrom + ATo) div 2;
    Sort(AFrom, Middle);
    Sort(Middle + 1, ATo);
    First := AFrom;
    Second := Middle + 1;
    for Place := AFrom to ATo do
      if (First <= Middle) and ((Second > ATo) or
        not ComesBefore(ARanked[Second], ARanked[First])) then
      begin
        Buffer[Place] := ARanked[First];
        Inc(First);
      end
      else
      begin
        Buffer[Place] := ARanked[Second];
        Inc(Second);
      end;
    for Place := AFrom to ATo do
      ARanked[Place] := Buffer[Place];
  end;

begin
  Buffer := nil;
  SetLength(Buffer, ACount);
  Sort(0, ACount - 1);
end;

function TTyCompletionModel.Narrow(const ATyped: string): Integer;
var
  Count, Index: Integer;
  Ranked: TTyRankedChoices;
  Taken: TStringList;

  procedure Take(const AChoices: TTyChoices; AFresh: Boolean);
  var
    Choice: TTyChoice;
    Match: TTyMatchKind;
  begin
    for Choice in AChoices do
    begin
      Match := MatchOf(Choice.Text, ATyped);
      if (Match = tmkNone) or ((ATyped = '') and
        not (Choice.Source in [tcsWorker, tcsNear])) then
        Continue;
      if not AFresh and (Taken.IndexOf(Choice.Text) >= 0) and
        (Choice.Source <> tcsSnippet) then
        Continue;
      Taken.Add(Choice.Text);
      Ranked[Count].Choice := Choice;
      Ranked[Count].Choice.Nearness := NearnessOf(Choice);
      Ranked[Count].Match := Match;
      Ranked[Count].Whole := SameText(Choice.Text, ATyped);
      Ranked[Count].Recent := RecentPlace(Choice.Text);
      Inc(Count);
    end;
  end;

begin
  Ranked := nil;
  SetLength(Ranked, Length(FAnswer) + Length(FNear) + Length(FLocal));
  Count := 0;
  Taken := TStringList.Create;
  try
    Taken.Sorted := True;
    Taken.Duplicates := dupIgnore;
    Taken.CaseSensitive := False;
    Take(FAnswer, True);
    Take(FNear, False);
    Take(FLocal, False);
  finally
    Taken.Free;
  end;
  SortRanked(Ranked, Count);
  Result := Count;
  if Result > FurthestChoices then
    Result := FurthestChoices;
  FShown := nil;
  SetLength(FShown, Result);
  for Index := 0 to Result - 1 do
    FShown[Index] := Ranked[Index].Choice;
end;

procedure TTyCompletionModel.NoteChosen(const AText: string);
var
  Place: Integer;
begin
  Place := FRecent.IndexOf(AText);
  if Place >= 0 then
    FRecent.Delete(Place);
  FRecent.Insert(0, AText);
  while FRecent.Count > RememberedChoices do
    FRecent.Delete(FRecent.Count - 1);
end;

end.
