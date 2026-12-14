"""Recreate the local VFX-Library/<Kind>/<Category>/IDs.txt lists from skills/_vfx/catalog.csv.

Standard library only. Writes ID lists, never images. Refuses to overwrite existing files.
"""
import argparse
import csv
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--catalog", type=Path, default=ROOT / "skills" / "_vfx" / "catalog.csv")
    p.add_argument("--out", type=Path, default=ROOT / "VFX-Library")
    a = p.parse_args()
    lists = {}
    try:
        with a.catalog.open(encoding="utf-8-sig", newline="") as src:
            for row in csv.DictReader(src):
                tags = [row["primary"], *filter(None, row["aliases"].split("|"))]
                for tag in tags:
                    parts = PurePosixPath(tag).parts
                    if len(parts) != 2 or ".." in parts or PurePosixPath(tag).is_absolute():
                        p.error(f"Unexpected category {tag!r} in {a.catalog}")
                    lists.setdefault(tag, []).append(row["id"])
    except (OSError, KeyError, csv.Error) as exc:
        p.error(f"Cannot read the catalog: {exc}")
    targets = {a.out / tag / "IDs.txt": ids for tag, ids in sorted(lists.items())}
    existing = [str(path) for path in targets if path.exists()]
    if existing:
        p.error("Refusing to overwrite existing files:\n  " + "\n  ".join(existing))
    for path, ids in targets.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("".join(f"rbxassetid://{i}\n" for i in ids), encoding="utf-8")
    print(f"Wrote {len(targets)} lists with {sum(map(len, targets.values()))} lines under {a.out}")


if __name__ == "__main__":
    main()
