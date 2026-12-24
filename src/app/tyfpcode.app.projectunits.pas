unit tyfpcode.app.projectunits;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.project;

type
  ITyProjectTexts = interface
    ['{0B7C7A0E-3E2D-4B0B-8C53-6E4B7F2D9A61}']
    function Read(const APath: string; out AText: string): Boolean;
    function Write(const APath, AText: string;
      out AReason: string): Boolean;
  end;

  TTyProjectForm = record
    ClassText: string;
    UnitText: string;
    UnitPath: string;
    BaseClass: string;
  end;

  TTyProjectForms = array of TTyProjectForm;

  TTyProjectUnits = class
  private
    FTexts: ITyProjectTexts;
    function BaseOf(AProject: TTyProject; const AUnitText,
      AClassText: string): string;
    function RelativeTo(AProject: TTyProject; const APath: string): string;
  public
    constructor Create(const ATexts: ITyProjectTexts);
    function AddUnit(AProject: TTyProject; const APath, AUnitName: string;
      out AReason: string): Boolean;
    function RemoveUnit(AProject: TTyProject; const APath: string;
      out AReason: string): Boolean;
    function AddPackage(AProject: TTyProject; const AName: string;
      out AReason: string): Boolean;
    function RenameForm(AProject: TTyProject; const AUnitPath, AOld,
      ANew: string; out AReason: string): Boolean;
    function Forms(AProject: TTyProject): TTyProjectForms;
    function FreeName(AProject: TTyProject; const AFolder,
      AStem: string): string;
  end;

const
  FormBase = 'Form';
  FrameBase = 'Frame';
  DataModuleBase = 'DataModule';

resourcestring
  ProjectNotRead = 'The project file %s could not be read.';
  ProjectNotChanged = 'The unit was not added to %s: %s';
  ProjectUnitNotRemoved = 'The file was not taken out of %s: %s';
  ProjectPackageNotAdded = '%s was not added to the packages of %s: %s';
  ProjectIconNotCopied = 'The icon %s could not be copied.';
  ProjectFormNotRenamed = 'The form was not renamed in %s: %s';

implementation

uses
  tyfpcode.design.formunit, tyfpcode.design.lfmtext,
  tyfpcode.lazarus.lpitext;

const
  LclPackages: array[0..3] of string = ('LCL', 'LCLBase', 'FCL', 'LazUtils');

constructor TTyProjectUnits.Create(const ATexts: ITyProjectTexts);
begin
  inherited Create;
  FTexts := ATexts;
end;

function TTyProjectUnits.RelativeTo(AProject: TTyProject;
  const APath: string): string;
begin
  Result := ExtractRelativePath(IncludeTrailingPathDelimiter(AProject.Root),
    APath);
end;

function TTyProjectUnits.BaseOf(AProject: TTyProject; const AUnitText,
  AClassText: string): string;
var
  Ancestor: string;
  Dot, Index: Integer;
  Source: TTyFormUnit;
begin
  Source := TTyFormUnit.Create(UTF8Decode(AUnitText));
  try
    Ancestor := Source.AncestorOf(AClassText);
  finally
    Source.Free;
  end;
  Dot := LastDelimiter('.', Ancestor);
  Ancestor := Copy(Ancestor, Dot + 1, MaxInt);
  for Index := 0 to AProject.UnitCount - 1 do
    if (AProject.Units[Index].ComponentName <> '') and
      (AProject.Units[Index].BaseClass <> '') and
      SameText('T' + AProject.Units[Index].ComponentName, Ancestor) then
      Exit(AProject.Units[Index].BaseClass);
  Result := FormBase;
  if Pos('datamodule', LowerCase(Ancestor)) > 0 then
    Result := DataModuleBase
  else if Pos('frame', LowerCase(Ancestor)) > 0 then
    Result := FrameBase;
end;

function IsUnit(const AText: string): Boolean;
var
  Source: TTyFormUnit;
begin
  Source := TTyFormUnit.Create(UTF8Decode(AText));
  try
    Result := Source.UnitHeading <> '';
  finally
    Source.Free;
  end;
end;

function TTyProjectUnits.AddUnit(AProject: TTyProject; const APath,
  AUnitName: string; out AReason: string): Boolean;
var
  Base, ClassText, Component, Folder, LfmText, LpiText, ProgramText,
    Relative, UnitText: string;
  Created: Boolean;
  Lpi: TTyLpiText;
  Source: TTyFormUnit;
begin
  AReason := '';
  Result := AProject.IndexOfUnitPath(APath) >= 0;
  if Result then
    Exit;
  if not FTexts.Read(AProject.Path, LpiText) then
  begin
    AReason := Format(ProjectNotRead, [AProject.Path]);
    Exit;
  end;
  Component := '';
  Base := '';
  if not FTexts.Read(APath, UnitText) then
    UnitText := '';
  if FTexts.Read(ChangeFileExt(APath, '.lfm'), LfmText) and
    LfmRoot(LfmText, Component, ClassText) and (UnitText <> '') then
    Base := BaseOf(AProject, UnitText, ClassText);
  Relative := RelativeTo(AProject, APath);
  Folder := ExcludeTrailingPathDelimiter(ExtractFilePath(APath));
  ProgramText := '';
  Lpi := TTyLpiText.Create(LpiText);
  try
    Result := Lpi.AddUnit(Relative, AUnitName, Component, Base) and
      (SameText(Folder, ExcludeTrailingPathDelimiter(AProject.Root)) or
      Lpi.AddUnitFolder(ExcludeTrailingPathDelimiter(
      ExtractFilePath(Relative))));
    if not Result then
    begin
      AReason := Format(ProjectNotChanged, [AProject.Path, Lpi.Problem]);
      Exit;
    end;
    LpiText := Lpi.Text;
    Created := (Component <> '') and (Base <> FrameBase) and
      Lpi.Flag('MainUnitHasCreateFormStatements', True);
    if (Created or Lpi.Flag('MainUnitHasUsesSectionForAllUnits', True)) and
      (AProject.MainUnitPath <> '') and IsUnit(UnitText) and
      FTexts.Read(AProject.MainUnitPath, ProgramText) then
    begin
      Source := TTyFormUnit.Create(UTF8Decode(ProgramText));
      try
        Source.AddProgramUnit(AUnitName);
        if Created then
          Source.AddCreateForm('T' + Component, Component);
        if UTF8Encode(Source.Text) = ProgramText then
          ProgramText := ''
        else
          ProgramText := UTF8Encode(Source.Text);
      finally
        Source.Free;
      end;
    end;
  finally
    Lpi.Free;
  end;
  Result := FTexts.Write(AProject.Path, LpiText, AReason) and
    ((ProgramText = '') or
    FTexts.Write(AProject.MainUnitPath, ProgramText, AReason));
  if Result then
    AProject.AddUnit(APath, AUnitName, True, Component, Base);
end;

function TTyProjectUnits.RemoveUnit(AProject: TTyProject;
  const APath: string; out AReason: string): Boolean;
var
  Component, LpiText, ProgramText, UnitText: string;
  Index: Integer;
  Lpi: TTyLpiText;
  Source: TTyFormUnit;
begin
  AReason := '';
  Index := AProject.IndexOfUnitPath(APath);
  Result := Index >= 0;
  if not Result then
    Exit;
  if not FTexts.Read(AProject.Path, LpiText) then
  begin
    AReason := Format(ProjectNotRead, [AProject.Path]);
    Exit(False);
  end;
  Component := AProject.Units[Index].ComponentName;
  UnitText := AProject.Units[Index].UnitName;
  if UnitText = '' then
    UnitText := ChangeFileExt(ExtractFileName(APath), '');
  Lpi := TTyLpiText.Create(LpiText);
  try
    Result := Lpi.RemoveUnit(RelativeTo(AProject, APath));
    if not Result then
      AReason := Format(ProjectUnitNotRemoved, [AProject.Path,
        Lpi.Problem]);
    LpiText := Lpi.Text;
  finally
    Lpi.Free;
  end;
  if not Result then
    Exit;
  ProgramText := '';
  if (AProject.MainUnitPath <> '') and
    FTexts.Read(AProject.MainUnitPath, ProgramText) then
  begin
    Source := TTyFormUnit.Create(UTF8Decode(ProgramText));
    try
      if Component <> '' then
        Source.RemoveCreateForm(Component);
      Source.RemoveProgramUnit(UnitText);
      if UTF8Encode(Source.Text) = ProgramText then
        ProgramText := ''
      else
        ProgramText := UTF8Encode(Source.Text);
    finally
      Source.Free;
    end;
  end;
  Result := FTexts.Write(AProject.Path, LpiText, AReason) and
    ((ProgramText = '') or
    FTexts.Write(AProject.MainUnitPath, ProgramText, AReason));
  if Result then
    AProject.RemoveUnit(Index);
end;

function TTyProjectUnits.AddPackage(AProject: TTyProject;
  const AName: string; out AReason: string): Boolean;
var
  Index: Integer;
  Known, LpiText, Name_: string;
  Lpi: TTyLpiText;
begin
  AReason := '';
  Result := True;
  Name_ := AName;
  for Known in LclPackages do
    if SameText(Known, AName) then
    begin
      if AProject.PackageCount > 0 then
        Exit;
      Name_ := LclPackages[0];
    end;
  for Index := 0 to AProject.PackageCount - 1 do
    if SameText(AProject.Packages[Index], Name_) then
      Exit;
  if not FTexts.Read(AProject.Path, LpiText) then
  begin
    AReason := Format(ProjectNotRead, [AProject.Path]);
    Exit(False);
  end;
  Lpi := TTyLpiText.Create(LpiText);
  try
    Result := Lpi.AddPackage(Name_);
    if not Result then
      AReason := Format(ProjectPackageNotAdded, [Name_, AProject.Path,
        Lpi.Problem])
    else if Lpi.Text <> LpiText then
      Result := FTexts.Write(AProject.Path, Lpi.Text, AReason);
  finally
    Lpi.Free;
  end;
  if Result then
    AProject.AddPackage(Name_);
end;

function TTyProjectUnits.RenameForm(AProject: TTyProject; const AUnitPath,
  AOld, ANew: string; out AReason: string): Boolean;
var
  Index: Integer;
  Lpi: TTyLpiText;
  LpiText, ProgramText: string;
  Source: TTyFormUnit;
begin
  AReason := '';
  Index := AProject.IndexOfUnitPath(AUnitPath);
  if Index < 0 then
    Exit(True);
  if not FTexts.Read(AProject.Path, LpiText) then
  begin
    AReason := Format(ProjectNotRead, [AProject.Path]);
    Exit(False);
  end;
  Result := True;
  Lpi := TTyLpiText.Create(LpiText);
  try
    if Lpi.RenameComponent(RelativeTo(AProject, AUnitPath), ANew) then
      Result := FTexts.Write(AProject.Path, Lpi.Text, AReason);
  finally
    Lpi.Free;
  end;
  if not Result then
  begin
    AReason := Format(ProjectFormNotRenamed, [AProject.Path, AReason]);
    Exit;
  end;
  AProject.SetComponentName(Index, ANew);
  if (AProject.MainUnitPath = '') or
    not FTexts.Read(AProject.MainUnitPath, ProgramText) then
    Exit;
  Source := TTyFormUnit.Create(UTF8Decode(ProgramText));
  try
    if Source.RenameCreatedForm(AOld, ANew) then
      Result := FTexts.Write(AProject.MainUnitPath, UTF8Encode(Source.Text),
        AReason);
  finally
    Source.Free;
  end;
  if not Result then
    AReason := Format(ProjectFormNotRenamed, [AProject.MainUnitPath,
      AReason]);
end;

function TTyProjectUnits.Forms(AProject: TTyProject): TTyProjectForms;
var
  Form: TTyProjectForm;
  Index: Integer;
  LfmPath, LfmText, Name, UnitText: string;
begin
  Result := nil;
  if not Assigned(AProject) then
    Exit;
  for Index := 0 to AProject.UnitCount - 1 do
  begin
    LfmPath := ChangeFileExt(AProject.Units[Index].Path, '.lfm');
    if not FileExists(LfmPath) then
      Continue;
    Form.UnitPath := AProject.Units[Index].Path;
    Form.UnitText := AProject.Units[Index].UnitName;
    if Form.UnitText = '' then
      Form.UnitText := ChangeFileExt(ExtractFileName(Form.UnitPath), '');
    Form.BaseClass := AProject.Units[Index].BaseClass;
    Form.ClassText := '';
    if AProject.Units[Index].ComponentName <> '' then
      Form.ClassText := 'T' + AProject.Units[Index].ComponentName;
    if (Form.ClassText = '') or (Form.BaseClass = '') then
    begin
      if not FTexts.Read(LfmPath, LfmText) or
        not LfmRoot(LfmText, Name, Form.ClassText) or
        not FTexts.Read(Form.UnitPath, UnitText) then
        Continue;
      if Form.BaseClass = '' then
        Form.BaseClass := BaseOf(AProject, UnitText, Form.ClassText);
    end;
    Result := Concat(Result, [Form]);
  end;
end;

function TTyProjectUnits.FreeName(AProject: TTyProject; const AFolder,
  AStem: string): string;
var
  Number: Integer;

  function Taken(const AName: string): Boolean;
  var
    Index: Integer;
    Path: string;
  begin
    Path := IncludeTrailingPathDelimiter(AFolder) + LowerCase(AName);
    if FileExists(Path + '.pas') or FileExists(Path + '.pp') then
      Exit(True);
    if Assigned(AProject) then
      for Index := 0 to AProject.UnitCount - 1 do
        if SameText(AProject.Units[Index].ComponentName, AName) or
          SameText(ChangeFileExt(ExtractFileName(
          AProject.Units[Index].Path), ''), AName) then
          Exit(True);
    Result := False;
  end;

begin
  Number := 0;
  repeat
    Inc(Number);
    Result := AStem + IntToStr(Number);
  until not Taken(Result);
end;

end.
