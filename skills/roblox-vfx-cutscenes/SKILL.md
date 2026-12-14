---
name: roblox-vfx-cutscenes
description: "Direct Roblox R6 cutscenes, cinematic reveals, camera choreography, impact cuts and transitions synchronized with R6 pose markers. Use for shot design, local camera playback, skip and handoff to the game camera."
---

# R6 cutscene direction

Read [the production workflow](../_shared/workflow.md) first. Present the design in the user's language, then interview only for missing decisions. Build, capture, compare, correct and retest before presenting the result. Stay with R6, PC and mobile, and visual work only. For a combined request, coordinate the other tracks on the same timeline without repeating the interview.

Own the shot list, camera motion, cuts and handoff. Keep a standalone cutscene free of added effects and catalog lookups. If the request also requires a cast or aura, the matching VFX skill handles its own assets. Pass it timing and framing constraints.

## Design first

Present a shot list with time ranges, staging, subject, screen direction, lens change, cut cue, impact treatment and the return to gameplay. Read [01 and 08](../_shared/references.md) for the relationship between graphic cuts and the reveal. Tell the user how the shot adapts to phone framing.

Then ask only for missing choices such as viewer, duration, anchor, ending pose, existing camera controller, skip convention and reduced motion. Keep camera ownership local. When the brief asks for several viewers, reuse the game's existing synchronization signal.

## Direct an original reveal

**Afterimage Gate** is a 2.4 s example. Author poses and local-space targets relative to one stable stage pivot. Match the near side of the face and the direction of motion across cuts.

| Time | Picture | Transition |
| --- | --- | --- |
| 0–0.62 s | Three-quarter medium shot, head on the upper third. Move inward from 56° to 45° vertical FOV. | End the move early enough for a still hold. |
| 0.62–0.70 s | Hold on the leading arm in silhouette. Preserve its screen direction. | Cut at the marker. Reduced mode holds a wider view. |
| 0.70–1.55 s | Wider low angle at 62°. Reveal the reaching pose against the sky. Leave room above the hand. | Cut the lens and position together. Align the first frame to the previous screen direction. |
| 1.55–2.40 s | Let the actor settle. Ease to a clear over-the-shoulder view. | Blend toward a valid controller pose and release ownership once. |

Use [Shots](assets/Shots.luau) as a local camera adapter. Call `local cancel = Shots.play(root, shots, onFinish)`, using `Shots.example` for a first pass. It accepts an ordered array of `{time, eye, focus, fov, cut}`. Points use the root's initial local space. A destination marked `cut = true` holds the previous shot until its time. Bind the user's existing skip control to `cancel`. It expects sole camera ownership until stopped. Integrate competing controllers through their own lease or pause API. Never disable another controller permanently.

- Track a stable subject between cuts. Keep camera roll deliberate. Test the path against geometry and shorten blocked shots. Maintain a nonzero eye-to-target distance. Derive shake from the clean pose each frame, decay it to zero and suppress it in reduced motion.
- Fit the subject at the narrowest supported aspect ratio. For a vertical FOV θ and aspect a, the visible half-width at depth z is `z * tan(θ/2) * a`. Increase distance or recompose before cropping the face. Frame the incoming silhouette against clear negative space.
- Low retains the shot boundaries and pose framing. Higher tiers can refine path interpolation. Keep cuts aligned at all frame rates.

## Review

Test every cut at normal speed and paused. Skip during the opening, peak and handoff. Test replay, death, subject removal and a replaced camera. Verify current subject, controller, FOV, focus, input and UI state. Avoid restoring stale state over a newer owner. Use [the verification procedure](../_shared/verification.md) for evidence and [the editable folder](../_shared/project.md) only when requested.
