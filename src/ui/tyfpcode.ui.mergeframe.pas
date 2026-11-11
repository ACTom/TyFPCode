unit tyfpcode.ui.mergeframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, tyControls.Memo, tyControls.Button,
  tyfpcode.vcs.merge, tyfpcode.ui.mergeview,
  tyControls.Types, tyControls.Base;

type
  TTyMergeFrame = class(TFrame, ITyThemedBackground)
    AcceptButton: TTyButton;
    MergeResultMemo: TTyMemo;
    MergeMemo: TTyMemo;
  private
    FOnAccept: TNotifyEvent;
    FRenderedText: string;
    FResultText: string;
    FSession: TTyMergeSession;
    FSessionRendered: Boolean;
    FView: TTyMergeView;
    procedure HandleAcceptClick(Sender: TObject);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ASession: TTyMergeSession);
    procedure Unbind;
    procedure Refresh;
    procedure Accepted;
    property OnAccept: TNotifyEvent read FOnAccept write FOnAccept;
    property Session: TTyMergeSession read FSession;
    property View: TTyMergeView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyMergeFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FView := TTyMergeView.Create(MergeMemo);
  FView.Render(nil);
  FResultText := MergeResultMemo.Lines.Text;
  AcceptButton.OnClick := @HandleAcceptClick;
  AcceptButton.Enabled := False;
end;

destructor TTyMergeFrame.Destroy;
begin
  FSession := nil;
  FView.Free;
  FView := nil;
  inherited Destroy;
end;

procedure TTyMergeFrame.HandleAcceptClick(Sender: TObject);
begin
  if Assigned(FOnAccept) then
    FOnAccept(Self);
end;

procedure TTyMergeFrame.Bind(ASession: TTyMergeSession);
var
  SessionText: string;
begin
  if ASession = FSession then
    Exit;
  Refresh;
  FSession := ASession;
  FSessionRendered := False;
  SessionText := '';
  if Assigned(FSession) and FSession.HasResult then
    SessionText := string(FSession.ResultText);
  MergeResultMemo.Lines.Text := SessionText;
  FResultText := MergeResultMemo.Lines.Text;
  AcceptButton.Enabled := Assigned(FSession);
  Refresh;
end;

procedure TTyMergeFrame.Unbind;
begin
  Refresh;
  FSession := nil;
  FSessionRendered := False;
  MergeResultMemo.Lines.Text := '';
  FResultText := MergeResultMemo.Lines.Text;
  AcceptButton.Enabled := False;
  FView.Render(nil);
end;

procedure TTyMergeFrame.Accepted;
begin
  AcceptButton.Enabled := False;
end;

procedure TTyMergeFrame.Refresh;
var
  Current, SessionText: string;
begin
  Current := MergeResultMemo.Lines.Text;
  SessionText := '';
  if Assigned(FSession) and FSession.HasResult then
    SessionText := string(FSession.ResultText);
  if Current <> FResultText then
  begin
    if Assigned(FSession) then
      FSession.UpdateResult(UTF8String(Current));
    FResultText := Current;
    SessionText := Current;
  end
  else if SessionText <> FResultText then
  begin
    MergeResultMemo.Lines.Text := SessionText;
    FResultText := MergeResultMemo.Lines.Text;
  end;
  if FSessionRendered and (SessionText = FRenderedText) then
    Exit;
  FSessionRendered := True;
  FRenderedText := SessionText;
  FView.Render(FSession);
end;

function TTyMergeFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
