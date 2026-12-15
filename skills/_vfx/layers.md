# Volume, flow and transitions

## Design the read

For a dimensional effect, sketch the source, path and release. For each proposed layer name the beat, local or world anchor, visible task, color evolution and exit. The cause should explain the mix. Fire pulls air toward its foot, throws bright cinders upward and cools to smoke at its crown. A floating light has no inherent reason to kick up ground dust. Preserve deliberately flat icons and isolated line effects when the brief calls for them.

| Visual task | Build | Check from the side |
| --- | --- | --- |
| Sustained volume | Move several named Attachments at different heights. Parent a ParticleEmitter to each. Vary radius, emission direction and phase. Use Rate for flow and Emit for a distinct impulse. | With contour Beams hidden, the material still occupies the intended space. |
| Depth and occlusion | Use a visible Part for a bead, shard or cinder. Use a verified MeshPart for a turning shell or detailed silhouette. Keep local cosmetic parts anchored with collision, touch, query and shadows off. | A near facet passes in front of a far layer. A transparent carrier does not count. |
| Wind | Aim an attachment along the tangent with a smaller inward component. Start a wisp outside the main form, then let it travel inward. Use a verified Swirl or stretched smoke texture and a short lifetime. | The viewer can tell which way the air travels. Leave global wind unchanged. |
| Smoke | Delay the source until heat leaves the core. Drift upward with mild drag, grow and fade. Use normal blending and a muted, cooler hue. | Exhaust follows the hot front and clears the face. Skip smoke if the material produces none. |
| Contour | Use a tapered Beam for a precise arc or a Trail for motion history. Keep gaps at the focal point. | Edges clarify the gesture without forming a cage. |

For a point nozzle, orient the Attachment in its parent's local space. For distributed sphere or cylinder emission put the emitter directly on a suitably sized BasePart. Use LockedToPart only for material that must follow its carrier. Leave shed particles in the world. Resolve wind, smoke and fire textures through the [selection workflow](selection.md). Use a verified static alternative if flipbooks exceed the device budget.

## Mix by temperature and age

Choose a shadow, saturated body and small highlight. For example, a hot particle starts pale amber (#FFE996), passes through orange (#FF6913) and expires crimson (#9B1A12). Carry a desaturated version into the smoke. Use ColorSequence across particle age or beam length and Color3:Lerp on solids. For a cool aura try mint to teal to indigo. Preview the tint on the actual texture. Use low LightEmission for colored mass and reserve additive blending for small highlights. Check on bright sky and dark terrain with bloom off.

## Animate two clocks

The overall envelope controls the effect. Each particle has its own lifetime within it. Sample elapsed seconds on the owning timeline. A brief impact can snap in two or three authored frames while the surrounding material continues its fade.

1. Configure Parts and Beams at transparency 1 and emitters disabled at zero rate before parenting. Position anchors before the first emission. Ease an intensity from 0 to 1 over roughly 0.15–0.30 s. Offset layers according to their cause.
2. For normalized progress `u` clamped to [0, 1], use `s = u*u*(3-2*u)`. Interpolate from the current gain to the new target. Map base transparency `T` to `1 - gain*(1-T)`. Apply to each original Beam or Trail transparency keypoint, preserving its time and scaling any envelope by gain. Avoid compounding the previous sample. Update number sequences only when their gain changes.
3. Set a ParticleEmitter's Transparency once over its lifetime, for example (0, 1), (0.14, 0.15), (0.55, 0.38), (1, 1). Drive Rate with the global gain. Size and color should evolve with the material. Rate alone cannot fade particles already alive.
4. On stop, suppress future bursts. Ease visible geometry and emission down over roughly 0.20–0.40 s. Disable emission at zero. Keep the host until the longest live particle or trail expires after the last emission. Account for TimeScale if slowed or paused. Reserve Clear and immediate destruction for invalid owners, teleports with stale trails or forced teardown.
5. Reverse an aura toggle from its current intensity and phase. Isolate separate casts so a prior cleanup cannot remove a replay. During a loop, wrap moving solids while transparent and leave world particles to expire.

## Acceptance pass

Watch onset, peak, interruption mid-rise, mid-fade restart and the empty frame. Compare adjacent frames at 30 and 60 fps where available. Look for a one-frame flash, a hard cutoff, a visible loop reset or a second live controller. Inspect actual emitter parenting, nonzero rate or burst count, texture load, visible geometry and cleanup. Check the player's view and a side angle. Record the observed result and any untested case.

Estimate steady occupancy as the sum of rate times mean lifetime per source, plus overlapping bursts. On Low, reduce overlapping pixels, rates, distant accents and contour sampling first. Keep the main motion, readable color order, entrance and exit at every tier. Check several simultaneous effects before raising density.
