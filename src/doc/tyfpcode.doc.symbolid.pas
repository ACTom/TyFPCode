unit tyfpcode.doc.symbolid;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes, SysUtils, tyfpcode.core.buildcontext, tyfpcode.lang.context,
  tyfpcode.lang.protocol;

type
  TTySymbolKind = (skUnknown, skUnit, skType, skProcedure, skFunction,
    skMethod, skProperty, skVariable, skConstant, skField, skParameter);

  TTySymbolId = record
    QualifiedPascalName: string;
    SymbolKind: TTySymbolKind;
    SymbolKindName: string;
    Signature: string;
    OverloadIndex: Integer;
    OverloadCount: Integer;
    PackageId: string;
    PackageVersion: string;
    UnitName: string;
    UnitPath: string;
    DeclarationPath: string;
    DeclarationLine: Integer;
    DeclarationColumn: Integer;
    CompilerVersion: string;
    LazarusVersion: string;
    LanguageMode: string;
    TargetCpu: string;
    TargetOs: string;
    WidgetSet: string;
    SubTarget: string;
    Locale: string;
    IsPartial: Boolean;
    PartialReason: string;
    function Identity: string;
    function SameSymbol(const AOther: TTySymbolId): Boolean;
  end;

  TTySymbolIds = array of TTySymbolId;

  TTySymbolResolver = class
  private
    FAnalysisContext: TTyAnalysisContext;
    FBuildContext: TTyBuildContext;
    FLazarusVersion: string;
    FLocale: string;
    FPackageIds: array of string;
    FPackageRoots: array of string;
    FPackageVersions: array of string;
    FRememberedColumns: array of Integer;
    FRememberedKeys: array of string;
    FRememberedLines: array of Integer;
    FRememberedNames: array of string;
    FRememberedPaths: array of string;
    function ContextKey(const ACaretText, APackageId,
      APackageVersion: string): string;
    function GetRecallCount: Integer;
    function IndexOfRecall(const AKey: string): Integer;
    function OutlineMatch(const AOutline: TTyLangItems; const APath: string;
      ALine, AColumn: Integer; out AItem: TTyLangItem): Boolean;
    function PackageForFile(const APath: string; out AId,
      AVersion: string): Boolean;
    function ShortNameOf(const AQualifiedName: string): string;
    function SiblingPosition(const AOutline: TTyLangItems;
      const AShortName, AFilePath: string; ALine, AColumn: Integer;
      out AIndex, ACount: Integer): Boolean;
    procedure AppendPartial(var AReason: string; const APart: string);
    procedure BuildCandidate(const ACaretText: string;
      const ATarget: TTyLangItem; const AOutline: TTyLangItems;
      out ACandidate: TTySymbolId);
    function RecalledCandidate(const ACaretText: string;
      const ACandidates: TTySymbolIds;
      out ACandidate: TTySymbolId): Boolean;
  public
    constructor Create(const ABuildContext: TTyBuildContext;
      const AAnalysisContext: TTyAnalysisContext;
      const ALazarusVersion, ALocale: string);
    procedure AddPackage(const AId, AVersion, ARoot: string);
    function CandidatesFor(const ACaretText: string;
      const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
      out ACandidates: TTySymbolIds; out AError: string): Boolean;
    function Resolve(const ACaretText: string;
      const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
      out AId: TTySymbolId; out AError: string): Boolean;
    procedure RememberChoice(const ACaretText, APackageId,
      APackageVersion, AQualifiedName, ADeclarationPath: string;
      ADeclarationLine, ADeclarationColumn: Integer);
    function TryRecall(const ACaretText, APackageId,
      APackageVersion: string; out AQualifiedName,
      ADeclarationPath: string; out ADeclarationLine,
      ADeclarationColumn: Integer): Boolean;
    property RecallCount: Integer read GetRecallCount;
  end;

function SymbolKindFromOutlineDetail(const ADetail: string): TTySymbolKind;

implementation

function SymbolKindFromOutlineDetail(const ADetail: string): TTySymbolKind;
var
  Detail: string;
begin
  Detail := LowerCase(ADetail);
  if Pos('function', Detail) > 0 then
    Exit(skFunction);
  if Pos('procedure', Detail) > 0 then
    Exit(skProcedure);
  if Pos('method', Detail) > 0 then
    Exit(skMethod);
  if Pos('property', Detail) > 0 then
    Exit(skProperty);
  if Pos('param', Detail) > 0 then
    Exit(skParameter);
  if Pos('field', Detail) > 0 then
    Exit(skField);
  if Pos('const', Detail) > 0 then
    Exit(skConstant);
  if (Pos('variable', Detail) > 0) or (Pos('var', Detail) > 0) then
    Exit(skVariable);
  if Pos('type', Detail) > 0 then
    Exit(skType);
  if Pos('unit', Detail) > 0 then
    Exit(skUnit);
  Result := skUnknown;
end;

function TTySymbolId.Identity: string;
begin
  Result := QualifiedPascalName + '|' + IntToStr(Ord(SymbolKind)) + '|' +
    UnitName + '|' + LowerCase(DeclarationPath) + '|' +
    IntToStr(DeclarationLine) + ':' + IntToStr(DeclarationColumn) + '|' +
    PackageId + '|' + PackageVersion + '|' + CompilerVersion + '|' +
    LazarusVersion + '|' + TargetCpu + '-' + TargetOs + '-' + WidgetSet +
    '|' + Locale;
end;

function TTySymbolId.SameSymbol(const AOther: TTySymbolId): Boolean;
begin
  Result := SameText(QualifiedPascalName, AOther.QualifiedPascalName) and
    SameFileName(DeclarationPath, AOther.DeclarationPath) and
    (DeclarationLine = AOther.DeclarationLine) and
    (DeclarationColumn = AOther.DeclarationColumn);
end;

constructor TTySymbolResolver.Create(const ABuildContext: TTyBuildContext;
  const AAnalysisContext: TTyAnalysisContext;
  const ALazarusVersion, ALocale: string);
begin
  inherited Create;
  FBuildContext := ABuildContext;
  FAnalysisContext := AAnalysisContext;
  FLazarusVersion := ALazarusVersion;
  FLocale := ALocale;
end;

procedure TTySymbolResolver.AddPackage(const AId, AVersion,
  ARoot: string);
begin
  SetLength(FPackageIds, Length(FPackageIds) + 1);
  FPackageIds[High(FPackageIds)] := AId;
  SetLength(FPackageVersions, Length(FPackageVersions) + 1);
  FPackageVersions[High(FPackageVersions)] := AVersion;
  SetLength(FPackageRoots, Length(FPackageRoots) + 1);
  FPackageRoots[High(FPackageRoots)] :=
    ExcludeTrailingPathDelimiter(ARoot);
end;

function TTySymbolResolver.ContextKey(const ACaretText, APackageId,
  APackageVersion: string): string;
begin
  Result := LowerCase(ACaretText) + '|' + LowerCase(APackageId) + '|' +
    APackageVersion;
end;

function TTySymbolResolver.GetRecallCount: Integer;
begin
  Result := Length(FRememberedKeys);
end;

function TTySymbolResolver.IndexOfRecall(const AKey: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FRememberedKeys) do
    if FRememberedKeys[Index] = AKey then
      Exit(Index);
  Result := -1;
end;

function TTySymbolResolver.ShortNameOf(
  const AQualifiedName: string): string;
var
  Dot: Integer;
begin
  Dot := Length(AQualifiedName);
  while (Dot > 0) and (AQualifiedName[Dot] <> '.') do
    Dec(Dot);
  Result := Copy(AQualifiedName, Dot + 1, MaxInt);
end;

function TTySymbolResolver.OutlineMatch(const AOutline: TTyLangItems;
  const APath: string; ALine, AColumn: Integer;
  out AItem: TTyLangItem): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to High(AOutline) do
    if SameFileName(AOutline[Index].Path, APath) and
      (AOutline[Index].Line = ALine) and
      (AOutline[Index].Column = AColumn) then
    begin
      AItem := AOutline[Index];
      Exit(True);
    end;
  Result := False;
end;

function TTySymbolResolver.PackageForFile(const APath: string; out AId,
  AVersion: string): Boolean;
var
  Best: Integer;
  Index: Integer;
  Lowered: string;
  Root: string;
begin
  AId := '';
  AVersion := '';
  Best := -1;
  Lowered := LowerCase(APath);
  for Index := 0 to High(FPackageRoots) do
  begin
    Root := LowerCase(IncludeTrailingPathDelimiter(FPackageRoots[Index]));
    if Copy(Lowered, 1, Length(Root)) <> Root then
      Continue;
    if (Best < 0) or (Length(Root) >
      Length(LowerCase(FPackageRoots[Best]))) then
      Best := Index;
  end;
  if Best < 0 then
    Exit(False);
  AId := FPackageIds[Best];
  AVersion := FPackageVersions[Best];
  Result := True;
end;

function TTySymbolResolver.SiblingPosition(const AOutline: TTyLangItems;
  const AShortName, AFilePath: string; ALine, AColumn: Integer;
  out AIndex, ACount: Integer): Boolean;
var
  Index: Integer;
begin
  AIndex := 0;
  ACount := 0;
  for Index := 0 to High(AOutline) do
  begin
    if not SameFileName(AOutline[Index].Path, AFilePath) then
      Continue;
    if not SameText(ShortNameOf(AOutline[Index].Text), AShortName) then
      Continue;
    if (AOutline[Index].Line = ALine) and
      (AOutline[Index].Column = AColumn) then
      AIndex := ACount;
    Inc(ACount);
  end;
  Result := ACount > 0;
end;

procedure TTySymbolResolver.AppendPartial(var AReason: string;
  const APart: string);
begin
  if AReason <> '' then
    AReason := AReason + '; ';
  AReason := AReason + APart;
end;

procedure TTySymbolResolver.BuildCandidate(const ACaretText: string;
  const ATarget: TTyLangItem; const AOutline: TTyLangItems;
  out ACandidate: TTySymbolId);
var
  Matched: TTyLangItem;
  PackageIdValue, PackageVersionValue: string;
  Reason: string;
  SiblingCount, SiblingIndex: Integer;
begin
  ACandidate := Default(TTySymbolId);
  ACandidate.DeclarationPath := ATarget.Path;
  ACandidate.DeclarationLine := ATarget.Line;
  ACandidate.DeclarationColumn := ATarget.Column;
  ACandidate.UnitName := ChangeFileExt(ExtractFileName(ATarget.Path), '');
  ACandidate.UnitPath :=
    ExcludeTrailingPathDelimiter(ExtractFilePath(ATarget.Path));
  Reason := '';
  if OutlineMatch(AOutline, ATarget.Path, ATarget.Line, ATarget.Column,
    Matched) then
  begin
    ACandidate.QualifiedPascalName := Matched.Text;
    ACandidate.SymbolKind := SymbolKindFromOutlineDetail(Matched.Detail);
    ACandidate.SymbolKindName := Matched.Detail;
    if SiblingPosition(AOutline, ShortNameOf(Matched.Text), ATarget.Path,
      ATarget.Line, ATarget.Column, SiblingIndex, SiblingCount) then
    begin
      ACandidate.OverloadIndex := SiblingIndex;
      ACandidate.OverloadCount := SiblingCount;
    end
    else
    begin
      ACandidate.OverloadIndex := 0;
      ACandidate.OverloadCount := 1;
    end;
  end
  else
  begin
    ACandidate.QualifiedPascalName := ACaretText;
    ACandidate.SymbolKind := skUnknown;
    ACandidate.SymbolKindName := '';
    ACandidate.OverloadIndex := 0;
    ACandidate.OverloadCount := 1;
    AppendPartial(Reason, 'no outline entry matches the definition ' +
      'target; the qualified name falls back to the caret text ' +
      '(lrkSymbolIdentity unavailable)');
  end;
  if PackageForFile(ATarget.Path, PackageIdValue, PackageVersionValue) then
  begin
    ACandidate.PackageId := PackageIdValue;
    ACandidate.PackageVersion := PackageVersionValue;
  end
  else
    AppendPartial(Reason, 'package identity needs lrkPackageOf');
  ACandidate.CompilerVersion := FAnalysisContext.CompilerVersion;
  ACandidate.LazarusVersion := FLazarusVersion;
  if FLazarusVersion = '' then
    AppendPartial(Reason, 'lazarus version needs lrkToolchainIdentity');
  if FBuildContext.Target.TargetCpu <> '' then
    ACandidate.TargetCpu := FBuildContext.Target.TargetCpu
  else
    ACandidate.TargetCpu := FAnalysisContext.TargetCpu;
  if FBuildContext.Target.TargetOs <> '' then
    ACandidate.TargetOs := FBuildContext.Target.TargetOs
  else
    ACandidate.TargetOs := FAnalysisContext.TargetOs;
  ACandidate.WidgetSet := FBuildContext.Target.WidgetSet;
  ACandidate.SubTarget := FBuildContext.Target.SubTarget;
  ACandidate.Locale := FLocale;
  ACandidate.Signature := '';
  ACandidate.LanguageMode := '';
  AppendPartial(Reason, 'signature and language mode need ' +
    'lrkSymbolIdentity');
  ACandidate.IsPartial := Reason <> '';
  ACandidate.PartialReason := Reason;
end;

function TTySymbolResolver.CandidatesFor(const ACaretText: string;
  const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
  out ACandidates: TTySymbolIds; out AError: string): Boolean;
var
  Index: Integer;
begin
  ACandidates := nil;
  if ACaretText = '' then
  begin
    AError := 'The caret names no identifier.';
    Exit(False);
  end;
  case ADefinition.Outcome of
    loUnknown, loProtocolError, loContextIncomplete:
      begin
        AError := 'The language worker could not resolve "' + ACaretText +
          '": ' + ADefinition.Reason;
        Exit(False);
      end;
  end;
  if (ADefinition.Outcome = loEmpty) or (Length(ADefinition.Items) = 0) then
  begin
    AError := 'There is no definition at the caret for "' + ACaretText +
      '".';
    Exit(False);
  end;
  SetLength(ACandidates, Length(ADefinition.Items));
  for Index := 0 to High(ADefinition.Items) do
    BuildCandidate(ACaretText, ADefinition.Items[Index], AOutline,
      ACandidates[Index]);
  AError := '';
  Result := True;
end;

function TTySymbolResolver.RecalledCandidate(const ACaretText: string;
  const ACandidates: TTySymbolIds;
  out ACandidate: TTySymbolId): Boolean;
var
  DeclarationColumn, DeclarationLine: Integer;
  DeclarationPath, QualifiedName: string;
  Index: Integer;
begin
  for Index := 0 to High(ACandidates) do
  begin
    if not TryRecall(ACaretText, ACandidates[Index].PackageId,
      ACandidates[Index].PackageVersion, QualifiedName, DeclarationPath,
      DeclarationLine, DeclarationColumn) then
      Continue;
    if not SameText(QualifiedName,
      ACandidates[Index].QualifiedPascalName) then
      Continue;
    if not SameFileName(DeclarationPath,
      ACandidates[Index].DeclarationPath) then
      Continue;
    if (DeclarationLine <> ACandidates[Index].DeclarationLine) or
      (DeclarationColumn <> ACandidates[Index].DeclarationColumn) then
      Continue;
    ACandidate := ACandidates[Index];
    Exit(True);
  end;
  Result := False;
end;

function TTySymbolResolver.Resolve(const ACaretText: string;
  const ADefinition: TTyLangResponse; const AOutline: TTyLangItems;
  out AId: TTySymbolId; out AError: string): Boolean;
var
  Candidates: TTySymbolIds;
  Index: Integer;
  Listing: string;
begin
  AId := Default(TTySymbolId);
  if not CandidatesFor(ACaretText, ADefinition, AOutline, Candidates,
    AError) then
    Exit(False);
  if Length(Candidates) = 1 then
  begin
    AId := Candidates[0];
    AError := '';
    Exit(True);
  end;
  if RecalledCandidate(ACaretText, Candidates, AId) then
  begin
    AError := '';
    Exit(True);
  end;
  Listing := '';
  for Index := 0 to High(Candidates) do
  begin
    if Listing <> '' then
      Listing := Listing + '; ';
    Listing := Listing + Candidates[Index].QualifiedPascalName + ' at ' +
      ExtractFileName(Candidates[Index].DeclarationPath) + ' ' +
      IntToStr(Candidates[Index].DeclarationLine) + ':' +
      IntToStr(Candidates[Index].DeclarationColumn);
  end;
  AError := 'The caret "' + ACaretText + '" needs a qualified choice: ' +
    Listing + '.';
  Result := False;
end;

procedure TTySymbolResolver.RememberChoice(const ACaretText, APackageId,
  APackageVersion, AQualifiedName, ADeclarationPath: string;
  ADeclarationLine, ADeclarationColumn: Integer);
var
  Key: string;
  Slot: Integer;
begin
  Key := ContextKey(ACaretText, APackageId, APackageVersion);
  Slot := IndexOfRecall(Key);
  if Slot < 0 then
  begin
    Slot := Length(FRememberedKeys);
    SetLength(FRememberedKeys, Slot + 1);
    SetLength(FRememberedNames, Slot + 1);
    SetLength(FRememberedPaths, Slot + 1);
    SetLength(FRememberedLines, Slot + 1);
    SetLength(FRememberedColumns, Slot + 1);
  end;
  FRememberedKeys[Slot] := Key;
  FRememberedNames[Slot] := AQualifiedName;
  FRememberedPaths[Slot] := ADeclarationPath;
  FRememberedLines[Slot] := ADeclarationLine;
  FRememberedColumns[Slot] := ADeclarationColumn;
end;

function TTySymbolResolver.TryRecall(const ACaretText, APackageId,
  APackageVersion: string; out AQualifiedName, ADeclarationPath: string;
  out ADeclarationLine, ADeclarationColumn: Integer): Boolean;
var
  Slot: Integer;
begin
  Slot := IndexOfRecall(ContextKey(ACaretText, APackageId,
    APackageVersion));
  if Slot < 0 then
    Exit(False);
  AQualifiedName := FRememberedNames[Slot];
  ADeclarationPath := FRememberedPaths[Slot];
  ADeclarationLine := FRememberedLines[Slot];
  ADeclarationColumn := FRememberedColumns[Slot];
  Result := True;
end;

end.
