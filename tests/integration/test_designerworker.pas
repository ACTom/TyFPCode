unit test_designerworker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.design.protocol,
  tyfpcode.design.details, tyfpcode.design.scene,
  tyControls.Design.FormTemplate, test_designerharness,
  test_support;

type
  TDesignerWorkerTests = class(TTestCase)
  private
    FHost: TTyDesignerHarness;
    FPicture: RawByteString;
    FPictureWidth: Integer;
    FRoot: string;
    procedure Draw;
    function Drawn(AX, AY: Integer): LongWord;
    function LfmOf(const APath: string): string;
    function OpenFile(const APath: string): Boolean;
    function UnitOf(const APath: string): string;
    procedure AssertHas(const AMessage, APart, AText: string);
    procedure AssertLines(const AMessage, ABefore, AAfter: string;
      const ARemoved, AAdded: array of string);
    procedure OpenSample;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AFormOfTyControlsLoads;
    procedure EveryPackageRegisters;
    procedure PicturesOfEndedDesignersAreCleared;
    procedure TheMainFormLoadsAsItsAncestor;
    procedure AFrameLoadsAsItsAncestor;
    procedure ADataModuleLoads;
    procedure AFormInheritsFromAnotherForm;
    procedure AFrameOfTheProjectStandsInAForm;
    procedure AnAncestorNobodyHasIsNamed;
    procedure FramesThatHoldEachOtherAreRefused;
    procedure AFormThatNamesItsActiveControlOpens;
    procedure FormsThatReferToEachOtherOpen;
    procedure AMissingClassIsNamed;
    procedure TextThatIsNoFormIsRefusedWithItsLine;
    procedure TheFrameIsRealPixels;
    procedure StandardControlsFollowTheSystemTheme;
    procedure AComponentIsPlacedBesideAnother;
    procedure WhatAControlComputesIsNotWritten;
    procedure AControlIsAnchoredToAnother;
    procedure AComponentChangesItsClass;
    procedure AClassThatCannotBeIsRefused;
    procedure APanelDrawsItsOwnCaption;
    procedure TheUpperControlCoversTheLower;
    procedure TheSceneGivesEveryControlItsPlace;
    procedure TheFormNeverShowsOnTheScreen;
    procedure TheDesignerHasNoButtonOnTheTaskbar;
    procedure TheInspectorReadsTheRealProperties;
    procedure SeveralComponentsShowWhatTheyShare;
    procedure PropertiesThatReferToComponentsAreTold;
    procedure ASetPropertyTouchesOneLine;
    procedure AValueOutsideItsTypeIsRefused;
    procedure ASubPropertyIsSet;
    procedure ResettingRemovesTheLine;
    procedure MovingTouchesTheLinesOfThePlace;
    procedure CreatingAndDeletingLeavesTheTextAsItWas;
    procedure AComponentIsNamedLikeInLazarus;
    procedure AnAddedComponentFindsAFreePlace;
    procedure RenamingTakesTheHandlersAlong;
    procedure AnEventIsAssignedCreatedAndCleared;
    procedure AssigningAnotherParentKeepsTheComponent;
    procedure OrderAndTabOrderChange;
    procedure CopyAndPasteMakesNamesOfItsOwn;
    procedure TheHandlersOfAFormAreReported;
    procedure VerbsAreOfferedAndRun;
    procedure ATabOfAPageControlTakesAPress;
    procedure AStaleRequestIsRefused;
    procedure OpeningAndTheCatalogNeedNoRevision;
    procedure EveryFormOfTyFPCodeOpensAndDraws;
    procedure EveryComponentCanBePlacedShownAndDeleted;
    procedure AChangeAndItsOppositeLeaveTheText;
  end;

implementation

uses
  Windows;

const
  Sample =
    'object Form1: TForm1'#10 +
    '  Left = 300'#10'  Height = 300'#10'  Top = 200'#10'  Width = 400'#10 +
    '  Caption = ''Form1'''#10 +
    '  ClientHeight = 300'#10'  ClientWidth = 400'#10 +
    '  LCLVersion = ''4.4.0.0'''#10 +
    '  object Panel1: TPanel'#10 +
    '    Left = 40'#10'    Height = 100'#10'    Top = 30'#10 +
    '    Width = 200'#10'    Caption = ''Banner'''#10 +
    '    ClientHeight = 100'#10'    ClientWidth = 200'#10 +
    '    TabOrder = 0'#10 +
    '    object Label1: TLabel'#10 +
    '      Left = 10'#10'      Height = 15'#10'      Top = 12'#10 +
    '      Width = 28'#10'      Caption = ''Hello'''#10'    end'#10 +
    '  end'#10 +
    '  object Button1: TButton'#10 +
    '    Left = 260'#10'    Height = 25'#10'    Top = 30'#10 +
    '    Width = 75'#10'    Caption = ''Button1'''#10 +
    '    OnClick = Button1Click'#10'    TabOrder = 1'#10'  end'#10 +
    '  object Edit1: TEdit'#10 +
    '    Left = 260'#10'    Height = 23'#10'    Top = 80'#10 +
    '    Width = 80'#10'    TabOrder = 2'#10'    Text = ''Edit1'''#10 +
    '  end'#10'end'#10;
  SampleUnit =
    'unit sample;'#10'interface'#10'uses Forms;'#10'type'#10 +
    '  TForm1 = class(TForm)'#10'  end;'#10'implementation'#10'end.'#10;

var
  SharedHost: TTyDesignerHarness = nil;

procedure TDesignerWorkerTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-designer-'));
  if Assigned(SharedHost) and SharedHost.Exited then
    FreeAndNil(SharedHost);
  if not Assigned(SharedHost) then
  begin
    SharedHost := TTyDesignerHarness.Create;
    AssertTrue('the designer host starts', SharedHost.Start);
  end;
  FHost := SharedHost;
end;

procedure TDesignerWorkerTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FHost := nil;
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
  inherited TearDown;
  AssertTrue('the designer test tree is removed: ' + FailedPath, Removed);
end;

procedure TDesignerWorkerTests.AssertHas(const AMessage, APart,
  AText: string);
begin
  AssertTrue(AMessage + ': "' + APart + '" in ' + AText,
    Pos(APart, AText) > 0);
end;

procedure TDesignerWorkerTests.AssertLines(const AMessage, ABefore,
  AAfter: string; const ARemoved, AAdded: array of string);
var
  After, Before: TStringList;
  Added, Removed, Wanted: string;
  Index, Place: Integer;
begin
  Before := TStringList.Create;
  After := TStringList.Create;
  try
    Before.Text := ABefore;
    After.Text := AAfter;
    for Index := Before.Count - 1 downto 0 do
    begin
      Place := After.IndexOf(Before[Index]);
      if Place < 0 then
        Continue;
      After.Delete(Place);
      Before.Delete(Index);
    end;
    Removed := '';
    for Index := 0 to Before.Count - 1 do
      Removed := Removed + Trim(Before[Index]) + '|';
    Added := '';
    for Index := 0 to After.Count - 1 do
      Added := Added + Trim(After[Index]) + '|';
    Wanted := '';
    for Index := 0 to High(ARemoved) do
      Wanted := Wanted + ARemoved[Index] + '|';
    AssertEquals(AMessage + ', lines taken out', Wanted, Removed);
    Wanted := '';
    for Index := 0 to High(AAdded) do
      Wanted := Wanted + AAdded[Index] + '|';
    AssertEquals(AMessage + ', lines put in', Wanted, Added);
  finally
    After.Free;
    Before.Free;
  end;
end;

function TDesignerWorkerTests.LfmOf(const APath: string): string;
begin
  Result := string(ReadTestFile(APath));
end;

function TDesignerWorkerTests.UnitOf(const APath: string): string;
begin
  Result := '';
  if FileExists(ChangeFileExt(APath, '.pas')) then
    Result := string(ReadTestFile(ChangeFileExt(APath, '.pas')));
end;

function TDesignerWorkerTests.OpenFile(const APath: string): Boolean;
begin
  Result := FHost.Open(LfmOf(APath), APath, UnitOf(APath));
end;

procedure TDesignerWorkerTests.OpenSample;
begin
  AssertTrue('the sample opens: ' + FHost.Reason,
    FHost.Open(Sample, FRoot + 'sample.lfm', SampleUnit));
end;

procedure TDesignerWorkerTests.AFormOfTyControlsLoads;
begin
  AssertTrue('the form loads: ' + FHost.Reason, FHost.Open(
    'object Form1: TTyForm'#10 +
    '  Left = 0'#10'  Height = 300'#10'  Top = 0'#10'  Width = 400'#10 +
    '  object Panel1: TTyPanel'#10'    Left = 8'#10'    Height = 100'#10 +
    '    Top = 8'#10'    Width = 200'#10 +
    '    object Label1: TTyLabel'#10'      Left = 4'#10'      Height = 20'#10 +
    '      Top = 4'#10'      Width = 80'#10'    end'#10'  end'#10 +
    '  object Menu1: TTyPopupMenu'#10 +
    '    object Item1: TMenuItem'#10'      Caption = ''Item'''#10 +
    '    end'#10'  end'#10'end'#10));
  AssertTrue('the nested label is there',
    DesignSceneIndexOf(FHost.Scene, 'Label1') >= 0);
  AssertTrue('and the menu item',
    DesignSceneIndexOf(FHost.Scene, 'Item1') >= 0);
end;

procedure TDesignerWorkerTests.EveryPackageRegisters;
const
  SomeOfEachPackage: array[0..22] of string = ('TButton', 'TMainMenu',
    'TStringGrid', 'TPageControl', 'TOpenDialog', 'TTimer', 'TBufDataset',
    'TSQLQuery', 'TDBGrid', 'TSynEdit', 'TChart', 'TDateTimePicker',
    'TTIEdit', 'TTreeView', 'TProcess', 'TDbf',
    'TActionList', 'TImageList', 'TTyButton', 'TTyDrawGrid', 'TTyTreeView',
    'TTyRibbon', 'TFrame');
var
  ClassText, Missing: string;
  Found: Boolean;
  Index: Integer;
  Items: TTyDesignComponents;
begin
  AssertTrue('the catalog comes', FHost.Catalog(Items));
  AssertEquals('no package failed to register', '',
    string.Join('; ', Items.Problems));
  AssertTrue('a fresh Lazarus and TyControls: ' +
    IntToStr(Length(Items.Items)), Length(Items.Items) > 500);
  Missing := '';
  for ClassText in SomeOfEachPackage do
  begin
    Found := False;
    for Index := 0 to High(Items.Items) do
      if Items.Items[Index].ClassText = ClassText then
      begin
        Found := True;
        AssertTrue(ClassText + ' names its unit',
          Items.Items[Index].UnitText <> '');
        AssertTrue(ClassText + ' has a page', Items.Items[Index].Page <> '');
      end;
    if not Found then
      Missing := Missing + ' ' + ClassText;
  end;
  AssertEquals('components of each package are there', '', Missing);
  for Index := 0 to High(Items.Items) do
    AssertTrue(Items.Items[Index].ClassText + ' has an icon',
      (Items.Items[Index].Page = '') or (Items.Items[Index].Icon >= 0));
  AssertEquals('in a strip of pixels of each size', (Items.IconSize *
    Items.IconSize + DesignSmallIconSize * DesignSmallIconSize) * 4 *
    Items.IconCount, Length(ReadTestFile(Items.IconFile)));
end;

procedure TDesignerWorkerTests.PicturesOfEndedDesignersAreCleared;
const
  NoProcess = '4294967292';
var
  Ended, Folder, Running: string;
  Host: TTyDesignerHarness;
  Items: TTyDesignComponents;
begin
  Folder := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-designer' + PathDelim;
  Ended := Folder + NoProcess + PathDelim;
  Running := Folder + IntToStr(GetProcessID) + PathDelim;
  AssertTrue('the folders are made', ForceDirectories(Ended) and
    ForceDirectories(Running));
  WriteTestFile(Ended + 'icons.bgra', 'old');
  WriteTestFile(Running + 'icons.bgra', 'in use');
  Host := TTyDesignerHarness.Create;
  try
    AssertTrue('the designer host starts', Host.Start);
    AssertTrue('and lists its components', Host.Catalog(Items));
    AssertFalse('what an ended designer left is gone',
      DirectoryExists(Ended));
    AssertTrue('what belongs to a running one stays',
      FileExists(Running + 'icons.bgra'));
    AssertEquals('each designer writes to a folder of its own', Folder +
      IntToStr(Host.HostProcessId) + PathDelim, ExtractFilePath(Items.IconFile));
  finally
    Host.Free;
    SysUtils.DeleteFile(Running + 'icons.bgra');
    RemoveDir(Running);
  end;
end;

procedure TDesignerWorkerTests.TheMainFormLoadsAsItsAncestor;
begin
  AssertTrue('TyFPCode''s main form loads: ' + FHost.Reason,
    OpenFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.lfm'));
  AssertEquals('as MainForm', 'MainForm', FHost.Scene.RootName);
  AssertEquals('of its declared class', 'TMainForm', FHost.Scene.RootClass);
  AssertTrue('with its title bar',
    DesignSceneIndexOf(FHost.Scene, 'AppTitleBar') >= 0);
end;

procedure TDesignerWorkerTests.AFrameLoadsAsItsAncestor;
begin
  AssertTrue('the Problems frame loads: ' + FHost.Reason,
    OpenFile(RepositoryRoot + 'src' + PathDelim + 'ui' + PathDelim +
    'tyfpcode.ui.problemsframe.lfm'));
  AssertTrue('with its tree',
    DesignSceneIndexOf(FHost.Scene, 'ProblemsTree') >= 0);
end;

procedure TDesignerWorkerTests.ADataModuleLoads;
begin
  AssertTrue('a data module loads: ' + FHost.Reason, FHost.Open(
    'object Data1: TData1'#10'  OldCreateOrder = False'#10 +
    '  Height = 150'#10'  HorizontalOffset = 0'#10 +
    '  VerticalOffset = 0'#10'  Width = 150'#10 +
    '  object Timer1: TTimer'#10'    Left = 40'#10'    Top = 24'#10 +
    '  end'#10'end'#10, FRoot + 'data.lfm',
    'unit data;'#10'interface'#10'uses Classes;'#10'type'#10 +
    '  TData1 = class(TDataModule)'#10'    Timer1: TTimer;'#10'  end;'#10 +
    'implementation'#10'end.'#10));
  AssertTrue('its timer is an icon', FHost.Scene.Items[0].IsIcon);
  AssertEquals('at its place', 40, FHost.Scene.Items[0].X);
  AssertTrue('a component can be added: ' + FHost.Reason,
    FHost.CreateOn('TOpenDialog', '', 80, 24));
  AssertHas('and is written', '  object OpenDialog1: TOpenDialog'#10 +
    '    Left = 80'#10'    Top = 24'#10'  end'#10, FHost.Lfm);
end;

procedure TDesignerWorkerTests.AFormInheritsFromAnotherForm;
begin
  WriteTestFile(FRoot + 'base.lfm', 'object BaseForm: TBaseForm'#10 +
    '  Left = 0'#10'  Height = 200'#10'  Top = 0'#10'  Width = 300'#10 +
    '  object OkButton: TButton'#10'    Left = 8'#10'    Height = 25'#10 +
    '    Top = 8'#10'    Width = 75'#10'    Caption = ''OK'''#10 +
    '    TabOrder = 0'#10'  end'#10'end'#10);
  WriteTestFile(FRoot + 'base.pas', 'unit base;'#10'interface'#10 +
    'uses Forms, StdCtrls;'#10'type'#10'  TBaseForm = class(TForm)'#10 +
    '    OkButton: TButton;'#10'  end;'#10'implementation'#10'end.'#10);
  AssertTrue('the descendant loads: ' + FHost.Reason, FHost.Open(
    'inherited Child: TChild'#10'  Caption = ''Child'''#10 +
    '  inherited OkButton: TButton'#10'    Left = 100'#10'  end'#10 +
    'end'#10, FRoot + 'child.lfm', 'unit child;'#10'interface'#10 +
    'uses base;'#10'type'#10'  TChild = class(TBaseForm)'#10'  end;'#10 +
    'implementation'#10'end.'#10));
  AssertEquals('the ancestor''s button is moved', 100,
    FHost.Scene.Items[0].X);
  AssertTrue('and known as inherited', FHost.Scene.Items[0].Inherited_);
  AssertFalse('it cannot be deleted here',
    FHost.Change('delete', 'OkButton'));
  AssertHas('and the answer says why', 'ancestor', FHost.Reason);
  AssertTrue('its caption changes: ' + FHost.Reason,
    FHost.Change('set', 'OkButton', 'Caption', 'Go'));
  AssertHas('only the difference is written',
    '  inherited OkButton: TButton'#10'    Left = 100'#10 +
    '    Caption = ''Go'''#10'  end'#10, FHost.Lfm);
end;

procedure TDesignerWorkerTests.AFrameOfTheProjectStandsInAForm;
begin
  WriteTestFile(FRoot + 'part.lfm', 'object Part: TPart'#10 +
    '  Left = 0'#10'  Height = 60'#10'  Top = 0'#10'  Width = 120'#10 +
    '  ClientHeight = 60'#10'  ClientWidth = 120'#10'  TabOrder = 0'#10 +
    '  object Go: TButton'#10'    Left = 8'#10'    Height = 25'#10 +
    '    Top = 8'#10'    Width = 75'#10'    Caption = ''Go'''#10 +
    '    TabOrder = 0'#10'  end'#10'end'#10);
  WriteTestFile(FRoot + 'part.pas', 'unit part;'#10'interface'#10 +
    'uses Forms, StdCtrls;'#10'type'#10'  TPart = class(TFrame)'#10 +
    '    Go: TButton;'#10'  end;'#10'implementation'#10'end.'#10);
  AssertTrue('the form opens: ' + FHost.Reason, FHost.Open(Sample,
    FRoot + 'sample.lfm', SampleUnit, FRoot));
  AssertTrue('the frame is placed: ' + FHost.Reason,
    FHost.CreateOn('TPart', 'Form1', 40, 160));
  AssertHas('inline', '  inline Part1: TPart'#10'    Left = 40'#10,
    FHost.Lfm);
  AssertTrue('with what is in it',
    DesignSceneIndexOf(FHost.Scene, 'Part1.Go') >= 0);
  AssertTrue('whose properties can be changed here: ' + FHost.Reason,
    FHost.Change('set', 'Part1.Go', 'Caption', 'Run'));
  AssertHas('as an override', '    inherited Go: TButton'#10 +
    '      Caption = ''Run'''#10'    end'#10, FHost.Lfm);
end;

procedure TDesignerWorkerTests.AnAncestorNobodyHasIsNamed;
begin
  AssertFalse('the form is refused', FHost.Open('object Odd: TOddForm'#10 +
    '  Width = 200'#10'  Height = 100'#10'end'#10, FRoot + 'odd.lfm',
    'unit odd;'#10'interface'#10'type'#10 +
    '  TOddForm = class(TNoSuchBase)'#10'  end;'#10 +
    'implementation'#10'end.'#10));
  AssertHas('naming the ancestor', 'TNoSuchBase', FHost.Reason);
end;

procedure TDesignerWorkerTests.FramesThatHoldEachOtherAreRefused;

  procedure PutFrame(const AUnit, AUses, AName, AHeld: string);
  begin
    WriteTestFile(FRoot + AUnit + '.pas', 'unit ' + AUnit + ';'#10 +
      'interface'#10'uses Forms, ' + AUses + ';'#10'type'#10'  T' + AName +
      ' = class(TFrame)'#10'  end;'#10'implementation'#10'end.'#10);
    WriteTestFile(FRoot + AUnit + '.lfm', 'object ' + AName + ': T' + AName +
      #10'  Height = 60'#10'  Width = 120'#10 + AHeld + 'end'#10);
  end;

begin
  PutFrame('one', 'Classes', 'One', '');
  PutFrame('two', 'one', 'Two', '  inline One1: TOne'#10'    Height = 20'#10 +
    '    Width = 40'#10'  end'#10);
  AssertTrue('the inner frame opens: ' + FHost.Reason, FHost.Open(
    ReadTestFile(FRoot + 'one.lfm'), FRoot + 'one.lfm',
    ReadTestFile(FRoot + 'one.pas'), FRoot));
  AssertFalse('it does not take the one that holds it',
    FHost.CreateOn('TTwo', 'One', 8, 8));
  AssertHas('and says so', 'TOne would contain itself.', FHost.Reason);
  PutFrame('one', 'two', 'One', '  inline Two1: TTwo'#10'    Height = 20'#10 +
    '    Width = 40'#10'  end'#10);
  AssertFalse('written that way by hand it is refused', FHost.Open(
    ReadTestFile(FRoot + 'one.lfm'), FRoot + 'one.lfm',
    ReadTestFile(FRoot + 'one.pas'), FRoot));
  AssertHas('for the same reason', 'would contain itself.', FHost.Reason);
  PutFrame('one', 'Classes', 'One', '');
  AssertTrue('and the designer goes on: ' + FHost.Reason, FHost.Open(
    ReadTestFile(FRoot + 'one.lfm'), FRoot + 'one.lfm',
    ReadTestFile(FRoot + 'one.pas'), FRoot));
end;

procedure TDesignerWorkerTests.AFormThatNamesItsActiveControlOpens;
var
  Text: string;
begin
  Text := StringReplace(Sample, '  object Panel1',
    '  ActiveControl = Button1'#10'  object Panel1', []);
  AssertTrue('the form opens: ' + FHost.Reason, FHost.Open(Text,
    FRoot + 'sample.lfm', SampleUnit));
  AssertTrue('and keeps it through a change: ' + FHost.Reason,
    FHost.Change('set', 'Form1', 'Tag', '1'));
  AssertHas('as it was', '  ActiveControl = Button1'#10, FHost.Lfm);
  AssertTrue('another control can take its place: ' + FHost.Reason,
    FHost.Change('set', 'Form1', 'ActiveControl', 'Edit1'));
  AssertHas('as in Lazarus', '  ActiveControl = Edit1'#10, FHost.Lfm);
end;

procedure TDesignerWorkerTests.FormsThatReferToEachOtherOpen;

  procedure PutModule(const AUnit, AName, AOther: string);
  begin
    WriteTestFile(FRoot + AUnit + '.pas', 'unit ' + AUnit + ';'#10 +
      'interface'#10'uses Classes, one, two;'#10'type'#10'  T' + AName +
      ' = class(TDataModule)'#10'  end;'#10'implementation'#10'end.'#10);
    WriteTestFile(FRoot + AUnit + '.lfm', 'object ' + AName + ': T' + AName +
      #10'  Height = 60'#10'  Width = 120'#10'  object Items' + AName +
      ': TImageList'#10'    Left = 8'#10'    Top = 8'#10'  end'#10 +
      '  object Actions' + AName + ': TActionList'#10'    Images = ' +
      AOther + '.Items' + AOther + #10'    Left = 40'#10'    Top = 8'#10 +
      '  end'#10'end'#10);
  end;

begin
  PutModule('one', 'One', 'Two');
  PutModule('two', 'Two', 'One');
  AssertTrue('a module opens: ' + FHost.Reason, FHost.Open(
    ReadTestFile(FRoot + 'one.lfm'), FRoot + 'one.lfm',
    ReadTestFile(FRoot + 'one.pas'), FRoot));
  AssertEquals('and every reference is found', '', FHost.Reason);
  AssertTrue(FHost.Change('set', 'One', 'Tag', '1'));
  AssertHas('and kept', '    Images = Two.ItemsTwo'#10, FHost.Lfm);
end;

procedure TDesignerWorkerTests.AMissingClassIsNamed;
begin
  AssertFalse('the form is refused', FHost.Open(
    'object Form1: TForm1'#10'  Width = 200'#10'  Height = 100'#10 +
    '  object Ghost: TNoSuchControl'#10'  end'#10'end'#10,
    FRoot + 'sample.lfm', SampleUnit));
  AssertHas('naming the class', 'TNoSuchControl', FHost.Reason);
  AssertEquals('by itself, for the window to act on', 'TNoSuchControl',
    FHost.Response.MissingClass);
end;

procedure TDesignerWorkerTests.TextThatIsNoFormIsRefusedWithItsLine;
begin
  AssertFalse('broken text is refused', FHost.Open(
    'object Form1: TForm1'#10'  Width = 200'#10'  Height ='#10'end'#10,
    FRoot + 'sample.lfm', SampleUnit));
  AssertHas('the reason says where', 'Form1.Height', FHost.Reason);
  AssertFalse('text without an end is refused',
    FHost.Open('object Form1: TForm1'#10'  Width = 200'#10,
    FRoot + 'sample.lfm', SampleUnit));
  AssertHas('the reason names the line', '3', FHost.Reason);
  OpenSample;
end;

procedure TDesignerWorkerTests.WhatAControlComputesIsNotWritten;
var
  Copied: TTyDesignerResponse;
  Places: TTyDesignPlaces;
  Request: TTyDesignerRequest;
begin
  OpenSample;
  AssertTrue('a TyControls button is placed: ' + FHost.Reason,
    FHost.CreateOn('TTyButton', 'Form1', 8, 200));
  AssertHas('it is there', 'object TyButton1: TTyButton', FHost.Lfm);
  AssertTrue('without the least size it computes from its theme',
    Pos('Constraints', FHost.Lfm) = 0);
  AssertTrue('inside a panel too: ' + FHost.Reason,
    FHost.CreateOn('TTyButton', 'Panel1', 8, 40));
  AssertTrue('nothing computed', Pos('Constraints', FHost.Lfm) = 0);
  AssertTrue('a size somebody wants is written: ' + FHost.Reason,
    FHost.Change('set', 'TyButton1', 'Constraints.MinWidth', '150'));
  AssertHas('by its name', 'Constraints.MinWidth = 150', FHost.Lfm);
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'parent';
  Request.Components := 'TyButton1';
  Request.ParentName := 'Panel1';
  SetLength(Places, 1);
  Places[0].Name := 'TyButton1';
  Places[0].Left := 4;
  Places[0].Top := 4;
  Places[0].Width := 150;
  Places[0].Height := 31;
  Request.Payload := EncodeDesignPlaces(Places);
  AssertTrue('the button moves into the panel: ' + FHost.Reason,
    FHost.ChangeAs(Request));
  AssertHas('and keeps the size somebody wants',
    '      Constraints.MinWidth = 150', FHost.Lfm);
  AssertTrue('so does a button of the LCL: ' + FHost.Reason,
    FHost.Change('set', 'Button1', 'Constraints.MinWidth', '60'));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvCopy;
  Request.Components := 'Button1,TyButton2';
  AssertTrue('both are copied', FHost.Ask(Request, Copied) and
    (Copied.Outcome = dvoOk));
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'paste';
  Request.ParentName := 'Form1';
  Request.Payload := Copied.Payload;
  AssertTrue('and pasted: ' + FHost.Reason, FHost.ChangeAs(Request));
  AssertEquals('with the size somebody wanted', 2, Length(FHost.Lfm.Split(
    ['Constraints.MinWidth = 60'])) - 1);
  AssertEquals('and nothing computed', 3, Length(FHost.Lfm.Split(
    ['Constraints.'])) - 1);
end;

procedure TDesignerWorkerTests.AControlIsAnchoredToAnother;

  function Anchored(AEdge: TTyAnchorEdge; AHeld: Boolean;
    const ATo: string; ASide, ASpace: Integer): Boolean;
  var
    Anchor: TTyDesignAnchor;
    Request: TTyDesignerRequest;
  begin
    Anchor.Held := AHeld;
    Anchor.ToName := ATo;
    Anchor.Side := ASide;
    Anchor.Space := ASpace;
    Request := Default(TTyDesignerRequest);
    Request.Operation := 'anchor';
    Request.Components := 'Button1';
    Request.Name := IntToStr(Ord(AEdge));
    Request.Payload := EncodeDesignAnchor(Anchor);
    Result := FHost.ChangeAs(Request);
  end;

  function Shown: TTyDesignAnchors;
  begin
    Result := FHost.Scene.Items[DesignSceneIndexOf(FHost.Scene,
      'Button1')].Anchors;
  end;

begin
  OpenSample;
  AssertTrue('a control starts at the left and the top', Shown[tneLeft].Held
    and Shown[tneTop].Held and not Shown[tneRight].Held);
  AssertTrue('its left side goes to the panel''s right: ' + FHost.Reason,
    Anchored(tneLeft, True, 'Panel1', 1, 6));
  AssertHas('the control is named', 'AnchorSideLeft.Control = Panel1',
    FHost.Lfm);
  AssertHas('and the side', 'AnchorSideLeft.Side = asrBottom', FHost.Lfm);
  AssertHas('and the space', 'BorderSpacing.Left = 6', FHost.Lfm);
  AssertEquals('it moves there', 40 + 200 + 6, FHost.Scene.Items[
    DesignSceneIndexOf(FHost.Scene, 'Button1')].Left);
  AssertEquals('the scene tells what it is anchored to', 'Panel1 1 6',
    Shown[tneLeft].ToName + ' ' + IntToStr(Shown[tneLeft].Side) + ' ' +
    IntToStr(Shown[tneLeft].Space));
  AssertTrue('its right side goes to the form: ' + FHost.Reason,
    Anchored(tneRight, True, 'Form1', 1, 8));
  AssertTrue('and holds', Shown[tneRight].Held);
  AssertEquals('to the form', 'Form1', Shown[tneRight].ToName);
  AssertTrue('a side is let go: ' + FHost.Reason,
    Anchored(tneRight, False, '', 0, 0));
  AssertFalse('and holds no more', Shown[tneRight].Held);
  AssertFalse('a control inside another is no neighbour',
    Anchored(tneLeft, True, 'Label1', 1, 0));
  AssertHas('and the answer says so', 'Label1', FHost.Reason);
end;

procedure TDesignerWorkerTests.AComponentChangesItsClass;

  function Become(const AName, AClassText: string): Boolean;
  var
    Request: TTyDesignerRequest;
  begin
    Request := Default(TTyDesignerRequest);
    Request.Operation := 'class';
    Request.Components := AName;
    Request.ClassText := AClassText;
    Result := FHost.ChangeAs(Request);
  end;

begin
  OpenSample;
  AssertTrue('a button becomes a bitmap button: ' + FHost.Reason,
    Become('Button1', 'TBitBtn'));
  AssertHas('with its place, caption and handler',
    '  object Button1: TBitBtn'#10'    Left = 260'#10'    Height = 25'#10 +
    '    Top = 30'#10'    Width = 75'#10'    Caption = ''Button1'''#10 +
    '    OnClick = Button1Click'#10'    TabOrder = 1'#10'  end'#10,
    FHost.Lfm);
  AssertEquals('it stays selected', 'Button1',
    JoinNames(FHost.LastChange.Selection));
  AssertTrue('an edit becomes a memo: ' + FHost.Reason,
    Become('Edit1', 'TMemo'));
  AssertTrue('what a memo does not have goes',
    Pos('Text = ''Edit1''', FHost.Lfm) = 0);
  AssertTrue('a panel becomes a group: ' + FHost.Reason,
    Become('Panel1', 'TGroupBox'));
  AssertHas('with what stands in it', '    object Label1: TLabel'#10,
    FHost.Lfm);
  AssertTrue('the rest of the text is as it was',
    Pos('  Caption = ''Form1'''#10, FHost.Lfm) > 0);
end;

procedure TDesignerWorkerTests.AClassThatCannotBeIsRefused;
var
  Before: string;
  Request: TTyDesignerRequest;
begin
  OpenSample;
  Before := FHost.Lfm;
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'class';
  Request.Components := 'Button1';
  Request.ClassText := 'TNoSuchClass';
  AssertFalse('an unknown class is refused', FHost.ChangeAs(Request));
  AssertHas('by name', 'TNoSuchClass', FHost.Reason);
  Request.Components := 'Form1';
  Request.ClassText := 'TButton';
  AssertFalse('the form keeps its class', FHost.ChangeAs(Request));
  AssertTrue('the form is still there: ' + FHost.Reason,
    FHost.Change('set', 'Button1', 'Tag', '5'));
  AssertEquals('as it was', Before, StringReplace(FHost.Lfm,
    '    Tag = 5'#10, '', []));
end;

procedure TDesignerWorkerTests.AComponentIsPlacedBesideAnother;

  function PlaceAt(const AName, AParent, ABeside, AWhere: string): Boolean;
  var
    Places: TTyDesignPlaces;
    Request: TTyDesignerRequest;
  begin
    SetLength(Places, 1);
    Places[0].Name := AName;
    Places[0].Left := 12;
    Places[0].Top := 50;
    Places[0].Width := 60;
    Places[0].Height := 23;
    Request := Default(TTyDesignerRequest);
    Request.Operation := 'place';
    Request.Components := AName;
    Request.ParentName := AParent;
    Request.Name := ABeside;
    Request.Value := AWhere;
    Request.Payload := EncodeDesignPlaces(Places);
    Result := FHost.ChangeAs(Request);
  end;

  function Order(const ANames: array of string): Boolean;
  var
    Index, Last, Place: Integer;
  begin
    Last := 0;
    for Index := 0 to High(ANames) do
    begin
      Place := Pos('object ' + ANames[Index] + ':', FHost.Lfm);
      if Place <= Last then
        Exit(False);
      Last := Place;
    end;
    Result := True;
  end;

begin
  AssertTrue('the form opens: ' + FHost.Reason, FHost.Open(
    'object Form1: TForm1'#10'  Left = 0'#10'  Height = 200'#10 +
    '  Top = 0'#10'  Width = 300'#10'  ClientHeight = 200'#10 +
    '  ClientWidth = 300'#10 +
    '  object Panel1: TPanel'#10'    Left = 8'#10'    Height = 90'#10 +
    '    Top = 8'#10'    Width = 120'#10'    TabOrder = 0'#10 +
    '    object Edit1: TEdit'#10'      Left = 4'#10'      Height = 23'#10 +
    '      Top = 4'#10'      Width = 60'#10'      TabOrder = 0'#10 +
    '    end'#10'  end'#10 +
    '  object Button1: TButton'#10'    Left = 150'#10'    Height = 25'#10 +
    '    Top = 8'#10'    Width = 60'#10'    TabOrder = 1'#10'  end'#10 +
    '  object Pages1: TPageControl'#10'    Left = 8'#10'    Height = 90'#10 +
    '    Top = 104'#10'    Width = 200'#10'    ActivePage = Sheet1'#10 +
    '    TabIndex = 0'#10'    TabOrder = 2'#10 +
    '    object Sheet1: TTabSheet'#10'      Caption = ''1'''#10'    end'#10 +
    '    object Sheet2: TTabSheet'#10'      Caption = ''2'''#10'    end'#10 +
    '  end'#10 +
    '  object Timer1: TTimer'#10'    Left = 220'#10'    Top = 8'#10 +
    '  end'#10 +
    '  object Timer2: TTimer'#10'    Left = 250'#10'    Top = 8'#10 +
    '  end'#10'end'#10, FRoot + 'sample.lfm', SampleUnit));
  AssertTrue('a control goes into the panel: ' + FHost.Reason,
    PlaceAt('Button1', 'Panel1', 'Edit1', 'before'));
  AssertHas('at the place given', '    object Button1: TButton'#10 +
    '      Left = 12'#10, FHost.Lfm);
  AssertTrue('before the other', Order(['Panel1', 'Button1', 'Edit1']));
  AssertEquals('as one step', 'Move Button1', FHost.LastChange.LabelText);
  AssertTrue('and behind it: ' + FHost.Reason,
    PlaceAt('Button1', 'Panel1', 'Edit1', 'after'));
  AssertTrue('without moving elsewhere', Order(['Panel1', 'Edit1',
    'Button1']));
  AssertTrue('pages change places: ' + FHost.Reason,
    PlaceAt('Sheet2', 'Pages1', 'Sheet1', 'before'));
  AssertTrue('the second is first', Order(['Pages1', 'Sheet2', 'Sheet1']));
  AssertTrue('so do components that are not seen: ' + FHost.Reason,
    PlaceAt('Timer2', 'Form1', 'Timer1', 'before'));
  AssertTrue('the second timer is first', Order(['Timer2', 'Timer1']));
  AssertFalse('a control does not go into itself',
    PlaceAt('Panel1', 'Panel1', '', ''));
end;

function TDesignerWorkerTests.Drawn(AX, AY: Integer): LongWord;
begin
  Result := PLongWord(@FPicture[1 + (AY * FPictureWidth + AX) * 4])^ and
    $FFFFFF;
end;

procedure TDesignerWorkerTests.Draw;
var
  Answer: TTyDesignerResponse;
  Frame: TTyDesignFrame;
  Problem: string;
begin
  AssertTrue('a frame is drawn', FHost.AskFor(dsvFrame, Answer));
  AssertTrue('and described', DecodeDesignFrame(Answer.Payload, Frame,
    Problem));
  FPicture := ReadTestFile(Frame.FilePath);
  FPictureWidth := Frame.Width;
end;

procedure TDesignerWorkerTests.StandardControlsFollowTheSystemTheme;
begin
  OpenSample;
  Draw;
  AssertTrue('the face of a button is not the form''s own grey, as it is ' +
    'without the system theme', Drawn(260 + 8, 30 + 12) <> Drawn(250, 200));
end;

procedure TDesignerWorkerTests.APanelDrawsItsOwnCaption;
var
  Dark, X, Y: Integer;
begin
  OpenSample;
  Draw;
  Dark := 0;
  for Y := 30 + 40 to 30 + 60 do
    for X := 40 + 60 to 40 + 140 do
      if Drawn(X, Y) and $FF < $60 then
        Inc(Dark);
  AssertTrue('the caption stands in the middle of the panel: ' +
    IntToStr(Dark) + ' dark pixels', Dark > 20);
end;

procedure TDesignerWorkerTests.TheUpperControlCoversTheLower;

  function Coloured(const AName, AColor: string; ALeft: Integer): string;
  begin
    Result := '  object ' + AName + ': TPanel'#10'    Left = ' +
      IntToStr(ALeft) + #10'    Height = 60'#10'    Top = 20'#10 +
      '    Width = 80'#10'    BevelOuter = bvNone'#10'    Color = ' + AColor +
      #10'    ParentBackground = False'#10'    ParentColor = False'#10 +
      '  end'#10;
  end;

begin
  AssertTrue('the form opens: ' + FHost.Reason, FHost.Open(
    'object Form1: TForm1'#10'  Left = 0'#10'  Height = 200'#10 +
    '  Top = 0'#10'  Width = 300'#10'  ClientHeight = 200'#10 +
    '  ClientWidth = 300'#10 + Coloured('Lower', 'clRed', 20) +
    Coloured('Upper', 'clBlue', 60) + 'end'#10, FRoot + 'sample.lfm',
    SampleUnit));
  Draw;
  AssertEquals('the lower one shows where it is alone', $FF0000,
    Drawn(30, 40));
  AssertEquals('the later one is on top', $0000FF, Drawn(80, 40));
end;

procedure TDesignerWorkerTests.TheFrameIsRealPixels;
var
  Answer: TTyDesignerResponse;
  Bytes: RawByteString;
  Colours: TStringList;
  Frame: TTyDesignFrame;
  Index: Integer;
  Problem: string;
begin
  AssertTrue('the frame loads: ' + FHost.Reason, OpenFile(RepositoryRoot +
    'src' + PathDelim + 'ui' + PathDelim + 'tyfpcode.ui.problemsframe.lfm'));
  AssertTrue('a frame is drawn', FHost.AskFor(dsvFrame, Answer));
  AssertTrue('and described', DecodeDesignFrame(Answer.Payload, Frame,
    Problem));
  AssertTrue('of real pixels', Frame.Pixels);
  AssertEquals('as wide as the scene', FHost.Scene.Width, Frame.Width);
  Bytes := ReadTestFile(Frame.FilePath);
  AssertEquals('four bytes a pixel', Frame.Width * Frame.Height * 4,
    Length(Bytes));
  Colours := TStringList.Create;
  try
    Colours.Sorted := True;
    Colours.Duplicates := dupIgnore;
    Index := 1;
    while Index + 3 <= Length(Bytes) do
    begin
      Colours.Add(IntToHex(Ord(Bytes[Index]), 2) +
        IntToHex(Ord(Bytes[Index + 1]), 2) +
        IntToHex(Ord(Bytes[Index + 2]), 2));
      Inc(Index, 4 * 7);
    end;
    AssertTrue('the controls are drawn, not one flat colour: ' +
      IntToStr(Colours.Count) + ' colours', Colours.Count > 8);
  finally
    Colours.Free;
  end;
end;

procedure TDesignerWorkerTests.TheSceneGivesEveryControlItsPlace;
var
  Bounds: TRect;
begin
  OpenSample;
  AssertEquals('the form keeps its width', 400, FHost.Scene.Width);
  AssertEquals('and its place on the screen', 300, FHost.Scene.Left);
  AssertTrue('the panel is placed', DesignSceneBounds(FHost.Scene, 'Panel1',
    Bounds));
  AssertEquals('where the picture shows it', 40, Bounds.Left);
  AssertTrue('the label is placed', DesignSceneBounds(FHost.Scene, 'Label1',
    Bounds));
  AssertTrue('inside the panel: ' + IntToStr(Bounds.Left) + ',' +
    IntToStr(Bounds.Top), (Bounds.Left >= 50) and (Bounds.Top >= 42));
  AssertEquals('a point on the label finds it', 'Label1',
    DesignSceneHit(FHost.Scene, Bounds.Left + 2, Bounds.Top + 2));
end;

type
  TTyHostWindowSearch = record
    ProcessId: DWord;
    OnScreen: Integer;
  end;
  PTyHostWindowSearch = ^TTyHostWindowSearch;

function CountHostWindowOnScreen(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Desktop, Overlap, Bounds: TRect;
  Owner: DWord;
  Search: PTyHostWindowSearch;
begin
  Result := True;
  Search := PTyHostWindowSearch(AData);
  Owner := 0;
  GetWindowThreadProcessId(AWindow, @Owner);
  if (Owner <> Search^.ProcessId) or not IsWindowVisible(AWindow) then
    Exit;
  GetWindowRect(AWindow, Bounds);
  Desktop := Classes.Rect(GetSystemMetrics(SM_XVIRTUALSCREEN),
    GetSystemMetrics(SM_YVIRTUALSCREEN),
    GetSystemMetrics(SM_XVIRTUALSCREEN) + GetSystemMetrics(SM_CXVIRTUALSCREEN),
    GetSystemMetrics(SM_YVIRTUALSCREEN) + GetSystemMetrics(SM_CYVIRTUALSCREEN));
  if IntersectRect(Overlap, Bounds, Desktop) then
    Inc(Search^.OnScreen);
end;

procedure TDesignerWorkerTests.TheFormNeverShowsOnTheScreen;
var
  Answer: TTyDesignerResponse;
  Search: TTyHostWindowSearch;
begin
  AssertTrue('the form loads: ' + FHost.Reason, OpenFile(RepositoryRoot +
    'ide' + PathDelim + 'tyfpcode.mainform.lfm'));
  AssertTrue('a frame is drawn', FHost.AskFor(dsvFrame, Answer));
  Search.ProcessId := FHost.HostProcessId;
  Search.OnScreen := 0;
  AssertTrue('the host runs', Search.ProcessId <> 0);
  EnumWindows(@CountHostWindowOnScreen, LPARAM(@Search));
  AssertEquals('no host window is on the user''s screen', 0,
    Search.OnScreen);
end;

function CountHostTaskbarButton(AWindow: HWND; AData: LPARAM): BOOL; stdcall;
var
  Owner: DWord;
  Search: PTyHostWindowSearch;
  Style: LONG;
begin
  Result := True;
  Search := PTyHostWindowSearch(AData);
  Owner := 0;
  GetWindowThreadProcessId(AWindow, @Owner);
  if (Owner <> Search^.ProcessId) or not IsWindowVisible(AWindow) then
    Exit;
  Style := GetWindowLong(AWindow, GWL_EXSTYLE);
  if (Style and WS_EX_APPWINDOW <> 0) or
    ((GetWindow(AWindow, GW_OWNER) = 0) and
    (Style and WS_EX_TOOLWINDOW = 0)) then
    Inc(Search^.OnScreen);
end;

procedure TDesignerWorkerTests.TheDesignerHasNoButtonOnTheTaskbar;
var
  Answer: TTyDesignerResponse;
  Search: TTyHostWindowSearch;
begin
  OpenSample;
  AssertTrue('a frame is drawn', FHost.AskFor(dsvFrame, Answer));
  Search.ProcessId := FHost.HostProcessId;
  Search.OnScreen := 0;
  AssertTrue('the host runs', Search.ProcessId <> 0);
  EnumWindows(@CountHostTaskbarButton, LPARAM(@Search));
  AssertEquals('no window of the host has a taskbar button', 0,
    Search.OnScreen);
end;

procedure TDesignerWorkerTests.TheInspectorReadsTheRealProperties;
var
  Events, Index, Lists: Integer;
  Rows: TTyDesignRows;
begin
  OpenSample;
  AssertTrue('the button is inspected', FHost.Rows('Button1', Rows));
  AssertEquals('it names the class', 'TButton', Rows.ClassText);
  Events := 0;
  Lists := 0;
  for Index := 0 to High(Rows.Rows) do
  begin
    if Rows.Rows[Index].Kind = drkEvent then
      Inc(Events);
    if Rows.Rows[Index].List >= 0 then
      Inc(Lists);
  end;
  AssertTrue('Lazarus shows many properties: ' +
    IntToStr(Length(Rows.Rows) - Events), Length(Rows.Rows) - Events > 30);
  AssertTrue('and events: ' + IntToStr(Events), Events > 15);
  AssertTrue('with their value lists: ' + IntToStr(Lists), Lists > 10);
  AssertEquals('the real width', '75', FHost.ValueOf('Button1', 'Width'));
  AssertEquals('the real caption', 'Button1',
    FHost.ValueOf('Button1', 'Caption'));
  AssertEquals('the handler', 'Button1Click',
    FHost.ValueOf('Button1', 'OnClick'));
end;

procedure TDesignerWorkerTests.SeveralComponentsShowWhatTheyShare;
var
  Index: Integer;
  Mixed: Boolean;
  Rows: TTyDesignRows;
begin
  OpenSample;
  AssertTrue('two are inspected', FHost.Rows('Button1,Edit1', Rows));
  Mixed := False;
  for Index := 0 to High(Rows.Rows) do
  begin
    AssertTrue('a name belongs to one component', Rows.Rows[Index].Name <>
      'Text');
    if (Rows.Rows[Index].Name = 'Width') and
      (drfMixed in Rows.Rows[Index].Flags) then
      Mixed := True;
  end;
  AssertTrue('their widths differ', Mixed);
  AssertTrue('one value is given to both: ' + FHost.Reason,
    FHost.Change('set', 'Button1,Edit1', 'Width', '90'));
  AssertLines('both take it', Sample, FHost.Lfm, ['Width = 75',
    'Width = 80'], ['Width = 90', 'Width = 90']);
end;

procedure TDesignerWorkerTests.PropertiesThatReferToComponentsAreTold;
var
  Found: string;
  Index: Integer;
  Rows: TTyDesignRows;
begin
  OpenSample;
  AssertTrue('the button is inspected', FHost.Rows('Button1', Rows));
  Found := '';
  for Index := 0 to High(Rows.Rows) do
    if drfReference in Rows.Rows[Index].Flags then
      Found := Found + ' ' + Rows.Rows[Index].Name;
  AssertEquals('what points at another component, not what the button owns',
    ' Action PopupMenu', Found);
end;

procedure TDesignerWorkerTests.ASetPropertyTouchesOneLine;
begin
  OpenSample;
  AssertTrue('the caption is set: ' + FHost.Reason,
    FHost.Change('set', 'Button1', 'Caption', 'Save it'));
  AssertLines('nothing else moves', Sample, FHost.Lfm,
    ['Caption = ''Button1'''], ['Caption = ''Save it''']);
  AssertEquals('Undo has a name for it', 'Set Button1.Caption',
    FHost.LastChange.LabelText);
end;

procedure TDesignerWorkerTests.AValueOutsideItsTypeIsRefused;
begin
  OpenSample;
  AssertFalse('a word is no width',
    FHost.Change('set', 'Button1', 'Width', 'wide'));
  AssertTrue('the reason is given', FHost.Reason <> '');
  AssertEquals('and the value stays', '75',
    FHost.ValueOf('Button1', 'Width'));
  AssertFalse('an unknown alignment is refused',
    FHost.Change('set', 'Button1', 'Align', 'alSideways'));
  AssertEquals('and stays as well', 'alNone',
    FHost.ValueOf('Button1', 'Align'));
end;

procedure TDesignerWorkerTests.ASubPropertyIsSet;
begin
  OpenSample;
  AssertTrue('a font size is set: ' + FHost.Reason,
    FHost.Change('set', 'Button1', 'Font.Size', '14'));
  AssertHas('with the font', 'Font.Height = ', FHost.Lfm);
  OpenSample;
  AssertTrue('an anchor is added: ' + FHost.Reason,
    FHost.Change('set', 'Button1', 'Anchors.akRight', 'True'));
  AssertLines('as one set', Sample, FHost.Lfm, [],
    ['Anchors = [akTop, akLeft, akRight]']);
end;

procedure TDesignerWorkerTests.ResettingRemovesTheLine;
begin
  AssertTrue('a hidden button opens: ' + FHost.Reason, FHost.Open(
    StringReplace(Sample, '    TabOrder = 1'#10,
    '    TabOrder = 1'#10'    Visible = False'#10, []),
    FRoot + 'sample.lfm', SampleUnit));
  AssertTrue('Visible goes back to its default: ' + FHost.Reason,
    FHost.Change('reset', 'Button1', 'Visible'));
  AssertEquals('and leaves the text', Sample, FHost.Lfm);
end;

procedure TDesignerWorkerTests.MovingTouchesTheLinesOfThePlace;
begin
  OpenSample;
  AssertTrue('the button moves: ' + FHost.Reason,
    FHost.Place('Button1', 248, 40, 75, 25));
  AssertLines('two lines change', Sample, FHost.Lfm,
    ['Top = 30', 'Left = 260'], ['Left = 248', 'Top = 40']);
end;

procedure TDesignerWorkerTests.CreatingAndDeletingLeavesTheTextAsItWas;
begin
  OpenSample;
  AssertTrue('a check box is placed: ' + FHost.Reason,
    FHost.CreateOn('TCheckBox', 'Panel1', 16, 48));
  AssertHas('in the panel', '    object CheckBox1: TCheckBox'#10 +
    '      Left = 16'#10, FHost.Lfm);
  AssertEquals('it is selected', 'CheckBox1',
    FHost.LastChange.Selection[0]);
  AssertTrue('it goes again: ' + FHost.Reason,
    FHost.Change('delete', 'CheckBox1'));
  AssertEquals('and leaves no trace', Sample, FHost.Lfm);
end;

procedure TDesignerWorkerTests.AComponentIsNamedLikeInLazarus;
begin
  OpenSample;
  AssertTrue(FHost.CreateOn('TButton', 'Form1', 8, 200));
  AssertHas('the next free number', 'object Button2: TButton', FHost.Lfm);
  AssertTrue(FHost.CreateOn('TTyButton', 'Form1', 8, 240));
  AssertHas('without the T', 'object TyButton1: TTyButton', FHost.Lfm);
end;

procedure TDesignerWorkerTests.AnAddedComponentFindsAFreePlace;
const
  UnitHead = 'unit unit1;'#10'interface'#10'uses Forms, tyControls.Form, ' +
    'tyControls.Dialogs;'#10'type'#10'  TForm1 = class(';
  UnitTail = ')'#10'  end;'#10'implementation'#10'end.'#10;

  procedure AssertPlace(const AMessage, AName: string; ALeft,
    ATop: Integer);
  begin
    AssertEquals(AMessage, Format('%d,%d', [ALeft, ATop]),
      FHost.ValueOf(AName, 'Left') + ',' + FHost.ValueOf(AName, 'Top'));
  end;

begin
  AssertTrue('a form with a title bar opens: ' + FHost.Reason,
    FHost.Open(TyFormTemplateLfm('Form1', True), 'unit1.lfm', UnitHead +
    'TTyForm' + UnitTail));
  AssertTrue(FHost.AddTo('TTyButton', 'Form1'));
  AssertPlace('it stands below the title bar', 'TyButton1', 8, 40);
  AssertTrue(FHost.AddTo('TTyEdit', 'Form1'));
  AssertPlace('the next one leaves it in sight', 'TyEdit1', 16, 48);
  AssertTrue(FHost.CreateOn('TTyLabel', 'Form1', 8, 8));
  AssertPlace('a pointed place is taken as it is', 'TyLabel1', 8, 8);
  AssertTrue('a dialog opens: ' + FHost.Reason, FHost.Open(
    'object Form1: TForm1'#10'  Height = 320'#10'  Width = 480'#10 +
    '  Caption = ''Form1'''#10'end'#10, 'unit1.lfm', UnitHead +
    'TTyDialog' + UnitTail));
  AssertTrue(FHost.AddTo('TTyButton', 'Form1'));
  AssertPlace('below the title bar the dialog made itself', 'TyButton1', 8,
    40);
end;

procedure TDesignerWorkerTests.RenamingTakesTheHandlersAlong;
begin
  OpenSample;
  AssertTrue('the button is renamed: ' + FHost.Reason,
    FHost.Change('rename', 'Button1', '', 'SaveButton'));
  AssertHas('in the text', 'object SaveButton: TButton', FHost.Lfm);
  AssertHas('its handler follows', 'OnClick = SaveButtonClick', FHost.Lfm);
  AssertEquals('one method to rename', 1,
    Length(FHost.LastChange.Renames));
  AssertFalse('a taken name is refused',
    FHost.Change('rename', 'SaveButton', '', 'Edit1'));
  AssertFalse('and so is no name',
    FHost.Change('rename', 'SaveButton', '', '1st'));
  AssertTrue('the form is renamed: ' + FHost.Reason,
    FHost.Change('rename', 'Form1', '', 'MainWindow'));
  AssertHas('with its class', 'object MainWindow: TMainWindow', FHost.Lfm);
end;

procedure TDesignerWorkerTests.AnEventIsAssignedCreatedAndCleared;
begin
  OpenSample;
  AssertTrue('an existing method is chosen: ' + FHost.Reason,
    FHost.Change('event', 'Edit1', 'OnDblClick', 'Button1Click'));
  AssertHas('and written', 'OnDblClick = Button1Click', FHost.Lfm);
  AssertTrue('a double click makes one: ' + FHost.Reason,
    FHost.Change('edit', 'Edit1', 'OnKeyDown'));
  AssertHas('named like in Lazarus', 'OnKeyDown = Edit1KeyDown', FHost.Lfm);
  AssertEquals('the window is told to show it', 'Edit1KeyDown',
    FHost.LastChange.ShowMethod);
  AssertEquals('and what to declare', 'procedure(Sender: TObject; ' +
    'var Key: Word; Shift: TShiftState)',
    FHost.LastChange.Methods[0].Signature);
  AssertTrue('the event is cleared: ' + FHost.Reason,
    FHost.Change('event', 'Edit1', 'OnKeyDown', ''));
  AssertTrue('and gone', Pos('Edit1KeyDown', FHost.Lfm) = 0);
end;

procedure TDesignerWorkerTests.AssigningAnotherParentKeepsTheComponent;
var
  Places: TTyDesignPlaces;
  Request: TTyDesignerRequest;
begin
  OpenSample;
  SetLength(Places, 1);
  Places[0].Name := 'Button1';
  Places[0].Left := 8;
  Places[0].Top := 60;
  Places[0].Width := 75;
  Places[0].Height := 25;
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'parent';
  Request.Components := 'Button1';
  Request.ParentName := 'Panel1';
  Request.Payload := EncodeDesignPlaces(Places);
  AssertTrue('the button moves into the panel: ' + FHost.Reason,
    FHost.ChangeAs(Request));
  AssertHas('and stands there', '    object Button1: TButton'#10 +
    '      Left = 8'#10, FHost.Lfm);
  AssertHas('with its handler', 'OnClick = Button1Click', FHost.Lfm);
end;

procedure TDesignerWorkerTests.OrderAndTabOrderChange;
var
  Edit: Integer;
begin
  OpenSample;
  AssertTrue('the tab order is given: ' + FHost.Reason,
    FHost.Change('taborder', 'Edit1,Button1,Panel1'));
  Edit := DesignSceneIndexOf(FHost.Scene, 'Edit1');
  AssertEquals('the edit comes first', 0, FHost.Scene.Items[Edit].TabOrder);
  AssertTrue('the panel comes to the front: ' + FHost.Reason,
    FHost.Change('order', 'Panel1', '', 'front'));
  AssertTrue('and is written last', Pos('object Panel1', FHost.Lfm) >
    Pos('object Edit1', FHost.Lfm));
end;

procedure TDesignerWorkerTests.CopyAndPasteMakesNamesOfItsOwn;
var
  Answer: TTyDesignerResponse;
  Copied: string;
  Request: TTyDesignerRequest;
begin
  OpenSample;
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvCopy;
  Request.Components := 'Panel1';
  AssertTrue('the panel is copied', FHost.Ask(Request, Answer) and
    (Answer.Outcome = dvoOk));
  Copied := Answer.Payload;
  AssertHas('as text with its children', 'object Label1: TLabel', Copied);
  Request := Default(TTyDesignerRequest);
  Request.Operation := 'paste';
  Request.ParentName := 'Form1';
  Request.Payload := Copied;
  AssertTrue('it is pasted: ' + FHost.Reason, FHost.ChangeAs(Request));
  AssertHas('under a free name', 'object Panel2: TPanel', FHost.Lfm);
  AssertHas('and so is its child', 'object Label2: TLabel', FHost.Lfm);
  AssertEquals('the copy is selected', 'Panel2',
    FHost.LastChange.Selection[0]);
end;

procedure TDesignerWorkerTests.TheHandlersOfAFormAreReported;
begin
  OpenSample;
  AssertEquals('the form has one handler', 1, Length(FHost.Scene.Handlers));
  AssertEquals('by name', 'Button1Click', FHost.Scene.Handlers[0].Name);
  AssertEquals('and by what it takes', 'procedure(Sender: TObject)',
    FHost.Scene.Handlers[0].Signature);
end;

procedure TDesignerWorkerTests.VerbsAreOfferedAndRun;
var
  Answer: TTyDesignerResponse;
  Index: Integer;
  Problem: string;
  Request: TTyDesignerRequest;
  Verbs: TTyDesignVerbs;
begin
  OpenSample;
  AssertTrue(FHost.CreateOn('TPageControl', 'Form1', 8, 160));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvVerbs;
  Request.Components := 'PageControl1';
  AssertTrue('the page control has verbs', FHost.Ask(Request, Answer) and
    DecodeDesignVerbs(Answer.Payload, Verbs, Problem));
  AssertTrue('Lazarus''s own editor offers several: ' +
    IntToStr(Length(Verbs)), Length(Verbs) > 3);
  for Index := 0 to High(Verbs) do
    if Pos('Add', Verbs[Index].Caption) > 0 then
    begin
      AssertTrue('adding a page works: ' + FHost.Reason,
        FHost.Change('verb', 'PageControl1', '', IntToStr(Index)));
      Break;
    end;
  AssertHas('the page is written', 'object TabSheet1: TTabSheet', FHost.Lfm);
end;

procedure TDesignerWorkerTests.ATabOfAPageControlTakesAPress;
var
  Answer: TTyDesignerResponse;
  Change: TTyDesignChange;
  Problem: string;
  Request: TTyDesignerRequest;
begin
  AssertTrue('two pages open: ' + FHost.Reason, FHost.Open(
    'object Form1: TForm1'#10'  Left = 0'#10'  Height = 200'#10 +
    '  Top = 0'#10'  Width = 300'#10 +
    '  object Pages: TPageControl'#10'    Left = 0'#10'    Height = 150'#10 +
    '    Top = 0'#10'    Width = 280'#10'    ActivePage = First'#10 +
    '    TabIndex = 0'#10'    TabOrder = 0'#10 +
    '    object First: TTabSheet'#10'      Caption = ''First'''#10 +
    '    end'#10'    object Second: TTabSheet'#10 +
    '      Caption = ''Second'''#10'    end'#10'  end'#10'end'#10,
    FRoot + 'sample.lfm', SampleUnit));
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvPress;
  Request.Components := 'Pages';
  Request.Left := 60;
  Request.Top := 8;
  AssertTrue('the press is answered', FHost.Ask(Request, Answer) and
    (Answer.Outcome = dvoOk));
  AssertTrue('the tab took it: ' + Answer.Reason, Answer.Payload <> '');
  AssertTrue('and says what changed', DecodeDesignChange(Answer.Payload,
    Change, Problem));
  AssertHas('the second page shows', 'ActivePage = Second', Change.Lfm);
end;

procedure TDesignerWorkerTests.AStaleRequestIsRefused;
var
  Answer: TTyDesignerResponse;
  Request: TTyDesignerRequest;
begin
  OpenSample;
  Request := Default(TTyDesignerRequest);
  Request.Verb := dsvInspect;
  Request.Components := 'NoSuchThing';
  AssertTrue('an unknown name answers without rows', FHost.Ask(Request,
    Answer) and (Answer.Outcome = dvoOk));
  AssertFalse('an unknown component cannot be changed',
    FHost.Change('set', 'NoSuchThing', 'Width', '5'));
  AssertHas('and is named', 'NoSuchThing', FHost.Reason);
end;

procedure TDesignerWorkerTests.OpeningAndTheCatalogNeedNoRevision;
var
  Items: TTyDesignComponents;
begin
  OpenSample;
  FHost.Unaware := True;
  try
    AssertTrue('the catalog is asked for before the first answer: ' +
      FHost.Reason, FHost.Catalog(Items));
    AssertTrue('and another form while a change is on its way: ' +
      FHost.Reason, FHost.Open(Sample, FRoot + 'sample.lfm', SampleUnit));
  finally
    FHost.Unaware := False;
  end;
end;

procedure TDesignerWorkerTests.EveryFormOfTyFPCodeOpensAndDraws;
var
  Answer: TTyDesignerResponse;
  Failures: TStringList;
  Folder: string;
  Found: TSearchRec;
  Opened: Integer;
begin
  Failures := TStringList.Create;
  try
    Opened := 0;
    for Folder in TStringArray.Create(RepositoryRoot + 'ide' + PathDelim, RepositoryRoot +
      'src' + PathDelim + 'ui' + PathDelim) do
      if FindFirst(Folder + '*.lfm', faAnyFile, Found) = 0 then
      try
        repeat
          Inc(Opened);
          if not OpenFile(Folder + Found.Name) then
            Failures.Add(Found.Name + ': ' + FHost.Reason)
          else if not FHost.AskFor(dsvFrame, Answer) or
            (Pos('"pixels":true', Answer.Payload) = 0) then
            Failures.Add(Found.Name + ' draws no picture: ' +
              Answer.Reason);
        until FindNext(Found) <> 0;
      finally
        SysUtils.FindClose(Found);
      end;
    AssertTrue('the forms were found', Opened >= 20);
    AssertEquals('every form opens and draws: ' + Failures.Text, 0,
      Failures.Count);
  finally
    Failures.Free;
  end;
end;

procedure TDesignerWorkerTests.EveryComponentCanBePlacedShownAndDeleted;
const
  NeedsWhatIsNotHere = ' TPQTEventMonitor TFBEventMonitor TFrame ';
var
  Before, Failures: string;
  Index, Placed: Integer;
  Items: TTyDesignComponents;
  Rows: TTyDesignRows;
begin
  AssertTrue('the catalog comes', FHost.Catalog(Items));
  OpenSample;
  Before := FHost.Lfm;
  Failures := '';
  Placed := 0;
  for Index := 0 to High(Items.Items) do
  begin
    if (Items.Items[Index].Page = '') or
      (Pos(' ' + Items.Items[Index].ClassText + ' ',
      NeedsWhatIsNotHere) > 0) then
      Continue;
    if not FHost.CreateOn(Items.Items[Index].ClassText, 'Form1', 8, 160) then
      Failures := Failures + Items.Items[Index].ClassText +
        ' cannot be placed: ' + FHost.Reason + LineEnding
    else if not FHost.Rows(FHost.LastChange.Selection[0], Rows) or
      (Length(Rows.Rows) = 0) then
      Failures := Failures + Items.Items[Index].ClassText +
        ' shows no properties: ' + FHost.Reason + LineEnding
    else if not FHost.Change('delete', FHost.LastChange.Selection[0]) then
      Failures := Failures + Items.Items[Index].ClassText +
        ' cannot be deleted: ' + FHost.Reason + LineEnding
    else if FHost.Lfm <> Before then
      Failures := Failures + Items.Items[Index].ClassText +
        ' leaves something behind' + LineEnding
    else
      Inc(Placed);
    if FHost.Exited then
      Break;
    if FHost.Lfm <> Before then
      AssertTrue('the form opens again', FHost.Open(Before,
        FRoot + 'sample.lfm', SampleUnit));
  end;
  AssertEquals('every component of the palette works', '', Failures);
  AssertTrue('and there are many: ' + IntToStr(Placed), Placed > 400);
end;

procedure TDesignerWorkerTests.AChangeAndItsOppositeLeaveTheText;
var
  Before: string;
begin
  AssertTrue('a frame of TyFPCode opens: ' + FHost.Reason,
    OpenFile(RepositoryRoot + 'src' + PathDelim + 'ui' + PathDelim +
    'tyfpcode.ui.tasksframe.lfm'));
  Before := FHost.Lfm;
  AssertTrue('a tag is given: ' + FHost.Reason,
    FHost.Change('set', FHost.Scene.RootName, 'Tag', '7'));
  AssertTrue('and written', Pos('Tag = 7', FHost.Lfm) > 0);
  AssertTrue('and taken back: ' + FHost.Reason,
    FHost.Change('set', FHost.Scene.RootName, 'Tag', '0'));
  AssertEquals('the text is as it was', Before, FHost.Lfm);
end;

initialization
  RegisterTest(TDesignerWorkerTests);
finalization
  SharedHost.Free;
end.
