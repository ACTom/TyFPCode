unit tyfpcode.ui.templateview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.create.manifest,
  tyfpcode.create.plan, tyfpcode.create.snippet;

const
  TemplateViewEmptyCatalog = 'Templates - no template is registered.';
  TemplateViewHeadingFormat = 'Templates - %d available.';
  TemplateViewNoPlan = 'No plan preview: select a template and build a plan.';
  TemplateViewNoSnippet = 'Snippet - no active session.';

type
  ITyTemplateSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyTemplateView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyTemplateSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyTemplateSurface);
    procedure Emit(const AText: string);
    procedure EmitCatalog(ACatalog: TTyTemplateCatalog);
    procedure EmitManifest(AManifest: TTyTemplateManifest);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyTemplateSurface); overload;
    destructor Destroy; override;
    procedure RenderCatalog(ACatalog: TTyTemplateCatalog);
    procedure RenderPlan(APlan: TTyGenerationPlan);
    procedure RenderSnippet(ASession: TTySnippetSession);
    procedure RenderEmpty;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoTemplateSurface = class(TInterfacedObject, ITyTemplateSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoTemplateSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Template memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoTemplateSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoTemplateSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoTemplateSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoTemplateSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyTemplateView.Create(AMemo: TTyMemo);
var
  Surface: ITyTemplateSurface;
begin
  inherited Create;
  Surface := TTyMemoTemplateSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyTemplateView.Create(const ASurface: ITyTemplateSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyTemplateView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyTemplateView.AttachSurface(const ASurface: ITyTemplateSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Template surface must be assigned');
  FSurface := ASurface;
end;

function TTyTemplateView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyTemplateView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyTemplateView.EmitManifest(AManifest: TTyTemplateManifest);
var
  State: string;
begin
  if AManifest.IsAvailable then
    State := 'available'
  else
    State := 'unavailable: ' + AManifest.UnavailableReason;
  Emit(AManifest.TemplateId + ' - ' + AManifest.DisplayName + ' (' +
    AManifest.Source + ' ' + AManifest.TemplateVersion + ') ' + State);
end;

procedure TTyTemplateView.EmitCatalog(ACatalog: TTyTemplateCatalog);
var
  Index: Integer;
begin
  if (ACatalog = nil) or (ACatalog.Count = 0) then
  begin
    Emit(TemplateViewEmptyCatalog);
    Exit;
  end;
  Emit(Format(TemplateViewHeadingFormat, [ACatalog.Count]));
  for Index := 0 to ACatalog.Count - 1 do
    EmitManifest(ACatalog.Manifests[Index]);
  for Index := 0 to ACatalog.ConflictCount - 1 do
    Emit('conflict: ' + ACatalog.Conflicts[Index]);
  if ACatalog.PinnedId <> '' then
    Emit('pinned: ' + ACatalog.PinnedId);
end;

procedure TTyTemplateView.RenderCatalog(ACatalog: TTyTemplateCatalog);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    EmitCatalog(ACatalog);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTemplateView.RenderPlan(APlan: TTyGenerationPlan);
var
  Index: Integer;
  Preview: TStringList;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if APlan = nil then
    begin
      Emit(TemplateViewNoPlan);
      Exit;
    end;
    Preview := APlan.Preview;
    try
      for Index := 0 to Preview.Count - 1 do
        Emit(Preview[Index]);
    finally
      Preview.Free;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTemplateView.RenderSnippet(ASession: TTySnippetSession);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if (ASession = nil) or not ASession.IsActive then
    begin
      Emit(TemplateViewNoSnippet);
      Exit;
    end;
    Emit('Snippet - placeholder ' + IntToStr(ASession.ActiveNumber) +
      ' of ' + IntToStr(ASession.PlaceholderCount) + ' at offset ' +
      IntToStr(ASession.CaretOffset) + '.');
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTemplateView.RenderEmpty;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit(TemplateViewEmptyCatalog);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
