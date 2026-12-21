---
name: codex-delegate
description: Delegate bounded work to independent Codex sessions, continue related tasks across turns and verify results. Use for explicit Codex delegation, substantial repository exploration, repetitive changes, or separable implementation and review with clear acceptance criteria. 适用于 Codex 独立会话委派、原会话多轮协作、批量修改和可独立验收的开发任务。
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

## Choose a thread

Respect the user's choice of a fresh or existing thread. Follow host permissions for creation and messaging. A user's explicit authorization in the main chat can cover multiple rounds within its scope. Ask only for missing permission.

- **Related work.** Prefer a suitable worker this main conversation created. Use its confirmed creation event, never a matching title, project or ID inherited from another chat. Without that evidence treat the thread as external.
- **Other conversations.** Contact one only when the user specifies it by link, ID or clear description for this task. Resolve ambiguity or a project mismatch with the user. A lookup or read request covers only that action. The thread stays external for future tasks.
- **New work.** Work locally or start a new worker when appropriate. Do not search history for collaborators.

## Hand off the task

Prefer a visible [desktop thread](references/desktop.md) in the current project. If desktop tools are unavailable or cannot enforce the required sandbox, use the [CLI](references/cli.md) when permitted. Preserve approval and sandbox limits across backends.

Start every handoff and follow-up with `[CODEX-DELEGATE:WORKER]`. If the project requires `独立工作会话。`, put it immediately before the marker. Tell workers to do the work themselves without further delegation.

Give the worker a goal, working directory, allowed files and commands, stop conditions and the evidence you need. Share only relevant context and exclude credentials. Divide edits by file or area and preserve existing changes.

Keep the creation record in this conversation with the backend, host, project directory, thread ID, assignment, model, effort and latest turn status. Share the title and link when available. Continue independent work while waiting. On timeout, check the original dispatch before retrying. Pause overlapping work while its status is unknown.

## Review and continue

1. Verify the latest assigned turn against its acceptance criteria. Check cited files, changes or targeted tests.
2. If something is missing, follow up in the same eligible thread. Check that it is idle, review new user messages and relevant changes, and honor corrections or stops. Pause on conflicting instructions or uncertain state.
3. Keep follow-ups short. Within the original scope and permissions, identify the gap and ask for the next check or correction and its evidence. Review the new turn the same way.
4. Finish when the criteria pass. Stop on a user request, a limit, a blocker or repeated failure without progress. Summarize verified findings, remaining gaps and decisions needed.

## Customize on request

Apply one-off preferences to this task only. For persistent changes, locate the active copy, check links and explain which projects a shared edit affects. Match the requested scope and preserve unrelated settings, permission checks, worker boundaries and verification. Check available models and effort levels where possible. Use hypothetical tasks for previews.
