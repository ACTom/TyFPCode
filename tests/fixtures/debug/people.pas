unit people;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TMood = (moCalm, moGlad, moCross);

  {$M+}
  TPerson = class
  private
    FAge: Integer;
    FHeight: Double;
    FIsHere: Boolean;
    FMood: TMood;
    FName: string;
    FNick: UnicodeString;
    FNote: string;
    FTitle: WideString;
    function GetLoud: string;
    function GetNote: string;
    function GetPart(AIndex: Integer): string;
    procedure SetAge(AValue: Integer);
    procedure SetHeight(const AValue: Double);
    procedure SetMood(AValue: TMood);
    procedure SetName(const AValue: string);
    procedure SetNote(const AValue: string);
    procedure SetPart(AIndex: Integer; const AValue: string);
    procedure SetTitle(const AValue: WideString);
  public
    constructor Create(const AName: string);
    property Note: string read GetNote write SetNote;
  published
    property Age: Integer read FAge write SetAge;
    property First: string index 1 read GetPart write SetPart;
    property Height: Double read FHeight write SetHeight;
    property IsHere: Boolean read FIsHere write FIsHere;
    property Loud: string read GetLoud;
    property Mood: TMood read FMood write SetMood;
    property Name: string read FName write SetName;
    property Nick: UnicodeString read FNick write FNick;
    property Title: WideString read FTitle write SetTitle;
  end;
  {$M-}

procedure Texts;

implementation

constructor TPerson.Create(const AName: string);
begin
  inherited Create;
  FName := AName;
  Note := 'a note';
  if Note = '' then
    Halt(3);
end;

function TPerson.GetLoud: string;
begin
  Result := UpperCase(FName);
end;

function TPerson.GetNote: string;
begin
  Result := FNote + '.';
end;

function TPerson.GetPart(AIndex: Integer): string;
begin
  Result := Copy(FName, AIndex, 1);
end;

procedure TPerson.SetAge(AValue: Integer);
begin
  while AValue = 1000 do
    Sleep(1);
  FAge := AValue;
end;

procedure TPerson.SetHeight(const AValue: Double);
begin
  FHeight := AValue;
end;

procedure TPerson.SetMood(AValue: TMood);
begin
  FMood := AValue;
end;

procedure TPerson.SetName(const AValue: string);
begin
  if AValue = '' then
    raise Exception.Create('a name is needed');
  FName := AValue;
  WriteLn('named ', FName);
end;

procedure TPerson.SetNote(const AValue: string);
begin
  FNote := AValue;
end;

procedure TPerson.SetPart(AIndex: Integer; const AValue: string);
begin
  FName[AIndex] := AValue[1];
end;

procedure TPerson.SetTitle(const AValue: WideString);
begin
  FTitle := AValue;
end;

procedure Texts;
var
  Broad: UnicodeString;
  Chars: array[0..7] of Char;
  Empty: string;
  First, Second: string;
  Letters: UTF8String;
  Loose: ShortString;
  Old: AnsiString;
  Person: TPerson;
  Raw: PChar;
  Short: string[10];
  Tale: WideString;
begin
  First := 'first ' + IntToStr(ParamCount);
  Second := First;
  Empty := '';
  Broad := UnicodeString('broad ' + IntToStr(ParamCount));
  Letters := UTF8String('letters ' + IntToStr(ParamCount));
  Old := 'old ' + IntToStr(ParamCount);
  SetCodePage(RawByteString(Old), 1252, False);
  Tale := WideString('tale ' + IntToStr(ParamCount));
  Short := 'short';
  Loose := 'loose';
  Chars := 'chars';
  Raw := PChar(Second);
  Person := TPerson.Create('Ann');
  WriteLn('texts');
  First := First + '!';
  Empty := Empty + '!';
  Broad := Broad + '!';
  Letters := Letters + '!';
  Tale := Tale + '!';
  WriteLn(First, '|', Second, '|', Empty, '|', UTF8Encode(Broad), '|',
    Letters, '|', UTF8Encode(UnicodeString(Tale)), '|', Short, '|', Loose, '|',
    Chars, '|', Raw, '|', Person.Name, '|', Length(First), ' ', Length(Broad), ' ',
    Length(Tale), ' ', StringCodePage(Old));
  Person.Free;
end;

end.
