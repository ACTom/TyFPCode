unit tyfpcode.term.links;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyTerminalLinkKind = (tlkNone, tlkUrl, tlkFile);

function ClassifyTerminalLink(const AUri: string): TTyTerminalLinkKind;
function FormatTerminalLinkReport(const AUri: string;
  AKind: TTyTerminalLinkKind): string;
function TryResolveTerminalLinkOpen(const AUri: string;
  out ATarget: string; out AKind: TTyTerminalLinkKind): Boolean;
function TrySplitTerminalFileLocation(const ATarget: string;
  out APath: string; out ALine, AColumn: Integer): Boolean;

implementation

function IsDriveLetterPath(const AUri: string): Boolean;
begin
  Result := (Length(AUri) >= 3) and (UpCase(AUri[1]) in ['A'..'Z']) and
    (AUri[2] = ':') and (AUri[3] in ['\', '/']);
end;

function ClassifyTerminalLink(const AUri: string): TTyTerminalLinkKind;
var
  SchemeHead: string;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  if AUri = '' then
    Exit(tlkNone);
  SchemeHead := LowerCase(Copy(AUri, 1, 8));
  if (Copy(SchemeHead, 1, 7) = 'http://') or (SchemeHead = 'https://') then
    Exit(tlkUrl);
  if Copy(SchemeHead, 1, 7) = 'file://' then
    Exit(tlkFile);
  if IsDriveLetterPath(AUri) then
    Exit(tlkFile);
  if AUri[1] = '/' then
    Exit(tlkFile);
  if (Length(AUri) > 2) and (AUri[1] = '\') and (AUri[2] = '\') then
    Exit(tlkFile);
  if (AUri[1] <> '\') and (Pos('://', AUri) = 0) then
    if TrySplitTerminalFileLocation(AUri, SplitPath, SplitLine, SplitColumn) then
      if (SplitPath <> '') and (Pos('.', SplitPath) <> 0) then
        Exit(tlkFile);
  Result := tlkNone;
end;

function FormatTerminalLinkReport(const AUri: string;
  AKind: TTyTerminalLinkKind): string;
begin
  case AKind of
    tlkUrl:
      Result := 'Link url: ' + AUri;
    tlkFile:
      Result := 'Link file: ' + AUri;
  else
    Result := 'Link none: ' + AUri;
  end;
end;

function DecodePercentSequences(const AText: string): string;
begin
  Result := StringReplace(AText, '%20', ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '%2D', '-', [rfReplaceAll]);
  Result := StringReplace(Result, '%2d', '-', [rfReplaceAll]);
  Result := StringReplace(Result, '%2E', '.', [rfReplaceAll]);
  Result := StringReplace(Result, '%2e', '.', [rfReplaceAll]);
  Result := StringReplace(Result, '%5F', '_', [rfReplaceAll]);
  Result := StringReplace(Result, '%5f', '_', [rfReplaceAll]);
  Result := StringReplace(Result, '%7E', '~', [rfReplaceAll]);
  Result := StringReplace(Result, '%7e', '~', [rfReplaceAll]);
  Result := StringReplace(Result, '%2B', '+', [rfReplaceAll]);
  Result := StringReplace(Result, '%2b', '+', [rfReplaceAll]);
end;

function TryResolveTerminalLinkOpen(const AUri: string;
  out ATarget: string; out AKind: TTyTerminalLinkKind): Boolean;
var
  Rest: string;
  Host: string;
  Tail: string;
  SepPos: Integer;
  Index: Integer;
begin
  AKind := ClassifyTerminalLink(AUri);
  case AKind of
    tlkUrl:
      begin
        ATarget := AUri;
        Result := True;
      end;
    tlkFile:
      begin
        if LowerCase(Copy(AUri, 1, 7)) = 'file://' then
        begin
          Rest := Copy(AUri, 8, MaxInt);
          if (Rest = '') or (Rest[1] = '/') or IsDriveLetterPath(Rest) then
            ATarget := Rest
          else
          begin
            SepPos := 0;
            for Index := 1 to Length(Rest) do
              if (Rest[Index] = '/') or (Rest[Index] = '\') then
              begin
                SepPos := Index;
                Break;
              end;
            if SepPos = 0 then
              ATarget := '\\' + Rest
            else
            begin
              Host := Copy(Rest, 1, SepPos - 1);
              Tail := Copy(Rest, SepPos + 1, MaxInt);
              if SameText(Host, 'localhost') then
                ATarget := '/' + Tail
              else
              begin
                for Index := 1 to Length(Tail) do
                  if Tail[Index] = '/' then
                    Tail[Index] := '\';
                ATarget := '\\' + Host + '\' + Tail;
              end;
            end;
          end;
        end
        else
          ATarget := AUri;
        ATarget := DecodePercentSequences(ATarget);
        Result := True;
      end;
  else
    ATarget := '';
    Result := False;
  end;
end;

function IsDriveColon(const ATarget: string;
  AIndex: Integer): Boolean;
begin
  Result := (AIndex = 2) and (Length(ATarget) >= 2) and
    (UpCase(ATarget[1]) in ['A'..'Z']);
  if Result then
    Exit;
  Result := (AIndex = 6) and (Length(ATarget) >= 6) and
    (Copy(ATarget, 1, 4) = '\\?\') and (UpCase(ATarget[5]) in ['A'..'Z']);
end;

function IsAllDecimalDigits(const AText: string): Boolean;
var
  Index: Integer;
begin
  Result := AText <> '';
  if not Result then
    Exit;
  for Index := 1 to Length(AText) do
    if not (AText[Index] in ['0'..'9']) then
      Exit(False);
end;

function IsParenLocationTail(const ACandidate: string): Boolean;
var
  Trimmed: string;
  TailOpen: Integer;
  TailInside: string;
  TailComma: Integer;
  TailLeft: string;
  TailRight: string;
  TailLine: Integer;
  TailColumn: Integer;
begin
  Trimmed := TrimRight(ACandidate);
  Result := False;
  if (Trimmed = '') or (Trimmed[Length(Trimmed)] <> ')') then
    Exit;
  TailOpen := LastDelimiter('(', Trimmed);
  if TailOpen = 0 then
    Exit;
  TailInside := Trim(Copy(Trimmed, TailOpen + 1, Length(Trimmed) - TailOpen - 1));
  if TailInside = '' then
    Exit;
  TailComma := Pos(',', TailInside);
  if TailComma = 0 then
  begin
    if not IsAllDecimalDigits(TailInside) then
      Exit;
    if not TryStrToInt(TailInside, TailLine) then
      Exit;
    if TailLine < 1 then
      Exit;
    Result := True;
    Exit;
  end;
  TailLeft := Trim(Copy(TailInside, 1, TailComma - 1));
  TailRight := Trim(Copy(TailInside, TailComma + 1, MaxInt));
  if Pos(',', TailRight) <> 0 then
    Exit;
  if not IsAllDecimalDigits(TailLeft) then
    Exit;
  if not IsAllDecimalDigits(TailRight) then
    Exit;
  if not TryStrToInt(TailLeft, TailLine) then
    Exit;
  if not TryStrToInt(TailRight, TailColumn) then
    Exit;
  if (TailLine < 1) or (TailColumn < 1) then
    Exit;
  Result := True;
end;

function StripTerminalLocationSuffix(const AText: string): string;
var
  QueryPos: Integer;
  FragPos: Integer;
  CutPos: Integer;
begin
  QueryPos := Pos('?', AText);
  FragPos := Pos('#', AText);
  CutPos := 0;
  if (QueryPos <> 0) and (FragPos <> 0) then
  begin
    if QueryPos < FragPos then
      CutPos := QueryPos
    else
      CutPos := FragPos;
  end
  else if QueryPos <> 0 then
    CutPos := QueryPos
  else if FragPos <> 0 then
    CutPos := FragPos;
  if CutPos = 0 then
    Exit(AText);
  Result := Copy(AText, 1, CutPos - 1);
end;

function TrySplitTerminalFileLocation(const ATarget: string;
  out APath: string; out ALine, AColumn: Integer): Boolean;
var
  LastSep: Integer;
  PrevSep: Integer;
  Head: string;
  Tail: string;
  Middle: string;
  LineValue: Integer;
  ColumnValue: Integer;
  OpenPos: Integer;
  Inside: string;
  CommaPos: Integer;
  LeftPart: string;
  RightPart: string;
  RawPath: string;
  ColonIndex: Integer;
begin
  APath := ATarget;
  ALine := 0;
  AColumn := 0;
  Result := False;
  if (Length(ATarget) > 0) and (ATarget[Length(ATarget)] = ')') then
  begin
    OpenPos := LastDelimiter('(', ATarget);
    if OpenPos = 0 then
      Exit;
    RawPath := TrimRight(Copy(ATarget, 1, OpenPos - 1));
    for ColonIndex := 1 to Length(RawPath) do
      if RawPath[ColonIndex] = ':' then
      begin
        if (ColonIndex = 2) and (UpCase(RawPath[1]) in ['A'..'Z']) then
          Continue;
        if (ColonIndex = 6) and (Copy(RawPath, 1, 4) = '\\?\') and
          (UpCase(RawPath[5]) in ['A'..'Z']) then
          Continue;
        Exit;
      end;
    if IsParenLocationTail(RawPath) then
      Exit;
    Inside := Trim(Copy(ATarget, OpenPos + 1, Length(ATarget) - OpenPos - 1));
    if Inside = '' then
      Exit;
    CommaPos := Pos(',', Inside);
    if CommaPos = 0 then
    begin
      if not IsAllDecimalDigits(Inside) then
        Exit;
      if not TryStrToInt(Inside, LineValue) then
        Exit;
      if LineValue < 1 then
        Exit;
      APath := RawPath;
      ALine := LineValue;
      AColumn := 1;
      Result := True;
      Exit;
    end;
    LeftPart := Trim(Copy(Inside, 1, CommaPos - 1));
    RightPart := Trim(Copy(Inside, CommaPos + 1, MaxInt));
    if Pos(',', RightPart) <> 0 then
      Exit;
    if not IsAllDecimalDigits(LeftPart) then
      Exit;
    if not IsAllDecimalDigits(RightPart) then
      Exit;
    if not TryStrToInt(LeftPart, LineValue) then
      Exit;
    if not TryStrToInt(RightPart, ColumnValue) then
      Exit;
    if (LineValue < 1) or (ColumnValue < 1) then
      Exit;
    APath := RawPath;
    ALine := LineValue;
    AColumn := ColumnValue;
    Result := True;
    Exit;
  end;
  LastSep := LastDelimiter(':', ATarget);
  if (LastSep = 0) or IsDriveColon(ATarget, LastSep) then
    Exit;
  Tail := Trim(Copy(ATarget, LastSep + 1, MaxInt));
  Tail := Trim(StripTerminalLocationSuffix(Tail));
  if not IsAllDecimalDigits(Tail) then
    Exit;
  if not TryStrToInt(Tail, ColumnValue) then
    Exit;
  if ColumnValue < 1 then
    Exit;
  Head := Copy(ATarget, 1, LastSep - 1);
  PrevSep := LastDelimiter(':', Head);
  if (PrevSep <> 0) and not IsDriveColon(ATarget, PrevSep) then
  begin
    Middle := Trim(Copy(Head, PrevSep + 1, MaxInt));
    Middle := Trim(StripTerminalLocationSuffix(Middle));
    if not IsAllDecimalDigits(Middle) then
      Exit;
    if not TryStrToInt(Middle, LineValue) then
      Exit;
    if LineValue < 1 then
      Exit;
    RawPath := TrimRight(Copy(ATarget, 1, PrevSep - 1));
    if IsParenLocationTail(RawPath) then
      Exit;
    for ColonIndex := 1 to Length(RawPath) do
      if RawPath[ColonIndex] = ':' then
      begin
        if (ColonIndex = 2) and (UpCase(RawPath[1]) in ['A'..'Z']) then
          Continue;
        if (ColonIndex = 6) and (Copy(RawPath, 1, 4) = '\\?\') and
          (UpCase(RawPath[5]) in ['A'..'Z']) then
          Continue;
        Exit;
      end;
    APath := RawPath;
    ALine := LineValue;
    AColumn := ColumnValue;
    Result := True;
    Exit;
  end;
  RawPath := TrimRight(Head);
  if IsParenLocationTail(RawPath) then
    Exit;
  APath := RawPath;
  ALine := ColumnValue;
  AColumn := 1;
  Result := True;
end;

end.
