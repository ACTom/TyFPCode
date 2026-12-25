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
    procedure EveryDesignedIconNamesItsSize;
  end;

implementation

uses
  LCLType, LResources;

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

function KeepResourceName(AModule: TFPResourceHMODULE; AType, AName: PChar;
  AList: PtrInt): LongBool; stdcall;
begin
  if PtrUInt(AName) > $FFFF then
    TStrings(AList).Add(AName);
  Result := True;
end;

procedure TIconStoreTests.EveryDesignedIconNamesItsSize;
const
  ToolSize = 14;
  TitleBarSize = 16;
var
  Designs: TStringList;
  Design: string;
  Seen: Integer;

  procedure Check(AText: TStrings);
  var
    Icons, Names, Sizes: TStringList;
    Line, Trimmed: string;
    Wanted: Integer;
  begin
    Wanted := ToolSize;
    if (Design = 'TMAINFORM') or (Design = 'TTYRUNBARFRAME') then
      Wanted := TitleBarSize;
    Icons := TStringList.Create;
    Names := TStringList.Create;
    Sizes := TStringList.Create;
    try
      for Line in AText do
      begin
        Trimmed := Trim(Line);
        if (Pos('object ', Trimmed) = 1) or (Pos('inherited ', Trimmed) = 1)
          or (Pos('inline ', Trimmed) = 1) or (Trimmed = 'item') then
        begin
          Names.Add(Trimmed);
          Icons.Add('');
          Sizes.Add('0');
        end
        else if Pos('GlyphName = ', Trimmed) = 1 then
          Icons[Icons.Count - 1] := Trimmed
        else if Pos('GlyphSize = ', Trimmed) = 1 then
          Sizes[Sizes.Count - 1] := Copy(Trimmed, 13, MaxInt)
        else if (Trimmed = 'end') or (Trimmed = 'end>') then
        begin
          if Icons[Icons.Count - 1] <> '' then
          begin
            AssertEquals(Design + ', ' + Names[Names.Count - 1],
              IntToStr(Wanted), Sizes[Sizes.Count - 1]);
            Inc(Seen);
          end;
          Icons.Delete(Icons.Count - 1);
          Names.Delete(Names.Count - 1);
          Sizes.Delete(Sizes.Count - 1);
        end;
      end;
    finally
      Sizes.Free;
      Names.Free;
      Icons.Free;
    end;
  end;

  procedure Read_;
  var
    Data: TResourceStream;
    Mark: array[0..3] of Char;
    Text_: TStringList;
    Written: TMemoryStream;
  begin
    Data := TResourceStream.Create(HInstance, Design, RT_RCDATA);
    Written := TMemoryStream.Create;
    Text_ := TStringList.Create;
    try
      if (Data.Read(Mark, SizeOf(Mark)) <> SizeOf(Mark)) or
        (Mark <> 'TPF0') then
        Exit;
      Data.Position := 0;
      LRSObjectBinaryToText(Data, Written);
      Written.Position := 0;
      Text_.LoadFromStream(Written);
      Check(Text_);
    finally
      Text_.Free;
      Written.Free;
      Data.Free;
    end;
  end;

begin
  Seen := 0;
  Designs := TStringList.Create;
  try
    EnumResourceNames(HInstance, RT_RCDATA, @KeepResourceName,
      PtrInt(Designs));
    for Design in Designs do
      if (Design = 'TMAINFORM') or (Pos('TTY', Design) = 1) then
        Read_;
  finally
    Designs.Free;
  end;
  AssertTrue(Format('%d designed icons were looked at', [Seen]), Seen > 35);
end;

initialization
  RegisterTest(TIconStoreTests);

end.
