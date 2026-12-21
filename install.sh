#!/usr/bin/env bash
# Link this checkout without copying rules or modifying AGENTS.md.
set -eu
usage() {
  echo 'Usage: bash install.sh (install|uninstall) [--project "/path/to/project"]' >&2
  exit 2
}
case "${1:-}" in install|uninstall) action=$1 ;; *) usage ;; esac
shift
case $# in
  0) base=${HOME:?HOME must be set} ;;
  2) [[ $1 == --project && -d $2 ]] || usage
     base=$(cd -- "$2" && pwd -P) ;;
  *) usage ;;
esac
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
src=$root/skills/codex-delegate
dir=$base/.agents/skills
dest=$dir/codex-delegate
owned() { [[ -L $dest && $(readlink "$dest") == "$src" ]]; }
if [[ $action == install ]]; then
  [[ -f $src/SKILL.md ]] || { echo "Missing $src/SKILL.md" >&2; exit 1; }
  if owned; then echo "Already linked: $dest"; exit 0; fi
  if [[ -e $dest || -L $dest ]]; then echo "Existing skill left intact: $dest" >&2; exit 1; fi
  mkdir -p "$dir"
  ln -s "$src" "$dest"
  echo "Linked: $dest"
else
  if [[ ! -e $dest && ! -L $dest ]]; then echo "Already absent: $dest"; exit 0; fi
  owned || { echo "Unrelated skill left intact: $dest" >&2; exit 1; }
  unlink "$dest"
  echo "Unlinked: $dest"
fi
