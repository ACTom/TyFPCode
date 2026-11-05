unit tyfpcode.multiview.adapter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.multiview.registry;

type
  ITyViewSurface = interface
    function GetText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetOnChange(AOnChange: TNotifyEvent);
  end;

  ETyMultiViewAdapterError = class(Exception);

  TTyFoldRanges = array of TTyTextRange;

  TTyMultiViewAdapter = class
  private
    FViews: TTyDocumentViews;
    FViewIds: array of Integer;
    FSurfaces: array of ITyViewSurface;
    FForwarders: array of TObject;
    FSideIds: array of Integer;
    FSideFolds: array of TTyFoldRanges;
    FRefreshing: Boolean;
    function FindSurface(const AViewId: Integer): Integer;
    function FindSide(const AViewId: Integer): Integer;
    procedure CheckView(const AViewId: Integer);
    procedure RefreshPeers(const ACommitterId: Integer);
    procedure SurfaceEdited(const AViewId: Integer);
  public
    constructor Create(AViews: TTyDocumentViews);
    destructor Destroy; override;
    function AttachSurface(const ASurface: ITyViewSurface): Integer;
    procedure DetachSurface(const AViewId: Integer);
    function SurfaceCount: Integer;
    procedure CheckFoldClientIndex(AIndex: Integer);
    procedure SetSideFold(const AViewId: Integer;
      const ARanges: TTyFoldRanges);
    function SideFold(const AViewId: Integer): TTyFoldRanges;
    property Views: TTyDocumentViews read FViews;
  end;

implementation

type
  TTySurfaceForwarder = class
  private
    FViewId: Integer;
    FOwner: TTyMultiViewAdapter;
  public
    procedure Changed(Sender: TObject);
  end;

procedure TTySurfaceForwarder.Changed(Sender: TObject);
begin
  if Assigned(FOwner) then
    FOwner.SurfaceEdited(FViewId);
end;

constructor TTyMultiViewAdapter.Create(AViews: TTyDocumentViews);
begin
  inherited Create;
  if not Assigned(AViews) then
    raise ETyMultiViewAdapterError.Create('Views must be assigned');
  FViews := AViews;
end;

destructor TTyMultiViewAdapter.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FForwarders) do
  begin
    if Assigned(FSurfaces[Index]) then
      FSurfaces[Index].SetOnChange(nil);
    FForwarders[Index].Free;
  end;
  SetLength(FViewIds, 0);
  SetLength(FSurfaces, 0);
  SetLength(FForwarders, 0);
  SetLength(FSideIds, 0);
  SetLength(FSideFolds, 0);
  FViews := nil;
  inherited Destroy;
end;

function TTyMultiViewAdapter.FindSurface(const AViewId: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FViewIds) do
    if FViewIds[Index] = AViewId then
      Exit(Index);
  Result := -1;
end;

function TTyMultiViewAdapter.FindSide(const AViewId: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FSideIds) do
    if FSideIds[Index] = AViewId then
      Exit(Index);
  Result := -1;
end;

procedure TTyMultiViewAdapter.CheckView(const AViewId: Integer);
begin
  if FindSurface(AViewId) < 0 then
    raise ETyMultiViewAdapterError.Create('Unknown view id: ' +
      IntToStr(AViewId));
end;

function TTyMultiViewAdapter.AttachSurface(
  const ASurface: ITyViewSurface): Integer;
var
  Index: Integer;
  Forwarder: TTySurfaceForwarder;
begin
  if not Assigned(ASurface) then
    raise ETyMultiViewAdapterError.Create('View surface must be assigned');
  Result := FViews.AttachView(TyDefaultViewState);
  Index := Length(FViewIds);
  SetLength(FViewIds, Index + 1);
  SetLength(FSurfaces, Index + 1);
  SetLength(FForwarders, Index + 1);
  FViewIds[Index] := Result;
  FSurfaces[Index] := ASurface;
  Forwarder := TTySurfaceForwarder.Create;
  Forwarder.FViewId := Result;
  Forwarder.FOwner := Self;
  FForwarders[Index] := Forwarder;
  FRefreshing := True;
  try
    ASurface.SetText(FViews.Document.Text);
  finally
    FRefreshing := False;
  end;
  ASurface.SetOnChange(@Forwarder.Changed);
end;

procedure TTyMultiViewAdapter.DetachSurface(const AViewId: Integer);
var
  Index, Moved, Side: Integer;
begin
  Index := FindSurface(AViewId);
  if Index < 0 then
    raise ETyMultiViewAdapterError.Create('Unknown view id: ' +
      IntToStr(AViewId));
  FSurfaces[Index].SetOnChange(nil);
  FForwarders[Index].Free;
  for Moved := Index to High(FViewIds) - 1 do
  begin
    FViewIds[Moved] := FViewIds[Moved + 1];
    FSurfaces[Moved] := FSurfaces[Moved + 1];
    FForwarders[Moved] := FForwarders[Moved + 1];
  end;
  SetLength(FViewIds, Length(FViewIds) - 1);
  SetLength(FSurfaces, Length(FSurfaces) - 1);
  SetLength(FForwarders, Length(FForwarders) - 1);
  Side := FindSide(AViewId);
  if Side >= 0 then
  begin
    for Moved := Side to High(FSideIds) - 1 do
    begin
      FSideIds[Moved] := FSideIds[Moved + 1];
      FSideFolds[Moved] := FSideFolds[Moved + 1];
    end;
    SetLength(FSideIds, Length(FSideIds) - 1);
    SetLength(FSideFolds, Length(FSideFolds) - 1);
  end;
  FViews.DetachView(AViewId);
end;

function TTyMultiViewAdapter.SurfaceCount: Integer;
begin
  Result := Length(FViewIds);
end;

procedure TTyMultiViewAdapter.SurfaceEdited(const AViewId: Integer);
var
  Fresh: UnicodeString;
begin
  if FRefreshing then
    Exit;
  CheckView(AViewId);
  Fresh := FSurfaces[FindSurface(AViewId)].GetText;
  FViews.CommitText(AViewId, Fresh);
  RefreshPeers(AViewId);
end;

procedure TTyMultiViewAdapter.RefreshPeers(const ACommitterId: Integer);
var
  Index: Integer;
begin
  FRefreshing := True;
  try
    for Index := 0 to High(FViewIds) do
      if FViewIds[Index] <> ACommitterId then
        FSurfaces[Index].SetText(FViews.Document.Text);
  finally
    FRefreshing := False;
  end;
end;

procedure TTyMultiViewAdapter.CheckFoldClientIndex(AIndex: Integer);
begin
  if AIndex > 1 then
    raise ETyMultiViewAdapterError.Create(
      'Unsupported upstream fold-client index: ' + IntToStr(AIndex));
end;

procedure TTyMultiViewAdapter.SetSideFold(const AViewId: Integer;
  const ARanges: TTyFoldRanges);
var
  Slot, Index: Integer;
begin
  Slot := FindSide(AViewId);
  if Slot < 0 then
  begin
    Slot := Length(FSideIds);
    SetLength(FSideIds, Slot + 1);
    SetLength(FSideFolds, Slot + 1);
    FSideIds[Slot] := AViewId;
  end;
  SetLength(FSideFolds[Slot], Length(ARanges));
  for Index := 0 to High(ARanges) do
    FSideFolds[Slot][Index] := ARanges[Index];
end;

function TTyMultiViewAdapter.SideFold(const AViewId: Integer): TTyFoldRanges;
var
  Slot, Index: Integer;
begin
  Result := nil;
  Slot := FindSide(AViewId);
  if Slot < 0 then
    Exit;
  SetLength(Result, Length(FSideFolds[Slot]));
  for Index := 0 to High(FSideFolds[Slot]) do
    Result[Index] := FSideFolds[Slot][Index];
end;

end.
