unit tyfpcode.build.outputchannels;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.build.outputsurface;

type
  TTyOutputChannel = (tocBuild, tocRun, tocLanguage, tocDocumentation,
    tocWorkbench, tocGit);

  TTyOutputChannels = class;

  TTyChannelSurface = class(TInterfacedObject, ITyOutputSurface)
  private
    FChannel: TTyOutputChannel;
    FOwner: TTyOutputChannels;
    function Target(out ASurface: ITyOutputSurface): Boolean;
  public
    constructor Create(AOwner: TTyOutputChannels; AChannel: TTyOutputChannel);
    procedure Detach;
    function IsScrolledToEnd: Boolean;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    procedure RemoveRows(AIndex, ACount: Integer);
    procedure ReplaceRow(AIndex: Integer; const AText: string);
    procedure ScrollToEnd;
  end;

  TTyOutputChannels = class
  private
    FOnShownChange: TNotifyEvent;
    FShown: TTyOutputChannel;
    FSurface: ITyOutputSurface;
    FSurfaces: array[TTyOutputChannel] of TTyChannelSurface;
    FSurfaceRefs: array[TTyOutputChannel] of ITyOutputSurface;
    FViews: array[TTyOutputChannel] of TTyOutputView;
  public
    constructor Create(const ASurface: ITyOutputSurface);
    destructor Destroy; override;
    function View(AChannel: TTyOutputChannel): TTyOutputView;
    procedure Show(AChannel: TTyOutputChannel);
    property Shown: TTyOutputChannel read FShown;
    property OnShownChange: TNotifyEvent read FOnShownChange
      write FOnShownChange;
  end;

function OutputChannelCaption(AChannel: TTyOutputChannel): string;

implementation

resourcestring
  OutputChannelBuild = 'Build';
  OutputChannelRun = 'Run';
  OutputChannelLanguage = 'Language';
  OutputChannelDocumentation = 'Documentation';
  OutputChannelWorkbench = 'TyFPCode';
  OutputChannelGit = 'Git';

function OutputChannelCaption(AChannel: TTyOutputChannel): string;
begin
  case AChannel of
    tocBuild: Result := OutputChannelBuild;
    tocRun: Result := OutputChannelRun;
    tocLanguage: Result := OutputChannelLanguage;
    tocDocumentation: Result := OutputChannelDocumentation;
    tocWorkbench: Result := OutputChannelWorkbench;
    tocGit: Result := OutputChannelGit;
  end;
end;

constructor TTyChannelSurface.Create(AOwner: TTyOutputChannels;
  AChannel: TTyOutputChannel);
begin
  inherited Create;
  FOwner := AOwner;
  FChannel := AChannel;
end;

procedure TTyChannelSurface.Detach;
begin
  FOwner := nil;
end;

function TTyChannelSurface.Target(out ASurface: ITyOutputSurface): Boolean;
begin
  Result := Assigned(FOwner) and (FOwner.Shown = FChannel);
  if Result then
    ASurface := FOwner.FSurface
  else
    ASurface := nil;
end;

function TTyChannelSurface.IsScrolledToEnd: Boolean;
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Result := Surface.IsScrolledToEnd
  else
    Result := True;
end;

procedure TTyChannelSurface.AppendRow(const AText: string);
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.AppendRow(AText);
end;

procedure TTyChannelSurface.BeginUpdate;
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.BeginUpdate;
end;

procedure TTyChannelSurface.Clear;
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.Clear;
end;

procedure TTyChannelSurface.EndUpdate;
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.EndUpdate;
end;

procedure TTyChannelSurface.RemoveRows(AIndex, ACount: Integer);
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.RemoveRows(AIndex, ACount);
end;

procedure TTyChannelSurface.ReplaceRow(AIndex: Integer; const AText: string);
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.ReplaceRow(AIndex, AText);
end;

procedure TTyChannelSurface.ScrollToEnd;
var
  Surface: ITyOutputSurface;
begin
  if Target(Surface) then
    Surface.ScrollToEnd;
end;

constructor TTyOutputChannels.Create(const ASurface: ITyOutputSurface);
var
  Channel: TTyOutputChannel;
begin
  inherited Create;
  if not Assigned(ASurface) then
    raise EArgumentNilException.Create('Output surface must be assigned');
  FSurface := ASurface;
  FShown := tocBuild;
  for Channel := Low(TTyOutputChannel) to High(TTyOutputChannel) do
  begin
    FSurfaces[Channel] := TTyChannelSurface.Create(Self, Channel);
    FSurfaceRefs[Channel] := FSurfaces[Channel];
    FViews[Channel] := TTyOutputView.Create(FSurfaceRefs[Channel]);
  end;
end;

destructor TTyOutputChannels.Destroy;
var
  Channel: TTyOutputChannel;
begin
  for Channel := Low(TTyOutputChannel) to High(TTyOutputChannel) do
  begin
    FSurfaces[Channel].Detach;
    FreeAndNil(FViews[Channel]);
    FSurfaceRefs[Channel] := nil;
  end;
  FSurface := nil;
  inherited Destroy;
end;

function TTyOutputChannels.View(AChannel: TTyOutputChannel): TTyOutputView;
begin
  Result := FViews[AChannel];
end;

procedure TTyOutputChannels.Show(AChannel: TTyOutputChannel);
var
  Index: Integer;
  Source: TTyOutputView;
begin
  if AChannel = FShown then
    Exit;
  FShown := AChannel;
  Source := FViews[AChannel];
  FSurface.Clear;
  FSurface.BeginUpdate;
  try
    for Index := 0 to Source.RowCount - 1 do
      FSurface.AppendRow(Source.RowText(Index));
  finally
    FSurface.EndUpdate;
  end;
  FSurface.ScrollToEnd;
  if Assigned(FOnShownChange) then
    FOnShownChange(Self);
end;

end.
