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
    procedure RemoveListed(AList, AElement: Integer; const AName: string;
      AFirst: Integer);
    procedure AddFolderTo(ACompilerOptions: Integer; const AFolder: string);
  public
    constructor Create(const AText: string);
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

const
  RootName = 'CONFIG';
  OptionsName = 'ProjectOptions';
  CompilerName = 'CompilerOptions';
  NameEnds = [#0..' ', '>', '/', '='];

function Escaped(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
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
  while Position <= Length(FText) do
  begin
    if FText[Position] <> '<' then
    begin
      Inc(Position);
      Continue;
    end;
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

function TTyLpiText.Child(AParent: Integer; const AName: string): Integer;
begin
  for Result := AParent + 1 to High(FElements) do
    if (FElements[Result].Parent = AParent) and
      (FElements[Result].Name = AName) then
      Exit;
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
begin
  Indent := IndentOf(AParent);
  if AAfter >= 0 then
    Block := IndentOf(AAfter)
  else if LastChild(AParent) >= 0 then
    Block := IndentOf(Child(AParent, FElements[AParent + 1].Name))
  else
    Block := Indent + '  ';
  Head := '';
  for Line in ALines do
    Head := Head + FLineEnd + Block + Line;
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
  Count_, Index: Integer;
  Number: string;
begin
  Number := '';
  Count_ := StrToIntDef(Attribute(AList, 'Count'), -1);
  if Count_ >= 0 then
    Number := IntToStr(Count_ + AFirst);
  Block := nil;
  SetLength(Block, Length(ALines) + 2);
  Block[0] := '<' + AName + Number + '>';
  for Index := 0 to High(ALines) do
    Block[Index + 1] := '  ' + ALines[Index];
  Block[High(Block)] := '</' + AName + Number + '>';
  InsertInside(AList, LastChild(AList), Block);
  if Count_ >= 0 then
    SetAttribute(AList, 'Count', IntToStr(Count_ + 1));
end;

procedure TTyLpiText.RemoveListed(AList, AElement: Integer;
  const AName: string; AFirst: Integer);
var
  Count_, Index, Number, Start, Stop: Integer;
  Wanted: string;
begin
  Start := FElements[AElement].Start - Length(IndentOf(AElement));
  Stop := FElements[AElement].Stop;
  if (Start > 1) and (FText[Start - 1] = #10) then
  begin
    Dec(Start);
    if (Start > 1) and (FText[Start - 1] = #13) then
      Dec(Start);
  end;
  Replace(Start, Stop - Start, '');
  Count_ := StrToIntDef(Attribute(AList, 'Count'), -1);
  if Count_ < 0 then
    Exit;
  SetAttribute(AList, 'Count', IntToStr(Count_ - 1));
  Number := AFirst;
  Index := AList + 1;
  while Index <= High(FElements) do
  begin
    if FElements[Index].Parent = AList then
    begin
      Wanted := AName + IntToStr(Number);
      Inc(Number);
      if FElements[Index].Name <> Wanted then
      begin
        if FElements[Index].TailStart < FElements[Index].Stop then
          Replace(FElements[Index].TailStart + 2,
            Length(FElements[Index].Name), Wanted);
        Replace(FElements[Index].Start + 1, Length(FElements[Index].Name),
          Wanted);
      end;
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
