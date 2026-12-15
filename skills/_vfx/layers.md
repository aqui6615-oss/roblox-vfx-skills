# Volume, flow and transitions

## Diagnose a flat effect before editing

Pause an existing take at the peak, then scrub into and out of it. For new work, apply the same checks to the design. Record which cue is missing and what change would fix it.

| Check | Failure | First correction |
| --- | --- | --- |
| Depth | A single soft sprite or flat strips carry the whole move | Separate the dark backing, moving mass and sharp focal point. Check near and far faces from the side. |
| Values | Grayscale collapses into one brightness | Reduce additive coverage. Set the three values below before adding bloom. |
| Timing | Every layer grows and dies together | Stagger intake, snap, overshoot and release. Let residue outlive the core. |
| Shape | Generic disks could belong to any element | Choose a specific crest, taper, split ring, crescent or fracture. Check the silhouette at thumbnail size. |

## Plan five to eight roles for a full anime beat

Count independent visual jobs across the performance. Several emitters can form one body. A quiet idle can use fewer roles than its activation. Give each role a named function with its own settings, start cue and stop condition. Compose them on one clock and keep only contributions you can demonstrate. One power-up might use these eight jobs.

| Role | How it changes |
| --- | --- |
| Anticipation | Draw particles inward for 0.3–0.6 s from oriented perimeter attachments. Aim at the center, then hold the pose. |
| Flash | Emit one large, sharply cut white star at the source for 1–3 authored frames. Keep the bright area compact. Skip for reduced flash. |
| Shockwave | At supported contact, expand a thin Neon ring aligned to the normal. Preserve its thickness as the perimeter fades. |
| Body | Launch the rising or circling mass on the peak. Ramp to a steady rate, then let each particle peak early and shrink. |
| Speed lines | Emit narrow streaks up from the base. Use `VelocityParallel` with negative `Squash` and verify texture direction. |
| Sparks | Break into small bright fragments. Use drag and negative world Y acceleration for falling fragments. |
| Shadow and smoke | Back the colored mass with a slightly larger dark silhouette. Delay smoke until the material cools. |
| Light and camera | Briefly light nearby surfaces, accent the focal pose once and restore the player's view. |

## Design the read

For a dimensional effect, sketch the source, path and release. For each proposed layer name the beat, local or world anchor, visible task, color evolution and exit. The cause should explain the mix. Fire pulls air toward its foot, throws bright cinders upward and cools to smoke at its crown. A floating light has no inherent reason to kick up ground dust. Preserve deliberately flat icons and isolated line effects when the brief calls for them. When the move blends elements, or the library lacks the exact family, read [mixing elements](hybrids.md) first.

| Visual task | Build | Check from the side |
| --- | --- | --- |
| Sustained volume | Move several named Attachments at different heights. Parent a ParticleEmitter to each. Vary radius, emission direction and phase. Use Rate for flow and Emit for a distinct impulse. | With contour Beams hidden, the material still occupies the intended space. |
| Depth and occlusion | Use a visible Part for a bead, shard or cinder. Use a verified MeshPart for a turning shell or detailed silhouette. Keep local cosmetic parts anchored with collision, touch, query and shadows off. | A near facet passes in front of a far layer. A transparent carrier does not count. |
| Wind | Aim an attachment along the tangent with a smaller inward component. Start a wisp outside the main form, then let it travel inward. Use a verified Swirl or stretched smoke texture and a short lifetime. | The viewer can tell which way the air travels. Leave global wind unchanged. |
| Smoke | Delay the source until heat leaves the core. Drift upward with mild drag, grow and fade. Use normal blending and a muted, cooler hue. | Exhaust follows the hot front and clears the face. Skip smoke if the material produces none. |
| Contour | Use a tapered Beam for a precise arc or a Trail for motion history. Keep gaps at the focal point. | Edges clarify the gesture without forming a cage. |

For a point nozzle, orient the Attachment in its parent's local space. For distributed sphere or cylinder emission put the emitter directly on a suitably sized BasePart. Use LockedToPart only for material that must follow its carrier. Leave shed particles in the world. Resolve wind, smoke and fire textures through the [selection workflow](selection.md). Use a verified static alternative if flipbooks exceed the device budget.

## Mix by temperature and age

Use the [hybrid recipes](hybrids.md) for a consistent palette and motion. A fire ramp runs from a small #FFFFFF or #FFF2C2 core through #FF6A00 body to #3A0A00 or deep plum. Set `LightInfluence = 0` on authored energy. Use these starting values for bright sky and dark terrain with bloom off.

| Layer | Treatment |
| --- | --- |
| Ink | Normal blending, `LightEmission = 0`, negative ZOffset, hue-rich shadow. Reuse the body's sheet at 110–120% scale. Check separate random emissions for drifting shadows. For a precise outline use a matched mesh shell. |
| Body | Saturated, `LightEmission` 0–0.4. Use a three-key ColorSequence with pale birth, saturated middle and dark end. Let smoke remain dark and non-additive. |
| Core and rim | Hard edge and steep falloff, small positive ZOffset, `LightEmission` 0.8–1 and Brightness above 1. Use Neon for solid hot edges. Keep the pose legible. |

### Shape and timing

For a crescent, stretch along the cut axis. For an annulus, grow the two in-plane axes. For an enclosing dome use geometry authored for both sides or an inward-facing shell where the interior must show. For a spiral, wind around the charging point. Verify the mesh's local axes and UVs. Animate Size and Transparency with Quint Out or Exponential Out. Use a wrapping Beam or tileable Texture with animated offsets where appropriate. For a mesh with fixed UVs, use a separate moving textured layer or a rotating shell. Avoid promising per-frame UV edits on a plain MeshPart.

For a sharp size envelope try (0, 0), (0.12, 1), (0.5, 0.6), (1, 0). Bring transparency from 1 to about 0.05 in the first 8–12% and fade through the tail. Keep mist slower. Try looping sheets at 12 or 15 fps when the cells form a cycle. A OneShot uses Lifetime for the whole sheet. Check the actual last cell and the seam. A long sheet at 12 fps may need a longer life or a shorter sheet.

### Optional [AnimeImpact](assets/AnimeImpact.luau) activation

Use this standalone client module once per power-up or impact, alongside the selected body. Place the origin on the sampled surface with local Y along the normal. `Charge` defaults to 0.4 s. Set it to 0 at an existing impact marker. For moving actors start from the predicted contact or resample at the marker. Its sources stay in world space.

```luau
local stopAccent = AnimeImpact(contactFrame, tier, {
    Charge = 0.4, Palette = palette, DetailDistance = 75,
    Gather = intakeUri, Streak = speedUri, Spark = sparkUri,
    Flash = starUri, Ring = groundRing,
    Camera = ownedCamera, Track = ownedAnimation, Vignette = ownedMask,
    Monochrome = true, ReducedFlash = reducedFlash, ReducedMotion = reducedMotion,
})
```

Bind only the jobs the design needs. Use verified static image URIs and a bare archivable MeshPart ring in local XZ. The ring stays optional. Omit a URI to skip that burst. The caller starts the separate body at the chosen cue and retains both stop handles. On interrupt, suppress pending body cues and call `stopAccent()` plus the body stop handle. Keep the local render clock running through hitstop.

- Pass a camera only for a local player view you control. Use a single shared module instance. In a directed shot, put the impulse in the shot controller or leave Camera unset. Never overwrite global Lighting. On High try BloomEffect intensity 0.6–1, size 20–40 and threshold 0.9–1.2. Start color correction at contrast +0.15 to +0.3 and saturation +0.1 to +0.2. Protect Low readability without post effects.
- For a graphic hit, `Monochrome` gives one 0.06 s cue with saturation −1, contrast 1 and brightness +0.1 followed by a 0.15 s release. The local PointLight peaks and decays exponentially. A supplied ImageLabel vignette should be an existing transparent, noninteractive edge mask. The module fades it for the hit. Let a longer shot own any sustained vignette.
- Use a short 0.15–0.30 s exponentially decaying shake and 8–15° FOV punch returning with Quint Out. The module uses 10°. Pass only a dedicated cosmetic animation track for a 2–4 frame hitstop (default 3 at 60 fps). Resume the previous speed, including after cancellation. Avoid pausing gameplay or unrelated tracks.
- ReducedFlash skips the white burst, pulse, vignette and screen grade. ReducedMotion skips shake, FOV and hitstop. Use both for a quiet silhouette variant. Never repeat the accent on an idle loop. Check interruptions, overlapping casts and camera removal.

## Animate two clocks

The overall envelope controls the effect. Each particle has its own lifetime within it. Sample elapsed seconds on the owning timeline. A brief impact can snap in two or three authored frames while the surrounding material continues its fade.

1. Configure Parts and Beams at transparency 1 and emitters disabled at zero rate before parenting. Position anchors before the first emission. Ease an intensity from 0 to 1 over roughly 0.15–0.30 s. Offset layers according to their cause.
2. For normalized progress `u` clamped to [0, 1], use `s = u*u*(3-2*u)`. Interpolate from the current gain to the new target. Map base transparency `T` to `1 - gain*(1-T)`. Apply to each original Beam or Trail transparency keypoint, preserving its time and scaling any envelope by gain. Avoid compounding the previous sample. Update number sequences only when their gain changes.
3. Set a ParticleEmitter's Transparency once over its lifetime, for example (0, 1), (0.14, 0.15), (0.55, 0.38), (1, 1). Drive Rate with the global gain. Size and color should evolve with the material. Rate alone cannot fade particles already alive.
4. On stop, suppress future bursts. Ease visible geometry and emission down over roughly 0.20–0.40 s. Disable emission at zero. Keep the host until the longest live particle or trail expires after the last emission. Account for TimeScale if slowed or paused. Reserve Clear and immediate destruction for invalid owners, teleports with stale trails or forced teardown.
5. Reverse an aura toggle from its current intensity and phase. Isolate separate casts so a prior cleanup cannot remove a replay. During a loop, wrap moving solids while transparent and leave world particles to expire.

## Acceptance pass

Watch onset, peak, interruption mid-rise, mid-fade restart and the empty frame. Compare adjacent frames at 30 and 60 fps where available. Look for a one-frame flash, a hard cutoff, a visible loop reset or a second live controller. Inspect actual emitter parenting, nonzero rate or burst count, texture load, visible geometry and cleanup. Check the player's view and a side angle. Record the observed result and any untested case.

Estimate steady occupancy as the sum of rate times mean lifetime per source, plus overlapping bursts. Prefer Emit for one-time cues. Reuse images and meshes. On Low, reduce overlapping pixels, large transparent quads, rates, distant accents and contour sampling first. Keep primary motion, color order, entrance and exit. Profile simultaneous casts on mobile. Check zero enabled emitters, orphan lights, view overrides or connections after the tail.
