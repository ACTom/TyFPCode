unit tyfpcode.ui.hintframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.TyLabel, tyControls.HtmlLabel;

type
  TTyHintFrame = class(TTyFrame)
    BackPanel: TTyPanel;
    HeadLabel: TTyHtmlLabel;
    NoteLabel: TTyLabel;
    PlaceLabel: TTyLabel;
  private
    FHead: string;
    function HeightOf(const AText: string; AWidth: Integer;
      ABold: Boolean): Integer;
    function WidthOf(const AText: string): Integer;
  public
    procedure ShowHint_(const AHead: string; AStrongFrom,
      AStrongLength: Integer; const ANote, APlace: string);
    property Head: string read FHead;
  end;

function HtmlOf(const AText: string; AStrongFrom,
  AStrongLength: Integer): string;

implementation

{$R *.lfm}

uses
  SysUtils, Math, Graphics, Types, LCLType, LCLIntf;

const
  Edge = 10;
  Widest = 640;
  Narrowest = 120;
  Gap = 4;
  LongestNote = 900;

function Safe(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, #10, '<br>', [rfReplaceAll]);
end;

function HtmlOf(const AText: string; AStrongFrom,
  AStrongLength: Integer): string;
begin
  if AStrongLength = 0 then
    Exit(Safe(AText));
  Result := Safe(Copy(AText, 1, AStrongFrom - 1)) + '<b>' +
    Safe(Copy(AText, AStrongFrom, AStrongLength)) + '</b>' +
    Safe(Copy(AText, AStrongFrom + AStrongLength, Length(AText)));
end;

function TTyHintFrame.WidthOf(const AText: string): Integer;
var
  Line: string;
begin
  Result := 0;
  Canvas.Font.Assign(Font);
  Canvas.Font.Style := [fsBold];
  for Line in AText.Split([#10]) do
    Result := Max(Result, Canvas.TextWidth(Line));
end;

function TTyHintFrame.HeightOf(const AText: string; AWidth: Integer;
  ABold: Boolean): Integer;
var
  Area: TRect;
begin
  Canvas.Font.Assign(Font);
  if ABold then
    Canvas.Font.Style := [fsBold];
  Area := Rect(0, 0, AWidth, 0);
  DrawText(Canvas.Handle, PChar(AText), Length(AText), Area,
    DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
  Result := Area.Bottom - Area.Top + Scale96ToForm(4);
end;

procedure TTyHintFrame.ShowHint_(const AHead: string; AStrongFrom,
  AStrongLength: Integer; const ANote, APlace: string);
var
  Inner, Note, Side, Top_: Integer;
  Shown: string;
begin
  FHead := AHead;
  Shown := ANote;
  if Length(Shown) > LongestNote then
    Shown := Copy(Shown, 1, LongestNote) + '...';
  Side := Scale96ToForm(Edge);
  Inner := Max(WidthOf(AHead), Max(WidthOf(Shown), WidthOf(APlace)));
  Inner := EnsureRange(Inner + Side, Scale96ToForm(Narrowest),
    Scale96ToForm(Widest));
  if Assigned(Parent) and (Inner > Parent.ClientWidth - 3 * Side) then
    Inner := Parent.ClientWidth - 3 * Side;
  HeadLabel.Html := HtmlOf(AHead, AStrongFrom, AStrongLength);
  Top_ := Side div 2;
  HeadLabel.SetBounds(Side, Top_, Inner, HeightOf(AHead, Inner, True));
  Top_ := HeadLabel.Top + HeadLabel.Height;
  NoteLabel.Visible := Shown <> '';
  NoteLabel.Caption := Shown;
  if NoteLabel.Visible then
  begin
    Note := HeightOf(Shown, Inner, False);
    NoteLabel.SetBounds(Side, Top_ + Scale96ToForm(Gap), Inner, Note);
    Top_ := NoteLabel.Top + NoteLabel.Height;
  end;
  PlaceLabel.Visible := APlace <> '';
  PlaceLabel.Caption := APlace;
  if PlaceLabel.Visible then
  begin
    PlaceLabel.SetBounds(Side, Top_ + Scale96ToForm(Gap), Inner,
      Scale96ToForm(18));
    Top_ := PlaceLabel.Top + PlaceLabel.Height;
  end;
  SetBounds(Left, Top, Inner + 2 * Side, Top_ + Side div 2);
end;

end.
