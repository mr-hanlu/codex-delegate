![Codex Delegate — Save your smartest model for the hardest decisions. Codex Astra coordinates Luna, Sol and your custom models.](assets/banner.svg)

<p align="center">English · <a href="README.zh-CN.md">简体中文</a></p>

**Codex Delegate** helps you reserve your strongest model for decisions that need its reasoning. With this [Codex skill](skills/codex-delegate/SKILL.md), the lead model **plans the work, weighs trade-offs and reviews the result**. Lighter models handle well-defined tasks whose results are easy to check.

Suppose your app sometimes disconnects when it returns to the foreground. Astra can ask Luna to find the reconnect tests, then judge whether they reproduce the failure, choose a fix and decide what to verify before shipping.

## What should you delegate?

| Task | What a lighter model can do | What the lead model decides |
| --- | --- | --- |
| Software development | Trace calls, add specified tests, run the regression suite | What caused the failure? Which modules could the fix affect? |
| Writing and research | Collect excerpts, verify quotes, list conflicting accounts | Which claims does the evidence support? How should the piece frame them? |
| Data analysis | Recompute metrics and flag outliers | Are the measurements comparable? Can the data support a causal claim? |

This leaves more of **your strongest model’s quota** for key decisions. Detailed logs and search results stay in worker threads, **keeping the main chat focused**. Independent tasks can also **run in parallel** to reduce waiting.

## Install

Ask Codex directly.

```text
Install https://github.com/mr-hanlu/codex-delegate using the one-line installer in the README, including AGENTS.md guidance, without cloning the repository.
```

Or run this on macOS or Linux with Bash, curl and Python 3.8+.

```bash
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash
```

The installer downloads a GitHub archive of `main`, installs a standalone copy in `~/.agents/skills/codex-delegate/` and removes temporary files. This runs remote code. You can review the [script](install.sh) and [installer logic](scripts/distribution.py) first.

By default it adds guidance to `~/.codex/AGENTS.md` (or `$CODEX_HOME/AGENTS.md`) to evaluate delegation for substantial tasks, including follow-ups that turn a plan into action. Delegation defaults to visible Codex Desktop threads when permitted. Switching from Desktop to CLI requires your approval. The installer leaves `config.toml` alone.

```bash
# Current project only, including guidance in its root AGENTS.md
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash -s -- install --project "$PWD"

# Skill only, leaving guidance untouched. Also works with --project.
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash -s -- install --skill-only
```

Start a fresh chat to test it. An [AGENTS.override.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) in the same directory can supersede guidance.

<details>
<summary>Other skill-only installs and skill discovery</summary>

Since 0.176.0, Codex CLI omits skill descriptions from the initial list by default. You can still invoke `$codex-delegate` directly. To restore descriptions for all skills, optionally set `omit_skill_descriptions = false` under `[features]` in `~/.codex/config.toml` and restart Codex. See the [official guide](https://learn.chatgpt.com/docs/build-skills).

These methods skip the guidance script.

**npx** · With Node.js installed, run the [Skills CLI](https://github.com/vercel-labs/skills).

```bash
npx skills add mr-hanlu/codex-delegate --skill codex-delegate -a codex -g
```

**ZIP** · [Download the source](https://github.com/mr-hanlu/codex-delegate/archive/refs/heads/main.zip), unzip it and copy the `skills/codex-delegate` folder into `~/.agents/skills/`.

</details>

## When does Codex delegate?

The default is **balanced**. The lead model handles a typo, a quick lookup or a missing line number directly. Reviewing dozens of modules, comparing reports or getting an independent opinion can justify a handoff.

| Mode | How Codex decides |
| --- | --- |
| `balanced` | Weigh time, context and lead-model usage saved against coordination, waiting and review costs. |
| `proactive` | Favor offloading even moderate batches of routine work. Keep trivial tasks local. |
| `manual` | Delegate only when you explicitly ask. |

For example, the lead model might format a dozen similar records itself in balanced mode and hand them to a lighter model in proactive mode. Every mode groups related tasks and keeps key decisions and final review with the lead model.

Say “Handle this one yourself” for a single task or “Set codex-delegate to manual from now on” to save a preference.

## Try it

**Development** · Try this in a project with uncommitted changes.

> Use codex-delegate to create a Codex Desktop sidebar thread with a lighter model. Have it list the test files and cases relevant to this diff. Review the changes yourself and tell me which missing edge case matters most and why. Leave the files untouched.

**Writing and research** · On desktop hosts that support chats outside projects, paste your material directly.

> I’ll paste three event reports. Use codex-delegate to have one independent thread check registrations, attendance rates and definitions against each report and cite the sources. Decide which trends belong in the newsletter and which claims need more evidence.

To preview the plan, add “Show me how you’d split the work and wait for my go-ahead.”

## How does the lead model check the work?

Suppose Luna reports that reconnects are already tested. Astra opens the cited test and sees that it only simulates a network outage. It can go back to Luna and ask “Does any test actually background the app and bring it back?” That distinction could explain why the bug slipped through.

If a race condition also seems plausible, Astra can ask Sol to investigate. When both use desktop threads, you can follow them in the sidebar.

```text
my-project
  Investigate disconnects on foreground resume
  [Delegate·Luna] Check reconnect test coverage
  [Delegate·Sol] Trace connection state races
```

Stay in the main chat for the summary, or open either thread to see what it found and add a clue like “I can only reproduce this on Android.”

You can also pick up the investigation from the main chat.

> Have Luna check the Android tests in that same thread.

Codex automatically reuses only threads created by the current main chat. Before following up, it checks for instructions you added directly in a worker thread.

To bring in a different chat, paste its link and say what you want it to do.

> Ask this thread how we reproduced the disconnect last time. (Paste thread link.)

That request covers this task. You decide whether to involve that chat again on a new task.

## How it works

```mermaid
flowchart TD
    A{"Is delegation worthwhile and allowed in this mode?"} -->|Keep in the main chat| B["Lead model handles the work"]
    A -->|Delegate| C["A model suited to the task carries it out"]
    B --> D["Lead model checks the evidence and decides what to accept"]
    C --> D
    D -->|More work needed| E["Refine the work locally or follow up in the original thread"]
    E --> D
    D -->|Done or blocked| F["Summarize results and open questions"]
```

## Choose worker models

Choose a strong reasoning model with access to thread tools, such as Astra, for the main chat. The two tiers below apply only to delegated work. A batch of routine code checks might use the light tier, while tracing the impact of a change across modules might call for the standard tier.

| Tier | Default model | Reasoning effort |
| --- | --- | --- |
| `light` | `gpt-6-luna` | high |
| `standard` | `gpt-6.2-sol` | medium |

Ask Codex directly.

- “Show my codex-delegate mode, models and reasoning effort, with links to the config files.”
- “Have Sol check the tests this time. Handle the edits yourself.”
- “Use Sol with medium effort for the light tier from now on.”
- “Reset the light tier to its defaults.”

New threads use your explicit choice first, then your personal settings, then the bundled defaults. Existing threads keep their model and effort. If a model is unavailable, Codex asks you to choose an alternative.

<details>
<summary>Edit YAML settings by hand</summary>

Open [config.default.yaml](skills/codex-delegate/config.default.yaml) in the installed skill directory for a bilingual guide. Create `config.user.yaml` alongside it. To change only the mode, write just `mode: manual`. This example also overrides the light tier.

```yaml
mode: manual
models:
  light:
    model: gpt-6.2-sol
    effort: medium
```

Reset the mode or either tier independently. Include both `model` and `effort` for each custom tier. Projects using the same skill directory share settings. To migrate from `models.user.json`, move the tier entries under YAML’s `models` key or ask Codex to do it for you.

</details>

## Custom models

Tiers accept any model your Codex host can see. If a tool or configuration injects custom models into Codex's model list, put those IDs in `config.user.yaml` and delegate to them. The skill only reads the host's model list and does not depend on any specific injection tool.

One verified path is [cc-switch](https://github.com/farion1231/cc-switch) in aggregation mode. It routes Codex through a local proxy and injects a merged model catalog. Official models keep their normal route, while provider-prefixed IDs reach third-party APIs. Other methods that make models visible to Codex, such as custom `model_providers` entries in `config.toml`, work the same way.

```yaml
# config.user.yaml — use IDs and efforts from your own host's model list
models:
  light:
    model: ccs-qianwenai/deepseek-v4.1-flash-1214
    effort: medium
  standard:
    model: ccs-qianwenai/qwen4-max
    effort: high
```

- Pick `effort` from that model's own supported levels. Custom models often support a different set than official models.
- If an injected model disappears, for example when the local proxy is off, Codex reports it and asks you to choose, following the usual unavailable-model rules. The skill never edits `config.toml` or switches backends by itself.
- Keep API keys in the injection tool. The skill config stores only model IDs and efforts.

## FAQ

**When does it use CLI?** In a CLI-only environment, delegation can use CLI in an authorized checkout. On desktop, Codex asks for any missing sidebar permission or handles optional work itself. Switching to CLI requires your approval.

**Where can I see progress?** Open the thread link in the main chat or look for titles like “[Delegate·Luna]” in the [desktop app](skills/codex-delegate/references/desktop.md) sidebar. [CLI](skills/codex-delegate/references/cli.md) sessions may be absent from the sidebar.

**Will I save quota?** Lighter models can handle searches and tests, but starting threads, asking follow-ups and checking results also consume quota. Small tasks are usually cheaper to handle in the main chat.

**Can two workers edit the same file?** Yes. Threads can share a checkout, so the main chat assigns separate areas to edit. Use a read-only sandbox when you need to enforce read-only access.

## Update or uninstall

Repeat the same one-line installation command to update. Both updates and removal preserve `config.user.yaml`. The installer refuses to overwrite unrelated installs, symlinks, extra files or modified bundled files. Before switching installation methods, back up your settings and uninstall using the original method.

```bash
# Remove the user copy. For a project install append --project "$PWD"
curl -fsSL https://raw.githubusercontent.com/mr-hanlu/codex-delegate/main/install.sh | bash -s -- uninstall
```

Uninstall removes managed guidance in the selected scope and preserves surrounding text and conversations. Keep custom rules outside the markers. Edited blocks, damaged markers and symlinked instruction files stop cleanup. To disable guidance, uninstall and reinstall with `--skill-only`.

### Local links for developers

Run these commands from the checkout root. Keep the checkout in place. Rerun installation to add guidance to an older link. Install accepts `--skill-only`. Both commands support `--project "/path/to/project"`.

```bash
bash install.sh install
bash install.sh uninstall
```

## Verify

Run `bash tests/check.sh` to simulate downloads, updates and rollback and test default and skill-only installs, deduplication, restoration, conflict handling, CLI example syntax and installation of the default settings file in temporary directories. No model calls are made. See the [behavior checks](tests/scenarios.md) for hands-on testing.
