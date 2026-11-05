unit tyfpcode.ui.mergeview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.vcs.merge;

const
  MergeHeadingFormat = 'Merge - %s';
  MergeHeadingEmpty = 'Merge - no conflict is open.';
  MergeSectionBase = 'Base';
  MergeSectionOurs = 'Ours';
  MergeSectionTheirs = 'Theirs';
  MergeSectionResult = 'Result';
  MergeNoResult = '(no result yet)';

type
  ITyMergeSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyMergeView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyMergeSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyMergeSurface);
    procedure Emit(const AText: string);
    procedure EmitSection(const ATitle: string; const AText: UTF8String);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyMergeSurface); overload;
    destructor Destroy; override;
    procedure Render(const ASession: TTyMergeSession);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoMergeSurface = class(TInterfacedObject, ITyMergeSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoMergeSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoMergeSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoMergeSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoMergeSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoMergeSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyMergeView.Create(AMemo: TTyMemo);
var
  Surface: ITyMergeSurface;
begin
  inherited Create;
  Surface := TTyMemoMergeSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyMergeView.Create(const ASurface: ITyMergeSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyMergeView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyMergeView.AttachSurface(const ASurface: ITyMergeSurface);
begin
  FSurface := ASurface;
end;

function TTyMergeView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyMergeView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyMergeView.EmitSection(const ATitle: string;
  const AText: UTF8String);
var
  Cursor, LineStart: Integer;
  Line: string;
  Text: string;
begin
  Emit(ATitle);
  Text := '';
  SetLength(Text, Length(AText));
  if Length(AText) > 0 then
    Move(AText[1], Text[1], Length(AText));
  LineStart := 1;
  for Cursor := 1 to Length(Text) do
    if Text[Cursor] = #10 then
    begin
      Line := Copy(Text, LineStart, Cursor - LineStart);
      if (Line <> '') and (Line[Length(Line)] = #13) then
        Delete(Line, Length(Line), 1);
      Emit(Line);
      LineStart := Cursor + 1;
    end;
  if LineStart <= Length(Text) then
  begin
    Line := Copy(Text, LineStart, Length(Text) - LineStart + 1);
    if (Line <> '') and (Line[Length(Line)] = #13) then
      Delete(Line, Length(Line), 1);
    Emit(Line);
  end;
end;

procedure TTyMergeView.Render(const ASession: TTyMergeSession);
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not Assigned(ASession) then
    begin
      Emit(MergeHeadingEmpty);
      Exit;
    end;
    Emit(Format(MergeHeadingFormat, [string(ASession.Path)]));
    EmitSection(MergeSectionBase, ASession.Base);
    EmitSection(MergeSectionOurs, ASession.Ours);
    EmitSection(MergeSectionTheirs, ASession.Theirs);
    if ASession.HasResult then
      EmitSection(MergeSectionResult, ASession.ResultText)
    else
    begin
      Emit(MergeSectionResult);
      Emit(MergeNoResult);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

end.
