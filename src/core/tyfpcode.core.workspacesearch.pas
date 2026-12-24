unit tyfpcode.core.workspacesearch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.document, tyfpcode.core.encodings, tyfpcode.core.documentstore,
  tyfpcode.core.find, tyfpcode.core.workspacegraph,
  tyfpcode.core.workspaceedit;

const
  SearchHitLimit = 20000;

type
  TTyWorkspaceSearchResult = record
    Path: string;
    Line: Integer;
    Column: Integer;
    Length: Integer;
    DocumentVersion: QWord;
    Preview: UnicodeString;
    Offset: Integer;
    PreviewAt: Integer;
    Found: UnicodeString;
    Becomes: UnicodeString;
  end;

  TTyWorkspaceSearchResults = array of TTyWorkspaceSearchResult;

  TTyWorkspaceSearchFiles = array of string;

  TTyWorkspaceSearchReport = record
    Files: TTyWorkspaceSearchFiles;
    Results: TTyWorkspaceSearchResults;
    Problem: string;
    Cut: Boolean;
    Replaces: Boolean;
  end;

  TTySearchWish = record
    Needle: UnicodeString;
    Options: TTyFindOptions;
    Masks: string;
    Replaces: Boolean;
    Replacement: UnicodeString;
  end;

  TTyOpenDocumentText = record
    Path: string;
    Text: UnicodeString;
    Version: QWord;
  end;

  TTyWorkspaceSearchRequest = record
    Masks: string;
    Needle: UnicodeString;
    OpenDocuments: array of TTyOpenDocumentText;
    Options: TTyFindOptions;
    Replaces: Boolean;
    Replacement: UnicodeString;
    Paths: TTyWorkspaceSearchFiles;
  end;

  TTyStillWanted = function: Boolean of object;

  TTyWorkspaceSearch = class
  public
    class function Request(const ANeedle: UnicodeString;
      AOptions: TTyFindOptions; AGraph: TTyWorkspaceGraph;
      AStore: TTyDocumentStore): TTyWorkspaceSearchRequest;
      static; overload;
    class function Request(const AWish: TTySearchWish;
      AGraph: TTyWorkspaceGraph;
      AStore: TTyDocumentStore): TTyWorkspaceSearchRequest;
      static; overload;
    class function Run(const ARequest: TTyWorkspaceSearchRequest;
      AStillWanted: TTyStillWanted = nil): TTyWorkspaceSearchReport; static;
    class function EditFor(const AReport: TTyWorkspaceSearchReport;
      const AChosen: array of Integer): TTyWorkspaceEdit; static;
  end;

implementation

uses
  tyfpcode.core.filemasks;

const
  SearchPreviewLimit = 200;
  SearchPreviewBefore = 60;

function LinePreview(const AText: UnicodeString; AOffset,
  ALength: Integer; out APlace: Integer): UnicodeString;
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
  while (First < Stop) and (First < AOffset) and
    ((AText[First] = ' ') or (AText[First] = #9)) do
    Inc(First);
  if (Stop - First > SearchPreviewLimit) and
    (AOffset + ALength - First > SearchPreviewLimit) then
    First := AOffset - SearchPreviewBefore;
  if Stop - First > SearchPreviewLimit then
    Stop := First + SearchPreviewLimit;
  APlace := AOffset - First + 1;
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

function GraphFiles(AGraph: TTyWorkspaceGraph;
  AWithForms: Boolean): TTyWorkspaceSearchFiles;
var
  Count, Owner, Used: Integer;

  procedure Take(const APath: string);
  begin
    if Count + 1 >= Length(Result) then
      SetLength(Result, Count * 2 + 64);
    Result[Count] := APath;
    Inc(Count);
    if AWithForms then
    begin
      Result[Count] := ChangeFileExt(APath, '.lfm');
      Inc(Count);
    end;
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

function FittingFiles(const AFiles: TTyWorkspaceSearchFiles;
  const AMasks: string): TTyWorkspaceSearchFiles;
var
  Count: Integer;
  Masks: TTyFileMasks;
  Path: string;
begin
  if Trim(AMasks) = '' then
    Exit(AFiles);
  Result := nil;
  SetLength(Result, Length(AFiles));
  Count := 0;
  Masks := TTyFileMasks.Create(AMasks);
  try
    for Path in AFiles do
      if Masks.Matches(Path) then
      begin
        Result[Count] := Path;
        Inc(Count);
      end;
  finally
    Masks.Free;
  end;
  SetLength(Result, Count);
end;

function TryOpenText(const APath: string;
  const ARequest: TTyWorkspaceSearchRequest; out AText: UnicodeString;
  out AVersion: QWord): Boolean;
var
  Document: TTyDocument;
  Index: Integer;
begin
  Result := False;
  for Index := 0 to High(ARequest.OpenDocuments) do
    if SameFileName(ARequest.OpenDocuments[Index].Path, APath) then
    begin
      AText := ARequest.OpenDocuments[Index].Text;
      AVersion := ARequest.OpenDocuments[Index].Version;
      Exit(True);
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

class function TTyWorkspaceSearch.Request(const ANeedle: UnicodeString;
  AOptions: TTyFindOptions; AGraph: TTyWorkspaceGraph;
  AStore: TTyDocumentStore): TTyWorkspaceSearchRequest;
var
  Wish: TTySearchWish;
begin
  Wish := Default(TTySearchWish);
  Wish.Needle := ANeedle;
  Wish.Options := AOptions;
  Result := Request(Wish, AGraph, AStore);
end;

class function TTyWorkspaceSearch.Request(const AWish: TTySearchWish;
  AGraph: TTyWorkspaceGraph;
  AStore: TTyDocumentStore): TTyWorkspaceSearchRequest;
var
  Index: Integer;
begin
  Result := Default(TTyWorkspaceSearchRequest);
  Result.Needle := AWish.Needle;
  Result.Options := AWish.Options;
  Result.Masks := AWish.Masks;
  Result.Replaces := AWish.Replaces;
  Result.Replacement := AWish.Replacement;
  Result.Paths := GraphFiles(AGraph, Trim(AWish.Masks) <> '');
  if not Assigned(AStore) then
    Exit;
  SetLength(Result.OpenDocuments, AStore.Count);
  for Index := 0 to AStore.Count - 1 do
  begin
    Result.OpenDocuments[Index].Path := AStore[Index].Path;
    Result.OpenDocuments[Index].Text := AStore[Index].Text;
    Result.OpenDocuments[Index].Version := AStore[Index].Version;
  end;
end;

class function TTyWorkspaceSearch.Run(
  const ARequest: TTyWorkspaceSearchRequest;
  AStillWanted: TTyStillWanted): TTyWorkspaceSearchReport;
var
  Count, Index: Integer;
  Finder: TTyFinder;
  Match: TTyFindMatch;
  Text: UnicodeString;
  Version: QWord;
begin
  Result := Default(TTyWorkspaceSearchReport);
  Result.Replaces := ARequest.Replaces;
  Result.Files := FittingFiles(DistinctFiles(ARequest.Paths),
    ARequest.Masks);
  if System.Length(ARequest.Needle) = 0 then
    Exit;
  Result.Problem := PatternProblem(ARequest.Needle, ARequest.Options);
  if Result.Problem <> '' then
    Exit;
  Count := 0;
  Finder := TTyFinder.Create;
  try
    for Index := 0 to High(Result.Files) do
    begin
      if Result.Cut or (Assigned(AStillWanted) and not AStillWanted()) then
        Break;
      if not TryOpenText(Result.Files[Index], ARequest, Text, Version) then
        Continue;
      Finder.Text := Text;
      for Match in Finder.FindAll(ARequest.Needle, ARequest.Options) do
      begin
        Result.Cut := Count = SearchHitLimit;
        if Result.Cut then
          Break;
        if Count = Length(Result.Results) then
          SetLength(Result.Results, Count * 2 + 64);
        Result.Results[Count].Path := Result.Files[Index];
        Result.Results[Count].Line := Match.Line;
        Result.Results[Count].Column := Match.Column;
        Result.Results[Count].Length := Match.Length;
        Result.Results[Count].DocumentVersion := Version;
        Result.Results[Count].Offset := Match.Offset;
        Result.Results[Count].Found := Copy(Text, Match.Offset,
          Match.Length);
        Result.Results[Count].Preview := LinePreview(Text, Match.Offset,
          Match.Length, Result.Results[Count].PreviewAt);
        if ARequest.Replaces then
          Result.Results[Count].Becomes := Finder.ReplacementFor(Match,
            ARequest.Needle, ARequest.Replacement, ARequest.Options);
        Inc(Count);
      end;
      Result.Cut := Result.Cut or Finder.Stopped;
    end;
  finally
    Finder.Free;
  end;
  SetLength(Result.Results, Count);
end;

class function TTyWorkspaceSearch.EditFor(
  const AReport: TTyWorkspaceSearchReport;
  const AChosen: array of Integer): TTyWorkspaceEdit;
var
  Hit, Last: Integer;
  Span: TTyWorkspaceSpanEdit;
begin
  Result := Default(TTyWorkspaceEdit);
  for Hit in AChosen do
  begin
    Last := High(Result.Files);
    if (Last < 0) or (Result.Files[Last].Path <>
      AReport.Results[Hit].Path) then
    begin
      Inc(Last);
      SetLength(Result.Files, Last + 1);
      Result.Files[Last].Path := AReport.Results[Hit].Path;
      Result.Files[Last].BaseVersion :=
        AReport.Results[Hit].DocumentVersion;
    end;
    Span.Offset := AReport.Results[Hit].Offset;
    Span.Length := AReport.Results[Hit].Length;
    Span.ExpectedText := AReport.Results[Hit].Found;
    Span.Replacement := AReport.Results[Hit].Becomes;
    Insert(Span, Result.Files[Last].Spans, Length(Result.Files[Last].Spans));
  end;
end;

end.
