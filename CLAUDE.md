# TyFPCode

一个以 Pascal 为先的 Free Pascal 与 Lazarus IDE，用 Object Pascal 基于 LCL 编写。

先读 [`docs/status/current.md`](docs/status/current.md)：它说明当前的事实、仍未关闭的发现（finding）以及工作处于哪个阶段。
[`docs/README.md`](docs/README.md) 把问题映射到产品规格（spec）的章节。
历史记录在 `docs/archive/`，不要把它当作指令。

## 项目目标

本项目的主要目标是检验 TyControls 控件的易用性、稳定性和性能，找出 TyControls 在真实项目中可能存在的问题。
因此要尽可能多地使用 TyControls 中不同的控件。

- 新增或改动任何窗口、对话框、视图之前，先到 `deps/tycontrols/docs/controls/` 找合适的控件；有几个都合适时，优先选本项目还没用过的那个。
- 不要悄悄换成原生 LCL 控件来绕开 TyControls 的问题：先把问题记进 [`docs/tycontrols-requests.md`](docs/tycontrols-requests.md)，写清复现步骤、期望和实际表现（性能问题附测量数据），再决定变通办法。
  `deps/` 不在本仓库里修改，依赖如何变更见 CD-2。

## 上下文压缩之后

每次会话上下文被压缩之后，继续工作之前，先用 Read 完整重读本文件，再读取本项目的记忆：Claude Code 自动记忆目录中的 `MEMORY.md` 索引及其列出的每个文件。
压缩摘要不能代替这两者。
本机被忽略的 `.claude/settings.local.json` 里有一个匹配 `compact` 的 `SessionStart` hook，会在压缩后提示这一点并打印记忆内容；没有这个 hook 时，规则同样适用。

## 构建与测试

Lazarus 的工程文件就是构建本身，编译不需要 `tools/` 里的任何东西。

```text
lazbuild --bm=Debug ide/tyfpcode.lpi        或在 IDE 中打开 tyfpcode.lpg
```

Workbench 在它自己的可执行文件旁边寻找 worker，测试套件也会驱动它，所以运行测试之前先构建应用程序和 worker。

```powershell
tools\build.ps1 [-BuildMode Release]   # 全部九个程序，盖上修订号和指纹
tools\test.ps1                         # 编译并运行 FPCUnit 测试套件
tools\gate.ps1                         # 两种模式、测试套件、脚本套件、每一条边界
tests\scripts\test-build.ps1           # 另有 test-gate.ps1；gate 会运行这两个
```

脚本的调用方式是 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script>`。
shell 是 Windows PowerShell 5.1；没有安装 `pwsh`，也不能让它成为依赖。

输出位于 `build/<Debug|Release>/` 下的 `bin`、`lib/<cpu>-<os>/<project>` 和 `packages/<cpu>-<os>-<ws>/<package>`。
每种模式各有自己的目录，所以切换模式不会引起重新编译。
这由每个工程文件里的构建矩阵设定，它从不写入 Lazarus 安装目录或 `deps/`。

版本号位于每个 `.lpi` 的 `VersionInfo` 中，所有 `.lpi` 必须一致；`Build` 只在切出 Artifact 时改变（`VERSIONING.md`）。
`Patch` 只在产品代码变化时递增。

工程只写出外部包的名字（TyControls、ATSynEdit 及其依赖），从不写它们的位置：用户按自己的习惯安装，通常通过 Online Package Manager。
只有 TyFPCode 自己的三个包带 `DefaultFilename`。
`deps/` 下的子模块是给工具用的，工具把它们注册在自己的配置目录里，好让 gate 证明的是同一组修订版本；使用 `tools/` 之前运行 `git submodule update --init`，不要加 `--recursive`。
改动固定版本（pin）之后，运行 `tools\generate-license-manifest.ps1`：先提交新的 pin，再运行它，因为它读的是 `HEAD` 里的 pin，
不是子模块的工作副本；然后单独提交生成的清单。
不要原地修改 `deps/`；依赖如何变更见 `docs/status/customer-decisions.md` 的 CD-2。

## 目录结构

```text
ide/          GUI 程序和 TMainForm
src/core      文档、会话、日志（journal）、工作区、工具链、进程接缝、设置、版本
src/build     诊断解析器、构建规划器、输出模型
src/lazarus   .lpi/.lpk/.lpg 提供者（原始字节加 DOM，从不写回）；lpitext 按行改 .lpi 文本，只动需要的行
src/lang      语言协议与客户端
src/app       TAppController 和各模型：全部策略，无 LCL，不属于 GUI 程序
src/ui        LCL 视图和设计器 frame
src/...       term vcs create doc design debug test diag ext ops run multiview：各功能领域
worker/<name> 八个辅助程序，每个一个目录
packages/     tyfpcode_core（所有不依赖 LCL 的目录）、tyfpcode_app、tyfpcode_ui
tests/        unit、integration、support、fixtures、scripts
languages/    翻译目录（catalog）
deps/         固定版本的依赖，供工具和 gate 使用
```

工程文件和包文件归 IDE 所有，内容与 IDE 写出的一致；会话状态写进被忽略的 `.lps`。
`src/` 下的新单元要在 IDE 里加入它所属的包。
新的测试套件必须同时注册在 `tests/tyfpcode.tests.lpr` 和 `.lpi` 中，否则它永远不会运行，而套件依然是绿的：留意测试数量。

## 强制执行的边界

- **CodeTools 只出现在 `worker/` 下。** 它是纯 GPL，没有链接例外，所以这既是架构边界，也是许可证边界。
  应用程序工程从不看到 `worker/`。
- **`src/core` 只引用 `src/core`。** `tyfpcode_app` 不依赖 LCL，所以 `TAppController` 可以无界面测试。
  `Windows` 之类的操作系统单元放在 `implementation` 部分。
- **不等待任何 worker。** 请求带关联 id 和 Document 版本，在轮询 tick 上得到应答，被取代时丢弃。
  响应带有发出请求的那个类型（kind）。
- **三个 `TATSynEdit` 宿主、分屏的 Code View，不论打开多少个 Document。** 各 Document 共享它们，而不是各自拥有一个编辑器。
  改动这条测试属于 Gate 0 事件。

## 会搞坏东西的约定

- 测试方法必须是 `published`；FPCUnit 通过 RTTI 找到它们，`public` 的方法会悄无声息地不再运行。
- 枚举只能追加，不能插入：声明顺序是持久化数据的契约，而没有任何测试覆盖它。
- 异常和错误文本是契约，Pascal 中如此，PowerShell 的 `throw` 也如此：测试和脚本会匹配这些文本。
- 有状态的资源抛异常；查询和解析单元返回类型化的结果，从不抛异常。两者不要混用。
- 单元名等于文件名，`tyfpcode.<layer>.<thing>`，主窗体 `tyfpcode.mainform` 除外。
- 记录（record）字段不加前缀且公开；类字段以 `F` 为前缀且私有。
  `{$mode objfpc}{$H+}` 在第 3 行。interface 部分的 `uses` 保持最少。
- 新的窗口、对话框和工具视图都是用设计器创作的 frame，带真实的 `.lfm`。
- 新代码中用户可见的字符串是 `resourcestring`，设计器上的标题放在 `.lfm` 里；单元名加标识符就是稳定的资源 ID（spec 32.15）。
  翻译目录按单元放在 `languages/`，命名为 `<unit>.<locale>.po`。
  已有字符串在 Stage 5 迁移；迁移完成的单元加入 gate 中拒绝字面量的那份列表。
  `--lang=zh_CN` 应用一种语言区域；暂不跟随系统语言区域，因为翻译了一半的窗口比英文窗口更糟。

## 代码风格

Pascal 源码不含注释：把意图放进标识符、断言消息和异常字符串。
产品类型用 `Ty` 中缀，参数以 `A` 为前缀，局部变量用不带前缀的 PascalCase，两空格缩进，大约 80 列。
测试使用真实资源，测试替身手写且少；不用 mock 框架。

PowerShell：每个入口点都设 `$ErrorActionPreference = 'Stop'`，始终使用 `Join-Path` 和 `-LiteralPath`（含空格的路径有断言覆盖），cmdlet 写全名，局部变量用完整单词的 camelCase，共享函数命名为 `Verb-TyFPCodeNoun`，手写 `Assert-Equal`/`Assert-Throws`，从不用 Pester。

撰写的文本用英文，即使对话不是英文：代码、标识符、资源字符串的源文本、提交信息、`docs/` 下的文档都是如此。
例外：本文件、`AGENTS.md` 和 `docs/tycontrols-requests.md` 按客户要求用中文；`languages/` 中的译文按各自的语言区域书写。
`docs/tycontrols-requests.md` 只保留 TyControls 还没实现的请求：实现了的删掉，编号不复用；已在上游实现、等升级固定版本才能去掉的变通办法记在 `docs/status/current.md`。

## 陷阱

**在窗口中**

- 测试套件全绿并不证明产品可用：接受任何东西之前，先实际操作真实窗口。它一再发现套件发现不了的问题。
- 测试套件和 gate 需要一个可交互的桌面：几个弹出框测试移动真实光标，因为 TyControls 按指针位置判断按下是不是落在 `Target`
  上。远程会话断开时光标位置读成 0,0，这些测试会在 `the cursor is over ...` 上失败；LCL 的 Win32 部分也要读 `GetCursorPos`
  才能认出双击，所以双击测试同样会失败。跑之前先确认会话是连着的。
- 不要在控件自己的事件里释放它，或隐藏它的父控件；LCL 还会返回到这个控件里。推迟到轮询 tick 再做。
  测试里的 `Click` 不会走这条路径。
- 有名字但没有标题的控件会显示它自己的名字。
- `TMainForm.OpenDocument` 有一个测试驱动的带路径重载，和一个按钮驱动的无参数重载。两者都必须走到 `.lpi` 分支。
- `TMainForm.Destroy` 的顺序很重要：先停计时器，在释放控制器之前保存会话，最后释放 Workspace。
  弄错了就是退出时偶发的崩溃。
- 将被拒绝的 Build 仍然先保存 Document。Pascal 分析需要一个 Project。

**在测试中**

- 设置了 `TYFPCODE_FAKE_FPC_LOG` 时，`tests/tyfpcode.tests.lpr` 会扮演一个假的 FPC。
  `TYFPCODE_FPC` 和 `TYFPCODE_LAZBUILD` 先于 `PATH` 被读取；使用它们的套件会恢复它们。
- 通过本地子类访问 protected 成员（`TTyControlAccess = class(TControl)`）只在声明它的单元里有效。
  它看起来像重复代码，其实不是。
- 文本文件以 LF 存储，只有按字节固定的 fixture 带 CRLF。
  在从磁盘读入的文本里搜索 `LineEnding` 的代码，没有 `core.autocrlf=true` 时会失败：用 `AdjustLineBreaks` 规范化。
- Debug 模式开启了运行时检查：有意的溢出（例如哈希）需要 `{$PUSH}{$Q-}{$R-}`。

**在编译器中**

- `lazbuild -B` 不是干净重建：它会搜索单元输出目录，所以过期的 `.ppu` 仍会被链接。
  在断定某个变异（mutation）没能让测试变红之前，先删掉它。
- 只改 `.lfm` 不会重新编译它的单元，加载的仍是旧窗体：判断 `.lfm` 的改动之前，先 touch 对应的 `.pas`。
- 比 `.ppu` 更旧的恢复文件不会被重新编译，所以撤销变异要用 `git checkout`，不要用 `Copy-Item`。
  变异之前先提交，因为 `git checkout` 恢复的是最后一次提交。
- 一旦目录加单元名超过大约 240 个字符，FPC 3.2.2 的链接器就会只报一句 `Can't open object file` 而失败。检出路径要短。
- 这里的 `lazbuild` 输出是中文区域设置的；FPC 的诊断不是。不要解析 lazbuild 的说明文字。
- 判断一个二进制文件之前，先用 `--version` 检查它。
- 直接运行的 `lazbuild` 读本机 Lazarus 的默认配置，那里的 `tycontrols` 指向开发用的 TyControls 检出，不是 `deps/` 里的固定版本，
  而两者编译进同一个 `build/<模式>/packages` 目录。验证固定版本时用 `tools\test.ps1`，或者给 `lazbuild` 加
  `--pcp=build/lazarus-config`。
- FPCUnit 每个套件的 `Time:` 严重偏高；在下结论说什么慢之前，把各用例的时间加起来，或者测量实际耗时。

**在 shell 中**

- 在 `$ErrorActionPreference = 'Stop'` 下，原生命令经过 `2>&1 |` 时，PowerShell 5.1 会在 stderr 的第一行就中止。
  在它前后切到 `Continue`，并先捕获 `$LASTEXITCODE`。
- 不要把 `$PSScriptRoot` 放进 `param()` 的默认值。`Set-Content -Encoding utf8` 会写入 BOM，而这里没有任何文件带 BOM。
  `.NET` Core 独有的 API 在 5.1 上不存在。
- 在 Git Bash 里用 `tr -cd '\r' | wc -c` 统计行尾；`grep -c $'\r'` 会匹配每一行。

## 工作方式

- 工作按 takeover design 中发布阶梯的阶段来规划，每个阶段一份计划和一份验收记录，放在 `docs/plans` 和 `docs/acceptance` 下。
  把设计中的每一项承诺都追踪到一个任务。
- TDD 是字面意义上的：引用失败的断言，分清 fixture 错误和有效的 RED，并用变异证明回归测试有效。
- 没有任何窗口路径能到达的方法不算已交付：测试能调用它不等于用户能用到它。每个功能至少要有一条从窗口（菜单、命令中心、快捷键、按钮或视图）走到它的路径。
- 持久的状态写进 `docs/status/current.md`。
  偏离按 `Ruling: <decision> — <justification> — cost if wrong: <consequence>.` 的格式记录。
- spec 只能由客户决定修改，记录在 `docs/status/spec-change-requests.md`。
- 一个里程碑在 `feature/` 分支上进行，验收签字后以 `--no-ff` 合并到 `main`。
- 提交信息是单行的 Conventional Commits，小写祈使句，没有正文。**零 trailer：永远不要加 `Co-Authored-By`。**
  先运行 `git diff --check`；每条评审发现各自一个窄提交。
