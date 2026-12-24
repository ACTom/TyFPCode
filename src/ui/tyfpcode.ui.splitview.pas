unit tyfpcode.ui.splitview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, ATSynEdit_Carets,
  tyfpcode.core.document, tyfpcode.multiview.registry,
  tyfpcode.multiview.adapter;

type
  TTyFoldRanges = tyfpcode.multiview.adapter.TTyFoldRanges;

  ITySplitHostSurface = interface
    function GetText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetOnChange(AOnChange: TNotifyEvent);
  end;

  TTySplitView = class
  public
    class procedure RememberThirdSurface(AAdapter: TTyMultiViewAdapter;
      AViewId: Integer);
    class function FocusKept(const AFirst, ASecond,
      AThird: TTyViewState): Boolean;
    class procedure StoreThirdViewFold(AAdapter: TTyMultiViewAdapter;
      AViewId: Integer; const ARanges: TTyFoldRanges);
    class function FetchThirdViewFold(AAdapter: TTyMultiViewAdapter;
      AViewId: Integer): TTyFoldRanges;
    class procedure CheckFoldClientIndex(AIndex: Integer);
    class function CaptureState(AEditor: TATSynEdit;
      AZoomPercent, ALeftMargin, ARightMargin: Integer;
      AFocused: Boolean): TTyViewState;
    class procedure ApplyState(AEditor: TATSynEdit;
      const AState: TTyViewState);
    class function HostKey(ADocument: TTyDocument): string;
  end;

  TTySplitHost = class(TInterfacedObject, ITySplitHostSurface,
    tyfpcode.multiview.adapter.ITyViewSurface)
  private
    FEditor: TATSynEdit;
    FViewId: Integer;
    FOnChange: TNotifyEvent;
    FPreviousOnChange: TNotifyEvent;
    FApplying: Boolean;
    procedure EditorChanged(Sender: TObject);
  public
    constructor Create(AEditor: TATSynEdit; AViewId: Integer);
    destructor Destroy; override;
    function GetText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetOnChange(AOnChange: TNotifyEvent);
    property ViewId: Integer read FViewId;
  end;

implementation

uses
  tyfpcode.ui.editorlook;

function ClampLine(ALine: Integer): Integer;
begin
  if ALine < 1 then
    Exit(1);
  Result := ALine;
end;

function ClampColumn(AColumn: Integer): Integer;
begin
  if AColumn < 1 then
    Exit(1);
  Result := AColumn;
end;

class procedure TTySplitView.RememberThirdSurface(
  AAdapter: TTyMultiViewAdapter; AViewId: Integer);
begin
  if not Assigned(AAdapter) then
    raise EArgumentNilException.Create('Adapter must be assigned');
  AAdapter.SetSideFold(AViewId, nil);
end;

class function TTySplitView.FocusKept(const AFirst, ASecond,
  AThird: TTyViewState): Boolean;
var
  FocusedCount: Integer;
begin
  FocusedCount := 0;
  if AFirst.Focused then
    Inc(FocusedCount);
  if ASecond.Focused then
    Inc(FocusedCount);
  if AThird.Focused then
    Inc(FocusedCount);
  Result := FocusedCount = 1;
end;

class procedure TTySplitView.StoreThirdViewFold(
  AAdapter: TTyMultiViewAdapter; AViewId: Integer;
  const ARanges: TTyFoldRanges);
begin
  if not Assigned(AAdapter) then
    raise EArgumentNilException.Create('Adapter must be assigned');
  AAdapter.SetSideFold(AViewId, ARanges);
end;

class function TTySplitView.FetchThirdViewFold(
  AAdapter: TTyMultiViewAdapter; AViewId: Integer): TTyFoldRanges;
begin
  if not Assigned(AAdapter) then
    raise EArgumentNilException.Create('Adapter must be assigned');
  Result := AAdapter.SideFold(AViewId);
end;

class procedure TTySplitView.CheckFoldClientIndex(AIndex: Integer);
begin
  if AIndex > 1 then
    raise ETyMultiViewAdapterError.Create(
      'Unsupported upstream fold-client index: ' + IntToStr(AIndex));
end;

class function TTySplitView.CaptureState(AEditor: TATSynEdit;
  AZoomPercent, ALeftMargin, ARightMargin: Integer;
  AFocused: Boolean): TTyViewState;
var
  Extra: Integer;
  Item: TATCaretItem;
begin
  Result := TyDefaultViewState;
  if not Assigned(AEditor) then
    Exit;
  if AEditor.Carets.Count > 0 then
  begin
    Item := AEditor.Carets[0];
    Result.Caret.Line := ClampLine(Item.PosY + 1);
    Result.Caret.Column := ClampColumn(Item.PosX + 1);
    if Item.EndY >= 0 then
    begin
      Result.HasSelection := (Item.PosX <> Item.EndX) or
        (Item.PosY <> Item.EndY);
      Result.SelectionStart.Line := ClampLine(Item.EndY + 1);
      Result.SelectionStart.Column := ClampColumn(Item.EndX + 1);
      Result.SelectionEnd.Line := ClampLine(Item.PosY + 1);
      Result.SelectionEnd.Column := ClampColumn(Item.PosX + 1);
    end;
    if AEditor.Carets.Count > 1 then
    begin
      SetLength(Result.ExtraCarets, AEditor.Carets.Count - 1);
      for Extra := 1 to AEditor.Carets.Count - 1 do
      begin
        Result.ExtraCarets[Extra - 1].Line :=
          ClampLine(AEditor.Carets[Extra].PosY + 1);
        Result.ExtraCarets[Extra - 1].Column :=
          ClampColumn(AEditor.Carets[Extra].PosX + 1);
      end;
    end;
  end;
  Result.Viewport.TopLine := ClampLine(AEditor.LineTop + 1);
  Result.Viewport.LeftColumn := ClampColumn(AEditor.ColumnLeft + 1);
  Result.WrapEnabled := AEditor.OptWrapMode <> TATEditorWrapMode.ModeOff;
  Result.ZoomPercent := AZoomPercent;
  Result.LeftMargin := ALeftMargin;
  Result.RightMargin := ARightMargin;
  Result.Focused := AFocused;
end;

class procedure TTySplitView.ApplyState(AEditor: TATSynEdit;
  const AState: TTyViewState);
var
  Extra: Integer;
begin
  if not Assigned(AEditor) then
    Exit;
  if AState.Caret.Line >= 1 then
    AEditor.DoCaretSingle(AState.Caret.Column - 1, AState.Caret.Line - 1);
  for Extra := 0 to High(AState.ExtraCarets) do
    AEditor.Carets.Add(AState.ExtraCarets[Extra].Column - 1,
      AState.ExtraCarets[Extra].Line - 1, -1, -1, False);
  if AState.HasSelection then
    AEditor.Carets[0].Change(AState.Caret.Column - 1,
      AState.Caret.Line - 1, AState.SelectionStart.Column - 1,
      AState.SelectionStart.Line - 1);
  if AState.Viewport.TopLine >= 1 then
    AEditor.LineTop := AState.Viewport.TopLine - 1;
  if AState.Viewport.LeftColumn >= 1 then
    AEditor.ColumnLeft := AState.Viewport.LeftColumn - 1;
  if AState.WrapEnabled then
    AEditor.OptWrapMode := TATEditorWrapMode.ModeOn
  else
    AEditor.OptWrapMode := TATEditorWrapMode.ModeOff;
  if AState.RightMargin >= 0 then
    AEditor.OptMarginRight := AState.RightMargin;
end;

class function TTySplitView.HostKey(ADocument: TTyDocument): string;
begin
  if not Assigned(ADocument) then
    Exit('');
  Result := ADocument.Path + '|' + IntToStr(QWord(ADocument.Version));
end;

constructor TTySplitHost.Create(AEditor: TATSynEdit; AViewId: Integer);
begin
  inherited Create;
  if not Assigned(AEditor) then
    raise EArgumentNilException.Create('Editor must be assigned');
  FEditor := AEditor;
  FViewId := AViewId;
  FPreviousOnChange := FEditor.OnChange;
end;

destructor TTySplitHost.Destroy;
begin
  if Assigned(FEditor) then
    FEditor.OnChange := FPreviousOnChange;
  FEditor := nil;
  inherited Destroy;
end;

function TTySplitHost.GetText: UnicodeString;
begin
  Result := FEditor.Text;
end;

procedure TTySplitHost.SetText(const AText: UnicodeString);
var
  WasFocused: Boolean;
begin
  WasFocused := Assigned(FEditor) and FEditor.Focused;
  FApplying := True;
  try
    FEditor.Text := AText;
    ForgetLineChanges(FEditor);
  finally
    FApplying := False;
  end;
  if WasFocused and FEditor.CanSetFocus then
    FEditor.SetFocus;
end;

procedure TTySplitHost.SetOnChange(AOnChange: TNotifyEvent);
begin
  FOnChange := AOnChange;
  if Assigned(FOnChange) then
    FEditor.OnChange := @EditorChanged
  else
    FEditor.OnChange := FPreviousOnChange;
end;

procedure TTySplitHost.EditorChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  if Assigned(FPreviousOnChange) then
    FPreviousOnChange(Sender);
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

end.
