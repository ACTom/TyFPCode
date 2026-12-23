unit tyfpcode.designerhost.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, ExtCtrls, fpjson, tyfpcode.design.protocol,
  tyfpcode.design.details, tyfpcode.designerhost.forms,
  tyfpcode.designerhost.bridge, tyfpcode.designerhost.inspector,
  tyfpcode.designerhost.changes;

type
  TTyDesignerNotice = procedure(Sender: TObject;
    const AResponse: TTyDesignerResponse) of object;

  TTyDesignPixels = array of LongWord;

  TTyDesignerHostEngine = class
  private
    FComputed: TStringArray;
    FDesk: TRect;
    FChanges: TTyDesignChanges;
    FDesignRevision: Int64;
    FEnvironment: TTyDesignEnvironment;
    FFrameFiles: TStringList;
    FDrawn: TTyDesignPixels;
    FFrameFolder: string;
    FKept: string;
    FTouched: Boolean;
    FWatch: TTimer;
    FIconFile: string;
    FFrameNumber: Int64;
    FForms: TTyDesignForms;
    FHandling: Boolean;
    FInspector: TTyDesignInspector;
    FLfmVersion: Int64;
    FNoticePending: Boolean;
    FPumping: Boolean;
    FOnNotice: TTyDesignerNotice;
    FRoot: TComponent;
    FSessionGeneration: Int64;
    FSessionId: string;
    FStage: TForm;
    FText: string;
    FWritten: string;
    function ChangeAnswer(const ARenames: TTyDesignChange;
      const ALabel: string): string;
    function FolderForFrames: string;
    function Handlers: TJSONArray;
    function RenderFrame: string;
    function WindowSeen(const AClass: string): Boolean;
    procedure AnswerCatalog(var AResponse: TTyDesignerResponse);
    procedure AnswerChange(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerInspect(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerOpen(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure AnswerPress(const ARequest: TTyDesignerRequest;
      var AResponse: TTyDesignerResponse);
    procedure Describe(var AResponse: TTyDesignerResponse);
    procedure FreeRoot;
    procedure HandleEnvironmentChange(Sender: TObject);
    procedure KeepOneFrameFile(const APath: string);
    procedure RestoreText;
    procedure SendNotice(Data: PtrInt);
    procedure ChangeClass(const AName, AClassText: string);
    procedure Reread(const AText: string;
      out AResponse: TTyDesignerResponse);
    procedure StageRoot(ARoot: TComponent);
    procedure Draw;
    function FrameWritten: string;
    procedure HandleInput(Sender: TObject; Msg: Cardinal);
    procedure HandleWatch(Sender: TObject);
  public
    constructor Create(const ASessionId: string;
      ASessionGeneration: Int64);
    destructor Destroy; override;
    function Handle(const ARequest: TTyDesignerRequest): TTyDesignerResponse;
    function DialogOpen: Boolean;
    function WindowOpen: Boolean;
    procedure RaiseWindow;
    procedure DropPaints;
    function IsDialog(AForm: TCustomForm): Boolean;
    function Scene: string;
    property Desk: TRect read FDesk;
    property DesignRevision: Int64 read FDesignRevision;
    property Environment: TTyDesignEnvironment read FEnvironment;
    property Forms_: TTyDesignForms read FForms;
    property Handling: Boolean read FHandling;
    property Root: TComponent read FRoot;
    property SessionGeneration: Int64 read FSessionGeneration;
    property SessionId: string read FSessionId;
    property Text: string read FText;
    property OnNotice: TTyDesignerNotice read FOnNotice write FOnNotice;
  end;

implementation

uses
  Windows, TypInfo, Graphics, ComCtrls, Menus, LCLProc, LCLType, LMessages,
  tyfpcode.design.lfmtext, tyfpcode.designerhost.classes, tyfpcode.designerhost.profile,
  tyfpcode.designerhost.images, tyfpcode.designerhost.painter;

resourcestring
  ClassStays = 'The class of %s cannot be changed.';
  ClassUnknown = 'The designer has no class %s.';

const
  StageSize = 4096;
  StageOrigin = -32000;
  FramesKept = 2;
  WatchMs = 200;
  OpaqueBgra = LongWord($FF000000);
  SystemDialogClass = '#32770';

type
  TTyControlAccess = class(TControl);

constructor TTyDesignerHostEngine.Create(const ASessionId: string;
  ASessionGeneration: Int64);
begin
  inherited Create;
  FSessionId := ASessionId;
  if FSessionId = '' then
    FSessionId := 'designer-1';
  FSessionGeneration := ASessionGeneration;
  if FSessionGeneration <= 0 then
    FSessionGeneration := 1;
  FFrameFiles := TStringList.Create;
  FForms := TTyDesignForms.Create;
  FForms.OnStage := @StageRoot;
  FEnvironment := TTyDesignEnvironment.Create(FForms);
  FEnvironment.OnChange := @HandleEnvironmentChange;
  FInspector := TTyDesignInspector.Create(FEnvironment);
  FChanges := TTyDesignChanges.Create(FEnvironment, FInspector);
  FWatch := TTimer.Create(nil);
  FWatch.Enabled := False;
  FWatch.Interval := WatchMs;
  FWatch.OnTimer := @HandleWatch;
  Application.AddOnUserInputHandler(@HandleInput);
end;

destructor TTyDesignerHostEngine.Destroy;
var
  Index: Integer;
begin
  Application.RemoveAsyncCalls(Self);
  Application.RemoveOnUserInputHandler(@HandleInput);
  FWatch.Free;
  FEnvironment.OnChange := nil;
  FreeRoot;
  FChanges.Free;
  FInspector.Free;
  FEnvironment.Free;
  FForms.Free;
  if Assigned(FStage) then
    FStage.Designer := nil;
  FStage.Free;
  for Index := 0 to FFrameFiles.Count - 1 do
    SysUtils.DeleteFile(FFrameFiles[Index]);
  FFrameFiles.Free;
  if FIconFile <> '' then
    SysUtils.DeleteFile(FIconFile);
  if FFrameFolder <> '' then
    RemoveDir(FFrameFolder);
  inherited Destroy;
end;

procedure TTyDesignerHostEngine.FreeRoot;
begin
  FEnvironment.Detach;
  if Assigned(FStage) then
    FStage.Designer := nil;
  FreeAndNil(FRoot);
end;

procedure TTyDesignerHostEngine.StageRoot(ARoot: TComponent);
begin
  if not (ARoot is TControl) then
    Exit;
  if not Assigned(FStage) then
  begin
    FStage := TForm.CreateNew(nil);
    FStage.BorderStyle := bsNone;
    FStage.ShowInTaskBar := stNever;
    FStage.SetBounds(StageOrigin, StageOrigin, StageSize, StageSize);
    FStage.HandleNeeded;
    SetWindowLong(FStage.Handle, GWL_EXSTYLE, GetWindowLong(FStage.Handle,
      GWL_EXSTYLE) or WS_EX_NOACTIVATE or WS_EX_TOOLWINDOW);
    FStage.Visible := True;
  end;
  if ARoot is TCustomForm then
    TCustomForm(ARoot).Designer := FEnvironment.Designer;
  TControl(ARoot).Parent := FStage;
end;

function DesignComputed: TStringArray;
begin
  Result := ['Constraints.MinHeight', 'Constraints.MinWidth'];
end;

function ProcessRuns(AProcessId: DWORD): Boolean;
var
  Process: THandle;
begin
  Process := OpenProcess(SYNCHRONIZE, False, AProcessId);
  if Process = 0 then
    Exit(GetLastError = ERROR_ACCESS_DENIED);
  Result := WaitForSingleObject(Process, 0) = WAIT_TIMEOUT;
  CloseHandle(Process);
end;

procedure RemoveFramesIn(const AFolder: string);
var
  Found: TSearchRec;
begin
  if SysUtils.FindFirst(AFolder + '*.bgra', faAnyFile, Found) = 0 then
    try
      repeat
        SysUtils.DeleteFile(AFolder + Found.Name);
      until SysUtils.FindNext(Found) <> 0;
    finally
      SysUtils.FindClose(Found);
    end;
  RemoveDir(AFolder);
end;

procedure RemoveFramesOfEndedHosts(const AFolder: string);
var
  Found: TSearchRec;
  Owner: LongWord;
begin
  if SysUtils.FindFirst(AFolder + '*', faDirectory, Found) = 0 then
    try
      repeat
        if (Found.Attr and faDirectory <> 0) and
          TryStrToDWord(Found.Name, Owner) and not ProcessRuns(Owner) then
          RemoveFramesIn(AFolder + Found.Name + PathDelim);
      until SysUtils.FindNext(Found) <> 0;
    finally
      SysUtils.FindClose(Found);
    end;
end;

function TTyDesignerHostEngine.FolderForFrames: string;
var
  Shared: string;
begin
  if FFrameFolder = '' then
  begin
    Shared := IncludeTrailingPathDelimiter(GetTempDir(False)) +
      'tyfpcode-designer' + PathDelim;
    RemoveFramesOfEndedHosts(Shared);
    FFrameFolder := Shared + IntToStr(GetProcessID) + PathDelim;
  end;
  ForceDirectories(FFrameFolder);
  Result := FFrameFolder;
end;

procedure TTyDesignerHostEngine.KeepOneFrameFile(const APath: string);
begin
  FFrameFiles.Add(APath);
  while FFrameFiles.Count > FramesKept do
  begin
    SysUtils.DeleteFile(FFrameFiles[0]);
    FFrameFiles.Delete(0);
  end;
end;

procedure TTyDesignerHostEngine.DropPaints;
begin
  if Assigned(FStage) and FStage.HandleAllocated then
    RedrawWindow(FStage.Handle, nil, 0, RDW_VALIDATE or RDW_ALLCHILDREN or
      RDW_NOERASE or RDW_NOFRAME or RDW_NOINTERNALPAINT);
end;

procedure TTyDesignerHostEngine.HandleInput(Sender: TObject; Msg: Cardinal);
begin
  FTouched := True;
end;

procedure TTyDesignerHostEngine.HandleWatch(Sender: TObject);
var
  Before: TTyDesignPixels;
  Response: TTyDesignerResponse;
begin
  if not FTouched or (Application.ModalLevel = 0) or
    not Assigned(FOnNotice) or not (FRoot is TWinControl) then
    Exit;
  FTouched := False;
  Before := FDrawn;
  Draw;
  if (Length(Before) = Length(FDrawn)) and ((Length(FDrawn) = 0) or
    (CompareDWord(Before[0], FDrawn[0], Length(FDrawn)) = 0)) then
    Exit;
  Response := Default(TTyDesignerResponse);
  Response.Verb := dsvFrame;
  Response.Outcome := dvoOk;
  Response.Payload := FrameWritten;
  Describe(Response);
  FOnNotice(Self, Response);
end;

function TTyDesignerHostEngine.RenderFrame: string;
begin
  if not (FRoot is TWinControl) then
    Exit('{"design":' + IntToStr(FDesignRevision) +
      ',"width":0,"height":0,"pixels":false}');
  TWinControl(FRoot).HandleNeeded;
  DropPaints;
  FPumping := True;
  try
    Application.ProcessMessages;
  finally
    FPumping := False;
  end;
  Draw;
  Result := FrameWritten;
end;

procedure TTyDesignerHostEngine.Draw;
var
  Bitmap: TBitmap;
  Control: TWinControl;
  Index, Y: Integer;
begin
  Control := TWinControl(FRoot);
  FDrawn := nil;
  SetLength(FDrawn, Control.Width * Control.Height);
  Bitmap := TBitmap.Create;
  try
    Bitmap.PixelFormat := pf32bit;
    Bitmap.SetSize(Control.Width, Control.Height);
    PaintDesignTo(Control, Bitmap.Canvas);
    for Y := 0 to Control.Height - 1 do
      Move(Bitmap.ScanLine[Y]^, FDrawn[Y * Control.Width],
        Control.Width * SizeOf(LongWord));
  finally
    Bitmap.Free;
  end;
  for Index := 0 to High(FDrawn) do
    FDrawn[Index] := FDrawn[Index] or OpaqueBgra;
end;

function TTyDesignerHostEngine.FrameWritten: string;
var
  Path: string;
  Stream: TFileStream;
begin
  Inc(FFrameNumber);
  Path := FolderForFrames + FSessionId + '-' + IntToStr(FFrameNumber) +
    '.bgra';
  Stream := TFileStream.Create(Path, fmCreate);
  try
    if Length(FDrawn) > 0 then
      Stream.WriteBuffer(FDrawn[0], Length(FDrawn) * SizeOf(LongWord));
  finally
    Stream.Free;
  end;
  KeepOneFrameFile(Path);
  Result := '{"design":' + IntToStr(FDesignRevision) + ',"width":' +
    IntToStr(TWinControl(FRoot).Width) + ',"height":' +
    IntToStr(TWinControl(FRoot).Height) +
    ',"pixels":true,"file":"' + StringToJSONString(Path) + '"}';
end;

function TTyDesignerHostEngine.Handlers: TJSONArray;
var
  Index: Integer;
  Known: TStringList;

  procedure Collect(AComponent: TComponent);
  var
    Count, Place: Integer;
    Name, Signature, Units: string;
    Properties: PPropList;
  begin
    Count := GetPropList(AComponent, Properties);
    try
      for Place := 0 to Count - 1 do
      begin
        if Properties^[Place]^.PropType^.Kind <> tkMethod then
          Continue;
        Name := DesignMethodName(GetMethodProp(AComponent,
          Properties^[Place]));
        if (Name = '') or (Known.IndexOf(Name) >= 0) then
          Continue;
        Known.Add(Name);
        Signature := MethodSignature(Properties^[Place]^.PropType, Units);
        Result.Add(TJSONArray.Create([Name, Signature, Units]));
      end;
    finally
      if Count > 0 then
        FreeMem(Properties);
    end;
  end;

begin
  Result := TJSONArray.Create;
  Known := TStringList.Create;
  try
    Known.CaseSensitive := False;
    Collect(FRoot);
    for Index := 0 to FRoot.ComponentCount - 1 do
      Collect(FRoot.Components[Index]);
  finally
    Known.Free;
  end;
end;

function TTyDesignerHostEngine.Scene: string;
var
  Entries: TJSONArray;
  RootEntry, SceneObject: TJSONObject;

  function Shown(AControl: TControl): Boolean;
  begin
    Result := AControl.Visible or
      not (csNoDesignVisible in AControl.ControlStyle);
  end;

  procedure DescribeAnchors(AControl: TControl; AEntry: TJSONObject);
  var
    Entries_: TJSONArray;
    Kind: TAnchorKind;
    Known: Boolean;
    Target: string;
  begin
    Known := AControl.Anchors = [akLeft, akTop];
    for Kind in DesignAnchorKinds do
      Known := Known and not Assigned(AControl.AnchorSide[Kind].Control) and
        (DesignSpacing(AControl, Kind) = 0);
    if Known then
      Exit;
    Entries_ := TJSONArray.Create;
    AEntry.Add('anchors', Entries_);
    for Kind in DesignAnchorKinds do
    begin
      Target := '';
      if AControl.AnchorSide[Kind].Control = FRoot then
        Target := FRoot.Name
      else if Assigned(AControl.AnchorSide[Kind].Control) then
        Target := FEnvironment.PathOf(AControl.AnchorSide[Kind].Control);
      Entries_.Add(TJSONObject.Create(['held', Kind in AControl.Anchors,
        'to', Target, 'side', Ord(AControl.AnchorSide[Kind].Side),
        'space', DesignSpacing(AControl, Kind)]));
    end;
  end;

  procedure Describe_(AComponent: TComponent; const APrefix: string);
  var
    Control: TControl;
    Entry: TJSONObject;
    Index: Integer;
    Parent: TComponent;
    Place: TPoint;
  begin
    if AComponent.Name <> '' then
    begin
      Entry := TJSONObject.Create;
      Entries.Add(Entry);
      Entry.Add('name', APrefix + AComponent.Name);
      Entry.Add('class', AComponent.ClassName);
      Parent := nil;
      if AComponent.HasParent then
        Parent := AComponent.GetParentComponent;
      if Assigned(Parent) and (Parent <> FRoot) then
        Entry.Add('parent', FEnvironment.PathOf(Parent))
      else if Assigned(Parent) then
        Entry.Add('parent', FRoot.Name);
      if csAncestor in AComponent.ComponentState then
        Entry.Add('inherited', True);
      if csInline in AComponent.ComponentState then
        Entry.Add('inline', True);
      if AComponent is TControl then
      begin
        Control := TControl(AComponent);
        Place := Classes.Point(Control.Left, Control.Top);
        if Assigned(Control.Parent) and (Control.Parent <> FRoot) and
          (FRoot is TWinControl) then
          Place := Control.Parent.ClientToParent(Place, TWinControl(FRoot));
        Entry.Add('left', Control.Left);
        Entry.Add('top', Control.Top);
        Entry.Add('width', Control.Width);
        Entry.Add('height', Control.Height);
        Entry.Add('x', Place.X);
        Entry.Add('y', Place.Y);
        Entry.Add('visible', Shown(Control));
        if Assigned(Control.Parent) then
          Entry.Add('z', Control.Parent.GetControlIndex(Control));
        if Control.Align <> alNone then
          Entry.Add('align', Ord(Control.Align));
        if Control.BorderSpacing.Around <> 0 then
          Entry.Add('around', Control.BorderSpacing.Around);
        DescribeAnchors(Control, Entry);
        if TTyControlAccess(Control).AutoSize then
          Entry.Add('autosize', True);
        if FEnvironment.AcceptsChildren(Control) then
          Entry.Add('container', True);
        if Control is TWinControl then
          Entry.Add('tab', TWinControl(Control).TabOrder);
        if (Control.Caption <> '') and (Length(Control.Caption) < 80) then
          Entry.Add('text', Control.Caption);
      end
      else
      begin
        Entry.Add('left', LeftOf(AComponent));
        Entry.Add('top', TopOf(AComponent));
        if AComponent is TMenu then
          Entry.Add('menu', True);
        if AComponent is TMenuItem then
        begin
          Entry.Add('menuitem', True);
          Entry.Add('z', TMenuItem(AComponent).MenuIndex);
          Entry.Add('text', TMenuItem(AComponent).Caption);
          if TMenuItem(AComponent).ShortCut <> 0 then
            Entry.Add('shortcut',
              ShortCutToText(TMenuItem(AComponent).ShortCut));
        end;
      end;
    end;
    if csInline in AComponent.ComponentState then
      for Index := 0 to AComponent.ComponentCount - 1 do
        Describe_(AComponent.Components[Index], APrefix + AComponent.Name +
          '.');
  end;

var
  Index: Integer;
begin
  SceneObject := TJSONObject.Create;
  try
    SceneObject.Add('design', FDesignRevision);
    RootEntry := TJSONObject.Create;
    SceneObject.Add('root', RootEntry);
    Entries := TJSONArray.Create;
    SceneObject.Add('children', Entries);
    if Assigned(FRoot) then
    begin
      RootEntry.Add('name', FRoot.Name);
      RootEntry.Add('class', FRoot.ClassName);
      if (FRoot is TCustomForm) and Assigned(TCustomForm(FRoot).Menu) then
        RootEntry.Add('menu', TCustomForm(FRoot).Menu.Name);
      if FRoot is TControl then
      begin
        RootEntry.Add('left', TControl(FRoot).Left);
        RootEntry.Add('top', TControl(FRoot).Top);
        RootEntry.Add('width', TControl(FRoot).Width);
        RootEntry.Add('height', TControl(FRoot).Height);
      end;
      for Index := 0 to FRoot.ComponentCount - 1 do
        Describe_(FRoot.Components[Index], '');
      SceneObject.Add('handlers', Handlers);
    end;
    Result := SceneObject.AsJSON;
  finally
    SceneObject.Free;
  end;
end;

procedure TTyDesignerHostEngine.Describe(var AResponse: TTyDesignerResponse);
begin
  AResponse.SessionId := FSessionId;
  AResponse.SessionGeneration := FSessionGeneration;
  AResponse.LfmDocumentVersion := FLfmVersion;
  AResponse.DesignRevision := FDesignRevision;
end;

procedure TTyDesignerHostEngine.AnswerOpen(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Folder: string;
  NewRoot: TComponent;
begin
  FreeRoot;
  FText := '';
  FWritten := '';
  FForms.SearchPaths.Clear;
  for Folder in SplitNames(ARequest.Folders) do
    FForms.SearchPaths.Add(Folder);
  FLfmVersion := ARequest.LfmDocumentVersion;
  Inc(FDesignRevision);
  DesignFolder := ExtractFilePath(ARequest.Path);
  try
    NewRoot := FForms.Read(ARequest.Payload, ARequest.Path,
      ARequest.UnitText);
  except
    on E: ETyDesignForm do
    begin
      AResponse.Outcome := dvoRefused;
      AResponse.Reason := E.Message;
      AResponse.MissingClass := E.MissingClass;
      Exit;
    end;
  end;
  FRoot := NewRoot;
  FEnvironment.Attach(FRoot, FStage);
  if FRoot is TWinControl then
    TWinControl(FRoot).HandleNeeded;
  FText := ARequest.Payload;
  FWritten := FForms.Write(FRoot);
  AResponse.Outcome := dvoOk;
  AResponse.Reason := FForms.Unresolved.CommaText;
  AResponse.Payload := Scene;
end;

procedure TTyDesignerHostEngine.RestoreText;
var
  Response: TTyDesignerResponse;
begin
  Reread(FText, Response);
end;

procedure TTyDesignerHostEngine.Reread(const AText: string;
  out AResponse: TTyDesignerResponse);
var
  Request: TTyDesignerRequest;
begin
  Request := Default(TTyDesignerRequest);
  Request.Payload := AText;
  Request.LfmDocumentVersion := FLfmVersion;
  Request.Folders := JoinNames(FForms.SearchPaths.ToStringArray);
  if Assigned(FForms.RootSource) then
  begin
    Request.Path := FForms.RootSource.LfmPath;
    Request.UnitText := FForms.RootSource.UnitText;
  end;
  AResponse := Default(TTyDesignerResponse);
  AnswerOpen(Request, AResponse);
end;

procedure TTyDesignerHostEngine.ChangeClass(const AName, AClassText: string);
var
  Changed: TComponent;
  OldText, OldWritten: string;
  Response: TTyDesignerResponse;
  Signatures: TStringList;

  procedure ListEvents(AForgetOthers: Boolean);
  var
    Count, Index: Integer;
    Old, Units: string;
    Properties: PPropList;
  begin
    Count := GetPropList(Changed, Properties);
    try
      for Index := 0 to Count - 1 do
      begin
        if Properties^[Index]^.PropType^.Kind <> tkMethod then
          Continue;
        Old := MethodSignature(Properties^[Index]^.PropType, Units);
        if not AForgetOthers then
          Signatures.Values[Properties^[Index]^.Name] := Old
        else if (DesignMethodName(GetMethodProp(Changed,
          Properties^[Index])) <> '') and
          (Signatures.Values[Properties^[Index]^.Name] <> Old) then
          SetMethodProp(Changed, Properties^[Index], Default(TMethod));
      end;
    finally
      if Count > 0 then
        FreeMem(Properties);
    end;
  end;

begin
  Changed := FRoot.FindComponent(AName);
  if not Assigned(Changed) or
    (Changed.ComponentState * [csAncestor, csInline] <> []) then
    raise ETyDesignChange.CreateFmt(ClassStays, [AName]);
  if not Assigned(DesignRegistry.Find(AClassText)) then
    raise ETyDesignChange.CreateFmt(ClassUnknown, [AClassText]);
  OldText := FText;
  OldWritten := FWritten;
  Signatures := TStringList.Create;
  try
    ListEvents(False);
    FForms.Forgiving := True;
    try
      Reread(LfmWithClass(OldText, AName, AClassText), Response);
    finally
      FForms.Forgiving := False;
    end;
    FText := OldText;
    if Response.Outcome <> dvoOk then
      raise ETyDesignChange.Create(Response.Reason);
    FWritten := OldWritten;
    FEnvironment.BeginChange;
    Changed := FRoot.FindComponent(AName);
    ListEvents(True);
    FEnvironment.Select([Changed]);
  finally
    Signatures.Free;
  end;
end;

function TTyDesignerHostEngine.ChangeAnswer(const ARenames: TTyDesignChange;
  const ALabel: string): string;
var
  Change: TTyDesignChange;
  Index: Integer;
  Written: string;
begin
  Change := ARenames;
  Written := FForms.Write(FRoot);
  Change.Changed := Written <> FWritten;
  if Change.Changed then
  begin
    FText := PatchLfm(FText, FWritten, Written, FComputed, FKept);
    FWritten := Written;
    Inc(FDesignRevision);
    Change.Lfm := FText;
  end;
  Change.LabelText := ALabel;
  SetLength(Change.Selection, FEnvironment.Selection.Count);
  for Index := 0 to High(Change.Selection) do
    Change.Selection[Index] := FEnvironment.PathOf(
      FEnvironment.Selection[Index]);
  Change.ShowMethod := FEnvironment.ShowMethod;
  SetLength(Change.Methods, Length(FEnvironment.Wanted));
  for Index := 0 to High(Change.Methods) do
  begin
    Change.Methods[Index].Name := FEnvironment.Wanted[Index].Name;
    Change.Methods[Index].Signature := FEnvironment.Wanted[Index].Signature;
    Change.Methods[Index].Units := SplitNames(
      FEnvironment.Wanted[Index].Units);
  end;
  Change.Units := FEnvironment.UnitsWanted.ToStringArray;
  Change.Scene := Scene;
  Result := EncodeDesignChange(Change);
end;

procedure TTyDesignerHostEngine.AnswerChange(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Request: TTyDesignRequest;
begin
  Request := Default(TTyDesignRequest);
  Request.Operation := ARequest.Operation;
  Request.Selection := SplitNames(ARequest.Components);
  Request.Name := ARequest.Name;
  Request.Value := ARequest.Value;
  Request.Parent := ARequest.ParentName;
  Request.ClassText := ARequest.ClassText;
  Request.Left := ARequest.Left;
  Request.Top := ARequest.Top;
  Request.Width := ARequest.Width;
  Request.Height := ARequest.Height;
  Request.Text := ARequest.Payload;
  FComputed := DesignComputed;
  FKept := '';
  if Request.Operation = 'paste' then
    FKept := Request.Text;
  if Pos('Constraints', Request.Name) = 1 then
    FComputed := nil;
  if (Request.Operation = 'edit') or (Request.Operation = 'verb') or
    (Request.Operation = 'default') then
    FDesk := Classes.Bounds(Request.Left, Request.Top, Request.Width,
      Request.Height);
  FEnvironment.BeginChange;
  FTouched := False;
  FWatch.Enabled := True;
  try
    if Request.Operation = 'class' then
    begin
      ChangeClass(ARequest.Components, Request.ClassText);
      AResponse.Payload := ChangeAnswer(Default(TTyDesignChange),
        'Change ' + ARequest.Components + ' to ' + Request.ClassText);
    end
    else
    begin
      FChanges.Run(Request);
      AResponse.Payload := ChangeAnswer(FChanges.Renames,
        FChanges.LabelText);
    end;
    AResponse.Outcome := dvoOk;
  except
    on E: Exception do
    begin
      AResponse.Outcome := dvoRefused;
      AResponse.Reason := E.Message;
      RestoreText;
    end;
  end;
  FWatch.Enabled := False;
end;

procedure TTyDesignerHostEngine.AnswerInspect(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Found: TPersistent;
  Items: array of TPersistent;
  Path: string;
begin
  Items := nil;
  for Path in SplitNames(ARequest.Components) do
  begin
    Found := FEnvironment.PersistentAt(Path);
    if not Assigned(Found) then
      Continue;
    SetLength(Items, Length(Items) + 1);
    Items[High(Items)] := Found;
  end;
  FEnvironment.Select(Items);
  AResponse.Payload := EncodeDesignRows(FInspector.Snapshot(
    FEnvironment.Selection, ARequest.Value));
  AResponse.Outcome := dvoOk;
end;

procedure TTyDesignerHostEngine.AnswerCatalog(
  var AResponse: TTyDesignerResponse);
var
  Icons: TFileStream;
  Index: Integer;
  Item: TTyRegisteredComponent;
  Items: TTyDesignComponents;
begin
  Items := Default(TTyDesignComponents);
  Items.IconFile := FolderForFrames + 'icons.bgra';
  Items.IconSize := DesignIconSize;
  Icons := TFileStream.Create(Items.IconFile, fmCreate);
  try
    for Index := 0 to DesignRegistry.Count - 1 do
    begin
      Item := DesignRegistry[Index];
      SetLength(Items.Items, Length(Items.Items) + 1);
      with Items.Items[High(Items.Items)] do
      begin
        ClassText := Item.ClassRef.ClassName;
        Page := Item.Page;
        UnitText := Item.UnitText;
        PackageText := Item.PackageName;
        IsControl := Item.ClassRef.InheritsFrom(TControl);
        Icon := -1;
        if WriteComponentIcon(Item.ClassRef, Icons) then
        begin
          Icon := Items.IconCount;
          Inc(Items.IconCount);
        end;
      end;
    end;
    AppendSmallIcons(Icons, Items.IconCount, DesignSmallIconSize);
  finally
    Icons.Free;
  end;
  FIconFile := Items.IconFile;
  Items.Problems := DesignRegistry.Problems.ToStringArray;
  AResponse.Payload := EncodeDesignComponents(Items);
  AResponse.Outcome := dvoOk;
end;

procedure TTyDesignerHostEngine.AnswerPress(
  const ARequest: TTyDesignerRequest; var AResponse: TTyDesignerResponse);
var
  Control: TControl;
  Keys: PtrInt;
  Page: Integer;
  Place: TPoint;
  Taken: PtrInt;
  Window: TWinControl;
begin
  AResponse.Outcome := dvoOk;
  if not (FEnvironment.PersistentAt(ARequest.Components) is TControl) then
    Exit;
  Control := TControl(FEnvironment.PersistentAt(ARequest.Components));
  if Control is TWinControl then
    Window := TWinControl(Control)
  else
    Window := Control.Parent;
  if not Assigned(Window) or not Window.HandleAllocated then
    Exit;
  Place := Classes.Point(ARequest.Left, ARequest.Top);
  Keys := MK_LBUTTON;
  FEnvironment.BeginChange;
  if Control is TPageControl then
  begin
    Page := TPageControl(Control).IndexOfPageAt(
      Place.X + Control.ControlOrigin.X - Control.ClientOrigin.X,
      Place.Y + Control.ControlOrigin.Y - Control.ClientOrigin.Y);
    if (Page < 0) or (Page = TPageControl(Control).ActivePageIndex) then
      Exit;
    TPageControl(Control).ActivePageIndex := Page;
    AResponse.Payload := ChangeAnswer(Default(TTyDesignChange),
      'Show a page of ' + ARequest.Components);
    Exit;
  end;
  Taken := Control.Perform(CM_DESIGNHITTEST, Keys, LPARAM(LongWord(
    Word(Place.X)) or (LongWord(Word(Place.Y)) shl 16)));
  if (Taken = 0) and not (csDesignInteractive in Control.ControlStyle) then
    Exit;
  FEnvironment.Passing := True;
  try
    SendMessage(Window.Handle, WM_LBUTTONDOWN, Keys, LPARAM(LongWord(
      Word(Place.X)) or (LongWord(Word(Place.Y)) shl 16)));
    SendMessage(Window.Handle, WM_LBUTTONUP, 0, LPARAM(LongWord(
      Word(Place.X)) or (LongWord(Word(Place.Y)) shl 16)));
  finally
    FEnvironment.Passing := False;
  end;
  AResponse.Payload := ChangeAnswer(Default(TTyDesignChange),
    'Edit ' + ARequest.Components);
end;

function TTyDesignerHostEngine.IsDialog(AForm: TCustomForm): Boolean;
begin
  Result := (AForm <> FStage) and (AForm <> FRoot) and
    (GetParentForm(AForm) = AForm) and not Assigned(AForm.Parent);
end;

type
  TTyDialogSearch = record
    Stage: HWND;
    Found: Boolean;
    ClassText: string;
    Window: HWND;
  end;
  PTyDialogSearch = ^TTyDialogSearch;

function NoteDialog(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Bounds: TRect;
  Named: string;
  Search: PTyDialogSearch;
begin
  Search := PTyDialogSearch(AData);
  if (AWindow <> Search^.Stage) and IsWindowVisible(AWindow) then
  begin
    GetWindowRect(AWindow, Bounds);
    SetLength(Named, 64);
    SetLength(Named, GetClassName(AWindow, PChar(Named), Length(Named)));
    Search^.Found := (Bounds.Right > Bounds.Left) and
      (Bounds.Bottom > Bounds.Top) and ((Search^.ClassText = '') or
      (Search^.ClassText = Named));
    if Search^.Found then
      Search^.Window := AWindow;
  end;
  Result := not Search^.Found;
end;

function TTyDesignerHostEngine.DialogOpen: Boolean;
begin
  Result := (Application.ModalLevel > 0) or WindowSeen(SystemDialogClass);
end;

function TTyDesignerHostEngine.WindowOpen: Boolean;
begin
  Result := WindowSeen('');
end;

procedure TTyDesignerHostEngine.RaiseWindow;
var
  Search: TTyDialogSearch;
begin
  Search := Default(TTyDialogSearch);
  if Assigned(FStage) and FStage.HandleAllocated then
    Search.Stage := FStage.Handle;
  EnumThreadWindows(MainThreadID, @NoteDialog, LPARAM(@Search));
  if Search.Found then
    SetForegroundWindow(Search.Window);
end;

function TTyDesignerHostEngine.WindowSeen(const AClass: string): Boolean;
var
  Search: TTyDialogSearch;
begin
  Search.Found := False;
  Search.ClassText := AClass;
  Search.Stage := 0;
  if Assigned(FStage) and FStage.HandleAllocated then
    Search.Stage := FStage.Handle;
  EnumThreadWindows(GetCurrentThreadId, @NoteDialog, LPARAM(@Search));
  Result := Search.Found;
end;

procedure TTyDesignerHostEngine.HandleEnvironmentChange(Sender: TObject);
begin
  if (FHandling and not FPumping) or FNoticePending or
    not Assigned(FOnNotice) then
    Exit;
  FNoticePending := True;
  Application.QueueAsyncCall(@SendNotice, 0);
end;

procedure TTyDesignerHostEngine.SendNotice(Data: PtrInt);
var
  Response: TTyDesignerResponse;
begin
  if FHandling and Assigned(FRoot) then
  begin
    Application.QueueAsyncCall(@SendNotice, 0);
    Exit;
  end;
  FNoticePending := False;
  if not Assigned(FRoot) then
    Exit;
  Response := Default(TTyDesignerResponse);
  Response.Verb := dsvNotice;
  Response.Outcome := dvoOk;
  Response.Payload := ChangeAnswer(Default(TTyDesignChange), 'Edit');
  Describe(Response);
  FOnNotice(Self, Response);
  FEnvironment.BeginChange;
end;

function TTyDesignerHostEngine.Handle(
  const ARequest: TTyDesignerRequest): TTyDesignerResponse;
var
  KnownRevision, KnownVersion: Int64;
  Reason: string;
begin
  Result := Default(TTyDesignerResponse);
  Result.Verb := ARequest.Verb;
  Result.Correlation := ARequest.Correlation;
  Result.Outcome := dvoProtocolError;
  Describe(Result);
  if FHandling then
  begin
    Result.Outcome := dvoBusy;
    Result.Reason := 'a dialog of the designer is open.';
    Exit;
  end;
  KnownVersion := FLfmVersion;
  KnownRevision := FDesignRevision;
  if ARequest.Verb in [dsvOpen, dsvCatalog] then
  begin
    KnownVersion := 0;
    KnownRevision := 0;
  end;
  if DesignerRequestIsStale(ARequest, FSessionId, FSessionGeneration,
    KnownVersion, KnownRevision, Reason) then
  begin
    Result.Outcome := dvoStale;
    Result.Reason := Reason;
    Exit;
  end;
  if not Assigned(FRoot) and not (ARequest.Verb in [dsvOpen, dsvCatalog,
    dsvUnknown]) then
  begin
    Result.Outcome := dvoRefused;
    Result.Reason := 'no form is open in the designer.';
    Exit;
  end;
  FHandling := True;
  try
    case ARequest.Verb of
      dsvOpen: AnswerOpen(ARequest, Result);
      dsvCatalog: AnswerCatalog(Result);
      dsvFrame:
        begin
          Result.Payload := RenderFrame;
          Result.Outcome := dvoOk;
        end;
      dsvScene:
        begin
          Result.Payload := Scene;
          Result.Outcome := dvoOk;
        end;
      dsvInspect: AnswerInspect(ARequest, Result);
      dsvVerbs:
        begin
          Result.Payload := EncodeDesignVerbs(FChanges.Verbs(SplitNames(
            ARequest.Components)));
          Result.Outcome := dvoOk;
        end;
      dsvChange:
        begin
          FLfmVersion := ARequest.LfmDocumentVersion;
          AnswerChange(ARequest, Result);
        end;
      dsvPress:
        begin
          FLfmVersion := ARequest.LfmDocumentVersion;
          AnswerPress(ARequest, Result);
        end;
      dsvCopy:
        begin
          Result.Payload := LfmWithoutComputed(FChanges.Copy_(SplitNames(
            ARequest.Components)), FText, DesignComputed);
          Result.Outcome := dvoOk;
        end;
    else
      Result.Reason := 'the host does not understand that request kind';
    end;
  finally
    FHandling := False;
    Describe(Result);
  end;
end;

end.
