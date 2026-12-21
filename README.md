![Codex Delegate — Let Codex manage Codex. Codex Astra coordinates Luna and Sol.](assets/banner.svg)

<p align="center">English · <a href="README.zh-CN.md">简体中文</a></p>

Give independent parts of a coding task to separate Codex sessions. The main conversation chooses the scope, checks the work and delivers the result. Each desktop worker gets a recognizable title in your current project.

```text
dsh-agent-mcp
  Fix intermittent reconnect failures
  [Delegate·Luna] Inventory retry tests
  [Delegate·Sol] Trace the reconnect race
```

This is a standalone [Codex skill](skills/codex-delegate/SKILL.md). It requires no global `AGENTS.md`, MCP service or background process.

## Quick install

Paste this line into Codex. The [built-in OpenAI installer](https://github.com/openai/skills) handles the download without a manual clone.

```text
$skill-installer install https://github.com/mr-hanlu/codex-delegate/tree/main/skills/codex-delegate
```

Open a new chat and type `$codex-delegate` to check discovery. Restart Codex if needed. Choose one installation method to avoid duplicate skills.

<details>
<summary>Alternatives · npx, ZIP and local development</summary>

With Node.js you can use the third-party [Skills CLI](https://github.com/vercel-labs/skills) to install for the current user.

```bash
npx skills add mr-hanlu/codex-delegate --skill codex-delegate -a codex -g
```

Or [download the source ZIP](https://github.com/mr-hanlu/codex-delegate/archive/refs/heads/main.zip). Extract it and copy just the `skills/codex-delegate` folder into `~/.agents/skills/`. Check for `~/.agents/skills/codex-delegate/SKILL.md`. Inspect any existing installation before replacing it.

Use a trusted local checkout. From the directory containing this README, choose **one** scope. The installer uses Bash and symbolic links on macOS or Linux.

```bash
# All projects for the current user
bash install.sh install

# Alternatively, one existing project
bash install.sh install --project "/path/to/project"
```

The [installer](install.sh) links `skills/codex-delegate` into `~/.agents/skills/` or the project's `.agents/skills/`. It refuses to replace a different skill. Keep this checkout in place. Updates here affect linked installations. A project link uses an absolute local path, so keep it out of shared commits.

</details>

## Try it

Preview a decision without starting another session.

> $codex-delegate Plan how to inventory test commands across this monorepo. Show which work you would delegate and why. Do not create sessions or change files.

Test a real, bounded handoff in a project that has a README.

> $codex-delegate Start one independent read-only session to find the test commands in README.md. Only read that file. Do not run tests or edit anything. Return the thread link and verify the cited lines.

Automatic selection is enabled. Codex decides when a request matches. Mention the skill explicitly for predictable selection. Simple edits and decisions that require the full conversation normally stay local.

## Ask your agent to customize the skill

Describe your preferences in plain language. Codex can adapt the delegation rules, model choices and reasoning effort for you. Titles, prompts and summaries follow the conversation language by default.

**For this task only**

> Use at most one read-only Luna session for evidence gathering. Keep code review and edits in the main chat. Leave my defaults unchanged.

**For future tasks**

> Customize my installed codex-delegate skill. Show me the active SKILL.md path, whether it is a symlink and which projects would be affected. Check available models and reasoning levels and recommend two tiers. Keep quick lookups local, use a lightweight model for batch testing, and a stronger reasoning model for cross-module debugging. Ask before editing code. Show the proposed rules and three dry runs first. Wait for my approval before changing the skill. Preserve permission limits, worker safeguards and verification. Do not start real workers.

User-level edits affect projects using that copy. For one project, ask the agent to create an independent copy in its `.agents/skills/` folder and resolve any duplicate names. Editing a symlink changes its source. Save your changes before upgrading and ask the agent to merge your preferences afterwards.

## How it works

| Worker | Preferred model | Effort | Typical assignment |
| --- | --- | --- | --- |
| Luna | `gpt-6-luna` | high | Collect evidence, make scoped edits, run tests |
| Sol | `gpt-6.2-sol` | medium | Diagnose cross-module failures, review behavior changes |

- **Desktop first.** With project and thread tools available, Codex starts a local [desktop thread](skills/codex-delegate/references/desktop.md) under the current project. The prefix means “delegated” and identifies the model. Follow the thread in the sidebar. Related work resumes by ID.
- **CLI fallback.** When appropriate, use the [bundled macOS CLI or a local Codex CLI](skills/codex-delegate/references/cli.md). CLI threads may be hidden in the desktop sidebar. A timeout never justifies starting a duplicate job.
- **Permissions.** Workers can share the checkout. Give them separate write scopes. For enforced read-only work, require a compatible sandbox. Written instructions alone cannot restrict access. The `[CODEX-DELEGATE:WORKER]` marker and legacy `独立工作会话` prefix tell workers to avoid nested delegation.
- **Availability.** Models and tools vary by account and host. Adjust the model table in the skill for your environment. If a required model is missing, the main conversation reports the limitation. Independent sessions consume quota. Savings depend on the task and review effort.

## Update or remove

For installer or ZIP installs, ask Codex to locate the active copy, back up local changes and use the original method to update or remove it. The following commands apply only to local links.

Review changes before updating the linked checkout. Open a new conversation afterwards. To move the checkout, unlink it first and reinstall from its new location.

```bash
bash install.sh uninstall
# For a project installation instead
bash install.sh uninstall --project "/path/to/project"
```

Only a link pointing to this checkout is removed. Existing conversations remain available.

## Verify

Run `bash tests/check.sh` to test installation, removal, conflict handling and CLI example syntax in temporary directories. No model calls are made. See the [behavior checks](tests/scenarios.md) for hands-on testing.
