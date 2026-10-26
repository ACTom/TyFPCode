unit tyfpcode.ui.designerview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

const
  DesignerViewEmpty = 'Design - no form is open.';
  DesignerViewLoadingFormat = 'Design - loading %s ...';
  DesignerViewReadyFormat = 'Design - %s design %d frame %d match.';
  DesignerViewReadyDetailFormat =
    'Frame and Scene share design %d at generation %d.';
  DesignerViewDegradedFormat = 'Design - degraded: %s';
  DesignerViewOffersPair = 'Offers: Restart | Safe Mode.';
  DesignerViewOffersTriple = 'Offers: Restart | Previous Profile | Safe Mode.';
  DesignerViewKeptFormat = 'LFM revision %d kept.';
  DesignerViewUnresolvedFormat = 'Design - unresolved: %s';
  DesignerViewUnresolvedActionFormat = 'Action: %s';
  DesignerViewUnresolvedCodeNote =
    'Code plus the raw LFM stay available; mutation is disabled.';
  DesignerViewSafeActiveFormat = 'Active profile: %s';
  DesignerViewSafeMinimalFormat = 'Minimal profile: %s';
  DesignerViewSafeFailingFormat = 'Failing class %s package %s load %s.';
  DesignerViewSafeLogFormat = 'Log: %s';
  DesignerViewSafeOffers = 'Offers: Retry | Base Profile.';
  DesignerViewSafeCodeNote =
    'Code plus the raw LFM stay available; mutation is disabled.';

type
  ITyDesignerSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyDesignerView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyDesignerSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyDesignerSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyDesignerSurface); overload;
    destructor Destroy; override;
    procedure RenderEmpty;
    procedure RenderLoading(const AFormName: string);
    procedure RenderReady(const AFormName: string; ADesignRevision,
      AFrameGeneration: Int64);
    procedure RenderDegraded(const AReason: string; ALfmVersion: Int64;
      AHasPreviousProfile: Boolean);
    procedure RenderUnresolved(const AReason, AAction: string;
      ALfmVersion: Int64);
    procedure RenderSafeMode(const AActiveKey, AMinimalKey,
      AFailingClass, AFailingPackage, ALoadDetail, ALogPath: string;
      ALfmVersion: Int64);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

function DesignerSafeDiagnosticsText(const AActiveKey, AMinimalKey,
  AFailingClass, AFailingPackage, ALoadDetail, ALogPath: string;
  ALfmVersion: Int64): string;

implementation

type
  TTyMemoDesignerSurface = class(TInterfacedObject, ITyDesignerSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoDesignerSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoDesignerSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoDesignerSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoDesignerSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoDesignerSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyDesignerView.Create(AMemo: TTyMemo);
var
  Surface: ITyDesignerSurface;
begin
  inherited Create;
  Surface := TTyMemoDesignerSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyDesignerView.Create(const ASurface: ITyDesignerSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyDesignerView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyDesignerView.AttachSurface(const ASurface: ITyDesignerSurface);
begin
  FSurface := ASurface;
end;

function TTyDesignerView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyDesignerView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyDesignerView.RenderEmpty;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(DesignerViewEmpty);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyDesignerView.RenderLoading(const AFormName: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(DesignerViewLoadingFormat, [AFormName]));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyDesignerView.RenderReady(const AFormName: string;
  ADesignRevision, AFrameGeneration: Int64);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(DesignerViewReadyFormat,
      [AFormName, ADesignRevision, AFrameGeneration]));
    Emit(Format(DesignerViewReadyDetailFormat,
      [ADesignRevision, AFrameGeneration]));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyDesignerView.RenderDegraded(const AReason: string;
  ALfmVersion: Int64; AHasPreviousProfile: Boolean);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(DesignerViewDegradedFormat, [AReason]));
    if AHasPreviousProfile then
      Emit(DesignerViewOffersTriple)
    else
      Emit(DesignerViewOffersPair);
    Emit(Format(DesignerViewKeptFormat, [ALfmVersion]));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyDesignerView.RenderUnresolved(const AReason, AAction: string;
  ALfmVersion: Int64);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(Format(DesignerViewUnresolvedFormat, [AReason]));
    if AAction <> '' then
      Emit(Format(DesignerViewUnresolvedActionFormat, [AAction]));
    Emit(DesignerViewUnresolvedCodeNote);
    Emit(Format(DesignerViewKeptFormat, [ALfmVersion]));
  finally
    FSurface.EndUpdate;
  end;
end;

function DesignerSafeDiagnosticsText(const AActiveKey, AMinimalKey,
  AFailingClass, AFailingPackage, ALoadDetail, ALogPath: string;
  ALfmVersion: Int64): string;
begin
  Result := Format(DesignerViewSafeActiveFormat, [AActiveKey]) + #10 +
    Format(DesignerViewSafeMinimalFormat, [AMinimalKey]) + #10 +
    Format(DesignerViewSafeFailingFormat,
      [AFailingClass, AFailingPackage, ALoadDetail]) + #10 +
    Format(DesignerViewSafeLogFormat, [ALogPath]) + #10 +
    DesignerViewSafeOffers + #10 +
    DesignerViewSafeCodeNote + #10 +
    Format(DesignerViewKeptFormat, [ALfmVersion]);
end;

procedure TTyDesignerView.RenderSafeMode(const AActiveKey, AMinimalKey,
  AFailingClass, AFailingPackage, ALoadDetail, ALogPath: string;
  ALfmVersion: Int64);
var
  Cut: Integer;
  Line: string;
  Rest: string;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Rest := DesignerSafeDiagnosticsText(AActiveKey, AMinimalKey,
      AFailingClass, AFailingPackage, ALoadDetail, ALogPath,
      ALfmVersion);
    repeat
      Cut := Pos(#10, Rest);
      if Cut = 0 then
      begin
        Line := Rest;
        Rest := '';
      end
      else
      begin
        Line := Copy(Rest, 1, Cut - 1);
        Delete(Rest, 1, Cut);
      end;
      Emit(Line);
    until Rest = '';
  finally
    FSurface.EndUpdate;
  end;
end;

end.
