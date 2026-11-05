unit tyfpcode.ui.language;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  LanguageParameterPrefix = '--lang=';

function ProductLanguageDirectory: string;
function RequestedLanguage: string;
function ApplyProductLanguage(const ALocale: string): Boolean;
procedure RestoreProductLanguage;

implementation

uses
  TypInfo, LResources, LCLTranslator, Translations;

const
  LanguageDirectoryName = 'languages';

type
  TTyCombinedTranslator = class(TAbstractTranslator)
  private
    FTranslators: array of TPOTranslator;
  public
    destructor Destroy; override;
    procedure AddCatalog(const APath: string);
    procedure TranslateStringProperty(Sender: TObject;
      const Instance: TPersistent; PropInfo: PPropInfo;
      var Content: string); override;
  end;

var
  ActiveTranslator: TTyCombinedTranslator = nil;

destructor TTyCombinedTranslator.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FTranslators) do
    FTranslators[Index].Free;
  inherited Destroy;
end;

procedure TTyCombinedTranslator.AddCatalog(const APath: string);
begin
  SetLength(FTranslators, Length(FTranslators) + 1);
  FTranslators[High(FTranslators)] := TPOTranslator.Create(APath);
end;

procedure TTyCombinedTranslator.TranslateStringProperty(Sender: TObject;
  const Instance: TPersistent; PropInfo: PPropInfo; var Content: string);
var
  Index: Integer;
  Original: string;
begin
  Original := Content;
  for Index := 0 to High(FTranslators) do
  begin
    FTranslators[Index].TranslateStringProperty(Sender, Instance, PropInfo,
      Content);
    if Content <> Original then
      Exit;
  end;
end;

function ProductLanguageDirectory: string;
var
  Candidate: string;
  Parent: string;
begin
  Candidate := ExtractFilePath(ExpandFileName(ParamStr(0)));
  while not DirectoryExists(Candidate + LanguageDirectoryName) do
  begin
    Parent := ExtractFilePath(ExcludeTrailingPathDelimiter(Candidate));
    if Parent = Candidate then
      Exit('');
    Candidate := Parent;
  end;
  Result := Candidate + LanguageDirectoryName + PathDelim;
end;

function RequestedLanguage: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 1 to ParamCount do
    if Pos(LanguageParameterPrefix, ParamStr(Index)) = 1 then
      Exit(Copy(ParamStr(Index), Length(LanguageParameterPrefix) + 1, MaxInt));
end;

function ApplyProductLanguage(const ALocale: string): Boolean;
var
  Directory: string;
  Search: TSearchRec;
begin
  Result := False;
  RestoreProductLanguage;
  if ALocale = '' then
    Exit;
  Directory := ProductLanguageDirectory;
  if Directory = '' then
    Exit;
  if FindFirst(Directory + '*.' + ALocale + '.po', faAnyFile, Search) = 0 then
    try
      repeat
        if not Assigned(ActiveTranslator) then
          ActiveTranslator := TTyCombinedTranslator.Create;
        ActiveTranslator.AddCatalog(Directory + Search.Name);
        TranslateResourceStrings(Directory + Search.Name);
        Result := True;
      until FindNext(Search) <> 0;
    finally
      FindClose(Search);
    end;
  LRSTranslator := ActiveTranslator;
end;

procedure RestoreProductLanguage;
begin
  ResetResourceTables;
  LRSTranslator := nil;
  FreeAndNil(ActiveTranslator);
end;

finalization
  FreeAndNil(ActiveTranslator);
end.
