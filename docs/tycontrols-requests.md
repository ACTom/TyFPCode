# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R31。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 到 R24 是同一天接入这个版本时发现的，R25 和 R26 是 2026-12-14 用上图标条的键盘操作时发现的，
R27 和 R28 是同一天客户在窗口里用 Explorer 的节标题时发现的。
2026-12-20 TyControls 对照它的 `main`（`d8a3faf58`）审过 R21 到 R30：R7（类名 `TTyRichEdit`）、R21（`a608affbe`）和 R30（`0b3f18a99`）已在上游实现；R22 到 R29 作为 TyControls 的 issue #615–#622，2026-12-21 在上游 `main`（`7ab36cdab`）全部实现。这些都从本文件删除，变通办法记在 current.md，等固定版本挪过去；目前没有未实现的请求。2026-12-22 本项目固定的版本挪到了 `f472b1080`（上游 `main` 在 `7ab36cdab` 之后又多两处修复），这些变通办法都已去掉。回归时发现的问题，从 R31 起追加。

下面的分工是规格的规定，不是建议：通用的界面控件作为可复用的 UI 库放在 TyControls；IDE 架构（Layout Graph、View
Registry、Window Manager、Document Group Service、布局的持久化与迁移、模式叠加层、焦点历史）放在 TyFPCode，从不在这里请求。
依据：产品规格 24.6。

## 不请求的内容（留在 TyFPCode，列在这里以免重复提出）

- Logical Layout Graph、View Registry、Window Manager、模式叠加层、布局的导入导出与迁移、按显示器恢复。
- 终端会话模型、shell 配置、任务图、problem matcher。
- Command Center、状态栏的上下文项、Operation Center、通知路由。
- 把面板标签拖进侧栏。Workbench 让面板标签留在面板里。
