unit test_formunit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.formunit;

type
  TFormUnitTests = class(TTestCase)
  private
    FUnit: TTyFormUnit;
    procedure Use(const ALines: array of string;
      const ALineEnd: string = #13#10);
    procedure AssertLines(const AMessage: string;
      const ALines: array of string; const ALineEnd: string = #13#10);
    function Joined(const AParts: TStringArray): string;
  protected
    procedure TearDown; override;
  published
    procedure TheAncestorOfAClassIsRead;
    procedure AForwardDeclarationIsNotTheClass;
    procedure CommentsStringsAndDirectivesHideNothing;
    procedure UsedUnitsAreReadWithTheirDots;
    procedure AFieldGoesAfterTheLastField;
    procedure AFieldGoesUnderTheHeaderOfAnEmptyClass;
    procedure AFieldOpensAClassWrittenOnOneLine;
    procedure AFieldGoesBeforeMethodsAndSections;
    procedure ADeclaredFieldIsNotAddedAgain;
    procedure ARecordInTheClassDoesNotEndIt;
    procedure AFieldIsRemovedWithItsLine;
    procedure AFieldLeavesTheListItSharesALineWith;
    procedure AFieldInALaterSectionIsLeftAlone;
    procedure RenamingAFieldRenamesItsUses;
    procedure RenamingLeavesOtherObjectsMembersAlone;
    procedure AMethodIsDeclaredAndGetsABody;
    procedure ASecondMethodFollowsTheFirst;
    procedure ABodyGoesBeforeInitialization;
    procedure ANestedRoutineStaysInsideItsMethod;
    procedure AMethodIsFoundWithItsCaret;
    procedure MethodsThatFitAnEventAreListed;
    procedure AnEmptyMethodIsRemoved;
    procedure AMethodWithCodeIsKept;
    procedure AMethodWithACommentIsKept;
    procedure RenamingAMethodRenamesDeclarationAndBody;
    procedure AUnitJoinsTheUsesClause;
    procedure AUnitMakesTheUsesClause;
    procedure AUnitMovesUpFromTheImplementation;
    procedure AUsedUnitIsNotAddedAgain;
    procedure ALongUsesClauseWraps;
    procedure ALineCommentAfterTheLastUnitStays;
    procedure AUnitJoinsAProgram;
    procedure AProgramWithoutUsesGetsThem;
    procedure AFormIsCreatedByTheProgram;
    procedure TheFirstFormIsCreatedBeforeTheApplicationRuns;
    procedure ACreatedFormIsRenamed;
    procedure TheCreatedFormsAreReadAndPutInOrder;
    procedure ThePropertiesOfTheApplicationAreSet;
    procedure RenamingTheFormRenamesItsClassAndVariable;
    procedure UnixLineEndsAreKept;
    procedure AMissingClassSaysSo;
    procedure FieldsOfAFormAreListed;
    procedure AnEventDeclarationReadsLikeWrittenCode;
    procedure TyFPCodesOwnFormsAreUnderstood;
    procedure AHandlerComesAndGoesWithoutATrace;
    procedure AUnitIsRenamedInItsHeading;
  end;

implementation

uses
  test_support;

const
  Click = 'procedure(Sender: TObject)';

procedure TFormUnitTests.TearDown;
begin
  FreeAndNil(FUnit);
  inherited TearDown;
end;

procedure TFormUnitTests.Use(const ALines: array of string;
  const ALineEnd: string);
var
  Index: Integer;
  Text: string;
begin
  Text := '';
  for Index := 0 to High(ALines) do
    Text := Text + ALines[Index] + ALineEnd;
  FreeAndNil(FUnit);
  FUnit := TTyFormUnit.Create(UnicodeString(Text));
end;

procedure TFormUnitTests.AssertLines(const AMessage: string;
  const ALines: array of string; const ALineEnd: string);
var
  Index: Integer;
  Text: string;
begin
  Text := '';
  for Index := 0 to High(ALines) do
    Text := Text + ALines[Index] + ALineEnd;
  AssertEquals(AMessage, Text, string(FUnit.Text));
end;

function TFormUnitTests.Joined(const AParts: TStringArray): string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to High(AParts) do
  begin
    if Index > 0 then
      Result := Result + ' ';
    Result := Result + AParts[Index];
  end;
end;

procedure TFormUnitTests.TheAncestorOfAClassIsRead;
begin
  Use(['unit a;', 'interface', 'type', '  TOther = class', '  end;',
    '  TForm1 = class(Forms.TForm, IUnknown)', '  end;', 'implementation',
    'end.']);
  AssertEquals('the last part of a dotted name', 'TForm',
    FUnit.AncestorOf('tform1'));
  AssertEquals('a class without one descends from TObject', 'TObject',
    FUnit.AncestorOf('TOther'));
  AssertEquals('an unknown class has none', '', FUnit.AncestorOf('TForm2'));
end;

procedure TFormUnitTests.AForwardDeclarationIsNotTheClass;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class;',
    '  TFormClass = class of TForm1;', '  TForm1 = class(TTyForm)',
    '  end;', 'implementation', 'end.']);
  AssertEquals('TTyForm', FUnit.AncestorOf('TForm1'));
end;

procedure TFormUnitTests.CommentsStringsAndDirectivesHideNothing;
begin
  Use(['unit a;', 'interface', '{ TForm1 = class(TWrong) }',
    '(* TForm1 = class(TWrong) *)', '// TForm1 = class(TWrong)',
    'const', '  Text = ''TForm1 = class(TWrong) it''''s'';', 'type',
    '{$IFDEF WINDOWS}', '  TForm1 = {a} class {b} (TForm)', '  end;',
    '{$ENDIF}', 'implementation', 'end.']);
  AssertEquals('TForm', FUnit.AncestorOf('TForm1'));
end;

procedure TFormUnitTests.UsedUnitsAreReadWithTheirDots;
begin
  Use(['unit a;', 'interface', 'uses Classes, tyControls.Form,',
    '  Unit2 in ''..\unit2.pas'';', 'implementation', 'uses SysUtils;',
    'end.']);
  AssertEquals('Classes tyControls.Form Unit2 SysUtils',
    Joined(FUnit.UsedUnits));
end;

procedure TFormUnitTests.AFieldGoesAfterTheLastField;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Button1: TButton; // first', '    procedure FormCreate(Sender: TObject);',
    '  private', '  end;', 'implementation', 'end.']);
  AssertTrue(FUnit.AddField('TForm1', 'Edit1', 'TEdit'));
  AssertLines('after the last field and its comment', ['unit a;', 'interface',
    'type', '  TForm1 = class(TForm)', '    Button1: TButton; // first',
    '    Edit1: TEdit;', '    procedure FormCreate(Sender: TObject);',
    '  private', '  end;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.AFieldGoesUnderTheHeaderOfAnEmptyClass;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '  private', '    FCount: Integer;', '  end;', 'implementation', 'end.']);
  AssertTrue(FUnit.AddField('TForm1', 'Button1', 'TButton'));
  AssertLines('under the header, before private', ['unit a;', 'interface',
    'type', '  TForm1 = class(TForm)', '    Button1: TButton;', '  private',
    '    FCount: Integer;', '  end;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.AFieldOpensAClassWrittenOnOneLine;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm) end;',
    'implementation', 'end.']);
  AssertTrue(FUnit.AddField('TForm1', 'Button1', 'TButton'));
  AssertLines('the class gets lines of its own', ['unit a;', 'interface',
    'type', '  TForm1 = class(TForm)', '    Button1: TButton;', '  end;',
    'implementation', 'end.']);
end;

procedure TFormUnitTests.AFieldGoesBeforeMethodsAndSections;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure Go;', '  end;', 'implementation', 'end.']);
  AssertTrue(FUnit.AddField('TForm1', 'Button1', 'TButton'));
  AssertLines('fields come before methods', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Button1: TButton;', '    procedure Go;',
    '  end;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.ADeclaredFieldIsNotAddedAgain;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Button1, Button2: TButton;', '  end;', 'implementation', 'end.']);
  AssertTrue('it is there, which is what was asked',
    FUnit.AddField('TForm1', 'button2', 'TButton'));
  AssertLines('nothing changed', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Button1, Button2: TButton;', '  end;',
    'implementation', 'end.']);
end;

procedure TFormUnitTests.ARecordInTheClassDoesNotEndIt;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Place: record', '      X, Y: Integer;', '    end;',
    '    OnGo: procedure of object;', '  end;', 'implementation', 'end.']);
  AssertTrue(FUnit.AddField('TForm1', 'Button1', 'TButton'));
  AssertLines('after the last field', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Place: record', '      X, Y: Integer;',
    '    end;', '    OnGo: procedure of object;', '    Button1: TButton;',
    '  end;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.AFieldIsRemovedWithItsLine;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Button1: TButton; { go }', '    Edit1: TEdit;', '  end;',
    'implementation', 'end.']);
  AssertTrue(FUnit.RemoveField('TForm1', 'Button1'));
  AssertLines('with its comment', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Edit1: TEdit;', '  end;',
    'implementation', 'end.']);
end;

procedure TFormUnitTests.AFieldLeavesTheListItSharesALineWith;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    A, B, C: TButton;', '  end;', 'implementation', 'end.']);
  AssertTrue(FUnit.RemoveField('TForm1', 'A'));
  AssertTrue(FUnit.RemoveField('TForm1', 'C'));
  AssertLines('the others stay', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    B: TButton;', '  end;',
    'implementation', 'end.']);
end;

procedure TFormUnitTests.AFieldInALaterSectionIsLeftAlone;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '  private', '    Button1: TButton;', '  end;', 'implementation', 'end.']);
  AssertFalse('a private field is the user''s own',
    FUnit.RemoveField('TForm1', 'Button1'));
end;

procedure TFormUnitTests.RenamingAFieldRenamesItsUses;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Button1: TButton;', '    procedure Go;', '  end;', 'var',
    '  Form1: TForm1;', 'implementation', 'procedure TForm1.Go;', 'begin',
    '  Button1.Caption := ''Button1'';', '  Self.button1.Enabled := True;',
    '  Form1.Button1.Show; // Button1', 'end;', 'end.']);
  AssertTrue(FUnit.RenameField('TForm1', 'Button1', 'OkButton'));
  AssertLines('code follows, text and comments stay', ['unit a;', 'interface',
    'type', '  TForm1 = class(TForm)', '    OkButton: TButton;',
    '    procedure Go;', '  end;', 'var', '  Form1: TForm1;',
    'implementation', 'procedure TForm1.Go;', 'begin',
    '  OkButton.Caption := ''Button1'';', '  Self.OkButton.Enabled := True;',
    '  Form1.OkButton.Show; // Button1', 'end;', 'end.']);
end;

procedure TFormUnitTests.RenamingLeavesOtherObjectsMembersAlone;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Panel: TPanel;', '    procedure Go;', '  end;', 'implementation',
    'procedure TForm1.Go;', 'begin', '  Other.Panel := Panel;', 'end;',
    'end.']);
  AssertTrue(FUnit.RenameField('TForm1', 'Panel', 'Side'));
  AssertLines('only the form''s own', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Side: TPanel;', '    procedure Go;',
    '  end;', 'implementation', 'procedure TForm1.Go;', 'begin',
    '  Other.Panel := Side;', 'end;', 'end.']);
end;

procedure TFormUnitTests.AMethodIsDeclaredAndGetsABody;
var
  Column, Line: Integer;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Button1: TButton;', '  private', '  end;', 'implementation', '',
    '{$R *.lfm}', '', 'end.']);
  AssertTrue(FUnit.AddMethod('TForm1', 'Button1Click', Click));
  AssertLines('declared under the fields, written before the end', ['unit a;',
    'interface', 'type', '  TForm1 = class(TForm)', '    Button1: TButton;',
    '    procedure Button1Click(Sender: TObject);', '  private', '  end;',
    'implementation', '', '{$R *.lfm}', '',
    'procedure TForm1.Button1Click(Sender: TObject);', 'begin', '', 'end;',
    '', 'end.']);
  AssertTrue(FUnit.FindMethod('TForm1', 'Button1Click', Line, Column));
  AssertEquals('the caret goes to the empty line', 15, Line);
end;

procedure TFormUnitTests.ASecondMethodFollowsTheFirst;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A(Sender: TObject);', '  end;', 'implementation', '',
    'procedure TForm1.A(Sender: TObject);', 'begin', '  if True then', '  begin',
    '  end;', 'end;', '', 'procedure Helper;', 'begin', 'end;', '', 'end.']);
  AssertTrue(FUnit.AddMethod('TForm1', 'B', Click));
  AssertLines('after the class''s last method', ['unit a;', 'interface',
    'type', '  TForm1 = class(TForm)', '    procedure A(Sender: TObject);',
    '    procedure B(Sender: TObject);', '  end;', 'implementation', '',
    'procedure TForm1.A(Sender: TObject);', 'begin', '  if True then',
    '  begin', '  end;', 'end;', '', 'procedure TForm1.B(Sender: TObject);',
    'begin', '', 'end;', '', 'procedure Helper;', 'begin', 'end;', '',
    'end.']);
end;

procedure TFormUnitTests.ABodyGoesBeforeInitialization;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)', '  end;',
    'implementation', '', 'initialization', '  RegisterClass(TForm1);',
    'end.']);
  AssertTrue(FUnit.AddMethod('TForm1', 'FormCreate', Click));
  AssertLines('not into the start-up code', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    procedure FormCreate(Sender: TObject);',
    '  end;', 'implementation', '',
    'procedure TForm1.FormCreate(Sender: TObject);', 'begin', '', 'end;', '',
    'initialization', '  RegisterClass(TForm1);', 'end.']);
end;

procedure TFormUnitTests.ANestedRoutineStaysInsideItsMethod;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A(Sender: TObject);', '  end;', 'implementation', '',
    'procedure TForm1.A(Sender: TObject);', 'type', '  TGo = procedure;',
    '  procedure Inner;', '  begin', '    case 1 of', '      1: Exit;',
    '    end;', '  end;', 'var', '  R: record X: Integer; end;', 'begin',
    '  try', '    Inner;', '  finally', '  end;', 'end;', '', 'end.']);
  AssertTrue(FUnit.AddMethod('TForm1', 'B', Click));
  AssertTrue('after the whole method: ' + string(FUnit.Text),
    Pos('  finally' + #13#10 + '  end;' + #13#10 + 'end;' + #13#10 + #13#10 +
    'procedure TForm1.B(Sender: TObject);', string(FUnit.Text)) > 0);
end;

procedure TFormUnitTests.AMethodIsFoundWithItsCaret;
var
  Column, Line: Integer;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A(Sender: TObject);', '  end;', 'implementation',
    'procedure TForm1.A(Sender: TObject);', 'var', '  N: Integer;', 'begin',
    '  N := 1;', 'end;', 'end.']);
  AssertTrue(FUnit.FindMethod('TForm1', 'a', Line, Column));
  AssertEquals('the first line of its code', 12, Line);
  AssertEquals('at its first character', 3, Column);
  AssertFalse(FUnit.FindMethod('TForm1', 'B', Line, Column));
end;

procedure TFormUnitTests.MethodsThatFitAnEventAreListed;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A(Sender: TObject);',
    '    procedure Down(Sender: TObject; Button: TMouseButton; Shift:' +
    ' TShiftState; X, Y: Integer);',
    '    procedure Keys(Sender: TObject; var Key: Word; Shift: TShiftState);',
    '    function Ask(Sender: TObject): Boolean;', '    procedure B(AItem: TObject);',
    '  private', '    procedure C(Sender: TObject);', '  published',
    '    procedure D(Sender: TObject);', '  end;', 'implementation', 'end.']);
  AssertEquals('parameters by type, names do not matter, private does not count',
    'A B D', Joined(FUnit.FittingMethods('TForm1', Click)));
  AssertEquals('LongInt is Integer', 'Down', Joined(FUnit.FittingMethods(
    'TForm1', 'procedure(Sender: TObject; Button: TMouseButton; Shift: ' +
    'TShiftState; X: LongInt; Y: LongInt)')));
  AssertEquals('a var parameter is another type', '', Joined(
    FUnit.FittingMethods('TForm1',
    'procedure(Sender: TObject; Key: Word; Shift: TShiftState)')));
end;

procedure TFormUnitTests.AnEmptyMethodIsRemoved;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    Button1: TButton;', '    procedure Button1Click(Sender: TObject);',
    '  end;', 'implementation', '',
    'procedure TForm1.Button1Click(Sender: TObject);', 'begin', '', 'end;',
    '', 'end.']);
  AssertTrue(FUnit.RemoveEmptyMethod('TForm1', 'Button1Click'));
  AssertLines('declaration and body go', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Button1: TButton;', '  end;',
    'implementation', '', 'end.']);
end;

procedure TFormUnitTests.AMethodWithCodeIsKept;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A(Sender: TObject);', '  end;', 'implementation',
    'procedure TForm1.A(Sender: TObject);', 'begin', '  Close;', 'end;',
    'end.']);
  AssertFalse(FUnit.RemoveEmptyMethod('TForm1', 'A'));
end;

procedure TFormUnitTests.AMethodWithACommentIsKept;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A(Sender: TObject);', '  end;', 'implementation',
    'procedure TForm1.A(Sender: TObject);', 'begin', '  // later', 'end;',
    'end.']);
  AssertFalse('a note is work too', FUnit.RemoveEmptyMethod('TForm1', 'A'));
end;

procedure TFormUnitTests.RenamingAMethodRenamesDeclarationAndBody;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure Button1Click(Sender: TObject);', '  end;',
    'implementation', 'procedure TForm1.Button1Click(Sender: TObject);',
    'begin', '  Button1Click(nil);', 'end;', 'end.']);
  AssertTrue(FUnit.RenameMethod('TForm1', 'Button1Click', 'OkClick'));
  AssertLines('and its calls', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    procedure OkClick(Sender: TObject);',
    '  end;', 'implementation', 'procedure TForm1.OkClick(Sender: TObject);',
    'begin', '  OkClick(nil);', 'end;', 'end.']);
end;

procedure TFormUnitTests.AUnitJoinsTheUsesClause;
begin
  Use(['unit a;', 'interface', 'uses', '  Classes, SysUtils;',
    'implementation', 'end.']);
  AssertTrue(FUnit.AddUnit('StdCtrls'));
  AssertLines('at its end', ['unit a;', 'interface', 'uses',
    '  Classes, SysUtils, StdCtrls;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.AUnitMakesTheUsesClause;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)', '  end;',
    'implementation', 'end.']);
  AssertTrue(FUnit.AddUnit('Forms'));
  AssertLines('under interface', ['unit a;', 'interface', '', 'uses',
    '  Forms;', '', 'type', '  TForm1 = class(TForm)', '  end;',
    'implementation', 'end.']);
end;

procedure TFormUnitTests.AUnitMovesUpFromTheImplementation;
begin
  Use(['unit a;', 'interface', 'uses', '  Classes;', 'implementation',
    'uses', '  StdCtrls, SysUtils;', 'end.']);
  AssertTrue(FUnit.AddUnit('stdctrls'));
  AssertLines('a unit may be named once', ['unit a;', 'interface', 'uses',
    '  Classes, stdctrls;', 'implementation', 'uses', '  SysUtils;', 'end.']);
  AssertTrue(FUnit.AddUnit('SysUtils'));
  AssertLines('and an empty clause goes', ['unit a;', 'interface', 'uses',
    '  Classes, stdctrls, SysUtils;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.AUsedUnitIsNotAddedAgain;
begin
  Use(['unit a;', 'interface', 'uses', '  Classes, tyControls.Form;',
    'implementation', 'end.']);
  AssertTrue(FUnit.AddUnit('tycontrols.form'));
  AssertLines('nothing changed', ['unit a;', 'interface', 'uses',
    '  Classes, tyControls.Form;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.ALongUsesClauseWraps;
begin
  Use(['unit a;', 'interface', 'uses',
    '  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;',
    'implementation', 'end.']);
  AssertTrue(FUnit.AddUnit('ComCtrls'));
  AssertLines('on a new line past 80 columns', ['unit a;', 'interface', 'uses',
    '  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,',
    '  ComCtrls;', 'implementation', 'end.']);
end;

procedure TFormUnitTests.ALineCommentAfterTheLastUnitStays;
begin
  Use(['unit a;', 'interface', 'uses', '  Classes, // lists',
    '  SysUtils // text', '  ;', 'implementation', 'end.']);
  AssertTrue(FUnit.AddUnit('Forms'));
  AssertLines('the unit is no part of the comment', ['unit a;', 'interface',
    'uses', '  Classes, // lists', '  SysUtils, Forms // text', '  ;',
    'implementation', 'end.']);
end;

procedure TFormUnitTests.AUnitJoinsAProgram;
begin
  Use(['program demo;', '', '{$mode objfpc}{$H+}', '', 'uses',
    '  {$IFDEF UNIX}', '  cthreads,', '  {$ENDIF}',
    '  Interfaces, // this includes the LCL widgetset', '  Forms, Unit1',
    '  { you can add units after this };', '', 'begin', 'end.']);
  AssertTrue(FUnit.AddProgramUnit('Unit2'));
  AssertTrue('once', FUnit.AddProgramUnit('unit2'));
  AssertLines('where Lazarus puts it', ['program demo;', '',
    '{$mode objfpc}{$H+}', '', 'uses', '  {$IFDEF UNIX}', '  cthreads,',
    '  {$ENDIF}', '  Interfaces, // this includes the LCL widgetset',
    '  Forms, Unit1, Unit2', '  { you can add units after this };', '',
    'begin', 'end.']);
  Use(['program demo;', 'uses', '  Forms{$IFDEF X}, Extra{$ENDIF};', 'begin',
    'end.']);
  AssertTrue(FUnit.AddProgramUnit('Unit2'));
  AssertLines('outside what is compiled on a condition', ['program demo;',
    'uses', '  Forms{$IFDEF X}, Extra{$ENDIF}, Unit2;', 'begin', 'end.']);
  Use(['unit a;', 'interface', 'implementation', 'end.']);
  AssertFalse('a unit is no program', FUnit.AddProgramUnit('Unit2'));
end;

procedure TFormUnitTests.AProgramWithoutUsesGetsThem;
begin
  Use(['program demo;', 'begin', 'end.']);
  AssertTrue(FUnit.AddProgramUnit('Unit2'));
  AssertLines('under its heading', ['program demo;', '', 'uses', '  Unit2;',
    'begin', 'end.']);
end;

procedure TFormUnitTests.AFormIsCreatedByTheProgram;
begin
  Use(['program demo;', 'uses Forms, Unit1;', 'begin',
    '  Application.Initialize;',
    '  Application.CreateForm(TForm1, Form1);', '  Application.Run;',
    'end.']);
  AssertTrue(FUnit.AddCreateForm('TForm2', 'Form2'));
  AssertTrue('once', FUnit.AddCreateForm('TForm2', 'Form2'));
  AssertLines('after the others', ['program demo;', 'uses Forms, Unit1;',
    'begin', '  Application.Initialize;',
    '  Application.CreateForm(TForm1, Form1);',
    '  Application.CreateForm(TForm2, Form2);', '  Application.Run;',
    'end.']);
end;

procedure TFormUnitTests.TheFirstFormIsCreatedBeforeTheApplicationRuns;
begin
  Use(['program demo;', 'uses Forms;', 'begin', '  Application.Initialize;',
    '  Application.Run;', 'end.']);
  AssertTrue(FUnit.AddCreateForm('TForm1', 'Form1'));
  AssertLines('there', ['program demo;', 'uses Forms;', 'begin',
    '  Application.Initialize;', '  Application.CreateForm(TForm1, Form1);',
    '  Application.Run;', 'end.']);
  Use(['program demo;', 'begin', 'end.']);
  AssertFalse('a program without an application',
    FUnit.AddCreateForm('TForm1', 'Form1'));
  AssertEquals('the program does not run the application, so Form1 is not ' +
    'created at its start.', FUnit.Problem);
end;

procedure TFormUnitTests.ACreatedFormIsRenamed;
begin
  Use(['program demo;', 'uses Forms, Form1;', 'begin',
    '  Application.CreateForm(Form1.TForm1, Form1.Form1);',
    '  Application.Run;', 'end.']);
  AssertTrue(FUnit.RenameCreatedForm('Form1', 'MainForm'));
  AssertLines('and its unit keeps its name', ['program demo;',
    'uses Forms, Form1;', 'begin',
    '  Application.CreateForm(Form1.TMainForm, Form1.MainForm);',
    '  Application.Run;', 'end.']);
  AssertFalse('nothing of that name', FUnit.RenameCreatedForm('Form1', 'A'));
end;

procedure TFormUnitTests.TheCreatedFormsAreReadAndPutInOrder;

  function Form(const AName: string): TTyCreatedForm;
  begin
    Result.Name := AName;
    Result.ClassText := 'T' + AName;
  end;

begin
  Use(['program demo;', 'begin', '  Application.Initialize;',
    '  Application.CreateForm(TA, A);', '  // the second one',
    '  Application.CreateForm(TB, B);', '  Application.Run;', 'end.']);
  AssertEquals(2, Length(FUnit.CreatedForms));
  AssertEquals('B', FUnit.CreatedForms[1].Name);
  AssertEquals('TB', FUnit.CreatedForms[1].ClassText);
  AssertTrue(FUnit.SetCreatedForms([Form('B'), Form('C'), Form('A')]));
  AssertLines('in the new order', ['program demo;', 'begin',
    '  Application.Initialize;', '  Application.CreateForm(TB, B);',
    '  // the second one', '  Application.CreateForm(TC, C);',
    '  Application.CreateForm(TA, A);', '  Application.Run;', 'end.']);
  AssertTrue(FUnit.SetCreatedForms([Form('C')]));
  AssertLines('without the others', ['program demo;', 'begin',
    '  Application.Initialize;', '  // the second one',
    '  Application.CreateForm(TC, C);', '  Application.Run;', 'end.']);
end;

procedure TFormUnitTests.ThePropertiesOfTheApplicationAreSet;
begin
  Use(['program demo;', 'begin', '  Application.Scaled := False;',
    '  Application.Initialize;', '  Application.Run;', 'end.']);
  AssertTrue(FUnit.SetApplicationValue('Title', '''It''''s'''));
  AssertTrue(FUnit.SetApplicationValue('Scaled', 'True'));
  AssertLines('one is added, the other changed', ['program demo;', 'begin',
    '  Application.Scaled := True;', '  Application.Title:=''It''''s'';',
    '  Application.Initialize;', '  Application.Run;', 'end.']);
  AssertTrue(FUnit.SetApplicationValue('Title', ''));
  AssertTrue('taking out what is not there', FUnit.SetApplicationValue(
    'Title', ''));
  AssertLines('taken out', ['program demo;', 'begin',
    '  Application.Scaled := True;', '  Application.Initialize;',
    '  Application.Run;', 'end.']);
  Use(['program demo;', 'begin', 'end.']);
  AssertFalse(FUnit.SetApplicationValue('Title', '''a'''));
end;

procedure TFormUnitTests.RenamingTheFormRenamesItsClassAndVariable;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    procedure A;', '  end;', 'var', '  Form1: TForm1;', 'implementation',
    'procedure TForm1.A;', 'begin', '  Form1.Show;', 'end;', 'end.']);
  AssertTrue(FUnit.RenameForm('Form1', 'MainForm'));
  AssertLines('everywhere', ['unit a;', 'interface', 'type',
    '  TMainForm = class(TForm)', '    procedure A;', '  end;', 'var',
    '  MainForm: TMainForm;', 'implementation', 'procedure TMainForm.A;',
    'begin', '  MainForm.Show;', 'end;', 'end.']);
end;

procedure TFormUnitTests.UnixLineEndsAreKept;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)', '  end;',
    'implementation', '', 'end.'], #10);
  AssertTrue(FUnit.AddField('TForm1', 'Button1', 'TButton'));
  AssertTrue(FUnit.AddMethod('TForm1', 'Go', Click));
  AssertLines('no carriage return comes in', ['unit a;', 'interface', 'type',
    '  TForm1 = class(TForm)', '    Button1: TButton;',
    '    procedure Go(Sender: TObject);', '  end;', 'implementation', '',
    'procedure TForm1.Go(Sender: TObject);', 'begin', '', 'end;', '', 'end.'],
    #10);
end;

procedure TFormUnitTests.AMissingClassSaysSo;
begin
  Use(['unit a;', 'interface', 'implementation', 'end.']);
  AssertFalse(FUnit.AddField('TForm1', 'Button1', 'TButton'));
  AssertEquals('the unit declares no class TForm1.', FUnit.Problem);
end;

procedure TFormUnitTests.FieldsOfAFormAreListed;
begin
  Use(['unit a;', 'interface', 'type', '  TForm1 = class(TForm)',
    '    A, B: TButton;', '    C: Buttons.TBitBtn;', '  private',
    '    D: TEdit;', '  end;', 'implementation', 'end.']);
  AssertEquals('A B C', Joined(FUnit.FieldNames('TForm1')));
end;

procedure TFormUnitTests.AnEventDeclarationReadsLikeWrittenCode;
begin
  AssertEquals('(Sender: TObject; Button: TMouseButton; Shift: TShiftState; ' +
    'X, Y: Integer)', EventParameters('procedure(Sender: TObject; ' +
    'Button: TMouseButton; Shift: TShiftState; X: LongInt; Y: LongInt)'));
  AssertEquals('(Sender: TObject; var Key: Word)', EventParameters(
    'procedure(Sender: TObject; var Key: Word)'));
  AssertEquals('(const AText: string): Boolean', EventParameters(
    'function(const AText: AnsiString): Boolean'));
  AssertEquals('', EventParameters('procedure'));
end;

procedure FindForms(const AFolder: string; AFound: TStrings);
var
  Search: TSearchRec;
begin
  if FindFirst(AFolder + '*.lfm', faAnyFile, Search) = 0 then
    repeat
      AFound.Add(AFolder + ChangeFileExt(Search.Name, '.pas'));
    until FindNext(Search) <> 0;
  SysUtils.FindClose(Search);
end;

procedure TFormUnitTests.TyFPCodesOwnFormsAreUnderstood;
var
  Cut, Index, Line: Integer;
  Declared: string;
  FormClass, Head: string;
  Forms, Lines: TStringList;
begin
  Forms := TStringList.Create;
  Lines := TStringList.Create;
  try
    FindForms(RepositoryRoot + 'ide' + PathDelim, Forms);
    FindForms(RepositoryRoot + 'src' + PathDelim + 'ui' + PathDelim, Forms);
    AssertTrue('there are forms to read', Forms.Count > 20);
    for Index := 0 to Forms.Count - 1 do
    begin
      FreeAndNil(FUnit);
      FUnit := TTyFormUnit.Create(UTF8Decode(ReadTestFile(Forms[Index])));
      Lines.LoadFromFile(ChangeFileExt(Forms[Index], '.lfm'));
      FormClass := Trim(Copy(Lines[0], Pos(':', Lines[0]) + 1, MaxInt));
      AssertTrue(Forms[Index] + ' declares ' + FormClass,
        FUnit.AncestorOf(FormClass) <> '');
      Declared := ' ' + LowerCase(Joined(FUnit.FieldNames(FormClass))) + ' ';
      for Line := 1 to Lines.Count - 1 do
      begin
        Head := Trim(Lines[Line]);
        if Copy(Head, 1, 7) <> 'object ' then
          Continue;
        Cut := Pos(':', Head);
        AssertTrue(Forms[Index] + ' has a field for ' + Head,
          Pos(' ' + LowerCase(Copy(Head, 8, Cut - 8)) + ' ', Declared) > 0);
      end;
    end;
  finally
    Lines.Free;
    Forms.Free;
  end;
end;

procedure TFormUnitTests.AUnitIsRenamedInItsHeading;
var
  Source: TTyFormUnit;
begin
  Source := TTyFormUnit.Create('{ unit no; }'#10'unit  Old.Part ;'#10 +
    'interface'#10'end.'#10);
  try
    AssertEquals('Old.Part', Source.UnitHeading);
    AssertTrue(Source.SetUnitHeading('Fresh'));
    AssertEquals('{ unit no; }'#10'unit  Fresh ;'#10'interface'#10'end.'#10,
      UTF8Encode(Source.Text));
  finally
    Source.Free;
  end;
  Source := TTyFormUnit.Create('program p; begin end.');
  try
    AssertEquals('a program is no unit', '', Source.UnitHeading);
    AssertFalse(Source.SetUnitHeading('Fresh'));
  finally
    Source.Free;
  end;
end;

procedure TFormUnitTests.AHandlerComesAndGoesWithoutATrace;
var
  Before: string;
  Column, Line: Integer;
  Started: QWord;
begin
  Before := ReadTestFile(RepositoryRoot + 'ide' + PathDelim +
    'tyfpcode.mainform.pas');
  FUnit := TTyFormUnit.Create(UTF8Decode(Before));
  Started := GetTickCount64;
  AssertTrue(FUnit.Problem, FUnit.AddMethod('TMainForm', 'ProbeClick', Click));
  AssertTrue(FUnit.FindMethod('TMainForm', 'ProbeClick', Line, Column));
  AssertTrue(FUnit.Problem, FUnit.RemoveEmptyMethod('TMainForm',
    'ProbeClick'));
  AssertTrue('three edits of a 13,000-line unit take ' +
    IntToStr(GetTickCount64 - Started) + ' ms',
    GetTickCount64 - Started < 1000);
  AssertTrue('the text is what it was', UTF8Encode(FUnit.Text) = Before);
end;

initialization
  RegisterTest(TFormUnitTests);
end.
