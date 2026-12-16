"""Offline index of Roblox asset references. No network or upload functions."""
import argparse
from collections import Counter
import csv
import json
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


def gallery(entries, previews, out, ids=()):
    """Give every preview equal space. Keep category metadata off the review boards."""
    from PIL import Image, ImageDraw, UnidentifiedImageError
    from tempfile import TemporaryDirectory

    folder = previews / "png"
    if not folder.is_dir():
        raise ValueError("Missing Previews/png. Obtain actual previews before selection.")
    if out.exists():
        raise FileExistsError(out)
    wanted = {normalize(i) for i in ids} if ids else set(entries)
    if not wanted or not wanted.issubset(entries):
        raise ValueError("Choose existing preview IDs")
    cols, rows, cell, gutter = 6, 6, 200, 25
    page_size = cols * rows
    manifest = []
    out.parent.mkdir(exist_ok=True, parents=True)
    with TemporaryDirectory(dir=out.parent) as temp:
        path = Path(temp) / "review"
        path.mkdir()
        for i, key in enumerate(sorted(wanted, key=int)):
            pos = i % page_size
            x, y = (pos % cols)*cell, (pos // cols)*(cell+gutter)
            if pos == 0:
                name = f"board-{i//page_size+1:03}.png"
                board = Image.new("RGB", (cols*cell, rows*(cell+gutter)), "#13131a")
                draw = ImageDraw.Draw(board)
            for a in range(0, cell, 20):
                for b in range(0, cell, 20):
                    fill = "#494950" if (a+b)%40 == 0 else "#797980"
                    draw.rectangle((x+a, y+b, x+a+19, y+b+19), fill=fill)
            record = {"id": key, "board": name, "tile": pos+1, "readable": False}
            try:
                with Image.open(folder / (key + ".png")) as raw:
                    art = raw.convert("RGBA")
                    record["size"] = list(raw.size)
                art.thumbnail((cell-4, cell-4), Image.Resampling.LANCZOS)
                board.paste(art, (x+(cell-art.width)//2, y+(cell-art.height)//2), art)
                record["readable"] = True
            except (UnidentifiedImageError, OSError, ValueError):
                draw.text((x+8, y+cell//2), "NO PREVIEW", fill="white")
            draw.text((x+8, y+cell+5), key, fill="white")
            manifest.append(record)
            if pos == page_size-1 or i+1 == len(wanted):
                board.save(path/name, "PNG")
        if not any(row["readable"] for row in manifest):
            raise ValueError("No readable previews. Do not select by ID.")
        (path/"review.json").write_text(json.dumps(manifest, indent=2)+"\n", encoding="utf-8")
        if out.exists():
            raise FileExistsError(out)
        path.rename(out)
    return manifest


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--catalog", type=Path, default=DEFAULT)
    p.add_argument("--library", type=Path, help="Inspect live ID lists and previews without writing")
    p.add_argument("--previews", type=Path, help="Local Previews directory containing png/<id>.png")
    commands = p.add_subparsers(dest="command", required=True)
    build_cmd = commands.add_parser("build", help="Maintain catalog metadata, separately from review")
    build_cmd.add_argument("root", type=Path)
    build_cmd.add_argument("--clean", action="store_true", help="Also remove duplicate source lines")
    commands.add_parser("list", help="Inventory totals only")
    show = commands.add_parser("gallery", help="Unranked contact sheets, without category filters")
    show.add_argument("--out", type=Path, required=True)
    show.add_argument("--ids", nargs="+", help="IDs shortlisted visually from a previous board")
    commands.add_parser("lookup", help="Confirm technical tags after visual review").add_argument("id")
    a = p.parse_args()
    try:
        if a.command == "build":
            if a.library:
                p.error("--library is read only")
            total, unique, changed = build(a.root, a.catalog, a.clean)
            print(f"{total} entries, {unique} unique, {total-unique} duplicates in {changed} files")
            return
        entries = live_index(a.library, a.catalog)[0] if a.library else read_catalog(a.catalog)
        previews = a.previews or (a.library / "Previews" if a.library else None)
        if a.command == "list":
            print(f"{len(entries)} unique IDs")
            print(dict(Counter(tags[0].split('/')[0] for tags in entries.values())))
            if previews:
                count = sum((previews/'png'/(key+'.png')).is_file() for key in entries)
                print(f"{count} preview files, {len(entries)-count} missing")
        elif a.command == "gallery":
            if not previews:
                p.error("Use --library or --previews. CSV metadata cannot replace thumbnails.")
            data = gallery(entries, previews, a.out, a.ids)
            print(f"{sum(row['readable'] for row in data)} of {len(data)} previews readable")
            print(a.out / "review.json")
        else:
            key = normalize(a.id)
            if key not in entries:
                p.error("Unknown ID")
            print(f"rbxassetid://{key}\t{' | '.join(entries[key])}")
    except (OSError, ImportError, ValueError, csv.Error) as err:
        p.error(str(err))


if __name__ == "__main__":
    main()
