# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R31。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 到 R24 是同一天接入这个版本时发现的，R25 和 R26 是 2026-12-14 用上图标条的键盘操作时发现的，
R27 和 R28 是同一天客户在窗口里用 Explorer 的节标题时发现的。

下面的分工是规格的规定，不是建议：通用的界面控件作为可复用的 UI 库放在 TyControls；IDE 架构（Layout Graph、View
Registry、Window Manager、Document Group Service、布局的持久化与迁移、模式叠加层、焦点历史）放在 TyFPCode，从不在这里请求。
依据：产品规格 24.6。

## R7：富文本编辑控件

- 规格：24.3（Document Views）。设计：Rich text 标签类型。
- 维护者说过 `RichMemo` 会加入 TyControls。记在这里，好让这个标签类型写得出交付后的类名。
- 状态：`accepted`。

## R21：在 `BeginUpdate` 和 `EndUpdate` 之间设的选中行，到 `EndUpdate` 时丢了

- 设计："Overlays"，Command Center 和补全列表随输入过滤，过滤后第一行选中，回车运行或插入选中的那一行。
- `57f78e35` 版的 `TTyCustomListView.EndUpdate` 调用 `ItemsChanged`，在 Items 模式下又调用 `RemapRowsToItems`
  （`source/tyControls.ListView.pas`）。它用批量更新**开始之前**的行表 `FRowItems`，把 `FItemIndex`、`FSelected`、
  `FAnchor` 和 `FHot` 换算成新的行号。批量里的 `Items.Clear` 把旧行表的每一项置成 nil；之后 `Items.Add`，再设
  `ItemIndex := 0`，这个 0 指的是新的第 0 行，却被当作旧的第 0 行去换算，于是成了 -1。这是 `6ea39e60`（选中跟着条目走）
  带来的，`34903c0b` 版没有。
  - 步骤：一个已有几行、`ItemIndex = 0` 的 `TTyListView`；执行
    `BeginUpdate; Items.Clear; Items.Add.Caption := 'a'; ItemIndex := 0; EndUpdate;`。
  - 期望：`ItemIndex = 0`。批量更新里设的选中，指的是设它那一刻的行。
  - 实际：`ItemIndex = -1`。在批量更新之外设的选中没有问题。
  - 在 TyFPCode 里：Command Center 里输入 `workbench.find`，列表只剩 Find 一行，但没有选中，回车什么也不做
    （`EnterRunsTheSelectedCommand`）；补全列表输入过滤后也没有选中行。
- 希望：批量更新里设的选中、焦点行和锚点，在设的那一刻就对应到条目（比如立即记下 `Items[AValue]`），或者 `EndUpdate`
  换算时不动批量期间新设的值。
- 在此之前：TyFPCode 的 `TTyListViewSurface` 在批量更新期间只记下要选的行，`EndUpdate` 之后再设。
- 状态：`requested`。

## R22：通知卡片显示时仍会激活自己的窗口，打开着的弹出框因此关闭

- 设计："Overlays"，通知是 toast，Command Center 是从标题栏落下的快速选择。两者会同时出现：后台构建结束时，用户可能正在
  Command Center 里输入。
- 原来的 R16 由 #178 关闭。`57f78e35` 版的 `TTyNotification` 显示卡片时调用 `TyShowPassive(FWin, True)`
  （`source/tyControls.Notification.pas` 第 1273 行）。`TyShowPassive`（`source/tyControls.PlatformWS.pas` 第 646 行）先给窗口
  设 `WS_EX_NOACTIVATE`，再 `AForm.Show`，最后把焦点还给原来的窗体和控件。但 LCL 在 Windows 上用 `ShowWindow(SW_SHOWNORMAL)`
  显示窗体，这会激活窗口；`WS_EX_NOACTIVATE` 只挡住鼠标点击带来的激活。所以焦点最后回来了（#178 的测试只查这一点），中途的
  失活却已经发生，`CloseOnClickOutside` 的弹出框在失活时就关了。
  - 步骤：一个 `CloseOnClickOutside = True` 的 `TTyPopover`，正在显示且处于激活；这时用 `TyNotify` 或 `TTyNotification.Show`
    显示一张卡片。
  - 期望：弹出框保持显示和激活；卡片出现，但不取得激活（比如用 `SW_SHOWNOACTIVATE` 显示，或 `SetWindowPos` 带
    `SWP_NOACTIVATE`）。
  - 实际：弹出框关闭，`HideReason = phrClickOutside`；卡片显示的那一刻，`Screen.ActiveCustomForm` 是 `TTyNotificationWindow`。
    TyFPCode 的测试 `AToastWhileTheQuickPickShowsLeavesItOpen` 在断开的远程会话里观察到；机制见上面两处源码，与会话无关。
- 在此之前：TyFPCode 在弹出框显示期间先把卡片攒着，弹出框关闭后再显示（`FHeldToasts`）。
- 状态：`requested`。

## R23：标签条每次重绘按标签数的平方重排布局，30 个标签时重绘一次约半秒

- 设计："Editor area"，一个 `TTyTabSet` 上开着所有 Document 的标签。本项目的目标之一是检验 TyControls 的性能。
- `57f78e35` 版的 `TTyCustomTabStrip.HeaderRectShifted`（`source/tyControls.TabStrip.pas` 第 1599 行，`34903c0b` 版相同）每次调用
  都先 `RebuildLayout`；绘制循环为每个标签调用它一次，`RebuildLayout` 又为每个标题新建 `TBitmap` 和字体去量宽度。于是一次重绘
  要重排 n 次布局、量 n² 次文字；4.0 的 `OnGetTabState` 也跟着被调用约 n² 次（30 个标签时 960 次）。4.0 的报告第 7 节提到过这一点。
  - 步骤：一个 967×35 的 `TTyTabSet`，30 个标签，标题是普通文件名；计时 100 次 `Repaint`（`Invalidate` 加同步绘制）。
  - 测量：Debug 构建（`-O1` 加运行时检查），96 PPI，本机，远程会话断开时。100 次 `Repaint` 用 60.4 秒，不挂 `OnGetTabState` 时
    64.3 秒；100 次 `RenderTo` 到位图用 64.5 秒和 59.1 秒。也就是每次重绘约半秒，`OnGetTabState` 的处理器本身不占可测的时间。
    Release 构建没有测。
  - 期望：标题、字体、宽度和 DPI 都没变时，一次重绘只排一次布局，复用上一次的结果；30 个标签的重绘在一帧（16 毫秒）以内。
  - 实际：如上。悬停会触发重绘，所以鼠标划过标签条时应当会卡；这一点留给窗口检查确认。
- 在此之前：没有变通办法，TyFPCode 没法替标签条缓存布局。
- 状态：`requested`。

## R24：`TTyAlert` 的操作没法单独设外观

- 设计："Overlays"，外部修改横条上 Merge 是首选的那个操作；改用 `Actions` 之前，它是 `StyleClass = 'primary'` 的 `TTyButton`。
- `57f78e35` 版的 `TTyAlertAction`（`source/tyControls.Alert.pas` 第 193–205 行）只有 `Caption`、`Visible`、`Enabled`、`Hint`
  和 `Tag`，所有操作画成同一种样子。
  - 步骤：一个 `TTyAlert`，`Actions` 里放 Merge、Reload 和 Keep Mine，想让 Merge 显示成首选操作。
  - 期望：每个操作可以有自己的 `StyleClass`（比如 `primary`），或者有一个 `Primary` 标志，由主题给首选操作强调的外观。
  - 实际：三个操作看起来一样。
- 在此之前：TyFPCode 接受三个操作外观相同，Merge 仍排在最前。
- 状态：`requested`。

## R25：焦点从图标条自己的内容回到图标条时，键盘焦点项停在旧的图标上

- 设计："Activity bar and side bars"，图标条能用键盘操作（原 R5，`TabStop = True`）。
- `57f78e35` 版的 `TTyCustomToolWindowBar.DoEnter`（`source/tyControls.ToolWindows.pas` 第 8470 行）在焦点进入时把键盘焦点项
  重置到当前窗口的图标，`docs/controls/toolwindows.md` 第 10 节也是这么说的。但工具窗口是栏的子控件：焦点从某个窗口的内容回到
  栏本身时，LCL 认为焦点一直在栏里面，不调用栏的 `DoEnter`，焦点项就还是上一次记下的那个。同样，焦点从栏进到它的内容时
  `DoExit` 也不运行。
  - 步骤：一个 `TabStop = True` 的 `TTyToolWindowBar`，里面有窗口 A 和 B，A 是当前窗口。让栏获得焦点（焦点项在 A 的图标上），
    或者点进 A 的内容；用代码把当前窗口换成 B；把焦点放进 B 的内容；按 Shift+Tab，或者调用栏的 `SetFocus`。
  - 期望：`FocusedStop.Window = B`，焦点环画在 B 的图标上。
  - 实际：`FocusedStop.Window` 仍是 A。在 TyFPCode 里观察到 `FocusedStop.Window = SourceControlWin`，而
    `ActiveWindow = FilesWin`。这时按 Enter 会切到 A，而不是用户以为的当前窗口。
- 希望：栏自己在获得焦点时重置焦点项（比如在 `WMSetFocus` 里，而不是只靠 `DoEnter`），或者在 `ActiveWindow` 变化时把焦点项
  跟过去。
- 在此之前：TyFPCode 的 Focus Activity Bar 命令在 `SetFocus` 之后自己调用 `FocusStop`，把焦点项挪到当前窗口的图标上；
  按 Shift+Tab 回到图标条的路径没有变通办法。从栏外面（标题栏）按 Tab 进入图标条时是对的。
- 状态：`requested`。

## R26：图标条打开 `TabStop` 之后，鼠标点图标会把焦点留在图标条上

- 设计："Activity bar and side bars"，图标条既能用键盘操作，也照 VS Code 的样子用鼠标点：点一个图标，焦点进到那个视图里。
- `57f78e35` 版里，栏的 `TabStop = True` 同时决定两件事：栏进入 Tab 顺序，以及鼠标按下时栏把焦点拿过来
  （`source/tyControls.Base.pas` 第 3444 行的 `if TabStop and CanFocus and not Focused then SetFocus`；
  `docs/controls/toolwindows.md` 第 10 节写明"开着时按下就把焦点拿过来"）。切换窗口时，`SwitchCore`
  （`source/tyControls.ToolWindows.pas` 第 7485 行）只在焦点原来就在旧窗口里时才把它带进新窗口；按下已经先把焦点挪到了栏上，
  所以焦点就留在图标条上。
  - 步骤：一个 `TabStop = True` 的 `TTyToolWindowBar`，旁边一个有焦点的编辑控件；用鼠标点栏上另一个窗口的图标，然后打字。
  - 期望：焦点进到刚显示的窗口里（或者留在原来的控件上，像 `TabStop = False` 时那样）；点图标把侧栏收起时，焦点回到原来的
    控件。键盘用 Enter 切换后焦点留在图标条上，这一点不变。
  - 实际：焦点停在图标条上。打的字哪儿也不去，空格和回车变成收起、展开侧栏。焦点原来在窗口 A 的内容里时，点窗口 B 的图标
    以前会把焦点带进 B，现在也停在图标条上。
- 希望：把"进入 Tab 顺序"和"鼠标按下取得焦点"分开（比如一个 `FocusOnClick` 选项），或者鼠标切换窗口之后把焦点送进新窗口。
- 在此之前：TyFPCode 在鼠标点过图标条之后的下一个轮询 tick 把焦点挪走：显示着窗口就进它的内容，侧栏收起了就回编辑器。
- 状态：`requested`。

## R27：鼠标进出 `TTyExPanel` 的标题带一次，整个节连同正文里的控件都重排、重画

- 设计："Activity bar and side bars"，Explorer 的 Folders 和 Outline 是 `TTyAccordion` 里的两个节，节标题上的操作按钮照 VS Code
  的样子在悬停或有焦点时才显示（`ActionsVisibility = eavHoverOrFocus`）。本项目的目标之一是检验 TyControls 的性能。
- `57f78e35` 版里，标题带的悬停状态一变，`TTyCustomExPanel.SetHeaderHover` 就调用 `HeaderActionsChanged`
  （`source/tyControls.ExPanel.pas` 第 1239 行）。它做两件事：
  - 给操作区 `SetBounds`，宽度在 0 和所需宽度之间切换。这是一次真正的窗口尺寸变化，LCL 随之走一遍布局。
  - 对整个面板 `Invalidate`。`TTyCustomPanel.Invalidate` 先丢掉面板的绘制缓存（`source/tyControls.Panel.pas` 第 358 行），
    所以整块面板（不只是标题带）要重新渲染；正文里的子窗口也一起失效（见下面的测量）。
  - 步骤：一个 `TTyAccordion`，里面一个 `StyleClass = 'embedded'`、`ActionsVisibility = eavHoverOrFocus` 的 `TTyExPanel`，
    240×415；标题的操作区里放一个 `TTySpeedButton`；正文里放一个 `TTyShellTreeView`（240×389），目录下有 400 个文件。把鼠标
    移到标题带上，再移开。
  - 测量：Debug 构建（`-O1` 加运行时检查），96 PPI，本机。给面板的窗口发一条 `WM_MOUSEMOVE`，分别计时这条消息的处理和随后
    一轮消息循环（绘制）。处理完 `WM_MOUSEMOVE` 时，`GetUpdateRect` 报告面板的失效区是整个 240×415，树的失效区是整个
    240×389。

    | | 处理 `WM_MOUSEMOVE` | 随后的绘制 |
    |---|---|---|
    | 移入，机器空闲 | 16–25 毫秒 | 29–41 毫秒 |
    | 移出，机器空闲 | 22–72 毫秒 | 44–111 毫秒 |
    | 移入，另有编译在跑 | 111–125 毫秒 | 185–261 毫秒 |
    | 移出，另有编译在跑 | 65–116 毫秒 | 165–210 毫秒 |
    | `eavAlways`，移入或移出，机器空闲 | 5–8 毫秒 | 26–55 毫秒 |

    单独计时：面板 `Invalidate` 加 `Update` 20–75 毫秒，树重画 9–37 毫秒，操作区 `SetBounds` 5–46 毫秒。只调用面板的
    `Invalidate`，树的失效区就成了整个 240×389。Release 构建没有测。
  - 期望：悬停只改变标题带的样子，所以只重画标题带那一条（240×26），一帧（16 毫秒）以内；正文和正文里的控件不失效，
    面板其余部分的缓存继续可用；操作区的显示和隐藏不引起整个窗体的布局。
  - 实际：如上。客户在窗口里看到的是：刷新按钮出来得很慢，标题变色也慢。
- 希望：标题带单独缓存、单独失效（比如 `InvalidateRect` 只给标题带的矩形）；隐藏的操作区保持原来的位置和尺寸，只切换可见，
  或者不经过会触发布局的 `SetBounds`。
- 在此之前：TyFPCode 把 Folders 节设成 `eavAlways`，按钮一直显示，悬停不再改变布局；并在自己的主题里去掉标题带悬停时的
  变色，这样悬停时那次多余的重画不改变任何看得见的东西。升级到修好的版本后恢复 `eavHoverOrFocus`。
- 状态：`requested`。

## R28：`TTyExPanelActions` 里背景透明的按钮，填的是面板正文的底色，不是标题带的颜色

- 设计：同 R27，节标题上的操作按钮用 `StyleClass = 'ghost'`，平时没有自己的底色，看起来应当直接坐在标题带上。
- `57f78e35` 版的主题说明里写着：`TyExPanelActions` 没有自己的背景时"接着画标题带"（`themes/light.tycss` 第 566–570 行），
  `TTyCustomExPanelActions.RenderTo` 也确实替面板画了这一段标题带（`source/tyControls.ExPanel.pas` 第 726 行）。但它里面的
  子控件取父背景时走的是 `TyResolveParentBgFill`（`source/tyControls.Base.pas` 第 1980 行）：操作区没有背景，于是继续往上找到
  面板，拿到的是 `TyExPanel` 的 `background`（`--surface`），不是 `TyExPanelHeader` 当前状态的背景。
  - 步骤：R27 的那个面板，操作区里的 `TTySpeedButton` 用 `StyleClass = 'ghost'`；主题是 TyFPCode 的深色主题
    （`--surface: #1F1F1F`，`--surface-chrome: #181818`，`--surface-hover` 算出来是 `#313131`）。把鼠标移到标题带上，
    用 `PaintTo` 把面板画到位图里取色。
  - 期望：按钮平时的底色和它所在的标题带一样（悬停时 `#313131`，不悬停时 `#181818`）。
  - 实际：标题带和操作区的空隙是 `#313131`，按钮的边角和内部是 `#1F1F1F`，标题带上多出一个深色方块；鼠标移到按钮上，
    按钮自己的 `:hover` 背景（`--surface-hover`）才盖住它。靠焦点显示、鼠标不在标题上时，标题带是 `#181818`，按钮仍是
    `#1F1F1F`，又成了浅色方块。
  - 另外：按钮按主题的内边距算出来高 29 像素，比 26 像素的标题带高，被裁掉上下两头，也盖住了标题带顶上的那条线。这是文档
    写明的行为（"按标题带的高度裁切"），记在这里只为说明取色点。
- 希望：操作区没有自己的背景时，对它的子控件报告标题带当前状态的填充（比如操作区实现 `ITyBackgroundHost`，或者
  `TyStyledBackdropFill` 认得它）。
- 在此之前：TyFPCode 的主题给这个按钮一个专用的样式类 `section`，底色明确写成标题带的颜色（`--surface-chrome`）、直角、
  内边距 2 像素；再加上 R27 那条变通里去掉的标题带悬停变色，按钮和标题带在任何状态下颜色一致。
- 状态：`requested`。

## R29：往 `TTyMemo` 末尾追加几行，花的时间跟已有的行数成正比，长日志越写越慢

- 场景：TyFPCode 的输出面板是一个只读的 `TTyMemo`（`WordWrap = False`），构建时每次轮询把子进程新吐出的几行用
  `Lines.Add` 追加到末尾（包在 `Lines.BeginUpdate` / `Lines.EndUpdate` 里），再 `SetTopLine(MaxTopLine)` 跟到底部。
  `57f78e35` 版里，任何经过 `Lines` 的修改都会进 `LinesChanged`（`source/tyControls.Memo.pas` 第 1808 行），
  它调 `InvalidateVisualRows`，接下来的 `MaxTopLine` 经 `EnsureVisualRows`（第 3701 行）对**全部**行重建可视行
  （`BuildVisualRows`，第 3573 行），最宽行的宽度也作废重量。
  - 步骤：窗体 1000×600，`TTyMemo` 1000×300、`ReadOnly`、`WordWrap = False`、已显示。每次 `Lines.BeginUpdate`，
    `Lines.Add` 5 行（lazbuild 的真实输出），`Lines.EndUpdate`，`SetTopLine(MaxTopLine)`，再 `Repaint`；追加到 2000 行。
    Debug 构建，`GetTickCount64` 计时，每 500 行取平均。
  - 期望：追加的代价只跟追加的行数有关，跟已有多少行无关；5 行在 1 毫秒量级。
  - 实际：每次追加 5 行，500 行时 13.3 毫秒，1000 行时 25.7 毫秒，1500 行时 35.3 毫秒，2000 行时 45.6 毫秒，基本是
    已有行数的线性函数；`Repaint` 一直在 19–22 毫秒，不随行数变化。构建 TyFPCode 自己时输出约 7200 行，面板保留最近
    2000 行，所以后半程每次轮询光追加就要 45 毫秒以上。
- 希望：在末尾追加（以及从开头删行）时增量更新可视行和最宽行宽度，而不是整体重建；或者提供一个专门的追加接口。
- 在此之前：TyFPCode 的输出面板改成攒一批再写：子进程的输出照常立刻进输出模型（诊断解析和 Problems 不等），但写进
  `TTyMemo` 的动作每 250 毫秒最多一次。
- 状态：`requested`。

## R30：`TTyTreeView` 的条目模式下清空再加 2000 个节点要 0.6 秒

- 场景：TyFPCode 的 Problems 视图用 `TTyTreeView` 的条目模式（`Items`），按文件分组：每个文件一个头节点，下面是它的
  诊断。内容变了就在 `Items.BeginUpdate` / `Items.EndUpdate` 里 `Items.Clear`，再逐个 `Items.AddChild`。构建 TyFPCode
  时诊断有两千多条，构建过程中每次有新诊断都要重来一遍。
  - 步骤：同 R29 的窗体，`TTyTreeView` 1000×300、已显示，不挂任何事件，不设图标。每轮
    `Items.BeginUpdate; Items.Clear;` 加 N 个根节点（`Items.AddChild(nil, 文本)`），`Items.EndUpdate`，三轮取平均。
    Debug 构建。
  - 期望：加一个节点在微秒量级；2000 个节点几十毫秒以内，和 VirtualTreeView 的虚拟模式同一个数量级。
  - 实际：250 个 145 毫秒，500 个 224 毫秒，1000 个 354 毫秒，2000 个 598 毫秒。按文件分组（每 20 个节点一个头节点，
    子节点挂在头节点下）时数字几乎相同：250 个 135 毫秒，2000 个 594 毫秒。之后 `Repaint` 一次 57–78 毫秒。
    250 个就要一百多毫秒，说明除了每个节点约 0.23 毫秒，还有一段固定开销。
- 根因（2026-12-20 查到）：虚拟模式也一样慢。`SetChildCount`（`AddChild` 和 `RootNodeCount` 都走它）和
  `DeleteNode` 每次都调 `InvalidateTreeLayout`（`source/tyControls.TreeView.pas` 第 4014 行），它每次都
  `UpdateScrollBars` 再 `Invalidate`；树没有给结构变更用的 `BeginUpdate`，条目模式的 `EndUpdate` 物化时也是一个节点
  一次。所以开销跟改动的节点数成正比，每个约 0.1 毫秒：
  - 步骤：同上的窗体，虚拟模式，`NodeDataSize = 4`，挂 `OnGetText`。逐个 `AddChild` 建 200 组、每组 11 个子节点
    （2400 个）并展开；再在同一棵树上 `Clear`。Debug 构建。
  - 实际：2400 个节点逐个 `AddChild` 390 毫秒，4800 个 578 毫秒，9600 个 1125 毫秒，和条目模式（266 / 578 /
    1157 毫秒）一样；4800 个节点 `Clear` 641 毫秒，`RootNodeCount := 0` 也是 641 毫秒。改成 `RootNodeCount := 400`
    加每组 `InitNode`、`Expanded := True`，由 `OnInitChildren` 给出 11 个子节点，4800 个节点 109–203 毫秒；
    400 组各加一个子节点（`SetChildCount`）47 毫秒，收起 400 组 47 毫秒。
  - 在窗口里：用 TyFPCode 自己构建时的真实输出（6928 行，5774 条提示）回放，Problems 树 2500 行时重画一次 1.5 秒、
    3100 行时 1.9 秒，构建期间窗口几乎一直在重画，拖动窗口也卡。
- 希望：条目模式批量重建的开销降到和虚拟模式相近；结构变更有 `BeginUpdate` / `EndUpdate`，期间的 `AddChild` /
  `SetChildCount` / `DeleteNode` 只记账，`EndUpdate` 时一次同步布局和滚动条。
- 在此之前：TyFPCode 的 Problems 树改用虚拟模式（`TTyVirtualTreeSurface`），按位置复用节点：每次重画只把各层的子节点数
  调到新值、同步展开状态，文本和图标由 `OnGetText` / `OnGetImageIndex` 现取。构建中多出的问题只新增节点，4800 行
  的树再画一次在 250 毫秒以内（`FourThousandProblemsRerenderInsideAPoll`）；构建进行中仍然每秒最多重画一次。
  筛选让行数大减时，删节点的开销仍按个数计。
- 状态：`requested`。

## 不请求的内容（留在 TyFPCode，列在这里以免重复提出）

- Logical Layout Graph、View Registry、Window Manager、模式叠加层、布局的导入导出与迁移、按显示器恢复。
- 终端会话模型、shell 配置、任务图、problem matcher。
- Command Center、状态栏的上下文项、Operation Center、通知路由。
- 把面板标签拖进侧栏。Workbench 让面板标签留在面板里。
