# Roblox R6 VFX skills

Four English skills for **Codex** and **Claude Code**. Each presents a design, asks only for missing decisions, then builds, records, compares and refines its work when tools and permissions are available. The default direction is high-contrast anime with variable PC and mobile quality and a reduced-motion option.

| Skill | Example request |
| --- | --- |
| [roblox-vfx-auras](skills/roblox-vfx-auras/SKILL.md) | Make a midnight aura with two orbiting crescents and a quiet four-second loop. |
| [roblox-vfx-abilities](skills/roblox-vfx-abilities/SKILL.md) | Adapt the last visual beat of this clip into an original frost ultimate. |
| [roblox-vfx-cutscenes](skills/roblox-vfx-cutscenes/SKILL.md) | Stage a low-angle reveal and return camera control on skip. |
| [roblox-vfx-animations](skills/roblox-vfx-animations/SKILL.md) | Animate a shoulder-led R6 gesture with a clear hold and contact marker. Give me an editable project folder. |

## Requirements

| Need | Required for |
| --- | --- |
| Python 3.10+ | Installer, catalog tools and tests (standard library only) |
| Codex or Claude Code | Using the skills |
| Roblox Studio with an MCP connection | Optional: building and checking effects in a live place |
| Pillow 9.1+ | Optional local candidate sheets |
| Pillow 9.1+ and FFmpeg | Optional clip comparison and media tests |
| Blender or image tools | Optional: creating missing art, with the user's permission |

## Install or share

Share this repository including `skills/_shared`, `skills/_vfx` and `install.py`. From the unpacked folder, run one command with Python 3.10 or newer. Replace the project path with the root of an existing project. Append `--dry-run` to preview destinations. On Windows `py -3` can replace `python` when configured.

```sh
python install.py both --project "C:/Games/MyProject"
```

Choose `codex`, `claude` or `both`. Use `--user` instead of `--project PATH` only for a personal installation across projects. The installer uses the standard library, performs no downloads and copies resources into independent skill folders for [Codex](https://developers.openai.com/codex/skills/) under `.agents/skills` and [Claude Code](https://code.claude.com/docs/en/skills) under `.claude/skills`. Existing identical installations are skipped. A conflicting installation blocks the batch before writing. Back up a modified skill outside the discovery folder before updating.

Open the target project in a new session. Try `$roblox-vfx-auras` in Codex or `/roblox-vfx-auras` in Claude Code. Natural-language prompts can also activate the skills. For a mixed move start with the main deliverable and coordinate the other tracks on one timeline.

## Layered effects

Before editing, check depth, value contrast, timing and silhouette. For a full anime activation plan five to eight roles across the sequence. Use the [element recipes](skills/_vfx/hybrids.md) to combine borrowed art with the intended motion. The [activation module](skills/_vfx/assets/AnimeImpact.luau) accepts selected static images and an optional bare ring MeshPart. Camera effects, vignette and animation hold require explicit local inputs. See the [example and reduced modes](skills/_vfx/layers.md).

Use `Anime = true` in FireVortex art or Orbit's optional sixth argument for ink backing, a bright core and a fast size peak. FireVortex accepts a partial Palette, separate Core art, Lift for acceleration and Rise for launch. For a continuous sheet choose LoopFPS 12 or 15. Existing calls keep one-shot playback by default.

Auras and abilities share a [guide to volume, color and smooth transitions](skills/_vfx/layers.md). The [FireVortex example](skills/roblox-vfx-abilities/assets/FireVortex.luau) uses rising flame emitters, inward wind, delayed smoke and solid embers. [Orbit](skills/roblox-vfx-auras/assets/Orbit.luau) supports reversing an aura fade in place. [Burst](skills/roblox-vfx-abilities/assets/Burst.luau) fades on interruption. These local ModuleScripts use built-in resources by default. See the skill instructions to substitute verified images.

## VFX library

**Auras and abilities** receive the [ID catalog](skills/_vfx/catalog.csv) and [selection workflow](skills/_vfx/selection.md). Cutscenes and animations handle camera work, poses and cue timing without this catalog. For a mixed request one of the two VFX skills owns all asset choices. Keep each layer only when removing it loses a visible part of the intended motion or story.

The initial snapshot contains 646 textures, 315 flipbooks and 56 meshes. A single row can retain more than one category. The library itself (the `VFX-Library/` folder with its `IDs.txt` lists and preview images) is **local and is not distributed with this repository**, because the assets are not owned by this project. The folder is git-ignored so it cannot be committed by accident, and the installer copies only the skills and the ID catalog. See [Set up the local library](#set-up-the-local-library) to recreate the base library. Reference IDs and thumbnails do not grant permission to use an asset in a particular experience.

### Search and compare

Start with a visual goal for each beat. Auras and abilities inspect live lists first when available. They gather direct candidates and alternatives, compare textures, flipbooks and meshes in context, then retry the missing cue with new choices. FireVortex accepts separate flipbook layouts for flame, smoke and wind. Orbit supports animated wake particles. The selection guide covers visual checks and fallback decisions.

Run from the repository root. Replace `VFX-Library` with the actual library path. Omit `--library VFX-Library` to use only the packaged catalog. The optional sheet needs local previews and Pillow. Keep it in a private take directory.

```sh
python skills/_vfx/scripts/library.py --library VFX-Library list
python skills/_vfx/scripts/library.py --library VFX-Library scout Fire Tornadoes --also Swirl Whirl Smoke --goal "open crown" --sheet ../crown-01.png
python skills/_vfx/scripts/library.py --library VFX-Library scout Fire Tornadoes --also Swirl Whirl Smoke --goal "open crown" --page 2
python skills/_vfx/scripts/library.py scout all --per-tag 1
```

Category names search across families. `--also` adds alternative categories. `--goal` varies the sample order deterministically. The skill judges suitability through previews and Studio tests. Keep the query fixed to page through distinct IDs, or start a new query with `--skip` followed by reviewed IDs. These reads leave the catalog and source lists untouched.

### Inspect or rebuild the catalog

```sh
python skills/_vfx/scripts/library.py list
python skills/_vfx/scripts/library.py --previews "VFX-Library/Previews" find Textures/Impact --limit 3
python skills/_vfx/scripts/library.py build VFX-Library
```

The build updates the CSV only. Add `--clean` to remove repeated ID lines in the source files too. It compares numeric IDs globally, keeps the first occurrence by sorted path and line, and preserves secondary category names as searchable aliases. Rebuild against the existing CSV to retain those aliases. A catalog refresh does not regenerate previews or change installed copies.

### Set up the local library

Follow these steps to get the same base library on a new machine. If you still have `VFX-LibraryV1.zip`, extract it into the repository root so that `VFX-Library/` sits next to `install.py`, then continue at step 4.

1. Create an empty `VFX-Library/` folder in the repository root. It is listed in `.gitignore`.
2. Run `python tools/restore_library_ids.py`. It reads `skills/_vfx/catalog.csv` and writes one `IDs.txt` per category under `Textures/`, `Flipbooks/` and `Meshes/`. It downloads nothing and refuses to overwrite existing files.
3. Optional: add previews. Save one thumbnail per ID as `VFX-Library/Previews/png/<id>.png`, using the numeric ID as the file name. Missing thumbnails are reported as `no preview` and the skills work without them. No script here generates a `Previews/index.html` gallery.
4. Keep category title lines out of the lists, or start them with `#` or `--`. For example, change a legacy `Tornados` heading to `# Tornados`. Any other line that is not an ID makes `build` stop with an error.
5. Check the result with `python skills/_vfx/scripts/library.py build VFX-Library`. It should report 1017 unique IDs (the 13 reported duplicates are IDs listed in a second category) and leave `catalog.csv` unchanged.

Use existing third-party IDs directly. Follow [the ownership and receipt procedure](skills/_vfx/ownership.md) for authorized new original or AI-generated images. No local helper uploads files or stores credentials.

## Tooling and scope

- **R6 only.** The templates are Luau ModuleScripts. Copy or adapt them in an authorized project. The installer only installs skills. It never connects to a game or publishes assets.
- Studio integration needs an available Roblox Studio MCP connection. For a video use Watch. The [nine visual studies](skills/_shared/references.md) include timestamps, cropped tone measurements and original design applications. Reference videos and third-party media are excluded.
- The [comparison tool](skills/_shared/verification.md) uses two local clips, Python, Pillow 9.1+ and FFmpeg. It produces a side-by-side PNG and JSON metrics. Optional Blender or image tools can create missing art with the user's permission.
- [Editable projects](skills/_shared/project.md) include an Eclipse Animator inspection guide and a portable folder builder. Native compatibility requires reopening the saved project in the target plugin. Gameplay, damage and ability networking are outside this pack.

Run `python -B -m unittest discover -s tests` to test installation, catalog coverage, duplicate handling, upload receipts, local links and comparison behavior. The media tests use Pillow and FFmpeg when available.

For the Studio checks, run `python tools/studio_check.py` and execute the generated Luau in Studio's Command Bar or via Studio MCP in a test place. It uses a detached folder and a manual render signal to check all three tiers, cancellation, aura reversals and cleanup. Inspect a real client take separately for rendering, timing and device performance.

## License

The code and documentation in this repository are released under the [MIT License](LICENSE). The licence does not cover Roblox assets. Asset IDs, preview images and any third-party media remain the property of their owners, and listing an ID here grants no permission to use it in a particular experience.
