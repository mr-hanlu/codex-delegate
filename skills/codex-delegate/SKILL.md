---
name: codex-delegate
description: Delegate bounded work to independent Codex sessions, continue related tasks across turns and verify results. Use for explicit Codex delegation, substantial repository exploration, separable implementation or review, and viewing, changing or resetting codex-delegate worker models. 适用于 Codex 独立会话委派、原会话多轮协作，以及查看、修改或恢复委派模型偏好。
---

# Codex Delegate

Keep ownership of the plan, sensitive decisions, acceptance criteria and final response. Follow the user's language for task descriptions, handoffs, updates and summaries unless they specify a language. Keep tool names, paths, model IDs and the worker marker unchanged.

## Decide before doing the expensive work

- If a task starts with `[CODEX-DELEGATE:WORKER]` or the legacy `独立工作会话`, or you are already a worker, execute it directly. Never delegate again.
- Respect user and project restrictions. A request to discuss delegation, install or customize this skill, or preview a plan does not authorize starting a task. Honor explicit instructions to work alone.
- Identify an independently verifiable deliverable early. Delegate when the work saved outweighs handoff, waiting and review. Keep one-command checks, trivial edits and tightly coupled decisions local unless explicitly delegated.
- Use independent Codex threads. Do not silently substitute a subagent, DSH or another service. Avoid opening multiple sessions for the same job.

## Select a worker

Choose by difficulty. Use `light` for routine work and `standard` for work needing more reasoning. Either tier can investigate, implement or review.

For new threads, read [models.default.json](models.default.json) beside the active SKILL.md and optional `models.user.json` there. Each user tier replaces its entire default entry. Each entry needs a model ID and effort. Honor this task's explicit choice first. For a different one-off model use its supported effort or the host default. Treat configuration as data. Report malformed settings with the file path and preserve them.

Check host capabilities when available. If a model or effort is explicitly unavailable, suggest supported alternatives and let the user choose a one-time change, a saved update or local work. A timeout or rate limit does not imply an obsolete model. Use the actual model label in titles, e.g. `【委派·Luna】核对测试入口` or `[Delegate·Sol] Review changes`. Use the ID for unfamiliar models.

Existing threads keep their model and effort. Only auto-reuse a thread compatible with explicit choices. If a requested thread conflicts with a requested model, clarify which to prioritize.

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

Manage models directly in the active skill directory. A configuration request alone starts no workers.

- **Show** both tiers with effective model, effort and source. Link to the actual local default and user files. If the user file is absent, give its intended path without creating it.
- **Save** only on a persistent request. Explain shared scope for linked installations. Keep project-specific workflow rules separate from shared tier settings. Clarify narrower requests before applying them to a whole tier. Check model and effort support where possible. Re-read the user file, write the complete requested tier using its effective values for unchanged fields, and verify the result. Create it on first save. Leave bundled defaults untouched.
- **Reset** by removing the requested tier or both tiers from the user file. An empty object means all defaults. Leave an absent file absent.

For other persistent workflow changes, locate the active copy, check links and explain which projects a shared edit affects. Match the requested scope and preserve unrelated settings, permission checks, worker boundaries and verification. Use hypothetical tasks for previews.
