"""Validate a production record and flag repeated structures across this project's takes.

All paths reference evidence inside the take. This checks integrity and numerical
constraints. People and visual inspection establish artistic merit and provenance.
"""
import argparse
import json
import math
from pathlib import Path
import re
import unicodedata


def require(ok, message):
    if not ok:
        raise ValueError(message)


def fields(obj, names):
    for name in names.split():
        require(isinstance(obj.get(name), str) and obj[name].strip(), f"Missing {name}")


def normalized(value):
    text = unicodedata.normalize("NFKD", value.casefold())
    return " ".join(re.findall(r"[^\W_]+", "".join(c for c in text if not unicodedata.combining(c))))


def read(path):
    with path.open(encoding="utf-8-sig") as f:
        data = json.load(f)
    require(isinstance(data, dict), f"Invalid record at {path}")
    return data


def number(x):
    return type(x) in (int, float) and math.isfinite(x) and x >= 0


def timing(row, impact):
    fields(row, "timeline")
    if not impact:
        fields(row, "noImpactReason")
        return
    pre, hit = row.get("anticipation"), row.get("impact")
    require(number(pre) and number(hit) and hit > 0 and 3-1e-8 <= pre/hit <= 4+1e-8,
            "Anticipation must span 3 to 4 impact durations")
    frames, fps = row.get("impactFrames"), row.get("fps")
    require(type(frames) is int and 1 <= frames <= 3, "Expected 1 to 3 authored impact frames")
    require(number(fps) and fps > 0 and frames/fps <= hit + 1e-8, "Frame count exceeds impact interval")


def inspect_record(take, through):
    require(1 <= through <= 8, "Choose stage 1 to 8")
    take = take.resolve(strict=True)
    rows = read(take/"production.json")["steps"]
    require(isinstance(rows, list) and through <= len(rows) <= 8, "Missing ordered steps")
    require(all(isinstance(r, dict) and r.get("step") == i for i, r in enumerate(rows, 1)),
            "Record steps in order")

    def evidence(item, image=False):
        require(isinstance(item, str) and item, "Supply an evidence path")
        path = (take/item).resolve(strict=True)
        require(path.is_relative_to(take) and path.is_file() and path.stat().st_size > 0,
                f"Expected local evidence file {item}")
        if image:
            from PIL import Image
            with Image.open(path) as im:
                im.verify()
        return path

    idea = rows[0]
    fields(idea, "name fantasy theme emotion silhouette core body edge signature structure")
    tracks = idea.get("tracks")
    require(isinstance(tracks, list) and tracks and set(tracks) <=
            {"abilities", "auras", "animations", "cutscenes"}, "Identify the participating tracks")
    for flag in ("editable", "hasImpact"):
        require(type(idea.get(flag)) is bool, "Set " + flag)
    require("abilities" not in tracks or idea["hasImpact"], "An ability needs a timed impact")
    require(normalized(idea["signature"]) and normalized(idea["structure"]), "Empty design signature")
    require(len({normalized(idea[k]) for k in ("core", "body", "edge")}) == 3, "Separate the three values")
    for other in sorted(take.parent.glob("*/production.json")):
        if other.parent.resolve() == take:
            continue
        prev = read(other)["steps"][0]
        fields(prev, "name signature structure")
        for key in ("signature", "structure"):
            require(normalized(idea[key]) != normalized(prev[key]),
                    f"Repeated {key} from {prev['name']}. Redesign from step 1.")

    if through >= 2:
        art = evidence(rows[1]["art"], True)
        if rows[1].get("sheet"):
            require(art != evidence(rows[1]["sheet"], True), "Use a distinct keyframe sheet")
            n = rows[1].get("frames")
            require(type(n) is int and 4 <= n <= 6, "Expected 4 to 6 key poses")
        else:
            fields(rows[1], "sheetUnavailable")
    if through >= 3:
        evidence(rows[2]["layers"])
    if through >= 4:
        timing(rows[3], idea["hasImpact"])
        evidence(rows[3]["timeline"])
    if through >= 5:
        evidence(rows[4]["choices"])
        fields(rows[4], "visualReview")
        if "abilities" in tracks or "auras" in tracks:
            fields(rows[4], "boards")
    if through >= 6:
        path = evidence(rows[5]["code"])
        require(path.suffix in {".luau", ".lua"}, "Supply the original Luau source")
        fields(rows[5], "clock")
    if through >= 7:
        comparison = rows[6]
        evidence(comparison["comparison"])
        capture = evidence(comparison["capture"], True)
        require(capture != art and capture.read_bytes() != art.read_bytes(), "Supply an independent render")
        fields(comparison, "differences corrections")
        require(comparison.get("matched") is True, "Continue the visual comparison")
    if through == 8:
        final = rows[7]
        evidence(final["performance"])
        evidence(final["mobileEvidence"])
        fields(final, "mobileDevice clockTest budgetCheck historyReview")
        for name in ("mobilePassed", "clockPassed", "unique", "finalMatch"):
            require(final.get(name) is True, "Review pending for " + name)
        sentences = final.get("distinct")
        require(isinstance(sentences, list) and len(sentences) == 3
                and all(isinstance(s, str) and s.strip() for s in sentences)
                and len(set(map(normalized, sentences))) == 3, "Supply three distinct sentences")
        if idea["editable"]:
            evidence(final["pluginEvidence"])
            fields(final, "pluginVersion")
            require(final.get("pluginReopened") is True, "Reopen in the actual editor")
    return idea["name"]


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("take", type=Path)
    p.add_argument("--through", required=True, type=int, choices=range(1,9))
    a = p.parse_args()
    try:
        name = inspect_record(a.take, a.through)
    except (KeyError, TypeError, IndexError, AttributeError, OSError, ValueError, ImportError) as e:
        p.error(f"Unverified step or evidence: {e}")
    print(f"{name} | evidence consistent through step {a.through}. Visual sign-off still required.")


if __name__ == "__main__":
    main()
