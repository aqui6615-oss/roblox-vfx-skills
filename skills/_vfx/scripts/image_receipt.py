"""Local receipts for NEW original images. No uploads or authentication here."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re


def receipt(store, owner, image, *, reserve=None, operation=None, verified=None):
    if not re.fullmatch(r"(user|group)-[1-9][0-9]*", owner):
        raise ValueError("Use user-N or group-N with the verified creator's numeric ID")
    digest = sha256(image.read_bytes()).hexdigest()
    folder = store / owner / digest
    if sum(v is not None for v in (reserve, operation, verified)) > 1:
        raise ValueError("Choose only one transition")
    if reserve is not None:
        if reserve not in ("original", "ai"):
            raise ValueError("Only new original artwork or new AI artwork is eligible")
        folder.mkdir(parents=True, exist_ok=True)
        # Atomic reservation shared by abilities and auras. Never submit twice on a timeout.
        with (folder / "source").open("x", encoding="ascii") as f:
            f.write(reserve)
    record = {"owner": owner, "sha256": digest, "state": "unknown"}
    if not (folder / "source").is_file():
        if operation is not None or verified is not None:
            raise ValueError("Missing reservation for this owner and file content")
        return record
    source = (folder / "source").read_text(encoding="ascii")
    if source not in ("original", "ai"):
        raise ValueError("Invalid receipt. Reconcile before using the asset.")
    record.update(state="reserved", source=source)
    if operation is not None:
        if not re.fullmatch(r"operations/[-_a-zA-Z0-9]+", operation):
            raise ValueError("Expected the operation path returned by Roblox")
        with (folder / "operation").open("x", encoding="ascii") as f:
            f.write(operation)
    if (folder / "operation").is_file():
        path = (folder / "operation").read_text(encoding="ascii")
        if not re.fullmatch(r"operations/[-_a-zA-Z0-9]+", path):
            raise ValueError("Incomplete operation receipt")
        record.update(state="pending", operation=path)
    if verified is not None:
        if record["state"] != "pending" or not re.fullmatch("[1-9][0-9]*", verified):
            raise ValueError("Expected a pending operation and verified numeric Image ID")
        with (folder / "image-id").open("x", encoding="ascii") as f:
            f.write(verified)
    if (folder / "image-id").is_file():
        value = (folder / "image-id").read_text(encoding="ascii")
        if record["state"] != "pending" or not re.fullmatch("[1-9][0-9]*", value):
            raise ValueError("Incomplete Image receipt")
        record.update(state="ready", uri="rbxassetid://" + value)
    return record


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("store", type=Path, help="Shared private receipt root for abilities and auras")
    p.add_argument("owner")
    p.add_argument("image", type=Path)
    flag = p.add_mutually_exclusive_group()
    flag.add_argument("--reserve", choices=("original", "ai"), help="Only immediately before authorized upload")
    flag.add_argument("--operation", help="Record returned operations/ID")
    flag.add_argument("--verified", help="Record the approved, tested Image ID")
    args = p.parse_args()
    try:
        print(json.dumps(receipt(**vars(args))))
    except FileExistsError:
        p.error("Receipt already exists. Check it without flags and resume instead of uploading again.")
    except (ValueError, OSError) as e:
        p.error(str(e))


if __name__ == "__main__":
    main()
