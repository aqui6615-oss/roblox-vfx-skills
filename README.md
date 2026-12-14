# Roblox R6 VFX skills

Four English skills for **Codex** and **Claude Code**. Each presents a design, asks only for missing decisions, then builds, records, compares and refines its work when tools and permissions are available. The default direction is high-contrast anime with variable PC and mobile quality and a reduced-motion option.

| Skill | Example request |
| --- | --- |
| [roblox-vfx-auras](skills/roblox-vfx-auras/SKILL.md) | Make a midnight aura with two orbiting crescents and a quiet four-second loop. |
| [roblox-vfx-abilities](skills/roblox-vfx-abilities/SKILL.md) | Adapt the last visual beat of this clip into an original frost ultimate. |
| [roblox-vfx-cutscenes](skills/roblox-vfx-cutscenes/SKILL.md) | Stage a low-angle reveal and return camera control on skip. |
| [roblox-vfx-animations](skills/roblox-vfx-animations/SKILL.md) | Animate a shoulder-led R6 gesture with a clear hold and contact marker. Give me an editable project folder. |

## Install or share

Share this repository including `skills/_shared`, `skills/_vfx` and `install.py`. From the unpacked folder, run one command with Python 3.10 or newer. Replace the project path with the root of an existing project. Append `--dry-run` to preview destinations. On Windows `py -3` can replace `python` when configured.

```sh
python install.py both --project "C:/Games/MyProject"
```

Choose `codex`, `claude` or `both`. Use `--user` instead of `--project PATH` only for a personal installation across projects. The installer uses the standard library, performs no downloads and copies resources into independent skill folders for [Codex](https://developers.openai.com/codex/skills/) under `.agents/skills` and [Claude Code](https://code.claude.com/docs/en/skills) under `.claude/skills`. Existing identical installations are skipped. A conflicting installation blocks the batch before writing. Back up a modified skill outside the discovery folder before updating.

Open the target project in a new session. Try `$roblox-vfx-auras` in Codex or `/roblox-vfx-auras` in Claude Code. Natural-language prompts can also activate the skills. For a mixed move start with the main deliverable and coordinate the other tracks on one timeline.

## VFX library

**Auras and abilities** receive the [ID catalog](skills/_vfx/catalog.csv) and [selection workflow](skills/_vfx/selection.md). Cutscenes and animations handle camera work, poses and cue timing without this catalog. For a mixed request one of the two VFX skills owns all asset choices. Keep each layer only when removing it loses a visible part of the intended motion or story.

The initial snapshot contains 646 textures, 315 flipbooks and 56 meshes. A single row can retain more than one category. The owner's optional local `VFX-Library/Previews/index.html` gallery is a separate snapshot. It can be searched offline. No preview images are included in the installer. Reference IDs and thumbnails do not grant permission to use an asset in a particular experience.

Run these commands from the repository root to list categories, inspect candidates or refresh the CSV from the current `Kind/Category/IDs.txt` files.

```sh
python skills/_vfx/scripts/library.py list
python skills/_vfx/scripts/library.py --previews "../VFX-Library/Previews" find Textures/Impact --limit 3
python skills/_vfx/scripts/library.py build "../VFX-Library"
```

The build updates the CSV only. Add `--clean` to remove repeated ID lines in the source files too. It compares numeric IDs globally, keeps the first occurrence by sorted path and line, and preserves secondary category names as searchable aliases. Rebuild against the existing CSV to retain those aliases. A catalog refresh does not regenerate previews or change installed copies.

Use existing third-party IDs directly. Follow [the ownership and receipt procedure](skills/_vfx/ownership.md) for authorized new original or AI-generated images. No local helper uploads files or stores credentials.

## Tooling and scope

- **R6 only.** The templates are Luau ModuleScripts. Copy or adapt them in an authorized project. The installer only installs skills. It never connects to a game or publishes assets.
- Studio integration needs an available Roblox Studio MCP connection. For a video use Watch. The [nine visual studies](skills/_shared/references.md) include timestamps, cropped tone measurements and original design applications. Reference videos and third-party media are excluded.
- The [comparison tool](skills/_shared/verification.md) uses two local clips, Python, Pillow 9.1+ and FFmpeg. It produces a side-by-side PNG and JSON metrics. Optional Blender or image tools can create missing art with the user's permission.
- [Editable projects](skills/_shared/project.md) include an Eclipse Animator inspection guide and a portable folder builder. Native compatibility requires reopening the saved project in the target plugin. Gameplay, damage and ability networking are outside this pack.

Run `python -B -m unittest discover -s tests` to test installation, catalog coverage, duplicate handling, upload receipts, local links and comparison behavior. The media tests use Pillow and FFmpeg when available.
