# Mix elements and keep the anime read

Use this with [layering and transitions](layers.md) and the [selection workflow](selection.md). The bundled catalog has no Water or Ice folder. Check the live inventory for additions first. Elements share motion, shape and surface cues, so a layer from a neighboring family can carry a cue the exact family lacks.

## Choose a carrier and at most two modifiers

A viewer names an element from how it **moves**, how its **color ages**, its **silhouette**, its **edge** and what it **leaves behind**, roughly in that order. The texture comes last. A Swirl sheet tinted indigo that follows an arc and sheds falling droplets reads as water. A Fire sheet given the same tint and left rising reads as blue flame.

Name one **carrier** that owns the motion and palette. Add up to two **modifiers** that supply silhouette, edge, glints or residue. These are borrowed elements, each of which can serve several layers. Adapt each borrowed layer's `Acceleration`, `Drag`, `Orientation` and timing to the carrier. Recolor through `ColorSequence`. Reuse the original ID.

| Element | Motion law | Color arc (shadow, body, edge) | Silhouette | Leaves behind |
| --- | --- | --- | --- | --- |
| Fire | Rises, turbulent, air pulled in at the foot | Plum-crimson, orange, pale amber | Tapering tongues | Embers, then smoke |
| Water | Follows an arc, overshoots, settles. Small pieces fall | Indigo, cyan, foam white | Crescents, ribbons, crowns | Droplets, mist, ripples |
| Energy | Steady speed, orbits and pulses, ignores gravity | Black-violet, saturated hue, pale core | Rings, strokes, stars | Dotted fragments, glints |
| Lightning | Instant, forks, flickers for 2-3 frames | Deep blue, violet or cyan, white | Forked strokes | Afterimage dots |
| Frost | Grows in waves, then holds still | Navy, cyan, white | Facets, spokes | Glints, cold haze |

## Borrow by role

Split the move into roles. Fill each from the family whose behavior fits, whatever its folder name. Run `scout` per role and pass the neighboring families with `--also`.

| Role | Families that can fill it | What decides the pick |
| --- | --- | --- |
| Body | Flipbooks/Fire, Flipbooks/Magic-Energy, Flipbooks/Swirl, Meshes/Whirl, Meshes/Tornadoes | An edge that changes over the lifetime and an open silhouette |
| Flow cue | Swirl, Whirl, Beams, stretched Smoke | The viewer can tell which way it travels |
| Contour | Beams, Lightning, Meshes/Shock | Thin, tapered, with a gap at the focal point |
| Glint | Star-Flares, Sparks | Small, uneven, moving with the flow |
| Droplets or embers | Sparks, Impact | Gravity down for water, up for fire, none for energy |
| Mist or smoke | Smoke | Cool or muted tint, normal blending, delayed |
| Ground contact | Ground, Shockwaves, Shock, Impact | Only when the move touches the floor |

## Recipes

These are starting points. Audition each through the selection workflow and keep a layer only when muting it loses a cue.

| Mix | Carrier and modifiers | Build |
| --- | --- | --- |
| Water from energy | Water. Energy for the crest, smoke for mist | Swirl or Whirl body in indigo to cyan. A thin tapered Beam with a Magic-Energy streak as the crest and a pale foam edge. Sparks with downward `Acceleration` and a 0.3-0.6 s life as droplets. Cool Smoke after the crest passes. A Shockwaves ripple where it lands |
| Fire from energy | Fire. Energy for the heat core and contour | A Magic-Energy flipbook in the warm ramp over a Fire flipbook for the edge. Add the upward `Acceleration` the energy sheet never had. Start smoke after the heat leaves the core. Sparks climb as embers |
| Energy from fire | Energy. Fire for the body texture | A Fire flipbook tinted black-violet, hue, pale. Zero lift. `VelocityParallel` along a tangent. A Star-Flares core and a Beam contour. No smoke. Dotted Sparks as residue |
| Storm surge | Water. Lightning for the accent | The water recipe, plus Lightning flipbooks as 2-3 frame forks at the contact beat only, tinted to the pale edge |
| Frost | Frost. Water and energy for flow | Faceted solid Parts for depth, Star-Flares glints, Impact for fractures, cold Smoke haze. Swirl for the draw-in before it freezes |

The ability skill's FireVortex template can carry a cool column. Defaults keep the fire look. Use this as a trial. The funnel still rotates and grows vertically. A water arc needs its own path, falling droplets and landing cue. For a tangential energy column try `Rise = 0`, `Lift = 0` and `Smoke = false`. Rise controls launch, Lift controls subsequent acceleration of the outer jets. Neither changes the attachment path.

```luau
local cancel = FireVortex(contactFrame, "Medium", {
    Anime = true,
    Flame = swirlUri, Grid = swirlLayout,
    Core = energyUri, CoreGrid = energyLayout,
    Smoke = mistUri, SmokeGrid = mistLayout,
    Palette = {
        Pale = Color3.fromRGB(232, 251, 255), Mid = Color3.fromRGB(47, 168, 255),
        Deep = Color3.fromRGB(11, 27, 74), Ash = Color3.fromRGB(21, 33, 82),
        Smoke = Color3.fromRGB(120, 170, 220), Wind = Color3.fromRGB(190, 230, 255),
    },
    Lift = 0, Rise = 0.45,
})
```

## Hold one value ladder across every family

Mixed layers look pasted together when each keeps its own brightness. Put every layer on one ladder, from back to front.

| Rung | Job | Start with |
| --- | --- | --- |
| Ink plate | A dark shape behind the body. Bright layers need something to sit against, and normal blending keeps it visible on a bright sky | The body's sheet in the shadow color, about 1.1-1.2 times its size, `LightEmission` 0, negative `ZOffset`. Lower its rate first on Low |
| Body | Saturated hue that carries the identity | `LightEmission` 0-0.4, midtone from the color arc |
| Edge and core | A pale rim and a small bright core | `LightEmission` 0.8-1 and `Brightness` above 1 (FireVortex uses it) only on the core and glints. Neon on solids. Verify on the target device |
| Accent | One deliberate hue that is not the carrier's | On the core or glints, at most about a tenth of the effect's area |

Shift hue as well as value along the arc. Lean shadows toward indigo or plum and highlights toward pale warm or pale cool. Keep near-white small. Most measured checkpoints in the bundled studies have about 6% or less near-white coverage. Their dark coverage ranges from roughly 2% to 100%. Match the shot and crop before judging the numbers.

Loop a flipbook body at 12-15 fps through `FlipbookFramerate` for a drawn cadence. A OneShot sheet runs across each particle's life, so change `Lifetime` instead. Bloom or color correction can add punch on High. Low must hold the ladder without them, and nothing here needs a full-screen flash.

## Check the mix

1. Mute each modifier. If nothing is lost, remove it.
2. Show a thumbnail and a grayscale frame. If the viewer cannot name the element, strengthen the carrier's motion law or color arc before adding layers.
3. In grayscale, confirm the ink plate, body and core still separate into three values.
4. Check bright sky, dark terrain, bloom off and Low.
5. Keep one clock. Offset layers by cause, for example droplets after the crest and smoke after the heat.
