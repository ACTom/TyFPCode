unit tyfpcode.app.commandcenter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyCenterItemKind = (cikCommand, cikDocument, cikRecent, cikProjectFile,
    cikWorkspaceFile, cikDocumentSymbol, cikProject, cikPackage, cikTemplate,
    cikApiMember, cikForm, cikComponent, cikLayout, cikTest, cikHelp,
    cikSetting, cikWorkspaceSymbol);

  TTyCommandState = record
    Enabled: Boolean;
    Checked: Boolean;
    Reason: string;
    Title: string;
  end;

  TTyCommandRun = procedure(const AId: string) of object;
  TTyCommandAsk = procedure(const AId: string;
    var AState: TTyCommandState) of object;

  TTyCenterItem = record
    Kind: TTyCenterItemKind;
    Id: string;
    Title: string;
    Category: string;
    Enabled: Boolean;
    Reason: string;
    Detail: string;
    Line: Integer;
    Column: Integer;
    Icon: string;
    Checked: Boolean;
  end;

  TTyCenterItems = array of TTyCenterItem;

  TTyCenterSymbol = record
    Name: string;
    Path: string;
    Line: Integer;
    Column: Integer;
  end;

  TTyCenterSymbols = array of TTyCenterSymbol;

  TTyCenterFile = record
    Name: string;
    Path: string;
  end;

  TTyCenterFiles = array of TTyCenterFile;

  TTyCenterCatalogEntry = record
    Name: string;
    Identity: string;
  end;

  TTyCenterCatalogEntries = array of TTyCenterCatalogEntry;

  TTyCenterDesignerEntry = record
    Name: string;
    ClassName: string;
    Identity: string;
  end;

  TTyCenterDesignerEntries = array of TTyCenterDesignerEntry;

  TTyCenterLayoutEntry = record
    Caption: string;
    PageId: string;
  end;

  TTyCenterLayoutEntries = array of TTyCenterLayoutEntry;

  TTyCenterTestEntry = record
    Name: string;
    State: string;
    Identity: string;
  end;

  TTyCenterTestEntries = array of TTyCenterTestEntry;

  TTyCenterHelpEntry = record
    SymbolName: string;
    SourceId: string;
    Identity: string;
  end;

  TTyCenterHelpEntries = array of TTyCenterHelpEntry;

  TTyCenterSettingEntry = record
    Name: string;
    Group: string;
    Identity: string;
  end;

  TTyCenterSettingEntries = array of TTyCenterSettingEntry;

  TTyCenterWorkspaceEntry = record
    QualifiedName: string;
    UnitName: string;
    Path: string;
    Line: Integer;
    Column: Integer;
    Identity: string;
    Found: Boolean;
  end;

  TTyCenterWorkspaceEntries = array of TTyCenterWorkspaceEntry;

  TTyCommandRegistry = class
  private
    FItems: TTyCenterItems;
    FAsks: array of TTyCommandAsk;
    FEvents: array of TNotifyEvent;
    FRuns: array of TTyCommandRun;
    function IndexOf(const AId: string): Integer;
    function Require(const AId: string): Integer;
    procedure RefreshAt(AIndex: Integer);
  public
    procedure RegisterCommand(const AId, ATitle, ACategory: string);
    procedure SetIcon(const AId, AIcon: string);
    procedure SetChecked(const AId: string; AChecked: Boolean);
    procedure Bind(const AId: string; ARun: TTyCommandRun;
      AAsk: TTyCommandAsk = nil);
    procedure BindEvent(const AId: string; AEvent: TNotifyEvent;
      AAsk: TTyCommandAsk = nil);
    procedure Refresh(const AId: string);
    procedure RefreshAll;
    function IsBound(const AId: string): Boolean;
    function CanRun(const AId: string): Boolean;
    function Run(const AId: string): Boolean;
    procedure SetEnabled(const AId: string; AEnabled: Boolean;
      const AReason: string);
    procedure SetTitle(const AId, ATitle: string);
    function TryFind(const AId: string; out AItem: TTyCenterItem): Boolean;
    function Count: Integer;
    function Items(AIndex: Integer): TTyCenterItem;
  end;

  TTyCommandCenter = class
  private
    FRegistry: TTyCommandRegistry;
    function Matches(const AText, ANeedle: string): Boolean;
    function PrefixKind(const AHead: string;
      out AKind: TTyCenterItemKind): Boolean;
    procedure SplitQuery(const AQuery: string; out AHasKind: Boolean;
      out AKind: TTyCenterItemKind; out ANeedle: string);
  public
    constructor Create(ARegistry: TTyCommandRegistry);
    function Query(const AQuery: string; const ADocuments,
      ARecents, AProjectFiles, AWorkspaceFiles: array of string;
      const ASymbols: array of TTyCenterSymbol;
      const AProjects, APackages: array of TTyCenterFile;
      const ATemplates, AApi: array of TTyCenterCatalogEntry;
      const AForms, AComponents: array of TTyCenterDesignerEntry
      ): TTyCenterItems; overload;
    function Query(const AQuery: string; const ADocuments,
      ARecents, AProjectFiles, AWorkspaceFiles: array of string;
      const ASymbols: array of TTyCenterSymbol;
      const AProjects, APackages: array of TTyCenterFile;
      const ATemplates, AApi: array of TTyCenterCatalogEntry;
      const AForms, AComponents: array of TTyCenterDesignerEntry;
      const ALayouts: array of TTyCenterLayoutEntry
      ): TTyCenterItems; overload;
    function Query(const AQuery: string; const ADocuments,
      ARecents, AProjectFiles, AWorkspaceFiles: array of string;
      const ASymbols: array of TTyCenterSymbol;
      const AProjects, APackages: array of TTyCenterFile;
      const ATemplates, AApi: array of TTyCenterCatalogEntry;
      const AForms, AComponents: array of TTyCenterDesignerEntry;
      const ALayouts: array of TTyCenterLayoutEntry;
      const ATests: array of TTyCenterTestEntry
      ): TTyCenterItems; overload;
    function Query(const AQuery: string; const ADocuments,
      ARecents, AProjectFiles, AWorkspaceFiles: array of string;
      const ASymbols: array of TTyCenterSymbol;
      const AProjects, APackages: array of TTyCenterFile;
      const ATemplates, AApi: array of TTyCenterCatalogEntry;
      const AForms, AComponents: array of TTyCenterDesignerEntry;
      const ALayouts: array of TTyCenterLayoutEntry;
      const ATests: array of TTyCenterTestEntry;
      const AHelp: array of TTyCenterHelpEntry
      ): TTyCenterItems; overload;
    function Query(const AQuery: string; const ADocuments,
      ARecents, AProjectFiles, AWorkspaceFiles: array of string;
      const ASymbols: array of TTyCenterSymbol;
      const AProjects, APackages: array of TTyCenterFile;
      const ATemplates, AApi: array of TTyCenterCatalogEntry;
      const AForms, AComponents: array of TTyCenterDesignerEntry;
      const ALayouts: array of TTyCenterLayoutEntry;
      const ATests: array of TTyCenterTestEntry;
      const AHelp: array of TTyCenterHelpEntry;
      const ASettings: array of TTyCenterSettingEntry
      ): TTyCenterItems; overload;
    function Query(const AQuery: string; const ADocuments,
      ARecents, AProjectFiles, AWorkspaceFiles: array of string;
      const ASymbols: array of TTyCenterSymbol;
      const AProjects, APackages: array of TTyCenterFile;
      const ATemplates, AApi: array of TTyCenterCatalogEntry;
      const AForms, AComponents: array of TTyCenterDesignerEntry;
      const ALayouts: array of TTyCenterLayoutEntry;
      const ATests: array of TTyCenterTestEntry;
      const AHelp: array of TTyCenterHelpEntry;
      const ASettings: array of TTyCenterSettingEntry;
      const AWorkspace: array of TTyCenterWorkspaceEntry
      ): TTyCenterItems; overload;
  end;

implementation

const
  CommandUnknownFormat = 'No command is registered as %s.';

function TTyCommandRegistry.IndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FItems) do
    if FItems[I].Id = AId then
      Exit(I);
  Result := -1;
end;

procedure TTyCommandRegistry.RegisterCommand(const AId, ATitle,
  ACategory: string);
var
  Item: TTyCenterItem;
begin
  if IndexOf(AId) >= 0 then
    Exit;
  Item.Kind := cikCommand;
  Item.Id := AId;
  Item.Title := ATitle;
  Item.Category := ACategory;
  Item.Enabled := True;
  Item.Reason := '';
  Item.Detail := '';
  Item.Line := 0;
  Item.Column := 0;
  Item.Icon := '';
  Item.Checked := False;
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := Item;
  SetLength(FRuns, Length(FItems));
  SetLength(FEvents, Length(FItems));
  SetLength(FAsks, Length(FItems));
end;

procedure TTyCommandRegistry.SetEnabled(const AId: string; AEnabled: Boolean;
  const AReason: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit;
  FItems[At].Enabled := AEnabled;
  FItems[At].Reason := AReason;
end;

procedure TTyCommandRegistry.SetIcon(const AId, AIcon: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At >= 0 then
    FItems[At].Icon := AIcon;
end;

procedure TTyCommandRegistry.SetChecked(const AId: string;
  AChecked: Boolean);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At >= 0 then
    FItems[At].Checked := AChecked;
end;

function TTyCommandRegistry.Require(const AId: string): Integer;
begin
  Result := IndexOf(AId);
  if Result < 0 then
    raise EArgumentException.CreateFmt(CommandUnknownFormat, [AId]);
end;

procedure TTyCommandRegistry.Bind(const AId: string; ARun: TTyCommandRun;
  AAsk: TTyCommandAsk);
var
  At: Integer;
begin
  At := Require(AId);
  FRuns[At] := ARun;
  FEvents[At] := nil;
  FAsks[At] := AAsk;
end;

procedure TTyCommandRegistry.BindEvent(const AId: string;
  AEvent: TNotifyEvent; AAsk: TTyCommandAsk);
var
  At: Integer;
begin
  At := Require(AId);
  FRuns[At] := nil;
  FEvents[At] := AEvent;
  FAsks[At] := AAsk;
end;

procedure TTyCommandRegistry.RefreshAt(AIndex: Integer);
var
  State: TTyCommandState;
begin
  if not Assigned(FAsks[AIndex]) then
    Exit;
  State.Enabled := True;
  State.Checked := False;
  State.Reason := '';
  State.Title := FItems[AIndex].Title;
  FAsks[AIndex](FItems[AIndex].Id, State);
  FItems[AIndex].Enabled := State.Enabled;
  FItems[AIndex].Checked := State.Checked;
  FItems[AIndex].Reason := State.Reason;
  FItems[AIndex].Title := State.Title;
end;

procedure TTyCommandRegistry.Refresh(const AId: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At >= 0 then
    RefreshAt(At);
end;

procedure TTyCommandRegistry.RefreshAll;
var
  Index: Integer;
begin
  for Index := 0 to High(FItems) do
    RefreshAt(Index);
end;

function TTyCommandRegistry.IsBound(const AId: string): Boolean;
var
  At: Integer;
begin
  At := IndexOf(AId);
  Result := (At >= 0) and (Assigned(FRuns[At]) or Assigned(FEvents[At]));
end;

function TTyCommandRegistry.CanRun(const AId: string): Boolean;
begin
  Result := IsBound(AId);
  if not Result then
    Exit;
  Refresh(AId);
  Result := FItems[IndexOf(AId)].Enabled;
end;

function TTyCommandRegistry.Run(const AId: string): Boolean;
var
  At: Integer;
begin
  Result := CanRun(AId);
  if not Result then
    Exit;
  At := IndexOf(AId);
  if Assigned(FRuns[At]) then
    FRuns[At](AId)
  else
    FEvents[At](Self);
end;

procedure TTyCommandRegistry.SetTitle(const AId, ATitle: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit;
  FItems[At].Title := ATitle;
end;

function TTyCommandRegistry.TryFind(const AId: string;
  out AItem: TTyCenterItem): Boolean;
var
  At: Integer;
begin
  At := IndexOf(AId);
  Result := At >= 0;
  if Result then
    AItem := FItems[At]
  else
    AItem := Default(TTyCenterItem);
end;

function TTyCommandRegistry.Count: Integer;
begin
  Result := Length(FItems);
end;

function TTyCommandRegistry.Items(AIndex: Integer): TTyCenterItem;
begin
  Result := FItems[AIndex];
end;

constructor TTyCommandCenter.Create(ARegistry: TTyCommandRegistry);
begin
  inherited Create;
  FRegistry := ARegistry;
end;

function TTyCommandCenter.Matches(const AText, ANeedle: string): Boolean;
var
  Word: string;
begin
  for Word in LowerCase(ANeedle).Split([' ']) do
    if (Word <> '') and (Pos(Word, LowerCase(AText)) = 0) then
      Exit(False);
  Result := True;
end;

function TTyCommandCenter.PrefixKind(const AHead: string;
  out AKind: TTyCenterItemKind): Boolean;
begin
  Result := True;
  if SameText(AHead, 'cmd') then
    AKind := cikCommand
  else if SameText(AHead, 'doc') then
    AKind := cikDocument
  else if SameText(AHead, 'rec') then
    AKind := cikRecent
  else if SameText(AHead, 'pfile') then
    AKind := cikProjectFile
  else if SameText(AHead, 'wfile') then
    AKind := cikWorkspaceFile
  else if SameText(AHead, 'sym') then
    AKind := cikDocumentSymbol
  else if SameText(AHead, 'proj') then
    AKind := cikProject
  else if SameText(AHead, 'pkg') then
    AKind := cikPackage
  else if SameText(AHead, 'tpl') then
    AKind := cikTemplate
  else if SameText(AHead, 'api') then
    AKind := cikApiMember
  else if SameText(AHead, 'form') then
    AKind := cikForm
  else if SameText(AHead, 'comp') then
    AKind := cikComponent
  else if SameText(AHead, 'layout') then
    AKind := cikLayout
  else if SameText(AHead, 'test') then
    AKind := cikTest
  else if SameText(AHead, 'help') then
    AKind := cikHelp
  else if SameText(AHead, 'set') then
    AKind := cikSetting
  else if SameText(AHead, 'ws') then
    AKind := cikWorkspaceSymbol
  else
    Result := False;
end;

procedure TTyCommandCenter.SplitQuery(const AQuery: string;
  out AHasKind: Boolean; out AKind: TTyCenterItemKind;
  out ANeedle: string);
var
  Head: string;
  Mark: Integer;
begin
  AHasKind := False;
  AKind := cikCommand;
  ANeedle := AQuery;
  Mark := Pos(':', AQuery);
  if Mark = 0 then
    Exit;
  Head := Copy(AQuery, 1, Mark - 1);
  if Head = '' then
    Exit;
  if Pos(' ', Head) > 0 then
    Exit;
  ANeedle := Trim(Copy(AQuery, Mark + 1, MaxInt));
  if not PrefixKind(Head, AKind) then
    Exit;
  AHasKind := True;
end;

function TTyCommandCenter.Query(const AQuery: string; const ADocuments,
  ARecents, AProjectFiles, AWorkspaceFiles: array of string;
  const ASymbols: array of TTyCenterSymbol;
  const AProjects, APackages: array of TTyCenterFile;
  const ATemplates, AApi: array of TTyCenterCatalogEntry;
  const AForms, AComponents: array of TTyCenterDesignerEntry): TTyCenterItems;
begin
  Result := Query(AQuery, ADocuments, ARecents, AProjectFiles, AWorkspaceFiles,
    ASymbols, AProjects, APackages, ATemplates, AApi, AForms, AComponents, []);
end;

function TTyCommandCenter.Query(const AQuery: string; const ADocuments,
  ARecents, AProjectFiles, AWorkspaceFiles: array of string;
  const ASymbols: array of TTyCenterSymbol;
  const AProjects, APackages: array of TTyCenterFile;
  const ATemplates, AApi: array of TTyCenterCatalogEntry;
  const AForms, AComponents: array of TTyCenterDesignerEntry;
  const ALayouts: array of TTyCenterLayoutEntry): TTyCenterItems;
begin
  Result := Query(AQuery, ADocuments, ARecents, AProjectFiles, AWorkspaceFiles,
    ASymbols, AProjects, APackages, ATemplates, AApi, AForms, AComponents,
    ALayouts, []);
end;

function TTyCommandCenter.Query(const AQuery: string; const ADocuments,
  ARecents, AProjectFiles, AWorkspaceFiles: array of string;
  const ASymbols: array of TTyCenterSymbol;
  const AProjects, APackages: array of TTyCenterFile;
  const ATemplates, AApi: array of TTyCenterCatalogEntry;
  const AForms, AComponents: array of TTyCenterDesignerEntry;
  const ALayouts: array of TTyCenterLayoutEntry;
  const ATests: array of TTyCenterTestEntry): TTyCenterItems;
begin
  Result := Query(AQuery, ADocuments, ARecents, AProjectFiles, AWorkspaceFiles,
    ASymbols, AProjects, APackages, ATemplates, AApi, AForms, AComponents,
    ALayouts, ATests, []);
end;

function TTyCommandCenter.Query(const AQuery: string; const ADocuments,
  ARecents, AProjectFiles, AWorkspaceFiles: array of string;
  const ASymbols: array of TTyCenterSymbol;
  const AProjects, APackages: array of TTyCenterFile;
  const ATemplates, AApi: array of TTyCenterCatalogEntry;
  const AForms, AComponents: array of TTyCenterDesignerEntry;
  const ALayouts: array of TTyCenterLayoutEntry;
  const ATests: array of TTyCenterTestEntry;
  const AHelp: array of TTyCenterHelpEntry): TTyCenterItems;
begin
  Result := Query(AQuery, ADocuments, ARecents, AProjectFiles, AWorkspaceFiles,
    ASymbols, AProjects, APackages, ATemplates, AApi, AForms, AComponents,
    ALayouts, ATests, AHelp, []);
end;

function TTyCommandCenter.Query(const AQuery: string; const ADocuments,
  ARecents, AProjectFiles, AWorkspaceFiles: array of string;
  const ASymbols: array of TTyCenterSymbol;
  const AProjects, APackages: array of TTyCenterFile;
  const ATemplates, AApi: array of TTyCenterCatalogEntry;
  const AForms, AComponents: array of TTyCenterDesignerEntry;
  const ALayouts: array of TTyCenterLayoutEntry;
  const ATests: array of TTyCenterTestEntry;
  const AHelp: array of TTyCenterHelpEntry;
  const ASettings: array of TTyCenterSettingEntry): TTyCenterItems;
begin
  Result := Query(AQuery, ADocuments, ARecents, AProjectFiles, AWorkspaceFiles,
    ASymbols, AProjects, APackages, ATemplates, AApi, AForms, AComponents,
    ALayouts, ATests, AHelp, ASettings, []);
end;

function TTyCommandCenter.Query(const AQuery: string; const ADocuments,
  ARecents, AProjectFiles, AWorkspaceFiles: array of string;
  const ASymbols: array of TTyCenterSymbol;
  const AProjects, APackages: array of TTyCenterFile;
  const ATemplates, AApi: array of TTyCenterCatalogEntry;
  const AForms, AComponents: array of TTyCenterDesignerEntry;
  const ALayouts: array of TTyCenterLayoutEntry;
  const ATests: array of TTyCenterTestEntry;
  const AHelp: array of TTyCenterHelpEntry;
  const ASettings: array of TTyCenterSettingEntry;
  const AWorkspace: array of TTyCenterWorkspaceEntry): TTyCenterItems;
var
  I: Integer;
  Current: TTyCenterItem;
  Item: TTyCenterItem;
  HasPrefix: Boolean;
  PrefixFilter: TTyCenterItemKind;
  Needle: string;
begin
  Result := nil;
  Item := Default(TTyCenterItem);
  SplitQuery(AQuery, HasPrefix, PrefixFilter, Needle);
  for I := 0 to FRegistry.Count - 1 do
  begin
    Current := FRegistry.Items(I);
    if (not HasPrefix or (PrefixFilter = cikCommand)) and
      (Matches(Current.Title, Needle) or Matches(Current.Id, Needle) or
      Matches(Current.Category, Needle)) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Current;
    end;
  end;
  for I := 0 to High(ADocuments) do
    if (not HasPrefix or (PrefixFilter = cikDocument)) and
      Matches(ADocuments[I], Needle) then
    begin
      Item.Kind := cikDocument;
      Item.Id := ADocuments[I];
      Item.Title := ADocuments[I];
      Item.Category := 'Document';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(ARecents) do
    if (not HasPrefix or (PrefixFilter = cikRecent)) and
      Matches(ARecents[I], Needle) then
    begin
      Item.Kind := cikRecent;
      Item.Id := ARecents[I];
      Item.Title := ARecents[I];
      Item.Category := 'Recent';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AProjectFiles) do
    if (not HasPrefix or (PrefixFilter = cikProjectFile)) and
      Matches(AProjectFiles[I], Needle) then
    begin
      Item.Kind := cikProjectFile;
      Item.Id := AProjectFiles[I];
      Item.Title := AProjectFiles[I];
      Item.Category := 'Project file';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AWorkspaceFiles) do
    if (not HasPrefix or (PrefixFilter = cikWorkspaceFile)) and
      Matches(AWorkspaceFiles[I], Needle) then
    begin
      Item.Kind := cikWorkspaceFile;
      Item.Id := AWorkspaceFiles[I];
      Item.Title := AWorkspaceFiles[I];
      Item.Category := 'Workspace file';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(ASymbols) do
    if (not HasPrefix or (PrefixFilter = cikDocumentSymbol)) and
      Matches(ASymbols[I].Name, Needle) then
    begin
      Item.Kind := cikDocumentSymbol;
      Item.Id := ASymbols[I].Path;
      Item.Title := ASymbols[I].Name;
      Item.Category := 'Document symbol';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := ASymbols[I].Line;
      Item.Column := ASymbols[I].Column;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AProjects) do
    if (not HasPrefix or (PrefixFilter = cikProject)) and
      Matches(AProjects[I].Name, Needle) then
    begin
      Item.Kind := cikProject;
      Item.Id := AProjects[I].Path;
      Item.Title := AProjects[I].Path;
      Item.Category := 'Project';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(APackages) do
    if (not HasPrefix or (PrefixFilter = cikPackage)) and
      Matches(APackages[I].Name, Needle) then
    begin
      Item.Kind := cikPackage;
      Item.Id := APackages[I].Path;
      Item.Title := APackages[I].Path;
      Item.Category := 'Package';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(ATemplates) do
    if (not HasPrefix or (PrefixFilter = cikTemplate)) and
      Matches(ATemplates[I].Name, Needle) then
    begin
      Item.Kind := cikTemplate;
      Item.Id := ATemplates[I].Identity;
      Item.Title := ATemplates[I].Name;
      Item.Category := 'Template';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AApi) do
    if (not HasPrefix or (PrefixFilter = cikApiMember)) and
      Matches(AApi[I].Name, Needle) then
    begin
      Item.Kind := cikApiMember;
      Item.Id := AApi[I].Identity;
      Item.Title := AApi[I].Name;
      Item.Category := 'API member';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AForms) do
    if (not HasPrefix or (PrefixFilter = cikForm)) and
      (Matches(AForms[I].Name, Needle) or Matches(AForms[I].ClassName,
      Needle) or Matches(AForms[I].Identity, Needle)) then
    begin
      Item.Kind := cikForm;
      Item.Id := AForms[I].Identity;
      Item.Title := AForms[I].Name;
      Item.Category := 'Form';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := AForms[I].ClassName;
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AComponents) do
    if (not HasPrefix or (PrefixFilter = cikComponent)) and
      (Matches(AComponents[I].Name, Needle) or Matches(AComponents[I].ClassName,
      Needle) or Matches(AComponents[I].Identity, Needle)) then
    begin
      Item.Kind := cikComponent;
      Item.Id := AComponents[I].Identity;
      Item.Title := AComponents[I].Name;
      Item.Category := 'Component';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := AComponents[I].ClassName;
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(ALayouts) do
    if (not HasPrefix or (PrefixFilter = cikLayout)) and
      (Matches(ALayouts[I].Caption, Needle) or Matches(ALayouts[I].PageId,
      Needle)) then
    begin
      Item.Kind := cikLayout;
      Item.Id := ALayouts[I].PageId;
      Item.Title := ALayouts[I].Caption;
      Item.Category := 'Layout';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(ATests) do
    if (not HasPrefix or (PrefixFilter = cikTest)) and
      (Matches(ATests[I].Name, Needle) or Matches(ATests[I].State,
      Needle) or Matches(ATests[I].Identity, Needle)) then
    begin
      Item.Kind := cikTest;
      Item.Id := ATests[I].Identity;
      Item.Title := ATests[I].Name;
      Item.Category := 'Test';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := ATests[I].State;
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AHelp) do
    if (not HasPrefix or (PrefixFilter = cikHelp)) and
      (Matches(AHelp[I].SymbolName, Needle) or Matches(AHelp[I].SourceId,
      Needle) or Matches(AHelp[I].Identity, Needle)) then
    begin
      Item.Kind := cikHelp;
      Item.Id := AHelp[I].Identity;
      Item.Title := AHelp[I].SymbolName;
      Item.Category := 'Help';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := AHelp[I].SourceId;
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(ASettings) do
    if (not HasPrefix or (PrefixFilter = cikSetting)) and
      (Matches(ASettings[I].Name, Needle) or Matches(ASettings[I].Group,
      Needle) or Matches(ASettings[I].Identity, Needle)) then
    begin
      Item.Kind := cikSetting;
      Item.Id := ASettings[I].Identity;
      Item.Title := ASettings[I].Name;
      Item.Category := 'Setting';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := ASettings[I].Group;
      Item.Line := 0;
      Item.Column := 0;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
  for I := 0 to High(AWorkspace) do
    if (not HasPrefix or (PrefixFilter = cikWorkspaceSymbol)) and
      (AWorkspace[I].Found or
      Matches(AWorkspace[I].QualifiedName, Needle) or
      Matches(AWorkspace[I].UnitName, Needle) or
      Matches(AWorkspace[I].Identity, Needle)) then
    begin
      Item.Kind := cikWorkspaceSymbol;
      Item.Id := AWorkspace[I].Path;
      Item.Title := AWorkspace[I].QualifiedName;
      Item.Category := 'Workspace symbol';
      Item.Enabled := True;
      Item.Reason := '';
      Item.Detail := '';
      if AWorkspace[I].Found then
        Item.Detail := AWorkspace[I].UnitName;
      Item.Line := AWorkspace[I].Line;
      Item.Column := AWorkspace[I].Column;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Item;
    end;
end;

end.
