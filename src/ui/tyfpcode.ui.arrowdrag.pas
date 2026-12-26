unit tyfpcode.ui.arrowdrag;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, LMessages, ATSynEdit;

type
  TTyArrowLine = function: Integer of object;
  TTyLineTest = function(ALine: Integer): Boolean of object;
  TTyLineEvent = procedure(ALine: Integer) of object;

  TTyArrowDrag = class;

  TTyArrowPart = class(TComponent)
  private
    FDrag: TTyArrowDrag;
    FEditor: TATSynEdit;
    FNext: TWndMethod;
    procedure Take(var AMessage: TLMessage);
  protected
    procedure Notification(AComponent: TComponent;
      AOperation: TOperation); override;
  public
    constructor CreateFor(ADrag: TTyArrowDrag; AEditor: TATSynEdit);
    destructor Destroy; override;
  end;

  TTyArrowDrag = class(TComponent)
  private
    FEditor: TATSynEdit;
    FIsHeld: Boolean;
    FIsMoved: Boolean;
    FLine: Integer;
    FOnArrow: TTyArrowLine;
    FOnBegin: TNotifyEvent;
    FOnClick: TTyLineEvent;
    FOnDrop: TTyLineEvent;
    FOnMay: TTyLineTest;
    FOnTarget: TTyLineEvent;
    FSavedCursor: TCursor;
    FScroller: TTimer;
    FStep: Integer;
    FTarget: Integer;
    function IsOnArrow(AEditor: TATSynEdit; X, Y: Integer): Boolean;
    function LineAt(AEditor: TATSynEdit; X, Y: Integer): Integer;
    procedure Aim(X, Y: Integer);
    procedure Finish(AIsDropped: Boolean);
    procedure HandleScroll(Sender: TObject);
    procedure SetTarget(ALine: Integer);
    procedure Start(AEditor: TATSynEdit);
    function Consumes(AEditor: TATSynEdit; var AMessage: TLMessage): Boolean;
  public
    constructor Create(AOwner: TComponent;
      const AEditors: array of TATSynEdit); reintroduce;
    procedure Cancel;
    function IsDragging: Boolean;
    property Target: Integer read FTarget;
    property OnArrow: TTyArrowLine read FOnArrow write FOnArrow;
    property OnBegin: TNotifyEvent read FOnBegin write FOnBegin;
    property OnClick: TTyLineEvent read FOnClick write FOnClick;
    property OnDrop: TTyLineEvent read FOnDrop write FOnDrop;
    property OnMay: TTyLineTest read FOnMay write FOnMay;
    property OnTarget: TTyLineEvent read FOnTarget write FOnTarget;
  end;

implementation

uses
  LCLType, atsynedit_globals, ATStringProc;

const
  ScrollMs = 60;

procedure TTyArrowPart.Take(var AMessage: TLMessage);
begin
  if not FDrag.Consumes(FEditor, AMessage) then
    FNext(AMessage);
end;

constructor TTyArrowPart.CreateFor(ADrag: TTyArrowDrag;
  AEditor: TATSynEdit);
begin
  inherited Create(ADrag);
  FDrag := ADrag;
  FEditor := AEditor;
  FEditor.FreeNotification(Self);
  FNext := FEditor.WindowProc;
  FEditor.WindowProc := @Take;
end;

destructor TTyArrowPart.Destroy;
begin
  if Assigned(FEditor) then
    FEditor.WindowProc := FNext;
  inherited Destroy;
end;

procedure TTyArrowPart.Notification(AComponent: TComponent;
  AOperation: TOperation);
begin
  inherited Notification(AComponent, AOperation);
  if (AOperation <> opRemove) or (AComponent <> FEditor) then
    Exit;
  if FDrag.FEditor = FEditor then
    FDrag.FEditor := nil;
  FEditor := nil;
end;

constructor TTyArrowDrag.Create(AOwner: TComponent;
  const AEditors: array of TATSynEdit);
var
  Editor: TATSynEdit;
begin
  inherited Create(AOwner);
  FScroller := TTimer.Create(Self);
  FScroller.Enabled := False;
  FScroller.Interval := ScrollMs;
  FScroller.OnTimer := @HandleScroll;
  for Editor in AEditors do
    TTyArrowPart.CreateFor(Self, Editor);
end;

function TTyArrowDrag.IsDragging: Boolean;
begin
  Result := Assigned(FEditor);
end;

function TTyArrowDrag.LineAt(AEditor: TATSynEdit; X, Y: Integer): Integer;
var
  Details: TATEditorPosDetails;
begin
  Result := AEditor.ClientPosToCaretPos(ATPoint(X, Y), Details).Y + 1;
  if Details.BelowAllText then
    Result := 0;
end;

function TTyArrowDrag.IsOnArrow(AEditor: TATSynEdit; X,
  Y: Integer): Boolean;
var
  Band: Integer;
begin
  Result := False;
  if not Assigned(FOnArrow) then
    Exit;
  Band := AEditor.Gutter.FindIndexAtCoordX(X);
  Result := (X >= 0) and (X < AEditor.RectGutter.Right) and
    (Band <> AEditor.Gutter.FindIndexByTag(
    ATEditorOptions.GutterTagFolding)) and (FOnArrow() > 0) and
    (LineAt(AEditor, X, Y) = FOnArrow());
end;

procedure TTyArrowDrag.SetTarget(ALine: Integer);
begin
  if FTarget = ALine then
    Exit;
  FTarget := ALine;
  if Assigned(FOnTarget) then
    FOnTarget(ALine);
end;

procedure TTyArrowDrag.Start(AEditor: TATSynEdit);
begin
  FEditor := AEditor;
  FLine := FOnArrow();
  FIsHeld := False;
  FIsMoved := False;
  FStep := 0;
  FSavedCursor := AEditor.Cursor;
  if AEditor.CanSetFocus then
    AEditor.SetFocus;
  SetCaptureControl(AEditor);
  if Assigned(FOnBegin) then
    FOnBegin(Self);
end;

procedure TTyArrowDrag.Aim(X, Y: Integer);
var
  Line: Integer;
  IsAllowed: Boolean;
begin
  FStep := 0;
  if Y < 0 then
    FStep := -1
  else if Y >= FEditor.ClientHeight then
    FStep := 1;
  FScroller.Enabled := FStep <> 0;
  Line := LineAt(FEditor, X, Y);
  FIsMoved := FIsMoved or (Line <> FLine);
  IsAllowed := (FStep = 0) and (Line > 0) and (Line <> FLine) and
    (not Assigned(FOnMay) or FOnMay(Line));
  if IsAllowed then
    SetTarget(Line)
  else
    SetTarget(0);
  if not FIsMoved then
    Exit;
  FEditor.Cursor := crNoDrop;
  if IsAllowed or (Line = FLine) then
    FEditor.Cursor := crHandPoint;
end;

procedure TTyArrowDrag.HandleScroll(Sender: TObject);
begin
  if IsDragging and (FStep <> 0) then
  begin
    FEditor.DoScrollByDelta(0, FStep);
    FEditor.Update;
  end
  else
    FScroller.Enabled := False;
end;

procedure TTyArrowDrag.Finish(AIsDropped: Boolean);
var
  Editor: TATSynEdit;
  Dropped: Integer;
begin
  Editor := FEditor;
  FEditor := nil;
  FScroller.Enabled := False;
  Dropped := FTarget;
  SetTarget(0);
  Editor.Cursor := FSavedCursor;
  if GetCaptureControl = Editor then
    SetCaptureControl(nil);
  if not AIsDropped then
    Exit;
  if (Dropped > 0) and Assigned(FOnDrop) then
    FOnDrop(Dropped)
  else if not FIsMoved and Assigned(FOnClick) then
    FOnClick(FLine);
end;

procedure TTyArrowDrag.Cancel;
begin
  if IsDragging then
    Finish(False);
end;

function TTyArrowDrag.Consumes(AEditor: TATSynEdit;
  var AMessage: TLMessage): Boolean;
var
  Place: TLMMouse absolute AMessage;
begin
  Result := False;
  if not IsDragging then
  begin
    Result := (AMessage.msg = LM_LBUTTONDOWN) and
      (Place.Keys and (MK_SHIFT or MK_CONTROL) = 0) and
      IsOnArrow(AEditor, Place.XPos, Place.YPos);
    if Result then
      Start(AEditor);
    Exit;
  end;
  if AEditor <> FEditor then
    Exit;
  case AMessage.msg of
    LM_MOUSEMOVE:
      begin
        if Place.Keys and MK_LBUTTON <> 0 then
        begin
          FIsHeld := True;
          Aim(Place.XPos, Place.YPos);
        end
        else if FIsHeld then
          Finish(False);
        Result := True;
      end;
    LM_LBUTTONUP:
      begin
        Aim(Place.XPos, Place.YPos);
        Finish(True);
        Result := True;
      end;
    LM_RBUTTONDOWN, LM_LBUTTONDBLCLK:
      begin
        Finish(False);
        Result := True;
      end;
    LM_LBUTTONDOWN, LM_CAPTURECHANGED:
      Finish(False);
    CN_KEYDOWN, LM_KEYDOWN:
      if TLMKey(AMessage).CharCode = VK_ESCAPE then
      begin
        Finish(False);
        AMessage.Result := 1;
        Result := True;
      end;
  end;
end;

end.
