unit tyfpcode.lazarus.lpifile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, laz2_DOM;

type
  TTyLpiFile = class
  private
    FDocument: TXMLDocument;
    FErrorReason: string;
    FOriginalBytes: RawByteString;
    FPath: string;
    FValid: Boolean;
    procedure Reset;
  public
    constructor Create;
    destructor Destroy; override;
    function LoadFromFile(const APath: string): Boolean;
    function SaveUnchangedTo(const APath: string): Boolean;
    property Document: TXMLDocument read FDocument;
    property ErrorReason: string read FErrorReason;
    property IsValid: Boolean read FValid;
    property OriginalBytes: RawByteString read FOriginalBytes;
    property Path: string read FPath;
  end;

implementation

uses
  laz2_XMLRead;

constructor TTyLpiFile.Create;
begin
  inherited Create;
  Reset;
end;

destructor TTyLpiFile.Destroy;
begin
  FreeAndNil(FDocument);
  inherited Destroy;
end;

procedure TTyLpiFile.Reset;
begin
  FreeAndNil(FDocument);
  FErrorReason := '';
  FOriginalBytes := '';
  FPath := '';
  FValid := False;
end;

function TTyLpiFile.LoadFromFile(const APath: string): Boolean;
var
  Stream: TMemoryStream;
begin
  Reset;
  FPath := ExpandFileName(APath);
  if not FileExists(FPath) then
  begin
    FErrorReason := 'The project file was not found: ' + FPath;
    Exit(False);
  end;

  Result := False;
  Stream := TMemoryStream.Create;
  try
    try
      Stream.LoadFromFile(FPath);
    except
      on E: Exception do
      begin
        FErrorReason := 'The project file could not be read: ' + FPath +
          ' - ' + E.Message;
        Exit(False);
      end;
    end;

    SetLength(FOriginalBytes, Stream.Size);
    if Stream.Size > 0 then
      Move(Stream.Memory^, FOriginalBytes[1], Stream.Size);

    Stream.Position := 0;
    try
      ReadXMLFile(FDocument, Stream, FPath);
    except
      on E: Exception do
      begin
        FreeAndNil(FDocument);
        FOriginalBytes := '';
        FErrorReason := 'The project file is not well-formed XML: ' + FPath +
          ' - ' + E.Message;
        Exit(False);
      end;
    end;
  finally
    Stream.Free;
  end;

  FValid := Assigned(FDocument) and Assigned(FDocument.DocumentElement);
  if not FValid then
  begin
    FreeAndNil(FDocument);
    FOriginalBytes := '';
    FErrorReason := 'The project file has no root element: ' + FPath;
    Exit(False);
  end;
  Result := True;
end;

function TTyLpiFile.SaveUnchangedTo(const APath: string): Boolean;
var
  Stream: TFileStream;
begin
  Result := False;
  if not FValid then
  begin
    FErrorReason := 'No project file is loaded, so nothing can be written to '
      + APath;
    Exit;
  end;
  try
    Stream := TFileStream.Create(APath, fmCreate);
    try
      if Length(FOriginalBytes) > 0 then
        Stream.WriteBuffer(FOriginalBytes[1], Length(FOriginalBytes));
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
    begin
      FErrorReason := 'The project file could not be written: ' + APath +
        ' - ' + E.Message;
      Exit(False);
    end;
  end;
  Result := True;
end;

end.
