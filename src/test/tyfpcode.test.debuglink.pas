unit tyfpcode.test.debuglink;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.launchprofile;

type
  TTyTestDebugIntent = record
    TestName: string;
    ArtifactId: string;
    DebugScope: string;
  end;

  TTyTestDebugLink = class
  private
    FLinkedTest: string;
    FLinkedSession: string;
    FStopped: Boolean;
  public
    procedure LinkTest(const ATest, ASession: string);
    procedure NoteDebugStopped(const ASession: string);
    procedure Unlink;
    function TryBuildIntent(const ATest, AArtifact,
      ASuite: string; out AIntent: TTyTestDebugIntent;
      out AReason: string): Boolean;
    function TryBuildProfile(const ATest, AArtifact, ASuite,
      AExecutable: string; out AProfile: TTyLaunchProfile;
      out AReason: string): Boolean;
    function TryResolveScope(const ASelection, ASuite: string;
      out AActual, AReason: string): Boolean;
    function IsLinked: Boolean;
    function LinkedTest: string;
    function LinkedSession: string;
  end;

implementation

procedure TTyTestDebugLink.LinkTest(const ATest, ASession: string);
begin
  FLinkedTest := ATest;
  FLinkedSession := ASession;
  FStopped := False;
end;

procedure TTyTestDebugLink.NoteDebugStopped(const ASession: string);
begin
  if ASession <> FLinkedSession then
    Exit;
  FStopped := True;
end;

procedure TTyTestDebugLink.Unlink;
begin
  FLinkedTest := '';
  FLinkedSession := '';
  FStopped := False;
end;

function TTyTestDebugLink.TryBuildIntent(const ATest, AArtifact,
  ASuite: string; out AIntent: TTyTestDebugIntent;
  out AReason: string): Boolean;
var
  Actual, ScopeReason: string;
begin
  if ATest = '' then
  begin
    AIntent := Default(TTyTestDebugIntent);
    AReason := 'the test selection names no test and was refused.';
    Exit(False);
  end;
  if AArtifact = '' then
  begin
    AIntent := Default(TTyTestDebugIntent);
    AReason := 'the test selection names no artifact and was refused.';
    Exit(False);
  end;
  if not TryResolveScope(ATest, ASuite, Actual, ScopeReason) then
  begin
    AIntent := Default(TTyTestDebugIntent);
    AReason := ScopeReason;
    Exit(False);
  end;
  AIntent.TestName := ATest;
  AIntent.ArtifactId := AArtifact;
  AIntent.DebugScope := Actual;
  AReason := ScopeReason;
  Result := True;
end;

function TTyTestDebugLink.TryBuildProfile(const ATest, AArtifact,
  ASuite, AExecutable: string; out AProfile: TTyLaunchProfile;
  out AReason: string): Boolean;
var
  Intent: TTyTestDebugIntent;
begin
  if not TryBuildIntent(ATest, AArtifact, ASuite, Intent, AReason) then
  begin
    AProfile := Default(TTyLaunchProfile);
    Exit(False);
  end;
  if AExecutable = '' then
  begin
    AProfile := Default(TTyLaunchProfile);
    AReason := 'the test selection names no executable and was refused.';
    Exit(False);
  end;
  AProfile := Default(TTyLaunchProfile);
  AProfile.Name := 'debug ' + ATest;
  AProfile.Executable := AExecutable;
  AProfile.ArtifactId := AArtifact;
  SetLength(AProfile.Arguments, 1);
  AProfile.Arguments[0] := ATest;
  AReason := '';
  Result := True;
end;

function TTyTestDebugLink.TryResolveScope(const ASelection,
  ASuite: string; out AActual, AReason: string): Boolean;
begin
  AActual := ASuite;
  AReason := 'only the suite scope is selectable, running suite ' + ASuite +
    ' for ' + ASelection;
  Result := True;
end;

function TTyTestDebugLink.IsLinked: Boolean;
begin
  Result := (FLinkedTest <> '') and (FLinkedSession <> '');
end;

function TTyTestDebugLink.LinkedTest: string;
begin
  Result := FLinkedTest;
end;

function TTyTestDebugLink.LinkedSession: string;
begin
  Result := FLinkedSession;
end;

end.
