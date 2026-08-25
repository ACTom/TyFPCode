unit test_diagnostics;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry,
  tyfpcode.build.diagnostics;

type
  TDiagnosticTests = class(TTestCase)
  private
    procedure AssertDiagnostic(const ALine, AFileName: string;
      ALineNumber, AColumn: Integer; ASeverity: TCompilerDiagnosticSeverity;
      const AMessage: string);
  published
    procedure ParsesFatalDiagnosticLiterally;
    procedure ParsesWarningDiagnosticLiterally;
    procedure ParsesNoteDiagnosticLiterally;
    procedure RejectsCompilerBannerLiterally;
    procedure MapsHintAndErrorSeverities;
    procedure ParsesWindowsPathWithSpacesAndParentheses;
    procedure RejectsMalformedAndNonPositiveLocations;
  end;

implementation

procedure TDiagnosticTests.AssertDiagnostic(const ALine, AFileName: string;
  ALineNumber, AColumn: Integer; ASeverity: TCompilerDiagnosticSeverity;
  const AMessage: string);
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue('parse diagnostic: ' + ALine,
    TCompilerDiagnosticParser.TryParse(ALine, Diagnostic));
  AssertEquals(AFileName, Diagnostic.FileName);
  AssertEquals(ALineNumber, Diagnostic.Line);
  AssertEquals(AColumn, Diagnostic.Column);
  AssertEquals(Ord(ASeverity), Ord(Diagnostic.Severity));
  AssertEquals(AMessage, Diagnostic.MessageText);
  AssertEquals(ALine, Diagnostic.RawLine);
end;

procedure TDiagnosticTests.ParsesFatalDiagnosticLiterally;
const
  LineText = 'hello.lpr(3,2) Fatal: Syntax error, BEGIN expected but identifier WRITELN found';
begin
  AssertDiagnostic(LineText, 'hello.lpr', 3, 2, cdsFatal,
    'Syntax error, BEGIN expected but identifier WRITELN found');
end;

procedure TDiagnosticTests.ParsesWarningDiagnosticLiterally;
const
  LineText = 'unit1.pas(8,4) Warning: Symbol "OldApi" is deprecated';
begin
  AssertDiagnostic(LineText, 'unit1.pas', 8, 4, cdsWarning,
    'Symbol "OldApi" is deprecated');
end;

procedure TDiagnosticTests.ParsesNoteDiagnosticLiterally;
const
  LineText = 'main.pas(10,1) Note: Local variable "X" is assigned but never used';
begin
  AssertDiagnostic(LineText, 'main.pas', 10, 1, cdsNote,
    'Local variable "X" is assigned but never used');
end;

procedure TDiagnosticTests.RejectsCompilerBannerLiterally;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'Free Pascal Compiler version 3.2.2', Diagnostic));
end;

procedure TDiagnosticTests.MapsHintAndErrorSeverities;
begin
  AssertDiagnostic('u.pas(1,2) Hint: Inline candidate', 'u.pas', 1, 2,
    cdsHint, 'Inline candidate');
  AssertDiagnostic('u.pas(2,3) Error: Identifier not found', 'u.pas', 2, 3,
    cdsError, 'Identifier not found');
end;

procedure TDiagnosticTests.ParsesWindowsPathWithSpacesAndParentheses;
const
  LineText = 'C:\Work Files\pkg(test)\my unit(legacy).pas(27,6) Warning: keep (this) text';
begin
  AssertDiagnostic(LineText,
    'C:\Work Files\pkg(test)\my unit(legacy).pas', 27, 6, cdsWarning,
    'keep (this) text');
end;

procedure TDiagnosticTests.RejectsMalformedAndNonPositiveLocations;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(0,1) Error: zero line', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(1,0) Error: zero column', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(x,1) Error: bad line', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(1,1) Unknown: bad severity', Diagnostic));
end;

initialization
  RegisterTest(TDiagnosticTests);

end.
