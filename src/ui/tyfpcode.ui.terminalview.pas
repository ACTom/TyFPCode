unit tyfpcode.ui.terminalview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo;

const
  TerminalViewPromptPrefix = '> ';
  TerminalViewClosedSuffix =
    ' is not open. Use the Terminal action to start a session.';
  TerminalViewMaxRows = 200;

type
  ITyTerminalSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyTerminalView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyTerminalSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyTerminalSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyTerminalSurface); overload;
    destructor Destroy; override;
    procedure Render(const ATranscript: UTF8String; AIsOpen: Boolean;
      const ASessionLabel: string);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoTerminalSurface = class(TInterfacedObject, ITyTerminalSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoTerminalSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  if not Assigned(AMemo) then
    raise EArgumentNilException.Create('Terminal memo must be assigned');
  FMemo := AMemo;
end;

procedure TTyMemoTerminalSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoTerminalSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoTerminalSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoTerminalSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

function PreservedText(const AValue: UTF8String): string;
begin
  Result := '';
  SetLength(Result, Length(AValue));
  if Length(AValue) > 0 then
    Move(AValue[1], Result[1], Length(AValue));
end;

constructor TTyTerminalView.Create(AMemo: TTyMemo);
var
  Surface: ITyTerminalSurface;
begin
  inherited Create;
  Surface := TTyMemoTerminalSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyTerminalView.Create(const ASurface: ITyTerminalSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyTerminalView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyTerminalView.AttachSurface(const ASurface: ITyTerminalSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Terminal surface must be assigned');
  FSurface := ASurface;
end;

function TTyTerminalView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyTerminalView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 16);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyTerminalView.Render(const ATranscript: UTF8String;
  AIsOpen: Boolean; const ASessionLabel: string);
var
  Cursor, KeepFrom, LineStart: Integer;
  Line: string;
  Lines: array of string;
  Text: string;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not AIsOpen then
    begin
      Emit('Terminal (' + ASessionLabel + ')' + TerminalViewClosedSuffix);
      Exit;
    end;
    Text := PreservedText(ATranscript);
    SetLength(Lines, 0);
    LineStart := 1;
    for Cursor := 1 to Length(Text) do
      if Text[Cursor] = #10 then
      begin
        Line := Copy(Text, LineStart, Cursor - LineStart);
        if (Line <> '') and (Line[Length(Line)] = #13) then
          Delete(Line, Length(Line), 1);
        SetLength(Lines, Length(Lines) + 1);
        Lines[High(Lines)] := Line;
        LineStart := Cursor + 1;
      end;
    if LineStart <= Length(Text) then
    begin
      Line := Copy(Text, LineStart, Length(Text) - LineStart + 1);
      if (Line <> '') and (Line[Length(Line)] = #13) then
        Delete(Line, Length(Line), 1);
      SetLength(Lines, Length(Lines) + 1);
      Lines[High(Lines)] := Line;
    end;
    KeepFrom := Length(Lines) - (TerminalViewMaxRows - 1);
    if KeepFrom < 0 then
      KeepFrom := 0;
    for Cursor := KeepFrom to High(Lines) do
      Emit(Lines[Cursor]);
    Emit(TerminalViewPromptPrefix);
  finally
    FSurface.EndUpdate;
  end;
end;

end.
