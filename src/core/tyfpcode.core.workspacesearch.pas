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

function LinePreview(const AText: UnicodeString;
  AOffset: Integer): UnicodeString;
var
  First, Stop: Integer;
begin
  First := AOffset;
  while (First > 1) and (AText[First - 1] <> #13) and
    (AText[First - 1] <> #10) do
    Dec(First);
  Stop := AOffset;
  while (Stop <= System.Length(AText)) and (AText[Stop] <> #13) and
    (AText[Stop] <> #10) do
    Inc(Stop);
  while (First < Stop) and ((AText[First] = ' ') or (AText[First] = #9)) do
    Inc(First);
  if Stop - First > SearchPreviewLimit then
    Stop := First + SearchPreviewLimit;
  Result := Copy(AText, First, Stop - First);
end;

function FileNameKey(const APath: string): string;
begin
  if FileNameCaseSensitive then
    Result := APath
  else
    Result := AnsiLowerCase(APath);
end;

function DistinctFiles(const APaths: array of string):
  TTyWorkspaceSearchFiles;
var
  Count, Index: Integer;
  Resolved: string;
  Seen: TStringList;
begin
  Result := nil;
  SetLength(Result, Length(APaths));
  Count := 0;
  Seen := TStringList.Create;
  try
    Seen.UseLocale := False;
    Seen.CaseSensitive := True;
    Seen.Sorted := True;
    for Index := 0 to High(APaths) do
    begin
      Resolved := ExpandFileName(APaths[Index]);
      if (Seen.IndexOf(FileNameKey(Resolved)) >= 0) or
        not FileExists(Resolved) then
        Continue;
      Seen.Add(FileNameKey(Resolved));
      Result[Count] := Resolved;
      Inc(Count);
    end;
  finally
    Seen.Free;
  end;
  SetLength(Result, Count);
end;

function GraphFiles(AGraph: TTyWorkspaceGraph): TTyWorkspaceSearchFiles;
var
  Count, Owner, Used: Integer;

  procedure Take(const APath: string);
  begin
    if Count = Length(Result) then
      SetLength(Result, Count * 2 + 64);
    Result[Count] := APath;
    Inc(Count);
  end;

begin
  Result := nil;
  Count := 0;
  if Assigned(AGraph) then
  begin
    for Owner := 0 to AGraph.ProjectCount - 1 do
      for Used := 0 to AGraph.Projects[Owner].UnitCount - 1 do
        Take(AGraph.Projects[Owner].Units[Used].Path);
    for Owner := 0 to AGraph.PackageCount - 1 do
      for Used := 0 to AGraph.Packages[Owner].FileCount - 1 do
        Take(AGraph.Packages[Owner].Files[Used].Path);
  end;
  SetLength(Result, Count);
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
  Count, Index: Integer;
  Finder: TTyFinder;
  Match: TTyFindMatch;
  Text: UnicodeString;
  Version: QWord;
begin
  Result := Default(TTyWorkspaceSearchReport);
  Result.Files := DistinctFiles(GraphFiles(AGraph));
  if System.Length(ANeedle) = 0 then
    Exit;
  Count := 0;
  Finder := TTyFinder.Create;
  try
    for Index := 0 to High(Result.Files) do
    begin
      if not TryOpenText(Result.Files[Index], AStore, Text, Version) then
        Continue;
      Finder.Text := Text;
      for Match in Finder.FindAll(ANeedle, AOptions) do
      begin
        if Count = Length(Result.Results) then
          SetLength(Result.Results, Count * 2 + 64);
        Result.Results[Count].Path := Result.Files[Index];
        Result.Results[Count].Line := Match.Line;
        Result.Results[Count].Column := Match.Column;
        Result.Results[Count].Length := Match.Length;
        Result.Results[Count].DocumentVersion := Version;
        Result.Results[Count].Preview := LinePreview(Text, Match.Offset);
        Inc(Count);
      end;
    end;
  finally
    Finder.Free;
  end;
  SetLength(Result.Results, Count);
end;

end.
