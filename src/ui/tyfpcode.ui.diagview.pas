unit tyfpcode.ui.diagview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

type
  ITyDiagSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyDiagView = class
  private
    FAnalysisLog: array of string;
    FCollectorLog: array of string;
    FJustMyCode: Boolean;
    FProgramLog: array of string;
    FRange: string;
    FRowCount: Integer;
    FRows: array of string;
    FSelection: string;
    FSurface: ITyDiagSurface;
    function GetRow(AIndex: Integer): string;
    function JustMyCodeText: string;
    function LossText(ADroppedEvents: Int64; const AReason: string): string;
    function RangeText: string;
    function SelectionText: string;
    procedure AttachSurface(const ASurface: ITyDiagSurface);
    procedure Emit(const AText: string);
    procedure EmitFrame;
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyDiagSurface); overload;
    destructor Destroy; override;
    procedure SetSelection(const ASelection: string);
    procedure SetTimeRange(const ARange: string);
    procedure SetJustMyCode(AEnabled: Boolean);
    procedure AppendProgramOutput(const AText: string);
    procedure AppendCollectorLog(const AText: string);
    procedure AppendAnalysisLog(const AText: string);
    procedure RenderSummary(const AFunctions, AHotPath: string;
      ADroppedEvents: Int64; const ALossReason: string);
    procedure RenderLeak(const AStack, ASourceSpan: string; ABytes: Int64;
      ADroppedEvents: Int64; const ALossReason: string);
    function ProgramOutputText(AIndex: Integer): string;
    function CollectorLogText(AIndex: Integer): string;
    function AnalysisLogText(AIndex: Integer): string;
    function ProgramOutputCount: Integer;
    function CollectorLogCount: Integer;
    function AnalysisLogCount: Integer;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoDiagSurface = class(TInterfacedObject, ITyDiagSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoDiagSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoDiagSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoDiagSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoDiagSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoDiagSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyDiagView.Create(AMemo: TTyMemo);
var
  Surface: ITyDiagSurface;
begin
  inherited Create;
  Surface := TTyMemoDiagSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyDiagView.Create(const ASurface: ITyDiagSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyDiagView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyDiagView.AttachSurface(const ASurface: ITyDiagSurface);
begin
  FSurface := ASurface;
end;

function TTyDiagView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyDiagView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

function TTyDiagView.SelectionText: string;
begin
  if FSelection = '' then
    Result := 'all'
  else
    Result := FSelection;
end;

function TTyDiagView.RangeText: string;
begin
  if FRange = '' then
    Result := 'full range'
  else
    Result := FRange;
end;

function TTyDiagView.JustMyCodeText: string;
begin
  if FJustMyCode then
    Result := 'on'
  else
    Result := 'off';
end;

function TTyDiagView.LossText(ADroppedEvents: Int64;
  const AReason: string): string;
begin
  if (ADroppedEvents = 0) and (Trim(AReason) = '') then
    Result := 'none'
  else if Trim(AReason) = '' then
    Result := IntToStr(ADroppedEvents) + ' events dropped'
  else
    Result := IntToStr(ADroppedEvents) + ' events dropped: ' + AReason;
end;

procedure TTyDiagView.EmitFrame;
begin
  Emit('Selection: ' + SelectionText);
  Emit('Range: ' + RangeText);
  Emit('Just My Code: ' + JustMyCodeText);
  Emit('Overhead: sampling perturbation disclosed');
  Emit('Truncation: paged view keeps raw files intact');
  Emit('Confidence: samples warn instead of proving');
end;

procedure TTyDiagView.SetSelection(const ASelection: string);
begin
  FSelection := ASelection;
end;

procedure TTyDiagView.SetTimeRange(const ARange: string);
begin
  FRange := ARange;
end;

procedure TTyDiagView.SetJustMyCode(AEnabled: Boolean);
begin
  FJustMyCode := AEnabled;
end;

procedure TTyDiagView.AppendProgramOutput(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FProgramLog);
  SetLength(FProgramLog, Slot + 1);
  FProgramLog[Slot] := AText;
end;

procedure TTyDiagView.AppendCollectorLog(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FCollectorLog);
  SetLength(FCollectorLog, Slot + 1);
  FCollectorLog[Slot] := AText;
end;

procedure TTyDiagView.AppendAnalysisLog(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FAnalysisLog);
  SetLength(FAnalysisLog, Slot + 1);
  FAnalysisLog[Slot] := AText;
end;

procedure TTyDiagView.RenderSummary(const AFunctions, AHotPath: string;
  ADroppedEvents: Int64; const ALossReason: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Diagnostics - summary');
    Emit('Functions: ' + AFunctions);
    Emit('Hot path: ' + AHotPath);
    EmitFrame;
    Emit('Loss: ' + LossText(ADroppedEvents, ALossReason));
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyDiagView.RenderLeak(const AStack, ASourceSpan: string;
  ABytes: Int64; ADroppedEvents: Int64; const ALossReason: string);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Diagnostics - leak ' + AStack);
    Emit('Source: ' + ASourceSpan);
    Emit('Bytes: ' + IntToStr(ABytes));
    EmitFrame;
    Emit('Loss: ' + LossText(ADroppedEvents, ALossReason));
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyDiagView.ProgramOutputText(AIndex: Integer): string;
begin
  Result := FProgramLog[AIndex];
end;

function TTyDiagView.CollectorLogText(AIndex: Integer): string;
begin
  Result := FCollectorLog[AIndex];
end;

function TTyDiagView.AnalysisLogText(AIndex: Integer): string;
begin
  Result := FAnalysisLog[AIndex];
end;

function TTyDiagView.ProgramOutputCount: Integer;
begin
  Result := Length(FProgramLog);
end;

function TTyDiagView.CollectorLogCount: Integer;
begin
  Result := Length(FCollectorLog);
end;

function TTyDiagView.AnalysisLogCount: Integer;
begin
  Result := Length(FAnalysisLog);
end;

end.
