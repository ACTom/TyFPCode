unit tyfpcode.ui.apiexplorerframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, tyControls.Memo, tyfpcode.ui.apiexplorerview,
  tyControls.Types, tyControls.Base;

const
  ApiExplorerTabId = 'api-explorer';

resourcestring
  ApiExplorerTabTitle = 'API Explorer';

type
  TTyApiExplorerFrame = class(TFrame, ITyThemedBackground)
    ExplorerMemo: TTyMemo;
  private
    FView: TTyApiExplorerView;
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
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

function TTyApiExplorerFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
