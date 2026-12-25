unit tyfpcode.multiview.reconcile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.core.encodings;

type
  TTyReconcileStatus = (rsMerged, rsConflict, rsCancelled);

  TTyReconcileHunk = record
    Reason: UnicodeString;
    Line: Integer;
    Base: UnicodeString;
    Local: UnicodeString;
    Remote: UnicodeString;
  end;

  TTyReconcileHunks = array of TTyReconcileHunk;

  TTyReconcileResult = record
    Status: TTyReconcileStatus;
    MergedText: UnicodeString;
    Hunks: TTyReconcileHunks;
  end;

  TTyReconciler = class
  public
    function Reconcile(ADocument: TTyDocument;
      const ABaseBytes: RawByteString;
      const ARemoteBytes: RawByteString): TTyReconcileResult;
    function ReconcileTexts(const ABase: UnicodeString;
      const ALocal: UnicodeString;
      const ARemote: UnicodeString): TTyReconcileResult;
    function Cancel: TTyReconcileResult;
    function NeedsReconciliation(ADocument: TTyDocument): Boolean;
    procedure Commit(ADocument: TTyDocument;
      const AResult: TTyReconcileResult);
  end;

type
  ETyReconcileError = class(Exception);

  TTyTextLines = array of UnicodeString;

implementation

const
  ReconcileEditBudget = 1000;

type
  TTyLineHunk = record
    BaseStart: Integer;
    BaseEnd: Integer;
    SideStart: Integer;
    SideEnd: Integer;
  end;

  TTyLineHunks = array of TTyLineHunk;

  TTyLineEdit = record
    Inserted: Boolean;
    BaseIndex: Integer;
    SideIndex: Integer;
  end;

function NormalizeEndings(const AText: UnicodeString): UnicodeString;
var
  ReadIndex, WriteIndex: Integer;
begin
  Result := '';
  if Length(AText) = 0 then
    Exit;
  SetLength(Result, Length(AText));
  ReadIndex := 1;
  WriteIndex := 1;
  while ReadIndex <= Length(AText) do
  begin
    if AText[ReadIndex] = #13 then
    begin
      Result[WriteIndex] := #10;
      Inc(WriteIndex);
      Inc(ReadIndex);
      if (ReadIndex <= Length(AText)) and (AText[ReadIndex] = #10) then
        Inc(ReadIndex);
    end
    else
    begin
      Result[WriteIndex] := AText[ReadIndex];
      Inc(WriteIndex);
      Inc(ReadIndex);
    end;
  end;
  SetLength(Result, WriteIndex - 1);
end;

function SplitLines(const AText: UnicodeString): TTyTextLines;
var
  Cursor, Start: Integer;
  LineText: UnicodeString;
begin
  Result := nil;
  if AText = '' then
    Exit;
  Start := 1;
  for Cursor := 1 to Length(AText) + 1 do
    if (Cursor > Length(AText)) or (AText[Cursor] = #10) then
    begin
      if (Cursor > Length(AText)) and (Cursor = Start) then
        Break;
      LineText := Copy(AText, Start, Cursor - Start);
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := LineText;
      Start := Cursor + 1;
    end;
end;

function JoinLines(const ALines: TTyTextLines): UnicodeString;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(ALines) do
    Result := Result + ALines[Index] + #10;
end;

function DecodeSide(const ABytes: RawByteString;
  const ACoding: TTyTextCoding; out AText: UnicodeString): Boolean;
var
  Found: TTyTextCoding;
begin
  Result := TryKeepCoding(ABytes, ACoding, AText);
  if not Result then
  begin
    Found := DetectCoding(ABytes, FallbackCodePage);
    Result := (Found.Encoding <> teCodePage) and
      TryDecodeText(ABytes, Found, AText);
  end;
  AText := NormalizeEndings(AText);
end;

procedure AppendLine(var ALines: TTyTextLines; var ACount: Integer;
  const ALine: UnicodeString);
begin
  if ACount >= Length(ALines) then
    SetLength(ALines, 2 * ACount + 16);
  ALines[ACount] := ALine;
  Inc(ACount);
end;

procedure AppendRange(var ALines: TTyTextLines; var ACount: Integer;
  const ASource: TTyTextLines; AStart, AEnd: Integer);
var
  Index: Integer;
begin
  for Index := AStart to AEnd - 1 do
    AppendLine(ALines, ACount, ASource[Index]);
end;

function JoinRange(const ALines: TTyTextLines;
  AStart, AEnd: Integer): UnicodeString;
var
  Index: Integer;
begin
  Result := '';
  for Index := AStart to AEnd - 1 do
  begin
    if Index > AStart then
      Result := Result + #10;
    Result := Result + ALines[Index];
  end;
end;

function LinesEqual(const ALeft: TTyTextLines; ALeftCount: Integer;
  const ARight: TTyTextLines; ARightCount: Integer): Boolean;
var
  Index: Integer;
begin
  if ALeftCount <> ARightCount then
    Exit(False);
  for Index := 0 to ALeftCount - 1 do
    if ALeft[Index] <> ARight[Index] then
      Exit(False);
  Result := True;
end;

function CommonPrefix(const ALeft, ARight: TTyTextLines): Integer;
begin
  Result := 0;
  while (Result < Length(ALeft)) and (Result < Length(ARight)) and
    (ALeft[Result] = ARight[Result]) do
    Inc(Result);
end;

procedure AddHunk(var AHunks: TTyLineHunks; ABaseStart, ABaseEnd,
  ASideStart, ASideEnd: Integer);
begin
  SetLength(AHunks, Length(AHunks) + 1);
  AHunks[High(AHunks)].BaseStart := ABaseStart;
  AHunks[High(AHunks)].BaseEnd := ABaseEnd;
  AHunks[High(AHunks)].SideStart := ASideStart;
  AHunks[High(AHunks)].SideEnd := ASideEnd;
end;

procedure HunksFromEdits(const AEdits: array of TTyLineEdit;
  var AHunks: TTyLineHunks);
var
  Index: Integer;
  Open: Boolean;
begin
  Open := False;
  for Index := 0 to High(AEdits) do
  begin
    if not Open or
      (AEdits[Index].BaseIndex <> AHunks[High(AHunks)].BaseEnd) or
      (AEdits[Index].SideIndex <> AHunks[High(AHunks)].SideEnd) then
    begin
      AddHunk(AHunks, AEdits[Index].BaseIndex, AEdits[Index].BaseIndex,
        AEdits[Index].SideIndex, AEdits[Index].SideIndex);
      Open := True;
    end;
    if AEdits[Index].Inserted then
      Inc(AHunks[High(AHunks)].SideEnd)
    else
      Inc(AHunks[High(AHunks)].BaseEnd);
  end;
end;

function StepStart(ALeftX, ARightX, ADiagonal, ABaseCount,
  ASideCount: Integer; out ADown: Boolean): Integer;
var
  DownValid, RightValid: Boolean;
begin
  DownValid := (ARightX >= 0) and (ARightX - (ADiagonal + 1) < ASideCount);
  RightValid := (ALeftX >= 0) and (ALeftX < ABaseCount);
  ADown := DownValid and (not RightValid or (ALeftX + 1 <= ARightX));
  if ADown then
    Result := ARightX
  else if RightValid then
    Result := ALeftX + 1
  else
    Result := -1;
end;

function TraceAt(const ATrace: array of Integer;
  AStep, ADiagonal: Integer): Integer;
begin
  if (ADiagonal < -AStep) or (ADiagonal > AStep) then
    Result := -1
  else
    Result := ATrace[AStep * AStep + ADiagonal + AStep];
end;

function DiffMiddle(const ABase, ASide: TTyTextLines;
  ABaseLow, ABaseHigh, ASideLow, ASideHigh: Integer;
  var AHunks: TTyLineHunks): Boolean;
var
  BaseCount, SideCount, Limit, Step, Diagonal, X, Y: Integer;
  PreviousX: Integer;
  Trace: array of Integer;
  Edits: array of TTyLineEdit;
  Found, Down: Boolean;
begin
  BaseCount := ABaseHigh - ABaseLow;
  SideCount := ASideHigh - ASideLow;
  if (BaseCount = 0) and (SideCount = 0) then
    Exit(True);
  if (BaseCount = 0) or (SideCount = 0) then
  begin
    AddHunk(AHunks, ABaseLow, ABaseHigh, ASideLow, ASideHigh);
    Exit(True);
  end;
  Limit := BaseCount + SideCount;
  if Limit > ReconcileEditBudget then
    Limit := ReconcileEditBudget;
  Trace := nil;
  Found := False;
  Step := 0;
  while (Step <= Limit) and not Found do
  begin
    if Length(Trace) < (Step + 1) * (Step + 1) then
      SetLength(Trace, 2 * (Step + 1) * (Step + 1));
    Diagonal := -Step;
    while Diagonal <= Step do
    begin
      if Step = 0 then
        X := 0
      else
        X := StepStart(TraceAt(Trace, Step - 1, Diagonal - 1),
          TraceAt(Trace, Step - 1, Diagonal + 1), Diagonal, BaseCount,
          SideCount, Down);
      if X >= 0 then
      begin
        Y := X - Diagonal;
        while (X < BaseCount) and (Y < SideCount) and
          (ABase[ABaseLow + X] = ASide[ASideLow + Y]) do
        begin
          Inc(X);
          Inc(Y);
        end;
        if (X = BaseCount) and (Y = SideCount) then
          Found := True;
      end;
      Trace[Step * Step + Diagonal + Step] := X;
      Inc(Diagonal, 2);
    end;
    if not Found then
      Inc(Step);
  end;
  if not Found then
    Exit(False);
  Edits := nil;
  SetLength(Edits, Step);
  X := BaseCount;
  Y := SideCount;
  while Step > 0 do
  begin
    Diagonal := X - Y;
    StepStart(TraceAt(Trace, Step - 1, Diagonal - 1),
      TraceAt(Trace, Step - 1, Diagonal + 1), Diagonal, BaseCount,
      SideCount, Down);
    if Down then
      Inc(Diagonal)
    else
      Dec(Diagonal);
    PreviousX := TraceAt(Trace, Step - 1, Diagonal);
    Edits[Step - 1].Inserted := Down;
    Edits[Step - 1].BaseIndex := ABaseLow + PreviousX;
    Edits[Step - 1].SideIndex := ASideLow + PreviousX - Diagonal;
    X := PreviousX;
    Y := PreviousX - Diagonal;
    Dec(Step);
  end;
  HunksFromEdits(Edits, AHunks);
  Result := True;
end;

function DiffLines(const ABase, ASide: TTyTextLines;
  out AHunks: TTyLineHunks): Boolean;
var
  Prefix, BaseLast, SideLast: Integer;
begin
  AHunks := nil;
  Prefix := CommonPrefix(ABase, ASide);
  BaseLast := High(ABase);
  SideLast := High(ASide);
  while (BaseLast >= Prefix) and (SideLast >= Prefix) and
    (ABase[BaseLast] = ASide[SideLast]) do
  begin
    Dec(BaseLast);
    Dec(SideLast);
  end;
  Result := DiffMiddle(ABase, ASide, Prefix, BaseLast + 1, Prefix,
    SideLast + 1, AHunks);
end;

function RangesTouch(AFirstStart, AFirstEnd, ASecondStart,
  ASecondEnd: Integer): Boolean;
var
  Lower, Upper: Integer;
begin
  Lower := AFirstStart;
  if ASecondStart > Lower then
    Lower := ASecondStart;
  Upper := AFirstEnd;
  if ASecondEnd < Upper then
    Upper := ASecondEnd;
  if (AFirstStart = AFirstEnd) or (ASecondStart = ASecondEnd) then
    Result := Lower <= Upper
  else
    Result := Lower < Upper;
end;

function HunksTouch(const AFirst, ASecond: TTyLineHunk): Boolean;
begin
  Result := RangesTouch(AFirst.BaseStart, AFirst.BaseEnd, ASecond.BaseStart,
    ASecond.BaseEnd);
end;

function JoinsRegion(const ACandidate: TTyLineHunk;
  const AOtherLast: TTyLineHunk; ARegionEnd: Integer): Boolean;
begin
  Result := (ACandidate.BaseStart < ARegionEnd) or
    HunksTouch(ACandidate, AOtherLast);
end;

procedure BuildRegion(const ABase, ASide: TTyTextLines;
  const AHunks: TTyLineHunks; AFirst, ALast, ARegionStart,
  ARegionEnd: Integer; var ALines: TTyTextLines; var ACount: Integer);
var
  Index, Position: Integer;
begin
  Position := ARegionStart;
  for Index := AFirst to ALast do
  begin
    AppendRange(ALines, ACount, ABase, Position, AHunks[Index].BaseStart);
    AppendRange(ALines, ACount, ASide, AHunks[Index].SideStart,
      AHunks[Index].SideEnd);
    Position := AHunks[Index].BaseEnd;
  end;
  AppendRange(ALines, ACount, ABase, Position, ARegionEnd);
end;

function SideShift(const AHunks: TTyLineHunks; AFirst, ALast: Integer): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := AFirst to ALast do
    Inc(Result, (AHunks[Index].SideEnd - AHunks[Index].SideStart) -
      (AHunks[Index].BaseEnd - AHunks[Index].BaseStart));
end;

function ClampLine(ALine, ALineCount: Integer): Integer;
begin
  Result := ALine;
  if Result > ALineCount then
    Result := ALineCount;
  if Result < 1 then
    Result := 1;
end;

procedure AddConflict(var AResult: TTyReconcileResult;
  const AReason: UnicodeString; ALine: Integer; const ABase, ALocal,
  ARemote: UnicodeString);
var
  Hunk: TTyReconcileHunk;
begin
  Hunk.Reason := AReason;
  Hunk.Line := ALine;
  Hunk.Base := ABase;
  Hunk.Local := ALocal;
  Hunk.Remote := ARemote;
  SetLength(AResult.Hunks, Length(AResult.Hunks) + 1);
  AResult.Hunks[High(AResult.Hunks)] := Hunk;
end;

function TTyReconciler.Reconcile(ADocument: TTyDocument;
  const ABaseBytes: RawByteString;
  const ARemoteBytes: RawByteString): TTyReconcileResult;
var
  Base, Remote: UnicodeString;
begin
  if DecodeSide(ABaseBytes, ADocument.Coding, Base) and
    DecodeSide(ARemoteBytes, ADocument.Coding, Remote) then
    Exit(ReconcileTexts(Base, NormalizeEndings(ADocument.Text), Remote));
  Result.Status := rsConflict;
  Result.MergedText := '';
  Result.Hunks := nil;
  AddConflict(Result, 'the file on disk is not in the encoding of the ' +
    'document', 1, '', ADocument.Text, '');
end;

function TTyReconciler.ReconcileTexts(const ABase: UnicodeString;
  const ALocal: UnicodeString;
  const ARemote: UnicodeString): TTyReconcileResult;
var
  BaseLines, LocalLines, RemoteLines, MergedLines: TTyTextLines;
  LocalRegion, RemoteRegion: TTyTextLines;
  LocalHunks, RemoteHunks: TTyLineHunks;
  LocalAligned, RemoteAligned, Grown: Boolean;
  MergedCount, LocalCount, RemoteCount, Position, LocalShift: Integer;
  LocalIndex, RemoteIndex, LocalLast, RemoteLast: Integer;
  RegionStart, RegionEnd: Integer;
begin
  BaseLines := SplitLines(NormalizeEndings(ABase));
  LocalLines := SplitLines(NormalizeEndings(ALocal));
  RemoteLines := SplitLines(NormalizeEndings(ARemote));
  Result.Status := rsMerged;
  Result.MergedText := '';
  Result.Hunks := nil;
  if LinesEqual(LocalLines, Length(LocalLines), RemoteLines,
    Length(RemoteLines)) then
  begin
    Result.MergedText := JoinLines(LocalLines);
    Exit;
  end;
  LocalAligned := DiffLines(BaseLines, LocalLines, LocalHunks);
  if LocalAligned and (Length(LocalHunks) = 0) then
  begin
    Result.MergedText := JoinLines(RemoteLines);
    Exit;
  end;
  RemoteAligned := DiffLines(BaseLines, RemoteLines, RemoteHunks);
  if RemoteAligned and (Length(RemoteHunks) = 0) then
  begin
    Result.MergedText := JoinLines(LocalLines);
    Exit;
  end;
  if not LocalAligned or not RemoteAligned then
  begin
    Result.Status := rsConflict;
    AddConflict(Result, 'diff-budget-exceeded',
      ClampLine(CommonPrefix(BaseLines, LocalLines) + 1, Length(LocalLines)),
      '', '', '');
    Exit;
  end;
  MergedLines := nil;
  MergedCount := 0;
  Position := 0;
  LocalShift := 0;
  LocalIndex := 0;
  RemoteIndex := 0;
  while (LocalIndex < Length(LocalHunks)) or
    (RemoteIndex < Length(RemoteHunks)) do
  begin
    LocalLast := LocalIndex - 1;
    RemoteLast := RemoteIndex - 1;
    if RemoteIndex >= Length(RemoteHunks) then
      LocalLast := LocalIndex
    else if LocalIndex >= Length(LocalHunks) then
      RemoteLast := RemoteIndex
    else if HunksTouch(LocalHunks[LocalIndex], RemoteHunks[RemoteIndex]) then
    begin
      LocalLast := LocalIndex;
      RemoteLast := RemoteIndex;
    end
    else if LocalHunks[LocalIndex].BaseStart <
      RemoteHunks[RemoteIndex].BaseStart then
      LocalLast := LocalIndex
    else
      RemoteLast := RemoteIndex;
    RegionStart := MaxInt;
    RegionEnd := -1;
    if LocalLast >= LocalIndex then
    begin
      RegionStart := LocalHunks[LocalIndex].BaseStart;
      RegionEnd := LocalHunks[LocalLast].BaseEnd;
    end;
    if RemoteLast >= RemoteIndex then
    begin
      if RemoteHunks[RemoteIndex].BaseStart < RegionStart then
        RegionStart := RemoteHunks[RemoteIndex].BaseStart;
      if RemoteHunks[RemoteLast].BaseEnd > RegionEnd then
        RegionEnd := RemoteHunks[RemoteLast].BaseEnd;
    end;
    if (LocalLast >= LocalIndex) and (RemoteLast >= RemoteIndex) then
      repeat
        Grown := False;
        if (LocalLast + 1 < Length(LocalHunks)) and
          JoinsRegion(LocalHunks[LocalLast + 1], RemoteHunks[RemoteLast],
            RegionEnd) then
        begin
          Inc(LocalLast);
          if LocalHunks[LocalLast].BaseEnd > RegionEnd then
            RegionEnd := LocalHunks[LocalLast].BaseEnd;
          Grown := True;
        end;
        if (RemoteLast + 1 < Length(RemoteHunks)) and
          JoinsRegion(RemoteHunks[RemoteLast + 1], LocalHunks[LocalLast],
            RegionEnd) then
        begin
          Inc(RemoteLast);
          if RemoteHunks[RemoteLast].BaseEnd > RegionEnd then
            RegionEnd := RemoteHunks[RemoteLast].BaseEnd;
          Grown := True;
        end;
      until not Grown;
    AppendRange(MergedLines, MergedCount, BaseLines, Position, RegionStart);
    LocalRegion := nil;
    LocalCount := 0;
    BuildRegion(BaseLines, LocalLines, LocalHunks, LocalIndex, LocalLast,
      RegionStart, RegionEnd, LocalRegion, LocalCount);
    RemoteRegion := nil;
    RemoteCount := 0;
    BuildRegion(BaseLines, RemoteLines, RemoteHunks, RemoteIndex, RemoteLast,
      RegionStart, RegionEnd, RemoteRegion, RemoteCount);
    if LocalLast < LocalIndex then
      AppendRange(MergedLines, MergedCount, RemoteRegion, 0, RemoteCount)
    else if (RemoteLast < RemoteIndex) or LinesEqual(LocalRegion, LocalCount,
      RemoteRegion, RemoteCount) then
      AppendRange(MergedLines, MergedCount, LocalRegion, 0, LocalCount)
    else
      AddConflict(Result, 'overlapping-edit',
        ClampLine(RegionStart + LocalShift + 1, Length(LocalLines)),
        JoinRange(BaseLines, RegionStart, RegionEnd),
        JoinRange(LocalRegion, 0, LocalCount),
        JoinRange(RemoteRegion, 0, RemoteCount));
    Inc(LocalShift, SideShift(LocalHunks, LocalIndex, LocalLast));
    Position := RegionEnd;
    LocalIndex := LocalLast + 1;
    RemoteIndex := RemoteLast + 1;
  end;
  if Length(Result.Hunks) > 0 then
  begin
    Result.Status := rsConflict;
    Exit;
  end;
  AppendRange(MergedLines, MergedCount, BaseLines, Position,
    Length(BaseLines));
  SetLength(MergedLines, MergedCount);
  Result.MergedText := JoinLines(MergedLines);
end;

function TTyReconciler.Cancel: TTyReconcileResult;
begin
  Result.Status := rsCancelled;
  Result.MergedText := '';
  Result.Hunks := nil;
end;

function TTyReconciler.NeedsReconciliation(ADocument: TTyDocument): Boolean;
begin
  Result := ADocument.Modified and ADocument.ExternallyChanged;
end;

procedure TTyReconciler.Commit(ADocument: TTyDocument;
  const AResult: TTyReconcileResult);
begin
  if AResult.Status <> rsMerged then
    raise ETyReconcileError.Create(
      'the reconciliation has no merged text to commit');
  ADocument.ReplaceText(AResult.MergedText);
  ADocument.SaveOverwritingExternalChanges;
end;

end.
