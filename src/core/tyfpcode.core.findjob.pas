unit tyfpcode.core.findjob;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.backgroundjob, tyfpcode.core.find;

type
  TTyFindJob = class(TTyJob)
  public
    Matches: TTyFindMatches;
    Needle: UnicodeString;
    Options: TTyFindOptions;
    Problem: string;
    Stopped: Boolean;
    Text: UnicodeString;
    procedure Run; override;
  end;

implementation

procedure TTyFindJob.Run;
var
  Finder: TTyFinder;
begin
  Finder := TTyFinder.Create;
  try
    Finder.Text := Text;
    Matches := Finder.FindAll(Needle, Options);
    Problem := Finder.Problem;
    Stopped := Finder.Stopped;
  finally
    Finder.Free;
  end;
end;

end.
