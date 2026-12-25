unit tyfpcode.core.documentstore;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document;

type
  TTyDocumentEvent = procedure(ADocument: TTyDocument) of object;

  TTyDocumentStore = class
  private
    FActiveIndex: Integer;
    FDocuments: array of TTyDocument;
    FOnOpened: TTyDocumentEvent;
    function GetActive: TTyDocument;
    function GetCount: Integer;
    function GetDocument(AIndex: Integer): TTyDocument;
  public
    constructor Create;
    destructor Destroy; override;
    function Activate(AIndex: Integer): Boolean;
    function Close(AIndex: Integer): Boolean;
    function FirstModifiedIndex: Integer;
    function IndexOfPath(const APath: string): Integer;
    function ModifiedCount: Integer;
    function Open(const APath: string): Integer;
    procedure Clear;
    property Active: TTyDocument read GetActive;
    property ActiveIndex: Integer read FActiveIndex;
    property Count: Integer read GetCount;
    property OnOpened: TTyDocumentEvent read FOnOpened write FOnOpened;
    property Documents[AIndex: Integer]: TTyDocument read GetDocument;
      default;
  end;

implementation

uses
  tyfpcode.core.paths;

constructor TTyDocumentStore.Create;
begin
  inherited Create;
  FActiveIndex := -1;
end;

destructor TTyDocumentStore.Destroy;
begin
  Clear;
  inherited Destroy;
end;

function TTyDocumentStore.GetCount: Integer;
begin
  Result := Length(FDocuments);
end;

function TTyDocumentStore.GetDocument(AIndex: Integer): TTyDocument;
begin
  if (AIndex < 0) or (AIndex >= Length(FDocuments)) then
    Exit(nil);
  Result := FDocuments[AIndex];
end;

function TTyDocumentStore.GetActive: TTyDocument;
begin
  Result := GetDocument(FActiveIndex);
end;

function TTyDocumentStore.IndexOfPath(const APath: string): Integer;
var
  Expanded: string;
  I: Integer;
begin
  Expanded := ExpandedPath(APath);
  for I := 0 to High(FDocuments) do
    if SameText(FDocuments[I].Path, Expanded) then
      Exit(I);
  Result := -1;
end;

function TTyDocumentStore.Open(const APath: string): Integer;
var
  Document: TTyDocument;
  Existing: Integer;
begin
  Existing := IndexOfPath(APath);
  if Existing >= 0 then
  begin
    FActiveIndex := Existing;
    Exit(Existing);
  end;
  Document := TTyDocument.Load(APath);
  if Assigned(FOnOpened) then
    FOnOpened(Document);
  SetLength(FDocuments, Length(FDocuments) + 1);
  FDocuments[High(FDocuments)] := Document;
  FActiveIndex := High(FDocuments);
  Result := FActiveIndex;
end;

function TTyDocumentStore.Activate(AIndex: Integer): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex < Length(FDocuments));
  if Result then
    FActiveIndex := AIndex;
end;

function TTyDocumentStore.Close(AIndex: Integer): Boolean;
var
  I: Integer;
begin
  Result := (AIndex >= 0) and (AIndex < Length(FDocuments));
  if not Result then
    Exit;
  FDocuments[AIndex].Free;
  for I := AIndex to High(FDocuments) - 1 do
    FDocuments[I] := FDocuments[I + 1];
  SetLength(FDocuments, Length(FDocuments) - 1);
  if Length(FDocuments) = 0 then
    FActiveIndex := -1
  else if FActiveIndex > AIndex then
    Dec(FActiveIndex)
  else if FActiveIndex = AIndex then
    FActiveIndex := AIndex - 1;
  if (Length(FDocuments) > 0) and (FActiveIndex < 0) then
    FActiveIndex := 0;
end;

function TTyDocumentStore.ModifiedCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FDocuments) do
    if FDocuments[I].Modified then
      Inc(Result);
end;

function TTyDocumentStore.FirstModifiedIndex: Integer;
var
  I: Integer;
begin
  for I := 0 to High(FDocuments) do
    if FDocuments[I].Modified then
      Exit(I);
  Result := -1;
end;

procedure TTyDocumentStore.Clear;
var
  I: Integer;
begin
  for I := 0 to High(FDocuments) do
    FDocuments[I].Free;
  SetLength(FDocuments, 0);
  FActiveIndex := -1;
end;

end.
