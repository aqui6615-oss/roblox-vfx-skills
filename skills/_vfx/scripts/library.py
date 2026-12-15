"""Offline index of Roblox asset references. No network or upload functions."""
import argparse
from collections import Counter
import csv
import hashlib
import io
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
            if not token or token.startswith(("#", "--")):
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


def live_index(root, catalog):
    entries, updates, categories, total = scan(root)
    if catalog.exists():
        # Preserve cross-category search after duplicate lines disappear.
        for key, old in read_catalog(catalog).items():
            if key in entries and old[0] == entries[key][0]:
                for tag in old[1:]:
                    if tag in categories and tag not in entries[key]:
                        entries[key].append(tag)
    return entries, updates, total


def build(root, catalog, clean=False):
    if catalog.suffix.lower() != ".csv":
        raise ValueError("Use a CSV file for the output")
    before = catalog.read_bytes() if catalog.exists() else None
    entries, updates, total = live_index(root, catalog)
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


def scout(entries, targets, also=(), *, goal="", skip=(), page=1, per_tag=3):
    """Sample each matching category. The goal varies ordering, never scores art."""
    if page < 1 or per_tag < 1:
        raise ValueError("Use a positive page and per-tag count")
    tags = sorted({t for values in entries.values() for t in values}, key=str.casefold)
    groups, missing = {}, []
    for kind, names in (("direct", targets), ("alternative", also)):
        for name in names:
            term = name.casefold()
            matches = [t for t in tags if term in ("all", t.casefold(), t.split("/", 1)[-1].casefold())]
            if not matches:
                missing.append(name)
            for tag in matches:
                groups.setdefault(tag, (kind, []))
    if not groups:
        raise ValueError("No matching categories. Run list and try another shape or motion.")
    # Assign each ID to its earliest requested match BEFORE slicing, including aliases.
    excluded = {normalize(k) for k in skip}
    for key, values in entries.items():
        if key not in excluded:
            for tag, (_, pool) in groups.items():
                if tag in values:
                    pool.append(key)
                    break
    start = (page - 1) * per_tag
    rows, remaining = [], 0
    for tag, (kind, pool) in groups.items():
        pool.sort(key=lambda k: hashlib.sha256(f"{goal}/{k}".encode()).digest())
        rows.extend((kind, tag, k) for k in pool[start:start + per_tag])
        remaining += max(0, len(pool) - start - per_tag)
    return rows, remaining, missing


def sheet(rows, previews, path):
    """Lay out local thumbnails for visual review. Leave the source files untouched."""
    try:
        from PIL import Image, ImageDraw
    except ImportError as exc:
        raise ValueError("Use --sheet with Pillow 9.1+ or omit it to inspect individual previews") from exc
    if not previews or not (previews / "png").is_dir():
        raise ValueError("Use --library or --previews with a local Previews/png folder")
    if path.suffix.lower() != ".png" or len(rows) > 100:
        raise ValueError("Choose a fresh .png and at most 100 candidates per sheet")
    cols = min(5, len(rows))
    w, h = 196, 218
    board = Image.new("RGB", (cols*w, ((len(rows)+cols-1)//cols)*h), "#171923")
    draw = ImageDraw.Draw(board)
    for i, (kind, tag, key) in enumerate(rows):
        x, y = (i % cols)*w, (i // cols)*h
        draw.rectangle((x+4, y+4, x+w-4, y+174), fill="#363845")
        try:
            with Image.open(previews / "png" / (key + ".png")) as raw:
                im = raw.convert("RGBA")
                im.thumbnail((w-10, 168), Image.Resampling.LANCZOS)
                board.paste(im, (x+(w-im.width)//2, y+5+(168-im.height)//2), im)
        except (OSError, ValueError):
            draw.text((x+12, y+80), "No readable preview", fill="white")
        color = "#86eaca" if kind == "direct" else "#ffca81"
        label = tag.encode("ascii", "replace").decode()[:27]
        draw.text((x+6, y+179), ("A " if kind == "direct" else "B ") + label, fill=color)
        draw.text((x+6, y+195), key, fill="white")
    with path.open("xb") as out:
        board.save(out, format="PNG")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--catalog", type=Path, default=DEFAULT)
    p.add_argument("--library", type=Path, help="Read live Kind/Category/IDs.txt and Previews without writing")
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
    batch = cmds.add_parser("scout", help="Compare direct and alternative categories across asset families")
    batch.add_argument("targets", nargs="+", help="Category names such as Fire, full tags or all")
    batch.add_argument("--also", nargs="+", default=[], help="Alternative category names or tags")
    batch.add_argument("--goal", default="", help="Stable sampling seed for this visual goal")
    batch.add_argument("--skip", nargs="+", default=[], help="Previously reviewed IDs for this job")
    batch.add_argument("--page", type=int, default=1)
    batch.add_argument("--per-tag", type=int, default=3)
    batch.add_argument("--sheet", type=Path, help="New local PNG comparison sheet (requires Pillow)")
    by_id = cmds.add_parser("lookup")
    by_id.add_argument("id")
    a = p.parse_args()
    try:
        if a.library and a.command == "build":
            p.error("--library is read-only. Use build ROOT separately.")
        if a.command == "build":
            total, unique, changed = build(a.root, a.catalog, a.clean)
            action = "removed" if a.clean else "found, source unchanged"
            print(f"{total} entries, {unique} unique, {total-unique} duplicates in {changed} files ({action})")
            return
        if a.library:
            entries, _, _ = live_index(a.library, a.catalog)
            a.previews = a.previews or a.library / "Previews"
        else:
            entries = read_catalog(a.catalog)
        if a.command == "list":
            print(f"{len(entries)} unique IDs")
            counts = Counter(tag for tags in entries.values() for tag in tags)
            for tag, n in sorted(counts.items()):
                print(f"{tag}\t{n}")
            return
        if a.command == "scout":
            rows, left, missing = scout(entries, a.targets, a.also, goal=a.goal, skip=a.skip,
                                        page=a.page, per_tag=a.per_tag)
            if missing:
                print("Unmatched categories: " + ", ".join(missing))
            print(f"Page {a.page}: {len(rows)} candidates, {left} remaining for this search")
            if not rows:
                print("Exhausted. Change categories or reassess the role.")
                return
            for kind, tag, key in rows:
                info = f"{kind}\t{tag}\trbxassetid://{key}\t{' | '.join(entries[key])}"
                if a.previews:
                    thumb = a.previews / "png" / (key + ".png")
                    info += "\t" + (str(thumb.resolve()) if thumb.is_file() else "no preview")
                print(info)
            if a.sheet:
                sheet(rows, a.previews, a.sheet)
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
