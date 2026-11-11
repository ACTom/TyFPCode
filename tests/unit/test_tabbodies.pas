unit test_tabbodies;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.editortabs,
  tyfpcode.ui.tabbody;

type
  TRecordingBody = class(TInterfacedObject, ITyTabBody)
  private
    FLog: TStrings;
    FName: string;
  public
    constructor Create(ALog: TStrings; const AName: string);
    procedure ShowTab(const ATab: TTyEditorTab);
    procedure HideBody;
  end;

  TTabBodiesTests = class(TTestCase)
  private
    FLog: TStringList;
    FBodies: TTyTabBodies;
    function TabOf(AKind: TTyEditorTabKind): TTyEditorTab;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ShowingAKindHidesTheOtherKind;
    procedure ShowingTheSameKindKeepsItsBody;
    procedure AnUnregisteredKindRaises;
  end;

implementation

constructor TRecordingBody.Create(ALog: TStrings; const AName: string);
begin
  inherited Create;
  FLog := ALog;
  FName := AName;
end;

procedure TRecordingBody.ShowTab(const ATab: TTyEditorTab);
begin
  FLog.Add('show ' + FName + ' ' + ATab.Path);
end;

procedure TRecordingBody.HideBody;
begin
  FLog.Add('hide ' + FName);
end;

procedure TTabBodiesTests.SetUp;
begin
  inherited SetUp;
  FLog := TStringList.Create;
  FBodies := TTyTabBodies.Create;
end;

procedure TTabBodiesTests.TearDown;
begin
  FBodies.Free;
  FLog.Free;
  inherited TearDown;
end;

function TTabBodiesTests.TabOf(AKind: TTyEditorTabKind): TTyEditorTab;
begin
  Result := Default(TTyEditorTab);
  Result.Kind := AKind;
  Result.Path := 'p';
end;

procedure TTabBodiesTests.ShowingAKindHidesTheOtherKind;
begin
  FBodies.Register(etkWelcome, TRecordingBody.Create(FLog, 'welcome'));
  FBodies.Register(etkCode, TRecordingBody.Create(FLog, 'code'));
  FBodies.Show(TabOf(etkWelcome));
  FBodies.Show(TabOf(etkCode));
  AssertEquals('the welcome body shows, hides, then the code body shows',
    'show welcome p|hide welcome|show code p',
    StringReplace(Trim(FLog.Text), LineEnding, '|', [rfReplaceAll]));
  FLog.Clear;
  FBodies.HideAll;
  AssertEquals('hiding all hides the shown body', 'hide code',
    Trim(FLog.Text));
  FLog.Clear;
  FBodies.HideAll;
  AssertEquals('hiding all twice hides nothing more', 0, FLog.Count);
end;

procedure TTabBodiesTests.ShowingTheSameKindKeepsItsBody;
begin
  FBodies.Register(etkCode, TRecordingBody.Create(FLog, 'code'));
  FBodies.Show(TabOf(etkCode));
  FBodies.Show(TabOf(etkCode));
  AssertEquals('the body is shown twice and never hidden',
    'show code p|show code p',
    StringReplace(Trim(FLog.Text), LineEnding, '|', [rfReplaceAll]));
end;

procedure TTabBodiesTests.AnUnregisteredKindRaises;
var
  Raised: Boolean;
  Text: string;
begin
  FBodies.Register(etkWelcome, TRecordingBody.Create(FLog, 'welcome'));
  FBodies.Show(TabOf(etkWelcome));
  Raised := False;
  try
    FBodies.Show(TabOf(etkModule));
  except
    on E: ETyTabBodyError do
    begin
      Raised := True;
      Text := E.Message;
    end;
  end;
  AssertTrue('an unregistered kind raises', Raised);
  AssertEquals('with the contract text',
    'No body is registered for this tab kind.', Text);
  AssertEquals('and the shown body stays shown', 1, FLog.Count);
end;

initialization
  RegisterTest(TTabBodiesTests);
end.
