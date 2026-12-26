#!/usr/bin/env bash
# Exercise the piped installer without contacting GitHub or using a real home.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
unset CODEX_HOME
export HOME="$tmp/home" TMPDIR="$tmp/scratch" ARCHIVE="$tmp/main.zip"
mkdir -p "$HOME" "$TMPDIR" "$tmp/bin"
cat > "$tmp/bin/curl" <<'CURL'
#!/usr/bin/env bash
set -eu
while [[ $1 != -o ]]; do shift; done
cp "$ARCHIVE" "$2"
CURL
chmod +x "$tmp/bin/curl"
export PATH="$tmp/bin:$PATH"
archive() {
  python3 - "$root" "$1" <<'PY'
import os, sys, zipfile
from pathlib import Path
root = Path(sys.argv[1])
with zipfile.ZipFile(os.environ["ARCHIVE"], "w") as z:
    for folder in ("scripts", "skills/codex-delegate"):
        for file in (root / folder).rglob("*"):
            if not file.is_file() or file.name == "config.user.yaml":
                continue
            data = file.read_bytes()
            if file.name == "SKILL.md":
                data += sys.argv[2].encode()
            z.writestr("codex-delegate-main/" + file.relative_to(root).as_posix(), data)
PY
}
cd "$HOME"
piped() { bash -s -- "$@" < "$root/install.sh"; }
skill=$HOME/.agents/skills/codex-delegate
agents=$HOME/.codex/AGENTS.md
if piped install; then exit 1; fi
[[ ! -e $skill && ! -e $agents ]]
archive first
mkdir -p "$(dirname "$skill")"
ln -s "$root/skills/codex-delegate" "$skill"
if piped install; then exit 1; fi
[[ -L $skill && ! -e $agents ]]
unlink "$skill"
cat "$root/install.sh" | bash
[[ -d $skill && ! -L $skill ]]
grep -q first "$skill/SKILL.md"
grep -Fq 'load $codex-delegate' "$agents"
grep -Fq 'visible Codex Desktop sidebar threads' "$agents"
echo 'mode: manual' > "$skill/config.user.yaml"
cp "$agents" "$tmp/original"
archive second
echo '<!-- codex-delegate:begin' >> "$agents"
if piped install; then exit 1; fi
grep -q first "$skill/SKILL.md"
cp "$tmp/original" "$agents"
piped install
grep -q second "$skill/SKILL.md"
cmp "$agents" "$tmp/original"
[[ $(cat "$skill/config.user.yaml") == 'mode: manual' ]]
printf '\000\001Bud1' > "$skill/.DS_Store"
printf '\000\001Bud1' > "$skill/references/.DS_Store"
piped install
grep -q second "$skill/SKILL.md"
[[ ! -e $skill/.DS_Store && ! -e $skill/references/.DS_Store ]]
cp "$skill/SKILL.md" "$tmp/saved"
echo custom >> "$skill/SKILL.md"
if piped install; then exit 1; fi
grep -q custom "$skill/SKILL.md"
cp "$tmp/saved" "$skill/SKILL.md"
echo custom > "$skill/custom"
if piped uninstall; then exit 1; fi
[[ -f $skill/custom ]]
unlink "$skill/custom"
printf '\000\001Bud1' > "$skill/.DS_Store"
piped uninstall
[[ ! -e $agents && ! -e $skill/SKILL.md && ! -e $skill/.DS_Store && -f $skill/config.user.yaml ]]
piped install --skill-only
[[ ! -e $agents && -f $skill/config.user.yaml ]]
piped uninstall
# A missing copy and a preferences-only directory both need guidance cleanup.
printf 'personal\r\n' > "$agents"
printf 'personal\r\nnew notes\r\n' > "$tmp/expected"
for remaining in absent preferences; do
  piped install
  mv "$skill" "$tmp/saved-$remaining"
  if [[ $remaining == preferences ]]; then
    mkdir "$skill"
    printf 'mode: manual\n' > "$skill/config.user.yaml"
  fi
  printf 'new notes\r\n' >> "$agents"
  piped uninstall
  piped uninstall
  cmp "$agents" "$tmp/expected"
  if [[ $remaining == preferences ]]; then
    [[ $(cat "$skill/config.user.yaml") == 'mode: manual' ]]
  else
    [[ ! -e $skill ]]
  fi
  printf 'personal\r\n' > "$agents"
done
project="$tmp/test project"
mkdir "$project"
piped install --project "$project" --skill-only
[[ ! -e $project/AGENTS.md && -f $project/.agents/skills/codex-delegate/SKILL.md ]]
bash "$root/install.sh" uninstall --download --project "$project"
[[ ! -e $project/.agents/skills/codex-delegate ]]
piped install --project "$project"
mv "$project/.agents/skills/codex-delegate" "$tmp/project-copy"
piped uninstall --project "$project"
[[ ! -e $project/AGENTS.md && ! -e $project/.agents/skills/codex-delegate ]]
[[ $(cat "$skill/config.user.yaml") == 'mode: manual' ]]
[[ -z $(ls -A "$TMPDIR") ]]
echo 'Download checks passed.'
