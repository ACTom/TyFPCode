unit tyfpcode.lazarus.lpioptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.options, tyfpcode.lazarus.lpitext;

type
  TTyLpiPackage = record
    Name: string;
    MinVersion: string;
    Path: string;
  end;

  TTyLpiPackages = array of TTyLpiPackage;

  TTyLpkFile = record
    Path: string;
    UnitName: string;
    Kind: string;
    Registers: Boolean;
    IsUsed: Boolean;
  end;

  TTyLpkFiles = array of TTyLpkFile;

  TTyLpiStepKind = (lskValue, lskAddMode, lskRenameMode, lskRemoveMode,
    lskAddPackage, lskDropPackage, lskText, lskAddFile, lskDropFile,
    lskChangeFile);

  TTyLpiStep = record
    Kind: TTyLpiStepKind;
    Mode: string;
    Id: string;
    Value: string;
    Entry: TTyLpkFile;
  end;

  TTyLpiOptions = class(TInterfacedObject, ITyOptionStore)
  private
    FBase: string;
    FBook: TTyOptionBook;
    FMode: string;
    FRevision: Integer;
    FRoot: string;
    FSteps: array of TTyLpiStep;
    FWork: TTyLpiText;
    function Differs(const AId: string): Boolean;
    function KeptInLazarus: Integer;
    function Offered(AIndex: Integer): Boolean;
    function OptionOf(const AId: string): TTyOption;
    function ShownModes(const AId: string): TStringArray;
    function Tidy(const AOption: TTyOption; const AValue: string): string;
    procedure AddStep(AKind: TTyLpiStepKind; const AMode, AId,
      AValue: string);
    procedure AddFileStep(AKind: TTyLpiStepKind; const AFile: TTyLpkFile);
    procedure SetMode(const AMode: string);
    procedure SetStep(const AMode: string; const AOption: TTyOption;
      const AValue: string);
    procedure Work;
  public
    constructor Create(const AText, ARoot: string);
    destructor Destroy; override;
    function Pages: TTyOptionPages;
    function Options: TTyOptions;
    function Value(const AId: string): string;
    function ValueIn(const AMode, AId: string): string;
    function IsDefault(const AId: string): Boolean;
    function Remark(const AId: string): string;
    function SetValue(const AId, AValue: string;
      out AReason: string): Boolean;
    procedure Put(const AId, AValue: string);
    procedure Reset(const AId: string);
    function Revision: Integer;
    function Modes: TStringArray;
    function ListsModes: Boolean;
    function AddMode(const AName, ACopyOf: string;
      out AReason: string): Boolean;
    function RenameMode(const AName, ANew: string;
      out AReason: string): Boolean;
    function RemoveMode(const AName: string; out AReason: string): Boolean;
    function Packages: TTyLpiPackages;
    procedure AddPackage(const AName: string);
    procedure DropPackage(const AName: string);
    function IsPackage: Boolean;
    function Files: TTyLpkFiles;
    procedure AddFile(const AFile: TTyLpkFile);
    procedure DropFile(const APath: string);
    procedure ChangeFile(const AFile: TTyLpkFile);
    function TextAt(const APath: string): string;
    procedure PutText(const APath, AValue: string);
    function AppliedTo(const AText: string): string;
    function Modified: Boolean;
    procedure Discard;
    procedure Rebase(const AText: string);
    property Mode: string read FMode write SetMode;
  end;

function LpiValue(const AText, AId: string): string;
function LpiValues(const AText: string;
  const AIds: array of string): TStringArray;
function WithoutRunParameters(const AText: string): string;

resourcestring
  LpiDiffers = '(differs between the build modes)';
  LpiKeptInLazarusFormat = '(additions, macros and conditions that only ' +
    'Lazarus edits: %d)';
  LpiModeUnnamed = 'Type a name for the build mode.';
  LpiModeTakenFormat = 'There is already a build mode %s.';
  LpiModeLast = 'A project needs one build mode.';
  LpiNumbersOnly = 'Messages are told by their numbers, such as 5024.';
  LpiOldFormat = 'An older Lazarus saved this project and kept this option ' +
    'in another way. Open and save the project in Lazarus once, then the ' +
    'option can be changed here.';

implementation

uses
  StrUtils, tyfpcode.lazarus.lpibook, tyfpcode.lazarus.lpkbook;

type
  TTyLpiWay = (lwText, lwPath, lwPaths, lwNumbers, lwVariables);

const
  FirstMode = 'Default';
  ModesList = 'ProjectOptions/BuildModes';
  SharedMatrix = ModesList + '/SharedMatrixOptions';
  RunPart = 'ProjectOptions/RunParams/';
  RunList = RunPart + 'Modes';
  PackagesList = 'ProjectOptions/RequiredPackages';
  RootOptions = 'CompilerOptions';
  NumberPrefix = 'idx';
  LastVersionWithOneRun = 10;
  RunFormat = '2';
  OptionsFormat = '11';
  NewestOptions = 11;
  FirstWithAnsiStrings = 9;
  FirstReadableOptions = 8;
  LastVersionWithLevels = 9;

function WayOf(const AOption: TTyOption): TTyLpiWay;
begin
  Result := lwText;
  if AOption.Id = OptHiddenMessages then
    Result := lwNumbers
  else if AOption.Id = OptEnvironment then
    Result := lwVariables
  else if AOption.Kind = okPathList then
    Result := lwPaths
  else if (AOption.Kind = okPath) or (AOption.Id = OptProgramFile) or
    (AOption.Id = OptHostProgram) then
    Result := lwPath;
end;

function IsList(const AOption: TTyOption): Boolean;
begin
  Result := AOption.Kind in [okList, okPathList];
end;

function Holds(const AList: TStringArray; const AText: string): Boolean;
var
  Item: string;
begin
  for Item in AList do
    if SameText(Item, AText) then
      Exit(True);
  Result := False;
end;

function ModePath(ANumber: Integer): string;
begin
  Result := ModesList + '/#' + IntToStr(ANumber);
end;

function ListedModes(ALpi: TTyLpiText): Integer;
begin
  Result := ALpi.CountAt(ModesList, 'Item');
end;

function ModesOf(ALpi: TTyLpiText): TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, ListedModes(ALpi));
  for Index := 0 to High(Result) do
    Result[Index] := ALpi.ValueAt(ModePath(Index + 1) + '/Name');
  if Result = nil then
    Result := [FirstMode];
end;

function NumberOfMode(ALpi: TTyLpiText; const AMode: string): Integer;
begin
  for Result := 1 to ListedModes(ALpi) do
    if SameText(ALpi.ValueAt(ModePath(Result) + '/Name'), AMode) then
      Exit;
  Result := 0;
end;

function IsFirst(ALpi: TTyLpiText; ANumber: Integer): Boolean;
begin
  Result := (ANumber = 0) or
    SameText(ALpi.ValueAt(ModePath(ANumber) + '/Default'), OptionOn);
end;

function HoldsPackage(ALpi: TTyLpiText): Boolean;
begin
  Result := ALpi.HasAt(PackagePart);
end;

function RequiredList(ALpi: TTyLpiText): string;
begin
  Result := PackagesList;
  if HoldsPackage(ALpi) then
    Result := PackageRequiredList;
end;

function OptionsOf(ALpi: TTyLpiText; const AMode: string): string;
var
  Number: Integer;
begin
  if HoldsPackage(ALpi) then
    Exit(PackageCompilerPart);
  Number := NumberOfMode(ALpi, AMode);
  Result := RootOptions;
  if not IsFirst(ALpi, Number) then
    Result := ModePath(Number) + '/' + RootOptions;
end;

function KeepsOneRun(ALpi: TTyLpiText): Boolean;
begin
  Result := StrToIntDef(ALpi.ValueAt('ProjectOptions/Version/Value'), 0) <=
    LastVersionWithOneRun;
end;

function PathOf(ALpi: TTyLpiText; const AMode, AId: string): string;
begin
  Result := AId;
  if StartsStr(AnyMode, AId) then
    Result := OptionsOf(ALpi, AMode) + '/' + Copy(AId, Length(AnyMode) + 1,
      Length(AId))
  else if StartsStr(RunMode, AId) then
  begin
    Result := Copy(AId, Length(RunMode) + 1, Length(AId));
    if KeepsOneRun(ALpi) or not ALpi.HasAt(RunList + '/#1') then
      Result := RunPart + Result
    else
      Result := RunList + '/#1/' + Result;
  end;
end;

function DelimOf(ALpi: TTyLpiText; const APath: string): string;
var
  Part: string;
begin
  Part := 'ProjectOptions';
  if HoldsPackage(ALpi) then
    Part := PackagePart;
  if Pos(RootOptions + '/', APath) > 0 then
    Part := Copy(APath, 1, Pos(RootOptions + '/', APath) +
      Length(RootOptions) - 1);
  Result := ALpi.ValueAt(Part + '/PathDelim/Value', '/');
end;

function Delimited(const APath, ADelim: string): string;
begin
  Result := StringReplace(StringReplace(APath, '\', '/', [rfReplaceAll]),
    '/', ADelim, [rfReplaceAll]);
end;

function ReadVariables(ALpi: TTyLpiText; const APath: string): string;
var
  Index: Integer;
  Lines: TStringArray;
  Variable: string;
begin
  Lines := nil;
  SetLength(Lines, StrToIntDef(ALpi.ValueAt(APath + '/Count'), 0));
  for Index := 0 to High(Lines) do
  begin
    Variable := Format('%s/Variable%d/', [APath, Index]);
    Lines[Index] := ALpi.ValueAt(Variable + 'Name') + '=' +
      ALpi.ValueAt(Variable + 'Value');
  end;
  Result := JoinOptionList(Lines);
end;

procedure WriteVariables(ALpi: TTyLpiText; const APath, AValue: string);
var
  Count, Mark: Integer;
  Line, Variable: string;
  Lines: TStringArray;
begin
  ALpi.DeleteAt(APath);
  Lines := SplitOptionList(AValue);
  if Lines = nil then
    Exit;
  ALpi.SetValueAt(APath + '/Count', IntToStr(Length(Lines)));
  Count := 0;
  for Line in Lines do
  begin
    Mark := Pos('=', Line + '=');
    Variable := Format('%s/Variable%d/', [APath, Count]);
    ALpi.SetValueAt(Variable + 'Name', Copy(Line, 1, Mark - 1));
    if Mark < Length(Line) then
      ALpi.SetValueAt(Variable + 'Value', Copy(Line, Mark + 1,
        Length(Line)));
    Inc(Count);
  end;
end;

function ReadNumbers(ALpi: TTyLpiText; const APath: string): string;
var
  Name: string;
  Numbers: TStringArray;
begin
  Numbers := nil;
  for Name in ALpi.NamesAt(APath) do
    if StartsStr(NumberPrefix, Name) and
      SameText(ALpi.ValueAt(APath + '/' + Name), OptionOn) then
      Numbers := Concat(Numbers, [Copy(Name, Length(NumberPrefix) + 1,
        Length(Name))]);
  Result := JoinOptionList(Numbers);
end;

procedure WriteNumbers(ALpi: TTyLpiText; const APath, AValue: string);
var
  Number: string;
begin
  for Number in SplitOptionList(ReadNumbers(ALpi, APath)) do
    ALpi.DeleteValueAt(APath + '/' + NumberPrefix + Number);
  for Number in SplitOptionList(AValue) do
    ALpi.SetValueAt(APath + '/' + NumberPrefix + Number, OptionOn);
end;

function OptionsVersion(ALpi: TTyLpiText; const AMode: string): Integer;
var
  Path: string;
begin
  Path := OptionsOf(ALpi, AMode);
  if ALpi.CountAt(Path) = 0 then
    Exit(NewestOptions);
  Result := StrToIntDef(ALpi.ValueAt(Path + '/Version/Value'), 0);
end;

function KeptOtherwise(ALpi: TTyLpiText; const AMode, AId: string): Boolean;
var
  Version: Integer;
begin
  if (AId = OptDpiAware) or (AId = OptExecutionLevel) then
    Exit(StrToIntDef(ALpi.ValueAt('ProjectOptions/Version/Value'), 0) <=
      LastVersionWithLevels);
  if not StartsStr(AnyMode, AId) then
    Exit(False);
  Version := OptionsVersion(ALpi, AMode);
  Result := (Version < FirstReadableOptions) or
    ((Version < FirstWithAnsiStrings) and (AId = OptAnsiStrings)) or
    ((Version < NewestOptions) and ((AId = OptDebugInfo) or
    (AId = OptDebugKind)));
end;

function OldValue(ALpi: TTyLpiText; const APath, AMode: string;
  const AOption: TTyOption): string;
var
  Options: string;

  function Holds_(const AName, ADefault: string): Boolean;
  begin
    Result := SameText(ALpi.ValueAt(Options + '/Linking/Debugging/' + AName +
      '/Value', ADefault), OptionOn);
  end;

begin
  Options := OptionsOf(ALpi, AMode);
  Result := ALpi.ValueAt(APath, AOption.Default);
  if AOption.Id = OptExecutionLevel then
    case ALpi.ValueAt(APath, '0') of
      '0'..'2': Result := AOption.Choices[StrToInt(ALpi.ValueAt(APath,
        '0'))];
    end
  else if AOption.Id = OptAnsiStrings then
    Result := ALpi.ValueAt(APath, OptionOff)
  else if AOption.Id = OptDebugInfo then
    Result := SwitchText(Holds_('GenerateDebugInfo', OptionOff) or
      Holds_('UseLineInfoUnit', OptionOn) or
      Holds_('UseHeaptrc', OptionOff) or Holds_('UseValgrind', OptionOff));
end;

function ReadValue(ALpi: TTyLpiText; const AMode: string;
  const AOption: TTyOption): string;
var
  Choice, Path: string;
begin
  Path := PathOf(ALpi, AMode, AOption.Id);
  case WayOf(AOption) of
    lwNumbers:
      Exit(ReadNumbers(ALpi, Path));
    lwVariables:
      Exit(ReadVariables(ALpi, Path));
  end;
  if KeptOtherwise(ALpi, AMode, AOption.Id) then
    Result := OldValue(ALpi, Path, AMode, AOption)
  else
    Result := ALpi.ValueAt(Path, AOption.Default);
  case WayOf(AOption) of
    lwPath:
      Result := SetDirSeparators(Result);
    lwPaths:
      Result := JoinOptionList(SplitString(SetDirSeparators(Result), ';'));
  end;
  case AOption.Kind of
    okSwitch:
      if SameText(Result, OptionOn) then
        Result := OptionOn
      else if SameText(Result, OptionOff) then
        Result := OptionOff
      else
        Result := AOption.Default;
    okChoice:
      for Choice in AOption.Choices do
        if SameText(Choice, Result) then
          Exit(Choice);
  end;
end;

procedure NeedRunMode(ALpi: TTyLpiText);
begin
  if KeepsOneRun(ALpi) or ALpi.HasAt(RunList + '/#1') then
    Exit;
  ALpi.SetValueAt(RunPart + 'FormatVersion/Value', RunFormat);
  ALpi.AppendAt(RunList, 'Mode', 0, []);
  ALpi.SetValueAt(RunList + '/#1/Name', 'default');
end;

procedure WriteValue(ALpi: TTyLpiText; const AMode: string;
  const AOption: TTyOption; const AValue: string);
var
  Path, Written: string;
begin
  if StartsStr(RunMode, AOption.Id) and (AValue <> AOption.Default) then
    NeedRunMode(ALpi);
  if StartsStr(AnyMode, AOption.Id) and (AValue <> AOption.Default) and
    (ALpi.CountAt(OptionsOf(ALpi, AMode)) = 0) then
    ALpi.SetValueAt(OptionsOf(ALpi, AMode) + '/Version/Value',
      OptionsFormat);
  Path := PathOf(ALpi, AMode, AOption.Id);
  Written := AValue;
  case WayOf(AOption) of
    lwNumbers:
      begin
        WriteNumbers(ALpi, Path, AValue);
        Exit;
      end;
    lwVariables:
      begin
        WriteVariables(ALpi, Path, AValue);
        Exit;
      end;
    lwPath:
      Written := Delimited(AValue, DelimOf(ALpi, Path));
    lwPaths:
      Written := Delimited(string.Join(';', SplitOptionList(AValue)),
        DelimOf(ALpi, Path));
  end;
  if AValue = AOption.Default then
    ALpi.DeleteValueAt(Path)
  else
    ALpi.SetValueAt(Path, Written);
end;

procedure RenameInMatrix(ALpi: TTyLpiText; const AMode, ANew: string);
var
  Index: Integer;
  Kept: TStringArray;
  Name, Path: string;
begin
  for Index := 1 to ALpi.CountAt(SharedMatrix) do
  begin
    Path := SharedMatrix + '/#' + IntToStr(Index) + '/Modes';
    Kept := nil;
    for Name in ALpi.ValueAt(Path).Split([',']) do
      if not SameText(Name, AMode) then
        Kept := Concat(Kept, [Name])
      else if ANew <> '' then
        Kept := Concat(Kept, [ANew]);
    if Holds(ALpi.ValueAt(Path).Split([',']), AMode) then
      ALpi.SetValueAt(Path, string.Join(',', Kept));
  end;
end;

procedure AddModeTo(ALpi: TTyLpiText; const AName, ACopyOf: string);
var
  Block: TStringArray;
  Path: string;
begin
  if ListedModes(ALpi) = 0 then
  begin
    ALpi.AppendAt(ModesList, 'Item', 1, []);
    ALpi.SetValueAt(ModePath(1) + '/Name', FirstMode);
    ALpi.SetValueAt(ModePath(1) + '/Default', OptionOn);
  end;
  Block := ALpi.BlockAt(OptionsOf(ALpi, ACopyOf));
  ALpi.AppendAt(ModesList, 'Item', 1, []);
  Path := ModePath(ListedModes(ALpi));
  ALpi.SetValueAt(Path + '/Name', AName);
  if Block = nil then
    ALpi.SetValueAt(Path + '/' + RootOptions + '/Version/Value',
      OptionsFormat)
  else
    ALpi.PutBlockAt(Path + '/' + RootOptions, Block);
end;

procedure RemoveModeFrom(ALpi: TTyLpiText; const AName: string);
var
  Next, Number: Integer;
begin
  Number := NumberOfMode(ALpi, AName);
  if (Number = 0) or (ListedModes(ALpi) < 2) then
    Exit;
  if IsFirst(ALpi, Number) then
  begin
    Next := 1 + Ord(Number = 1);
    ALpi.PutBlockAt(RootOptions, ALpi.BlockAt(ModePath(Next) + '/' +
      RootOptions));
    ALpi.DeleteAt(ModePath(Next) + '/' + RootOptions);
    ALpi.SetValueAt(ModePath(Next) + '/Default', OptionOn);
  end;
  ALpi.DropAt(ModesList, 'Item', 1, Number);
  RenameInMatrix(ALpi, AName, '');
end;

function NumberOfPackage(ALpi: TTyLpiText; const AName: string): Integer;
begin
  for Result := 1 to ALpi.CountAt(RequiredList(ALpi)) do
    if SameText(ALpi.ValueAt(Format('%s/#%d/PackageName/Value',
      [RequiredList(ALpi), Result])), AName) then
      Exit;
  Result := 0;
end;

procedure AddPackageTo(ALpi: TTyLpiText; const AName: string);
begin
  if not HoldsPackage(ALpi) then
  begin
    ALpi.AddPackage(AName);
    Exit;
  end;
  if NumberOfPackage(ALpi, AName) > 0 then
    Exit;
  ALpi.AppendAt(PackageRequiredList, 'Item', 1, []);
  ALpi.SetValueAt(Format('%s/#%d/PackageName/Value', [PackageRequiredList,
    ALpi.CountAt(PackageRequiredList)]), AName);
end;

function IsUnitKind(const AKind: string): Boolean;
begin
  Result := (AKind = FileKindUnit) or EndsStr(' ' + FileKindUnit, AKind);
end;

function FileAt(ALpi: TTyLpiText; ANumber: Integer): TTyLpkFile;
var
  Place: string;
begin
  Place := Format('%s/#%d/', [PackageFilesList, ANumber]);
  Result.Path := SetDirSeparators(ALpi.ValueAt(Place + 'Filename/Value'));
  Result.UnitName := ALpi.ValueAt(Place + 'UnitName/Value');
  Result.Kind := ALpi.ValueAt(Place + 'Type/Value', FileKindUnit);
  Result.Registers := SameText(ALpi.ValueAt(Place +
    'HasRegisterProc/Value'), OptionOn);
  Result.IsUsed := SameText(ALpi.ValueAt(Place +
    'AddToUsesPkgSection/Value', SwitchText(IsUnitKind(Result.Kind))),
    OptionOn);
end;

function NumberOfFile(ALpi: TTyLpiText; const APath: string): Integer;
begin
  for Result := 1 to ALpi.CountAt(PackageFilesList) do
    if SameText(FileAt(ALpi, Result).Path, SetDirSeparators(APath)) then
      Exit;
  Result := 0;
end;

procedure PutSwitch(ALpi: TTyLpiText; const APath: string; AOn,
  ADefault: Boolean);
begin
  if AOn = ADefault then
    ALpi.DeleteValueAt(APath)
  else
    ALpi.SetValueAt(APath, SwitchText(AOn));
end;

procedure WriteFile(ALpi: TTyLpiText; ANumber: Integer;
  const AFile: TTyLpkFile);
var
  Place: string;
begin
  Place := Format('%s/#%d/', [PackageFilesList, ANumber]);
  PutSwitch(ALpi, Place + 'HasRegisterProc/Value', AFile.Registers, False);
  PutSwitch(ALpi, Place + 'AddToUsesPkgSection/Value', AFile.IsUsed,
    IsUnitKind(AFile.Kind));
end;

procedure AddFileTo(ALpi: TTyLpiText; const AFile: TTyLpkFile);
var
  Number: Integer;
  Place: string;
begin
  if NumberOfFile(ALpi, AFile.Path) > 0 then
    Exit;
  ALpi.AppendAt(PackageFilesList, 'Item', 1, []);
  Number := ALpi.CountAt(PackageFilesList);
  Place := Format('%s/#%d/', [PackageFilesList, Number]);
  ALpi.SetValueAt(Place + 'Filename/Value', Delimited(AFile.Path,
    DelimOf(ALpi, Place)));
  if AFile.Kind <> FileKindUnit then
    ALpi.SetValueAt(Place + 'Type/Value', AFile.Kind);
  if AFile.UnitName <> '' then
    ALpi.SetValueAt(Place + 'UnitName/Value', AFile.UnitName);
  WriteFile(ALpi, Number, AFile);
end;

procedure Perform(ALpi: TTyLpiText; const AStep: TTyLpiStep;
  const AOption: TTyOption);
var
  Number: Integer;
begin
  case AStep.Kind of
    lskValue:
      if (AStep.Mode = '') or Holds(ModesOf(ALpi), AStep.Mode) then
        WriteValue(ALpi, AStep.Mode, AOption, AStep.Value);
    lskAddMode:
      if not Holds(ModesOf(ALpi), AStep.Mode) then
        AddModeTo(ALpi, AStep.Mode, AStep.Value);
    lskRenameMode:
      begin
        Number := NumberOfMode(ALpi, AStep.Mode);
        if Number = 0 then
          Exit;
        ALpi.SetValueAt(ModePath(Number) + '/Name', AStep.Value);
        RenameInMatrix(ALpi, AStep.Mode, AStep.Value);
      end;
    lskRemoveMode:
      RemoveModeFrom(ALpi, AStep.Mode);
    lskAddPackage:
      AddPackageTo(ALpi, AStep.Id);
    lskDropPackage:
      ALpi.DropAt(RequiredList(ALpi), 'Item', 1, NumberOfPackage(ALpi,
        AStep.Id));
    lskText:
      if AStep.Value = '' then
        ALpi.DeleteValueAt(AStep.Id)
      else
        ALpi.SetValueAt(AStep.Id, AStep.Value);
    lskAddFile:
      AddFileTo(ALpi, AStep.Entry);
    lskDropFile:
      ALpi.DropAt(PackageFilesList, 'Item', 1, NumberOfFile(ALpi,
        AStep.Entry.Path));
    lskChangeFile:
      if NumberOfFile(ALpi, AStep.Entry.Path) > 0 then
        WriteFile(ALpi, NumberOfFile(ALpi, AStep.Entry.Path), AStep.Entry);
  end;
end;

function LpiValues(const AText: string;
  const AIds: array of string): TStringArray;
var
  Book: TTyOptionBook;
  Index: Integer;
  Lpi: TTyLpiText;
begin
  Result := nil;
  SetLength(Result, Length(AIds));
  Book := TTyOptionBook.Create;
  Lpi := TTyLpiText.Create(AText);
  try
    DescribeLpiOptions(Book);
    for Index := 0 to High(AIds) do
      Result[Index] := ReadValue(Lpi, '',
        Book.Options[Book.IndexOf(AIds[Index])]);
  finally
    Lpi.Free;
    Book.Free;
  end;
end;

function LpiValue(const AText, AId: string): string;
begin
  Result := LpiValues(AText, [AId])[0];
end;

function WithoutRunParameters(const AText: string): string;
var
  Lpi: TTyLpiText;
begin
  Lpi := TTyLpiText.Create(AText);
  try
    Lpi.DeleteAt('ProjectOptions/RunParams');
    Result := Lpi.Text;
  finally
    Lpi.Free;
  end;
end;

constructor TTyLpiOptions.Create(const AText, ARoot: string);
var
  Index: Integer;
begin
  inherited Create;
  FBase := AText;
  FRoot := IncludeTrailingPathDelimiter(ARoot);
  FBook := TTyOptionBook.Create;
  Work;
  if IsPackage then
    DescribeLpkOptions(FBook)
  else
    DescribeLpiOptions(FBook);
  for Index := 0 to High(FBook.Options) do
    if FBook.Options[Index].Kind = okChoice then
      while Offered(Index) do;
end;

destructor TTyLpiOptions.Destroy;
begin
  FWork.Free;
  FBook.Free;
  inherited Destroy;
end;

function TTyLpiOptions.Offered(AIndex: Integer): Boolean;
var
  Name, Used: string;
  Option: TTyOption;
begin
  Option := FBook.Options[AIndex];
  for Name in Modes do
  begin
    Used := ReadValue(FWork, Name, Option);
    if not Holds(Option.Choices, Used) then
    begin
      FBook.AddChoice(AIndex, Used);
      Exit(True);
    end;
  end;
  Result := False;
end;

procedure TTyLpiOptions.Work;
var
  Option: TTyOption;
  Step: TTyLpiStep;
begin
  FreeAndNil(FWork);
  FWork := TTyLpiText.Create(FBase);
  for Step in FSteps do
  begin
    Option := Default(TTyOption);
    if Step.Kind = lskValue then
      Option := OptionOf(Step.Id);
    Perform(FWork, Step, Option);
  end;
  if (FMode <> '') and not Holds(Modes, FMode) then
    FMode := '';
  Inc(FRevision);
end;

function TTyLpiOptions.Pages: TTyOptionPages;
begin
  Result := FBook.Pages;
end;

function TTyLpiOptions.Options: TTyOptions;
begin
  Result := FBook.Options;
end;

function TTyLpiOptions.Revision: Integer;
begin
  Result := FRevision;
end;

function TTyLpiOptions.OptionOf(const AId: string): TTyOption;
var
  Index: Integer;
begin
  Index := FBook.IndexOf(AId);
  if Index < 0 then
    raise EArgumentException.CreateFmt('A project has no option %s', [AId]);
  Result := FBook.Options[Index];
end;

function TTyLpiOptions.Modes: TStringArray;
begin
  Result := ModesOf(FWork);
end;

function TTyLpiOptions.ListsModes: Boolean;
begin
  Result := ListedModes(FWork) > 0;
end;

procedure TTyLpiOptions.SetMode(const AMode: string);
begin
  if FMode = AMode then
    Exit;
  FMode := AMode;
  Inc(FRevision);
end;

function TTyLpiOptions.ShownModes(const AId: string): TStringArray;
begin
  if not StartsStr(AnyMode, AId) then
    Result := ['']
  else if FMode <> '' then
    Result := [FMode]
  else
    Result := Modes;
end;

function TTyLpiOptions.ValueIn(const AMode, AId: string): string;
begin
  Result := ReadValue(FWork, AMode, OptionOf(AId));
end;

function TTyLpiOptions.Differs(const AId: string): Boolean;
var
  Names: TStringArray;
  Name: string;
begin
  Names := ShownModes(AId);
  for Name in Names do
    if ValueIn(Name, AId) <> ValueIn(Names[0], AId) then
      Exit(True);
  Result := False;
end;

function TTyLpiOptions.Value(const AId: string): string;
var
  Common, Kept: TStringArray;
  Item, Name: string;
begin
  Result := ValueIn(ShownModes(AId)[0], AId);
  if not Differs(AId) then
    Exit;
  if not IsList(OptionOf(AId)) then
    Exit('');
  Common := SplitOptionList(Result);
  for Name in ShownModes(AId) do
  begin
    Kept := nil;
    for Item in Common do
      if Holds(SplitOptionList(ValueIn(Name, AId)), Item) then
        Kept := Concat(Kept, [Item]);
    Common := Kept;
  end;
  Result := JoinOptionList(Common);
end;

function TTyLpiOptions.IsDefault(const AId: string): Boolean;
var
  Name: string;
begin
  for Name in ShownModes(AId) do
    if ValueIn(Name, AId) <> OptionOf(AId).Default then
      Exit(False);
  Result := True;
end;

function TTyLpiOptions.KeptInLazarus: Integer;
var
  Name, Root: string;
begin
  Result := FWork.CountAt(SharedMatrix);
  for Name in ShownModes(OptCustom) do
  begin
    Root := OptionsOf(FWork, Name);
    Inc(Result, FWork.CountAt(Root + '/BuildMacros') +
      Ord(FWork.HasAt(Root + '/Conditionals')));
  end;
end;

function TTyLpiOptions.Remark(const AId: string): string;
begin
  Result := '';
  if Differs(AId) then
    Result := LpiDiffers
  else if (AId = OptCustom) and (KeptInLazarus > 0) then
    Result := Format(LpiKeptInLazarusFormat, [KeptInLazarus]);
end;

function TTyLpiOptions.Tidy(const AOption: TTyOption;
  const AValue: string): string;
var
  Index: Integer;
  Items: TStringArray;

  function Relative(const APath: string): string;
  begin
    Result := APath;
    if SameText(ExtractFileDrive(APath), ExtractFileDrive(FRoot)) and
      (ExtractFileDrive(APath) <> '') then
      Result := ExtractRelativePath(FRoot, APath);
    if Result = '' then
      Result := '.';
  end;

begin
  Result := AValue;
  if AValue = '' then
    Exit;
  case WayOf(AOption) of
    lwPath:
      Result := Relative(AValue);
    lwPaths:
      begin
        Items := SplitOptionList(AValue);
        for Index := 0 to High(Items) do
          Items[Index] := Relative(Items[Index]);
        Result := JoinOptionList(Items);
      end;
  end;
end;

procedure TTyLpiOptions.AddStep(AKind: TTyLpiStepKind; const AMode, AId,
  AValue: string);
var
  Step: TTyLpiStep;
begin
  Step.Kind := AKind;
  Step.Mode := AMode;
  Step.Id := AId;
  Step.Value := AValue;
  Step.Entry := Default(TTyLpkFile);
  FSteps := Concat(FSteps, [Step]);
end;

procedure TTyLpiOptions.SetStep(const AMode: string;
  const AOption: TTyOption; const AValue: string);
var
  Index, Kept, Last: Integer;
begin
  Last := High(FSteps);
  while (Last >= 0) and not (FSteps[Last].Kind in [lskAddMode,
    lskRenameMode, lskRemoveMode]) do
    Dec(Last);
  Kept := Last + 1;
  for Index := Last + 1 to High(FSteps) do
    if (FSteps[Index].Kind <> lskValue) or
      (FSteps[Index].Id <> AOption.Id) or
      not SameText(FSteps[Index].Mode, AMode) then
    begin
      FSteps[Kept] := FSteps[Index];
      Inc(Kept);
    end;
  SetLength(FSteps, Kept);
  Work;
  if ReadValue(FWork, AMode, AOption) <> AValue then
    AddStep(lskValue, AMode, AOption.Id, AValue);
end;

function MessageNumbers(const AValue: string; out ANumbers: string): Boolean;
var
  Number: Integer;
  Part: string;
  Parts: TStringArray;
begin
  Result := True;
  Parts := nil;
  for Part in AValue.Split([#10, #13, ',', ';', ' ']) do
    if Part <> '' then
    begin
      Result := Result and TryStrToInt(Part, Number) and (Number > 0);
      if Result and not Holds(Parts, IntToStr(Number)) then
        Parts := Concat(Parts, [IntToStr(Number)]);
    end;
  ANumbers := JoinOptionList(Parts);
end;

function TTyLpiOptions.SetValue(const AId, AValue: string;
  out AReason: string): Boolean;
var
  Given: string;
  Item, Name: string;
  Kept: TStringArray;
  Option: TTyOption;
  Shown, Wanted: TStringArray;
begin
  Option := OptionOf(AId);
  Result := CheckOption(Option, AValue, AReason);
  if not Result then
    Exit;
  for Name in ShownModes(AId) do
    if KeptOtherwise(FWork, Name, AId) then
    begin
      AReason := LpiOldFormat;
      Exit(False);
    end;
  Given := AValue;
  if (WayOf(Option) = lwNumbers) and
    not MessageNumbers(AValue, Given) then
  begin
    AReason := LpiNumbersOnly;
    Exit(False);
  end;
  Wanted := SplitOptionList(Tidy(Option, Given));
  Shown := SplitOptionList(Value(AId));
  if IsList(Option) and Differs(AId) then
    for Name in ShownModes(AId) do
    begin
      Kept := nil;
      for Item in SplitOptionList(ValueIn(Name, AId)) do
        if Holds(Wanted, Item) or not Holds(Shown, Item) then
          Kept := Concat(Kept, [Item]);
      for Item in Wanted do
        if not Holds(Kept, Item) then
          Kept := Concat(Kept, [Item]);
      SetStep(Name, Option, JoinOptionList(Kept));
    end
  else
    Put(AId, Tidy(Option, Given));
  Work;
end;

procedure TTyLpiOptions.Put(const AId, AValue: string);
var
  Name: string;
begin
  for Name in ShownModes(AId) do
    SetStep(Name, OptionOf(AId), AValue);
  Work;
end;

procedure TTyLpiOptions.Reset(const AId: string);
begin
  Put(AId, OptionOf(AId).Default);
end;

function NameOfModeIsFree(const AModes: TStringArray; const AName: string;
  out AReason: string): Boolean;
begin
  AReason := '';
  if Trim(AName) = '' then
    AReason := LpiModeUnnamed
  else if Holds(AModes, Trim(AName)) then
    AReason := Format(LpiModeTakenFormat, [Trim(AName)]);
  Result := AReason = '';
end;

function TTyLpiOptions.AddMode(const AName, ACopyOf: string;
  out AReason: string): Boolean;
begin
  Result := NameOfModeIsFree(Modes, AName, AReason);
  if not Result then
    Exit;
  AddStep(lskAddMode, Trim(AName), '', ACopyOf);
  Work;
  Mode := Trim(AName);
end;

function TTyLpiOptions.RenameMode(const AName, ANew: string;
  out AReason: string): Boolean;
var
  WasShown: Boolean;
begin
  AReason := '';
  if AName = Trim(ANew) then
    Exit(True);
  Result := SameText(AName, Trim(ANew)) or
    NameOfModeIsFree(Modes, ANew, AReason);
  if not Result then
    Exit;
  WasShown := SameText(FMode, AName);
  AddStep(lskRenameMode, AName, '', Trim(ANew));
  Work;
  if WasShown then
    Mode := Trim(ANew);
end;

function TTyLpiOptions.RemoveMode(const AName: string;
  out AReason: string): Boolean;
begin
  AReason := '';
  Result := Length(Modes) > 1;
  if not Result then
  begin
    AReason := LpiModeLast;
    Exit;
  end;
  AddStep(lskRemoveMode, AName, '', '');
  Work;
end;

function TTyLpiOptions.Packages: TTyLpiPackages;
var
  Index: Integer;
  Path: string;
begin
  Result := nil;
  SetLength(Result, FWork.CountAt(RequiredList(FWork)));
  for Index := 0 to High(Result) do
  begin
    Path := Format('%s/#%d/', [RequiredList(FWork), Index + 1]);
    Result[Index].Name := FWork.ValueAt(Path + 'PackageName/Value');
    Result[Index].Path := SetDirSeparators(FWork.ValueAt(Path +
      'DefaultFilename/Value'));
    if FWork.HasAt(Path + 'MinVersion') then
      Result[Index].MinVersion := Format('%s.%s', [
        FWork.ValueAt(Path + 'MinVersion/Major', '0'),
        FWork.ValueAt(Path + 'MinVersion/Minor', '0')]);
  end;
end;

procedure TTyLpiOptions.AddPackage(const AName: string);
begin
  if NumberOfPackage(FWork, AName) > 0 then
    Exit;
  AddStep(lskAddPackage, '', AName, '');
  Work;
end;

procedure TTyLpiOptions.DropPackage(const AName: string);
begin
  if NumberOfPackage(FWork, AName) = 0 then
    Exit;
  AddStep(lskDropPackage, '', AName, '');
  Work;
end;

function TTyLpiOptions.IsPackage: Boolean;
begin
  Result := HoldsPackage(FWork);
end;

function TTyLpiOptions.Files: TTyLpkFiles;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, FWork.CountAt(PackageFilesList));
  for Index := 0 to High(Result) do
    Result[Index] := FileAt(FWork, Index + 1);
end;

procedure TTyLpiOptions.AddFileStep(AKind: TTyLpiStepKind;
  const AFile: TTyLpkFile);
begin
  AddStep(AKind, '', '', '');
  FSteps[High(FSteps)].Entry := AFile;
  Work;
end;

procedure TTyLpiOptions.AddFile(const AFile: TTyLpkFile);
begin
  if NumberOfFile(FWork, AFile.Path) = 0 then
    AddFileStep(lskAddFile, AFile);
end;

procedure TTyLpiOptions.DropFile(const APath: string);
var
  Dropped: TTyLpkFile;
begin
  if NumberOfFile(FWork, APath) = 0 then
    Exit;
  Dropped := Default(TTyLpkFile);
  Dropped.Path := APath;
  AddFileStep(lskDropFile, Dropped);
end;

procedure TTyLpiOptions.ChangeFile(const AFile: TTyLpkFile);
begin
  if NumberOfFile(FWork, AFile.Path) > 0 then
    AddFileStep(lskChangeFile, AFile);
end;

function TTyLpiOptions.TextAt(const APath: string): string;
begin
  Result := FWork.ValueAt(APath);
end;

procedure TTyLpiOptions.PutText(const APath, AValue: string);
var
  Index: Integer;
begin
  for Index := High(FSteps) downto 0 do
    if (FSteps[Index].Kind = lskText) and (FSteps[Index].Id = APath) then
      Delete(FSteps, Index, 1);
  Work;
  if TextAt(APath) = AValue then
    Exit;
  AddStep(lskText, '', APath, AValue);
  Work;
end;

function TTyLpiOptions.AppliedTo(const AText: string): string;
var
  Kept: string;
begin
  Kept := FBase;
  FBase := AText;
  try
    Work;
    Result := FWork.Text;
  finally
    FBase := Kept;
    Work;
  end;
end;

function TTyLpiOptions.Modified: Boolean;
begin
  Result := FWork.Text <> FBase;
end;

procedure TTyLpiOptions.Discard;
begin
  FSteps := nil;
  Work;
end;

procedure TTyLpiOptions.Rebase(const AText: string);
begin
  FBase := AText;
  Work;
end;

end.
