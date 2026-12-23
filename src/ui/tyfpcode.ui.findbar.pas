unit tyfpcode.ui.findbar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ATSynEdit, tyControls.Frame,
  tyControls.Panel, tyControls.Edit, tyControls.Button,
  tyControls.GlyphButtons, tyControls.TyLabel, tyfpcode.core.find;

type
  TTyFocusedEditorFunc = function: TATSynEdit of object;

  TTyFindTextFunc = function(out AText: UnicodeString;
    out AVersion: QWord): Boolean of object;

  TTyFindBarFrame = class(TTyFrame)
    FindRow: TTyPanel;
    FindEdit: TTyEdit;
    CaseButton: TTySpeedButton;
    WordButton: TTySpeedButton;
    PreviousButton: TTySpeedButton;
    FindNextButton: TTySpeedButton;
    CloseButton: TTySpeedButton;
    CountLabel: TTyLabel;
    ReplaceRow: TTyPanel;
    ReplaceEdit: TTyEdit;
    ReplaceButton: TTyButton;
    ReplaceAllButton: TTyButton;
  private
    FCloseWanted: Boolean;
    FEditor: TATSynEdit;
    FHome: TATSynEdit;
    FOnFocused: TTyFocusedEditorFunc;
    FFinder: TTyFinder;
    FMatches: TTyFindMatches;
    FNeedle: string;
    FOnClosed: TNotifyEvent;
    FOnJump: TNotifyEvent;
    FOnText: TTyFindTextFunc;
    FOptions: TTyFindOptions;
    FShown: string;
    FVersion: QWord;
    function AtMatch(out AIndex: Integer): Boolean;
    function Gather: Boolean;
    function Options: TTyFindOptions;
    procedure HandleCloseClick(Sender: TObject);
    procedure HandleKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleNextClick(Sender: TObject);
    procedure HandleOptionClick(Sender: TObject);
    procedure HandlePreviousClick(Sender: TObject);
    procedure HandleReplaceAllClick(Sender: TObject);
    procedure HandleReplaceClick(Sender: TObject);
    procedure HandleTextChange(Sender: TObject);
    procedure ReplaceMatches(AFirst, ALast: Integer);
    procedure Select(AIndex: Integer);
    procedure ShowCount;
    procedure ShowReplace(AShown: Boolean);
    procedure TakeEditor;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(AEditor: TATSynEdit; AFocused: TTyFocusedEditorFunc;
      AText: TTyFindTextFunc);
    procedure Open(AReplace: Boolean);
    procedure CloseBar;
    procedure Poll;
    procedure Step(AForward: Boolean);
    procedure ReplaceCurrent;
    procedure ReplaceAll;
    property Editor: TATSynEdit read FEditor;
    property OnClosed: TNotifyEvent read FOnClosed write FOnClosed;
    property OnJump: TNotifyEvent read FOnJump write FOnJump;
  end;

resourcestring
  FindNoMatch = 'No results';
  FindCountFormat = '%d of %d';
  FindTotalFormat = '%d found';
  FindReplacedFormat = '%d replaced';

implementation

{$R *.lfm}

uses
  LCLType, tyControls.Icons.Lucide, ATStringProc, ATSynEdit_Carets;

constructor TTyFindBarFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFinder := TTyFinder.Create;
  CaseButton.IconFont := TyLucideFont;
  WordButton.IconFont := TyLucideFont;
  PreviousButton.IconFont := TyLucideFont;
  FindNextButton.IconFont := TyLucideFont;
  CloseButton.IconFont := TyLucideFont;
  CaseButton.OnClick := @HandleOptionClick;
  WordButton.OnClick := @HandleOptionClick;
  PreviousButton.OnClick := @HandlePreviousClick;
  FindNextButton.OnClick := @HandleNextClick;
  CloseButton.OnClick := @HandleCloseClick;
  ReplaceButton.OnClick := @HandleReplaceClick;
  ReplaceAllButton.OnClick := @HandleReplaceAllClick;
  FindEdit.OnChange := @HandleTextChange;
  FindEdit.OnKeyDown := @HandleKeyDown;
  ReplaceEdit.OnKeyDown := @HandleKeyDown;
  ShowReplace(False);
end;

destructor TTyFindBarFrame.Destroy;
begin
  FreeAndNil(FFinder);
  inherited Destroy;
end;

procedure TTyFindBarFrame.Bind(AEditor: TATSynEdit;
  AFocused: TTyFocusedEditorFunc; AText: TTyFindTextFunc);
begin
  FHome := AEditor;
  FEditor := AEditor;
  FOnFocused := AFocused;
  FOnText := AText;
end;

procedure TTyFindBarFrame.TakeEditor;
var
  Wanted: TATSynEdit;
begin
  Wanted := FOnFocused();
  if Assigned(Wanted) then
    FEditor := Wanted
  else if not FEditor.Visible then
    FEditor := FHome;
end;

function TTyFindBarFrame.Options: TTyFindOptions;
begin
  Result := [];
  if CaseButton.Down then
    Include(Result, tfoCaseSensitive);
  if WordButton.Down then
    Include(Result, tfoWholeWord);
end;

procedure TTyFindBarFrame.ShowReplace(AShown: Boolean);
begin
  ReplaceRow.Visible := AShown;
  Height := FindRow.Height + Ord(AShown) * ReplaceRow.Height;
end;

procedure TTyFindBarFrame.Open(AReplace: Boolean);
var
  Selected: string;
begin
  TakeEditor;
  FCloseWanted := False;
  Selected := UTF8Encode(FEditor.TextSelected);
  if (Selected <> '') and (Pos(#10, Selected) = 0) and
    (Pos(#13, Selected) = 0) then
    FindEdit.Text := Selected;
  ShowReplace(AReplace);
  Visible := True;
  FindEdit.SelectAll;
  if FindEdit.CanSetFocus then
    FindEdit.SetFocus;
  Poll;
end;

procedure TTyFindBarFrame.CloseBar;
begin
  FCloseWanted := False;
  Visible := False;
  if Assigned(FOnClosed) then
    FOnClosed(Self);
end;

function TTyFindBarFrame.Gather: Boolean;
var
  Content: UnicodeString;
  Stamp: QWord;
begin
  Result := Assigned(FOnText) and FOnText(Content, Stamp) and
    (FindEdit.Text <> '');
  if not Result then
  begin
    FMatches := nil;
    FNeedle := '';
    Exit;
  end;
  if (FNeedle = FindEdit.Text) and (FOptions = Options) and
    (FVersion = Stamp) then
    Exit(Length(FMatches) > 0);
  FNeedle := FindEdit.Text;
  FOptions := Options;
  FVersion := Stamp;
  FFinder.Text := Content;
  FMatches := FFinder.FindAll(UTF8Decode(FNeedle), FOptions);
  FFinder.Text := '';
  Result := Length(FMatches) > 0;
end;

function TTyFindBarFrame.AtMatch(out AIndex: Integer): Boolean;
var
  First, Last: TPoint;
  High_, Middle: Integer;
begin
  AIndex := 0;
  Result := False;
  if FEditor.Carets.Count = 0 then
    Exit;
  First := Point(FEditor.Carets[0].PosX, FEditor.Carets[0].PosY);
  Last := Point(FEditor.Carets[0].EndX, FEditor.Carets[0].EndY);
  if (Last.Y >= 0) and ((Last.Y < First.Y) or
    ((Last.Y = First.Y) and (Last.X < First.X))) then
    First := Last;
  High_ := Length(FMatches);
  while AIndex < High_ do
  begin
    Middle := (AIndex + High_) div 2;
    if (FMatches[Middle].Line - 1 < First.Y) or
      ((FMatches[Middle].Line - 1 = First.Y) and
      (FMatches[Middle].Column - 1 < First.X)) then
      AIndex := Middle + 1
    else
      High_ := Middle;
  end;
  Result := (AIndex <= High(FMatches)) and
    (FMatches[AIndex].Line - 1 = First.Y) and
    (FMatches[AIndex].Column - 1 = First.X) and
    (Length(FEditor.TextSelected) = FMatches[AIndex].Length);
end;

procedure TTyFindBarFrame.Select(AIndex: Integer);
var
  X, Y: Integer;
begin
  if Assigned(FOnJump) then
    FOnJump(Self);
  X := FMatches[AIndex].Column - 1;
  Y := FMatches[AIndex].Line - 1;
  FEditor.DoCaretSingle(X + FMatches[AIndex].Length, Y, X, Y);
  FEditor.DoGotoCaret(TATCaretEdge.Top);
  FEditor.Update;
  FEditor.DoEventCarets;
  ShowCount;
end;

procedure TTyFindBarFrame.Step(AForward: Boolean);
var
  Index: Integer;
begin
  TakeEditor;
  if not Gather then
  begin
    ShowCount;
    Exit;
  end;
  if AtMatch(Index) then
    Inc(Index, 2 * Ord(AForward) - 1)
  else if not AForward then
    Dec(Index);
  Select((Index + Length(FMatches)) mod Length(FMatches));
end;

procedure TTyFindBarFrame.ShowCount;
var
  Index: Integer;
begin
  if FindEdit.Text = '' then
    CountLabel.Caption := ''
  else if Length(FMatches) = 0 then
    CountLabel.Caption := FindNoMatch
  else if AtMatch(Index) then
    CountLabel.Caption := Format(FindCountFormat, [Index + 1,
      Length(FMatches)])
  else
    CountLabel.Caption := Format(FindTotalFormat, [Length(FMatches)]);
end;

procedure TTyFindBarFrame.Poll;
var
  Key: string;
  Content: UnicodeString;
  Stamp: QWord;
begin
  if FCloseWanted then
    CloseBar;
  if not Visible then
    Exit;
  TakeEditor;
  Stamp := 0;
  if Assigned(FOnText) then
    FOnText(Content, Stamp);
  Key := '';
  if FEditor.Carets.Count > 0 then
    Key := Format('%d:%d:%d:%d', [Stamp, FEditor.Carets[0].PosX,
      FEditor.Carets[0].PosY, Length(FEditor.TextSelected)]);
  if Key = FShown then
    Exit;
  FShown := Key;
  Gather;
  ShowCount;
end;

procedure TTyFindBarFrame.ReplaceMatches(AFirst, ALast: Integer);
var
  Index, X, Y: Integer;
  Wanted: UnicodeString;
begin
  Wanted := UTF8Decode(ReplaceEdit.Text);
  FEditor.Strings.BeginUndoGroup;
  try
    for Index := ALast downto AFirst do
    begin
      X := FMatches[Index].Column - 1;
      Y := FMatches[Index].Line - 1;
      FEditor.Strings.TextReplace_OneLine(Y, X, X + FMatches[Index].Length,
        Wanted);
    end;
  finally
    FEditor.Strings.EndUndoGroup;
  end;
  X := FMatches[ALast].Column - 1;
  Y := FMatches[ALast].Line - 1;
  if AFirst = ALast then
    FEditor.DoCaretSingle(X + Length(Wanted), Y)
  else
    FEditor.DoCaretSingle(X, Y);
  FEditor.Modified := True;
  FEditor.DoEventChange(FMatches[AFirst].Line - 1);
  FEditor.Update(True);
end;

procedure TTyFindBarFrame.ReplaceCurrent;
var
  Index: Integer;
begin
  if FEditor.ModeReadOnly or not Gather then
    Exit;
  if AtMatch(Index) then
    ReplaceMatches(Index, Index);
  Step(True);
end;

procedure TTyFindBarFrame.ReplaceAll;
var
  Count: Integer;
begin
  if FEditor.ModeReadOnly or not Gather then
    Exit;
  Count := Length(FMatches);
  ReplaceMatches(0, High(FMatches));
  Gather;
  CountLabel.Caption := Format(FindReplacedFormat, [Count]);
end;

procedure TTyFindBarFrame.HandleTextChange(Sender: TObject);
begin
  FShown := '';
  Poll;
end;

procedure TTyFindBarFrame.HandleOptionClick(Sender: TObject);
begin
  HandleTextChange(Sender);
end;

procedure TTyFindBarFrame.HandleNextClick(Sender: TObject);
begin
  Step(True);
end;

procedure TTyFindBarFrame.HandlePreviousClick(Sender: TObject);
begin
  Step(False);
end;

procedure TTyFindBarFrame.HandleReplaceClick(Sender: TObject);
begin
  ReplaceCurrent;
end;

procedure TTyFindBarFrame.HandleReplaceAllClick(Sender: TObject);
begin
  ReplaceAll;
end;

procedure TTyFindBarFrame.HandleCloseClick(Sender: TObject);
begin
  FCloseWanted := True;
end;

procedure TTyFindBarFrame.HandleKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Sender = ReplaceEdit) and (Shift = []) then
    ReplaceCurrent
  else if (Key = VK_RETURN) and (Sender = ReplaceEdit) and
    (Shift = [ssCtrl]) then
    ReplaceAll
  else if (Key = VK_RETURN) and ((Shift = []) or (Shift = [ssShift])) then
    Step(Shift = [])
  else if (Key = VK_ESCAPE) and (Shift = []) then
    FCloseWanted := True
  else
    Exit;
  Key := 0;
end;

end.
