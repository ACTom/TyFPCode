unit test_outputchannels;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.build.outputsurface, tyfpcode.build.outputchannels;

type
  TRecordingSurface = class(TInterfacedObject, ITyOutputSurface)
  private
    FClears: Integer;
    FRows: TStringList;
    FScrolls: Integer;
    FUpdateDepth: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
    property Clears: Integer read FClears;
    property Rows: TStringList read FRows;
    property Scrolls: Integer read FScrolls;
    property UpdateDepth: Integer read FUpdateDepth;
  end;

  TOutputChannelsTests = class(TTestCase)
  private
    FChannels: TTyOutputChannels;
    FRecorder: TRecordingSurface;
    FRecorderRef: ITyOutputSurface;
    FShownChanges: Integer;
    procedure CountShownChange(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheBuildChannelIsShownFirst;
    procedure AHiddenChannelKeepsItsRowsOffTheSurface;
    procedure ShowingAChannelReplaysItsRows;
    procedure ShowingTheShownChannelChangesNothing;
    procedure EachChannelHasItsCaption;
    procedure RowTextMatchesTheSurface;
  end;

implementation

constructor TRecordingSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TRecordingSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

function TRecordingSurface.IsScrolledToEnd: Boolean;
begin
  Result := True;
end;

procedure TRecordingSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TRecordingSurface.BeginUpdate;
begin
  Inc(FUpdateDepth);
end;

procedure TRecordingSurface.Clear;
begin
  Inc(FClears);
  FRows.Clear;
end;

procedure TRecordingSurface.EndUpdate;
begin
  Dec(FUpdateDepth);
end;

procedure TRecordingSurface.RemoveRows(AIndex, ACount: Integer);
var
  I: Integer;
begin
  for I := 1 to ACount do
    FRows.Delete(AIndex);
end;

procedure TRecordingSurface.ReplaceRow(AIndex: Integer; const AText: string);
begin
  FRows[AIndex] := AText;
end;

procedure TRecordingSurface.ScrollToEnd;
begin
  Inc(FScrolls);
end;

procedure TOutputChannelsTests.SetUp;
begin
  inherited SetUp;
  FRecorder := TRecordingSurface.Create;
  FRecorderRef := FRecorder;
  FChannels := TTyOutputChannels.Create(FRecorderRef);
  FShownChanges := 0;
  FChannels.OnShownChange := @CountShownChange;
end;

procedure TOutputChannelsTests.TearDown;
begin
  FreeAndNil(FChannels);
  FRecorder := nil;
  FRecorderRef := nil;
  inherited TearDown;
end;

procedure TOutputChannelsTests.CountShownChange(Sender: TObject);
begin
  Inc(FShownChanges);
end;

procedure TOutputChannelsTests.TheBuildChannelIsShownFirst;
begin
  AssertTrue('the build channel is shown first', FChannels.Shown = tocBuild);
  FChannels.View(tocBuild).AppendLine('compiling');
  AssertEquals('a build row reaches the surface', 1, FRecorder.Rows.Count);
  AssertEquals('the row is the build row', 'compiling', FRecorder.Rows[0]);
end;

procedure TOutputChannelsTests.AHiddenChannelKeepsItsRowsOffTheSurface;
var
  ClearsBefore: Integer;
begin
  ClearsBefore := FRecorder.Clears;
  FChannels.View(tocRun).AppendLine('hello from the program');
  FChannels.View(tocRun).AppendText(UTF8String('more'#10), tooStandardOutput);
  AssertEquals('a hidden channel writes nothing to the surface', 0,
    FRecorder.Rows.Count);
  AssertEquals('the hidden channel kept its rows', 2,
    FChannels.View(tocRun).RowCount);
  FChannels.View(tocRun).Clear;
  AssertEquals('clearing a hidden channel leaves the surface alone',
    ClearsBefore, FRecorder.Clears);
end;

procedure TOutputChannelsTests.ShowingAChannelReplaysItsRows;
var
  I: Integer;
  RunView: TTyOutputView;
begin
  RunView := FChannels.View(tocRun);
  RunView.RowLimit := 8;
  for I := 1 to 20 do
    RunView.AppendLine('run ' + IntToStr(I));
  FChannels.View(tocBuild).AppendLine('a build row');
  AssertTrue('the run channel discarded rows', RunView.Truncated);
  FChannels.Show(tocRun);
  AssertEquals('the surface holds exactly the run rows', RunView.RowCount,
    FRecorder.Rows.Count);
  AssertEquals('the truncation marker is replayed first',
    OutputViewTruncationMarker, FRecorder.Rows[0]);
  AssertEquals('the newest row is last', 'run 20',
    FRecorder.Rows[FRecorder.Rows.Count - 1]);
  AssertEquals('the replay keeps the order', 'run 15', FRecorder.Rows[
    FRecorder.Rows.Count - 6]);
  AssertEquals('the replay is bracketed by the update calls', 0,
    FRecorder.UpdateDepth);
  AssertTrue('the replay scrolls to the end', FRecorder.Scrolls >= 1);
  AssertEquals('the change is announced once', 1, FShownChanges);
  FChannels.Show(tocBuild);
  AssertEquals('showing build again replays its row', 1,
    FRecorder.Rows.Count);
  AssertEquals('the build row is back', 'a build row', FRecorder.Rows[0]);
end;

procedure TOutputChannelsTests.ShowingTheShownChannelChangesNothing;
var
  ClearsBefore: Integer;
begin
  FChannels.View(tocBuild).AppendLine('one');
  ClearsBefore := FRecorder.Clears;
  FChannels.Show(tocBuild);
  AssertEquals('the recorder sees no Clear', ClearsBefore, FRecorder.Clears);
  AssertEquals('the rows stay', 1, FRecorder.Rows.Count);
  AssertEquals('nothing is announced', 0, FShownChanges);
end;

procedure TOutputChannelsTests.EachChannelHasItsCaption;
begin
  AssertEquals('Build', OutputChannelCaption(tocBuild));
  AssertEquals('Run', OutputChannelCaption(tocRun));
  AssertEquals('Language', OutputChannelCaption(tocLanguage));
  AssertEquals('Documentation', OutputChannelCaption(tocDocumentation));
  AssertEquals('TyFPCode', OutputChannelCaption(tocWorkbench));
end;

procedure TOutputChannelsTests.RowTextMatchesTheSurface;
var
  Build: TTyOutputView;
  I: Integer;
begin
  Build := FChannels.View(tocBuild);
  Build.RowLimit := 6;
  for I := 1 to 12 do
    Build.AppendLine('row ' + IntToStr(I));
  AssertTrue('the view discarded rows', Build.Truncated);
  AssertEquals('as many rows as the surface', FRecorder.Rows.Count,
    Build.RowCount);
  for I := 0 to Build.RowCount - 1 do
    AssertEquals('row ' + IntToStr(I), FRecorder.Rows[I], Build.RowText(I));
  AssertEquals('the marker is the first row', OutputViewTruncationMarker,
    Build.RowText(0));
  AssertEquals('an index past the end is empty', '', Build.RowText(99));
end;

initialization
  RegisterTest(TOutputChannelsTests);

end.
