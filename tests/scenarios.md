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
