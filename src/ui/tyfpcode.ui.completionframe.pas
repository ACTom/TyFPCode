unit tyfpcode.ui.completionframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.ListView, tyControls.Columns,
  tyfpcode.app.completion;

type
  TTyCompletionFrame = class(TTyFrame)
    BackPanel: TTyPanel;
    CompletionList: TTyListView;
    DetailLabel: TTyLabel;
  private
    FChoices: TTyChoices;
    FOnAccept: TNotifyEvent;
    procedure HandleActivate(Sender: TObject; AIndex: Integer);
    procedure HandleGetImage(Sender: TObject; AIndex, AColumn: Integer;
      var AImageIndex: Integer);
    procedure HandleGetText(Sender: TObject; AIndex, AColumn: Integer;
      var AText: string);
    procedure HandleSelectItem(Sender: TObject; AIndex: Integer;
      ASelected: Boolean);
    procedure Select(ARow: Integer);
    procedure ShowDetail;
  public
    constructor Create(AOwner: TComponent); override;
    procedure ShowChoices(const AChoices: TTyChoices;
      const AKept: string);
    procedure MoveSelection(ABy: Integer);
    function TryChosen(out AChoice: TTyChoice): Boolean;
    function Titles: TStringArray;
    function Selected: Integer;
    property OnAccept: TNotifyEvent read FOnAccept write FOnAccept;
  end;

const
  CompletionPageRows = 8;

resourcestring
  CompletionOverloadsFormat = '%s  (+%d)';
  CompletionOriginFormat = '%s%s  -  %s';

implementation

{$R *.lfm}

uses
  Math, tyControls.ListView.Layout, tyfpcode.ui.icons,
  tyfpcode.ui.outlineicons;

const
  UsedIcons: array[0..8] of string = ('key-round', 'braces', 'text', 'box',
    'type', 'square-function', 'wrench', 'variable', 'circle-dot');
  MostRows = 9;
  LeastRows = 1;

function IconOf(const AChoice: TTyChoice): string;
begin
  case AChoice.Source of
    tcsKeyword: Result := 'key-round';
    tcsSnippet: Result := 'braces';
    tcsWord: Result := 'text';
  else
    Result := OutlineIconName(AChoice.Kind, False);
  end;
end;

constructor TTyCompletionFrame.Create(AOwner: TComponent);
var
  Icon: string;
begin
  inherited Create(AOwner);
  TyFPCodeIcons.BeginUpdate;
  try
    for Icon in UsedIcons do
      TyFPCodeIcons.IndexOf(Icon);
  finally
    TyFPCodeIcons.EndUpdate;
  end;
  CompletionList.SmallImages := TyFPCodeIcons.Images;
  CompletionList.ViewStyle := lvsReport;
  CompletionList.ShowColumnHeaders := False;
  CompletionList.Header.Options := CompletionList.Header.Options +
    [hoAutoResize];
  CompletionList.Header.AutoSizeIndex := 1;
  CompletionList.OwnerData := True;
  CompletionList.OnGetItemText := @HandleGetText;
  CompletionList.OnGetItemImage := @HandleGetImage;
  CompletionList.OnItemActivate := @HandleActivate;
  CompletionList.OnSelectItem := @HandleSelectItem;
end;

procedure TTyCompletionFrame.HandleGetText(Sender: TObject; AIndex,
  AColumn: Integer; var AText: string);
begin
  AText := '';
  if (AIndex < 0) or (AIndex > High(FChoices)) then
    Exit;
  if AColumn = 1 then
    AText := FChoices[AIndex].Declaration
  else if FChoices[AIndex].Overloads > 0 then
    AText := Format(CompletionOverloadsFormat, [FChoices[AIndex].Text,
      FChoices[AIndex].Overloads])
  else
    AText := FChoices[AIndex].Text;
end;

procedure TTyCompletionFrame.HandleGetImage(Sender: TObject; AIndex,
  AColumn: Integer; var AImageIndex: Integer);
begin
  AImageIndex := -1;
  if (AColumn = 0) and (AIndex >= 0) and (AIndex <= High(FChoices)) then
    AImageIndex := TyFPCodeIcons.IndexOf(IconOf(FChoices[AIndex]));
end;

procedure TTyCompletionFrame.Select(ARow: Integer);
begin
  CompletionList.ItemIndex := ARow;
  if ARow >= 0 then
    CompletionList.ScrollIntoView(ARow);
end;

procedure TTyCompletionFrame.ShowChoices(const AChoices: TTyChoices;
  const AKept: string);
var
  Row: Integer;
begin
  FChoices := AChoices;
  CompletionList.BeginUpdate;
  try
    CompletionList.ItemCount := Length(FChoices);
    CompletionList.ItemsChanged;
    Row := High(FChoices);
    while (Row > 0) and ((AKept = '') or (FChoices[Row].Text <> AKept)) do
      Dec(Row);
    Select(Row);
  finally
    CompletionList.EndUpdate;
  end;
  Height := DetailLabel.Height + Scale96ToForm(14) +
    EnsureRange(Length(FChoices), LeastRows, MostRows) *
    Scale96ToForm(CompletionList.RowHeight);
  ShowDetail;
end;

procedure TTyCompletionFrame.ShowDetail;
var
  Chosen: TTyChoice;
begin
  DetailLabel.Caption := '';
  if not TryChosen(Chosen) then
    Exit;
  if Chosen.Origin <> '' then
    DetailLabel.Caption := Format(CompletionOriginFormat, [Chosen.Text,
      Chosen.Declaration, Chosen.Origin])
  else if Chosen.Declaration <> '' then
    DetailLabel.Caption := Chosen.Text + ' ' + Chosen.Declaration
  else
    DetailLabel.Caption := Chosen.Kind;
end;

procedure TTyCompletionFrame.HandleSelectItem(Sender: TObject;
  AIndex: Integer; ASelected: Boolean);
begin
  if ASelected then
    ShowDetail;
end;

procedure TTyCompletionFrame.HandleActivate(Sender: TObject;
  AIndex: Integer);
begin
  Select(AIndex);
  if Assigned(FOnAccept) then
    FOnAccept(Self);
end;

procedure TTyCompletionFrame.MoveSelection(ABy: Integer);
begin
  if Length(FChoices) = 0 then
    Exit;
  Select(EnsureRange(CompletionList.ItemIndex + ABy, 0, High(FChoices)));
  ShowDetail;
end;

function TTyCompletionFrame.TryChosen(out AChoice: TTyChoice): Boolean;
var
  Row: Integer;
begin
  Row := CompletionList.ItemIndex;
  Result := (Row >= 0) and (Row <= High(FChoices));
  AChoice := Default(TTyChoice);
  if Result then
    AChoice := FChoices[Row];
end;

function TTyCompletionFrame.Titles: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  if not Visible then
    Exit;
  SetLength(Result, Length(FChoices));
  for Index := 0 to High(FChoices) do
    Result[Index] := FChoices[Index].Text;
end;

function TTyCompletionFrame.Selected: Integer;
begin
  Result := CompletionList.ItemIndex;
end;

end.
