unit tyfpcode.ops.assets;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsAssetKind = (oakCore, oakToolchain, oakExtension,
    oakDesignerProfile, oakProjectPackage);

  TTyOpsAssets = class
  private
    FActive: array[TTyOpsAssetKind] of Int64;
    FHasActive: array[TTyOpsAssetKind] of Boolean;
    FHasStaged: array[TTyOpsAssetKind] of Boolean;
    FStaged: array[TTyOpsAssetKind] of Int64;
    FStagedSignature: array[TTyOpsAssetKind] of Boolean;
  public
    procedure StartInstalled(AKind: TTyOpsAssetKind;
      AGeneration: Int64);
    procedure StageUpdate(AKind: TTyOpsAssetKind;
      AGeneration: Int64; ASignatureValid: Boolean);
    function TryActivateStaged(AKind: TTyOpsAssetKind;
      AHealthy: Boolean; out AReason: string): Boolean;
    function IsRoutingTo(AKind: TTyOpsAssetKind;
      AGeneration: Int64): Boolean;
    function ActiveGeneration(AKind: TTyOpsAssetKind): Int64;
  end;

implementation

procedure TTyOpsAssets.StartInstalled(AKind: TTyOpsAssetKind;
  AGeneration: Int64);
begin
  FActive[AKind] := AGeneration;
  FHasActive[AKind] := True;
  FHasStaged[AKind] := False;
end;

procedure TTyOpsAssets.StageUpdate(AKind: TTyOpsAssetKind;
  AGeneration: Int64; ASignatureValid: Boolean);
begin
  FStaged[AKind] := AGeneration;
  FStagedSignature[AKind] := ASignatureValid;
  FHasStaged[AKind] := True;
end;

function TTyOpsAssets.TryActivateStaged(AKind: TTyOpsAssetKind;
  AHealthy: Boolean; out AReason: string): Boolean;
begin
  if not FHasStaged[AKind] then
  begin
    AReason := 'generation mismatch: no staged generation refuses activation.';
    Exit(False);
  end;
  if not FStagedSignature[AKind] then
  begin
    AReason := 'generation ' + IntToStr(FStaged[AKind]) +
      ' carries no valid signature and refuses activation.';
    Exit(False);
  end;
  if not AHealthy then
  begin
    AReason := 'generation ' + IntToStr(FStaged[AKind]) +
      ' failed its health check and routing stays on ' +
      IntToStr(FActive[AKind]) + '.';
    Exit(False);
  end;
  FActive[AKind] := FStaged[AKind];
  FHasActive[AKind] := True;
  FHasStaged[AKind] := False;
  AReason := '';
  Result := True;
end;

function TTyOpsAssets.IsRoutingTo(AKind: TTyOpsAssetKind;
  AGeneration: Int64): Boolean;
begin
  Result := FHasActive[AKind] and (FActive[AKind] = AGeneration);
end;

function TTyOpsAssets.ActiveGeneration(AKind: TTyOpsAssetKind): Int64;
begin
  Result := FActive[AKind];
end;

end.
