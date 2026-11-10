unit tyfpcode.ui.refactorpreview;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.treesurface, tyfpcode.core.workspaceedit;

resourcestring
  RefactorPreviewFileFormat = '%s  %s  %d';
  RefactorPreviewSpanFormat = '%s: %s -> %s';
  RefactorPreviewUnknownLine = '?';
  RefactorPreviewNothingFormat = 'No occurrences to rename to %s.';

type
  TTyOffsetLineFunc = function(const APath: string;
    AOffset: Integer): Integer of object;

  TTyRefactorPreviewView = class
  private
    FEdit: TTyWorkspaceEdit;
    FFiles: array of Integer;
    FLines: array of Integer;
    FNodeCount: Integer;
    FSpans: array of Integer;
    FSurface: ITyTreeSurface;
    procedure Note(ANode: TTyTreeNodeId; AFile, ASpan, ALine: Integer);
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    procedure Render(const AEdit: TTyWorkspaceEdit;
      const ANewName: UnicodeString; ALineOf: TTyOffsetLineFunc);
    function TryLocationForNode(ANode: TTyTreeNodeId; out APath: string;
      out AOffset: Integer): Boolean;
  end;

implementation

uses
  SysUtils;

constructor TTyRefactorPreviewView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyRefactorPreviewView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyRefactorPreviewView.Note(ANode: TTyTreeNodeId;
  AFile, ASpan, ALine: Integer);
begin
  if ANode >= Length(FFiles) then
  begin
    SetLength(FFiles, ANode * 2 + 16);
    SetLength(FSpans, ANode * 2 + 16);
    SetLength(FLines, ANode * 2 + 16);
  end;
  FFiles[ANode] := AFile;
  FSpans[ANode] := ASpan;
  FLines[ANode] := ALine;
  if ANode >= FNodeCount then
    FNodeCount := ANode + 1;
end;

procedure TTyRefactorPreviewView.Render(const AEdit: TTyWorkspaceEdit;
  const ANewName: UnicodeString; ALineOf: TTyOffsetLineFunc);
var
  FileIndex, Line, SpanIndex: Integer;
  FileNode: TTyTreeNodeId;
  LineText, Path: string;
  Span: TTyWorkspaceSpanEdit;
begin
  FEdit := AEdit;
  FFiles := nil;
  FLines := nil;
  FSpans := nil;
  FNodeCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if Length(FEdit.Files) = 0 then
      Note(FSurface.AddNode(TyNoTreeNode, Format(RefactorPreviewNothingFormat,
        [string(ANewName)]), 'info', False), -1, -1, 0);
    for FileIndex := 0 to High(FEdit.Files) do
    begin
      Path := FEdit.Files[FileIndex].Path;
      FileNode := FSurface.AddNode(TyNoTreeNode,
        Format(RefactorPreviewFileFormat, [ExtractFileName(Path),
        ExtractFileDir(Path), Length(FEdit.Files[FileIndex].Spans)]),
        'file-code', True);
      Note(FileNode, FileIndex, -1, 0);
      for SpanIndex := 0 to High(FEdit.Files[FileIndex].Spans) do
      begin
        Span := FEdit.Files[FileIndex].Spans[SpanIndex];
        Line := ALineOf(Path, Span.Offset);
        if Line >= 1 then
          LineText := IntToStr(Line)
        else
          LineText := RefactorPreviewUnknownLine;
        Note(FSurface.AddNode(FileNode, Format(RefactorPreviewSpanFormat,
          [LineText, string(Span.ExpectedText), string(Span.Replacement)]),
          '', False), FileIndex, SpanIndex, Line);
      end;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyRefactorPreviewView.TryLocationForNode(ANode: TTyTreeNodeId;
  out APath: string; out AOffset: Integer): Boolean;
var
  FileIndex, SpanIndex: Integer;
begin
  APath := '';
  AOffset := 0;
  Result := False;
  if (ANode < 0) or (ANode >= FNodeCount) or (FLines[ANode] < 1) then
    Exit;
  FileIndex := FFiles[ANode];
  SpanIndex := FSpans[ANode];
  if (FileIndex < 0) or (FileIndex > High(FEdit.Files)) then
    Exit;
  if (SpanIndex < 0) or (SpanIndex > High(FEdit.Files[FileIndex].Spans)) then
    Exit;
  APath := FEdit.Files[FileIndex].Path;
  AOffset := FEdit.Files[FileIndex].Spans[SpanIndex].Offset;
  Result := True;
end;

end.
