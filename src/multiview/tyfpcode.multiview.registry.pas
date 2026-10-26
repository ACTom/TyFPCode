unit tyfpcode.multiview.registry;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document;

type
  TTyTextPosition = record
    Line: Integer;
    Column: Integer;
  end;

  TTyTextRange = record
    StartPos: TTyTextPosition;
    EndPos: TTyTextPosition;
  end;

  TTyViewportState = record
    TopLine: Integer;
    LeftColumn: Integer;
  end;

  TTyViewState = record
    Caret: TTyTextPosition;
    SelectionStart: TTyTextPosition;
    SelectionEnd: TTyTextPosition;
    HasSelection: Boolean;
    ExtraCarets: array of TTyTextPosition;
    FoldedRanges: array of TTyTextRange;
    Viewport: TTyViewportState;
    WrapEnabled: Boolean;
    ZoomPercent: Integer;
    LeftMargin: Integer;
    RightMargin: Integer;
    Focused: Boolean;
  end;

  ETyViewRegistryError = class(Exception);

  TTyDocumentViews = class
  private
    FDocument: TTyDocument;
    FIds: array of Integer;
    FStates: array of TTyViewState;
    FSeenTexts: array of UnicodeString;
    FSeenVersions: array of QWord;
    FNextId: Integer;
    function FindIndex(const AViewId: Integer): Integer;
    procedure CheckView(const AViewId: Integer);
    function GetViewCount: Integer;
  public
    constructor Create(ADocument: TTyDocument);
    function AttachView(const AState: TTyViewState): Integer;
    procedure DetachView(const AViewId: Integer);
    function HasView(const AViewId: Integer): Boolean;
    function ViewState(const AViewId: Integer): TTyViewState;
    procedure SetViewState(const AViewId: Integer;
      const AState: TTyViewState);
    procedure CommitText(const AViewId: Integer;
      const AText: UnicodeString);
    procedure RestoreText(const AText: UnicodeString);
    function SeenText(const AViewId: Integer): UnicodeString;
    function SeenVersion(const AViewId: Integer): QWord;
    property Document: TTyDocument read FDocument;
    property ViewCount: Integer read GetViewCount;
  end;

function TyDefaultViewState: TTyViewState;

implementation

function TyDefaultViewState: TTyViewState;
begin
  Result.Caret.Line := 1;
  Result.Caret.Column := 1;
  Result.SelectionStart.Line := 1;
  Result.SelectionStart.Column := 1;
  Result.SelectionEnd.Line := 1;
  Result.SelectionEnd.Column := 1;
  Result.HasSelection := False;
  SetLength(Result.ExtraCarets, 0);
  SetLength(Result.FoldedRanges, 0);
  Result.Viewport.TopLine := 1;
  Result.Viewport.LeftColumn := 1;
  Result.WrapEnabled := False;
  Result.ZoomPercent := 100;
  Result.LeftMargin := 8;
  Result.RightMargin := 80;
  Result.Focused := False;
end;

constructor TTyDocumentViews.Create(ADocument: TTyDocument);
begin
  inherited Create;
  if not Assigned(ADocument) then
    raise ETyViewRegistryError.Create('Document must be assigned');
  FDocument := ADocument;
  SetLength(FIds, 0);
  SetLength(FStates, 0);
  SetLength(FSeenTexts, 0);
  SetLength(FSeenVersions, 0);
  FNextId := 1;
end;

function TTyDocumentViews.FindIndex(const AViewId: Integer): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FIds) do
    if FIds[Index] = AViewId then
      Exit(Index);
  Result := -1;
end;

procedure TTyDocumentViews.CheckView(const AViewId: Integer);
begin
  if FindIndex(AViewId) < 0 then
    raise ETyViewRegistryError.Create('Unknown view id: ' +
      IntToStr(AViewId));
end;

function TTyDocumentViews.GetViewCount: Integer;
begin
  Result := Length(FIds);
end;

function TTyDocumentViews.AttachView(const AState: TTyViewState): Integer;
var
  Index: Integer;
begin
  Result := FNextId;
  Inc(FNextId);
  Index := Length(FIds);
  SetLength(FIds, Index + 1);
  SetLength(FStates, Index + 1);
  SetLength(FSeenTexts, Index + 1);
  SetLength(FSeenVersions, Index + 1);
  FIds[Index] := Result;
  FStates[Index] := AState;
  FSeenTexts[Index] := FDocument.Text;
  FSeenVersions[Index] := FDocument.Version;
end;

procedure TTyDocumentViews.DetachView(const AViewId: Integer);
var
  Index, Moved: Integer;
begin
  Index := FindIndex(AViewId);
  if Index < 0 then
    raise ETyViewRegistryError.Create('Unknown view id: ' +
      IntToStr(AViewId));
  for Moved := Index to High(FIds) - 1 do
  begin
    FIds[Moved] := FIds[Moved + 1];
    FStates[Moved] := FStates[Moved + 1];
    FSeenTexts[Moved] := FSeenTexts[Moved + 1];
    FSeenVersions[Moved] := FSeenVersions[Moved + 1];
  end;
  SetLength(FIds, Length(FIds) - 1);
  SetLength(FStates, Length(FStates) - 1);
  SetLength(FSeenTexts, Length(FSeenTexts) - 1);
  SetLength(FSeenVersions, Length(FSeenVersions) - 1);
end;

function TTyDocumentViews.HasView(const AViewId: Integer): Boolean;
begin
  Result := FindIndex(AViewId) >= 0;
end;

function TTyDocumentViews.ViewState(const AViewId: Integer): TTyViewState;
begin
  CheckView(AViewId);
  Result := FStates[FindIndex(AViewId)];
end;

procedure TTyDocumentViews.SetViewState(const AViewId: Integer;
  const AState: TTyViewState);
begin
  CheckView(AViewId);
  FStates[FindIndex(AViewId)] := AState;
end;

procedure TTyDocumentViews.CommitText(const AViewId: Integer;
  const AText: UnicodeString);
begin
  CheckView(AViewId);
  RestoreText(AText);
end;

procedure TTyDocumentViews.RestoreText(const AText: UnicodeString);
var
  Index: Integer;
begin
  FDocument.ReplaceText(AText);
  for Index := 0 to High(FIds) do
  begin
    FSeenTexts[Index] := AText;
    FSeenVersions[Index] := FDocument.Version;
  end;
end;

function TTyDocumentViews.SeenText(const AViewId: Integer): UnicodeString;
begin
  CheckView(AViewId);
  Result := FSeenTexts[FindIndex(AViewId)];
end;

function TTyDocumentViews.SeenVersion(const AViewId: Integer): QWord;
begin
  CheckView(AViewId);
  Result := FSeenVersions[FindIndex(AViewId)];
end;

end.
