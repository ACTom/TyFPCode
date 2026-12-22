# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R37。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 到 R24 是同一天接入这个版本时发现的，R25 和 R26 是 2026-12-14 用上图标条的键盘操作时发现的，
R27 和 R28 是同一天客户在窗口里用 Explorer 的节标题时发现的。
2026-12-20 TyControls 对照它的 `main`（`d8a3faf58`）审过 R21 到 R30：R7（类名 `TTyRichEdit`）、R21（`a608affbe`）和 R30（`0b3f18a99`）已在上游实现；R22 到 R29 作为 TyControls 的 issue #615–#622，2026-12-21 在上游 `main`（`7ab36cdab`）全部实现。这些都从本文件删除，变通办法记在 current.md，等固定版本挪过去；2026-12-22 本项目固定的版本挪到了 `f472b1080`，同一天又挪到 `0e2f47580`，这些变通办法都已去掉。
R31 到 R36 是 2026-12-22 逐页测量 Workbench 性能时发现的，都是性能问题；测量条件写在「性能请求」一节的开头。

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
- **影响**：建主窗体约 1 秒，采样里六成多花在建窗口句柄上；切换侧栏视图时，显示、隐藏和移动这些窗口也是主要开销之一。
- **建议**：`TTySpeedButton` 改成 `TTyGraphicControl` 的后代，或者另外提供一个不带窗口的版本；滚动条在需要滚动之前不建句柄。
- **变通**：没有。
