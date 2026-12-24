unit tyfpcode.ui.symboldesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, tyfpcode.app.commandcenter,
  tyfpcode.app.controller,
  tyfpcode.app.quickpick, tyfpcode.lang.symbolindex, tyfpcode.ui.editordesk;

type
  TTySymbolGoEvent = procedure(const APath: string; ALine,
    AColumn: Integer) of object;
  TTySayEvent = procedure(const AText: string) of object;

  TTySymbolDesk = class(TComponent)
  private
    FController: TAppController;
    FEditor: TATSynEdit;
    FFocused: TTyFocusedEditor;
    FFound: TTyFoundSymbols;
    FName: string;
    FOnGo: TTySymbolGoEvent;
    FOnSay: TTySayEvent;
    FSeenRevision: QWord;
    FWanted: string;
    function OffersFor(const AQuery: string): TTyUnitOffers;
    function SymbolItems(const AQuery: string): TTyPickItems;
    function UnitItems(const AQuery: string): TTyPickItems;
    function WordAtCaret: string;
    procedure AddUnit(const AName: string; AOther: Boolean);
    procedure Say(const AText: string);
  public
    constructor Create(AOwner: TComponent;
      AFocused: TTyFocusedEditor); reintroduce;
    procedure Bind(AController: TAppController);
    procedure Prepare(AList: TTyQuickPickList);
    procedure PrepareUnitsFor(const AName: string);
    procedure Choose(AList: TTyQuickPickList; const AItem: TTyPickItem;
      AOther: Boolean);
    function Items(AList: TTyQuickPickList;
      const AQuery: string): TTyPickItems;
    function CenterEntries(const AQuery: string): TTyCenterWorkspaceEntries;
    function HasFound(const AQualifiedName: string): Boolean;
    function HasNews: Boolean;
    procedure Poll;
    property OnGo: TTySymbolGoEvent read FOnGo write FOnGo;
    property OnSay: TTySayEvent read FOnSay write FOnSay;
  end;

const
  CenterSymbolPrefix = 'ws:';
  CenterSymbolLimit = 20;
  SymbolPickLists = [qplSymbols, qplUnits];

resourcestring
  SymbolsReading = 'Reading the units...';
  SymbolsTypeOne = 'Type a name. Class.Member looks inside a class.';
  SymbolsNone = 'No symbol matches.';
  UnitsNone = 'No unit matches.';
  UnitDeclaresFormat = 'declares %s';
  UnitAddedFormat = '%s was added to the uses clause.';
  UnitNotAddedFormat = '%s could not be added to the uses clause.';

implementation

uses
  tyfpcode.app.symbolsources, tyfpcode.lang.protocol,
  tyfpcode.lang.symbolscan,
  tyfpcode.ui.editorchange;

constructor TTySymbolDesk.Create(AOwner: TComponent;
  AFocused: TTyFocusedEditor);
begin
  inherited Create(AOwner);
  FFocused := AFocused;
end;

procedure TTySymbolDesk.Bind(AController: TAppController);
begin
  FController := AController;
end;

function TTySymbolDesk.WordAtCaret: string;
var
  First, Last: Integer;
  Line: UnicodeString;

  function IsPart(AChar: WideChar): Boolean;
  begin
    case AChar of
      'A'..'Z', 'a'..'z', '0'..'9', '_': Result := True;
    else
      Result := False;
    end;
  end;

begin
  Result := '';
  FEditor := FFocused();
  if not Assigned(FEditor) or (FEditor.Carets.Count = 0) or
    not FEditor.Strings.IsIndexValid(FEditor.Carets[0].PosY) then
    Exit;
  Line := FEditor.Strings.Lines[FEditor.Carets[0].PosY];
  First := FEditor.Carets[0].PosX + 1;
  if First > Length(Line) + 1 then
    Exit;
  Last := First;
  while (First > 1) and IsPart(Line[First - 1]) do
    Dec(First);
  while (Last <= Length(Line)) and IsPart(Line[Last]) do
    Inc(Last);
  Result := UTF8Encode(Copy(Line, First, Last - First));
  if not IsValidIdent(Result) then
    Result := '';
end;

procedure TTySymbolDesk.Prepare(AList: TTyQuickPickList);
begin
  case AList of
    qplSymbols:
      FController.Symbols.RefreshWorkspace;
    qplUnits:
      PrepareUnitsFor(WordAtCaret);
  end;
end;

procedure TTySymbolDesk.PrepareUnitsFor(const AName: string);
begin
  FEditor := FFocused();
  FName := AName;
  FController.WantUnits;
end;

function QualifiedName(const ASymbol: TTyFoundSymbol): string;
begin
  Result := ASymbol.Name;
  if ASymbol.Owner <> '' then
    Result := ASymbol.Owner + '.' + Result;
end;

function Telling(const AText: string): TTyPickItems;
begin
  Result := nil;
  SetLength(Result, 1);
  Result[0] := Default(TTyPickItem);
  Result[0].Title := AText;
  Result[0].Icon := 'info';
end;

function TTySymbolDesk.SymbolItems(const AQuery: string): TTyPickItems;
var
  Index: Integer;
begin
  Result := nil;
  FFound := FController.Symbols.Find(AQuery);
  if Length(FFound) = 0 then
  begin
    if FController.Symbols.IsReading then
      Result := Telling(SymbolsReading)
    else if Trim(AQuery) = '' then
      Result := Telling(SymbolsTypeOne)
    else
      Result := Telling(SymbolsNone);
    Exit;
  end;
  SetLength(Result, Length(FFound));
  for Index := 0 to High(FFound) do
  begin
    Result[Index] := Default(TTyPickItem);
    Result[Index].Id := Format('%s:%d:%d', [FFound[Index].Path,
      FFound[Index].Line, FFound[Index].Column]);
    Result[Index].Title := QualifiedName(FFound[Index]);
    Result[Index].Detail := FFound[Index].UnitName;
    if Result[Index].Detail = '' then
      Result[Index].Detail := ExtractFileName(FFound[Index].Path);
    Result[Index].Detail := Result[Index].Detail + ':' +
      IntToStr(FFound[Index].Line);
    Result[Index].Icon := SymbolIcons[FFound[Index].Kind];
    Result[Index].Enabled := True;
    Result[Index].Tag := Index;
  end;
end;

function TTySymbolDesk.OffersFor(const AQuery: string): TTyUnitOffers;
var
  Declared: string;
  Offer: TTyUnitOffer;
  Own: string;
  Used: TStringArray;

  function IsUsed(const AName: string): Boolean;
  var
    UsedName: string;
  begin
    if SameText(AName, Own) or SameText(AName, 'system') then
      Exit(True);
    for UsedName in Used do
      if SameText(UsedName, AName) then
        Exit(True);
    Result := False;
  end;

  procedure Take(const AOffer: TTyUnitOffer);
  var
    Known: TTyUnitOffer;
  begin
    if IsUsed(AOffer.Name) then
      Exit;
    for Known in Result do
      if SameText(Known.Name, AOffer.Name) then
        Exit;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := AOffer;
  end;

begin
  Result := nil;
  Own := FController.Symbols.UnitNameOf(FController.Document.Path);
  Used := FController.Symbols.UsedBy(FController.Document.Path);
  Declared := AQuery;
  if Declared = '' then
    Declared := FName;
  for Offer in FController.Symbols.UnitsDeclaring(Declared) do
    Take(Offer);
  for Offer in FController.Symbols.UnitsMatching(AQuery) do
    Take(Offer);
end;

function TTySymbolDesk.UnitItems(const AQuery: string): TTyPickItems;
var
  Index: Integer;
  Offers: TTyUnitOffers;
begin
  Result := nil;
  if not Assigned(FController.Document) then
    Exit;
  Offers := OffersFor(AQuery);
  if Length(Offers) = 0 then
  begin
    if FController.Symbols.LibraryKnown then
      Result := Telling(UnitsNone)
    else
      Result := Telling(SymbolsReading);
    Exit;
  end;
  SetLength(Result, Length(Offers));
  for Index := 0 to High(Offers) do
  begin
    Result[Index] := Default(TTyPickItem);
    Result[Index].Id := Offers[Index].Name;
    Result[Index].Title := Offers[Index].Name;
    Result[Index].Detail := ShortSourcePath(Offers[Index].Path,
      FController.AnalysisContext);
    Result[Index].Icon := SymbolIcons[sykUnit];
    if Offers[Index].Declares then
    begin
      Result[Index].Icon := 'file-plus';
      if AQuery = '' then
        Result[Index].Detail := Format(UnitDeclaresFormat, [FName])
      else
        Result[Index].Detail := Format(UnitDeclaresFormat, [AQuery]);
    end;
    Result[Index].Enabled := True;
    Result[Index].Tag := Index;
  end;
  if not FController.Symbols.LibraryKnown then
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Telling(SymbolsReading)[0];
  end;
end;

function TTySymbolDesk.Items(AList: TTyQuickPickList;
  const AQuery: string): TTyPickItems;
begin
  FSeenRevision := FController.Symbols.Revision;
  if AList = qplSymbols then
    Result := SymbolItems(AQuery)
  else
    Result := UnitItems(Trim(AQuery));
end;

function TTySymbolDesk.CenterEntries(
  const AQuery: string): TTyCenterWorkspaceEntries;
var
  Index, Limit: Integer;
  Typed: string;
begin
  Result := nil;
  Typed := Trim(AQuery);
  Limit := CenterSymbolLimit;
  if SameText(Copy(Typed, 1, Length(CenterSymbolPrefix)),
    CenterSymbolPrefix) then
  begin
    Typed := Trim(Copy(Typed, Length(CenterSymbolPrefix) + 1, MaxInt));
    Limit := SymbolLimit;
  end;
  FFound := nil;
  if (Length(Typed) >= 2) and (Pos(':', Typed) = 0) then
    FFound := FController.Symbols.Find(Typed, Limit);
  SetLength(Result, Length(FFound));
  for Index := 0 to High(FFound) do
  begin
    Result[Index].QualifiedName := QualifiedName(FFound[Index]);
    Result[Index].UnitName := FFound[Index].UnitName;
    if Result[Index].UnitName = '' then
      Result[Index].UnitName := ExtractFileName(FFound[Index].Path);
    Result[Index].Path := FFound[Index].Path;
    Result[Index].Line := FFound[Index].Line;
    Result[Index].Column := FFound[Index].Column;
    Result[Index].Identity := Result[Index].QualifiedName;
    Result[Index].Found := True;
  end;
end;

function TTySymbolDesk.HasFound(const AQualifiedName: string): Boolean;
var
  Symbol: TTyFoundSymbol;
begin
  for Symbol in FFound do
    if SameText(QualifiedName(Symbol), AQualifiedName) then
      Exit(True);
  Result := False;
end;

function TTySymbolDesk.HasNews: Boolean;
begin
  Result := FController.Symbols.Revision <> FSeenRevision;
end;

procedure TTySymbolDesk.AddUnit(const AName: string; AOther: Boolean);
var
  Reason, Scope: string;
begin
  if not Assigned(FEditor) or (FEditor.Carets.Count = 0) then
    Exit;
  Scope := '';
  if AOther then
    Scope := OtherUsesSection;
  FWanted := AName;
  if FController.AskLanguage(lrkAddUnit, FEditor.Carets[0].PosY + 1,
    FEditor.Carets[0].PosX + 1, AName, Scope) then
    Exit;
  if FController.LanguageAvailable(Reason) then
    Reason := Format(UnitNotAddedFormat, [AName]);
  Say(Reason);
end;

procedure TTySymbolDesk.Say(const AText: string);
begin
  if Assigned(FOnSay) then
    FOnSay(AText);
end;

procedure TTySymbolDesk.Choose(AList: TTyQuickPickList;
  const AItem: TTyPickItem; AOther: Boolean);
begin
  if AList = qplUnits then
    AddUnit(AItem.Id, AOther)
  else if (AItem.Tag <= High(FFound)) and Assigned(FOnGo) then
    FOnGo(FFound[AItem.Tag].Path, FFound[AItem.Tag].Line,
      FFound[AItem.Tag].Column);
end;

procedure TTySymbolDesk.Poll;
var
  Answer: TTyLangResponse;
  Text: string;
begin
  if not Assigned(FController) or
    not FController.TakeAnswer(lrkAddUnit, Answer) then
    Exit;
  if Length(Answer.Items) > 0 then
  begin
    TakeEditorText(FEditor, UTF8Decode(Answer.Items[0].Text));
    Text := Format(UnitAddedFormat, [FWanted]);
  end
  else if Answer.Reason <> '' then
    Text := Answer.Reason
  else
    Text := Format(UnitNotAddedFormat, [FWanted]);
  Say(Text);
end;

end.
