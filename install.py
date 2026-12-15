"""Install the four Roblox VFX skills locally. Python 3.10+, standard library only."""
import argparse
from pathlib import Path
import tempfile

SOURCE = Path(__file__).resolve().parent / "skills"
NAMES = tuple("roblox-vfx-" + kind for kind in ("auras", "abilities", "cutscenes", "animations"))
HOSTS = {"codex": ".agents", "claude": ".claude"}
USES_LIBRARY = {"roblox-vfx-abilities", "roblox-vfx-auras"}


def files(root):
    for path in sorted(root.rglob("*")):
        if path.is_symlink():
            raise ValueError(f"Unexpected link in package: {path}")
        if path.is_file() and "__pycache__" not in path.parts and path.suffix != ".pyc":
            yield path.relative_to(root), path.read_bytes()


def package(name):
    content = dict(files(SOURCE / name))
    entry = Path("SKILL.md")
    if entry not in content:
        raise ValueError(f"Missing {name}/SKILL.md")
    content[entry] = content[entry].replace(b"../_shared/", b"shared/")
    for path, data in files(SOURCE / "_shared"):
        content[Path("shared") / path] = data
    if Path("shared/workflow.md") not in content:
        raise ValueError("Missing shared resources")
    if name in USES_LIBRARY:
        content[entry] = content[entry].replace(b"../_vfx/", b"vfx/")
        for path, data in files(SOURCE / "_vfx"):
            content[Path("vfx") / path] = data
        for required in ("catalog.csv", "selection.md", "layers.md", "hybrids.md", "ownership.md",
                         "scripts/library.py", "scripts/image_receipt.py", "assets/CheckAsset.luau",
                         "assets/AnimeImpact.luau"):
            if Path("vfx") / required not in content:
                raise ValueError(f"Missing VFX resource: {required}")
    return content


def install(root, target, dry_run):
    if not root.is_dir():
        raise ValueError(f"Choose an existing project directory: {root}")
    root = root.resolve()
    plan = []
    for host, folder in HOSTS.items():
        if target not in (host, "both"):
            continue
        parent = root / folder / "skills"
        for name in NAMES:
            dest = parent / name
            if dest.resolve() != dest:
                raise ValueError(f"Destination redirects elsewhere: {dest}")
            content = package(name)
            if dest.exists():
                if not dest.is_dir() or dict(files(dest)) != content:
                    raise ValueError(f"Conflict at {dest}. Preserve or move the existing copy first.")
                print(f"Already current: {dest}")
            else:
                plan.append((dest, content))
    for dest, content in plan:
        if dry_run:
            print(f"Would install: {dest}")
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            stage = Path(tmp) / dest.name
            for rel, data in content.items():
                path = stage / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(data)
            if dest.exists():
                raise FileExistsError(dest)
            stage.rename(dest)
        print(f"Installed: {dest}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", choices=(*HOSTS, "both"))
    where = parser.add_mutually_exclusive_group(required=True)
    where.add_argument("--project", type=Path, help="Existing project root")
    where.add_argument("--user", action="store_true", help="Install for the current user")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    try:
        install(Path.home() if args.user else args.project, args.target, args.dry_run)
    except (ValueError, OSError) as e:
        parser.error(str(e))


if __name__ == "__main__":
    main()
