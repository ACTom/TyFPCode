unit tyfpcode.app.quickpick;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.app.commandcenter, tyfpcode.build.platforms,
  tyfpcode.core.buildcontext, tyfpcode.core.document,
  tyfpcode.core.encodings, tyfpcode.vcs.gitlog;

const
  PickReopenPrefix = 'reopen:';
  PickSavePrefix = 'save:';
  PickLineEndingPrefix = 'line:';
  PickSwitchPrefix = 'switch:';
  PickCreatePrefix = 'create:';

type
  TTyQuickPickList = (qplCommands, qplQuickOpen, qplBuildContext, qplLaunch,
    qplToolchain, qplOperations, qplGoToLine, qplEncoding, qplLineEnding,
    qplSymbols, qplUnits, qplBranches);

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
  const AActiveMode: string; const APlatforms: TTyPlatforms;
  const ATarget: TTyBuildTarget; const AQuery: string): TTyPickItems;
function LaunchPickItems(const AProjects: array of string;
  const AStartup: string; const AProfiles: array of string;
  const AActiveProfile: string): TTyPickItems;
function GoToLinePickItems(const AQuery: string;
  ALineCount: Integer): TTyPickItems;
function TryReadPlace(const AText: string; ALineCount: Integer; out ALine,
  AColumn: Integer): Boolean;
function ToolchainPickItems(const AIds: array of string;
  const ABound: string): TTyPickItems;
function EncodingPickItems(const ACurrent: TTyTextCoding): TTyPickItems;
function LineEndingPickItems(ACurrent: TTyLineEnding): TTyPickItems;
function BranchPickItems(const ABranches: TTyBranches; AKnown: Boolean;
  const AQuery: string): TTyPickItems;
function TryPickedCoding(const AId, APrefix: string;
  out ACoding: TTyTextCoding): Boolean;
function TryPickedLineEnding(const AId: string;
  out AEnding: TTyLineEnding): Boolean;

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
  PickGoToLineFormat = 'Go to line %d';
  PickGoToColumnFormat = 'Go to line %d, column %d';
  PickLineRangeFormat = 'Type a line number between 1 and %d.';
  PickTitleProjectDefault = '(Project default)';
  PickReopenFormat = 'Reopen with %s';
  PickSaveFormat = 'Save with %s';
  PickDetailReopen = 'Show the bytes of the file this way';
  PickDetailSave = 'Write the file this way';
  PickLineEndingCrLf = 'CRLF';
  PickLineEndingLf = 'LF';
  PickLineEndingCr = 'CR';
  PickDetailWindows = 'Windows';
  PickDetailUnix = 'Linux and macOS';
  PickDetailOldMac = 'Classic Mac OS';
  PickCreateBranchFormat = 'Create branch %s';
  PickDetailCreateBranch = 'from the last commit, and switch to it';
  PickNoBranchNameFormat = '%s cannot be the name of a branch.';
  PickReadingBranches = 'Reading the branches...';

const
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
  if (AItem.Kind = cikWorkspaceSymbol) and (AItem.Detail <> '') then
    Result := Result + ' (' + AItem.Detail + ')';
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
  const AActiveMode: string; const APlatforms: TTyPlatforms;
  const ATarget: TTyBuildTarget; const AQuery: string): TTyPickItems;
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
  for Index := 0 to High(APlatforms) do
  begin
    AppendPick(Result, MakePick('target:' + APlatforms[Index].Name,
      APlatforms[Index].Caption, PickDetailTarget, 'cpu',
      APlatforms[Index].Name = Active));
    Listed := Listed or (APlatforms[Index].Name = AQuery);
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

function TryPickedCoding(const AId, APrefix: string;
  out ACoding: TTyTextCoding): Boolean;
begin
  Result := (Copy(AId, 1, Length(APrefix)) = APrefix) and
    TryCodingFromId(Copy(AId, Length(APrefix) + 1, MaxInt), ACoding);
end;

function EncodingPickItems(const ACurrent: TTyTextCoding): TTyPickItems;
var
  Coding: TTyTextCoding;
begin
  Result := nil;
  for Coding in OfferedCodings do
    AppendPick(Result, MakePick(PickReopenPrefix + CodingId(Coding),
      Format(PickReopenFormat, [CodingTitle(Coding)]), PickDetailReopen,
      'file-text', Coding = ACurrent));
  if ACurrent.Encoding = teUnsupported then
    Exit;
  for Coding in OfferedCodings do
    AppendPick(Result, MakePick(PickSavePrefix + CodingId(Coding),
      Format(PickSaveFormat, [CodingTitle(Coding)]), PickDetailSave,
      'save', False));
end;

function LineEndingPickItems(ACurrent: TTyLineEnding): TTyPickItems;
begin
  Result := nil;
  AppendPick(Result, MakePick(PickLineEndingPrefix + 'crlf',
    PickLineEndingCrLf, PickDetailWindows, 'corner-down-left',
    ACurrent = tleCrLf));
  AppendPick(Result, MakePick(PickLineEndingPrefix + 'lf',
    PickLineEndingLf, PickDetailUnix, 'corner-down-left',
    ACurrent = tleLf));
  AppendPick(Result, MakePick(PickLineEndingPrefix + 'cr',
    PickLineEndingCr, PickDetailOldMac, 'corner-down-left',
    ACurrent = tleCr));
end;

function BranchPickItems(const ABranches: TTyBranches; AKnown: Boolean;
  const AQuery: string): TTyPickItems;
var
  Branch: TTyBranch;
  Item: TTyPickItem;
  Wanted: string;

  function IsFollowed(const ARemote: TTyBranch): Boolean;
  var
    Local: TTyBranch;
  begin
    for Local in ABranches do
      if (Local.Remote = '') and ((Local.Upstream = ARemote.Name) or
        (Local.Name = Copy(ARemote.Name, Length(ARemote.Remote) + 2,
        MaxInt))) then
        Exit(True);
    Result := False;
  end;

  procedure Offer(ARemote: Boolean);
  begin
    for Branch in ABranches do
    begin
      if ((Branch.Remote <> '') <> ARemote) or
        (ARemote and IsFollowed(Branch)) then
        Continue;
      Item := MakePick(PickSwitchPrefix + Branch.Name, Branch.Name,
        Branch.Subject, 'git-branch', Branch.Current);
      if Branch.Track <> '' then
        Item.Detail := Branch.Track + '  ' + Item.Detail;
      if ARemote then
        Item.Icon := 'cloud';
      AppendPick(Result, Item);
    end;
  end;

  function IsThere: Boolean;
  begin
    for Branch in ABranches do
      if (Branch.Remote = '') and (Branch.Name = Wanted) then
        Exit(True);
    Result := False;
  end;

begin
  Result := nil;
  Wanted := Trim(AQuery);
  Offer(False);
  Offer(True);
  Result := FilterPickItems(Result, Wanted);
  if (Wanted <> '') and not IsThere then
  begin
    Item := MakePick(PickCreatePrefix + Wanted,
      Format(PickCreateBranchFormat, [Wanted]), PickDetailCreateBranch,
      'plus', False);
    if not IsBranchName(Wanted) then
    begin
      Item.Title := Format(PickNoBranchNameFormat, [Wanted]);
      Item.Detail := '';
      Item.Icon := 'info';
      Item.Enabled := False;
    end;
    AppendPick(Result, Item);
  end;
  if (Result = nil) and not AKnown then
  begin
    AppendPick(Result, MakePick('', PickReadingBranches, '', 'info',
      False));
    Result[0].Enabled := False;
  end;
end;

function TryPickedLineEnding(const AId: string;
  out AEnding: TTyLineEnding): Boolean;
begin
  Result := True;
  case AId of
    PickLineEndingPrefix + 'crlf': AEnding := tleCrLf;
    PickLineEndingPrefix + 'lf': AEnding := tleLf;
    PickLineEndingPrefix + 'cr': AEnding := tleCr;
  else
    Result := False;
  end;
end;

function TryReadPlace(const AText: string; ALineCount: Integer; out ALine,
  AColumn: Integer): Boolean;
var
  Column, Line: string;
  Mark: Integer;
begin
  AColumn := 1;
  Line := Trim(AText);
  Column := '';
  Mark := Pos(':', StringReplace(Line, ',', ':', [rfReplaceAll]));
  if Mark > 0 then
  begin
    Column := Trim(Copy(Line, Mark + 1, MaxInt));
    Line := Trim(Copy(Line, 1, Mark - 1));
  end;
  Result := TryStrToInt(Line, ALine) and (ALine >= 1) and
    (ALine <= ALineCount) and ((Column = '') or
    (TryStrToInt(Column, AColumn) and (AColumn >= 1)));
end;

function GoToLinePickItems(const AQuery: string;
  ALineCount: Integer): TTyPickItems;
var
  Column, Line: Integer;
begin
  Result := nil;
  SetLength(Result, 1);
  Result[0] := Default(TTyPickItem);
  Result[0].Id := Trim(AQuery);
  Result[0].Icon := 'hash';
  Result[0].Enabled := TryReadPlace(AQuery, ALineCount, Line, Column);
  if not Result[0].Enabled then
    Result[0].Title := Format(PickLineRangeFormat, [ALineCount])
  else if Column = 1 then
    Result[0].Title := Format(PickGoToLineFormat, [Line])
  else
    Result[0].Title := Format(PickGoToColumnFormat, [Line, Column]);
end;

end.
