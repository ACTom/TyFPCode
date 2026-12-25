unit test_window_support;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, tyfpcode.app.commandcenter, test_controller,
  test_design_support;

type
  TTyWaitFor = function: Boolean of object;

  TTyCommandWindowTestCase = class(TTyDesignWindowTestCase)
  private
    FDialogs: TFakeAppDialogs;
    FTaken: Boolean;
    FTrouble: string;
    procedure KeepTrouble(Sender: TObject; E: Exception);
    procedure UseDialogs;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
    procedure Restart; override;
    function Command(const AId: string): TTyCenterItem;
    function Editor: TATSynEdit;
    function EditorText: string;
    function MakeFile(const AName: string;
      const AText: RawByteString): string;
    function PickTitles: string;
    procedure Open(const AName: string; const AText: RawByteString);
    procedure Pick(const AId: string);
    procedure PollFor(const AWhat: string; ADone: TTyWaitFor);
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Put(ALine: Integer; AColumn: Integer = 1);
    procedure Run(const AId: string);
    procedure Picture(const AName: string);
    procedure PicturePicks(const AName: string);
    procedure ShowWindow(AWidth: Integer = 1100; AHeight: Integer = 700);
    property Dialogs: TFakeAppDialogs read FDialogs;
    property Taken: Boolean read FTaken;
  end;

const
  WindowWaitMs = QWord(60000);

implementation

uses
  Controls, Forms, tyfpcode.app.controller, tyfpcode.ui.theme, test_support;

procedure TTyCommandWindowTestCase.SetUp;
begin
  inherited SetUp;
  FTrouble := '';
  Application.OnException := @KeepTrouble;
  UseDialogs;
end;

procedure TTyCommandWindowTestCase.TearDown;
begin
  Application.OnException := nil;
  inherited TearDown;
  AssertEquals('no event of the window raises', '', FTrouble);
end;

procedure TTyCommandWindowTestCase.KeepTrouble(Sender: TObject;
  E: Exception);
var
  Index: Integer;
begin
  if FTrouble <> '' then
    Exit;
  FTrouble := E.ClassName + ': ' + E.Message + LineEnding +
    BackTraceStrFunc(ExceptAddr);
  for Index := 0 to ExceptFrameCount - 1 do
    FTrouble := FTrouble + LineEnding +
      BackTraceStrFunc(ExceptFrames[Index]);
end;

procedure TTyCommandWindowTestCase.Restart;
begin
  inherited Restart;
  UseDialogs;
end;

procedure TTyCommandWindowTestCase.UseDialogs;
begin
  FDialogs := TFakeAppDialogs.Create;
  Form.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
end;

function TTyCommandWindowTestCase.Command(const AId: string): TTyCenterItem;
begin
  Form.Commands.Refresh(AId);
  AssertTrue(AId + ' is a command', Form.Commands.TryFind(AId, Result));
end;

procedure TTyCommandWindowTestCase.Run(const AId: string);
var
  Item: TTyCenterItem;
begin
  Item := Command(AId);
  AssertTrue(AId + ' can run: ' + Item.Reason, Item.Enabled);
  AssertTrue(AId + ' runs', Form.Commands.Run(AId));
end;

procedure TTyCommandWindowTestCase.ShowWindow(AWidth, AHeight: Integer);
begin
  Form.SetBounds(0, 0, AWidth, AHeight);
  Form.Show;
  Application.ProcessMessages;
end;

procedure TTyCommandWindowTestCase.Picture(const AName: string);
var
  Theme: TTyProductTheme;
begin
  if not Form.Visible or
    (SysUtils.GetEnvironmentVariable('TYFPCODE_TEST_PICTURES') = '') then
    Exit;
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    Form.SelectTheme(Theme);
    Application.ProcessMessages;
    Sleep(150);
    Form.Poll;
    Application.ProcessMessages;
    KeepPicture(AName + '-' + ProductThemeName(Theme));
  end;
  Form.SelectTheme(ptDark);
end;

procedure TTyCommandWindowTestCase.PicturePicks(const AName: string);
var
  Theme: TTyProductTheme;
begin
  if not Form.Visible or
    (SysUtils.GetEnvironmentVariable('TYFPCODE_TEST_PICTURES') = '') then
    Exit;
  for Theme := Low(TTyProductTheme) to High(TTyProductTheme) do
  begin
    Form.SelectTheme(Theme);
    Form.Poll;
    Application.ProcessMessages;
    KeepPictureOf(GetParentForm(Form.FindComponent('QuickPickFrame') as
      TControl), AName + '-' + ProductThemeName(Theme));
  end;
  Form.SelectTheme(ptDark);
end;

function TTyCommandWindowTestCase.Editor: TATSynEdit;
begin
  Result := Form.FindComponent('CodeEditor') as TATSynEdit;
end;

function TTyCommandWindowTestCase.EditorText: string;
begin
  Result := StringReplace(UTF8Encode(Form.Controller.Document.Text), #13, '',
    [rfReplaceAll]);
end;

function TTyCommandWindowTestCase.MakeFile(const AName: string;
  const AText: RawByteString): string;
begin
  Result := Root + StringReplace(AName, '/', PathDelim, [rfReplaceAll]);
  ForceDirectories(ExtractFileDir(Result));
  WriteTestFile(Result, AText);
end;

procedure TTyCommandWindowTestCase.Open(const AName: string;
  const AText: RawByteString);
begin
  AssertTrue(AName + ' opens', Form.OpenDocument(MakeFile(AName, AText)));
  Form.Poll;
  Form.ActiveControl := Editor;
end;

procedure TTyCommandWindowTestCase.Press(AKey: Word; AShift: TShiftState);
var
  Pressed: Word;
begin
  Pressed := AKey;
  Form.OnKeyDown(Form, Pressed, AShift);
  FTaken := Pressed = 0;
end;

procedure TTyCommandWindowTestCase.Put(ALine, AColumn: Integer);
begin
  Editor.DoCaretSingle(AColumn - 1, ALine - 1);
end;

procedure TTyCommandWindowTestCase.Pick(const AId: string);
begin
  AssertTrue('the box is open', Form.QuickPickShowing);
  Form.InvokeQuickPickItemForTest(AId);
  Form.Poll;
end;

function TTyCommandWindowTestCase.PickTitles: string;
var
  Title: string;
begin
  Result := '';
  for Title in Form.QuickPickTitlesForTest do
    Result := Result + Title + '|';
end;

procedure TTyCommandWindowTestCase.PollFor(const AWhat: string;
  ADone: TTyWaitFor);
var
  Until_: QWord;
begin
  Until_ := GetTickCount64 + WindowWaitMs;
  repeat
    Form.Poll;
    Application.ProcessMessages;
    AssertEquals('no event of the window raises', '', FTrouble);
    if ADone() then
      Exit;
    Sleep(5);
  until GetTickCount64 > Until_;
  Fail(AWhat + ' did not happen');
end;

end.
