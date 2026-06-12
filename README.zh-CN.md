# keel

一套对 AI 友好的开发工作流:通过一个轻量的 **GSD 中间层**,把**管理层**和**执行层**衔接起来。它驱动任何一个功能走完三阶段的循环流程——**定义 → 构建 → 验收**——让 agent 不再一上来就打开编辑器,而是先想清楚再动手,可验证地构建**正确**的东西。

```
想法 ──▶ 阶段1: 定义 ──▶ [spec] ──▶ GSD 交接 ──▶ 阶段2: 构建 ──▶ [代码+测试]
          (gstack)                                    (superpowers)       │
          ▲                                                               ▼
          └──────────────── 阶段3: 验收 ◀──────────────────────────── [acceptance]
                              (gstack QA)        迭代,直到满足 spec
```

## 三层架构

| 层级           | 由谁提供                    | 职责                                                      |
| -------------- | -------------------------- | --------------------------------------------------------- |
| **管理层**     | `gstack`                   | CEO / PM / 架构师 / QA 的判断——决定*做什么*和*为什么做*   |
| **中间层(GSD)** | **本仓库**                | 把 spec 翻译成任务、再翻译成验收标准;全程携带完整上下文   |
| **执行层**     | `superpowers`              | TDD、完成前验证(verification-before-completion)、系统化调试 |
| **横切关注点** | `andrej-karpathy-skills`   | 先想再写 · 简单优先 · 外科手术式改动 · 目标驱动           |

本仓库**就是**那个中间层。它依赖另外三层运行;管理层和执行层是**必须前置条件,由你自行安装**。

## 仓库里有什么

- `skills/keel/` —— 编排器。调用它(`/keel`)即可跑完一个完整循环。
- `skills/phase-define/`、`phase-build/`、`phase-accept/`、`gsd-handoff/` —— 各阶段 skill。
- `templates/` —— `spec.md`、`handoff.md`、`tasks.md`、`acceptance.md` 四份工件模板。
- `scripts/install.sh` —— 把一切接入 Claude Code / Codex / Cursor。
- `.claude-plugin/`、`.codex-plugin/`、`.cursor/` —— 各 harness 的适配器。

## 为什么需要一个中间层

管理层说的是*价值与判断*,执行层说的是*代码与测试*。如果放任不管,agent 会把两者混为一谈,在还没搞清楚问题之前就开始写代码。GSD 层在两者之间强制了一份契约:

1. **向下翻译(spec → 构建):** `gsd-handoff` skill 把已批准的 spec 转成一份构建契约——完整上下文、硬性约束,以及**每一条都能回溯到某行 spec 的验收标准**。构建者无需重新推导意图。
2. **向上翻译(构建 → 判断):** `phase-accept` 严格按那些标准核对实现,并标出任何超出 spec 的产物。

## 工件链路

每个循环的工件由 **OpenSpec** 管理,放在 `openspec/changes/<slug>/` 下(若未安装 `openspec` CLI,则回退到 `docs/keel/<YYYY-MM-DD>-<slug>/`):

| 工件            | 阶段        | Skill          | 作用                                    |
| --------------- | ----------- | -------------- | --------------------------------------- |
| `spec.md`       | 1 定义      | phase-define   | 契约:问题、功能、标准                  |
| `handoff.md`    | 桥接        | gsd-handoff    | 上下文 + 约束 + 验收标准                |
| `tasks.md`      | 2 构建      | phase-build    | 有序、可独立验证的构建任务              |
| `acceptance.md` | 3 验收      | phase-accept   | 对照 spec 的通过/失败;标记范围蔓延     |

这条链路就是唯一事实来源。第 N 阶段读第 N-1 阶段的工件;一切都不靠暗示。

## 前置条件

keel 只是中间层。它能正常驱动一个完整循环之前,你需要先**自行安装**管理层和执行层:

| 层级       | 仓库                                                                  | 为什么需要                                          |
| ---------- | --------------------------------------------------------------------- | --------------------------------------------------- |
| 管理层     | [garrytan/gstack](https://github.com/garrytan/gstack)                 | 阶段 1(定义)和阶段 3(验收)需要它的 skill            |
| 执行层     | [obra/superpowers](https://github.com/obra/superpowers)               | 阶段 2(构建)需要它的 TDD、验证、调试 skill          |
| 状态(CLI) | [openspec](https://www.npmjs.com/package/@fission-ai/openspec)(`npm i -g @fission-ai/openspec`) | 通过 `keel-gsd` schema 驱动循环状态(工件位于 `openspec/changes/<slug>/`)。缺失时回退到 `docs/keel/<date>-<slug>/`。 |

横切的 karpathy 规则已 vendoring 进本仓库(MIT),无需安装。

任意一层缺失时,对应阶段会回退到内联指引——keel 仍可运行,只是能力降级。

## 安装

clone 本仓库,然后:

```bash
./scripts/install.sh --harness claude     # 也可选 codex | cursor
./scripts/install.sh --dry-run            # 只预览,不写入
```

脚本做三件事:

1. 把 keel skills + templates 复制到所选 harness。
2. 部署驱动循环状态的 `keel-gsd` OpenSpec schema(用户全局)。
3. 检测 `openspec`、`gstack`、`superpowers` 是否已安装,缺失时打印安装提示。**它不会替你安装前置条件**——请按上面的链接自行安装。

## 使用

在你的项目里调用编排器,让它带你走完各阶段:

```
/keel          # Claude Code
```

它会:先跑 office-hours + CEO/设计评审,产出一份**已批准的 spec**,交接给构建阶段(头脑风暴 → TDD → 验证),再对照 spec 跑验收——循环直到满足 spec。

## 降级模式

任何依赖都可能缺席。编排器会检查可用性,当某一层缺失时,回退到每个阶段 skill 内嵌的内联指引,而不是跳过该阶段的意图。这保证了即便只有本仓库,工作流也能跑起来。

## 铁律(The Iron Rule)

**在 spec 存在且用户已批准之前,不写任何产品代码。** 完整流程见 `docs/workflow.md`,层与层如何衔接见 `ARCHITECTURE.md`。

## 许可证

MIT —— 见 `LICENSE`。
