unit tyfpcode.create.plan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.create.manifest,
  tyfpcode.core.document, tyfpcode.core.documentstore;

const
  PlanMaxFileBytes = 1024 * 1024;
  PlanMaxTotalBytes = 64 * 1024 * 1024;
  PlanTextEncodingUtf8 = 'utf-8';
  PlanLineEndingCrlf = 'crlf';
  PlanLineEndingLf = 'lf';
  PlanDecisionOverwrite = 'overwrite';
  PlanDecisionKeep = 'keep';
  PlanJournalName = 'commit.journal';
  PlanBackupFolderName = 'backups';
  PostActionInstallPackage = 'InstallPackage';
  PostActionRestoreDependencies = 'RestoreDependencies';
  PostActionRunTask = 'RunTask';
  PostActionBuildProject = 'BuildProject';
  PostActionOpenDocument = 'OpenDocument';
  PostActionOpenDesigner = 'OpenDesigner';
  PostActionShowDocumentation = 'ShowDocumentation';
  PlanReasonUnresolved = 'unresolved-plan';
  PlanReasonDotdot = 'path-escape:dotdot';
  PlanReasonRooted = 'path-escape:rooted';
  PlanReasonEmptyPath = 'empty-path';
  PlanReasonReserved = 'reserved-name';
  PlanReasonIllegalChar = 'illegal-char';
  PlanReasonIllegalControl = 'illegal-char:control';
  PlanReasonBinaryConflict = 'binary-conflict';
  PlanReasonBinaryOpenDocument = 'binary-open-document';
  PlanReasonBadEncoding = 'bad-encoding';
  PlanReasonUnsupportedEncoding = 'unsupported-encoding';
  PlanReasonUnsupportedLineEnding = 'unsupported-line-ending';
  PlanReasonTooLarge = 'too-large';
  PlanReasonSilentOverwrite = 'silent-overwrite';
  PlanReasonDuplicateTarget = 'duplicate-target';
  PlanReasonCaseCollision = 'case-collision';
  PlanReasonModifyMissing = 'modify-missing';
  PlanReasonInvalidPascal = 'invalid-pascal';
  PlanReasonInvalidLfm = 'invalid-lfm';
  PlanReasonUnknownGraphUnit = 'graph:unknown-unit';
  PlanReasonOrphanLfm = 'graph:orphan-lfm';
  PlanReasonInvalidDependency = 'invalid-dependency';
  PlanReasonShellScriptInit = 'shell-script-init';
  PlanReasonUnknownPostAction = 'unknown-post-action';
  PlanOpCreateDir = 'create-dir';
  PlanOpCreateFile = 'create-file';
  PlanOpModifyFile = 'modify-file';
  PlanOpGraphEdit = 'graph-edit';

type
  ETyPlanError = class(Exception);

  TTyPlanFileRole = (pfrText, pfrBinary);
  TTyPlanOperation = (popCreateDir, popCreateFile, popModifyFile);

  TTyPlanFile = record
    RelPath: string;
    Role: TTyPlanFileRole;
    Operation: TTyPlanOperation;
    Encoding: string;
    LineEnding: string;
    Decision: string;
    Content: RawByteString;
  end;

  TTyPlanDirectory = record
    RelPath: string;
  end;

  TTyPlanConflict = record
    Target: string;
    Kind: string;
    Detail: string;
    Decision: string;
  end;

  TTyPlanPostAction = record
    Kind: string;
    Target: string;
  end;

  TTyPlanGraphEdit = record
    RelPath: string;
    UnitName: string;
  end;

  TTyPlanDependency = record
    PackageId: string;
    Version: string;
  end;

  TTyPlanViolation = record
    Reason: string;
    Target: string;
    Detail: string;
  end;
  TTyPlanViolations = array of TTyPlanViolation;

  TTyGenerationPlan = class
  private
    FConflicts: array of TTyPlanConflict;
    FDependencies: array of TTyPlanDependency;
    FDirectories: array of TTyPlanDirectory;
    FFiles: array of TTyPlanFile;
    FGraphEdits: array of TTyPlanGraphEdit;
    FIsResolved: Boolean;
    FOrigin: string;
    FParameters: array of TTyResolvedParameter;
    FPostActions: array of TTyPlanPostAction;
    FTemplateId: string;
    FTemplateVersion: string;
    function GetConflict(AIndex: Integer): TTyPlanConflict;
    function GetConflictCount: Integer;
    function GetDependency(AIndex: Integer): TTyPlanDependency;
    function GetDependencyCount: Integer;
    function GetDirectory(AIndex: Integer): TTyPlanDirectory;
    function GetDirectoryCount: Integer;
    function GetFile(AIndex: Integer): TTyPlanFile;
    function GetFileCount: Integer;
    function GetGraphEdit(AIndex: Integer): TTyPlanGraphEdit;
    function GetGraphEditCount: Integer;
    function GetParameter(AIndex: Integer): TTyResolvedParameter;
    function GetParameterCount: Integer;
    function GetPostAction(AIndex: Integer): TTyPlanPostAction;
    function GetPostActionCount: Integer;
    procedure AppendFile(const ARelPath: string;
      ARole: TTyPlanFileRole; AOperation: TTyPlanOperation;
      const AEncoding, ALineEnding: string;
      const AContent: RawByteString; const ADecision: string);
    procedure CheckMutable;
  public
    constructor Create(const ATemplateId, ATemplateVersion,
      AOrigin: string);
    procedure AddResolvedParameter(const AResolved: TTyResolvedParameter);
    procedure AddDirectory(const ARelPath: string);
    procedure AddTextFile(const ARelPath, AEncoding, ALineEnding: string;
      const AContent: RawByteString; const ADecision: string = '');
    procedure AddModifyText(const ARelPath, AEncoding,
      ALineEnding: string; const AContent: RawByteString;
      const ADecision: string = '');
    procedure AddBinaryFile(const ARelPath: string;
      const AContent: RawByteString; const ADecision: string = '');
    procedure AddModifyBinary(const ARelPath: string;
      const AContent: RawByteString; const ADecision: string = '');
    procedure AddConflict(const ATarget, AKind, ADetail,
      ADecision: string);
    procedure AddPostAction(const AKind, ATarget: string);
    procedure AddGraphEdit(const ARelPath, AUnitName: string);
    procedure AddDependency(const APackageId, AVersion: string);
    procedure Resolve;
    function Preview: TStringList;
    property TemplateId: string read FTemplateId;
    property TemplateVersion: string read FTemplateVersion;
    property Origin: string read FOrigin;
    property IsResolved: Boolean read FIsResolved;
    property ParameterCount: Integer read GetParameterCount;
    property DirectoryCount: Integer read GetDirectoryCount;
    property FileCount: Integer read GetFileCount;
    property ConflictCount: Integer read GetConflictCount;
    property PostActionCount: Integer read GetPostActionCount;
    property GraphEditCount: Integer read GetGraphEditCount;
    property DependencyCount: Integer read GetDependencyCount;
    property Parameters[AIndex: Integer]: TTyResolvedParameter
      read GetParameter;
    property Directories[AIndex: Integer]: TTyPlanDirectory
      read GetDirectory;
    property Files[AIndex: Integer]: TTyPlanFile read GetFile;
    property Conflicts[AIndex: Integer]: TTyPlanConflict read GetConflict;
    property PostActions[AIndex: Integer]: TTyPlanPostAction
      read GetPostAction;
    property GraphEdits[AIndex: Integer]: TTyPlanGraphEdit
      read GetGraphEdit;
    property Dependencies[AIndex: Integer]: TTyPlanDependency
      read GetDependency;
  end;

  TTyPlanValidation = record
    IsValid: Boolean;
    Violations: TTyPlanViolations;
  end;

  TTyPlanValidator = class
  public
    function Validate(const APlan: TTyGenerationPlan;
      const ATargetDir: string): TTyPlanValidation;
  end;

  TTyPlanStager = class
  public
    procedure Stage(const APlan: TTyGenerationPlan;
      const AStagingDir: string);
    procedure DiscardStaging(const AStagingDir: string);
  end;

  TTyCommitResult = record
    Success: Boolean;
    StepsCommitted: Integer;
    StepsRolledBack: Integer;
    FailedSeq: Integer;
    Error: string;
    NonRecoverable: array of string;
    GraphEditsPending: Integer;
    DependenciesPending: Integer;
    JournalPath: string;
  end;

  TTyPlanCommitter = class
  public
    function Commit(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string): TTyCommitResult;
    function Commit(const APlan: TTyGenerationPlan;
      const AStagingDir, ATargetDir: string;
      ADocuments: TTyDocumentStore): TTyCommitResult;
  protected
    procedure BeforeBuildSteps; virtual;
    function ApplyGraphEdits(const APlan: TTyGenerationPlan;
      out AError, AFailedRelPath: string): Boolean; virtual;
    function StepTargetPath(const ATargetDir,
      ARelPath: string): string; virtual;
    procedure WriteStepFile(ASeq: Integer; const APath: string;
      const ABytes: RawByteString); virtual;
    procedure BackupStepFile(ASeq: Integer; const ASource,
      ABackup: string); virtual;
    procedure RestoreStepFile(ASeq: Integer; const ABackup,
      ATarget: string); virtual;
    procedure RemoveStepFile(ASeq: Integer;
      const APath: string); virtual;
    procedure MakeStepDirectory(ASeq: Integer;
      const APath: string); virtual;
    procedure RemoveStepDirectory(ASeq: Integer;
      const APath: string); virtual;
  end;

function HashOfBytes(const ABytes: RawByteString): string;
function StagedBytesFor(const AFile: TTyPlanFile): RawByteString;

implementation

uses
  md5;

function SplitSegments(const ARelPath: string): TStringList;
var
  Index: Integer;
  Part: string;
begin
  Result := TStringList.Create;
  Part := '';
  for Index := 1 to Length(ARelPath) do
    if (ARelPath[Index] = '\') or (ARelPath[Index] = '/') then
    begin
      Result.Add(Part);
      Part := '';
    end
    else
      Part := Part + ARelPath[Index];
  Result.Add(Part);
end;

function CheckSegmentName(const ASegment: string): string;
var
  Index: Integer;
  Stem: string;
  Illegal: Boolean;
begin
  Result := '';
  if (ASegment = '') or (ASegment = '.') then
    Exit;
  Stem := ASegment;
  Index := Pos('.', Stem);
  if Index > 0 then
    Stem := Copy(Stem, 1, Index - 1);
  Stem := UpperCase(Stem);
  if (Stem = 'CON') or (Stem = 'PRN') or (Stem = 'AUX') or
    (Stem = 'NUL') then
    Exit(PlanReasonReserved);
  if (Copy(Stem, 1, 3) = 'COM') or (Copy(Stem, 1, 3) = 'LPT') then
    if (Length(Stem) = 4) and (Stem[4] in ['1'..'9']) then
      Exit(PlanReasonReserved);
  Illegal := False;
  for Index := 1 to Length(ASegment) do
    if Ord(ASegment[Index]) < 32 then
      Exit(PlanReasonIllegalControl)
    else if ASegment[Index] in ['<', '>', ':', '"', '|', '?',
      '*'] then
      Illegal := True;
  if Illegal then
    Result := PlanReasonIllegalChar;
end;

function CheckRelPath(const ARelPath: string): string;
var
  Index: Integer;
  Segments: TStringList;
begin
  if ARelPath = '' then
    Exit(PlanReasonEmptyPath);
  if (ARelPath[1] = '\') or (ARelPath[1] = '/') then
    Exit(PlanReasonRooted);
  if (Length(ARelPath) >= 2) and (ARelPath[2] = ':') then
    Exit(PlanReasonRooted);
  Segments := SplitSegments(ARelPath);
  try
    for Index := 0 to Segments.Count - 1 do
      if Segments[Index] = '..' then
        Exit(PlanReasonDotdot);
    for Index := 0 to Segments.Count - 1 do
    begin
      Result := CheckSegmentName(Segments[Index]);
      if Result <> '' then
        Exit;
    end;
    Result := '';
  finally
    Segments.Free;
  end;
end;

function IsValidUtf8(const ABytes: RawByteString): Boolean;
var
  Index, Need, Slot: Integer;
  First, Next: Byte;
begin
  Result := False;
  Index := 1;
  while Index <= Length(ABytes) do
  begin
    First := Ord(ABytes[Index]);
    if First < $80 then
    begin
      Inc(Index);
      Continue;
    end;
    if (First >= $C2) and (First <= $DF) then
      Need := 1
    else if (First >= $E0) and (First <= $EF) then
      Need := 2
    else if (First >= $F0) and (First <= $F4) then
      Need := 3
    else
      Exit;
    if Index + Need > Length(ABytes) then
      Exit;
    for Slot := 1 to Need do
    begin
      Next := Ord(ABytes[Index + Slot]);
      if (Next < $80) or (Next > $BF) then
        Exit;
      if (Slot = 1) and (Need = 2) then
      begin
        if (First = $E0) and (Next < $A0) then
          Exit;
        if (First = $ED) and (Next > $9F) then
          Exit;
      end;
      if (Slot = 1) and (Need = 3) then
      begin
        if (First = $F0) and (Next < $90) then
          Exit;
        if (First = $F4) and (Next > $8F) then
          Exit;
      end;
    end;
    Inc(Index, Need + 1);
  end;
  Result := True;
end;

function NormalizeLineEnding(const ABytes: RawByteString;
  const ALineEnding: string): RawByteString;
var
  Ending: RawByteString;
  Index, Slot: Integer;
begin
  if SameText(ALineEnding, PlanLineEndingLf) then
    Ending := #10
  else if SameText(ALineEnding, PlanLineEndingCrlf) then
    Ending := #13#10
  else
    Exit(ABytes);
  SetLength(Result, 2 * Length(ABytes));
  Slot := 1;
  Index := 1;
  while Index <= Length(ABytes) do
  begin
    if ABytes[Index] = #13 then
    begin
      Move(Ending[1], Result[Slot], Length(Ending));
      Inc(Slot, Length(Ending));
      if (Index < Length(ABytes)) and (ABytes[Index + 1] = #10) then
        Inc(Index);
    end
    else if ABytes[Index] = #10 then
    begin
      Move(Ending[1], Result[Slot], Length(Ending));
      Inc(Slot, Length(Ending));
    end
    else
    begin
      Result[Slot] := ABytes[Index];
      Inc(Slot);
    end;
    Inc(Index);
  end;
  SetLength(Result, Slot - 1);
end;

function HashOfBytes(const ABytes: RawByteString): string;
var
  Copy: RawByteString;
  Digest: TMD5Digest;
  Empty: Byte;
begin
  Empty := 0;
  if Length(ABytes) = 0 then
    Digest := MD5Buffer(Empty, 0)
  else
  begin
    Copy := ABytes;
    UniqueString(Copy);
    Digest := MD5Buffer(Copy[1], Length(Copy));
  end;
  Result := MD5Print(Digest);
end;

procedure WriteFileBytes(const APath: string;
  const ABytes: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
end;

function ReadFileBytes(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyWrite);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure CopyBytesFile(const ASource, ADestination: string);
begin
  try
    WriteFileBytes(ADestination, ReadFileBytes(ASource));
  except
    on E: Exception do
      raise ETyPlanError.Create('Could not copy "' + ASource +
        '" to "' + ADestination + '": ' + E.Message);
  end;
end;

procedure DeleteTree(const ADir: string);
var
  Entry: string;
  Info: TSearchRec;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile,
    Info) = 0 then
  try
    repeat
      if (Info.Name = '.') or (Info.Name = '..') then
        Continue;
      Entry := IncludeTrailingPathDelimiter(ADir) + Info.Name;
      if (Info.Attr and faDirectory) <> 0 then
        DeleteTree(Entry)
      else if not SysUtils.DeleteFile(Entry) then
        raise ETyPlanError.Create('Could not remove "' + Entry +
          '".');
    until FindNext(Info) <> 0;
  finally
    SysUtils.FindClose(Info);
  end;
  if not RemoveDir(ADir) then
    raise ETyPlanError.Create('Could not remove "' + ADir + '".');
end;

function RelToNative(const ARelPath: string): string;
var
  Index: Integer;
begin
  Result := ARelPath;
  for Index := 1 to Length(Result) do
    if (Result[Index] = '\') or (Result[Index] = '/') then
      Result[Index] := PathDelim;
end;

function TargetKey(const ARelPath: string; ALower: Boolean): string;
var
  Index: Integer;
begin
  Result := ARelPath;
  for Index := 1 to Length(Result) do
    if Result[Index] = '/' then
      Result[Index] := '\';
  while (Result <> '') and (Result[Length(Result)] = '\') do
    SetLength(Result, Length(Result) - 1);
  if ALower then
    Result := LowerCase(Result);
end;

function StagedBytesFor(const AFile: TTyPlanFile): RawByteString;
begin
  if AFile.Role = pfrBinary then
    Exit(AFile.Content);
  Result := NormalizeLineEnding(AFile.Content, AFile.LineEnding);
end;

function StagedEqualsDisk(const AFull: string;
  const AStaged: RawByteString): Boolean;
begin
  if not FileExists(AFull) then
    Exit(False);
  Result := ReadFileBytes(AFull) = AStaged;
end;

function DecodeStagedText(const AStaged: RawByteString): UnicodeString;
begin
  Result := UTF8Decode(UTF8String(AStaged));
end;

function TrimRightBytes(const ABytes: RawByteString): RawByteString;
var
  Stop: Integer;
begin
  Stop := Length(ABytes);
  while (Stop > 0) and (ABytes[Stop] in [#9, #10, #13, ' ']) do
    Dec(Stop);
  Result := Copy(ABytes, 1, Stop);
end;

function HasPascalExtension(const ARelPath: string): Boolean;
var
  Extension: string;
begin
  Extension := LowerCase(ExtractFileExt(ARelPath));
  Result := (Extension = '.pas') or (Extension = '.pp') or
    (Extension = '.lpr') or (Extension = '.dpr');
end;

function IsValidPascalText(const ABytes: RawByteString): Boolean;
var
  Trimmed, Upper: RawByteString;
begin
  Upper := UpperCase(ABytes);
  if (Pos('UNIT ', Upper) = 0) and (Pos('PROGRAM ', Upper) = 0) and
    (Pos('LIBRARY ', Upper) = 0) and (Pos('PACKAGE ', Upper) = 0) then
    Exit(False);
  Trimmed := UpperCase(TrimRightBytes(ABytes));
  Result := (Length(Trimmed) >= 4) and
    (Copy(Trimmed, Length(Trimmed) - 3, 4) = 'END.');
end;

function IsValidLfmText(const ABytes: RawByteString): Boolean;
var
  Trimmed, Upper: RawByteString;
begin
  Trimmed := TrimRightBytes(ABytes);
  while (Length(Trimmed) > 0) and (Trimmed[1] in [#9, #10, #13,
    ' ']) do
    Trimmed := Copy(Trimmed, 2, Length(Trimmed) - 1);
  Upper := UpperCase(Trimmed);
  Result := (Length(Upper) >= 10) and
    ((Copy(Upper, 1, 7) = 'OBJECT ') or
    (Copy(Upper, 1, 10) = 'INHERITED ')) and
    (Copy(Upper, Length(Upper) - 2, 3) = 'END');
end;

function EscapeJson(const AValue: string): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 1 to Length(AValue) do
    case AValue[Index] of
      '"': Result := Result + '\"';
      '\': Result := Result + '\\';
      #8: Result := Result + '\b';
      #9: Result := Result + '\t';
      #10: Result := Result + '\n';
      #12: Result := Result + '\f';
      #13: Result := Result + '\r';
    else
      if Ord(AValue[Index]) < 32 then
        Result := Result + '\u00' + IntToHex(Ord(AValue[Index]), 2)
      else
        Result := Result + AValue[Index];
    end;
end;

function IsWithinDir(const ABase, APath: string): Boolean;
var
  Base, Full: string;
begin
  Base := IncludeTrailingPathDelimiter(ExpandFileName(ABase));
  Full := ExpandFileName(APath);
  Result := (Pos(Base, Full) = 1) or
    (Full = Copy(Base, 1, Length(Base) - 1));
end;

constructor TTyGenerationPlan.Create(const ATemplateId,
  ATemplateVersion, AOrigin: string);
begin
  inherited Create;
  FTemplateId := ATemplateId;
  FTemplateVersion := ATemplateVersion;
  FOrigin := AOrigin;
end;

procedure TTyGenerationPlan.CheckMutable;
begin
  if FIsResolved then
    raise ETyPlanError.Create(
      'Generation plan is immutable once resolved.');
end;

function TTyGenerationPlan.GetParameterCount: Integer;
begin
  Result := Length(FParameters);
end;

function TTyGenerationPlan.GetDirectoryCount: Integer;
begin
  Result := Length(FDirectories);
end;

function TTyGenerationPlan.GetFileCount: Integer;
begin
  Result := Length(FFiles);
end;

function TTyGenerationPlan.GetConflictCount: Integer;
begin
  Result := Length(FConflicts);
end;

function TTyGenerationPlan.GetPostActionCount: Integer;
begin
  Result := Length(FPostActions);
end;

function TTyGenerationPlan.GetGraphEditCount: Integer;
begin
  Result := Length(FGraphEdits);
end;

function TTyGenerationPlan.GetDependencyCount: Integer;
begin
  Result := Length(FDependencies);
end;

function TTyGenerationPlan.GetParameter(
  AIndex: Integer): TTyResolvedParameter;
begin
  if (AIndex < 0) or (AIndex >= Length(FParameters)) then
    Exit(Default(TTyResolvedParameter));
  Result := FParameters[AIndex];
end;

function TTyGenerationPlan.GetDirectory(
  AIndex: Integer): TTyPlanDirectory;
begin
  if (AIndex < 0) or (AIndex >= Length(FDirectories)) then
    Exit(Default(TTyPlanDirectory));
  Result := FDirectories[AIndex];
end;

function TTyGenerationPlan.GetFile(AIndex: Integer): TTyPlanFile;
begin
  if (AIndex < 0) or (AIndex >= Length(FFiles)) then
    Exit(Default(TTyPlanFile));
  Result := FFiles[AIndex];
end;

function TTyGenerationPlan.GetConflict(
  AIndex: Integer): TTyPlanConflict;
begin
  if (AIndex < 0) or (AIndex >= Length(FConflicts)) then
    Exit(Default(TTyPlanConflict));
  Result := FConflicts[AIndex];
end;

function TTyGenerationPlan.GetPostAction(
  AIndex: Integer): TTyPlanPostAction;
begin
  if (AIndex < 0) or (AIndex >= Length(FPostActions)) then
    Exit(Default(TTyPlanPostAction));
  Result := FPostActions[AIndex];
end;

function TTyGenerationPlan.GetGraphEdit(
  AIndex: Integer): TTyPlanGraphEdit;
begin
  if (AIndex < 0) or (AIndex >= Length(FGraphEdits)) then
    Exit(Default(TTyPlanGraphEdit));
  Result := FGraphEdits[AIndex];
end;

function TTyGenerationPlan.GetDependency(
  AIndex: Integer): TTyPlanDependency;
begin
  if (AIndex < 0) or (AIndex >= Length(FDependencies)) then
    Exit(Default(TTyPlanDependency));
  Result := FDependencies[AIndex];
end;

procedure TTyGenerationPlan.AddResolvedParameter(
  const AResolved: TTyResolvedParameter);
begin
  CheckMutable;
  SetLength(FParameters, Length(FParameters) + 1);
  FParameters[High(FParameters)] := AResolved;
end;

procedure TTyGenerationPlan.AddDirectory(const ARelPath: string);
begin
  CheckMutable;
  SetLength(FDirectories, Length(FDirectories) + 1);
  FDirectories[High(FDirectories)].RelPath := ARelPath;
end;

procedure TTyGenerationPlan.AppendFile(const ARelPath: string;
  ARole: TTyPlanFileRole; AOperation: TTyPlanOperation;
  const AEncoding, ALineEnding: string;
  const AContent: RawByteString; const ADecision: string);
begin
  CheckMutable;
  SetLength(FFiles, Length(FFiles) + 1);
  FFiles[High(FFiles)].RelPath := ARelPath;
  FFiles[High(FFiles)].Role := ARole;
  FFiles[High(FFiles)].Operation := AOperation;
  FFiles[High(FFiles)].Encoding := AEncoding;
  FFiles[High(FFiles)].LineEnding := ALineEnding;
  FFiles[High(FFiles)].Decision := ADecision;
  FFiles[High(FFiles)].Content := AContent;
end;

procedure TTyGenerationPlan.AddTextFile(const ARelPath, AEncoding,
  ALineEnding: string; const AContent: RawByteString;
  const ADecision: string);
begin
  AppendFile(ARelPath, pfrText, popCreateFile, AEncoding,
    ALineEnding, AContent, ADecision);
end;

procedure TTyGenerationPlan.AddModifyText(const ARelPath, AEncoding,
  ALineEnding: string; const AContent: RawByteString;
  const ADecision: string);
begin
  AppendFile(ARelPath, pfrText, popModifyFile, AEncoding,
    ALineEnding, AContent, ADecision);
end;

procedure TTyGenerationPlan.AddBinaryFile(const ARelPath: string;
  const AContent: RawByteString; const ADecision: string);
begin
  AppendFile(ARelPath, pfrBinary, popCreateFile, '', '',
    AContent, ADecision);
end;

procedure TTyGenerationPlan.AddModifyBinary(const ARelPath: string;
  const AContent: RawByteString; const ADecision: string);
begin
  AppendFile(ARelPath, pfrBinary, popModifyFile, '', '',
    AContent, ADecision);
end;

procedure TTyGenerationPlan.AddConflict(const ATarget, AKind, ADetail,
  ADecision: string);
begin
  CheckMutable;
  SetLength(FConflicts, Length(FConflicts) + 1);
  FConflicts[High(FConflicts)].Target := ATarget;
  FConflicts[High(FConflicts)].Kind := AKind;
  FConflicts[High(FConflicts)].Detail := ADetail;
  FConflicts[High(FConflicts)].Decision := ADecision;
end;

procedure TTyGenerationPlan.AddPostAction(const AKind, ATarget: string);
begin
  CheckMutable;
  SetLength(FPostActions, Length(FPostActions) + 1);
  FPostActions[High(FPostActions)].Kind := AKind;
  FPostActions[High(FPostActions)].Target := ATarget;
end;

procedure TTyGenerationPlan.AddGraphEdit(const ARelPath, AUnitName: string);
begin
  CheckMutable;
  SetLength(FGraphEdits, Length(FGraphEdits) + 1);
  FGraphEdits[High(FGraphEdits)].RelPath := ARelPath;
  FGraphEdits[High(FGraphEdits)].UnitName := AUnitName;
end;

procedure TTyGenerationPlan.AddDependency(const APackageId,
  AVersion: string);
begin
  CheckMutable;
  SetLength(FDependencies, Length(FDependencies) + 1);
  FDependencies[High(FDependencies)].PackageId := APackageId;
  FDependencies[High(FDependencies)].Version := AVersion;
end;

procedure TTyGenerationPlan.Resolve;
begin
  FIsResolved := True;
end;

function TTyGenerationPlan.Preview: TStringList;
var
  Index: Integer;
begin
  Result := TStringList.Create;
  Result.Add('Template ' + FTemplateId + ' ' + FTemplateVersion +
    ' (' + FOrigin + ')');
  for Index := 0 to High(FDirectories) do
    Result.Add(PlanOpCreateDir + ' ' + FDirectories[Index].RelPath);
  for Index := 0 to High(FFiles) do
    case FFiles[Index].Operation of
      popCreateFile:
        Result.Add(PlanOpCreateFile + ' ' + FFiles[Index].RelPath);
      popModifyFile:
        Result.Add(PlanOpModifyFile + ' ' + FFiles[Index].RelPath);
    else
      Result.Add(PlanOpCreateFile + ' ' + FFiles[Index].RelPath);
    end;
  for Index := 0 to High(FConflicts) do
    Result.Add('conflict ' + FConflicts[Index].Target + ' ' +
      FConflicts[Index].Kind + ': ' + FConflicts[Index].Detail);
  for Index := 0 to High(FGraphEdits) do
    Result.Add('graph-edit ' + FGraphEdits[Index].RelPath + ' ' +
      FGraphEdits[Index].UnitName);
  for Index := 0 to High(FDependencies) do
    Result.Add('dependency ' + FDependencies[Index].PackageId + ' ' +
      FDependencies[Index].Version);
  for Index := 0 to High(FPostActions) do
    Result.Add('post-action ' + FPostActions[Index].Kind + ' ' +
      FPostActions[Index].Target);
end;

function TTyPlanValidator.Validate(const APlan: TTyGenerationPlan;
  const ATargetDir: string): TTyPlanValidation;
var
  Violations: TTyPlanViolations;

  procedure AddViolation(const AReason, ATarget, ADetail: string);
  begin
    SetLength(Violations, Length(Violations) + 1);
    Violations[High(Violations)].Reason := AReason;
    Violations[High(Violations)].Target := ATarget;
    Violations[High(Violations)].Detail := ADetail;
  end;

  procedure CheckTargetKey(const ARelPath: string;
    ExactSeen, FoldedSeen: TStringList);
  var
    Exact, Folded: string;
  begin
    Exact := TargetKey(ARelPath, False);
    Folded := TargetKey(ARelPath, True);
    if ExactSeen.IndexOf(Exact) >= 0 then
      AddViolation(PlanReasonDuplicateTarget, ARelPath,
        'Two operations resolve to "' + ARelPath + '".')
    else if FoldedSeen.IndexOf(Folded) >= 0 then
      AddViolation(PlanReasonCaseCollision, ARelPath,
        'Targets "' + ARelPath +
        '" collide on a case-insensitive filesystem.');
    if ExactSeen.IndexOf(Exact) < 0 then
      ExactSeen.Add(Exact);
    if FoldedSeen.IndexOf(Folded) < 0 then
      FoldedSeen.Add(Folded);
  end;

  procedure CheckFileEntry(const AEntry: TTyPlanFile);
  var
    Full: string;
    Reason: string;
  begin
    Reason := CheckRelPath(AEntry.RelPath);
    if Reason <> '' then
    begin
      AddViolation(Reason, AEntry.RelPath,
        'Target "' + AEntry.RelPath + '" is not a safe path.');
      Exit;
    end;
    Full := IncludeTrailingPathDelimiter(ATargetDir) +
      RelToNative(AEntry.RelPath);
    if AEntry.Role = pfrText then
    begin
      if not (SameText(AEntry.Encoding, PlanTextEncodingUtf8) or
        SameText(AEntry.Encoding, 'utf8')) then
      begin
        AddViolation(PlanReasonUnsupportedEncoding, AEntry.RelPath,
          'Encoding "' + AEntry.Encoding + '" is not supported.');
        Exit;
      end;
      if not (SameText(AEntry.LineEnding, PlanLineEndingCrlf) or
        SameText(AEntry.LineEnding, PlanLineEndingLf)) then
      begin
        AddViolation(PlanReasonUnsupportedLineEnding,
          AEntry.RelPath, 'Line ending "' + AEntry.LineEnding +
          '" is not supported.');
        Exit;
      end;
      if Pos(#0, AEntry.Content) > 0 then
      begin
        AddViolation(PlanReasonBinaryConflict, AEntry.RelPath,
          'Binary content cannot be diffed as text in "' +
          AEntry.RelPath + '".');
        Exit;
      end;
      if not IsValidUtf8(AEntry.Content) then
      begin
        AddViolation(PlanReasonBadEncoding, AEntry.RelPath,
          'Text in "' + AEntry.RelPath +
          '" is not valid UTF-8.');
        Exit;
      end;
    end;
    if Length(AEntry.Content) > PlanMaxFileBytes then
    begin
      AddViolation(PlanReasonTooLarge, AEntry.RelPath,
        'Output "' + AEntry.RelPath + '" exceeds the size bound.');
      Exit;
    end;
    if (AEntry.Role = pfrText) and
      HasPascalExtension(AEntry.RelPath) then
      if not IsValidPascalText(AEntry.Content) then
      begin
        AddViolation(PlanReasonInvalidPascal, AEntry.RelPath,
          'File "' + AEntry.RelPath +
          '" is not a valid Pascal source.');
        Exit;
      end;
    if (AEntry.Role = pfrText) and
      (LowerCase(ExtractFileExt(AEntry.RelPath)) = '.lfm') then
      if not IsValidLfmText(AEntry.Content) then
      begin
        AddViolation(PlanReasonInvalidLfm, AEntry.RelPath,
          'File "' + AEntry.RelPath + '" is not a valid LFM.');
        Exit;
      end;
    if AEntry.Operation = popModifyFile then
    begin
      if not FileExists(Full) then
        AddViolation(PlanReasonModifyMissing, AEntry.RelPath,
          'Modify target "' + AEntry.RelPath +
          '" does not exist.')
      else if not StagedEqualsDisk(Full, StagedBytesFor(AEntry)) then
        if not (SameText(AEntry.Decision, PlanDecisionOverwrite) or
          SameText(AEntry.Decision, PlanDecisionKeep)) then
          AddViolation(PlanReasonSilentOverwrite, AEntry.RelPath,
            'Target "' + AEntry.RelPath +
            '" differs and carries no overwrite decision.');
      Exit;
    end;
    if DirectoryExists(Full) and not FileExists(Full) then
    begin
      AddViolation(PlanReasonSilentOverwrite, AEntry.RelPath,
        'Target "' + AEntry.RelPath + '" is an existing directory.');
      Exit;
    end;
    if FileExists(Full) and
      not StagedEqualsDisk(Full, StagedBytesFor(AEntry)) then
      if not (SameText(AEntry.Decision, PlanDecisionOverwrite) or
        SameText(AEntry.Decision, PlanDecisionKeep)) then
        AddViolation(PlanReasonSilentOverwrite, AEntry.RelPath,
          'Target "' + AEntry.RelPath +
          '" differs and carries no overwrite decision.');
  end;

  procedure CheckGraphEntries;
  var
    Index, Slot: Integer;
    Found, Paired: Boolean;
    Stem: string;
  begin
    for Index := 0 to APlan.GraphEditCount - 1 do
    begin
      Found := False;
      for Slot := 0 to APlan.FileCount - 1 do
        if TargetKey(APlan.Files[Slot].RelPath, True) =
          TargetKey(APlan.GraphEdits[Index].RelPath, True) then
        begin
          Found := True;
          Break;
        end;
      if not Found then
        AddViolation(PlanReasonUnknownGraphUnit,
          APlan.GraphEdits[Index].RelPath,
          'Graph edit "' + APlan.GraphEdits[Index].RelPath +
          '" names a unit the plan never creates.');
    end;
    for Index := 0 to APlan.FileCount - 1 do
      if (CheckRelPath(APlan.Files[Index].RelPath) = '') and
        (LowerCase(ExtractFileExt(APlan.Files[Index].RelPath)) =
        '.lfm') then
      begin
        Paired := False;
        Stem := LowerCase(ChangeFileExt(
          TargetKey(APlan.Files[Index].RelPath, True), ''));
        for Slot := 0 to APlan.FileCount - 1 do
          if LowerCase(ChangeFileExt(
            TargetKey(APlan.Files[Slot].RelPath, True), '')) =
            Stem then
            if LowerCase(ExtractFileExt(
              APlan.Files[Slot].RelPath)) = '.pas' then
            begin
              Paired := True;
              Break;
            end;
        if not Paired then
          AddViolation(PlanReasonOrphanLfm,
            APlan.Files[Index].RelPath,
            'LFM "' + APlan.Files[Index].RelPath +
            '" has no Pascal pair in the plan.');
      end;
  end;

  procedure CheckDependencyEntries;
  var
    Index: Integer;
  begin
    for Index := 0 to APlan.DependencyCount - 1 do
      if APlan.Dependencies[Index].PackageId = '' then
        AddViolation(PlanReasonInvalidDependency, '',
          'A package dependency carries no package id.');
  end;

  function IsScriptTarget(const ATarget: string): Boolean;
  var
    Extension: string;
  begin
    Extension := LowerCase(ExtractFileExt(ATarget));
    Result := (Extension = '.sh') or (Extension = '.bash') or
      (Extension = '.bat') or (Extension = '.cmd') or
      (Extension = '.ps1');
  end;

  function IsAllowedPostAction(const AKind: string): Boolean;
  begin
    Result := SameText(AKind, PostActionInstallPackage) or
      SameText(AKind, PostActionRestoreDependencies) or
      SameText(AKind, PostActionRunTask) or
      SameText(AKind, PostActionBuildProject) or
      SameText(AKind, PostActionOpenDocument) or
      SameText(AKind, PostActionOpenDesigner) or
      SameText(AKind, PostActionShowDocumentation);
  end;

  procedure CheckPostActionEntries;
  var
    Index: Integer;
  begin
    for Index := 0 to APlan.PostActionCount - 1 do
      if not IsAllowedPostAction(APlan.PostActions[Index].Kind) then
        if SameText(APlan.PostActions[Index].Kind, 'Initialize') or
          SameText(APlan.PostActions[Index].Kind, 'Init') or
          IsScriptTarget(APlan.PostActions[Index].Target) then
          AddViolation(PlanReasonShellScriptInit,
            APlan.PostActions[Index].Target,
            'Post action "' + APlan.PostActions[Index].Kind +
            '" labels the opaque shell script "' +
            APlan.PostActions[Index].Target + '" as initialization.')
        else
          AddViolation(PlanReasonUnknownPostAction,
            APlan.PostActions[Index].Target,
            'Post action "' + APlan.PostActions[Index].Kind +
            '" is not a declared post action.');
  end;

var
  ExactSeen, FoldedSeen: TStringList;
  Full: string;
  Index: Integer;
  Reason: string;
  TotalBytes: Int64;
begin
  SetLength(Violations, 0);
  if (APlan = nil) or not APlan.IsResolved then
  begin
    AddViolation(PlanReasonUnresolved, '',
      'The generation plan is not resolved.');
    Result.IsValid := False;
    Result.Violations := Violations;
    Exit;
  end;
  ExactSeen := TStringList.Create;
  ExactSeen.CaseSensitive := True;
  FoldedSeen := TStringList.Create;
  FoldedSeen.CaseSensitive := True;
  try
    for Index := 0 to APlan.DirectoryCount - 1 do
    begin
      Reason := CheckRelPath(APlan.Directories[Index].RelPath);
      if Reason <> '' then
        AddViolation(Reason, APlan.Directories[Index].RelPath,
          'Target "' + APlan.Directories[Index].RelPath +
          '" is not a safe path.')
      else
      begin
        Full := IncludeTrailingPathDelimiter(ATargetDir) +
          RelToNative(APlan.Directories[Index].RelPath);
        if FileExists(Full) and not DirectoryExists(Full) then
          AddViolation(PlanReasonSilentOverwrite,
            APlan.Directories[Index].RelPath,
            'Target "' + APlan.Directories[Index].RelPath +
            '" is an existing file.');
      end;
      CheckTargetKey(APlan.Directories[Index].RelPath, ExactSeen,
        FoldedSeen);
    end;
    for Index := 0 to APlan.FileCount - 1 do
    begin
      CheckFileEntry(APlan.Files[Index]);
      CheckTargetKey(APlan.Files[Index].RelPath, ExactSeen,
        FoldedSeen);
    end;
  finally
    ExactSeen.Free;
    FoldedSeen.Free;
  end;
  CheckGraphEntries;
  CheckDependencyEntries;
  CheckPostActionEntries;
  TotalBytes := 0;
  for Index := 0 to APlan.FileCount - 1 do
    TotalBytes := TotalBytes + Length(APlan.Files[Index].Content);
  if TotalBytes > PlanMaxTotalBytes then
    AddViolation(PlanReasonTooLarge, '',
      'The plan output exceeds the total size bound.');
  Result.IsValid := Length(Violations) = 0;
  Result.Violations := Violations;
end;

procedure TTyPlanStager.Stage(const APlan: TTyGenerationPlan;
  const AStagingDir: string);
var
  Full, Parent: string;
  Index: Integer;
begin
  if (APlan = nil) or not APlan.IsResolved then
    raise ETyPlanError.Create('Generation plan is not resolved.');
  if not ForceDirectories(AStagingDir) then
    raise ETyPlanError.Create('Could not stage into "' + AStagingDir +
      '".');
  for Index := 0 to APlan.DirectoryCount - 1 do
  begin
    Full := IncludeTrailingPathDelimiter(AStagingDir) +
      RelToNative(APlan.Directories[Index].RelPath);
    if not ForceDirectories(Full) then
      raise ETyPlanError.Create('Could not stage directory "' +
        APlan.Directories[Index].RelPath + '".');
  end;
  for Index := 0 to APlan.FileCount - 1 do
  begin
    Full := IncludeTrailingPathDelimiter(AStagingDir) +
      RelToNative(APlan.Files[Index].RelPath);
    Parent := ExtractFileDir(Full);
    if not ForceDirectories(Parent) then
      raise ETyPlanError.Create('Could not stage directory "' +
        Parent + '".');
    WriteFileBytes(Full, StagedBytesFor(APlan.Files[Index]));
  end;
end;

procedure TTyPlanStager.DiscardStaging(const AStagingDir: string);
begin
  if DirectoryExists(AStagingDir) then
    DeleteTree(AStagingDir);
end;

function TTyPlanCommitter.Commit(const APlan: TTyGenerationPlan;
  const AStagingDir, ATargetDir: string): TTyCommitResult;
begin
  Result := Commit(APlan, AStagingDir, ATargetDir, nil);
end;

function TTyPlanCommitter.Commit(const APlan: TTyGenerationPlan;
  const AStagingDir, ATargetDir: string;
  ADocuments: TTyDocumentStore): TTyCommitResult;
type
  TCommitStep = record
    Seq: Integer;
    Op: string;
    RelPath: string;
    FileIndex: Integer;
    IsDir: Boolean;
    NeedsWrite: Boolean;
    CreatedDir: Boolean;
    Existed: Boolean;
    HashBefore: string;
    HashAfter: string;
    BackupPath: string;
    DocRouted: Boolean;
    DocPriorText: UnicodeString;
  end;
var
  BackupDir: string;
  Completed: array of TCommitStep;
  GraphError, GraphFailedRel: string;
  GraphOk: Boolean;
  GraphStarted: QWord;
  Journal: TFileStream;
  Steps: array of TCommitStep;
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;

  procedure AppendLine(const ALine: string);
  var
    Bytes: RawByteString;
  begin
    Bytes := RawByteString(Utf8Encode(ALine + sLineBreak));
    if Length(Bytes) > 0 then
      Journal.WriteBuffer(Bytes[1], Length(Bytes));
  end;

  function HashJson(const AHash: string; AHas: Boolean): string;
  begin
    if AHas then
      Result := '"' + AHash + '"'
    else
      Result := 'null';
  end;

  procedure AppendStart(const AStep: TCommitStep);
  begin
    AppendLine('{"v":1,"seq":' + IntToStr(AStep.Seq) + ',"op":"' +
      AStep.Op + '","dst":"' + EscapeJson(AStep.RelPath) +
      '","status":"start","hashBefore":' +
      HashJson(AStep.HashBefore, AStep.Existed) + '}');
  end;

  procedure AppendDone(const AStep: TCommitStep; AElapsed: QWord);
  begin
    AppendLine('{"v":1,"seq":' + IntToStr(AStep.Seq) + ',"op":"' +
      AStep.Op + '","dst":"' + EscapeJson(AStep.RelPath) +
      '","status":"done","hashBefore":' +
      HashJson(AStep.HashBefore, AStep.Existed) + ',"hashAfter":"' +
      AStep.HashAfter + '","ms":' + IntToStr(AElapsed) + '}');
  end;

  procedure AppendFailed(const AStep: TCommitStep;
    const AError: string; AElapsed: QWord);
  begin
    AppendLine('{"v":1,"seq":' + IntToStr(AStep.Seq) + ',"op":"' +
      AStep.Op + '","dst":"' + EscapeJson(AStep.RelPath) +
      '","status":"failed","hashBefore":' +
      HashJson(AStep.HashBefore, AStep.Existed) +
      ',"hashAfter":null,"error":"' + EscapeJson(AError) +
      '","ms":' + IntToStr(AElapsed) + '}');
  end;

  procedure AppendRolledBack(const AStep: TCommitStep);
  begin
    AppendLine('{"v":1,"seq":' + IntToStr(AStep.Seq) + ',"op":"' +
      AStep.Op + '","dst":"' + EscapeJson(AStep.RelPath) +
      '","status":"rolledback"}');
  end;

  procedure AppendGraphFailed(const ARelPath, AErrorText: string;
    AElapsed: QWord);
  begin
    AppendLine('{"v":1,"seq":' + IntToStr(Length(Steps) + 1) +
      ',"op":"' + PlanOpGraphEdit + '","dst":"' +
      EscapeJson(ARelPath) + '","status":"failed","hashBefore":null' +
      ',"hashAfter":null,"error":"' + EscapeJson(AErrorText) +
      '","ms":' + IntToStr(AElapsed) + '}');
  end;

  procedure NoteNonRecoverable(const AStep: TCommitStep;
    const AError: string);
  begin
    SetLength(Result.NonRecoverable,
      Length(Result.NonRecoverable) + 1);
    Result.NonRecoverable[High(Result.NonRecoverable)] :=
      'Could not roll back "' + AStep.RelPath + '" (' + AStep.Op +
      '): ' + AError;
  end;

  procedure UndoStep(const AStep: TCommitStep);
  var
    DocAt: Integer;
    Full: string;
  begin
    Full := StepTargetPath(ATargetDir, AStep.RelPath);
    if AStep.IsDir then
    begin
      if AStep.CreatedDir then
        RemoveStepDirectory(AStep.Seq, Full);
      Exit;
    end;
    if AStep.BackupPath <> '' then
      RestoreStepFile(AStep.Seq, AStep.BackupPath, Full)
    else
      RemoveStepFile(AStep.Seq, Full);
    if AStep.DocRouted and Assigned(ADocuments) then
    begin
      DocAt := ADocuments.IndexOfPath(Full);
      if DocAt >= 0 then
        ADocuments.Documents[DocAt].ReplaceText(AStep.DocPriorText);
    end;
  end;

  procedure RollBackCompleted;
  var
    Slot: Integer;
  begin
    for Slot := High(Completed) downto 0 do
      try
        UndoStep(Completed[Slot]);
        AppendRolledBack(Completed[Slot]);
        Inc(Result.StepsRolledBack);
      except
        on E: Exception do
          NoteNonRecoverable(Completed[Slot], E.Message);
      end;
  end;

  procedure CleanFailedStep(const AStep: TCommitStep);
  var
    DocAt: Integer;
    Full: string;
  begin
    Full := StepTargetPath(ATargetDir, AStep.RelPath);
    try
      if AStep.IsDir then
      begin
        if AStep.CreatedDir then
          RemoveStepDirectory(AStep.Seq, Full);
        Exit;
      end;
      if AStep.BackupPath <> '' then
      begin
        if FileExists(AStep.BackupPath) then
          RestoreStepFile(AStep.Seq, AStep.BackupPath, Full);
        Exit;
      end;
      if FileExists(Full) then
        RemoveStepFile(AStep.Seq, Full);
    except
      on E: Exception do
        NoteNonRecoverable(AStep, E.Message);
    end;
    if AStep.DocRouted and Assigned(ADocuments) then
      try
        DocAt := ADocuments.IndexOfPath(Full);
        if DocAt >= 0 then
          ADocuments.Documents[DocAt].ReplaceText(
            AStep.DocPriorText);
      except
        on E: Exception do
          NoteNonRecoverable(AStep, E.Message);
      end;
  end;

  procedure BuildSteps;
  var
    Entry: TTyPlanFile;
    Full: string;
    Index: Integer;
    Staged: RawByteString;
  begin
    SetLength(Steps, 0);
    for Index := 0 to APlan.DirectoryCount - 1 do
    begin
      SetLength(Steps, Length(Steps) + 1);
      Steps[High(Steps)].Seq := Length(Steps);
      Steps[High(Steps)].Op := PlanOpCreateDir;
      Steps[High(Steps)].RelPath := APlan.Directories[Index].RelPath;
      Steps[High(Steps)].FileIndex := -1;
      Steps[High(Steps)].IsDir := True;
      Steps[High(Steps)].NeedsWrite := True;
      Steps[High(Steps)].BackupPath := '';
    end;
    for Index := 0 to APlan.FileCount - 1 do
    begin
      Entry := APlan.Files[Index];
      Full := StepTargetPath(ATargetDir, Entry.RelPath);
      Staged := StagedBytesFor(Entry);
      SetLength(Steps, Length(Steps) + 1);
      Steps[High(Steps)].Seq := Length(Steps);
      Steps[High(Steps)].RelPath := Entry.RelPath;
      Steps[High(Steps)].FileIndex := Index;
      Steps[High(Steps)].IsDir := False;
      Steps[High(Steps)].BackupPath := '';
      if Entry.Operation = popModifyFile then
        Steps[High(Steps)].Op := PlanOpModifyFile
      else
        Steps[High(Steps)].Op := PlanOpCreateFile;
      Steps[High(Steps)].Existed := FileExists(Full);
      if Steps[High(Steps)].Existed then
        Steps[High(Steps)].HashBefore := HashOfBytes(
          ReadFileBytes(Full))
      else
        Steps[High(Steps)].HashBefore := '';
      if StagedEqualsDisk(Full, Staged) then
      begin
        Steps[High(Steps)].NeedsWrite := False;
        Steps[High(Steps)].HashAfter :=
          Steps[High(Steps)].HashBefore;
      end
      else if SameText(Entry.Decision, PlanDecisionKeep) then
      begin
        Steps[High(Steps)].NeedsWrite := False;
        Steps[High(Steps)].HashAfter :=
          Steps[High(Steps)].HashBefore;
      end
      else
      begin
        Steps[High(Steps)].NeedsWrite := True;
        Steps[High(Steps)].HashAfter := HashOfBytes(Staged);
        if Steps[High(Steps)].Existed then
          Steps[High(Steps)].BackupPath :=
            IncludeTrailingPathDelimiter(BackupDir) + 'seq' +
            IntToStr(Length(Steps)) + '.bak';
      end;
    end;
  end;

  procedure ExecuteSteps;
  var
    DocAt: Integer;
    Document: TTyDocument;
    Elapsed: QWord;
    Entry: TTyPlanFile;
    Full, Parent: string;
    Slot: Integer;
    Started: QWord;
    Staged: RawByteString;
  begin
    for Slot := 0 to High(Steps) do
    begin
      Started := GetTickCount64;
      if Steps[Slot].IsDir then
      begin
        Steps[Slot].Existed := DirectoryExists(
          StepTargetPath(ATargetDir, Steps[Slot].RelPath));
        Steps[Slot].CreatedDir := not Steps[Slot].Existed;
      end;
      AppendStart(Steps[Slot]);
      try
        Full := StepTargetPath(ATargetDir, Steps[Slot].RelPath);
        if not IsWithinDir(ATargetDir, Full) then
          raise ETyPlanError.Create('Target "' +
            Steps[Slot].RelPath + '" escapes the destination.');
        if Steps[Slot].IsDir then
          MakeStepDirectory(Steps[Slot].Seq, Full)
        else if Steps[Slot].NeedsWrite then
        begin
          Entry := APlan.Files[Steps[Slot].FileIndex];
          Staged := StagedBytesFor(Entry);
          Parent := ExtractFileDir(Full);
          if not ForceDirectories(Parent) then
            raise ETyPlanError.Create('Could not create "' +
              Parent + '".');
          if (Steps[Slot].Op = PlanOpModifyFile) and
            (Steps[Slot].BackupPath = '') and not FileExists(Full) then
            raise ETyPlanError.Create('Modify target "' +
              Steps[Slot].RelPath + '" does not exist.');
          DocAt := -1;
          if Assigned(ADocuments) then
            DocAt := ADocuments.IndexOfPath(Full);
          if (DocAt >= 0) and (Entry.Role = pfrBinary) then
            raise ETyPlanError.Create(
              'The binary target has an open document (' +
              PlanReasonBinaryOpenDocument + '): ' + Full + '.');
          if DocAt >= 0 then
          begin
            Document := ADocuments.Documents[DocAt];
            if Document.Modified then
              raise ETyPlanError.Create(
                'The document has unsaved changes: ' + Full + '.');
            if Document.ExternallyChanged then
              Document.Reload;
            Steps[Slot].DocPriorText := Document.Text;
            if Steps[Slot].BackupPath <> '' then
              BackupStepFile(Steps[Slot].Seq, Full,
                Steps[Slot].BackupPath);
            Document.ReplaceText(DecodeStagedText(Staged));
            Steps[Slot].DocRouted := True;
            Document.Save;
            Steps[Slot].HashAfter :=
              HashOfBytes(ReadFileBytes(Full));
          end
          else
          begin
            if Steps[Slot].BackupPath <> '' then
              BackupStepFile(Steps[Slot].Seq, Full,
                Steps[Slot].BackupPath);
            WriteStepFile(Steps[Slot].Seq, Full, Staged);
          end;
        end;
        Elapsed := GetTickCount64 - Started;
        AppendDone(Steps[Slot], Elapsed);
        Inc(Result.StepsCommitted);
        if (Steps[Slot].IsDir and Steps[Slot].CreatedDir) or
          ((not Steps[Slot].IsDir) and Steps[Slot].NeedsWrite) then
        begin
          SetLength(Completed, Length(Completed) + 1);
          Completed[High(Completed)] := Steps[Slot];
        end;
      except
        on E: Exception do
        begin
          Elapsed := GetTickCount64 - Started;
          AppendFailed(Steps[Slot], E.Message, Elapsed);
          Result.Success := False;
          Result.FailedSeq := Steps[Slot].Seq;
          Result.Error := E.Message;
          CleanFailedStep(Steps[Slot]);
          RollBackCompleted;
          Exit;
        end;
      end;
    end;
    GraphStarted := GetTickCount64;
    try
      GraphOk := ApplyGraphEdits(APlan, GraphError, GraphFailedRel);
    except
      on E: Exception do
      begin
        GraphOk := False;
        GraphError := E.Message;
        GraphFailedRel := '';
      end;
    end;
    if not GraphOk then
    begin
      if GraphFailedRel = '' then
        GraphFailedRel := 'graph';
      AppendGraphFailed(GraphFailedRel, GraphError,
        GetTickCount64 - GraphStarted);
      Result.Success := False;
      Result.FailedSeq := Length(Steps) + 1;
      Result.Error := GraphError;
      RollBackCompleted;
      Exit;
    end;
    Result.Success := True;
  end;

begin
  Result := Default(TTyCommitResult);
  SetLength(Completed, 0);
  if (APlan = nil) or not APlan.IsResolved then
    raise ETyPlanError.Create('Generation plan is not resolved.');
  Validator := TTyPlanValidator.Create;
  try
    Validation := Validator.Validate(APlan, ATargetDir);
  finally
    Validator.Free;
  end;
  if not Validation.IsValid then
    raise ETyPlanError.Create('Generation plan is invalid: ' +
      Validation.Violations[0].Reason + ' on "' +
      Validation.Violations[0].Target + '".');
  if not ForceDirectories(AStagingDir) then
    raise ETyPlanError.Create('Could not stage into "' + AStagingDir +
      '".');
  BackupDir := IncludeTrailingPathDelimiter(AStagingDir) +
    PlanBackupFolderName;
  if not ForceDirectories(BackupDir) then
    raise ETyPlanError.Create('Could not create "' + BackupDir +
      '".');
  if not ForceDirectories(ATargetDir) then
    raise ETyPlanError.Create('Could not create "' + ATargetDir +
      '".');
  Result.JournalPath := IncludeTrailingPathDelimiter(AStagingDir) +
    PlanJournalName;
  Result.GraphEditsPending := APlan.GraphEditCount;
  Result.DependenciesPending := APlan.DependencyCount;
  BeforeBuildSteps;
  BuildSteps;
  if FileExists(Result.JournalPath) then
    Journal := TFileStream.Create(Result.JournalPath,
      fmOpenWrite or fmShareDenyWrite)
  else
    Journal := TFileStream.Create(Result.JournalPath, fmCreate);
  try
    Journal.Seek(0, soFromEnd);
    ExecuteSteps;
  finally
    Journal.Free;
  end;
end;

procedure TTyPlanCommitter.BeforeBuildSteps;
begin
end;

function TTyPlanCommitter.ApplyGraphEdits(
  const APlan: TTyGenerationPlan;
  out AError, AFailedRelPath: string): Boolean;
begin
  AError := '';
  AFailedRelPath := '';
  Result := True;
end;

function TTyPlanCommitter.StepTargetPath(const ATargetDir,
  ARelPath: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ATargetDir) +
    RelToNative(ARelPath);
end;

procedure TTyPlanCommitter.WriteStepFile(ASeq: Integer;
  const APath: string; const ABytes: RawByteString);
begin
  try
    WriteFileBytes(APath, ABytes);
  except
    on E: Exception do
      raise ETyPlanError.Create('Could not write "' + APath +
        '": ' + E.Message);
  end;
end;

procedure TTyPlanCommitter.BackupStepFile(ASeq: Integer;
  const ASource, ABackup: string);
begin
  CopyBytesFile(ASource, ABackup);
end;

procedure TTyPlanCommitter.RestoreStepFile(ASeq: Integer;
  const ABackup, ATarget: string);
begin
  CopyBytesFile(ABackup, ATarget);
end;

procedure TTyPlanCommitter.RemoveStepFile(ASeq: Integer;
  const APath: string);
begin
  if FileExists(APath) and not SysUtils.DeleteFile(APath) then
    raise ETyPlanError.Create('Could not remove "' + APath + '".');
end;

procedure TTyPlanCommitter.MakeStepDirectory(ASeq: Integer;
  const APath: string);
begin
  if not ForceDirectories(APath) then
    raise ETyPlanError.Create('Could not create "' + APath + '".');
end;

procedure TTyPlanCommitter.RemoveStepDirectory(ASeq: Integer;
  const APath: string);
begin
  if DirectoryExists(APath) and not RemoveDir(APath) then
    raise ETyPlanError.Create('Could not remove "' + APath + '".');
end;

end.
