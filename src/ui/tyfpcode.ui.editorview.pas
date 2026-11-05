unit tyfpcode.ui.editorview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, ATSynEdit_Carets,
  tyfpcode.core.textsurface;

function MakeEditorView(AEditor: TATSynEdit): TTyEditorView;
function MakeTextSurface(AEditor: TATSynEdit): ITyTextSurface;

implementation

type
  TATSynEditSurface = class(TInterfacedObject, ITyTextSurface)
  private
    FEditor: TATSynEdit;
    FOnChange: TNotifyEvent;
    FPreviousOnChange: TNotifyEvent;
    procedure EditorChanged(Sender: TObject);
  public
    constructor Create(AEditor: TATSynEdit);
    destructor Destroy; override;
    function GetText: UnicodeString;
    function GetSelectedText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetReadOnly(AReadOnly: Boolean);
    procedure SetOnChange(AOnChange: TNotifyEvent);
    procedure SetCaretPosition(AColumn, ALine: Integer);
  end;

constructor TATSynEditSurface.Create(AEditor: TATSynEdit);
begin
  inherited Create;
  if not Assigned(AEditor) then
    raise EArgumentNilException.Create('Editor must be assigned');
  FEditor := AEditor;
  FPreviousOnChange := FEditor.OnChange;
end;

destructor TATSynEditSurface.Destroy;
begin
  if Assigned(FEditor) then
    FEditor.OnChange := FPreviousOnChange;
  FEditor := nil;
  inherited Destroy;
end;

function TATSynEditSurface.GetText: UnicodeString;
begin
  Result := FEditor.Text;
end;

function TATSynEditSurface.GetSelectedText: UnicodeString;
begin
  Result := FEditor.TextSelected;
end;

procedure TATSynEditSurface.SetText(const AText: UnicodeString);
begin
  FEditor.Text := AText;
end;

procedure TATSynEditSurface.SetReadOnly(AReadOnly: Boolean);
begin
  FEditor.ModeReadOnly := AReadOnly;
end;

procedure TATSynEditSurface.SetOnChange(AOnChange: TNotifyEvent);
begin
  FOnChange := AOnChange;
  if Assigned(FOnChange) then
    FEditor.OnChange := @EditorChanged
  else
    FEditor.OnChange := FPreviousOnChange;
end;

procedure TATSynEditSurface.SetCaretPosition(AColumn, ALine: Integer);
begin
  FEditor.DoCaretSingle(AColumn, ALine);
  FEditor.DoGotoCaret(TATCaretEdge.Top);
end;

procedure TATSynEditSurface.EditorChanged(Sender: TObject);
begin
  if Assigned(FPreviousOnChange) then
    FPreviousOnChange(Sender);
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function MakeTextSurface(AEditor: TATSynEdit): ITyTextSurface;
begin
  Result := TATSynEditSurface.Create(AEditor);
end;

function MakeEditorView(AEditor: TATSynEdit): TTyEditorView;
begin
  Result := TTyEditorView.Create(MakeTextSurface(AEditor));
end;

end.
