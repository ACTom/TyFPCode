unit tyfpcode.core.workspace;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  WorkspaceIdPrefix = 'ws-';
  WorkspaceStateFolderName = 'workspaces';

type
  TTyWorkspace = class
  private
    FDisplayName: string;
    FId: string;
    FRoot: string;
    FStateDirectory: string;
    function GetIsOpen: Boolean;
  public
    function OpenFolder(const APath: string): Boolean;
    function OpenForFile(const APath: string): Boolean;
    procedure Close;
    property DisplayName: string read FDisplayName;
    property Id: string read FId;
    property IsOpen: Boolean read GetIsOpen;
    property Root: string read FRoot;
    property StateDirectory: string read FStateDirectory;
  end;

function WorkspaceIdForRoot(const ARoot: string): string;

implementation

uses
  tyfpcode.core.session, tyfpcode.core.settings;

const
  Fnv1aOffsetBasis = QWord($CBF29CE484222325);
  Fnv1aPrime = QWord($00000100000001B3);

{$PUSH}{$Q-}{$R-}
function Fnv1a64(const AText: string): QWord;
var
  I: Integer;
begin
  Result := Fnv1aOffsetBasis;
  for I := 1 to Length(AText) do
  begin
    Result := Result xor QWord(Byte(AText[I]));
    Result := Result * Fnv1aPrime;
  end;
end;
{$POP}

function WorkspaceIdForRoot(const ARoot: string): string;
var
  Normalized: string;
begin
  Normalized := LowerCase(ExcludeTrailingPathDelimiter(
    ExpandFileName(ARoot)));
  if Normalized = '' then
    Exit('');
  Result := WorkspaceIdPrefix +
    LowerCase(IntToHex(Int64(Fnv1a64(Normalized)), 16));
end;

function StateDirectoryForId(const AId: string): string;
begin
  Result := IncludeTrailingPathDelimiter(
    IncludeTrailingPathDelimiter(TyFPCodeUserDataDirectory) +
    WorkspaceStateFolderName + PathDelim + AId);
end;

function SavedSessionAgeListing(const AFolder, AFilePath: string): LongInt;
var
  Index: Integer;
  StateDirectory: string;
  Saved: TTySession;
begin
  Result := -1;
  StateDirectory := StateDirectoryForId(WorkspaceIdForRoot(AFolder));
  if not DirectoryExists(StateDirectory) then
    Exit;
  Saved := TTySession.Create(StateDirectory);
  try
    if not Saved.Load then
      Exit;
    for Index := 0 to Saved.Count - 1 do
      if SameFileName(ExpandFileName(Saved[Index]), AFilePath) then
        Exit(FileAge(Saved.StatePath));
  finally
    Saved.Free;
  end;
end;

function TTyWorkspace.GetIsOpen: Boolean;
begin
  Result := FRoot <> '';
end;

function TTyWorkspace.OpenFolder(const APath: string): Boolean;
var
  Expanded: string;
begin
  Result := False;
  if APath = '' then
    Exit;
  Expanded := ExcludeTrailingPathDelimiter(ExpandFileName(APath));
  if not DirectoryExists(Expanded) then
    Exit;
  FRoot := IncludeTrailingPathDelimiter(Expanded);
  FId := WorkspaceIdForRoot(Expanded);
  FDisplayName := ExtractFileName(Expanded);
  FStateDirectory := StateDirectoryForId(FId);
  Result := True;
end;

function TTyWorkspace.OpenForFile(const APath: string): Boolean;
var
  Age, Newest: LongInt;
  FilePath, Folder, Owner, Parent: string;
begin
  Result := False;
  if APath = '' then
    Exit;
  FilePath := ExpandFileName(APath);
  if not FileExists(FilePath) then
    Exit;
  Owner := ExtractFileDir(FilePath);
  Newest := -1;
  Folder := Owner;
  repeat
    Age := SavedSessionAgeListing(Folder, FilePath);
    if Age > Newest then
    begin
      Newest := Age;
      Owner := Folder;
    end;
    Parent := ExtractFileDir(Folder);
    if (Parent = '') or SameText(Parent, Folder) then
      Break;
    Folder := Parent;
  until False;
  Result := OpenFolder(Owner);
end;

procedure TTyWorkspace.Close;
begin
  FRoot := '';
  FId := '';
  FDisplayName := '';
  FStateDirectory := '';
end;

end.
