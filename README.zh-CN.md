![Codex Delegate — Let Codex manage Codex. 由 Codex Astra 协调 Luna 和 Sol。](assets/banner.svg)

<p align="center"><strong>让最聪明的模型，做最值得的事。</strong></p>

<p align="center"><a href="README.md">English</a> · 简体中文</p>

把可以独立验收的开发工作交给其他 Codex 会话。主对话负责拆分任务、核对结果和最终交付。桌面端会把委派会话放在当前项目下，标题显示执行模型。

```text
dsh-agent-mcp
  排查偶发的重连失败
  【委派·Luna】整理重试相关测试
  【委派·Sol】定位重连时的并发问题
```

这是一个独立的 [Codex Skill](skills/codex-delegate/SKILL.md)。无需修改全局 `AGENTS.md`，也无需安装 MCP 服务或启动后台进程。

## 快速安装

把下面这行直接发给 Codex。使用 [OpenAI 自带的安装工具](https://github.com/openai/skills) 即可，无需手动克隆仓库。

```text
$skill-installer install https://github.com/mr-hanlu/codex-delegate/tree/main/skills/codex-delegate
```

安装后新开对话，输入 `$codex-delegate` 检查技能是否可用。若未发现，重启 Codex。以下方式任选一种即可，避免同名 Skill 重复出现。

<details>
<summary>其他方式 · npx、ZIP 和本地开发</summary>

如果已有 Node.js，可以通过第三方 [Skills CLI](https://github.com/vercel-labs/skills) 为当前用户安装。

```bash
npx skills add mr-hanlu/codex-delegate --skill codex-delegate -a codex -g
```

也可以[下载源码 ZIP](https://github.com/mr-hanlu/codex-delegate/archive/refs/heads/main.zip)。解压后只复制其中的 `skills/codex-delegate` 文件夹到 `~/.agents/skills/`，确认最终路径为 `~/.agents/skills/codex-delegate/SKILL.md`。有同名目录时先检查内容，不要直接覆盖。

在可信的本地副本中打开终端，进入这份 README 所在目录。下列两种安装范围**选一种**即可。脚本适用于支持 Bash 和符号链接的 macOS 或 Linux 环境。

```bash
# 当前用户的所有项目
bash install.sh install

# 或者只为某个已有项目安装
bash install.sh install --project "/你的项目路径"
```

[安装脚本](install.sh) 将 `skills/codex-delegate` 链接到用户的 `~/.agents/skills/` 或目标项目的 `.agents/skills/`。遇到其他同名 Skill 时会停止并保留原内容。请保留源码目录，更新其中的文件也会影响已链接的安装。项目级链接使用本机绝对路径，请避免提交给其他人。

</details>

## 试用

先看看 Codex 会怎么拆分任务，不启动新会话。

> $codex-delegate 我想整理这个仓库所有模块的测试命令。先说明哪些工作值得委派、会选哪个模型。不要创建会话，不要修改文件。

在有 README 的项目中测试一次真实委派。

> $codex-delegate 请开一个独立会话，只读 README.md，找出测试命令。禁止运行测试或改动文件。请给我会话入口，并核对它引用的行号。

默认允许自动匹配，是否触发由 Codex 判断。想明确使用时可以直接点名 Skill。简单修改和依赖完整上下文的决策通常由主对话处理。

## 让 Agent 按你的习惯调整

直接告诉 Codex 你希望委派什么、使用哪些模型。它可以帮你改规则，无需手写配置。标题、任务描述和结果默认跟随你的对话语言。

**只调整本次任务**

> 这次只让 Luna 收集证据，最多开一个只读会话。代码审查和修改由主对话完成。不要改我的默认规则。

**保存为以后使用的策略**

> 帮我定制已安装的 codex-delegate。先确认正在使用的 SKILL.md 路径、是否是符号链接，以及改动会影响哪些项目。检查我的可用模型和推理强度，推荐两个档位。简单检索自己做，批量测试交给轻量模型，跨模块排障用推理能力更强的模型，写代码前先征求我的同意。先给我看方案和三个模拟例子，等我确认后再改，保留防递归、权限和验收规则。不要发起真实委派。

用户级修改影响使用该副本的项目。只想改变一个项目时，可让 Agent 在目标项目的 `.agents/skills/` 下创建独立副本并处理同名冲突。符号链接会改到源文件。升级前保留自己的改动，升级后可让 Agent 比较差异并合并偏好。

## 工作方式

| 执行者 | 首选模型 | 推理强度 | 适合的任务 |
| --- | --- | --- | --- |
| Luna | `gpt-6-luna` | high | 收集证据、按明确方案修改、运行测试 |
| Sol | `gpt-6.2-sol` | medium | 跨模块诊断、审查改动对行为的影响 |

- **优先使用桌面端。** 原生项目和会话接口可用时，在当前本地项目创建[独立会话](skills/codex-delegate/references/desktop.md)。可在侧栏打开带「委派」标识的对话查看进度。关联任务按原 ID 续聊。
- **需要时回退到 CLI。** 优先使用 [macOS 应用内置 CLI 或本机 Codex CLI](skills/codex-delegate/references/cli.md)。CLI 会话可能不会出现在侧栏。创建超时会先核实状态，避免重复派发。
- **权限和并行。** 多个会话可能共用同一工作目录，写入范围应互不重叠。需要强制只读时应使用相应沙箱，文字约定不能限制实际权限。委派使用 `[CODEX-DELEGATE:WORKER]` 标识，兼容旧的「独立工作会话」前缀，提醒执行者禁止再次委派。
- **模型和额度。** 可用模型和接口取决于账号与环境。可按需修改 Skill 中的模型表。指定模型不可用时，主对话会说明情况。独立会话也会消耗额度，实际收益取决于任务规模和复核成本。

## 更新和卸载

通过安装工具或 ZIP 安装时，可让 Codex 先定位现有副本、备份自定义内容，再用原安装方式更新或移除。以下命令仅适用于本地链接安装。

更新前先检查源码变化，更新后新开对话即可。需要移动源码目录时，请先卸载，再从新位置安装。

```bash
bash install.sh uninstall
# 如果是项目级安装，使用以下命令
bash install.sh uninstall --project "/你的项目路径"
```

卸载只移除指向当前源码的链接，保留历史对话。

## 验证

运行 `bash tests/check.sh`，可在临时目录验证安装、卸载、同名冲突保护和 CLI 示例语法。检查过程不会调用模型。实际委派行为可按[验收场景](tests/scenarios.md)核对。
