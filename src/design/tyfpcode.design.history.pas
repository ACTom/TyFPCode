unit tyfpcode.design.history;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDesignerHistoryEntry = record
    LabelText: string;
    BeforeText: string;
    AfterText: string;
    CommittedVersion: QWord;
    SecondPath: string;
    SecondBeforeText: string;
    SecondAfterText: string;
  end;

  TTyDesignerHistory = class
  private
    FEntries: array of TTyDesignerHistoryEntry;
    FPosition: Integer;
    function GetCanUndo: Boolean;
    function GetCanRedo: Boolean;
    function GetCount: Integer;
  public
    constructor Create;
    procedure PushCommitted(const ALabel, ABeforeText, AAfterText: string;
      ACommittedVersion: QWord);
    procedure PushCommittedTwoFiles(const ALabel, ABeforeText,
      AAfterText: string; ACommittedVersion: QWord; const ASecondPath,
      ASecondBeforeText, ASecondAfterText: string);
    function UndoText(out ALabel, AText: string;
      out AVersion: QWord; out AReason: string): Boolean;
    function RedoText(out ALabel, AText: string;
      out AVersion: QWord; out AReason: string): Boolean;
    function UndoTwoFiles(out ALabel, AText: string;
      out AVersion: QWord; out ASecondPath, ASecondText: string;
      out AReason: string): Boolean;
    function RedoTwoFiles(out ALabel, AText: string;
      out AVersion: QWord; out ASecondPath, ASecondText: string;
      out AReason: string): Boolean;
    procedure ClearOnExternalLfm;
    property CanUndo: Boolean read GetCanUndo;
    property CanRedo: Boolean read GetCanRedo;
    property Count: Integer read GetCount;
    property Position: Integer read FPosition;
  end;

implementation

constructor TTyDesignerHistory.Create;
begin
  inherited Create;
  FPosition := 0;
end;

function TTyDesignerHistory.GetCount: Integer;
begin
  Result := Length(FEntries);
end;

function TTyDesignerHistory.GetCanUndo: Boolean;
begin
  Result := FPosition > 0;
end;

function TTyDesignerHistory.GetCanRedo: Boolean;
begin
  Result := FPosition < Length(FEntries);
end;

procedure TTyDesignerHistory.PushCommitted(const ALabel, ABeforeText,
  AAfterText: string; ACommittedVersion: QWord);
begin
  SetLength(FEntries, FPosition);
  SetLength(FEntries, FPosition + 1);
  FEntries[FPosition].LabelText := ALabel;
  FEntries[FPosition].BeforeText := ABeforeText;
  FEntries[FPosition].AfterText := AAfterText;
  FEntries[FPosition].CommittedVersion := ACommittedVersion;
  FEntries[FPosition].SecondPath := '';
  FEntries[FPosition].SecondBeforeText := '';
  FEntries[FPosition].SecondAfterText := '';
  Inc(FPosition);
end;

procedure TTyDesignerHistory.PushCommittedTwoFiles(const ALabel,
  ABeforeText, AAfterText: string; ACommittedVersion: QWord;
  const ASecondPath, ASecondBeforeText, ASecondAfterText: string);
begin
  SetLength(FEntries, FPosition);
  SetLength(FEntries, FPosition + 1);
  FEntries[FPosition].LabelText := ALabel;
  FEntries[FPosition].BeforeText := ABeforeText;
  FEntries[FPosition].AfterText := AAfterText;
  FEntries[FPosition].CommittedVersion := ACommittedVersion;
  FEntries[FPosition].SecondPath := ASecondPath;
  FEntries[FPosition].SecondBeforeText := ASecondBeforeText;
  FEntries[FPosition].SecondAfterText := ASecondAfterText;
  Inc(FPosition);
end;

function TTyDesignerHistory.UndoText(out ALabel, AText: string;
  out AVersion: QWord; out AReason: string): Boolean;
var
  UnusedPath, UnusedText: string;
begin
  Result := UndoTwoFiles(ALabel, AText, AVersion, UnusedPath,
    UnusedText, AReason);
end;

function TTyDesignerHistory.RedoText(out ALabel, AText: string;
  out AVersion: QWord; out AReason: string): Boolean;
var
  UnusedPath, UnusedText: string;
begin
  Result := RedoTwoFiles(ALabel, AText, AVersion, UnusedPath,
    UnusedText, AReason);
end;

function TTyDesignerHistory.UndoTwoFiles(out ALabel, AText: string;
  out AVersion: QWord; out ASecondPath, ASecondText: string;
  out AReason: string): Boolean;
begin
  if FPosition <= 0 then
  begin
    AReason := 'there is no design change to undo.';
    Exit(False);
  end;
  Dec(FPosition);
  ALabel := FEntries[FPosition].LabelText;
  AText := FEntries[FPosition].BeforeText;
  AVersion := FEntries[FPosition].CommittedVersion;
  ASecondPath := FEntries[FPosition].SecondPath;
  ASecondText := FEntries[FPosition].SecondBeforeText;
  AReason := '';
  Result := True;
end;

function TTyDesignerHistory.RedoTwoFiles(out ALabel, AText: string;
  out AVersion: QWord; out ASecondPath, ASecondText: string;
  out AReason: string): Boolean;
begin
  if FPosition >= Length(FEntries) then
  begin
    AReason := 'there is no design change to redo.';
    Exit(False);
  end;
  ALabel := FEntries[FPosition].LabelText;
  AText := FEntries[FPosition].AfterText;
  AVersion := FEntries[FPosition].CommittedVersion;
  ASecondPath := FEntries[FPosition].SecondPath;
  ASecondText := FEntries[FPosition].SecondAfterText;
  Inc(FPosition);
  AReason := '';
  Result := True;
end;

procedure TTyDesignerHistory.ClearOnExternalLfm;
begin
  SetLength(FEntries, FPosition);
end;

end.
