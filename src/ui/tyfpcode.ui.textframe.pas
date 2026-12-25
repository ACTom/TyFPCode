unit tyfpcode.ui.textframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyControls.Frame, tyControls.Panel,
  tyControls.Button, tyControls.RichEdit;

type
  TTyTextFrame = class(TTyFrame)
    WholeText: TTyRichEdit;
    ButtonRow: TTyPanel;
    ChangeButton: TTyButton;
    CloseButton: TTyButton;
  private
    FAddsBreak: Boolean;
    FBreak: string;
    FIsTyped: Boolean;
    FShown: string;
    function Present: string;
    function WithItsBreaks(const AText: string): string;
  public
    procedure ShowPlain(const AText: string);
    procedure ShowValue(const AValue: string; ACanChange: Boolean);
    function IsChanged: Boolean;
    function TypedValue: string;
  end;

implementation

uses
  tyfpcode.debug.typedtext;

{$R *.lfm}

function OneBreak(const AText: string): string;
begin
  Result := StringReplace(StringReplace(AText, #13#10, #10,
    [rfReplaceAll]), #13, #10, [rfReplaceAll]);
end;

function TTyTextFrame.Present: string;
begin
  Result := OneBreak(WholeText.Text);
  if FAddsBreak and (Result <> '') and (Result[Length(Result)] = #10) then
    SetLength(Result, Length(Result) - 1);
end;

function TTyTextFrame.WithItsBreaks(const AText: string): string;
begin
  Result := StringReplace(AText, #10, FBreak, [rfReplaceAll]);
end;

procedure TTyTextFrame.ShowPlain(const AText: string);
begin
  FAddsBreak := False;
  FIsTyped := False;
  FBreak := LineEnding;
  if Pos(#13#10, AText) > 0 then
    FBreak := #13#10
  else if Pos(#10, AText) > 0 then
    FBreak := #10
  else if Pos(#13, AText) > 0 then
    FBreak := #13;
  WholeText.Text := AText;
  FAddsBreak := OneBreak(WholeText.Text) = OneBreak(AText) + #10;
  FShown := Present;
  WholeText.ReadOnly := True;
  ChangeButton.Visible := False;
end;

procedure TTyTextFrame.ShowValue(const AValue: string;
  ACanChange: Boolean);
var
  Text_: string;
begin
  if not IsTypedText(AValue) then
  begin
    ShowPlain(AValue);
    Exit;
  end;
  if AValue[1] = '#' then
    Text_ := TypedText('''''' + AValue)
  else
    Text_ := TypedText(AValue);
  ShowPlain(Text_);
  if HasUnseenCharacters(Text_) or (WithItsBreaks(Present) <> Text_) then
  begin
    ShowPlain(AValue);
    FIsTyped := True;
  end;
  WholeText.ReadOnly := not ACanChange;
  ChangeButton.Visible := ACanChange;
end;

function TTyTextFrame.IsChanged: Boolean;
begin
  Result := Present <> FShown;
end;

function TTyTextFrame.TypedValue: string;
begin
  if FIsTyped then
    Result := Present
  else
    Result := TextAsTyped(WithItsBreaks(Present));
end;

end.
