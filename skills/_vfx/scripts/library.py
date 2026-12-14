"""Offline index of Roblox asset references. No network or upload functions."""
import argparse
from collections import Counter
import csv
import io
import os
from pathlib import Path
import re
import tempfile

DEFAULT = Path(__file__).resolve().parents[1] / "catalog.csv"
HEADER = ["id", "primary", "aliases"]
ID = re.compile(r"(?:rbxassetid://)?([0-9]+)", re.I)


def normalize(value):
    match = ID.fullmatch(value.strip())
    if not match or not int(match[1]):
        raise ValueError(f"Invalid asset ID {value!r}")
    return str(int(match[1]))


def read_catalog(path):
    result = {}
    with path.open(encoding="utf-8-sig", newline="") as src:
        rows = csv.DictReader(src)
        if rows.fieldnames != HEADER:
            raise ValueError(f"Unexpected catalog format in {path}")
        for row in rows:
            if None in row or None in row.values():
                raise ValueError(f"Malformed row {rows.line_num} in {path}")
            key = normalize(row["id"])
            if key in result or not row["primary"]:
                raise ValueError(f"Duplicate ID or missing category for {key}")
            aliases = row["aliases"].split("|") if row["aliases"] else []
            result[key] = [row["primary"], *aliases]
    return result


def encode(entries):
    out = io.StringIO(newline="")
    writer = csv.writer(out, lineterminator="\n")
    writer.writerow(HEADER)
    for key, tags in entries.items():
        writer.writerow([key, tags[0], "|".join(tags[1:])])
    return out.getvalue().encode("utf-8")


def scan(root):
    """Validate every file before proposing any edits. Preserve source formatting."""
    entries, updates, categories = {}, {}, set()
    total = 0
    root = root.resolve(strict=True)
    paths = sorted((p for p in root.rglob("*") if p.name.casefold() == "ids.txt"),
                   key=lambda p: (p.as_posix().casefold(), p.as_posix()))
    for path in paths:
        if path.resolve() != path or not path.is_file():
            raise ValueError(f"Expected regular file under library root: {path}")
        tag = path.parent.relative_to(root).as_posix()
        if "/" not in tag or "|" in tag:
            raise ValueError(f"Expected Kind/Category/IDs.txt in {root}, got {path}")
        categories.add(tag)
        raw = path.read_bytes()
        text = raw.decode("utf-8-sig")
        newline = "\r\n" if "\r\n" in text else "\n"
        kept = []
        for line_no, line in enumerate(text.splitlines(), 1):
            token = line.strip()
            if not token or token.startswith(("#", "--")) or token == "Tornados":
                kept.append(line)
                continue
            try:
                key = normalize(token)
            except ValueError as err:
                raise ValueError(f"{path}:{line_no}: {err}") from err
            total += 1
            if key not in entries:
                entries[key] = [tag]
                kept.append(line)
            elif tag not in entries[key]:
                entries[key].append(tag)
        if len(kept) < len(text.splitlines()):
            new = newline.join(kept)
            if kept and text.endswith("\n"):
                new += newline
            codec = "utf-8-sig" if raw.startswith(b"\xef\xbb\xbf") else "utf-8"
            updates[path] = (raw, new.encode(codec))
    if not entries:
        raise ValueError("No IDs found. Check the library root.")
    return entries, updates, categories, total


def replace_checked(path, before, after):
    if before == after:
        return
    if path.is_symlink() or (path.read_bytes() if path.exists() else None) != before:
        raise ValueError(f"Changed while indexing: {path}")
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as f:
        tmp = Path(f.name)
        f.write(after)
    try:
        tmp.replace(path)
    finally:
        tmp.unlink(missing_ok=True)


def build(root, catalog, clean=False):
    if catalog.suffix.lower() != ".csv":
        raise ValueError("Use a CSV file for the output")
    entries, updates, categories, total = scan(root)
    before = catalog.read_bytes() if catalog.exists() else None
    if before is not None:
        # Preserve cross-category search after duplicate lines disappear.
        for key, old in read_catalog(catalog).items():
            if key in entries and old[0] == entries[key][0]:
                for tag in old[1:]:
                    if tag in categories and tag not in entries[key]:
                        entries[key].append(tag)
    replace_checked(catalog, before, encode(entries))
    if clean:
        for path, (original, filtered) in updates.items():
            replace_checked(path, original, filtered)
        after, pending, _, _ = scan(root)
        if pending or set(after) != set(entries):
            raise ValueError("Library changed during cleanup. Inspect the files before retrying.")
    return total, len(entries), len(updates)


def select(entries, tag):
    for key, tags in entries.items():
        if any(t.casefold() == tag.casefold() for t in tags):
            yield key, tags


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--catalog", type=Path, default=DEFAULT)
    p.add_argument("--previews", type=Path, help="Local Previews folder containing png/<id>.png")
    cmds = p.add_subparsers(dest="command", required=True)
    make = cmds.add_parser("build", help="Update the catalog from Kind/Category/IDs.txt")
    make.add_argument("root", type=Path)
    make.add_argument("--clean", action="store_true", help="Also remove duplicate lines from the source")
    cmds.add_parser("list", help="Count searchable candidates per category, including aliases")
    search = cmds.add_parser("find", help="Search a specific category, including secondary tags")
    search.add_argument("tag", help="e.g. Textures/Impact")
    search.add_argument("--limit", type=int, default=6)
    search.add_argument("--offset", type=int, default=0)
    by_id = cmds.add_parser("lookup")
    by_id.add_argument("id")
    a = p.parse_args()
    try:
        if a.command == "build":
            total, unique, changed = build(a.root, a.catalog, a.clean)
            action = "removed" if a.clean else "found, source unchanged"
            print(f"{total} entries, {unique} unique, {total-unique} duplicates in {changed} files ({action})")
            return
        entries = read_catalog(a.catalog)
        if a.command == "list":
            print(f"{len(entries)} unique IDs")
            counts = Counter(tag for tags in entries.values() for tag in tags)
            for tag, n in sorted(counts.items()):
                print(f"{tag}\t{n}")
            return
        if a.command == "lookup":
            key = normalize(a.id)
            hits = [(key, entries[key])] if key in entries else []
        else:
            if a.limit < 1 or a.offset < 0:
                p.error("Use a positive limit and nonnegative offset")
            hits = list(select(entries, a.tag))[a.offset:a.offset+a.limit]
        if not hits:
            p.error("No candidates. Check the category, offset or ID.")
        for key, tags in hits:
            result = f"rbxassetid://{key}\t{' | '.join(tags)}"
            if a.previews:
                thumb = a.previews / "png" / (key + ".png")
                result += "\t" + (str(thumb.resolve()) if thumb.is_file() else "no preview")
            print(result)
    except (OSError, ValueError, csv.Error) as exc:
        p.error(str(exc))


if __name__ == "__main__":
    main()
