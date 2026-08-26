unit tyfpcode.ui.projectview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyControls.Memo, tyfpcode.core.project;

const
  ProjectHeadingFormat = 'Project - %s';
  ProjectHeadingNoProject = 'Project - no project is open.';
  ProjectSectionUnits = 'Files';
  ProjectSectionPackages = 'Required packages';
  ProjectSectionBuildModes = 'Build modes';
  ProjectRowIndent = '  ';
  ProjectMissingSuffix = ' - missing';
  ProjectDefaultSuffix = ' - default';

type
  ITyProjectSurface = interface
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

  TTyProjectView = class
  private
    FRowCount: Integer;
    FRows: array of string;
    FSurface: ITyProjectSurface;
    function GetRow(AIndex: Integer): string;
    procedure AttachSurface(const ASurface: ITyProjectSurface);
    procedure Emit(const AText: string);
  public
    constructor Create(AMemo: TTyMemo); overload;
    constructor Create(const ASurface: ITyProjectSurface); overload;
    destructor Destroy; override;
    procedure Render(AProject: TTyProject);
    property RowCount: Integer read FRowCount;
    property Rows[AIndex: Integer]: string read GetRow; default;
  end;

implementation

type
  TTyMemoProjectSurface = class(TInterfacedObject, ITyProjectSurface)
  private
    FMemo: TTyMemo;
  public
    constructor Create(AMemo: TTyMemo);
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
  end;

constructor TTyMemoProjectSurface.Create(AMemo: TTyMemo);
begin
  inherited Create;
  FMemo := AMemo;
end;

procedure TTyMemoProjectSurface.AppendRow(const AText: string);
begin
  FMemo.Lines.Add(AText);
end;

procedure TTyMemoProjectSurface.BeginUpdate;
begin
  FMemo.Lines.BeginUpdate;
end;

procedure TTyMemoProjectSurface.Clear;
begin
  FMemo.Lines.Clear;
end;

procedure TTyMemoProjectSurface.EndUpdate;
begin
  FMemo.Lines.EndUpdate;
end;

constructor TTyProjectView.Create(AMemo: TTyMemo);
var
  Surface: ITyProjectSurface;
begin
  inherited Create;
  Surface := TTyMemoProjectSurface.Create(AMemo);
  AttachSurface(Surface);
end;

constructor TTyProjectView.Create(const ASurface: ITyProjectSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyProjectView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyProjectView.AttachSurface(const ASurface: ITyProjectSurface);
begin
  FSurface := ASurface;
end;

function TTyProjectView.GetRow(AIndex: Integer): string;
begin
  Result := FRows[AIndex];
end;

procedure TTyProjectView.Emit(const AText: string);
begin
  if FRowCount = Length(FRows) then
    SetLength(FRows, FRowCount + 8);
  FRows[FRowCount] := AText;
  Inc(FRowCount);
  FSurface.AppendRow(AText);
end;

procedure TTyProjectView.Render(AProject: TTyProject);
var
  Index: Integer;
  Suffix: string;
begin
  FRowCount := 0;
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    if not Assigned(AProject) then
    begin
      Emit(ProjectHeadingNoProject);
      Exit;
    end;

    Emit(Format(ProjectHeadingFormat, [AProject.Title]));

    if AProject.UnitCount > 0 then
    begin
      Emit(ProjectSectionUnits);
      for Index := 0 to AProject.UnitCount - 1 do
      begin
        Suffix := '';
        if not AProject.Units[Index].FileExists then
          Suffix := ProjectMissingSuffix;
        Emit(ProjectRowIndent + ExtractFileName(AProject.Units[Index].Path) +
          Suffix);
      end;
    end;

    if AProject.BuildModeCount > 0 then
    begin
      Emit(ProjectSectionBuildModes);
      for Index := 0 to AProject.BuildModeCount - 1 do
      begin
        Suffix := '';
        if AProject.BuildModes[Index].IsDefault then
          Suffix := ProjectDefaultSuffix;
        Emit(ProjectRowIndent + AProject.BuildModes[Index].Name + Suffix);
      end;
    end;

    if AProject.PackageCount > 0 then
    begin
      Emit(ProjectSectionPackages);
      for Index := 0 to AProject.PackageCount - 1 do
        Emit(ProjectRowIndent + AProject.Packages[Index]);
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

end.
