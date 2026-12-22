unit tyfpcode.app.designdocuments;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.app.controller, tyfpcode.app.designer,
  tyfpcode.app.projectunits;

type
  TTyDesignDocuments = class(TInterfacedObject, ITyDesignerDocuments)
  private
    FController: TAppController;
  public
    constructor Create(AController: TAppController);
    function Version(const APath: string): QWord;
    function Read(const APath: string; out AText: string): Boolean;
    procedure Write(const APath, AText: string);
    function CanUndo(const APath: string): Boolean;
    function CanRedo(const APath: string): Boolean;
    procedure Undo(const APath: string);
    procedure Redo(const APath: string);
    function Folders(const APath: string): TStringArray;
    function LazarusFolder: string;
    function Frames(const AUnitPath: string): TTyProjectForms;
    procedure NeedPackage(const AUnitPath, AName, AComponentUnit: string);
    function UnitOfType(const AType, AComponentUnit,
      APackage: string): string;
  end;

implementation

uses
  tyfpcode.core.document;

constructor TTyDesignDocuments.Create(AController: TAppController);
begin
  inherited Create;
  FController := AController;
end;

function TTyDesignDocuments.Version(const APath: string): QWord;
var
  Document: TTyDocument;
begin
  Result := 0;
  Document := FController.DocumentOfPath(APath);
  if Assigned(Document) then
    Result := Document.Version;
end;

function TTyDesignDocuments.Read(const APath: string;
  out AText: string): Boolean;
begin
  AText := '';
  Result := (APath <> '') and FController.OpenBehind(APath);
  if Result then
    AText := UTF8Encode(FController.DocumentOfPath(APath).Text);
end;

procedure TTyDesignDocuments.Write(const APath, AText: string);
begin
  if FController.OpenBehind(APath) then
    FController.CommitDocumentEdit(FController.DocumentOfPath(APath),
      UTF8Decode(AText));
end;

function TTyDesignDocuments.CanUndo(const APath: string): Boolean;
begin
  Result := FController.CanUndoDocument(FController.DocumentOfPath(APath));
end;

function TTyDesignDocuments.CanRedo(const APath: string): Boolean;
begin
  Result := FController.CanRedoDocument(FController.DocumentOfPath(APath));
end;

procedure TTyDesignDocuments.Undo(const APath: string);
begin
  FController.UndoDocument(FController.DocumentOfPath(APath));
end;

procedure TTyDesignDocuments.Redo(const APath: string);
begin
  FController.RedoDocument(FController.DocumentOfPath(APath));
end;

function TTyDesignDocuments.Folders(const APath: string): TStringArray;
begin
  Result := FController.DesignFolders(APath);
end;

function TTyDesignDocuments.LazarusFolder: string;
begin
  Result := FController.LazarusFolder;
end;

function TTyDesignDocuments.Frames(const AUnitPath: string): TTyProjectForms;
begin
  Result := FController.FramesFor(AUnitPath);
end;

procedure TTyDesignDocuments.NeedPackage(const AUnitPath, AName,
  AComponentUnit: string);
begin
  FController.NeedPackage(AUnitPath, AName, AComponentUnit);
end;

function TTyDesignDocuments.UnitOfType(const AType, AComponentUnit,
  APackage: string): string;
begin
  Result := FController.UnitOfType(AType, AComponentUnit, APackage);
end;

end.
