# TyFPCode 向 TyControls 提出的实现请求

本文件归 TyFPCode 所有，按客户要求用中文书写。每一条是向 TyControls 维护者提出的一个请求，依据产品规格中的一节。
状态取值：`requested`（已在这里提出，维护者尚未回应）、`accepted`（维护者已同意，附上 TyControls 的改动链接）。

TyControls 实现了的请求从本文件删除，编号不再复用；下一个可用编号是 R22。
已在上游实现、但本项目固定的 TyControls 版本（`deps/tycontrols` 子模块）还不包含的请求，以及它们对应的变通办法，记在
[`docs/status/current.md`](status/current.md)。
2026-11-12 对照上游 `main`（`57f78e35`）核对过：R3 到 R20 都已实现或以别的方式解决（TyControls 的 issue
#208–#219），本项目固定的版本已挪到这个提交；R7 还没有实现。R21 是同一天接入这个版本时发现的。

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

## 不请求的内容（留在 TyFPCode，列在这里以免重复提出）

- Logical Layout Graph、View Registry、Window Manager、模式叠加层、布局的导入导出与迁移、按显示器恢复。
- 终端会话模型、shell 配置、任务图、problem matcher。
- Command Center、状态栏的上下文项、Operation Center、通知路由。
- 把面板标签拖进侧栏。Workbench 让面板标签留在面板里。
