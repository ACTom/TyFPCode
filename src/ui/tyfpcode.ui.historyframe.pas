unit tyfpcode.ui.historyframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, StdCtrls, LCLType, Menus,
  tyControls.Frame, tyControls.ControlList, tyControls.TyLabel,
  tyControls.Splitter, tyControls.ListView, tyControls.Empty,
  tyControls.Menu, tyfpcode.app.repository, tyfpcode.vcs.gitlog;

type
  TTyCommitFileEvent = procedure(const ACommit: TTyCommit;
    const AFile: TTyCommitFile) of object;
  TTyHistoryEvent = procedure(AHistory: TTyHistory) of object;
  TTyCommitEvent = procedure(AHistory: TTyHistory;
    const ACommit: string) of object;

  TTyHistoryFrame = class(TTyFrame)
    CommitsList: TTyControlList;
    SubjectLabel: TTyLabel;
    DetailLabel: TTyLabel;
    RefsLabel: TTyLabel;
    FilesSplitter: TTySplitter;
    FilesList: TTyListView;
    Message_: TTyEmpty;
    CommitMenu: TTyPopupMenu;
    CopyIdItem: TMenuItem;
    CopySubjectItem: TMenuItem;
  private
    FFilesOf: string;
    FHistory: TTyHistory;
    FOnMore: TTyHistoryEvent;
    FOnOpenFile: TTyCommitFileEvent;
    FOnWantFiles: TTyCommitEvent;
    FSeen: QWord;
    FWantsMore: Boolean;
    procedure HandleBeforeDraw(Sender: TObject; ACanvas: TCanvas;
      Index: Integer; ARect: TRect; AState: TOwnerDrawState);
    procedure HandleCommitChange(Sender: TObject);
    procedure HandleCopyId(Sender: TObject);
    procedure HandleCopySubject(Sender: TObject);
    procedure HandleFileDblClick(Sender: TObject);
    procedure HandleFileKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleMenuPopup(Sender: TObject);
    procedure OpenChosen;
    procedure RenderCommits;
    procedure RenderFiles;
    procedure Say(const AText: string);
    procedure WantFiles;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AHistory: TTyHistory);
    procedure Choose(const ACommit: string);
    procedure Poll;
    function TryChosen(out ACommit: TTyCommit): Boolean;
    function Titles: TStringArray;
    property History: TTyHistory read FHistory;
    property OnMore: TTyHistoryEvent read FOnMore write FOnMore;
    property OnOpenFile: TTyCommitFileEvent read FOnOpenFile
      write FOnOpenFile;
    property OnWantFiles: TTyCommitEvent read FOnWantFiles
      write FOnWantFiles;
  end;

resourcestring
  HistoryReading = 'Reading the history...';
  HistoryNone = 'There is no commit yet.';
  HistoryDetailFormat = '%s,  %s   %s';

function CommitTimeText(ATime: TDateTime): string;

implementation

uses
  Clipbrd;

{$R *.lfm}

const
  MoreRowsAhead = 20;

function CommitTimeText(ATime: TDateTime): string;
begin
  Result := FormatDateTime('yyyy"-"mm"-"dd hh":"nn', ATime);
end;

constructor TTyHistoryFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CommitsList.OnBeforeDrawItem := @HandleBeforeDraw;
  CommitsList.OnChange := @HandleCommitChange;
  FilesList.OnDblClick := @HandleFileDblClick;
  FilesList.OnKeyDown := @HandleFileKeyDown;
  CommitMenu.OnPopup := @HandleMenuPopup;
  CopyIdItem.OnClick := @HandleCopyId;
  CopySubjectItem.OnClick := @HandleCopySubject;
end;

procedure TTyHistoryFrame.Say(const AText: string);
begin
  Message_.Description := AText;
  Message_.Visible := AText <> '';
  CommitsList.Visible := AText = '';
  FilesList.Visible := AText = '';
  FilesSplitter.Visible := AText = '';
end;

procedure TTyHistoryFrame.Bind(AHistory: TTyHistory);
begin
  if AHistory = FHistory then
    Exit;
  FHistory := AHistory;
  FSeen := High(QWord);
  FFilesOf := '';
  CommitsList.ItemIndex := -1;
  CommitsList.ItemCount := 0;
  FilesList.Items.Clear;
  Poll;
end;

procedure TTyHistoryFrame.Poll;
begin
  if not Assigned(FHistory) then
    Exit;
  if FWantsMore and not FHistory.IsReading then
  begin
    FWantsMore := False;
    if Assigned(FOnMore) and not FHistory.Complete then
      FOnMore(FHistory);
  end;
  if FHistory.Revision = FSeen then
    Exit;
  FSeen := FHistory.Revision;
  RenderCommits;
  RenderFiles;
end;

procedure TTyHistoryFrame.RenderCommits;
var
  Chosen: string;
  Index: Integer;
begin
  if FHistory.Failure <> '' then
    Say(FHistory.Failure)
  else if (Length(FHistory.Commits) = 0) and FHistory.IsReading then
    Say(HistoryReading)
  else if Length(FHistory.Commits) = 0 then
    Say(HistoryNone)
  else
    Say('');
  Chosen := FFilesOf;
  CommitsList.ItemCount := Length(FHistory.Commits);
  CommitsList.Invalidate;
  if CommitsList.ItemCount = 0 then
    Exit;
  Index := 0;
  while (Index < High(FHistory.Commits)) and
    (FHistory.Commits[Index].Id <> Chosen) do
    Inc(Index);
  if FHistory.Commits[Index].Id <> Chosen then
    Index := 0;
  if CommitsList.ItemIndex <> Index then
    CommitsList.ItemIndex := Index;
  WantFiles;
end;

procedure TTyHistoryFrame.WantFiles;
var
  Commit: TTyCommit;
begin
  if not TryChosen(Commit) or (Commit.Id = FFilesOf) then
    Exit;
  FFilesOf := Commit.Id;
  if Assigned(FOnWantFiles) then
    FOnWantFiles(FHistory, Commit.Id);
end;

function StatusIcon(AStatus: Char): string;
begin
  case AStatus of
    'A': Result := 'A';
    'D': Result := 'D';
    'R': Result := 'R';
    'C': Result := 'C';
  else
    Result := 'M';
  end;
end;

procedure TTyHistoryFrame.RenderFiles;
var
  Item: TTyListItem;
  Touched: TTyCommitFile;
begin
  FilesList.Items.BeginUpdate;
  try
    FilesList.Items.Clear;
    if FHistory.FilesOf <> FFilesOf then
      Exit;
    for Touched in FHistory.Files do
    begin
      Item := FilesList.Items.Add;
      Item.Caption := StatusIcon(Touched.Status);
      if Touched.OldPath <> '' then
        Item.SubItems.Add(Touched.OldPath + '  >  ' + Touched.Path)
      else
        Item.SubItems.Add(Touched.Path);
    end;
  finally
    FilesList.Items.EndUpdate;
  end;
end;

procedure TTyHistoryFrame.HandleBeforeDraw(Sender: TObject;
  ACanvas: TCanvas; Index: Integer; ARect: TRect; AState: TOwnerDrawState);
begin
  if not Assigned(FHistory) or (Index > High(FHistory.Commits)) then
    Exit;
  SubjectLabel.Caption := FHistory.Commits[Index].Subject;
  RefsLabel.Caption := FHistory.Commits[Index].Refs;
  DetailLabel.Caption := Format(HistoryDetailFormat, [
    FHistory.Commits[Index].Author,
    CommitTimeText(FHistory.Commits[Index].Time),
    FHistory.Commits[Index].ShortId]);
  if Index > High(FHistory.Commits) - MoreRowsAhead then
    FWantsMore := not FHistory.Complete;
end;

function TTyHistoryFrame.TryChosen(out ACommit: TTyCommit): Boolean;
begin
  ACommit := Default(TTyCommit);
  Result := Assigned(FHistory) and (CommitsList.ItemIndex >= 0) and
    (CommitsList.ItemIndex <= High(FHistory.Commits));
  if Result then
    ACommit := FHistory.Commits[CommitsList.ItemIndex];
end;

procedure TTyHistoryFrame.Choose(const ACommit: string);
var
  Index: Integer;
begin
  if not Assigned(FHistory) then
    Exit;
  for Index := 0 to High(FHistory.Commits) do
    if FHistory.Commits[Index].Id = ACommit then
    begin
      CommitsList.ItemIndex := Index;
      CommitsList.MakeItemVisible(Index);
      WantFiles;
      Exit;
    end;
end;

procedure TTyHistoryFrame.HandleCommitChange(Sender: TObject);
begin
  WantFiles;
end;

procedure TTyHistoryFrame.OpenChosen;
var
  Commit: TTyCommit;
begin
  if TryChosen(Commit) and (FHistory.FilesOf = Commit.Id) and
    (FilesList.ItemIndex >= 0) and
    (FilesList.ItemIndex <= High(FHistory.Files)) and
    Assigned(FOnOpenFile) then
    FOnOpenFile(Commit, FHistory.Files[FilesList.ItemIndex]);
end;

procedure TTyHistoryFrame.HandleFileDblClick(Sender: TObject);
begin
  OpenChosen;
end;

procedure TTyHistoryFrame.HandleFileKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then
    Exit;
  Key := 0;
  OpenChosen;
end;

procedure TTyHistoryFrame.HandleMenuPopup(Sender: TObject);
var
  Commit: TTyCommit;
begin
  CopyIdItem.Enabled := TryChosen(Commit);
  CopySubjectItem.Enabled := CopyIdItem.Enabled;
end;

procedure TTyHistoryFrame.HandleCopyId(Sender: TObject);
var
  Commit: TTyCommit;
begin
  if TryChosen(Commit) then
    Clipboard.AsText := Commit.Id;
end;

procedure TTyHistoryFrame.HandleCopySubject(Sender: TObject);
var
  Commit: TTyCommit;
begin
  if TryChosen(Commit) then
    Clipboard.AsText := Commit.Subject;
end;

function TTyHistoryFrame.Titles: TStringArray;
var
  Commit: TTyCommit;
begin
  Result := nil;
  if not Assigned(FHistory) then
    Exit;
  for Commit in FHistory.Commits do
    Insert(Commit.Subject, Result, Length(Result));
end;

end.
