unit tyfpcode.ui.debugview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

type
  ITyDebugSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyDebugView = class
  private
    FAdapterLog: array of string;
    FConsole: array of string;
    FRows: array of string;
    FRowCount: Integer;
    FSessionId: string;
    FStopEpoch: Int64;
    FSurface: ITyDebugSurface;
    FTerminal: array of string;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyDebugSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyDebugSurface); overload;
    destructor Destroy; override;
    function RenderStopped(const ASessionId, ALocation, AStack,
      ALocals: string; AEpoch: Int64; const AWatches,
      ASecondary: string): Boolean;
    function TryAcceptResult(const ASessionId: string; AEpoch: Int64;
      out AReason: string): Boolean;
    function TryEvaluate(const AExpression: string;
      out AReason: string): Boolean;
    procedure AppendConsole(const AText: string);
    procedure AppendTerminal(const AText: string);
    procedure AppendAdapterLog(const AText: string);
    function ConsoleText(AIndex: Integer): string;
    function TerminalText(AIndex: Integer): string;
    function AdapterLogText(AIndex: Integer): string;
    function ConsoleCount: Integer;
    function TerminalCount: Integer;
    function AdapterLogCount: Integer;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
    property SessionId: string read FSessionId;
    property StopEpoch: Int64 read FStopEpoch;
  end;

implementation

type
  TTyMemoDebugSurface = class(TInterfacedObject, ITyDebugSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoDebugSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoDebugSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoDebugSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoDebugSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoDebugSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyDebugView.Create(AMemo: TTyMemo);
var
  Surface: ITyDebugSurface;
begin
  inherited Create;
  Surface := TTyMemoDebugSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyDebugView.Create(const ASurface: ITyDebugSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyDebugView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyDebugView.AttachSurface(const ASurface: ITyDebugSurface);
begin
  FSurface := ASurface;
end;

function TTyDebugView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyDebugView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

function TTyDebugView.RenderStopped(const ASessionId, ALocation, AStack,
  ALocals: string; AEpoch: Int64; const AWatches,
  ASecondary: string): Boolean;
var
  Reason: string;
begin
  if (FSessionId <> '') and not TryAcceptResult(ASessionId, AEpoch,
    Reason) then
    Exit(False);
  FSessionId := ASessionId;
  FStopEpoch := AEpoch;
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Emit('Debug - stopped at ' + ALocation);
    Emit('Stack: ' + AStack);
    Emit('Locals: ' + ALocals);
    if AWatches <> '' then
      Emit('Watches: ' + AWatches);
    if ASecondary <> '' then
      Emit('More: ' + ASecondary);
  finally
    FSurface.EndUpdate;
  end;
  Result := True;
end;

function TTyDebugView.TryAcceptResult(const ASessionId: string;
  AEpoch: Int64; out AReason: string): Boolean;
begin
  if FSessionId = '' then
  begin
    AReason := '';
    Exit(True);
  end;
  if ASessionId <> FSessionId then
  begin
    AReason := 'stale SessionId "' + ASessionId +
      '" does not match "' + FSessionId + '" and was refused.';
    Exit(False);
  end;
  if AEpoch <> FStopEpoch then
  begin
    AReason := 'stale StopEpoch ' + IntToStr(AEpoch) +
      ' does not match ' + IntToStr(FStopEpoch) + ' and was refused.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

function TTyDebugView.TryEvaluate(const AExpression: string;
  out AReason: string): Boolean;
begin
  if Pos('(', AExpression) > 0 then
  begin
    AReason :=
      'evaluation with a call is refused because hover never calls.';
    Exit(False);
  end;
  AReason := '';
  Result := True;
end;

procedure TTyDebugView.AppendConsole(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FConsole);
  SetLength(FConsole, Slot + 1);
  FConsole[Slot] := AText;
end;

procedure TTyDebugView.AppendTerminal(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FTerminal);
  SetLength(FTerminal, Slot + 1);
  FTerminal[Slot] := AText;
end;

procedure TTyDebugView.AppendAdapterLog(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FAdapterLog);
  SetLength(FAdapterLog, Slot + 1);
  FAdapterLog[Slot] := AText;
end;

function TTyDebugView.ConsoleText(AIndex: Integer): string;
begin
  Result := FConsole[AIndex];
end;

function TTyDebugView.TerminalText(AIndex: Integer): string;
begin
  Result := FTerminal[AIndex];
end;

function TTyDebugView.AdapterLogText(AIndex: Integer): string;
begin
  Result := FAdapterLog[AIndex];
end;

function TTyDebugView.ConsoleCount: Integer;
begin
  Result := Length(FConsole);
end;

function TTyDebugView.TerminalCount: Integer;
begin
  Result := Length(FTerminal);
end;

function TTyDebugView.AdapterLogCount: Integer;
begin
  Result := Length(FAdapterLog);
end;

end.
