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
    CloseButton: TTyButton;
  end;

function UnquotedText(const AText: string): string;

implementation

{$R *.lfm}

function UnquotedText(const AText: string): string;
var
  Index, Stop: Integer;
  IsQuoted: Boolean;
begin
  Result := '';
  IsQuoted := False;
  Index := 1;
  while Index <= Length(AText) do
  begin
    if AText[Index] = '''' then
    begin
      if IsQuoted and (Copy(AText, Index + 1, 1) = '''') then
      begin
        Result := Result + '''';
        Inc(Index);
      end
      else
        IsQuoted := not IsQuoted;
      Inc(Index);
    end
    else if not IsQuoted and (AText[Index] = '#') then
    begin
      Stop := Index + 1;
      while (Stop <= Length(AText)) and (AText[Stop] in ['0'..'9']) do
        Inc(Stop);
      Result := Result + Chr(StrToIntDef(Copy(AText, Index + 1,
        Stop - Index - 1), 32) and 127);
      Index := Stop;
    end
    else
    begin
      Result := Result + AText[Index];
      Inc(Index);
    end;
  end;
end;

end.
