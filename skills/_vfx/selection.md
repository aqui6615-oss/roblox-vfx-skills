# Search the library before building an aura or ability

## Set a visible goal

Before choosing assets, reduce the brief to one sentence and define what success looks like in motion. For example, the column must rise from a narrow foot, keep an open crown and leave smoke drifting after the fire dies. Present the design first. Resolve only missing decisions. Honor user-locked IDs, explicit original-art requests and source restrictions. Search every open job before committing to a template, built-in texture, procedural substitute or new art.

Map the whole move, including its transitions. For each beat record **required visual job, anchor and direction, pass condition, direct candidates, plausible alternatives**. Keep an optional idea only if it solves a specific problem. Work internally and summarize useful findings for the user. One dominant gesture can take several materials. Preserve empty space around the R6 pose.

| Job and pass condition | Direct searches | Other ways to get there |
| --- | --- | --- |
| Fire rises while the crown stays open | Fire sheets for evolving edges and Tornadoes meshes for the profile | Whirl for a thinner shell, Swirl for rotation, tinted smoke for curling breakup |
| A quiet halo leaves a readable wake through the loop seam | Swirl and Magic-Energy for drifting marks | Whirl for oblique depth, fading Sparks for direction, a rotating static arc for Low |
| A contact pulse travels along the floor without hiding the foot | Ground and Impact for the transient mark | Shock or Shockwaves for side visibility, Star-Flares for a brief center cue |

Treat each row as a set of options. Choose roles and categories anew for each request. For example, if there is no Ice folder, look for glints in Star-Flares, fractures in Impact and cold mist in Smoke.

## Inspect the full inventory

1. Use the most recent library supplied for this project. Check the user-provided path, a project or repository `VFX-Library`, and its sibling. On the owner's machine also check `C:/Games/RobloxStudio/VFX-Library`. If there are ID lists, pass `--library` on each read. It reads the current lists and local previews without rebuilding them. If the lists are invalid, report the problem before relying on an older snapshot. Otherwise, when only this skill is available, omit `--library` to use the [shipped catalog](catalog.csv). Use `--previews PATH` if the Previews folder lives elsewhere.
2. Run [library.py](scripts/library.py) with Python 3.10+ from this document's directory. Run `list` first. Scan all families and categories, including new ones. For each job, search by material **and** by shape, behavior or silhouette. Use category names without a family prefix to include every matching family. Inspect **Flipbooks** alongside **Textures** for changing forms and **Meshes** for depth. Check actual presets only if available. If Python is unavailable, inspect the lists or CSV, including alias columns, and group the candidates manually.
3. Gather distinct direct and alternative options up front. Examine more than the first matching ID. Map the strongest candidates to a primary, a different backup and any complementary layer. Keep technical and visual rejection reasons separate. A folder or successful fetch cannot establish artistic fit.

```sh
python scripts/library.py --library "C:/Games/RobloxStudio/VFX-Library" list
python scripts/library.py --library "C:/Games/RobloxStudio/VFX-Library" scout Fire Tornadoes --also Swirl Whirl Smoke --goal "rising flame, open crown"
python scripts/library.py scout Swirl --also Whirl Magic-Energy --goal "quiet orbital wake"
python scripts/library.py scout Swirl --also Whirl Magic-Energy --goal "quiet orbital wake" --page 2
python scripts/library.py scout Smoke Sparks --also Magic-Energy --skip 123 456
python scripts/library.py scout all --per-tag 1
```

- `scout` matches category names or full tags exactly, ignoring case. Use `--also` for plausible alternatives, `all` for discovery. Each ID appears once per search, under its first requested match, even with aliases. `--goal` varies the sampling order reproducibly. The agent translates the goal into queries and judges the actual artwork. Results carry no quality score.
- Inspect the returned PNG paths, the owner's local gallery or a contact sheet (A direct, B alternative). Append `--sheet PATH.png` with a fresh file in a private take directory outside the repository and skill. Sheets require Pillow 9.1+ and a local Previews/png folder. Omit the option if unavailable. Inspect unfamiliar or faint shapes at full size. Treat a missing thumbnail as unknown. Never import, trace, upload or distribute a thumbnail or contact sheet.
- For more unseen candidates keep the same inputs and increment `--page`. Each page samples up to `--per-tag` IDs per matching tag. When changing queries, restart at page 1 with `--skip` and the actual IDs previously screened for this job. Track IDs across aliases. `find` and `lookup` are for targeted checks. Keep a brief local record of the role, ID, variation, result and next change.

## Audition and combine

Follow [asset ownership](ownership.md). Reuse each existing ID directly. Probe shortlisted IDs with [CheckAsset](assets/CheckAsset.luau) in the intended Studio place, passing a numeric string and family. Reject wrong types. Resolve Decals to the associated Image. Check permissions, actual load and visible output. Keep probes and search out of the runtime. A successful cache fetch does not establish live permissions.

- **Flipbooks**. For evolving fire, smoke, wind, energy, hits and wakes, audition a relevant animated sheet in motion whenever one is available. Verify grid, cell order, empty frames, playback and duration. Check first, peak and last visible frames. For a repeating aura check two loops. Choose the layout from the actual sheet. Compare with a moving static alternative at Low. Never display an entire atlas as one particle.
- **Textures**. Test alpha on dark and bright surfaces, tint, stretch, orientation, seams and how the shape reads at gameplay distance. A static mask can gain motion from a rotating anchor or a changing size sequence.
- **Meshes**. Check pivot, local axes, normals, UVs, scale and silhouette from the side. Test a verified mesh with an animated surface layer when it solves a different job. Keep geometry visual-only.

Build a baseline and save it. Compare it with a distinct alternative at matched framing, timing and scale. Try a hybrid where the candidates complement each other. A thin mesh can define the silhouette, a flipbook can change its edge and a faint texture can show airflow. Mix across folders, recolor and retime freely when the visual cause is clear. Use [layering and transitions](layers.md). For a blend of elements and one shared value ladder, use [mixing elements](hybrids.md). Mute each addition and keep it when its absence loses a specific cue.

## Repeat until the goal holds

1. Check the shape, direction, pose clearance, color hierarchy, timing, fades and Low-tier readability against the goal. Compare equivalent frames and actual motion. Keep the best take so far.
2. If one job fails, preserve the successful layers. Correct a setup issue such as orientation, playback or timing. Replace a poor fit with the next candidate. Add a complementary layer only for a missing cue. Retest the same beat and the combined effect.
3. If direct choices fail, audition the alternatives. If those fail, fetch the next page or search different categories based on the observed failure. For a bulky tornado that hides the actor, look for an open Whirl silhouette or sparse animated Swirl rather than increasing density. For a static-looking aura, compare a dissolving sheet with a moving arc. Continue while there are plausible untested options. Avoid repeating a rejected setup without a concrete change.
4. Finish when the required cues pass, including clean exit and the relevant device checks. If the meaningful options are exhausted, try an original procedural solution or authorized original art for the remaining gap. If access, tooling or an unmet constraint prevents verification, preserve the best version and state what is missing. Never label an untested candidate as verified.

Report chosen IDs and jobs, a meaningful alternative tried, the reason for the final combination, observed test coverage and remaining limits. Respect the original interview and publication boundaries throughout.
