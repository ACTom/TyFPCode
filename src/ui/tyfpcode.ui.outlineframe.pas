unit tyfpcode.ui.outlineframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, tyControls.Memo, tyControls.Panel,
  tyfpcode.ui.outlineview;

type
  TTyOutlineFrame = class(TFrame)
    OutlineHeader: TTyPanel;
    OutlineMemo: TTyMemo;
  private
    FView: TTyOutlineView;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property View: TTyOutlineView read FView;
  end;

implementation

{$R *.lfm}

constructor TTyOutlineFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FView := TTyOutlineView.Create(OutlineMemo);
end;

destructor TTyOutlineFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  inherited Destroy;
end;

end.
