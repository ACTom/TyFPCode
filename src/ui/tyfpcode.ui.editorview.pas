unit tyfpcode.ui.editorview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ATSynEdit, ATSynEdit_Carets,
  tyfpcode.core.document;

type
  TTyEditorCommit = procedure(const AText: UnicodeString) of object;

  ITyTextSurface = interface
    function GetText: UnicodeString;
    function GetSelectedText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetReadOnly(AReadOnly: Boolean);
    procedure SetOnChange(AOnChange: TNotifyEvent);
    procedure SetCaretPosition(AColumn, ALine: Integer);
  end;

  TTyEditorView = class
  private
    FSurface: ITyTextSurface;
    FDocument: TTyDocument;
    FRefreshing: Boolean;
    FOnCommit: TTyEditorCommit;
    procedure AttachSurface(const ASurface: ITyTextSurface);
    procedure SurfaceChanged(Sender: TObject);
  public
    constructor Create(AEditor: TATSynEdit); overload;
    constructor Create(const ASurface: ITyTextSurface); overload;
    destructor Destroy; override;
    procedure BindDocument(ADocument: TTyDocument);
    procedure Unbind;
    procedure NavigateTo(ALine, AColumn: Integer);
    function SelectedText: UnicodeString;
    procedure SetOnCommit(AHandler: TTyEditorCommit);
    property Document: TTyDocument read FDocument;
  end;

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

constructor TTyEditorView.Create(AEditor: TATSynEdit);
var
  Surface: ITyTextSurface;
begin
  inherited Create;
  Surface := TATSynEditSurface.Create(AEditor);
  AttachSurface(Surface);
end;

constructor TTyEditorView.Create(const ASurface: ITyTextSurface);
begin
  inherited Create;
  AttachSurface(ASurface);
end;

destructor TTyEditorView.Destroy;
begin
  FDocument := nil;
  if Assigned(FSurface) then
  begin
    FSurface.SetReadOnly(True);
    FSurface.SetOnChange(nil);
  end;
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyEditorView.AttachSurface(const ASurface: ITyTextSurface);
begin
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Text surface must be assigned');
  FSurface := ASurface;
  FSurface.SetOnChange(@SurfaceChanged);
  Unbind;
end;

procedure TTyEditorView.BindDocument(ADocument: TTyDocument);
begin
  if not Assigned(ADocument) then
  begin
    Unbind;
    Exit;
  end;

  FDocument := ADocument;
  FRefreshing := True;
  try
    FSurface.SetReadOnly(False);
    FSurface.SetText(FDocument.Text);
    FSurface.SetReadOnly(FDocument.Encoding = teUnsupported);
  finally
    FRefreshing := False;
  end;
end;

procedure TTyEditorView.Unbind;
begin
  FDocument := nil;
  if Assigned(FSurface) then
    FSurface.SetReadOnly(True);
end;

procedure TTyEditorView.NavigateTo(ALine, AColumn: Integer);
var
  SurfaceLine, SurfaceColumn: Integer;
begin
  if ALine <= 0 then
    SurfaceLine := 0
  else
    SurfaceLine := ALine - 1;
  if AColumn <= 0 then
    SurfaceColumn := 0
  else
    SurfaceColumn := AColumn - 1;
  FSurface.SetCaretPosition(SurfaceColumn, SurfaceLine);
end;

function TTyEditorView.SelectedText: UnicodeString;
begin
  Result := FSurface.GetSelectedText;
end;

procedure TTyEditorView.SurfaceChanged(Sender: TObject);
begin
  if FRefreshing or not Assigned(FDocument) or
    (FDocument.Encoding = teUnsupported) then
    Exit;
  if Assigned(FOnCommit) then
    FOnCommit(FSurface.GetText)
  else
    FDocument.ReplaceText(FSurface.GetText);
end;

procedure TTyEditorView.SetOnCommit(AHandler: TTyEditorCommit);
begin
  FOnCommit := AHandler;
end;

end.
