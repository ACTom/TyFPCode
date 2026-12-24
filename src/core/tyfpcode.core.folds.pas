unit tyfpcode.core.folds;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.lexer;

type
  TTyFoldKind = (fokBlock, fokSection, fokRoutine, fokRegion, fokComment);

  TTyFold = record
    First: Integer;
    Last: Integer;
    Column: Integer;
    Kind: TTyFoldKind;
  end;

  TTyFolds = array of TTyFold;

  TTyFoldsWanted = function: Boolean of object;

function FindFolds(ALexer: TTyLineLexer; const AText: UnicodeString;
  AStillWanted: TTyFoldsWanted = nil): TTyFolds;

implementation

type
  TTyFoldScan = class
  private
    FComment: Integer;
    FCommentState: Integer;
    FCount: Integer;
    FEarlierLine: Integer;
    FFolds: TTyFolds;
    FLastComment: Integer;
    FLine: Integer;
    FText: UnicodeString;
    FTokenLine: Integer;
    procedure EndComment;
    procedure NoteComment(const ATokens: TTyTokens; AStateIn: Integer);
    function Sorted: TTyFolds;
  protected
    procedure Add(AFirst, ALast, AColumn: Integer; AKind: TTyFoldKind);
    procedure Take(const AToken: TTyToken; const AWord: string); virtual;
    procedure Finish; virtual;
    property EarlierLine: Integer read FEarlierLine;
    property Line: Integer read FLine;
  public
    function Run(ALexer: TTyLineLexer; const AText: UnicodeString;
      AStillWanted: TTyFoldsWanted): TTyFolds;
  end;

  TTyOpenFold = record
    Mark: Char;
    Name: string;
    Line: Integer;
    Column: Integer;
  end;

  TTyBracketFoldScan = class(TTyFoldScan)
  private
    FOpen: array of TTyOpenFold;
    FDepth: Integer;
  protected
    procedure Push(AMark: Char; const AName: string; AColumn: Integer);
    function PopMark(AMark: Char): Boolean;
    procedure Take(const AToken: TTyToken; const AWord: string); override;
  end;

  TTyFormFoldScan = class(TTyBracketFoldScan)
  protected
    procedure Take(const AToken: TTyToken; const AWord: string); override;
  end;

  TTyElementFoldScan = class(TTyBracketFoldScan)
  private
    FClosing: Boolean;
    FEmpty: Boolean;
    FNaming: Boolean;
    FTag: string;
    FTagColumn: Integer;
    FTagLine: Integer;
    FWithoutEnds: Boolean;
    procedure CloseElement(const AName: string);
    procedure OpenElement;
    procedure TakeMark(AMark: Char; AColumn: Integer);
  protected
    procedure Take(const AToken: TTyToken; const AWord: string); override;
  public
    constructor Create(AWithoutEnds: Boolean);
  end;

  TTyPascalPart = (ppSection, ppDeclarations, ppType, ppRoutine, ppBlock,
    ppRepeat);

  TTyPascalEntry = record
    Part: TTyPascalPart;
    Line: Integer;
    Column: Integer;
    Fresh: Boolean;
    HasBody: Boolean;
    IsBody: Boolean;
    IsUses: Boolean;
  end;

  TTyPascalEntries = array of TTyPascalEntry;

  TTyConditional = record
    Line: Integer;
    Column: Integer;
    Entries: TTyPascalEntries;
  end;

  TTyPascalFoldScan = class(TTyFoldScan)
  private
    FBefore: string;
    FConditionals: array of TTyConditional;
    FEntries: TTyPascalEntries;
    FInInterface: Boolean;
    FParens: Integer;
    FPrevious: string;
    FPreviousColumn: Integer;
    FRegions: array of TTyOpenFold;
    function Top: Integer;
    function TopIs(APart: TTyPascalPart): Boolean;
    procedure Push(APart: TTyPascalPart; AColumn: Integer;
      AFresh: Boolean = False);
    procedure Drop;
    procedure CloseDeclarations;
    procedure CloseSections;
    procedure OpenBlock(APart: TTyPascalPart; AColumn: Integer);
    procedure OpenDeclarations(const AWord: string; AColumn: Integer);
    procedure OpenRoutine(AColumn: Integer);
    procedure OpenType(const AWord: string; AColumn: Integer);
    procedure Recover;
    procedure CloseEnd;
    procedure CloseUntil;
    procedure TakeDirective(const AText: string; AColumn: Integer);
    procedure TakeName(const AWord: string);
    procedure TakeSymbol(const AWord: string);
    procedure TakeWord(const AWord: string; AColumn: Integer);
  protected
    procedure Take(const AToken: TTyToken; const AWord: string); override;
    procedure Finish; override;
  end;

const
  ElementsWithoutEnd = ' area base br col embed hr img input link meta ' +
    'param source track wbr ';

function IsOneOf(const AWord, AWords: string): Boolean;
begin
  Result := Pos(' ' + AWord + ' ', AWords) > 0;
end;

procedure TTyFoldScan.Add(AFirst, ALast, AColumn: Integer;
  AKind: TTyFoldKind);
begin
  if ALast <= AFirst then
    Exit;
  if FCount = Length(FFolds) then
    SetLength(FFolds, FCount * 2 + 64);
  FFolds[FCount].First := AFirst;
  FFolds[FCount].Last := ALast;
  FFolds[FCount].Column := AColumn;
  FFolds[FCount].Kind := AKind;
  Inc(FCount);
end;

procedure TTyFoldScan.EndComment;
begin
  if FComment > 0 then
    Add(FComment, FLastComment, 1, fokComment);
  FComment := 0;
end;

procedure TTyFoldScan.NoteComment(const ATokens: TTyTokens;
  AStateIn: Integer);
var
  HasComment: Boolean;
  Token: TTyToken;
begin
  HasComment := False;
  for Token in ATokens do
    if Token.Kind = tkComment then
      HasComment := True
    else if Token.Kind <> tkText then
    begin
      if HasComment and (FComment > 0) and (AStateIn <> FCommentState) then
        FLastComment := FLine;
      EndComment;
      Exit;
    end;
  if HasComment then
  begin
    if FComment = 0 then
    begin
      FComment := FLine;
      FCommentState := AStateIn;
    end;
    FLastComment := FLine;
  end
  else if AStateIn = FCommentState then
    EndComment;
end;

function TTyFoldScan.Sorted: TTyFolds;

  function Before(const ALeft, ARight: TTyFold): Boolean;
  begin
    if ALeft.First <> ARight.First then
      Result := ALeft.First < ARight.First
    else
      Result := ALeft.Last > ARight.Last;
  end;

  procedure Order(ALow, AHigh: Integer);
  var
    Down, Up: Integer;
    Kept, Middle: TTyFold;
  begin
    while ALow < AHigh do
    begin
      Up := ALow;
      Down := AHigh;
      Middle := FFolds[(ALow + AHigh) div 2];
      repeat
        while Before(FFolds[Up], Middle) do
          Inc(Up);
        while Before(Middle, FFolds[Down]) do
          Dec(Down);
        if Up <= Down then
        begin
          Kept := FFolds[Up];
          FFolds[Up] := FFolds[Down];
          FFolds[Down] := Kept;
          Inc(Up);
          Dec(Down);
        end;
      until Up > Down;
      Order(ALow, Down);
      ALow := Up;
    end;
  end;

var
  Index, Kept: Integer;
begin
  Order(0, FCount - 1);
  Result := nil;
  SetLength(Result, FCount);
  Kept := 0;
  for Index := 0 to FCount - 1 do
  begin
    if (Kept > 0) and (Result[Kept - 1].First = FFolds[Index].First) then
      Continue;
    Result[Kept] := FFolds[Index];
    Inc(Kept);
  end;
  SetLength(Result, Kept);
end;

procedure TTyFoldScan.Take(const AToken: TTyToken; const AWord: string);
begin
end;

procedure TTyFoldScan.Finish;
begin
end;

function TTyFoldScan.Run(ALexer: TTyLineLexer; const AText: UnicodeString;
  AStillWanted: TTyFoldsWanted): TTyFolds;
var
  Finish_, Start, State, StateIn, Stop: Integer;
  Part: UnicodeString;
  Token: TTyToken;
  Tokens: TTyTokens;
begin
  FText := AText;
  FLine := 0;
  State := 0;
  Start := 1;
  Finish_ := Length(AText);
  while Start <= Finish_ do
  begin
    Stop := Start;
    while (Stop <= Finish_) and (AText[Stop] <> #10) and
      (AText[Stop] <> #13) do
      Inc(Stop);
    Inc(FLine);
    if (FLine and 1023 = 0) and Assigned(AStillWanted) and
      not AStillWanted() then
      Exit(nil);
    Part := Copy(AText, Start, Stop - Start);
    StateIn := State;
    Tokens := ALexer.Tokenize(Part, StateIn, State);
    NoteComment(Tokens, StateIn);
    for Token in Tokens do
    begin
      if Token.Kind in [tkText, tkComment] then
        Continue;
      if (Token.Kind <> tkDirective) and (FTokenLine < FLine) then
      begin
        FEarlierLine := FTokenLine;
        FTokenLine := FLine;
      end;
      if Token.Kind = tkString then
        Take(Token, '''')
      else
        Take(Token, LowerCase(UTF8Encode(Copy(Part, Token.Start,
          Token.Length))));
    end;
    if (Stop < Finish_) and (AText[Stop] = #13) and
      (AText[Stop + 1] = #10) then
      Inc(Stop);
    Start := Stop + 1;
  end;
  Inc(FLine);
  FEarlierLine := FTokenLine;
  EndComment;
  Finish;
  Result := Sorted;
end;

procedure TTyBracketFoldScan.Push(AMark: Char; const AName: string;
  AColumn: Integer);
begin
  if FDepth = Length(FOpen) then
    SetLength(FOpen, FDepth * 2 + 16);
  FOpen[FDepth].Mark := AMark;
  FOpen[FDepth].Name := AName;
  FOpen[FDepth].Line := Line;
  FOpen[FDepth].Column := AColumn;
  Inc(FDepth);
end;

function TTyBracketFoldScan.PopMark(AMark: Char): Boolean;
var
  At: Integer;
begin
  At := FDepth - 1;
  while (At >= 0) and (FOpen[At].Mark <> AMark) do
    Dec(At);
  Result := At >= 0;
  if not Result then
    Exit;
  Add(FOpen[At].Line, Line, FOpen[At].Column, fokBlock);
  FDepth := At;
end;

procedure TTyBracketFoldScan.Take(const AToken: TTyToken;
  const AWord: string);
var
  Index: Integer;
begin
  if AToken.Kind <> tkSymbol then
    Exit;
  for Index := 1 to Length(AWord) do
    case AWord[Index] of
      '{', '[', '(': Push(AWord[Index], '', AToken.Start);
      '}': PopMark('{');
      ']': PopMark('[');
      ')': PopMark('(');
    end;
end;

procedure TTyFormFoldScan.Take(const AToken: TTyToken; const AWord: string);
var
  Index: Integer;
begin
  if (AToken.Kind in [tkKeyword, tkIdentifier]) and
    IsOneOf(AWord, ' object inherited inline item ') then
    Push('o', AWord, AToken.Start)
  else if (AToken.Kind = tkKeyword) and (AWord = 'end') then
    PopMark('o')
  else if AToken.Kind = tkSymbol then
    for Index := 1 to Length(AWord) do
      case AWord[Index] of
        '<', '(', '{': Push(AWord[Index], '', AToken.Start);
        '>': PopMark('<');
        ')': PopMark('(');
        '}': PopMark('{');
      end;
end;

constructor TTyElementFoldScan.Create(AWithoutEnds: Boolean);
begin
  inherited Create;
  FWithoutEnds := AWithoutEnds;
end;

procedure TTyElementFoldScan.OpenElement;
begin
  if FWithoutEnds and IsOneOf(FTag, ElementsWithoutEnd) then
    Exit;
  Push('e', FTag, FTagColumn);
  FOpen[FDepth - 1].Line := FTagLine;
end;

procedure TTyElementFoldScan.CloseElement(const AName: string);
var
  At: Integer;
begin
  At := FDepth - 1;
  while (At >= 0) and (FOpen[At].Name <> AName) do
    Dec(At);
  if At < 0 then
    Exit;
  Add(FOpen[At].Line, Line, FOpen[At].Column, fokBlock);
  FDepth := At;
end;

procedure TTyElementFoldScan.TakeMark(AMark: Char; AColumn: Integer);
begin
  case AMark of
    '<':
      begin
        FTag := '';
        FClosing := False;
        FEmpty := False;
        FNaming := True;
        FTagLine := Line;
        FTagColumn := AColumn;
      end;
    '/':
      if FNaming and (FTag = '') then
        FClosing := True
      else
        FEmpty := True;
    '>':
      begin
        if FTag <> '' then
          if FClosing then
            CloseElement(FTag)
          else if not FEmpty then
            OpenElement;
        FTag := '';
        FNaming := False;
      end;
  else
    if FNaming then
      FTag := FTag + AMark;
  end;
end;

procedure TTyElementFoldScan.Take(const AToken: TTyToken;
  const AWord: string);
var
  Index: Integer;
begin
  if AToken.Kind in [tkTag, tkSymbol] then
    for Index := 1 to Length(AWord) do
      TakeMark(AWord[Index], AToken.Start + Index - 1);
  if FTag <> '' then
    FNaming := False;
end;

function TTyPascalFoldScan.Top: Integer;
begin
  Result := High(FEntries);
end;

function TTyPascalFoldScan.TopIs(APart: TTyPascalPart): Boolean;
begin
  Result := (Top >= 0) and (FEntries[Top].Part = APart);
end;

procedure TTyPascalFoldScan.Push(APart: TTyPascalPart; AColumn: Integer;
  AFresh: Boolean);
begin
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[Top] := Default(TTyPascalEntry);
  FEntries[Top].Part := APart;
  FEntries[Top].Line := Line;
  FEntries[Top].Column := AColumn;
  FEntries[Top].Fresh := AFresh;
end;

procedure TTyPascalFoldScan.Drop;
begin
  SetLength(FEntries, Top);
end;

procedure TTyPascalFoldScan.CloseDeclarations;
begin
  while TopIs(ppDeclarations) do
  begin
    Add(FEntries[Top].Line, EarlierLine, FEntries[Top].Column, fokSection);
    Drop;
  end;
end;

procedure TTyPascalFoldScan.CloseSections;
begin
  while Top >= 0 do
  begin
    if FEntries[Top].Part in [ppSection, ppDeclarations] then
      Add(FEntries[Top].Line, EarlierLine, FEntries[Top].Column, fokSection);
    Drop;
  end;
end;

procedure TTyPascalFoldScan.OpenBlock(APart: TTyPascalPart;
  AColumn: Integer);
var
  Body: Boolean;
begin
  CloseDeclarations;
  Body := TopIs(ppRoutine) and not FEntries[Top].HasBody;
  if Body then
    FEntries[Top].HasBody := True;
  Push(APart, AColumn);
  FEntries[Top].IsBody := Body;
end;

procedure TTyPascalFoldScan.OpenDeclarations(const AWord: string;
  AColumn: Integer);
begin
  if (FParens > 0) or TopIs(ppType) or TopIs(ppBlock) or TopIs(ppRepeat) or
    IsOneOf(FPrevious, ' class = : ') then
    Exit;
  CloseDeclarations;
  Push(ppDeclarations, AColumn);
  FEntries[Top].IsUses := AWord = 'uses';
end;

procedure TTyPascalFoldScan.Recover;
var
  At: Integer;
begin
  At := Top;
  while (At >= 0) and (FEntries[At].Part <> ppSection) do
    Dec(At);
  SetLength(FEntries, At + 1);
end;

procedure TTyPascalFoldScan.OpenRoutine(AColumn: Integer);
begin
  if FPrevious = 'class' then
    AColumn := FPreviousColumn;
  if (AColumn = 1) and (TopIs(ppBlock) or TopIs(ppRepeat)) then
    Recover;
  if (FParens > 0) or TopIs(ppType) or TopIs(ppBlock) or TopIs(ppRepeat) or
    IsOneOf(FPrevious, ' = : to , ( ') then
    Exit;
  CloseDeclarations;
  if not FInInterface then
    Push(ppRoutine, AColumn);
end;

procedure TTyPascalFoldScan.OpenType(const AWord: string; AColumn: Integer);
var
  Named: Boolean;
begin
  Named := (FPrevious = '=') or ((FPrevious = 'packed') and
    (FBefore = '='));
  if AWord = 'record' then
    Push(ppType, AColumn)
  else if Named then
    Push(ppType, AColumn, AWord <> 'object')
  else if AWord = 'interface' then
  begin
    CloseSections;
    FInInterface := True;
    Push(ppSection, AColumn);
  end;
end;

procedure TTyPascalFoldScan.CloseEnd;
var
  At: Integer;
  Body: Boolean;
begin
  At := Top;
  while (At >= 0) and not (FEntries[At].Part in [ppBlock, ppType]) do
  begin
    if (FEntries[At].Part = ppSection) or ((FEntries[At].Part = ppRoutine) and
      not FEntries[At].HasBody) then
      Exit;
    Dec(At);
  end;
  if At < 0 then
    Exit;
  Add(FEntries[At].Line, Line, FEntries[At].Column, fokBlock);
  Body := FEntries[At].IsBody;
  SetLength(FEntries, At);
  if Body and TopIs(ppRoutine) then
  begin
    Add(FEntries[Top].Line, Line, FEntries[Top].Column, fokRoutine);
    Drop;
  end;
end;

procedure TTyPascalFoldScan.CloseUntil;
begin
  if not TopIs(ppRepeat) then
    Exit;
  Add(FEntries[Top].Line, Line, FEntries[Top].Column, fokBlock);
  Drop;
end;

procedure TTyPascalFoldScan.TakeDirective(const AText: string;
  AColumn: Integer);

  function Starts(const AName: string): Boolean;
  var
    At: Integer;
  begin
    At := 3;
    if AText[1] = '(' then
      At := 4;
    Result := (Copy(AText, At, Length(AName)) = AName) and
      ((At + Length(AName) > Length(AText)) or
      not (AText[At + Length(AName)] in ['a'..'z', '0'..'9', '_']));
  end;

var
  Last: Integer;
begin
  if (Copy(AText, 1, 2) <> '{$') and (Copy(AText, 1, 3) <> '(*$') then
    Exit;
  if Starts('region') then
  begin
    SetLength(FRegions, Length(FRegions) + 1);
    FRegions[High(FRegions)].Line := Line;
    FRegions[High(FRegions)].Column := AColumn;
  end
  else if Starts('endregion') then
  begin
    Last := High(FRegions);
    if Last < 0 then
      Exit;
    Add(FRegions[Last].Line, Line, FRegions[Last].Column, fokRegion);
    SetLength(FRegions, Last);
  end
  else if Starts('if') or Starts('ifdef') or Starts('ifndef') or
    Starts('ifopt') then
  begin
    SetLength(FConditionals, Length(FConditionals) + 1);
    FConditionals[High(FConditionals)].Line := Line;
    FConditionals[High(FConditionals)].Column := AColumn;
    FConditionals[High(FConditionals)].Entries := Copy(FEntries);
  end
  else if Starts('else') or Starts('elseif') or Starts('elifdef') then
  begin
    Last := High(FConditionals);
    if Last < 0 then
      Exit;
    Add(FConditionals[Last].Line, Line - 1, FConditionals[Last].Column,
      fokRegion);
    FConditionals[Last].Line := Line;
    FConditionals[Last].Column := AColumn;
    FEntries := Copy(FConditionals[Last].Entries);
  end
  else if Starts('endif') or Starts('ifend') then
  begin
    Last := High(FConditionals);
    if Last < 0 then
      Exit;
    Add(FConditionals[Last].Line, Line, FConditionals[Last].Column,
      fokRegion);
    SetLength(FConditionals, Last);
  end;
end;

procedure TTyPascalFoldScan.TakeName(const AWord: string);
begin
  if IsOneOf(AWord, ' forward external ') and (FPrevious = ';') and
    TopIs(ppRoutine) and not FEntries[Top].HasBody then
    Drop
  else if TopIs(ppType) and FEntries[Top].Fresh and (FParens = 0) and
    not IsOneOf(FPrevious, ' for . ') and
    not IsOneOf(AWord, ' abstract sealed external helper ') then
    FEntries[Top].Fresh := False;
end;

procedure TTyPascalFoldScan.TakeSymbol(const AWord: string);
begin
  if AWord = '(' then
    Inc(FParens)
  else if (AWord = ')') and (FParens > 0) then
    Dec(FParens)
  else if (AWord = ';') and (FParens = 0) then
  begin
    if TopIs(ppType) and FEntries[Top].Fresh then
      Drop
    else if TopIs(ppDeclarations) and FEntries[Top].IsUses then
    begin
      Add(FEntries[Top].Line, Line, FEntries[Top].Column, fokSection);
      Drop;
    end;
  end
  else if (AWord = '.') and (FPrevious = 'end') and
    ((Top < 0) or (FEntries[0].Part = ppSection)) and
    not TopIs(ppBlock) then
    CloseSections;
end;

procedure TTyPascalFoldScan.TakeWord(const AWord: string; AColumn: Integer);
begin
  if FPrevious = '.' then
    Exit;
  if TopIs(ppType) and FEntries[Top].Fresh and (FParens = 0) then
  begin
    if AWord = 'of' then
      Drop
    else if not IsOneOf(AWord, ' for ') then
      FEntries[Top].Fresh := False;
  end;
  if IsOneOf(AWord, ' implementation initialization finalization ') then
  begin
    CloseSections;
    FInInterface := False;
    FParens := 0;
    Push(ppSection, AColumn);
  end
  else if IsOneOf(AWord, ' interface dispinterface class object record ') then
    OpenType(AWord, AColumn)
  else if IsOneOf(AWord, ' uses type var const resourcestring threadvar ' +
    'exports ') then
    OpenDeclarations(AWord, AColumn)
  else if IsOneOf(AWord, ' procedure function constructor destructor ' +
    'operator ') then
    OpenRoutine(AColumn)
  else if AWord = 'case' then
  begin
    if not TopIs(ppType) then
      OpenBlock(ppBlock, AColumn);
  end
  else if IsOneOf(AWord, ' begin try asm ') then
    OpenBlock(ppBlock, AColumn)
  else if AWord = 'repeat' then
    OpenBlock(ppRepeat, AColumn)
  else if AWord = 'until' then
    CloseUntil
  else if AWord = 'end' then
    CloseEnd;
end;

procedure TTyPascalFoldScan.Take(const AToken: TTyToken;
  const AWord: string);
var
  Mark: Char;
begin
  if AToken.Kind = tkDirective then
  begin
    TakeDirective(AWord, AToken.Start);
    Exit;
  end;
  if AToken.Kind = tkSymbol then
  begin
    for Mark in AWord do
    begin
      TakeSymbol(Mark);
      FBefore := FPrevious;
      FPrevious := Mark;
    end;
    Exit;
  end;
  if AToken.Kind = tkKeyword then
    TakeWord(AWord, AToken.Start)
  else if AToken.Kind = tkIdentifier then
    TakeName(AWord);
  FBefore := FPrevious;
  FPrevious := AWord;
  FPreviousColumn := AToken.Start;
end;

procedure TTyPascalFoldScan.Finish;
begin
  while Top >= 0 do
  begin
    if FEntries[Top].Part in [ppSection, ppDeclarations] then
      Add(FEntries[Top].Line, EarlierLine, FEntries[Top].Column, fokSection);
    Drop;
  end;
end;

function FindFolds(ALexer: TTyLineLexer; const AText: UnicodeString;
  AStillWanted: TTyFoldsWanted): TTyFolds;
var
  Scan: TTyFoldScan;
begin
  Result := nil;
  if not Assigned(ALexer) or (AText = '') then
    Exit;
  case ALexer.Name of
    'Pascal': Scan := TTyPascalFoldScan.Create;
    'Lazarus Form': Scan := TTyFormFoldScan.Create;
    'XML': Scan := TTyElementFoldScan.Create(False);
    'HTML': Scan := TTyElementFoldScan.Create(True);
    'JSON', 'CSS', 'C/C++', 'JavaScript', 'TypeScript', 'PowerShell':
      Scan := TTyBracketFoldScan.Create;
  else
    Scan := TTyFoldScan.Create;
  end;
  try
    Result := Scan.Run(ALexer, AText, AStillWanted);
  finally
    Scan.Free;
  end;
end;

end.
