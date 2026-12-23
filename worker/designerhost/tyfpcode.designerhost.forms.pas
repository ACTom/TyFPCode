unit tyfpcode.designerhost.forms;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, TypInfo, tyfpcode.designerhost.classes;

type
  ETyDesignForm = class(Exception)
  private
    FMissingClass: string;
  public
    constructor CreateMissing(const AClassName, AHeader: string);
    property MissingClass: string read FMissingClass;
  end;

  TTyFormSource = class
  public
    ClassText: string;
    RootName: string;
    LfmPath: string;
    LfmText: string;
    UnitPath: string;
    UnitText: string;
    ClassRef: TComponentClass;
    Ancestor: TTyFormSource;
    Sample: TComponent;
    Building: Boolean;
    destructor Destroy; override;
  end;

  TTyStageEvent = procedure(ARoot: TComponent) of object;

  TTyDesignForms = class
  private
    FResolving: Boolean;
    FAdded: TFPList;
    FMethods: TTyDesignMethods;
    FForgiving: Boolean;
    FOnStage: TTyStageEvent;
    FPasteRoot: TComponent;
    FReadingFrom: TTyFormSource;
    FRenamed: TStringList;
    FRootSource: TTyFormSource;
    FSearchPaths: TStringList;
    FSources: TObjectList;
    FUnresolved: TStringList;
    function AncestorSample(AComponent: TComponent): TComponent;
    function Build(ASource: TTyFormSource; AOwner: TComponent;
      AInline, AStaged: Boolean): TComponent;
    function ClassOf(ASource: TTyFormSource): TComponentClass;
    function FindGlobal(const AName: string): TComponent;
    function SampleNamed(const AName: string): TComponent;
    procedure ResolveReferences(ARoot: TComponent);
    function FindSource(const AClassName: string): TTyFormSource;
    function LocateClass(const AClassName: string;
      AFrom: TTyFormSource): TTyFormSource;
    function LocateInFolders(const AClassName: string): TTyFormSource;
    function LocateRoot(const ARootName: string;
      AFrom: TTyFormSource): TTyFormSource;
    function NearbyUnits(AFrom: TTyFormSource): TStringArray;
    function SampleOf(ASource: TTyFormSource): TComponent;
    procedure CreateFrameWhenNeeded(Reader: TReader;
      ComponentClass: TComponentClass; var Component: TComponent);
    procedure FindAncestorOf(Writer: TWriter; Component: TComponent;
      const Name: string; var Ancestor, RootAncestor: TComponent);
    procedure FindFormClass(Reader: TReader; const AClassName: string;
      var ComponentClass: TComponentClass);
    procedure FindNoMethod(Reader: TReader; const AMethodName: string;
      var Address: CodePointer; var Error: Boolean);
    procedure FollowRename(Reader: TReader; var Name: string);
    procedure ForgetSamples;
    procedure GiveFreeName(Reader: TReader; Component: TComponent;
      var Name: string);
    procedure MarkAncestors(ARoot: TComponent);
    procedure NoteAdded(Component: TComponent);
    procedure PassOver(Reader: TReader; const Message: string;
      var Handled: Boolean);
    procedure PassOverProperty(Reader: TReader; Instance: TPersistent;
      var PropName: string; IsPath: Boolean; var Handled, Skip: Boolean);
    procedure PrepareReader(AReader: TReader);
    procedure ReadInto(AInstance: TComponent; const AText: string);
    procedure ReadMethod(Reader: TReader; Instance: TPersistent;
      PropInfo: PPropInfo; const TheMethodName: string; var Handled: Boolean);
    procedure WriteMethod(Writer: TWriter; Instance: TPersistent;
      PropInfo: PPropInfo; const MethodValue, DefMethodValue: TMethod;
      var Handled: Boolean);
  public
    constructor Create;
    destructor Destroy; override;
    function Read(const AText, ALfmPath, AUnitText: string): TComponent;
    property Forgiving: Boolean read FForgiving write FForgiving;
    function Write(ARoot: TComponent): string;
    function WriteOne(ARoot, AComponent: TComponent): string;
    procedure ReadChildren(ARoot, AParent: TComponent; const AText: string;
      AFound: TFPList);
    function CreateFrame(const AClassName: string;
      AOwner: TComponent): TComponent;
    function AncestorOf(ARoot, AComponent: TComponent): TComponent;
    function GlobalComponent(const APath: string): TComponent;
    procedure GlobalNames(AClass: TClass; ANames: TStrings);
    procedure RenameRoot(ARoot: TComponent; const AName, AClassName: string);
    property RootSource: TTyFormSource read FRootSource;
    property Methods: TTyDesignMethods read FMethods;
    property OnStage: TTyStageEvent read FOnStage write FOnStage;
    property SearchPaths: TStringList read FSearchPaths;
    property Unresolved: TStringList read FUnresolved;
  end;

  TTyDesignState = class(TComponent)
  public
    class procedure Mark(AComponent: TComponent; AInline: Boolean); static;
    class procedure MarkAncestor(AComponent: TComponent); static;
    class procedure Adopt(AChild, AParent: TComponent); static;
    class procedure LeaveDesignInstance(AComponent: TComponent); static;
  end;

function LfmHeader(const AText: string; out AKeyword, AName,
  AClassName: string): Boolean;
function LfmMissingClass(const AText: string; AKnown: TStrings;
  out AClassName, AHeader: string): Boolean;
function IsDesignerBase(AClass: TClass): Boolean;

implementation

uses
  Forms, Controls, LResources, LazFileUtils, tyfpcode.design.formunit;

const
  FormContainsItself = '%s would contain itself.';

type
  TTyControlAccess = class(TControl);

constructor ETyDesignForm.CreateMissing(const AClassName, AHeader: string);
begin
  inherited Create('the lfm names a missing component class "' + AClassName +
    '" at "' + AHeader + '" and the form is unresolved.');
  FMissingClass := AClassName;
end;

destructor TTyFormSource.Destroy;
begin
  Sample.Free;
  inherited Destroy;
end;

class procedure TTyDesignState.Mark(AComponent: TComponent;
  AInline: Boolean);
begin
  TTyDesignState(AComponent).SetDesigning(True, True);
  TTyDesignState(AComponent).SetDesignInstance(not AInline);
  if AInline then
    TTyDesignState(AComponent).SetInline(True);
end;

class procedure TTyDesignState.MarkAncestor(AComponent: TComponent);
begin
  TTyDesignState(AComponent).SetAncestor(True);
end;

class procedure TTyDesignState.LeaveDesignInstance(AComponent: TComponent);
begin
  TTyDesignState(AComponent).SetDesignInstance(False);
end;

class procedure TTyDesignState.Adopt(AChild, AParent: TComponent);
begin
  TTyDesignState(AChild).SetParentComponent(AParent);
end;

function LfmHeader(const AText: string; out AKeyword, AName,
  AClassName: string): Boolean;
var
  Colon, Cut: Integer;
  Line: string;
begin
  AKeyword := '';
  AName := '';
  AClassName := '';
  Result := False;
  Line := Trim(Copy(AText, 1, Pos(#10, AText + #10) - 1));
  Cut := Pos(' ', Line);
  if Cut = 0 then
    Exit;
  AKeyword := LowerCase(Copy(Line, 1, Cut - 1));
  if (AKeyword <> 'object') and (AKeyword <> 'inherited') and
    (AKeyword <> 'inline') then
    Exit;
  Line := Trim(Copy(Line, Cut + 1, MaxInt));
  Colon := Pos(':', Line);
  if Colon > 0 then
    AName := Trim(Copy(Line, 1, Colon - 1));
  AClassName := Trim(Copy(Line, Colon + 1, MaxInt));
  Cut := Pos(' ', AClassName);
  if Cut > 0 then
    AClassName := Copy(AClassName, 1, Cut - 1);
  Cut := Pos('/', AClassName);
  if Cut > 0 then
    Delete(AClassName, 1, Cut);
  Result := AClassName <> '';
end;

function LfmMissingClass(const AText: string; AKnown: TStrings;
  out AClassName, AHeader: string): Boolean;
var
  Keyword, Line, Name: string;
  Index: Integer;
  Lines: TStringList;
begin
  Result := False;
  AClassName := '';
  AHeader := '';
  Lines := TStringList.Create;
  try
    Lines.Text := AText;
    for Index := 1 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[Index]);
      if not LfmHeader(Line, Keyword, Name, AClassName) then
        Continue;
      if (GetClass(AClassName) <> nil) or (AKnown.IndexOf(AClassName) >= 0) then
        Continue;
      AHeader := Line;
      Exit(True);
    end;
  finally
    Lines.Free;
  end;
  AClassName := '';
end;

function IsDesignerBase(AClass: TClass): Boolean;
begin
  Result := (AClass <> nil) and (AClass.InheritsFrom(TCustomForm) or
    AClass.InheritsFrom(TCustomFrame) or AClass.InheritsFrom(TDataModule));
end;

function ReadText(const APath: string): string;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

constructor TTyDesignForms.Create;
begin
  inherited Create;
  FMethods := TTyDesignMethods.Create;
  FSources := TObjectList.Create(True);
  FSearchPaths := TStringList.Create;
  FUnresolved := TStringList.Create;
  FRenamed := TStringList.Create;
  FRenamed.CaseSensitive := False;
end;

destructor TTyDesignForms.Destroy;
begin
  ForgetSamples;
  FSources.Free;
  FSearchPaths.Free;
  FUnresolved.Free;
  FRenamed.Free;
  FMethods.Free;
  inherited Destroy;
end;

procedure TTyDesignForms.ForgetSamples;
var
  Index: Integer;
begin
  for Index := FSources.Count - 1 downto 0 do
    FreeAndNil(TTyFormSource(FSources[Index]).Sample);
end;

function TTyDesignForms.FindSource(const AClassName: string): TTyFormSource;
var
  Index: Integer;
begin
  for Index := 0 to FSources.Count - 1 do
  begin
    Result := TTyFormSource(FSources[Index]);
    if SameText(Result.ClassText, AClassName) then
      Exit;
  end;
  Result := nil;
end;

function TTyDesignForms.NearbyUnits(AFrom: TTyFormSource): TStringArray;
var
  Folders: TStringList;
  Folder, UnitName_: string;
  FormUnit: TTyFormUnit;
  Path: string;
begin
  Result := nil;
  Folders := TStringList.Create;
  FormUnit := TTyFormUnit.Create(UTF8Decode(AFrom.UnitText));
  try
    if AFrom.LfmPath <> '' then
      Folders.Add(ExtractFilePath(AFrom.LfmPath));
    Folders.AddStrings(FSearchPaths);
    for UnitName_ in FormUnit.UsedUnits do
      for Folder in Folders do
      begin
        Path := AppendPathDelim(Folder) + UnitName_ + '.pas';
        if not FileExists(Path) then
          Path := ChangeFileExt(Path, '.pp');
        if not FileExists(Path) then
          Path := AppendPathDelim(Folder) + LowerCase(UnitName_) + '.pas';
        if not FileExists(Path) then
          Continue;
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := Path;
        Break;
      end;
  finally
    FormUnit.Free;
    Folders.Free;
  end;
end;

function TTyDesignForms.LocateClass(const AClassName: string;
  AFrom: TTyFormSource): TTyFormSource;
var
  Keyword, LfmClass, LfmPath, RootName, UnitPath, UnitText: string;
  FormUnit: TTyFormUnit;

  function Declares(const AText: string): Boolean;
  begin
    Result := False;
    if Pos(LowerCase(AClassName), LowerCase(AText)) = 0 then
      Exit;
    FormUnit := TTyFormUnit.Create(UTF8Decode(AText));
    try
      Result := FormUnit.AncestorOf(AClassName) <> '';
    finally
      FormUnit.Free;
    end;
  end;

  function Found(const APath, AText: string): TTyFormSource;
  begin
    Result := TTyFormSource.Create;
    Result.ClassText := AClassName;
    Result.UnitPath := APath;
    Result.UnitText := AText;
    LfmPath := ChangeFileExt(APath, '.lfm');
    if FileExists(LfmPath) then
    begin
      Result.LfmPath := LfmPath;
      Result.LfmText := ReadText(LfmPath);
      if LfmHeader(Result.LfmText, Keyword, RootName, LfmClass) and
        SameText(LfmClass, AClassName) then
        Result.RootName := RootName
      else
        Result.LfmText := '';
    end;
    FSources.Add(Result);
  end;

begin
  Result := FindSource(AClassName);
  if Assigned(Result) then
    Exit;
  if Declares(AFrom.UnitText) then
  begin
    Result := Found(AFrom.UnitPath, AFrom.UnitText);
    Result.LfmPath := AFrom.LfmPath;
    Exit;
  end;
  for UnitPath in NearbyUnits(AFrom) do
  begin
    UnitText := ReadText(UnitPath);
    if Declares(UnitText) then
      Exit(Found(UnitPath, UnitText));
  end;
  Result := nil;
end;

function TTyDesignForms.LocateRoot(const ARootName: string;
  AFrom: TTyFormSource): TTyFormSource;
var
  Index: Integer;
  Keyword, LfmClass, LfmPath, RootName, UnitPath: string;
begin
  for Index := 0 to FSources.Count - 1 do
  begin
    Result := TTyFormSource(FSources[Index]);
    if SameText(Result.RootName, ARootName) then
      Exit;
  end;
  for UnitPath in NearbyUnits(AFrom) do
  begin
    LfmPath := ChangeFileExt(UnitPath, '.lfm');
    if FileExists(LfmPath) and
      LfmHeader(ReadText(LfmPath), Keyword, RootName, LfmClass) and
      SameText(RootName, ARootName) then
      Exit(LocateClass(LfmClass, AFrom));
  end;
  Result := nil;
end;

function TTyDesignForms.ClassOf(ASource: TTyFormSource): TComponentClass;
var
  AncestorName: string;
  BaseClass: TPersistentClass;
  FormUnit: TTyFormUnit;
begin
  if Assigned(ASource.ClassRef) then
    Exit(ASource.ClassRef);
  if ASource.Building then
    raise ETyDesignForm.Create(Format(FormContainsItself,
      [ASource.ClassText]));
  FormUnit := TTyFormUnit.Create(UTF8Decode(ASource.UnitText));
  try
    AncestorName := FormUnit.AncestorOf(ASource.ClassText);
  finally
    FormUnit.Free;
  end;
  if AncestorName = '' then
    raise ETyDesignForm.Create('the unit "' + ASource.UnitPath +
      '" declares no ' + ASource.ClassText +
      ' = class(...) and the form is unresolved.');
  BaseClass := GetClass(AncestorName);
  if IsDesignerBase(BaseClass) then
    Result := TComponentClass(BaseClass)
  else
  begin
    ASource.Ancestor := LocateClass(AncestorName, ASource);
    if not Assigned(ASource.Ancestor) then
      raise ETyDesignForm.Create('the ancestor ' + AncestorName + ' of ' +
        ASource.ClassText + ' is not a designer base class in this profile ' +
        'and the form is unresolved.');
    ASource.Building := True;
    try
      Result := ClassOf(ASource.Ancestor);
    finally
      ASource.Building := False;
    end;
  end;
  Result := DesignedClass(Result, ASource.ClassText,
    ExtractFileNameOnly(ASource.UnitPath));
  ASource.ClassRef := Result;
end;

procedure TTyDesignForms.FindFormClass(Reader: TReader;
  const AClassName: string; var ComponentClass: TComponentClass);
var
  Source: TTyFormSource;
begin
  if Assigned(ComponentClass) then
    Exit;
  ComponentClass := TComponentClass(GetClass(AClassName));
  if Assigned(ComponentClass) then
    Exit;
  Source := LocateClass(AClassName, FReadingFrom);
  if Assigned(Source) and (Source.LfmText <> '') then
    ComponentClass := ClassOf(Source);
end;

procedure TTyDesignForms.CreateFrameWhenNeeded(Reader: TReader;
  ComponentClass: TComponentClass; var Component: TComponent);
begin
  if Assigned(Component) or not IsDesignedClass(ComponentClass) then
    Exit;
  Component := Build(FindSource(ComponentClass.ClassName), Reader.Owner, True,
    False);
end;

procedure TTyDesignForms.FindNoMethod(Reader: TReader;
  const AMethodName: string; var Address: CodePointer; var Error: Boolean);
begin
  Address := nil;
  Error := False;
end;

procedure TTyDesignForms.ReadMethod(Reader: TReader; Instance: TPersistent;
  PropInfo: PPropInfo; const TheMethodName: string; var Handled: Boolean);
begin
  SetMethodProp(Instance, PropInfo, FMethods.MethodNamed(TheMethodName));
  Handled := True;
end;

procedure TTyDesignForms.WriteMethod(Writer: TWriter; Instance: TPersistent;
  PropInfo: PPropInfo; const MethodValue, DefMethodValue: TMethod;
  var Handled: Boolean);
var
  Name: string;
begin
  Handled := True;
  if (MethodValue.Code = DefMethodValue.Code) and
    (MethodValue.Data = DefMethodValue.Data) then
    Exit;
  Name := DesignMethodName(MethodValue);
  if (Name = '') and (MethodValue.Code <> nil) then
    Exit;
  Writer.Driver.BeginProperty(Writer.PropertyPath + PropInfo^.Name);
  Writer.Driver.WriteMethodName(Name);
  Writer.Driver.EndProperty;
end;

procedure TTyDesignForms.PrepareReader(AReader: TReader);
begin
  AReader.OnFindMethod := @FindNoMethod;
  AReader.OnSetMethodProperty := @ReadMethod;
  AReader.OnFindComponentClass := @FindFormClass;
  AReader.OnCreateComponent := @CreateFrameWhenNeeded;
  if not FForgiving then
    Exit;
  AReader.OnError := @PassOver;
  AReader.OnPropertyNotFound := @PassOverProperty;
end;

procedure TTyDesignForms.PassOver(Reader: TReader; const Message: string;
  var Handled: Boolean);
begin
  Handled := True;
end;

procedure TTyDesignForms.PassOverProperty(Reader: TReader;
  Instance: TPersistent; var PropName: string; IsPath: Boolean;
  var Handled, Skip: Boolean);
begin
  Skip := True;
  Handled := True;
end;

procedure TextToBinary(const AText: string; ABinary: TStream);
var
  Source: TStringStream;
begin
  Source := TStringStream.Create(AText);
  try
    LRSObjectTextToBinary(Source, ABinary);
  finally
    Source.Free;
  end;
  ABinary.Position := 0;
end;

procedure TTyDesignForms.ReadInto(AInstance: TComponent;
  const AText: string);
var
  Binary: TMemoryStream;
  DestroyDriver: Boolean;
  Reader: TReader;
begin
  Binary := TMemoryStream.Create;
  Reader := nil;
  DestroyDriver := False;
  try
    TextToBinary(AText, Binary);
    Reader := CreateLRSReader(Binary, DestroyDriver);
    PrepareReader(Reader);
    Reader.ReadRootComponent(AInstance);
  finally
    if Assigned(Reader) then
    begin
      if DestroyDriver then
        Reader.Driver.Free;
      Reader.Free;
    end;
    Binary.Free;
  end;
end;

procedure TTyDesignForms.MarkAncestors(ARoot: TComponent);
var
  Index: Integer;
begin
  for Index := 0 to ARoot.ComponentCount - 1 do
    TTyDesignState.MarkAncestor(ARoot.Components[Index]);
end;

function TTyDesignForms.Build(ASource: TTyFormSource; AOwner: TComponent;
  AInline, AStaged: Boolean): TComponent;
var
  ClassRef: TComponentClass;
  Previous: TTyFormSource;

  procedure ReadLevel(ALevel: TTyFormSource);
  begin
    if Assigned(ALevel.Ancestor) then
    begin
      ReadLevel(ALevel.Ancestor);
      MarkAncestors(Result);
    end;
    if ALevel.LfmText = '' then
      Exit;
    FReadingFrom := ALevel;
    ReadInto(Result, ALevel.LfmText);
  end;

begin
  if ASource.Building then
    raise ETyDesignForm.Create(Format(FormContainsItself,
      [ASource.ClassText]));
  ClassRef := ClassOf(ASource);
  Previous := FReadingFrom;
  Result := TComponent(ClassRef.NewInstance);
  if Result is TControl then
    TControl(Result).DisableAutoSizing;
  TTyDesignState.Mark(Result, AInline);
  if Result is TCustomForm then
    TCustomForm(Result).CreateNew(AOwner)
  else
    Result.Create(AOwner);
  try
    ASource.Building := True;
    try
      if (AStaged or (Result is TCustomForm)) and Assigned(FOnStage) then
        FOnStage(Result);
      if not AInline then
      begin
        Result.Name := ASource.RootName;
        if Result is TControl then
          TTyControlAccess(Result).Caption := '';
      end;
      ReadLevel(ASource);
      if AInline then
        MarkAncestors(Result);
    finally
      FReadingFrom := Previous;
      ASource.Building := False;
    end;
    if Result is TControl then
      TControl(Result).EnableAutoSizing;
  except
    Result.Free;
    raise;
  end;
end;

function TTyDesignForms.SampleOf(ASource: TTyFormSource): TComponent;
begin
  if not Assigned(ASource.Sample) then
    ASource.Sample := Build(ASource, nil, False, False);
  Result := ASource.Sample;
end;

procedure TTyDesignForms.ResolveReferences(ARoot: TComponent);
var
  Name: string;
  Names: TStringList;
  Source: TTyFormSource;
begin
  Names := TStringList.Create;
  try
    GetFixupReferenceNames(ARoot, Names);
    for Name in Names do
      if (Name <> '') and not SameText(Name, FRootSource.RootName) then
      begin
        Source := LocateRoot(Name, FRootSource);
        if Assigned(Source) then
          SampleOf(Source);
      end;
  finally
    Names.Free;
  end;
  FResolving := True;
  try
    GlobalFixupReferences;
  finally
    FResolving := False;
  end;
end;

function TTyDesignForms.SampleNamed(const AName: string): TComponent;
var
  Index: Integer;
begin
  for Index := 0 to FSources.Count - 1 do
    if SameText(TTyFormSource(FSources[Index]).RootName, AName) then
      Exit(TTyFormSource(FSources[Index]).Sample);
  Result := nil;
end;

function TTyDesignForms.FindGlobal(const AName: string): TComponent;
var
  Source: TTyFormSource;
begin
  Result := nil;
  if not Assigned(FRootSource) or SameText(AName, FRootSource.RootName) then
    Exit;
  if FResolving or Assigned(FReadingFrom) then
    Exit(SampleNamed(AName));
  Source := LocateRoot(AName, FRootSource);
  if Assigned(Source) then
    Result := SampleOf(Source);
end;

var
  ActiveForms: TTyDesignForms;

function FindGlobalInForms(const AName: string): TComponent;
begin
  Result := nil;
  if Assigned(ActiveForms) then
    Result := ActiveForms.FindGlobal(AName);
end;

function TTyDesignForms.Read(const AText, ALfmPath,
  AUnitText: string): TComponent;
var
  AncestorName, Header, Keyword, LfmClass, Missing, RootName: string;
  Index: Integer;
  Known: TStringList;
  Source: TTyFormSource;
begin
  if Trim(AText) = '' then
    raise ETyDesignForm.Create('the lfm text is empty.');
  if not LfmHeader(AText, Keyword, RootName, LfmClass) then
    raise ETyDesignForm.Create('the lfm text is invalid and was refused.');
  FRootSource := nil;
  FSources.Clear;
  FUnresolved.Clear;
  Source := TTyFormSource.Create;
  FSources.Add(Source);
  Source.ClassText := LfmClass;
  Source.RootName := RootName;
  Source.LfmPath := ALfmPath;
  Source.LfmText := AText;
  Source.UnitText := AUnitText;
  if ALfmPath <> '' then
  begin
    Source.UnitPath := ChangeFileExt(ALfmPath, '.pas');
    if not FileExists(Source.UnitPath) then
      Source.UnitPath := ChangeFileExt(ALfmPath, '.pp');
  end;
  if (Source.UnitText = '') and (Source.UnitPath <> '') and
    FileExists(Source.UnitPath) then
    Source.UnitText := ReadText(Source.UnitPath);
  if IsDesignerBase(GetClass(LfmClass)) then
  begin
    AncestorName := LfmClass;
    Source.ClassRef := TComponentClass(GetClass(AncestorName));
  end
  else if Source.UnitText = '' then
    raise ETyDesignForm.Create('the unit declaring ' + LfmClass +
      ' was not found beside "' + ALfmPath + '" and the form is unresolved.');
  ActiveForms := Self;
  FRootSource := Source;
  RegisterFindGlobalComponentProc(@FindGlobalInForms);
  Application.FindGlobalComponentEnabled := False;
  try
    try
      Result := Build(Source, nil, False, True);
      ResolveReferences(Result);
      GetFixupInstanceNames(Result, '', FUnresolved);
      for Index := FUnresolved.Count - 1 downto 0 do
        if FUnresolved[Index] = '' then
          FUnresolved.Delete(Index);
      RemoveFixupReferences(Result, '');
    except
      on E: ETyDesignForm do
        raise;
      on E: Exception do
      begin
        Known := TStringList.Create;
        try
          Known.CaseSensitive := False;
          for Index := 0 to FSources.Count - 1 do
            if TTyFormSource(FSources[Index]).LfmText <> '' then
              Known.Add(TTyFormSource(FSources[Index]).ClassText);
          if LfmMissingClass(AText, Known, Missing, Header) then
            raise ETyDesignForm.CreateMissing(Missing, Header);
        finally
          Known.Free;
        end;
        raise ETyDesignForm.Create('the lfm could not be read: ' + E.Message);
      end;
    end;
  finally
    Application.FindGlobalComponentEnabled := True;
    UnregisterFindGlobalComponentProc(@FindGlobalInForms);
    ActiveForms := nil;
  end;
end;

function TTyDesignForms.AncestorSample(AComponent: TComponent): TComponent;
var
  Source: TTyFormSource;
begin
  Result := nil;
  if not IsDesignedClass(AComponent.ClassType) then
    Exit;
  Source := FindSource(AComponent.ClassName);
  if not Assigned(Source) then
    Exit;
  if not (csInline in AComponent.ComponentState) then
    Source := Source.Ancestor;
  while Assigned(Source) and (Source.LfmText = '') do
    Source := Source.Ancestor;
  if Assigned(Source) then
    Result := SampleOf(Source);
end;

procedure TTyDesignForms.FindAncestorOf(Writer: TWriter;
  Component: TComponent; const Name: string; var Ancestor,
  RootAncestor: TComponent);
var
  Sample: TComponent;
begin
  if Assigned(Ancestor) then
    Exit;
  Sample := AncestorSample(Component);
  if not Assigned(Sample) then
    Exit;
  Ancestor := Sample;
  RootAncestor := Sample;
end;

function BinaryToText(ABinary: TStream): string;
var
  Target: TStringStream;
begin
  ABinary.Position := 0;
  Target := TStringStream.Create('');
  try
    LRSObjectBinaryToText(ABinary, Target);
    Result := Target.DataString;
  finally
    Target.Free;
  end;
end;

function TTyDesignForms.Write(ARoot: TComponent): string;
var
  Binary: TMemoryStream;
  DestroyDriver: Boolean;
  Writer: TWriter;
begin
  Binary := TMemoryStream.Create;
  Writer := nil;
  DestroyDriver := False;
  try
    Writer := CreateLRSWriter(Binary, DestroyDriver);
    Writer.OnWriteMethodProperty := @WriteMethod;
    Writer.OnFindAncestor := @FindAncestorOf;
    Writer.WriteDescendent(ARoot, AncestorSample(ARoot));
    if DestroyDriver then
      Writer.Driver.Free;
    FreeAndNil(Writer);
    Result := BinaryToText(Binary);
  finally
    Writer.Free;
    Binary.Free;
  end;
end;

function TTyDesignForms.WriteOne(ARoot, AComponent: TComponent): string;
var
  Binary: TMemoryStream;
  DestroyDriver: Boolean;
  Writer: TWriter;
begin
  Binary := TMemoryStream.Create;
  Writer := nil;
  DestroyDriver := False;
  try
    Writer := CreateLRSWriter(Binary, DestroyDriver);
    Writer.OnWriteMethodProperty := @WriteMethod;
    Writer.OnFindAncestor := @FindAncestorOf;
    Writer.Root := ARoot;
    Writer.WriteComponent(AComponent);
    if DestroyDriver then
      Writer.Driver.Free;
    FreeAndNil(Writer);
    Result := BinaryToText(Binary);
  finally
    Writer.Free;
    Binary.Free;
  end;
end;

procedure TTyDesignForms.NoteAdded(Component: TComponent);
begin
  FAdded.Add(Component);
end;

procedure TTyDesignForms.GiveFreeName(Reader: TReader;
  Component: TComponent; var Name: string);
var
  Base: string;
  Number: Integer;
begin
  if (Name = '') or not Assigned(FPasteRoot.FindComponent(Name)) then
    Exit;
  Base := Name;
  while (Length(Base) > 1) and (Base[Length(Base)] in ['0'..'9']) do
    SetLength(Base, Length(Base) - 1);
  Number := 1;
  while Assigned(FPasteRoot.FindComponent(Base + IntToStr(Number))) do
    Inc(Number);
  FRenamed.Values[Name] := Base + IntToStr(Number);
  Name := Base + IntToStr(Number);
end;

procedure TTyDesignForms.FollowRename(Reader: TReader; var Name: string);
begin
  if FRenamed.Values[Name] <> '' then
    Name := FRenamed.Values[Name];
end;

procedure TTyDesignForms.ReadChildren(ARoot, AParent: TComponent;
  const AText: string; AFound: TFPList);
var
  Binary: TMemoryStream;
  Block, Rest: string;
  Cut, Index: Integer;
  DestroyDriver: Boolean;
  Reader: TReader;
begin
  FPasteRoot := ARoot;
  FAdded := AFound;
  FRenamed.Clear;
  FReadingFrom := FRootSource;
  ActiveForms := Self;
  Rest := StringReplace(AText, #13#10, #10, [rfReplaceAll]);
  Application.FindGlobalComponentEnabled := False;
  RegisterFindGlobalComponentProc(@FindGlobalInForms);
  try
    while Trim(Rest) <> '' do
    begin
      Cut := Pos(#10'end'#10, Rest + #10);
      if Cut = 0 then
        raise ETyDesignForm.Create('the text holds no complete component.');
      Block := Copy(Rest, 1, Cut + 4);
      Delete(Rest, 1, Cut + 4);
      Binary := TMemoryStream.Create;
      Reader := nil;
      DestroyDriver := False;
      try
        TextToBinary(Block, Binary);
        Binary.Position := Binary.Size;
        Binary.WriteByte(0);
        Binary.Position := 0;
        Reader := CreateLRSReader(Binary, DestroyDriver);
        PrepareReader(Reader);
        Reader.OnSetName := @GiveFreeName;
        Reader.OnReferenceName := @FollowRename;
        Reader.ReadComponents(ARoot, AParent, @NoteAdded);
      finally
        if Assigned(Reader) then
        begin
          if DestroyDriver then
            Reader.Driver.Free;
          Reader.Free;
        end;
        Binary.Free;
      end;
    end;
    ResolveReferences(ARoot);
    RemoveFixupReferences(ARoot, '');
    for Index := 0 to AFound.Count - 1 do
      if (TComponent(AFound[Index]) is TControl) and
        (FRenamed.IndexOfName(TControl(AFound[Index]).Caption) >= 0) and
        (FRenamed.Values[TControl(AFound[Index]).Caption] =
        TControl(AFound[Index]).Name) then
        TTyControlAccess(AFound[Index]).Caption :=
          TControl(AFound[Index]).Name;
  finally
    UnregisterFindGlobalComponentProc(@FindGlobalInForms);
    Application.FindGlobalComponentEnabled := True;
    ActiveForms := nil;
    FAdded := nil;
    FPasteRoot := nil;
    FReadingFrom := nil;
  end;
end;

function TTyDesignForms.CreateFrame(const AClassName: string;
  AOwner: TComponent): TComponent;
var
  Source: TTyFormSource;
begin
  Source := LocateClass(AClassName, FRootSource);
  if not Assigned(Source) then
    Source := LocateInFolders(AClassName);
  if not Assigned(Source) or (Source.LfmText = '') then
    raise ETyDesignForm.Create('no unit with a form declares ' + AClassName +
      '.');
  if SameText(AClassName, FRootSource.ClassText) then
    raise ETyDesignForm.Create('a frame cannot hold itself.');
  FRootSource.Building := True;
  try
    Result := Build(Source, AOwner, True, False);
  finally
    FRootSource.Building := False;
  end;
end;

function TTyDesignForms.LocateInFolders(
  const AClassName: string): TTyFormSource;
var
  Folder: string;
  Folders: TStringList;
  Keyword, LfmClass, RootName: string;
  Search: TSearchRec;
begin
  Result := nil;
  Folders := TStringList.Create;
  try
    if FRootSource.LfmPath <> '' then
      Folders.Add(ExtractFilePath(FRootSource.LfmPath));
    Folders.AddStrings(FSearchPaths);
    for Folder in Folders do
      if FindFirst(AppendPathDelim(Folder) + '*.lfm', faAnyFile, Search) = 0
      then
        try
          repeat
            if not LfmHeader(ReadText(AppendPathDelim(Folder) + Search.Name),
              Keyword, RootName, LfmClass) or
              not SameText(LfmClass, AClassName) then
              Continue;
            Result := TTyFormSource.Create;
            Result.ClassText := LfmClass;
            Result.RootName := RootName;
            Result.LfmPath := AppendPathDelim(Folder) + Search.Name;
            Result.LfmText := ReadText(Result.LfmPath);
            Result.UnitPath := ChangeFileExt(Result.LfmPath, '.pas');
            if FileExists(Result.UnitPath) then
              Result.UnitText := ReadText(Result.UnitPath);
            FSources.Add(Result);
            Exit;
          until FindNext(Search) <> 0;
        finally
          SysUtils.FindClose(Search);
        end;
  finally
    Folders.Free;
  end;
end;

procedure TTyDesignForms.RenameRoot(ARoot: TComponent; const AName,
  AClassName: string);
var
  Parent: TClass;
begin
  ARoot.Name := AName;
  if not Assigned(FRootSource) then
    Exit;
  FRootSource.RootName := AName;
  if SameText(FRootSource.ClassText, AClassName) or
    not IsDesignedClass(ARoot.ClassType) then
    Exit;
  Parent := ARoot.ClassParent;
  FRootSource.ClassText := AClassName;
  FRootSource.ClassRef := DesignedClass(TComponentClass(Parent), AClassName,
    ExtractFileNameOnly(FRootSource.UnitPath));
  PPointer(Pointer(ARoot))^ := Pointer(FRootSource.ClassRef);
end;

function TTyDesignForms.AncestorOf(ARoot,
  AComponent: TComponent): TComponent;
var
  Holder: TComponent;
begin
  if (AComponent = ARoot) or (csInline in AComponent.ComponentState) then
    Exit(AncestorSample(AComponent));
  Result := nil;
  Holder := AComponent.Owner;
  if not Assigned(Holder) then
    Exit;
  Result := AncestorSample(Holder);
  if Assigned(Result) then
    Result := Result.FindComponent(AComponent.Name);
end;

function TTyDesignForms.GlobalComponent(const APath: string): TComponent;
var
  Cut: Integer;
begin
  Result := nil;
  Cut := Pos('.', APath);
  if Cut = 0 then
    Exit(FindGlobal(APath));
  Result := FindGlobal(Copy(APath, 1, Cut - 1));
  if Assigned(Result) then
    Result := Result.FindComponent(Copy(APath, Cut + 1, MaxInt));
end;

procedure TTyDesignForms.GlobalNames(AClass: TClass; ANames: TStrings);
var
  Child: TComponent;
  Index, Place: Integer;
  Source: TTyFormSource;
begin
  for Index := 0 to FSources.Count - 1 do
  begin
    Source := TTyFormSource(FSources[Index]);
    if (Source = FRootSource) or not Assigned(Source.Sample) then
      Continue;
    if Source.Sample.InheritsFrom(AClass) then
      ANames.Add(Source.RootName);
    for Place := 0 to Source.Sample.ComponentCount - 1 do
    begin
      Child := Source.Sample.Components[Place];
      if (Child.Name <> '') and Child.InheritsFrom(AClass) then
        ANames.Add(Source.RootName + '.' + Child.Name);
    end;
  end;
end;

end.
