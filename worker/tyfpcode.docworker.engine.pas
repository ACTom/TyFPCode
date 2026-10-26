unit tyfpcode.docworker.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.doc.sources, tyfpcode.doc.protocol;

const
  DocWorkerSearchCap = 50;

type
  TTyDocWorkerEngine = class
  private
    FIndex: TTyDocIndex;
    FNextGeneration: Int64;
    procedure AnswerLookup(const ARequest: TTyDocRequest;
      var AResponse: TTyDocResponse);
    procedure AnswerSearch(const ARequest: TTyDocRequest;
      var AResponse: TTyDocResponse);
  public
    constructor Create;
    destructor Destroy; override;
    function Handle(const ARequest: TTyDocRequest): TTyDocResponse;
    function ActiveGeneration: Int64;
  end;

implementation

constructor TTyDocWorkerEngine.Create;
begin
  inherited Create;
  FIndex := TTyDocIndex.Create;
  FNextGeneration := 0;
end;

destructor TTyDocWorkerEngine.Destroy;
begin
  FIndex.Free;
  inherited Destroy;
end;

function TTyDocWorkerEngine.ActiveGeneration: Int64;
begin
  Result := FIndex.Active.GenerationId;
end;

procedure TTyDocWorkerEngine.AnswerLookup(const ARequest: TTyDocRequest;
  var AResponse: TTyDocResponse);
begin
  AResponse.Generation := FIndex.Active.GenerationId;
  AResponse.ContentHash := FIndex.Active.ContentHash;
  if not FIndex.Active.IsValid then
  begin
    AResponse.Outcome := doEmpty;
    Exit;
  end;
  AResponse.MismatchWarning := MismatchWarningFor(ARequest.WantedVersion,
    FIndex.ActiveSource);
  if not FIndex.FindInActive(ARequest.SymbolName) then
  begin
    AResponse.Outcome := doEmpty;
    Exit;
  end;
  AResponse.AddItem(ARequest.SymbolName,
    'documented in ' + FIndex.ActiveSource.SourceId,
    FIndex.ActiveSource.Origin, 0, 0, 0);
  AResponse.Outcome := doOk;
end;

procedure TTyDocWorkerEngine.AnswerSearch(const ARequest: TTyDocRequest;
  var AResponse: TTyDocResponse);
var
  Index: Integer;
  LoweredQuery: string;
  Name: string;
  Shown: Integer;
begin
  AResponse.Generation := FIndex.Active.GenerationId;
  AResponse.ContentHash := FIndex.Active.ContentHash;
  if not FIndex.Active.IsValid then
  begin
    AResponse.Outcome := doEmpty;
    Exit;
  end;
  AResponse.SearchedCount := FIndex.ActiveEntryCount;
  LoweredQuery := LowerCase(ARequest.Query);
  Shown := 0;
  for Index := 0 to FIndex.ActiveEntryCount - 1 do
  begin
    Name := FIndex.ActiveEntryName(Index);
    if (LoweredQuery <> '') and
      (Pos(LoweredQuery, LowerCase(Name)) = 0) then
      Continue;
    if Shown >= DocWorkerSearchCap then
    begin
      AResponse.Truncated := True;
      Break;
    end;
    AResponse.AddItem(Name, 'documented in ' +
      FIndex.ActiveSource.SourceId, FIndex.ActiveSource.Origin, 0, 0, 0);
    Inc(Shown);
  end;
  if Length(AResponse.Items) = 0 then
    AResponse.Outcome := doEmpty
  else
    AResponse.Outcome := doOk;
end;

function TTyDocWorkerEngine.Handle(
  const ARequest: TTyDocRequest): TTyDocResponse;
var
  Reason: string;
  Source: TTyDocSource;
begin
  Result := Default(TTyDocResponse);
  Result.Correlation := ARequest.Correlation;
  Result.Generation := FIndex.Active.GenerationId;
  Result.Outcome := doProtocolError;
  if not ValidateDocRequest(ARequest, Reason) then
  begin
    Result.Reason := Reason;
    Exit;
  end;

  case ARequest.Kind of
    drkIndex:
      begin
        Source := NewDocSource(ARequest.SourceId, ARequest.Origin,
          ARequest.Version, TierFromName(ARequest.Tier),
          FormatFromName(ARequest.Format));
        Inc(FNextGeneration);
        if FIndex.TryIndex(Source, ARequest.Content, FNextGeneration,
          DocMaxSourceBytesDefault, DocMaxEntryCountDefault, Reason) then
        begin
          Result.Outcome := doOk;
          Result.Generation := FIndex.Active.GenerationId;
          Result.ContentHash := FIndex.Active.ContentHash;
        end
        else
        begin
          Result.Outcome := doSourceUnavailable;
          Result.Reason := Reason;
        end;
      end;
    drkLookup: AnswerLookup(ARequest, Result);
    drkSearch: AnswerSearch(ARequest, Result);
    drkShutdown: Result.Outcome := doOk;
  else
    Result.Outcome := doProtocolError;
    Result.Reason := 'the worker does not understand that request kind';
  end;
end;

end.
