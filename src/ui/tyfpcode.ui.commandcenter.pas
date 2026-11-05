unit tyfpcode.ui.commandcenter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.commandcenter;

type
  ITyCommandCenterSurface = interface
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyCommandCenterView = class
  private
    FSurface: ITyCommandCenterSurface;
  public
    constructor Create(const ASurface: ITyCommandCenterSurface);
    destructor Destroy; override;
    procedure Render(const AItems: TTyCenterItems);
  end;

implementation

constructor TTyCommandCenterView.Create(const ASurface: ITyCommandCenterSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyCommandCenterView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

function CenterRowText(const AItem: TTyCenterItem): string;
begin
  if (AItem.Kind = cikDocumentSymbol) or
    (AItem.Kind = cikWorkspaceSymbol) then
    Exit(AItem.Category + ': ' + AItem.Title + ' (' + AItem.Id + ':' +
      IntToStr(AItem.Line) + ')');
  if ((AItem.Kind = cikForm) or (AItem.Kind = cikComponent) or
    (AItem.Kind = cikTest) or (AItem.Kind = cikHelp) or
    (AItem.Kind = cikSetting)) and
    (AItem.Detail <> '') then
    Exit(AItem.Category + ': ' + AItem.Title + ' (' + AItem.Detail + ')');
  if AItem.Enabled then
    Result := AItem.Category + ': ' + AItem.Title + ' (' + AItem.Id + ')'
  else
    Result := AItem.Category + ': ' + AItem.Title + ' (' + AItem.Id + ') - ' +
      AItem.Reason;
end;

procedure TTyCommandCenterView.Render(const AItems: TTyCenterItems);
var
  I: Integer;
begin
  FSurface.ClearChoices;
  for I := 0 to High(AItems) do
    FSurface.AppendChoice(CenterRowText(AItems[I]));
end;

end.
