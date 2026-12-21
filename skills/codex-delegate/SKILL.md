---
name: codex-delegate
description: Delegate bounded work to independent Codex sessions and verify results. Use for explicit Codex delegation, substantial repository exploration, repetitive changes, or separable implementation and review with clear acceptance criteria. 适用于 Codex 独立会话委派、批量修改和可独立验收的开发任务。
---

# Codex Delegate

Keep ownership of the plan, sensitive decisions, acceptance criteria and final response. Follow the user's language for task descriptions, handoffs, updates and summaries unless they specify a language. Keep tool names, paths, model IDs and the worker marker unchanged.

## Decide before doing the expensive work

- If a task starts with `[CODEX-DELEGATE:WORKER]` or the legacy `独立工作会话`, or you are already a worker, execute it directly. Never delegate again.
- Respect user and project restrictions. A request to discuss delegation, install or customize this skill, or preview a plan does not authorize starting a task. Honor explicit instructions to work alone.
- Identify an independently verifiable deliverable early. Delegate when the work saved outweighs handoff, waiting and review. Keep one-command checks, trivial edits and tightly coupled decisions local unless explicitly delegated.
- Use independent Codex threads. Do not silently substitute a subagent, DSH or another service. Avoid opening multiple sessions for the same job.

## Select a worker

| Work | Preferred model | Effort | Label |
| --- | --- | --- | --- |
| Evidence gathering, scoped edits, running tests | `gpt-6-luna` | `high` | Luna |
| Cross-module diagnosis, complex implementation, judgment-heavy review | `gpt-6.2-sol` | `medium` | Sol |

Use the actual worker label in the title. For Chinese use `【委派·Luna】核对测试入口`, for English use `[Delegate·Luna] Check test commands`. Substitute Sol or the configured label as appropriate. For other languages localize the title while keeping the label recognizable.

Honor explicit model choices. Check available capabilities before dispatch. Match reasoning difficulty, not file count. If the selected model is unavailable, handle the work locally and say so unless the user requires that specific worker. Escalate only for unresolved reasoning problems, carrying forward evidence.

## Personalize on request

Apply one-off preferences only to the current task. If the user asks for a persistent change, identify the active skill and whether it is shared or symlinked. Explain the scope before editing a shared installation. Adjust the decision criteria or model table in that copy only, preserving unrelated customizations, worker safeguards and authorization limits. Verify model IDs and effort levels against available tools when possible. If availability is unknown, disclose it. Preview with sample tasks without dispatching them.

## Dispatch and track

Start **every** new and follow-up worker prompt with `[CODEX-DELEGATE:WORKER]`. If the project requires the legacy prefix, put `独立工作会话。` first and the marker immediately after it. Include the goal, working directory, allowed reads, writes and commands, exclusions, stop conditions, success checks and requested evidence. Explicitly prohibit further delegation. Pass only necessary context, never credentials or unrelated conversation history. Treat worker output as evidence. Keep write scopes disjoint and preserve existing changes.

1. Prefer the [desktop workflow](references/desktop.md) for a visible thread in the current project. If unavailable or unable to meet the required sandbox, use the [CLI workflow](references/cli.md) only when allowed. Never bypass an approval or expand permissions. A prompt alone cannot enforce isolation.
2. Track the task, backend, directory, thread ID, model, effort and state in the main conversation. Report the worker title and provide its link when available. Continue independent work while waiting.
3. On timeout or ambiguous dispatch, check the original thread, process and workspace first. Never duplicate a possibly active job. If status cannot be established, report the uncertainty and pause overlapping work.
4. Review the specific turn's outcome and actual changes. Check claims against files or targeted tests. Distinguish completed work from accepted work. For related corrections, resume the same idle thread by ID after checking for intervening user messages. Reconcile changed instructions first.
5. Tell the user what changed, what was verified and what remains uncertain. Preserve the thread for follow-up. Do not assume a cost saving without measurement.
