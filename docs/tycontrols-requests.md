# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R21。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-11 对照上游 `main`（`2ae25f4a`）核对过：下面各条都还没有实现。

下面的分工是规格的规定，不是建议：通用的界面控件作为可复用的 UI 库放在 TyControls；IDE 架构（Layout Graph、View
Registry、Window Manager、Document Group Service、布局的持久化与迁移、模式叠加层、焦点历史）放在 TyFPCode，从不在这里请求。
依据：产品规格 24.6。

## R3：`TTyExPanel` 的分节标题，以及把它们堆叠起来的容器

- 规格：24.8（Navigator）。设计：`docs/specs/2026-11-06-tyfpcode-workbench-shell-design.md` 的 "Activity bar and side
  bars"。
- 需要：一个侧栏以分节的形式容纳多个视图，就像 VS Code 的 Explorer 容纳 Folders 和 Outline。每一节有一个标题，带展开符、名称和
  这一节自己的操作；折叠的节缩成只剩标题；展开的节分享剩下的高度，用户可以拖动它们之间的边界。
- 对 `TTyExPanel` 的要求，与现有行为和 `.lfm` 文件兼容：
  - 标题末端有一个能放子控件的操作区，就像 `TTyToolWindowActions` 在工具窗口标题行上那样；可以选择只在鼠标悬停在标题上、或这一节
    有焦点时显示；
  - 点击操作区不切换展开状态，点击标题的其他地方仍然切换；
  - 标题能获得键盘焦点，空格或回车切换，左方向键折叠，右方向键展开；
  - 主题可以选择无边框的外观，让堆叠的各节看起来是一整块表面，只由标题分隔。
- 另需一个新容器（或现有容器的一种模式）：它把 `TTyExPanel` 子控件从上到下堆叠，折叠的只占标题高度，其余高度按权重分给展开的节，
  在相邻的展开节之间放一条可拖动的分隔条，遵守最小正文高度，并像 `TTyToolWindowManager` 保存布局那样，把权重和折叠状态存成字符串、
  再恢复。
- 解锁：Explorer 窗口以分节形式容纳 Folders 和 Outline；Run and Debug 的 Variables、Watch、Call Stack 和 Breakpoints。
  交付之前，Explorer 和 Outline 仍是两个工具窗口。
- 状态：`requested`。

## R4：标签条上每个标签自己的状态

- 规格：24.6（Document Workbench：预览标签、固定、明确的未保存、只读、外部修改和冲突状态）。设计："Editor area"。
- 需要，在 `TTyTabSet` 和 `TTyPageControl` 上，通过两者共用的 `TTyCustomTabStrip` 实现：
  - **未保存**：关闭符号的位置显示一个圆点，鼠标悬停时变回关闭符号，与 VS Code 相同；
  - **预览**：标题用斜体绘制；
  - **固定**：关闭符号的位置显示图钉，固定的标签排在最前面；
  - 每个标签自己的提示（完整路径），以及每个标签自己的强调色，用来标出只读或磁盘上已改变；
  - 中键点击关闭标签，同样经过 `OnTabClose` 的否决。
- 通过类似 `OnGetImageIndex` 的事件逐个标签提供，这样标签只是字符串的 `TTyTabSet` 也能带上这些状态。
- 解锁：编辑器标签条。交付之前，未保存标签的标题前面加一个圆点，预览标签与其他标签看起来一样。
- 状态：`requested`。

## R5：工具窗口图标条上的命令项和键盘操作

- 规格：24.8（Capability Rail），以及设计中的反目标：键盘用户不能因此失去任何功能。
- 在 `TTyToolWindowBar` 的图标条上需要：
  - 运行命令或打开菜单、而不是显示工具窗口的项，放在图标条的末端，就像 VS Code 的 Accounts 和 Manage 齿轮位于 Activity Bar
    底部；
  - 键盘导航：图标条能获得焦点，方向键在各项之间移动，回车或空格激活。
- 解锁：Settings 齿轮，以及通往每个工具窗口的键盘路径。交付之前，Settings 在 File 菜单和 Command Center 里，各工具窗口有自己的
  快捷键。
- 状态：`requested`。

## R6：由行而不是 RTTI 提供数据的 `TTyPropertyGrid`

- 规格：24.8（Object Inspector），以及 4.3 节的 Designer Host 边界：被设计的组件在另一个进程里，它们的类可能根本没有链接进 IDE。
- 需要：一种给表格提供数据的来源，它提供行（名称、类型、值文本、枚举值、子行、只读、类别），并通过回调接收编辑，不需要本地的
  `TPersistent`。现有的编辑器、类别、筛选和多选应当不加改动地在它上面工作。
- 上游 `main` 新增了 `OnGetPropertyRow`，可以改一行的编辑器种类和选项，但表格检查的仍然只能是 `TPersistent`（`SelectedObject`）。
- 解锁：Stage 3 的 Object Inspector。
- 状态：`requested`。

## R7：富文本编辑控件

- 规格：24.3（Document Views）。设计：Rich text 标签类型。
- 维护者说过 `RichMemo` 会加入 TyControls。记在这里，好让这个标签类型写得出交付后的类名。
- 状态：`accepted`。

## R8：放在窗口角落的通知

- 规格：24.9（通知）。设计："Notifications: `TTyNotification` toasts"。
- `TTyNotification` 把卡片堆叠在屏幕工作区的一个角上。IDE 没有最大化时，"Build succeeded" 就出现在离它自己窗口很远的地方；VS Code
  把通知放在窗口里。希望：一个可选的所属窗体，设置后用它的客户区代替工作区，不设置时保持现在的行为。`SlotRectIn` 已经把区域当参数
  接收，摆放规则本身已经就绪。
- 状态：`requested`。

## R10：`TTyStatusBar` 面板的点击、面板矩形，以及面板里的控件

- 规格：24.9（状态栏中的执行上下文）。设计："Status bar"，各项可以点击，操作项左边缘带一个旋转指示器。
- `TTyStatusBar` 不报告面板点击，不提供公开的面板矩形，面板里也放不了控件。宿主要让各项可点击、并在面板里放一个指示器，就得
  - 读 `OnMouseUp`，再用 `PanelAtPos(X, Y)` 问点的是哪个面板；
  - 用 `TyStatusPanelRects(widths, ClientWidth, padding)` 重新算面板矩形，padding 取 `MulDiv(6, PixelsPerInch, 96)`，也就是
    `CStatusBarPadX`。这个常量是单元私有的（`source/tyControls.StatusBar.pas` 的 `implementation` 部分），宿主只能抄这个数，
    状态栏的内距一改就对不上。
  - 步骤：在 `TTyStatusBar` 里放三个面板；尝试在点击第二个面板时运行代码，并在第二个面板的左边缘放一个
    `TTyActivityIndicator`。
  - 期望：一个 `OnPanelClick(Sender, AIndex)`（LCL 的 `TStatusBar` 也有 `OnPanelClick`），一个以客户区坐标表示的公开
    `PanelRect(AIndex)`，以及能在面板里放控件，或者能容纳子控件的 `psOwnerDraw` 面板。
  - 实际：三样都没有；宿主抄一份内距，自己映射点击。
- 在此之前：TyFPCode 读 `OnMouseUp` 和 `PanelAtPos`，自己记着每个面板背后是哪一项，并用 `TyStatusPanelRects` 加抄来的内距放置
  指示器。在 Windows 上，状态栏底部几个像素和尺寸手柄归操作系统处理，点在那里的点击永远收不到。
- 状态：`requested`。

## R11：点击切换它的那个控件时，弹出框不该先被关掉

- 规格：24.9（Command Center）。设计："Title bar"，Command Center 框是一个按钮，打开 Command Center 叠加层；"Overlays"，
  快速选择从它下面弹出。
- `CloseOnClickOutside` 在弹出框窗口的 `OnDeactivate` 里隐藏弹出框（`TTyPopoverWindow.DoDeactivate`，`34903c0b` 版
  `source/tyControls.Popover.pas` 第 1149–1154 行）。点击用来切换弹出框的按钮也算一次外部点击：按钮看到按下之前，弹出框的窗口
  已经失去焦点，所以按钮的 `OnClick` 运行时 `Showing` 已是 `False`，切换逻辑又把弹出框显示出来。
  - 步骤：一个 `CloseOnClickOutside = True` 的 `TTyPopover`，显示在一个按钮下方，按钮的 `OnClick` 是
    `if Popover.Showing then Popover.Hide else Popover.ShowAt(<按钮的屏幕矩形>)`；点击按钮，在弹出框显示时再点一次。
  - 期望：第二次点击关闭弹出框，并且保持关闭，就像 VS Code 标题栏的 Command Center 那样。
  - 实际：弹出框在失活时关闭，同一次点击又把它打开。在 TyFPCode 的测试运行器里按窗口实际经历的顺序复现：弹出框的窗口收到
    `CM_DEACTIVATE`（焦点移到另一个窗体时 LCL 发给窗体的消息），然后按钮收到 `WM_LBUTTONDOWN` 和 `WM_LBUTTONUP`。去掉 TyFPCode
    的变通办法后，这一套之后快速选择又是打开的（`AClickOnTheTitleBoxThatClosesItDoesNotReopenIt`）。用实体鼠标没有复现。
- 希望：能指定哪些控件上的点击不算外部点击（默认是 `Target`），或者把上一次隐藏的原因（外部点击、Escape、`Hide`）传给
  `OnHide`，让切换逻辑看得出弹出框正是在它处理的这次按下时关闭的。
- 在此之前：TyFPCode 的 `OnHide` 记下弹出框是自己关闭的；在下一个轮询 tick 之前开始的、对标题框的按下会取走这条记录，这次按下的
  点击什么也不做。
- 状态：`requested`。

## R13：`TTyAdvancedListBox` 没有单行的禁用外观

- 规格：16.7（通知）。设计："Overlays"，铃铛打开一个通知列表；已确认的通知仍然列出，但变暗。
- `TTyCustomAdvancedListBox` 用同一种方式绘制每一行（`34903c0b` 版的 `PaintItemContent`）。基础列表允许派生类通过受保护的虚方法
  `ItemStatesFor` 标记某一行，`TTyCheckListBox` 就用它给 `ItemEnabled[]` 关掉的行加上 `tysDisabled`；但富行列表框既没有
  `ItemEnabled`，也没有公开的钩子，而派生类不安装就不能在设计器编写的 `.lfm` 里使用。
  - 步骤：在 `TTyAdvancedListBox` 里调用两次 `AddItem('Build failed', 'errors: 1', 0)`；找办法把第二行显示为不可用。
  - 期望：一个 `ItemEnabled[AIndex]`（或 `AddItem` 的一个标志），用 `tysDisabled` 样式绘制该行，就像 `TTyCheckListBox` 对它的
    行那样。
  - 实际：每一行看起来都一样。
- 在此之前：`TTyAdvancedListBoxSurface` 把禁用行的图标换成 `check`，让已确认的通知看起来是已处理。
- 状态：`requested`。

## R14：状态栏的自绘处理器拿不到状态栏的墨色

- 规格：16.7（通知）。设计："Status bar"，铃铛画在它自己的面板里。
- `OnDrawPanel` 交出单元格矩形和一个 painter（`TTyDrawPanelEvent`），但不交出状态栏为自己的面板解析出的文字颜色、字体名和字号
  （`TTyCustomStatusBar.RenderTo` 里的 `S.TextColor`、`S.FontName`、`fs`）。`CurrentStyle` 是 protected 的。
  - 步骤：一个 `Style = psOwnerDraw` 的 `TTyStatusPanel`，它的处理器要用其他面板的颜色绘制文字和一个 Lucide 字形。
  - 期望：把解析好的样式传给处理器，或者提供公开的 `PanelStyle`/`CurrentStyle`。
  - 实际：处理器必须经由 `TTyStatusBar` 的一个本地子类取得 `CurrentStyle`，才能和其他面板一致，否则画出的颜色不理会主题。
- 在此之前：TyFPCode 在绘制铃铛的单元里声明一个本地子类，通过它读 `CurrentStyle`。
- 状态：`requested`。

## R15：`TTyAlert` 没有放操作的地方

- 设计："Overlays"，编辑器上方的一条横条，提供 Reload、Merge 和 Keep Mine。
- `TTyAlert` 是图形控件，不能做按钮的父控件，而且它在整个宽度上绘制消息。所以横条上的选项只能是放在它旁边的兄弟 `TTyButton`。
  - 步骤：在一个 frame 里放一个 `TTyAlert`，尝试给它一个 `Reload` 按钮和一个 `Keep Mine` 按钮。
  - 期望：横条上有一个可选的操作区（右边缘放按钮的槽，或者一个由标题组成的 `Actions` 集合加 `OnAction` 事件），让横条能围绕它们
    安排消息。
  - 实际：宿主把横条设为 `alClient`，每个按钮设为 `alRight`；隐藏的按钮会把宽度还给消息，但 `alClient` 下的长消息只会被按钮截断，
    从不换行，而且宿主必须知道每个按钮的宽度。
- 在此之前：`TTyChangeBarFrame` 让 `ChangeAlert` 保持 `alClient`，`MergeButton`、`ReloadButton` 和 `KeepButton` 设为
  `alRight`。
- 状态：`requested`。

## R18：放在普通 LCL 容器上的控件用 `clBtnFace` 填充圆角外侧

- 规格："Tool windows"，以及本项目的规定：每个窗口、对话框和工具视图都是设计器编写的 frame，放在 TyControls 宿主里。圆角控件
  外侧的四角在两种主题下都应取宿主的背景。
- `TyResolveParentBgFill`（`34903c0b` 版 `source/tyControls.Base.pas` 第 1559、1621 和 1639 行）只从 `TTyCustomControl`
  父控件或支持 `ITyThemedBackground` 的父控件取主题背景，对其他父控件取 `par.GetColorResolvingParent`。`TFrame` 的
  `ParentColor = True`、`Color = clDefault`，于是 LCL 继续向上找到 TyControls 宿主；宿主的 LCL `Color` 也是 `clDefault`（颜色由
  主题负责），这一路最后落在 `clBtnFace`。
  - 步骤：深色主题下的一个 `TTyForm`；上面一个 `TTyToolWindow`；工具窗口里一个 `alClient` 对齐的 `TFrame`；frame 上一个
    `TTyButton`、`TTyMemo` 或 `TTyTreeView`。
  - 期望：按钮的 `TyResolveParentBg` 返回工具窗口的背景，在 TyFPCode 的深色主题下是 `$1F1F1F`，按钮四角显示这个颜色。
  - 实际：两种主题下都是 `$F0F0F0`。TyFPCode 里 17 个 frame 上的 36 个控件，在深色主题下四角发白，在浅色主题下是白色或
    `$F5F5F5` 背景上的灰角。
- 在此之前：TyFPCode 的 frame 实现 `ITyThemedBackground`，回答自己的 `TyResolveParentBg`，从而取到宿主的主题样式。这个接口在
  文档里是给 `TTyForm` 用的；如果把设置了 `ParentColor` 的普通容器当作透明处理（TyControls 自己没有背景的容器已经是这样），就不需要
  这样做了。
- 状态：`requested`。

## R19：能在设计器里当祖类的 `TTyFrame`

- 依据：本项目的规定，新的窗口、对话框和工具视图都是设计器编写的 frame，带真实的 `.lfm`，放在 TyControls 宿主里；以及本项目的
  目标：界面尽量全部用 TyControls 控件。
- TyControls 给顶层窗口提供了 `TTyForm` 和 `TTyDialog`：设计期包用 `FormEditingHook.RegisterDesignerBaseClass` 把它们注册成
  设计器祖类（上游 `main` 的 `designtime/tyControls.Design.pas` 第 121、124 行），File > New 里也有对应的模板。可嵌入、可在设计器里
  画的复合视图却只有 LCL 的 `TFrame`，`docs/controls/` 里没有对应的类。
  - 步骤：装好 TyControls，在 Lazarus 里打开 File > New，找一个 TyControls 的 frame 模板；或者在 `docs/controls/` 里找一个能在
    设计器里画、能嵌进 `TTyToolWindow` 的容器。
  - 期望：一个 `TTyFrame`（`TFrame` 的后代），注册为设计器祖类，File > New 里有 "TyControls Frame" 模板。它实现
    `ITyThemedBackground`：主题给了它自己的键（比如 `TyFrame`）时画这个背景、回答这个背景，没给时回答宿主的主题背景。放在它上面的
    控件，圆角外侧就取到正确的颜色（见 R18）。
  - 实际：只能用 `TFrame`，每个 frame 都得自己实现 `ITyThemedBackground`。TyFPCode 的 18 个 frame 各抄了同样的三行。
- 为什么不在 TyFPCode 里做：只存在于代码里的祖类，设计器要靠设计期包注册才认得。TyFPCode 没有设计期包，而且必须做到装好依赖后
  直接用 Lazarus 打开、直接编译，不能要求用户再装一个包。
- 在此之前：TyFPCode 的 frame 都声明为 `class(TFrame, ITyThemedBackground)`，`ThemedBgColor` 返回
  `TyResolveParentBg(Self, AColor)`（见 R18）。
- 状态：`requested`。

## R20：树和列表不给本库图像列表的图标上墨色

- 依据：设计 `docs/specs/2026-11-06-tyfpcode-workbench-shell-design.md` 的目标 6（一套连贯的主题，浅色和深色）和 "Icons"
  （图标用 `TTyLucideImageList` 里的 Lucide）。
- `TTyLucideImageList`（`TTyCustomVirtualImageList`）用 `GlyphColor` 渲染字形，默认是不透明黑色 `$FF000000`（`34903c0b` 版
  `source/tyControls.ImageCollection.pas` 第 499、1231 行，上游 `main` 未变），不跟随主题；属性注释要求调用方在深色背景上自己按
  主题墨色设置。同一个库的其他控件对这种列表的处理却不一致：
  - `TTyToolWindowBar` 的图标条把本库列表（`TyImageIsBaked` 为 False）的图标染成这一格状态的墨色（`34903c0b` 版
    `source/tyControls.ToolWindows.pas` 第 4448–4456 行，`TyTintBitmapAlpha`），注释说列表出来的是列表自己的 `GlyphColor`，
    不是墨色；
  - 字形按钮和 Ribbon Backstage 也自己上墨色，`TTyCharImage` 的 `GlyphColor` 默认就是主题文字色；
  - `TTyTreeView`（第 6567 行的 `TyDrawImage`）、`TTyListView`（`DrawImage`）和 `TTyAdvancedListBox` 原样画出列表给的位图，
    不上墨色。
  - 步骤：深色主题下，一个 `TTyLucideImageList`（`Names` 里有 `file`）同时给 `TTyToolWindowBar.Images` 和
    `TTyTreeView.Images`；树里一个节点的 `ImageName = 'file'`。
  - 期望：树里的图标和图标条上的一样，用这一行的墨色画：普通行用树的文字色，选中行用选中行的文字色，禁用行用禁用的墨色。
  - 实际：图标条上的图标是浅色的；树里同一个图标是黑色，画在 `$1F1F1F` 的背景上几乎看不见。TyFPCode 的 Source Control、
    Explorer、Outline、Problems、Search、Tasks 等所有带图标的树和列表，在深色主题下都是这样。
- 希望：树、列表视图和富行列表框像图标条一样，给本库列表的图标染上这一行状态的墨色；或者让 `GlyphColor` 有一个"跟随主题文字色"
  的哨兵值，像 `TTyCharImage` 的 `TyGlyphColorDefault`。前者更好：一个列表只有一个颜色，分不出选中行和禁用行。
- 在此之前：TyFPCode 的树、列表和富行列表框 surface 改用 `TTyThemedLucideImageList`（`src/ui/tyfpcode.ui.theme.pas`）。
  它在创建时和每次主题变更时，把 `GlyphColor` 设成所属控件静止状态的文字色；选中行和禁用行的图标仍然是这个颜色。
- 状态：`requested`。

## TyControls 中遇到的编译器缺陷

`34903c0b` 版的 `source/tyControls.AdvanceChart.MarkerView.pas(3114,10)` 在 FPC 3.2.2 的 `-O2` 及以上引发
`Fatal: Internal error 2012081306`，`-O1` 能编译。单独关闭寄存器变量、栈帧、窥孔优化、不确定优化或尾递归都没有用。因此
TyFPCode 的 Release 模式让 `tycontrols` 保持包自己的 `-O1`，其余包都用 `-O2` 优化。状态：`requested`：用 `-O2` 构建的
TyControls 使用者编译不了这个单元。上游 `main` 此后改过这个单元，还没有在那里重新验证。

## 不请求的内容（留在 TyFPCode，列在这里以免重复提出）

- Logical Layout Graph、View Registry、Window Manager、模式叠加层、布局的导入导出与迁移、按显示器恢复。
- 终端会话模型、shell 配置、任务图、problem matcher。
- Command Center、状态栏的上下文项、Operation Center、通知路由。
- 把面板标签拖进侧栏。Workbench 让面板标签留在面板里。
