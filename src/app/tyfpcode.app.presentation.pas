unit tyfpcode.app.presentation;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  ToastLimit = 5;
  ToastTimeoutMs = 5000;
  PresentationStatusSeparator = '  |  ';

type
  TTyToast = record
    Text: string;
    PostedTick: QWord;
  end;

  TTyToasts = array of TTyToast;

  TTyToastCenter = class
  private
    FItems: TTyToasts;
  public
    procedure PostToast(const AText: string; ANowTick: QWord);
    procedure ClearExpired(ANowTick: QWord);
    procedure Dismiss(AIndex: Integer);
    function ListToasts: TTyToasts;
  end;

function ShelfRevealForTransition(AFailedBuild: Boolean): Boolean;
function StatusProjectionText(AActiveNotifications,
  AActiveOperations: Integer): string;
function ProblemsStatusText(AErrors, AWarnings: Integer): string;

implementation

procedure TTyToastCenter.PostToast(const AText: string; ANowTick: QWord);
var
  Fresh: TTyToast;
  I: Integer;
begin
  ClearExpired(ANowTick);
  Fresh.Text := AText;
  Fresh.PostedTick := ANowTick;
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := Fresh;
  while Length(FItems) > ToastLimit do
  begin
    for I := 1 to High(FItems) do
      FItems[I - 1] := FItems[I];
    SetLength(FItems, Length(FItems) - 1);
  end;
end;

procedure TTyToastCenter.ClearExpired(ANowTick: QWord);
var
  I: Integer;
  Kept: TTyToasts;
begin
  Kept := nil;
  for I := 0 to High(FItems) do
    if ANowTick - FItems[I].PostedTick < ToastTimeoutMs then
    begin
      SetLength(Kept, Length(Kept) + 1);
      Kept[High(Kept)] := FItems[I];
    end;
  FItems := Kept;
end;

procedure TTyToastCenter.Dismiss(AIndex: Integer);
var
  I: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FItems)) then
    Exit;
  for I := AIndex + 1 to High(FItems) do
    FItems[I - 1] := FItems[I];
  SetLength(FItems, Length(FItems) - 1);
end;

function TTyToastCenter.ListToasts: TTyToasts;
begin
  Result := Copy(FItems, 0, Length(FItems));
end;

function ShelfRevealForTransition(AFailedBuild: Boolean): Boolean;
begin
  Result := AFailedBuild;
end;

function StatusCountText(ACount: Integer; const ASingular,
  APlural: string): string;
begin
  if ACount = 1 then
    Result := '1 ' + ASingular
  else
    Result := IntToStr(ACount) + ' ' + APlural;
end;

function StatusProjectionText(AActiveNotifications,
  AActiveOperations: Integer): string;
begin
  if (AActiveNotifications = 0) and (AActiveOperations = 0) then
    Exit('');
  Result := PresentationStatusSeparator + StatusCountText(AActiveNotifications,
    'notification', 'notifications') + PresentationStatusSeparator +
    StatusCountText(AActiveOperations, 'operation', 'operations');
end;

function ProblemsStatusText(AErrors, AWarnings: Integer): string;
begin
  if (AErrors = 0) and (AWarnings = 0) then
    Exit('');
  Result := PresentationStatusSeparator;
  if AErrors > 0 then
  begin
    Result := Result + StatusCountText(AErrors, 'error', 'errors');
    if AWarnings > 0 then
      Result := Result + PresentationStatusSeparator;
  end;
  if AWarnings > 0 then
    Result := Result + StatusCountText(AWarnings, 'warning', 'warnings');
end;

end.
