"""Install the four Roblox VFX skills locally. Python 3.10+, standard library only."""
import argparse
from hashlib import blake2b
from pathlib import Path
import tempfile

SOURCE = Path(__file__).resolve().parent / "skills"
NAMES = tuple("roblox-vfx-" + kind for kind in ("auras", "abilities", "cutscenes", "animations"))
HOSTS = {"codex": ".agents", "claude": ".claude"}
USES_LIBRARY = {"roblox-vfx-abilities", "roblox-vfx-auras"}


# Fingerprints are only for recognizing an untouched, replaceable 2.2 installation.
LEGACY = {
    "roblox-vfx-auras": "784246a919a6576ae6a899be6b71efba4a246a1fab325aac77179ab7691303d2",
    "roblox-vfx-abilities": "cc10dd79c3c42ff936340d6bf7324c6dd0d8834490c9fd742a0a64a8dfe3edff",
    "roblox-vfx-cutscenes": "4bbe27d6ef57ee5840d10367431681fbd07834070a8bbee3e0a9c03e4e6d793b",
    "roblox-vfx-animations": "e51fb1dcc74a79f080cb6e6c4f964c4f0f0acaceb5d09047cc12b9db513e136e",
}


def fingerprint(content):
    h = blake2b(digest_size=32)
    for path in sorted(content, key=lambda p: p.as_posix()):
        h.update(path.as_posix().encode() + b"\0" + content[path].replace(b"\r\n", b"\n") + b"\0")
    return h.hexdigest()


def files(root):
    for path in sorted(root.rglob("*")):
        if path.is_symlink() or path.resolve() != path.absolute():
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
    for required in ("workflow.md", "verification.md", "sync.md", "project.md",
                     "scripts/review.py", "scripts/compare.py", "runtime/Clock.luau",
                     "runtime/Curves.luau", "runtime/Scope.luau", "runtime/LOD.luau",
                     "runtime/Pool.luau", "runtime/Framing.luau", "runtime/Rig.luau"):
        if Path("shared") / required not in content:
            raise ValueError(f"Missing shared resource: {required}")
    if name in USES_LIBRARY:
        content[entry] = content[entry].replace(b"../_vfx/", b"vfx/")
        for path, data in files(SOURCE / "_vfx"):
            content[Path("vfx") / path] = data
        for required in ("catalog.csv", "selection.md", "ownership.md",
                         "scripts/library.py", "scripts/image_receipt.py", "assets/CheckAsset.luau"):
            if Path("vfx") / required not in content:
                raise ValueError(f"Missing VFX resource: {required}")
    return content


def install(root, target, dry_run, upgrade=False):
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
            old = None
            if dest.exists():
                if not dest.is_dir():
                    raise ValueError(f"Conflict at {dest}")
                old = dict(files(dest))
                if fingerprint(old) == fingerprint(content):
                    print(f"Already current: {dest}")
                    continue
                if not upgrade or fingerprint(old) != LEGACY[name]:
                    raise ValueError(f"Conflict at {dest}. Preserve your changes first.")
            plan.append((dest, content, old))
    for dest, content, old in plan:
        action = "upgrade" if old else "install"
        if dry_run:
            print(f"Would {action}: {dest}")
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        if dest.resolve() != dest or not dest.is_relative_to(root):
            raise ValueError(f"Destination moved: {dest}")
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            stage = Path(tmp) / dest.name
            for rel, data in content.items():
                path = stage / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(data)
            if old is not None:
                if dest.resolve() != dest or dict(files(dest)) != old:
                    raise ValueError(f"Changed during preflight: {dest}")
                # Only replace a verified original. Keep its bytes for rollback.
                prior = Path(tmp) / "prior"
                dest.rename(prior)
                try:
                    stage.rename(dest)
                except BaseException:
                    prior.rename(dest)
                    raise
            else:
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
    parser.add_argument("--upgrade", action="store_true", help="Replace only unmodified v2.2 installations")
    args = parser.parse_args()
    try:
        install(Path.home() if args.user else args.project, args.target, args.dry_run, args.upgrade)
    except (ValueError, OSError) as e:
        parser.error(str(e))


if __name__ == "__main__":
    main()
