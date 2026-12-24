unit tyfpcode.app.projectoptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.options, tyfpcode.core.project,
  tyfpcode.app.projectunits, tyfpcode.design.formunit,
  tyfpcode.lazarus.lpioptions;

type
  TTyProjectOptions = class(TInterfacedObject, ITyOptionStore)
  private
    FBaseForms: TTyCreatedForms;
    FForms: TTyCreatedForms;
    FFormsRevision: Integer;
    FIcon: string;
    FIconRevision: Integer;
    FLpi: TTyLpiOptions;
    FLpiStore: ITyOptionStore;
    FMainUnit: string;
    FPath: string;
    FTexts: ITyProjectTexts;
    FUnitForms: TTyCreatedForms;
    function IconPath: string;
    function ProgramForms: TTyCreatedForms;
    procedure Know(AProject: TTyProject);
    procedure FollowProgram;
    procedure TakeFiles;
    function SaveProgram(const ABefore, AAfter: string;
      out AReason: string): Boolean;
  public
    constructor Create(const ATexts: ITyProjectTexts; AProject: TTyProject);
    destructor Destroy; override;
    function Pages: TTyOptionPages;
    function Options: TTyOptions;
    function Value(const AId: string): string;
    function IsDefault(const AId: string): Boolean;
    function Remark(const AId: string): string;
    function SetValue(const AId, AValue: string;
      out AReason: string): Boolean;
    procedure Reset(const AId: string);
    function Revision: Integer;
    function OtherForms: TTyCreatedForms;
    procedure SetForms(const AForms: TTyCreatedForms);
    function Modified: Boolean;
    procedure Discard;
    procedure Reread(AProject: TTyProject);
    function Save(out AReason: string): Boolean;
    property Forms: TTyCreatedForms read FForms;
    property Lpi: TTyLpiOptions read FLpi;
    property Path: string read FPath;
  end;

implementation

uses
  FileUtil, tyfpcode.lazarus.lpibook;

const
  MainUnitFlag = 'ProjectOptions/General/Flags/MainUnitHas%s/Value';
  HasIcon = '0';

function SameForms(const AFirst, ASecond: TTyCreatedForms): Boolean;
var
  Index: Integer;
begin
  Result := Length(AFirst) = Length(ASecond);
  for Index := 0 to High(AFirst) do
    Result := Result and SameText(AFirst[Index].Name, ASecond[Index].Name);
end;

function Listed(const AForms: TTyCreatedForms; const AName: string): Boolean;
var
  Form: TTyCreatedForm;
begin
  for Form in AForms do
    if SameText(Form.Name, AName) then
      Exit(True);
  Result := False;
end;

constructor TTyProjectOptions.Create(const ATexts: ITyProjectTexts;
  AProject: TTyProject);
var
  Text: string;
begin
  inherited Create;
  FTexts := ATexts;
  FPath := AProject.Path;
  Know(AProject);
  if not FTexts.Read(AProject.Path, Text) then
    Text := string(AProject.OriginalBytes);
  FLpi := TTyLpiOptions.Create(Text, AProject.Root);
  FLpiStore := FLpi;
  FBaseForms := ProgramForms;
  FForms := FBaseForms;
end;

destructor TTyProjectOptions.Destroy;
begin
  FLpiStore := nil;
  inherited Destroy;
end;

procedure TTyProjectOptions.Know(AProject: TTyProject);
var
  Form: TTyCreatedForm;
  Index: Integer;
begin
  FMainUnit := AProject.MainUnitPath;
  FUnitForms := nil;
  for Index := 0 to AProject.UnitCount - 1 do
  begin
    Form.Name := AProject.Units[Index].ComponentName;
    Form.ClassText := 'T' + Form.Name;
    if (Form.Name <> '') and
      not SameText(AProject.Units[Index].BaseClass, FrameBase) then
      FUnitForms := Concat(FUnitForms, [Form]);
  end;
end;

function TTyProjectOptions.IconPath: string;
begin
  Result := ChangeFileExt(FPath, '.ico');
end;

function TTyProjectOptions.ProgramForms: TTyCreatedForms;
var
  Source: TTyFormUnit;
  Text: string;
begin
  Result := nil;
  if (FMainUnit = '') or
    not FTexts.Read(FMainUnit, Text) then
    Exit;
  Source := TTyFormUnit.Create(UTF8Decode(Text));
  try
    Result := Source.CreatedForms;
  finally
    Source.Free;
  end;
end;

function TTyProjectOptions.Pages: TTyOptionPages;
begin
  Result := FLpi.Pages;
end;

function TTyProjectOptions.Options: TTyOptions;
begin
  Result := FLpi.Options;
end;

function TTyProjectOptions.Value(const AId: string): string;
begin
  Result := FLpi.Value(AId);
  if AId <> OptIcon then
    Exit;
  if Result <> HasIcon then
    Result := ''
  else if FIcon <> '' then
    Result := FIcon
  else
    Result := IconPath;
end;

function TTyProjectOptions.IsDefault(const AId: string): Boolean;
begin
  Result := FLpi.IsDefault(AId);
end;

function TTyProjectOptions.Remark(const AId: string): string;
begin
  Result := FLpi.Remark(AId);
end;

function TTyProjectOptions.SetValue(const AId, AValue: string;
  out AReason: string): Boolean;
var
  Option: TTyOption;
begin
  if AId <> OptIcon then
    Exit(FLpi.SetValue(AId, AValue, AReason));
  for Option in FLpi.Options do
    if Option.Id = AId then
      Break;
  Result := CheckOption(Option, AValue, AReason);
  if not Result then
    Exit;
  FIcon := '';
  if not SameFileName(AValue, IconPath) then
    FIcon := AValue;
  Inc(FIconRevision);
  if AValue = '' then
    FLpi.Reset(AId)
  else
    FLpi.Put(AId, HasIcon);
end;

procedure TTyProjectOptions.Reset(const AId: string);
begin
  if AId = OptIcon then
    FIcon := '';
  FLpi.Reset(AId);
end;

function TTyProjectOptions.Revision: Integer;
begin
  Result := FLpi.Revision + FFormsRevision + FIconRevision;
end;

function TTyProjectOptions.OtherForms: TTyCreatedForms;
var
  Form: TTyCreatedForm;
begin
  Result := nil;
  for Form in FUnitForms do
    if not Listed(FForms, Form.Name) then
      Result := Concat(Result, [Form]);
  for Form in FBaseForms do
    if not Listed(FForms, Form.Name) and not Listed(Result, Form.Name) then
      Result := Concat(Result, [Form]);
end;

procedure TTyProjectOptions.SetForms(const AForms: TTyCreatedForms);
begin
  FForms := Copy(AForms);
  Inc(FFormsRevision);
end;

function TTyProjectOptions.Modified: Boolean;
begin
  Result := FLpi.Modified or (FIcon <> '') or
    not SameForms(FForms, FBaseForms);
end;

procedure TTyProjectOptions.Discard;
begin
  FLpi.Discard;
  FIcon := '';
  FForms := FBaseForms;
  Inc(FFormsRevision);
end;

procedure TTyProjectOptions.Reread(AProject: TTyProject);
begin
  Know(AProject);
  TakeFiles;
end;

procedure TTyProjectOptions.FollowProgram;
var
  Form: TTyCreatedForm;
  Kept, Now: TTyCreatedForms;
begin
  Now := ProgramForms;
  if SameForms(FForms, FBaseForms) then
    FForms := Now
  else
  begin
    Kept := nil;
    for Form in FForms do
      if Listed(Now, Form.Name) or not Listed(FBaseForms, Form.Name) then
        Kept := Concat(Kept, [Form]);
    for Form in Now do
      if not Listed(Kept, Form.Name) and
        not Listed(FBaseForms, Form.Name) then
        Kept := Concat(Kept, [Form]);
    FForms := Kept;
  end;
  FBaseForms := Now;
end;

procedure TTyProjectOptions.TakeFiles;
var
  Text: string;
begin
  if FTexts.Read(FPath, Text) then
    FLpi.Rebase(Text);
  FollowProgram;
  Inc(FFormsRevision);
end;

function LinksResources(const ALpi: string): Boolean;
begin
  Result := (LpiValue(ALpi, OptUseVersion) = OptionOn) or
    (LpiValue(ALpi, OptManifest) = OptionOn) or
    (LpiValue(ALpi, OptIcon) = HasIcon);
end;

function TTyProjectOptions.SaveProgram(const ABefore, AAfter: string;
  out AReason: string): Boolean;
var
  Source: TTyFormUnit;
  Text: string;

  function Follows(const AStatement: string): Boolean;
  begin
    Result := LpiValue(AAfter, Format(MainUnitFlag, [AStatement])) =
      OptionOn;
  end;

begin
  AReason := '';
  Result := True;
  if (FMainUnit = '') or
    not FTexts.Read(FMainUnit, Text) then
    Exit;
  Source := TTyFormUnit.Create(UTF8Decode(Text));
  try
    if (LpiValue(ABefore, OptTitle) <> LpiValue(AAfter, OptTitle)) and
      Follows('TitleStatement') then
      if LpiValue(AAfter, OptTitle) = '' then
        Source.SetApplicationValue('Title', '')
      else
        Source.SetApplicationValue('Title',
          QuotedStr(LpiValue(AAfter, OptTitle)));
    if (LpiValue(ABefore, OptScaled) <> LpiValue(AAfter, OptScaled)) and
      Follows('ScaledStatement') then
      if LpiValue(AAfter, OptScaled) = OptionOn then
        Source.SetApplicationValue('Scaled', OptionOn)
      else
        Source.SetApplicationValue('Scaled', '');
    if LinksResources(AAfter) and not LinksResources(ABefore) then
      Source.LinkResources;
    if not SameForms(FForms, FBaseForms) and
      not Source.SetCreatedForms(FForms) then
    begin
      AReason := Source.Problem;
      Exit(False);
    end;
    if UTF8Encode(Source.Text) <> Text then
      Result := FTexts.Write(FMainUnit,
        UTF8Encode(Source.Text), AReason);
  finally
    Source.Free;
  end;
end;

function TTyProjectOptions.Save(out AReason: string): Boolean;
var
  After, Before, Unused: string;
begin
  AReason := '';
  if not FTexts.Read(FPath, Before) then
  begin
    AReason := Format(ProjectNotRead, [FPath]);
    Exit(False);
  end;
  FollowProgram;
  After := FLpi.AppliedTo(Before);
  if (After <> Before) and not FTexts.Write(FPath, After, AReason) then
    Exit(False);
  Result := (FIcon = '') or CopyFile(FIcon, IconPath);
  if not Result then
    AReason := Format(ProjectIconNotCopied, [FIcon]);
  Result := Result and SaveProgram(Before, After, AReason);
  if not Result then
  begin
    if After <> Before then
      FTexts.Write(FPath, Before, Unused);
    Exit;
  end;
  FIcon := '';
  FLpi.Discard;
  FBaseForms := FForms;
  TakeFiles;
end;

end.
