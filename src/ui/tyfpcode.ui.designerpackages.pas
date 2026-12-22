unit tyfpcode.ui.designerpackages;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.Button, tyControls.ListBox,
  tyControls.Alert, tyControls.Transfer, tyControls.GearActivityIndicator,
  tyfpcode.app.designerpackages;

const
  DesignerPackagesTabId = 'designer-packages';

type
  TTyAskPackageFileFunc = function(out APath: string): Boolean;

  TTyDesignerPackagesFrame = class(TTyFrame)
    IntroLabel: TTyLabel;
    PackageTransfer: TTyTransfer;
    StateAlert: TTyAlert;
    ErrorList: TTyListBox;
    FooterPanel: TTyPanel;
    BuildButton: TTyButton;
    AddFileButton: TTyButton;
    BuildingGear: TTyGearActivityIndicator;
    ProgressLabel: TTyLabel;
  private
    FHosts: TTyDesignerHosts;
    FKnown: TTyDesignerPackages;
    FOnChosen: TNotifyEvent;
    FShown: TTyDesignerBuildState;
    FShownProblem: string;
    FStale: Boolean;
    function PathOf(const AName: string): string;
    function Picked: TTyDesignerPackages;
    procedure HandleAddFileClick(Sender: TObject);
    procedure HandleBuildClick(Sender: TObject);
    procedure HandleTransferChange(Sender: TObject);
    procedure Know(const APackage: TTyDesignerPackage);
    procedure ShowState;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AHosts: TTyDesignerHosts);
    procedure Reset;
    procedure Refresh_;
    procedure AddFile(const APath: string);
    property OnChosen: TNotifyEvent read FOnChosen write FOnChosen;
  end;

var
  AskPackageFile: TTyAskPackageFileFunc;

resourcestring
  DesignerPackagesTabTitle = 'Designer Packages';
  PackagesStandard = 'The designer offers the components of Lazarus and ' +
    'TyControls.';
  PackagesWanted = 'Build the designer to use the chosen packages. The ' +
    'first time takes a few minutes, and you can go on working.';
  PackagesBuilding = 'The designer is being built. You can go on working; ' +
    'it is used as soon as it is ready.';
  PackagesChecking = 'The new designer checks itself.';
  PackagesReady = 'The designer uses these packages.';
  PackagesAsk = 'Choose a Lazarus package';
  PackagesFilter = 'Lazarus packages (*.lpk)|*.lpk';
  PackagesCancel = 'Stop';
  PackagesBuild = 'Build Designer';

implementation

{$R *.lfm}

uses
  Dialogs;

function AskWithDialog(out APath: string): Boolean;
var
  Dialog: TOpenDialog;
begin
  APath := '';
  Dialog := TOpenDialog.Create(nil);
  try
    Dialog.Title := PackagesAsk;
    Dialog.Filter := PackagesFilter;
    Dialog.Options := Dialog.Options + [ofFileMustExist, ofPathMustExist];
    Result := Dialog.Execute;
    if Result then
      APath := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

constructor TTyDesignerPackagesFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  PackageTransfer.LeftPane.MultiSelect := True;
  PackageTransfer.RightPane.MultiSelect := True;
  PackageTransfer.OnChange := @HandleTransferChange;
  BuildButton.OnClick := @HandleBuildClick;
  AddFileButton.OnClick := @HandleAddFileClick;
  FStale := True;
end;

procedure TTyDesignerPackagesFrame.Bind(AHosts: TTyDesignerHosts);
begin
  FHosts := AHosts;
end;

procedure TTyDesignerPackagesFrame.Know(const APackage: TTyDesignerPackage);
begin
  if PathOf(APackage.Name) <> '' then
    Exit;
  SetLength(FKnown, Length(FKnown) + 1);
  FKnown[High(FKnown)] := APackage;
end;

function TTyDesignerPackagesFrame.PathOf(const AName: string): string;
var
  Package: TTyDesignerPackage;
begin
  for Package in FKnown do
    if SameText(Package.Name, AName) then
      Exit(Package.Path);
  Result := '';
end;

procedure TTyDesignerPackagesFrame.Reset;
var
  Package: TTyDesignerPackage;
begin
  FKnown := nil;
  PackageTransfer.Items.BeginUpdate;
  PackageTransfer.Selected.BeginUpdate;
  try
    PackageTransfer.Items.Clear;
    PackageTransfer.Selected.Clear;
    for Package in FHosts.Chosen do
    begin
      Know(Package);
      PackageTransfer.Selected.Add(Package.Name);
    end;
    for Package in FHosts.Installed do
    begin
      if PackageTransfer.Selected.IndexOf(Package.Name) >= 0 then
        Continue;
      Know(Package);
      PackageTransfer.Items.Add(Package.Name);
    end;
  finally
    PackageTransfer.Selected.EndUpdate;
    PackageTransfer.Items.EndUpdate;
  end;
  FStale := True;
  Refresh_;
end;

function TTyDesignerPackagesFrame.Picked: TTyDesignerPackages;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, PackageTransfer.Selected.Count);
  for Index := 0 to High(Result) do
  begin
    Result[Index].Name := PackageTransfer.Selected[Index];
    Result[Index].Path := PathOf(Result[Index].Name);
  end;
end;

procedure TTyDesignerPackagesFrame.HandleTransferChange(Sender: TObject);
begin
  FHosts.Choose(Picked);
  if Assigned(FOnChosen) then
    FOnChosen(Self);
  Refresh_;
end;

procedure TTyDesignerPackagesFrame.HandleBuildClick(Sender: TObject);
begin
  if FHosts.Busy then
    FHosts.Cancel
  else
    FHosts.Build;
  Refresh_;
end;

procedure TTyDesignerPackagesFrame.HandleAddFileClick(Sender: TObject);
var
  Path: string;
begin
  if AskPackageFile(Path) then
    AddFile(Path);
end;

procedure TTyDesignerPackagesFrame.AddFile(const APath: string);
var
  Package: TTyDesignerPackage;
  Place: Integer;
  Reason: string;
begin
  if not FHosts.Read(APath, Package, Reason) then
  begin
    StateAlert.AlertType := atWarning;
    StateAlert.Message := Reason;
    Exit;
  end;
  Know(Package);
  Place := PackageTransfer.Items.IndexOf(Package.Name);
  if Place >= 0 then
    PackageTransfer.Items.Delete(Place);
  if PackageTransfer.Selected.IndexOf(Package.Name) < 0 then
    PackageTransfer.Selected.Add(Package.Name);
  HandleTransferChange(Self);
end;

procedure TTyDesignerPackagesFrame.Refresh_;
begin
  if not Assigned(FHosts) then
    Exit;
  if FHosts.Busy and (ProgressLabel.Caption <> FHosts.LastLine) then
    ProgressLabel.Caption := FHosts.LastLine;
  if not FStale and (FHosts.State = FShown) and
    (FHosts.Problem = FShownProblem) then
    Exit;
  FStale := False;
  FShown := FHosts.State;
  FShownProblem := FHosts.Problem;
  ShowState;
end;

procedure TTyDesignerPackagesFrame.ShowState;
const
  Looks: array[TTyDesignerBuildState] of TTyAlertType = (atInfo, atInfo,
    atInfo, atSuccess, atInfo, atError);
begin
  StateAlert.AlertType := Looks[FShown];
  case FShown of
    dbsStandard: StateAlert.Message := PackagesStandard;
    dbsWanted: StateAlert.Message := PackagesWanted;
    dbsBuilding: StateAlert.Message := PackagesBuilding;
    dbsChecking: StateAlert.Message := PackagesChecking;
    dbsReady: StateAlert.Message := PackagesReady;
    dbsFailed: StateAlert.Message := FShownProblem;
  end;
  ErrorList.Items.Assign(FHosts.Errors);
  ErrorList.Visible := (FShown = dbsFailed) and (FHosts.Errors.Count > 0);
  BuildingGear.Visible := FHosts.Busy;
  BuildingGear.Active := FHosts.Busy;
  if not FHosts.Busy then
    ProgressLabel.Caption := '';
  BuildButton.Enabled := FShown <> dbsStandard;
  if FHosts.Busy then
    BuildButton.Caption := PackagesCancel
  else
    BuildButton.Caption := PackagesBuild;
end;

initialization
  AskPackageFile := @AskWithDialog;

end.
