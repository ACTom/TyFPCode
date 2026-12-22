unit test_designer;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, fpcunit, testregistry, test_controller,
  test_fakedesigner_support, tyfpcode.core.process,
  tyfpcode.design.protocol, tyfpcode.design.details,
  tyfpcode.design.layout, tyfpcode.app.designer,
  tyfpcode.app.projectunits;

type
  TMemoryDesignDocuments = class(TInterfacedObject, ITyDesignerDocuments)
  private
    FDone: TStringList;
    FFrames: TTyProjectForms;
    FPackages: TStringList;
    FTexts: TStringList;
    FUndone: TStringList;
    FVersions: TStringList;
    FWrites: TStringList;
    procedure Put(const APath, AText: string);
  public
    constructor Create;
    destructor Destroy; override;
    function Version(const APath: string): QWord;
    function Read(const APath: string; out AText: string): Boolean;
    procedure Write(const APath, AText: string);
    function CanUndo(const APath: string): Boolean;
    function CanRedo(const APath: string): Boolean;
    procedure Undo(const APath: string);
    procedure Redo(const APath: string);
    function Folders(const APath: string): TStringArray;
    function LazarusFolder: string;
    function Frames(const AUnitPath: string): TTyProjectForms;
    procedure NeedPackage(const AUnitPath, AName, AComponentUnit: string);
    function UnitOfType(const AType, AComponentUnit,
      APackage: string): string;
    procedure TypeText(const APath, AText: string);
    function TextOf(const APath: string): string;
    property Packages: TStringList read FPackages;
    property Writes: TStringList read FWrites;
  end;

  TDesignerTests = class(TTestCase)
  private
    FCopied: string;
    FDesigner: TTyDesigner;
    FDocuments: TMemoryDesignDocuments;
    FDocumentsRef: ITyDesignerDocuments;
    FFactory: TFakeProcessFactory;
    FFactoryRef: ITyProcessFactory;
    FHost: TTyFakeDesignerHost;
    FParts: TTyDesignerParts;
    FPlace: string;
    function NextOf(AVerb: TTyDesignerVerb): TTyDesignerRequest;
    function NothingAsked(AVerb: TTyDesignerVerb): Boolean;
    procedure AnswerChange(const ARequest: TTyDesignerRequest;
      const ALfm: string; const ALabel: string = 'Change';
      const ASelection: string = '');
    procedure HandleCopied(Sender: TObject; const AText: string);
    procedure HandleParts(Sender: TObject; AParts: TTyDesignerParts);
    procedure HandlePlace(Sender: TObject; const APath: string; ALine,
      AColumn: Integer);
    procedure SelectButtonWithHandler;
    procedure Settle;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningAsksForTheFormThePictureAndTheRows;
    procedure ARefusedFormSaysWhyAndNamesTheClass;
    procedure AReferenceNobodyFoundMakesItReadOnly;
    procedure AChangeIsWrittenIntoTheDocument;
    procedure OneChangeIsUnderwayAtATime;
    procedure WaitingMovesOfOneSelectionMerge;
    procedure AMoveIsShownBeforeItIsAnswered;
    procedure ARefusedChangeIsShownAsItWas;
    procedure TextTypedMeanwhileWinsOverAChange;
    procedure TextTypedInTheLfmIsLoaded;
    procedure NothingIsLoadedWhileDesignIsHidden;
    procedure ANewComponentGetsAFieldAndItsUnit;
    procedure ADeletedComponentLosesItsField;
    procedure ARenamedComponentIsRenamedInTheUnit;
    procedure ANewHandlerIsMadeAndShown;
    procedure AHandlerNobodyUsesGoesWhenItIsEmpty;
    procedure UndoTakesBackTextAndField;
    procedure RedoBringsBackTheHandler;
    procedure SelectionFollowsWhatIsStillThere;
    procedure ParentsAndNeighboursAreSelected;
    procedure ABandSelectsWhatItTouches;
    procedure WhatMayBeDroppedInTheTree;
    procedure ADroppedControlKeepsItsPlaceOnTheForm;
    procedure CopyingAnswersWithText;
    procedure CuttingDeletesAfterTheTextCame;
    procedure PastingTakesOnlyComponents;
    procedure TypingANameIntoAnEventRenamesItsHandler;
    procedure ChoosingAnotherHandlerAssignsIt;
    procedure ADeadHostIsStartedOnceAndTheWorkIsKept;
    procedure AHostThatDiesAgainIsLeftAlone;
    procedure AHostThatCannotStartIsReported;
    procedure ARestartBringsTheFormBack;
    procedure AChangeOfAFormLeftBehindReachesItsDocument;
    procedure AHostBusyWithADialogIsAskedAgain;
    procedure RowsABusyHostRefusedAreAskedForAgain;
    procedure WhatWasSelectedMeanwhileStaysSelected;
  end;

implementation

const
  LfmPath = 'C:\work\unit1.lfm';
  UnitPath = 'C:\work\unit1.pas';
  OtherLfm = 'C:\work\unit2.lfm';
  OtherUnit = 'C:\work\unit2.pas';

  FormText =
    'object Form1: TForm1'#10 +
    '  object Panel1: TPanel'#10 +
    '    Left = 8'#10 +
    '    object Button1: TButton'#10 +
    '      Left = 8'#10 +
    '    end'#10 +
    '  end'#10 +
    '  object Edit1: TEdit'#10 +
    '    Left = 200'#10 +
    '  end'#10 +
    'end'#10;

  CodeText =
    'unit unit1;'#10 +
    'interface'#10 +
    'uses'#10 +
    '  Forms;'#10 +
    'type'#10 +
    '  TForm1 = class(TForm)'#10 +
    '    Panel1: TPanel;'#10 +
    '    Button1: TButton;'#10 +
    '    Edit1: TEdit;'#10 +
    '  end;'#10 +
    'implementation'#10 +
    'end.'#10;

  SceneText =
    '{"root":{"name":"Form1","class":"TForm1","width":400,"height":300},' +
    '"children":[' +
    '{"name":"Panel1","class":"TPanel","parent":"Form1","x":8,"y":8,' +
    '"left":8,"top":8,"width":120,"height":80,"container":true,"tab":0},' +
    '{"name":"Button1","class":"TButton","parent":"Panel1","x":16,"y":16,' +
    '"left":8,"top":8,"width":75,"height":25,"tab":0},' +
    '{"name":"Edit1","class":"TEdit","parent":"Form1","x":200,"y":8,' +
    '"left":200,"top":8,"width":80,"height":23,"tab":1},' +
    '{"name":"Timer1","class":"TTimer","left":300,"top":200}]}';

constructor TMemoryDesignDocuments.Create;
begin
  inherited Create;
  FTexts := TStringList.Create;
  FVersions := TStringList.Create;
  FDone := TStringList.Create;
  FUndone := TStringList.Create;
  FWrites := TStringList.Create;
  FPackages := TStringList.Create;
end;

destructor TMemoryDesignDocuments.Destroy;
begin
  FPackages.Free;
  FWrites.Free;
  FUndone.Free;
  FDone.Free;
  FVersions.Free;
  FTexts.Free;
  inherited Destroy;
end;

procedure TMemoryDesignDocuments.Put(const APath, AText: string);
begin
  FTexts.Values[APath] := StringReplace(AText, #10, #1, [rfReplaceAll]);
  FVersions.Values[APath] := IntToStr(StrToIntDef(FVersions.Values[APath],
    0) + 1);
end;

function TMemoryDesignDocuments.TextOf(const APath: string): string;
begin
  Result := StringReplace(FTexts.Values[APath], #1, #10, [rfReplaceAll]);
end;

procedure TMemoryDesignDocuments.TypeText(const APath, AText: string);
begin
  Put(APath, AText);
end;

function TMemoryDesignDocuments.Version(const APath: string): QWord;
begin
  Result := StrToIntDef(FVersions.Values[APath], 0);
end;

function TMemoryDesignDocuments.Read(const APath: string;
  out AText: string): Boolean;
begin
  AText := TextOf(APath);
  Result := AText <> '';
end;

procedure TMemoryDesignDocuments.Write(const APath, AText: string);
begin
  FDone.Add(APath + '=' + FTexts.Values[APath]);
  while FUndone.IndexOfName(APath) >= 0 do
    FUndone.Delete(FUndone.IndexOfName(APath));
  Put(APath, AText);
  FWrites.Add(APath);
end;

function TMemoryDesignDocuments.CanUndo(const APath: string): Boolean;
begin
  Result := FDone.IndexOfName(APath) >= 0;
end;

function TMemoryDesignDocuments.CanRedo(const APath: string): Boolean;
begin
  Result := FUndone.IndexOfName(APath) >= 0;
end;

procedure TMemoryDesignDocuments.Undo(const APath: string);
var
  Index: Integer;
begin
  for Index := FDone.Count - 1 downto 0 do
    if FDone.Names[Index] = APath then
    begin
      FUndone.Add(APath + '=' + FTexts.Values[APath]);
      Put(APath, StringReplace(FDone.ValueFromIndex[Index], #1, #10,
        [rfReplaceAll]));
      FDone.Delete(Index);
      Exit;
    end;
end;

procedure TMemoryDesignDocuments.Redo(const APath: string);
var
  Index: Integer;
begin
  for Index := FUndone.Count - 1 downto 0 do
    if FUndone.Names[Index] = APath then
    begin
      FDone.Add(APath + '=' + FTexts.Values[APath]);
      Put(APath, StringReplace(FUndone.ValueFromIndex[Index], #1, #10,
        [rfReplaceAll]));
      FUndone.Delete(Index);
      Exit;
    end;
end;

function TMemoryDesignDocuments.Folders(const APath: string): TStringArray;
begin
  Result := ['C:\work\'];
end;

function TMemoryDesignDocuments.LazarusFolder: string;
begin
  Result := 'C:\lazarus\';
end;

function TMemoryDesignDocuments.Frames(
  const AUnitPath: string): TTyProjectForms;
begin
  Result := FFrames;
end;

procedure TMemoryDesignDocuments.NeedPackage(const AUnitPath, AName,
  AComponentUnit: string);
begin
  FPackages.Add(ExtractFileName(AUnitPath) + ' ' + AName + ' ' +
    AComponentUnit);
end;

function TMemoryDesignDocuments.UnitOfType(const AType, AComponentUnit,
  APackage: string): string;
begin
  Result := AType + 'Unit';
end;

procedure TDesignerTests.SetUp;
begin
  inherited SetUp;
  FFactory := TFakeProcessFactory.Create;
  FFactoryRef := FFactory;
  FHost := TTyFakeDesignerHost.Create(FFactory, SceneText);
  FDocuments := TMemoryDesignDocuments.Create;
  FDocumentsRef := FDocuments;
  FDocuments.TypeText(LfmPath, FormText);
  FDocuments.TypeText(UnitPath, CodeText);
  FDocuments.TypeText(OtherLfm, StringReplace(FormText, 'Form1', 'Form2',
    [rfReplaceAll]));
  FDocuments.TypeText(OtherUnit, StringReplace(CodeText, 'Form1', 'Form2',
    [rfReplaceAll]));
  FCopied := '';
  FPlace := '';
  FDesigner := TTyDesigner.Create(FFactoryRef, FDocumentsRef,
    'C:\fake\host.exe', 'session');
  FDesigner.OnParts := @HandleParts;
  FDesigner.OnCopied := @HandleCopied;
  FDesigner.OnShowPlace := @HandlePlace;
  FDesigner.Showing := True;
end;

procedure TDesignerTests.TearDown;
begin
  FreeAndNil(FDesigner);
  FreeAndNil(FHost);
  FDocumentsRef := nil;
  FFactoryRef := nil;
  inherited TearDown;
end;

procedure TDesignerTests.HandleParts(Sender: TObject;
  AParts: TTyDesignerParts);
begin
  FParts := FParts + AParts;
end;

procedure TDesignerTests.HandleCopied(Sender: TObject; const AText: string);
begin
  FCopied := AText;
end;

procedure TDesignerTests.HandlePlace(Sender: TObject; const APath: string;
  ALine, AColumn: Integer);
begin
  FPlace := APath + ':' + IntToStr(ALine);
end;

procedure TDesignerTests.Settle;
begin
  FHost.AnswerAll;
  FDesigner.Poll;
  FHost.AnswerAll;
  FDesigner.Poll;
  FHost.AnswerAll;
  FDesigner.Poll;
end;

function TDesignerTests.NextOf(AVerb: TTyDesignerVerb): TTyDesignerRequest;
begin
  while FHost.NextRequest(Result) do
  begin
    if Result.Verb = AVerb then
      Exit;
    FHost.AnswerPlainly(Result);
  end;
  Fail('the host was asked for ' + DesignerVerbName(AVerb));
end;

function TDesignerTests.NothingAsked(AVerb: TTyDesignerVerb): Boolean;
var
  Request: TTyDesignerRequest;
begin
  Result := True;
  while FHost.NextRequest(Request) do
  begin
    Result := Result and (Request.Verb <> AVerb);
    FHost.AnswerPlainly(Request);
  end;
end;

procedure TDesignerTests.AnswerChange(const ARequest: TTyDesignerRequest;
  const ALfm, ALabel, ASelection: string);
var
  Change: TTyDesignChange;
begin
  Change := Default(TTyDesignChange);
  Change.Changed := True;
  Change.Lfm := ALfm;
  Change.LabelText := ALabel;
  Change.Selection := SplitNames(ASelection);
  Change.Scene := SceneText;
  if ARequest.Operation = 'edit' then
  begin
    Change.ShowMethod := 'Button1Click';
    SetLength(Change.Methods, 1);
    Change.Methods[0].Name := 'Button1Click';
    Change.Methods[0].Signature := 'procedure(Sender: TObject)';
    Change.Methods[0].Units := ['Classes'];
  end;
  FHost.Answer(ARequest, dvoOk, EncodeDesignChange(Change));
  FDesigner.Poll;
end;

procedure TDesignerTests.SelectButtonWithHandler;
var
  Request: TTyDesignerRequest;
  Rows: TTyDesignRows;
begin
  FDesigner.Select(['Button1']);
  Request := NextOf(dsvInspect);
  Rows := Default(TTyDesignRows);
  Rows.Components := 'Button1';
  SetLength(Rows.Rows, 1);
  Rows.Rows[0].Name := 'OnClick';
  Rows.Rows[0].Value := 'Button1Click';
  Rows.Rows[0].Kind := drkEvent;
  Rows.Rows[0].Signature := 'procedure(Sender: TObject)';
  FHost.Answer(Request, dvoOk, EncodeDesignRows(Rows));
  FDesigner.Poll;
end;

procedure TDesignerTests.OpeningAsksForTheFormThePictureAndTheRows;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  AssertTrue('it is loading', FDesigner.State = tdsLoading);
  Request := NextOf(dsvOpen);
  AssertEquals('the text goes along', FormText, Request.Payload);
  AssertEquals('and the unit', CodeText, Request.UnitText);
  AssertEquals('and where to look', 'C:\work\', Request.Folders);
  FHost.AnswerPlainly(Request);
  FDesigner.Poll;
  AssertTrue('it is ready', FDesigner.State = tdsReady);
  AssertEquals('the form is selected', 'Form1', FDesigner.Primary);
  AssertEquals('the rows are asked for it', 'Form1',
    NextOf(dsvInspect).Components);
  Settle;
  AssertTrue('the window heard of all of it', [tdpState, tdpScene,
    tdpSelection, tdpPicture, tdpRows, tdpCatalog] <= FParts);
end;

procedure TDesignerTests.ARefusedFormSaysWhyAndNamesTheClass;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Request := NextOf(dsvOpen);
  FHost.Answer(Request, dvoRefused, '', 'the class TGhost is unknown');
  FDesigner.Poll;
  AssertTrue('the form is refused', FDesigner.State = tdsRefused);
  AssertEquals('with the reason', 'the class TGhost is unknown',
    FDesigner.Reason);
  FDesigner.SetProperty('Caption', 'x');
  AssertTrue('and cannot be changed', NothingAsked(dsvChange));
end;

procedure TDesignerTests.AReferenceNobodyFoundMakesItReadOnly;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Request := NextOf(dsvOpen);
  FHost.Answer(Request, dvoOk, SceneText, 'DataModule1.Source1');
  FDesigner.Poll;
  AssertTrue('the form is shown', FDesigner.State = tdsReady);
  AssertFalse('but not changed', FDesigner.CanChange);
  AssertTrue('and says why: ' + FDesigner.ReadOnlyReason,
    Pos('DataModule1.Source1', FDesigner.ReadOnlyReason) > 0);
end;

procedure TDesignerTests.AChangeIsWrittenIntoTheDocument;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.SetProperty('Left', '208');
  Request := NextOf(dsvChange);
  AssertEquals('it is a property', 'set', Request.Operation);
  AssertEquals('of the selection', 'Edit1', Request.Components);
  AssertEquals('by path', 'Left', Request.Name);
  AssertTrue('the window waits', FDesigner.Waiting);
  AnswerChange(Request, StringReplace(FormText, '200', '208', []));
  AssertFalse('no longer', FDesigner.Waiting);
  AssertTrue('the document has it',
    Pos('Left = 208', FDocuments.TextOf(LfmPath)) > 0);
  AssertEquals('by one step', LfmPath, FDocuments.Writes.CommaText);
  AssertTrue('and can take it back', FDesigner.CanUndo);
  AssertEquals('the picture is asked for again', Ord(dsvFrame),
    Ord(NextOf(dsvFrame).Verb));
end;

procedure TDesignerTests.OneChangeIsUnderwayAtATime;
var
  First: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.SetProperty('Left', '208');
  FDesigner.SetProperty('Top', '16');
  First := NextOf(dsvChange);
  AssertTrue('the second waits', NothingAsked(dsvChange));
  AnswerChange(First, StringReplace(FormText, '200', '208', []));
  AssertEquals('and goes when the first is done', 'Top',
    NextOf(dsvChange).Name);
end;

procedure TDesignerTests.WaitingMovesOfOneSelectionMerge;
var
  First: TTyDesignerRequest;
  Places: TTyDesignPlaces;
  Reason: string;
  Second: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.MoveSelection(1, 0, 0, 0);
  FDesigner.MoveSelection(1, 0, 0, 0);
  FDesigner.MoveSelection(1, 0, 0, 0);
  First := NextOf(dsvChange);
  AssertTrue(DecodeDesignPlaces(First.Payload, Places, Reason));
  AssertEquals('the first step goes at once', 201, Places[0].Left);
  AnswerChange(First, StringReplace(FormText, '200', '201', []));
  Second := NextOf(dsvChange);
  AssertTrue(DecodeDesignPlaces(Second.Payload, Places, Reason));
  AssertEquals('the others in one', 203, Places[0].Left);
  AnswerChange(Second, StringReplace(FormText, '200', '203', []));
  AssertTrue('and nothing is left', NothingAsked(dsvChange));
end;

procedure TDesignerTests.AMoveIsShownBeforeItIsAnswered;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Panel1']);
  FDesigner.MoveSelection(8, 0, 0, 0);
  AssertEquals('the panel stands at its new place', 16,
    FDesigner.Scene.Items[0].X);
  AssertEquals('with what is on it', 24, FDesigner.Scene.Items[1].X);
end;

procedure TDesignerTests.ARefusedChangeIsShownAsItWas;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.SetProperty('Left', 'wide');
  Request := NextOf(dsvChange);
  FHost.Answer(Request, dvoRefused, '', '"wide" is no number');
  FDesigner.Poll;
  AssertEquals('the reason is there', '"wide" is no number',
    FDesigner.Message);
  AssertEquals('nothing was written', '', FDocuments.Writes.CommaText);
  AssertEquals('and the rows are read again', 'Edit1',
    NextOf(dsvInspect).Components);
end;

procedure TDesignerTests.TextTypedMeanwhileWinsOverAChange;
var
  Request: TTyDesignerRequest;
  Typed: string;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.SetProperty('Left', '208');
  Request := NextOf(dsvChange);
  Typed := StringReplace(FormText, 'Left = 200', 'Left = 7', []);
  FDocuments.TypeText(LfmPath, Typed);
  AnswerChange(Request, StringReplace(FormText, '200', '208', []));
  AssertEquals('what was typed stays', Typed, FDocuments.TextOf(LfmPath));
  AssertTrue('the user is told: ' + FDesigner.Message,
    FDesigner.Message <> '');
  AssertEquals('and the typed text is loaded', Typed,
    NextOf(dsvOpen).Payload);
end;

procedure TDesignerTests.TextTypedInTheLfmIsLoaded;
var
  Typed: string;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  Typed := StringReplace(FormText, 'Left = 200', 'Left = 7', []);
  FDocuments.TypeText(LfmPath, Typed);
  FDesigner.Poll;
  AssertEquals('the new text goes to the host', Typed,
    NextOf(dsvOpen).Payload);
end;

procedure TDesignerTests.NothingIsLoadedWhileDesignIsHidden;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Showing := False;
  FDocuments.TypeText(LfmPath, StringReplace(FormText, '200', '7', []));
  FDesigner.Poll;
  AssertTrue('typing is not followed', NothingAsked(dsvOpen));
  FDesigner.Showing := True;
  FDesigner.Poll;
  AssertTrue('until Design shows again', NextOf(dsvOpen).Payload <> '');
end;

procedure TDesignerTests.ANewComponentGetsAFieldAndItsUnit;
var
  Catalog: TTyDesignComponents;
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Request := NextOf(dsvCatalog);
  Catalog := Default(TTyDesignComponents);
  SetLength(Catalog.Items, 1);
  Catalog.Items[0].ClassText := 'TCheckBox';
  Catalog.Items[0].UnitText := 'StdCtrls';
  Catalog.Items[0].PackageText := 'LCLBase';
  FHost.Answer(Request, dvoOk, EncodeDesignComponents(Catalog));
  Settle;
  if FDesigner.State <> tdsReady then
  begin
    FDesigner.Open(LfmPath, UnitPath);
    Settle;
  end;
  FDesigner.CreateComponent('TCheckBox', 'Panel1', 8, 40, 0, 0);
  Request := NextOf(dsvChange);
  AssertEquals('it is made there', 'Panel1', Request.ParentName);
  AnswerChange(Request, StringReplace(FormText, '  object Edit1',
    '  object CheckBox1: TCheckBox'#10'  end'#10'  object Edit1', []),
    'Create CheckBox1', 'CheckBox1');
  AssertTrue('the class has a field',
    Pos('CheckBox1: TCheckBox;', FDocuments.TextOf(UnitPath)) > 0);
  AssertTrue('and the unit is used: ' + FDocuments.TextOf(UnitPath),
    Pos('StdCtrls', FDocuments.TextOf(UnitPath)) > 0);
  AssertEquals('and the project is told of its package',
    ExtractFileName(UnitPath) + ' LCLBase StdCtrls', Trim(FDocuments.Packages.Text));
end;

procedure TDesignerTests.ADeletedComponentLosesItsField;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.Delete_;
  Request := NextOf(dsvChange);
  AssertEquals('the edit goes', 'delete:Edit1', Request.Operation + ':' +
    Request.Components);
  AnswerChange(Request, StringReplace(FormText,
    '  object Edit1: TEdit'#10'    Left = 200'#10'  end'#10, '', []));
  AssertEquals('and its field', 0, Pos('Edit1',
    FDocuments.TextOf(UnitPath)));
  AssertTrue('the others stay', Pos('Button1: TButton;',
    FDocuments.TextOf(UnitPath)) > 0);
end;

procedure TDesignerTests.ARenamedComponentIsRenamedInTheUnit;
var
  Request: TTyDesignerRequest;
begin
  FDocuments.TypeText(UnitPath, StringReplace(CodeText, 'implementation'#10,
    'implementation'#10'procedure Use;'#10'begin'#10 +
    '  Form1.Edit1.Clear;'#10'end;'#10, []));
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.SetProperty('Name', 'NameEdit');
  Request := NextOf(dsvChange);
  AssertEquals('a name is renamed, not set', 'rename', Request.Operation);
  AnswerChange(Request, StringReplace(FormText, 'Edit1', 'NameEdit', []));
  AssertTrue('the field follows', Pos('NameEdit: TEdit;',
    FDocuments.TextOf(UnitPath)) > 0);
  AssertEquals('the old one is gone', 0, Pos('    Edit1: TEdit;',
    FDocuments.TextOf(UnitPath)));
end;

procedure TDesignerTests.ANewHandlerIsMadeAndShown;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Button1']);
  FDesigner.OpenEvent('OnClick');
  Request := NextOf(dsvChange);
  AnswerChange(Request, StringReplace(FormText, '      Left = 8'#10,
    '      Left = 8'#10'      OnClick = Button1Click'#10, []));
  AssertTrue('it is declared', Pos('procedure Button1Click(Sender: TObject);',
    FDocuments.TextOf(UnitPath)) > 0);
  AssertTrue('it has a body', Pos('procedure TForm1.Button1Click(',
    FDocuments.TextOf(UnitPath)) > 0);
  AssertTrue('the caret goes there: ' + FPlace,
    Pos(UnitPath + ':', FPlace) = 1);
end;

procedure TDesignerTests.AHandlerNobodyUsesGoesWhenItIsEmpty;
var
  Request: TTyDesignerRequest;
  WithHandler: string;
begin
  WithHandler := StringReplace(FormText, '      Left = 8'#10,
    '      Left = 8'#10'      OnClick = Button1Click'#10, []);
  FDocuments.TypeText(LfmPath, WithHandler);
  FDocuments.TypeText(UnitPath, StringReplace(StringReplace(CodeText,
    '    Edit1: TEdit;'#10, '    Edit1: TEdit;'#10 +
    '    procedure Button1Click(Sender: TObject);'#10, []),
    'implementation'#10, 'implementation'#10#10 +
    'procedure TForm1.Button1Click(Sender: TObject);'#10'begin'#10#10 +
    'end;'#10#10, []));
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  SelectButtonWithHandler;
  FDesigner.SetEvent('OnClick', '');
  Request := NextOf(dsvChange);
  AnswerChange(Request, FormText);
  AssertEquals('the empty method is gone', 0, Pos('Button1Click',
    FDocuments.TextOf(UnitPath)));
end;

procedure TDesignerTests.UndoTakesBackTextAndField;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.Delete_;
  Request := NextOf(dsvChange);
  AnswerChange(Request, StringReplace(FormText,
    '  object Edit1: TEdit'#10'    Left = 200'#10'  end'#10, '', []));
  Settle;
  FDesigner.Undo;
  AssertEquals('the text is back', FormText, FDocuments.TextOf(LfmPath));
  AssertTrue('and so is the field', Pos('Edit1: TEdit;',
    FDocuments.TextOf(UnitPath)) > 0);
  AssertEquals('the host loads it', FormText, NextOf(dsvOpen).Payload);
  AssertTrue('it can be done again', FDesigner.CanRedo);
end;

procedure TDesignerTests.RedoBringsBackTheHandler;
var
  Request: TTyDesignerRequest;
  WithHandler: string;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Button1']);
  FDesigner.OpenEvent('OnClick');
  Request := NextOf(dsvChange);
  WithHandler := StringReplace(FormText, '      Left = 8'#10,
    '      Left = 8'#10'      OnClick = Button1Click'#10, []);
  AnswerChange(Request, WithHandler);
  Settle;
  FDesigner.Undo;
  AssertEquals('Undo takes the empty method away', 0, Pos('Button1Click',
    FDocuments.TextOf(UnitPath)));
  Settle;
  FHost.Scene := StringReplace(SceneText, '"children":',
    '"handlers":[["Button1Click","procedure(Sender: TObject)",""]],' +
    '"children":', []);
  FDesigner.Redo;
  Settle;
  AssertEquals('Redo brings the text back', WithHandler,
    FDocuments.TextOf(LfmPath));
  AssertTrue('and the method', Pos('procedure TForm1.Button1Click(',
    FDocuments.TextOf(UnitPath)) > 0);
end;

procedure TDesignerTests.SelectionFollowsWhatIsStillThere;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1', 'Panel1']);
  FHost.Scene := StringReplace(SceneText, 'Edit1', 'Edit9',
    [rfReplaceAll]);
  FDocuments.TypeText(LfmPath, StringReplace(FormText, 'Edit1', 'Edit9',
    []));
  Settle;
  AssertEquals('the edit has left the selection', 'Panel1',
    JoinNames(FDesigner.Selection));
end;

procedure TDesignerTests.ParentsAndNeighboursAreSelected;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Button1']);
  FDesigner.SelectParent;
  AssertEquals('its panel', 'Panel1', FDesigner.Primary);
  FDesigner.SelectParent;
  AssertEquals('then the form', 'Form1', FDesigner.Primary);
  FDesigner.SelectNext(tdtForward);
  AssertEquals('Tab goes through them', 'Panel1', FDesigner.Primary);
  FDesigner.SelectNext(tdtBackward);
  AssertEquals('and back round', 'Timer1', FDesigner.Primary);
  FDesigner.ToggleSelected('Edit1');
  AssertEquals('Shift adds', 'Timer1,Edit1',
    JoinNames(FDesigner.Selection));
  FDesigner.ToggleSelected('Timer1');
  AssertEquals('and takes away', 'Edit1', JoinNames(FDesigner.Selection));
  FDesigner.SelectAll;
  AssertEquals('everything', 4, Length(FDesigner.Selection));
end;

procedure TDesignerTests.ABandSelectsWhatItTouches;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.SelectWithin(Rect(100, 0, 320, 40), 'Form1', False);
  AssertEquals('panel and edit', 'Panel1,Edit1',
    JoinNames(FDesigner.Selection));
  FDesigner.SelectWithin(Rect(10, 10, 30, 30), 'Panel1', False);
  AssertEquals('inside a panel its children', 'Button1',
    JoinNames(FDesigner.Selection));
  FDesigner.SelectWithin(Rect(350, 100, 360, 110), 'Form1', False);
  AssertEquals('nothing means the form', 'Form1',
    JoinNames(FDesigner.Selection));
end;

procedure TDesignerTests.WhatMayBeDroppedInTheTree;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  AssertTrue('a control goes into a container',
    FDesigner.CanDrop(['Edit1'], 'Panel1', ttdInside));
  AssertTrue('and out of it', FDesigner.CanDrop(['Button1'], 'Form1',
    ttdInside));
  AssertTrue('and beside another', FDesigner.CanDrop(['Button1'], 'Edit1',
    ttdBefore));
  AssertFalse('not where it is already', FDesigner.CanDrop(['Edit1'],
    'Form1', ttdInside));
  AssertFalse('not into itself', FDesigner.CanDrop(['Panel1'], 'Button1',
    ttdAfter));
  AssertFalse('not into a control that holds none',
    FDesigner.CanDrop(['Button1'], 'Edit1', ttdInside));
  AssertFalse('a component that is not seen stays with the form',
    FDesigner.CanDrop(['Timer1'], 'Panel1', ttdInside));
  AssertFalse('and does not stand among controls',
    FDesigner.CanDrop(['Edit1'], 'Timer1', ttdBefore));
  AssertFalse('the form stays where it is', FDesigner.CanDrop(['Form1'],
    'Panel1', ttdInside));
  AssertFalse('nothing stands beside the form',
    FDesigner.CanDrop(['Edit1'], 'Form1', ttdAfter));
end;

procedure TDesignerTests.ADroppedControlKeepsItsPlaceOnTheForm;
var
  Places: TTyDesignPlaces;
  Reason: string;
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Drop(['Panel1', 'Button1'], 'Edit1', ttdAfter);
  Request := NextOf(dsvChange);
  AssertEquals('what is inside goes with its container', 'Panel1',
    Request.Components);
  AnswerChange(Request, FormText, 'Move', 'Panel1');
  Settle;
  FDesigner.Drop(['Button1'], 'Edit1', ttdBefore);
  Request := NextOf(dsvChange);
  AssertEquals('one operation', 'place', Request.Operation);
  AssertEquals('into the form', 'Form1', Request.ParentName);
  AssertEquals('beside the target', 'before Edit1', Request.Value + ' ' +
    Request.Name);
  AssertTrue('with its place', DecodeDesignPlaces(Request.Payload, Places,
    Reason));
  AssertEquals('that it had on the form', '16,16', IntToStr(Places[0].Left) +
    ',' + IntToStr(Places[0].Top));
  AnswerChange(Request, FormText, 'Move', 'Button1');
  Settle;
  FDesigner.Drop(['Edit1'], 'Panel1', ttdInside);
  Request := NextOf(dsvChange);
  AssertTrue('places again', DecodeDesignPlaces(Request.Payload, Places,
    Reason));
  AssertEquals('or one inside when that would be outside', '8,8',
    IntToStr(Places[0].Left) + ',' + IntToStr(Places[0].Top));
end;

procedure TDesignerTests.CopyingAnswersWithText;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.CopySelection(False);
  Request := NextOf(dsvCopy);
  FHost.Answer(Request, dvoOk, 'object Edit1: TEdit'#10'end'#10);
  FDesigner.Poll;
  AssertEquals('the text goes to the window',
    'object Edit1: TEdit'#10'end'#10, FCopied);
  AssertTrue('nothing is deleted', NothingAsked(dsvChange));
end;

procedure TDesignerTests.CuttingDeletesAfterTheTextCame;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.CopySelection(True);
  Request := NextOf(dsvCopy);
  FHost.Answer(Request, dvoOk, 'object Edit1: TEdit'#10'end'#10);
  FDesigner.Poll;
  AssertEquals('then it goes', 'delete', NextOf(dsvChange).Operation);
end;

procedure TDesignerTests.PastingTakesOnlyComponents;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Paste('just some words');
  AssertTrue('words are no components', NothingAsked(dsvChange));
  FDesigner.Select(['Panel1']);
  FDesigner.Paste('object Edit1: TEdit'#10'end'#10);
  AssertEquals('a component goes into the panel', 'Panel1',
    NextOf(dsvChange).ParentName);
end;

procedure TDesignerTests.TypingANameIntoAnEventRenamesItsHandler;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  SelectButtonWithHandler;
  FDesigner.SetEvent('OnClick', 'SaveClick');
  Request := NextOf(dsvChange);
  AssertEquals('a name of its own renames, as in Lazarus',
    'renamemethod:Button1Click:SaveClick', Request.Operation + ':' +
    Request.Name + ':' + Request.Value);
end;

procedure TDesignerTests.ChoosingAnotherHandlerAssignsIt;
var
  Request: TTyDesignerRequest;
begin
  FDocuments.TypeText(UnitPath, StringReplace(CodeText,
    '    Edit1: TEdit;'#10, '    Edit1: TEdit;'#10 +
    '    procedure AnyClick(Sender: TObject);'#10, []));
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  SelectButtonWithHandler;
  AssertEquals('the class offers a method that fits', 'AnyClick',
    JoinNames(FDesigner.FittingHandlers(0)));
  FDesigner.SetEvent('OnClick', 'AnyClick');
  Request := NextOf(dsvChange);
  AssertEquals('it is assigned', 'event:OnClick:AnyClick',
    Request.Operation + ':' + Request.Name + ':' + Request.Value);
end;

procedure TDesignerTests.ADeadHostIsStartedOnceAndTheWorkIsKept;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FHost.Die(217);
  FDesigner.Poll;
  AssertEquals('another host', 2, FFactory.CreatedCount);
  AssertEquals('gets the same text', FormText, NextOf(dsvOpen).Payload);
  AssertTrue('and the user is told: ' + FDesigner.Message,
    Pos('217', FDesigner.Message) > 0);
end;

procedure TDesignerTests.AHostThatDiesAgainIsLeftAlone;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FHost.Die(217);
  FDesigner.Poll;
  Settle;
  AssertTrue('the second one works', FDesigner.State = tdsReady);
  FHost.Die(217);
  FDesigner.Poll;
  AssertEquals('no third one', 2, FFactory.CreatedCount);
  AssertTrue('the designer has stopped', FDesigner.State = tdsStopped);
end;

procedure TDesignerTests.AHostThatCannotStartIsReported;
begin
  FFactory.FailEveryStart('the file is missing');
  FDesigner.Open(LfmPath, UnitPath);
  FDesigner.Poll;
  AssertTrue('the designer has stopped', FDesigner.State = tdsStopped);
  AssertTrue('and says why: ' + FDesigner.Reason,
    Pos('the file is missing', FDesigner.Reason) > 0);
  AssertEquals('it is not tried again and again', 1,
    FFactory.CreatedCount);
end;

procedure TDesignerTests.ARestartBringsTheFormBack;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FHost.Die(1);
  FDesigner.Poll;
  FHost.Die(1);
  FDesigner.Poll;
  AssertTrue('it has stopped', FDesigner.State = tdsStopped);
  FDesigner.Restart(False);
  Settle;
  AssertTrue('and works again', FDesigner.State = tdsReady);
end;

procedure TDesignerTests.AChangeOfAFormLeftBehindReachesItsDocument;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.Delete_;
  Request := NextOf(dsvChange);
  FDesigner.Open(OtherLfm, OtherUnit);
  AnswerChange(Request, StringReplace(FormText,
    '  object Edit1: TEdit'#10'    Left = 200'#10'  end'#10, '', []));
  AssertEquals('the first form has its change', 0, Pos('Edit1',
    FDocuments.TextOf(LfmPath)));
  AssertEquals('and so has its unit', 0, Pos('Edit1',
    FDocuments.TextOf(UnitPath)));
  AssertTrue('the second form is untouched', Pos('Edit1',
    FDocuments.TextOf(OtherLfm)) > 0);
  Settle;
  AssertTrue('and is shown', FDesigner.State = tdsReady);
  AssertEquals('it is the one', OtherLfm, FDesigner.LfmPath);
end;

procedure TDesignerTests.RowsABusyHostRefusedAreAskedForAgain;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  Request := NextOf(dsvInspect);
  FHost.Answer(Request, dvoBusy, '', 'a dialog is open');
  FDesigner.Poll;
  AssertTrue('not at once', NothingAsked(dsvInspect));
  Sleep(350);
  FDesigner.Poll;
  AssertEquals('but a little later', 'Edit1',
    NextOf(dsvInspect).Components);
end;

procedure TDesignerTests.WhatWasSelectedMeanwhileStaysSelected;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Settle;
  FDesigner.Select(['Edit1']);
  FDesigner.SetProperty('Left', '208');
  Request := NextOf(dsvChange);
  FDesigner.Select(['Button1']);
  AnswerChange(Request, StringReplace(FormText, '200', '208', []),
    'Move', 'Edit1');
  AssertEquals('the newer selection counts', 'Button1', FDesigner.Primary);
  FDesigner.SetProperty('Left', '16');
  Request := NextOf(dsvChange);
  AnswerChange(Request, StringReplace(FormText, 'Left = 8'#10'    end',
    'Left = 16'#10'    end', []), 'Create', 'Panel1');
  AssertEquals('what a change selects is taken otherwise', 'Panel1',
    FDesigner.Primary);
end;

procedure TDesignerTests.AHostBusyWithADialogIsAskedAgain;
var
  Request: TTyDesignerRequest;
begin
  FDesigner.Open(LfmPath, UnitPath);
  Request := NextOf(dsvOpen);
  FHost.Answer(Request, dvoBusy, '', 'a dialog is open');
  FDesigner.Poll;
  AssertTrue('the form waits', FDesigner.State = tdsLoading);
  AssertTrue('it is not asked at once', NothingAsked(dsvOpen));
  Sleep(350);
  FDesigner.Poll;
  AssertEquals('but a little later', FormText, NextOf(dsvOpen).Payload);
end;

initialization
  RegisterTest(TDesignerTests);
end.
