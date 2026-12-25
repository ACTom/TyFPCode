unit tyfpcode.app.editortabs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyEditorTabKind = (etkWelcome, etkCode, etkModule, etkText, etkMerge,
    etkFlow, etkPage);
  TTyModuleView = (mvCode, mvLfm, mvDesign);
  TTyIntegerArray = array of Integer;

  TTyEditorTab = record
    Kind: TTyEditorTabKind;
    Path: string;
    FormPath: string;
    View: TTyModuleView;
    Preview: Boolean;
    Id: string;
    Title: string;
  end;

  TTyEditorTabs = class
  private
    FTabs: array of TTyEditorTab;
    FActive: Integer;
    FRevision: QWord;
    function GetCount: Integer;
    function GetTab(AIndex: Integer): TTyEditorTab;
    procedure SetActive(AValue: Integer);
    procedure Changed;
    function InsertAt(AIndex: Integer; const ATab: TTyEditorTab): Integer;
    function PreviewIndex: Integer;
    procedure CheckIndex(AIndex: Integer);
  public
    constructor Create;
    function OpenWelcome: Integer;
    function OpenFile(const APath: string; APreview: Boolean): Integer;
    function OpenText(const AId, ATitle: string): Integer;
    function OpenMerge(const APath: string): Integer;
    function OpenFlow(const AId, ATitle: string): Integer;
    function OpenPage(const AId, ATitle: string; APreview: Boolean): Integer;
    procedure Promote(AIndex: Integer);
    procedure Close(AIndex: Integer);
    function CloseOthers(AIndex: Integer): TTyIntegerArray;
    function CloseToTheRight(AIndex: Integer): TTyIntegerArray;
    procedure Move(AFrom, ATo: Integer);
    procedure SetView(AIndex: Integer; AView: TTyModuleView);
    function IndexOfPath(const APath: string): Integer;
    function IndexOfKind(AKind: TTyEditorTabKind): Integer;
    function IndexOfText(const AId: string): Integer;
    function IndexOfMerge(const APath: string): Integer;
    function IndexOfFlow(const AId: string): Integer;
    function IndexOfPage(const AId: string): Integer;
    function Caption(AIndex: Integer): string;
    function ShownPath(AIndex: Integer): string;
    function FilePath(AIndex: Integer): string;
    property Count: Integer read GetCount;
    property Active: Integer read FActive write SetActive;
    property Tabs[AIndex: Integer]: TTyEditorTab read GetTab; default;
    property Revision: QWord read FRevision;
  end;

function IsUnitWithForm(const APath: string; out AFormPath: string): Boolean;
function UnitOfForm(const AFormPath: string; out AUnitPath: string): Boolean;

resourcestring
  EditorTabWelcomeCaption = 'Welcome';
  EditorTabMergeCaption = '%s (Merge)';

implementation

uses
  tyfpcode.core.paths;

const
  UnitExtensions: array[0..1] of string = ('.pas', '.pp');

function IsUnitWithForm(const APath: string; out AFormPath: string): Boolean;
var
  Extension: string;
begin
  AFormPath := '';
  Extension := LowerCase(ExtractFileExt(APath));
  Result := ((Extension = UnitExtensions[0]) or (Extension = UnitExtensions[1])) and
    FileExists(ChangeFileExt(APath, '.lfm'));
  if Result then
    AFormPath := ChangeFileExt(APath, '.lfm');
end;

function UnitOfForm(const AFormPath: string; out AUnitPath: string): Boolean;
var
  Extension: string;
begin
  AUnitPath := '';
  Result := False;
  if not SameText(ExtractFileExt(AFormPath), '.lfm') then
    Exit;
  for Extension in UnitExtensions do
    if FileExists(ChangeFileExt(AFormPath, Extension)) then
    begin
      AUnitPath := ChangeFileExt(AFormPath, Extension);
      Exit(True);
    end;
end;

constructor TTyEditorTabs.Create;
begin
  inherited Create;
  FActive := -1;
end;

function TTyEditorTabs.GetCount: Integer;
begin
  Result := Length(FTabs);
end;

procedure TTyEditorTabs.CheckIndex(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= Length(FTabs)) then
    raise EListError.CreateFmt('Editor tab index %d is out of range', [AIndex]);
end;

function TTyEditorTabs.GetTab(AIndex: Integer): TTyEditorTab;
begin
  CheckIndex(AIndex);
  Result := FTabs[AIndex];
end;

procedure TTyEditorTabs.Changed;
begin
  Inc(FRevision);
end;

procedure TTyEditorTabs.SetActive(AValue: Integer);
begin
  if (AValue < -1) or (AValue >= Length(FTabs)) then
    raise EListError.CreateFmt('Editor tab index %d is out of range', [AValue]);
  if FActive = AValue then
    Exit;
  FActive := AValue;
  Changed;
end;

function TTyEditorTabs.InsertAt(AIndex: Integer; const ATab: TTyEditorTab): Integer;
var
  Index: Integer;
begin
  if (AIndex < 0) or (AIndex > Length(FTabs)) then
    AIndex := Length(FTabs);
  SetLength(FTabs, Length(FTabs) + 1);
  for Index := High(FTabs) downto AIndex + 1 do
    FTabs[Index] := FTabs[Index - 1];
  FTabs[AIndex] := ATab;
  FActive := AIndex;
  Changed;
  Result := AIndex;
end;

function TTyEditorTabs.PreviewIndex: Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTabs) do
    if FTabs[Index].Preview and (FTabs[Index].Kind <> etkPage) then
      Exit(Index);
  Result := -1;
end;

function TTyEditorTabs.OpenWelcome: Integer;
var
  Tab: TTyEditorTab;
begin
  Result := IndexOfKind(etkWelcome);
  if Result >= 0 then
  begin
    SetActive(Result);
    Exit;
  end;
  Tab := Default(TTyEditorTab);
  Tab.Kind := etkWelcome;
  Result := InsertAt(FActive + 1, Tab);
end;

function TTyEditorTabs.OpenText(const AId, ATitle: string): Integer;
var
  Tab: TTyEditorTab;
begin
  Result := IndexOfText(AId);
  if Result >= 0 then
  begin
    SetActive(Result);
    Exit;
  end;
  Tab := Default(TTyEditorTab);
  Tab.Kind := etkText;
  Tab.Id := AId;
  Tab.Title := ATitle;
  Result := InsertAt(FActive + 1, Tab);
end;

function TTyEditorTabs.OpenMerge(const APath: string): Integer;
var
  Tab: TTyEditorTab;
begin
  Result := IndexOfMerge(APath);
  if Result >= 0 then
  begin
    SetActive(Result);
    Exit;
  end;
  Tab := Default(TTyEditorTab);
  Tab.Kind := etkMerge;
  Tab.Path := APath;
  Result := InsertAt(FActive + 1, Tab);
end;

function TTyEditorTabs.OpenFlow(const AId, ATitle: string): Integer;
var
  Tab: TTyEditorTab;
begin
  Result := IndexOfFlow(AId);
  if Result >= 0 then
  begin
    if FTabs[Result].Title <> ATitle then
    begin
      FTabs[Result].Title := ATitle;
      Changed;
    end;
    SetActive(Result);
    Exit;
  end;
  Tab := Default(TTyEditorTab);
  Tab.Kind := etkFlow;
  Tab.Id := AId;
  Tab.Title := ATitle;
  Result := InsertAt(FActive + 1, Tab);
end;

function TTyEditorTabs.OpenPage(const AId, ATitle: string;
  APreview: Boolean): Integer;
var
  Index: Integer;
  Tab: TTyEditorTab;
begin
  Result := IndexOfPage(AId);
  if Result >= 0 then
  begin
    SetActive(Result);
    Exit;
  end;
  Tab := Default(TTyEditorTab);
  Tab.Kind := etkPage;
  Tab.Id := AId;
  Tab.Title := ATitle;
  Tab.Preview := APreview;
  if APreview then
    for Index := 0 to High(FTabs) do
      if FTabs[Index].Preview and (FTabs[Index].Kind = etkPage) then
      begin
        FTabs[Index] := Tab;
        FActive := Index;
        Changed;
        Exit(Index);
      end;
  Result := InsertAt(FActive + 1, Tab);
end;

function TTyEditorTabs.OpenFile(const APath: string; APreview: Boolean): Integer;
var
  Tab: TTyEditorTab;
  UnitPath, FormPath: string;
  Existing: Integer;
begin
  Result := IndexOfPath(APath);
  if Result >= 0 then
  begin
    if FTabs[Result].Kind = etkModule then
    begin
      if SameFileName(APath, FTabs[Result].FormPath) then
        FTabs[Result].View := mvLfm
      else
        FTabs[Result].View := mvCode;
    end;
    if not APreview then
      FTabs[Result].Preview := False;
    FActive := Result;
    Changed;
    Exit;
  end;
  Tab := Default(TTyEditorTab);
  Tab.Kind := etkCode;
  Tab.Path := APath;
  Tab.Preview := APreview;
  if IsUnitWithForm(APath, FormPath) then
  begin
    Tab.Kind := etkModule;
    Tab.FormPath := FormPath;
  end
  else if UnitOfForm(APath, UnitPath) then
  begin
    Tab.Kind := etkModule;
    Tab.Path := UnitPath;
    Tab.FormPath := APath;
    Tab.View := mvLfm;
  end;
  if APreview then
  begin
    Existing := PreviewIndex;
    if Existing >= 0 then
    begin
      FTabs[Existing] := Tab;
      FActive := Existing;
      Changed;
      Exit(Existing);
    end;
  end;
  Result := InsertAt(FActive + 1, Tab);
end;

procedure TTyEditorTabs.Promote(AIndex: Integer);
begin
  CheckIndex(AIndex);
  if not FTabs[AIndex].Preview then
    Exit;
  FTabs[AIndex].Preview := False;
  Changed;
end;

procedure TTyEditorTabs.Close(AIndex: Integer);
var
  Index: Integer;
begin
  CheckIndex(AIndex);
  for Index := AIndex to High(FTabs) - 1 do
    FTabs[Index] := FTabs[Index + 1];
  SetLength(FTabs, Length(FTabs) - 1);
  if Length(FTabs) = 0 then
    FActive := -1
  else if AIndex < FActive then
    Dec(FActive)
  else if (AIndex = FActive) and (FActive >= Length(FTabs)) then
    FActive := High(FTabs);
  Changed;
end;

function TTyEditorTabs.CloseOthers(AIndex: Integer): TTyIntegerArray;
var
  Index: Integer;
begin
  CheckIndex(AIndex);
  Result := nil;
  for Index := High(FTabs) downto 0 do
    if Index <> AIndex then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Index;
    end;
end;

function TTyEditorTabs.CloseToTheRight(AIndex: Integer): TTyIntegerArray;
var
  Index: Integer;
begin
  CheckIndex(AIndex);
  Result := nil;
  for Index := High(FTabs) downto AIndex + 1 do
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Index;
  end;
end;

procedure TTyEditorTabs.Move(AFrom, ATo: Integer);
var
  Moving: TTyEditorTab;
  Index: Integer;
  WasActive: Boolean;
begin
  CheckIndex(AFrom);
  CheckIndex(ATo);
  if AFrom = ATo then
    Exit;
  WasActive := AFrom = FActive;
  Moving := FTabs[AFrom];
  if AFrom < ATo then
    for Index := AFrom to ATo - 1 do
      FTabs[Index] := FTabs[Index + 1]
  else
    for Index := AFrom downto ATo + 1 do
      FTabs[Index] := FTabs[Index - 1];
  FTabs[ATo] := Moving;
  if WasActive then
    FActive := ATo
  else if (AFrom < FActive) and (ATo >= FActive) then
    Dec(FActive)
  else if (AFrom > FActive) and (ATo <= FActive) then
    Inc(FActive);
  Changed;
end;

procedure TTyEditorTabs.SetView(AIndex: Integer; AView: TTyModuleView);
begin
  CheckIndex(AIndex);
  if FTabs[AIndex].Kind <> etkModule then
    raise EInvalidOperation.Create('Only a module tab switches between code and form');
  if FTabs[AIndex].View = AView then
    Exit;
  FTabs[AIndex].View := AView;
  Changed;
end;

function TTyEditorTabs.IndexOfPath(const APath: string): Integer;
var
  Index: Integer;
begin
  if APath <> '' then
    for Index := 0 to High(FTabs) do
      if FTabs[Index].Kind in [etkMerge, etkFlow, etkPage] then
        Continue
      else if SameExpandedPath(FTabs[Index].Path, APath) or
        ((FTabs[Index].FormPath <> '') and
        SameExpandedPath(FTabs[Index].FormPath, APath)) then
        Exit(Index);
  Result := -1;
end;

function TTyEditorTabs.IndexOfKind(AKind: TTyEditorTabKind): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTabs) do
    if FTabs[Index].Kind = AKind then
      Exit(Index);
  Result := -1;
end;

function TTyEditorTabs.IndexOfText(const AId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTabs) do
    if (FTabs[Index].Kind = etkText) and (FTabs[Index].Id = AId) then
      Exit(Index);
  Result := -1;
end;

function TTyEditorTabs.IndexOfMerge(const APath: string): Integer;
var
  Index: Integer;
begin
  if APath <> '' then
    for Index := 0 to High(FTabs) do
      if (FTabs[Index].Kind = etkMerge) and
        SameFileName(FTabs[Index].Path, APath) then
        Exit(Index);
  Result := -1;
end;

function TTyEditorTabs.IndexOfFlow(const AId: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FTabs) do
    if (FTabs[Index].Kind = etkFlow) and (FTabs[Index].Id = AId) then
      Exit(Index);
  Result := -1;
end;

function TTyEditorTabs.IndexOfPage(const AId: string): Integer;
begin
  for Result := 0 to High(FTabs) do
    if (FTabs[Result].Kind = etkPage) and (FTabs[Result].Id = AId) then
      Exit;
  Result := -1;
end;

function TTyEditorTabs.ShownPath(AIndex: Integer): string;
begin
  CheckIndex(AIndex);
  if FTabs[AIndex].Kind in [etkMerge, etkFlow, etkPage] then
    Result := ''
  else if (FTabs[AIndex].Kind = etkModule) and (FTabs[AIndex].View = mvLfm) then
    Result := FTabs[AIndex].FormPath
  else
    Result := FTabs[AIndex].Path;
end;

function TTyEditorTabs.FilePath(AIndex: Integer): string;
begin
  CheckIndex(AIndex);
  if FTabs[AIndex].Kind = etkMerge then
    Result := FTabs[AIndex].Path
  else
    Result := ShownPath(AIndex);
end;

function TTyEditorTabs.Caption(AIndex: Integer): string;
begin
  CheckIndex(AIndex);
  if FTabs[AIndex].Kind = etkWelcome then
    Result := EditorTabWelcomeCaption
  else if FTabs[AIndex].Kind in [etkText, etkFlow, etkPage] then
    Result := FTabs[AIndex].Title
  else if FTabs[AIndex].Kind = etkMerge then
    Result := Format(EditorTabMergeCaption,
      [ExtractFileName(FTabs[AIndex].Path)])
  else
    Result := ExtractFileName(FTabs[AIndex].Path);
end;

end.
