---
name: roblox-vfx-abilities
description: "Create Roblox R6 ability VFX for casts, ultimates, tornadoes, particle bursts, dashes, beams and elemental kits, or retime and recolor a move from video. Use for the finite visual sequence from anticipation through impact and recovery. Excludes gameplay and combat logic."
---

# R6 ability direction

Read [the production workflow](../_shared/workflow.md) first. Present the design in the user's language, then interview only for missing decisions. Build, capture, compare, correct and retest before presenting the result. Stay with R6, PC and mobile, and visual work only. For a combined request, coordinate the other tracks on the same timeline without repeating the interview.

Read [the library search and comparison workflow](../_vfx/selection.md) first. Define a visible goal for each beat. Before building, inventory the current library and run `scout` for every open job, including transitions. Find direct matches and alternatives across flipbooks, textures and meshes. Audition changing forms in motion, try complementary combinations and search again for any failed cue. Use the [catalog](../_vfx/catalog.csv) when live lists are unavailable. Reuse existing IDs directly and follow [the upload rules](../_vfx/ownership.md) for original images.

## Design first

Before editing, check the four [flatness symptoms and impact layers](../_vfx/layers.md). Plan five to eight distinct roles across a full anime cast. Separate a dark backing, saturated mass and small pale core even on Low. For borrowed shapes, mixed elements or a missing category, use [hybrid recipes](../_vfx/hybrids.md). Name the dominant element and up to two modifiers. Confirm the result at thumbnail size and in grayscale.

Describe the starting silhouette, stored energy, travel direction, contact shape, dominant impact frame, decay and what must survive on Low. Explain what each layer communicates, when it starts and ends and why it belongs to this move. Read [03, 06 and 09](../_shared/references.md) for embers, cold formation and vortex breakup. For mixed shots use [01](../_shared/references.md) to relate a graphic hit to the camera.

Then resolve missing origin, endpoint, charge duration, target scale, animation markers or preview hook. Ask about the actual interval when a video shows several moves. If the charge is user-held, loop only the anticipation. Release from the current intensity and cap residue. Keep a cosmetic endpoint separate from targeting logic.

## Choose the medium

Read [layering and transitions](../_vfx/layers.md) before building. For a volumetric cast, start with ParticleEmitters on named Attachments and visible Part or MeshPart details that establish depth. Reserve Beams for directional strokes. An invisible host alone adds no visible volume. Plan the intake, flow, color change and dissipation in the design. A precise line attack may only need a stroke and a contact cue.

## Choreograph a finite effect

Build the primary motion first. If it already explains both direction and contact, skip extra impact rings. Ground dust needs ground contact. Add a secondary element only when an explicit interaction or reference beat motivates it. Use one cast token and a timeline keyed to existing markers or elapsed seconds. Avoid competing timers. Cancel pending accents if the cast ends. A low frame rate can cross multiple events in a single step. Fire a crossed essential cue once, discard stale decorative events and sample sustained effects at their current age. The following original timings are adjustable.

| Design | Preparation and hold | Release, impact and tail |
| --- | --- | --- |
| **Glacier Fan** | 0–0.32 s draw blue slivers inward from two heights. Hold their tips apart at 0.32–0.43. | At 0.43 flare three asymmetrical pale spokes. At 0.50 push a low ring past the tips. Raise solid faceted pieces in two waves at 0.56 and 0.71. Fade frozen haze by 1.30. |
| **Cinder Column** | From 0–0.21 s draw air inward around a hot foot. Lift flame bands from 0.16–0.83 s. | Smoke trails the crown from 0.52 s. Cinders climb through amber and scarlet contours. Fade from 1.55–1.87 s, then let the last smoke escape. |
| **Ion Thread** | 0–0.23 s contract two broken rings into one bright point. Hold 0.08 s. | At 0.31 connect two verified attachments with a thin pale core and forked outer strokes. Reveal the endpoint a beat later. Break into dotted residuals by 0.65. |

For a rising fire tornado, compare the selected fire, inflow, silhouette and exhaust candidates before adapting [FireVortex](assets/FireVortex.luau) as a local ModuleScript. Sample a grounded world frame at the cast marker. Wind feeds the foot, delayed smoke shows exhaust and solid wedges show depth. Compare the contour with an open rotating mesh if depth is unclear. Mute both contours to check that fire still reads as a column.

```luau
-- Supply the verified winners for this take. Leave a static image's layout nil.
local art = {
    Anime = true, Palette = palette, Lift = 6, Rise = 1,
    Flame = flameUri, Grid = flameLayout,
    Core = coreUri, CoreGrid = coreLayout,
    Smoke = smokeUri, SmokeGrid = smokeLayout,
    Wind = windUri, WindGrid = windLayout,
}
local cancel = FireVortex(contactFrame, "Medium", art)
-- On interruption call cancel() once. Normal completion releases itself.
```

The template keeps the original fire settings when no style is supplied. Use `Anime = true` for the ink backing and hot core. Supply a partial Color3 palette with Pale, Mid, Deep, Ash, Smoke and Wind. Core inherits the body image and grid unless given its own image. Each animated slot uses OneShot by default. For seamless anime sheets set `LoopFPS` for the body and `CoreLoopFPS` for the core independently to 12 or 15. Compare with static substitutes on Low. Built-in images are preview fallbacks. The template runs on elapsed client seconds. For variable-speed tracks, synchronize particle simulation and the layer clock together.

For a full release, coordinate [AnimeImpact](../_vfx/assets/AnimeImpact.luau) with the body using the [activation example](../_vfx/layers.md). Put the impact on the actual contact beat. Avoid stacking a second flash over the same cue.

Use [Burst](assets/Burst.luau) as a local impact accent. Call `local cancel = Burst(contactFrame, "Medium", Color3.fromRGB(121, 213, 255))`. Its plane follows the supplied CFrame's local X and Y axes. Turn that plane toward the viewer or onto the floor as appropriate. `cancel()` fades from the current sample over 0.14 s, even with a paused clock. Author the lead-in and tail around the actual move. Use a registered animation marker or an authorized preview call to start the effect. Avoid binding a permanent key.

Low retains the primary path and essential timing. Increase fidelity before adding layers. Keep all tracks on the same clock. For recolors keep the source ID and value order, adjusting tint in Studio.

## Review

Scrub the first emission, peak, stop, final live particle and empty frame. Cancel during the rise and watch for a jump to full brightness or a clipped tail. Mute each secondary at its assigned beat. Remove any layer that contributes no distinct information. Check charge cancellation, release while moving, different camera distances, overlapping casts and replay before a prior tail expires. Observe from the player and a side view. Verify the core is legible without bloom and that the final frame returns to a clean field. Use [the verification procedure](../_shared/verification.md) for evidence and [the editable folder](../_shared/project.md) only when requested.
