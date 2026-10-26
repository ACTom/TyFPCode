unit tyfpcode.ui.helpview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.doc.help,
  tyfpcode.doc.sources;

const
  HelpViewNoSession = 'Help - no help session is open.';
  HelpViewHeadingPrefix = 'Help - ';

type
  ITyHelpSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyHelpView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyHelpSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyHelpSurface);
    procedure Emit(const AText: string);
    procedure EmitSource(const ASource: TTyDocSource);
    procedure EmitFallbacks(ASession: TTyHelpSession);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyHelpSurface); overload;
    destructor Destroy; override;
    procedure RenderSession(ASession: TTyHelpSession);
    procedure RenderDiagnostic(const AHelp: TTyDiagnosticHelp);
    procedure RenderEmpty;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoHelpSurface = class(TInterfacedObject, ITyHelpSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoHelpSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Help memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoHelpSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoHelpSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoHelpSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoHelpSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyHelpView.Create(AMemo: TTyMemo);
var
  Surface: ITyHelpSurface;
begin
  inherited Create;
  Surface := TTyMemoHelpSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyHelpView.Create(const ASurface: ITyHelpSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyHelpView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyHelpView.AttachSurface(const ASurface: ITyHelpSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Help surface must be assigned');
  FSurface := ASurface;
end;

function TTyHelpView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyHelpView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyHelpView.EmitSource(const ASource: TTyDocSource);
begin
  Emit('source: ' + ASource.SourceId + ' (' + TierName(ASource.Tier) +
    ', ' + FormatName(ASource.Format) + ', ' +
    AvailabilityName(ASource.Availability) + ') version ' +
    ASource.Version);
  if ASource.Availability <> daAvailable then
    Emit('fallback reason: ' + ASource.UnavailableReason);
end;

procedure TTyHelpView.EmitFallbacks(ASession: TTyHelpSession);
var
  Fallback: TTyHelpFallback;
begin
  for Fallback := Low(TTyHelpFallback) to High(TTyHelpFallback) do
    if Fallback in ASession.Fallbacks then
      Emit('fallback: ' + HelpFallbackName(Fallback));
  if ASession.FallbackReason <> '' then
    Emit('fallback reason: ' + ASession.FallbackReason);
end;

procedure TTyHelpView.RenderSession(ASession: TTyHelpSession);
var
  Document: TTyHelpDocument;
  Index: Integer;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if ASession = nil then
    begin
      Emit(HelpViewNoSession);
      Exit;
    end;
    if ASession.HasChoice then
    begin
      Emit(HelpViewHeadingPrefix + 'needs a qualified choice: ' +
        ASession.ChoiceText);
      for Index := 0 to High(ASession.ChoiceSources) do
        EmitSource(ASession.ChoiceSources[Index]);
      Exit;
    end;
    if not ASession.HasActive then
    begin
      Emit(HelpViewNoSession);
      EmitFallbacks(ASession);
      Exit;
    end;
    Document := ASession.Active;
    Emit(HelpViewHeadingPrefix + Document.Title);
    EmitSource(Document.Source);
    if Document.TargetApplicability <> '' then
      Emit('applies to: ' + Document.TargetApplicability);
    if Document.MismatchWarning <> '' then
      Emit('version mismatch: ' + Document.MismatchWarning);
    if Document.FallbackReason <> '' then
      Emit('fallback reason: ' + Document.FallbackReason);
    Emit(Document.RenderedContent);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyHelpView.RenderDiagnostic(const AHelp: TTyDiagnosticHelp);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not AHelp.HasHelp then
    begin
      Emit('Help - no diagnostic help for: ' + AHelp.OriginalText);
      Exit;
    end;
    Emit(HelpViewHeadingPrefix + AHelp.BasisDetail + ' (' +
      AHelp.ToolchainVersion + ')');
    Emit(AHelp.Explanation);
    Emit('original: ' + AHelp.OriginalText);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyHelpView.RenderEmpty;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(HelpViewNoSession);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
