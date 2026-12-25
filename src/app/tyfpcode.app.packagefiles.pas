unit tyfpcode.app.packagefiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.app.projectunits, tyfpcode.lazarus.lpioptions;

type
  TTyPackageFiles = class
  private
    FTexts: ITyProjectTexts;
  public
    constructor Create(const ATexts: ITyProjectTexts);
    function Describe(const APackage, APath: string): TTyLpkFile;
    function Options(const APackage: string): TTyLpiOptions;
    function Save(const APackage: string; AOptions: TTyLpiOptions;
      out AReason: string): Boolean;
    function Add(const APackage, APath: string;
      out AReason: string): Boolean;
    function Remove(const APackage, APath: string;
      out AReason: string): Boolean;
  end;

procedure ListPackageFile(AOptions: TTyLpiOptions;
  const AFile: TTyLpkFile);

resourcestring
  PackageNotRead = 'The package %s cannot be read.';
  PackageDoesNotList = 'The package %s does not list %s.';

implementation

uses
  tyfpcode.lang.symbolscan, tyfpcode.lazarus.lpibook,
  tyfpcode.lazarus.lpkbook;

const
  BytesLookedAt = 4096;

function DeclaredIn(const APackage, APath: string): string;
begin
  Result := APath;
  if SameText(ExtractFileDrive(APackage), ExtractFileDrive(APath)) then
    Result := ExtractRelativePath(ExtractFilePath(APackage), APath);
end;

function Registers(const AUnit: TTyScannedUnit): Boolean;
var
  Symbol: TTyScannedSymbol;
begin
  for Symbol in AUnit.Symbols do
    if (Symbol.Kind = sykRoutine) and SameText(Symbol.Name, 'Register') and
      Symbol.InInterface then
      Exit(True);
  Result := False;
end;

function IsTextFile(const APath: string): Boolean;
var
  Bytes: RawByteString;
  Stream: TFileStream;
begin
  Result := False;
  Bytes := '';
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Bytes, BytesLookedAt);
      SetLength(Bytes, Stream.Read(Bytes[1], BytesLookedAt));
    finally
      Stream.Free;
    end;
    Result := Pos(#0, Bytes) = 0;
  except
    on E: EStreamError do
      Exit;
  end;
end;

procedure SearchIn(AOptions: TTyLpiOptions; const AOption,
  AFolder: string);
var
  Known, Listed: string;
begin
  Known := AOptions.Value(AOption);
  for Listed in Known.Split([';']) do
    if SameText(ExcludeTrailingPathDelimiter(SetDirSeparators(Listed)),
      AFolder) then
      Exit;
  if Known <> '' then
    Known := Known + ';';
  AOptions.Put(AOption, Known + AFolder);
end;

procedure ListPackageFile(AOptions: TTyLpiOptions;
  const AFile: TTyLpkFile);
var
  Folder: string;
begin
  AOptions.AddFile(AFile);
  Folder := ExcludeTrailingPathDelimiter(ExtractFilePath(
    SetDirSeparators(AFile.Path)));
  if Folder = '' then
    Exit;
  if AFile.Kind = FileKindUnit then
    SearchIn(AOptions, OptUnitFolders, Folder)
  else if AFile.Kind = FileKindInclude then
    SearchIn(AOptions, OptIncludeFolders, Folder);
end;

constructor TTyPackageFiles.Create(const ATexts: ITyProjectTexts);
begin
  inherited Create;
  FTexts := ATexts;
end;

function TTyPackageFiles.Describe(const APackage,
  APath: string): TTyLpkFile;
var
  Source: TTyScannedUnit;
  Text: string;
begin
  Result := Default(TTyLpkFile);
  Result.Path := DeclaredIn(APackage, APath);
  case LowerCase(ExtractFileExt(APath)) of
    '.pas', '.pp', '.p':
      begin
        Result.Kind := FileKindInclude;
        if not FTexts.Read(APath, Text) then
          Text := '';
        Source := ScanSymbols(UTF8Decode(Text), True);
        if not Source.IsUnit then
          Exit;
        Result.Kind := FileKindUnit;
        Result.IsUsed := True;
        Result.UnitName := Source.UnitName;
        Result.Registers := Registers(Source);
      end;
    '.inc': Result.Kind := FileKindInclude;
    '.lfm': Result.Kind := FileKindForm;
    '.lrs': Result.Kind := FileKindResource;
  else
    if IsTextFile(APath) then
      Result.Kind := FileKindText
    else
      Result.Kind := FileKindBinary;
  end;
end;

function TTyPackageFiles.Options(const APackage: string): TTyLpiOptions;
var
  Text: string;
begin
  Result := nil;
  if FTexts.Read(APackage, Text) then
    Result := TTyLpiOptions.Create(Text, ExtractFilePath(APackage));
end;

function TTyPackageFiles.Save(const APackage: string;
  AOptions: TTyLpiOptions; out AReason: string): Boolean;
var
  After, Before: string;
begin
  AReason := '';
  Result := FTexts.Read(APackage, Before);
  if not Result then
  begin
    AReason := Format(PackageNotRead, [APackage]);
    Exit;
  end;
  After := AOptions.AppliedTo(Before);
  if After <> Before then
    Result := FTexts.Write(APackage, After, AReason);
end;

function TTyPackageFiles.Add(const APackage, APath: string;
  out AReason: string): Boolean;
var
  Changed: TTyLpiOptions;
begin
  Changed := Options(APackage);
  Result := Assigned(Changed);
  if not Result then
  begin
    AReason := Format(PackageNotRead, [APackage]);
    Exit;
  end;
  try
    ListPackageFile(Changed, Describe(APackage, APath));
    Result := Save(APackage, Changed, AReason);
  finally
    Changed.Free;
  end;
end;

function TTyPackageFiles.Remove(const APackage, APath: string;
  out AReason: string): Boolean;
var
  Changed: TTyLpiOptions;
begin
  Changed := Options(APackage);
  Result := Assigned(Changed);
  if not Result then
  begin
    AReason := Format(PackageNotRead, [APackage]);
    Exit;
  end;
  try
    Changed.DropFile(DeclaredIn(APackage, APath));
    Result := Changed.Modified;
    if Result then
      Result := Save(APackage, Changed, AReason)
    else
      AReason := Format(PackageDoesNotList, [ExtractFileName(APackage),
        ExtractFileName(APath)]);
  finally
    Changed.Free;
  end;
end;

end.
