unit tyfpcode.lazarus.lpitext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyXmlElement = record
    Name: string;
    Parent: Integer;
    Start: Integer;
    HeadStop: Integer;
    TailStart: Integer;
    Stop: Integer;
  end;

  TTyLpiText = class
  private
    FElements: array of TTyXmlElement;
    FLineEnd: string;
    FProblem: string;
    FText: string;
    function Scan: Boolean;
    function Fail(const AText: string): Boolean;
    function Child(AParent: Integer; const AName: string): Integer;
    function LastChild(AParent: Integer): Integer;
    function AttributePlace(AElement: Integer; const AName: string;
      out AStart, ALength: Integer): Boolean;
    function Attribute(AElement: Integer; const AName: string): string;
    function ValueOf(AParent: Integer; const AName: string): string;
    function IndentOf(AElement: Integer): string;
    function Options(out AIndex: Integer): Boolean;
    function Delimited(AParent: Integer; const APath: string): string;
    function UnitOf(AUnits: Integer; const APath: string): Integer;
    procedure Replace(AStart, ALength: Integer; const AWith: string);
    procedure SetAttribute(AElement: Integer; const AName, AValue: string);
    procedure InsertInside(AParent, AAfter: Integer;
      const ALines: TStringArray);
    procedure AddListed(AList: Integer; const AName: string;
      AFirst: Integer; const ALines: TStringArray);
    procedure RenameElement(AElement: Integer; const AName: string);
    procedure RemoveListed(AList, AElement: Integer; const AName: string;
      AFirst: Integer);
    procedure AddFolderTo(ACompilerOptions: Integer; const AFolder: string);
    procedure Cut(AElement: Integer);
    procedure CutEmpty(AElement: Integer);
    procedure PutAttribute(AElement: Integer; const AName, AValue: string);
    function BeforeIn(AParent: Integer; const APath, AName: string): Integer;
    function Find(const APath: string; out ADeepest: Integer;
      out AMissing: string): Integer;
    function NthChild(AParent, ANumber: Integer): Integer;
    function PathOf(AElement: Integer): string;
  public
    constructor Create(const AText: string);
    function CountAt(const APath: string; const AName: string = ''): Integer;
    function HasAt(const APath: string): Boolean;
    function NamesAt(const APath: string): TStringArray;
    function ValueAt(const APath: string;
      const ADefault: string = ''): string;
    function BlockAt(const APath: string): TStringArray;
    function KeepsCounts: Boolean;
    procedure SetValueAt(const APath, AValue: string);
    procedure DeleteValueAt(const APath: string);
    procedure DeleteAt(const APath: string);
    procedure PutBlockAt(const APath: string; const ABlock: TStringArray);
    procedure AppendAt(const AList, AName: string; AFirst: Integer;
      const ALines: TStringArray);
    procedure DropAt(const AList, AName: string; AFirst, ANumber: Integer);
    procedure SwapAt(const AList: string; ANumber: Integer);
    function AddUnit(const APath, AUnitName, AComponentName,
      ABaseClass: string): Boolean;
    function RemoveUnit(const APath: string): Boolean;
    function AddPackage(const AName: string): Boolean;
    function AddUnitFolder(const AFolder: string): Boolean;
    function RenameComponent(const APath, AName: string): Boolean;
    function Flag(const AName: string; ADefault: Boolean): Boolean;
    property Problem: string read FProblem;
    property Text: string read FText;
  end;

implementation

uses
  tyfpcode.lazarus.lpiorder;

const
  RootName = 'CONFIG';
  OptionsName = 'ProjectOptions';
  CompilerName = 'CompilerOptions';
  NameEnds = [#0..' ', '>', '/', '='];
  LastVersionWithCounts = 11;
  GroupName = 'ProjectGroup';
  LastGroupWithCounts = 1;
  PackageName = 'Package';
  LastPackageWithCounts = 4;

function Escaped(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  Result := StringReplace(Result, '''', '&apos;', [rfReplaceAll]);
end;

function Unescaped(const AText: string): string;
begin
  Result := StringReplace(AText, '&quot;', '"', [rfReplaceAll]);
  Result := StringReplace(Result, '&apos;', '''', [rfReplaceAll]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll]);
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll]);
end;

function Slashed(const APath: string): string;
begin
  Result := StringReplace(APath, '\', '/', [rfReplaceAll]);
end;

function ValueElement(const AName, AValue: string): string;
begin
  Result := '<' + AName + ' Value="' + Escaped(AValue) + '"/>';
end;

constructor TTyLpiText.Create(const AText: string);
begin
  inherited Create;
  FText := AText;
  FLineEnd := #10;
  if Pos(#13#10, AText) > 0 then
    FLineEnd := #13#10;
  Scan;
end;

function TTyLpiText.Fail(const AText: string): Boolean;
begin
  FProblem := AText;
  Result := False;
end;

function TTyLpiText.Scan: Boolean;
var
  Element, Open, Position, Start: Integer;
  Name: string;

  function At(const APart: string): Boolean;
  begin
    Result := CompareByte(FText[Position], APart[1], Length(APart)) = 0;
  end;

  procedure SkipPast(const APart: string);
  var
    Found: Integer;
  begin
    Found := Pos(APart, FText, Position);
    if Found = 0 then
      Position := Length(FText) + 1
    else
      Position := Found + Length(APart);
  end;

  procedure SkipTag;
  var
    Quote: Char;
  begin
    Quote := #0;
    while Position <= Length(FText) do
    begin
      if Quote <> #0 then
      begin
        if FText[Position] = Quote then
          Quote := #0;
      end
      else if FText[Position] in ['"', ''''] then
        Quote := FText[Position]
      else if FText[Position] = '>' then
      begin
        Inc(Position);
        Exit;
      end;
      Inc(Position);
    end;
  end;

  function NameAt(AStart: Integer): string;
  var
    Stop: Integer;
  begin
    Stop := AStart;
    while (Stop <= Length(FText)) and not (FText[Stop] in NameEnds) do
      Inc(Stop);
    Result := Copy(FText, AStart, Stop - AStart);
  end;

begin
  FElements := nil;
  FProblem := '';
  Open := -1;
  Position := 1;
  while True do
  begin
    Position := Pos('<', FText, Position);
    if Position = 0 then
      Break;
    Start := Position;
    if At('<!--') then
      SkipPast('-->')
    else if At('<?') then
      SkipPast('?>')
    else if At('<![CDATA[') then
      SkipPast(']]>')
    else if At('<!') then
      SkipTag
    else if At('</') then
    begin
      Name := NameAt(Start + 2);
      if (Open < 0) or (FElements[Open].Name <> Name) then
      begin
        FElements := nil;
        Exit(Fail('the project file closes ' + Name +
          ' where it is not open.'));
      end;
      SkipTag;
      FElements[Open].TailStart := Start;
      FElements[Open].Stop := Position;
      Open := FElements[Open].Parent;
    end
    else
    begin
      Element := Length(FElements);
      SetLength(FElements, Element + 1);
      FElements[Element].Name := NameAt(Start + 1);
      FElements[Element].Parent := Open;
      FElements[Element].Start := Start;
      SkipTag;
      FElements[Element].HeadStop := Position;
      if FText[Position - 2] = '/' then
      begin
        FElements[Element].TailStart := Position;
        FElements[Element].Stop := Position;
      end
      else
        Open := Element;
    end;
  end;
  if Open >= 0 then
  begin
    Name := FElements[Open].Name;
    FElements := nil;
    Exit(Fail('the project file does not close ' + Name + '.'));
  end;
  Result := True;
end;

function IsNumbered(const AText, AName: string): Boolean;
var
  Index: Integer;
begin
  Result := Copy(AText, 1, Length(AName)) = AName;
  for Index := Length(AName) + 1 to Length(AText) do
    Result := Result and (AText[Index] in ['0'..'9']);
end;

function EndsQuoted(const ALine: string; AQuoted: Boolean): Boolean;
var
  Sign: Char;
begin
  Result := AQuoted;
  for Sign in ALine do
    if Sign = '"' then
      Result := not Result;
end;

function TTyLpiText.Child(AParent: Integer; const AName: string): Integer;
begin
  for Result := AParent + 1 to High(FElements) do
  begin
    if FElements[Result].Parent < AParent then
      Break;
    if (FElements[Result].Parent = AParent) and
      (FElements[Result].Name = AName) then
      Exit;
  end;
  Result := -1;
end;

function TTyLpiText.NthChild(AParent, ANumber: Integer): Integer;
var
  Seen: Integer;
begin
  Seen := 0;
  for Result := AParent + 1 to High(FElements) do
  begin
    if FElements[Result].Parent < AParent then
      Break;
    if FElements[Result].Parent <> AParent then
      Continue;
    Inc(Seen);
    if Seen = ANumber then
      Exit;
  end;
  Result := -1;
end;

function TTyLpiText.LastChild(AParent: Integer): Integer;
begin
  for Result := High(FElements) downto AParent + 1 do
    if FElements[Result].Parent = AParent then
      Exit;
  Result := -1;
end;

function TTyLpiText.AttributePlace(AElement: Integer; const AName: string;
  out AStart, ALength: Integer): Boolean;
var
  Found, Stop: Integer;
  Head: string;
begin
  AStart := 0;
  ALength := 0;
  Result := False;
  Head := Copy(FText, FElements[AElement].Start,
    FElements[AElement].HeadStop - FElements[AElement].Start);
  Found := Pos(' ' + AName + '="', Head);
  if Found = 0 then
    Exit;
  Inc(Found, Length(AName) + 3);
  Stop := Pos('"', Head, Found);
  if Stop = 0 then
    Exit;
  AStart := FElements[AElement].Start + Found - 1;
  ALength := Stop - Found;
  Result := True;
end;

function TTyLpiText.Attribute(AElement: Integer; const AName: string): string;
var
  Length_, Start: Integer;
begin
  Result := '';
  if AttributePlace(AElement, AName, Start, Length_) then
    Result := Unescaped(Copy(FText, Start, Length_));
end;

function TTyLpiText.ValueOf(AParent: Integer; const AName: string): string;
var
  Element: Integer;
begin
  Result := '';
  Element := Child(AParent, AName);
  if Element >= 0 then
    Result := Attribute(Element, 'Value');
end;

function TTyLpiText.IndentOf(AElement: Integer): string;
var
  Start: Integer;
begin
  Start := FElements[AElement].Start;
  while (Start > 1) and (FText[Start - 1] in [' ', #9]) do
    Dec(Start);
  Result := Copy(FText, Start, FElements[AElement].Start - Start);
end;

function TTyLpiText.Options(out AIndex: Integer): Boolean;
var
  Root: Integer;
begin
  AIndex := -1;
  if FElements = nil then
  begin
    if FProblem = '' then
      Fail('the project file is empty.');
    Exit(False);
  end;
  FProblem := '';
  Root := Child(-1, RootName);
  if Root >= 0 then
    AIndex := Child(Root, OptionsName);
  Result := AIndex >= 0;
  if not Result then
    Fail('the project file has no ' + OptionsName + '.');
end;

function TTyLpiText.Delimited(AParent: Integer; const APath: string): string;
begin
  Result := Slashed(APath);
  if ValueOf(AParent, 'PathDelim') = '\' then
    Result := StringReplace(Result, '/', '\', [rfReplaceAll]);
end;

procedure TTyLpiText.Replace(AStart, ALength: Integer; const AWith: string);
begin
  FText := Copy(FText, 1, AStart - 1) + AWith +
    Copy(FText, AStart + ALength, MaxInt);
  Scan;
end;

procedure TTyLpiText.SetAttribute(AElement: Integer; const AName,
  AValue: string);
var
  Length_, Start: Integer;
begin
  if AttributePlace(AElement, AName, Start, Length_) then
    Replace(Start, Length_, Escaped(AValue));
end;

procedure TTyLpiText.InsertInside(AParent, AAfter: Integer;
  const ALines: TStringArray);
var
  Block, Indent, Line: string;
  Head: string;
  Place: Integer;
  Quoted: Boolean;
begin
  Indent := IndentOf(AParent);
  if AAfter >= 0 then
    Block := IndentOf(AAfter)
  else if LastChild(AParent) >= 0 then
    Block := IndentOf(Child(AParent, FElements[AParent + 1].Name))
  else
    Block := Indent + '  ';
  Head := '';
  Quoted := False;
  for Line in ALines do
  begin
    if Quoted then
      Head := Head + FLineEnd + Line
    else
      Head := Head + FLineEnd + Block + Line;
    Quoted := EndsQuoted(Line, Quoted);
  end;
  if FElements[AParent].TailStart = FElements[AParent].Stop then
  begin
    Place := FElements[AParent].HeadStop - 2;
    Replace(Place, 2, '>' + Head + FLineEnd + Indent + '</' +
      FElements[AParent].Name + '>');
    Exit;
  end;
  if AAfter >= 0 then
    Place := FElements[AAfter].Stop
  else
    Place := FElements[AParent].HeadStop;
  Replace(Place, 0, Head);
end;

procedure TTyLpiText.AddListed(AList: Integer; const AName: string;
  AFirst: Integer; const ALines: TStringArray);
var
  Block: TStringArray;
  Before, Count_, Element, Index: Integer;
  Number: string;
  Quoted: Boolean;
begin
  Number := '';
  Before := -1;
  for Element := AList + 1 to High(FElements) do
    if (FElements[Element].Parent = AList) and
      (Copy(FElements[Element].Name, 1, Length(AName)) = AName) then
      Before := Element;
  Count_ := StrToIntDef(Attribute(AList, 'Count'), -1);
  if Count_ >= 0 then
    Number := IntToStr(Count_ + AFirst);
  Block := nil;
  if Length(ALines) = 0 then
    Block := ['<' + AName + Number + '/>']
  else
    SetLength(Block, Length(ALines) + 2);
  Quoted := False;
  for Index := 0 to High(ALines) do
  begin
    if Quoted then
      Block[Index + 1] := ALines[Index]
    else
      Block[Index + 1] := '  ' + ALines[Index];
    Quoted := EndsQuoted(ALines[Index], Quoted);
  end;
  if Length(ALines) > 0 then
  begin
    Block[0] := '<' + AName + Number + '>';
    Block[High(Block)] := '</' + AName + Number + '>';
  end;
  InsertInside(AList, Before, Block);
  if Count_ >= 0 then
    SetAttribute(AList, 'Count', IntToStr(Count_ + 1));
end;

procedure TTyLpiText.RenameElement(AElement: Integer;
  const AName: string);
var
  Block: string;
  Length_: Integer;
begin
  Length_ := Length(FElements[AElement].Name);
  Block := Copy(FText, FElements[AElement].Start,
    FElements[AElement].Stop - FElements[AElement].Start);
  if FElements[AElement].TailStart < FElements[AElement].Stop then
    Block := Copy(Block, 1, FElements[AElement].TailStart -
      FElements[AElement].Start + 2) + AName + '>';
  Replace(FElements[AElement].Start, FElements[AElement].Stop -
    FElements[AElement].Start, '<' + AName + Copy(Block, Length_ + 2,
    Length(Block)));
end;

procedure TTyLpiText.RemoveListed(AList, AElement: Integer;
  const AName: string; AFirst: Integer);
var
  Count_, Index, Number: Integer;
  Wanted: string;
begin
  Cut(AElement);
  Count_ := StrToIntDef(Attribute(AList, 'Count'), -1);
  if Count_ < 0 then
    Exit;
  SetAttribute(AList, 'Count', IntToStr(Count_ - 1));
  Number := AFirst;
  Index := AList + 1;
  while Index <= High(FElements) do
  begin
    if (FElements[Index].Parent = AList) and
      IsNumbered(FElements[Index].Name, AName) then
    begin
      Wanted := AName + IntToStr(Number);
      Inc(Number);
      if FElements[Index].Name <> Wanted then
        RenameElement(Index, Wanted);
    end;
    Inc(Index);
  end;
end;

function TTyLpiText.UnitOf(AUnits: Integer; const APath: string): Integer;
begin
  for Result := AUnits + 1 to High(FElements) do
    if (FElements[Result].Parent = AUnits) and
      SameText(Slashed(ValueOf(Result, 'Filename')), Slashed(APath)) then
      Exit;
  Result := -1;
end;

procedure TTyLpiText.Cut(AElement: Integer);
var
  Start: Integer;
begin
  Start := FElements[AElement].Start - Length(IndentOf(AElement));
  if (Start > 1) and (FText[Start - 1] = #10) then
  begin
    Dec(Start);
    if (Start > 1) and (FText[Start - 1] = #13) then
      Dec(Start);
  end;
  Replace(Start, FElements[AElement].Stop - Start, '');
end;

procedure TTyLpiText.CutEmpty(AElement: Integer);
var
  Element, Parent: Integer;
  Head: string;
begin
  Element := AElement;
  while (Element > 0) and (Trim(Copy(FText, FElements[Element].HeadStop,
    FElements[Element].TailStart - FElements[Element].HeadStop)) = '') do
  begin
    Head := Copy(FText, FElements[Element].Start,
      FElements[Element].HeadStop - FElements[Element].Start);
    if Pos('=', Head) > 0 then
    begin
      if FElements[Element].TailStart < FElements[Element].Stop then
        Replace(FElements[Element].HeadStop - 1, FElements[Element].Stop -
          FElements[Element].HeadStop + 1, '/>');
      Exit;
    end;
    Parent := FElements[Element].Parent;
    Cut(Element);
    Element := Parent;
  end;
end;

procedure TTyLpiText.PutAttribute(AElement: Integer; const AName,
  AValue: string);
var
  Length_, Place, Start: Integer;
  Written: string;
begin
  Written := StringReplace(Escaped(AValue), #10, FLineEnd, [rfReplaceAll]);
  if AttributePlace(AElement, AName, Start, Length_) then
  begin
    Replace(Start, Length_, Written);
    Exit;
  end;
  if (AName = 'Value') and
    AttributePlace(AElement, 'Name', Start, Length_) then
    Place := Start + Length_ + 1
  else if (AName = 'Value') or (AName = 'Use') or (AName = 'Name') then
    Place := FElements[AElement].Start + 1 + Length(FElements[AElement].Name)
  else
  begin
    Place := FElements[AElement].HeadStop - 1;
    if FText[Place - 1] = '/' then
      Dec(Place);
  end;
  Replace(Place, 0, ' ' + AName + '="' + Written + '"');
end;

function TTyLpiText.PathOf(AElement: Integer): string;
var
  Element: Integer;
  Name: string;
begin
  Result := '';
  Element := AElement;
  while Element > 0 do
  begin
    Name := FElements[Element].Name;
    if (Name[Length(Name)] in ['0'..'9']) or (Name = 'Item') or
      (Name = 'Unit') or (Name = 'Mode') then
      Name := '#';
    if Result <> '' then
      Name := Name + '/';
    Result := Name + Result;
    Element := FElements[Element].Parent;
  end;
end;

function TTyLpiText.BeforeIn(AParent: Integer;
  const APath, AName: string): Integer;
var
  Element, Wanted: Integer;
begin
  Wanted := OrderAmong(APath, AName);
  if Wanted = OrderUnknown then
    Exit(LastChild(AParent));
  Result := -1;
  for Element := AParent + 1 to High(FElements) do
  begin
    if FElements[Element].Parent < AParent then
      Break;
    if (FElements[Element].Parent = AParent) and
      (OrderAmong(APath, FElements[Element].Name) < Wanted) then
      Result := Element;
  end;
end;

function TTyLpiText.Find(const APath: string; out ADeepest: Integer;
  out AMissing: string): Integer;
var
  Index, Next: Integer;
  Names: TStringArray;
begin
  AMissing := '';
  ADeepest := Child(-1, RootName);
  Result := ADeepest;
  if (ADeepest < 0) or (APath = '') then
    Exit;
  Names := APath.Split(['/']);
  for Index := 0 to High(Names) do
  begin
    if Names[Index][1] = '#' then
      Next := NthChild(ADeepest, StrToInt(Copy(Names[Index], 2, 9)))
    else
      Next := Child(ADeepest, Names[Index]);
    if Next < 0 then
    begin
      AMissing := string.Join('/', Names, Index, Length(Names) - Index);
      Exit(-1);
    end;
    ADeepest := Next;
  end;
  Result := ADeepest;
end;

procedure SplitPath(const APath: string; out AElement, AName: string);
var
  Mark: Integer;
begin
  Mark := LastDelimiter('/', APath);
  AElement := Copy(APath, 1, Mark - 1);
  AName := Copy(APath, Mark + 1, Length(APath));
end;

function TTyLpiText.CountAt(const APath: string;
  const AName: string): Integer;
var
  Deepest, Element, Index: Integer;
  Missing: string;
begin
  Result := 0;
  Element := Find(APath, Deepest, Missing);
  if Element < 0 then
    Exit;
  for Index := Element + 1 to High(FElements) do
  begin
    if FElements[Index].Parent < Element then
      Break;
    if (FElements[Index].Parent = Element) and ((AName = '') or
      IsNumbered(FElements[Index].Name, AName)) then
      Inc(Result);
  end;
end;

function TTyLpiText.HasAt(const APath: string): Boolean;
var
  Deepest: Integer;
  Missing: string;
begin
  Result := Find(APath, Deepest, Missing) >= 0;
end;

function TTyLpiText.NamesAt(const APath: string): TStringArray;
var
  Deepest, Element, Place, Stop: Integer;
  Head, Missing: string;
begin
  Result := nil;
  Element := Find(APath, Deepest, Missing);
  if Element < 0 then
    Exit;
  Head := Copy(FText, FElements[Element].Start,
    FElements[Element].HeadStop - FElements[Element].Start);
  Place := Length(FElements[Element].Name) + 2;
  repeat
    Stop := Pos('="', Head, Place);
    if Stop = 0 then
      Exit;
    Result := Concat(Result, [Trim(Copy(Head, Place, Stop - Place))]);
    Place := Pos('"', Head, Stop + 2) + 1;
  until Place = 1;
end;

function TTyLpiText.ValueAt(const APath, ADefault: string): string;
var
  Deepest, Element, Length_, Start: Integer;
  Missing, Name, Path: string;
begin
  Result := ADefault;
  SplitPath(APath, Path, Name);
  Element := Find(Path, Deepest, Missing);
  if (Element >= 0) and AttributePlace(Element, Name, Start, Length_) then
    Result := StringReplace(StringReplace(Unescaped(Copy(FText, Start,
      Length_)), #13#10, #10, [rfReplaceAll]), #13, #10, [rfReplaceAll]);
end;

function TTyLpiText.KeepsCounts: Boolean;
begin
  if HasAt(GroupName) then
    Result := StrToIntDef(ValueAt(GroupName + '/FileVersion'), 0) <=
      LastGroupWithCounts
  else if HasAt(PackageName) then
    Result := (StrToIntDef(ValueAt(PackageName + '/Version'), 0) <=
      LastPackageWithCounts) or SameText(ValueAt(PackageName +
      '/CompatibilityMode/Value'), 'True')
  else
    Result := (StrToIntDef(ValueAt('ProjectOptions/Version/Value'), 0) <=
      LastVersionWithCounts) or Flag('CompatibilityMode', False);
end;

procedure TTyLpiText.SetValueAt(const APath, AValue: string);
var
  Element, Parent: Integer;
  Index, Names: Integer;
  Lines: TStringArray;
  Missing, Name, Path: string;
  Parts: TStringArray;
begin
  SplitPath(APath, Path, Name);
  Element := Find(Path, Parent, Missing);
  if Parent < 0 then
    Exit;
  if Element < 0 then
  begin
    Parts := Missing.Split(['/']);
    Names := Length(Parts);
    Lines := nil;
    SetLength(Lines, Names * 2 - 1);
    for Index := 0 to Names - 2 do
    begin
      Lines[Index] := StringOfChar(' ', Index * 2) + '<' + Parts[Index] +
        '>';
      Lines[High(Lines) - Index] := StringOfChar(' ', Index * 2) + '</' +
        Parts[Index] + '>';
    end;
    Lines[Names - 1] := StringOfChar(' ', (Names - 1) * 2) + '<' +
      Parts[Names - 1] + '/>';
    InsertInside(Parent, BeforeIn(Parent, PathOf(Parent), Parts[0]), Lines);
    Element := Find(Path, Parent, Missing);
  end;
  PutAttribute(Element, Name, AValue);
end;

procedure TTyLpiText.DeleteValueAt(const APath: string);
var
  Deepest, Element, Length_, Start: Integer;
  Missing, Name, Path: string;
begin
  SplitPath(APath, Path, Name);
  Element := Find(Path, Deepest, Missing);
  if (Element < 0) or
    not AttributePlace(Element, Name, Start, Length_) then
    Exit;
  Replace(Start - Length(Name) - 3, Length_ + Length(Name) + 4, '');
  CutEmpty(Element);
end;

procedure TTyLpiText.DeleteAt(const APath: string);
var
  Deepest, Element, Parent: Integer;
  Missing: string;
begin
  Element := Find(APath, Deepest, Missing);
  if Element <= 0 then
    Exit;
  Parent := FElements[Element].Parent;
  Cut(Element);
  CutEmpty(Parent);
end;

function TTyLpiText.BlockAt(const APath: string): TStringArray;
var
  Deepest, Element, Index: Integer;
  Indent, Missing: string;
  Open, Quoted: Boolean;
begin
  Result := nil;
  Element := Find(APath, Deepest, Missing);
  if Element < 0 then
    Exit;
  Indent := IndentOf(Element);
  Result := Copy(FText, FElements[Element].Start, FElements[Element].Stop -
    FElements[Element].Start).Split([FLineEnd]);
  Quoted := False;
  for Index := 0 to High(Result) do
  begin
    Open := Quoted;
    Quoted := EndsQuoted(Result[Index], Quoted);
    if (Index > 0) and not Open and
      (Copy(Result[Index], 1, Length(Indent)) = Indent) then
      Delete(Result[Index], 1, Length(Indent));
  end;
end;

procedure TTyLpiText.PutBlockAt(const APath: string;
  const ABlock: TStringArray);
var
  Before, Element, Parent: Integer;
  Missing: string;
begin
  Element := Find(APath, Parent, Missing);
  if Element >= 0 then
  begin
    Parent := FElements[Element].Parent;
    Cut(Element);
  end;
  if Length(ABlock) = 0 then
    Exit;
  Before := BeforeIn(Parent, PathOf(Parent),
    Copy(APath, LastDelimiter('/', APath) + 1, Length(APath)));
  InsertInside(Parent, Before, ABlock);
end;

procedure TTyLpiText.AppendAt(const AList, AName: string; AFirst: Integer;
  const ALines: TStringArray);
var
  Element, Parent: Integer;
  Missing, Name, Path: string;
begin
  Element := Find(AList, Parent, Missing);
  if Element < 0 then
  begin
    SplitPath(AList, Path, Name);
    if KeepsCounts then
      SetValueAt(AList + '/Count', '0')
    else
      InsertInside(Parent, BeforeIn(Parent, PathOf(Parent), Name),
        ['<' + Name + '>', '</' + Name + '>']);
    Element := Find(AList, Parent, Missing);
  end;
  AddListed(Element, AName, AFirst, ALines);
end;

procedure TTyLpiText.DropAt(const AList, AName: string; AFirst,
  ANumber: Integer);
var
  Element, List, Parent: Integer;
  Missing: string;
begin
  List := Find(AList, Parent, Missing);
  if List < 0 then
    Exit;
  Element := NthChild(List, ANumber);
  if Element < 0 then
    Exit;
  RemoveListed(List, Element, AName, AFirst);
  List := Find(AList, Parent, Missing);
  if CountAt(AList) > 0 then
    Exit;
  if Attribute(List, 'Count') = '0' then
    DeleteValueAt(AList + '/Count')
  else
    CutEmpty(List);
end;

procedure TTyLpiText.SwapAt(const AList: string; ANumber: Integer);
var
  Between, First, FirstName, Last, LastName: string;
  List, Lower, Parent, Upper: Integer;
  Missing: string;

  function BlockOf(AElement: Integer): string;
  begin
    Result := Copy(FText, FElements[AElement].Start,
      FElements[AElement].Stop - FElements[AElement].Start);
  end;

begin
  List := Find(AList, Parent, Missing);
  if List < 0 then
    Exit;
  Upper := NthChild(List, ANumber);
  Lower := NthChild(List, ANumber + 1);
  if (Upper < 0) or (Lower < 0) then
    Exit;
  FirstName := FElements[Upper].Name;
  LastName := FElements[Lower].Name;
  First := BlockOf(Upper);
  Last := BlockOf(Lower);
  Between := Copy(FText, FElements[Upper].Stop, FElements[Lower].Start -
    FElements[Upper].Stop);
  Replace(FElements[Upper].Start, FElements[Lower].Stop -
    FElements[Upper].Start, Last + Between + First);
  if FirstName = LastName then
    Exit;
  RenameElement(NthChild(List, ANumber), FirstName);
  RenameElement(NthChild(List, ANumber + 1), LastName);
end;

function TTyLpiText.AddUnit(const APath, AUnitName, AComponentName,
  ABaseClass: string): Boolean;
var
  Lines: TStringArray;
  Project, Units: Integer;
begin
  if not Options(Project) then
    Exit(False);
  Units := Child(Project, 'Units');
  if Units < 0 then
  begin
    InsertInside(Project, LastChild(Project), ['<Units>', '</Units>']);
    Units := Child(Project, 'Units');
  end;
  if UnitOf(Units, APath) >= 0 then
    Exit(True);
  Lines := [ValueElement('Filename', Delimited(Project, APath)),
    ValueElement('IsPartOfProject', 'True')];
  if AComponentName <> '' then
    Lines := Concat(Lines, [ValueElement('ComponentName', AComponentName),
      ValueElement('HasResources', 'True'),
      ValueElement('ResourceBaseClass', ABaseClass)]);
  if ChangeFileExt(ExtractFileName(APath), '') <> AUnitName then
    Lines := Concat(Lines, [ValueElement('UnitName', AUnitName)]);
  AddListed(Units, 'Unit', 0, Lines);
  Result := True;
end;

function TTyLpiText.RemoveUnit(const APath: string): Boolean;
var
  Element, Project, Units: Integer;
begin
  if not Options(Project) then
    Exit(False);
  Units := Child(Project, 'Units');
  Element := -1;
  if Units >= 0 then
    Element := UnitOf(Units, APath);
  if Element < 0 then
    Exit(Fail('the project does not list ' + APath + '.'));
  RemoveListed(Units, Element, 'Unit', 0);
  Result := True;
end;

function TTyLpiText.AddPackage(const AName: string): Boolean;
var
  Element, List, Project, Units: Integer;
  Before: Integer;
begin
  if not Options(Project) then
    Exit(False);
  List := Child(Project, 'RequiredPackages');
  if List < 0 then
  begin
    Units := Child(Project, 'Units');
    Before := LastChild(Project);
    if Units >= 0 then
    begin
      Before := -1;
      for Element := Project + 1 to Units - 1 do
        if FElements[Element].Parent = Project then
          Before := Element;
    end;
    InsertInside(Project, Before, ['<RequiredPackages>',
      '</RequiredPackages>']);
    List := Child(Project, 'RequiredPackages');
  end;
  for Element := List + 1 to High(FElements) do
    if (FElements[Element].Parent = List) and
      SameText(ValueOf(Element, 'PackageName'), AName) then
      Exit(True);
  AddListed(List, 'Item', 1, [ValueElement('PackageName', AName)]);
  Result := True;
end;

procedure TTyLpiText.AddFolderTo(ACompilerOptions: Integer;
  const AFolder: string);
var
  Declared, Known: string;
  Paths, Units: Integer;
begin
  Paths := Child(ACompilerOptions, 'SearchPaths');
  if Paths < 0 then
  begin
    InsertInside(ACompilerOptions, LastChild(ACompilerOptions),
      ['<SearchPaths>', '</SearchPaths>']);
    Paths := Child(ACompilerOptions, 'SearchPaths');
  end;
  Units := Child(Paths, 'OtherUnitFiles');
  if Units < 0 then
  begin
    InsertInside(Paths, Child(Paths, 'IncludeFiles'),
      [ValueElement('OtherUnitFiles', Delimited(ACompilerOptions,
      AFolder))]);
    Exit;
  end;
  Declared := Attribute(Units, 'Value');
  for Known in Declared.Split([';']) do
    if SameText(ExcludeTrailingPathDelimiter(SetDirSeparators(Trim(Known))),
      SetDirSeparators(AFolder)) then
      Exit;
  if Declared <> '' then
    Declared := Declared + ';';
  SetAttribute(Units, 'Value', Declared + Delimited(ACompilerOptions,
    AFolder));
end;

function TTyLpiText.AddUnitFolder(const AFolder: string): Boolean;
var
  Element, Modes, Project, Root: Integer;
  Folder: string;
begin
  if not Options(Project) then
    Exit(False);
  Folder := ExcludeTrailingPathDelimiter(SetDirSeparators(AFolder));
  Root := FElements[Project].Parent;
  if Child(Root, CompilerName) < 0 then
    InsertInside(Root, Project, ['<' + CompilerName + '>',
      '</' + CompilerName + '>']);
  Modes := Child(Project, 'BuildModes');
  Element := 0;
  while Element <= High(FElements) do
  begin
    if (FElements[Element].Name = CompilerName) and
      ((FElements[Element].Parent = Root) or ((Modes >= 0) and
      (FElements[FElements[Element].Parent].Parent = Modes))) then
      AddFolderTo(Element, Folder);
    Inc(Element);
  end;
  Result := True;
end;

function TTyLpiText.Flag(const AName: string; ADefault: Boolean): Boolean;
var
  Element, Project: Integer;
  Value: string;
begin
  Result := ADefault;
  if not Options(Project) then
    Exit;
  Element := Child(Project, 'General');
  if Element >= 0 then
    Element := Child(Element, 'Flags');
  if Element < 0 then
    Exit;
  Value := ValueOf(Element, AName);
  if Value <> '' then
    Result := SameText(Value, 'True');
end;

function TTyLpiText.RenameComponent(const APath, AName: string): Boolean;
var
  Component, Project, Unit_, Units: Integer;
begin
  if not Options(Project) then
    Exit(False);
  Units := Child(Project, 'Units');
  if Units < 0 then
    Exit(Fail('the project lists no units.'));
  Unit_ := UnitOf(Units, APath);
  if Unit_ < 0 then
    Exit(Fail('the project does not list ' + APath + '.'));
  Component := Child(Unit_, 'ComponentName');
  if Component < 0 then
    Exit(Fail('the project names no component for ' + APath + '.'));
  SetAttribute(Component, 'Value', AName);
  Result := True;
end;

end.
