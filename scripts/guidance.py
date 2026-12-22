"""Maintain a single, reversible Codex Delegate section in AGENTS.md."""
import os
from pathlib import Path
import stat
import sys
import tempfile

START = b"<!-- codex-delegate:begin"
END = b"<!-- codex-delegate:end -->"
LEGACY_RULE = b"""Before substantial repository exploration, multi-file implementation, refactoring,
independent review, or complex research, writing or data analysis with separable
parts, load $codex-delegate to evaluate delegation. Include follow-ups that start
previously planned work. Skip trivial tasks, ordinary discussion and worker sessions.
Respect the configured mode. Loading the skill alone never authorizes dispatch."""
RULE = LEGACY_RULE + b"""
Default to visible Codex Desktop sidebar threads. Reuse eligible threads for
related work. Ask only for missing permissions. Switching from Desktop to CLI
requires explicit user approval."""


def update(path, install):
    if path.is_symlink() or (path.exists() and not path.is_file()):
        raise ValueError("expected a regular file, refusing to follow links")
    if install and path.with_name("AGENTS.override.md").exists():
        print("Warning: AGENTS.override.md may supersede", path, file=sys.stderr)
    exists = path.exists()
    original = path.read_bytes() if exists else b""
    newline = b"\r\n" if b"\r\n" in original else b"\n"
    # Remember whether uninstall should restore an empty file or remove it.
    origin = b"existing" if exists else b"created"
    before, after = original, b""
    if START in original or END in original:
        if original.count(START) != 1 or original.count(END) != 1:
            raise ValueError("incomplete or duplicate guidance markers")
        before, _, rest = original.partition(START)
        newline = b"\r\n" if rest.partition(b"\n")[0].endswith(b"\r") else b"\n"
        header, _, rest = rest.partition(newline)
        body, end, after = rest.partition(END + newline)
        if header not in (b" existing -->", b" created -->") or not end:
            raise ValueError("invalid guidance markers")
        origin = header.split()[0]
        current = RULE.replace(b"\n", newline) + newline
        if body not in (current, LEGACY_RULE.replace(b"\n", newline) + newline):
            raise ValueError("edited guidance, move custom rules outside the block first")
        if install and body == current:
            return
        # The installer always owns one separator after nonempty content.
        if origin == b"existing" and before.endswith(newline):
            before = before[:-len(newline)]
    elif not install:
        return

    if install:
        block = b"\n".join([START + b" " + origin + b" -->", RULE, END, b""])
        result = before + (newline if before else b"") + block.replace(b"\n", newline) + after
    else:
        if before and after and not before.endswith(b"\n"):
            before += newline
        result = before + after

    path.parent.mkdir(parents=True, exist_ok=True)
    stream = tempfile.NamedTemporaryFile(dir=path.parent, delete=False)
    temp = Path(stream.name)
    try:
        with stream:
            stream.write(result)
        if exists:
            temp.chmod(stat.S_IMODE(path.stat().st_mode))
        if path.is_symlink() or path.exists() != exists or (exists and path.read_bytes() != original):
            raise ValueError("file changed during installation")
        if not result and origin == b"created":
            path.unlink()
        else:
            os.replace(temp, path)
    finally:
        if temp.exists():
            temp.unlink()


if __name__ == "__main__":
    target = Path(sys.argv[2])
    installing = sys.argv[1] == "install"
    try:
        update(target, installing)
    except (ValueError, OSError) as error:
        sys.exit(f"{target}: {error}")
