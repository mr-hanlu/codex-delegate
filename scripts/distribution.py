"""Install an independent skill copy from the downloaded GitHub archive."""
import hashlib
from pathlib import Path
import shutil
import sys
import tempfile
import zipfile

import guidance

FILES = ("SKILL.md", "config.default.yaml", "agents/openai.yaml",
         "references/cli.md", "references/desktop.md")
CONFIG = "config.user.yaml"
MARKER = ".codex-delegate-manifest"


def manifest(directory):
    return "".join(
        f"{hashlib.sha256((directory / name).read_bytes()).hexdigest()}  {name}\n"
        for name in FILES
    )


def inspect(directory):
    if directory.is_symlink() or not directory.is_dir():
        raise ValueError(f"Existing install left intact: {directory}")
    entries = set()
    for item in directory.rglob("*"):
        if item.is_symlink() or not (item.is_file() or item.is_dir()):
            raise ValueError(f"Unsupported entry left intact: {item}")
        if item.is_file() and item.name == ".DS_Store":
            continue
        entries.add(item.relative_to(directory).as_posix())
    if (directory / CONFIG).is_file():
        entries.remove(CONFIG)
    if not entries:
        return False
    if entries != set(FILES) | {MARKER, "agents", "references"} or (
        (directory / MARKER).read_text() != manifest(directory)
    ):
        raise ValueError(f"Unmanaged or modified files left intact: {directory}")
    return True


def main(archive_path, action, dest, agents, guide):
    installing = action == "install"
    exists = dest.exists() or dest.is_symlink()
    managed = exists and inspect(dest)
    if not installing and not managed:
        print("Skill already absent:", dest)
        if guide:
            print(action, "managed guidance:", agents)
            guidance.update(agents, False)
        return

    print(action, "skill copy:", dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        stage = Path(tmp) / "new"
        config = dest / CONFIG
        if installing:
            with zipfile.ZipFile(archive_path) as archive:
                for name in FILES:
                    data = archive.read("codex-delegate-main/skills/codex-delegate/" + name)
                    if not data:
                        raise ValueError(f"Empty archive entry: {name}")
                    target = stage / name
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(data)
            (stage / MARKER).write_text(manifest(stage))
        if config.is_file():
            stage.mkdir(exist_ok=True)
            (stage / CONFIG).write_bytes(config.read_bytes())
            (stage / CONFIG).chmod(config.stat().st_mode & 0o777)
            print("Preserving:", config)

        # A failed restore must leave the backup outside automatic cleanup.
        previous = None
        if exists:
            previous = Path(tempfile.mkdtemp(prefix=".codex-delegate-backup-", dir=dest.parent))
            dest.rename(previous)
        swapped = False
        try:
            if stage.exists():
                stage.rename(dest)
                swapped = True
            if guide:
                print(action, "managed guidance:", agents)
                guidance.update(agents, installing)
        except BaseException:
            if swapped:
                dest.rename(stage)
            if previous:
                previous.rename(dest)
            raise
        if previous:
            shutil.rmtree(previous)


if __name__ == "__main__":
    _, scratch, action, dest, agents, guide = sys.argv
    try:
        main(Path(scratch) / "source.zip", action, Path(dest), Path(agents), guide == "yes")
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as error:
        sys.exit(str(error))
