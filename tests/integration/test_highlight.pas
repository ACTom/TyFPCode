unit test_highlight;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, fpcunit, testregistry, ATSynEdit,
  ATSynEdit_LineParts, tyfpcode.core.lexer, tyfpcode.ui.theme,
  tyfpcode.ui.highlight, tyfpcode.core.settings, tyfpcode.mainform,
  test_support, test_mainform_support;

type
  THighlightTests = class(TTestCase)
  private
    FEditor: TATSynEdit;
    FHighlighter: TTyLexerHighlighter;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    function PartsOf(ALine: Integer): TATLineParts;
    function PartCount(const AParts: TATLineParts): Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ABeginIsColouredAsAKeyword;
    procedure EditingAnOpeningBraceRecolorsTheLinesBelow;
    procedure ALongLineStaysWithinTheAdapterLimit;
    procedure APascalFileIsColouredInTheWindow;
    procedure AnUnknownFileIsNotColoured;
    procedure SwitchingThemeRecoloursKeywords;
    procedure InsertedAndDeletedLinesTakeTheirThemeColours;
  end;

implementation

procedure THighlightTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FEditor := TATSynEdit.Create(nil);
  FHighlighter := TTyLexerHighlighter.Create(nil, LineLexerForFile('a.pas'));
  FEditor.AdapterForHilite := FHighlighter;
end;

procedure THighlightTests.TearDown;
begin
  FEditor.AdapterForHilite := nil;
  FreeAndNil(FHighlighter);
  FreeAndNil(FEditor);
  ApplyProductTheme(ptDark);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  inherited TearDown;
end;

function THighlightTests.PartsOf(ALine: Integer): TATLineParts;
var
  After: TColor;
begin
  Result := Default(TATLineParts);
  FEditor.DoCalcLineHiliteEx(ALine, Result, clWhite, After, False);
end;

function THighlightTests.PartCount(const AParts: TATLineParts): Integer;
begin
  Result := 0;
  while (Result < cMaxLineParts) and (AParts[Result].Len > 0) do
    Inc(Result);
end;

procedure THighlightTests.ABeginIsColouredAsAKeyword;
var
  Parts: TATLineParts;
begin
  FEditor.Text := 'begin x := 1; end;';
  Parts := PartsOf(0);
  AssertEquals('the first part starts the line', 0, Parts[0].Offset);
  AssertEquals('and covers begin', 5, Parts[0].Len);
  AssertEquals('in the keyword colour', ThemeTokenColor('--code-keyword'),
    Parts[0].ColorFont);
  AssertTrue('keywords are bold', (Parts[0].FontStyles and afsFontBold) <> 0);
end;

procedure THighlightTests.EditingAnOpeningBraceRecolorsTheLinesBelow;
var
  Parts: TATLineParts;
begin
  FEditor.Text := 'a'#10'b'#10'c';
  Parts := PartsOf(2);
  AssertEquals('c starts as code', ThemeTokenColor('--code-ink'), Parts[0].ColorFont);
  FEditor.Strings.Lines[0] := '{a';
  FEditor.DoEventChange(0);
  Parts := PartsOf(2);
  AssertEquals('an open brace above turns c into comment',
    ThemeTokenColor('--code-comment'), Parts[0].ColorFont);
end;

procedure THighlightTests.ALongLineStaysWithinTheAdapterLimit;
var
  Parts: TATLineParts;
  Count: Integer;
  Line: UnicodeString;
begin
  Line := '';
  while Length(Line) < 5000 do
    Line := Line + 'a ';
  FEditor.Text := Line;
  Parts := PartsOf(0);
  Count := PartCount(Parts);
  AssertTrue('the parts stay within the limit', Count <= cMaxLineParts);
  AssertEquals('and still reach the end of the line', Length(Line),
    Parts[Count - 1].Offset + Parts[Count - 1].Len);
end;

procedure THighlightTests.InsertedAndDeletedLinesTakeTheirThemeColours;
var
  Diff: TTyLexerHighlighter;
begin
  FEditor.AdapterForHilite := nil;
  Diff := TTyLexerHighlighter.Create(nil, LineLexerForFile('a.diff'));
  try
    FEditor.AdapterForHilite := Diff;
    FEditor.Text := '+added'#10'-removed';
    AssertEquals('an added line takes the inserted colour',
      ThemeTokenColor('--code-inserted'), PartsOf(0)[0].ColorFont);
    AssertEquals('a removed line takes the deleted colour',
      ThemeTokenColor('--code-deleted'), PartsOf(1)[0].ColorFont);
  finally
    FEditor.AdapterForHilite := nil;
    Diff.Free;
  end;
end;

procedure ShowOnly(AForm: TMainForm; const APath: string);
begin
  TAssert.AssertTrue(APath + ' is open',
    AForm.Controller.ActivateDocument(AForm.Controller.Documents.IndexOfPath(APath)));
  AForm.Poll;
end;

procedure THighlightTests.APascalFileIsColouredInTheWindow;
var
  Form: TMainForm;
  Directory: string;
begin
  Directory := CreateTestDirectory('tyfpcode-highlight-');
  WriteTestFile(Directory + 'unit1.pas', 'unit unit1;'#10'interface'#10'end.'#10);
  Form := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('the unit opens', Form.OpenDocument(Directory + 'unit1.pas'));
    ShowOnly(Form, Directory + 'unit1.pas');
    AssertTrue('its editor has a highlighter',
      (FindOwnedComponent(Form, 'CodeEditor') as TATSynEdit).AdapterForHilite is
      TTyLexerHighlighter);
  finally
    Form.Free;
  end;
end;

procedure THighlightTests.AnUnknownFileIsNotColoured;
var
  Form: TMainForm;
  Directory: string;
begin
  Directory := CreateTestDirectory('tyfpcode-highlight-');
  WriteTestFile(Directory + 'notes.txt', 'plain words'#10);
  Form := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('the note opens', Form.OpenDocument(Directory + 'notes.txt'));
    ShowOnly(Form, Directory + 'notes.txt');
    AssertNull('a file no lexer claims stays plain',
      (FindOwnedComponent(Form, 'CodeEditor') as TATSynEdit).AdapterForHilite);
  finally
    Form.Free;
  end;
end;

procedure THighlightTests.SwitchingThemeRecoloursKeywords;
var
  Form: TMainForm;
  Directory: string;
  Highlighter: TTyLexerHighlighter;
begin
  Directory := CreateTestDirectory('tyfpcode-highlight-');
  WriteTestFile(Directory + 'unit1.pas', 'unit unit1;'#10);
  Form := TQueuedTerminalMainForm.Create(nil);
  try
    AssertTrue('the unit opens', Form.OpenDocument(Directory + 'unit1.pas'));
    ShowOnly(Form, Directory + 'unit1.pas');
    Form.SelectTheme(ptLight);
    Highlighter := (FindOwnedComponent(Form, 'CodeEditor') as TATSynEdit).
      AdapterForHilite as TTyLexerHighlighter;
    AssertEquals('keywords take the light colour', TColor($FF0000),
      Highlighter.ColourOf(tkKeyword));
    Form.SelectTheme(ptDark);
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(THighlightTests);
end.
