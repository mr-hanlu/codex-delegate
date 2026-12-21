![Codex Delegate — Let Codex manage Codex. Codex Astra coordinates Luna and Sol.](assets/banner.svg)

<p align="center">English · <a href="README.zh-CN.md">简体中文</a></p>

**Codex Delegate** is a [Codex skill](skills/codex-delegate/SKILL.md) that lets your strongest reasoning model **plan the work, weigh trade-offs and review code** while lighter models search the repo, run tests and make well-defined changes.

## Why use Codex Delegate?

- **Make your quota go further.** Let lighter models handle repetitive work so you can reserve more of your strongest model’s quota for design and code review.
- **Keep the main chat focused.** Detailed search results and test logs stay in worker threads. The main chat keeps the key evidence, findings and decisions.
- **Spend less time waiting.** Independent tasks can run in parallel. One thread can start investigating a bug while another runs the tests.

Say you ask Astra why your app sometimes disconnects when it returns to the foreground. Astra can ask Luna to check test coverage while Sol investigates a possible race. Astra then checks the explanations against the code, chooses a fix and reviews the patch and test results.

Each assignment gets its own Codex thread. Follow the overall investigation in the main chat or open a worker thread to add a clue.

## Install

Send this to Codex.

```text
Please install the Codex skill from https://github.com/mr-hanlu/codex-delegate
```

<details>
<summary>Install with npx, a ZIP file or a local checkout</summary>

**npx** · With Node.js installed, run the [Skills CLI](https://github.com/vercel-labs/skills).

```bash
npx skills add mr-hanlu/codex-delegate --skill codex-delegate -a codex -g
```

**ZIP** · [Download the source](https://github.com/mr-hanlu/codex-delegate/archive/refs/heads/main.zip), unzip it and copy the `skills/codex-delegate` folder into `~/.agents/skills/`.

**Local checkout** · On macOS or Linux, run one of these commands from the repository root.

```bash
# All projects for the current user
bash install.sh install

# Alternatively, one existing project
bash install.sh install --project "/path/to/project"
```

The [installer](install.sh) links the skill to your checkout. Keep the directory in place. Updating the checkout updates the linked skill.

</details>

## Try it

After installation, start a new chat in a project with a README.

> Use codex-delegate to open an independent thread and find out how the README says to run tests. Check the passages it cites and ask it to follow up if it missed anything. Leave the tests for later.

To preview the plan, add “Show me how you’d split the work and wait for my go-ahead.”

## Keep the conversation going

Here’s how the disconnect investigation might look in the desktop sidebar.

```text
my-project
  Investigate disconnects on foreground resume
  [Delegate·Luna] Check reconnect test coverage
  [Delegate·Sol] Trace connection state races
```

Stay in the main chat for the summary, or open either thread to see what it found and add a clue like “I can only reproduce this on Android.”

Suppose Luna reports that reconnects are already tested. Astra opens the cited test and sees that it only simulates a network outage. It can go back to Luna and ask “Does any test actually background the app and bring it back?” That distinction could explain why the bug slipped through.

You can also pick up the investigation from the main chat.

> Have Luna check the Android tests in that same thread.

Codex automatically reuses only threads created by the current main chat. Before following up, it checks for instructions you added directly in a worker thread.

To bring in a different chat, paste its link and say what you want it to do.

> Ask this thread how we reproduced the disconnect last time. (Paste thread link.)

That request covers this task. You decide whether to involve that chat again on a new task.

## How it works

```mermaid
flowchart TD
    A{"Which parts should the lead model delegate?"} -->|Keep in the main chat| B["Lead model handles the work"]
    A -->|Delegate| C["Choose models for the tasks and assign one or more threads"]
    B --> D["Lead model checks the results"]
    C --> D
    D -->|More work needed| E["Refine the work locally or follow up in the original thread"]
    E --> D
    D -->|Done or blocked| F["Summarize results and open questions"]
```

## Choose worker models

Astra or another model with access to thread tools can lead the main chat. Codex picks a tier by difficulty. A quick code review might use the light tier, while tracing the impact of a change across modules might call for the standard tier.

| Tier | Default model | Reasoning effort |
| --- | --- | --- |
| `light` | `gpt-6-luna` | high |
| `standard` | `gpt-6.2-sol` | medium |

Ask Codex directly.

- “Show my codex-delegate models and reasoning effort, with links to the config files.”
- “Have Sol check the tests this time. Handle the edits yourself.”
- “Use Sol with medium effort for the light tier from now on.”
- “Reset the light tier to its defaults.”

New threads use your explicit choice first, then your personal settings, then the bundled defaults. Existing threads keep their model and effort. If a model is unavailable, Codex asks you to choose an alternative.

<details>
<summary>Edit model settings by hand</summary>

In the installed skill directory, find [models.default.json](skills/codex-delegate/models.default.json) next to `SKILL.md`. Create `models.user.json` alongside it. Include both the model ID and effort for each tier you want to change. This example keeps the standard tier at its defaults.

```json
{
  "light": {
    "model": "gpt-6.2-sol",
    "effort": "medium"
  }
}
```

Remove a tier to restore its defaults, or use `{}` to reset both. Projects using the same skill directory share these settings, including installations linked to that directory.

</details>

## FAQ

**Where can I see progress?** Look for titles like “[Delegate·Luna]” in the [desktop app](skills/codex-delegate/references/desktop.md) project sidebar. [CLI](skills/codex-delegate/references/cli.md) sessions may be absent from the sidebar.

**Will I save quota?** Lighter models can handle searches and tests, but starting threads, asking follow-ups and checking results also consume quota. Small tasks are usually cheaper to handle in the main chat.

**Can two workers edit the same file?** Yes. Threads can share a checkout, so the main chat assigns separate areas to edit. Use a read-only sandbox when you need to enforce read-only access.

## Update or uninstall

Ask Codex to update or uninstall codex-delegate. Before replacing the entire skill directory, back up `models.user.json` and restore it after reinstalling.

For a local link, you can also run the matching uninstall command from the repository root.

```bash
bash install.sh uninstall
# For a project installation instead
bash install.sh uninstall --project "/path/to/project"
```

Only a link pointing to this checkout is removed. Existing conversations remain available.

## Verify

Run `bash tests/check.sh` to test installation, removal, conflict handling, CLI example syntax and installation of the default settings file in temporary directories. No model calls are made. See the [behavior checks](tests/scenarios.md) for hands-on testing.
