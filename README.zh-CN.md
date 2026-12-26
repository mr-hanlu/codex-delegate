![Codex Delegate — Save your smartest model for the hardest decisions. 由 Codex Astra 协调 Luna、Sol 和自定义模型。](assets/banner.svg)

<p align="center"><strong>让最聪明的模型，做最值得的事。</strong></p>

<p align="center"><a href="README.md">English</a> · 简体中文</p>

**Codex Delegate** 是一个 [Codex Skill](skills/codex-delegate/SKILL.md)，让高阶模型负责**制定方案、权衡取舍、审查结果**，把目标明确、容易核对的工作交给更轻量的模型执行。

比如，应用切回前台时偶尔断线。Astra 可以让 Luna 找出重连相关的测试，自己判断这些用例能否复现故障、该怎么修，以及修完后还要验证什么。

## 哪些工作值得委派？

| 任务 | 轻量模型可以做什么 | 主模型要做哪些判断 |
| --- | --- | --- |
| 软件开发 | 追踪调用链、按方案补测试、运行回归测试 | 根因是什么？修复会影响哪些模块？ |
| 写作与调研 | 摘录原文、核对引文、整理相互矛盾的资料 | 证据支持哪种观点？结论该怎么写？ |
| 数据分析 | 复算指标、列出异常值 | 比较口径是否一致？数据能支持因果解释吗？ |

这样可以把更多**高阶模型额度**留给关键判断。详细日志和检索记录留在委派会话里，**主对话更聚焦**。互不依赖的工作还可以**并行推进**，减少等待。

> 想把任务交给本机的 [DSH Agent MCP](https://github.com/mr-hanlu/dsh-agent-mcp/blob/main/README.zh-CN.md)？它让 Codex、Claude Code、Cursor 等客户端调用 DSH 里的模型。想在 Codex 自己的会话中完成委派，选 Codex Delegate。**同一个 Agent 只启用其中一个**，避免重复派发。

## 安装

直接告诉 Codex：

```text
帮我按 README 的一键安装方式安装 https://github.com/mr-hanlu/codex-delegate，包含 AGENTS.md 引导。
```

或在 macOS / Linux 终端执行（需要 Bash、curl 和 Python 3.8+）：

```bash
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash
```

脚本下载 GitHub `main` 分支的压缩包，将独立副本安装到 `~/.agents/skills/codex-delegate/`，完成后清理临时文件。命令会执行远程代码，可先[查看脚本](install.sh)和[安装逻辑](scripts/distribution.py)。

默认在 `~/.codex/AGENTS.md`（或 `$CODEX_HOME/AGENTS.md`）添加一段引导，让 Codex 在复杂任务和从讨论转入执行时评估委派。委派时默认使用可见的桌面端会话，仍需遵守宿主权限。改用 CLI 前需征得你同意。不会修改 `config.toml`。

```bash
# 仅当前项目，Skill 和引导都写入项目范围
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash -s -- install --project "$PWD"

# 纯 Skill 安装，不改已有引导，也可搭配 --project
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash -s -- install --skill-only
```

新开对话验证效果。同目录的 [AGENTS.override.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) 可能覆盖引导。

<details>
<summary>仅安装 Skill 的其他方式与发现机制</summary>

从 0.176.0 起，Codex CLI 默认在初始列表中省略技能描述。纯 Skill 安装仍可显式调用 `$codex-delegate`。如希望恢复所有技能的描述，可在 `~/.codex/config.toml` 的 `[features]` 下设置 `omit_skill_descriptions = false` 后重启，详见[官方说明](https://learn.chatgpt.com/docs/build-skills)。

以下方式不会执行本项目的引导脚本。

**npx** · 已安装 Node.js 时，可以运行 [Skills CLI](https://github.com/vercel-labs/skills)。

```bash
npx skills add mr-hanlu/codex-delegate --skill codex-delegate -a codex -g
```

**ZIP** · [下载源码](https://github.com/mr-hanlu/codex-delegate/archive/refs/heads/main.zip)，解压后把 `skills/codex-delegate` 文件夹复制到 `~/.agents/skills/`。

</details>

## 什么时候委派？

默认使用**均衡模式**。改个错字、查一个定义、补一个行号，主模型直接做。需要通读几十个模块、核对多份资料或获得独立审查意见时，再考虑委派。

| 模式 | 如何分工 |
| --- | --- |
| 均衡 `balanced` | 比较节省的时间、上下文和高阶模型用量与沟通、等待和复核的成本 |
| 积极 `proactive` | 更愿意把成批的常规工作交出去，哪怕只是中等规模。小事仍然自己做 |
| 手动 `manual` | 只有你明确要求委派，才把任务交给其他会话 |

比如，整理十几份格式统一的记录时，均衡模式可能直接整理，积极模式更倾向于交给轻量模型。无论哪种模式，主模型都会尽量合并相关工作，保留关键决策和最终验收。

直接说「这次自己做」就能临时关闭委派。说「以后把 codex-delegate 改成手动模式」可以保存偏好。

## 试试看

**开发** · 在有未提交改动的项目里试试。

> 用 codex-delegate 在 Codex 桌面端侧栏新建一个轻量模型会话，让它找出这次改动涉及的测试，列出文件和用例。你对照代码改动，判断哪个边界情况最值得补测，告诉我原因。先别改文件。

**写作与调研** · 在支持无项目会话的桌面端，也可以直接提供资料。

> 我会贴三份活动报告。用 codex-delegate 让一个独立会话核对各期的报名人数、到场率和统计口径，标明出处。你判断哪些变化值得写进简报，哪些结论还缺证据。

想先看计划，可以说「先告诉我你打算怎么分工，等我确认再开始」。

## 主模型怎么把关？

回到断线问题。假设 Luna 说「重连已有测试」。Astra 查看用例后发现，测试只模拟了网络中断。它可以继续追问「有没有测试会把应用切到后台再恢复？」再根据证据决定是否需要补测。

如果还要排查并发问题，Astra 可以另外请 Sol 分析。如果两个会话都在桌面端创建，你就能在侧栏跟进两项工作。

```text
my-project
  排查切回前台后偶发断线
  【委派·Luna】检查重连测试覆盖范围
  【委派·Sol】追踪连接状态竞争
```

你可以留在主对话看结论，也可以随时点进任一会话，看看它查到了什么，或者补充一句「只在安卓上复现」。

想继续查，也可以在主对话里这样说。

> 让刚才的 Luna 再看看安卓端的测试。

Codex 只会自动复用当前主对话创建的会话。你在委派会话里补充的要求，主对话会在下次跟进前查看。

想请另一个对话帮忙，直接贴链接，说明这次要它做什么。

> 帮我问问这个会话，上次是怎么复现断线的？（附会话链接）

这次问完，下次有新任务时仍由你指定是否找它。

## 工作原理

![Codex Delegate 工作原理：主会话中的主模型负责规划与验收，侧边栏中可见的工作会话并行执行有边界的任务，并携证据返回结论。](assets/how-it-works.zh-CN.svg)

## 选择委派模型

建议用 Astra 等推理能力较强、支持会话工具的模型作为主模型。下表的两个档位只用于委派任务。比如，同样是代码审查，批量核对常规改动可以用轻量档，分析跨模块影响可以用标准档。

| 档位 | 默认模型 | 推理强度 |
| --- | --- | --- |
| 轻量 `light` | `gpt-6-luna` | high |
| 标准 `standard` | `gpt-6.2-sol` | medium |

直接告诉 Codex 就能查看或调整配置。

- 「查看 codex-delegate 的模式、模型和推理强度，给我配置文件链接。」
- 「这次让 Sol 查测试，代码你来改。」
- 「以后轻量档用 Sol，推理强度设为 medium。」
- 「恢复轻量档的默认配置。」

新会话优先使用你本次指定的模型，其次是个人配置，最后是内置默认值。已有会话沿用原来的模型和推理强度。模型不可用时，Codex 会请你选择替代方案。

<details>
<summary>手动编辑 YAML 配置</summary>

打开已安装的 Skill 目录，查看带双语注释的 [config.default.yaml](skills/codex-delegate/config.default.yaml)。在同目录新建 `config.user.yaml`，只写想改的设置。比如，只改模式写一行 `mode: manual` 就够了。下面的例子还改了轻量档。

```yaml
mode: manual
models:
  light:
    model: gpt-6.2-sol
    effort: medium
```

模式和两个档位可以分别恢复默认。自定义档位要同时填写 `model` 和 `effort`。共用同一份 Skill 的项目会共享配置。旧版用户可把 `models.user.json` 里的档位移到 YAML 的 `models` 下，也可以请 Codex 帮忙迁移。

</details>

## 自定义模型

档位可以填写 Codex 宿主能看到的任何模型。只要有工具或配置把自定义模型注入 Codex 的模型列表，就能把这些 ID 写进 `config.user.yaml` 用于委派。Skill 只读取宿主的模型列表，不绑定任何具体的注入工具。

一条已验证的路径是 [cc-switch](https://github.com/farion1231/cc-switch) 的聚合模式：它让 Codex 走本地代理并注入合并后的模型目录，官方模型保持原有路由，带供应商前缀的 ID 转发到第三方 API。其他能让 Codex 看到模型的方式同样适用，比如在 `config.toml` 里自定义 `model_providers`。

```yaml
# config.user.yaml —— ID 和推理强度以你宿主的模型列表为准
models:
  light:
    model: ccs-qianwenai/deepseek-v4.1-flash-1214
    effort: medium
  standard:
    model: ccs-qianwenai/qwen4-max
    effort: high
```

- `effort` 须取自该模型自身支持的档位，自定义模型的支持范围常与官方模型不同。
- 注入的模型消失时（例如本地代理未启动），Codex 会按既有的「模型不可用」规则报告并请你选择。Skill 不会自行修改 `config.toml` 或切换后端。
- API Key 留在注入工具里，Skill 配置只保存模型 ID 和推理强度。

## 常见问题

**什么时候会用 CLI？** 纯 CLI 环境可以在已授权的项目目录里直接委派。桌面端缺少创建侧栏会话的授权时，主模型会询问你，也可自行完成无需委派的工作。切换到 CLI 需要你明确同意。

**在哪看进度？** 打开主对话给出的会话链接，或在[桌面端](skills/codex-delegate/references/desktop.md)侧栏找带「委派」的对话。使用 [CLI](skills/codex-delegate/references/cli.md) 时，会话可能不会出现在侧栏。

**能省额度吗？** 轻量模型可以分担检索和测试，但开会话、追问和复核也会消耗额度。简单任务通常直接在主对话里做更划算。

**两个会话会改到同一个文件吗？** 有可能。多个会话可以共用一个工作目录，主对话会把修改范围分开。需要严格只读时，可以使用只读沙箱。

## 更新和卸载

重新运行相同的一键安装命令即可更新。更新和卸载都会保留 `config.user.yaml`。若发现其他安装方式留下的目录、符号链接、额外文件或修改过的内置文件，脚本会停止，避免覆盖。请用原安装方式卸载后再切换，并先备份个人设置。

```bash
# 卸载用户级副本。项目级安装请在末尾加 --project "$PWD"
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash -s -- uninstall
```

卸载只清理对应范围内的托管引导，保留区块外的文字和历史对话。请把自定义规则写在标记外。区块被改动、标记异常或引导文件是符号链接时会停止清理。要关闭引导，先卸载，再加 `--skill-only` 重装。

### 开发者本地链接

在源码根目录运行下列命令，保留源码目录以便链接持续生效。旧版链接可重跑安装补上引导。安装支持 `--skill-only`，安装和卸载都支持 `--project "/项目路径"`。

```bash
bash install.sh install
bash install.sh uninstall
```

## 验证

运行 `bash tests/check.sh`，可在临时目录模拟下载、更新和回滚，验证默认和纯 Skill 安装、引导去重、卸载还原、冲突保护、CLI 示例语法和默认配置文件的安装。检查过程不会调用模型。实际委派行为可按[验收场景](tests/scenarios.md)核对。
