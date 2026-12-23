unit tyfpcode.ui.searchview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.treesurface, tyfpcode.core.workspacesearch;

resourcestring
  SearchHeadingEmpty = 'Type a search term and press Enter.';
  SearchNothingFoundFormat = 'No results for "%s".';
  SearchRunningFormat = 'Searching for "%s"...';
  SearchFileFormat = '%s  %s';
  SearchHitFormat = '%d: %s';

type
  TTySearchView = class
  private
    FHits: array of Integer;
    FNodeCount: Integer;
    FReport: TTyWorkspaceSearchReport;
    FSurface: ITyTreeSurface;
    procedure Note(ANode: TTyTreeNodeId; AHit: Integer);
    procedure RenderMessage(const AText: string);
  public
    constructor Create(const ASurface: ITyTreeSurface);
    destructor Destroy; override;
    procedure Render(const AReport: TTyWorkspaceSearchReport;
      const ANeedle: UnicodeString);
    procedure RenderNothingFound(const ANeedle: UnicodeString);
    procedure RenderSearching(const ANeedle: UnicodeString);
    function TryHitForNode(ANode: TTyTreeNodeId; out APath: string;
      out ALine, AColumn: Integer): Boolean;
  end;

implementation

constructor TTySearchView.Create(const ASurface: ITyTreeSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTySearchView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTySearchView.Note(ANode: TTyTreeNodeId; AHit: Integer);
begin
  if ANode >= Length(FHits) then
    SetLength(FHits, ANode * 2 + 16);
  FHits[ANode] := AHit;
  if ANode >= FNodeCount then
    FNodeCount := ANode + 1;
end;

procedure TTySearchView.RenderMessage(const AText: string);
begin
  FReport := Default(TTyWorkspaceSearchReport);
  FHits := nil;
  FNodeCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    Note(FSurface.AddNode(TyNoTreeNode, AText, 'info', False), -1);
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTySearchView.Render(const AReport: TTyWorkspaceSearchReport;
  const ANeedle: UnicodeString);
var
  Index: Integer;
  FileNode, Node: TTyTreeNodeId;
  CurrentPath: string;
begin
  if ANeedle = '' then
  begin
    RenderMessage(SearchHeadingEmpty);
    Exit;
  end;
  if Length(AReport.Results) = 0 then
  begin
    RenderNothingFound(ANeedle);
    Exit;
  end;
  FReport := AReport;
  FHits := nil;
  FNodeCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    FileNode := TyNoTreeNode;
    CurrentPath := '';
    for Index := 0 to High(FReport.Results) do
    begin
      if (FileNode = TyNoTreeNode) or
        not SameFileName(CurrentPath, FReport.Results[Index].Path) then
      begin
        CurrentPath := FReport.Results[Index].Path;
        FileNode := FSurface.AddNode(TyNoTreeNode, Format(SearchFileFormat,
          [ExtractFileName(CurrentPath), ExtractFileDir(CurrentPath)]),
          'file-code', True);
        Note(FileNode, -1);
      end;
      Node := FSurface.AddNode(FileNode, Format(SearchHitFormat,
        [FReport.Results[Index].Line,
        string(FReport.Results[Index].Preview)]), '', False);
      Note(Node, Index);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

procedure TTySearchView.RenderNothingFound(const ANeedle: UnicodeString);
begin
  RenderMessage(Format(SearchNothingFoundFormat, [string(ANeedle)]));
end;

procedure TTySearchView.RenderSearching(const ANeedle: UnicodeString);
begin
  RenderMessage(Format(SearchRunningFormat, [string(ANeedle)]));
end;

function TTySearchView.TryHitForNode(ANode: TTyTreeNodeId; out APath: string;
  out ALine, AColumn: Integer): Boolean;
var
  Hit: Integer;
begin
  APath := '';
  ALine := 0;
  AColumn := 0;
  Result := False;
  if (ANode < 0) or (ANode >= FNodeCount) then
    Exit;
  Hit := FHits[ANode];
  if (Hit < 0) or (Hit > High(FReport.Results)) then
    Exit;
  APath := FReport.Results[Hit].Path;
  ALine := FReport.Results[Hit].Line;
  AColumn := FReport.Results[Hit].Column;
  Result := True;
end;

end.
