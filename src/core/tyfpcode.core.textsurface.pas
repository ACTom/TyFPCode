unit tyfpcode.core.textsurface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.document, tyfpcode.core.encodings;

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

  ITyKeptTexts = interface
    ['{3C0B8B0E-7F0B-4C1A-9D53-5A0E1B7C64D2}']
    procedure ShowText(AOwner: TObject; const AText: UnicodeString);
    procedure ForgetText(AOwner: TObject);
  end;

  TTyEditorView = class
  private
    FSurface: ITyTextSurface;
    FDocument: TTyDocument;
    FCommitted: UnicodeString;
    FCommitting: Boolean;
    FRefreshing: Boolean;
    FOnCommit: TTyEditorCommit;
    procedure AttachSurface(const ASurface: ITyTextSurface);
    procedure SurfaceChanged(Sender: TObject);
    function SurfaceHolds(const AText: UnicodeString): Boolean;
  public
    constructor Create(const ASurface: ITyTextSurface);
    destructor Destroy; override;
    procedure BindDocument(ADocument: TTyDocument);
    procedure Unbind;
    procedure Forget(ADocument: TTyDocument);
    procedure NavigateTo(ALine, AColumn: Integer);
    function SelectedText: UnicodeString;
    procedure SetOnCommit(AHandler: TTyEditorCommit);
    property Document: TTyDocument read FDocument;
  end;

function HoldSameLines(const AFirst, ASecond: UnicodeString): Boolean;

implementation

function HoldSameLines(const AFirst, ASecond: UnicodeString): Boolean;
var
  First, FirstEnd, Second, SecondEnd: PWideChar;

  function StepOverEnding(var AAt: PWideChar): Boolean;
  begin
    Result := (AAt^ = #10) or (AAt^ = #13);
    if not Result then
      Exit;
    if (AAt^ = #13) and ((AAt + 1)^ = #10) then
      Inc(AAt);
    Inc(AAt);
  end;

begin
  if Pointer(AFirst) = Pointer(ASecond) then
    Exit(True);
  First := PWideChar(AFirst);
  Second := PWideChar(ASecond);
  FirstEnd := First + Length(AFirst);
  SecondEnd := Second + Length(ASecond);
  while (First < FirstEnd) and (Second < SecondEnd) do
    if (First^ = Second^) and (First^ <> #13) and (First^ <> #10) then
    begin
      Inc(First);
      Inc(Second);
    end
    else if not StepOverEnding(First) or not StepOverEnding(Second) then
      Exit(False);
  Result := (First >= FirstEnd) and (Second >= SecondEnd);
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
  Kept: ITyKeptTexts;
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
    begin
      FCommitting := False;
      if Supports(FSurface, ITyKeptTexts, Kept) then
        Kept.ShowText(FDocument, FDocument.Text)
      else
        FSurface.SetText(FDocument.Text);
    end
    else if not SurfaceHolds(FDocument.Text) then
    begin
      FCommitting := False;
      FSurface.ReplaceTextKeepingView(FDocument.Text);
    end;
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

procedure TTyEditorView.Forget(ADocument: TTyDocument);
var
  Kept: ITyKeptTexts;
begin
  if FDocument = ADocument then
    Unbind;
  if Supports(FSurface, ITyKeptTexts, Kept) then
    Kept.ForgetText(ADocument);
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
  FCommitted := FSurface.GetText;
  FCommitting := True;
  try
    if Assigned(FOnCommit) then
      FOnCommit(FCommitted)
    else
      FDocument.ReplaceText(FCommitted);
  finally
    FCommitting := False;
    FCommitted := '';
  end;
end;

function TTyEditorView.SurfaceHolds(const AText: UnicodeString): Boolean;
begin
  if FCommitting then
    Result := FDocument.TookText(FCommitted) or
      HoldSameLines(FCommitted, AText)
  else
    Result := HoldSameLines(FSurface.GetText, AText);
end;

procedure TTyEditorView.SetOnCommit(AHandler: TTyEditorCommit);
begin
  FOnCommit := AHandler;
end;

end.
