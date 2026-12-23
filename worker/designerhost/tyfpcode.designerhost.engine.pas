unit tyfpcode.designerhost.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.design.protocol;

type
  TTyDesignerEventBinding = record
    Component: string;
    EventName: string;
    HandlerName: string;
  end;

  TTyDesignerHostEngine = class
  private
    FDeclaredClass: string;
    FDesignRevision: Int64;
    FFrameFiles: TStringList;
    FStage: TComponent;
    FEventHandlers: array of TTyDesignerEventBinding;
    FFrameGeneration: Int64;
    FLfmPath: string;
    FLfmVersion: Int64;
    FLfmText: string;
    FLoadReason: string;
    FMissingClass: string;
    FProfileKey: string;
    FRoot: TComponent;
    FSelected: string;
    FSessionGeneration: Int64;
    FSessionId: string;
    function BuildFrameObject: string;
    function BuildSceneObject: string;
    function FindNamed(const AName: string): TComponent;
    function GetChildCount: Integer;
    function GetHasRoot: Boolean;
    function GetRootClassName: string;
    function GetRootHeight: Integer;
    function GetRootName: string;
    function GetRootWidth: Integer;
    function LoadTextToRoot(const ALfmText: string): Boolean;
    function CreateDesignRoot(const ARootClass: string;
      out ARoot: TComponent): Boolean;
    function RenderFrameFile(out APath: string): Boolean;
    procedure ConstructOnStage(ARoot: TComponent);
    procedure StageOn(ARoot: TComponent);
    function RefusalFor(const ALfmText, AFallback: string): string;
    function MergeEventHandlers(const ALfmText: string): string;
    function MissingClassReason(const ALfmText: string;
      out AReason: string): Boolean;
    function EventHandlerFor(const AComponent,
      AEventName: string): string;
    function ApplyEventAssignment(const AComponent, AEventName,
      AHandlerName: string; out ANewText: string): Boolean;
    function ReadFileText(const APath: string; out AText: string): Boolean;
    function RefuseStale(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse): Boolean;
    function StreamRootToText(out ALfmText: string): Boolean;
    procedure AnswerAssignEvent(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerEvents(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerRename(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerFrame(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerMove(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerCreate(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerDelete(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerResize(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerInspector(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerOpen(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerPrepare(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerScene(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerSelect(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerSetProp(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure BindUnknownMethod(Reader: TReader;
      const AMethodName: string; var Address: CodePointer;
      var Error: Boolean);
    procedure BumpRevisions;
    procedure SetEventHandler(const AComponent, AEventName,
      AHandlerName: string);
    procedure SyncEventMapFromText(const ALfmText: string);
  public
    constructor Create(const ASessionId: string;
      ASessionGeneration: Int64; const AProfileKey: string);
    destructor Destroy; override;
    function BuildFramePayload: string;
    function BuildScenePayload: string;
    function ChildClassName(AIndex: Integer): string;
    function ChildName(AIndex: Integer): string;
    function FindChildClass(const AName: string): string;
    function Handle(const ARequest: TTyDesignerRequest): TTyDesignerResponse;
    function LoadLfm(const ALfmText: string; ALfmVersion: Int64;
      out AReason: string): Boolean;
    property ChildCount: Integer read GetChildCount;
    property DesignRevision: Int64 read FDesignRevision;
    property FrameGeneration: Int64 read FFrameGeneration;
    property HasRoot: Boolean read GetHasRoot;
    property LfmDocumentVersion: Int64 read FLfmVersion;
    property LfmText: string read FLfmText;
    property MissingClassName: string read FMissingClass;
    property ProfileKey: string read FProfileKey;
    property RootClassName: string read GetRootClassName;
    property RootHeight: Integer read GetRootHeight;
    property RootName: string read GetRootName;
    property RootWidth: Integer read GetRootWidth;
    property SelectedComponent: string read FSelected;
    property SessionGeneration: Int64 read FSessionGeneration;
    property SessionId: string read FSessionId;
  end;

function DesignerHostDefaultLfm: string;
function DesignerHostStreamText(ARoot: TComponent;
  out ALfmText: string): Boolean;
function DesignerHostCommonProperty(const AName: string): Boolean;
function DesignerHostInspectorSnapshot(AEngine: TTyDesignerHostEngine;
  const AComponent: string; out ASnapshotText: string): Boolean;
function DesignerIdentifierIsValid(const AName: string): Boolean;
function DesignerFindMissingClass(const ALfmText: string;
  out AClassName, AHeaderLine: string): Boolean;
procedure DesignerStubHandler(Sender: TObject);
procedure RunDesignerHostSelfTest;

implementation

uses
  Windows, Variants, Forms, Controls, Graphics, TypInfo,
  tyControls.Form, tyControls.Frame, tyControls.Dialogs, ATButtons;

const
  DesignerStageSize = 4096;
  DesignerStageOrigin = -32000;
  DesignerFramesKept = 2;
  OpaqueBgra = LongWord($FF000000);

function DesignerJsonText(const AText: string): string;
begin
  Result := StringReplace(AText, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '\"', [rfReplaceAll]);
end;

type
  TTyDesignerTextLines = array of string;

procedure DesignerStubHandler(Sender: TObject);
begin
end;

function DesignerIdentifierIsValid(const AName: string): Boolean;
var
  Index: Integer;
begin
  Result := False;
  if Length(AName) = 0 then
    Exit;
  if not (AName[1] in ['A'..'Z', 'a'..'z', '_']) then
    Exit;
  for Index := 2 to Length(AName) do
    if not (AName[Index] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
      Exit;
  Result := True;
end;

procedure DesignerSplitLines(const AText: string;
  var ALines: TTyDesignerTextLines);
var
  Cut: Integer;
  Piece: string;
  Rest: string;
begin
  SetLength(ALines, 0);
  Rest := AText;
  repeat
    Cut := Pos(#10, Rest);
    if Cut = 0 then
      Piece := Rest
    else
      Piece := Copy(Rest, 1, Cut - 1);
    if (Length(Piece) > 0) and (Piece[Length(Piece)] = #13) then
      Delete(Piece, Length(Piece), 1);
    SetLength(ALines, Length(ALines) + 1);
    ALines[High(ALines)] := Piece;
    if Cut = 0 then
      Break;
    Delete(Rest, 1, Cut);
  until False;
end;

function DesignerJoinLines(const ALines: array of string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ALines) do
  begin
    if Index > 0 then
      Result := Result + #13#10;
    Result := Result + ALines[Index];
  end;
end;

function DesignerLeadingSpaces(const ALine: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 1 to Length(ALine) do
    if ALine[Index] in [' ', #9] then
      Result := Result + ALine[Index]
    else
      Break;
end;

function DesignerHeaderClass(const ALine: string;
  out AName, AClassName: string): Boolean;
var
  Colon: Integer;
  Rest: string;
begin
  AName := '';
  AClassName := '';
  Result := False;
  Rest := Trim(ALine);
  if Copy(LowerCase(Rest), 1, 7) = 'object ' then
    Delete(Rest, 1, 7)
  else if Copy(LowerCase(Rest), 1, 10) = 'inherited ' then
    Delete(Rest, 1, 10)
  else
    Exit;
  Colon := Pos(':', Rest);
  if Colon <= 0 then
    Exit;
  AName := Trim(Copy(Rest, 1, Colon - 1));
  AClassName := Trim(Copy(Rest, Colon + 1, MaxInt));
  if Pos(' ', AClassName) > 0 then
    AClassName := Copy(AClassName, 1, Pos(' ', AClassName) - 1);
  Result := (AName <> '') and (AClassName <> '');
end;

function DesignerFindMissingClass(const ALfmText: string;
  out AClassName, AHeaderLine: string): Boolean;
var
  Index: Integer;
  Lines: TTyDesignerTextLines;
  Name: string;
  RootSeen: Boolean;
begin
  AClassName := '';
  AHeaderLine := '';
  Result := False;
  RootSeen := False;
  DesignerSplitLines(ALfmText, Lines);
  for Index := 0 to High(Lines) do
  begin
    if not DesignerHeaderClass(Lines[Index], Name, AClassName) then
      Continue;
    if not RootSeen then
    begin
      RootSeen := True;
      Continue;
    end;
    if (AClassName = 'TTyForm') or (AClassName = 'TATButton') or
      (GetClass(AClassName) <> nil) then
      Continue;
    AHeaderLine := Trim(Lines[Index]);
    Exit(True);
  end;
  AClassName := '';
end;

function DesignerComponentBlock(const ALines: array of string;
  const AComponent: string; out AHeader, AEnd: Integer): Boolean;
var
  Depth: Integer;
  Index: Integer;
  Name, ClassName: string;
begin
  AHeader := -1;
  AEnd := -1;
  Result := False;
  for Index := 0 to High(ALines) do
    if DesignerHeaderClass(ALines[Index], Name, ClassName) and
      (Name = AComponent) then
    begin
      AHeader := Index;
      Break;
    end;
  if AHeader < 0 then
    Exit;
  Depth := 0;
  for Index := AHeader + 1 to High(ALines) do
  begin
    if DesignerHeaderClass(ALines[Index], Name, ClassName) then
    begin
      Inc(Depth);
      Continue;
    end;
    if Trim(ALines[Index]) <> 'end' then
      Continue;
    if Depth = 0 then
    begin
      AEnd := Index;
      Exit(True);
    end;
    Dec(Depth);
  end;
end;

function DesignerBlockProp(const ALines: array of string; AHeader,
  AEnd: Integer; const AProp: string; out AIndex: Integer): Boolean;
var
  Depth: Integer;
  EqualMark: Integer;
  Index: Integer;
  Name, ClassName: string;
begin
  AIndex := -1;
  Result := False;
  Depth := 0;
  for Index := AHeader + 1 to AEnd - 1 do
  begin
    if DesignerHeaderClass(ALines[Index], Name, ClassName) then
    begin
      Inc(Depth);
      Continue;
    end;
    if Trim(ALines[Index]) = 'end' then
    begin
      Dec(Depth);
      Continue;
    end;
    if Depth <> 0 then
      Continue;
    EqualMark := Pos('=', Trim(ALines[Index]));
    if EqualMark <= 0 then
      Continue;
    if SameText(Trim(Copy(Trim(ALines[Index]), 1, EqualMark - 1)),
      AProp) then
    begin
      AIndex := Index;
      Exit(True);
    end;
  end;
end;

function DesignerHostDefaultLfm: string;
begin
  Result := 'object M19Form: TTyForm' + #13#10 +
    '  Left = 100' + #13#10 +
    '  Height = 320' + #13#10 +
    '  Top = 100' + #13#10 +
    '  Width = 480' + #13#10 +
    '  Caption = ''M19Host''' + #13#10 +
    '  ClientHeight = 320' + #13#10 +
    '  ClientWidth = 480' + #13#10 +
    '  object M19Button: TATButton' + #13#10 +
    '    Left = 24' + #13#10 +
    '    Height = 40' + #13#10 +
    '    Top = 24' + #13#10 +
    '    Width = 160' + #13#10 +
    '    Caption = ''Button''' + #13#10 +
    '    TabStop = True' + #13#10 +
    '    TabOrder = 0' + #13#10 +
    '  end' + #13#10 +
    'end' + #13#10;
end;

constructor TTyDesignerHostEngine.Create(const ASessionId: string;
  ASessionGeneration: Int64; const AProfileKey: string);
begin
  inherited Create;
  FSessionId := ASessionId;
  if FSessionId = '' then
    FSessionId := 'designer-1';
  FSessionGeneration := ASessionGeneration;
  if FSessionGeneration <= 0 then
    FSessionGeneration := 1;
  FProfileKey := AProfileKey;
  FFrameFiles := TStringList.Create;
  FDesignRevision := 0;
  FFrameGeneration := 0;
  FLfmVersion := 0;
end;

destructor TTyDesignerHostEngine.Destroy;
var
  Index: Integer;
begin
  FRoot.Free;
  FStage.Free;
  for Index := 0 to FFrameFiles.Count - 1 do
    SysUtils.DeleteFile(FFrameFiles[Index]);
  FFrameFiles.Free;
  inherited Destroy;
end;

procedure TTyDesignerHostEngine.StageOn(ARoot: TComponent);
var
  Stage: TForm;
begin
  if not (ARoot is TControl) then
    Exit;
  if not Assigned(FStage) then
  begin
    Stage := TForm.CreateNew(nil);
    Stage.BorderStyle := bsNone;
    Stage.ShowInTaskBar := stNever;
    Stage.SetBounds(DesignerStageOrigin, DesignerStageOrigin,
      DesignerStageSize, DesignerStageSize);
    Stage.HandleNeeded;
    SetWindowLong(Stage.Handle, GWL_EXSTYLE, GetWindowLong(Stage.Handle,
      GWL_EXSTYLE) or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW);
    Stage.Visible := True;
    FStage := Stage;
  end;
  TControl(ARoot).Parent := TForm(FStage);
end;

function TTyDesignerHostEngine.RenderFrameFile(out APath: string): Boolean;
var
  Bitmap: TBitmap;
  Control: TWinControl;
  Folder: string;
  Pixels: array of LongWord;
  Source, Target: PLongWord;
  Stream: TFileStream;
  X, Y: Integer;
begin
  APath := '';
  Result := False;
  if not (FRoot is TWinControl) then
    Exit;
  StageOn(FRoot);
  Control := TWinControl(FRoot);
  Application.ProcessMessages;
  Bitmap := TBitmap.Create;
  try
    Bitmap.PixelFormat := pf32bit;
    Bitmap.SetSize(Control.Width, Control.Height);
    Control.PaintTo(Bitmap.Canvas, 0, 0);
    SetLength(Pixels, Control.Width * Control.Height);
    Target := Pointer(Pixels);
    for Y := 0 to Control.Height - 1 do
    begin
      Source := Bitmap.ScanLine[Y];
      for X := 0 to Control.Width - 1 do
      begin
        Target^ := Source^ or OpaqueBgra;
        Inc(Source);
        Inc(Target);
      end;
    end;
  finally
    Bitmap.Free;
  end;
  Folder := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-designer';
  ForceDirectories(Folder);
  APath := IncludeTrailingPathDelimiter(Folder) + FSessionId + '-' +
    IntToStr(GetProcessID) + '-' + IntToStr(FDesignRevision) + '-' +
    IntToStr(FFrameGeneration) + '.bgra';
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(Pixels) > 0 then
      Stream.WriteBuffer(Pixels[0], Length(Pixels) * SizeOf(LongWord));
  finally
    Stream.Free;
  end;
  if FFrameFiles.IndexOf(APath) < 0 then
    FFrameFiles.Add(APath);
  while FFrameFiles.Count > DesignerFramesKept do
  begin
    SysUtils.DeleteFile(FFrameFiles[0]);
    FFrameFiles.Delete(0);
  end;
  Result := True;
end;

procedure TTyDesignerHostEngine.BumpRevisions;
begin
  if FDesignRevision <= 0 then
    FDesignRevision := 1
  else
    Inc(FDesignRevision);
  if FFrameGeneration <= 0 then
    FFrameGeneration := 1
  else
    Inc(FFrameGeneration);
end;

function TTyDesignerHostEngine.GetHasRoot: Boolean;
begin
  Result := Assigned(FRoot);
end;

function TTyDesignerHostEngine.GetRootClassName: string;
begin
  if not Assigned(FRoot) then
    Result := ''
  else if FDeclaredClass <> '' then
    Result := FDeclaredClass
  else
    Result := FRoot.ClassName;
end;

function TTyDesignerHostEngine.GetRootName: string;
begin
  if Assigned(FRoot) then
    Result := FRoot.Name
  else
    Result := '';
end;

function TTyDesignerHostEngine.GetRootWidth: Integer;
begin
  if (FRoot is TControl) then
    Result := TControl(FRoot).Width
  else
    Result := 0;
end;

function TTyDesignerHostEngine.GetRootHeight: Integer;
begin
  if (FRoot is TControl) then
    Result := TControl(FRoot).Height
  else
    Result := 0;
end;

function TTyDesignerHostEngine.GetChildCount: Integer;
begin
  if Assigned(FRoot) then
    Result := FRoot.ComponentCount
  else
    Result := 0;
end;

function TTyDesignerHostEngine.ChildClassName(AIndex: Integer): string;
begin
  Result := '';
  if Assigned(FRoot) and (AIndex >= 0) and
    (AIndex < FRoot.ComponentCount) then
    Result := FRoot.Components[AIndex].ClassName;
end;

function TTyDesignerHostEngine.ChildName(AIndex: Integer): string;
begin
  Result := '';
  if Assigned(FRoot) and (AIndex >= 0) and
    (AIndex < FRoot.ComponentCount) then
    Result := FRoot.Components[AIndex].Name;
end;

function TTyDesignerHostEngine.FindNamed(const AName: string): TComponent;
begin
  Result := nil;
  if not Assigned(FRoot) then
    Exit;
  if FRoot.Name = AName then
    Exit(FRoot);
  Result := FRoot.FindComponent(AName);
end;

function TTyDesignerHostEngine.FindChildClass(const AName: string): string;
var
  Found: TComponent;
begin
  Found := FindNamed(AName);
  if Assigned(Found) then
    Result := Found.ClassName
  else
    Result := '';
end;

function TTyDesignerHostEngine.ReadFileText(const APath: string;
  out AText: string): Boolean;
var
  Stream: TFileStream;
  Raw: UTF8String;
begin
  AText := '';
  Result := False;
  if (APath = '') or not FileExists(APath) then
    Exit;
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Raw, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Raw[1], Stream.Size);
    AText := string(Raw);
    Result := True;
  finally
    Stream.Free;
  end;
end;

function TTyDesignerHostEngine.StreamRootToText(
  out ALfmText: string): Boolean;
var
  BinStream: TMemoryStream;
  TextStream: TMemoryStream;
  Writer: TWriter;
  Raw: UTF8String;
begin
  ALfmText := '';
  Result := False;
  if not Assigned(FRoot) then
    Exit;
  BinStream := TMemoryStream.Create;
  try
    Writer := TWriter.Create(BinStream, 4096);
    try
      Writer.WriteRootComponent(FRoot);
    finally
      Writer.Free;
    end;
    BinStream.Position := 0;
    TextStream := TMemoryStream.Create;
    try
      ObjectBinaryToText(BinStream, TextStream);
      SetLength(Raw, TextStream.Size);
      TextStream.Position := 0;
      if TextStream.Size > 0 then
        TextStream.ReadBuffer(Raw[1], TextStream.Size);
      ALfmText := string(Raw);
      if (FDeclaredClass <> '') and
        (Pos(': ' + FRoot.ClassName, ALfmText) > 0) and
        (Pos(': ' + FRoot.ClassName, ALfmText) < Pos(#10, ALfmText + #10)) then
        ALfmText := StringReplace(ALfmText, ': ' + FRoot.ClassName,
          ': ' + FDeclaredClass, []);
      ALfmText := MergeEventHandlers(ALfmText);
      Result := True;
    finally
      TextStream.Free;
    end;
  finally
    BinStream.Free;
  end;
end;

type
  TTyDesignComponentAccess = class(TComponent);

function DesignerUnitAncestor(const AUnitText, AClassName: string;
  out AAncestor: string): Boolean;
var
  Lower, Needle: string;
  Index, Start: Integer;
begin
  AAncestor := '';
  Result := False;
  Lower := LowerCase(AUnitText);
  Needle := LowerCase(AClassName);
  Index := Pos(Needle, Lower);
  while Index > 0 do
  begin
    Start := Index + Length(Needle);
    if ((Index = 1) or not (Lower[Index - 1] in ['a'..'z', '0'..'9', '_']))
      and (Start <= Length(Lower)) and
      not (Lower[Start] in ['a'..'z', '0'..'9', '_']) then
    begin
      while (Start <= Length(Lower)) and (Lower[Start] in [' ', #9, #10, #13]) do
        Inc(Start);
      if (Start <= Length(Lower)) and (Lower[Start] = '=') then
      begin
        Inc(Start);
        while (Start <= Length(Lower)) and
          (Lower[Start] in [' ', #9, #10, #13]) do
          Inc(Start);
        if Copy(Lower, Start, 5) = 'class' then
        begin
          Inc(Start, 5);
          while (Start <= Length(Lower)) and
            (Lower[Start] in [' ', #9, #10, #13]) do
            Inc(Start);
          if (Start <= Length(Lower)) and (Lower[Start] = '(') then
          begin
            Inc(Start);
            while (Start <= Length(Lower)) and
              (Lower[Start] in [' ', #9, #10, #13]) do
              Inc(Start);
            Index := Start;
            while (Start <= Length(Lower)) and
              (Lower[Start] in ['a'..'z', '0'..'9', '_', '.']) do
              Inc(Start);
            AAncestor := Copy(AUnitText, Index, Start - Index);
            if Pos('.', AAncestor) > 0 then
              AAncestor := Copy(AAncestor, LastDelimiter('.', AAncestor) + 1,
                MaxInt);
            Exit(AAncestor <> '');
          end;
        end;
      end;
    end;
    Index := Pos(Needle, Lower, Index + 1);
  end;
end;

function DesignerIsBaseClass(AClass: TPersistentClass): Boolean;
begin
  Result := (AClass <> nil) and (AClass.InheritsFrom(TCustomForm) or
    AClass.InheritsFrom(TCustomFrame) or AClass.InheritsFrom(TDataModule));
end;

procedure TTyDesignerHostEngine.ConstructOnStage(ARoot: TComponent);
begin
  TTyDesignComponentAccess(ARoot).SetDesigning(True);
  TTyDesignComponentAccess(ARoot).SetDesignInstance(True);
  if ARoot is TControl then
    TControl(ARoot).DisableAutoSizing;
  if ARoot is TCustomForm then
    TCustomForm(ARoot).CreateNew(nil)
  else
    ARoot.Create(nil);
  StageOn(ARoot);
end;

function TTyDesignerHostEngine.CreateDesignRoot(const ARootClass: string;
  out ARoot: TComponent): Boolean;
var
  Ancestor, UnitPath, UnitText: string;
  BaseClass: TPersistentClass;
begin
  ARoot := nil;
  Result := False;
  UnitPath := '';
  BaseClass := GetClass(ARootClass);
  if DesignerIsBaseClass(BaseClass) then
  begin
    ARoot := TComponent(BaseClass.NewInstance);
    ConstructOnStage(ARoot);
    Exit(True);
  end;
  if FLfmPath <> '' then
  begin
    UnitPath := ChangeFileExt(FLfmPath, '.pas');
    if not FileExists(UnitPath) then
      UnitPath := ChangeFileExt(FLfmPath, '.pp');
  end;
  if (UnitPath = '') or not FileExists(UnitPath) then
  begin
    FLoadReason := 'the unit declaring ' + ARootClass +
      ' was not found beside "' + FLfmPath + '" and the form is unresolved.';
    Exit;
  end;
  if not ReadFileText(UnitPath, UnitText) or
    not DesignerUnitAncestor(UnitText, ARootClass, Ancestor) then
  begin
    FLoadReason := 'the unit "' + UnitPath + '" declares no ' + ARootClass +
      ' = class(...) and the form is unresolved.';
    Exit;
  end;
  BaseClass := GetClass(Ancestor);
  if not DesignerIsBaseClass(BaseClass) then
  begin
    FLoadReason := 'the ancestor ' + Ancestor + ' of ' + ARootClass +
      ' is not a designer base class in this profile and the form is ' +
      'unresolved.';
    Exit;
  end;
  ARoot := TComponent(BaseClass.NewInstance);
  ConstructOnStage(ARoot);
  Result := True;
end;

function TTyDesignerHostEngine.RefusalFor(const ALfmText,
  AFallback: string): string;
begin
  if FLoadReason <> '' then
    Result := FLoadReason
  else if not MissingClassReason(ALfmText, Result) then
    Result := AFallback;
end;

function TTyDesignerHostEngine.LoadTextToRoot(
  const ALfmText: string): Boolean;
var
  BackBin: TMemoryStream;
  BackText: TMemoryStream;
  Reader: TReader;
  Raw: UTF8String;
  NewRoot: TComponent;
  Constructed: Boolean;
  HeaderClass, HeaderName: string;
begin
  Result := False;
  FLoadReason := '';
  if Trim(ALfmText) = '' then
    Exit;
  RegisterClasses([TForm, TFrame, TDataModule, TTyForm, TTyFrame, TTyDialog,
    TATButton]);
  DesignerHeaderClass(Copy(ALfmText, 1, Pos(#10, ALfmText + #10)), HeaderName,
    HeaderClass);
  BackText := TMemoryStream.Create;
  try
    Raw := UTF8String(ALfmText);
    BackText.WriteBuffer(Raw[1], Length(Raw));
    BackText.Position := 0;
    BackBin := TMemoryStream.Create;
    try
      try
        ObjectTextToBinary(BackText, BackBin);
      except
        Exit;
      end;
      BackBin.Position := 0;
      NewRoot := nil;
      Constructed := (HeaderClass <> '') and
        ((GetClass(HeaderClass) = nil) or
        DesignerIsBaseClass(GetClass(HeaderClass)));
      if Constructed and not CreateDesignRoot(HeaderClass, NewRoot) then
        Exit;
      Reader := TReader.Create(BackBin, 4096);
      try
        Reader.OnFindMethod := @BindUnknownMethod;
        try
          NewRoot := Reader.ReadRootComponent(NewRoot);
        except
          on E: Exception do
          begin
            if Constructed then
              NewRoot.Free;
            NewRoot := nil;
            if not MissingClassReason(ALfmText, FLoadReason) then
              FLoadReason := 'the lfm could not be read: ' + E.Message;
          end;
        end;
      finally
        Reader.Free;
      end;
      if not Assigned(NewRoot) then
        Exit;
      StageOn(NewRoot);
      if Constructed and (NewRoot is TControl) then
        TControl(NewRoot).EnableAutoSizing;
      if (NewRoot.Name = '') and (HeaderName <> '') then
        NewRoot.Name := HeaderName;
      FRoot.Free;
      FRoot := NewRoot;
      FDeclaredClass := '';
      if GetClass(HeaderClass) = nil then
        FDeclaredClass := HeaderClass;
      SyncEventMapFromText(ALfmText);
      Result := True;
    finally
      BackBin.Free;
    end;
  finally
    BackText.Free;
  end;
end;

function TTyDesignerHostEngine.LoadLfm(const ALfmText: string;
  ALfmVersion: Int64; out AReason: string): Boolean;
begin
  AReason := '';
  if not LoadTextToRoot(ALfmText) then
  begin
    AReason := RefusalFor(ALfmText, 'the lfm text is invalid and was refused.');
    Exit(False);
  end;
  FLfmText := ALfmText;
  FLfmVersion := ALfmVersion;
  FMissingClass := '';
  FSelected := '';
  BumpRevisions;
  Result := True;
end;

function TTyDesignerHostEngine.BuildFrameObject: string;
var
  PixelBytes: Integer;
begin
  PixelBytes := RootWidth * RootHeight * 4;
  Result := '{"design":' + IntToStr(FDesignRevision) +
    ',"frame":' + IntToStr(FFrameGeneration) +
    ',"revision":' + IntToStr(FDesignRevision) +
    ',"width":' + IntToStr(RootWidth) +
    ',"height":' + IntToStr(RootHeight) +
    ',"format":"BGRA","bytes":' + IntToStr(PixelBytes) +
    ',"pixels":false,"note":"headless descriptor, no surface pixels"}';
end;

function TTyDesignerHostEngine.BuildSceneObject: string;
var
  Child: TComponent;
  Control: TControl;
  Entry: string;
  Index: Integer;
  Origin: TPoint;
  Place: TPoint;
  ParentName: string;
  Window: TRect;
begin
  Origin := Classes.Point(0, 0);
  if (FRoot is TWinControl) and TWinControl(FRoot).HandleAllocated then
  begin
    GetWindowRect(TWinControl(FRoot).Handle, Window);
    Windows.ClientToScreen(TWinControl(FRoot).Handle, Origin);
    Origin := Classes.Point(Origin.X - Window.Left, Origin.Y - Window.Top);
  end;
  Result := '{"design":' + IntToStr(FDesignRevision) +
    ',"frame":' + IntToStr(FFrameGeneration) +
    ',"revision":' + IntToStr(FDesignRevision) +
    ',"root":{"class":"' + RootClassName +
    '","name":"' + RootName + '"';
  if FRoot is TControl then
    Result := Result + ',"left":' + IntToStr(TControl(FRoot).Left) +
      ',"top":' + IntToStr(TControl(FRoot).Top) +
      ',"clientX":' + IntToStr(Origin.X) + ',"clientY":' + IntToStr(Origin.Y);
  Result := Result + ',"width":' + IntToStr(RootWidth) +
    ',"height":' + IntToStr(RootHeight) + '},"children":[';
  for Index := 0 to ChildCount - 1 do
  begin
    Child := FRoot.Components[Index];
    if Child is TControl then
    begin
      Control := TControl(Child);
      ParentName := '';
      Place := Classes.Point(Control.Left, Control.Top);
      if Assigned(Control.Parent) then
      begin
        ParentName := Control.Parent.Name;
        if (Control.Parent <> FRoot) and (FRoot is TWinControl) then
          Place := Control.Parent.ClientToParent(Place,
            TWinControl(FRoot));
      end;
      Entry := '{"class":"' + Child.ClassName +
        '","name":"' + Child.Name +
        '","parent":"' + ParentName +
        '","left":' + IntToStr(Control.Left) +
        ',"top":' + IntToStr(Control.Top) +
        ',"width":' + IntToStr(Control.Width) +
        ',"height":' + IntToStr(Control.Height) +
        ',"x":' + IntToStr(Origin.X + Place.X) +
        ',"y":' + IntToStr(Origin.Y + Place.Y) +
        ',"visible":' + LowerCase(BoolToStr(Control.Visible, True));
      if Assigned(Control.Parent) then
        Entry := Entry + ',"z":' +
          IntToStr(Control.Parent.GetControlIndex(Control));
      Entry := Entry + '}';
    end
    else
      Entry := '{"class":"' + Child.ClassName +
        '","name":"' + Child.Name + '","parent":""}';
    if Index > 0 then
      Result := Result + ',';
    Result := Result + Entry;
  end;
  Result := Result + ']}';
end;

function TTyDesignerHostEngine.BuildFramePayload: string;
begin
  Result := BuildFrameObject;
end;

function TTyDesignerHostEngine.BuildScenePayload: string;
begin
  Result := BuildSceneObject;
end;

function TTyDesignerHostEngine.RefuseStale(
  const ARequest: TTyDesignerRequest;
  var AResponse: TTyDesignerResponse): Boolean;
var
  Reason: string;
begin
  AResponse.Correlation := ARequest.Correlation;
  AResponse.SessionId := FSessionId;
  AResponse.SessionGeneration := FSessionGeneration;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  if TTyDesignerProtocol.IsStaleRequest(ARequest, FSessionId,
    FSessionGeneration, FLfmVersion, FDesignRevision, FFrameGeneration,
    Reason) then
  begin
    AResponse.Outcome := dvoStale;
    AResponse.Reason := Reason;
    AResponse.Payload := '';
    AResponse.PayloadIsFile := False;
    Exit(True);
  end;
  Result := False;
end;

procedure TTyDesignerHostEngine.AnswerOpen(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  LoadedText: string;
begin
  if ARequest.Path <> '' then
    FLfmPath := ARequest.Path;
  if ARequest.Payload <> '' then
  begin
    if ARequest.PayloadIsFile then
    begin
      if not ReadFileText(ARequest.Payload, LoadedText) then
      begin
        AResponse.Outcome := dvoProtocolError;
        AResponse.Reason :=
          'the open payload file could not be read and was refused.';
        Exit;
      end;
    end
    else
      LoadedText := ARequest.Payload;
  end
  else if not ReadFileText(ARequest.Path, LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the open names no lfm payload or path and was refused.';
    Exit;
  end;
  if not LoadTextToRoot(LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := RefusalFor(LoadedText,
      'the lfm text is invalid and the last valid preview is kept.');
    Exit;
  end;
  FLfmText := LoadedText;
  FLfmVersion := ARequest.LfmDocumentVersion;
  FMissingClass := '';
  FSelected := '';
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := BuildSceneObject;
  AResponse.PayloadIsFile := False;
end;

procedure TTyDesignerHostEngine.AnswerFrame(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  FramePath: string;
begin
  if not Assigned(FRoot) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the host holds no form and was refused.';
    Exit;
  end;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  if RenderFrameFile(FramePath) then
    AResponse.Payload := '{"design":' + IntToStr(FDesignRevision) +
      ',"frame":' + IntToStr(FFrameGeneration) +
      ',"revision":' + IntToStr(FDesignRevision) +
      ',"width":' + IntToStr(RootWidth) +
      ',"height":' + IntToStr(RootHeight) +
      ',"format":"BGRA","bytes":' + IntToStr(RootWidth * RootHeight * 4) +
      ',"pixels":true,"file":"' + DesignerJsonText(FramePath) + '"}'
  else
    AResponse.Payload := BuildFrameObject;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(AResponse.Payload));
end;

procedure TTyDesignerHostEngine.AnswerScene(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
begin
  if not Assigned(FRoot) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the host holds no form and was refused.';
    Exit;
  end;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := BuildSceneObject;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(AResponse.Payload));
end;

procedure TTyDesignerHostEngine.AnswerSelect(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
begin
  if not Assigned(FindNamed(ARequest.Component)) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the selection was refused.';
    Exit;
  end;
  FSelected := ARequest.Component;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
end;

procedure TTyDesignerHostEngine.AnswerMove(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TComponent;
  LoadedText: string;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the move was refused.';
    Exit;
  end;
  if not (Found is TControl) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is not a control and the move was refused.';
    Exit;
  end;
  TControl(Found).Left := TControl(Found).Left + ARequest.DeltaX;
  TControl(Found).Top := TControl(Found).Top + ARequest.DeltaY;
  if not StreamRootToText(LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the moved form could not be streamed and was refused.';
    Exit;
  end;
  FLfmText := LoadedText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

procedure TTyDesignerHostEngine.AnswerSetProp(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TComponent;
  Info: PPropInfo;
  LoadedText: string;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the property change was refused.';
    Exit;
  end;
  if not DesignerHostCommonProperty(ARequest.PropertyName) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the property "' + ARequest.PropertyName +
      '" is outside the common allowlist and was refused.';
    Exit;
  end;
  Info := GetPropInfo(Found, ARequest.PropertyName);
  if Info = nil then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the property "' + ARequest.PropertyName +
      '" is unknown and the property change was refused.';
    Exit;
  end;
  try
    case Info^.PropType^.Kind of
      tkSString, tkLString, tkAString, tkWString, tkUString:
        SetStrProp(Found, Info, ARequest.PropertyValue);
      tkInteger, tkInt64, tkQWord:
        SetOrdProp(Found, Info,
          StrToIntDef(ARequest.PropertyValue, GetOrdProp(Found, Info)));
      tkBool:
        SetOrdProp(Found, Info,
          Ord(LowerCase(ARequest.PropertyValue) = 'true'));
      tkFloat:
        SetFloatProp(Found, Info,
          StrToFloatDef(ARequest.PropertyValue,
          GetFloatProp(Found, Info)));
    else
      AResponse.Outcome := dvoProtocolError;
      AResponse.Reason := 'the property "' + ARequest.PropertyName +
        '" cannot be edited and the property change was refused.';
      Exit;
    end;
  except
    on E: Exception do
    begin
      AResponse.Outcome := dvoProtocolError;
      AResponse.Reason := 'the property "' + ARequest.PropertyName +
        '" could not be set and was refused.';
      Exit;
    end;
  end;
  if not StreamRootToText(LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the edited form could not be streamed and was refused.';
    Exit;
  end;
  FLfmText := LoadedText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

procedure TTyDesignerHostEngine.AnswerCreate(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Parent: TComponent;
  Created: TControl;
  LoadedText: string;
begin
  if (ARequest.Component = '') or Assigned(FindNamed(ARequest.Component)) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" already exists and the create was refused.';
    Exit;
  end;
  if ARequest.PropertyValue <> 'TATButton' then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the class "' + ARequest.PropertyValue +
      '" is not registered and the create was refused.';
    Exit;
  end;
  Parent := FindNamed(ARequest.ParentName);
  if not Assigned(Parent) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the parent "' + ARequest.ParentName +
      '" is unknown and the create was refused.';
    Exit;
  end;
  if not (Parent is TWinControl) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the parent "' + ARequest.ParentName +
      '" cannot own controls and the create was refused.';
    Exit;
  end;
  Created := TATButton.Create(Parent);
  try
    Created.Name := ARequest.Component;
    Created.Parent := TWinControl(Parent);
    Created.SetBounds(24, 24, 160, 40);
    TATButton(Created).Caption := 'Button';
  except
    on E: Exception do
    begin
      Created.Free;
      AResponse.Outcome := dvoProtocolError;
      AResponse.Reason := 'the class "' + ARequest.PropertyValue +
        '" failed to construct and the create was refused.';
      Exit;
    end;
  end;
  if not StreamRootToText(LoadedText) then
  begin
    Created.Free;
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the created form could not be streamed and was refused.';
    Exit;
  end;
  FLfmText := LoadedText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

procedure TTyDesignerHostEngine.AnswerResize(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TComponent;
  LoadedText: string;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the resize was refused.';
    Exit;
  end;
  if not (Found is TControl) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is not a control and the resize was refused.';
    Exit;
  end;
  if (ARequest.Width <= 0) or (ARequest.Height <= 0) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the size is not positive and the resize was refused.';
    Exit;
  end;
  TControl(Found).Width := ARequest.Width;
  TControl(Found).Height := ARequest.Height;
  if not StreamRootToText(LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the resized form could not be streamed and was refused.';
    Exit;
  end;
  FLfmText := LoadedText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

procedure TTyDesignerHostEngine.AnswerDelete(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TComponent;
  Index: Integer;
  LoadedText: string;
  Moved: Integer;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the delete was refused.';
    Exit;
  end;
  if Found = FRoot then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the root "' + FRoot.Name +
      '" cannot be deleted and the delete was refused.';
    Exit;
  end;
  Found.Free;
  if FSelected = ARequest.Component then
    FSelected := '';
  for Index := High(FEventHandlers) downto 0 do
    if FEventHandlers[Index].Component = ARequest.Component then
    begin
      for Moved := Index to High(FEventHandlers) - 1 do
        FEventHandlers[Moved] := FEventHandlers[Moved + 1];
      SetLength(FEventHandlers, Length(FEventHandlers) - 1);
    end;
  if not StreamRootToText(LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the deleted form could not be streamed and was refused.';
    Exit;
  end;
  FLfmText := LoadedText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

procedure TTyDesignerHostEngine.AnswerInspector(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  SnapshotText: string;
begin
  if not Assigned(FindNamed(ARequest.Component)) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the inspector read was refused.';
    Exit;
  end;
  if not DesignerHostInspectorSnapshot(Self, ARequest.Component,
    SnapshotText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the inspector snapshot could not be built and was refused.';
    Exit;
  end;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := SnapshotText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(SnapshotText));
end;

procedure TTyDesignerHostEngine.BindUnknownMethod(Reader: TReader;
  const AMethodName: string; var Address: CodePointer; var Error: Boolean);
begin
  Address := CodePointer(@DesignerStubHandler);
  Error := False;
end;

function TTyDesignerHostEngine.EventHandlerFor(const AComponent,
  AEventName: string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(FEventHandlers) do
    if (FEventHandlers[Index].Component = AComponent) and
      (FEventHandlers[Index].EventName = AEventName) then
      Exit(FEventHandlers[Index].HandlerName);
  Result := '';
end;

procedure TTyDesignerHostEngine.SetEventHandler(const AComponent,
  AEventName, AHandlerName: string);
var
  Index, Moved: Integer;
begin
  for Index := 0 to High(FEventHandlers) do
    if (FEventHandlers[Index].Component = AComponent) and
      (FEventHandlers[Index].EventName = AEventName) then
    begin
      if AHandlerName = '' then
      begin
        for Moved := Index to High(FEventHandlers) - 1 do
          FEventHandlers[Moved] := FEventHandlers[Moved + 1];
        SetLength(FEventHandlers, Length(FEventHandlers) - 1);
      end
      else
        FEventHandlers[Index].HandlerName := AHandlerName;
      Exit;
    end;
  if AHandlerName = '' then
    Exit;
  SetLength(FEventHandlers, Length(FEventHandlers) + 1);
  FEventHandlers[High(FEventHandlers)].Component := AComponent;
  FEventHandlers[High(FEventHandlers)].EventName := AEventName;
  FEventHandlers[High(FEventHandlers)].HandlerName := AHandlerName;
end;

procedure TTyDesignerHostEngine.SyncEventMapFromText(
  const ALfmText: string);
var
  EqualMark: Integer;
  Found: TComponent;
  FoundClass: string;
  Index: Integer;
  Info: PPropInfo;
  Line: string;
  Lines: TTyDesignerTextLines;
  Name: string;
  Prop: string;
  Stack: TTyDesignerTextLines;
  Value: string;
begin
  SetLength(FEventHandlers, 0);
  DesignerSplitLines(ALfmText, Lines);
  SetLength(Stack, 0);
  for Index := 0 to High(Lines) do
  begin
    if DesignerHeaderClass(Lines[Index], Name, FoundClass) then
    begin
      SetLength(Stack, Length(Stack) + 1);
      Stack[High(Stack)] := Name;
      Continue;
    end;
    Line := Trim(Lines[Index]);
    if Line = 'end' then
    begin
      if Length(Stack) > 0 then
        SetLength(Stack, Length(Stack) - 1);
      Continue;
    end;
    if Length(Stack) = 0 then
      Continue;
    EqualMark := Pos('=', Line);
    if EqualMark <= 0 then
      Continue;
    Prop := Trim(Copy(Line, 1, EqualMark - 1));
    Value := Trim(Copy(Line, EqualMark + 1, MaxInt));
    if (Prop = '') or (Value = '') then
      Continue;
    Found := FindNamed(Stack[High(Stack)]);
    if not Assigned(Found) then
      Continue;
    Info := GetPropInfo(Found, Prop);
    if (Info = nil) or (Info^.PropType^.Kind <> tkMethod) then
      Continue;
    SetEventHandler(Stack[High(Stack)], Prop, Value);
  end;
end;

function TTyDesignerHostEngine.MergeEventHandlers(
  const ALfmText: string): string;
var
  EndIndex: Integer;
  HeaderIndex: Integer;
  Index: Integer;
  InsertAt: Integer;
  LineIndex: Integer;
  Lines: TTyDesignerTextLines;
  PropIndex: Integer;
begin
  Result := ALfmText;
  if Length(FEventHandlers) = 0 then
    Exit;
  DesignerSplitLines(ALfmText, Lines);
  for Index := 0 to High(FEventHandlers) do
  begin
    if not DesignerComponentBlock(Lines, FEventHandlers[Index].Component,
      HeaderIndex, EndIndex) then
      Continue;
    if DesignerBlockProp(Lines, HeaderIndex, EndIndex,
      FEventHandlers[Index].EventName, PropIndex) then
      Lines[PropIndex] := DesignerLeadingSpaces(Lines[PropIndex]) +
        FEventHandlers[Index].EventName + ' = ' +
        FEventHandlers[Index].HandlerName
    else
    begin
      InsertAt := EndIndex;
      SetLength(Lines, Length(Lines) + 1);
      for LineIndex := High(Lines) downto InsertAt + 1 do
        Lines[LineIndex] := Lines[LineIndex - 1];
      Lines[InsertAt] := DesignerLeadingSpaces(Lines[HeaderIndex]) +
        '  ' + FEventHandlers[Index].EventName + ' = ' +
        FEventHandlers[Index].HandlerName;
    end;
  end;
  Result := DesignerJoinLines(Lines);
end;

function TTyDesignerHostEngine.MissingClassReason(const ALfmText: string;
  out AReason: string): Boolean;
var
  FoundClass: string;
  Header: string;
begin
  if DesignerFindMissingClass(ALfmText, FoundClass, Header) then
  begin
    FMissingClass := FoundClass;
    AReason := 'the lfm names a missing component class "' + FoundClass +
      '" at "' + Header + '" and the form is unresolved.';
    Exit(True);
  end;
  Result := False;
end;

function TTyDesignerHostEngine.ApplyEventAssignment(const AComponent,
  AEventName, AHandlerName: string; out ANewText: string): Boolean;
var
  EndIndex: Integer;
  HeaderIndex: Integer;
  InsertAt: Integer;
  LineIndex: Integer;
  Lines: TTyDesignerTextLines;
  PropIndex: Integer;
begin
  ANewText := FLfmText;
  Result := False;
  if not Assigned(FindNamed(AComponent)) then
    Exit;
  DesignerSplitLines(FLfmText, Lines);
  if not DesignerComponentBlock(Lines, AComponent, HeaderIndex,
    EndIndex) then
    Exit;
  if DesignerBlockProp(Lines, HeaderIndex, EndIndex, AEventName,
    PropIndex) then
  begin
    if AHandlerName = '' then
    begin
      for LineIndex := PropIndex to High(Lines) - 1 do
        Lines[LineIndex] := Lines[LineIndex + 1];
      SetLength(Lines, Length(Lines) - 1);
    end
    else
      Lines[PropIndex] := DesignerLeadingSpaces(Lines[PropIndex]) +
        AEventName + ' = ' + AHandlerName;
  end
  else if AHandlerName <> '' then
  begin
    InsertAt := EndIndex;
    SetLength(Lines, Length(Lines) + 1);
    for LineIndex := High(Lines) downto InsertAt + 1 do
      Lines[LineIndex] := Lines[LineIndex - 1];
    Lines[InsertAt] := DesignerLeadingSpaces(Lines[HeaderIndex]) +
      '  ' + AEventName + ' = ' + AHandlerName;
  end;
  ANewText := DesignerJoinLines(Lines);
  Result := True;
end;

procedure TTyDesignerHostEngine.AnswerRename(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TComponent;
  Index: Integer;
  LoadedText: string;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the rename was refused.';
    Exit;
  end;
  if Found = FRoot then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the root "' + FRoot.Name +
      '" cannot be renamed and the rename was refused.';
    Exit;
  end;
  if not DesignerIdentifierIsValid(ARequest.NewName) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the name "' + ARequest.NewName +
      '" is not a valid identifier and the rename was refused.';
    Exit;
  end;
  if Assigned(FindNamed(ARequest.NewName)) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the name "' + ARequest.NewName +
      '" already exists and the rename was refused.';
    Exit;
  end;
  try
    Found.Name := ARequest.NewName;
  except
    on E: Exception do
    begin
      AResponse.Outcome := dvoProtocolError;
      AResponse.Reason := 'the name "' + ARequest.NewName +
        '" could not be applied and the rename was refused.';
      Exit;
    end;
  end;
  for Index := 0 to High(FEventHandlers) do
    if FEventHandlers[Index].Component = ARequest.Component then
      FEventHandlers[Index].Component := ARequest.NewName;
  if FSelected = ARequest.Component then
    FSelected := ARequest.NewName;
  if not StreamRootToText(LoadedText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason :=
      'the renamed form could not be streamed and was refused.';
    Exit;
  end;
  FLfmText := LoadedText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

procedure TTyDesignerHostEngine.AnswerEvents(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Count: Integer;
  EventList: TTyDesignerEventList;
  Found: TComponent;
  Index: Integer;
  Names: TStringList;
  PropList: PPropList;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the events read was refused.';
    Exit;
  end;
  Names := TStringList.Create;
  try
    Names.Sorted := True;
    Names.Duplicates := dupIgnore;
    Count := GetPropList(Found.ClassType, PropList);
    try
      for Index := 0 to Count - 1 do
        if PropList^[Index]^.PropType^.Kind = tkMethod then
          Names.Add(string(PropList^[Index]^.Name));
    finally
      if Count > 0 then
        FreeMem(PropList);
    end;
    EventList := Default(TTyDesignerEventList);
    EventList.Component := ARequest.Component;
    EventList.DesignRevision := FDesignRevision;
    SetLength(EventList.Entries, Names.Count);
    for Index := 0 to Names.Count - 1 do
    begin
      EventList.Entries[Index].EventName := Names[Index];
      EventList.Entries[Index].HandlerName :=
        EventHandlerFor(ARequest.Component, Names[Index]);
      EventList.Entries[Index].IsEmpty :=
        EventList.Entries[Index].HandlerName = '';
    end;
  finally
    Names.Free;
  end;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := EventList.Encode;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(AResponse.Payload));
end;

procedure TTyDesignerHostEngine.AnswerAssignEvent(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TComponent;
  Info: PPropInfo;
  NewText: string;
begin
  Found := FindNamed(ARequest.Component);
  if not Assigned(Found) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the component "' + ARequest.Component +
      '" is unknown and the assignment was refused.';
    Exit;
  end;
  Info := GetPropInfo(Found, ARequest.EventName);
  if (Info = nil) or (Info^.PropType^.Kind <> tkMethod) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the event "' + ARequest.EventName +
      '" is unknown and the assignment was refused.';
    Exit;
  end;
  if (ARequest.HandlerName <> '') and
    not DesignerIdentifierIsValid(ARequest.HandlerName) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the handler "' + ARequest.HandlerName +
      '" is not a valid identifier and the assignment was refused.';
    Exit;
  end;
  if not ApplyEventAssignment(ARequest.Component, ARequest.EventName,
    ARequest.HandlerName, NewText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the event "' + ARequest.EventName +
      '" could not be applied and the assignment was refused.';
    Exit;
  end;
  if not LoadTextToRoot(NewText) then
  begin
    AResponse.Outcome := dvoProtocolError;
    AResponse.Reason := 'the event "' + ARequest.EventName +
      '" could not be reloaded and the assignment was refused.';
    Exit;
  end;
  FLfmText := NewText;
  BumpRevisions;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := NewText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(NewText));
end;

procedure TTyDesignerHostEngine.AnswerPrepare(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  LoadedText: string;
begin
  if ARequest.Payload <> '' then
  begin
    if ARequest.PayloadIsFile then
    begin
      if not ReadFileText(ARequest.Payload, LoadedText) then
      begin
        AResponse.Outcome := dvoProtocolError;
        AResponse.Reason :=
          'the prepare payload file could not be read and was refused.';
        Exit;
      end;
    end
    else
      LoadedText := ARequest.Payload;
    Classes.RegisterClass(TTyForm);
    Classes.RegisterClass(TATButton);
  end
  else
    LoadedText := FLfmText;
  AResponse.Outcome := dvoOk;
  AResponse.LfmDocumentVersion := ARequest.LfmDocumentVersion;
  AResponse.DesignRevision := FDesignRevision;
  AResponse.FrameGeneration := FFrameGeneration;
  AResponse.Payload := LoadedText;
  AResponse.PayloadIsFile :=
    TTyDesignerProtocol.PayloadUsesFile(Length(LoadedText));
end;

function TTyDesignerHostEngine.Handle(
  const ARequest: TTyDesignerRequest): TTyDesignerResponse;
begin
  Result := Default(TTyDesignerResponse);
  Result.Outcome := dvoProtocolError;
  Result.Correlation := ARequest.Correlation;
  Result.SessionId := FSessionId;
  Result.SessionGeneration := FSessionGeneration;
  Result.LfmDocumentVersion := FLfmVersion;
  Result.DesignRevision := FDesignRevision;
  Result.FrameGeneration := FFrameGeneration;
  Result.Reason := '';
  Result.Payload := '';
  Result.PayloadIsFile := False;
  if RefuseStale(ARequest, Result) then
    Exit;
  case ARequest.Verb of
    dsvOpen: AnswerOpen(ARequest, Result);
    dsvFrame: AnswerFrame(ARequest, Result);
    dsvScene: AnswerScene(ARequest, Result);
    dsvSelect: AnswerSelect(ARequest, Result);
    dsvMove: AnswerMove(ARequest, Result);
    dsvSetProp: AnswerSetProp(ARequest, Result);
    dsvCreate: AnswerCreate(ARequest, Result);
    dsvDelete: AnswerDelete(ARequest, Result);
    dsvResize: AnswerResize(ARequest, Result);
    dsvRename: AnswerRename(ARequest, Result);
    dsvEvents: AnswerEvents(ARequest, Result);
    dsvAssignEvent: AnswerAssignEvent(ARequest, Result);
    dsvGesture:
      begin
        Result.Outcome := dvoOk;
      end;
    dsvInspector: AnswerInspector(ARequest, Result);
    dsvPrepare: AnswerPrepare(ARequest, Result);
    dsvRestart:
      begin
        Result.Outcome := dvoOk;
      end;
    dsvProfile:
      begin
        if (ARequest.ProfileKey <> '') and
          TTyDesignerProtocol.ProfileKeyIsValid(ARequest.ProfileKey) then
          FProfileKey := ARequest.ProfileKey;
        Result.Outcome := dvoOk;
      end;
  else
    Result.Outcome := dvoProtocolError;
    Result.Reason := 'the host does not understand that request kind';
  end;
  Result.Correlation := ARequest.Correlation;
  Result.SessionId := FSessionId;
  Result.SessionGeneration := FSessionGeneration;
end;

function DesignerHostStreamText(ARoot: TComponent;
  out ALfmText: string): Boolean;
var
  BinStream: TMemoryStream;
  TextStream: TMemoryStream;
  Writer: TWriter;
  Raw: UTF8String;
begin
  ALfmText := '';
  Result := False;
  if not Assigned(ARoot) then
    Exit;
  BinStream := TMemoryStream.Create;
  try
    Writer := TWriter.Create(BinStream, 4096);
    try
      Writer.WriteRootComponent(ARoot);
    finally
      Writer.Free;
    end;
    BinStream.Position := 0;
    TextStream := TMemoryStream.Create;
    try
      ObjectBinaryToText(BinStream, TextStream);
      SetLength(Raw, TextStream.Size);
      TextStream.Position := 0;
      if TextStream.Size > 0 then
        TextStream.ReadBuffer(Raw[1], TextStream.Size);
      ALfmText := string(Raw);
      Result := True;
    finally
      TextStream.Free;
    end;
  finally
    BinStream.Free;
  end;
end;

function DesignerHostCommonProperty(const AName: string): Boolean;
begin
  Result := (AName = 'Caption') or (AName = 'Text') or
    (AName = 'Left') or (AName = 'Top') or
    (AName = 'Width') or (AName = 'Height') or
    (AName = 'Enabled') or (AName = 'Visible') or
    (AName = 'TabOrder') or (AName = 'TabStop');
end;

const
  DesignerInspectorProperties: array[0..9] of string = ('Caption', 'Text',
    'Left', 'Top', 'Width', 'Height', 'Enabled', 'Visible', 'TabOrder',
    'TabStop');

function DesignerHostInspectorSnapshot(AEngine: TTyDesignerHostEngine;
  const AComponent: string; out ASnapshotText: string): Boolean;
var
  Count, Index: Integer;
  Found: TComponent;
  Info: PPropInfo;
  Snapshot: TTyDesignerInspectorSnapshot;
begin
  ASnapshotText := '';
  Result := False;
  if not Assigned(AEngine) then
    Exit;
  Found := AEngine.FindNamed(AComponent);
  if not Assigned(Found) then
    Found := AEngine.FindNamed(AEngine.SelectedComponent);
  if not Assigned(Found) then
    Exit;
  Snapshot := Default(TTyDesignerInspectorSnapshot);
  Snapshot.Component := Found.Name;
  Snapshot.DesignRevision := AEngine.DesignRevision;
  SetLength(Snapshot.Entries, Length(DesignerInspectorProperties) + 1);
  Count := 0;
  Snapshot.Entries[Count].Path := 'Name';
  Snapshot.Entries[Count].Kind := 'text';
  Snapshot.Entries[Count].CurrentValue := Found.Name;
  Snapshot.Entries[Count].ReadOnlyReason := '';
  Inc(Count);
  for Index := 0 to High(DesignerInspectorProperties) do
  begin
    Info := GetPropInfo(Found, DesignerInspectorProperties[Index]);
    if Info = nil then
      Continue;
    Snapshot.Entries[Count].Path := DesignerInspectorProperties[Index];
    case Info^.PropType^.Kind of
      tkInteger, tkInt64, tkFloat:
        Snapshot.Entries[Count].Kind := 'number';
      tkBool, tkEnumeration:
        Snapshot.Entries[Count].Kind := 'boolean';
    else
      Snapshot.Entries[Count].Kind := 'text';
    end;
    Snapshot.Entries[Count].CurrentValue :=
      VarToStr(GetPropValue(Found, Info, True));
    Snapshot.Entries[Count].ReadOnlyReason := '';
    Inc(Count);
  end;
  SetLength(Snapshot.Entries, Count);
  ASnapshotText := Snapshot.Encode;
  Result := True;
end;

type
  TDesignerWindowCounter = class(TCustomControl)
  protected
    procedure CreateWnd; override;
  end;

var
  DesignerWindowsBuilt: Integer;

procedure TDesignerWindowCounter.CreateWnd;
begin
  Inc(DesignerWindowsBuilt);
  inherited CreateWnd;
end;

procedure ReportDesignerWindows;
var
  Engine: TTyDesignerHostEngine;
  Reason: string;
begin
  RegisterClasses([TDesignerWindowCounter]);
  DesignerWindowsBuilt := 0;
  Engine := TTyDesignerHostEngine.Create('selftest', 1, '');
  try
    if not Engine.LoadLfm('object M19Counted: TTyForm' + LineEnding +
      '  Left = 100' + LineEnding + '  Top = 100' + LineEnding +
      '  Width = 200' + LineEnding + '  Height = 120' + LineEnding +
      '  object Counter: TDesignerWindowCounter' + LineEnding +
      '    Left = 8' + LineEnding + '    Top = 8' + LineEnding +
      '    Width = 80' + LineEnding + '    Height = 24' + LineEnding +
      '  end' + LineEnding + 'end' + LineEnding, 7, Reason) then
      WriteLn('DESIGNERHOST-WINDOWS failed: ', Reason);
    WriteLn('DESIGNERHOST-WINDOWS built=', DesignerWindowsBuilt);
  finally
    Engine.Free;
  end;
end;

procedure RunDesignerHostSelfTest;
var
  StartedTick: QWord;
  ConstructMs: QWord;
  TotalMs: QWord;
  Check: QWord;
  Index: Integer;
  HostForm: TTyForm;
  HostButton: TATButton;
  Engine: TTyDesignerHostEngine;
  LfmText: string;
  Reason: string;
  RoundTrip: string;
  SceneText: string;
  FrameText: string;
  AssignRequest: TTyDesignerRequest;
  AssignResponse: TTyDesignerResponse;
  AssignRoundTrip: string;
  EventsRequest: TTyDesignerRequest;
  EventsResponse: TTyDesignerResponse;
begin
  StartedTick := GetTickCount64;
  WriteLn('tyfpcode-designer ', DesignerProtocolVersion);
  HostForm := TTyForm.CreateNew(nil);
  try
    HostForm.Name := 'M19Form';
    HostForm.SetBounds(100, 100, 480, 320);
    HostForm.Caption := 'M19Host';
    HostButton := TATButton.Create(HostForm);
    HostButton.Name := 'M19Button';
    HostButton.Parent := HostForm;
    HostButton.SetBounds(24, 24, 160, 40);
    ConstructMs := GetTickCount64 - StartedTick;
    WriteLn('DESIGNERHOST-ROOT class=', HostForm.ClassName,
      ' name=', HostForm.Name,
      ' w=', HostForm.Width, ' h=', HostForm.Height);
    WriteLn('DESIGNERHOST-CHILD class=', HostButton.ClassName,
      ' name=', HostButton.Name,
      ' l=', HostButton.Left, ' t=', HostButton.Top,
      ' w=', HostButton.Width, ' h=', HostButton.Height);
    Engine := TTyDesignerHostEngine.Create('selftest', 1, '');
    try
      if not DesignerHostStreamText(HostForm, LfmText) then
      begin
        WriteLn('DESIGNERHOST-FAILED the form could not be streamed');
        Halt(1);
      end;
    finally
      Engine.Free;
    end;
  finally
    HostForm.Free;
  end;
  WriteLn('DESIGNERHOST-LFM bytes=', Length(LfmText));
  ReportDesignerWindows;
  Engine := TTyDesignerHostEngine.Create('selftest', 1, '');
  try
    RoundTrip := 'MISMATCH';
    if Engine.LoadLfm(LfmText, 7, Reason) then
    begin
      if (Engine.RootClassName = 'TTyForm') and
        (Engine.RootName = 'M19Form') and (Engine.ChildCount = 1) and
        (Engine.ChildClassName(0) = 'TATButton') and
        (Engine.ChildName(0) = 'M19Button') then
        RoundTrip := 'MATCH';
      WriteLn('DESIGNERHOST-READBACK class=', Engine.RootClassName,
        ' name=', Engine.RootName,
        ' children=', Engine.ChildCount);
    end
    else
      WriteLn('DESIGNERHOST-READBACK failed: ', Reason);
    WriteLn('DESIGNERHOST-ROUNDTRIP ', RoundTrip);
    SceneText := Engine.BuildScenePayload;
    FrameText := Engine.BuildFramePayload;
    Check := 0;
    for Index := 1 to Length(SceneText) do
      Check := Check + Ord(SceneText[Index]);
    WriteLn('DESIGNERHOST-SCENE bytes=', Length(SceneText),
      ' sum=', Check);
    Check := 0;
    for Index := 1 to Length(FrameText) do
      Check := Check + Ord(FrameText[Index]);
    WriteLn('DESIGNERHOST-FRAME bytes=', Length(FrameText),
      ' sum=', Check);
    WriteLn('DESIGNERHOST-REVISIONS design=', Engine.DesignRevision,
      ' frame=', Engine.FrameGeneration,
      ' match=', (Engine.DesignRevision = Engine.FrameGeneration));
    AssignRoundTrip := 'MISMATCH';
    AssignRequest := Default(TTyDesignerRequest);
    AssignRequest.Verb := dsvAssignEvent;
    AssignRequest.Correlation := 91;
    AssignRequest.SessionId := 'selftest';
    AssignRequest.SessionGeneration := 1;
    AssignRequest.LfmDocumentVersion := 7;
    AssignRequest.DesignRevision := Engine.DesignRevision;
    AssignRequest.FrameGeneration := Engine.FrameGeneration;
    AssignRequest.Component := 'M19Button';
    AssignRequest.EventName := 'OnClick';
    AssignRequest.HandlerName := 'M19ButtonClick';
    AssignResponse := Engine.Handle(AssignRequest);
    if (AssignResponse.Outcome = dvoOk) and
      (Pos('M19ButtonClick', AssignResponse.Payload) > 0) and
      Engine.LoadLfm(AssignResponse.Payload, 7, Reason) then
    begin
      EventsRequest := Default(TTyDesignerRequest);
      EventsRequest.Verb := dsvEvents;
      EventsRequest.Correlation := 92;
      EventsRequest.SessionId := 'selftest';
      EventsRequest.SessionGeneration := 1;
      EventsRequest.LfmDocumentVersion := 7;
      EventsRequest.DesignRevision := Engine.DesignRevision;
      EventsRequest.FrameGeneration := Engine.FrameGeneration;
      EventsRequest.Component := 'M19Button';
      EventsResponse := Engine.Handle(EventsRequest);
      if (EventsResponse.Outcome = dvoOk) and
        (Pos('M19ButtonClick', EventsResponse.Payload) > 0) then
        AssignRoundTrip := 'MATCH';
    end;
    WriteLn('DESIGNERHOST-EVENT assign=', AssignRoundTrip);
    TotalMs := GetTickCount64 - StartedTick;
    WriteLn('DESIGNERHOST-CONSTRUCT ms=', ConstructMs);
    WriteLn('DESIGNERHOST-TOTAL ms=', TotalMs);
    if RoundTrip <> 'MATCH' then
      Halt(1);
    if Engine.DesignRevision <> Engine.FrameGeneration then
      Halt(1);
    if AssignRoundTrip <> 'MATCH' then
      Halt(1);
  finally
    Engine.Free;
  end;
end;

end.
