unit tyfpcode.multiview.undo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.multiview.registry;

type
  ETyDocumentUndoError = class(Exception);

  TTyTextStep = record
    KeptBefore: Integer;
    Removed: UnicodeString;
    Inserted: UnicodeString;
  end;

  TTyDocumentUndo = class
  private
    FDocument: TTyDocument;
    FViews: TTyDocumentViews;
    FSteps: array of TTyTextStep;
    FText: UnicodeString;
    FCurrent: Integer;
    FSavedIndex: Integer;
    function GetHistoryCount: Integer;
    function GetCurrentIndex: Integer;
    function GetSaveIndex: Integer;
  public
    constructor Create(ADocument: TTyDocument; AViews: TTyDocumentViews);
    procedure CommitEdit(const AViewId: Integer;
      const AText: UnicodeString);
    function CanUndo: Boolean;
    function CanRedo: Boolean;
    procedure Undo;
    procedure Redo;
    procedure MarkSaved;
    procedure NoteSaved;
    property Document: TTyDocument read FDocument;
    property HistoryCount: Integer read GetHistoryCount;
    property CurrentIndex: Integer read GetCurrentIndex;
    property SaveIndex: Integer read GetSaveIndex;
  end;

implementation

const
  ComparedCharacters = 1024;

function SharedStart(const AFirst, ASecond: UnicodeString): Integer;
var
  First, Second: PWideChar;
  Limit: Integer;
begin
  Limit := Length(AFirst);
  if Length(ASecond) < Limit then
    Limit := Length(ASecond);
  First := PWideChar(AFirst);
  Second := PWideChar(ASecond);
  Result := 0;
  while (Limit - Result >= ComparedCharacters) and
    (CompareWord((First + Result)^, (Second + Result)^,
    ComparedCharacters) = 0) do
    Inc(Result, ComparedCharacters);
  while (Result < Limit) and ((First + Result)^ = (Second + Result)^) do
    Inc(Result);
end;

function SharedEnd(const AFirst, ASecond: UnicodeString;
  ALimit: Integer): Integer;
var
  First, Second: PWideChar;
begin
  First := PWideChar(AFirst) + Length(AFirst);
  Second := PWideChar(ASecond) + Length(ASecond);
  Result := 0;
  while (ALimit - Result >= ComparedCharacters) and
    (CompareWord((First - Result - ComparedCharacters)^,
    (Second - Result - ComparedCharacters)^, ComparedCharacters) = 0) do
    Inc(Result, ComparedCharacters);
  while (Result < ALimit) and
    ((First - Result - 1)^ = (Second - Result - 1)^) do
    Inc(Result);
end;

function StepBetween(const AOld, ANew: UnicodeString): TTyTextStep;
var
  KeptAfter, Limit: Integer;
begin
  Result.KeptBefore := SharedStart(AOld, ANew);
  Limit := Length(AOld);
  if Length(ANew) < Limit then
    Limit := Length(ANew);
  KeptAfter := SharedEnd(AOld, ANew, Limit - Result.KeptBefore);
  Result.Removed := Copy(AOld, Result.KeptBefore + 1,
    Length(AOld) - Result.KeptBefore - KeptAfter);
  Result.Inserted := Copy(ANew, Result.KeptBefore + 1,
    Length(ANew) - Result.KeptBefore - KeptAfter);
end;

function Replaced(const AText: UnicodeString; AKeptBefore: Integer;
  const ARemoved, AInserted: UnicodeString): UnicodeString;
begin
  Result := Copy(AText, 1, AKeptBefore) + AInserted +
    Copy(AText, AKeptBefore + Length(ARemoved) + 1, MaxInt);
end;

constructor TTyDocumentUndo.Create(ADocument: TTyDocument;
  AViews: TTyDocumentViews);
begin
  inherited Create;
  if not Assigned(ADocument) then
    raise ETyDocumentUndoError.Create('Document must be assigned');
  if not Assigned(AViews) then
    raise ETyDocumentUndoError.Create('Views must be assigned');
  if AViews.Document <> ADocument then
    raise ETyDocumentUndoError.Create(
      'Views belong to a different document');
  FDocument := ADocument;
  FViews := AViews;
  FText := FDocument.Text;
  FCurrent := 0;
  FSavedIndex := 0;
end;

function TTyDocumentUndo.GetHistoryCount: Integer;
begin
  Result := Length(FSteps) + 1;
end;

function TTyDocumentUndo.GetCurrentIndex: Integer;
begin
  Result := FCurrent;
end;

function TTyDocumentUndo.GetSaveIndex: Integer;
begin
  Result := FSavedIndex;
end;

procedure TTyDocumentUndo.CommitEdit(const AViewId: Integer;
  const AText: UnicodeString);
begin
  FViews.CommitText(AViewId, AText);
  if FSavedIndex > FCurrent then
    FSavedIndex := -1;
  SetLength(FSteps, FCurrent + 1);
  FSteps[FCurrent] := StepBetween(FText, FDocument.Text);
  FText := FDocument.Text;
  Inc(FCurrent);
end;

function TTyDocumentUndo.CanUndo: Boolean;
begin
  Result := FCurrent > 0;
end;

function TTyDocumentUndo.CanRedo: Boolean;
begin
  Result := FCurrent < Length(FSteps);
end;

procedure TTyDocumentUndo.Undo;
begin
  if not CanUndo then
    raise ETyDocumentUndoError.Create('nothing to undo');
  Dec(FCurrent);
  with FSteps[FCurrent] do
    FText := Replaced(FText, KeptBefore, Inserted, Removed);
  FViews.RestoreText(FText);
end;

procedure TTyDocumentUndo.Redo;
begin
  if not CanRedo then
    raise ETyDocumentUndoError.Create('nothing to redo');
  with FSteps[FCurrent] do
    FText := Replaced(FText, KeptBefore, Removed, Inserted);
  Inc(FCurrent);
  FViews.RestoreText(FText);
end;

procedure TTyDocumentUndo.MarkSaved;
begin
  FDocument.Save;
  FSavedIndex := FCurrent;
end;

procedure TTyDocumentUndo.NoteSaved;
begin
  FSavedIndex := FCurrent;
end;

end.
