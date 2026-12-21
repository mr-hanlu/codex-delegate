#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home"
project="$tmp/demo project"
mkdir -p "$project" "$HOME/.codex"
printf 'keep' >"$HOME/.codex/AGENTS.md"
skill=.agents/skills/codex-delegate
bash install.sh install
cmp "$HOME/$skill/models.default.json" "$root/skills/codex-delegate/models.default.json"
bash install.sh install
[[ -L $HOME/$skill && -f $HOME/$skill/agents/openai.yaml ]]
bash install.sh install --project "$project"
cmp "$project/$skill/SKILL.md" "$root/skills/codex-delegate/SKILL.md"
bash install.sh uninstall --project "$project"
[[ ! -L $project/$skill && -L $HOME/$skill ]]
bash install.sh uninstall
bash install.sh uninstall
[[ ! -L $HOME/$skill && $(cat "$HOME/.codex/AGENTS.md") == keep ]]
check_conflict() {
  if bash install.sh install || bash install.sh uninstall; then exit 1; fi
}
ln -s "$tmp/missing" "$HOME/$skill"
check_conflict
[[ $(readlink "$HOME/$skill") == "$tmp/missing" ]]
unlink "$HOME/$skill"
mkdir "$HOME/$skill"
echo custom > "$HOME/$skill/SKILL.md"
check_conflict
[[ $(cat "$HOME/$skill/SKILL.md") == custom ]]
for ref in desktop cli; do test -s "skills/codex-delegate/references/$ref.md"; done
awk '/^```bash$/ {code=1; next} /^```$/ {code=0} code' skills/codex-delegate/references/cli.md | bash -n
echo 'Checks passed.'
