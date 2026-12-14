# Nine visual studies

These notes come from 94 selected Watch frames across the nine supplied clips, with additional consecutive frames for the first impact and closer sampling of the fifth clip. Times below are seconds into the linked uploads. Read the relevant row. The last column proposes a new design decision. The footage does not reveal hidden rig, plugin, emitter or shader settings.

| Study | Observed beats | Apply to a new R6 effect |
| --- | --- | --- |
| [01 · @vurkkdev](https://www.tiktok.com/@vurkkdev/video/7717199842853883158) | Close framing on the upper body. At about 0.967–1.033 the same diagonal gesture alternates black and white over three frames at 30 fps. The view opens, a violet streak connects two figures around 1.90, one rises at 3.08, lines converge at 3.81 and a four-point aperture surrounds a dark center around 5.20–6.40. | Match the direction of the pose through a cut. Reserve one brief graphic accent, then keep the target inside the aperture. Use a still ink outline for reduced flash. |
| [02 · @myre.vfx](https://www.tiktok.com/@myre.vfx/video/7707778194182606113) | The green rosette and low petals rotate around a pale body at 0–4.43. Clockwork appears at 7.55–8.86, a red gate and eclipse at 10.10–13.29, stars and orbits at 17.55, gold wings at 20.10–22.55 and a violet eclipse at 26.59–28.00. | Pick one emblem per aura. Separate the floor markings, a mid-height orbit and the elevated silhouette. The transitions between designs are editorial cuts. Keep the idle loop calm. |
| [03 · @vinallac](https://www.tiktok.com/@vinallac/video/7715669102290832671) | A small orange ground pool, irregular rising tongues and isolated sparks occupy the center of a dim scene at 0.58, 1.74, 2.32 and 6.38. The title mentions experimental features. | Use a slow warm footprint under quicker bursts and sparse embers. Verify any beta API first. A shrinking alpha mask or an owned flipbook can carry the breakup. |
| [04 · @nortaxzz](https://www.tiktok.com/@nortaxzz/video/7718291530783477022) | At 0.56–1.11 the torso dips and the upper silhouette lifts. Pale dust lingers at 1.67. One figure rises at 2.78, thin arcs cross the scene around 3.33–4.44, wall fragments appear at 5.00 and a separate low ripple at 6.67. | Author linked poses first. Let a moving curve follow the broad gesture and lock each contact to its own world position. Reuse the arc motif at a smaller scale on recovery. |
| [05 · @brookz34](https://www.tiktok.com/@brookz34/video/7705409339472792846) | The Studio viewport shows paired block rigs. A red horizontal accent and violet vertical accents alternate early. The field turns indigo at 5.23, returns to neutral around 6.02, and leaves the two figures unobscured around 9.13. A concentrated purple streak and bloom appear near 11.47. | Compare both rigs on one timeline with the effects hidden. Stagger motion, use color as punctuation and restore the baseline between accents. |
| [06 · @itsjustfir3](https://www.tiktok.com/@itsjustfir3/video/7704117408100863245) | Cool shards surround the figure at 0 and 2.53. A bright, low star and ring expand around 1.27 and 3.68. A separate distant burst is visible at 4.83. Another angle shows a fan at 12.40 and a low flare at 13.65. The field clears toward 22.33. | Separate gathering and arrival anchors. Grow the shards in waves, compress the ring in perspective and vary the length of the spokes. |
| [07 · @nortaxzz](https://www.tiktok.com/@nortaxzz/video/7718370729502264607) | Across 0.77, 2.31, 4.62, 6.93 and 8.47, a blue orb above the figure, gold points, two curved lobes and a lower orbit keep the same silhouette while the glints travel. | Use a closed figure eight with front/back depth and independent glints. Close the curve and its velocity at the seam. Keep the orb when reducing detail. |
| [08 · @sixervfx](https://www.tiktok.com/@sixervfx/video/7701020761351261473) | Inside the editor viewport a narrow blue point meets a pale fan at 1.39, violet haze follows at 2.09, and the viewport is nearly black at 2.79. At 4.18–5.57 violet bands converge over a dark horizon. The subject fills the frame near 6.97–7.66. | Establish a direction, separate the reveal with a short dark beat and push toward one new original focal shape. Preserve an outline when reducing flash or camera motion. |
| [09 · @brookz34](https://www.tiktok.com/@brookz34/video/7707128986375130382) | A red-orange vortex widens upward at 0.97–2.90. Thin strips survive the body at 3.87. The camera moves closer at 6.77, several spirals are individually readable at 7.73, and open ground returns at 8.70. More distant repetitions follow. | Build widening, staggered helical paths. Let the solid-looking fill die first. Check that two main strips remain distinct from far away. |

## Numeric checkpoints

Example samples from local decodes with [compare.py](scripts/compare.py), using normalized crops. Each row is one requested instant at the indicated crop. Different sample sizes, including text, lighting, camera changes and video compression affect the numbers. These values describe the composite frame. Never force every scene to 50% darkness.

| Study | Time (s) | x, y, width, height | Dark % | Near-white % | Saturation % |
| --- | ---: | --- | ---: | ---: | ---: |
| 01 | 0.967 | .02,.332,.96,.337 | 66.47 | 21.12 | 1.13 |
| 01 | 5.200 | .02,.332,.96,.337 | 10.35 | 1.83 | 57.08 |
| 01 | 5.710 | .02,.332,.96,.337 | 25.82 | 2.26 | 59.61 |
| 02 | 28.000 | .06,.35,.88,.38 | 61.93 | 0.76 | 57.37 |
| 03 | 2.322 | .01,.35,.96,.30 | 54.28 | 0.00 | 36.98 |
| 04 | 3.332 | .015,.368,.97,.267 | 25.56 | 0.15 | 32.92 |
| 05 | 5.233 | .035,.17,.75,.72 | 67.64 | 0.01 | 71.73 |
| 06 | 13.650 | .03,.06,.94,.89 | 31.02 | 1.33 | 23.99 |
| 07 | 4.618 | .045,.382,.91,.26 | 46.43 | 0.80 | 47.11 |
| 08 | 1.393 | .018,.397,.81,.21 | 3.92 | 6.02 | 36.46 |
| 08 | 2.786 | .018,.397,.81,.21 | 99.69 | 0.00 | 11.03 |
| 09 | 5.000 | .035,.17,.75,.72 | 2.26 | 0.00 | 51.86 |

When measuring a new clip, choose crops from that clip and use its own beat boundaries. See [verification](verification.md) for the exact formulas and timing caveats.
