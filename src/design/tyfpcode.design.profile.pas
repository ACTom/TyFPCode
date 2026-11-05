unit tyfpcode.design.profile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyDesignerProfileBuilder = class
  public
    class function FingerprintFor(const ABaseKey: string;
      const APairs: array of string; out AKey: string;
      out AReason: string): Boolean; static;
    class function ParseFingerprint(const AKey: string;
      out APairs: TStringList; out AReason: string): Boolean; static;
    class function NeedsRebuild(const ABaseKey: string;
      const ADesiredPairs: array of string;
      const AActiveKey: string): Boolean; static;
  end;

implementation

const
  ProfileKeyPrefix = 'm19profile/v1';

function FieldMark(const AKey, AField: string): Integer;
begin
  Result := Pos('|' + AField + '=', AKey);
end;

function CheckKeyFields(const AKey: string; out AReason: string): Boolean;
var
  OsMark: Integer;
  CpuMark: Integer;
  WidgetMark: Integer;
  FpcMark: Integer;
  LazarusMark: Integer;
  PackagesMark: Integer;
  OptionsMark: Integer;
begin
  AReason := '';
  Result := False;
  if Copy(AKey, 1, Length(ProfileKeyPrefix) + 1) <> ProfileKeyPrefix + '|' then
  begin
    AReason := 'the profile key names no m19profile/v1 prefix and was refused.';
    Exit;
  end;
  OsMark := FieldMark(AKey, 'os');
  CpuMark := FieldMark(AKey, 'cpu');
  WidgetMark := FieldMark(AKey, 'widgetset');
  FpcMark := FieldMark(AKey, 'fpc');
  LazarusMark := FieldMark(AKey, 'lazarus');
  PackagesMark := FieldMark(AKey, 'pkgs');
  OptionsMark := FieldMark(AKey, 'opts');
  if OsMark <> Length(ProfileKeyPrefix) + 1 then
  begin
    AReason := 'the profile key names no os field and was refused.';
    Exit;
  end;
  if CpuMark <= OsMark then
  begin
    AReason := 'the profile key names no cpu field and was refused.';
    Exit;
  end;
  if WidgetMark <= CpuMark then
  begin
    AReason := 'the profile key names no widgetset field and was refused.';
    Exit;
  end;
  if FpcMark <= WidgetMark then
  begin
    AReason := 'the profile key names no fpc field and was refused.';
    Exit;
  end;
  if LazarusMark <= FpcMark then
  begin
    AReason := 'the profile key names no lazarus field and was refused.';
    Exit;
  end;
  if PackagesMark <= LazarusMark then
  begin
    AReason := 'the profile key names no pkgs field and was refused.';
    Exit;
  end;
  if OptionsMark <= PackagesMark then
  begin
    AReason := 'the profile key names no opts field and was refused.';
    Exit;
  end;
  Result := True;
end;

function PairName(const APair: string): string;
var
  AtMark: Integer;
begin
  AtMark := Pos('@', APair);
  if AtMark <= 0 then
    Exit(APair);
  Result := Copy(APair, 1, AtMark - 1);
end;

function SortedPairs(const APairs: array of string): TStringList;
var
  Index: Integer;
  InsertAt: Integer;
begin
  Result := TStringList.Create;
  try
    for Index := 0 to High(APairs) do
    begin
      InsertAt := 0;
      while InsertAt < Result.Count do
      begin
        if PairName(APairs[Index]) < PairName(Result[InsertAt]) then
          Break;
        if (PairName(APairs[Index]) = PairName(Result[InsertAt])) and
          (APairs[Index] < Result[InsertAt]) then
          Break;
        Inc(InsertAt);
      end;
      Result.Insert(InsertAt, APairs[Index]);
    end;
  except
    Result.Free;
    raise;
  end;
end;

function JoinPairs(AList: TStringList): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to AList.Count - 1 do
  begin
    if Index > 0 then
      Result := Result + ',';
    Result := Result + AList[Index];
  end;
end;

function PairIsShaped(const APair: string): Boolean;
var
  AtMark: Integer;
begin
  AtMark := Pos('@', APair);
  Result := (AtMark > 1) and (AtMark < Length(APair));
end;

class function TTyDesignerProfileBuilder.FingerprintFor(
  const ABaseKey: string; const APairs: array of string; out AKey: string;
  out AReason: string): Boolean;
var
  Index: Integer;
  Ordered: TStringList;
  PackagesMark: Integer;
  OptionsMark: Integer;
begin
  AKey := '';
  Result := False;
  if not CheckKeyFields(ABaseKey, AReason) then
    Exit;
  for Index := 0 to High(APairs) do
    if not PairIsShaped(APairs[Index]) then
    begin
      AReason := 'the pair "' + APairs[Index] +
        '" names no name@revision shape and was refused.';
      Exit;
    end;
  if Length(APairs) = 0 then
  begin
    AKey := ABaseKey;
    AReason := '';
    Exit(True);
  end;
  Ordered := SortedPairs(APairs);
  try
    PackagesMark := FieldMark(ABaseKey, 'pkgs');
    OptionsMark := FieldMark(ABaseKey, 'opts');
    AKey := Copy(ABaseKey, 1, PackagesMark + Length('|pkgs=') - 1) +
      JoinPairs(Ordered) + Copy(ABaseKey, OptionsMark, MaxInt);
  finally
    Ordered.Free;
  end;
  AReason := '';
  Result := True;
end;

class function TTyDesignerProfileBuilder.ParseFingerprint(
  const AKey: string; out APairs: TStringList; out AReason: string): Boolean;
var
  Content: string;
  Cut: Integer;
  OptionsMark: Integer;
  PackagesMark: Integer;
  Piece: string;
begin
  APairs := nil;
  Result := False;
  if not CheckKeyFields(AKey, AReason) then
    Exit;
  PackagesMark := FieldMark(AKey, 'pkgs');
  OptionsMark := FieldMark(AKey, 'opts');
  Content := Copy(AKey, PackagesMark + Length('|pkgs='),
    OptionsMark - PackagesMark - Length('|pkgs='));
  APairs := TStringList.Create;
  try
    while Content <> '' do
    begin
      Cut := Pos(',', Content);
      if Cut <= 0 then
      begin
        Piece := Content;
        Content := '';
      end
      else
      begin
        Piece := Copy(Content, 1, Cut - 1);
        Delete(Content, 1, Cut);
      end;
      if Piece <> '' then
        APairs.Add(Piece);
    end;
  except
    APairs.Free;
    APairs := nil;
    raise;
  end;
  AReason := '';
  Result := True;
end;

class function TTyDesignerProfileBuilder.NeedsRebuild(const ABaseKey: string;
  const ADesiredPairs: array of string; const AActiveKey: string): Boolean;
var
  Expected: string;
  Reason: string;
begin
  if not FingerprintFor(ABaseKey, ADesiredPairs, Expected, Reason) then
    Exit(True);
  Result := Expected <> AActiveKey;
end;

end.
