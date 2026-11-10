unit tyfpcode.core.textsurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document;

type
  TTyEditorCommit = procedure(const AText: UnicodeString) of object;

  ITyTextSurface = interface
    function GetText: UnicodeString;
    function GetSelectedText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure ReplaceTextKeepingView(const AText: UnicodeString);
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
    constructor Create(const ASurface: ITyTextSurface);
    destructor Destroy; override;
    procedure BindDocument(ADocument: TTyDocument);
    procedure Unbind;
    procedure NavigateTo(ALine, AColumn: Integer);
    function SelectedText: UnicodeString;
    procedure SetOnCommit(AHandler: TTyEditorCommit);
    property Document: TTyDocument read FDocument;
  end;

implementation

function WithLfLines(const AText: UnicodeString): UnicodeString;
begin
  Result := UnicodeStringReplace(UnicodeStringReplace(AText, #13#10, #10,
    [rfReplaceAll]), #13, #10, [rfReplaceAll]);
end;

function HoldSameLines(const AFirst, ASecond: UnicodeString): Boolean;
begin
  Result := WithLfLines(AFirst) = WithLfLines(ASecond);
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
var
  SameDocument: Boolean;
begin
  if not Assigned(ADocument) then
  begin
    Unbind;
    Exit;
  end;

  SameDocument := FDocument = ADocument;
  FDocument := ADocument;
  FRefreshing := True;
  try
    FSurface.SetReadOnly(False);
    if not SameDocument then
      FSurface.SetText(FDocument.Text)
    else if not HoldSameLines(FSurface.GetText, FDocument.Text) then
      FSurface.ReplaceTextKeepingView(FDocument.Text);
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
