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
    FProject: TTyProject;
    FTexts: ITyProjectTexts;
    function IconPath: string;
    function ProgramForms: TTyCreatedForms;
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
    procedure Reread;
    function Save(out AReason: string): Boolean;
    property Forms: TTyCreatedForms read FForms;
    property Lpi: TTyLpiOptions read FLpi;
    property Project: TTyProject read FProject;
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
  FProject := AProject;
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

function TTyProjectOptions.IconPath: string;
begin
  Result := ChangeFileExt(FProject.Path, '.ico');
end;

function TTyProjectOptions.ProgramForms: TTyCreatedForms;
var
  Source: TTyFormUnit;
  Text: string;
begin
  Result := nil;
  if (FProject.MainUnitPath = '') or
    not FTexts.Read(FProject.MainUnitPath, Text) then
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
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to FProject.UnitCount - 1 do
  begin
    Form.Name := FProject.Units[Index].ComponentName;
    Form.ClassText := 'T' + Form.Name;
    if (Form.Name <> '') and
      not SameText(FProject.Units[Index].BaseClass, FrameBase) and
      not Listed(FForms, Form.Name) then
      Result := Concat(Result, [Form]);
  end;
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

procedure TTyProjectOptions.Reread;
var
  Text: string;
  WasChanged: Boolean;
begin
  if FTexts.Read(FProject.Path, Text) then
    FLpi.Rebase(Text);
  WasChanged := not SameForms(FForms, FBaseForms);
  FBaseForms := ProgramForms;
  if not WasChanged then
    FForms := FBaseForms;
  Inc(FFormsRevision);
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
  if (FProject.MainUnitPath = '') or
    not FTexts.Read(FProject.MainUnitPath, Text) then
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
    if not SameForms(FForms, FBaseForms) and
      not Source.SetCreatedForms(FForms) then
    begin
      AReason := Source.Problem;
      Exit(False);
    end;
    if UTF8Encode(Source.Text) <> Text then
      Result := FTexts.Write(FProject.MainUnitPath,
        UTF8Encode(Source.Text), AReason);
  finally
    Source.Free;
  end;
end;

function TTyProjectOptions.Save(out AReason: string): Boolean;
var
  After, Before: string;
begin
  AReason := '';
  if not FTexts.Read(FProject.Path, Before) then
  begin
    AReason := Format(ProjectNotRead, [FProject.Path]);
    Exit(False);
  end;
  After := FLpi.AppliedTo(Before);
  if (FIcon <> '') and not CopyFile(FIcon, IconPath) then
  begin
    AReason := Format(ProjectIconNotCopied, [FIcon]);
    Exit(False);
  end;
  Result := SaveProgram(Before, After, AReason) and
    ((After = Before) or FTexts.Write(FProject.Path, After, AReason));
  if not Result then
    Exit;
  FIcon := '';
  FLpi.Discard;
  FBaseForms := FForms;
  Reread;
end;

end.
