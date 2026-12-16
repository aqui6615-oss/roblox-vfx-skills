"""Emit the isolated numerical and lifecycle checks for a Studio Luau session."""
import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def generate():
    modules = []
    folder = ROOT / "skills/_shared"
    for path in [*sorted((folder / "runtime").glob("*.luau")), folder/"assets"/"EditableProject.luau"]:
        modules.append(f"local {path.stem} = (function()\n{path.read_text(encoding='utf-8')}\nend)()")
    harness = (ROOT / "tests/runtime.luau").read_text(encoding="utf-8")
    return "\n".join([*modules, harness])


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--lune", action="store_true", help="Use stand-ins for local Luau data tests")
    args = cli.parse_args()
    if args.lune:
        print((ROOT / "tests/lune.luau").read_text(encoding="utf-8"))
        print("local function run()")
        print(generate())
        print("end\nfor _, result in run() do print(result) end")
    else:
        print(generate())
