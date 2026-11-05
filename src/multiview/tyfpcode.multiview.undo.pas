unit tyfpcode.multiview.undo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.multiview.registry;

type
  ETyDocumentUndoError = class(Exception);

  TTyDocumentUndo = class
  private
    FDocument: TTyDocument;
    FViews: TTyDocumentViews;
    FHistory: array of UnicodeString;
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
  SetLength(FHistory, 1);
  FHistory[0] := FDocument.Text;
  FCurrent := 0;
  FSavedIndex := 0;
end;

function TTyDocumentUndo.GetHistoryCount: Integer;
begin
  Result := Length(FHistory);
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
  SetLength(FHistory, FCurrent + 1);
  if FSavedIndex > FCurrent then
    FSavedIndex := -1;
  SetLength(FHistory, Length(FHistory) + 1);
  FHistory[High(FHistory)] := FDocument.Text;
  FCurrent := High(FHistory);
end;

function TTyDocumentUndo.CanUndo: Boolean;
begin
  Result := FCurrent > 0;
end;

function TTyDocumentUndo.CanRedo: Boolean;
begin
  Result := FCurrent < High(FHistory);
end;

procedure TTyDocumentUndo.Undo;
begin
  if not CanUndo then
    raise ETyDocumentUndoError.Create('nothing to undo');
  Dec(FCurrent);
  FViews.RestoreText(FHistory[FCurrent]);
end;

procedure TTyDocumentUndo.Redo;
begin
  if not CanRedo then
    raise ETyDocumentUndoError.Create('nothing to redo');
  Inc(FCurrent);
  FViews.RestoreText(FHistory[FCurrent]);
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
