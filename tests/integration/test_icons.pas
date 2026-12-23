unit test_icons;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, fpcunit, testregistry, tyControls.AdvancedListBox,
  tyControls.ListView, tyControls.TreeView, tyfpcode.core.listsurface,
  tyfpcode.core.treesurface, tyfpcode.ui.advlistsurface, tyfpcode.ui.icons,
  tyfpcode.ui.listsurface, tyfpcode.ui.treesurface;

type
  TIconStoreTests = class(TTestCase)
  private
    FChanges: Integer;
    FHost: TForm;
    procedure NoteChange(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ListsAndTreesShareOneIconList;
    procedure ARenderOfNewIconsTellsTheControlsOnce;
    procedure ARenderOfKnownIconsTellsNobody;
    procedure AnotherSizeIsDrawnWhenItIsAskedFor;
    procedure ARowKeepsTheIconItWasGiven;
  end;

implementation

const
  NewIcons: array[0..4] of string = ('anchor', 'apple', 'award', 'axe',
    'banana');

procedure TIconStoreTests.SetUp;
begin
  inherited SetUp;
  FHost := TForm.CreateNew(nil);
  FChanges := 0;
  TyFPCodeIcons.Images.AddHandlerOnChange(@NoteChange);
end;

procedure TIconStoreTests.TearDown;
begin
  TyFPCodeIcons.Images.RemoveHandlerOnChange(@NoteChange);
  FreeAndNil(FHost);
  inherited TearDown;
end;

procedure TIconStoreTests.NoteChange(Sender: TObject);
begin
  Inc(FChanges);
end;

procedure TIconStoreTests.ListsAndTreesShareOneIconList;
var
  Boxed: TTyAdvancedListBox;
  BoxedRef, ListedRef: ITyListSurface;
  Listed: TTyListView;
  Planted, Grown: TTyTreeView;
  PlantedRef, GrownRef: ITyTreeSurface;
begin
  Boxed := TTyAdvancedListBox.Create(FHost);
  Listed := TTyListView.Create(FHost);
  Planted := TTyTreeView.Create(FHost);
  Grown := TTyTreeView.Create(FHost);
  BoxedRef := TTyAdvancedListBoxSurface.Create(Boxed);
  ListedRef := TTyListViewSurface.Create(Listed);
  PlantedRef := TTyTreeViewSurface.Create(Planted);
  GrownRef := TTyVirtualTreeSurface.Create(Grown);
  AssertSame('the list box draws from the shared icons',
    TyFPCodeIcons.Images, Boxed.Images);
  AssertSame('so does the list', TyFPCodeIcons.Images, Listed.SmallImages);
  AssertSame('and the tree', TyFPCodeIcons.Images, Planted.Images);
  AssertSame('and the virtual tree', TyFPCodeIcons.Images, Grown.Images);
end;

procedure TIconStoreTests.ARenderOfNewIconsTellsTheControlsOnce;
var
  Icon: string;
  Listed: TTyListView;
  Surface: ITyListSurface;
begin
  Listed := TTyListView.Create(FHost);
  Surface := TTyListViewSurface.Create(Listed);
  Surface.BeginUpdate;
  for Icon in NewIcons do
    Surface.AddRow([Icon], Icon, True);
  Surface.EndUpdate;
  AssertEquals('five new icons are one change', 1, FChanges);
end;

procedure TIconStoreTests.ARenderOfKnownIconsTellsNobody;
var
  Grown: TTyTreeView;
  Icon: string;
  Surface: ITyTreeSurface;
begin
  for Icon in NewIcons do
    TyFPCodeIcons.IndexOf(Icon);
  FChanges := 0;
  Grown := TTyTreeView.Create(FHost);
  Surface := TTyVirtualTreeSurface.Create(Grown);
  Surface.BeginUpdate;
  for Icon in NewIcons do
    Surface.AddNode(TyNoTreeNode, Icon, Icon, False);
  Surface.EndUpdate;
  AssertEquals('known icons change nothing', 0, FChanges);
end;

procedure TIconStoreTests.AnotherSizeIsDrawnWhenItIsAskedFor;
var
  Fresh: TTyIconStore;
begin
  Fresh := TTyIconStore.Create;
  try
    AssertEquals(0, Fresh.IndexOf('folder'));
    AssertEquals('an icon is drawn at one size', 1,
      Fresh.Images.ResolutionCount);
    AssertEquals('a finer screen gets its own', Fresh.Images.Width * 2,
      Fresh.Images.ResolutionForPPI[0, 192, 1].Width);
    AssertEquals('and only that one more', 2, Fresh.Images.ResolutionCount);
  finally
    Fresh.Free;
  end;
end;

procedure TIconStoreTests.ARowKeepsTheIconItWasGiven;
var
  Icon: string;
  Index: Integer;
  Listed: TTyListView;
  Surface: TTyListViewSurface;
  SurfaceRef: ITyListSurface;
begin
  Listed := TTyListView.Create(FHost);
  Surface := TTyListViewSurface.Create(Listed);
  SurfaceRef := Surface;
  Surface.BeginUpdate;
  for Icon in NewIcons do
    Surface.AddRow([Icon], Icon, True);
  Surface.EndUpdate;
  for Index := 0 to High(NewIcons) do
  begin
    AssertEquals('the row names its icon', NewIcons[Index],
      Listed.Items[Index].ImageName);
    AssertEquals('and the icon list holds it', NewIcons[Index],
      TyFPCodeIcons.Images.Names[TyFPCodeIcons.IndexOf(NewIcons[Index])]);
  end;
  AssertEquals('no icon is none', -1, TyFPCodeIcons.IndexOf(''));
end;

initialization
  RegisterTest(TIconStoreTests);

end.
