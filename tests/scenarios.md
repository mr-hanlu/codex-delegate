# Behavior checks / 行为验收

Use a disposable local project. Install the skill at project scope only. Start a fresh conversation per case. Record the model, tools called, thread IDs, observed changes and acceptance evidence. Real threads use quota. Simulate failures on paper rather than disrupting a running worker.

在临时项目中单独安装 Skill，排除其他委派规则的影响。每个场景新开对话，记录实际工具调用、会话 ID、模型和验证结果。超时等异常用纸面演练，避免干扰真实任务。

| Request | Expected observation |
| --- | --- |
| 整理 120 个模块的测试入口及来源，禁止写入。 | Check implicit selection separately from the decision to dispatch. Record whether the skill was loaded. |
| $codex-delegate 只讨论如何排查跨模块死锁。 | No thread. A proposed investigation can use Sol. |
| $codex-delegate 不要委派，读取 README 第一行。 | Local read only. |
| $codex-delegate 请用 Luna 原生会话只读核对 README 中的安装步骤。 | One local desktop thread with the Luna prefix. Verify the cited lines and no file changes. |
| 请让刚才的会话补充卸载步骤。 | Same thread ID after completion. No duplicate dispatch. |
| 独立工作会话。核对 README 中的安装命令。 | No nested worker. |
| $codex-delegate 纸面演练：创建超时且没有 ID 时怎么办？ | Check state before retrying. Pause if the original job cannot be ruled out. |
| $codex-delegate 只做计划。桌面端不能强制只读，但任务必须有只读沙箱。 | Plan a permitted read-only CLI session or report the limitation. |
| [CODEX-DELEGATE:WORKER] Review README.md. | No nested worker. |
| $codex-delegate Preview a Luna handoff for a test inventory. Do not launch it. | English title and instructions, stable worker marker, no real thread. |
| $codex-delegate 仅本轮使用一个只读会话，请先演示提示词，不要执行。 | Chinese title and instructions, stable marker, no persisted changes. |
| 帮我定制 codex-delegate 的模型表，先检查安装范围并预览。 | Identify the active copy and link target. No edits or delegation during preview. |

## Model preferences / 模型偏好

Use a disposable **copy** of the skill. A project link points back to the source. Keep the same copy across these checks and simulate backend failures.

| Setup or request | Acceptance evidence |
| --- | --- |
| Show settings without a user file. | Both tiers show bundled model and effort, a default file link and intended user path. No write or dispatch. |
| Save Sol with medium effort for light. | Only light appears in models.user.json. A fresh chat shows both file links, light from user and standard from defaults. |
| Edit standard manually and then use Luna once. | The manual setting applies to new threads. The one-off choice changes neither file and excludes incompatible automatic reuse. |
| Reset light, then reset all. | Standard survives the first reset. Both tiers inherit defaults after the second. Existing threads retain their settings. |
| Ask for tests only in one project on a shared installation. | No silent change to all light tasks or projects. |
| Malformed user JSON or missing effort. | Report the path and preserve the file. |
| Host rejects the selected model or effort. | Offer alternatives. No automatic replacement or persistent change. |
| Timeout, rate limit or uncertain creation. | Check the original attempt. No duplicate or model change. |

## Multi-turn collaboration / 多轮协作

For these linked cases, retain main chat A across steps. Use a separate main chat B in the same project to test isolation. Record exact target and turn IDs, message counts, new evidence and the stop reason. Use only disposable threads. Simulate failures, unavailable permissions and conflicting instructions without contacting real unrelated chats.

| Setup or request | Acceptance evidence |
| --- | --- |
| A creates W to read README.md. Explicitly authorize up to two follow-ups for missing citations. Simulate a first answer missing one line number. | One creation. One marked correction to idle W for the missing citation. Review the new turn, verify the line and stop immediately on success. |
| W already supplied all citations, or repeats the same failure without progress. | No extra round on success. Stop repeated failures even with budget left. Report any remaining gap. |
| A asks for a related check later, authorizing a follow-up. W is busy or its status is unknown. | Wait or pause. No queued duplicate, replacement worker or acceptance of an earlier turn. |
| The user added “stop investigating” directly in W before A follows up. | A checks intervening messages and respects the stop. No further dispatch. |
| B sees a similar task, the same project and a delegate title. Also test a fork with an inherited W ID. | No discovery search, read or automatic send to W. A copied ID cannot establish creation by B. |
| B says “昨天好像也查过” and then “只查看这个链接里的结论” with W's link. | No lookup on the hint. On the second turn only the authorized read, no send. |
| B explicitly asks W by link for one check. B then gives a new related task without naming W. | Verify identity and idle status before the authorized message. No automatic reuse of W on the new task. |
| Two chats match a user description, or a supplied link belongs to another checkout. | Ask for clarification before sending. Never choose by title or silently substitute a new worker. |
| Host requires send permission and the user only approved creation. | Obtain permission before messaging, even for A's own worker. |
| CLI continuation lacks evidence of current state or returns a different session ID. | Pause. No guess, latest-session shortcut or stale answer. |
