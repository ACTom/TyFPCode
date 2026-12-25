unit tyfpcode.ui.codelines;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, tyControls.Painter, tyControls.Types,
  tyfpcode.core.lexer;

const
  CodeTabSize = 4;

type
  TTyCodeLineOf = function(ALine: Integer): UnicodeString of object;

  TTyCodePart = record
    Start: Integer;
    Length: Integer;
  end;

  TTyCodeParts = array of TTyCodePart;

  TTyCodeLines = class
  private
    FCount: Integer;
    FKnown: Integer;
    FLexer: TTyLineLexer;
    FLineOf: TTyCodeLineOf;
    FLongest: Integer;
    FStates: array of Integer;
    function StateOf(ALine: Integer): Integer;
  public
    procedure Show(ALexer: TTyLineLexer; ACount: Integer;
      ALineOf: TTyCodeLineOf);
    function Text(ALine: Integer): UnicodeString;
    function Tokens(ALine: Integer; const AText: UnicodeString): TTyTokens;
    function Longest: Integer;
    property Count: Integer read FCount;
  end;

  TTyCodeLook = class
  private
    FColours: array[TTyTokenKind] of TTyColor;
    FFontName: string;
    FFontSize: Integer;
    FMuted: TTyColor;
  public
    procedure Renew(const AFontName: string; AFontSize: Integer);
    function CharWidth(APainter: TTyPainter): Integer;
    procedure Fill(APainter: TTyPainter; const ARect: TRect;
      AColour: TColor);
    procedure DrawLine(APainter: TTyPainter; const ARect: TRect;
      ALines: TTyCodeLines; ALine, AOffset: Integer;
      const AParts: TTyCodeParts; APartColour: TColor);
    procedure DrawNumber(APainter: TTyPainter; const ARect: TRect;
      ANumber: Integer);
    procedure DrawPlain(APainter: TTyPainter; const ARect: TRect;
      const AText: string; AMuted: Boolean; AAlign: TAlignment);
    property FontName: string read FFontName;
    property FontSize: Integer read FFontSize;
  end;

function WithoutTabs(const AText: UnicodeString): UnicodeString;

implementation

uses
  BGRABitmapTypes, tyControls.ColorMath, tyfpcode.ui.highlight,
  tyfpcode.ui.theme;

const
  PlainWeight = 400;
  LoudWeight = 700;
  TextIndent = 6;

function WithoutTabs(const AText: UnicodeString): UnicodeString;
var
  Index: Integer;
begin
  if Pos(#9, AText) = 0 then
    Exit(AText);
  Result := '';
  for Index := 1 to Length(AText) do
    if AText[Index] = #9 then
      Result := Result + StringOfChar(WideChar(' '), CodeTabSize -
        Length(Result) mod CodeTabSize)
    else
      Result := Result + AText[Index];
end;

procedure TTyCodeLines.Show(ALexer: TTyLineLexer; ACount: Integer;
  ALineOf: TTyCodeLineOf);
begin
  FLexer := ALexer;
  FCount := ACount;
  FLineOf := ALineOf;
  FKnown := 0;
  FLongest := -1;
  FStates := nil;
end;

function TTyCodeLines.Text(ALine: Integer): UnicodeString;
begin
  Result := '';
  if (ALine >= 0) and (ALine < FCount) then
    Result := WithoutTabs(FLineOf(ALine));
end;

function TTyCodeLines.StateOf(ALine: Integer): Integer;
begin
  if Length(FStates) = 0 then
    SetLength(FStates, FCount + 1);
  if FKnown = 0 then
    FStates[0] := 0;
  while FKnown < ALine do
  begin
    FLexer.Tokenize(Text(FKnown), FStates[FKnown], FStates[FKnown + 1]);
    Inc(FKnown);
  end;
  Result := FStates[ALine];
end;

function TTyCodeLines.Tokens(ALine: Integer;
  const AText: UnicodeString): TTyTokens;
var
  StateOut: Integer;
begin
  Result := nil;
  if Assigned(FLexer) then
    Result := FLexer.Tokenize(AText, StateOf(ALine), StateOut);
end;

function TTyCodeLines.Longest: Integer;
var
  Line: Integer;
begin
  if FLongest < 0 then
  begin
    FLongest := 0;
    for Line := 0 to FCount - 1 do
      if Length(Text(Line)) > FLongest then
        FLongest := Length(Text(Line));
  end;
  Result := FLongest;
end;

procedure TTyCodeLook.Renew(const AFontName: string; AFontSize: Integer);
var
  Kind: TTyTokenKind;
begin
  FFontName := AFontName;
  FFontSize := AFontSize;
  for Kind := Low(TTyTokenKind) to High(TTyTokenKind) do
    FColours[Kind] := TyColorFromLCL(CodeColourOf(Kind));
  FMuted := TyColorFromLCL(ThemeTokenColor('--code-gutter-ink'));
end;

function TTyCodeLook.CharWidth(APainter: TTyPainter): Integer;
begin
  Result := APainter.MeasureText('0', FFontName, FFontSize,
    PlainWeight).cx;
  if Result < 1 then
    Result := 1;
end;

procedure TTyCodeLook.Fill(APainter: TTyPainter; const ARect: TRect;
  AColour: TColor);
begin
  APainter.Bitmap.FillRect(ARect, ColorToBGRA(ColorToRGB(AColour)), dmSet);
end;

procedure TTyCodeLook.DrawPlain(APainter: TTyPainter; const ARect: TRect;
  const AText: string; AMuted: Boolean; AAlign: TAlignment);
var
  Colour: TTyColor;
  Place: TRect;
begin
  Colour := FColours[tkText];
  if AMuted then
    Colour := FMuted;
  Place := ARect;
  InflateRect(Place, -APainter.Scale(TextIndent), 0);
  APainter.DrawText(Place, AText, FFontName, FFontSize, PlainWeight, Colour,
    AAlign, tlCenter, AAlign = taLeftJustify);
end;

procedure TTyCodeLook.DrawNumber(APainter: TTyPainter; const ARect: TRect;
  ANumber: Integer);
begin
  DrawPlain(APainter, ARect, IntToStr(ANumber), True, taRightJustify);
end;

procedure TTyCodeLook.DrawLine(APainter: TTyPainter; const ARect: TRect;
  ALines: TTyCodeLines; ALine, AOffset: Integer; const AParts: TTyCodeParts;
  APartColour: TColor);
var
  Line: UnicodeString;
  Origin: Integer;

  function PlaceOf(AAt: Integer): Integer;
  begin
    if AAt <= 1 then
      Exit(Origin);
    Result := Origin + APainter.MeasureText(UTF8Encode(Copy(Line, 1,
      AAt - 1)), FFontName, FFontSize, PlainWeight).cx;
  end;

  procedure Put(AStart, ALength: Integer; AColour: TTyColor;
    AWeight: Integer);
  var
    Place: TRect;
    Words: string;
  begin
    Words := UTF8Encode(Copy(Line, AStart, ALength));
    if Trim(Words) = '' then
      Exit;
    Place := ARect;
    Place.Left := PlaceOf(AStart);
    if Place.Left > ARect.Right then
      Exit;
    Place.Right := Place.Left + APainter.MeasureText(Words, FFontName,
      FFontSize, AWeight).cx + APainter.Scale(8);
    if Place.Right < ARect.Left then
      Exit;
    APainter.DrawText(Place, Words, FFontName, FFontSize, AWeight, AColour,
      taLeftJustify, tlCenter, False);
  end;

var
  Mark: TRect;
  Part: TTyCodePart;
  Token: TTyToken;
  Told: Integer;
begin
  Line := ALines.Text(ALine);
  Origin := ARect.Left + APainter.Scale(TextIndent) - AOffset *
    CharWidth(APainter);
  for Part in AParts do
  begin
    Mark := ARect;
    Mark.Left := PlaceOf(Part.Start);
    Mark.Right := PlaceOf(Part.Start + Part.Length);
    if (Mark.Right > ARect.Left) and (Mark.Left < ARect.Right) then
      Fill(APainter, Mark, APartColour);
  end;
  Told := 1;
  for Token in ALines.Tokens(ALine, Line) do
  begin
    if Token.Start > Told then
      Put(Told, Token.Start - Told, FColours[tkText], PlainWeight);
    if Token.Kind = tkKeyword then
      Put(Token.Start, Token.Length, FColours[Token.Kind], LoudWeight)
    else
      Put(Token.Start, Token.Length, FColours[Token.Kind], PlainWeight);
    Told := Token.Start + Token.Length;
  end;
  if Told <= Length(Line) then
    Put(Told, Length(Line) - Told + 1, FColours[tkText], PlainWeight);
end;

end.
