unit tyfpcode.ui.explorersectionsframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, tyControls.Accordion,
  tyControls.ExPanel, tyControls.GlyphButtons, tyControls.Icons.Lucide,
  tyControls.Frame;

type
  TTyExplorerSectionsFrame = class(TTyFrame)
    Sections: TTyAccordion;
    FoldersSection: TTyExPanel;
    FoldersActions: TTyExPanelActions;
    ExplorerRefreshButton: TTySpeedButton;
    OutlineSection: TTyExPanel;
    BookmarksSection: TTyExPanel;
  public
    constructor Create(AOwner: TComponent); override;
  end;

implementation

{$R *.lfm}

constructor TTyExplorerSectionsFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ExplorerRefreshButton.IconFont := TyLucideFont;
end;

end.
