# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R27。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 到 R24 是同一天接入这个版本时发现的，R25 和 R26 是 2026-12-14 用上图标条的键盘操作时发现的。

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

## 不请求的内容（留在 TyFPCode，列在这里以免重复提出）

- Logical Layout Graph、View Registry、Window Manager、模式叠加层、布局的导入导出与迁移、按显示器恢复。
- 终端会话模型、shell 配置、任务图、problem matcher。
- Command Center、状态栏的上下文项、Operation Center、通知路由。
- 把面板标签拖进侧栏。Workbench 让面板标签留在面板里。
