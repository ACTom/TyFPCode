unit tyfpcode.ui.testview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

type
  ITyTestSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyTestExplorerEntry = record
    SuiteName: string;
    TestName: string;
    State: string;
    Stale: Boolean;
  end;

  TTyTestView = class
  private
    FEntries: array of TTyTestExplorerEntry;
    FFilter: string;
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyTestSurface;
    FTestLog: array of string;
    FTestOutput: array of string;
    function EntryText(const AEntry: TTyTestExplorerEntry): string;
    function GetRow(AIndex: Integer): string;
    function PassesFilter(const AEntry: TTyTestExplorerEntry): Boolean;
    procedure AttachSurface(const ASurface: ITyTestSurface);
    procedure Emit(const AText: string);
    procedure Repaint;
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyTestSurface); overload;
    destructor Destroy; override;
    procedure NoteResult(const ASuite, AResult: string);
    procedure ApplyFilter(const AFilter: string);
    procedure NoteSourceChanged(const ASuite, ATest: string);
    procedure AppendTestOutput(const AText: string);
    procedure AppendAdapterLog(const AText: string);
    function TestOutputText(AIndex: Integer): string;
    function AdapterLogText(AIndex: Integer): string;
    function TestOutputCount: Integer;
    function AdapterLogCount: Integer;
    function EntryCount: Integer;
    function EntryAt(AIndex: Integer): TTyTestExplorerEntry;
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoTestSurface = class(TInterfacedObject, ITyTestSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoTestSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoTestSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoTestSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoTestSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoTestSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyTestView.Create(AMemo: TTyMemo);
var
  Surface: ITyTestSurface;
begin
  inherited Create;
  Surface := TTyMemoTestSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyTestView.Create(const ASurface: ITyTestSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyTestView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyTestView.AttachSurface(const ASurface: ITyTestSurface);
begin
  FSurface := ASurface;
end;

function TTyTestView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyTestView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

function TTyTestView.EntryText(const AEntry: TTyTestExplorerEntry): string;
begin
  if AEntry.Stale then
    Result := AEntry.TestName + ' stale'
  else
    Result := AEntry.TestName;
end;

function TTyTestView.PassesFilter(const AEntry: TTyTestExplorerEntry): Boolean;
begin
  if FFilter = '' then
    Exit(True);
  Result := Pos(FFilter, AEntry.State) > 0;
end;

procedure TTyTestView.Repaint;
var
  Index: Integer;
  LastSuite: string;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    LastSuite := '';
    for Index := 0 to High(FEntries) do
    begin
      if not PassesFilter(FEntries[Index]) then
        Continue;
      if FEntries[Index].SuiteName <> LastSuite then
      begin
        LastSuite := FEntries[Index].SuiteName;
        Emit('Tests - ' + LastSuite);
      end;
      Emit(EntryText(FEntries[Index]));
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTyTestView.NoteResult(const ASuite, AResult: string);
var
  Slot: Integer;
begin
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].SuiteName := ASuite;
  FEntries[Slot].TestName := AResult;
  if Pos('=', AResult) > 0 then
    FEntries[Slot].State :=
      Copy(AResult, Pos('=', AResult) + 1, Length(AResult))
  else
    FEntries[Slot].State := AResult;
  FEntries[Slot].Stale := False;
  Repaint;
end;

procedure TTyTestView.ApplyFilter(const AFilter: string);
begin
  FFilter := AFilter;
  Repaint;
end;

procedure TTyTestView.NoteSourceChanged(const ASuite, ATest: string);
var
  Index: Integer;
begin
  for Index := 0 to High(FEntries) do
    if (FEntries[Index].SuiteName = ASuite) and
      ((FEntries[Index].TestName = ATest) or
      (Pos(ATest + '=', FEntries[Index].TestName) = 1)) then
      FEntries[Index].Stale := True;
  Repaint;
end;

procedure TTyTestView.AppendTestOutput(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FTestOutput);
  SetLength(FTestOutput, Slot + 1);
  FTestOutput[Slot] := AText;
end;

procedure TTyTestView.AppendAdapterLog(const AText: string);
var
  Slot: Integer;
begin
  Slot := Length(FTestLog);
  SetLength(FTestLog, Slot + 1);
  FTestLog[Slot] := AText;
end;

function TTyTestView.TestOutputText(AIndex: Integer): string;
begin
  Result := FTestOutput[AIndex];
end;

function TTyTestView.AdapterLogText(AIndex: Integer): string;
begin
  Result := FTestLog[AIndex];
end;

function TTyTestView.TestOutputCount: Integer;
begin
  Result := Length(FTestOutput);
end;

function TTyTestView.AdapterLogCount: Integer;
begin
  Result := Length(FTestLog);
end;

function TTyTestView.EntryCount: Integer;
begin
  Result := Length(FEntries);
end;

function TTyTestView.EntryAt(AIndex: Integer): TTyTestExplorerEntry;
begin
  if (AIndex >= 0) and (AIndex < Length(FEntries)) then
    Result := FEntries[AIndex]
  else
    Result := Default(TTyTestExplorerEntry);
end;

end.
