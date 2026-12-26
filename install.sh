#!/usr/bin/env bash
set -eu
usage() {
  echo 'Usage: bash install.sh [install|uninstall] [--download] [--project "/path/to/project"] [--skill-only]' >&2
  exit 2
}
# A piped installer must never execute files from the caller's directory.
download=no
if [[ -z ${BASH_SOURCE[0]:-} ]]; then
  download=yes
elif (($# == 0)); then
  usage
fi
action=install
case "${1:-}" in install|uninstall) action=$1; shift ;; esac
project=
guide=yes
while (($#)); do
  case $1 in
    --download) download=yes; shift ;;
    --project)
      [[ $# -ge 2 && -z $project && -d $2 ]] || usage
      project=$(CDPATH='' cd -- "$2" && pwd -P)
      shift 2 ;;
    --skill-only)
      [[ $action == install && $guide == yes ]] || usage
      guide=no
      shift ;;
    *) usage ;;
  esac
done
if [[ -n $project ]]; then
  base=$project
  agents=$project/AGENTS.md
else
  base=${HOME:?HOME must be set}
  agents=${CODEX_HOME:-$base/.codex}/AGENTS.md
fi
dir=$base/.agents/skills
dest=$dir/codex-delegate

download_install() (
  set -eu
  command -v python3 >/dev/null || { echo "Python 3 required" >&2; exit 1; }
  scratch=$(mktemp -d)
  trap 'rm -rf -- "$scratch"' EXIT
  curl -q -fsSL --proto '=https' --max-time 120 \
    https://codeload.github.com/mr-hanlu/codex-delegate/zip/refs/heads/main \
    -o "$scratch/source.zip"
  python3 -I - "$scratch" "$action" "$dest" "$agents" "$guide" <<'PYTHON'
import runpy
import sys
import zipfile
from pathlib import Path

scratch = Path(sys.argv[1])
with zipfile.ZipFile(scratch / "source.zip") as archive:
    for name in ("guidance.py", "distribution.py"):
        (scratch / name).write_bytes(archive.read("codex-delegate-main/scripts/" + name))
sys.path.insert(0, str(scratch))
runpy.run_path(str(scratch / "distribution.py"), run_name="__main__")
PYTHON
)

if [[ $download == yes ]]; then
  download_install
  exit 0
fi

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
src=$root/skills/codex-delegate
owned() { [[ -L $dest && $(readlink "$dest") == "$src" ]]; }
if [[ -e $dest || -L $dest ]]; then
  owned || { echo "Unrelated skill left intact: $dest" >&2; exit 1; }
fi

echo "$action skill link: $dest"
if [[ $guide == yes ]]; then echo "$action managed guidance: $agents"; fi
if [[ $action == install ]]; then
  [[ -f $src/SKILL.md ]] || { echo "Missing $src/SKILL.md" >&2; exit 1; }
  created=no
  if ! owned; then
    mkdir -p "$dir"
    ln -s "$src" "$dest"
    created=yes
  fi
  if [[ $guide == yes ]] && ! python3 "$root/scripts/guidance.py" install "$agents"; then
    if [[ $created == yes ]] && owned; then unlink "$dest"; fi
    exit 1
  fi
else
  if [[ -e $agents || -L $agents ]]; then
    python3 "$root/scripts/guidance.py" uninstall "$agents"
  fi
  # The user may have removed the link before running uninstall.
  if owned; then unlink "$dest"; fi
fi
