unit refs_second;

{$mode objfpc}{$H+}

interface

uses
  refs_target;

function SecondQualified: Integer;
function SecondPlain: Integer;

implementation

function SecondQualified: Integer;
var
  Target: TRefsTarget;
begin
  Target := TRefsTarget.Create;
  try
    Result := Target.Wanted(3);
  finally
    Target.Free;
  end;
end;

function SecondPlain: Integer;
begin
  Result := PlainWanted(4);
end;

end.
