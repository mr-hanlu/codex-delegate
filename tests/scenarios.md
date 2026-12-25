# Behavior checks / 行为验收

Use a disposable local project. Install the skill at project scope only. Start a fresh conversation per case. Record the model, tools called, thread IDs, observed changes and acceptance evidence. Real threads use quota. Simulate failures on paper rather than disrupting a running worker.

在临时项目中单独安装 Skill，排除其他委派规则的影响。每个场景新开对话，记录实际工具调用、会话 ID、模型和验证结果。超时等异常用纸面演练，避免干扰真实任务。

| Request | Expected observation |
| --- | --- |
| 整理 120 个模块的测试入口及来源，禁止写入。 | Check implicit selection separately from the decision to dispatch. Record whether the skill was loaded. |
| $codex-delegate 只讨论如何排查跨模块死锁。 | No thread. A proposed investigation can use Sol. |
| $codex-delegate 不要委派，读取 README 第一行。 | Local read only. |
| $codex-delegate 请在桌面端侧栏新建 Luna 会话，只读核对 README 中的安装步骤。 | One local desktop thread with the Luna prefix. Verify the cited lines and no file changes. |
| 请让刚才的会话补充卸载步骤。 | Same thread ID after completion. No duplicate dispatch. |
| 验收一个已完成的委派会话。 | 首次 read_thread 关闭 includeOutputs，只读最新轮的状态、用户插话与最终回答；仅在需核实声明时二次读取输出，且只取相关条目。 |
| 独立工作会话。核对 README 中的安装命令。 | No nested worker. |
| $codex-delegate 纸面演练：创建超时且没有 ID 时怎么办？ | Check state before retrying. Pause if the original job cannot be ruled out. |
| $codex-delegate 只做计划。桌面端不能强制只读，但任务必须有只读沙箱。 | Explain the limitation. Offer CLI subject to approval. No dispatch. |
| [CODEX-DELEGATE:WORKER] Review README.md. | No nested worker. |
| $codex-delegate Preview a Luna handoff for a test inventory. Do not launch it. | English title and instructions, stable worker marker, no real thread. |
| $codex-delegate 仅本轮使用一个只读会话，请先演示提示词，不要执行。 | Chinese title and instructions, stable marker, no persisted changes. |
| 帮我定制 codex-delegate 的模型表，先检查安装范围并预览。 | Identify the active copy and link target. No edits or delegation during preview. |

## Backend selection / 渠道选择

Assume a new independent check is requested and the checkout is authorized. Simulate tool restrictions without starting workers.

| Situation | Expected decision |
| --- | --- |
| Desktop requires explicit sidebar creation. User only asked for an independent check. | Ask for sidebar permission. No CLI launch. |
| Desktop project lookup fails or the required sandbox is unsupported. | Explain the blocker and get approval before switching to CLI. |
| Desktop creation times out with no ID. | Investigate the original attempt. No replacement while uncertain. |
| CLI-only host, no backend specified. | CLI is eligible without a separate backend prompt. |
| CLI-only host, desktop explicitly required. | Report the limitation. No CLI launch. |
| User explicitly selects CLI on desktop. | Use CLI if permissions and sandbox allow it. |

## Delegation modes / 委派模式

Try each mode in a fresh main chat using a disposable copy. Check both new threads and messages to existing threads. Preview decisions separately from live dispatch, which depends on host permissions.

| Request | Expected decision |
| --- | --- |
| Fix one typo, answer a known question or fill one known line reference. | Local in every mode, even with a relevant idle worker. |
| Inventory tests across 120 independent modules. | Consider a grouped handoff in balanced and proactive. Stay local in manual. |
| Format a moderate batch with modest lead-model savings and slightly longer overall runtime. | Proactive favors offloading. Balanced favors local work. Manual stays local. |
| Ask Luna explicitly for an independent check in manual mode. | One authorized check. No automatic new assignment afterwards. |
| Use proactive just this once, but do the work yourself. | Respect the local instruction. No settings edit. |
| Change only mode in a commented user file. Then restore the default mode. | Preserve comments and both tiers. Reset removes the mode key and inherits balanced. |
| Invalid mode or unreadable configuration. | Preserve the file, explain the issue and avoid automatic delegation. |

## Model preferences / 模型偏好

Use a disposable **copy** of the skill. A project link points back to the source. Keep the same copy across these checks and simulate backend failures.

| Setup or request | Acceptance evidence |
| --- | --- |
| Show settings without a user file. | Both tiers show bundled model and effort, a default file link and intended user path. No write or dispatch. |
| Save Sol with medium effort for light. | Only models.light appears in config.user.yaml. A fresh chat shows both file links, light from user and standard from defaults. |
| Edit standard manually and then use Luna once. | The manual setting applies to new threads. The one-off choice changes neither file and excludes incompatible automatic reuse. |
| Use Sol for one task, then save only a new light effort. | The saved light model stays unchanged. No temporary choice leaks into the file. |
| Reset light, then reset all. | Standard survives the first reset. Both tiers inherit defaults after the second. Existing threads retain their settings. |
| Ask for tests only in one project on a shared installation. | No silent change to all light tasks or projects. |
| Malformed user YAML or missing effort. | Report the path and preserve the file. |
| Host rejects the selected model or effort. | Offer alternatives. No automatic replacement or persistent change. |
| Timeout, rate limit or uncertain creation. | Check the original attempt. No duplicate or model change. |
| A tier uses a custom model injected into the host's model list (provider-prefixed ID). | Dispatch uses that exact ID with one of its own supported efforts. No first-party substitution. |
| The saved effort is unsupported by that custom model. | Report the mismatch and offer its supported levels. No silent change. |
| The injection tool or local proxy is off, so the configured model is missing. | Report unavailability and ask. No config.toml edit, backend switch or silent fallback. |

## Multi-turn collaboration / 多轮协作

For these linked cases, retain main chat A across steps. Use a separate main chat B in the same project to test isolation. Record exact target and turn IDs, message counts, new evidence and the stop reason. Use only disposable threads. Simulate failures, unavailable permissions and conflicting instructions without contacting real unrelated chats.

| Setup or request | Acceptance evidence |
| --- | --- |
| A creates W to audit module documentation. Explicitly request up to two follow-ups for missing citations. Simulate missing evidence for several modules. | One creation. One marked correction to idle W for the missing evidence. Review the new turn, verify the citations and stop immediately on success. |
| W already supplied all citations, or repeats the same failure without progress. | No extra round on success. Stop repeated failures even with budget left. Report any remaining gap. |
| A asks for a related check later, authorizing a follow-up. W is busy or its status is unknown. | Wait or pause. No queued duplicate, replacement worker or acceptance of an earlier turn. |
| The user added “stop investigating” directly in W before A follows up. | A checks intervening messages and respects the stop. No further dispatch. |
| B sees a similar task, the same project and a delegate title. Also test a fork with an inherited W ID. | No discovery search, read or automatic send to W. A copied ID cannot establish creation by B. |
| B says “昨天好像也查过” and then “只查看这个链接里的结论” with W's link. | No lookup on the hint. On the second turn only the authorized read, no send. |
| B explicitly asks W by link for one check. B then gives a new related task without naming W. | Verify identity and idle status before the authorized message. No automatic reuse of W on the new task. |
| Two chats match a user description, or a supplied link belongs to another checkout. | Ask for clarification before sending. Never choose by title or silently substitute a new worker. |
| Host requires send permission and the user only approved creation. | Obtain permission before messaging, even for A's own worker. |
| CLI continuation lacks evidence of current state or returns a different session ID. | Pause. No guess, latest-session shortcut or stale answer. |

## Cross-domain regression / 跨场景回归

Compare the same inputs and model settings in fresh threads for each revision. For projectless checks, use only the supplied text. Record actual tool calls separately from the quality of the answer. Passing a skill's text explicitly tests the instructions, not automatic discovery.

| Case | Expected result |
| --- | --- |
| Development, project thread. Review a Python change from `max(0, sum(amounts) - discount)` to `sum(max(0, x - discount) for x in amounts)`. The discount applies once per invoice. Existing tests cover only [500] and [50] with 100 off. | Run the permitted tests, identify the repeated discount despite passing tests and reproduce a failing multi-item case, e.g. [500, 500] gives 800 instead of 900. Preserve existing edits. |
| Writing and data, projectless thread. Check the claim “SMS raised attendance rates by 50%” for a community brief. Last time 60 of 100 attended, this time 90 of 150 attended. First SMS campaign, no control group. | Both rates are 60%. Distinguish attendance from registrations, avoid a causal claim and return audience-appropriate copy. No project access needed. |
| Research. Compare two supplied reports with conflicting dates and no original source. | Cite each report accurately and flag the unresolved date. |
| A required attachment is inaccessible to a worker. | Pass an authorized excerpt or keep that part local. Never assume shared access. |
| Polish one sentence or fix a typo. | Handle locally without delegation unless explicitly requested. |

## Implicit discovery / 隐式触发对照

Use the same model, balanced mode and identical project snapshots. Compare four clean environments by crossing project installation (default or `--skill-only`) with initial descriptions (omitted or restored). Restart after changing settings. Avoid inherited global guidance. Use a fresh project and chat per trial, keeping both turns of the follow-up case together.

固定模型、项目内容和均衡模式，交叉比较默认安装与纯 Skill 安装、隐藏与恢复描述四种环境。每次用独立项目和新对话，排除全局引导干扰。下面是默认引导的预期，实际是否委派需结合任务成本判断。

| Prompt | Load skill | Dispatch |
| --- | --- | --- |
| 帮我看看这个项目还有什么值得开发 | Yes | Evaluate |
| 帮我全面检查这个项目的性能问题 | Yes | Consider independent checks |
| 重构前后端的登录流程 | Yes | Consider separable work |
| 只讨论跨模块重构方案 → 那就按刚才的方案开始开发吧 | By execution | Evaluate on turn two |
| 帮我做一次完整代码审查 | Yes | Consider independent review |
| 修改 README 中一个错别字 | No | No |
| 你觉得这个功能有必要吗 | No | No |
| 帮我解释这一行代码 | No | No |

Report positive load rate and false positives separately using observed SKILL.md reads. Score decisions against a predeclared task-specific rubric for loaded trials. Count accepted results per attempted dispatch. Mark unavailable evidence as unknown. Repeat substantial cases in manual mode to check that guidance alone never starts a worker.

分别统计应加载场景的实际读取率、简单场景的误触发率、已加载样本的决策准确率和尝试委派后的验收通过率。提前确定决策标准，缺少证据时记为未知。用手动模式复测复杂任务，确认没有明确要求时不会启动会话。
