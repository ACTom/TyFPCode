unit tyfpcode.build.diagnostics;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

type
  TCompilerDiagnosticSeverity =
    (cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal);

  TCompilerDiagnostic = record
    FileName: string;
    Line: Integer;
    Column: Integer;
    EndLine: Integer;
    EndColumn: Integer;
    Severity: TCompilerDiagnosticSeverity;
    MessageText: string;
    RawLine: string;
    Producer: string;
    Code: string;
  end;

  TCompilerDiagnosticParser = class
  public
    class function TryParse(const ALine: string;
      out ADiagnostic: TCompilerDiagnostic): Boolean; static;
  end;

  TGenericProblemMatcher = class
  private
    FPattern: string;
    FValid: Boolean;
    FErrorReason: string;
    FExpressionHandle: Pointer;
  public
    constructor Create(const APattern: string);
    destructor Destroy; override;
    function IsValid: Boolean;
    function ErrorReason: string;
    function TryMatch(const ALine: string;
      out ADiagnostic: TCompilerDiagnostic): Boolean;
  end;

  TBoundedMultilineMatcher = class
  private
    FMaxLines: Integer;
    FValid: Boolean;
    FErrorReason: string;
    FExpressionHandle: Pointer;
    FPending: Boolean;
    FCompleted: Boolean;
    FPendingLines: Integer;
    FPendingStamp: QWord;
    FPendingFile: string;
    FPendingLine: Integer;
    FPendingColumn: Integer;
    FPendingMessage: string;
    FPendingCode: string;
    FPendingRaw: string;
    function StartMatch(const ALine: string): Boolean;
    procedure FinishPending;
    procedure ClearCompleted;
  public
    constructor Create(const AStartPattern: string; AMaxLines: Integer);
    destructor Destroy; override;
    function IsValid: Boolean;
    function ErrorReason: string;
    function FeedLine(const ALine: string): Boolean;
    function TryTakeCompleted(out ADiagnostic: TCompilerDiagnostic): Boolean;
    function Flush: Boolean;
    function FlushIfStale(AMaxAgeMs: QWord): Boolean;
    function IsPending: Boolean;
    function PendingLines: Integer;
  end;

implementation

uses
  SysUtils, regexpr;

procedure ClearDiagnostic(out ADiagnostic: TCompilerDiagnostic);
begin
  ADiagnostic.FileName := '';
  ADiagnostic.Line := 0;
  ADiagnostic.Column := 0;
  ADiagnostic.EndLine := 0;
  ADiagnostic.EndColumn := 0;
  ADiagnostic.Severity := cdsHint;
  ADiagnostic.MessageText := '';
  ADiagnostic.RawLine := '';
  ADiagnostic.Producer := 'FPC';
  ADiagnostic.Code := '';
end;

function TrySeverityAt(const ALine: string; AStart: Integer;
  out ASeverity: TCompilerDiagnosticSeverity;
  out AMessageStart: Integer): Boolean;
const
  Names: array[TCompilerDiagnosticSeverity] of string =
    ('Hint: ', 'Note: ', 'Warning: ', 'Error: ', 'Fatal: ');
var
  Severity: TCompilerDiagnosticSeverity;
begin
  for Severity := Low(TCompilerDiagnosticSeverity) to
    High(TCompilerDiagnosticSeverity) do
    if Copy(ALine, AStart, Length(Names[Severity])) = Names[Severity] then
    begin
      ASeverity := Severity;
      AMessageStart := AStart + Length(Names[Severity]);
      Exit(True);
    end;
  Result := False;
end;

function TryPositiveInteger(const AText: string; out AValue: Integer): Boolean;
var
  I: Integer;
begin
  Result := AText <> '';
  if not Result then
    Exit;
  for I := 1 to Length(AText) do
    if not (AText[I] in ['0'..'9']) then
      Exit(False);
  Result := TryStrToInt(AText, AValue) and (AValue > 0);
end;

function MapColonSeverity(const AWord: string;
  out ASeverity: TCompilerDiagnosticSeverity): Boolean;
var
  Lower: string;
begin
  Lower := LowerCase(AWord);
  if Lower = 'error' then
  begin
    ASeverity := cdsError;
    Exit(True);
  end;
  if Lower = 'fatal' then
  begin
    ASeverity := cdsFatal;
    Exit(True);
  end;
  if Lower = 'warning' then
  begin
    ASeverity := cdsWarning;
    Exit(True);
  end;
  if Lower = 'note' then
  begin
    ASeverity := cdsNote;
    Exit(True);
  end;
  if Lower = 'hint' then
  begin
    ASeverity := cdsHint;
    Exit(True);
  end;
  Result := False;
end;

function IsLetterWord(const AText: string): Boolean;
var
  I: Integer;
begin
  Result := AText <> '';
  if not Result then
    Exit;
  for I := 1 to Length(AText) do
    if not (AText[I] in ['A'..'Z', 'a'..'z']) then
      Exit(False);
  Result := True;
end;

function SkipSpaces(const ALine: string; AStart: Integer): Integer;
begin
  Result := AStart;
  while (Result <= Length(ALine)) and (ALine[Result] = ' ') do
    Inc(Result);
end;

function ExtractLeadingCode(const AMessage: string): string;
var
  CloseAt: Integer;
  I: Integer;
begin
  Result := '';
  if (Length(AMessage) < 4) or (AMessage[1] <> '(') then
    Exit;
  CloseAt := 0;
  for I := 2 to Length(AMessage) do
    if AMessage[I] = ')' then
    begin
      CloseAt := I;
      Break;
    end
    else if not (AMessage[I] in ['0'..'9']) then
      Exit;
  if (CloseAt < 4) or (CloseAt + 1 > Length(AMessage)) or
    (AMessage[CloseAt + 1] <> ' ') then
    Exit;
  Result := Copy(AMessage, 2, CloseAt - 2);
end;

function TryColonParse(const ALine: string;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
var
  FirstColon, DigitEnd, AfterLineColon, ColumnEnd, AfterColumnColon: Integer;
  FileName, LineText, ColumnText, Rest, Trimmed, Word, MessageText: string;
  LineNumber, ColumnNumber, ColonAt, RestStart, MessageStart: Integer;
  Severity: TCompilerDiagnosticSeverity;
begin
  Result := False;
  for FirstColon := 1 to Length(ALine) do
  begin
    if ALine[FirstColon] <> ':' then
      Continue;
    DigitEnd := FirstColon + 1;
    while (DigitEnd <= Length(ALine)) and (ALine[DigitEnd] in ['0'..'9']) do
      Inc(DigitEnd);
    LineText := Copy(ALine, FirstColon + 1, DigitEnd - FirstColon - 1);
    if LineText = '' then
      Continue;
    if (DigitEnd > Length(ALine)) or (ALine[DigitEnd] <> ':') then
      Continue;
    if not TryPositiveInteger(LineText, LineNumber) then
      Exit(False);
    FileName := Copy(ALine, 1, FirstColon - 1);
    if FileName = '' then
      Continue;
    AfterLineColon := DigitEnd;
    ColumnEnd := AfterLineColon + 1;
    while (ColumnEnd <= Length(ALine)) and (ALine[ColumnEnd] in ['0'..'9']) do
      Inc(ColumnEnd);
    ColumnText := Copy(ALine, AfterLineColon + 1, ColumnEnd - AfterLineColon - 1);
    if (ColumnText <> '') and (ColumnEnd <= Length(ALine)) and
      (ALine[ColumnEnd] = ':') then
    begin
      if not TryPositiveInteger(ColumnText, ColumnNumber) then
        Exit(False);
      AfterColumnColon := ColumnEnd;
      RestStart := SkipSpaces(ALine, AfterColumnColon + 1);
      if RestStart > Length(ALine) then
        Exit(False);
      Rest := Copy(ALine, RestStart, MaxInt);
      ColonAt := Pos(':', Rest);
      if ColonAt > 0 then
      begin
        Word := Copy(Rest, 1, ColonAt - 1);
        if (Word <> '') and IsLetterWord(Trim(Word)) then
        begin
          if not MapColonSeverity(Trim(Word), Severity) then
            Exit(False);
          MessageStart := RestStart + ColonAt;
          MessageStart := SkipSpaces(ALine, MessageStart + 1);
          if MessageStart > Length(ALine) then
            Exit(False);
          MessageText := Copy(ALine, MessageStart, MaxInt);
          if MessageText = '' then
            Exit(False);
          ADiagnostic.FileName := FileName;
          ADiagnostic.Line := LineNumber;
          ADiagnostic.Column := ColumnNumber;
          ADiagnostic.EndLine := LineNumber;
          ADiagnostic.EndColumn := ColumnNumber;
          ADiagnostic.Severity := Severity;
          ADiagnostic.MessageText := MessageText;
          ADiagnostic.Code := ExtractLeadingCode(MessageText);
          ADiagnostic.RawLine := ALine;
          ADiagnostic.Producer := 'GCC';
          Exit(True);
        end;
        if (Length(Rest) >= Length('fatal error:')) and
          (LowerCase(Copy(Rest, 1, Length('fatal error:'))) = 'fatal error:') then
        begin
          MessageStart := RestStart + Length('fatal error:');
          MessageStart := SkipSpaces(ALine, MessageStart);
          if MessageStart > Length(ALine) then
            Exit(False);
          MessageText := Copy(ALine, MessageStart, MaxInt);
          if MessageText = '' then
            Exit(False);
          ADiagnostic.FileName := FileName;
          ADiagnostic.Line := LineNumber;
          ADiagnostic.Column := ColumnNumber;
          ADiagnostic.EndLine := LineNumber;
          ADiagnostic.EndColumn := ColumnNumber;
          ADiagnostic.Severity := cdsFatal;
          ADiagnostic.MessageText := MessageText;
          ADiagnostic.Code := ExtractLeadingCode(MessageText);
          ADiagnostic.RawLine := ALine;
          ADiagnostic.Producer := 'GCC';
          Exit(True);
        end;
      end
      else if (Length(Rest) >= Length('fatal error')) and
        (LowerCase(Copy(Rest, 1, Length('fatal error'))) = 'fatal error') then
      begin
        Trimmed := Trim(Copy(Rest, Length('fatal error') + 1, MaxInt));
        if (Trimmed <> '') and (Trimmed[1] = ':') then
        begin
          MessageStart := SkipSpaces(ALine, RestStart + Length('fatal error:'));
          if MessageStart > Length(ALine) then
            Exit(False);
          MessageText := Copy(ALine, MessageStart, MaxInt);
          if MessageText = '' then
            Exit(False);
          ADiagnostic.FileName := FileName;
          ADiagnostic.Line := LineNumber;
          ADiagnostic.Column := ColumnNumber;
          ADiagnostic.EndLine := LineNumber;
          ADiagnostic.EndColumn := ColumnNumber;
          ADiagnostic.Severity := cdsFatal;
          ADiagnostic.MessageText := MessageText;
          ADiagnostic.Code := ExtractLeadingCode(MessageText);
          ADiagnostic.RawLine := ALine;
          ADiagnostic.Producer := 'GCC';
          Exit(True);
        end;
      end;
      Trimmed := Trim(Rest);
      if Trimmed = '' then
        Exit(False);
      MessageText := Trimmed;
      if (ColonAt > 0) and IsLetterWord(Trim(Copy(Rest, 1, ColonAt - 1))) then
        Exit(False);
      ADiagnostic.FileName := FileName;
      ADiagnostic.Line := LineNumber;
      ADiagnostic.Column := ColumnNumber;
      ADiagnostic.EndLine := LineNumber;
      ADiagnostic.EndColumn := ColumnNumber;
      ADiagnostic.Severity := cdsError;
      ADiagnostic.MessageText := MessageText;
      ADiagnostic.Code := ExtractLeadingCode(MessageText);
      ADiagnostic.RawLine := ALine;
      ADiagnostic.Producer := 'Make';
      Exit(True);
    end;
    RestStart := SkipSpaces(ALine, AfterLineColon + 1);
    if RestStart > Length(ALine) then
      Exit(False);
    Rest := Copy(ALine, RestStart, MaxInt);
    ColonAt := Pos(':', Rest);
    if ColonAt > 0 then
    begin
      Word := Copy(Rest, 1, ColonAt - 1);
      if (Word <> '') and IsLetterWord(Trim(Word)) then
      begin
        if not MapColonSeverity(Trim(Word), Severity) then
          Exit(False);
        MessageStart := RestStart + ColonAt;
        MessageStart := SkipSpaces(ALine, MessageStart + 1);
        if MessageStart > Length(ALine) then
          Exit(False);
        MessageText := Copy(ALine, MessageStart, MaxInt);
        if MessageText = '' then
          Exit(False);
        ADiagnostic.FileName := FileName;
        ADiagnostic.Line := LineNumber;
        ADiagnostic.Column := 1;
        ADiagnostic.EndLine := LineNumber;
        ADiagnostic.EndColumn := 1;
        ADiagnostic.Severity := Severity;
        ADiagnostic.MessageText := MessageText;
        ADiagnostic.Code := ExtractLeadingCode(MessageText);
        ADiagnostic.RawLine := ALine;
        ADiagnostic.Producer := 'GCC';
        Exit(True);
      end;
      if (Length(Rest) >= Length('fatal error:')) and
        (LowerCase(Copy(Rest, 1, Length('fatal error:'))) = 'fatal error:') then
      begin
        MessageStart := RestStart + Length('fatal error:');
        MessageStart := SkipSpaces(ALine, MessageStart);
        if MessageStart > Length(ALine) then
          Exit(False);
        MessageText := Copy(ALine, MessageStart, MaxInt);
        if MessageText = '' then
          Exit(False);
        ADiagnostic.FileName := FileName;
        ADiagnostic.Line := LineNumber;
        ADiagnostic.Column := 1;
        ADiagnostic.EndLine := LineNumber;
        ADiagnostic.EndColumn := 1;
        ADiagnostic.Severity := cdsFatal;
        ADiagnostic.MessageText := MessageText;
        ADiagnostic.Code := ExtractLeadingCode(MessageText);
        ADiagnostic.RawLine := ALine;
        ADiagnostic.Producer := 'GCC';
        Exit(True);
      end;
    end;
    Trimmed := Trim(Rest);
    if Trimmed = '' then
      Exit(False);
    if (ColonAt > 0) and IsLetterWord(Trim(Copy(Rest, 1, ColonAt - 1))) then
      Exit(False);
    MessageText := Trimmed;
    ADiagnostic.FileName := FileName;
    ADiagnostic.Line := LineNumber;
    ADiagnostic.Column := 1;
    ADiagnostic.EndLine := LineNumber;
    ADiagnostic.EndColumn := 1;
    ADiagnostic.Severity := cdsError;
    ADiagnostic.MessageText := MessageText;
    ADiagnostic.Code := ExtractLeadingCode(MessageText);
    ADiagnostic.RawLine := ALine;
    ADiagnostic.Producer := 'Make';
    Exit(True);
  end;
end;

function TryHeapTrcParse(const ALine: string;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
var
  CommaAt, LineWordAt, DigitEnd, OfAt, FileStart: Integer;
  LineText, FileName, Trimmed: string;
  LineNumber: Integer;
begin
  Result := False;
  Trimmed := Trim(ALine);
  if Trimmed = '' then
    Exit;
  for CommaAt := 1 to Length(Trimmed) - 8 do
  begin
    if Trimmed[CommaAt] <> ',' then
      Continue;
    LineWordAt := SkipSpaces(Trimmed, CommaAt + 1);
    if Copy(Trimmed, LineWordAt, 5) <> 'line ' then
      Continue;
    DigitEnd := LineWordAt + 5;
    while (DigitEnd <= Length(Trimmed)) and
      (Trimmed[DigitEnd] in ['0'..'9']) do
      Inc(DigitEnd);
    LineText := Copy(Trimmed, LineWordAt + 5, DigitEnd - LineWordAt - 5);
    if LineText = '' then
      Continue;
    if not TryPositiveInteger(LineText, LineNumber) then
      Exit(False);
    OfAt := SkipSpaces(Trimmed, DigitEnd);
    if Copy(Trimmed, OfAt, 3) <> 'of ' then
      Continue;
    FileStart := SkipSpaces(Trimmed, OfAt + 3);
    if FileStart > Length(Trimmed) then
      Exit(False);
    FileName := Copy(Trimmed, FileStart, MaxInt);
    if FileName = '' then
      Exit(False);
    ADiagnostic.FileName := FileName;
    ADiagnostic.Line := LineNumber;
    ADiagnostic.Column := 1;
    ADiagnostic.EndLine := LineNumber;
    ADiagnostic.EndColumn := 1;
    ADiagnostic.Severity := cdsWarning;
    ADiagnostic.MessageText := Trimmed;
    ADiagnostic.Code := ExtractLeadingCode(Trimmed);
    ADiagnostic.RawLine := ALine;
    ADiagnostic.Producer := 'HeapTrc';
    Exit(True);
  end;
end;

class function TCompilerDiagnosticParser.TryParse(const ALine: string;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
var
  ClosePosition, OpenPosition, CommaPosition, MessageStart: Integer;
  LocationText, LineText, ColumnText, FileName, MessageText: string;
  LineNumber, ColumnNumber: Integer;
  Severity: TCompilerDiagnosticSeverity;
begin
  ClearDiagnostic(ADiagnostic);
  Result := False;
  for ClosePosition := 2 to Length(ALine) - 2 do
  begin
    if (ALine[ClosePosition] <> ')') or
      (ALine[ClosePosition + 1] <> ' ') then
      Continue;
    if not TrySeverityAt(ALine, ClosePosition + 2, Severity, MessageStart) then
      Continue;
    MessageText := Copy(ALine, MessageStart, MaxInt);
    if MessageText = '' then
      Continue;

    for OpenPosition := ClosePosition - 1 downto 2 do
      if ALine[OpenPosition] = '(' then
      begin
        LocationText := Copy(ALine, OpenPosition + 1,
          ClosePosition - OpenPosition - 1);
        CommaPosition := Pos(',', LocationText);
        if (CommaPosition = 0) or
          (Pos(',', Copy(LocationText, CommaPosition + 1, MaxInt)) > 0) then
          Continue;
        LineText := Copy(LocationText, 1, CommaPosition - 1);
        ColumnText := Copy(LocationText, CommaPosition + 1, MaxInt);
        if not TryPositiveInteger(LineText, LineNumber) or
          not TryPositiveInteger(ColumnText, ColumnNumber) then
          Continue;
        FileName := Copy(ALine, 1, OpenPosition - 1);
        if FileName = '' then
          Continue;

        ADiagnostic.FileName := FileName;
        ADiagnostic.Line := LineNumber;
        ADiagnostic.Column := ColumnNumber;
        ADiagnostic.EndLine := LineNumber;
        ADiagnostic.EndColumn := ColumnNumber;
        ADiagnostic.Severity := Severity;
        ADiagnostic.MessageText := MessageText;
        ADiagnostic.Code := ExtractLeadingCode(MessageText);
        ADiagnostic.RawLine := ALine;
        Exit(True);
      end;
  end;
  Result := TryColonParse(ALine, ADiagnostic);
  if not Result then
    Result := TryHeapTrcParse(ALine, ADiagnostic);
end;

constructor TGenericProblemMatcher.Create(const APattern: string);
var
  Expression: TRegExpr;
begin
  inherited Create;
  FPattern := APattern;
  FValid := False;
  FErrorReason := '';
  FExpressionHandle := nil;
  Expression := TRegExpr.Create;
  try
    Expression.Expression := APattern;
    Expression.Exec('');
    FValid := True;
    FExpressionHandle := Expression;
    Expression := nil;
  except
    on E: Exception do
    begin
      FErrorReason := 'Invalid regular expression: ' + APattern;
      if E.Message <> '' then
        FErrorReason := FErrorReason + ' (' + E.Message + ')';
    end;
  end;
  Expression.Free;
end;

destructor TGenericProblemMatcher.Destroy;
begin
  TRegExpr(FExpressionHandle).Free;
  inherited Destroy;
end;

function TGenericProblemMatcher.IsValid: Boolean;
begin
  Result := FValid;
end;

function TGenericProblemMatcher.ErrorReason: string;
begin
  Result := FErrorReason;
end;

function TGenericProblemMatcher.TryMatch(const ALine: string;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
var
  Expression: TRegExpr;
  FileName, LineText, ColumnText, MessageText: string;
  LineNumber, ColumnNumber: Integer;
begin
  ClearDiagnostic(ADiagnostic);
  Result := False;
  if not FValid then
    Exit;
  Expression := TRegExpr(FExpressionHandle);
  try
    if not Expression.Exec(ALine) then
      Exit;
  except
    Exit;
  end;
  if Expression.SubExprMatchCount < 3 then
    Exit;
  FileName := Expression.Match[1];
  LineText := Expression.Match[2];
  if Expression.SubExprMatchCount >= 4 then
  begin
    ColumnText := Expression.Match[3];
    MessageText := Expression.Match[4];
  end
  else
  begin
    ColumnText := '1';
    MessageText := Expression.Match[3];
  end;
  if FileName = '' then
    Exit;
  if not TryPositiveInteger(LineText, LineNumber) then
    Exit;
  if not TryPositiveInteger(ColumnText, ColumnNumber) then
    Exit;
  if MessageText = '' then
    Exit;
  ADiagnostic.FileName := FileName;
  ADiagnostic.Line := LineNumber;
  ADiagnostic.Column := ColumnNumber;
  ADiagnostic.EndLine := LineNumber;
  ADiagnostic.EndColumn := ColumnNumber;
  ADiagnostic.Severity := cdsError;
  ADiagnostic.MessageText := MessageText;
  ADiagnostic.Code := ExtractLeadingCode(MessageText);
  ADiagnostic.RawLine := ALine;
  ADiagnostic.Producer := 'Generic';
  Result := True;
end;

constructor TBoundedMultilineMatcher.Create(const AStartPattern: string;
  AMaxLines: Integer);
var
  Expression: TRegExpr;
begin
  inherited Create;
  FMaxLines := AMaxLines;
  FValid := False;
  FErrorReason := '';
  FExpressionHandle := nil;
  FPending := False;
  FCompleted := False;
  FPendingLines := 0;
  FPendingStamp := 0;
  FPendingFile := '';
  FPendingLine := 0;
  FPendingColumn := 0;
  FPendingMessage := '';
  FPendingCode := '';
  FPendingRaw := '';
  if AMaxLines <= 0 then
  begin
    FErrorReason := 'Invalid multiline bound: ' + IntToStr(AMaxLines);
    Exit;
  end;
  Expression := TRegExpr.Create;
  try
    Expression.Expression := AStartPattern;
    Expression.Exec('');
    FValid := True;
    FExpressionHandle := Expression;
    Expression := nil;
  except
    on E: Exception do
    begin
      FErrorReason := 'Invalid regular expression: ' + AStartPattern;
      if E.Message <> '' then
        FErrorReason := FErrorReason + ' (' + E.Message + ')';
    end;
  end;
  Expression.Free;
end;

destructor TBoundedMultilineMatcher.Destroy;
begin
  TRegExpr(FExpressionHandle).Free;
  inherited Destroy;
end;

function TBoundedMultilineMatcher.IsValid: Boolean;
begin
  Result := FValid;
end;

function TBoundedMultilineMatcher.ErrorReason: string;
begin
  Result := FErrorReason;
end;

function TBoundedMultilineMatcher.StartMatch(const ALine: string): Boolean;
var
  Expression: TRegExpr;
  FileName, LineText, ColumnText, MessageText: string;
  LineNumber, ColumnNumber: Integer;
begin
  Result := False;
  Expression := TRegExpr(FExpressionHandle);
  try
    if not Expression.Exec(ALine) then
      Exit;
  except
    Exit;
  end;
  if Expression.SubExprMatchCount < 3 then
    Exit;
  FileName := Expression.Match[1];
  LineText := Expression.Match[2];
  if Expression.SubExprMatchCount >= 4 then
  begin
    ColumnText := Expression.Match[3];
    MessageText := Expression.Match[4];
  end
  else
  begin
    ColumnText := '1';
    MessageText := Expression.Match[3];
  end;
  if FileName = '' then
    Exit;
  if not TryPositiveInteger(LineText, LineNumber) then
    Exit;
  if not TryPositiveInteger(ColumnText, ColumnNumber) then
    Exit;
  if MessageText = '' then
    Exit;
  FPending := True;
  FCompleted := False;
  FPendingLines := 1;
  FPendingStamp := GetTickCount64;
  FPendingFile := FileName;
  FPendingLine := LineNumber;
  FPendingColumn := ColumnNumber;
  FPendingMessage := MessageText;
  FPendingCode := ExtractLeadingCode(MessageText);
  FPendingRaw := ALine;
  Result := True;
end;

procedure TBoundedMultilineMatcher.FinishPending;
begin
  FPending := False;
  FCompleted := True;
  FPendingLines := 0;
end;

procedure TBoundedMultilineMatcher.ClearCompleted;
begin
  FCompleted := False;
  FPendingFile := '';
  FPendingLine := 0;
  FPendingColumn := 0;
  FPendingMessage := '';
  FPendingCode := '';
  FPendingRaw := '';
end;

function TBoundedMultilineMatcher.FeedLine(const ALine: string): Boolean;
var
  Continued: string;
begin
  Result := False;
  if not FValid then
    Exit;
  if not FPending then
    Exit(StartMatch(ALine));
  Continued := Trim(ALine);
  if Continued = '' then
  begin
    FinishPending;
    Exit(True);
  end;
  FPendingMessage := FPendingMessage + ' ' + Continued;
  Inc(FPendingLines);
  if FPendingLines >= FMaxLines then
    FinishPending;
  Result := True;
end;

function TBoundedMultilineMatcher.TryTakeCompleted(
  out ADiagnostic: TCompilerDiagnostic): Boolean;
begin
  ClearDiagnostic(ADiagnostic);
  Result := False;
  if FPending then
    Exit;
  if not FCompleted then
    Exit;
  if FPendingFile = '' then
    Exit;
  ADiagnostic.FileName := FPendingFile;
  ADiagnostic.Line := FPendingLine;
  ADiagnostic.Column := FPendingColumn;
  ADiagnostic.EndLine := FPendingLine;
  ADiagnostic.EndColumn := FPendingColumn;
  ADiagnostic.Severity := cdsError;
  ADiagnostic.MessageText := FPendingMessage;
  ADiagnostic.Code := FPendingCode;
  ADiagnostic.RawLine := FPendingRaw;
  ADiagnostic.Producer := 'Multiline';
  ClearCompleted;
  Result := True;
end;

function TBoundedMultilineMatcher.Flush: Boolean;
begin
  Result := False;
  if not FValid then
    Exit;
  if not FPending then
    Exit;
  FinishPending;
  Result := True;
end;

function TBoundedMultilineMatcher.FlushIfStale(AMaxAgeMs: QWord): Boolean;
begin
  Result := False;
  if not FValid then
    Exit;
  if not FPending then
    Exit;
  if GetTickCount64 - FPendingStamp >= AMaxAgeMs then
  begin
    FinishPending;
    Result := True;
  end;
end;

function TBoundedMultilineMatcher.IsPending: Boolean;
begin
  Result := FPending;
end;

function TBoundedMultilineMatcher.PendingLines: Integer;
begin
  Result := FPendingLines;
end;

end.
