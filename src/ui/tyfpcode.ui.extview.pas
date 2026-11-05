unit tyfpcode.ui.extview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

type
  ITyExtSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyExtView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyExtSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyExtSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyExtSurface); overload;
    destructor Destroy; override;
    procedure RenderList(const AExtensionId, APhase: string);
    procedure RenderRemote(const AViewText, ACommandText: string;
      AExpectedGen, AActualGen: Int64);
    procedure RenderProviderAnswer(const AEndpoint, AAnswer: string);
    procedure RenderUnavailable(const AReason: string);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoExtSurface = class(TInterfacedObject, ITyExtSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoExtSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoExtSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoExtSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoExtSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoExtSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyExtView.Create(AMemo: TTyMemo);
var
  Surface: ITyExtSurface;
begin
  inherited Create;
  Surface := TTyMemoExtSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyExtView.Create(const ASurface: ITyExtSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyExtView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyExtView.AttachSurface(const ASurface: ITyExtSurface);
begin
  FSurface := ASurface;
end;

function TTyExtView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyExtView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyExtView.RenderList(const AExtensionId, APhase: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Extensions - ' + AExtensionId);
    Emit('Phase: ' + APhase);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtView.RenderRemote(const AViewText, ACommandText: string;
  AExpectedGen, AActualGen: Int64);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Extension view - ' + AViewText);
    Emit('Command: ' + ACommandText);
    Emit('Generation: expected ' + IntToStr(AExpectedGen) + ' actual ' +
      IntToStr(AActualGen));
    if AExpectedGen <> AActualGen then
      Emit('Unavailable: generation moved and the view was replaced.');
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtView.RenderProviderAnswer(const AEndpoint,
  AAnswer: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Provider - ' + AEndpoint);
    Emit('Answer: ' + AAnswer);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyExtView.RenderUnavailable(const AReason: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Unavailable: ' + AReason);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
