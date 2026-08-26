unit refs_target;

{$mode objfpc}{$H+}

interface

type
  TRefsTarget = class
  public
    function Wanted(AValue: Integer): Integer;
  end;

function PlainWanted(AValue: Integer): Integer;

implementation

function TRefsTarget.Wanted(AValue: Integer): Integer;
begin
  Result := AValue;
end;

function PlainWanted(AValue: Integer): Integer;
begin
  Result := AValue;
end;

end.
