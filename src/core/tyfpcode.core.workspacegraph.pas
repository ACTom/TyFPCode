unit tyfpcode.core.workspacegraph;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.core.project, tyfpcode.core.projectgroup, tyfpcode.core.package;

type
  TTyUnresolvedPackage = record
    Name: string;
    RequestedBy: string;
  end;

  TTyUnresolvedPackages = array of TTyUnresolvedPackage;

  TTyWorkspaceGraph = class
  private
    FGroups: array of TTyProjectGroup;
    FPackages: array of TTyPackage;
    FProjects: array of TTyProject;
    function GetGroup(AIndex: Integer): TTyProjectGroup;
    function GetGroupCount: Integer;
    function GetPackage(AIndex: Integer): TTyPackage;
    function GetPackageCount: Integer;
    function GetProject(AIndex: Integer): TTyProject;
    function GetProjectCount: Integer;
    function GetUnresolvedPackage(AIndex: Integer): TTyUnresolvedPackage;
    function GetUnresolvedPackageCount: Integer;
    function ProvidesPackage(const AName: string): Boolean;
    procedure CollectUnresolved(
      var ACollected: TTyUnresolvedPackages);
  public
    destructor Destroy; override;
    procedure AddGroup(AGroup: TTyProjectGroup);
    procedure AddPackage(APackage: TTyPackage);
    procedure AddProject(AProject: TTyProject);
    function ExtractProject(AProject: TTyProject): Boolean;
    function ExtractPackage(APackage: TTyPackage): Boolean;
    procedure PutGroup(AIndex: Integer; AGroup: TTyProjectGroup);
    procedure PutPackage(ABefore, ANow: TTyPackage);
    function FindPackage(const AName: string): TTyPackage;
    property GroupCount: Integer read GetGroupCount;
    property Groups[AIndex: Integer]: TTyProjectGroup read GetGroup;
    property PackageCount: Integer read GetPackageCount;
    property Packages[AIndex: Integer]: TTyPackage read GetPackage;
    property ProjectCount: Integer read GetProjectCount;
    property Projects[AIndex: Integer]: TTyProject read GetProject;
    property UnresolvedPackageCount: Integer read GetUnresolvedPackageCount;
    property UnresolvedPackages[AIndex: Integer]: TTyUnresolvedPackage
      read GetUnresolvedPackage;
  end;

implementation

destructor TTyWorkspaceGraph.Destroy;
var
  Index: Integer;
begin
  for Index := 0 to High(FGroups) do
    FGroups[Index].Free;
  for Index := 0 to High(FPackages) do
    FPackages[Index].Free;
  for Index := 0 to High(FProjects) do
    FProjects[Index].Free;
  inherited Destroy;
end;

procedure TTyWorkspaceGraph.AddGroup(AGroup: TTyProjectGroup);
begin
  SetLength(FGroups, Length(FGroups) + 1);
  FGroups[High(FGroups)] := AGroup;
end;

procedure TTyWorkspaceGraph.AddPackage(APackage: TTyPackage);
begin
  SetLength(FPackages, Length(FPackages) + 1);
  FPackages[High(FPackages)] := APackage;
end;

procedure TTyWorkspaceGraph.AddProject(AProject: TTyProject);
begin
  SetLength(FProjects, Length(FProjects) + 1);
  FProjects[High(FProjects)] := AProject;
end;

function TTyWorkspaceGraph.ExtractProject(AProject: TTyProject): Boolean;
var
  Index, Shift: Integer;
begin
  Result := False;
  for Index := 0 to High(FProjects) do
    if FProjects[Index] = AProject then
    begin
      for Shift := Index to High(FProjects) - 1 do
        FProjects[Shift] := FProjects[Shift + 1];
      SetLength(FProjects, Length(FProjects) - 1);
      Exit(True);
    end;
end;

function TTyWorkspaceGraph.ExtractPackage(APackage: TTyPackage): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(FPackages) do
    if FPackages[Index] = APackage then
    begin
      Delete(FPackages, Index, 1);
      Exit(True);
    end;
  Result := False;
end;

procedure TTyWorkspaceGraph.PutPackage(ABefore, ANow: TTyPackage);
var
  Index: Integer;
begin
  for Index := 0 to High(FPackages) do
    if FPackages[Index] = ABefore then
    begin
      ABefore.Free;
      FPackages[Index] := ANow;
      Exit;
    end;
end;

procedure TTyWorkspaceGraph.PutGroup(AIndex: Integer;
  AGroup: TTyProjectGroup);
begin
  FGroups[AIndex].Free;
  if Assigned(AGroup) then
    FGroups[AIndex] := AGroup
  else
    Delete(FGroups, AIndex, 1);
end;

function TTyWorkspaceGraph.GetGroup(AIndex: Integer): TTyProjectGroup;
begin
  Result := FGroups[AIndex];
end;

function TTyWorkspaceGraph.GetGroupCount: Integer;
begin
  Result := Length(FGroups);
end;

function TTyWorkspaceGraph.GetPackage(AIndex: Integer): TTyPackage;
begin
  Result := FPackages[AIndex];
end;

function TTyWorkspaceGraph.GetPackageCount: Integer;
begin
  Result := Length(FPackages);
end;

function TTyWorkspaceGraph.GetProject(AIndex: Integer): TTyProject;
begin
  Result := FProjects[AIndex];
end;

function TTyWorkspaceGraph.GetProjectCount: Integer;
begin
  Result := Length(FProjects);
end;

function TTyWorkspaceGraph.FindPackage(const AName: string): TTyPackage;
var
  Index: Integer;
begin
  for Index := 0 to High(FPackages) do
    if SameText(FPackages[Index].Name, AName) then
      Exit(FPackages[Index]);
  Result := nil;
end;

function TTyWorkspaceGraph.ProvidesPackage(const AName: string): Boolean;
begin
  Result := Assigned(FindPackage(AName));
end;

procedure TTyWorkspaceGraph.CollectUnresolved(
  var ACollected: TTyUnresolvedPackages);
var
  Candidate: Integer;
  Index: Integer;

  procedure Collect(const AName, ARequestedBy: string);
  var
    Seen: Integer;
  begin
    if AName = '' then
      Exit;
    if ProvidesPackage(AName) then
      Exit;
    for Seen := 0 to High(ACollected) do
      if SameText(ACollected[Seen].Name, AName) then
        Exit;
    SetLength(ACollected, Length(ACollected) + 1);
    ACollected[High(ACollected)].Name := AName;
    ACollected[High(ACollected)].RequestedBy := ARequestedBy;
  end;

begin
  SetLength(ACollected, 0);
  for Index := 0 to High(FProjects) do
    for Candidate := 0 to FProjects[Index].PackageCount - 1 do
      Collect(FProjects[Index].Packages[Candidate], FProjects[Index].Path);
  for Index := 0 to High(FPackages) do
    for Candidate := 0 to FPackages[Index].RequiredCount - 1 do
      Collect(FPackages[Index].Required[Candidate], FPackages[Index].Path);
end;

function TTyWorkspaceGraph.GetUnresolvedPackageCount: Integer;
var
  Collected: TTyUnresolvedPackages;
begin
  Collected := nil;
  CollectUnresolved(Collected);
  Result := Length(Collected);
end;

function TTyWorkspaceGraph.GetUnresolvedPackage(
  AIndex: Integer): TTyUnresolvedPackage;
var
  Collected: TTyUnresolvedPackages;
begin
  Collected := nil;
  CollectUnresolved(Collected);
  if (AIndex >= 0) and (AIndex < Length(Collected)) then
    Result := Collected[AIndex]
  else
    Result := Default(TTyUnresolvedPackage);
end;

end.
