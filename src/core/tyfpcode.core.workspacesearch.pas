unit tyfpcode.core.workspacesearch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.find, tyfpcode.core.workspacegraph;

type
  TTyWorkspaceSearchResult = record
    Path: string;
    Line: Integer;
    Column: Integer;
    Length: Integer;
    DocumentVersion: QWord;
    Preview: UnicodeString;
  end;

  TTyWorkspaceSearchResults = array of TTyWorkspaceSearchResult;

  TTyWorkspaceSearchFiles = array of string;

  TTyWorkspaceSearchReport = record
    Files: TTyWorkspaceSearchFiles;
    Results: TTyWorkspaceSearchResults;
  end;

  TTyWorkspaceSearch = class
  public
    class function Execute(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; AGraph: TTyWorkspaceGraph;
      AStore: TTyDocumentStore): TTyWorkspaceSearchReport; static;
  end;

implementation

const
  SearchPreviewLimit = 200;

type
  TTySearchLineStarts = array of Integer;

procedure IndexLines(const AText: UnicodeString;
  out AStarts: TTySearchLineStarts);
var
  Index, Count: Integer;
begin
  AStarts := nil;
  SetLength(AStarts, 16);
  AStarts[0] := 1;
  Count := 1;
  Index := 1;
  while Index <= System.Length(AText) do
  begin
    if (AText[Index] = #13) or (AText[Index] = #10) then
    begin
      if (AText[Index] = #13) and (Index < System.Length(AText)) and
        (AText[Index + 1] = #10) then
        Inc(Index);
      if Count = System.Length(AStarts) then
        SetLength(AStarts, Count * 2);
      AStarts[Count] := Index + 1;
      Inc(Count);
    end;
    Inc(Index);
  end;
  SetLength(AStarts, Count);
end;

function LinePreview(const AText: UnicodeString;
  const AStarts: TTySearchLineStarts; ALine: Integer): UnicodeString;
var
  First, Stop: Integer;
begin
  Result := '';
  if (ALine < 1) or (ALine > System.Length(AStarts)) then
    Exit;
  First := AStarts[ALine - 1];
  Stop := First;
  while (Stop <= System.Length(AText)) and (AText[Stop] <> #13) and
    (AText[Stop] <> #10) do
    Inc(Stop);
  while (First < Stop) and ((AText[First] = ' ') or (AText[First] = #9)) do
    Inc(First);
  Result := Copy(AText, First, Stop - First);
  if System.Length(Result) > SearchPreviewLimit then
    SetLength(Result, SearchPreviewLimit);
end;

procedure CollectFile(var AFiles: TTyWorkspaceSearchFiles;
  const APath: string);
var
  Index: Integer;
  Resolved: string;
begin
  Resolved := ExpandFileName(APath);
  if not FileExists(Resolved) then
    Exit;
  for Index := 0 to High(AFiles) do
    if SameFileName(AFiles[Index], Resolved) then
      Exit;
  SetLength(AFiles, Length(AFiles) + 1);
  AFiles[High(AFiles)] := Resolved;
end;

function TryOpenText(const APath: string; AStore: TTyDocumentStore;
  out AText: UnicodeString; out AVersion: QWord): Boolean;
var
  Document: TTyDocument;
  Stored: Integer;
begin
  Result := False;
  if Assigned(AStore) then
  begin
    Stored := AStore.IndexOfPath(APath);
    if Stored >= 0 then
    begin
      AText := AStore.Documents[Stored].Text;
      AVersion := AStore.Documents[Stored].Version;
      Exit(True);
    end;
  end;
  try
    Document := TTyDocument.Load(APath);
  except
    on E: Exception do
      Exit(False);
  end;
  try
    if Document.Encoding = teUnsupported then
      Exit(False);
    AText := Document.Text;
    AVersion := 0;
  finally
    Document.Free;
  end;
  Result := True;
end;

class function TTyWorkspaceSearch.Execute(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions; AGraph: TTyWorkspaceGraph;
  AStore: TTyDocumentStore): TTyWorkspaceSearchReport;
var
  Column: Integer;
  Files: TTyWorkspaceSearchFiles;
  Finder: TTyFinder;
  Index: Integer;
  LastEnd: Integer;
  Line: Integer;
  LineStarts: TTySearchLineStarts;
  Match: TTyFindMatch;
  Project: Integer;
  Text: UnicodeString;
  Used: Integer;
  Version: QWord;
begin
  Result := Default(TTyWorkspaceSearchReport);
  Files := nil;
  if Assigned(AGraph) then
  begin
    for Project := 0 to AGraph.ProjectCount - 1 do
      for Used := 0 to AGraph.Projects[Project].UnitCount - 1 do
        CollectFile(Files, AGraph.Projects[Project].Units[Used].Path);
    for Project := 0 to AGraph.PackageCount - 1 do
      for Used := 0 to AGraph.Packages[Project].FileCount - 1 do
        CollectFile(Files, AGraph.Packages[Project].Files[Used].Path);
  end;
  Result.Files := Files;
  if System.Length(ANeedle) = 0 then
    Exit;
  Finder := TTyFinder.Create;
  try
    for Index := 0 to High(Files) do
    begin
      if not TryOpenText(Files[Index], AStore, Text, Version) then
        Continue;
      Finder.Text := Text;
      LineStarts := nil;
      Line := 1;
      Column := 1;
      LastEnd := 0;
      while Finder.FindNext(ANeedle, AOptions, Line, Column, Match) do
      begin
        if Match.Offset <= LastEnd then
          Break;
        SetLength(Result.Results, Length(Result.Results) + 1);
        Result.Results[High(Result.Results)].Path := Files[Index];
        Result.Results[High(Result.Results)].Line := Match.Line;
        Result.Results[High(Result.Results)].Column := Match.Column;
        Result.Results[High(Result.Results)].Length := Match.Length;
        Result.Results[High(Result.Results)].DocumentVersion := Version;
        if LineStarts = nil then
          IndexLines(Text, LineStarts);
        Result.Results[High(Result.Results)].Preview :=
          LinePreview(Text, LineStarts, Match.Line);
        LastEnd := Match.Offset + Match.Length;
        Line := Match.Line;
        Column := Match.Column + Match.Length;
      end;
    end;
  finally
    Finder.Free;
  end;
end;

end.
