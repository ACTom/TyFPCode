unit tyfpcode.ui.layout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  LayoutPageOutput = 'output';
  LayoutPageProblems = 'problems';
  LayoutPageTerminal = 'terminal';
  LayoutPageTasks = 'tasks';
  LayoutPageSourceControl = 'sourcecontrol';
  LayoutPageMerge = 'merge';
  LayoutPageDeploy = 'deploy';
  LayoutPageTemplate = 'template';
  LayoutPageHelp = 'help';
  LayoutPageExplorer = 'explorer';
  LayoutPageFpdoc = 'fpdoc';
  LayoutBottomPageKey = 'layout.bottom-page';
  LayoutBottomCollapsedKey = 'layout.bottom-collapsed';
  LayoutLeftCollapsedKey = 'layout.left-collapsed';
  LayoutRightCollapsedKey = 'layout.right-collapsed';

type
  TTyLayoutModel = class
  private
    FActivePage: string;
    FBottomCollapsed: Boolean;
    FLeftCollapsed: Boolean;
    FRightCollapsed: Boolean;
  public
    constructor Create;
    class function IsKnownPage(const APageId: string): Boolean;
    procedure SelectPage(const APageId: string);
    procedure ToggleBottom;
    procedure SetLeftCollapsed(ACollapsed: Boolean);
    procedure SetRightCollapsed(ACollapsed: Boolean);
    procedure ApplyToSettings(AEntries: TStrings);
    procedure LoadFromSettings(AEntries: TStrings);
    property ActivePage: string read FActivePage;
    property BottomCollapsed: Boolean read FBottomCollapsed;
    property LeftCollapsed: Boolean read FLeftCollapsed;
    property RightCollapsed: Boolean read FRightCollapsed;
  end;

implementation

function EncodeCollapsed(ACollapsed: Boolean): string;
begin
  if ACollapsed then
    Exit('1');
  Result := '0';
end;

function DecodeCollapsed(const AValue: string): Boolean;
begin
  Result := SameText(AValue, '1') or SameText(AValue, 'True');
end;

constructor TTyLayoutModel.Create;
begin
  inherited Create;
  FActivePage := LayoutPageOutput;
  FBottomCollapsed := False;
  FLeftCollapsed := False;
  FRightCollapsed := False;
end;

class function TTyLayoutModel.IsKnownPage(const APageId: string): Boolean;
begin
  Result := (APageId = LayoutPageOutput) or
    (APageId = LayoutPageProblems) or
    (APageId = LayoutPageTerminal) or
    (APageId = LayoutPageTasks) or
    (APageId = LayoutPageSourceControl) or
    (APageId = LayoutPageMerge) or
    (APageId = LayoutPageDeploy) or
    (APageId = LayoutPageTemplate) or
    (APageId = LayoutPageHelp) or
    (APageId = LayoutPageExplorer) or
    (APageId = LayoutPageFpdoc);
end;

procedure TTyLayoutModel.SelectPage(const APageId: string);
begin
  if IsKnownPage(APageId) then
    FActivePage := APageId
  else
    FActivePage := LayoutPageOutput;
end;

procedure TTyLayoutModel.ToggleBottom;
begin
  FBottomCollapsed := not FBottomCollapsed;
end;

procedure TTyLayoutModel.SetLeftCollapsed(ACollapsed: Boolean);
begin
  FLeftCollapsed := ACollapsed;
end;

procedure TTyLayoutModel.SetRightCollapsed(ACollapsed: Boolean);
begin
  FRightCollapsed := ACollapsed;
end;

procedure TTyLayoutModel.ApplyToSettings(AEntries: TStrings);
begin
  if not Assigned(AEntries) then
    Exit;
  AEntries.Values[LayoutBottomPageKey] := FActivePage;
  AEntries.Values[LayoutBottomCollapsedKey] := EncodeCollapsed(FBottomCollapsed);
  AEntries.Values[LayoutLeftCollapsedKey] := EncodeCollapsed(FLeftCollapsed);
  AEntries.Values[LayoutRightCollapsedKey] := EncodeCollapsed(FRightCollapsed);
end;

procedure TTyLayoutModel.LoadFromSettings(AEntries: TStrings);
var
  StoredPage: string;
begin
  if not Assigned(AEntries) then
    Exit;
  StoredPage := AEntries.Values[LayoutBottomPageKey];
  if IsKnownPage(StoredPage) then
    FActivePage := StoredPage
  else
    FActivePage := LayoutPageOutput;
  FBottomCollapsed := DecodeCollapsed(AEntries.Values[LayoutBottomCollapsedKey]);
  FLeftCollapsed := DecodeCollapsed(AEntries.Values[LayoutLeftCollapsedKey]);
  FRightCollapsed := DecodeCollapsed(AEntries.Values[LayoutRightCollapsedKey]);
end;

end.
