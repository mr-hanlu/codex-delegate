![Codex Delegate — Let Codex manage Codex. 由 Codex Astra 协调 Luna 和 Sol。](assets/banner.svg)

<p align="center"><strong>让最聪明的模型，做最值得的事。</strong></p>

<p align="center"><a href="README.md">English</a> · 简体中文</p>

**Codex Delegate** 是一个让不同模型分工协作的 [Codex Skill](skills/codex-delegate/SKILL.md)。让推理能力更强的主模型负责**规划、技术取舍和代码审查**，把查代码、跑测试、按方案修改等工作交给更轻量的模型。

## 为什么用 Codex Delegate？

- **合理使用额度**。让轻量模型分担重复工作，把高阶模型的额度留给方案设计和代码审查。
- **让主对话保持简洁**。详细的搜索记录和测试日志留在各自的会话里，主对话只需保留关键证据、结论和决策。
- **减少等待时间**。互不依赖的任务可以并行推进。一个会话跑测试的同时，另一个就能开始排查问题。

比如，你请 Astra 排查「应用切回前台时偶尔断线」。它可以让 Luna 盘点重连测试，同时让 Sol 排查并发问题。Astra 再对照代码判断哪种解释站得住脚，选定修复方案，审查改动和测试结果。

每个委派任务都是独立的 Codex 会话。你可以在主对话跟进整体进展，也可以随时进入某个会话补充线索。

## 安装

把这句话发给 Codex 即可。

```text
帮我安装这个项目里的 Skill https://github.com/mr-hanlu/codex-delegate
```

<details>
<summary>用 npx、ZIP 或本地源码安装</summary>

**npx** · 已安装 Node.js 时，可以运行 [Skills CLI](https://github.com/vercel-labs/skills)。

```bash
npx skills add mr-hanlu/codex-delegate --skill codex-delegate -a codex -g
```

**ZIP** · [下载源码](https://github.com/mr-hanlu/codex-delegate/archive/refs/heads/main.zip)，解压后把 `skills/codex-delegate` 文件夹复制到 `~/.agents/skills/`。

**本地源码** · 在 macOS 或 Linux 上，进入仓库根目录，按安装范围选择一条命令。

```bash
# 当前用户的所有项目
bash install.sh install

# 或者只为某个已有项目安装
bash install.sh install --project "/你的项目路径"
```

[安装脚本](install.sh) 创建指向源码的符号链接。保留仓库目录，更新源码就能同步更新 Skill。

</details>

## 试试看

安装好后，找一个有 README 的项目，新开对话试试。

> 用 codex-delegate 开个独立会话，帮我看看 README 里说怎么跑测试。你核对一下它引用的原文，有遗漏就让它接着查。先别跑测试。

想先看计划，也可以说「先告诉我你打算怎么分工，等我确认再开始」。

## 怎么接着聊？

拿前面的断线问题来说，Codex 桌面端的项目侧栏里会出现这样的对话。

```text
my-project
  排查切回前台后偶发断线
  【委派·Luna】检查重连测试覆盖范围
  【委派·Sol】追踪连接状态竞争
```

你可以留在主对话看结论，也可以随时点进任一会话，看看它查到了什么，或者补充一句「只在安卓上复现」。

假设 Luna 说「重连已有测试」。Astra 打开测试文件，发现用例只模拟了网络中断，于是回到原会话追问「有没有测试会把应用切到后台再恢复？」这两个场景的区别，可能正是定位问题的关键。

想继续查，也可以在主对话里这样说。

> 让刚才的 Luna 再看看安卓端的测试。

Codex 只会自动复用当前主对话创建的会话。你在委派会话里补充的要求，主对话会在下次跟进前查看。

想请另一个对话帮忙，直接贴链接，说明这次要它做什么。

> 帮我问问这个会话，上次是怎么复现断线的？（附会话链接）

这次问完，下次有新任务时仍由你指定是否找它。

## 工作原理

```mermaid
flowchart TD
    A{"主模型判断哪些工作适合委派"} -->|直接处理| B["主模型完成这部分工作"]
    A -->|适合委派| C["按任务选择模型，交给一个或多个会话"]
    B --> D["主模型核对结果"]
    C --> D
    D -->|需要补充| E["自行完善或在原会话里追问、返工"]
    E --> D
    D -->|完成或遇到阻碍| F["汇总结果和待解决的问题"]
```

## 选择委派模型

主对话可以使用 Astra 或其他支持会话工具的模型。Codex 按任务难度选择档位。比如，同样是代码审查，核对简单改动可以用轻量档，分析跨模块影响可以用标准档。

| 档位 | 默认模型 | 推理强度 |
| --- | --- | --- |
| 轻量 `light` | `gpt-6-luna` | high |
| 标准 `standard` | `gpt-6.2-sol` | medium |

直接告诉 Codex 就能查看或调整配置。

- 「查看 codex-delegate 的模型和推理强度，给我配置文件链接。」
- 「这次让 Sol 查测试，代码你来改。」
- 「以后轻量档用 Sol，推理强度设为 medium。」
- 「恢复轻量档的默认配置。」

新会话优先使用你本次指定的模型，其次是个人配置，最后是内置默认值。已有会话沿用原来的模型和推理强度。模型不可用时，Codex 会请你选择替代方案。

<details>
<summary>手动编辑模型配置</summary>

在已安装的 Skill 目录里，找到与 `SKILL.md` 同级的 [models.default.json](skills/codex-delegate/models.default.json)。在旁边新建 `models.user.json`，只写想改的档位，每档填完整的模型 ID 和推理强度。下面的例子只改轻量档，标准档继续使用默认值。

```json
{
  "light": {
    "model": "gpt-6.2-sol",
    "effort": "medium"
  }
}
```

删除对应档位即可恢复默认，`{}` 表示全部使用默认值。共用同一份 Skill 的项目也会共用这份配置，包括通过符号链接安装的项目。

</details>

## 常见问题

**在哪看进度？** 在[桌面端](skills/codex-delegate/references/desktop.md)的项目侧栏找带「委派」的对话。使用 [CLI](skills/codex-delegate/references/cli.md) 时，会话可能不会出现在侧栏。

**能省额度吗？** 轻量模型可以分担检索和测试，但开会话、追问和复核也会消耗额度。简单任务通常直接在主对话里做更划算。

**两个会话会改到同一个文件吗？** 有可能。多个会话可以共用一个工作目录，主对话会把修改范围分开。需要严格只读时，可以使用只读沙箱。

## 更新和卸载

可以直接让 Codex 更新或卸载 codex-delegate。如果要替换整个 Skill 目录，先备份 `models.user.json`，重装后再放回原处。

用本地脚本安装的，也可以在仓库根目录运行对应的卸载命令。

```bash
bash install.sh uninstall
# 如果是项目级安装，使用以下命令
bash install.sh uninstall --project "/你的项目路径"
```

卸载只移除指向当前源码的链接，保留历史对话。

## 验证

运行 `bash tests/check.sh`，可在临时目录验证安装、卸载、同名冲突保护、CLI 示例语法和默认配置文件的安装。检查过程不会调用模型。实际委派行为可按[验收场景](tests/scenarios.md)核对。
