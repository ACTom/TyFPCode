unit tyfpcode.ui.bookmarksframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Types, Controls, StdCtrls, LCLType,
  tyControls.Frame, tyControls.ControlList, tyControls.TyLabel,
  tyControls.Empty, tyfpcode.core.linemarks;

type
  TTyPlaceEvent = procedure(const APath: string; ALine: Integer) of object;

  TTyBookmarksFrame = class(TTyFrame)
    BookmarksList: TTyControlList;
    TextLabel: TTyLabel;
    PlaceLabel: TTyLabel;
    NoBookmarks: TTyEmpty;
  private
    FMarks: TTyLineMarks;
    FOnOpen: TTyPlaceEvent;
    FPlaces: TTyPlacedMarks;
    FRevision: Integer;
    procedure HandleBeforeDraw(Sender: TObject; ACanvas: TCanvas;
      Index: Integer; ARect: TRect; AState: TOwnerDrawState);
    procedure HandleItemDblClick(Sender: TObject);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure OpenChosen;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Bind(AMarks: TTyLineMarks);
    procedure Poll;
    function Titles: TStringArray;
    property OnOpen: TTyPlaceEvent read FOnOpen write FOnOpen;
  end;

resourcestring
  BookmarkPlaceFormat = '%s, line %d';
  BookmarkNumberedFormat = '%s, line %d  -  number %d';
  BookmarkBlankLine = '(blank line)';

implementation

{$R *.lfm}

constructor TTyBookmarksFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRevision := -1;
  BookmarksList.OnBeforeDrawItem := @HandleBeforeDraw;
  BookmarksList.OnDblClick := @HandleItemDblClick;
  BookmarksList.OnKeyDown := @HandleKeyDown;
end;

procedure TTyBookmarksFrame.Bind(AMarks: TTyLineMarks);
begin
  FMarks := AMarks;
  FRevision := -1;
end;

procedure TTyBookmarksFrame.Poll;
begin
  if not Assigned(FMarks) or (FMarks.Revision = FRevision) then
    Exit;
  FRevision := FMarks.Revision;
  FPlaces := FMarks.All;
  BookmarksList.ItemCount := Length(FPlaces);
  BookmarksList.Visible := Length(FPlaces) > 0;
  NoBookmarks.Visible := Length(FPlaces) = 0;
  BookmarksList.Invalidate;
end;

function PlaceText(const APlace: TTyPlacedMark): string;
begin
  if APlace.Mark.Tag >= 0 then
    Result := Format(BookmarkNumberedFormat,
      [ExtractFileName(APlace.Path), APlace.Mark.Line, APlace.Mark.Tag])
  else
    Result := Format(BookmarkPlaceFormat, [ExtractFileName(APlace.Path),
      APlace.Mark.Line]);
end;

procedure TTyBookmarksFrame.HandleBeforeDraw(Sender: TObject;
  ACanvas: TCanvas; Index: Integer; ARect: TRect; AState: TOwnerDrawState);
begin
  if Index > High(FPlaces) then
    Exit;
  TextLabel.Caption := FPlaces[Index].Mark.Text;
  if TextLabel.Caption = '' then
    TextLabel.Caption := BookmarkBlankLine;
  PlaceLabel.Caption := PlaceText(FPlaces[Index]);
end;

function TTyBookmarksFrame.Titles: TStringArray;
var
  Place: TTyPlacedMark;
begin
  Result := nil;
  for Place in FPlaces do
    Insert(PlaceText(Place) + ': ' + Place.Mark.Text, Result,
      Length(Result));
end;

procedure TTyBookmarksFrame.OpenChosen;
begin
  if (BookmarksList.ItemIndex >= 0) and
    (BookmarksList.ItemIndex <= High(FPlaces)) and Assigned(FOnOpen) then
    FOnOpen(FPlaces[BookmarksList.ItemIndex].Path,
      FPlaces[BookmarksList.ItemIndex].Mark.Line);
end;

procedure TTyBookmarksFrame.HandleItemDblClick(Sender: TObject);
begin
  OpenChosen;
end;

procedure TTyBookmarksFrame.HandleKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Chosen: TTyPlacedMark;
begin
  if (Shift <> []) or (BookmarksList.ItemIndex < 0) or
    (BookmarksList.ItemIndex > High(FPlaces)) then
    Exit;
  if Key = VK_RETURN then
    OpenChosen
  else if Key = VK_DELETE then
  begin
    Chosen := FPlaces[BookmarksList.ItemIndex];
    FMarks.Remove(Chosen.Path, Chosen.Mark.Line, Chosen.Mark.Tag);
  end
  else
    Exit;
  Key := 0;
end;

end.
