unit tyfpcode.worker.hints;

{$mode objfpc}{$H+}

interface

uses
  CodeCache, CodeTree, FindDeclarationTool, IdentCompletionTool,
  tyfpcode.lang.protocol;

const
  LongestDeclaration = 160;

function DeclarationOf(ATool: TFindDeclarationTool;
  ANode: TCodeTreeNode): string;
function ItemDeclaration(AItem: TIdentifierListItem): string;
function ItemTakesParameters(AItem: TIdentifierListItem): Boolean;
function RoutineOf(AItem: TCodeContextInfoItem): string;
function CommentsAt(ACode: TCodeBuffer; AX, AY: Integer): string;
function Spaced(const AText: string): string;

implementation

uses
  Classes, SysUtils, CodeAtom, CodeToolManager, CustomCodeTool,
  PascalParserTool, BasicCodeTools;

const
  HeadParts = [phpWithVarModifiers, phpWithParameterNames,
    phpWithDefaultValues, phpWithResultType];
  ClassLikes = [ctnClass, ctnObject, ctnClassInterface, ctnDispinterface,
    ctnClassHelper, ctnRecordHelper, ctnTypeHelper, ctnObjCClass,
    ctnObjCProtocol, ctnObjCCategory, ctnCPPClass];

function Spaced(const AText: string): string;
var
  Index: Integer;
  Quoted: Boolean;
begin
  Result := '';
  Quoted := False;
  for Index := 1 to Length(AText) do
  begin
    if AText[Index] in [#9, #10, #13] then
    begin
      if (Result <> '') and not (Result[Length(Result)] in [' ', '.']) then
        Result := Result + ' ';
      Continue;
    end;
    if not Quoted and (AText[Index] = ' ') and (Result <> '') and
      (Result[Length(Result)] in ['.', ' ']) then
      Continue;
    if AText[Index] = '''' then
      Quoted := not Quoted;
    if not Quoted and (AText[Index] = '=') and (Index > 1) and
      not (AText[Index - 1] in [' ', ':', '<', '>']) then
      Result := Result + ' ';
    Result := Result + AText[Index];
    if not Quoted and (Index < Length(AText)) and
      (AText[Index] in [',', ';', ':', '=']) and
      not (AText[Index + 1] in [' ', '=', #9, #10, #13]) then
      Result := Result + ' ';
  end;
  Result := Trim(Result);
end;

function Cut(const AText: string): string;
begin
  Result := AText;
  if Length(Result) <= LongestDeclaration then
    Exit;
  SetLength(Result, LongestDeclaration);
  while (Result <> '') and (Ord(Result[Length(Result)]) and $C0 = $80) do
    SetLength(Result, Length(Result) - 1);
  Result := Result + ' ...';
end;

function TypeText(ATool: TFindDeclarationTool; ANode: TCodeTreeNode):
  string;
var
  Ancestors: TCodeTreeNode;
begin
  Result := '';
  if ANode = nil then
    Exit;
  if ANode.Desc = ctnRecordType then
    Exit('record');
  if not (ANode.Desc in ClassLikes) then
    Exit(ATool.ExtractNode(ANode, []));
  Result := NodeDescriptionAsString(ANode.Desc);
  case ANode.Desc of
    ctnClass: Result := 'class';
    ctnObject: Result := 'object';
    ctnClassInterface: Result := 'interface';
    ctnClassHelper: Result := 'class helper';
    ctnRecordHelper: Result := 'record helper';
    ctnTypeHelper: Result := 'type helper';
  end;
  ATool.BuildSubTree(ANode);
  Ancestors := ATool.FindInheritanceNode(ANode);
  if Ancestors <> nil then
    Result := Result + ATool.ExtractNode(Ancestors, []);
end;

function DeclarationOf(ATool: TFindDeclarationTool;
  ANode: TCodeTreeNode): string;
var
  Kind: TCodeTreeNode;
begin
  Result := '';
  if (ATool = nil) or (ANode = nil) then
    Exit;
  try
    case ANode.Desc of
      ctnProcedure:
        Result := ATool.ExtractProcHead(ANode, HeadParts +
          [phpWithoutClassName, phpWithoutName, phpWithoutSemicolon]);
      ctnProperty, ctnGlobalProperty:
        Result := ATool.ExtractProperty(ANode, HeadParts +
          [phpWithoutName, phpWithoutSemicolon]);
      ctnVarDefinition:
        begin
          Kind := ATool.FindTypeNodeOfDefinition(ANode);
          if Kind <> nil then
            Result := ':' + TypeText(ATool, Kind);
        end;
      ctnTypeDefinition, ctnGenericType:
        Result := '=' + TypeText(ATool,
          ATool.FindTypeNodeOfDefinition(ANode));
      ctnConstDefinition:
        Result := ATool.ExtractCode(ANode.StartPos +
          GetIdentLen(@ATool.Src[ANode.StartPos]), ANode.EndPos, []);
      ctnEnumIdentifier:
        if (ANode.Parent <> nil) and (ANode.Parent.Parent <> nil) and
          (ANode.Parent.Parent.Desc = ctnTypeDefinition) then
          Result := ':' + ATool.ExtractDefinitionName(ANode.Parent.Parent);
    end;
  except
    on E: ECodeToolError do
      Result := '';
  end;
  Result := Cut(Spaced(Result));
  while (Result <> '') and (Result[Length(Result)] in [';', ' ']) do
    SetLength(Result, Length(Result) - 1);
end;

function ItemDeclaration(AItem: TIdentifierListItem): string;
begin
  Result := '';
  try
    if AItem.Node <> nil then
      Exit(DeclarationOf(AItem.Tool, AItem.Node));
    if AItem.GetDesc <> ctnProcedure then
      Exit;
    Result := AItem.ParamNameList;
    if Result <> '' then
      Result := '(' + Result + ')';
    if AItem.IsFunction and (AItem.ResultType <> '') then
      Result := Result + ':' + AItem.ResultType;
    Result := Cut(Spaced(Result));
  except
    on E: ECodeToolError do
      Result := '';
  end;
end;

function ItemTakesParameters(AItem: TIdentifierListItem): Boolean;
begin
  Result := False;
  try
    if AItem.GetDesc <> ctnProcedure then
      Exit;
    if AItem.Node = nil then
      Result := AItem.ParamNameList <> ''
    else
      Result := AItem.IsProcNodeWithParams;
  except
    on E: ECodeToolError do
      Result := False;
  end;
end;

function IndexedType(ATool: TFindDeclarationTool; ANode: TCodeTreeNode):
  string;
var
  Expression: TExpressionType;
  Params: TFindDeclarationParams;
begin
  Result := '';
  Params := TFindDeclarationParams.Create(ATool, ANode);
  try
    Expression := ATool.ConvertNodeToExpressionType(ANode, Params);
    if (Expression.Desc <> xtContext) or
      (Expression.Context.Node = nil) then
      Exit;
    case Expression.Context.Node.Desc of
      ctnProcedureType:
        Result := Expression.Context.Tool.ExtractProcHead(
          Expression.Context.Node, HeadParts);
      ctnOpenArrayType, ctnRangedArrayType:
        Result := Expression.Context.Tool.ExtractArrayRanges(
          Expression.Context.Node, []);
    end;
  finally
    Params.Free;
  end;
end;

function RoutineOf(AItem: TCodeContextInfoItem): string;
var
  Node: TCodeTreeNode;
  Tool: TFindDeclarationTool;
  Kind: string;
begin
  Result := '';
  Node := AItem.Expr.Context.Node;
  Tool := AItem.Expr.Context.Tool;
  try
    if Node = nil then
    begin
      if AItem.Params = nil then
        Exit;
      Result := AItem.ProcName + '(' + AItem.Params.DelimitedText + ')';
      if AItem.ResultType <> '' then
        Result := Result + ':' + AItem.ResultType;
    end
    else
      case Node.Desc of
        ctnProcedure:
          Result := Tool.ExtractProcHead(Node, HeadParts +
            [phpWithoutSemicolon]);
        ctnProperty:
          if Tool.PropertyNodeHasParamList(Node) then
            Result := Tool.ExtractProperty(Node, HeadParts)
          else
          begin
            Kind := IndexedType(Tool, Node);
            if Kind <> '' then
              Result := Tool.ExtractPropName(Node, False) + Kind;
          end;
        ctnVarDefinition:
          begin
            Kind := IndexedType(Tool, Node);
            if Kind <> '' then
              Result := Tool.ExtractDefinitionName(Node) + Kind;
          end;
      end;
  except
    on E: ECodeToolError do
      Result := '';
  end;
  Result := Spaced(Result);
  while (Result <> '') and (Result[Length(Result)] in [';', ' ']) do
    SetLength(Result, Length(Result) - 1);
end;

function WithoutMarks(const AComment: string): string;
var
  Index: Integer;
  Lines: TStringList;
begin
  Result := AComment;
  if Copy(Result, 1, 2) = '//' then
    Delete(Result, 1, 2)
  else if Copy(Result, 1, 2) = '(*' then
    Result := Copy(Result, 3, Length(Result) - 4)
  else if Copy(Result, 1, 1) = '{' then
    Result := Copy(Result, 2, Length(Result) - 2);
  while (Result <> '') and (Result[1] in ['<', '/', '*', '-', '=']) do
    Delete(Result, 1, 1);
  Lines := TStringList.Create;
  try
    Lines.Text := Result;
    for Index := 0 to Lines.Count - 1 do
      Lines[Index] := Trim(Lines[Index]);
    Lines.LineBreak := #10;
    Result := Trim(Lines.Text);
  finally
    Lines.Free;
  end;
end;

function CommentsAt(ACode: TCodeBuffer; AX, AY: Integer): string;
var
  Index, Start, Stop: Integer;
  Part: string;
  Place: PCodeXYPosition;
  Places: TFPList;
begin
  Result := '';
  Places := nil;
  if not CodeToolBoss.GetPasDocComments(ACode, AX, AY, Places) or
    (Places = nil) then
    Exit;
  try
    for Index := 0 to Places.Count - 1 do
    begin
      Place := PCodeXYPosition(Places[Index]);
      Place^.Code.LineColToPosition(Place^.Y, Place^.X, Start);
      if Start < 1 then
        Continue;
      Stop := FindCommentEnd(Place^.Code.Source, Start,
        CodeToolBoss.GetNestedCommentsFlagForFile(Place^.Code.Filename));
      Part := WithoutMarks(Trim(Copy(Place^.Code.Source, Start,
        Stop - Start)));
      if Part = '' then
        Continue;
      if Result <> '' then
        Result := Result + #10;
      Result := Result + Part;
    end;
  finally
    FreeListOfPCodeXYPosition(Places);
  end;
end;

end.
