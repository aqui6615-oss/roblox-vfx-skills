---
name: roblox-vfx-abilities
description: "Create Roblox R6 ability VFX for casts, ultimates, bursts, dashes, beams and elemental kits, or retime and recolor a move from video. Use for the finite visual sequence from anticipation through impact and recovery. Excludes gameplay and combat logic."
---

# R6 ability direction

Read [the production workflow](../_shared/workflow.md) first. Present the design in the user's language, then interview only for missing decisions. Build, capture, compare, correct and retest before presenting the result. Stay with R6, PC and mobile, and visual work only. For a combined request, coordinate the other tracks on the same timeline without repeating the interview.

Read [asset selection and ownership](../_vfx/selection.md) before planning the layers. Use [the ID catalog](../_vfx/catalog.csv) for a specific job. Reuse an existing ID directly. Follow [the upload rules](../_vfx/ownership.md) for new original images only.

## Design first

Describe the starting silhouette, stored energy, travel direction, contact shape, dominant impact frame, decay and what must survive on Low. Explain what each layer communicates, when it starts and ends and why it belongs to this move. Read [03, 06 and 09](../_shared/references.md) for embers, cold formation and vortex breakup. For mixed shots use [01](../_shared/references.md) to relate a graphic hit to the camera.

Then resolve missing origin, endpoint, charge duration, target scale, animation markers or preview hook. Ask about the actual interval when a video shows several moves. If the charge is user-held, loop only the anticipation. Release from the current intensity and cap residue. Keep a cosmetic endpoint separate from targeting logic.

## Choreograph a finite effect

Build the primary motion first. If it already explains both direction and contact, skip extra impact rings. Ground dust needs ground contact. Add a secondary element only when an explicit interaction or reference beat motivates it. Use one cast token and a timeline keyed to existing markers or elapsed seconds. Avoid competing timers. Cancel pending accents if the cast ends. A low frame rate can cross multiple events in a single step. Fire a crossed essential cue once, discard stale decorative events and sample sustained effects at their current age. The following original timings are adjustable.

| Design | Preparation and hold | Release, impact and tail |
| --- | --- | --- |
| **Glacier Fan** | 0–0.32 s draw blue slivers inward from two heights. Hold their tips apart at 0.32–0.43. | At 0.43 flare three asymmetrical pale spokes. At 0.50 push a low ring past the tips. Raise solid faceted pieces in two waves at 0.56 and 0.71. Fade frozen haze by 1.30. |
| **Cinder Column** | 0–0.36 s trace a red oval and gather sparks toward its back edge. Pause until 0.46. | Cross two widening tapered helices over 0.46–0.86. Give the nearer edge a dark red border. Drop the hot fill at 0.94, let strips unwind through 1.20 and let embers cool by 1.60. |
| **Ion Thread** | 0–0.23 s contract two broken rings into one bright point. Hold 0.08 s. | At 0.31 connect two verified attachments with a thin pale core and forked outer strokes. Reveal the endpoint a beat later. Break into dotted residuals by 0.65. |

Use [Burst](assets/Burst.luau) as a local impact accent. Call `local cancel = Burst(contactFrame, "Medium", Color3.fromRGB(121, 213, 255))`. Its plane follows the supplied CFrame's local X and Y axes. Turn that plane toward the viewer or onto the floor as appropriate. `cancel()` ends it early. Author the lead-in and tail around the actual move. Use a registered animation marker or an authorized preview call to start the effect. Avoid binding a permanent key.

Start with one readable path. Add another only to resolve an ambiguity such as travel direction, separation from the floor or the instant of contact. Low retains the primary path and essential timing. Increase fidelity before adding layers. Keep all tracks on the same clock. For recolors keep the source ID and value order, adjusting tint in Studio.

## Review

Mute each secondary at its assigned beat. Remove any layer that contributes no distinct information. Check charge cancellation, release while moving, different camera distances, overlapping casts and replay before a prior tail expires. Observe from the player and a side view. Verify the core is legible without bloom and that the final frame returns to a clean field. Use [the verification procedure](../_shared/verification.md) for evidence and [the editable folder](../_shared/project.md) only when requested.
