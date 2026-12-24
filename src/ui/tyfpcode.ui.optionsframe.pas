unit tyfpcode.ui.optionsframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.Button, tyControls.ScrollBox,
  tyControls.SearchBox, tyControls.NavigationView, tyControls.Divider,
  tyControls.FlowPanel,
  tyfpcode.core.options, tyfpcode.ui.optionrow;

type
  TTyOptionsFrame = class(TTyFrame)
    SidePanel: TTyPanel;
    SearchBox: TTySearchBox;
    PagesView: TTyNavigationView;
    MainPanel: TTyPanel;
    HeaderPanel: TTyPanel;
    PageTitleLabel: TTyLabel;
    ToolHost: TTyPanel;
    RowsBox: TTyScrollBox;
    Flow: TTyFlowPanel;
    PageHost: TTyPanel;
    FooterPanel: TTyPanel;
    ChangesLabel: TTyLabel;
    RevertButton: TTyButton;
    SaveButton: TTyButton;
  private
    FDividers: array of TTyDivider;
    FFilling: Boolean;
    FOrder: array of TControl;
    FOnRevert: TNotifyEvent;
    FOnSave: TNotifyEvent;
    FToolPages: string;
    FOwnPages: TStringList;
    FPage: string;
    FQuery: string;
    FRevision: Integer;
    FRoom: Integer;
    FRows: array of TTyOptionRowFrame;
    FShown: array of TTyOptionRowFrame;
    FStore: ITyOptionStore;
    function DividerFor(AIndex: Integer): TTyDivider;
    function RowFor(AKind: TTyOptionKind): TTyOptionRowFrame;
    function TitleOf(const APage: string): string;
    function Columns: Integer;
    function RoomForRows: Integer;
    procedure Arrange;
    procedure ArrangeFields(AFirst, ALast: Integer);
    procedure ArrangeNumbers(AFirst, ALast: Integer);
    procedure ArrangeSwitches(AFirst, ALast: Integer);
    procedure ArrangeWide(AFirst, ALast: Integer);
    procedure FillPages;
    procedure HandleCommit(const AId, AValue: string);
    procedure HandlePageChange(Sender: TObject);
    procedure HandleReset(const AId: string);
    procedure HandleRevertClick(Sender: TObject);
    procedure HandleSaveClick(Sender: TObject);
    procedure HandleRowsResize(Sender: TObject);
    procedure HandleSearch(Sender: TObject);
    procedure Lay;
    procedure Place(AControl: TControl);
    procedure Refit;
    procedure ShowValues;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure AddPage(const AId: string; AFrame: TControl);
    procedure AddTool(const APages: string; AFrame: TControl);
    procedure ShowChanges(AModified: Boolean; const AReason: string);
    procedure Bind(const AStore: ITyOptionStore);
    procedure Unbind;
    procedure CommitPending;
    procedure OpenPage(const AId: string);
    procedure Poll;
    procedure Reveal(const AId: string);
    procedure Search(const AText: string);
    function RowOf(const AId: string): TTyOptionRowFrame;
    function ShownIds: TStringArray;
    property OnRevert: TNotifyEvent read FOnRevert write FOnRevert;
    property OnSave: TNotifyEvent read FOnSave write FOnSave;
    property Page: string read FPage;
  end;

resourcestring
  OptionsNothingFound = 'No option matches.';
  OptionsFoundFormat = '%d options match';
  OptionsUnsaved = 'There are changes that are not saved.';

implementation

{$R *.lfm}

uses
  Forms, Math, ExtCtrls, tyfpcode.ui.icons;

const
  FurthestRows = 60;
  PageMargin = 16;
  CellGap = 16;
  ScrollBarRoom = 14;
  RowGap = 8;
  LeastRoom = 60;
  LeastColumn = 276;
  UsualColumn = 380;
  MostColumns = 3;
  MostLabel = 220;

constructor TTyOptionsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FOwnPages := TStringList.Create;
  FRevision := -1;
  PagesView.Images := TyFPCodeIcons.Images;
  PagesView.OnChange := @HandlePageChange;
  SearchBox.OnInvokeSearch := @HandleSearch;
  SaveButton.OnClick := @HandleSaveClick;
  RevertButton.OnClick := @HandleRevertClick;
  RowsBox.OnResize := @HandleRowsResize;
end;

destructor TTyOptionsFrame.Destroy;
begin
  FStore := nil;
  FreeAndNil(FOwnPages);
  inherited Destroy;
end;

procedure TTyOptionsFrame.AddPage(const AId: string; AFrame: TControl);
begin
  FOwnPages.AddObject(AId, AFrame);
  AFrame.Visible := False;
  AFrame.Align := alClient;
  AFrame.Parent := PageHost;
end;

procedure TTyOptionsFrame.AddTool(const APages: string; AFrame: TControl);
begin
  FToolPages := APages;
  ToolHost.Height := AFrame.Height;
  AFrame.Align := alClient;
  AFrame.Parent := ToolHost;
end;

procedure TTyOptionsFrame.ShowChanges(AModified: Boolean;
  const AReason: string);
begin
  FooterPanel.Visible := True;
  SaveButton.Enabled := AModified;
  RevertButton.Enabled := AModified;
  if AReason <> '' then
    ChangesLabel.Caption := AReason
  else if AModified then
    ChangesLabel.Caption := OptionsUnsaved
  else
    ChangesLabel.Caption := '';
end;

procedure TTyOptionsFrame.HandleSaveClick(Sender: TObject);
begin
  CommitPending;
  if Assigned(FOnSave) then
    FOnSave(Self);
end;

procedure TTyOptionsFrame.HandleRevertClick(Sender: TObject);
begin
  if Assigned(FOnRevert) then
    FOnRevert(Self);
end;

procedure TTyOptionsFrame.Bind(const AStore: ITyOptionStore);
begin
  FStore := AStore;
  FRevision := -1;
  FillPages;
end;

procedure TTyOptionsFrame.Unbind;
begin
  FStore := nil;
end;

function TTyOptionsFrame.TitleOf(const APage: string): string;
var
  Page_: TTyOptionPage;
begin
  for Page_ in FStore.Pages do
    if Page_.Id = APage then
      Exit(Page_.Title);
  Result := '';
end;

procedure TTyOptionsFrame.FillPages;
var
  Entry: TTyOptionPage;
  Index, Wanted: Integer;
begin
  FFilling := True;
  PagesView.Items.BeginUpdate;
  try
    PagesView.Items.Clear;
    for Entry in FStore.Pages do
      with PagesView.Items.Add do
      begin
        Caption := Entry.Title;
        ImageIndex := TyFPCodeIcons.IndexOf(Entry.Icon);
      end;
  finally
    PagesView.Items.EndUpdate;
  end;
  Wanted := 0;
  for Index := 0 to High(FStore.Pages) do
    if FStore.Pages[Index].Id = FPage then
      Wanted := Index;
  PagesView.ItemIndex := Wanted;
  FPage := FStore.Pages[Wanted].Id;
  FFilling := False;
  Lay;
end;

procedure TTyOptionsFrame.HandlePageChange(Sender: TObject);
begin
  if FFilling or not Assigned(FStore) or (PagesView.ItemIndex < 0) then
    Exit;
  CommitPending;
  FPage := FStore.Pages[PagesView.ItemIndex].Id;
  FQuery := '';
  SearchBox.Text := '';
  Lay;
end;

procedure TTyOptionsFrame.OpenPage(const AId: string);
var
  Index: Integer;
begin
  for Index := 0 to High(FStore.Pages) do
    if FStore.Pages[Index].Id = AId then
    begin
      if PagesView.ItemIndex <> Index then
        PagesView.ItemIndex := Index
      else if FQuery <> '' then
        HandlePageChange(Self);
      Exit;
    end;
end;

procedure TTyOptionsFrame.Reveal(const AId: string);
var
  Option: TTyOption;
  Row: TTyOptionRowFrame;
begin
  for Option in FStore.Options do
    if Option.Id = AId then
      OpenPage(Option.Page);
  Row := RowOf(AId);
  if not Assigned(Row) then
    Exit;
  RowsBox.ScrollInView(Row);
  if GetParentForm(Self).Visible and Row.Editor.CanFocus then
    Row.Editor.SetFocus;
end;

procedure TTyOptionsFrame.HandleSearch(Sender: TObject);
begin
  Search(SearchBox.Text);
end;

procedure TTyOptionsFrame.Search(const AText: string);
begin
  if Trim(AText) = FQuery then
    Exit;
  CommitPending;
  FQuery := Trim(AText);
  Lay;
end;

function TTyOptionsFrame.RowFor(AKind: TTyOptionKind): TTyOptionRowFrame;
begin
  for Result in FRows do
    if (Result.Kind = AKind) and not Result.Visible then
      Exit;
  Result := TTyOptionRowFrame.CreateFor(Self, AKind);
  Result.Name := 'OptionRow' + IntToStr(Length(FRows));
  Result.Visible := False;
  Result.BorderSpacing.Right := Scale96ToForm(CellGap);
  Result.BorderSpacing.Bottom := Scale96ToForm(RowGap);
  Result.OnCommit := @HandleCommit;
  Result.OnReset := @HandleReset;
  Result.Parent := Flow;
  FRows := Concat(FRows, [Result]);
end;

function TTyOptionsFrame.DividerFor(AIndex: Integer): TTyDivider;
begin
  if AIndex > High(FDividers) then
  begin
    Result := TTyDivider.Create(Self);
    Result.BorderSpacing.Top := Scale96ToForm(RowGap);
    Result.BorderSpacing.Bottom := Scale96ToForm(RowGap);
    Result.Visible := False;
    Result.Parent := Flow;
    FDividers := Concat(FDividers, [Result]);
  end;
  Result := FDividers[AIndex];
end;

procedure TTyOptionsFrame.Place(AControl: TControl);
begin
  FOrder := Concat(FOrder, [AControl]);
  AControl.Visible := True;
end;

function TTyOptionsFrame.RoomForRows: Integer;
begin
  Result := RowsBox.Width - Scale96ToForm(PageMargin + ScrollBarRoom +
    CellGap);
end;

function TTyOptionsFrame.Columns: Integer;
var
  Room: Integer;
begin
  Room := FRoom + Scale96ToForm(CellGap);
  if Room < 2 * Scale96ToForm(LeastColumn) then
    Result := 1
  else
    Result := EnsureRange(Room div Scale96ToForm(UsualColumn), 2,
      MostColumns);
end;

procedure TTyOptionsFrame.ArrangeSwitches(AFirst, ALast: Integer);
var
  Gap, Index, Spans, Track: Integer;
  Row: TTyOptionRowFrame;
begin
  Gap := Scale96ToForm(CellGap);
  Track := (FRoom + Gap) div Columns;
  for Index := AFirst to ALast do
  begin
    Row := TTyOptionRowFrame(FOrder[Index]);
    Spans := EnsureRange((Row.WantedWidth(0) + Gap + Track - 1) div Track,
      1, Columns);
    Row.Arrange(Spans * Track - Gap, 0);
  end;
end;

procedure TTyOptionsFrame.ArrangeNumbers(AFirst, ALast: Integer);
var
  Count, Gap, Index, LabelWidth, Side: Integer;
begin
  Gap := Scale96ToForm(CellGap);
  Count := ALast - AFirst + 1;
  LabelWidth := 0;
  for Index := AFirst to ALast do
    LabelWidth := Max(LabelWidth,
      TTyOptionRowFrame(FOrder[Index]).LabelWidth);
  Side := EnsureRange((FRoom + Gap) div (Gap + TTyOptionRowFrame(
    FOrder[AFirst]).WantedWidth(LabelWidth)), 1, Count);
  while (Side > 2) and (Count mod Side <> 0) do
    Dec(Side);
  for Index := AFirst to ALast do
    TTyOptionRowFrame(FOrder[Index]).Arrange((FRoom + Gap) div
      Max(Side, Columns) - Gap, LabelWidth);
end;

procedure TTyOptionsFrame.ArrangeFields(AFirst, ALast: Integer);
var
  Cell, Gap, Index, LabelWidth, Own, Track: Integer;
  Plain: Boolean;
  Row: TTyOptionRowFrame;
begin
  Plain := True;
  LabelWidth := 0;
  Gap := Scale96ToForm(CellGap);
  Track := (FRoom + Gap) div Columns;
  for Index := AFirst to ALast do
  begin
    Row := TTyOptionRowFrame(FOrder[Index]);
    Plain := Plain and Row.IsPlainNumber;
    if Row.LeastWidth(Row.LabelWidth) <= Track - Gap then
      LabelWidth := Max(LabelWidth, Row.LabelWidth);
  end;
  if Plain then
  begin
    ArrangeNumbers(AFirst, ALast);
    Exit;
  end;
  for Index := AFirst to ALast do
  begin
    Row := TTyOptionRowFrame(FOrder[Index]);
    Cell := Track - Gap;
    Own := Row.LabelWidth;
    if Row.LeastWidth(Own) > Cell then
      Cell := FRoom
    else if Row.LeastWidth(LabelWidth) <= Cell then
      Own := LabelWidth;
    Row.Arrange(Cell, Own);
  end;
end;

procedure TTyOptionsFrame.ArrangeWide(AFirst, ALast: Integer);
var
  Index, LabelWidth: Integer;
begin
  LabelWidth := 0;
  for Index := AFirst to ALast do
    LabelWidth := Max(LabelWidth,
      TTyOptionRowFrame(FOrder[Index]).LabelWidth);
  LabelWidth := Min(LabelWidth, Scale96ToForm(MostLabel));
  for Index := AFirst to ALast do
    TTyOptionRowFrame(FOrder[Index]).Arrange(FRoom, LabelWidth);
end;

procedure TTyOptionsFrame.Arrange;
var
  Entry: TTyFlowPanelControl;
  First, Index, Last: Integer;

  function SameRun(AIndex: Integer): Boolean;
  begin
    Result := (FOrder[AIndex] is TTyOptionRowFrame) and
      (FOrder[First] is TTyOptionRowFrame) and
      (TTyOptionRowFrame(FOrder[AIndex]).Shape =
      TTyOptionRowFrame(FOrder[First]).Shape);
  end;

begin
  FRoom := RoomForRows;
  if (FRoom < Scale96ToForm(LeastRoom)) or (Length(FOrder) = 0) then
    Exit;
  Flow.DisableAutoSizing;
  Flow.ControlList.BeginUpdate;
  try
    First := 0;
    while First <= High(FOrder) do
    begin
      Last := First;
      while (Last < High(FOrder)) and SameRun(Last + 1) do
        Inc(Last);
      if not (FOrder[First] is TTyOptionRowFrame) then
        FOrder[First].Width := FRoom
      else
        case TTyOptionRowFrame(FOrder[First]).Shape of
          osSwitch:
            ArrangeSwitches(First, Last);
          osField:
            ArrangeFields(First, Last);
          osWide:
            ArrangeWide(First, Last);
        end;
      for Index := First to Last do
      begin
        Flow.SetControlIndex(FOrder[Index], Index);
        Entry := Flow.ControlList[Index];
        if Index = Last then
          Entry.WrapAfter := waForce
        else
          Entry.WrapAfter := waAuto;
        if FOrder[Index] is TWinControl then
          TWinControl(FOrder[Index]).TabOrder := Index;
      end;
      First := Last + 1;
    end;
  finally
    Flow.ControlList.EndUpdate;
    Flow.EnableAutoSizing;
  end;
end;

procedure TTyOptionsFrame.HandleRowsResize(Sender: TObject);
begin
  if FRoom <> RoomForRows then
    Arrange;
end;

procedure TTyOptionsFrame.Lay;
var
  Divider: TTyDivider;
  Groups, Own: Integer;
  Last: string;
  Option: TTyOption;
  Row: TTyOptionRowFrame;
begin
  if not Assigned(FStore) then
    Exit;
  Own := -1;
  if FQuery = '' then
    Own := FOwnPages.IndexOf(FPage);
  DisableAutoSizing;
  try
    for Row in FRows do
      Row.Visible := False;
    for Divider in FDividers do
      Divider.Visible := False;
    FShown := nil;
    FOrder := nil;
    Groups := 0;
    Last := '';
    RowsBox.VertScrollBar.Position := 0;
    if Own < 0 then
      for Option in FStore.Options do
      begin
        if ((FQuery = '') and (Option.Page <> FPage)) or
          ((FQuery <> '') and not OptionMatches(Option, FQuery)) or
          (Length(FShown) >= FurthestRows) then
          Continue;
        if (FQuery <> '') and (Option.Page <> Last) then
        begin
          Last := Option.Page;
          DividerFor(Groups).Caption := TitleOf(Last);
          Place(DividerFor(Groups));
          Inc(Groups);
        end;
        Row := RowFor(Option.Kind);
        Row.ShowOption(Option);
        FShown := Concat(FShown, [Row]);
        Place(Row);
      end;
    for Groups := 0 to FOwnPages.Count - 1 do
      TControl(FOwnPages.Objects[Groups]).Visible := Groups = Own;
    ToolHost.Visible := (FToolPages <> '') and ((FQuery <> '') or
      (Pos(FToolPages, FPage) = 1));
    PageHost.Visible := Own >= 0;
    RowsBox.Visible := Own < 0;
    if FQuery = '' then
      PageTitleLabel.Caption := TitleOf(FPage)
    else if Length(FShown) = 0 then
      PageTitleLabel.Caption := OptionsNothingFound
    else
      PageTitleLabel.Caption := Format(OptionsFoundFormat, [Length(FShown)]);
  finally
    EnableAutoSizing;
  end;
  FRevision := -1;
  ShowValues;
  Refit;
end;

procedure TTyOptionsFrame.ShowValues;
var
  Row: TTyOptionRowFrame;
begin
  if not Assigned(FStore) or (FRevision = FStore.Revision) then
    Exit;
  FRevision := FStore.Revision;
  for Row in FShown do
    Row.ShowValue(FStore.Value(Row.Option.Id),
      FStore.IsDefault(Row.Option.Id), FStore.Remark(Row.Option.Id));
  Refit;
end;

procedure TTyOptionsFrame.Refit;
var
  Row: TTyOptionRowFrame;
begin
  for Row in FShown do
    if Row.Stale then
    begin
      Arrange;
      Exit;
    end;
end;

procedure TTyOptionsFrame.Poll;
begin
  ShowValues;
end;

procedure TTyOptionsFrame.HandleCommit(const AId, AValue: string);
var
  Reason: string;
begin
  if not Assigned(FStore) then
    Exit;
  if FStore.SetValue(AId, AValue, Reason) then
    Reason := '';
  RowOf(AId).ShowReason(Reason);
  ShowValues;
  Refit;
end;

procedure TTyOptionsFrame.HandleReset(const AId: string);
begin
  FStore.Reset(AId);
  RowOf(AId).ShowReason('');
  ShowValues;
  Refit;
end;

procedure TTyOptionsFrame.CommitPending;
var
  Row: TTyOptionRowFrame;
begin
  for Row in FShown do
    if Row.Kind in [okNumber, okText, okFolder, okFile, okPath] then
      Row.Commit;
end;

function TTyOptionsFrame.RowOf(const AId: string): TTyOptionRowFrame;
begin
  for Result in FShown do
    if Result.Option.Id = AId then
      Exit;
  Result := nil;
end;

function TTyOptionsFrame.ShownIds: TStringArray;
var
  Row: TTyOptionRowFrame;
begin
  Result := nil;
  for Row in FShown do
    Result := Concat(Result, [Row.Option.Id]);
end;

end.
