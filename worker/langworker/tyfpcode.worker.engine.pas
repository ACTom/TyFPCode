unit tyfpcode.worker.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.context, tyfpcode.lang.protocol,
  tyfpcode.worker.mirrors;

const
  WorkerCompletionCap = 200;
  WorkerNoMirror = 'the worker holds no mirror for ';
  WorkerNotAnIdentifier = 'there is no identifier at that position';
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
    procedure InstallContext;
    procedure AnswerCompletion(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
    procedure AnswerDefinition(const ARequest: TTyLangRequest;
      var AResponse: TTyLangResponse);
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
  DefineTemplates, AVL_Tree;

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
  Index, Shown: Integer;
  Item: TIdentifierListItem;
  Kind: string;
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

  CodeToolBoss.IdentifierList.Prefix := ARequest.Prefix;
  Shown := CodeToolBoss.IdentifierList.GetFilteredCount;
  if Shown > WorkerCompletionCap then
  begin
    AResponse.Truncated := True;
    Shown := WorkerCompletionCap;
  end;
  for Index := 0 to Shown - 1 do
  begin
    Item := CodeToolBoss.IdentifierList.FilteredItems[Index];
    Kind := '';
    if Item.GetDesc <> ctnNone then
      Kind := NodeDescriptionAsString(Item.GetDesc);
    AResponse.AddItem(Item.Identifier, Kind, '', 0, 0, 0);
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
    NewY, NewX, 0);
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
    AResponse.AddItem(ErrorText, 'Error', ARequest.Path, ErrorY, ErrorX, 0)
  else
    AResponse.AddItem(ErrorText, 'Error', ErrorCode.Filename, ErrorY,
      ErrorX, 0);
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
      Column := Position.X;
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
        Position^.Code.Filename, Position^.Y, Position^.X, 0);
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
        Position^.Code.Filename, Position^.Y, Position^.X, 0);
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
    lrkCompletion: AnswerCompletion(ARequest, Result);
    lrkDefinition: AnswerDefinition(ARequest, Result);
    lrkDiagnostics: AnswerDiagnostics(ARequest, Result);
    lrkOutline: AnswerOutline(ARequest, Result);
    lrkReferences: AnswerReferences(ARequest, Result);
    lrkRename: AnswerRename(ARequest, Result);
    lrkShutdown: Result.Outcome := loOk;
  else
    Result.Outcome := loProtocolError;
    Result.Reason := 'the worker does not understand that request kind';
  end;
end;

end.
