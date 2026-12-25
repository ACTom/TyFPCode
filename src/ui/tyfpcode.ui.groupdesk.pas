unit tyfpcode.ui.groupdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.app.commandcenter, tyfpcode.app.controller,
  tyfpcode.core.options, tyfpcode.lazarus.lpioptions,
  tyfpcode.ui.framedialog, tyfpcode.ui.optionsframe,
  tyfpcode.ui.packageabout, tyfpcode.ui.packagefiles,
  tyfpcode.ui.projectpackages, tyfpcode.ui.projectsframe;

type
  TTyAskFiles = function(const ATitle, AFilter, AFolder: string;
    AMany: Boolean): TStringArray of object;
  TTyAskNewFile = function(const ATitle, AFilter,
    ASuggested: string): string of object;
  TTyPathNoted = procedure(const APath: string) of object;

  TTyGroupDesk = class(TComponent)
  private
    FAbout: TTyPackageAboutFrame;
    FController: TAppController;
    FDialog: TTyFrameDialog;
    FFiles: TTyPackageFilesFrame;
    FFrame: TTyProjectsFrame;
    FOnAskFiles: TTyAskFiles;
    FOnAskNewFile: TTyAskNewFile;
    FOnBuildBegun: TNotifyEvent;
    FOnChanged: TNotifyEvent;
    FOnGroupOpened: TTyPathNoted;
    FOnProjectOptions: TNotifyEvent;
    FOptions: TTyLpiOptions;
    FOptionsFrame: TTyOptionsFrame;
    FPackage: string;
    FRequired: TTyProjectPackagesFrame;
    FStore: ITyOptionStore;
    function AcceptOptions: Boolean;
    function AskFiles(const ATitle, AFilter, AFolder: string;
      AMany: Boolean): TStringArray;
    function AskNewFile(const ATitle, AFilter, ASuggested: string): string;
    function PackageAtHand: string;
    function SelectedPackage: string;
    procedure Changed;
    procedure DropOptions;
    procedure HandleAddPackageFiles(Sender: TObject);
    procedure HandleMenu(Sender: TObject);
    procedure HandleMenuAddFile(Sender: TObject);
    procedure HandleMenuAddToGroup(Sender: TObject);
    procedure HandleMenuJoinGroup(Sender: TObject);
    procedure HandleMenuMove(Sender: TObject);
    procedure HandleMenuOptions(Sender: TObject);
    procedure HandleMenuRemoveFile(Sender: TObject);
    procedure HandleMenuRemoveFromGroup(Sender: TObject);
    procedure HandleOptionsCancelled(Sender: TObject);
    procedure MakeOptionsFrame;
  public
    constructor Create(AOwner: TComponent;
      AFrame: TTyProjectsFrame); reintroduce;
    procedure Bind(AController: TAppController);
    procedure Poll;
    procedure RunCommand(const AId: string);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    function NewGroup: Boolean;
    procedure AddToGroup;
    procedure AddPackageFiles(const APackage: string);
    procedure CompilePackage(const APackage: string; AWhole: Boolean);
    procedure OpenPackageOptions(const APackage: string);
    property AboutFrame: TTyPackageAboutFrame read FAbout;
    property FilesFrame: TTyPackageFilesFrame read FFiles;
    property RequiredFrame: TTyProjectPackagesFrame read FRequired;
    property Dialog: TTyFrameDialog read FDialog;
    property Options: TTyLpiOptions read FOptions;
    property OptionsFrame: TTyOptionsFrame read FOptionsFrame;
    property OnAskFiles: TTyAskFiles read FOnAskFiles write FOnAskFiles;
    property OnAskNewFile: TTyAskNewFile read FOnAskNewFile
      write FOnAskNewFile;
    property OnBuildBegun: TNotifyEvent read FOnBuildBegun
      write FOnBuildBegun;
    property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
    property OnGroupOpened: TTyPathNoted read FOnGroupOpened
      write FOnGroupOpened;
    property OnProjectOptions: TNotifyEvent read FOnProjectOptions
      write FOnProjectOptions;
  end;

const
  GroupDeskCommands: array[0..9] of string = ('workbench.group.new',
    'workbench.group.add', 'workbench.group.remove',
    'workbench.group.moveup', 'workbench.group.movedown',
    'workbench.group.close', 'workbench.package.options',
    'workbench.package.addfile', 'workbench.package.compile',
    'workbench.package.build');

resourcestring
  GroupDeskNewTitle = 'New Project Group';
  GroupDeskAddTitle = 'Add to the Project Group';
  GroupDeskGroups = 'Project groups (*.lpg)|*.lpg';
  GroupDeskProjects = 'Projects and packages (*.lpi;*.lpk)|*.lpi;*.lpk';
  GroupDeskFirstName = 'projects.lpg';
  GroupDeskNoGroup = 'No project group is open.';
  GroupDeskNotListed = 'The active project is not in the group.';
  GroupDeskAtTheEnd = 'The project stands at the end already.';
  GroupDeskNoPackage = 'Select a package in Projects first.';
  GroupDeskBusy = 'Something is being built or run.';
  PackageDeskAddTitle = 'Add to the Package';
  PackageDeskFiles = 'Pascal source (*.pas;*.pp;*.inc)|*.pas;*.pp;*.inc|' +
    'Forms and resources (*.lfm;*.lrs)|*.lfm;*.lrs|All files (*.*)|*.*';
  PackageDeskOptionsTitle = 'Package Options: %s';
  PackageNeedsCaption = 'The package needs';

implementation

uses
  Dialogs, tyControls.Dialogs.FileDialog, tyfpcode.app.packagefiles,
  tyfpcode.build.directfpc,
  tyfpcode.lazarus.lpibook, tyfpcode.lazarus.lpkbook,
  tyfpcode.ui.projectview;

const
  OptionsWidth = 960;
  OptionsHeight = 640;

constructor TTyGroupDesk.Create(AOwner: TComponent;
  AFrame: TTyProjectsFrame);
begin
  inherited Create(AOwner);
  FFrame := AFrame;
  FFrame.OnMenu := @HandleMenu;
  FFrame.OptionsItem.OnClick := @HandleMenuOptions;
  FFrame.AddFileItem.OnClick := @HandleMenuAddFile;
  FFrame.RemoveFileItem.OnClick := @HandleMenuRemoveFile;
  FFrame.AddToGroupItem.OnClick := @HandleMenuAddToGroup;
  FFrame.JoinGroupItem.OnClick := @HandleMenuJoinGroup;
  FFrame.RemoveFromGroupItem.OnClick := @HandleMenuRemoveFromGroup;
  FFrame.MoveUpItem.OnClick := @HandleMenuMove;
  FFrame.MoveDownItem.OnClick := @HandleMenuMove;
end;

procedure TTyGroupDesk.Bind(AController: TAppController);
begin
  FController := AController;
end;

procedure TTyGroupDesk.Changed;
begin
  if Assigned(FOnChanged) then
    FOnChanged(Self);
end;

function TTyGroupDesk.AskFiles(const ATitle, AFilter, AFolder: string;
  AMany: Boolean): TStringArray;
var
  Dialog_: TTyOpenDialog;
begin
  if Assigned(FOnAskFiles) then
    Exit(FOnAskFiles(ATitle, AFilter, AFolder, AMany));
  Result := nil;
  Dialog_ := TTyOpenDialog.Create(nil);
  try
    Dialog_.Title := ATitle;
    Dialog_.Filter := AFilter;
    Dialog_.InitialDir := AFolder;
    Dialog_.Options := [ofFileMustExist, ofPathMustExist];
    if AMany then
      Dialog_.Options := Dialog_.Options + [ofAllowMultiSelect];
    if Dialog_.Execute then
      Result := Dialog_.Files.ToStringArray;
  finally
    Dialog_.Free;
  end;
end;

function TTyGroupDesk.AskNewFile(const ATitle, AFilter,
  ASuggested: string): string;
var
  Dialog_: TTySaveDialog;
begin
  if Assigned(FOnAskNewFile) then
    Exit(FOnAskNewFile(ATitle, AFilter, ASuggested));
  Result := '';
  Dialog_ := TTySaveDialog.Create(nil);
  try
    Dialog_.Title := ATitle;
    Dialog_.Filter := AFilter;
    Dialog_.InitialDir := ExtractFileDir(ASuggested);
    Dialog_.FileName := ExtractFileName(ASuggested);
    Dialog_.DefaultExt := ExtractFileExt(ASuggested);
    Dialog_.Options := [ofOverwritePrompt, ofPathMustExist];
    if Dialog_.Execute then
      Result := Dialog_.FileName;
  finally
    Dialog_.Free;
  end;
end;

function TTyGroupDesk.NewGroup: Boolean;
var
  Path, Suggested: string;
begin
  Suggested := FController.ActiveProjectPath;
  if Suggested = '' then
    Suggested := IncludeTrailingPathDelimiter(GetUserDir) +
      GroupDeskFirstName
  else
    Suggested := ChangeFileExt(Suggested, '.lpg');
  Path := AskNewFile(GroupDeskNewTitle, GroupDeskGroups, Suggested);
  Result := (Path <> '') and FController.NewGroup(Path);
  if not Result then
    Exit;
  if Assigned(FOnGroupOpened) then
    FOnGroupOpened(Path);
  Changed;
end;

procedure TTyGroupDesk.AddToGroup;
var
  Chosen: string;
  Files: TStringArray;
begin
  if (FController.GroupPath = '') and not NewGroup then
    Exit;
  Files := AskFiles(GroupDeskAddTitle, GroupDeskProjects,
    ExtractFileDir(FController.GroupPath), True);
  for Chosen in Files do
    FController.AddToGroup(Chosen);
  if Files <> nil then
    Changed;
end;

function TTyGroupDesk.SelectedPackage: string;
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  Result := '';
  if not FFrame.TrySelected(Kind, Path) then
    Exit;
  if Kind <> pnkPackage then
    Path := FFrame.OwnerAt(FFrame.ProjectsTree.Selected);
  if Assigned(FController.FindLoadedPackage(Path)) then
    Result := Path;
end;

function TTyGroupDesk.PackageAtHand: string;
var
  Index, Item: Integer;
begin
  Result := SelectedPackage;
  if (Result = '') and Assigned(FController.Document) then
    for Index := 0 to FController.Graph.PackageCount - 1 do
      for Item := 0 to FController.Graph.Packages[Index].FileCount - 1 do
        if SameFileName(FController.Graph.Packages[Index].Files[Item].Path,
          FController.Document.Path) then
          Exit(FController.Graph.Packages[Index].Path);
  if (Result = '') and (FController.Graph.PackageCount = 1) then
    Result := FController.Graph.Packages[0].Path;
end;

procedure TTyGroupDesk.AddPackageFiles(const APackage: string);
var
  Chosen: string;
  Files: TStringArray;
begin
  Files := AskFiles(PackageDeskAddTitle, PackageDeskFiles,
    ExtractFileDir(APackage), True);
  for Chosen in Files do
    FController.AddToPackage(APackage, Chosen);
  if Files <> nil then
    Changed;
end;

procedure TTyGroupDesk.CompilePackage(const APackage: string;
  AWhole: Boolean);
var
  Intent: TBuildIntent;
begin
  Intent := biBuild;
  if AWhole then
    Intent := biRebuild;
  if FController.BuildPackage(APackage, Intent) and
    Assigned(FOnBuildBegun) then
    FOnBuildBegun(Self);
end;

procedure TTyGroupDesk.MakeOptionsFrame;
begin
  if Assigned(FOptionsFrame) then
    Exit;
  FOptionsFrame := TTyOptionsFrame.Create(Self);
  FOptionsFrame.Name := 'PackageOptionsFrame';
  FDialog := TTyFrameDialog.CreateFor(Self, FOptionsFrame, OptionsWidth,
    OptionsHeight);
  FDialog.AnswerWith(FOptionsFrame.OkButton, FOptionsFrame.CancelButton);
  FDialog.OnAccept := @AcceptOptions;
  FDialog.OnCancelled := @HandleOptionsCancelled;
  FAbout := TTyPackageAboutFrame.Create(Self);
  FAbout.Name := 'PackageAboutFrame';
  FOptionsFrame.AddPage(PageAbout, FAbout);
  FFiles := TTyPackageFilesFrame.Create(Self);
  FFiles.Name := 'PackageFilesFrame';
  FFiles.OnAdd := @HandleAddPackageFiles;
  FOptionsFrame.AddPage(PageFiles, FFiles);
  FRequired := TTyProjectPackagesFrame.Create(Self);
  FRequired.Name := 'PackageRequiredFrame';
  FRequired.RequiredLabel.Caption := PackageNeedsCaption;
  FOptionsFrame.AddPage(PagePackages, FRequired);
end;

procedure TTyGroupDesk.OpenPackageOptions(const APackage: string);
begin
  MakeOptionsFrame;
  if not Assigned(FOptions) then
  begin
    FOptions := FController.NewPackageOptions(APackage);
    if not Assigned(FOptions) then
      Exit;
    FStore := FOptions;
    FPackage := APackage;
    FAbout.Bind(FOptions);
    FFiles.Bind(FOptions);
    FRequired.Bind(FOptions, FController.KnownPackages,
      @FController.PackageNameOf);
    FOptionsFrame.Bind(FStore);
    FOptionsFrame.ShowRefusal('');
  end;
  FDialog.Open(Format(PackageDeskOptionsTitle, [ChangeFileExt(
    ExtractFileName(FPackage), '')]));
end;

function TTyGroupDesk.AcceptOptions: Boolean;
var
  Reason: string;
begin
  Result := FOptionsFrame.CommitPending;
  if not Result then
    Exit;
  FAbout.Commit;
  Result := not FOptions.Modified or FController.SavePackageOptions(
    FPackage, FOptions, Reason);
  if not Result then
  begin
    FOptionsFrame.ShowRefusal(Reason);
    Exit;
  end;
  DropOptions;
  Changed;
end;

procedure TTyGroupDesk.HandleOptionsCancelled(Sender: TObject);
begin
  DropOptions;
end;

procedure TTyGroupDesk.DropOptions;
begin
  FAbout.Unbind;
  FFiles.Unbind;
  FRequired.Unbind;
  FOptionsFrame.Unbind;
  FOptions := nil;
  FStore := nil;
end;

procedure TTyGroupDesk.HandleAddPackageFiles(Sender: TObject);
var
  Chosen: string;
begin
  for Chosen in AskFiles(PackageDeskAddTitle, PackageDeskFiles,
    ExtractFileDir(FPackage), True) do
    ListPackageFile(FOptions, FController.DescribePackageFile(FPackage,
      Chosen));
end;

procedure TTyGroupDesk.Poll;
begin
  if not Assigned(FOptions) then
    Exit;
  FOptionsFrame.Poll;
  FFiles.Poll;
  FRequired.Poll;
end;

procedure TTyGroupDesk.HandleMenu(Sender: TObject);
var
  InGroup, IsMember, IsPackage, IsProject: Boolean;
  Kind: TTyProjectNodeKind;
  Owner_, Path: string;
begin
  if not FFrame.TrySelected(Kind, Path) then
    Kind := pnkSection;
  Owner_ := FFrame.OwnerAt(FFrame.ProjectsTree.Selected);
  IsPackage := (Kind = pnkPackage) and
    Assigned(FController.FindLoadedPackage(Path));
  IsProject := Kind = pnkProject;
  IsMember := IsProject or IsPackage or (Kind = pnkProblem);
  InGroup := IsMember and FController.IsGroupTarget(Path);
  FFrame.OptionsItem.Visible := IsProject or IsPackage;
  FFrame.AddFileItem.Visible := IsPackage;
  FFrame.RemoveFileItem.Visible := (Kind = pnkFile) and
    (Assigned(FController.FindLoadedPackage(Owner_)) or
    FController.MayLeaveProject(Path));
  FFrame.AddToGroupItem.Visible := (Kind = pnkGroup) or IsProject;
  FFrame.JoinGroupItem.Visible := (IsProject or IsPackage) and
    (FController.GroupPath <> '') and not InGroup;
  FFrame.RemoveFromGroupItem.Visible := InGroup;
  FFrame.MoveUpItem.Visible := InGroup;
  FFrame.MoveDownItem.Visible := InGroup;
  FFrame.MoveUpItem.Enabled := FController.MayMoveInGroup(Path, True);
  FFrame.MoveDownItem.Enabled := FController.MayMoveInGroup(Path, False);
end;

procedure TTyGroupDesk.HandleMenuOptions(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if not FFrame.TrySelected(Kind, Path) then
    Exit;
  if Kind = pnkPackage then
    OpenPackageOptions(Path)
  else if (Kind = pnkProject) and FController.SetActiveProject(Path) then
  begin
    Changed;
    if Assigned(FOnProjectOptions) then
      FOnProjectOptions(Self);
  end;
end;

procedure TTyGroupDesk.HandleMenuAddFile(Sender: TObject);
begin
  if SelectedPackage <> '' then
    AddPackageFiles(SelectedPackage);
end;

procedure TTyGroupDesk.HandleMenuRemoveFile(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if not FFrame.TrySelected(Kind, Path) or (Kind <> pnkFile) then
    Exit;
  if SelectedPackage <> '' then
    FController.RemoveFromPackage(SelectedPackage, Path)
  else
    FController.RemoveFromProject(Path);
  Changed;
end;

procedure TTyGroupDesk.HandleMenuAddToGroup(Sender: TObject);
begin
  AddToGroup;
end;

procedure TTyGroupDesk.HandleMenuJoinGroup(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FFrame.TrySelected(Kind, Path) and FController.AddToGroup(Path) then
    Changed;
end;

procedure TTyGroupDesk.HandleMenuRemoveFromGroup(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FFrame.TrySelected(Kind, Path) and
    FController.RemoveFromGroup(Path) then
    Changed;
end;

procedure TTyGroupDesk.HandleMenuMove(Sender: TObject);
var
  Kind: TTyProjectNodeKind;
  Path: string;
begin
  if FFrame.TrySelected(Kind, Path) and
    FController.MoveInGroup(Path, Sender = FFrame.MoveUpItem) then
    Changed;
end;

procedure TTyGroupDesk.RunCommand(const AId: string);
var
  Active: string;
begin
  Active := FController.ActiveProjectPath;
  case AId of
    'workbench.group.new': NewGroup;
    'workbench.group.add': AddToGroup;
    'workbench.group.close':
      begin
        FController.CloseGroup;
        Changed;
      end;
    'workbench.group.remove':
      if FController.RemoveFromGroup(Active) then
        Changed;
    'workbench.group.moveup', 'workbench.group.movedown':
      if FController.MoveInGroup(Active,
        AId = 'workbench.group.moveup') then
        Changed;
    'workbench.package.options': OpenPackageOptions(PackageAtHand);
    'workbench.package.addfile': AddPackageFiles(PackageAtHand);
    'workbench.package.compile': CompilePackage(PackageAtHand, False);
    'workbench.package.build': CompilePackage(PackageAtHand, True);
  end;
end;

procedure TTyGroupDesk.AskCommand(const AId: string;
  var AState: TTyCommandState);
var
  Active: string;

  procedure Need(AHas: Boolean; const AReason: string);
  begin
    if AHas or not AState.Enabled then
      Exit;
    AState.Enabled := False;
    AState.Reason := AReason;
  end;

begin
  Active := FController.ActiveProjectPath;
  case AId of
    'workbench.group.close':
      Need(FController.GroupPath <> '', GroupDeskNoGroup);
    'workbench.group.remove', 'workbench.group.moveup',
    'workbench.group.movedown':
      begin
        Need(FController.GroupPath <> '', GroupDeskNoGroup);
        Need(FController.IsGroupTarget(Active), GroupDeskNotListed);
        if AId <> 'workbench.group.remove' then
          Need(FController.MayMoveInGroup(Active,
            AId = 'workbench.group.moveup'), GroupDeskAtTheEnd);
      end;
    'workbench.package.options', 'workbench.package.addfile',
    'workbench.package.compile', 'workbench.package.build':
      begin
        Need(PackageAtHand <> '', GroupDeskNoPackage);
        if (AId = 'workbench.package.compile') or
          (AId = 'workbench.package.build') then
          Need(FController.IsIdle, GroupDeskBusy);
      end;
  end;
end;

end.
