# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R61。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 到 R24 是同一天接入这个版本时发现的，R25 和 R26 是 2026-12-14 用上图标条的键盘操作时发现的，
R27 和 R28 是同一天客户在窗口里用 Explorer 的节标题时发现的。
2026-12-20 TyControls 对照它的 `main`（`d8a3faf58`）审过 R21 到 R30：R7（类名 `TTyRichEdit`）、R21（`a608affbe`）和 R30（`0b3f18a99`）已在上游实现；R22 到 R29 作为 TyControls 的 issue #615–#622，2026-12-21 在上游 `main`（`7ab36cdab`）全部实现。这些都从本文件删除，变通办法记在 current.md，等固定版本挪过去；2026-12-22 本项目固定的版本挪到了 `f472b1080`，同一天又挪到 `0e2f47580`，这些变通办法都已去掉。
R31 到 R42 是 2026-12-22 逐页测量 Workbench 性能时发现的，都是性能问题。除 R36 外，TyControls 在 2026-12-22 和 23 日全部实现（issue #627、#651–#658），本项目固定的版本 2026-12-23 挪到
`9556e311d` 时从本文件删除；去掉的变通办法和测量结果记在 [`docs/acceptance/tycontrols-4d.md`](acceptance/tycontrols-4d.md)。R36 还没有实现。
R43 到 R49 是 2026-12-23 用 TyControls 做窗体设计器（组件面板、对象查看器、组件树、画布）时发现的，写在「控件请求」一节；
R50 是 2026-12-24 做设置页时发现的，R51 和 R52 是同一天客户觉得标题栏和菜单的图标太大时发现的，也写在那一节。
R53 是 2026-12-25 做跨文件替换时发现的，R54 是同一天做 Git 历史页时发现的，R55 和 R56 是做断点和监视时、R57 到 R59 是重做调试视图时发现的，R60 是同一天在调试视图里修改字符串时发现的。
2026-12-25 TyControls 接受了 R43 到 R59，开了 issue #704–#720，合并进它的 `main` 之后再升级固定版本；R36 决定不做，我们的变通办法留着。
做法和这里的建议不同的有四条：R43 把最小尺寸放进 LCL 的 `SetInterfaceConstraints`，读下限改用 `EffectiveMinWidth` 和 `EffectiveMinHeight`；
R48 只在设计器里放下菜单栏时才靠上并关联，默认值不变，我们的设计器要不要走同一条路等它做完再定；R51 只有标题栏给图标大小；
R59 除了 `ActivateOnPopup`，「鼠标离开就关」是另一个属性 `CloseOnMouseLeave`，默认关。

下面的分工是规格的规定，不是建议：通用的界面控件作为可复用的 UI 库放在 TyControls；IDE 架构（Layout Graph、View
Registry、Window Manager、Document Group Service、布局的持久化与迁移、模式叠加层、焦点历史）放在 TyFPCode，从不在这里请求。
依据：产品规格 24.6。

## 不请求的内容（留在 TyFPCode，列在这里以免重复提出）

- Logical Layout Graph、View Registry、Window Manager、模式叠加层、布局的导入导出与迁移、按显示器恢复。
- 终端会话模型、shell 配置、任务图、problem matcher。
- Command Center、状态栏的上下文项、Operation Center、通知路由。
- 把面板标签拖进侧栏。Workbench 让面板标签留在面板里。

## 性能请求

依据：产品规格 31.17（输入到画出 p95 ≤ 16 ms）。
测量条件：Release，Windows 10，Xeon Silver 4216 2.1 GHz 虚拟机，远程桌面，96 DPI，没有显卡加速。

### R36 小按钮也各占一个窗口句柄

状态：`requested`

- **复现**：统计 TyFPCode 主窗体建好后的控件：273 个控件里有 251 个带窗口句柄，其中 22 个是 `TTySpeedButton`，
  17 个是 `TTyButton`，41 个是 `TTyScrollBar`。
- **期望**：`TTySpeedButton` 像 LCL 的 `TSpeedButton` 和 TyControls 自己的 `TTyLabel` 一样，没有自己的窗口。
- **实际**：`TTySpeedButton` 从 `TTyGlyphButtonBase` 往上是 `TTyCustomControl`，每个都要建窗口、单独收 `WM_PAINT`，
  移动和显隐也各是一次系统调用。
- **影响**：建主窗体时采样里六成多花在建窗口句柄上（这个比例是 `0e2f47580` 之前测的）。
  固定版本挪到 `9556e311d` 之后，绘制已经不是瓶颈：缩放窗口一步约 91 ms（CPU，预算 33 ms），其中约 40% 是 Windows
  逐个移动子窗口，TyControls 的全部绘制只占约 14%（2026-12-23，2540×1248，Release）。
- **建议**：`TTySpeedButton` 改成 `TTyGraphicControl` 的后代，或者另外提供一个不带窗口的版本；滚动条在需要滚动之前不建句柄。
- **变通**：没有。

## 控件请求

依据：产品规格 26.8、26.12、26.13。都在 TyControls `9556e311d` 上确认过。

### R43 量出来的最小尺寸写进了 `.lfm`

状态：`accepted`，[TyControls/TyControls#704](https://github.com/TyControls/TyControls/issues/704)

- **复现**：在窗体上放一个 `TTyButton`，什么都不改，存盘，看 `.lfm`；换一种主题或缩放比例再打开、再存盘。
- **期望**：`.lfm` 里只有开发者设过的值。控件自己量出来的尺寸不属于窗体。
- **实际**：控件把量出来的结果写进 published 的 `Constraints.MinWidth` / `Constraints.MinHeight`
  （`tyControls.Button.pas:1292`、`:1303`，`tyControls.CheckBox.pas:768`、`:773`，`tyControls.ButtonGroup.pas:2266`），
  流式写出时它们和开发者设的值分不出来，于是 `.lfm` 多出 `Constraints.MinHeight = 28` 这样的行，换主题之后值还会变。
  反过来，开发者设过的值也保不住：`.lfm` 里写着 `Constraints.MinHeight = 50`、`Constraints.MinWidth = 150` 的 `TTyButton`，
  载入之后是 19 和 29（2026-12-23，`0e2f47580`，标题 `Ok`）。
- **影响**：打开窗体改一个属性，版本库里多出一串无关的改动；这些值跟着 `.lfm` 到了别的主题下就是错的，控件缩不回去。
  开发者想让按钮至少多宽，运行时不起作用。
- **建议**：量出来的下限放在控件自己的字段里，在 `ConstrainedResize` 或 `CalculatePreferredSize` 里生效，不去改 `Constraints`；
  或者让 `Constraints` 只在开发者改过时才写出。
- **变通**：设计器宿主写 `.lfm` 时去掉这两项，除非改的正是 `Constraints`。

### R44 `TTyTreeView` 不能从代码选中几个节点

状态：`accepted`，[TyControls/TyControls#705](https://github.com/TyControls/TyControls/issues/705)

- **复现**：`Options` 含 `toMultiSelect` 的树，依次执行 `NodeSelected[A] := True` 和 `NodeSelected[B] := True`。
- **期望**：两个节点都选中，和按住 Ctrl 点出来的一样。LCL 的 `TTreeView` 可以用 `Node.MultiSelected`。
- **实际**：第二句把第一个取消了：`SetSelected` 先调用 `ClearSelectedNode`。能加选的只有名字带 `Internal` 的 `InternalSetSelected`，
  它不重画、不触发 `OnChange`，文档里也没有。
- **影响**：画布上选了几个控件，组件树要跟着显示同样的几个，这是设计器的基本要求。
- **建议**：给一个公开的 `AddToSelection(Node)` 或 `SelectNodes([...])`，一次触发一个 `OnChange`。
- **变通**：先用 `NodeSelected` 选中主要的那个，其余的用 `InternalSetSelected`，再 `Invalidate`。

### R45 `TTyTreeView` 的图标位只有一级缩进那么宽

状态：`accepted`，[TyControls/TyControls#706](https://github.com/TyControls/TyControls/issues/706)

- **复现**：`Indent = 16`，`Images` 是 24×24 的图标列表，给节点设图标。
- **期望**：图标占的宽度等于图标列表的宽度，文字从图标右边开始。
- **实际**：图标位的宽度取 `Indent`（`tyControls.TreeView.pas:2456`），24 像素的图标盖住文字的前 8 个像素；
  把 `Indent` 加到 24，每一级又都缩进得太深。
- **影响**：Lazarus 的组件图标是 24 像素的，组件树只好另外缩一份 16 像素的。
- **建议**：图标位宽取 `max(Indent, Images 的宽度)`，或者加一个 `ImageSlotWidth`。
- **变通**：`tyfpcode.ui.designicons` 里另存一份缩到 16 像素的图标给树用。

### R46 `TTyValueListEditor` 没有公开的方法结束单元格编辑

状态：`accepted`，[TyControls/TyControls#707](https://github.com/TyControls/TyControls/issues/707)

- **复现**：用户正在改一行的值，这时别处选了另一个组件，宿主要把整张表换成那个组件的属性。
- **期望**：公开的 `EndEdit(ACommit)`，宿主先提交或放弃，再换数据。
- **实际**：`BeginEdit` 是公开的，`EndEdit` 在 `protected` 里（`tyControls.ValueListEditor.pas:431`），宿主只能靠抢走焦点来结束它。
- **影响**：不先结束，改到一半的字会落到新组件的同名行上。
- **建议**：把 `EndEdit` 放到 `public`。
- **变通**：在同一个单元里声明子类 `TTyValueListAccess` 借它的受保护方法。

### R47 `TTyValueListEditor` 的一行不能既有下拉列表又有「…」按钮

状态：`accepted`，[TyControls/TyControls#708](https://github.com/TyControls/TyControls/issues/708)

- **复现**：显示一个既有取值列表又有对话框的属性，例如 `TMenuItem.ShortCut`（它的属性编辑器是
  `paValueList` 加 `paDialog`）。Lazarus 的对象查看器在这样的行上同时显示下拉箭头和「…」。
- **期望**：`vekEnum` 的行可以再带一个「…」，点它触发 `OnEditRow`。
- **实际**：「…」只属于 `vekFont` 和 `vekDialog`（`tyControls.ValueListEditor.pas:2514`），选了下拉就没有按钮。
- **影响**：这类属性在属性列表里看不出还有编辑对话框。
- **建议**：给 `TTyValueRow` 加一个 `HasDialog: Boolean`，和 `EditorKind` 互不相关。
- **变通**：显示下拉列表，双击行名或按 Ctrl+Enter 打开对话框。

### R48 `TTyMenuBar` 放到窗体上看不见，也不会自动关联

状态：`accepted`，[TyControls/TyControls#709](https://github.com/TyControls/TyControls/issues/709)

- **复现**：在 `TTyForm` 上放一个 `TMainMenu`（加几个菜单项），再放一个 `TTyMenuBar`，把它的 `Menu` 指向这个菜单。
- **期望**：放下就看得见，像 `TTyTitleBar` 那样靠顶、占满宽度；窗体的 `MenuBar` 自动指向它，和 `TitleBar` 一样；
  如果窗体上只有一个 `TMainMenu`，`Menu` 也可以一起填好。
- **实际**：放下时宽度是 0（`.lfm` 里写成 `Width = 0`、`Height = 28`），设了 `Menu` 之后仍然是 0，画布上什么都没有，只能从组件树里选中它。
  `TitleBar` 会自动关联，`MenuBar` 要自己设，不设的话快捷键不起作用。
- **影响**：习惯了 LCL 的人放下 `TMainMenu` 就有菜单，在 `TTyForm` 上做完这些步骤仍看不到菜单，不知道哪里错了。
- **建议**：给一个和 `TTyTitleBar` 一致的初始位置（`Align = alTop`）和默认宽度，并在放上窗体时关联 `MenuBar`。
- **变通**：没有做；在对象检查器里设 `Align = alTop` 和窗体的 `MenuBar`。

### R49 `TTyValueListEditor` 的名字列不能逐行设颜色

状态：`accepted`，[TyControls/TyControls#710](https://github.com/TyControls/TyControls/issues/710)

- **复现**：做一个对象查看器：引用别的组件的属性（`Action`、`PopupMenu`）名字用红色，对象展开后的子属性名字用绿色，
  只读的用灰色。Delphi 和 Lazarus 的对象查看器都是这样。
- **期望**：`TTyValueRow` 有和 `TextColor` 对应的名字颜色；选中的行仍用主题的选中颜色。
- **实际**：`TextColor` 只管值这一列（`tyControls.ValueListEditor.pas:60`、`:3357`），名字列的颜色只来自主题的
  `TyValueListEditorKey`，整张表一个颜色。而且行被选中时 `TextColor` 照样盖过主题的选中文字颜色，红字会落在蓝底上。
- **影响**：看不出哪些属性指向别的组件，而这是 Delphi、Lazarus 用户一眼就找的信息。
- **建议**：给 `TTyValueRow` 加 `KeyColor: TColor`（默认 `clDefault`）；选中的行不用这两个颜色，或者给一个事件，
  带上行的状态来问颜色。
- **变通**：`tyfpcode.ui.rowink` 里的同名子类重写 `PaintItemContent`，把换了文字颜色的样式交给控件自己画，选中的行不换。

### R50 `TTyToggleSwitch` 在代码里设 `Checked` 也播放滑动动画

状态：`accepted`，[TyControls/TyControls#711](https://github.com/TyControls/TyControls/issues/711)

- **复现**：设置页重复使用同一批行。换一页或搜索时，代码把一行的开关从上一个选项的值设成下一个选项的值。
- **期望**：代码设值时直接到位，只有用户点击、按键时才滑动；或者给一个不播放动画的设值方法。
- **实际**：每次 `Checked` 改变都走 `SetChecked` 的动画，换一页时所有开关一起滑动，看起来像设置自己变了。
- **影响**：任何重复使用控件的列表、属性页都会这样。
- **建议**：`SetCheckedNow(AValue)`，或者让动画只跟随 `Click`、`Toggle` 和键盘。
- **变通**：设值前后把 `AnimationsEnabled` 关掉再打开（`src/ui/tyfpcode.ui.optionrow.pas` 的 `Fill`）。

### R51 标题栏上的图标按钮默认撑满标题栏的高度

状态：`accepted`，[TyControls/TyControls#712](https://github.com/TyControls/TyControls/issues/712)

- **复现**：在 35 像素高的 `TTyTitleBar` 上放几个 `TTySpeedButton`（`ghost`，只设 `GlyphName`，不设 `GlyphSize`），高度和标题栏一样。
- **期望**：图标和标题栏自己的图标（`--titlebar-icon-size`，16 像素）、工具窗口条的图标（`--toolwindow-glyph-size`，16 像素）一样大。
- **实际**：没设 `GlyphSize` 的图标取按钮内容区的高度，这里是 35 - 2 × 6 = 23 像素的方框，看得见的笔画 21 像素（100% 缩放）。旁边的
  最小化、最大化、关闭只有 10 像素，工具窗口条的图标 16 像素。同一窗口里高 22、24、28 的按钮，图标是 10、12、16 像素。
- **影响**：每个往标题栏放按钮的程序都要自己发现这件事，并给每个按钮设一遍尺寸；漏掉一个就大一圈。
- **建议**：`TTyTitleBar` 像 `TTyToolBar` 那样实现 `ITyGlyphSizeHost`，回答一个令牌，例如 `--titlebar-button-icon-size`，默认等于
  `--titlebar-icon-size`；`TTyPanel` 和工具窗口的 `Actions` 也可以这样。
- **变通**：每个按钮都设 `GlyphSize`：标题栏 16，其它地方 14；测试 `EveryDesignedIconNamesItsSize` 和
  `IconsHaveOneSizeForTheirPlace` 保证没有漏掉的。

### R52 菜单的图标紧贴文字，也没有单独的尺寸令牌

状态：`accepted`，[TyControls/TyControls#713](https://github.com/TyControls/TyControls/issues/713)

- **复现**：给 `TMainMenu` 设一个默认尺寸（16 像素）的 `TTyLucideImageList`，用经典密度的主题打开菜单。
- **期望**：图标和文字之间有看得出的间隙；菜单图标的大小能在主题里定。
- **实际**：`--menu-check-slot` 是 18 像素，图标在里面居中，和文字只隔 1 到 2 像素；图标比槽宽时槽跟着变宽，间隙是 0。行高 20 像素，
  上下两个图标只隔 4 像素。图标大小只能由图像列表或 `ImagesWidth` 决定，主题管不到。
- **影响**：带图标的菜单看起来很挤，图标显得过大。
- **建议**：加 `--menu-icon-gap`（图标和文字的间隙，图标撑宽槽时也保留）和 `--menu-icon-size`（列表是 `TTyVirtualImageList` 时按它画）。
- **变通**：主题里 `--menu-check-slot` 改成 24 像素，`TyMenuItem` 的内边距改成 `5px 4px`（行高 22）；菜单用自己的 14 像素图标列表。
  不用 `ImagesWidth = 14`，因为共用的列表要到第一次打开菜单时才画这个尺寸，那一次从 17 毫秒变成 90 毫秒。

### R53 深色主题里，树和列表没勾选的复选框看不见

状态：`accepted`，[TyControls/TyControls#714](https://github.com/TyControls/TyControls/issues/714)

- **复现**：深色主题，给 `TTyTreeView` 打开 `toCheckSupport`，取消一行的勾选。
- **期望**：空的复选框仍然看得出是一个框，和 `TTyCheckBox` 一样能分辨。
- **实际**：`TyTreeCheckBox, TyListViewCheckBox` 的底色是 `--input-bg`，和树的底色一样，边框是 `--border`，和底色只差一点，
  空框几乎看不见，用户不知道那里可以点。浅色主题的边框也很淡。
- **影响**：所有在深色主题里用树或列表复选框的程序；半选和勾选的状态看得见，只有没勾选的看不见。
- **建议**：边框用 `alpha(var(--on-surface), 0.4)` 一类与文字颜色挂钩的值，或者加一个令牌 `--checkbox-border`，三种复选框共用。
- **变通**：`ide/themes/` 的两个主题里把这条规则的边框改成 `alpha(var(--on-surface), 0.4)`。

### R54 控件列表的条目模板里，靠右锚定的控件不跟着条目变宽

状态：`accepted`，[TyControls/TyControls#715](https://github.com/TyControls/TyControls/issues/715)

- **复现**：窗体设计器里放一个宽 720 的 `TTyControlList`，模板里放一个 `Anchors = [akTop, akRight]`、`Left = 500`、`Width = 206` 的
  `TTyLabel`。运行时把列表拉到 800 宽。
- **期望**：标签离条目右边缘的距离不变，和窗体上别的容器一样。
- **实际**：标签留在 `Left = 500`。`akLeft + akRight` 的控件同样不变宽。模板 `TTyControlListTemplate` 载入时还没有设计时的宽度
  （`EnsureTemplateSize` 到第一次绘制才设），LCL 记下的锚定基准是错的，第一次 `Relayout` 就把当时的位置当成了基准。
- **影响**：条目宽度跟着窗口变的列表，右侧的内容（时间、数量、标签）都放不到右边。`Align` 没有这个问题。
- **建议**：载入时（`Loaded` 或读到子控件之前）把模板设成设计时列表的条目宽度，再让 LCL 记基准。
- **变通**：`TTyHistoryFrame` 和 `TTyBookmarksFrame` 的模板改用 `Align`。

### R55 窄处的警告条把标题挤没了

状态：`accepted`，[TyControls/TyControls#716](https://github.com/TyControls/TyControls/issues/716)

- **复现**：在 228 像素宽的侧栏里放一个 `TTyAlert`，`Message` 是 `Exception EMine: first`，`Actions` 里加一项
  `Ignore this exception`。
- **期望**：标题看得完整。放不下时，操作排到文字下面一行，或者标题换行，横条跟着变高。
- **实际**：操作先按自己的文字占满宽度，标题只剩 25 像素，显示成 `Ex...`。`Message` 不换行，`Description` 也只有一行。
- **影响**：侧栏、停靠窗口这类窄的地方都放不下带操作的警告条，而最要紧的正是标题。
- **建议**：加 `WordWrap`，以及操作的位置（`ActionsPosition`：右侧、下方、自动）；`AutoSize` 按结果算高度。
- **变通**：标题只写异常的类名，消息放进 `Description`，操作缩成一个词 `Ignore`，完整的文字放进 `Hint`。

### R56 每个字符串表格一创建就带着十个隐藏的编辑器

状态：`accepted`，[TyControls/TyControls#717](https://github.com/TyControls/TyControls/issues/717)

- **复现**：创建一个 `TTyStringGrid`，不打开任何编辑，数它的 `ComponentCount`，并和 `TTyDrawGrid` 比较创建的时间。
- **期望**：编辑器在第一次用到时才创建；只编辑文字的表格不会有备忘录、滑块和计算器。
- **实际**：构造函数里就创建了两个 `TTyEdit`、`TTySpinEdit`、`TTyTrackBar`、`TTyMemo`、`TTyCalcEdit`、`TTyGridMaskEdit`、
  `TTyComboBox` 等，一共 12 个子组件。Debug 构建里创建一个要 7.5 毫秒（50 个取平均，含窗口句柄），`TTyDrawGrid` 是 3.4 毫秒，
  `TTyValueListEditor` 是 2.2 毫秒。
- **影响**：放几个小表格的窗口打开就慢；数控件、遍历控件的代码（主题切换、测试、无障碍）会遇到用户看不见的控件。
- **建议**：和弹出列表一样，在 `BeginEdit` 按种类第一次需要时创建。
- **变通**：不用 `TTyStringGrid` 放可编辑的小表；调试视图的变量和监视用带列的 `TTyTreeView`。

### R57 `TTyTreeView` 的列不能按内容调宽

状态：`accepted`，[TyControls/TyControls#718](https://github.com/TyControls/TyControls/issues/718)

- **复现**：建一个带三列的 `TTyTreeView`（`hoColumnResize`），让某一列的文字比列宽长，双击这一列标题右边的分隔线。
- **期望**：列变成刚好放得下可见行的宽度，和 `TTyStringGrid.AutoFitColumn`、资源管理器、Visual Studio 的变量窗口一样；代码里也能调用。
- **实际**：什么也不发生。树没有与 `AutoFitColumn` 对应的方法，只能一点一点拖。
- **影响**：所有用树显示长内容的地方，尤其是窄的侧栏。
- **建议**：给 `TTyTreeView` 加 `AutoFitColumn(ACol)`，主列把缩进、展开钮、复选框和图标算进去，并加 `hoDblClickResize`。
- **变通**：`TTyValuesFrame.FitColumn` 和 `TTyRunDebugFrame.FitTree` 自己量可见行的文字，用 `GetHeaderHitAt` 判断双击是否落在分隔线上；
  缩进和内边距是照着外观估的常数，换主题可能差几个像素。

### R58 `TTyTreeView` 里被截断的文字没有办法看全

状态：`accepted`，[TyControls/TyControls#719](https://github.com/TyControls/TyControls/issues/719)

- **复现**：树的某一格文字比列宽长，画出来以省略号结尾，把鼠标停在上面。
- **期望**：提示里给出完整的文字；放得下的格子不弹提示。
- **实际**：没有提示。`OnGetHint` 能给每一格提示，但事件里不知道这一格是否被截断，也没有公开的方法能问。
- **影响**：每个用树显示数据的程序都要自己量文字，或者干脆给每一格都弹提示。
- **建议**：加选项 `toShowCutText`（截断时自动用完整文字作提示），或者公开 `IsTextCut(ANode, AColumn): Boolean`。
- **变通**：`TTyValuesFrame.HandleGetHint` 用同一字体再量一遍文字。

### R59 弹出面板总是拿走焦点

状态：`accepted`，[TyControls/TyControls#720](https://github.com/TyControls/TyControls/issues/720)

- **复现**：在编辑器里打字或停住鼠标时，用 `TTyPopover` 弹出一棵可以展开的树。
- **期望**：能选择弹出时不激活（焦点留在编辑器，键盘照常打字），点进面板里才拿焦点。编辑器里的悬停提示、参数提示、变量提示都是这种。
- **实际**：面板是一个窗体，弹出时总是被激活；失去焦点就自己关闭。编辑器的光标停止闪烁，按键进了面板。
- **影响**：`TTyPopover` 不能用在「鼠标一停就出现」的地方，而这正是弹出面板最常见的用途之一。
- **建议**：加 `ActivateOnPopup: Boolean`（默认 `True`）；为 `False` 时用不激活的方式显示，按鼠标离开目标和面板来关闭。
- **变通**：调试时的变量提示 `TTyValueTipFrame` 是编辑区上面的一个覆盖 frame，不是弹出窗口，所以不能伸出窗口边缘。

### R60 `TTyTreeView` 不能编辑时也吃掉 F2

状态：`requested`

- **复现**：带三列、可编辑（`toEditable`）的 `TTyTreeView`，`OnEditing` 只允许编辑第二列；树的 `PopupMenu` 里有一项快捷键是 F2。
  点一下某一行的第一列，再按 F2。
- **期望**：编辑没有开始，按键就继续往下走，菜单项的快捷键起作用。源码里 F2 那一段的注释也是这么写的
  （「the key is only consumed when an edit actually starts」）。
- **实际**：`KeyDown` 里不管 `EditNode` 返回什么都把 `Key` 设成 0（固定版本 `9556e311d` 的 `tyControls.TreeView.pas` 第 9461 行），
  什么也没有发生。用户点的是哪一列（`LastMouseColumn`）还决定了编辑哪一列，用键盘走到一行时编辑的是主列。
- **影响**：只有某一列能编辑的树，F2 看上去时灵时不灵：点过那一列才有用。0.9.432.0 的变量视图就是这样，点变量名再按 F2 没有反应。
- **建议**：只有 `EditNode` 返回 `True` 才把 `Key` 设成 0；再加一个属性（例如 `EditColumn: Integer`，默认 -1）说明 F2 编辑哪一列。
- **变通**：`TTyValuesFrame.HandleKeyDown` 自己处理 F2。
