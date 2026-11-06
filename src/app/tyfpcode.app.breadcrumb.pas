unit tyfpcode.app.breadcrumb;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.lang.protocol;

function BreadcrumbAt(const AOutline: TTyLangItems; ALine: Integer): TTyLangItems;

implementation

function BreadcrumbAt(const AOutline: TTyLangItems; ALine: Integer): TTyLangItems;
var
  Index, Depth: Integer;
begin
  Result := nil;
  for Index := 0 to High(AOutline) do
  begin
    if AOutline[Index].Line > ALine then
      Continue;
    Depth := AOutline[Index].Depth;
    if Depth < 0 then
      Depth := 0;
    if Depth > Length(Result) then
      Continue;
    SetLength(Result, Depth + 1);
    Result[Depth] := AOutline[Index];
  end;
end;

end.
