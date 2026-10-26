unit tyfpcode.ops.locale;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsLocale = class
  public
    function Text(const AId, ALocale: string): string;
    function LogicKey(const AKey, ALocale: string): string;
    function SwitchImpact(const ALocale: string): string;
  end;

implementation

function TTyOpsLocale.Text(const AId, ALocale: string): string;
var
  Normalized: string;
begin
  Normalized := LowerCase(Trim(ALocale));
  if AId = 'ops.shelf.title' then
  begin
    if (Normalized = 'zh-cn') or (Normalized = 'zh') then
      Exit('结果架');
    Exit('Results Shelf');
  end;
  if AId = 'ops.shutdown.only-en' then
  begin
    if (Normalized = 'zh-cn') or (Normalized = 'zh') then
      Exit('Shutdown summary (en fallback): no dirty documents lost.');
    Exit('Shutdown summary: no dirty documents lost.');
  end;
  if (Normalized = 'zh-cn') or (Normalized = 'zh') then
    Exit('(' + AId + ' en fallback): ' + AId);
  Result := AId;
end;

function TTyOpsLocale.LogicKey(const AKey, ALocale: string): string;
begin
  Result := AKey;
end;

function TTyOpsLocale.SwitchImpact(const ALocale: string): string;
begin
  Result := 'switching to "' + ALocale +
    '" needs a Workbench restart before localized layouts apply.';
end;

end.
