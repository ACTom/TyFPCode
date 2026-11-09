unit tyfpcode.app.quickpick;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.app.commandcenter, tyfpcode.core.buildcontext;

type
  TTyQuickPickList = (qplCommands, qplQuickOpen, qplBuildContext, qplLaunch,
    qplToolchain, qplOperations, qplKeybindings);

  TTyPickItem = record
    Id, Title, Detail, Icon: string;
    Enabled, Current: Boolean;
    Tag: Integer;
  end;

  TTyPickItems = array of TTyPickItem;

function CenterPickItems(const AItems: TTyCenterItems): TTyPickItems;
function QuickOpenPickItems(const AItems: TTyCenterItems): TTyPickItems;
function FilterPickItems(const AItems: TTyPickItems;
  const AQuery: string): TTyPickItems;
function BuildContextPickItems(const AProjects: array of string;
  const AActiveProject: string; const AModes: array of string;
  const AActiveMode: string; const ATarget: TTyBuildTarget;
  const AQuery: string): TTyPickItems;
function LaunchPickItems(const AProjects: array of string;
  const AStartup: string; const AProfiles: array of string;
  const AActiveProfile: string): TTyPickItems;
function ToolchainPickItems(const AIds: array of string;
  const ABound: string): TTyPickItems;

implementation

uses
  SysUtils;

resourcestring
  PickDetailActivate = 'Activate';
  PickDetailBuildMode = 'Build mode';
  PickDetailTarget = 'Target';
  PickDetailStartup = 'Startup project';
  PickDetailProfile = 'Launch profile';
  PickDetailToolchain = 'Toolchain';
  PickTitleProjectDefault = '(Project default)';

const
  OfferedTargets: array[0..7] of string = ('x86_64-win64', 'i386-win32',
    'x86_64-linux', 'i386-linux', 'aarch64-linux', 'arm-linux',
    'x86_64-darwin', 'aarch64-darwin');
  CenterKindIcons: array[TTyCenterItemKind] of string = ('zap', 'file-text',
    'history', 'file-code', 'file', 'braces', 'boxes', 'package',
    'layout-template', 'book-open', 'app-window', 'component', 'panel-bottom',
    'flask-conical', 'circle-help', 'settings', 'hash');
  QuickOpenKinds = [cikDocument, cikRecent, cikProjectFile, cikWorkspaceFile];
  LineKinds = [cikDocumentSymbol, cikWorkspaceSymbol];
  DetailKinds = [cikForm, cikComponent, cikTest, cikHelp, cikSetting];

function CenterPickDetail(const AItem: TTyCenterItem): string;
begin
  Result := AItem.Category;
  if AItem.Kind in LineKinds then
    Result := Result + ':' + IntToStr(AItem.Line)
  else if (AItem.Kind in DetailKinds) and (AItem.Detail <> '') then
    Result := Result + ' (' + AItem.Detail + ')';
  if not AItem.Enabled then
    Result := Result + ' - ' + AItem.Reason;
end;

function CenterPickItem(const AItem: TTyCenterItem;
  AIndex: Integer): TTyPickItem;
begin
  Result := Default(TTyPickItem);
  Result.Id := AItem.Id;
  Result.Title := AItem.Title;
  Result.Detail := CenterPickDetail(AItem);
  Result.Icon := CenterKindIcons[AItem.Kind];
  Result.Enabled := AItem.Enabled;
  Result.Current := False;
  Result.Tag := AIndex;
end;

function CenterPickItems(const AItems: TTyCenterItems): TTyPickItems;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, Length(AItems));
  for Index := 0 to High(AItems) do
    Result[Index] := CenterPickItem(AItems[Index], Index);
end;

function QuickOpenPickItems(const AItems: TTyCenterItems): TTyPickItems;
var
  Count: Integer;
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, Length(AItems));
  Count := 0;
  for Index := 0 to High(AItems) do
    if AItems[Index].Kind in QuickOpenKinds then
    begin
      Result[Count] := CenterPickItem(AItems[Index], Index);
      Inc(Count);
    end;
  SetLength(Result, Count);
end;

function FilterPickItems(const AItems: TTyPickItems;
  const AQuery: string): TTyPickItems;
var
  Count: Integer;
  Index: Integer;
  Needle: string;
begin
  Result := nil;
  SetLength(Result, Length(AItems));
  Needle := LowerCase(AQuery);
  Count := 0;
  for Index := 0 to High(AItems) do
    if (Needle = '') or (Pos(Needle, LowerCase(AItems[Index].Title)) > 0) or
      (Pos(Needle, LowerCase(AItems[Index].Detail)) > 0) then
    begin
      Result[Count] := AItems[Index];
      Inc(Count);
    end;
  SetLength(Result, Count);
end;

function MakePick(const AId, ATitle, ADetail, AIcon: string;
  ACurrent: Boolean): TTyPickItem;
begin
  Result := Default(TTyPickItem);
  Result.Id := AId;
  Result.Title := ATitle;
  Result.Detail := ADetail;
  Result.Icon := AIcon;
  Result.Enabled := True;
  Result.Current := ACurrent;
end;

procedure AppendPick(var AItems: TTyPickItems; const AItem: TTyPickItem);
begin
  SetLength(AItems, Length(AItems) + 1);
  AItems[High(AItems)] := AItem;
end;

function LooksLikeTarget(const AText: string): Boolean;
var
  Dashes, Index: Integer;
begin
  Result := False;
  Dashes := 0;
  for Index := 1 to Length(AText) do
    case AText[Index] of
      'a'..'z', '0'..'9', '_':
        ;
      '-':
        begin
          Inc(Dashes);
          if (Index = 1) or (Index = Length(AText)) then
            Exit;
        end;
    else
      Exit;
    end;
  Result := Dashes = 1;
end;

function TargetName(const ATarget: TTyBuildTarget): string;
begin
  Result := '';
  if ATarget.HasDetails then
    Result := ATarget.TargetCpu + '-' + ATarget.TargetOs;
end;

function BuildContextPickItems(const AProjects: array of string;
  const AActiveProject: string; const AModes: array of string;
  const AActiveMode: string; const ATarget: TTyBuildTarget;
  const AQuery: string): TTyPickItems;
var
  Active: string;
  Index: Integer;
  Listed: Boolean;
begin
  Result := nil;
  for Index := 0 to High(AProjects) do
    AppendPick(Result, MakePick('project:' + AProjects[Index],
      ExtractFileName(AProjects[Index]), PickDetailActivate, 'folder-open',
      AProjects[Index] = AActiveProject));
  AppendPick(Result, MakePick('mode:', PickTitleProjectDefault,
    PickDetailBuildMode, 'hammer', AActiveMode = ''));
  for Index := 0 to High(AModes) do
    AppendPick(Result, MakePick('mode:' + AModes[Index], AModes[Index],
      PickDetailBuildMode, 'hammer', AModes[Index] = AActiveMode));
  Active := TargetName(ATarget);
  AppendPick(Result, MakePick('target:', PickTitleProjectDefault,
    PickDetailTarget, 'cpu', Active = ''));
  Listed := False;
  for Index := 0 to High(OfferedTargets) do
  begin
    AppendPick(Result, MakePick('target:' + OfferedTargets[Index],
      OfferedTargets[Index], PickDetailTarget, 'cpu',
      OfferedTargets[Index] = Active));
    Listed := Listed or (OfferedTargets[Index] = AQuery);
  end;
  if LooksLikeTarget(AQuery) and not Listed then
    AppendPick(Result, MakePick('target:' + AQuery, AQuery,
      PickDetailTarget, 'cpu', AQuery = Active));
end;

function LaunchPickItems(const AProjects: array of string;
  const AStartup: string; const AProfiles: array of string;
  const AActiveProfile: string): TTyPickItems;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to High(AProjects) do
    AppendPick(Result, MakePick('startup:' + AProjects[Index],
      ExtractFileName(AProjects[Index]), PickDetailStartup, 'rocket',
      AProjects[Index] = AStartup));
  for Index := 0 to High(AProfiles) do
    AppendPick(Result, MakePick('profile:' + AProfiles[Index],
      AProfiles[Index], PickDetailProfile, 'play',
      AProfiles[Index] = AActiveProfile));
end;

function ToolchainPickItems(const AIds: array of string;
  const ABound: string): TTyPickItems;
var
  Index: Integer;
  Listed: Boolean;
begin
  Result := nil;
  Listed := False;
  for Index := 0 to High(AIds) do
  begin
    AppendPick(Result, MakePick('toolchain:' + AIds[Index], AIds[Index],
      PickDetailToolchain, 'wrench', AIds[Index] = ABound));
    Listed := Listed or (AIds[Index] = ABound);
  end;
  if (ABound <> '') and not Listed then
    AppendPick(Result, MakePick('toolchain:' + ABound, ABound,
      PickDetailToolchain, 'wrench', True));
end;

end.
