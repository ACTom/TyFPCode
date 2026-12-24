unit tyfpcode.core.options;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOptionKind = (okSwitch, okNumber, okText, okChoice, okFont, okFolder,
    okFile, okList, okFolderList, okPath, okPathList);

  TTyOption = record
    Id: string;
    Page: string;
    Title: string;
    Detail: string;
    Kind: TTyOptionKind;
    Default: string;
    Least: Integer;
    Most: Integer;
    Choices: TStringArray;
    ChoiceTitles: TStringArray;
    Filter: string;
  end;

  TTyOptions = array of TTyOption;

  TTyOptionPage = record
    Id: string;
    Title: string;
    Icon: string;
  end;

  TTyOptionPages = array of TTyOptionPage;

  ITyOptionStore = interface
    ['{5E5B1C2A-41D7-4B0C-8E57-0B9D7E2C6A11}']
    function Pages: TTyOptionPages;
    function Options: TTyOptions;
    function Value(const AId: string): string;
    function IsDefault(const AId: string): Boolean;
    function Remark(const AId: string): string;
    function SetValue(const AId, AValue: string;
      out AReason: string): Boolean;
    procedure Reset(const AId: string);
    function Revision: Integer;
  end;

  TTyOptionBook = class
  private
    FOptions: TTyOptions;
    FPage: string;
    FPages: TTyOptionPages;
    function Add(const AId, ATitle, ADetail: string;
      AKind: TTyOptionKind; const ADefault: string): Integer;
  public
    procedure Page(const AId, ATitle, AIcon: string);
    procedure Switch(const AId, ATitle, ADetail: string;
      ADefault: Boolean);
    procedure Number(const AId, ATitle, ADetail: string; ADefault, ALeast,
      AMost: Integer);
    procedure Text(const AId, ATitle, ADetail, ADefault: string);
    procedure Choice(const AId, ATitle, ADetail, ADefault: string;
      const AChoices, ATitles: array of string);
    procedure Font(const AId, ATitle, ADetail, ADefault: string);
    procedure Folder(const AId, ATitle, ADetail: string);
    procedure FileName(const AId, ATitle, ADetail, AFilter: string);
    procedure List(const AId, ATitle, ADetail: string;
      const ADefault: string = '');
    procedure FolderList(const AId, ATitle, ADetail: string);
    procedure Path(const AId, ATitle, ADetail, ADefault: string);
    procedure PathList(const AId, ATitle, ADetail: string);
    procedure AddChoice(AIndex: Integer; const AChoice: string);
    function IndexOf(const AId: string): Integer;
    property Options: TTyOptions read FOptions;
    property Pages: TTyOptionPages read FPages;
  end;

const
  OptionOn = 'True';
  OptionOff = 'False';
  OptionListBreak = #10;

function SwitchText(AOn: Boolean): string;
function CheckOption(const AOption: TTyOption; const AValue: string;
  out AReason: string): Boolean;
function OptionMatches(const AOption: TTyOption;
  const AQuery: string): Boolean;
function SplitOptionList(const AValue: string): TStringArray;
function JoinOptionList(const AItems: array of string): string;

resourcestring
  OptionNotANumber = 'Type a whole number.';
  OptionOutOfRangeFormat = 'Type a number between %d and %d.';
  OptionNotAChoice = 'Choose one of the values offered.';
  OptionFolderMissing = 'There is no such folder.';
  OptionFileMissing = 'There is no such file.';

implementation

function SwitchText(AOn: Boolean): string;
begin
  if AOn then
    Result := OptionOn
  else
    Result := OptionOff;
end;

function OneOf(const AValue: string; const AValues: TStringArray): Boolean;
var
  Known: string;
begin
  for Known in AValues do
    if Known = AValue then
      Exit(True);
  Result := False;
end;

function CheckOption(const AOption: TTyOption; const AValue: string;
  out AReason: string): Boolean;
var
  Folder: string;
  Number: Integer;
begin
  AReason := '';
  case AOption.Kind of
    okSwitch:
      if (AValue <> OptionOn) and (AValue <> OptionOff) then
        AReason := OptionNotAChoice;
    okNumber:
      if not TryStrToInt(AValue, Number) then
        AReason := OptionNotANumber
      else if (Number < AOption.Least) or (Number > AOption.Most) then
        AReason := Format(OptionOutOfRangeFormat, [AOption.Least,
          AOption.Most]);
    okChoice:
      if not OneOf(AValue, AOption.Choices) then
        AReason := OptionNotAChoice;
    okFolder:
      if (AValue <> '') and not DirectoryExists(AValue) then
        AReason := OptionFolderMissing;
    okFile:
      if (AValue <> '') and not FileExists(AValue) then
        AReason := OptionFileMissing;
    okFolderList:
      for Folder in SplitOptionList(AValue) do
        if not DirectoryExists(Folder) then
          AReason := OptionFolderMissing;
  end;
  Result := AReason = '';
end;

function OptionMatches(const AOption: TTyOption;
  const AQuery: string): Boolean;
var
  Place, Query, Word: string;
begin
  Query := UTF8Encode(WideLowerCase(UTF8Decode(AQuery)));
  Place := UTF8Encode(WideLowerCase(UTF8Decode(AOption.Title + ' ' +
    AOption.Detail + ' ' + AOption.Id + ' ' +
    string.Join(' ', AOption.ChoiceTitles))));
  for Word in Query.Split([' ']) do
    if (Word <> '') and (Pos(Word, Place) = 0) then
      Exit(False);
  Result := True;
end;

function SplitOptionList(const AValue: string): TStringArray;
var
  Item: string;
begin
  Result := nil;
  for Item in AValue.Split([OptionListBreak]) do
    if Trim(Item) <> '' then
      Result := Concat(Result, [Trim(Item)]);
end;

function JoinOptionList(const AItems: array of string): string;
var
  Item: string;
begin
  Result := '';
  for Item in AItems do
  begin
    if Trim(Item) = '' then
      Continue;
    if Result <> '' then
      Result := Result + OptionListBreak;
    Result := Result + Trim(Item);
  end;
end;

function TTyOptionBook.Add(const AId, ATitle, ADetail: string;
  AKind: TTyOptionKind; const ADefault: string): Integer;
begin
  Result := Length(FOptions);
  SetLength(FOptions, Result + 1);
  FOptions[Result] := Default(TTyOption);
  FOptions[Result].Id := AId;
  FOptions[Result].Page := FPage;
  FOptions[Result].Title := ATitle;
  FOptions[Result].Detail := ADetail;
  FOptions[Result].Kind := AKind;
  FOptions[Result].Default := ADefault;
end;

procedure TTyOptionBook.Page(const AId, ATitle, AIcon: string);
var
  Added: TTyOptionPage;
begin
  Added.Id := AId;
  Added.Title := ATitle;
  Added.Icon := AIcon;
  FPages := Concat(FPages, [Added]);
  FPage := AId;
end;

procedure TTyOptionBook.Switch(const AId, ATitle, ADetail: string;
  ADefault: Boolean);
begin
  Add(AId, ATitle, ADetail, okSwitch, SwitchText(ADefault));
end;

procedure TTyOptionBook.Number(const AId, ATitle, ADetail: string;
  ADefault, ALeast, AMost: Integer);
var
  Index: Integer;
begin
  Index := Add(AId, ATitle, ADetail, okNumber, IntToStr(ADefault));
  FOptions[Index].Least := ALeast;
  FOptions[Index].Most := AMost;
end;

procedure TTyOptionBook.Text(const AId, ATitle, ADetail, ADefault: string);
begin
  Add(AId, ATitle, ADetail, okText, ADefault);
end;

procedure TTyOptionBook.Choice(const AId, ATitle, ADetail,
  ADefault: string; const AChoices, ATitles: array of string);
var
  Entry, Index: Integer;
begin
  if Length(AChoices) <> Length(ATitles) then
    raise EArgumentException.Create('Each choice of ' + AId +
      ' needs a title');
  Index := Add(AId, ATitle, ADetail, okChoice, ADefault);
  SetLength(FOptions[Index].Choices, Length(AChoices));
  SetLength(FOptions[Index].ChoiceTitles, Length(ATitles));
  for Entry := 0 to High(AChoices) do
  begin
    FOptions[Index].Choices[Entry] := AChoices[Entry];
    FOptions[Index].ChoiceTitles[Entry] := ATitles[Entry];
  end;
end;

procedure TTyOptionBook.Font(const AId, ATitle, ADetail, ADefault: string);
begin
  Add(AId, ATitle, ADetail, okFont, ADefault);
end;

procedure TTyOptionBook.Folder(const AId, ATitle, ADetail: string);
begin
  Add(AId, ATitle, ADetail, okFolder, '');
end;

procedure TTyOptionBook.FileName(const AId, ATitle, ADetail,
  AFilter: string);
var
  Index: Integer;
begin
  Index := Add(AId, ATitle, ADetail, okFile, '');
  FOptions[Index].Filter := AFilter;
end;

procedure TTyOptionBook.List(const AId, ATitle, ADetail,
  ADefault: string);
begin
  Add(AId, ATitle, ADetail, okList, ADefault);
end;

procedure TTyOptionBook.FolderList(const AId, ATitle, ADetail: string);
begin
  Add(AId, ATitle, ADetail, okFolderList, '');
end;

procedure TTyOptionBook.Path(const AId, ATitle, ADetail,
  ADefault: string);
begin
  Add(AId, ATitle, ADetail, okPath, ADefault);
end;

procedure TTyOptionBook.PathList(const AId, ATitle, ADetail: string);
begin
  Add(AId, ATitle, ADetail, okPathList, '');
end;

procedure TTyOptionBook.AddChoice(AIndex: Integer; const AChoice: string);
begin
  FOptions[AIndex].Choices := Concat(FOptions[AIndex].Choices, [AChoice]);
  FOptions[AIndex].ChoiceTitles := Concat(FOptions[AIndex].ChoiceTitles,
    [AChoice]);
end;

function TTyOptionBook.IndexOf(const AId: string): Integer;
begin
  for Result := 0 to High(FOptions) do
    if FOptions[Result].Id = AId then
      Exit;
  Result := -1;
end;

end.
