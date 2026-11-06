unit test_breadcrumb;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.lang.protocol,
  tyfpcode.app.breadcrumb;

type
  TBreadcrumbTests = class(TTestCase)
  private
    function Outline: TTyLangItems;
  published
    procedure TheChainFollowsDepth;
    procedure ALaterSiblingReplacesTheEarlierOne;
    procedure AboveTheFirstItemTheChainIsEmpty;
  end;

function OutlineItem(const AText: string; ALine, ADepth: Integer): TTyLangItem;

implementation

function OutlineItem(const AText: string; ALine, ADepth: Integer): TTyLangItem;
begin
  Result := Default(TTyLangItem);
  Result.Text := AText;
  Result.Line := ALine;
  Result.Column := 1;
  Result.Depth := ADepth;
end;

function TBreadcrumbTests.Outline: TTyLangItems;
begin
  Result := nil;
  SetLength(Result, 4);
  Result[0] := OutlineItem('TMainForm', 10, 0);
  Result[1] := OutlineItem('Poll', 20, 1);
  Result[2] := OutlineItem('Refresh', 40, 1);
  Result[3] := OutlineItem('Helper', 80, 0);
end;

procedure TBreadcrumbTests.TheChainFollowsDepth;
var
  Chain: TTyLangItems;
begin
  Chain := BreadcrumbAt(Outline, 25);
  AssertEquals('a class and its method', 2, Length(Chain));
  AssertEquals('the class first', 'TMainForm', Chain[0].Text);
  AssertEquals('then the method', 'Poll', Chain[1].Text);
end;

procedure TBreadcrumbTests.ALaterSiblingReplacesTheEarlierOne;
var
  Chain: TTyLangItems;
begin
  Chain := BreadcrumbAt(Outline, 45);
  AssertEquals('the later method replaces the earlier', 'Refresh', Chain[1].Text);
  Chain := BreadcrumbAt(Outline, 85);
  AssertEquals('a later top-level item drops the deeper ones', 1, Length(Chain));
  AssertEquals('and stands alone', 'Helper', Chain[0].Text);
end;

procedure TBreadcrumbTests.AboveTheFirstItemTheChainIsEmpty;
begin
  AssertEquals('nothing encloses line 1', 0, Length(BreadcrumbAt(Outline, 1)));
  AssertEquals('an empty outline gives nothing', 0,
    Length(BreadcrumbAt(nil, 50)));
end;

initialization
  RegisterTest(TBreadcrumbTests);
end.
