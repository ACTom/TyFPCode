unit refs_caller;

{$mode objfpc}{$H+}

interface

uses
  refs_target;

function CallQualified: Integer;
function CallPlain: Integer;

implementation

function CallQualified: Integer;
var
  Target: TRefsTarget;
begin
  Target := TRefsTarget.Create;
  try
    Result := Target.Wanted(1);
  finally
    Target.Free;
  end;
end;

function CallPlain: Integer;
begin
  Result := PlainWanted(2);
end;

end.
