# Choosing Roblox VFX for an ability or aura

## Start with a job

Write the intended read in one sentence. Identify **one dominant gesture per beat** and the shape or empty space that must remain legible. Show the user how the proposed layers work together in the initial design. Ask later only about unresolved art direction, ownership or integration. For depth, use [layering and transitions](layers.md) to assign volume, flow and edge separately. A pause with no effect can protect the next beat.

Before committing a layer, state its cue, task, anchor, direction, end condition and observable contribution. Keep a small working table for a complex move. An entry such as “add sparks for detail” fails. “At contact, three sparks leave along the travel vector for 0.12 s so the viewer can tell which way the cast went after the beam vanishes” can be tested.

| Beat | Intended read | Candidate and placement | Test with the layer muted |
| --- | --- | --- | --- |
| Gather | Energy contracts toward the hand | One inward `Textures/Swirl` at the wrist until release | Is the charge direction already clear from the pose? |
| Release | The eye travels from wrist to endpoint | A tapered `Textures/Beams` strip between two anchors | Does the path disappear midway? |
| Contact | The ground receives the cast | One `Meshes/Shockwaves` ring aligned to the sampled ground normal, expanding after contact | Does the endpoint lose its depth cue? |
| Recovery | The gesture is over | Negative space and the return pose | Avoid filling a useful silence. |

This example only applies to a grounded energy cast. A hovering aura can use an orbiting solid and a drifting particle wake to show local motion against the world. Omit contact dust in midair. Mix elements only when the prompt, physical interaction or narrative links them, for example vapor where heat meets ice. Decide which element leads, what causes the transition and exactly when the second element leaves. Never combine effects because their folders are adjacent, because the assets are available, or because High quality is selected.

## Find a suitable reference

Honor IDs and constraints supplied for the current request first. If the user says “my library”, use this index. If they restrict the selection to a specific missing list, request it after presenting the design. If they request a new original image, create it for that purpose and follow the upload workflow. Do not substitute a library image.

The [catalog](catalog.csv) stores each numeric ID once. `primary` follows deterministic file order. `aliases` retains other source categories separated by `|`. These tags describe the user's filing choices. An alias neither adds another asset nor establishes that two layers belong together.

Run [library.py](scripts/library.py) relative to this document using Python 3.10+ or inspect matching CSV rows directly. Read the current categories before choosing. Use `--offset` to inspect another page. Results are in filing order, never ranked by quality.

```sh
python scripts/library.py list
python scripts/library.py find Meshes/Shockwaves --limit 4
python scripts/library.py --previews "C:/Games/RobloxStudio/VFX-Library/Previews" find Flipbooks/Fire --limit 4
python scripts/library.py lookup rbxassetid://3454554153
```

When available, use the owner's local `VFX-Library/Previews/index.html` or inspect `Previews/png/<id>.png` side by side. The installer distributes IDs only. If the library has moved, use the supplied location or a sibling `VFX-Library` next to the source repository. In a different environment inspect candidates in Studio. A thumbnail is a selection aid. Never import, republish, trace or substitute a preview as source art.

- **Textures** supply static marks. Consider Beams for directional strokes, Ground for footprints, Impact for a brief contact shape, Swirl for rotation, Star-Flares for a focal point and Sparks for direction. Inspect the actual mark. For a beam check stretch, seam, orientation and alpha. For smoke check that the silhouette can clear the pose.
- **Flipbooks** supply changing shapes. Verify sheet dimensions, cell order, empty cells, playback duration and frame rate in Studio. Do not infer a grid from the category. Test the first and final visible frames. If the grid is uncertain, choose a verified static fallback or a procedural contour.
- **Meshes** supply volume. Check pivot, scale, local axes, UVs, normals and side view. Shock, Shockwaves, Tornadoes and Whirl are separate searches. Keep geometry visual-only and exclude it from collisions and queries.
- **Presets** are available only when actual presets are present. Never fabricate library categories, permissions, IDs or missing textures.

Compare a small shortlist at matched scale, color and timing. Reject candidates that fight the main direction, cover the face or repeat another layer's job. Treat identical thumbnails as alternatives. Where the medium is open, try a clean procedural contour for a missing simple shape. If the user requests an original texture, follow that direction.

## Use and verify the chosen ID

Follow [asset ownership and uploads](ownership.md) before any permanent action. For an existing reference, use the actual Roblox ID directly. Pass a string and the family to [CheckAsset](assets/CheckAsset.luau) in Studio, for example `CheckAsset("5926607194", "Meshes")`. It probes the selected resource on a detached instance and never uploads. Use the helper for a shortlist during authoring. Keep the whole catalog and the probe out of client startup.

Require the correct type, successful load and a visible test in the target experience. Treat `wrong-type` as a rejection and `resolve-linked-image` as a request to resolve the associated Image. A missing metadata result or ambiguous fetch needs manual verification. A successful Studio cache fetch does not establish live permissions.

Run one pass with the primary gesture alone. Add secondary layers individually. Mute each one at the intended camera distance and on a narrow mobile frame. If its assigned information survives, remove or merge it. If a secondary masks a primary, retime, reposition or simplify it. Low preserves meaning. Medium and High may refine an existing job without inventing new beats. Deliver the selected IDs, their tasks, verification status and any unresolved access issues.
