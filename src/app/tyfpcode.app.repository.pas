unit tyfpcode.app.repository;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.backgroundjob, tyfpcode.core.process,
  tyfpcode.vcs.comparison, tyfpcode.vcs.gitlog, tyfpcode.vcs.gitrunner;

const
  RevisionHead = 'HEAD';
  RevisionIndex = ':';
  RevisionWorkingTree = '';
  RevisionNothing = '-';
  HistoryPageSize = 200;
  FileLookEveryMs = QWord(1000);
  LargestComparedBytes = 16 * 1024 * 1024;

type
  TTyRepositoryAction = (rpaNone, rpaFetch, rpaPull, rpaPush, rpaSwitch,
    rpaCreateBranch, rpaStage, rpaUnstage);

  TTyRepositoryDone = procedure(AAction: TTyRepositoryAction;
    ASucceeded: Boolean; const AText: string) of object;

  TTyDifferenceSpec = record
    Path: string;
    OldPath: string;
    Left: string;
    Right: string;
  end;

  TTyBlob = record
    Known: Boolean;
    Missing: Boolean;
    Mode: string;
    Id: string;
    Bytes: RawByteString;
  end;

  TTyDifference = class
  private
    FAsked: Integer;
    FComparison: TTyComparison;
    FFileStamp: string;
    FFailure: string;
    FJobs: TTyBackgroundJobs;
    FLeft: TTyBlob;
    FNextLeft: TTyBlob;
    FNextRight: TTyBlob;
    FReady: Boolean;
    FRevision: QWord;
    FRight: TTyBlob;
    FSpec: TTyDifferenceSpec;
    FWanted: Boolean;
  public
    constructor Create(const ASpec: TTyDifferenceSpec);
    destructor Destroy; override;
    function HasLines: Boolean;
    function CanStage: Boolean;
    function CanUnstage: Boolean;
    function Id: string;
    function Title: string;
    property Comparison: TTyComparison read FComparison;
    property Failure: string read FFailure;
    property Left: TTyBlob read FLeft;
    property Right: TTyBlob read FRight;
    property Ready: Boolean read FReady;
    property Revision: QWord read FRevision;
    property Spec: TTyDifferenceSpec read FSpec;
  end;

  TTyHistory = class
  private
    FAskedCommits: Integer;
    FAskedCount: Integer;
    FAskedFiles: Integer;
    FAskedFor: string;
    FComplete: Boolean;
    FCommits: TTyCommits;
    FFailure: string;
    FFiles: TTyCommitFiles;
    FFilesOf: string;
    FPath: string;
    FRenews: Boolean;
    FRevision: QWord;
  public
    constructor Create(const APath: string);
    function Id: string;
    function Title: string;
    function IsReading: Boolean;
    property Commits: TTyCommits read FCommits;
    property Complete: Boolean read FComplete;
    property Failure: string read FFailure;
    property Files: TTyCommitFiles read FFiles;
    property FilesOf: string read FFilesOf;
    property Path: string read FPath;
    property Revision: QWord read FRevision;
  end;

  TTyBlamed = class
  private
    FAsked: Integer;
    FBlame: TTyBlame;
    FFailure: string;
    FPath: string;
    FReady: Boolean;
    FRevision: QWord;
  public
    constructor Create(const APath: string);
    function Id: string;
    function Title: string;
    property Blame: TTyBlame read FBlame;
    property Failure: string read FFailure;
    property Path: string read FPath;
    property Ready: Boolean read FReady;
    property Revision: QWord read FRevision;
  end;

  TTyStep = (rstNone, rstOnly, rstUpstream, rstRemote, rstPush, rstCheck,
    rstWrite, rstEnter);

  TTyRepositoryDesk = class
  private
    FAction: TTyRepositoryAction;
    FAskedBranches: Integer;
    FBlames: array of TTyBlamed;
    FBranches: TTyBranches;
    FBranchesKnown: Boolean;
    FBranchRevision: QWord;
    FContent: RawByteString;
    FDifferences: array of TTyDifference;
    FFilters: Boolean;
    FHistories: array of TTyHistory;
    FHistoryPage: Integer;
    FIndexId: string;
    FKey: string;
    FLookedAt: QWord;
    FMode: string;
    FOnDone: TTyRepositoryDone;
    FOnText: TTyGitTextEvent;
    FPath: string;
    FReader: TTyGitRunner;
    FRoot: string;
    FStep: TTyStep;
    FTemporary: string;
    FWorker: TTyGitRunner;
    function Begin_(AAction: TTyRepositoryAction): Boolean;
    function TakeBlob(const AAnswer: TTyGitAnswer; const ARevision: string;
      var ABlob: TTyBlob): Boolean;
    procedure AskBlob(ADifference: TTyDifference; ALeftSide: Boolean);
    procedure AskCommits(AHistory: TTyHistory);
    procedure Compare(ADifference: TTyDifference);
    procedure Continue_(ADifference: TTyDifference);
    procedure EnterIndex(const AId: string);
    procedure FinishAction(ASucceeded: Boolean; const AText: string);
    procedure HandleReader(const AAnswer: TTyGitAnswer);
    procedure HandleText(const AText: string);
    procedure HandleWorker(const AAnswer: TTyGitAnswer);
    procedure LookAtFiles;
    procedure ReadDifference(ADifference: TTyDifference);
    procedure SetRoot(const AValue: string);
    procedure TakeComparison(ADifference: TTyDifference);
    procedure WriteContent;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const AGitExecutable: string);
    destructor Destroy; override;
    function Fetch: Boolean;
    function Pull: Boolean;
    function Push: Boolean;
    function SwitchTo(const ABranch: TTyBranch): Boolean;
    function CreateBranch(const AName: string): Boolean;
    function StageChange(ADifference: TTyDifference;
      AChange: Integer): Boolean;
    function UnstageChange(ADifference: TTyDifference;
      AChange: Integer): Boolean;
    procedure Cancel;
    procedure AskBranches;
    function OpenDifference(const ASpec: TTyDifferenceSpec): TTyDifference;
    function OpenHistory(const APath: string): TTyHistory;
    function OpenBlame(const APath: string): TTyBlamed;
    procedure MoreHistory(AHistory: TTyHistory);
    procedure ReadFiles(AHistory: TTyHistory; const ACommit: string);
    procedure ClosePage(const AId: string);
    function PageOf(const AId: string): TObject;
    procedure Follow(const AKey: string);
    procedure Poll;
    function IsReading: Boolean;
    function FullPath(const APath: string): string;
    function RelativePath(const APath: string): string;
    property Action: TTyRepositoryAction read FAction;
    property Branches: TTyBranches read FBranches;
    property BranchesKnown: Boolean read FBranchesKnown;
    property BranchRevision: QWord read FBranchRevision;
    function ReaderIsStopping: Boolean;
    property HistoryPage: Integer read FHistoryPage write FHistoryPage;
    property OnDone: TTyRepositoryDone read FOnDone write FOnDone;
    property OnText: TTyGitTextEvent read FOnText write FOnText;
    property Root: string read FRoot write SetRoot;
  end;

resourcestring
  RepositoryNoRemote = 'The repository has no remote to push to.';
  RepositoryIndexMoved =
    'The index changed meanwhile. Look at the difference again.';
  RepositoryTooLarge = 'The file is too large to compare.';
  RepositoryTitleWorkingTree = '%s (Working Tree)';
  RepositoryTitleIndex = '%s (Index)';
  RepositoryTitleCommit = '%s (%s)';
  RepositoryTitleHistory = 'History';
  RepositoryTitleFileHistory = '%s (History)';
  RepositoryTitleBlame = '%s (Blame)';

function DifferenceSpec(const APath, ALeft, ARight: string;
  const AOldPath: string = ''): TTyDifferenceSpec;

implementation

const
  OrdinaryMode = '100644';
  NoCommitYet = 'object name HEAD';
  TemporaryFormat = 'tyfpcode-stage-%d-%d.tmp';

var
  TemporaryFiles: Integer = 0;

type
  TTyComparisonJob = class(TTyJob)
  public
    Comparison: TTyComparison;
    Left: RawByteString;
    Right: RawByteString;
    procedure Run; override;
  end;

procedure TTyComparisonJob.Run;
begin
  Comparison := CompareSides(ReadSide(Left), ReadSide(Right), @StillWanted);
end;

function DifferenceSpec(const APath, ALeft, ARight,
  AOldPath: string): TTyDifferenceSpec;
begin
  Result.Path := APath;
  Result.OldPath := AOldPath;
  Result.Left := ALeft;
  Result.Right := ARight;
end;

constructor TTyDifference.Create(const ASpec: TTyDifferenceSpec);
begin
  inherited Create;
  FSpec := ASpec;
  FWanted := True;
  FJobs := TTyBackgroundJobs.Create;
end;

destructor TTyDifference.Destroy;
begin
  FJobs.Free;
  inherited Destroy;
end;

function TTyDifference.Id: string;
begin
  Result := 'difference:' + FSpec.Left + '..' + FSpec.Right + ':' +
    FSpec.Path;
end;

function TTyDifference.Title: string;
begin
  if FSpec.Right = RevisionWorkingTree then
    Result := Format(RepositoryTitleWorkingTree,
      [ExtractFileName(FSpec.Path)])
  else if FSpec.Right = RevisionIndex then
    Result := Format(RepositoryTitleIndex, [ExtractFileName(FSpec.Path)])
  else
    Result := Format(RepositoryTitleCommit, [ExtractFileName(FSpec.Path),
      Copy(FSpec.Right, 1, 8)]);
end;

function TTyDifference.CanStage: Boolean;
begin
  Result := FReady and (FSpec.Left = RevisionIndex) and
    (FSpec.Right = RevisionWorkingTree) and HasLines and
    (Length(FComparison.Changes) > 0);
end;

function TTyDifference.CanUnstage: Boolean;
begin
  Result := FReady and (FSpec.Left = RevisionHead) and
    (FSpec.Right = RevisionIndex) and HasLines and
    (Length(FComparison.Changes) > 0);
end;

function TTyDifference.HasLines: Boolean;
begin
  Result := not FComparison.Left.Binary and not FComparison.Right.Binary;
end;

constructor TTyHistory.Create(const APath: string);
begin
  inherited Create;
  FPath := APath;
end;

function TTyHistory.Id: string;
begin
  Result := 'history:' + FPath;
end;

function TTyHistory.Title: string;
begin
  if FPath = '' then
    Result := RepositoryTitleHistory
  else
    Result := Format(RepositoryTitleFileHistory, [ExtractFileName(FPath)]);
end;

function TTyHistory.IsReading: Boolean;
begin
  Result := FAskedCommits > 0;
end;

constructor TTyBlamed.Create(const APath: string);
begin
  inherited Create;
  FPath := APath;
end;

function TTyBlamed.Id: string;
begin
  Result := 'blame:' + FPath;
end;

function TTyBlamed.Title: string;
begin
  Result := Format(RepositoryTitleBlame, [ExtractFileName(FPath)]);
end;

constructor TTyRepositoryDesk.Create(const AProcesses: ITyProcessFactory;
  const AGitExecutable: string);
begin
  inherited Create;
  FHistoryPage := HistoryPageSize;
  FReader := TTyGitRunner.Create(AProcesses, AGitExecutable);
  FReader.OnAnswer := @HandleReader;
  FWorker := TTyGitRunner.Create(AProcesses, AGitExecutable);
  FWorker.OnAnswer := @HandleWorker;
  FWorker.OnText := @HandleText;
end;

destructor TTyRepositoryDesk.Destroy;
begin
  FOnDone := nil;
  FOnText := nil;
  SetRoot('');
  FWorker.Free;
  FReader.Free;
  if FTemporary <> '' then
    SysUtils.DeleteFile(FTemporary);
  inherited Destroy;
end;

procedure TTyRepositoryDesk.SetRoot(const AValue: string);
var
  Blamed: TTyBlamed;
  Difference: TTyDifference;
  History: TTyHistory;
begin
  if SameText(FRoot, AValue) then
    Exit;
  FRoot := AValue;
  FReader.Cancel;
  for Difference in FDifferences do
    Difference.Free;
  for History in FHistories do
    History.Free;
  for Blamed in FBlames do
    Blamed.Free;
  FDifferences := nil;
  FHistories := nil;
  FBlames := nil;
  FBranches := nil;
  FBranchesKnown := False;
  FKey := '';
  Inc(FBranchRevision);
end;

function TTyRepositoryDesk.FullPath(const APath: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + SetDirSeparators(APath);
end;

function TTyRepositoryDesk.RelativePath(const APath: string): string;
var
  Folder: string;
begin
  Folder := IncludeTrailingPathDelimiter(FRoot);
  Result := '';
  if (FRoot <> '') and SameText(Copy(APath, 1, Length(Folder)), Folder) then
    Result := StringReplace(Copy(APath, Length(Folder) + 1, MaxInt),
      PathDelim, '/', [rfReplaceAll]);
end;

procedure TTyRepositoryDesk.HandleText(const AText: string);
begin
  if Assigned(FOnText) then
    FOnText(AText);
end;

function TTyRepositoryDesk.Begin_(AAction: TTyRepositoryAction): Boolean;
begin
  Result := (FAction = rpaNone) and (FRoot <> '');
  if not Result then
    Exit;
  FAction := AAction;
  FStep := rstOnly;
end;

procedure TTyRepositoryDesk.FinishAction(ASucceeded: Boolean;
  const AText: string);
var
  Difference: TTyDifference;
  Done: TTyRepositoryAction;
begin
  Done := FAction;
  FAction := rpaNone;
  FStep := rstNone;
  FContent := '';
  if FTemporary <> '' then
    SysUtils.DeleteFile(FTemporary);
  FTemporary := '';
  if Done in [rpaStage, rpaUnstage] then
    for Difference in FDifferences do
      if Difference.Spec.Path = FPath then
        Difference.FWanted := True;
  if ASucceeded and FBranchesKnown and
    (Done in [rpaFetch, rpaPull, rpaPush, rpaSwitch, rpaCreateBranch]) then
    AskBranches;
  if Assigned(FOnDone) then
    FOnDone(Done, ASucceeded, AText);
end;

function TTyRepositoryDesk.Fetch: Boolean;
begin
  Result := Begin_(rpaFetch);
  if Result then
    FWorker.Ask(FRoot, ['fetch', '--all']);
end;

function TTyRepositoryDesk.Pull: Boolean;
begin
  Result := Begin_(rpaPull);
  if Result then
    FWorker.Ask(FRoot, ['pull', '--no-edit']);
end;

function TTyRepositoryDesk.Push: Boolean;
begin
  Result := Begin_(rpaPush);
  if not Result then
    Exit;
  FStep := rstUpstream;
  FWorker.Ask(FRoot, ['for-each-ref', '--format=%(HEAD)%(upstream)',
    'refs/heads']);
end;

function TTyRepositoryDesk.SwitchTo(const ABranch: TTyBranch): Boolean;
begin
  Result := Begin_(rpaSwitch);
  if not Result then
    Exit;
  if ABranch.Remote = '' then
    FWorker.Ask(FRoot, ['switch', ABranch.Name])
  else
    FWorker.Ask(FRoot, ['switch', '--track', ABranch.Name]);
end;

function TTyRepositoryDesk.CreateBranch(const AName: string): Boolean;
begin
  Result := Begin_(rpaCreateBranch);
  if Result then
    FWorker.Ask(FRoot, ['switch', '--create', AName]);
end;

procedure TTyRepositoryDesk.Cancel;
begin
  FWorker.Cancel;
end;

function TTyRepositoryDesk.StageChange(ADifference: TTyDifference;
  AChange: Integer): Boolean;
begin
  Result := ADifference.CanStage and (AChange >= 0) and
    (AChange <= High(ADifference.Comparison.Changes)) and
    Begin_(rpaStage);
  if not Result then
    Exit;
  FPath := ADifference.Spec.Path;
  FIndexId := ADifference.Left.Id;
  FMode := ADifference.Left.Mode;
  FFilters := Pos(#13#10, ADifference.Left.Bytes) = 0;
  FContent := TakeChange(ADifference.Comparison, AChange, True);
  if ADifference.Right.Missing then
    FMode := ''
  else if FMode = '' then
    FMode := OrdinaryMode;
  FStep := rstCheck;
  FWorker.Ask(FRoot, ['ls-files', '--stage', '-z', '--',
    ':(literal)' + FPath]);
end;

function TTyRepositoryDesk.UnstageChange(ADifference: TTyDifference;
  AChange: Integer): Boolean;
begin
  Result := ADifference.CanUnstage and (AChange >= 0) and
    (AChange <= High(ADifference.Comparison.Changes)) and
    Begin_(rpaUnstage);
  if not Result then
    Exit;
  FPath := ADifference.Spec.Path;
  FIndexId := ADifference.Right.Id;
  FMode := ADifference.Right.Mode;
  FFilters := False;
  FContent := TakeChange(ADifference.Comparison, AChange, False);
  if ADifference.Right.Missing then
    FMode := ADifference.Left.Mode
  else if ADifference.Left.Missing and
    (Length(ADifference.Comparison.Changes) = 1) then
    FMode := '';
  FStep := rstCheck;
  FWorker.Ask(FRoot, ['ls-files', '--stage', '-z', '--',
    ':(literal)' + FPath]);
end;

function ReadEntry(const AOutput: RawByteString; out AMode,
  AId: string): Boolean;
var
  Entry: string;
  Part: TStringArray;
begin
  AMode := '';
  AId := '';
  Entry := Copy(AOutput, 1, Pos(#9, AOutput) - 1);
  Part := Entry.Split([' ']);
  Result := Length(Part) >= 3;
  if not Result then
    Exit;
  AMode := Part[0];
  if Part[1] = 'blob' then
    AId := Part[2]
  else
    AId := Part[1];
end;

procedure TTyRepositoryDesk.WriteContent;
var
  Stream: TFileStream;
begin
  Inc(TemporaryFiles);
  FTemporary := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    Format(TemporaryFormat, [GetProcessID, TemporaryFiles]);
  Stream := TFileStream.Create(FTemporary, fmCreate);
  try
    if FContent <> '' then
      Stream.WriteBuffer(FContent[1], Length(FContent));
  finally
    Stream.Free;
  end;
  FStep := rstWrite;
  if FFilters then
    FWorker.Ask(FRoot, ['-c', 'core.safecrlf=false', 'hash-object', '-w',
      '--path=' + FPath, '--', FTemporary])
  else
    FWorker.Ask(FRoot, ['hash-object', '-w', '--no-filters', '--',
      FTemporary]);
end;

procedure TTyRepositoryDesk.EnterIndex(const AId: string);
begin
  FStep := rstEnter;
  if FMode = '' then
    FWorker.Ask(FRoot, ['update-index', '--force-remove', '--', FPath])
  else
    FWorker.Ask(FRoot, ['update-index', '--add', '--cacheinfo',
      FMode + ',' + AId + ',' + FPath]);
end;

procedure TTyRepositoryDesk.HandleWorker(const AAnswer: TTyGitAnswer);
var
  Id, Line, Mode, Remote: string;
begin
  if not AAnswer.Succeeded then
  begin
    if AAnswer.Cancelled then
      FinishAction(False, AAnswer.Error)
    else
      FinishAction(False, GitSentence(AAnswer.Error));
    Exit;
  end;
  case FStep of
    rstUpstream:
      begin
        for Line in string(AAnswer.Output).Split([#10]) do
          if (Copy(Line, 1, 1) = '*') and (Trim(Line) <> '*') then
          begin
            FStep := rstPush;
            FWorker.Ask(FRoot, ['push']);
            Exit;
          end;
        FStep := rstRemote;
        FWorker.Ask(FRoot, ['remote']);
      end;
    rstRemote:
      begin
        Remote := '';
        for Line in string(AAnswer.Output).Split([#10]) do
          if (Trim(Line) = 'origin') or
            ((Trim(Line) <> '') and (Remote = '')) then
            Remote := Trim(Line);
        if Remote = '' then
        begin
          FinishAction(False, RepositoryNoRemote);
          Exit;
        end;
        FStep := rstPush;
        FWorker.Ask(FRoot, ['push', '--set-upstream', Remote, 'HEAD']);
      end;
    rstCheck:
      begin
        ReadEntry(AAnswer.Output, Mode, Id);
        if Id <> FIndexId then
          FinishAction(False, RepositoryIndexMoved)
        else if FMode = '' then
          EnterIndex('')
        else
          WriteContent;
      end;
    rstWrite:
      EnterIndex(Trim(string(AAnswer.Output)));
  else
    FinishAction(True, Trim(string(AAnswer.Output)));
  end;
end;

procedure TTyRepositoryDesk.AskBranches;
begin
  if (FRoot = '') or FReader.IsWaiting(FAskedBranches) then
    Exit;
  FAskedBranches := FReader.Ask(FRoot, ['for-each-ref',
    '--sort=-committerdate', GitRefFormat, 'refs/heads', 'refs/remotes']);
end;

function TTyRepositoryDesk.PageOf(const AId: string): TObject;
var
  Blamed: TTyBlamed;
  Difference: TTyDifference;
  History: TTyHistory;
begin
  for Difference in FDifferences do
    if Difference.Id = AId then
      Exit(Difference);
  for History in FHistories do
    if History.Id = AId then
      Exit(History);
  for Blamed in FBlames do
    if Blamed.Id = AId then
      Exit(Blamed);
  Result := nil;
end;

procedure TTyRepositoryDesk.ClosePage(const AId: string);
var
  Index: Integer;
begin
  for Index := High(FDifferences) downto 0 do
    if FDifferences[Index].Id = AId then
    begin
      FReader.Forget(FDifferences[Index].FAsked);
      FDifferences[Index].Free;
      Delete(FDifferences, Index, 1);
    end;
  for Index := High(FHistories) downto 0 do
    if FHistories[Index].Id = AId then
    begin
      FReader.Forget(FHistories[Index].FAskedCommits);
      FReader.Forget(FHistories[Index].FAskedFiles);
      FHistories[Index].Free;
      Delete(FHistories, Index, 1);
    end;
  for Index := High(FBlames) downto 0 do
    if FBlames[Index].Id = AId then
    begin
      FReader.Forget(FBlames[Index].FAsked);
      FBlames[Index].Free;
      Delete(FBlames, Index, 1);
    end;
end;

function TTyRepositoryDesk.OpenDifference(
  const ASpec: TTyDifferenceSpec): TTyDifference;
var
  Known: TObject;
begin
  Result := TTyDifference.Create(ASpec);
  Known := PageOf(Result.Id);
  if Assigned(Known) then
  begin
    Result.Free;
    Exit(TTyDifference(Known));
  end;
  SetLength(FDifferences, Length(FDifferences) + 1);
  FDifferences[High(FDifferences)] := Result;
end;

function StampOfFile(const APath: string): string;
var
  Info: TSearchRec;
begin
  Result := '';
  if FindFirst(APath, faAnyFile, Info) = 0 then
    Result := IntToStr(Info.Size) + ':' + IntToStr(Info.Time);
  FindClose(Info);
end;

procedure TTyRepositoryDesk.LookAtFiles;
var
  Difference: TTyDifference;
begin
  if GetTickCount64 < FLookedAt + FileLookEveryMs then
    Exit;
  FLookedAt := GetTickCount64;
  for Difference in FDifferences do
    if (Difference.Spec.Right = RevisionWorkingTree) and
      Difference.FReady and (Difference.FFileStamp <>
      StampOfFile(FullPath(Difference.Spec.Path))) then
      Difference.FWanted := True;
end;

procedure TTyRepositoryDesk.ReadDifference(ADifference: TTyDifference);
begin
  ADifference.FFileStamp := StampOfFile(FullPath(ADifference.Spec.Path));
  ADifference.FWanted := False;
  FReader.Forget(ADifference.FAsked);
  ADifference.FJobs.Forget;
  ADifference.FNextLeft := Default(TTyBlob);
  ADifference.FNextRight := Default(TTyBlob);
  Continue_(ADifference);
end;

procedure TTyRepositoryDesk.AskBlob(ADifference: TTyDifference;
  ALeftSide: Boolean);
var
  Bytes: RawByteString;
  Path, Revision: string;
  Stream: TFileStream;
  Blob: TTyBlob;
begin
  Path := ADifference.Spec.Path;
  Revision := ADifference.Spec.Right;
  Blob := ADifference.FNextRight;
  if ALeftSide then
  begin
    Revision := ADifference.Spec.Left;
    Blob := ADifference.FNextLeft;
    if ADifference.Spec.OldPath <> '' then
      Path := ADifference.Spec.OldPath;
  end;
  ADifference.FAsked := 0;
  if Blob.Id <> '' then
    ADifference.FAsked := FReader.Ask(FRoot, ['cat-file', 'blob', Blob.Id])
  else if Revision = RevisionIndex then
    ADifference.FAsked := FReader.Ask(FRoot, ['ls-files', '--stage', '-z',
      '--', ':(literal)' + Path])
  else if Revision = RevisionNothing then
  begin
    Blob.Known := True;
    Blob.Missing := True;
  end
  else if Revision <> RevisionWorkingTree then
    ADifference.FAsked := FReader.Ask(FRoot, ['ls-tree', '-z', Revision,
      '--', Path])
  else
  begin
    Blob.Known := True;
    Blob.Missing := not FileExists(FullPath(Path));
    if not Blob.Missing then
    begin
      Bytes := '';
      Stream := TFileStream.Create(FullPath(Path), fmOpenRead or
        fmShareDenyNone);
      try
        if Stream.Size > LargestComparedBytes then
          raise EInOutError.Create(RepositoryTooLarge);
        SetLength(Bytes, Stream.Size);
        if Bytes <> '' then
          Stream.ReadBuffer(Bytes[1], Length(Bytes));
      finally
        Stream.Free;
      end;
      Blob.Bytes := Bytes;
    end;
  end;
  if ALeftSide then
    ADifference.FNextLeft := Blob
  else
    ADifference.FNextRight := Blob;
end;

procedure TTyRepositoryDesk.Continue_(ADifference: TTyDifference);
begin
  try
    if not ADifference.FNextLeft.Known then
      AskBlob(ADifference, True);
    if ADifference.FNextLeft.Known and
      not ADifference.FNextRight.Known then
      AskBlob(ADifference, False);
    if ADifference.FNextLeft.Known and ADifference.FNextRight.Known then
      Compare(ADifference);
  except
    on E: Exception do
    begin
      ADifference.FFailure := E.Message;
      Inc(ADifference.FRevision);
    end;
  end;
end;

procedure TTyRepositoryDesk.Compare(ADifference: TTyDifference);
var
  Job: TTyComparisonJob;
begin
  if ADifference.FReady and
    (ADifference.FNextLeft.Bytes = ADifference.FLeft.Bytes) and
    (ADifference.FNextRight.Bytes = ADifference.FRight.Bytes) and
    (ADifference.FNextLeft.Missing = ADifference.FLeft.Missing) and
    (ADifference.FNextRight.Missing = ADifference.FRight.Missing) then
  begin
    ADifference.FLeft := ADifference.FNextLeft;
    ADifference.FRight := ADifference.FNextRight;
    Exit;
  end;
  Job := TTyComparisonJob.Create;
  Job.Left := ADifference.FNextLeft.Bytes;
  Job.Right := ADifference.FNextRight.Bytes;
  ADifference.FJobs.Start(Job);
end;

procedure TTyRepositoryDesk.TakeComparison(ADifference: TTyDifference);
var
  Job: TTyJob;
begin
  if not ADifference.FJobs.TryTake(Job) then
    Exit;
  ADifference.FComparison := TTyComparisonJob(Job).Comparison;
  Job.Free;
  ADifference.FLeft := ADifference.FNextLeft;
  ADifference.FRight := ADifference.FNextRight;
  ADifference.FReady := True;
  ADifference.FFailure := '';
  Inc(ADifference.FRevision);
end;

function TTyRepositoryDesk.TakeBlob(const AAnswer: TTyGitAnswer;
  const ARevision: string; var ABlob: TTyBlob): Boolean;
begin
  Result := True;
  if ABlob.Id <> '' then
  begin
    if Length(AAnswer.Output) > LargestComparedBytes then
      raise EInOutError.Create(RepositoryTooLarge);
    ABlob.Bytes := AAnswer.Output;
    ABlob.Known := True;
    Exit;
  end;
  if ReadEntry(AAnswer.Output, ABlob.Mode, ABlob.Id) then
    Exit;
  ABlob.Known := True;
  ABlob.Missing := True;
end;

function TTyRepositoryDesk.OpenHistory(const APath: string): TTyHistory;
var
  Known: TObject;
begin
  Result := TTyHistory.Create(APath);
  Known := PageOf(Result.Id);
  if Assigned(Known) then
  begin
    Result.Free;
    Exit(TTyHistory(Known));
  end;
  SetLength(FHistories, Length(FHistories) + 1);
  FHistories[High(FHistories)] := Result;
  AskCommits(Result);
end;

procedure TTyRepositoryDesk.AskCommits(AHistory: TTyHistory);
var
  Count, Skip: Integer;
begin
  if AHistory.IsReading or
    (AHistory.Complete and not AHistory.FRenews) then
    Exit;
  Count := FHistoryPage;
  Skip := Length(AHistory.FCommits);
  if AHistory.FRenews then
  begin
    if Skip > Count then
      Count := Skip;
    Skip := 0;
  end;
  if (AHistory.Path <> '') and (Skip > 0) then
  begin
    Count := Skip + Count;
    Skip := 0;
    AHistory.FRenews := True;
  end;
  AHistory.FAskedCount := Count;
  if AHistory.Path = '' then
    AHistory.FAskedCommits := FReader.Ask(FRoot, ['log', GitLogFormat,
      '--max-count=' + IntToStr(Count), '--skip=' + IntToStr(Skip)])
  else
    AHistory.FAskedCommits := FReader.Ask(FRoot, ['-c',
      'core.quotePath=false', 'log', GitLogFormat, '--follow',
      '--name-only', '--max-count=' + IntToStr(Count),
      '--skip=' + IntToStr(Skip), '--', AHistory.Path]);
end;

procedure TTyRepositoryDesk.MoreHistory(AHistory: TTyHistory);
begin
  AskCommits(AHistory);
end;

procedure TTyRepositoryDesk.ReadFiles(AHistory: TTyHistory;
  const ACommit: string);
begin
  if (ACommit = '') or (AHistory.FAskedFor = ACommit) then
    Exit;
  FReader.Forget(AHistory.FAskedFiles);
  AHistory.FAskedFor := ACommit;
  AHistory.FAskedFiles := FReader.Ask(FRoot, ['show', '--first-parent',
    '-m', '--format=', '--name-status', '-M', '-z', ACommit]);
end;

function TTyRepositoryDesk.OpenBlame(const APath: string): TTyBlamed;
var
  Known: TObject;
begin
  Result := TTyBlamed.Create(APath);
  Known := PageOf(Result.Id);
  if Assigned(Known) then
  begin
    Result.Free;
    Exit(TTyBlamed(Known));
  end;
  SetLength(FBlames, Length(FBlames) + 1);
  FBlames[High(FBlames)] := Result;
  Result.FAsked := FReader.Ask(FRoot, ['blame', '--porcelain', '--', APath]);
end;

procedure TTyRepositoryDesk.HandleReader(const AAnswer: TTyGitAnswer);
var
  Blamed: TTyBlamed;
  Difference: TTyDifference;
  Fresh: TTyCommits;
  History: TTyHistory;
begin
  if AAnswer.Id = FAskedBranches then
  begin
    if AAnswer.Succeeded then
      FBranches := ReadBranches(AAnswer.Output);
    FBranchesKnown := True;
    Inc(FBranchRevision);
    Exit;
  end;
  for Difference in FDifferences do
    if Difference.FAsked = AAnswer.Id then
    begin
      Difference.FAsked := 0;
      if not AAnswer.Succeeded and not Difference.FNextLeft.Known and
        (Difference.Spec.Left = RevisionHead) and
        (Pos(NoCommitYet, AAnswer.Error) > 0) then
      begin
        Difference.FNextLeft.Known := True;
        Difference.FNextLeft.Missing := True;
        Continue_(Difference);
        Exit;
      end;
      if not AAnswer.Succeeded then
      begin
        Difference.FFailure := GitSentence(AAnswer.Error);
        Inc(Difference.FRevision);
        Exit;
      end;
      try
        if not Difference.FNextLeft.Known then
          TakeBlob(AAnswer, Difference.Spec.Left, Difference.FNextLeft)
        else
          TakeBlob(AAnswer, Difference.Spec.Right, Difference.FNextRight);
      except
        on E: EInOutError do
        begin
          Difference.FFailure := E.Message;
          Inc(Difference.FRevision);
          Exit;
        end;
      end;
      Continue_(Difference);
      Exit;
    end;
  for History in FHistories do
    if History.FAskedCommits = AAnswer.Id then
    begin
      History.FAskedCommits := 0;
      Inc(History.FRevision);
      if not AAnswer.Succeeded then
      begin
        History.FFailure := GitSentence(AAnswer.Error);
        History.FComplete := True;
        Exit;
      end;
      Fresh := ReadCommits(AAnswer.Output);
      History.FComplete := Length(Fresh) < History.FAskedCount;
      History.FFailure := '';
      if History.FRenews then
        History.FCommits := Fresh
      else
        Insert(Fresh, History.FCommits, Length(History.FCommits));
      History.FRenews := False;
      Exit;
    end
    else if History.FAskedFiles = AAnswer.Id then
    begin
      History.FAskedFiles := 0;
      Inc(History.FRevision);
      History.FFilesOf := History.FAskedFor;
      History.FFiles := nil;
      if AAnswer.Succeeded then
        History.FFiles := ReadCommitFiles(AAnswer.Output);
      Exit;
    end;
  for Blamed in FBlames do
    if Blamed.FAsked = AAnswer.Id then
    begin
      Blamed.FAsked := 0;
      Inc(Blamed.FRevision);
      Blamed.FFailure := '';
      if AAnswer.Succeeded then
        Blamed.FBlame := ReadBlame(AAnswer.Output)
      else
        Blamed.FFailure := GitSentence(AAnswer.Error);
      Blamed.FReady := AAnswer.Succeeded;
      Exit;
    end;
end;

procedure TTyRepositoryDesk.Follow(const AKey: string);
var
  Blamed: TTyBlamed;
  Difference: TTyDifference;
  History: TTyHistory;
begin
  if AKey = FKey then
    Exit;
  if FKey <> '' then
  begin
    for Difference in FDifferences do
      if (Difference.Spec.Right = RevisionWorkingTree) or
        (Difference.Spec.Right = RevisionIndex) then
        Difference.FWanted := True;
    for History in FHistories do
      if not History.IsReading then
      begin
        History.FRenews := True;
        AskCommits(History);
      end;
    for Blamed in FBlames do
      if Blamed.FAsked = 0 then
        Blamed.FAsked := FReader.Ask(FRoot, ['blame', '--porcelain', '--',
          Blamed.Path]);
    if FBranchesKnown then
      AskBranches;
  end;
  FKey := AKey;
end;

function TTyRepositoryDesk.ReaderIsStopping: Boolean;
begin
  Result := FReader.IsStopping;
end;

function TTyRepositoryDesk.IsReading: Boolean;
var
  Difference: TTyDifference;
begin
  Result := FReader.Busy;
  for Difference in FDifferences do
    Result := Result or Difference.FWanted or Difference.FJobs.Pending;
end;

procedure TTyRepositoryDesk.Poll;
var
  Difference: TTyDifference;
begin
  FWorker.Poll;
  FReader.Poll;
  LookAtFiles;
  for Difference in FDifferences do
  begin
    if Difference.FWanted then
      ReadDifference(Difference);
    TakeComparison(Difference);
  end;
end;

end.
