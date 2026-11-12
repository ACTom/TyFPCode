unit tyfpcode.ui.apiexplorerframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, tyControls.Memo, tyfpcode.ui.apiexplorerview,
  tyControls.Frame;

const
  ApiExplorerTabId = 'api-explorer';

resourcestring
  ApiExplorerTabTitle = 'API Explorer';

type
  TTyApiExplorerFrame = class(TTyFrame)
    ExplorerMemo: TTyMemo;
  private
    FView: TTyApiExplorerView;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property View: TTyApiExplorerView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyApiExplorerFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FView := TTyApiExplorerView.Create(ExplorerMemo);
  FView.RenderEmpty;
end;

destructor TTyApiExplorerFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  inherited Destroy;
end;

end.
