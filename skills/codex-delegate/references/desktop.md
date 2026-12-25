# Codex Desktop

Check the host's current tool schemas and permission requirements. When `create_thread` requires an explicit sidebar request, general permission to delegate is insufficient.

1. Apply the thread selection and permission rules in [SKILL.md](../SKILL.md). For an existing target skip creation and use the checks below. For a new worker choose the target from the main chat's actual scope.
   - **Local project:** Match the canonical workspace root against `path` or `rootPaths` in `list_projects`. Use `{"type":"project","projectId":"<resolved ID>","environment":{"type":"local"}}`. An unresolved project is not a projectless chat.
   - **No project:** If supported, use `{"type":"projectless"}` for self-contained work. Include the needed material in the handoff. Do not assume shared files, attachments or tools. Keep work local if required access is missing, or explain the limitation if a separate thread is required.
2. Call `create_thread` once. Pass the [selected model](../SKILL.md#select-a-worker) as `model`, its effort as `thinking` (omit for host default), a short `title` with its actual model prefix, and the scoped `prompt`. Do not change sidebar preferences or rename unrelated chats.
3. Capture `hostId` and `threadId`. Follow the tool's instructions for presenting the thread. Use the language of the current task. Example handoffs for the same read-only check:

   **【委派·Luna】核对测试入口**

   > [CODEX-DELEGATE:WORKER] 仅在当前项目根目录只读检查 package.json 和 README.md。只允许用 cat 和 rg 读取这两个文件。禁止写入、联网、运行测试或再次委派。返回测试命令、来源行号和未确认的前提。文件缺失或结论冲突时说明原因并停止。

   **[Delegate·Luna] Check test commands**

   > [CODEX-DELEGATE:WORKER] In the project root, use only cat and rg to read package.json and README.md. No edits, network, test runs or further delegation. Report the test commands with file and line references. Stop and report missing files or conflicting instructions.

4. Use `wait_threads` with the original IDs and the returned cursor when available. A timeout or idle thread alone does not prove success. Read the relevant turn via `read_thread` in two passes:
   - **Result first.** Read the latest turn with `includeOutputs` set to false. Check the turn status, user interventions and the final answer. Raise `maxOutputCharsPerItem` only when the final answer itself is truncated, or page with the cursors when the turn exceeds the item limit.
   - **Evidence on demand.** Only when a claim in the answer needs verification, re-read with `includeOutputs` set to true, page to the items backing that claim and raise `maxOutputCharsPerItem` only for that evidence. Accept a well-supported answer without a second read.

## Continue an existing thread

- For a user-designated thread, use its exact host and ID when supplied. If the user identifies it by description, narrow the lookup to the specified project and identifying details. Ask for a link if there are multiple matches. Inspect metadata first. Never scan conversation bodies to find a candidate.
- Use `read_thread` to verify the original project or projectless scope, latest turn and idle state. Inspect only relevant new messages, including user interventions. Wait on a busy worker rather than queueing a conflicting request. Do not send if the target or authority is uncertain.
- Only with explicit user permission covering the follow-up, use `send_message_to_thread` with the same IDs, model and thinking level. Keep the original title. Record the new turn ID or cursor, then repeat step 4 and the review loop. Never accept a previous answer as the new result. Do not archive threads automatically.

## Uncertain creation

If creation returned no ID, limit recovery to that specific attempt using scope, time, title and available dispatch evidence. A title or sidebar entry alone cannot establish ownership. If creation cannot be confirmed, report uncertainty and pause overlapping work.
