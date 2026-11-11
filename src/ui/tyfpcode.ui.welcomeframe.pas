unit tyfpcode.ui.welcomeframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Panel, tyControls.ScrollBox,
  tyControls.HtmlLabel, tyfpcode.core.startcentersurface,
  tyfpcode.app.welcomepage,
  tyControls.Types, tyControls.Base;

type
  TTyWelcomeOpenEvent = procedure(Sender: TObject; const APath: string) of object;
  TTyWelcomeRecoveryEvent = procedure(Sender: TObject; AIndex: Integer) of object;

  TTyWelcomeFrame = class(TFrame, ITyThemedBackground)
    WelcomeBody: TTyScrollBox;
    ContentPanel: TTyPanel;
    HeaderLabel: TTyHtmlLabel;
    LeftColumn: TTyPanel;
    RecoveryLabel: TTyHtmlLabel;
    StartLabel: TTyHtmlLabel;
    RecentLabel: TTyHtmlLabel;
    RightColumn: TTyPanel;
    ToolchainLabel: TTyHtmlLabel;
    ShortcutsLabel: TTyHtmlLabel;
    procedure WelcomeBodyResize(Sender: TObject);
    procedure WelcomeLinkClick(Sender: TObject; const AHref: string);
    procedure SectionResize(Sender: TObject);
  private
    FRecentPaths: TStringList;
    FHealthRows: TStringList;
    FOnOpenFile: TNotifyEvent;
    FOnNewFromTemplate: TNotifyEvent;
    FOnOpenRecent: TTyWelcomeOpenEvent;
    FPendingAction: TTyWelcomeAction;
    FPendingPath: string;
    FPendingIndex: Integer;
    FOnRecover: TTyWelcomeRecoveryEvent;
    FOnDiscardRecovery: TTyWelcomeRecoveryEvent;
    FLayingOut: Boolean;
    function ColumnHeight(AColumn: TTyPanel): Integer;
    procedure LayoutPage;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ShowPage(const ASections: TTyWelcomeSections;
      const ARecentPaths: array of string);
    procedure ShowHealth(const ARows: TStrings);
    function RecentCount: Integer;
    procedure ClickLinkForTest(const AHref: string);
    procedure OpenRecentForTest(AIndex: Integer);
    procedure RunPendingAction;
    property PendingAction: TTyWelcomeAction read FPendingAction;
    property HealthRows: TStringList read FHealthRows;
    property OnOpenFile: TNotifyEvent read FOnOpenFile write FOnOpenFile;
    property OnNewFromTemplate: TNotifyEvent read FOnNewFromTemplate
      write FOnNewFromTemplate;
    property OnOpenRecent: TTyWelcomeOpenEvent read FOnOpenRecent
      write FOnOpenRecent;
    property OnRecover: TTyWelcomeRecoveryEvent read FOnRecover
      write FOnRecover;
    property OnDiscardRecovery: TTyWelcomeRecoveryEvent
      read FOnDiscardRecovery write FOnDiscardRecovery;
  end;

function MakeWelcomeHealthSurface(AFrame: TTyWelcomeFrame;
  const ASkipHeading: string): ITyStartCenterSurface;

implementation

{$R *.lfm}

const
  WelcomeContentMaxWidth = 960;
  WelcomeContentTop = 32;
  WelcomeContentSide = 24;
  WelcomeColumnGap = 32;
  WelcomeSectionGap = 20;
  WelcomeTwoColumnMinWidth = 640;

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
  FRecentPaths := TStringList.Create;
  FHealthRows := TStringList.Create;
  FPendingIndex := -1;
end;

destructor TTyWelcomeFrame.Destroy;
begin
  FRecentPaths.Free;
  FHealthRows.Free;
  inherited Destroy;
end;

procedure TTyWelcomeFrame.WelcomeLinkClick(Sender: TObject; const AHref: string);
var
  Requested: TTyWelcomeAction;
  Index: Integer;
begin
  if not ParseWelcomeLink(AHref, Requested, Index) then
    Exit;
  if Requested = waOpenRecent then
  begin
    if Index >= FRecentPaths.Count then
      Exit;
    FPendingPath := FRecentPaths[Index];
  end;
  FPendingIndex := Index;
  FPendingAction := Requested;
end;

procedure TTyWelcomeFrame.ClickLinkForTest(const AHref: string);
begin
  WelcomeLinkClick(RecentLabel, AHref);
end;

procedure TTyWelcomeFrame.OpenRecentForTest(AIndex: Integer);
begin
  ClickLinkForTest('tyfpcode:recent:' + IntToStr(AIndex));
end;

procedure TTyWelcomeFrame.RunPendingAction;
var
  Pending: TTyWelcomeAction;
  Path: string;
  PendingIndex: Integer;
begin
  Pending := FPendingAction;
  Path := FPendingPath;
  PendingIndex := FPendingIndex;
  FPendingAction := waNone;
  FPendingPath := '';
  FPendingIndex := -1;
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
    waRecover:
      if Assigned(FOnRecover) then
        FOnRecover(Self, PendingIndex);
    waDiscardRecovery:
      if Assigned(FOnDiscardRecovery) then
        FOnDiscardRecovery(Self, PendingIndex);
  end;
end;

procedure TTyWelcomeFrame.ShowPage(const ASections: TTyWelcomeSections;
  const ARecentPaths: array of string);
var
  Index: Integer;
begin
  FRecentPaths.Clear;
  for Index := 0 to High(ARecentPaths) do
    FRecentPaths.Add(ARecentPaths[Index]);
  HeaderLabel.Html := ASections.Header;
  RecoveryLabel.Html := ASections.Recovery;
  RecoveryLabel.Visible := ASections.Recovery <> '';
  StartLabel.Html := ASections.Start;
  RecentLabel.Html := ASections.Recent;
  ToolchainLabel.Html := ASections.Toolchain;
  ShortcutsLabel.Html := ASections.Shortcuts;
  LayoutPage;
end;

procedure TTyWelcomeFrame.ShowHealth(const ARows: TStrings);
begin
  FHealthRows.Assign(ARows);
end;

function TTyWelcomeFrame.RecentCount: Integer;
begin
  Result := FRecentPaths.Count;
end;

function TTyWelcomeFrame.ColumnHeight(AColumn: TTyPanel): Integer;
var
  Index: Integer;
  Child: TControl;
begin
  Result := 0;
  for Index := 0 to AColumn.ControlCount - 1 do
  begin
    Child := AColumn.Controls[Index];
    if Child.Visible then
      Result := Result + Child.Height + Child.BorderSpacing.Bottom;
  end;
end;

procedure TTyWelcomeFrame.LayoutPage;
var
  ContentWidth, ColumnWidth, ColumnsTop, Bottom: Integer;
  TwoColumns: Boolean;
begin
  if FLayingOut then
    Exit;
  FLayingOut := True;
  try
    ContentWidth := WelcomeBody.ClientWidth - Scale96ToForm(WelcomeContentSide) * 2;
    if ContentWidth > Scale96ToForm(WelcomeContentMaxWidth) then
      ContentWidth := Scale96ToForm(WelcomeContentMaxWidth);
    if ContentWidth < Scale96ToForm(160) then
      ContentWidth := Scale96ToForm(160);
    TwoColumns := ContentWidth >= Scale96ToForm(WelcomeTwoColumnMinWidth);
    if TwoColumns then
      ColumnWidth := (ContentWidth - Scale96ToForm(WelcomeColumnGap)) div 2
    else
      ColumnWidth := ContentWidth;
    ContentPanel.SetBounds((WelcomeBody.ClientWidth - ContentWidth) div 2,
      Scale96ToForm(WelcomeContentTop), ContentWidth, ContentPanel.Height);
    LeftColumn.Width := ColumnWidth;
    RightColumn.Width := ColumnWidth;
    ColumnsTop := HeaderLabel.Top + HeaderLabel.Height +
      Scale96ToForm(WelcomeSectionGap);
    LeftColumn.SetBounds(0, ColumnsTop, ColumnWidth, ColumnHeight(LeftColumn));
    if TwoColumns then
    begin
      RightColumn.SetBounds(ContentWidth - ColumnWidth, ColumnsTop, ColumnWidth,
        ColumnHeight(RightColumn));
      Bottom := LeftColumn.Height;
      if RightColumn.Height > Bottom then
        Bottom := RightColumn.Height;
      Bottom := ColumnsTop + Bottom;
    end
    else
    begin
      RightColumn.SetBounds(0, LeftColumn.Top + LeftColumn.Height +
        Scale96ToForm(WelcomeSectionGap), ColumnWidth, ColumnHeight(RightColumn));
      Bottom := RightColumn.Top + RightColumn.Height;
    end;
    ContentPanel.Height := Bottom;
  finally
    FLayingOut := False;
  end;
end;

procedure TTyWelcomeFrame.SectionResize(Sender: TObject);
begin
  LayoutPage;
end;

procedure TTyWelcomeFrame.WelcomeBodyResize(Sender: TObject);
begin
  LayoutPage;
end;

function TTyWelcomeFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
