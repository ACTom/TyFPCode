unit tyfpcode.app.autosave;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.document, tyfpcode.core.documentstore;

type
  TTyAutoSaveNote = record
    Path: string;
    Version: QWord;
    Since: QWord;
    Refused: Boolean;
  end;

  TTyAutoSave = class
  private
    FNotes: array of TTyAutoSaveNote;
    function NoteOf(ADocument: TTyDocument; ANow: QWord): Integer;
  public
    procedure Look(AStore: TTyDocumentStore; ANow: QWord);
    function Wants(ADocument: TTyDocument): Boolean;
    function Rested(ADocument: TTyDocument; ANow, APause: QWord): Boolean;
    procedure Refuse(ADocument: TTyDocument);
  end;

implementation

uses
  SysUtils;

function TTyAutoSave.NoteOf(ADocument: TTyDocument; ANow: QWord): Integer;
begin
  for Result := 0 to High(FNotes) do
    if SameFileName(FNotes[Result].Path, ADocument.Path) then
      Exit;
  Result := Length(FNotes);
  SetLength(FNotes, Result + 1);
  FNotes[Result].Path := ADocument.Path;
  FNotes[Result].Version := ADocument.Version;
  FNotes[Result].Since := ANow;
  FNotes[Result].Refused := False;
end;

procedure TTyAutoSave.Look(AStore: TTyDocumentStore; ANow: QWord);
var
  Index, Kept, Note: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FNotes) do
  begin
    Note := AStore.IndexOfPath(FNotes[Index].Path);
    if (Note < 0) or not AStore[Note].Modified then
      Continue;
    FNotes[Kept] := FNotes[Index];
    Inc(Kept);
  end;
  SetLength(FNotes, Kept);
  for Index := 0 to AStore.Count - 1 do
    if AStore[Index].Modified then
    begin
      Note := NoteOf(AStore[Index], ANow);
      if FNotes[Note].Version = AStore[Index].Version then
        Continue;
      FNotes[Note].Version := AStore[Index].Version;
      FNotes[Note].Since := ANow;
      FNotes[Note].Refused := False;
    end;
end;

function TTyAutoSave.Wants(ADocument: TTyDocument): Boolean;
begin
  Result := ADocument.Modified and ADocument.CanSave and
    not FNotes[NoteOf(ADocument, 0)].Refused;
end;

function TTyAutoSave.Rested(ADocument: TTyDocument; ANow,
  APause: QWord): Boolean;
begin
  Result := Wants(ADocument) and
    (ANow - FNotes[NoteOf(ADocument, ANow)].Since >= APause);
end;

procedure TTyAutoSave.Refuse(ADocument: TTyDocument);
begin
  FNotes[NoteOf(ADocument, 0)].Refused := True;
end;

end.
