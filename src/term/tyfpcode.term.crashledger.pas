unit tyfpcode.term.crashledger;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, jsonparser;

const
  TaskCrashLedgerFileName = 'task-crash.json';

type
  TTyTaskCrashEntry = record
    Name: string;
    ProcessId: DWord;
  end;

  TTyTaskCrashEntries = array of TTyTaskCrashEntry;

  TTyTaskCrashLedger = class
  private
    FPath: string;
    function ReadEntries(out AEntries: TTyTaskCrashEntries): Boolean;
    procedure WriteEntries(const AEntries: TTyTaskCrashEntries);
  public
    constructor Create(const APath: string);
    procedure NoteRunning(const AName: string; AProcessId: DWord);
    procedure NoteSettled(const AName: string);
    function LoadUnclean(out AEntries: TTyTaskCrashEntries): Boolean;
    procedure Clear;
    property Path: string read FPath;
  end;

function TaskCrashLedgerPath(const ASidecarPath: string): string;

implementation

function TaskCrashLedgerPath(const ASidecarPath: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFileDir(ASidecarPath)) +
    TaskCrashLedgerFileName;
end;

constructor TTyTaskCrashLedger.Create(const APath: string);
begin
  inherited Create;
  FPath := APath;
end;

function TTyTaskCrashLedger.ReadEntries(
  out AEntries: TTyTaskCrashEntries): Boolean;
var
  Document: TJSONData;
  Entry: TTyTaskCrashEntry;
  Found: TJSONData;
  Index: Integer;
  List: TJSONArray;
  Raw: TFileStream;
  Text: string;
begin
  Result := False;
  SetLength(AEntries, 0);
  if not FileExists(FPath) then
    Exit;
  Raw := TFileStream.Create(FPath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Text, Raw.Size);
    if Raw.Size > 0 then
      Raw.ReadBuffer(Text[1], Raw.Size);
  finally
    Raw.Free;
  end;
  try
    Document := GetJSON(Text);
  except
    Exit;
  end;
  try
    if not (Document is TJSONObject) then
      Exit;
    Found := TJSONObject(Document).Find('runs');
    if not Assigned(Found) or not (Found is TJSONArray) then
      Exit;
    List := TJSONArray(Found);
    for Index := 0 to List.Count - 1 do
    begin
      if not (List.Items[Index] is TJSONObject) then
        Continue;
      Entry.Name := '';
      Entry.ProcessId := 0;
      Found := TJSONObject(List.Items[Index]).Find('name');
      if Assigned(Found) and (Found.JSONType = jtString) then
        Entry.Name := Found.AsString;
      Found := TJSONObject(List.Items[Index]).Find('pid');
      if Assigned(Found) and (Found.JSONType = jtNumber) then
        Entry.ProcessId := DWord(Found.AsInteger);
      if Entry.Name = '' then
        Continue;
      SetLength(AEntries, Length(AEntries) + 1);
      AEntries[High(AEntries)] := Entry;
    end;
    Result := True;
  finally
    Document.Free;
  end;
end;

procedure TTyTaskCrashLedger.WriteEntries(
  const AEntries: TTyTaskCrashEntries);
var
  Directory: string;
  Document: TJSONObject;
  Entry: TJSONObject;
  Index: Integer;
  List: TJSONArray;
  Stream: TFileStream;
  Temporary: string;
begin
  Document := TJSONObject.Create;
  try
    List := TJSONArray.Create;
    for Index := 0 to High(AEntries) do
    begin
      Entry := TJSONObject.Create;
      Entry.Add('name', AEntries[Index].Name);
      Entry.Add('pid', LongInt(AEntries[Index].ProcessId));
      List.Add(Entry);
    end;
    Document.Add('runs', List);
    Directory := ExtractFileDir(FPath);
    if (Directory <> '') and not ForceDirectories(Directory) then
      raise EInOutError.Create('The crash ledger directory is missing');
    Temporary := FPath + '.new';
    Stream := TFileStream.Create(Temporary, fmCreate);
    try
      if Length(Document.AsJSON) > 0 then
        Stream.WriteBuffer(Document.AsJSON[1], Length(Document.AsJSON));
    finally
      Stream.Free;
    end;
    if FileExists(FPath) and not DeleteFile(FPath) then
      raise EInOutError.Create('The crash ledger is busy');
    if not RenameFile(Temporary, FPath) then
      raise EInOutError.Create('The crash ledger is busy');
  finally
    Document.Free;
  end;
end;

procedure TTyTaskCrashLedger.NoteRunning(const AName: string;
  AProcessId: DWord);
var
  Entries: TTyTaskCrashEntries;
  Index: Integer;
begin
  if FPath = '' then
    Exit;
  ReadEntries(Entries);
  for Index := 0 to High(Entries) do
    if SameText(Entries[Index].Name, AName) then
    begin
      Entries[Index].ProcessId := AProcessId;
      WriteEntries(Entries);
      Exit;
    end;
  SetLength(Entries, Length(Entries) + 1);
  Entries[High(Entries)].Name := AName;
  Entries[High(Entries)].ProcessId := AProcessId;
  WriteEntries(Entries);
end;

procedure TTyTaskCrashLedger.NoteSettled(const AName: string);
var
  Entries: TTyTaskCrashEntries;
  Index, Kept: Integer;
begin
  if FPath = '' then
    Exit;
  if not ReadEntries(Entries) then
    Exit;
  Kept := 0;
  for Index := 0 to High(Entries) do
    if not SameText(Entries[Index].Name, AName) then
    begin
      Entries[Kept] := Entries[Index];
      Inc(Kept);
    end;
  SetLength(Entries, Kept);
  if Length(Entries) = 0 then
    Clear
  else
    WriteEntries(Entries);
end;

function TTyTaskCrashLedger.LoadUnclean(
  out AEntries: TTyTaskCrashEntries): Boolean;
begin
  if FPath = '' then
  begin
    SetLength(AEntries, 0);
    Exit(False);
  end;
  Result := ReadEntries(AEntries);
end;

procedure TTyTaskCrashLedger.Clear;
begin
  if (FPath <> '') and FileExists(FPath) then
    DeleteFile(FPath);
end;

end.
