unit tyfpcode.worker.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.context, tyfpcode.lang.protocol,
  tyfpcode.worker.mirrors;

const
  WorkerCompletionCap = 500;
  WorkerNoMirror = 'the worker holds no mirror for ';
  WorkerNotAnIdentifier = 'there is no identifier at that position';
  WorkerNothingToComplete = 'there is nothing to complete at that position';
  WorkerNoRoutine = 'there is no routine at that position';
  WorkerUnitUsedFormat = '%s is in the uses clause already';
  WorkerNoUsesClause = 'the unit could not be added to the uses clause';
  WorkerNotInitialised = 'the worker has no analysis context';

type
  TTyWorkerEngine = class
  private
    FContext: TTyAnalysisContext;
    FInitialised: Boolean;
    FMirrors: TTyMirrorSet;
    function ResolveMirror(const ARequest: TTyLangRequest;
      out ABuffer: Pointer; out AVersion: Int64;
      var AResponse: TTyLangResponse): Boolean;
    function InBytes(const ARequest: TTyLangRequest): TTyLangRequest;
    procedure InstallContext;
    procedure AnswerCompletion(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerDefinition(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerSignature(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerHover(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerCompleteCode(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerJump(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerUnits(var AResponse: TTyLangResponse);
    procedure AnswerAddUnit(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure KeepLineEnds(const ASource: string);
    procedure AnswerDiagnostics(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerOutline(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerReferences(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerRename(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
  public
    constructor Create;
    destructor Destroy; override;
    function Initialise(const AContext: TTyAnalysisContext;
      out AReason: string): Boolean;
    function Handle(const ARequest: TTyLangRequest): TTyLangResponse;
    property Initialised: Boolean read FInitialised;
  end;

implementation

uses
  CodeCache, CodeToolManager, CodeToolsConfig, CodeTree, CodeAtom,
  CustomCodeTool, PascalParserTool, FindDeclarationTool, IdentCompletionTool,
  DefineTemplates, AVL_Tree, AvgLvlTree, LazFileUtils, tyfpcode.lang.match,
  tyfpcode.worker.columns, tyfpcode.worker.hints;

constructor TTyWorkerEngine.Create;
begin
  inherited Create;
  FMirrors := TTyMirrorSet.Create;
end;

destructor TTyWorkerEngine.Destroy;
begin
  FMirrors.Free;
  inherited Destroy;
end;

procedure TTyWorkerEngine.InstallContext;
var
  Directories: TStringList;
  Index: Integer;
  Defines: TStringList;
  DefineIndex: Integer;
  Template: TDefineTemplate;
  Child: TDefineTemplate;
begin
  Directories := TStringList.Create;
  Defines := TStringList.Create;
  try
    Directories.Delimiter := AnalysisContextPathSeparator;
    Directories.StrictDelimiter := True;
    Directories.DelimitedText := FContext.SourceDirectories;
    if Directories.IndexOf(FContext.ProjectRoot) < 0 then
      Directories.Add(FContext.ProjectRoot);

    Defines.Delimiter := AnalysisContextPathSeparator;
    Defines.StrictDelimiter := True;
    Defines.DelimitedText := FContext.Defines;

    for Index := 0 to Directories.Count - 1 do
    begin
      if Directories[Index] = '' then
        Continue;
      Template := TDefineTemplate.Create('tyfpcode' + IntToStr(Index),
        'TyFPCode analysis context', '', Directories[Index], da_Directory);

      Child := TDefineTemplate.Create('units', 'unit paths',
        UnitPathMacroName,
        UnitPathMacro + AnalysisContextPathSeparator + FContext.UnitPaths,
        da_Define);
      Template.AddChild(Child);

      Child := TDefineTemplate.Create('includes', 'include paths',
        IncludePathMacroName,
        IncludePathMacro + AnalysisContextPathSeparator +
        FContext.IncludePaths, da_Define);
      Template.AddChild(Child);

      for DefineIndex := 0 to Defines.Count - 1 do
      begin
        if Defines[DefineIndex] = '' then
          Continue;
        Child := TDefineTemplate.Create(Defines[DefineIndex],
          Defines[DefineIndex], Defines[DefineIndex], '1', da_Define);
        Template.AddChild(Child);
      end;

      CodeToolBoss.DefineTree.Add(Template);
    end;
  finally
    Defines.Free;
    Directories.Free;
  end;
end;

function TrialFileOfThisWorker: string;
begin
  Result := Format('%styfpcode-trial-%d.pas', [IncludeTrailingPathDelimiter(
    GetTempDir(False)), GetProcessID]);
end;

function TTyWorkerEngine.Initialise(const AContext: TTyAnalysisContext;
  out AReason: string): Boolean;
var
  Options: TCodeToolsOptions;
begin
  AReason := '';
  FContext := AContext;
  if not FContext.IsComplete(AReason) then
    Exit(False);

  Options := TCodeToolsOptions.Create;
  try
    Options.InitWithEnvironmentVariables;
    Options.FPCPath := FContext.CompilerPath;
    if FContext.FpcSourceDirectory <> '' then
      Options.FPCSrcDir := FContext.FpcSourceDirectory;
    if FContext.LazarusDirectory <> '' then
      Options.LazarusSrcDir := FContext.LazarusDirectory;
    if FContext.TargetOs <> '' then
      Options.TargetOS := FContext.TargetOs;
    if FContext.TargetCpu <> '' then
      Options.TargetProcessor := FContext.TargetCpu;
    Options.TestPascalFile := TrialFileOfThisWorker;
    try
      CodeToolBoss.Init(Options);
    except
      on E: Exception do
      begin
        AReason := 'CodeTools could not be initialised: ' + E.Message;
        Exit(False);
      end;
    end;
  finally
    Options.Free;
  end;

  with CodeToolBoss.SourceChangeCache.BeautifyCodeOptions do
  begin
    ClassHeaderComments := False;
    ClassImplementationComments := False;
  end;
  InstallContext;
  FInitialised := True;
  Result := True;
end;

function TTyWorkerEngine.ResolveMirror(const ARequest: TTyLangRequest;
  out ABuffer: Pointer; out AVersion: Int64;
  var AResponse: TTyLangResponse): Boolean;
var
  Buffer: TCodeBuffer;
begin
  ABuffer := nil;
  AVersion := 0;
  if not FInitialised then
  begin
    AResponse.Outcome := loContextIncomplete;
    AResponse.Reason := WorkerNotInitialised;
    Exit(False);
  end;
  Result := FMirrors.BufferFor(ARequest.Path, Buffer, AVersion);
  if not Result then
  begin
    AResponse.Outcome := loUnknown;
    AResponse.Reason := WorkerNoMirror + ARequest.Path;
    Exit(False);
  end;
  ABuffer := Buffer;
  AResponse.DocumentVersion := AVersion;
end;

procedure TTyWorkerEngine.AnswerCompletion(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Version: Int64;
  Index: Integer;
  Item: TIdentifierListItem;
  Kind: string;
  Match: TTyMatchKind;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  if not CodeToolBoss.GatherIdentifiers(TCodeBuffer(Buffer), ARequest.Column,
    ARequest.Line) then
  begin
    AResponse.Outcome := loUnknown;
    AResponse.Reason := CodeToolBoss.ErrorMessage;
    if AResponse.Reason = '' then
      AResponse.Reason := WorkerNotAnIdentifier;
    Exit;
  end;

  CodeToolBoss.IdentifierList.Prefix := '';
  for Match := High(TTyMatchKind) downto tmkMiddle do
    for Index := 0 to CodeToolBoss.IdentifierList.GetFilteredCount - 1 do
    begin
      Item := CodeToolBoss.IdentifierList.FilteredItems[Index];
      if MatchOf(Item.Identifier, ARequest.Prefix) <> Match then
        Continue;
      if Length(AResponse.Items) = WorkerCompletionCap then
      begin
        AResponse.Truncated := True;
        Break;
      end;
      Kind := '';
      if Item.GetDesc <> ctnNone then
        Kind := NodeDescriptionAsString(Item.GetDesc);
      AResponse.AddItem(Item.Identifier, Kind, '', 0, 0, Item.Level);
      with AResponse.Items[High(AResponse.Items)] do
      begin
        Declaration := ItemDeclaration(Item);
        TakesParameters := ItemTakesParameters(Item);
        Fit := Ord(icompIncompatible) - Ord(Item.Compatibility);
        if Item.Tool <> nil then
          Origin := ChangeFileExt(ExtractFileName(
            Item.Tool.MainFilename), '');
      end;
    end;
  if Length(AResponse.Items) = 0 then
    AResponse.Outcome := loEmpty
  else
    AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.AnswerDefinition(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Version: Int64;
  Target: TCodeBuffer;
  NewX, NewY, NewTopLine, BlockTop, BlockBottom: Integer;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  if not CodeToolBoss.FindDeclaration(TCodeBuffer(Buffer), ARequest.Column,
    ARequest.Line, Target, NewX, NewY, NewTopLine, BlockTop, BlockBottom) then
  begin
    AResponse.Reason := CodeToolBoss.ErrorMessage;
    if AResponse.Reason = '' then
      AResponse.Outcome := loEmpty
    else
      AResponse.Outcome := loUnknown;
    Exit;
  end;
  AResponse.AddItem(ExtractFileName(Target.Filename), '', Target.Filename,
    NewY, CharacterColumn(Target, NewY, NewX), 0);
  AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.AnswerSignature(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Contexts: TCodeContextInfo;
  Index: Integer;
  Known: TStringList;
  Routine: string;
  Start: TCodeXYPosition;
  Order: array of TCodeContextInfoItem;
  Version: Int64;

  procedure InSourceOrder(AContexts: TCodeContextInfo);
  var
    From, Place: Integer;
  begin
    SetLength(Order, AContexts.Count);
    for From := 0 to High(Order) do
    begin
      Place := From;
      while (Place > 0) and (AContexts[From].Expr.Context.Node <> nil) and
        (Order[Place - 1].Expr.Context.Tool =
        AContexts[From].Expr.Context.Tool) and
        (Order[Place - 1].Expr.Context.Node.StartPos >
        AContexts[From].Expr.Context.Node.StartPos) do
      begin
        Order[Place] := Order[Place - 1];
        Dec(Place);
      end;
      Order[Place] := AContexts[From];
    end;
  end;

begin
  Order := nil;
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  Contexts := nil;
  Known := TStringList.Create;
  try
    if not CodeToolBoss.FindCodeContext(TCodeBuffer(Buffer),
      ARequest.Column, ARequest.Line, Contexts) or (Contexts = nil) then
    begin
      AResponse.Outcome := loEmpty;
      Exit;
    end;
    Start := CleanCodeXYPosition;
    if Contexts.Tool <> nil then
      Contexts.Tool.CleanPosToCaret(Contexts.ProcNameAtom.EndPos, Start);
    InSourceOrder(Contexts);
    for Index := 0 to High(Order) do
    begin
      Routine := RoutineOf(Order[Index]);
      if (Routine = '') or (Known.IndexOf(Routine) >= 0) then
        Continue;
      Known.Add(Routine);
      AResponse.AddItem(Routine, '', '', Start.Y,
        CharacterColumn(Start.Code, Start.Y, Start.X),
        Contexts.ParameterIndex - 1);
    end;
  finally
    Known.Free;
    Contexts.Free;
  end;
  if Length(AResponse.Items) = 0 then
    AResponse.Outcome := loEmpty
  else
    AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.AnswerHover(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  BlockBottom, BlockTop, NewTopLine, NewX, NewY: Integer;
  Buffer: Pointer;
  Hint: string;
  Mark: Integer;
  Target: TCodeBuffer;
  Version: Int64;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  Hint := Trim(CodeToolBoss.FindSmartHint(TCodeBuffer(Buffer),
    ARequest.Column, ARequest.Line));
  Mark := LastDelimiter(#10#13, Hint);
  if Mark > 0 then
    Hint := Trim(Copy(Hint, 1, Mark))
  else if Pos('.pas(', Hint) + Pos('.pp(', Hint) + Pos('.inc(', Hint) > 0
    then
    Hint := '';
  if Hint = '' then
  begin
    AResponse.Outcome := loEmpty;
    Exit;
  end;
  AResponse.AddItem(Spaced(Hint), '', '', 0, 0, 0);
  if CodeToolBoss.FindDeclaration(TCodeBuffer(Buffer), ARequest.Column,
    ARequest.Line, Target, NewX, NewY, NewTopLine, BlockTop, BlockBottom)
    then
    with AResponse.Items[0] do
    begin
      Path := Target.Filename;
      Line := NewY;
      Column := CharacterColumn(Target, NewY, NewX);
      Detail := CommentsAt(Target, NewX, NewY);
    end;
  AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.KeepLineEnds(const ASource: string);
begin
  with CodeToolBoss.SourceChangeCache.BeautifyCodeOptions do
    if Pos(#13#10, ASource) > 0 then
      LineEnd := #13#10
    else
      LineEnd := #10;
end;

procedure TTyWorkerEngine.AnswerUnits(var AResponse: TTyLangResponse);
var
  Folder, Path: string;
  Folders: TStringList;
  Index: Integer;
  Item: PStringToStringItem;
  Units: TStringToStringTree;
  UnitSet: TFPCUnitSetCache;
begin
  if not FInitialised then
  begin
    AResponse.Outcome := loContextIncomplete;
    AResponse.Reason := WorkerNotInitialised;
    Exit;
  end;
  AResponse.Outcome := loEmpty;
  UnitSet := CodeToolBoss.GetUnitSetForDirectory(FContext.ProjectRoot);
  if not Assigned(UnitSet) then
    Exit;
  Units := UnitSet.GetUnitToSourceTree(True);
  if not Assigned(Units) then
    Exit;
  Folders := TStringList.Create;
  try
    Folders.Sorted := True;
    for Item in Units do
    begin
      if UnitSet.GetCompiledUnitFile(Item^.Name) = '' then
        Continue;
      Path := Item^.Value;
      if not FilenameIsAbsolute(Path) then
        Path := AppendPathDelim(UnitSet.FPCSourceDirectory) + Path;
      Folder := ExtractFileDir(Path);
      if not Folders.Find(Folder, Index) then
      begin
        Index := Folders.Add(Folder);
        AResponse.AddItem('', CodeToolBoss.GetIncludePathForDirectory(
          Folder), Folder, 0, 0, 0);
        Folders.Objects[Index] := TObject(PtrInt(High(AResponse.Items)));
      end;
      Index := PtrInt(Folders.Objects[Index]);
      if AResponse.Items[Index].Text <> '' then
        AResponse.Items[Index].Text := AResponse.Items[Index].Text +
          AnalysisContextPathSeparator;
      AResponse.Items[Index].Text := AResponse.Items[Index].Text +
        ExtractFileName(Path);
    end;
  finally
    Folders.Free;
  end;
  if Length(AResponse.Items) > 0 then
    AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.AnswerAddUnit(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Before, InterfaceUses, ImplementationUses: string;
  Buffer: Pointer;
  Code: TCodeBuffer;
  Done, ToInterface: Boolean;
  Place: Integer;
  Tool: TCodeTool;
  Version: Int64;

  function Uses_(const AClause: string): Boolean;
  begin
    Result := Pos(';' + LowerCase(ARequest.Prefix) + ';', ';' +
      LowerCase(AClause) + ';') > 0;
  end;

  function ClauseOf(ANode: TCodeTreeNode): string;
  var
    Names: TStrings;
  begin
    Result := '';
    if ANode = nil then
      Exit;
    Names := Tool.UsesSectionToUnitNames(ANode);
    try
      Names.Delimiter := ';';
      Names.StrictDelimiter := True;
      Result := Names.DelimitedText;
    finally
      Names.Free;
    end;
  end;

begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  Code := TCodeBuffer(Buffer);
  Before := Code.Source;
  KeepLineEnds(Before);
  AResponse.Outcome := loUnknown;
  try
    if not CodeToolBoss.Explore(Code, Tool, False, True) and
      (Tool = nil) then
    begin
      AResponse.Reason := CodeToolBoss.ErrorMessage;
      Exit;
    end;
    ToInterface := True;
    if (Tool.GetSourceType = ctnUnit) and
      (Tool.FindImplementationNode <> nil) then
    begin
      Code.LineColToPosition(ARequest.Line, ARequest.Column, Place);
      ToInterface := Place < Tool.FindImplementationNode.StartPos;
      if ARequest.Scope = OtherUsesSection then
        ToInterface := not ToInterface;
    end;
    InterfaceUses := ClauseOf(Tool.FindMainUsesNode);
    ImplementationUses := ClauseOf(Tool.FindImplementationUsesNode);
    if Uses_(InterfaceUses) or
      (Uses_(ImplementationUses) and not ToInterface) then
    begin
      AResponse.Outcome := loEmpty;
      AResponse.Reason := Format(WorkerUnitUsedFormat, [ARequest.Prefix]);
      Exit;
    end;
    if ToInterface then
      Done := CodeToolBoss.AddUnitToMainUsesSection(Code, ARequest.Prefix,
        '')
    else
      Done := CodeToolBoss.AddUnitToImplementationUsesSection(Code,
        ARequest.Prefix, '');
    if not Done or (Code.Source = Before) then
    begin
      AResponse.Reason := CodeToolBoss.ErrorMessage;
      if AResponse.Reason = '' then
        AResponse.Reason := WorkerNoUsesClause;
      Exit;
    end;
    AResponse.AddItem(Code.Source, '', ARequest.Path, 0, 0, 0);
    AResponse.Outcome := loOk;
  finally
    if Code.Source <> Before then
      Code.Source := Before;
  end;
end;

procedure TTyWorkerEngine.AnswerCompleteCode(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Before: string;
  BlockBottom, BlockTop, NewTopLine, NewX, NewY: Integer;
  Buffer: Pointer;
  Code, Target: TCodeBuffer;
  Done: Boolean;
  Version: Int64;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  Code := TCodeBuffer(Buffer);
  Before := Code.Source;
  KeepLineEnds(Before);
  try
    Done := CodeToolBoss.CompleteCode(Code, ARequest.Column, ARequest.Line,
      1, Target, NewX, NewY, NewTopLine, BlockTop, BlockBottom, False);
    if not Done then
    begin
      AResponse.Outcome := loUnknown;
      AResponse.Reason := CodeToolBoss.ErrorMessage;
      if AResponse.Reason = '' then
        AResponse.Reason := WorkerNothingToComplete;
      Exit;
    end;
    if (Target <> Code) or (Code.Source = Before) then
    begin
      AResponse.Outcome := loEmpty;
      Exit;
    end;
    AResponse.AddItem(Code.Source, '', ARequest.Path, NewY,
      CharacterColumn(Code, NewY, NewX), 0);
    AResponse.Outcome := loOk;
  finally
    if Code.Source <> Before then
      Code.Source := Before;
  end;
end;

procedure TTyWorkerEngine.AnswerJump(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  BlockBottom, BlockTop, NewTopLine, NewX, NewY: Integer;
  Buffer: Pointer;
  Revertable: Boolean;
  Target: TCodeBuffer;
  Version: Int64;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  if not CodeToolBoss.JumpToMethod(TCodeBuffer(Buffer), ARequest.Column,
    ARequest.Line, Target, NewX, NewY, NewTopLine, BlockTop, BlockBottom,
    Revertable) then
  begin
    AResponse.Outcome := loUnknown;
    AResponse.Reason := CodeToolBoss.ErrorMessage;
    if AResponse.Reason = '' then
      AResponse.Reason := WorkerNoRoutine;
    Exit;
  end;
  AResponse.AddItem(ExtractFileName(Target.Filename), '', Target.Filename,
    NewY, CharacterColumn(Target, NewY, NewX), 0);
  AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.AnswerDiagnostics(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Version: Int64;
  ErrorCode: TCodeBuffer;
  ErrorX, ErrorY, ErrorTopLine: Integer;
  ErrorText: string;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  if CodeToolBoss.CheckSyntax(TCodeBuffer(Buffer), ErrorCode, ErrorX, ErrorY,
    ErrorTopLine, ErrorText) then
  begin
    AResponse.Outcome := loEmpty;
    Exit;
  end;
  if ErrorCode = nil then
    AResponse.AddItem(ErrorText, 'Error', ARequest.Path, ErrorY,
      CharacterColumn(TCodeBuffer(Buffer), ErrorY, ErrorX), 0)
  else
    AResponse.AddItem(ErrorText, 'Error', ErrorCode.Filename, ErrorY,
      CharacterColumn(ErrorCode, ErrorY, ErrorX), 0);
  AResponse.Outcome := loOk;
end;

procedure TTyWorkerEngine.AnswerOutline(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Version: Int64;
  Tool: TCodeTool;
  Node: TCodeTreeNode;
  Depth: Integer;
  Line, Column: Integer;
  Position: TCodeXYPosition;
  Description: string;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  if not CodeToolBoss.Explore(TCodeBuffer(Buffer), Tool, False, False) then
  begin
    AResponse.Outcome := loUnknown;
    AResponse.Reason := CodeToolBoss.ErrorMessage;
    if AResponse.Reason = '' then
      AResponse.Reason := 'the unit could not be parsed';
    Exit;
  end;
  if (Tool = nil) or (Tool.Tree = nil) then
  begin
    AResponse.Outcome := loEmpty;
    Exit;
  end;

  Node := Tool.Tree.Root;
  while Node <> nil do
  begin
    Description := '';
    Depth := 0;
    if not Node.HasParentOfType(ctnParameterList) then
      case Node.Desc of
        ctnTypeDefinition:
          Description := Tool.ExtractDefinitionName(Node);
        ctnProcedure:
          Description := Tool.ExtractProcName(Node, []);
        ctnProperty:
          begin
            Description := Tool.ExtractPropName(Node, False);
            Depth := 1;
          end;
        ctnVarDefinition, ctnConstDefinition:
          if not Node.HasParentOfType(ctnProcedure) then
            Description := Tool.ExtractDefinitionName(Node);
      end;
    if (Description <> '') and
      Tool.CleanPosToCaret(Node.StartPos, Position) then
    begin
      Line := Position.Y;
      Column := CharacterColumn(Position.Code, Position.Y, Position.X);
      AResponse.AddItem(Description, NodeDescriptionAsString(Node.Desc),
        ARequest.Path, Line, Column, Depth);
    end;
    Node := Node.Next;
  end;
  if Length(AResponse.Items) = 0 then
    AResponse.Outcome := loEmpty
  else
    AResponse.Outcome := loOk;
end;

function IdentifierLengthAt(const ASource: string; ALine,
  AColumn: Integer): Integer;
var
  CurrentLine, Index, Start, Stop: Integer;

  function IsIdentifierChar(AChar: Char): Boolean;
  begin
    Result := ((AChar >= 'a') and (AChar <= 'z')) or
      ((AChar >= 'A') and (AChar <= 'Z')) or
      ((AChar >= '0') and (AChar <= '9')) or (AChar = '_');
  end;

begin
  Result := 0;
  CurrentLine := 1;
  Index := 1;
  while (Index <= Length(ASource)) and (CurrentLine < ALine) do
  begin
    if ASource[Index] = #10 then
      Inc(CurrentLine);
    Inc(Index);
  end;
  if CurrentLine <> ALine then
    Exit;
  Start := Index + AColumn - 1;
  if Start > Length(ASource) + 1 then
    Exit;
  if Start < 1 then
    Start := 1;
  Stop := Start;
  while (Start > Index) and IsIdentifierChar(ASource[Start - 1]) do
    Dec(Start);
  while (Stop <= Length(ASource)) and IsIdentifierChar(ASource[Stop]) do
    Inc(Stop);
  if (Start <= Length(ASource)) and IsIdentifierChar(ASource[Start]) then
    Result := Stop - Start;
end;

procedure TTyWorkerEngine.AnswerReferences(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Version: Int64;
  Target: TCodeBuffer;
  NewX, NewY, NewTopLine, BlockTop, BlockBottom: Integer;
  Files: TStringList;
  Positions: TAVLTree;
  Node: TAVLTreeNode;
  Position: PCodeXYPosition;
  Resolved: Boolean;
  UnresolvedReason: string;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  UnresolvedReason := '';
  Resolved := CodeToolBoss.FindDeclaration(TCodeBuffer(Buffer),
    ARequest.Column, ARequest.Line, Target, NewX, NewY, NewTopLine,
    BlockTop, BlockBottom);
  if not Resolved then
  begin
    UnresolvedReason := CodeToolBoss.ErrorMessage;
    if UnresolvedReason = '' then
      UnresolvedReason := WorkerNotAnIdentifier;
    Target := TCodeBuffer(Buffer);
    NewX := ARequest.Column;
    NewY := ARequest.Line;
  end;

  Files := TStringList.Create;
  Positions := nil;
  try
    Files.Delimiter := AnalysisContextPathSeparator;
    Files.StrictDelimiter := True;
    Files.DelimitedText := ARequest.Scope;
    AResponse.SearchedCount := Files.Count;
    if Files.Count = 0 then
    begin
      AResponse.Outcome := loEmpty;
      Exit;
    end;
    if not CodeToolBoss.FindReferencesInFiles(Files, Target,
      Point(NewX, NewY), True, Positions) then
    begin
      AResponse.Outcome := loUnknown;
      AResponse.Reason := CodeToolBoss.ErrorMessage;
      if AResponse.Reason = '' then
        AResponse.Reason := 'the reference search did not complete';
      if not Resolved then
        AResponse.Reason := UnresolvedReason;
      Exit;
    end;
    if Positions = nil then
    begin
      if Resolved then
        AResponse.Outcome := loEmpty
      else
      begin
        AResponse.Outcome := loUnknown;
        AResponse.Reason := UnresolvedReason;
      end;
      Exit;
    end;
    Node := Positions.FindLowest;
    while Node <> nil do
    begin
      Position := PCodeXYPosition(Node.Data);
      AResponse.AddItem(ExtractFileName(Position^.Code.Filename), '',
        Position^.Code.Filename, Position^.Y,
        CharacterColumn(Position^.Code, Position^.Y, Position^.X), 0);
      Node := Positions.FindSuccessor(Node);
    end;
    if Resolved or (Length(AResponse.Items) > 0) then
      AResponse.Outcome := loOk
    else
    begin
      AResponse.Outcome := loUnknown;
      AResponse.Reason := UnresolvedReason;
    end;
  finally
    Positions.Free;
    Files.Free;
  end;
end;

procedure TTyWorkerEngine.AnswerRename(const ARequest: TTyLangRequest;
  var AResponse: TTyLangResponse);
var
  Buffer: Pointer;
  Version: Int64;
  Target: TCodeBuffer;
  NewX, NewY, NewTopLine, BlockTop, BlockBottom: Integer;
  Files: TStringList;
  Positions: TAVLTree;
  Node: TAVLTreeNode;
  Position: PCodeXYPosition;
  Resolved: Boolean;
  UnresolvedReason: string;
  IdentLength: Integer;
begin
  if not ResolveMirror(ARequest, Buffer, Version, AResponse) then
    Exit;
  IdentLength := IdentifierLengthAt(TCodeBuffer(Buffer).Source,
    ARequest.Line, ARequest.Column);
  if IdentLength = 0 then
  begin
    AResponse.Outcome := loUnknown;
    AResponse.Reason := WorkerNotAnIdentifier;
    Exit;
  end;
  UnresolvedReason := '';
  Resolved := CodeToolBoss.FindDeclaration(TCodeBuffer(Buffer),
    ARequest.Column, ARequest.Line, Target, NewX, NewY, NewTopLine,
    BlockTop, BlockBottom);
  if not Resolved then
  begin
    UnresolvedReason := CodeToolBoss.ErrorMessage;
    if UnresolvedReason = '' then
      UnresolvedReason := WorkerNotAnIdentifier;
    Target := TCodeBuffer(Buffer);
    NewX := ARequest.Column;
    NewY := ARequest.Line;
  end;

  Files := TStringList.Create;
  Positions := nil;
  try
    Files.Delimiter := AnalysisContextPathSeparator;
    Files.StrictDelimiter := True;
    Files.DelimitedText := ARequest.Scope;
    AResponse.SearchedCount := Files.Count;
    if Files.Count = 0 then
    begin
      AResponse.Outcome := loEmpty;
      Exit;
    end;
    if not CodeToolBoss.FindReferencesInFiles(Files, Target,
      Point(NewX, NewY), True, Positions) then
    begin
      AResponse.Outcome := loUnknown;
      AResponse.Reason := CodeToolBoss.ErrorMessage;
      if AResponse.Reason = '' then
        AResponse.Reason := 'the reference search did not complete';
      if not Resolved then
        AResponse.Reason := UnresolvedReason;
      Exit;
    end;
    if Positions = nil then
    begin
      if Resolved then
        AResponse.Outcome := loEmpty
      else
      begin
        AResponse.Outcome := loUnknown;
        AResponse.Reason := UnresolvedReason;
      end;
      Exit;
    end;
    Node := Positions.FindLowest;
    while Node <> nil do
    begin
      Position := PCodeXYPosition(Node.Data);
      AResponse.AddItem(ExtractFileName(Position^.Code.Filename), '',
        Position^.Code.Filename, Position^.Y,
        CharacterColumn(Position^.Code, Position^.Y, Position^.X), 0);
      AResponse.Items[High(AResponse.Items)].Length := IdentLength;
      Node := Positions.FindSuccessor(Node);
    end;
    if Resolved or (Length(AResponse.Items) > 0) then
      AResponse.Outcome := loOk
    else
    begin
      AResponse.Outcome := loUnknown;
      AResponse.Reason := UnresolvedReason;
    end;
  finally
    Positions.Free;
    Files.Free;
  end;
end;

function TTyWorkerEngine.InBytes(
  const ARequest: TTyLangRequest): TTyLangRequest;
var
  Buffer: TCodeBuffer;
  Version: Int64;
begin
  Result := ARequest;
  if FInitialised and FMirrors.BufferFor(ARequest.Path, Buffer, Version) then
    Result.Column := ByteColumn(Buffer, ARequest.Line, ARequest.Column);
end;

function TTyWorkerEngine.Handle(
  const ARequest: TTyLangRequest): TTyLangResponse;
var
  Reason: string;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Reason := '';
  Result.Items := nil;
  Result.Correlation := ARequest.Correlation;
  Result.DocumentVersion := ARequest.DocumentVersion;
  Result.Outcome := loProtocolError;

  case ARequest.Kind of
    lrkOpen, lrkChange:
      begin
        if not FInitialised then
        begin
          Result.Outcome := loContextIncomplete;
          Result.Reason := WorkerNotInitialised;
          Exit;
        end;
        if FMirrors.Apply(ARequest.Path, ARequest.DocumentVersion,
          ARequest.Text, Reason) then
          Result.Outcome := loOk
        else
        begin
          Result.Outcome := loUnknown;
          Result.Reason := Reason;
        end;
      end;
    lrkClose:
      begin
        if FMirrors.Close(ARequest.Path) then
          Result.Outcome := loOk
        else
        begin
          Result.Outcome := loUnknown;
          Result.Reason := WorkerNoMirror + ARequest.Path;
        end;
      end;
    lrkCompletion: AnswerCompletion(InBytes(ARequest), Result);
    lrkDefinition: AnswerDefinition(InBytes(ARequest), Result);
    lrkDiagnostics: AnswerDiagnostics(ARequest, Result);
    lrkOutline: AnswerOutline(ARequest, Result);
    lrkReferences: AnswerReferences(InBytes(ARequest), Result);
    lrkRename: AnswerRename(InBytes(ARequest), Result);
    lrkSignature: AnswerSignature(InBytes(ARequest), Result);
    lrkHover: AnswerHover(InBytes(ARequest), Result);
    lrkCompleteCode: AnswerCompleteCode(InBytes(ARequest), Result);
    lrkJump: AnswerJump(InBytes(ARequest), Result);
    lrkUnits: AnswerUnits(Result);
    lrkAddUnit: AnswerAddUnit(InBytes(ARequest), Result);
    lrkShutdown: Result.Outcome := loOk;
  else
    Result.Outcome := loProtocolError;
    Result.Reason := 'the worker does not understand that request kind';
  end;
end;

end.
