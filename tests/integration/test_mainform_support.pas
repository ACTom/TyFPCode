unit test_mainform_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls;

function LivesInside(AControl, AAncestor: TComponent): Boolean;

implementation

function LivesInside(AControl, AAncestor: TComponent): Boolean;
var
  Walker: TControl;
begin
  Result := False;
  if not ((AControl is TControl) and Assigned(AAncestor)) then
    Exit;
  Walker := TControl(AControl).Parent;
  while Assigned(Walker) do
  begin
    if Walker = AAncestor then
      Exit(True);
    Walker := Walker.Parent;
  end;
end;

end.
