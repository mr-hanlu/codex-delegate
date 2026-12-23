# Local CLI

Check [backend eligibility](../SKILL.md#hand-off-the-task) before launching a worker. Run in the authorized project checkout. Prefer the bundled macOS CLI when executable, otherwise resolve `codex` on PATH. Use the same binary and directory for follow-ups. A CLI session may be absent from the desktop sidebar. The CLI reads the same Codex configuration as the desktop host, so custom models injected into the host's model list work with `-m` like any other ID. Never edit that configuration to add or remove models.

Use Bash. Set `model` and `effort` from the [selected tier or explicit request](../SKILL.md#select-a-worker) before running. Leave effort empty when using the host default. Keep `read-only` for inspection. Use `workspace-write` only for authorized project edits. If the host blocks access to Codex state, use its normal approval process. Never disable the sandbox or change backends to evade a denial.

```bash
codex_cli="/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex"
if [[ ! -x "$codex_cli" ]]; then
  codex_cli=$(type -P codex) || exit 1
fi
"$codex_cli" --version || exit 1
: "${model:?Set the selected model first}"
sandbox=read-only
opts=(-s "$sandbox" -m "$model")
if [[ -n "${effort:-}" ]]; then
  opts+=(-c "model_reasoning_effort=\"$effort\"")
fi
run_dir=$(mktemp -d) || exit 1
"$codex_cli" exec "${opts[@]}" --json -o "$run_dir/result.md" - \
  >"$run_dir/events.jsonl" 2>"$run_dir/stderr.log" <<'TASK'
[CODEX-DELEGATE:WORKER] Use only cat to read README.md in the current directory. Return installation steps and evidence. Stop if missing. No edits, network or delegation.
TASK
status=$?
```

Replace each sample prompt with the scoped task in the user's language. Keep the worker marker and any project-required prefix. Capture the `thread_id` from the `thread.started` event. Inspect exit status, `turn.completed` or `turn.failed` and the final answer. On failure inspect only relevant diagnostics. If the process is still running, wait for it.

If events show a thread was started, or the creation state remains unclear, do not start a replacement.

## Continue by exact ID

Apply the [thread selection and review rules](../SKILL.md) before each resume. Use the confirmed creation record from this main conversation or the user's explicitly designated session for the authorized task only. Never use `--last`, search history for related sessions or treat an external ID as owned.

Verify the session identity, checkout, permissions, idle state and any intervening user instructions using available session evidence. A previous process exit alone cannot rule out later activity. If verification is unavailable, pause the continuation and ask for the missing information. Restore the original directory, binary and options. Set `thread_id` from the verified ID.

```bash
run_dir=$(mktemp -d) || exit 1
"$codex_cli" exec "${opts[@]}" --json -o "$run_dir/result.md" \
  resume "${thread_id:?Missing original thread ID}" - \
  >"$run_dir/events.jsonl" 2>"$run_dir/stderr.log" <<'TASK'
[CODEX-DELEGATE:WORKER] From the prior evidence, report only missing prerequisites. No edits, commands, network or delegation.
TASK
status=$?
```

Verify that the returned session ID matches and review only the new turn’s events and result against the outstanding criteria. Stop on mismatch or uncertain state. Repeat only for a concrete remaining gap within authorization.

Clean up only temporary outputs created for the completed turn after extracting the result. Preserve the resumable session.
