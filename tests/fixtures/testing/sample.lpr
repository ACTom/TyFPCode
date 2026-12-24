program sample;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, consoletestrunner, fpcunit, testregistry, sampletests;

var
  Runner: TTestRunner;

begin
  Runner := TTestRunner.Create(nil);
  Runner.Initialize;
  Runner.Title := 'sample';
  Runner.Run;
  Runner.Free;
end.
