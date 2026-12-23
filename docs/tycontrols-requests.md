# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R43。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 到 R24 是同一天接入这个版本时发现的，R25 和 R26 是 2026-12-14 用上图标条的键盘操作时发现的，
R27 和 R28 是同一天客户在窗口里用 Explorer 的节标题时发现的。
2026-12-20 TyControls 对照它的 `main`（`d8a3faf58`）审过 R21 到 R30：R7（类名 `TTyRichEdit`）、R21（`a608affbe`）和 R30（`0b3f18a99`）已在上游实现；R22 到 R29 作为 TyControls 的 issue #615–#622，2026-12-21 在上游 `main`（`7ab36cdab`）全部实现。这些都从本文件删除，变通办法记在 current.md，等固定版本挪过去；2026-12-22 本项目固定的版本挪到了 `f472b1080`，同一天又挪到 `0e2f47580`，这些变通办法都已去掉。
R31 到 R42 是 2026-12-22 逐页测量 Workbench 性能时发现的，都是性能问题；测量条件写在「性能请求」一节的开头。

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
测量条件：TyControls `0e2f47580`，Release，Windows 10，Xeon Silver 4216 2.1 GHz 虚拟机，远程桌面，96 DPI，没有显卡加速。
每个数字是同一操作连测 20 组的最小值，用来排除同时运行的其他程序的影响；平均值要高出 25% 到数倍。
R31～R42 的数字都是在这台虚拟机时钟异常时测的（F168），当时窗口系统调用慢 7 到 90 倍。2026-12-22 晚上修好后，各项操作的 CPU 耗时降到原来的大约五到八成，
问题仍然存在，但各条没有逐一重测。

### R31 圆角控件每次重画都为四个角建一张整个控件大小的位图

状态：`requested`

- **复现**：窗口上放一个 2240×890 的 `TTyPanel`，用默认的圆角样式，反复调用 `Repaint`。
- **期望**：补四个角的开销只跟圆角半径有关，跟控件面积无关。
- **实际**：`TTyPainter.FillCornerGapsAt`（`tyControls.Painter.pas`）按控件可见部分的大小建一张 `TBGRABitmap`，填满底色，
  擦掉圆角矩形的内部，再把整张图带透明合成回去。

| 2240×890 | 每次 |
| --- | --- |
| `BeginPaint` + `EndPaint`，什么都不画 | 9.7 ms |
| 同上，加一次 `FillCornerGaps` | 48.8 ms |
| 整个 `TTyPanel` 的一次 `Repaint` | 47.3 ms |

- **影响**：Workbench 有好几层铺满窗口的面板，拖动窗口大小、开关侧栏、切换标签都要把它们全部重画一遍。
- **建议**：只对每个圆角各建一张 `r × r` 的小图；`FillCornerGapsFrom` 同理。
- **变通**：主题里加了 `TyPanel.square, TyScrollBox.square { border-radius: 0; }`，铺满窗口的面板都用这个样式类（提交 `902220b`）。

### R32 图标列表每加一个名字就立刻烘焙四种尺寸

状态：`requested`

- **复现**：建一个 `TTyLucideImageList`，用默认的 `MultiResolution`，往 `Names` 里逐个加名字。
- **期望**：加名字很便宜，位图在真正要用的时候才生成。TyControls 自己的控件经 `TyDrawImage` 直接取矢量图，用不到烘焙好的位图。
- **实际**：`TTyCustomVirtualImageList.NamesChanged` 立刻调用 `BakeSlots`，把 1、1.5、2、3 倍四种尺寸都画出来。
  每加一个名字 2.9 ms；关掉 `MultiResolution` 之后 0.57 ms。
- **影响**：打开 Command Center 时要给结果行配上图标，将近一半时间花在这里；建主窗体时占 18%。
- **建议**：推迟到第一次有人经 `TCustomImageList` 的接口来取某个尺寸时再烘焙。
- **变通**：全部视图共用一个图标列表，关掉 `MultiResolution`，一次渲染里新加的名字合成一批（提交 `2369806`）。

### R33 画一个 16×16 的图标要 0.4 毫秒

状态：`requested`

- **复现**：对同一张画布反复调用 `TyDrawImage`，图标 16×16，不变色、不变灰。
- **期望**：同一个图标第二次画时接近一次 `AlphaBlend` 的开销，也就是几微秒到几十微秒。
- **实际**：每次 0.41 ms，其中 0.24 ms 在 `TyDrawBitmap`。它走 BGRABitmap 的透明 `Draw`，最后到 LCL 的 `StretchMaskBlt`，
  每次都重新取出像素、预乘透明度、新建一张位图。`TyWin32DrawOwnedLayer` 的注释已经讲清了这条路为什么慢，但图标没有走那条快路。
- **影响**：一棵 40 行、每行一个图标的树，光画图标就要 16 ms，正好用完一次输入的全部预算。
- **建议**：给缓存里的图标多留一份预乘好的 DIB，画的时候直接 `AlphaBlend`。
- **变通**：没有。

### R34 菜单栏每次 Resize 都重新测量全部标题

状态：`requested`

- **复现**：给一个有 10 个顶级菜单项的 `TTyMenuBar` 反复改高度，只加减 1 像素。
- **期望**：标题、字体、PPI 都没变时，直接用上次量好的宽度。
- **实际**：`Resize` 调用 `ApplyAutoSizeWidth`，后者对每一项调用 `TopCellWidth`，每一项都新建一张 1×1 的 `TBGRABitmap` 再测文字。
  每次 `Resize` 6.1 ms，还没算重画。
- **影响**：拖动窗口大小时每一步都要付一次，而每一步的预算是 33 ms。
- **建议**：按标题、字体和 PPI 缓存每一项的宽度。
- **变通**：没有。

### R35 状态栏改一个面板要重画整条

状态：`requested`

- **复现**：2300×24 的 `TTyStatusBar`，十个面板，反复改其中一个定宽面板的 `Text`。
- **期望**：只重画变了的那个面板。
- **实际**：`PanelsChanged` 总是对整个控件 `Invalidate`，每次重画 3.2 ms。
- **影响**：编辑器里光标每动一下都要更新行列号，状态栏就跟着整条重画一次，占掉 16 ms 预算的五分之一。
- **建议**：面板的位置和宽度没变时，只对那个面板的矩形 `InvalidateRect`。
- **变通**：没有。

### R36 小按钮也各占一个窗口句柄

状态：`requested`

- **复现**：统计 TyFPCode 主窗体建好后的控件：273 个控件里有 251 个带窗口句柄，其中 22 个是 `TTySpeedButton`，
  17 个是 `TTyButton`，41 个是 `TTyScrollBar`。
- **期望**：`TTySpeedButton` 像 LCL 的 `TSpeedButton` 和 TyControls 自己的 `TTyLabel` 一样，没有自己的窗口。
- **实际**：`TTySpeedButton` 从 `TTyGlyphButtonBase` 往上是 `TTyCustomControl`，每个都要建窗口、单独收 `WM_PAINT`，
  移动和显隐也各是一次系统调用。
- **影响**：建主窗体约 1 秒，采样里六成多花在建窗口句柄上。
- **建议**：`TTySpeedButton` 改成 `TTyGraphicControl` 的后代，或者另外提供一个不带窗口的版本；滚动条在需要滚动之前不建句柄。
- **变通**：没有。

### R37 被子控件完全盖住的容器还在整个重画

状态：`requested`

- **复现**：窗体里放一个 `alClient` 的 `TTyPanel`，里面再放一个 `alClient` 的 `TTyPanel`，改窗体宽度，数外层的 `OnPaint`。
- **期望**：外层一个像素都露不出来（`GetClipBox` 返回 `NULLREGION`），不画。
- **实际**：每改一次大小，外层画一次。`TyWin32PaintThroughSharedBuffer` 遇到 `NULLREGION` 返回 False，
  `PaintThroughOwnBuffer` 就改为直接画，按整个客户区完整渲染一遍，画完全部被裁掉。那里的注释说明这是有意的：
  让 `OnPaint` 的触发次数和从前一样。
- **测量**：收起 Workbench 侧栏一次，重绘共 199 ms，其中 `EditorHost` 36 ms、`CodeHost` 25 ms，两者露出的面积都是 0。
- **影响**：容器嵌套越深，每次布局变化白画得越多；缩放窗口、收放侧栏和面板都受影响。
- **建议**：剪裁区为空时直接返回；要保留触发次数的话，只在接了 `OnPaint` 时才走后备路径。
- **变通**：`tyfpcode.ui.coveredpaint` 接管主窗体里各个 `TTyPanel`、`TTyToolWindow`、`TTyToolWindowBar` 的 `WindowProc`，
  `LM_PAINT` 的剪裁区为空时不往下传。上游修好后删掉这个单元。

### R38 工具窗口栏只露出一条也按整个面积渲染

状态：`requested`

- **复现**：`TTyToolWindowBar` 展开着一个工具窗口，让栏的图标条重画。
- **期望**：只渲染露出来的那一条。左栏露出的是 48 像素宽的图标条，底栏露出的是标题行。
- **实际**：`TTyCustomToolWindowBar.Paint` 总是 `RenderTo(Canvas, ClientRect, ...)`，画布和渲染都是整个客户区，没有缓存。
  `TTyCustomToolWindow` 有缓存，但大小一变就整张重做。
- **测量**：同一次收起侧栏里，`BottomBar` 25 ms（露出 2%），`LeftBar` 15–22 ms，`OutputWin` 7 ms。
- **影响**：悬停图标、切换工具窗口、收放侧栏时每次都付，而面板切换的预算是 100 ms、悬停是 16 ms。
- **建议**：渲染前先取剪裁框，位图只建剪裁框那么大，框外的图标、标签和边线跳过。
- **变通**：没有。

### R39 没有统一关掉动画的开关，也不看系统设置

状态：`requested`

- **复现**：在远程桌面里、或者在 Windows 里关掉「在 Windows 中显示动画」之后，点 `TTyTabSet` 的另一个标签。
- **期望**：控件库遵守系统的动画设置，远程会话里默认不做动画；应用程序有一个地方可以整体关掉。
- **实际**：只能逐个控件设 `AnimationsEnabled := False`，漏一个就有一处动画。源码里没有读过
  `SPI_GETCLIENTAREAANIMATION` 或 `SM_REMOTESESSION`。
- **测量**：切一次文档标签，标签条在 120 ms 的淡入里重画 9 次，占 207 ms 里的约 120 ms。
- **影响**：软件渲染加远程桌面时，每一帧淡入都要整条重画再传一次，动画反而成了卡顿。
- **建议**：加一个全局开关，默认跟随系统设置和远程会话；单个控件的 `AnimationsEnabled` 仍可再关。
- **变通**：主窗体把文档标签条的 `AnimationsEnabled` 设为 False。

### R40 带边框的容器每改一次大小就为边框建一张整个容器大小的位图

状态：`requested`

- **复现**：窗体里放一个 `alClient`、边框 1 像素的 `TTyPanel`，里面再放一个 `alClient` 的 `TTyPanel`，改窗体大小。
- **期望**：只为边框那几像素宽的一圈付出代价。
- **实际**：里层压在外层的边框上，它重画时要取外层的边框；`TyChromeCacheFor`（`tyControls.Base.pas`）为此建一张外层整个客户区大小的
  `TBGRABitmap`，画一遍，再整张做一次预乘。外层大小一变缓存就作废，于是每一步缩放都重来。
- **测量**：编辑区容器 2492×982，收起一次侧栏，压在它边框上的 `ModuleBar`（2492×30）重画 18 ms；
  压在外面 2492×1186 那层边框上的 `BottomBar` 重画 27 ms。两层都去掉边框之后分别是 4 ms 和 8 ms。
- **影响**：缩放窗口、拖动分隔条、收放侧栏和面板的每一步都付，而缩放一步的预算是 33 ms。
- **建议**：缓存只存边框的四条带子，或者直边、无圆角的边框直接画四个矩形，不经过位图。
- **变通**：主窗体的 `EditorHost` 和 `CodeHost` 改用没有边框的 `plain` 样式。

### R41 `TTyPopover` 每次打开都重建内容里的全部窗口

状态：`requested`

- **复现**：`Content` 指向一个 frame，里面有一个 `TTyEdit` 和一个 `TTyListView`；打开、关闭、再打开，比较输入框前后两次的 `Handle`。
- **期望**：再次打开时窗口还在，只是重新显示。
- **实际**：`AdoptContent` 把内容的 `Parent` 换成弹出窗口，`ReleaseContent` 再换回来。LCL 换一次 `Parent` 就销毁内容里的所有窗口句柄，
  所以每次打开都从头建一遍。
- **测量**：再次打开命令中心，采样里 31% 花在重建窗口上；在这台虚拟机上建加销毁一个子窗口约 8 ms。
  用下面的变通把窗口留住之后，再次打开从 115 ms 降到 61 ms（CPU 从 96 ms 降到 45 ms）。
  时钟修好后，建加销毁一个子窗口约 1.1 ms，再次打开从 50 ms 降到 39 ms（CPU 从 52 ms 降到 40 ms）。
- **影响**：命令中心、改名框、通知列表是最常用的弹出层，每次打开都多等几十毫秒。
- **建议**：给一个选项，让内容在两次显示之间留在弹出窗口里；再给一个公开方法，在显示之前先把窗口建好。
- **变通**：`tyfpcode.ui.warmwindows` 里的 `TTyReadyPopover` 借受保护的 `BeginShowing` 先建好弹出窗口，再把内容的 `Parent` 直接设成它，
  之后的显示和隐藏就不再换 `Parent`。主窗体换到另一种缩放比例的显示器时，先把内容还回去，让它跟着主窗体一起缩放。

### R42 `TTyTreeView` 只露出一小块也渲染整棵可见的树

状态：`requested`

- **复现**：让一棵 240×1051 的 `TTyTreeView` 出现滚动条，看两条滚动条交角那 12×12 像素的重画。
- **期望**：只画剪裁框碰到的行。
- **实际**：`TTyCustomTreeView.Paint` 总是 `RenderTo(Canvas, ClientRect, ...)`，剪裁框再小也把所有可见行画一遍。
- **测量**：第一次打开 Source Control 视图，`ChangesTree` 先整个画一次，随后为右下角 144 个像素又画了 42.6 ms。
- **影响**：悬停换行、滚动条出现、被别的窗口遮挡后露出一角，付的都是整棵树的价钱；悬停的预算是 16 ms。
- **建议**：`RenderTo` 开始时取剪裁框，跳过剪裁框外的行、列和表头；`TTyListView` 同理。
- **变通**：没有。
