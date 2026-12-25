---
name: codex-delegate
description: Delegate bounded work to independent Codex sessions, continue related tasks across turns and verify results. Use for explicit Codex delegation, substantial repository exploration or implementation, independent code review, and complex research, writing or data analysis with independently checkable parts. Also use for codex-delegate mode and model settings. 适用于 Codex 独立会话委派、多轮协作、复杂开发与独立审查、可拆分的调研、写作和数据分析，以及委派模式与模型设置。
---

# Codex Delegate

Keep ownership of the plan, sensitive decisions, acceptance criteria and final response. Follow the user's language for task descriptions, handoffs, updates and summaries unless they specify a language. Keep tool names, paths, model IDs and the worker marker unchanged.

## Decide whether to delegate

- Workers execute directly and never delegate again. This includes prompts starting with `[CODEX-DELEGATE:WORKER]` or `独立工作会话`.
- Respect user instructions, project rules and host permissions. Honor explicit requests for delegation or local work. Loading this skill, asking for a plan or changing settings alone never starts a worker.
- By default, do quick checks, small edits, simple calculations and decisions that depend on the full conversation yourself. Decide whether to delegate **before** choosing a model or reusing a thread.

For a candidate task, read [config.default.yaml](config.default.yaml) and optional `config.user.yaml` beside the active SKILL.md. Resolve `mode`, `models.light` and `models.standard` independently: this request first, then user overrides, then defaults. Treat YAML as data. If a present file is unreadable, settings are malformed or the mode is unknown, preserve the file, report its path and pause automatic dispatch.

- **balanced** (default): Delegate only when substantial time, context or high-end model work saved, or the value of independent review, outweighs handoff, waiting and verification.
- **proactive**: Favor offloading clearly scoped batches, even moderately sized ones, to reduce lead-model workload. Handle trivial tasks locally and skip handoffs whose overhead clearly outweighs the benefit.
- **manual**: Only delegate when the user explicitly requests it. Follow-ups must stay within the requested task and authorized rounds. An existing worker is no reason to send new work.

In every mode, keep key decisions and final review local. Delegate independently checkable work, group related items and use the fewest independent Codex threads needed. Add workers only for meaningful parallelism or independent perspectives. Never silently substitute another service or a subagent.

## Select a worker

For new threads use `light` for routine work and `standard` for deeper reasoning. Each configured tier replaces its entire default entry and requires both `model` and `effort`. For a different one-off model use an explicitly requested supported effort or the host default.

Tiers accept any model ID the host exposes, including custom models injected into the host's model list by external tools, often as `provider/model` IDs. The injection method does not matter. Take `effort` from that model's own supported levels.

Check host capabilities when available. If a model or effort is explicitly unavailable, suggest supported alternatives and let the user choose a one-time change, a saved update or local work. A timeout or rate limit does not imply an obsolete model. Use the actual model label in titles, e.g. `【委派·Luna】核对测试入口` or `[Delegate·Sol] Review changes`. Use the ID for unfamiliar models.

Existing threads keep their model and effort. Only auto-reuse a thread compatible with explicit choices. If a requested thread conflicts with a requested model, clarify which to prioritize.

## Choose a thread

Respect the user's choice of a fresh or existing thread. Follow host permissions for creation and messaging. A user's explicit authorization in the main chat can cover multiple rounds within its scope. Ask only for missing permission.

- **Related work.** Prefer a suitable worker this main conversation created. Use its confirmed creation event, never a matching title, project or ID inherited from another chat. Without that evidence treat the thread as external.
- **Other conversations.** Contact one only when the user specifies it by link, ID or clear description for this task. Resolve ambiguity or a project mismatch with the user. A lookup or read request covers only that action. The thread stays external for future tasks.
- **New work.** Work locally or start a new worker when appropriate. Do not search history for collaborators.

## Hand off the task

For new workers, honor explicit backend choices and preserve host permissions and sandbox limits. Otherwise check the host tools first.

- **Desktop:** Default to a visible [desktop thread](references/desktop.md). If sidebar creation needs explicit permission, ask for it. If the project cannot be resolved or the required sandbox cannot be enforced, explain why and ask before switching to CLI.
- **CLI:** Use the [CLI](references/cli.md) only in an authorized checkout, either on explicit CLI approval or in a CLI-only environment. Missing permission or a failed desktop call never qualifies as CLI-only.

If delegation is optional and asking would outweigh the benefit, do the work yourself.

Start every handoff and follow-up with `[CODEX-DELEGATE:WORKER]`. If the project requires `独立工作会话。`, put it immediately before the marker. Tell workers to do the work themselves without further delegation.

Give the worker a goal, inputs, allowed actions, stop conditions and the evidence you need. For project work specify the directory, files and commands. Check access to required sources, attachments, tools and specialist skills. If unavailable, pass an authorized excerpt or keep that part local. Share only relevant context and exclude credentials. Split code along module boundaries, respect dependencies and assign disjoint edits. Preserve existing changes.

Keep the creation record in this conversation with the backend, host, project directory or projectless scope, thread ID, assignment, model, effort and latest turn status. Share the title and link when available. Continue independent work while waiting. On timeout, check the original dispatch before retrying. Pause overlapping work while its status is unknown.

## Review and continue

1. Verify the latest assigned turn against the deliverable. Read the result first and fetch process evidence only when a claim needs checking. Apply the relevant checks together for mixed tasks.
   - **Development:** Inspect actual diffs and cited lines, preserve user edits, check integration and run relevant tests or builds when permitted. Report untested paths.
   - **Research:** Check key claims against original sources, including dates and conflicting evidence.
   - **Writing:** Check facts, argument, audience and voice. The main chat owns the final edit.
   - **Data:** Check inputs, units and denominators. Recompute key figures and distinguish correlation from causation.
2. Fix small gaps locally when cheaper unless the user requested another round. For substantial gaps, reapply the mode and cost checks before following up in the same eligible thread. Check that it is idle, review new user messages and relevant changes, and honor corrections or stops. Pause on conflicting instructions or uncertain state.
3. Keep follow-ups short. Within the original scope and permissions, identify the gap and ask for the next check or correction and its evidence. Review the new turn the same way.
4. Finish when the criteria pass. Stop on a user request, a limit, a blocker or repeated failure without progress. Summarize verified findings, remaining gaps and decisions needed.

## Customize on request

Keep one-off choices local to the request. For persistent settings, explain the scope of shared or linked installs. Keep project-specific workflow rules separate from shared settings.

- **Show** the effective mode, models, efforts and sources. Link to the actual local files. Give the intended user path if absent, without creating it.
- **Save** only on a lasting request. Re-read and minimally edit `config.user.yaml`, creating it on first save. Preserve comments and unrelated settings. For a single-field change, fill the other tier field from saved settings or bundled defaults, excluding temporary choices. Check host support where possible and verify the saved result. Leave bundled defaults untouched.
- **Reset** by deleting the requested override keys. “Restore default mode” removes the top-level `mode` key, preserving inline comments on separate lines. “Set balanced” explicitly saves `mode: balanced`. Remove empty `models` mappings. An empty or comment-only file means all defaults. Leave an absent file absent.

Clarify before expanding a task-specific preference to an entire tier or a project preference to a shared installation. Preserve permission checks, worker boundaries and verification when customizing workflows. Use hypothetical tasks for previews.
