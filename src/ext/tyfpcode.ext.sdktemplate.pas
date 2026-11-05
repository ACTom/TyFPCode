unit tyfpcode.ext.sdktemplate;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtSdkTemplate = class
  private
    FContents: array of string;
    FExtensionId: string;
    FPaths: array of string;
    FPublisher: string;
    FStaged: Boolean;
    FVersion: string;
    function BuildManifestText: string;
    function BuildReadmeText: string;
    function BuildUnitText: string;
    procedure WritePlanFile(const ARoot, ARelPath, AContent: string);
  public
    procedure SetIdentity(const AId, APublisher, AVersion: string);
    procedure Stage;
    function PlanCount: Integer;
    function PlanPath(AIndex: Integer): string;
    function PlanContent(AIndex: Integer): string;
    function CommitTo(const ARoot: string; out AReason: string): Boolean;
    function TryCommitWithFailure(const ARoot: string; AFailAt: Integer;
      out AReason: string): Boolean;
    function CommittedCount(const ARoot: string): Integer;
  end;

implementation

procedure TTyExtSdkTemplate.SetIdentity(const AId, APublisher,
  AVersion: string);
begin
  FExtensionId := AId;
  FPublisher := APublisher;
  FVersion := AVersion;
end;

function TTyExtSdkTemplate.BuildUnitText: string;
begin
  Result := 'unit ' + FExtensionId + ';' + LineEnding +
    'interface' + LineEnding +
    'uses Classes, SysUtils;' + LineEnding +
    '{ Extension ' + FExtensionId + ' ' + FVersion +
    ' by ' + FPublisher + ' }' + LineEnding +
    'implementation' + LineEnding +
    'end.' + LineEnding;
end;

function TTyExtSdkTemplate.BuildManifestText: string;
begin
  Result := '{' + LineEnding +
    '  "id": "' + FExtensionId + '",' + LineEnding +
    '  "publisher": "' + FPublisher + '",' + LineEnding +
    '  "version": "' + FVersion + '"' + LineEnding +
    '}' + LineEnding;
end;

function TTyExtSdkTemplate.BuildReadmeText: string;
begin
  Result := '# ' + FExtensionId + LineEnding + LineEnding +
    'Publisher ' + FPublisher + ' version ' + FVersion +
    LineEnding;
end;

procedure TTyExtSdkTemplate.Stage;
begin
  SetLength(FPaths, 3);
  SetLength(FContents, 3);
  FPaths[0] := FExtensionId + '.pas';
  FContents[0] := BuildUnitText;
  FPaths[1] := FExtensionId + '.json';
  FContents[1] := BuildManifestText;
  FPaths[2] := 'README.md';
  FContents[2] := BuildReadmeText;
  FStaged := True;
end;

function TTyExtSdkTemplate.PlanCount: Integer;
begin
  if not FStaged then
    Exit(0);
  Result := Length(FPaths);
end;

function TTyExtSdkTemplate.PlanPath(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= Length(FPaths)) then
    Exit('');
  Result := FPaths[AIndex];
end;

function TTyExtSdkTemplate.PlanContent(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= Length(FContents)) then
    Exit('');
  Result := FContents[AIndex];
end;

procedure TTyExtSdkTemplate.WritePlanFile(const ARoot, ARelPath,
  AContent: string);
var
  Full: string;
  Stream: TFileStream;
begin
  Full := IncludeTrailingPathDelimiter(ARoot) + ARelPath;
  if not ForceDirectories(ExtractFileDir(Full)) then
    raise EInOutError.Create('Could not create "' +
      ExtractFileDir(Full) + '".');
  Stream := TFileStream.Create(Full, fmCreate);
  try
    if Length(AContent) > 0 then
      Stream.WriteBuffer(AContent[1], Length(AContent));
  finally
    Stream.Free;
  end;
end;

function TTyExtSdkTemplate.CommitTo(const ARoot: string;
  out AReason: string): Boolean;
var
  Index: Integer;
  Written: array of string;
  Full: string;
begin
  AReason := '';
  if not FStaged then
  begin
    AReason := 'the scaffold plan is empty and was refused.';
    Exit(False);
  end;
  SetLength(Written, 0);
  try
    for Index := 0 to High(FPaths) do
    begin
      WritePlanFile(ARoot, FPaths[Index], FContents[Index]);
      SetLength(Written, Length(Written) + 1);
      Written[High(Written)] :=
        IncludeTrailingPathDelimiter(ARoot) + FPaths[Index];
    end;
    Result := True;
  except
    on E: Exception do
    begin
      for Index := 0 to High(Written) do
        SysUtils.DeleteFile(Written[Index]);
      AReason := 'commit failed and was rolled back: ' + E.Message;
      Result := False;
    end;
  end;
end;

function TTyExtSdkTemplate.TryCommitWithFailure(const ARoot: string;
  AFailAt: Integer; out AReason: string): Boolean;
var
  Index: Integer;
  Written: array of string;
begin
  AReason := '';
  if not FStaged then
  begin
    AReason := 'the scaffold plan is empty and was refused.';
    Exit(False);
  end;
  SetLength(Written, 0);
  try
    for Index := 0 to High(FPaths) do
    begin
      if Index = AFailAt then
        raise EInOutError.Create('injected scaffold failure at "' +
          FPaths[Index] + '".');
      WritePlanFile(ARoot, FPaths[Index], FContents[Index]);
      SetLength(Written, Length(Written) + 1);
      Written[High(Written)] :=
        IncludeTrailingPathDelimiter(ARoot) + FPaths[Index];
    end;
    Result := True;
  except
    on E: Exception do
    begin
      for Index := 0 to High(Written) do
        SysUtils.DeleteFile(Written[Index]);
      AReason := 'commit failed and was rolled back: ' + E.Message;
      Result := False;
    end;
  end;
end;

function TTyExtSdkTemplate.CommittedCount(const ARoot: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FPaths) do
    if FileExists(IncludeTrailingPathDelimiter(ARoot) +
      FPaths[Index]) then
      Inc(Result);
end;

end.
