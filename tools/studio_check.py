"""Print the detached Luau integration check for Studio's Command Bar or execute_luau."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def generate():
    modules = []
    impact = ROOT / "skills/_vfx/assets/AnimeImpact.luau"
    modules.append(f"local AnimeImpact = (function()\n{impact.read_text(encoding='utf-8')}\nend)()")
    for skill, name in (("abilities", "FireVortex"), ("abilities", "Burst"), ("auras", "Orbit")):
        path = ROOT / "skills" / f"roblox-vfx-{skill}" / "assets" / f"{name}.luau"
        modules.append(f"local {name} = (function()\n{path.read_text(encoding='utf-8')}\nend)()")
    harness = (ROOT / "tests/studio_effects.luau").read_text(encoding="utf-8")
    return harness.replace("-- INSERT MODULES", "\n".join(modules))


if __name__ == "__main__":
    print(generate())
