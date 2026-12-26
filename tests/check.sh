#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
unset CODEX_HOME
export HOME="$tmp/home"
project="$tmp/demo project"
mkdir -p "$project" "$HOME/.codex"
printf 'keep' >"$HOME/.codex/AGENTS.md"
skill=.agents/skills/codex-delegate
agents=$HOME/.codex/AGENTS.md
printf 'keep' > "$tmp/original"
printf 'custom' > "$HOME/.codex/config.toml"
mkdir -p "$tmp/bin"
printf '#!/usr/bin/env bash\nexit 1\n' > "$tmp/bin/curl"
chmod +x "$tmp/bin/curl"
status=0
PATH="$tmp/bin:$PATH" bash install.sh || status=$?
[[ $status == 2 && ! -e $HOME/$skill ]]
cmp "$agents" "$tmp/original"
bash install.sh install --skill-only
cmp "$agents" "$tmp/original"
bash install.sh install
grep -Fq 'load $codex-delegate' "$agents"
grep -Fq 'visible Codex Desktop sidebar threads' "$agents"
cp "$agents" "$tmp/installed"
cmp "$HOME/$skill/config.default.yaml" "$root/skills/codex-delegate/config.default.yaml"
bash install.sh install
cmp "$agents" "$tmp/installed"
[[ -L $HOME/$skill && -f $HOME/$skill/agents/openai.yaml ]]
bash install.sh install --project "$project"
grep -Fq 'load $codex-delegate' "$project/AGENTS.md"
cmp "$project/$skill/SKILL.md" "$root/skills/codex-delegate/SKILL.md"
bash install.sh uninstall --project "$project"
[[ ! -e "$project/AGENTS.md" ]]
cmp "$agents" "$tmp/installed"
[[ ! -L $project/$skill && -L $HOME/$skill ]]
bash install.sh uninstall
bash install.sh uninstall
[[ ! -L $HOME/$skill && $(cat "$HOME/.codex/AGENTS.md") == keep ]]
cmp "$agents" "$tmp/original"
[[ $(cat "$HOME/.codex/config.toml") == custom ]]

# Removing the link manually must not strand managed global instructions.
bash install.sh install
unlink "$HOME/$skill"
printf 'later notes\n' >> "$agents"
printf 'keep\nlater notes\n' > "$tmp/expected"
bash install.sh uninstall
bash install.sh uninstall
cmp "$agents" "$tmp/expected"
[[ ! -L $HOME/$skill && $(cat "$HOME/.codex/config.toml") == custom ]]
cp "$tmp/original" "$agents"

# Exercise both flag orders, old links and projects without instruction files.
bash install.sh install --skill-only --project "$project"
[[ ! -e "$project/AGENTS.md" ]]
bash install.sh uninstall --project "$project"
touch "$project/AGENTS.md"
bash install.sh install --project "$project" --skill-only
bash install.sh install --project "$project"
bash install.sh uninstall --project "$project"
[[ -f "$project/AGENTS.md" && ! -s "$project/AGENTS.md" ]]

(
  export CODEX_HOME="$tmp/custom home"
  mkdir "$CODEX_HOME"
  custom=$CODEX_HOME/AGENTS.md
  printf '保留原文\r\n\r\n' > "$custom"
  cp "$custom" "$tmp/expected"
  bash install.sh install
  grep -Fq 'load $codex-delegate' "$custom"
  printf 'new notes\r\n' >> "$custom"
  printf 'new notes\r\n' >> "$tmp/expected"
  # Simulate the previous guidance block with user notes on both sides.
  cp "$custom" "$tmp/upgraded"
  sed '/^Default to visible /,/^requires explicit user approval/d' "$custom" > "$tmp/legacy"
  cp "$tmp/legacy" "$custom"
  bash install.sh install </dev/null
  cmp "$custom" "$tmp/upgraded"
  bash install.sh uninstall
  cmp "$custom" "$tmp/expected"
  cp "$tmp/legacy" "$custom"
  bash install.sh uninstall
  cmp "$custom" "$tmp/expected"
)
cmp "$agents" "$tmp/original"

# Refuse malformed sections and linked instructions without leaving a new link.
printf '<!-- codex-delegate:begin existing -->\n' > "$agents"
cp "$agents" "$tmp/broken"
if bash install.sh install; then exit 1; fi
if bash install.sh uninstall; then exit 1; fi
cmp "$agents" "$tmp/broken"
[[ ! -L $HOME/$skill ]]
unlink "$agents"
ln -s "$tmp/original" "$agents"
if bash install.sh install; then exit 1; fi
[[ -L $agents && ! -L $HOME/$skill && $(cat "$agents") == keep ]]
unlink "$agents"
bash install.sh install
sed 's/Skip trivial/Skip custom/' "$agents" > "$tmp/edited"
cp "$tmp/edited" "$agents"
if bash install.sh uninstall; then exit 1; fi
cmp "$agents" "$tmp/edited"
[[ -L $HOME/$skill ]]
cp "$tmp/installed" "$agents"
bash install.sh uninstall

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
cmp "$agents" "$tmp/original"
for readme in README.md README.zh-CN.md; do
  awk '/^```bash$/ {code=1; next} /^```$/ {code=0} code' "$readme" | bash -n
done
for ref in desktop cli; do test -s "skills/codex-delegate/references/$ref.md"; done
awk '/^```bash$/ {code=1; next} /^```$/ {code=0} code' skills/codex-delegate/references/cli.md | bash -n
bash tests/download.sh
echo 'Checks passed.'
