---
name: roblox-vfx-auras
description: "Design, build and review persistent, looping Roblox R6 auras, transformation idles, halos, orbital ribbons and floor seals. Use when the effect follows a character or cycles continuously, including particle wakes, smooth activation, recolors and mobile optimization."
---

# R6 aura direction

Read [the production workflow](../_shared/workflow.md) first. Present the design in the user's language, then interview only for missing decisions. Build, capture, compare, correct and retest before presenting the result. Stay with R6, PC and mobile, and visual work only. For a combined request, coordinate the other tracks on the same timeline without repeating the interview.

Read [the library search and comparison workflow](../_vfx/selection.md) first. Set a visible goal for activation, idle and exit. Before building, inventory the current library and run `scout` for each open job. Gather direct matches and alternatives across flipbooks, textures and meshes. Audition sheets in motion, compare combinations over two loops and repeat the search if the silhouette, seam or wake fails. Use the [catalog](../_vfx/catalog.csv) when live lists are unavailable. Reuse existing IDs directly and follow [the upload rules](../_vfx/ownership.md) for a new original image.

## Design first

Before editing, check the four [flatness symptoms and impact layers](../_vfx/layers.md). Plan five to eight distinct roles across a full anime activation. Separate backing, saturated mass and pale focal point through the idle. For mixed elements or missing categories choose one dominant motion and up to two modifiers from [hybrid recipes](../_vfx/hybrids.md). Check the silhouette at thumbnail size and in grayscale.

Show the persistent silhouette and the activation separately. Explain which layer defines identity, which cue shows motion and what remains visible when each secondary is muted. Name the emblem, position relative to the head, depth order, negative space around the face, loop length, palette and Low-tier read. For a new concept, study [02 and 07](../_shared/references.md). The contrasting structures are a floor seal with a backplate and an orbit with one elevated focal point.

Then resolve only consequential gaps. Does the aura follow facing, velocity or world up? Is activation tied to spawn, a transformation marker or a preview call? Which existing assets and idle must stay visible? Decide whether the ground layer fades in air. Do not turn an idle into repeating impact frames.

## Build the loop

Read [layering and transitions](../_vfx/layers.md) first. For a dimensional aura, give the focal point a visible Part or MeshPart and use a ParticleEmitter on a named Attachment to show drift or energy leaving it. Let a narrow Beam describe a path where needed. Match the atmosphere to the element. A wind aura can shed tangential wisps, a smoldering aura can shed smoke after a heat pulse, and a clean seal can stay graphic. Keep the face and forward sector clear.

- **Meridian Bloom** is an original starting design. Over 0.24 s reveal an ink-blue ellipse underfoot. Lift three mint petal pairs in alternating waves at 0.08, 0.17 and 0.31 s. Leave the front sector open. Use a single pale edge on activation. At 0.48 s settle into a four-second loop with one slow backplate turn and two glint passes. On exit, extinguish the center first and let fine edges decay for 0.3 s.
- **Binary Tide** uses [Orbit](assets/Orbit.luau). A pale orb leads a tapered figure eight behind the head. Compare a dissolving flipbook wake with a moving static mark and test a slender mesh if the orbit loses depth. From a LocalScript call `local stop, resume = Orbit(character, "Medium", tint, wakeUri, wakeLayout)` with the selected Image URI and verified flipbook layout. Omit the layout for static art. Each particle plays once while the orbit repeats. The built-in sparkle is a preview fallback.
- For anime motion, pass a sixth argument `{Anime = true, Pale = rimColor, Deep = inkColor}` to Orbit for an ink wake and bright edge. Set `LoopFPS = 12` or `15` in that table only for seamless sheets. Omit it for OneShot. For the power-up, sample the world frame and call [AnimeImpact](../_vfx/assets/AnimeImpact.luau) once using the [activation example](../_vfx/layers.md). Start Orbit at the peak. Keep camera and flash out of the repeating loop.
- Fade in over 0.24 s. On unequip cancel the accent, then call `stop()` to fade over 0.32 s and drain the wake. On a quick reactivation of the same aura, call `resume()` first. Create a fresh instance only if it returns false. Preserve one handle pair per actor and discard it on respawn.
- Mount body motion on `HumanoidRootPart`. Derive positions from absolute phase `u = ((now-start)/period) % 1`. For a seamless loop use whole turns and periodic easing. Different rates must meet at the common period. Use a downward floor query excluding the actor and effect geometry for grounded layers. Orient the seal to the surface normal with a small clearance. Fade it when unsupported.
- Keep the identifying shape on Low. Increase contour resolution on Medium and High. Add glints only if they indicate direction that the contour cannot convey alone. On many avatars cull invisible secondary layers and update distant curves less frequently without restarting the phase. Maintain separate budgets per visible actor.

## Review

Compare the unadorned idle with each proposed layer. Remove redundant accents and repeated flashes. Inspect two full cycles, including the seam at normal speed and slowed down. Walk, jump, turn, teleport, toggle twice and respawn. Check drift, floor clipping, streaks across teleports, duplicate emitters and face occlusion from the back, side and front. Check activation, reversal halfway through a fade and the last drifting particle at slow speed. Compare equivalent loop phases with identical camera framing. Use [the verification procedure](../_shared/verification.md) for evidence and [the editable folder](../_shared/project.md) only when requested.
