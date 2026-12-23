unit test_paths;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.paths;

type
  TPathsTests = class(TTestCase)
  published
    procedure ExpandingAgreesWithTheRuntimeLibrary;
    procedure ComparingAgreesWithTheRuntimeLibrary;
    procedure AnExpandedPathComesBackAsItIs;
  end;

implementation

const
  Spellings: array[0..17] of string = (
    'D:\Projects\Work\main.pas', 'd:\Projects\Work\main.pas',
    'D:/Projects/Work/main.pas', 'D:\Projects\.\Work\main.pas',
    'D:\Projects\Other\..\Work\main.pas', 'D:\Projects\Work\.git\HEAD',
    'D:\Projects\\Work\main.pas', 'D:\', 'D:', 'D:main.pas', 'main.pas',
    '..\main.pas', '.', '', '\\server\share\main.pas',
    '/home/work/main.pas', '/home/work/../main.pas',
    'D:\Projects\Work\');

procedure TPathsTests.ExpandingAgreesWithTheRuntimeLibrary;
var
  Spelling: string;
begin
  for Spelling in Spellings do
    AssertEquals('"' + Spelling + '" expands as ExpandFileName says',
      ExpandFileName(Spelling), ExpandedPath(Spelling));
end;

procedure TPathsTests.ComparingAgreesWithTheRuntimeLibrary;
const
  Others: array[0..5] of string = ('D:\Projects\Work\MAIN.pas',
    'D:\Projects\Work\main.pas', 'D:\Projects\Work\main.lfm',
    'D:\Projects\Work\main.pas2', 'D:\Projects\W'#$C3#$96'rk\main.pas',
    'D:\Projects\W'#$C3#$B6'rk\main.pas');
var
  Left, Right: string;
begin
  for Left in Others do
    for Right in Others do
      AssertEquals('"' + Left + '" against "' + Right + '"',
        SameFileName(Left, Right), SameExpandedPath(Left, Right));
end;

procedure TPathsTests.AnExpandedPathComesBackAsItIs;
var
  Expanded: string;
begin
  Expanded := ExpandFileName('main.pas');
  AssertTrue('an expanded path is not expanded again',
    Pointer(ExpandedPath(Expanded)) = Pointer(Expanded));
end;

initialization
  RegisterTest(TPathsTests);

end.
