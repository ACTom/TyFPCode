unit tyfpcode.app.quickpick;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.app.commandcenter;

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

implementation

uses
  SysUtils;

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

end.
