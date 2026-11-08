unit tyfpcode.ui.outlineicons;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

const
  OutlineReasonIcon = 'info';

function OutlineIconName(const ADetail: string; AHasMembers: Boolean): string;

implementation

function OutlineIconName(const ADetail: string; AHasMembers: Boolean): string;
begin
  if SameText(ADetail, 'Type') then
  begin
    if AHasMembers then
      Result := 'box'
    else
      Result := 'type';
  end
  else if SameText(ADetail, 'Procedure') then
    Result := 'square-function'
  else if SameText(ADetail, 'Property') then
    Result := 'wrench'
  else if SameText(ADetail, 'Var') or SameText(ADetail, 'Const') then
    Result := 'variable'
  else
    Result := 'circle-dot';
end;

end.
