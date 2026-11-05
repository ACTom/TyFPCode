unit tyfpcode.term.tabs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.term.session;

type
  ETyTerminalTabError = class(Exception);

  TTyTerminalTabList = class
  private
    FActiveIndex: Integer;
    FNextNumber: Integer;
    FTabs: array of TTyTerminalSession;
    FTitles: array of string;
    FColors: array of string;
    FIcons: array of string;
    procedure CheckIndex(AIndex: Integer);
    function GetActive: TTyTerminalSession;
    function GetCount: Integer;
    function GetTab(AIndex: Integer): TTyTerminalSession;
    function GetTabTitle(AIndex: Integer): string;
    function GetTabColor(AIndex: Integer): string;
    function GetTabIcon(AIndex: Integer): string;
    procedure RemoveAt(AIndex: Integer);
  public
    constructor Create;
    destructor Destroy; override;
    function AddSession(const AProfile: TTyShellProfile; ACols,
      ARows: Integer; AScrollbackLimit: SizeUInt;
      const AProvider: ITyTerminalProvider;
      const AWorkingDirectory: string = ''): TTyTerminalSession;
    procedure CloseActive;
    procedure CloseAt(AIndex: Integer);
    procedure PollAll;
    procedure RenameTab(AIndex: Integer; const ATitle: string);
    procedure RenameActive(const ATitle: string);
    procedure MoveActive(ADelta: Integer);
    procedure SetTabColor(AIndex: Integer; const AColor: string);
    procedure SetTabIcon(AIndex: Integer; const AIcon: string);
    procedure SwitchTo(AIndex: Integer);
    function IsTabRunning(AIndex: Integer): Boolean;
    function IsTabExited(AIndex: Integer): Boolean;
    property Active: TTyTerminalSession read GetActive;
    property ActiveIndex: Integer read FActiveIndex;
    property Count: Integer read GetCount;
    property TabColor[AIndex: Integer]: string read GetTabColor;
    property TabIcon[AIndex: Integer]: string read GetTabIcon;
    property TabTitle[AIndex: Integer]: string read GetTabTitle;
    property Tabs[AIndex: Integer]: TTyTerminalSession read GetTab;
  end;

implementation

constructor TTyTerminalTabList.Create;
begin
  inherited Create;
  FActiveIndex := -1;
  FNextNumber := 0;
end;

destructor TTyTerminalTabList.Destroy;
var
  I: Integer;
begin
  for I := 0 to High(FTabs) do
    FTabs[I].Free;
  SetLength(FTabs, 0);
  SetLength(FTitles, 0);
  SetLength(FColors, 0);
  SetLength(FIcons, 0);
  inherited Destroy;
end;

procedure TTyTerminalTabList.CheckIndex(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= Length(FTabs)) then
    raise ETyTerminalTabError.Create(
      'No terminal tab owns index ' + IntToStr(AIndex));
end;

function TTyTerminalTabList.GetActive: TTyTerminalSession;
begin
  if (FActiveIndex < 0) or (FActiveIndex > High(FTabs)) then
    Exit(nil);
  Result := FTabs[FActiveIndex];
end;

function TTyTerminalTabList.GetCount: Integer;
begin
  Result := Length(FTabs);
end;

function TTyTerminalTabList.GetTab(
  AIndex: Integer): TTyTerminalSession;
begin
  CheckIndex(AIndex);
  Result := FTabs[AIndex];
end;

function TTyTerminalTabList.GetTabTitle(AIndex: Integer): string;
begin
  CheckIndex(AIndex);
  Result := FTitles[AIndex];
end;

function TTyTerminalTabList.GetTabColor(AIndex: Integer): string;
begin
  CheckIndex(AIndex);
  Result := FColors[AIndex];
end;

function TTyTerminalTabList.GetTabIcon(AIndex: Integer): string;
begin
  CheckIndex(AIndex);
  Result := FIcons[AIndex];
end;

procedure TTyTerminalTabList.RemoveAt(AIndex: Integer);
var
  I: Integer;
begin
  FTabs[AIndex].Free;
  for I := AIndex to High(FTabs) - 1 do
  begin
    FTabs[I] := FTabs[I + 1];
    FTitles[I] := FTitles[I + 1];
    FColors[I] := FColors[I + 1];
    FIcons[I] := FIcons[I + 1];
  end;
  SetLength(FTabs, Length(FTabs) - 1);
  SetLength(FTitles, Length(FTitles) - 1);
  SetLength(FColors, Length(FColors) - 1);
  SetLength(FIcons, Length(FIcons) - 1);
end;

function TTyTerminalTabList.AddSession(const AProfile: TTyShellProfile;
  ACols, ARows: Integer; AScrollbackLimit: SizeUInt;
  const AProvider: ITyTerminalProvider;
  const AWorkingDirectory: string = ''): TTyTerminalSession;
var
  Identity: string;
begin
  Inc(FNextNumber);
  Identity := 'term-' + IntToStr(FNextNumber);
  Result := TTyTerminalSession.Create(Identity, AWorkingDirectory,
    AProfile, ACols, ARows, AScrollbackLimit, AProvider);
  SetLength(FTabs, Length(FTabs) + 1);
  FTabs[High(FTabs)] := Result;
  SetLength(FTitles, Length(FTitles) + 1);
  FTitles[High(FTitles)] := Identity;
  SetLength(FColors, Length(FColors) + 1);
  FColors[High(FColors)] := '';
  SetLength(FIcons, Length(FIcons) + 1);
  FIcons[High(FIcons)] := '';
  FActiveIndex := High(FTabs);
end;

procedure TTyTerminalTabList.CloseActive;
begin
  if Length(FTabs) = 0 then
    Exit;
  CloseAt(FActiveIndex);
end;

procedure TTyTerminalTabList.CloseAt(AIndex: Integer);
begin
  CheckIndex(AIndex);
  RemoveAt(AIndex);
  if Length(FTabs) = 0 then
    FActiveIndex := -1
  else if AIndex < FActiveIndex then
    Dec(FActiveIndex)
  else if FActiveIndex > High(FTabs) then
    FActiveIndex := High(FTabs);
end;

procedure TTyTerminalTabList.PollAll;
var
  I: Integer;
begin
  for I := 0 to High(FTabs) do
    FTabs[I].Poll;
end;

procedure TTyTerminalTabList.RenameTab(AIndex: Integer;
  const ATitle: string);
var
  Cleaned: string;
begin
  CheckIndex(AIndex);
  Cleaned := Trim(ATitle);
  if Cleaned = '' then
    Cleaned := FTabs[AIndex].Id;
  FTitles[AIndex] := Cleaned;
end;

procedure TTyTerminalTabList.RenameActive(const ATitle: string);
begin
  if Length(FTabs) = 0 then
    Exit;
  if (FActiveIndex < 0) or (FActiveIndex > High(FTabs)) then
    Exit;
  RenameTab(FActiveIndex, ATitle);
end;

procedure TTyTerminalTabList.MoveActive(ADelta: Integer);
var
  NewIndex: Integer;
  Step: Integer;
  TempSession: TTyTerminalSession;
  TempTitle: string;
  TempColor: string;
  TempIcon: string;
begin
  if Length(FTabs) < 2 then
    Exit;
  if ADelta = 0 then
    Exit;
  if (FActiveIndex < 0) or (FActiveIndex > High(FTabs)) then
    Exit;
  if ADelta < 0 then
    Step := -1
  else
    Step := 1;
  NewIndex := FActiveIndex + Step;
  if (NewIndex < 0) or (NewIndex > High(FTabs)) then
    Exit;
  TempSession := FTabs[FActiveIndex];
  FTabs[FActiveIndex] := FTabs[NewIndex];
  FTabs[NewIndex] := TempSession;
  TempTitle := FTitles[FActiveIndex];
  FTitles[FActiveIndex] := FTitles[NewIndex];
  FTitles[NewIndex] := TempTitle;
  TempColor := FColors[FActiveIndex];
  FColors[FActiveIndex] := FColors[NewIndex];
  FColors[NewIndex] := TempColor;
  TempIcon := FIcons[FActiveIndex];
  FIcons[FActiveIndex] := FIcons[NewIndex];
  FIcons[NewIndex] := TempIcon;
  FActiveIndex := NewIndex;
end;

procedure TTyTerminalTabList.SetTabColor(AIndex: Integer;
  const AColor: string);
begin
  CheckIndex(AIndex);
  FColors[AIndex] := Trim(AColor);
end;

procedure TTyTerminalTabList.SetTabIcon(AIndex: Integer;
  const AIcon: string);
begin
  CheckIndex(AIndex);
  FIcons[AIndex] := Trim(AIcon);
end;

procedure TTyTerminalTabList.SwitchTo(AIndex: Integer);
begin
  CheckIndex(AIndex);
  FActiveIndex := AIndex;
end;

function TTyTerminalTabList.IsTabRunning(AIndex: Integer): Boolean;
begin
  CheckIndex(AIndex);
  Result := Tabs[AIndex].IsRunning;
end;

function TTyTerminalTabList.IsTabExited(AIndex: Integer): Boolean;
begin
  CheckIndex(AIndex);
  Result := not Tabs[AIndex].IsRunning and Tabs[AIndex].HasOpened;
end;

end.
