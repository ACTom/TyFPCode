unit test_multiviewadapter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.document, tyfpcode.multiview.registry,
  tyfpcode.multiview.adapter;

type
  TFakeViewSurface = class(TInterfacedObject, ITyViewSurface)
  private
    FText: UnicodeString;
    FOnChange: TNotifyEvent;
  public
    function GetText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetOnChange(AOnChange: TNotifyEvent);
  end;

  TMultiViewAdapterTests = class(TTestCase)
  private
    FRoot: string;
    FPath: string;
    FDocument: TTyDocument;
    FViews: TTyDocumentViews;
    FAdapter: TTyMultiViewAdapter;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure PeerRefreshCarriesNoSecondVersionBump;
    procedure ThirdViewFoldRoundTripsThroughSideStorage;
    procedure FoldClientIndexTwoRaisesLoudly;
  end;

implementation

const
  FirstText = 'program first;'#10'begin'#10'end.'#10;
  SecondText = 'program second;'#10'begin'#10'writeln(1);'#10'end.'#10;

function TFakeViewSurface.GetText: UnicodeString;
begin
  Result := FText;
end;

procedure TFakeViewSurface.SetText(const AText: UnicodeString);
begin
  FText := AText;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFakeViewSurface.SetOnChange(AOnChange: TNotifyEvent);
begin
  FOnChange := AOnChange;
end;

procedure TMultiViewAdapterTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-multiadapter-');
  FPath := WriteSource('first.pas', FirstText);
  FDocument := TTyDocument.Load(FPath);
  FViews := TTyDocumentViews.Create(FDocument);
  FAdapter := TTyMultiViewAdapter.Create(FViews);
end;

procedure TMultiViewAdapterTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FAdapter.Free;
  FAdapter := nil;
  FViews.Free;
  FViews := nil;
  FDocument.Free;
  FDocument := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the multiadapter temp directory is removed: ' + FailedPath, Removed);
end;

function TMultiViewAdapterTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMultiViewAdapterTests.PeerRefreshCarriesNoSecondVersionBump;
var
  FirstSurface: TFakeViewSurface;
  SecondSurface: TFakeViewSurface;
  FirstFace: ITyViewSurface;
  SecondFace: ITyViewSurface;
  FirstId, SecondId: Integer;
  BaseVersion: QWord;
begin
  FirstSurface := TFakeViewSurface.Create;
  FirstFace := FirstSurface;
  SecondSurface := TFakeViewSurface.Create;
  SecondFace := SecondSurface;
  FirstId := FAdapter.AttachSurface(FirstFace);
  SecondId := FAdapter.AttachSurface(SecondFace);
  AssertTrue('the first surface shows the document text',
    FirstFace.GetText = FDocument.Text);
  AssertTrue('the second surface shows the document text',
    SecondFace.GetText = FDocument.Text);
  BaseVersion := FDocument.Version;
  FirstFace.SetText(UnicodeString(SecondText));
  AssertEquals('one surface edit bumps the document version exactly once',
    BaseVersion + 1, FDocument.Version);
  AssertTrue('the peer refreshes within the same dispatch',
    SecondFace.GetText = UnicodeString(SecondText));
  AssertEquals('the peer refresh creates no second version bump',
    BaseVersion + 1, FDocument.Version);
  AssertTrue('the committer converges on the document version',
    FViews.SeenVersion(FirstId) = FDocument.Version);
  AssertTrue('the peer converges on the document version',
    FViews.SeenVersion(SecondId) = FDocument.Version);
end;

procedure TMultiViewAdapterTests.ThirdViewFoldRoundTripsThroughSideStorage;
var
  FirstFace, SecondFace, ThirdFace: ITyViewSurface;
  ThirdId: Integer;
  Sent: TTyFoldRanges;
  ReadBack: TTyFoldRanges;
begin
  FirstFace := TFakeViewSurface.Create;
  SecondFace := TFakeViewSurface.Create;
  ThirdFace := TFakeViewSurface.Create;
  FAdapter.AttachSurface(FirstFace);
  FAdapter.AttachSurface(SecondFace);
  ThirdId := FAdapter.AttachSurface(ThirdFace);
  SetLength(Sent, 1);
  Sent[0].StartPos.Line := 2;
  Sent[0].StartPos.Column := 1;
  Sent[0].EndPos.Line := 3;
  Sent[0].EndPos.Column := 1;
  FAdapter.SetSideFold(ThirdId, Sent);
  ReadBack := FAdapter.SideFold(ThirdId);
  AssertEquals('the third view fold round-trips one range', 1, Length(ReadBack));
  AssertEquals('the third view fold keeps the start line', 2, ReadBack[0].StartPos.Line);
  AssertEquals('the third view fold keeps the start column', 1, ReadBack[0].StartPos.Column);
  AssertEquals('the third view fold keeps the end line', 3, ReadBack[0].EndPos.Line);
  AssertEquals('the third view fold keeps the end column', 1, ReadBack[0].EndPos.Column);
end;

procedure TMultiViewAdapterTests.FoldClientIndexTwoRaisesLoudly;
var
  Refused: Boolean;
  RefusalText: string;
begin
  FAdapter.CheckFoldClientIndex(0);
  FAdapter.CheckFoldClientIndex(1);
  Refused := False;
  RefusalText := '';
  try
    FAdapter.CheckFoldClientIndex(2);
  except
    on E: Exception do
    begin
      Refused := True;
      RefusalText := E.Message;
    end;
  end;
  AssertTrue('fold-client index 2 raises loudly', Refused);
  AssertTrue('the refusal names the fold-client index',
    Pos('fold-client', RefusalText) > 0);
end;

initialization
  RegisterTest(TMultiViewAdapterTests);

end.
