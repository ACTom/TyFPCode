unit tyfpcode.design.lfmtext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyLfmField = record
    Name: string;
    ClassText: string;
    Line: Integer;
  end;

  TTyLfmFields = array of TTyLfmField;

function PatchLfm(const AOriginal, ABefore, AAfter: string): string; overload;
function LfmWithoutComputed(const AText, AWritten: string;
  const AComputed: TStringArray): string;
function PatchLfm(const AOriginal, ABefore, AAfter: string;
  const AComputed: TStringArray;
  const AKept: string = ''): string; overload;
function LfmFields(const AText: string): TTyLfmFields;
function LfmRoot(const AText: string; out AName, AClassText: string): Boolean;
function LfmLineOf(const AText, AName: string): Integer;
function LfmWithClass(const AText, AName, AClassText: string): string;

implementation

uses
  Contnrs, StrUtils;

type
  TTyLfmProperty = record
    Name: string;
    Raw: string;
  end;

  TTyLfmNode = class
  public
    Header: string;
    Footer: string;
    Keyword: string;
    Name: string;
    ClassText: string;
    Line: Integer;
    Properties: array of TTyLfmProperty;
    Children: TFPObjectList;
    constructor Create;
    destructor Destroy; override;
    function Child(const AName: string): TTyLfmNode;
    function IndexOf(const AName: string): Integer;
    function Text: string;
    procedure DeleteAt(AIndex: Integer);
    procedure InsertAt(AIndex: Integer; const AProperty: TTyLfmProperty);
  end;

  TTyLfmReader = class
  private
    FLine: Integer;
    FPosition: Integer;
    FText: string;
    function AtLineEnd: Boolean;
    function LineAt(APosition: Integer): string;
    function ReadLine: string;
    function SkipValue(APosition: Integer): Integer;
    function ValueEnd(APosition: Integer; out AEnd: Integer): Boolean;
  public
    constructor Create(const AText: string);
    function ReadNode(ADepth: Integer): TTyLfmNode;
  end;

constructor TTyLfmNode.Create;
begin
  inherited Create;
  Children := TFPObjectList.Create(True);
end;

destructor TTyLfmNode.Destroy;
begin
  Children.Free;
  inherited Destroy;
end;

function TTyLfmNode.Child(const AName: string): TTyLfmNode;
var
  Index: Integer;
begin
  for Index := 0 to Children.Count - 1 do
  begin
    Result := TTyLfmNode(Children[Index]);
    if SameText(Result.Name, AName) then
      Exit;
  end;
  Result := nil;
end;

function TTyLfmNode.IndexOf(const AName: string): Integer;
begin
  for Result := 0 to High(Properties) do
    if SameText(Properties[Result].Name, AName) then
      Exit;
  Result := -1;
end;

function TTyLfmNode.Text: string;
var
  Index: Integer;
begin
  Result := Header;
  for Index := 0 to High(Properties) do
    Result := Result + Properties[Index].Raw;
  for Index := 0 to Children.Count - 1 do
    Result := Result + TTyLfmNode(Children[Index]).Text;
  Result := Result + Footer;
end;

procedure TTyLfmNode.DeleteAt(AIndex: Integer);
var
  Index: Integer;
begin
  for Index := AIndex to High(Properties) - 1 do
    Properties[Index] := Properties[Index + 1];
  SetLength(Properties, Length(Properties) - 1);
end;

procedure TTyLfmNode.InsertAt(AIndex: Integer;
  const AProperty: TTyLfmProperty);
var
  Index: Integer;
begin
  SetLength(Properties, Length(Properties) + 1);
  for Index := High(Properties) downto AIndex + 1 do
    Properties[Index] := Properties[Index - 1];
  Properties[AIndex] := AProperty;
end;

function ReadHeader(const ALine: string; out AKeyword, AName,
  AClassText: string): Boolean;
var
  Colon, Cut: Integer;
  Line: string;
begin
  AName := '';
  AClassText := '';
  Result := False;
  Line := Trim(ALine);
  Cut := Pos(' ', Line);
  AKeyword := LowerCase(Copy(Line, 1, Cut - 1));
  if (AKeyword <> 'object') and (AKeyword <> 'inherited') and
    (AKeyword <> 'inline') then
    Exit;
  Delete(Line, 1, Cut);
  Colon := Pos(':', Line);
  if Colon > 0 then
    AName := Trim(Copy(Line, 1, Colon - 1));
  AClassText := Trim(Copy(Line, Colon + 1, MaxInt));
  Cut := Pos(' ', AClassText);
  if Cut > 0 then
    AClassText := Copy(AClassText, 1, Cut - 1);
  Cut := LastDelimiter('/', AClassText);
  if Cut > 0 then
    Delete(AClassText, 1, Cut);
  Result := AClassText <> '';
end;

constructor TTyLfmReader.Create(const AText: string);
begin
  inherited Create;
  FText := AText;
  FPosition := 1;
  FLine := 1;
end;

function TTyLfmReader.AtLineEnd: Boolean;
begin
  Result := FPosition > Length(FText);
end;

function TTyLfmReader.LineAt(APosition: Integer): string;
var
  Stop: Integer;
begin
  Stop := APosition;
  while (Stop <= Length(FText)) and (FText[Stop] <> #10) do
    Inc(Stop);
  Result := Copy(FText, APosition, Stop - APosition + 1);
end;

function TTyLfmReader.ReadLine: string;
begin
  Result := LineAt(FPosition);
  Inc(FPosition, Length(Result));
  Inc(FLine);
end;

function TTyLfmReader.SkipValue(APosition: Integer): Integer;
begin
  Result := APosition;
  while (Result <= Length(FText)) and (FText[Result] in [' ', #9, #10, #13]) do
    Inc(Result);
end;

function TTyLfmReader.ValueEnd(APosition: Integer;
  out AEnd: Integer): Boolean;
var
  Depth: Integer;
  Last: Integer;

  procedure SkipText;
  begin
    Inc(AEnd);
    while (AEnd <= Length(FText)) and (FText[AEnd] <> '''') do
      Inc(AEnd);
    Inc(AEnd);
  end;

begin
  Result := False;
  AEnd := SkipValue(APosition);
  if AEnd > Length(FText) then
    Exit;
  case FText[AEnd] of
    '''', '#':
      while AEnd <= Length(FText) do
      begin
        while (AEnd <= Length(FText)) and (FText[AEnd] in ['''', '#']) do
          if FText[AEnd] = '''' then
            SkipText
          else
          begin
            Inc(AEnd);
            while (AEnd <= Length(FText)) and
              (FText[AEnd] in ['0'..'9', '$', 'A'..'F', 'a'..'f']) do
              Inc(AEnd);
          end;
        Last := AEnd;
        while (AEnd <= Length(FText)) and (FText[AEnd] in [' ', #9]) do
          Inc(AEnd);
        if (AEnd > Length(FText)) or (FText[AEnd] <> '+') then
        begin
          AEnd := Last;
          Break;
        end;
        AEnd := SkipValue(AEnd + 1);
      end;
    '(', '<', '{', '[':
      begin
        Depth := 0;
        repeat
          case FText[AEnd] of
            '(', '<', '{', '[': Inc(Depth);
            ')', '>', '}', ']': Dec(Depth);
            '''':
              begin
                SkipText;
                Continue;
              end;
          end;
          Inc(AEnd);
        until (Depth = 0) or (AEnd > Length(FText));
        if Depth <> 0 then
          Exit;
      end;
  end;
  while (AEnd <= Length(FText)) and (FText[AEnd] <> #10) do
    Inc(AEnd);
  Inc(AEnd);
  Result := True;
end;

function TTyLfmReader.ReadNode(ADepth: Integer): TTyLfmNode;
var
  ClassText, Keyword, Line, Name: string;
  Equal, Index, Stop: Integer;
  Inner: TTyLfmNode;
  Entry: TTyLfmProperty;
begin
  Result := nil;
  if AtLineEnd or not ReadHeader(LineAt(FPosition), Keyword, Name,
    ClassText) then
    Exit;
  Result := TTyLfmNode.Create;
  Result.Keyword := Keyword;
  Result.Name := Name;
  Result.ClassText := ClassText;
  Result.Line := FLine;
  Result.Header := ReadLine;
  while not AtLineEnd do
  begin
    Line := Trim(LineAt(FPosition));
    if SameText(Line, 'end') then
    begin
      Result.Footer := ReadLine;
      Exit;
    end;
    if ReadHeader(Line, Keyword, Name, ClassText) then
    begin
      Inner := ReadNode(ADepth + 1);
      if not Assigned(Inner) then
        Break;
      Result.Children.Add(Inner);
      Continue;
    end;
    Equal := Pos('=', Line);
    if Equal < 2 then
      Break;
    Entry.Name := Trim(Copy(Line, 1, Equal - 1));
    if not ValueEnd(FPosition + Pos('=', LineAt(FPosition)), Stop) then
      Break;
    Entry.Raw := Copy(FText, FPosition, Stop - FPosition);
    for Index := FPosition to Stop - 1 do
      if (Index <= Length(FText)) and (FText[Index] = #10) then
        Inc(FLine);
    FPosition := Stop;
    SetLength(Result.Properties, Length(Result.Properties) + 1);
    Result.Properties[High(Result.Properties)] := Entry;
  end;
  FreeAndNil(Result);
end;

function ParseLfm(const AText: string): TTyLfmNode;
var
  Reader: TTyLfmReader;
begin
  Reader := TTyLfmReader.Create(AText);
  try
    Result := Reader.ReadNode(0);
  finally
    Reader.Free;
  end;
end;

function IsComputed(const AName: string;
  const AComputed: TStringArray): Boolean;
var
  Name: string;
begin
  for Name in AComputed do
    if SameText(Name, AName) then
      Exit(True);
  Result := False;
end;

function NodeNamed(ANode: TTyLfmNode; const AName: string): TTyLfmNode;
var
  Index: Integer;
begin
  if SameText(ANode.Name, AName) then
    Exit(ANode);
  for Index := 0 to ANode.Children.Count - 1 do
  begin
    Result := NodeNamed(TTyLfmNode(ANode.Children[Index]), AName);
    if Assigned(Result) then
      Exit;
  end;
  Result := nil;
end;

procedure DropComputed(ANode, AWritten: TTyLfmNode;
  const AComputed: TStringArray; const AKept: string);
var
  Index: Integer;
  Written: TTyLfmNode;
begin
  Written := NodeNamed(AWritten, ANode.Name);
  for Index := High(ANode.Properties) downto 0 do
    if IsComputed(ANode.Properties[Index].Name, AComputed) and
      ((AKept = '') or (Pos(Trim(ANode.Properties[Index].Raw), AKept) = 0)) and
      (not Assigned(Written) or
      (Written.IndexOf(ANode.Properties[Index].Name) < 0)) then
      ANode.DeleteAt(Index);
  for Index := 0 to ANode.Children.Count - 1 do
    DropComputed(TTyLfmNode(ANode.Children[Index]), AWritten, AComputed,
      AKept);
end;

procedure PatchNode(ATarget, ABefore, AAfter, AWritten: TTyLfmNode;
  const AComputed: TStringArray; const AKept: string);
var
  Index, Known, Place, Previous: Integer;
  Inner, Kept, Old: TTyLfmNode;
  Order: TFPObjectList;
  Reader: TTyLfmReader;
begin
  if (ABefore.Keyword <> AAfter.Keyword) or (ABefore.Name <> AAfter.Name) or
    (ABefore.ClassText <> AAfter.ClassText) then
  begin
    ATarget.Header := AAfter.Header;
    ATarget.Name := AAfter.Name;
  end;
  for Index := 0 to High(ABefore.Properties) do
    if (AAfter.IndexOf(ABefore.Properties[Index].Name) < 0) and
      not IsComputed(ABefore.Properties[Index].Name, AComputed) then
    begin
      Place := ATarget.IndexOf(ABefore.Properties[Index].Name);
      if Place >= 0 then
        ATarget.DeleteAt(Place);
    end;
  for Index := 0 to High(AAfter.Properties) do
  begin
    if IsComputed(AAfter.Properties[Index].Name, AComputed) then
      Continue;
    Known := ABefore.IndexOf(AAfter.Properties[Index].Name);
    if (Known >= 0) and
      (ABefore.Properties[Known].Raw = AAfter.Properties[Index].Raw) then
      Continue;
    Place := ATarget.IndexOf(AAfter.Properties[Index].Name);
    if Place >= 0 then
    begin
      ATarget.Properties[Place].Raw := AAfter.Properties[Index].Raw;
      Continue;
    end;
    Previous := Index - 1;
    while (Previous >= 0) and
      (ATarget.IndexOf(AAfter.Properties[Previous].Name) < 0) do
      Dec(Previous);
    Place := 0;
    if Previous >= 0 then
      Place := ATarget.IndexOf(AAfter.Properties[Previous].Name) + 1;
    ATarget.InsertAt(Place, AAfter.Properties[Index]);
  end;
  Order := TFPObjectList.Create(False);
  try
    for Index := 0 to AAfter.Children.Count - 1 do
    begin
      Inner := TTyLfmNode(AAfter.Children[Index]);
      Kept := ATarget.Child(Inner.Name);
      Old := ABefore.Child(Inner.Name);
      if (Inner.Name <> '') and Assigned(Kept) and Assigned(Old) then
      begin
        PatchNode(Kept, Old, Inner, AWritten, AComputed, AKept);
        Order.Add(Kept);
        Continue;
      end;
      Reader := TTyLfmReader.Create(Inner.Text);
      try
        Order.Add(Reader.ReadNode(0));
        DropComputed(TTyLfmNode(Order.Last), AWritten, AComputed, AKept);
      finally
        Reader.Free;
      end;
    end;
    ATarget.Children.OwnsObjects := False;
    for Index := 0 to ATarget.Children.Count - 1 do
      if Order.IndexOf(ATarget.Children[Index]) < 0 then
        ATarget.Children[Index].Free;
    ATarget.Children.Clear;
    ATarget.Children.OwnsObjects := True;
    for Index := 0 to Order.Count - 1 do
      ATarget.Children.Add(Order[Index]);
  finally
    Order.Free;
  end;
end;

function WithLineEnds(const AText, ALineEnd: string): string;
begin
  Result := StringReplace(AText, #13#10, #10, [rfReplaceAll]);
  if ALineEnd <> #10 then
    Result := StringReplace(Result, #10, ALineEnd, [rfReplaceAll]);
end;

function PatchLfm(const AOriginal, ABefore, AAfter: string): string;
begin
  Result := PatchLfm(AOriginal, ABefore, AAfter, nil);
end;

function PatchLfm(const AOriginal, ABefore, AAfter: string;
  const AComputed: TStringArray; const AKept: string): string;
var
  After, Before, Target, Written: TTyLfmNode;
  LineEnd: string;
begin
  LineEnd := #10;
  if (Pos(#10, AOriginal) = 0) or (Pos(#13#10, AOriginal) > 0) then
    LineEnd := #13#10;
  Result := WithLineEnds(AAfter, LineEnd);
  Target := ParseLfm(AOriginal);
  Written := ParseLfm(AOriginal);
  Before := ParseLfm(WithLineEnds(ABefore, LineEnd));
  After := ParseLfm(Result);
  try
    if not Assigned(Target) or not Assigned(Before) or
      not Assigned(After) then
      Exit;
    PatchNode(Target, Before, After, Written, AComputed, AKept);
    Result := Target.Text;
  finally
    After.Free;
    Before.Free;
    Target.Free;
    Written.Free;
  end;
end;

function LfmWithoutComputed(const AText, AWritten: string;
  const AComputed: TStringArray): string;
var
  Node, Written: TTyLfmNode;
  Reader: TTyLfmReader;
begin
  Result := '';
  Written := ParseLfm(AWritten);
  if not Assigned(Written) then
    Exit(AText);
  Reader := TTyLfmReader.Create(AText);
  try
    repeat
      Node := Reader.ReadNode(0);
      if not Assigned(Node) then
        Break;
      try
        DropComputed(Node, Written, AComputed, '');
        Result := Result + Node.Text;
      finally
        Node.Free;
      end;
    until False;
    if not Reader.AtLineEnd then
      Result := AText;
  finally
    Reader.Free;
    Written.Free;
  end;
end;

function LfmFields(const AText: string): TTyLfmFields;
var
  Root: TTyLfmNode;

  procedure Collect(ANode: TTyLfmNode);
  var
    Index: Integer;
    Inner: TTyLfmNode;
  begin
    for Index := 0 to ANode.Children.Count - 1 do
    begin
      Inner := TTyLfmNode(ANode.Children[Index]);
      if (Inner.Name <> '') and (Inner.Keyword <> 'inherited') then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)].Name := Inner.Name;
        Result[High(Result)].ClassText := Inner.ClassText;
        Result[High(Result)].Line := Inner.Line;
      end;
      if Inner.Keyword <> 'inline' then
        Collect(Inner);
    end;
  end;

begin
  Result := nil;
  Root := ParseLfm(AText);
  if not Assigned(Root) then
    Exit;
  try
    Collect(Root);
  finally
    Root.Free;
  end;
end;

function LfmRoot(const AText: string; out AName,
  AClassText: string): Boolean;
var
  Keyword: string;
begin
  Result := ReadHeader(Copy(AText, 1, Pos(#10, AText + #10) - 1), Keyword,
    AName, AClassText);
end;

function LfmLineOf(const AText, AName: string): Integer;
var
  Root: TTyLfmNode;

  function Seek(ANode: TTyLfmNode): Integer;
  var
    Index: Integer;
  begin
    if SameText(ANode.Name, AName) then
      Exit(ANode.Line);
    Result := 0;
    for Index := 0 to ANode.Children.Count - 1 do
    begin
      Result := Seek(TTyLfmNode(ANode.Children[Index]));
      if Result > 0 then
        Exit;
    end;
  end;

begin
  Result := 0;
  Root := ParseLfm(AText);
  if not Assigned(Root) then
    Exit;
  try
    Result := Seek(Root);
  finally
    Root.Free;
  end;
end;

function LfmWithClass(const AText, AName, AClassText: string): string;
var
  From, Line, LineEnd: Integer;
  Keyword, Name, OldClass: string;
begin
  Result := AText;
  Line := LfmLineOf(AText, AName);
  if Line <= 0 then
    Exit;
  From := 1;
  while Line > 1 do
  begin
    From := PosEx(#10, AText, From) + 1;
    Dec(Line);
  end;
  LineEnd := PosEx(#10, AText + #10, From);
  if not ReadHeader(TrimRight(Copy(AText, From, LineEnd - From)), Keyword,
    Name, OldClass) then
    Exit;
  From := RPosEx(OldClass, AText, LineEnd - 1);
  Result := Copy(AText, 1, From - 1) + AClassText +
    Copy(AText, From + Length(OldClass), MaxInt);
end;

end.
