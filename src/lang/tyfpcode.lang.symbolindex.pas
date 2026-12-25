unit tyfpcode.lang.symbolindex;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.backgroundjob, tyfpcode.lang.symbolscan;

const
  SymbolLimit = 100;
  DocumentRestMs = QWord(400);

type
  TTyUnitSource = record
    Folder: string;
    Files: string;
    Includes: string;
  end;

  TTyUnitSources = array of TTyUnitSource;

  TTyFoundSymbol = record
    Name: string;
    Owner: string;
    UnitName: string;
    Path: string;
    Kind: TTySymbolKind;
    Line: Integer;
    Column: Integer;
  end;

  TTyFoundSymbols = array of TTyFoundSymbol;

  TTyUnitOffer = record
    Name: string;
    Path: string;
    Declares: Boolean;
  end;

  TTyUnitOffers = array of TTyUnitOffer;

  TTyIndexedUnit = record
    Path: string;
    Stamp: string;
    Scanned: TTyScannedUnit;
  end;

  TTyIndexedUnits = array of TTyIndexedUnit;

  TTyLibraryUnit = record
    Path: string;
    Name: string;
    Declared: string;
    Used: string;
    Stamp: string;
  end;

  TTyLibraryUnits = array of TTyLibraryUnit;

  TTyClassPlace = record
    Name: string;
    UnitName: string;
  end;

  TTyClassPlaces = array of TTyClassPlace;

  TTyClassProperties = record
    Name: string;
    Properties: TTyScannedProperties;
  end;

  TTyClassesProperties = array of TTyClassProperties;

  TTyIndexedDocument = record
    Path: string;
    Text: UnicodeString;
    Seen: Boolean;
    Since: QWord;
    Asked: Boolean;
    Known: Boolean;
    Scanned: TTyScannedUnit;
  end;

  TTySymbolIndex = class
  private
    FCacheFile: string;
    FDocumentJobs: TTyBackgroundJobs;
    FDocuments: array of TTyIndexedDocument;
    FLibrary: TTyLibraryUnits;
    FLibraryJobs: TTyBackgroundJobs;
    FLibraryKnown: Boolean;
    FLibrarySources: TTyUnitSources;
    FPropertyJobs: TTyBackgroundJobs;
    FRead: Integer;
    FRevision: QWord;
    FShadowed: array of Boolean;
    FUnits: TTyIndexedUnits;
    FWorkspaceJobs: TTyBackgroundJobs;
    FWorkspaceSources: TTyUnitSources;
    function IndexOfDocument(const APath: string): Integer;
    procedure AskForDocuments;
    procedure NoteChange;
    procedure TakeDocument;
    procedure TakeLibrary;
    procedure TakeWorkspace;
  public
    constructor Create(const ACacheFile: string);
    destructor Destroy; override;
    procedure SetWorkspace(const ASources: TTyUnitSources);
    procedure RefreshWorkspace;
    procedure SetLibrary(const ASources: TTyUnitSources);
    procedure BeginDocuments;
    procedure NoteDocument(const APath: string; const AText: UnicodeString);
    procedure EndDocuments;
    procedure Poll;
    function Find(const AQuery: string;
      ALimit: Integer = SymbolLimit): TTyFoundSymbols;
    function UnitsDeclaring(const AName: string): TTyUnitOffers;
    function UnitsMatching(const ATyped: string;
      ALimit: Integer = SymbolLimit): TTyUnitOffers;
    function UsedBy(const APath: string): TStringArray;
    function DeclaredIn(const APath, AOwner: string): TTyScannedSymbols;
    function UnitNameOf(const APath: string): string;
    function TryPathOfUnit(const AName: string; out APath: string;
      out AIncludes: string): Boolean;
    procedure AskProperties(const AClasses: TTyClassPlaces);
    function TakeProperties(out AProperties: TTyClassesProperties): Boolean;
    function PropertiesPending: Boolean;
    function IsReading: Boolean;
    function LibraryIsReading: Boolean;
    property LibraryKnown: Boolean read FLibraryKnown;
    property ReadCount: Integer read FRead;
    property Revision: QWord read FRevision;
  end;

function UnitSource(const AFolder, AFiles, AIncludes: string): TTyUnitSource;
function ReadSource(const APath: string; out AText: UnicodeString): Boolean;

implementation

uses
  tyfpcode.core.encodings, tyfpcode.lang.match;

const
  CacheHeader = 'tyfpcode-units 1';
  NameMark = #10;
  FieldMark = #9;

type
  TTyFolderFiles = class
  private
    FNames: TStringList;
    FStamps: TStringList;
  public
    constructor Create(const AFolder: string);
    destructor Destroy; override;
  end;

  TTyFolderReader = class
  private
    FFolders: TStringList;
    FIncludes: TStringArray;
    FUnitFolder: string;
    function FilesOf(const AFolder: string): TTyFolderFiles;
  public
    constructor Create;
    destructor Destroy; override;
    function StampOf(const APath: string): string;
    function StampWith(const APath: string;
      const AIncluded: TStringArray): string;
    procedure SetUnit(const APath: string; const AIncludes: TStringArray);
    function ReadInclude(const AName: string; out APath: string;
      out AText: UnicodeString): Boolean;
    function ReadUnit(const APath: string; const AIncludes: TStringArray;
      AInterfaceOnly: Boolean): TTyScannedUnit;
    function PathsOf(const ASource: TTyUnitSource): TStringArray;
  end;

  TTyWorkspaceJob = class(TTyJob)
  public
    Known: TTyIndexedUnits;
    Read: Integer;
    Sources: TTyUnitSources;
    Units: TTyIndexedUnits;
    procedure Run; override;
  end;

  TTyLibraryJob = class(TTyJob)
  private
    FChanged: Boolean;
    FKnown: TStringList;
    FOld: TTyLibraryUnits;
    function KeepUnits: Integer;
    procedure LoadCache;
    procedure NameThemWell;
    procedure SaveCache;
    procedure SortByName;
  public
    CacheFile: string;
    Read: Integer;
    Sources: TTyUnitSources;
    Units: TTyLibraryUnits;
    procedure Run; override;
  end;

  TTyDocumentJob = class(TTyJob)
  public
    Path: string;
    Includes: string;
    Scanned: TTyScannedUnit;
    Text: UnicodeString;
    procedure Run; override;
  end;

  TTyPropertyJob = class(TTyJob)
  public
    Classes_: TTyClassPlaces;
    Includes: TStringArray;
    Paths: TStringArray;
    Properties: TTyClassesProperties;
    procedure Run; override;
  end;

  TTyRankedSymbol = record
    Score: Integer;
    UnitAt: Integer;
    SymbolAt: Integer;
  end;

  TTyRankedSymbols = array of TTyRankedSymbol;

function UnitSource(const AFolder, AFiles, AIncludes: string): TTyUnitSource;
begin
  Result.Folder := AFolder;
  Result.Files := AFiles;
  Result.Includes := AIncludes;
end;

function SplitPaths(const AText: string): TStringArray;
begin
  if AText = '' then
    Exit(nil);
  Result := AText.Split([';'], TStringSplitOptions.ExcludeEmpty);
end;

function IsUnitFile(const AName: string): Boolean;
var
  Extension: string;
begin
  Extension := LowerCase(ExtractFileExt(AName));
  Result := (Extension = '.pas') or (Extension = '.pp') or
    (Extension = '.p') or (Extension = '.lpr') or (Extension = '.dpr');
end;

function ReadSource(const APath: string; out AText: UnicodeString): Boolean;
var
  Bytes: RawByteString;
  Stream: TFileStream;
begin
  Result := False;
  AText := '';
  Bytes := '';
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Bytes, Stream.Size);
      if Bytes <> '' then
        Stream.ReadBuffer(Bytes[1], Length(Bytes));
    finally
      Stream.Free;
    end;
  except
    on EStreamError do
      Exit;
  end;
  Result := TryDecodeText(Bytes, DetectCoding(Bytes, FallbackCodePage),
    AText);
end;

constructor TTyFolderFiles.Create(const AFolder: string);
var
  Info: TSearchRec;
begin
  inherited Create;
  FNames := TStringList.Create;
  FStamps := TStringList.Create;
  FNames.CaseSensitive := True;
  FNames.UseLocale := False;
  FNames.Sorted := True;
  if FindFirst(IncludeTrailingPathDelimiter(AFolder) + AllFilesMask,
    faAnyFile, Info) <> 0 then
    Exit;
  repeat
    if (Info.Attr and faDirectory) = 0 then
    begin
      FStamps.Add(IntToStr(Info.Size) + ':' + IntToStr(Info.Time));
      FNames.AddObject(LowerCase(Info.Name),
        TObject(PtrInt(FStamps.Count - 1)));
    end;
  until FindNext(Info) <> 0;
  FindClose(Info);
end;

destructor TTyFolderFiles.Destroy;
begin
  FStamps.Free;
  FNames.Free;
  inherited Destroy;
end;

constructor TTyFolderReader.Create;
begin
  inherited Create;
  FFolders := TStringList.Create;
  FFolders.OwnsObjects := True;
  FFolders.CaseSensitive := True;
  FFolders.UseLocale := False;
  FFolders.Sorted := True;
end;

destructor TTyFolderReader.Destroy;
begin
  FFolders.Free;
  inherited Destroy;
end;

function TTyFolderReader.FilesOf(const AFolder: string): TTyFolderFiles;
var
  At: Integer;
  Key: string;
begin
  Key := LowerCase(ExcludeTrailingPathDelimiter(AFolder));
  if not FFolders.Find(Key, At) then
    At := FFolders.AddObject(Key, TTyFolderFiles.Create(AFolder));
  Result := TTyFolderFiles(FFolders.Objects[At]);
end;

function TTyFolderReader.StampOf(const APath: string): string;
var
  At: Integer;
  Files: TTyFolderFiles;
begin
  Files := FilesOf(ExtractFileDir(APath));
  if Files.FNames.Find(LowerCase(ExtractFileName(APath)), At) then
    Result := Files.FStamps[PtrInt(Files.FNames.Objects[At])]
  else
    Result := '';
end;

function TTyFolderReader.StampWith(const APath: string;
  const AIncluded: TStringArray): string;
var
  Part: string;
begin
  Result := StampOf(APath);
  for Part in AIncluded do
    Result := Result + ',' + StampOf(Part);
end;

procedure TTyFolderReader.SetUnit(const APath: string;
  const AIncludes: TStringArray);
begin
  FUnitFolder := ExtractFileDir(APath);
  FIncludes := AIncludes;
end;

function TTyFolderReader.ReadInclude(const AName: string;
  out APath: string; out AText: UnicodeString): Boolean;

  function Try_(const AFolder, AFile: string): Boolean;
  var
    Path: string;
  begin
    Path := ExpandFileName(IncludeTrailingPathDelimiter(AFolder) + AFile);
    Result := StampOf(Path) <> '';
    if Result then
      APath := Path;
  end;

  function InFolder(const AFolder, AFile: string): Boolean;
  begin
    Result := (AFolder <> '') and (Try_(AFolder, AFile) or
      ((ExtractFileExt(AFile) = '') and (Try_(AFolder, AFile + '.inc') or
      Try_(AFolder, AFile + '.pp') or Try_(AFolder, AFile + '.pas'))));
  end;

var
  Folder, Name: string;
begin
  APath := '';
  AText := '';
  Name := SetDirSeparators(AName);
  Result := InFolder(FUnitFolder, Name);
  if not Result then
    for Folder in FIncludes do
      if InFolder(Folder, Name) then
      begin
        Result := True;
        Break;
      end;
  Result := Result and ReadSource(APath, AText);
end;

function TTyFolderReader.ReadUnit(const APath: string;
  const AIncludes: TStringArray; AInterfaceOnly: Boolean): TTyScannedUnit;
var
  Text: UnicodeString;
begin
  Result := Default(TTyScannedUnit);
  SetUnit(APath, AIncludes);
  if ReadSource(APath, Text) then
    Result := ScanSymbols(Text, AInterfaceOnly, @ReadInclude);
end;

function TTyFolderReader.PathsOf(
  const ASource: TTyUnitSource): TStringArray;
var
  Files: TTyFolderFiles;
  Folder, Name: string;
  Index, Used: Integer;
begin
  Folder := '';
  if ASource.Folder <> '' then
    Folder := IncludeTrailingPathDelimiter(ASource.Folder);
  if ASource.Files <> '' then
  begin
    Result := SplitPaths(ASource.Files);
    for Index := 0 to High(Result) do
      Result[Index] := Folder + Result[Index];
    Exit;
  end;
  Result := nil;
  if Folder = '' then
    Exit;
  Files := FilesOf(Folder);
  SetLength(Result, Files.FNames.Count);
  Used := 0;
  for Name in Files.FNames do
    if IsUnitFile(Name) then
    begin
      Result[Used] := Folder + Name;
      Inc(Used);
    end;
  SetLength(Result, Used);
end;

function NewPathSet: TStringList;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := True;
  Result.UseLocale := False;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;
end;

procedure TTyWorkspaceJob.Run;
var
  At, Count: Integer;
  Folders: TTyFolderReader;
  Includes: TStringArray;
  Index: Integer;
  Old, Seen: TStringList;
  Path, Stamp: string;
  Source: TTyUnitSource;
begin
  Count := 0;
  Folders := TTyFolderReader.Create;
  Old := NewPathSet;
  Seen := NewPathSet;
  try
    for Index := 0 to High(Known) do
      Old.AddObject(LowerCase(Known[Index].Path), TObject(PtrInt(Index)));
    for Source in Sources do
    begin
      Includes := SplitPaths(Source.Includes);
      for Path in Folders.PathsOf(Source) do
      begin
        if not StillWanted then
          Exit;
        if Seen.IndexOf(LowerCase(Path)) >= 0 then
          Continue;
        Seen.Add(LowerCase(Path));
        Stamp := Folders.StampOf(Path);
        if Stamp = '' then
          Continue;
        if Count = Length(Units) then
          SetLength(Units, Count * 2 + 64);
        if Old.Find(LowerCase(Path), At) then
        begin
          At := PtrInt(Old.Objects[At]);
          if Known[At].Stamp = Folders.StampWith(Path,
            Known[At].Scanned.Includes) then
          begin
            Units[Count] := Known[At];
            Inc(Count);
            Continue;
          end;
        end;
        Units[Count].Path := Path;
        Units[Count].Scanned := Folders.ReadUnit(Path, Includes, False);
        Units[Count].Stamp := Folders.StampWith(Path,
          Units[Count].Scanned.Includes);
        Inc(Count);
        Inc(Read);
      end;
    end;
  finally
    SetLength(Units, Count);
    Seen.Free;
    Old.Free;
    Folders.Free;
  end;
end;

function DeclaredNames(const AScanned: TTyScannedUnit): string;
var
  Length_, Place: Integer;
  Symbol: TTyScannedSymbol;
begin
  Length_ := 1;
  for Symbol in AScanned.Symbols do
    if Symbol.InInterface and (Symbol.Owner = '') and
      (Symbol.Kind <> sykUnit) then
      Inc(Length_, Length(Symbol.Name) + 1);
  SetLength(Result, Length_);
  Result[1] := NameMark;
  Place := 2;
  for Symbol in AScanned.Symbols do
    if Symbol.InInterface and (Symbol.Owner = '') and
      (Symbol.Kind <> sykUnit) then
    begin
      Move(LowerCase(Symbol.Name)[1], Result[Place], Length(Symbol.Name));
      Inc(Place, Length(Symbol.Name) + 1);
      Result[Place - 1] := NameMark;
    end;
end;

procedure TTyLibraryJob.LoadCache;
var
  Count, First, Last: Integer;
  Part: TStringArray;
  Stream: TStringStream;
  Text: string;
begin
  if (CacheFile = '') or not FileExists(CacheFile) then
    Exit;
  Stream := TStringStream.Create('');
  try
    try
      Stream.LoadFromFile(CacheFile);
      Text := Stream.DataString;
    except
      on EStreamError do
        Exit;
    end;
  finally
    Stream.Free;
  end;
  First := Pos(#13, Text);
  if (First = 0) or (Copy(Text, 1, First - 1) <> CacheHeader) then
    Exit;
  Count := 0;
  Inc(First);
  while First <= Length(Text) do
  begin
    Last := First;
    while (Last <= Length(Text)) and (Text[Last] <> #13) do
      Inc(Last);
    Part := Copy(Text, First, Last - First).Split([FieldMark]);
    First := Last + 1;
    if Length(Part) <> 5 then
      Continue;
    if Count = Length(FOld) then
      SetLength(FOld, Count * 2 + 256);
    FOld[Count].Path := Part[0];
    FOld[Count].Stamp := Part[1];
    FOld[Count].Name := Part[2];
    FOld[Count].Used := Part[3];
    FOld[Count].Declared := Part[4];
    FKnown.AddObject(LowerCase(Part[0]), TObject(PtrInt(Count)));
    Inc(Count);
  end;
  SetLength(FOld, Count);
end;

procedure TTyLibraryJob.SaveCache;
var
  Old: TTyLibraryUnit;
  Stream: TFileStream;
  Temporary: string;

  procedure Put(const AText: string);
  begin
    if AText <> '' then
      Stream.WriteBuffer(AText[1], Length(AText));
  end;

  procedure PutUnit(const AUnit: TTyLibraryUnit);
  begin
    Put(AUnit.Path + FieldMark + AUnit.Stamp + FieldMark + AUnit.Name +
      FieldMark + AUnit.Used + FieldMark);
    Put(AUnit.Declared);
    Put(#13);
  end;

var
  Fresh: TStringList;
  Kept: TTyLibraryUnit;
begin
  if (CacheFile = '') or not FChanged then
    Exit;
  Temporary := CacheFile + '.' + IntToStr(GetProcessID) + '.new';
  Fresh := NewPathSet;
  try
    try
      ForceDirectories(ExtractFileDir(CacheFile));
      Stream := TFileStream.Create(Temporary, fmCreate);
      try
        Put(CacheHeader + #13);
        for Kept in Units do
        begin
          Fresh.Add(LowerCase(Kept.Path));
          PutUnit(Kept);
        end;
        for Old in FOld do
          if (Fresh.IndexOf(LowerCase(Old.Path)) < 0) and
            FileExists(Old.Path) then
            PutUnit(Old);
      finally
        Stream.Free;
      end;
      if FileExists(CacheFile) then
        SysUtils.DeleteFile(CacheFile);
      if not RenameFile(Temporary, CacheFile) then
        SysUtils.DeleteFile(Temporary);
    except
      on EStreamError do
        SysUtils.DeleteFile(Temporary);
    end;
  finally
    Fresh.Free;
  end;
end;

function TTyLibraryJob.KeepUnits: Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(Units) do
    if Units[Index].Name <> '' then
    begin
      if Result < Index then
        Units[Result] := Units[Index];
      Inc(Result);
    end;
  SetLength(Units, Result);
end;

procedure TTyLibraryJob.NameThemWell;
var
  At, Index: Integer;
  Name: string;
  Spelled: TStringList;
begin
  Spelled := NewPathSet;
  try
    for Index := 0 to High(Units) do
      for Name in Units[Index].Used.Split([' '],
        TStringSplitOptions.ExcludeEmpty) do
        if (Name <> LowerCase(Name)) and (Name <> UpperCase(Name)) and
          not Spelled.Find(LowerCase(Name) + '=' + Name, At) then
          Spelled.Add(LowerCase(Name) + '=' + Name)
        else if Name <> LowerCase(Name) then
          if Spelled.Find(LowerCase(Name) + '=' + Name, At) then
            Spelled.Objects[At] := TObject(PtrInt(Spelled.Objects[At]) + 1);
    for Index := 0 to High(Units) do
      if Units[Index].Name = LowerCase(Units[Index].Name) then
      begin
        Spelled.Find(Units[Index].Name + '=', At);
        Name := '';
        while (At < Spelled.Count) and (Copy(Spelled[At], 1,
          Length(Units[Index].Name) + 1) = Units[Index].Name + '=') do
        begin
          if (Name = '') or (PtrInt(Spelled.Objects[At]) >
            PtrInt(Spelled.Objects[Spelled.IndexOf(Units[Index].Name + '=' +
            Name)])) then
            Name := Copy(Spelled[At], Length(Units[Index].Name) + 2, MaxInt);
          Inc(At);
        end;
        if Name <> '' then
          Units[Index].Name := Name;
      end;
  finally
    Spelled.Free;
  end;
end;

procedure TTyLibraryJob.SortByName;
var
  Index: Integer;
  Sorted: TTyLibraryUnits;
  Names: TStringList;
begin
  Names := TStringList.Create;
  try
    Names.UseLocale := False;
    for Index := 0 to High(Units) do
      Names.AddObject(LowerCase(Units[Index].Name), TObject(PtrInt(Index)));
    Names.Sort;
    Sorted := nil;
    SetLength(Sorted, Length(Units));
    for Index := 0 to High(Units) do
      Sorted[Index] := Units[PtrInt(Names.Objects[Index])];
    Units := Sorted;
  finally
    Names.Free;
  end;
end;

procedure TTyLibraryJob.Run;
var
  At, Count: Integer;
  Folders: TTyFolderReader;
  Includes: TStringArray;
  Path, Stamp: string;
  Scanned: TTyScannedUnit;
  Seen: TStringList;
  Source: TTyUnitSource;
begin
  Count := 0;
  Folders := TTyFolderReader.Create;
  FKnown := NewPathSet;
  Seen := NewPathSet;
  try
    LoadCache;
    for Source in Sources do
    begin
      Includes := SplitPaths(Source.Includes);
      for Path in Folders.PathsOf(Source) do
      begin
        if not StillWanted then
          Exit;
        if Seen.IndexOf(LowerCase(Path)) >= 0 then
          Continue;
        Seen.Add(LowerCase(Path));
        Stamp := Folders.StampOf(Path);
        if Stamp = '' then
          Continue;
        if Count = Length(Units) then
          SetLength(Units, Count * 2 + 256);
        if FKnown.Find(LowerCase(Path), At) and
          (FOld[PtrInt(FKnown.Objects[At])].Stamp = Stamp) then
        begin
          Units[Count] := FOld[PtrInt(FKnown.Objects[At])];
          Inc(Count);
          Continue;
        end;
        Scanned := Folders.ReadUnit(Path, Includes, True);
        FChanged := True;
        Inc(Read);
        Units[Count].Path := Path;
        Units[Count].Stamp := Stamp;
        Units[Count].Name := '';
        Units[Count].Used := '';
        Units[Count].Declared := '';
        if Scanned.IsUnit then
        begin
          Units[Count].Name := Scanned.UnitName;
          Units[Count].Used := string.Join(' ', Scanned.UsedUnits);
          Units[Count].Declared := DeclaredNames(Scanned);
        end;
        Inc(Count);
      end;
    end;
    SetLength(Units, Count);
    SaveCache;
    Count := KeepUnits;
    NameThemWell;
    SortByName;
  finally
    SetLength(Units, Count);
    Seen.Free;
    FKnown.Free;
    Folders.Free;
  end;
end;

procedure TTyDocumentJob.Run;
var
  Folders: TTyFolderReader;
begin
  Folders := TTyFolderReader.Create;
  try
    Folders.SetUnit(Path, SplitPaths(Includes));
    Scanned := ScanSymbols(Text, False, @Folders.ReadInclude);
  finally
    Folders.Free;
  end;
end;

constructor TTySymbolIndex.Create(const ACacheFile: string);
begin
  inherited Create;
  FCacheFile := ACacheFile;
  FWorkspaceJobs := TTyBackgroundJobs.Create;
  FDocumentJobs := TTyBackgroundJobs.Create;
  FLibraryJobs := TTyBackgroundJobs.Create(True);
  FPropertyJobs := TTyBackgroundJobs.Create;
end;

destructor TTySymbolIndex.Destroy;
begin
  FPropertyJobs.Free;
  FLibraryJobs.Free;
  FDocumentJobs.Free;
  FWorkspaceJobs.Free;
  inherited Destroy;
end;

procedure TTySymbolIndex.SetWorkspace(const ASources: TTyUnitSources);
begin
  FWorkspaceSources := ASources;
  RefreshWorkspace;
end;

procedure TTySymbolIndex.RefreshWorkspace;
var
  Job: TTyWorkspaceJob;
begin
  Job := TTyWorkspaceJob.Create;
  Job.Sources := FWorkspaceSources;
  Job.Known := FUnits;
  FWorkspaceJobs.Start(Job);
end;

procedure TTySymbolIndex.SetLibrary(const ASources: TTyUnitSources);
var
  Job: TTyLibraryJob;
begin
  FLibrarySources := ASources;
  Job := TTyLibraryJob.Create;
  Job.Sources := ASources;
  Job.CacheFile := FCacheFile;
  FLibraryJobs.Start(Job);
end;

function TTySymbolIndex.IndexOfDocument(const APath: string): Integer;
begin
  for Result := 0 to High(FDocuments) do
    if SameText(FDocuments[Result].Path, APath) then
      Exit;
  Result := -1;
end;

procedure TTySymbolIndex.BeginDocuments;
var
  Index: Integer;
begin
  for Index := 0 to High(FDocuments) do
    FDocuments[Index].Seen := False;
end;

procedure TTySymbolIndex.NoteDocument(const APath: string;
  const AText: UnicodeString);
var
  At: Integer;
begin
  At := IndexOfDocument(APath);
  if At < 0 then
  begin
    At := Length(FDocuments);
    SetLength(FDocuments, At + 1);
    FDocuments[At].Path := APath;
    FDocuments[At].Text := AText;
    FDocuments[At].Since := 0;
  end
  else if Pointer(FDocuments[At].Text) <> Pointer(AText) then
  begin
    FDocuments[At].Text := AText;
    FDocuments[At].Since := GetTickCount64;
    FDocuments[At].Asked := False;
  end;
  FDocuments[At].Seen := True;
end;

procedure TTySymbolIndex.EndDocuments;
var
  Index, Kept: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FDocuments) do
    if FDocuments[Index].Seen then
    begin
      if Kept < Index then
        FDocuments[Kept] := FDocuments[Index];
      Inc(Kept);
    end;
  if Kept < Length(FDocuments) then
  begin
    SetLength(FDocuments, Kept);
    NoteChange;
  end;
  AskForDocuments;
end;

procedure TTySymbolIndex.AskForDocuments;
var
  Index: Integer;
  Job: TTyDocumentJob;
begin
  if FDocumentJobs.Pending then
    Exit;
  for Index := 0 to High(FDocuments) do
    if not FDocuments[Index].Asked and
      (GetTickCount64 - FDocuments[Index].Since >= DocumentRestMs) then
    begin
      FDocuments[Index].Asked := True;
      Job := TTyDocumentJob.Create;
      Job.Path := FDocuments[Index].Path;
      Job.Text := FDocuments[Index].Text;
      if Length(FWorkspaceSources) > 0 then
        Job.Includes := FWorkspaceSources[0].Includes;
      FDocumentJobs.Start(Job);
      Exit;
    end;
end;

procedure TTySymbolIndex.NoteChange;
var
  Index: Integer;
begin
  Inc(FRevision);
  SetLength(FShadowed, Length(FUnits));
  for Index := 0 to High(FUnits) do
    FShadowed[Index] := False;
  for Index := 0 to High(FUnits) do
    if IndexOfDocument(FUnits[Index].Path) >= 0 then
      FShadowed[Index] := FDocuments[IndexOfDocument(
        FUnits[Index].Path)].Known;
end;

procedure TTySymbolIndex.TakeDocument;
var
  At: Integer;
  Job: TTyJob;
begin
  if not FDocumentJobs.TryTake(Job) then
    Exit;
  At := IndexOfDocument(TTyDocumentJob(Job).Path);
  if At >= 0 then
  begin
    FDocuments[At].Scanned := TTyDocumentJob(Job).Scanned;
    FDocuments[At].Known := True;
    NoteChange;
  end;
  Job.Free;
end;

procedure TTySymbolIndex.TakeWorkspace;
var
  Job: TTyJob;
begin
  if not FWorkspaceJobs.TryTake(Job) then
    Exit;
  FUnits := TTyWorkspaceJob(Job).Units;
  Inc(FRead, TTyWorkspaceJob(Job).Read);
  Job.Free;
  NoteChange;
end;

procedure TTySymbolIndex.TakeLibrary;
var
  Job: TTyJob;
begin
  if not FLibraryJobs.TryTake(Job) then
    Exit;
  FLibrary := TTyLibraryJob(Job).Units;
  Inc(FRead, TTyLibraryJob(Job).Read);
  FLibraryKnown := True;
  Job.Free;
  NoteChange;
end;

procedure TTySymbolIndex.Poll;
begin
  TakeWorkspace;
  TakeDocument;
  TakeLibrary;
end;

function TTySymbolIndex.IsReading: Boolean;
begin
  Result := FWorkspaceJobs.Pending or FDocumentJobs.Pending;
end;

function TTySymbolIndex.LibraryIsReading: Boolean;
begin
  Result := FLibraryJobs.Pending;
end;

function ComesBefore(const ALeft, ARight: TTyRankedSymbol): Boolean; inline;
begin
  Result := (ALeft.Score < ARight.Score) or
    ((ALeft.Score = ARight.Score) and ((ALeft.UnitAt < ARight.UnitAt) or
    ((ALeft.UnitAt = ARight.UnitAt) and
    (ALeft.SymbolAt < ARight.SymbolAt))));
end;

procedure SortRanked(var AItems: TTyRankedSymbols; AFirst, ALast: Integer);
var
  Left, Right: Integer;
  Middle, Swap: TTyRankedSymbol;
begin
  while AFirst < ALast do
  begin
    Left := AFirst;
    Right := ALast;
    Middle := AItems[(AFirst + ALast) div 2];
    repeat
      while ComesBefore(AItems[Left], Middle) do
        Inc(Left);
      while ComesBefore(Middle, AItems[Right]) do
        Dec(Right);
      if Left <= Right then
      begin
        Swap := AItems[Left];
        AItems[Left] := AItems[Right];
        AItems[Right] := Swap;
        Inc(Left);
        Dec(Right);
      end;
    until Left > Right;
    if Right - AFirst < ALast - Left then
    begin
      SortRanked(AItems, AFirst, Right);
      AFirst := Left;
    end
    else
    begin
      SortRanked(AItems, Left, ALast);
      ALast := Right;
    end;
  end;
end;

function ScoreOf(const AText, ATyped: string): Integer;
begin
  Result := -1;
  case MatchOf(AText, ATyped) of
    tmkStart: Result := 0;
    tmkHumps: Result := 1000;
    tmkMiddle: Result := 2000;
  else
    Exit;
  end;
  Inc(Result, Length(AText));
end;

function TTySymbolIndex.Find(const AQuery: string;
  ALimit: Integer): TTyFoundSymbols;
var
  Count, Dot: Integer;
  OwnerPart, NamePart: string;
  Ranked: TTyRankedSymbols;

  procedure Look(const AScanned: TTyScannedUnit; AUnitAt: Integer);
  var
    Index, Score: Integer;
    Owner: string;
  begin
    for Index := 0 to High(AScanned.Symbols) do
    begin
      if OwnerPart <> '' then
      begin
        Owner := AScanned.Symbols[Index].Owner;
        if Owner = '' then
          Owner := AScanned.UnitName;
        if (AScanned.Symbols[Index].Kind = sykUnit) or
          (MatchOf(Owner, OwnerPart) = tmkNone) then
          Continue;
      end;
      Score := ScoreOf(AScanned.Symbols[Index].Name, NamePart);
      if Score < 0 then
        Continue;
      if Count = Length(Ranked) then
        SetLength(Ranked, Count * 2 + 256);
      Ranked[Count].Score := Score;
      Ranked[Count].UnitAt := AUnitAt;
      Ranked[Count].SymbolAt := Index;
      Inc(Count);
    end;
  end;

var
  Index, UnitAt: Integer;
  Path: string;
  Scanned: TTyScannedUnit;
  Symbol: TTyScannedSymbol;
begin
  Result := nil;
  Ranked := nil;
  Count := 0;
  NamePart := Trim(AQuery);
  if NamePart = '' then
    Exit;
  Dot := LastDelimiter('.', NamePart);
  OwnerPart := Copy(NamePart, 1, Dot - 1);
  NamePart := Copy(NamePart, Dot + 1, MaxInt);
  for Index := 0 to High(FDocuments) do
    if FDocuments[Index].Known then
      Look(FDocuments[Index].Scanned, Index - Length(FDocuments));
  for Index := 0 to High(FUnits) do
    if not FShadowed[Index] then
      Look(FUnits[Index].Scanned, Index);
  SortRanked(Ranked, 0, Count - 1);
  if Count > ALimit then
    Count := ALimit;
  SetLength(Result, Count);
  for Index := 0 to Count - 1 do
  begin
    UnitAt := Ranked[Index].UnitAt;
    if UnitAt < 0 then
    begin
      Scanned := FDocuments[UnitAt + Length(FDocuments)].Scanned;
      Path := FDocuments[UnitAt + Length(FDocuments)].Path;
    end
    else
    begin
      Scanned := FUnits[UnitAt].Scanned;
      Path := FUnits[UnitAt].Path;
    end;
    Symbol := Scanned.Symbols[Ranked[Index].SymbolAt];
    if Symbol.Source > 0 then
      Path := Scanned.Includes[Symbol.Source - 1];
    Result[Index].Name := Symbol.Name;
    Result[Index].Owner := Symbol.Owner;
    Result[Index].UnitName := Scanned.UnitName;
    Result[Index].Path := Path;
    Result[Index].Kind := Symbol.Kind;
    Result[Index].Line := Symbol.Line;
    Result[Index].Column := Symbol.Column;
  end;
end;

function DeclaresIt(const AScanned: TTyScannedUnit;
  const AName: string): Boolean;
var
  Symbol: TTyScannedSymbol;
begin
  if AScanned.IsUnit then
    for Symbol in AScanned.Symbols do
      if Symbol.InInterface and (Symbol.Owner = '') and
        (Symbol.Kind <> sykUnit) and SameText(Symbol.Name, AName) then
        Exit(True);
  Result := False;
end;

procedure AddOffer(var AOffers: TTyUnitOffers; const AName, APath: string;
  ADeclares: Boolean);
var
  Index: Integer;
begin
  for Index := 0 to High(AOffers) do
    if SameText(AOffers[Index].Name, AName) then
      Exit;
  SetLength(AOffers, Length(AOffers) + 1);
  AOffers[High(AOffers)].Name := AName;
  AOffers[High(AOffers)].Path := APath;
  AOffers[High(AOffers)].Declares := ADeclares;
end;

function TTySymbolIndex.UnitsDeclaring(const AName: string): TTyUnitOffers;
var
  Index: Integer;
  Needle: string;
begin
  Result := nil;
  if AName = '' then
    Exit;
  for Index := 0 to High(FDocuments) do
    if FDocuments[Index].Known and
      DeclaresIt(FDocuments[Index].Scanned, AName) then
      AddOffer(Result, FDocuments[Index].Scanned.UnitName,
        FDocuments[Index].Path, True);
  for Index := 0 to High(FUnits) do
    if not FShadowed[Index] and DeclaresIt(FUnits[Index].Scanned, AName) then
      AddOffer(Result, FUnits[Index].Scanned.UnitName, FUnits[Index].Path,
        True);
  Needle := NameMark + LowerCase(AName) + NameMark;
  for Index := 0 to High(FLibrary) do
    if Pos(Needle, FLibrary[Index].Declared) > 0 then
      AddOffer(Result, FLibrary[Index].Name, FLibrary[Index].Path, True);
end;

function TTySymbolIndex.UnitsMatching(const ATyped: string;
  ALimit: Integer): TTyUnitOffers;
var
  Count, Index, Place: Integer;
  Ranked: TTyRankedSymbols;

  procedure Look(const AName: string; AAt: Integer);
  var
    Score: Integer;
  begin
    if AName = '' then
      Exit;
    Score := ScoreOf(AName, ATyped);
    if Score < 0 then
      Exit;
    if ATyped = '' then
      Score := 0;
    if Count = Length(Ranked) then
      SetLength(Ranked, Count * 2 + 256);
    Ranked[Count].Score := Score;
    Ranked[Count].UnitAt := AAt;
    Ranked[Count].SymbolAt := 0;
    Inc(Count);
  end;

begin
  Result := nil;
  Ranked := nil;
  Count := 0;
  for Index := 0 to High(FUnits) do
    if FUnits[Index].Scanned.IsUnit then
      Look(FUnits[Index].Scanned.UnitName, Index);
  for Index := 0 to High(FLibrary) do
    Look(FLibrary[Index].Name, Length(FUnits) + Index);
  SortRanked(Ranked, 0, Count - 1);
  for Index := 0 to Count - 1 do
  begin
    if Length(Result) >= ALimit then
      Exit;
    Place := Ranked[Index].UnitAt;
    if Place < Length(FUnits) then
      AddOffer(Result, FUnits[Place].Scanned.UnitName, FUnits[Place].Path,
        False)
    else
      AddOffer(Result, FLibrary[Place - Length(FUnits)].Name,
        FLibrary[Place - Length(FUnits)].Path, False);
  end;
end;

function TTySymbolIndex.DeclaredIn(const APath,
  AOwner: string): TTyScannedSymbols;
var
  Count, Index: Integer;
  Symbol: TTyScannedSymbol;
  Symbols: TTyScannedSymbols;
begin
  Result := nil;
  Symbols := nil;
  Index := IndexOfDocument(APath);
  if (Index >= 0) and FDocuments[Index].Known then
    Symbols := FDocuments[Index].Scanned.Symbols
  else
    for Index := 0 to High(FUnits) do
      if SameText(FUnits[Index].Path, APath) then
        Symbols := FUnits[Index].Scanned.Symbols;
  Count := 0;
  SetLength(Result, Length(Symbols));
  for Symbol in Symbols do
    if SameText(Symbol.Owner, AOwner) and (Symbol.Kind <> sykUnit) then
    begin
      Result[Count] := Symbol;
      Inc(Count);
    end;
  SetLength(Result, Count);
end;

procedure TTyPropertyJob.Run;
var
  Index, Known: Integer;
  One: TTyScannedProperty;
  Reader: TTyFolderReader;
  Scanned: TTyScannedUnit;
begin
  SetLength(Properties, Length(Classes_));
  Reader := TTyFolderReader.Create;
  try
    for Index := 0 to High(Classes_) do
    begin
      if not StillWanted then
        Exit;
      Properties[Index].Name := Classes_[Index].Name;
      if Paths[Index] = '' then
        Continue;
      Known := Index - 1;
      if (Known < 0) or (Paths[Known] <> Paths[Index]) then
        Scanned := Reader.ReadUnit(Paths[Index],
          SplitPaths(Includes[Index]), False);
      for One in Scanned.Properties do
        if SameText(One.Owner, Classes_[Index].Name) then
          Properties[Index].Properties := Concat(
            Properties[Index].Properties, [One]);
    end;
  finally
    Reader.Free;
  end;
end;

function TTySymbolIndex.TryPathOfUnit(const AName: string;
  out APath: string; out AIncludes: string): Boolean;

  function IncludesOf(const ASources: TTyUnitSources): string;
  var
    Source: TTyUnitSource;
  begin
    for Source in ASources do
      if SameFileName(ExcludeTrailingPathDelimiter(Source.Folder),
        ExtractFileDir(APath)) then
        Exit(Source.Includes);
    Result := '';
  end;

var
  Index: Integer;
begin
  APath := '';
  AIncludes := '';
  Result := AName <> '';
  if not Result then
    Exit;
  for Index := 0 to High(FUnits) do
    if SameText(FUnits[Index].Scanned.UnitName, AName) or
      SameText(ChangeFileExt(ExtractFileName(FUnits[Index].Path), ''),
      AName) then
    begin
      APath := FUnits[Index].Path;
      AIncludes := IncludesOf(FWorkspaceSources);
      Exit;
    end;
  for Index := 0 to High(FLibrary) do
    if SameText(FLibrary[Index].Name, AName) then
    begin
      APath := FLibrary[Index].Path;
      AIncludes := IncludesOf(FLibrarySources);
      Exit;
    end;
  Result := False;
end;

procedure TTySymbolIndex.AskProperties(const AClasses: TTyClassPlaces);
var
  Index: Integer;
  Job: TTyPropertyJob;
begin
  Job := TTyPropertyJob.Create;
  Job.Classes_ := Copy(AClasses);
  SetLength(Job.Paths, Length(AClasses));
  SetLength(Job.Includes, Length(AClasses));
  for Index := 0 to High(AClasses) do
    TryPathOfUnit(AClasses[Index].UnitName, Job.Paths[Index],
      Job.Includes[Index]);
  FPropertyJobs.Start(Job);
end;

function TTySymbolIndex.TakeProperties(
  out AProperties: TTyClassesProperties): Boolean;
var
  Job: TTyJob;
begin
  AProperties := nil;
  Result := FPropertyJobs.TryTake(Job);
  if not Result then
    Exit;
  AProperties := TTyPropertyJob(Job).Properties;
  Job.Free;
end;

function TTySymbolIndex.PropertiesPending: Boolean;
begin
  Result := FPropertyJobs.Pending;
end;

function TTySymbolIndex.UsedBy(const APath: string): TStringArray;
var
  Index: Integer;
begin
  Index := IndexOfDocument(APath);
  if (Index >= 0) and FDocuments[Index].Known then
    Exit(FDocuments[Index].Scanned.UsedUnits);
  for Index := 0 to High(FUnits) do
    if SameText(FUnits[Index].Path, APath) then
      Exit(FUnits[Index].Scanned.UsedUnits);
  Result := nil;
end;

function TTySymbolIndex.UnitNameOf(const APath: string): string;
var
  Index: Integer;
begin
  Index := IndexOfDocument(APath);
  if (Index >= 0) and FDocuments[Index].Known then
    Exit(FDocuments[Index].Scanned.UnitName);
  for Index := 0 to High(FUnits) do
    if SameText(FUnits[Index].Path, APath) then
      Exit(FUnits[Index].Scanned.UnitName);
  Result := '';
end;

end.
