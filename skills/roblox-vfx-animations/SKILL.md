---
name: roblox-vfx-animations
description: "Author editable Roblox R6 body animation, paired poses, timing, loops and event markers. Use for KeyframeSequence creation, animation polish, contact timing, cue synchronization and requested Eclipse Animator project handoffs."
---

# R6 pose and marker direction

Read [the production workflow](../_shared/workflow.md) first. Present the design in the user's language, then interview only for missing decisions. Build, capture, compare, correct and retest before presenting the result. Stay with R6, PC and mobile, and visual work only. For a combined request, coordinate the other tracks on the same timeline without repeating the interview.

Own body motion, pose contacts and markers. Keep standalone animation independent of any VFX library. When a brief requests effects as well, pass the marker names, affected parts and clock to the aura or ability skill. Preserve existing bindings.

## Design first

Describe the line of action, planted foot, lead and follow parts, hold, contact, recovery, loop seam and marker names. For paired motion, show both silhouettes on the same beat sheet. Refer to [04 and 05](../_shared/references.md) for weight transfer, contrasting poses and intervals of unobscured movement.

Next ask only about missing rig, handedness, existing clip or new poses, in-place versus staged motion, loop, marker ownership and requested editor output. Do not substitute an R15 motion generator or upscale a classic rig. Verify an existing clip against the actual R6 hierarchy and inspect its markers before adding any.

## Author, then synchronize

1. Work from a clean R6 rest pose. Block `HumanoidRootPart → Torso → Head / Left Arm / Right Arm / Left Leg / Right Leg`. Pose joint-local transforms. Keep the root stable for an in-place clip. Lead with the torso, counterbalance with the opposite leg, drag the arms, then settle the head. On R6 communicate through silhouette and timing instead of inventing elbows or knees. Check foot contacts against a stationary world guide.
2. Use [Phrase](assets/Phrase.luau) for an editable, original shoulder-led gesture. `local clip = Phrase.create()` returns an unparented `KeyframeSequence`. Adapt joint axes after checking the target rig's rest frames. Example timing at 30 fps follows. For a 60 fps project double frame indices to retain seconds.

| Frames | Pose | Optional cue |
| --- | --- | --- |
| 0–6 | Counter-turn into the loaded pose. | `Gather` at 6 marks the loaded pose. |
| 6–9 | Repeat the pose to hold the tension. | `TrailOn` at 9 marks the start of the fast gesture. |
| 9–11 | Snap through the strongest diagonal. | `Impact` at 11 samples the contact frame once. |
| 11–15 | Overshoot with the head following. | `TrailOff` at 15 ends the fast gesture. |
| 15–26 | Return to rest. | `Settle` at 26 closes the cue window. |

3. Preserve user-authored keys. For an existing animation use its authorized asset and the correct server-created `Animator`. Load once for the active character, bind before playback with `local unbind = Phrase.bind(track, onCue, onStop)` and release on interruption. `onCue(name, value)` handles only the named markers. Adapt the names to the actual clip. `onStop()` must disable remaining effects even if the final marker was skipped. Rebind for the next playback. Keep clip lifecycle and presentation separate. For a loop, reset per-cycle deduplication, keep the first and last poses and velocities continuous and place seam events on only one side.
4. For two actors, register their local origins and contact points before animating. Inspect contact from above and from the side with VFX hidden. Keep apparent reaction timing on the same timeline. Maintain the same contact positions and event order across quality settings.

## Review

Inspect slow, normal and faster playback for marker drift, overlap, held-pose creep, foot sliding and a doubled final cue. Stop during the fast pose, restart and respawn. Check priority and fade against the real idle. Verify a new editor asset by reopening it when available. Use [the verification procedure](../_shared/verification.md) for evidence and [the editable folder](../_shared/project.md) only when requested.
