unit tyfpcode.ops.bootstrap;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsBootstrap = class
  public
    function TryReachEditable(AExitMarkerOk, ACatalogOk,
      AMigrationNeeded, AMigrationOk, ABrokerOk: Boolean;
      out AReport: string): Boolean;
    function QuarantineMalformed(const AFragment: string;
      out AReport: string): Boolean;
  end;

implementation

function TTyOpsBootstrap.TryReachEditable(AExitMarkerOk, ACatalogOk,
  AMigrationNeeded, AMigrationOk, ABrokerOk: Boolean;
  out AReport: string): Boolean;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.Add('stage bootstrap-intent ok: version channel platform data-root profile locale intent resolved.');
    if AExitMarkerOk then
      Lines.Add('stage previous-exit ok: normal path selected.')
    else
      Lines.Add('stage previous-exit recovered: recovery path selected, editing still opens.');
    if ACatalogOk then
      Lines.Add('stage state-catalog ok: minimum catalog validated.')
    else
      Lines.Add('stage state-catalog recovered: catalog rebuilt, editing still opens.');
    if AMigrationNeeded and not AMigrationOk then
    begin
      Lines.Add('stage migration refused: incompatible state was not consumed.');
      AReport := Lines.Text;
      Exit(False);
    end;
    if AMigrationNeeded then
      Lines.Add('stage migration ok: transactional migration ran before consume.');
    if ABrokerOk then
      Lines.Add('stage broker-routing ok: workspace routed.')
    else
      Lines.Add('stage broker-routing isolated: broker down, workspace starts isolated.');
    Lines.Add('stage shell ok: minimal shell displayed.');
    Lines.Add('stage editable ok: documents restored editable, workers start by demand.');
    AReport := Lines.Text;
    Result := True;
  finally
    Lines.Free;
  end;
end;

function TTyOpsBootstrap.QuarantineMalformed(const AFragment: string;
  out AReport: string): Boolean;
begin
  AReport := 'malformed settings fragment quarantined and explained: "' +
    AFragment + '"; the product still opens.';
  Result := True;
end;

end.
