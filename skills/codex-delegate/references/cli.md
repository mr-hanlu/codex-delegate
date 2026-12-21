# Local CLI fallback

Run in the authorized project checkout. Prefer the bundled macOS CLI when executable, otherwise resolve `codex` on PATH. Use the same binary and directory for follow-ups. A CLI session may be absent from the desktop sidebar.

Use Bash. Choose the model and effort from the skill. Keep `read-only` for inspection. Use `workspace-write` only for authorized project edits. If the host blocks access to Codex state, use its normal approval process. Never disable the sandbox or change backends to evade a denial.

```bash
codex_cli="/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex"
if [[ ! -x "$codex_cli" ]]; then
  codex_cli=$(type -P codex) || exit 1
fi
"$codex_cli" --version || exit 1
model=gpt-6-luna
effort=high
sandbox=read-only
opts=(-s "$sandbox" -m "$model" -c "model_reasoning_effort=\"$effort\"")
run_dir=$(mktemp -d) || exit 1
"$codex_cli" exec "${opts[@]}" --json -o "$run_dir/result.md" - \
  >"$run_dir/events.jsonl" 2>"$run_dir/stderr.log" <<'TASK'
[CODEX-DELEGATE:WORKER] Use only cat to read README.md in the current directory. Return installation steps and evidence. Stop if missing. No edits, network or delegation.
TASK
status=$?
```

Replace each sample prompt with the scoped task in the user's language. Keep the worker marker and any project-required prefix. Capture the `thread_id` from the `thread.started` event. Inspect exit status, `turn.completed` or `turn.failed` and the final answer. On failure inspect only relevant diagnostics. If the process is still running, wait for it.

After verifying the thread is idle, restore the original directory, binary and options. Set `thread_id` from the recorded ID. Never use `--last`.

```bash
run_dir=$(mktemp -d) || exit 1
"$codex_cli" exec "${opts[@]}" --json -o "$run_dir/result.md" \
  resume "${thread_id:?Missing original thread ID}" - \
  >"$run_dir/events.jsonl" 2>"$run_dir/stderr.log" <<'TASK'
[CODEX-DELEGATE:WORKER] From the prior evidence, report only missing prerequisites. No edits, commands, network or delegation.
TASK
status=$?
```

Clean up only temporary outputs created for the completed turn after extracting the result. Preserve the resumable session.
