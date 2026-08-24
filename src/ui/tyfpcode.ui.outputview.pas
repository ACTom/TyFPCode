unit tyfpcode.ui.outputview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.build.diagnostics;

const
  OutputViewDefaultRowLimit = 2000;
  OutputViewMinimumRowLimit = 2;
  OutputViewTruncationMarker =
    '[TyFPCode discarded the oldest output rows to stay within the view limit]';

type
  ITyOutputSurface = interface
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
  end;

  TTyOutputOrigin = (tooStandardOutput, tooStandardError);

  TTyOutputSplitState = record
    PendingText: string;
    SkipLineFeed: Boolean;
  end;

  TTyOutputRow = record
    Text: string;
    HasDiagnostic: Boolean;
    Diagnostic: TCompilerDiagnostic;
  end;

  TTyOutputView = class
  private
    FDiagnosticsEnabled: Boolean;
    FRowCount: Integer;
    FRowLimit: Integer;
    FRows: array of TTyOutputRow;
    FSplit: array[TTyOutputOrigin] of TTyOutputSplitState;
    FSurface: ITyOutputSurface;
    FTruncated: Boolean;
    procedure AttachSurface(const ASurface: ITyOutputSurface);
    procedure DropRows(AIndex, ACount: Integer);
    procedure EmitRow(const AText: string);
    procedure EnforceRowLimit;
    procedure FlushPendingRow(AOrigin: TTyOutputOrigin);
    procedure SetRowLimit(AValue: Integer);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyOutputSurface); overload;
    destructor Destroy; override;
    procedure AppendLine(const AText: string);
    procedure AppendText(const AText: UTF8String;
      AOrigin: TTyOutputOrigin);
    procedure Clear;
    procedure Flush;
    function TryDiagnosticAt(AIndex: Integer;
      out ADiagnostic: TCompilerDiagnostic): Boolean;
    property DiagnosticsEnabled: Boolean read FDiagnosticsEnabled
      write FDiagnosticsEnabled;
    property RowCount: Integer read FRowCount;
    property RowLimit: Integer read FRowLimit write SetRowLimit;
    property Truncated: Boolean read FTruncated;
  end;

implementation

const
  OutputViewGrowthFloor = 64;

type
  TTyMemoAccess = class(TTyMemo);

  TTyMemoOutputSurface = class(TInterfacedObject, ITyOutputSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
  end;

constructor TTyMemoOutputSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Output memo must be assigned');
  FMemo := AMemo;
end;

function TTyMemoOutputSurface.IsScrolledToEnd: Boolean;
begin
  Result := TTyMemoAccess(FMemo).TopRow >= TTyMemoAccess(FMemo).MaxTopLine;
end;

procedure TTyMemoOutputSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoOutputSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoOutputSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoOutputSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

procedure TTyMemoOutputSurface.RemoveRows(AIndex, ACount: Integer);
var
  I: Integer;
begin
  for I := 1 to ACount do
    FMemo.Lines.Delete(AIndex);
end;

procedure TTyMemoOutputSurface.ReplaceRow(AIndex: Integer; const AText: string);
begin
  FMemo.Lines[AIndex] := AText;
end;

procedure TTyMemoOutputSurface.ScrollToEnd;
begin
  TTyMemoAccess(FMemo).SetTopLine(TTyMemoAccess(FMemo).MaxTopLine);
end;

function RawText(const AValue: UTF8String): string;
begin
  Result := '';
  SetLength(Result, Length(AValue));
  if Length(AValue) > 0 then
    Move(AValue[1], Result[1], Length(AValue));
end;

procedure ClearOutputRow(var ARow: TTyOutputRow);
begin
  ARow.Text := '';
  ARow.HasDiagnostic := False;
  ARow.Diagnostic.FileName := '';
  ARow.Diagnostic.Line := 0;
  ARow.Diagnostic.Column := 0;
  ARow.Diagnostic.Severity := cdsHint;
  ARow.Diagnostic.MessageText := '';
  ARow.Diagnostic.RawLine := '';
end;

constructor TTyOutputView.Create(AMemo: TTyMemo);
var
  Surface: ITyOutputSurface;
begin
  inherited Create;
  Surface := TTyMemoOutputSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyOutputView.Create(const ASurface: ITyOutputSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyOutputView.Destroy;
begin
  SetLength(FRows, 0);
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyOutputView.AttachSurface(const ASurface: ITyOutputSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Output surface must be assigned');
  FSurface := ASurface;
  FRowLimit := OutputViewDefaultRowLimit;
  Clear;
end;

procedure TTyOutputView.SetRowLimit(AValue: Integer);
begin
  if AValue < OutputViewMinimumRowLimit then
    FRowLimit := OutputViewMinimumRowLimit
  else
    FRowLimit := AValue;
  EnforceRowLimit;
end;

procedure TTyOutputView.Clear;
var
  Origin: TTyOutputOrigin;
begin
  SetLength(FRows, 0);
  FRowCount := 0;
  for Origin := Low(TTyOutputOrigin) to High(TTyOutputOrigin) do
  begin
    FSplit[Origin].PendingText := '';
    FSplit[Origin].SkipLineFeed := False;
  end;
  FTruncated := False;
  FSurface.Clear;
end;

procedure TTyOutputView.DropRows(AIndex, ACount: Integer);
var
  I: Integer;
begin
  if ACount <= 0 then
    Exit;
  for I := AIndex to FRowCount - ACount - 1 do
    FRows[I] := FRows[I + ACount];
  for I := FRowCount - ACount to FRowCount - 1 do
    ClearOutputRow(FRows[I]);
  Dec(FRowCount, ACount);
  FSurface.RemoveRows(AIndex, ACount);
end;

procedure TTyOutputView.EnforceRowLimit;
var
  Target: Integer;
begin
  if FRowCount <= FRowLimit then
    Exit;
  Target := FRowLimit - (FRowLimit div 4);
  if Target < OutputViewMinimumRowLimit then
    Target := OutputViewMinimumRowLimit;
  if not FTruncated then
  begin
    FTruncated := True;
    ClearOutputRow(FRows[0]);
    FRows[0].Text := OutputViewTruncationMarker;
    FSurface.ReplaceRow(0, OutputViewTruncationMarker);
  end;
  DropRows(1, FRowCount - Target);
end;

procedure TTyOutputView.EmitRow(const AText: string);
var
  Capacity: Integer;
begin
  Capacity := Length(FRows);
  if FRowCount >= Capacity then
  begin
    if Capacity < OutputViewGrowthFloor then
      Capacity := OutputViewGrowthFloor
    else
      Capacity := Capacity * 2;
    SetLength(FRows, Capacity);
  end;
  ClearOutputRow(FRows[FRowCount]);
  FRows[FRowCount].Text := AText;
  if FDiagnosticsEnabled then
    FRows[FRowCount].HasDiagnostic :=
      TCompilerDiagnosticParser.TryParse(AText, FRows[FRowCount].Diagnostic);
  Inc(FRowCount);
  FSurface.AppendRow(AText);
  EnforceRowLimit;
end;

procedure TTyOutputView.FlushPendingRow(AOrigin: TTyOutputOrigin);
var
  Pending: string;
begin
  Pending := FSplit[AOrigin].PendingText;
  FSplit[AOrigin].PendingText := '';
  EmitRow(Pending);
end;

procedure TTyOutputView.AppendLine(const AText: string);
var
  Following: Boolean;
begin
  Following := FSurface.IsScrolledToEnd;
  FSurface.BeginUpdate;
  try
    Flush;
    EmitRow(AText);
  finally
    FSurface.EndUpdate;
  end;
  if Following then
    FSurface.ScrollToEnd;
end;

procedure TTyOutputView.AppendText(const AText: UTF8String;
  AOrigin: TTyOutputOrigin);
var
  BreakAt, Cursor, Last: Integer;
  Following: Boolean;
  Source: string;
begin
  if AText = '' then
    Exit;
  Following := FSurface.IsScrolledToEnd;
  Source := RawText(AText);
  Last := Length(Source);
  Cursor := 1;
  FSurface.BeginUpdate;
  try
    while Cursor <= Last do
    begin
      if FSplit[AOrigin].SkipLineFeed then
      begin
        FSplit[AOrigin].SkipLineFeed := False;
        if Source[Cursor] = #10 then
        begin
          Inc(Cursor);
          Continue;
        end;
      end;
      BreakAt := Cursor;
      while (BreakAt <= Last) and (Source[BreakAt] <> #10) and
        (Source[BreakAt] <> #13) do
        Inc(BreakAt);
      FSplit[AOrigin].PendingText := FSplit[AOrigin].PendingText +
        Copy(Source, Cursor, BreakAt - Cursor);
      if BreakAt > Last then
        Break;
      FSplit[AOrigin].SkipLineFeed := Source[BreakAt] = #13;
      FlushPendingRow(AOrigin);
      Cursor := BreakAt + 1;
    end;
  finally
    FSurface.EndUpdate;
  end;
  if Following then
    FSurface.ScrollToEnd;
end;

procedure TTyOutputView.Flush;
var
  Origin: TTyOutputOrigin;
begin
  for Origin := Low(TTyOutputOrigin) to High(TTyOutputOrigin) do
  begin
    FSplit[Origin].SkipLineFeed := False;
    if FSplit[Origin].PendingText <> '' then
      FlushPendingRow(Origin);
  end;
end;

function TTyOutputView.TryDiagnosticAt(AIndex: Integer;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
begin
  if (AIndex < 0) or (AIndex >= FRowCount) or
    not FRows[AIndex].HasDiagnostic then
  begin
    ADiagnostic.FileName := '';
    ADiagnostic.Line := 0;
    ADiagnostic.Column := 0;
    ADiagnostic.Severity := cdsHint;
    ADiagnostic.MessageText := '';
    ADiagnostic.RawLine := '';
    Exit(False);
  end;
  ADiagnostic := FRows[AIndex].Diagnostic;
  Result := True;
end;

end.
