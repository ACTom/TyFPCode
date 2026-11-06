unit tyfpcode.ui.welcomeframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Panel, tyControls.Card,
  tyControls.LinkLabel, tyControls.TyLabel, tyfpcode.core.startcentersurface;

type
  TTyWelcomeOpenEvent = procedure(Sender: TObject; const APath: string) of object;

  TTyWelcomeAction = (waNone, waOpenFile, waNewFromTemplate, waOpenRecent);

  TTyWelcomeFrame = class(TFrame)
    WelcomeBody: TTyPanel;
    StartCard: TTyCard;
    OpenFileLink: TTyLinkLabel;
    NewFromTemplateLink: TTyLinkLabel;
    RecentCard: TTyCard;
    NoRecentLabel: TTyLabel;
    HealthCard: TTyCard;
    HealthLabel: TTyLabel;
    procedure OpenFileLinkClick(Sender: TObject);
    procedure NewFromTemplateLinkClick(Sender: TObject);
  private
    FRecentLinks: TList;
    FRecentPaths: TStringList;
    FHealthRows: TStringList;
    FOnOpenFile: TNotifyEvent;
    FOnNewFromTemplate: TNotifyEvent;
    FOnOpenRecent: TTyWelcomeOpenEvent;
    FPendingAction: TTyWelcomeAction;
    FPendingPath: string;
    procedure RecentLinkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ShowRecent(AFiles: TStrings);
    procedure ShowHealth(const ARows: TStrings);
    function RecentCount: Integer;
    procedure OpenRecentForTest(AIndex: Integer);
    procedure RunPendingAction;
    property PendingAction: TTyWelcomeAction read FPendingAction;
    property HealthRows: TStringList read FHealthRows;
    property OnOpenFile: TNotifyEvent read FOnOpenFile write FOnOpenFile;
    property OnNewFromTemplate: TNotifyEvent read FOnNewFromTemplate
      write FOnNewFromTemplate;
    property OnOpenRecent: TTyWelcomeOpenEvent read FOnOpenRecent
      write FOnOpenRecent;
  end;

function MakeWelcomeHealthSurface(AFrame: TTyWelcomeFrame;
  const ASkipHeading: string): ITyStartCenterSurface;

implementation

{$R *.lfm}

const
  WelcomeRecentLimit = 10;
  WelcomeRecentRowHeight = 24;

type
  TTyWelcomeHealthSurface = class(TInterfacedObject, ITyStartCenterSurface)
  private
    FFrame: TTyWelcomeFrame;
    FSkipHeading: string;
    FRows: TStringList;
  public
    constructor Create(AFrame: TTyWelcomeFrame; const ASkipHeading: string);
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyWelcomeHealthSurface.Create(AFrame: TTyWelcomeFrame;
  const ASkipHeading: string);
begin
  inherited Create;
  if not Assigned(AFrame) then
    raise EArgumentNilException.Create('Welcome frame must be assigned');
  FFrame := AFrame;
  FSkipHeading := ASkipHeading;
  FRows := TStringList.Create;
end;

destructor TTyWelcomeHealthSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TTyWelcomeHealthSurface.AppendRow(const AText: string);
begin
  if (FSkipHeading <> '') and (AText = FSkipHeading) then
    Exit;
  FRows.Add(AText);
end;

procedure TTyWelcomeHealthSurface.BeginUpdate;
begin
end;

procedure TTyWelcomeHealthSurface.Clear;
begin
  FRows.Clear;
end;

procedure TTyWelcomeHealthSurface.EndUpdate;
begin
  FFrame.ShowHealth(FRows);
end;

function MakeWelcomeHealthSurface(AFrame: TTyWelcomeFrame;
  const ASkipHeading: string): ITyStartCenterSurface;
begin
  Result := TTyWelcomeHealthSurface.Create(AFrame, ASkipHeading);
end;

constructor TTyWelcomeFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRecentLinks := TList.Create;
  FRecentPaths := TStringList.Create;
  FHealthRows := TStringList.Create;
end;

destructor TTyWelcomeFrame.Destroy;
begin
  FRecentLinks.Free;
  FRecentPaths.Free;
  FHealthRows.Free;
  inherited Destroy;
end;

procedure TTyWelcomeFrame.OpenFileLinkClick(Sender: TObject);
begin
  FPendingAction := waOpenFile;
end;

procedure TTyWelcomeFrame.NewFromTemplateLinkClick(Sender: TObject);
begin
  FPendingAction := waNewFromTemplate;
end;

procedure TTyWelcomeFrame.RecentLinkClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := FRecentLinks.IndexOf(Sender);
  if Index < 0 then
    Exit;
  FPendingPath := FRecentPaths[Index];
  FPendingAction := waOpenRecent;
end;

procedure TTyWelcomeFrame.RunPendingAction;
var
  Pending: TTyWelcomeAction;
  Path: string;
begin
  Pending := FPendingAction;
  Path := FPendingPath;
  FPendingAction := waNone;
  FPendingPath := '';
  case Pending of
    waOpenFile:
      if Assigned(FOnOpenFile) then
        FOnOpenFile(Self);
    waNewFromTemplate:
      if Assigned(FOnNewFromTemplate) then
        FOnNewFromTemplate(Self);
    waOpenRecent:
      if Assigned(FOnOpenRecent) then
        FOnOpenRecent(Self, Path);
  end;
end;

procedure TTyWelcomeFrame.ShowRecent(AFiles: TStrings);
var
  Index: Integer;
  Link: TTyLinkLabel;
begin
  if Assigned(AFiles) and (AFiles.Count > 0) and
    FRecentPaths.Equals(AFiles) then
    Exit;
  for Index := 0 to FRecentLinks.Count - 1 do
    TObject(FRecentLinks[Index]).Free;
  FRecentLinks.Clear;
  FRecentPaths.Clear;
  if Assigned(AFiles) then
    for Index := 0 to AFiles.Count - 1 do
    begin
      if FRecentPaths.Count = WelcomeRecentLimit then
        Break;
      FRecentPaths.Add(AFiles[Index]);
      Link := TTyLinkLabel.Create(Self);
      Link.Parent := RecentCard;
      Link.Align := alTop;
      Link.Top := RecentCard.ClientHeight + Index;
      Link.BorderSpacing.Left := 12;
      Link.BorderSpacing.Right := 12;
      Link.Height := WelcomeRecentRowHeight;
      Link.Caption := ExtractFileName(AFiles[Index]) + '  ' +
        ExtractFileDir(AFiles[Index]);
      Link.Hint := AFiles[Index];
      Link.ShowHint := True;
      Link.OnClick := @RecentLinkClick;
      FRecentLinks.Add(Link);
    end;
  NoRecentLabel.Visible := FRecentPaths.Count = 0;
  RecentCard.Height := Scale96ToForm(48) +
    Scale96ToForm(WelcomeRecentRowHeight) * (FRecentPaths.Count + 1);
end;

procedure TTyWelcomeFrame.ShowHealth(const ARows: TStrings);
begin
  if FHealthRows.Equals(ARows) then
    Exit;
  FHealthRows.Assign(ARows);
  HealthLabel.Caption := TrimRight(FHealthRows.Text);
end;

function TTyWelcomeFrame.RecentCount: Integer;
begin
  Result := FRecentPaths.Count;
end;

procedure TTyWelcomeFrame.OpenRecentForTest(AIndex: Integer);
begin
  RecentLinkClick(TObject(FRecentLinks[AIndex]));
end;

end.
