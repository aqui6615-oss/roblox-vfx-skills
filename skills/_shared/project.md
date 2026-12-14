# Optional Eclipse Animator handoff

Use this branch only on request. Distinguish an editable Roblox folder, an actual Eclipse save, and a runtime export. The plugin's [Creator Store listing](https://create.roblox.com/store/asset/86116556258301/Eclipse-Animator-UNRELEASEDGET) describes authoring and module export. The observations below apply to a single owner-provided save. Reinspect the target version before writing.

## What the example taught us

A read-only inspection of **RunNucleous** in `ServerStorage → Eclipse Animator Saves → EclipseAnimator_Saves` showed a Folder with 1,079 descendants. Its component build was 10970. This example runs at 60 FPS, frames 0–32, looping at Movement priority. Those are example values. Use the requested clip's own timing and priority.

| Layer | Observed structure and consequences |
| --- | --- |
| Project | `EclipseSave`, `EclipseCompleteSave`, `EclipseProjectId`, `FPS`, `Loop`, `AnimationPriority`, `EclipsePlaybackStartFrame`, `EclipseTimelineEnd`, `EclipseSkipFrames`. A completion flag cannot prove the contents are valid. |
| Six child folders | `EclipseNavigationOrigin`, `EclipseTrackOrganization`, `EclipseSubtitles`, `EclipseFXScene`, `EclipsePhysicsSetup`, `Rigs`. Scene origin is a CFrame. Navigation and motion options can be chunked JSON. |
| Organization | Version 2, 73 items in this sample. Entries include order, parent/target kinds, linked object and rig identifiers, path metadata and ObjectValues. Maintain the rig-level organization too. |
| Rigs | 19 components including an R6 Model and separate Part tracks. Each sampled component holds `Animation` (KeyframeSequence), `Rig` (ObjectValue), `RigPath` and `RigGamePath` (JSON StringValues). Check `Order`, `RigClass`, `RigName`, `RigId` and `EclipseAuthoredKeyCount`. Validate the actual bound Instance. An observed path started at Workspace while the live link pointed into ReplicatedStorage. Never reparent the target based on a stale path. |
| Pose data | `Animation/EclipseKeyframeData` decoded as version 2 with six joint tracks, paths, joint IDs, rest frames, sizes and keyed data. The sample had 17 authored entries each on RootJoint, shoulders and hips, plus 9 on Neck. Only three ordinary Keyframes were visible. Never rebuild the pose data from that count or assume key array order is chronological. |
| Property data | A separate Part sequence stored `EclipseProperties` as a version 1 typed table. Its CFrame and Transparency channels had frame-indexed keys, easing, authoring flags and typed values. Keep these separate from R6 poses. |
| Events | `EclipseEvents` version 8 in this example, with face channels, face keys and event folders. Frame, duration, name, parameter and speed may coexist with markers, emits, sounds and code strings. Treat code as opaque untrusted content. Never execute it during inspection. |
| Storage | `Encoding = json-chunks-v1`, `Bytes` and `ChunkCount` on a folder, numbered StringValues starting at `000001`. Plain JSON and `buffer-json-chunks-v1` were both present. For a buffer child, `HttpService:JSONDecode` can return a buffer. Check its type, use `buffer.tostring`, validate lengths, concatenate in numeric order and decode the resulting JSON. The inspected binary documents each used a single chunk. Verify unusual encodings and multi-chunk layouts against the installed build. |

Use [EclipseInspect](assets/EclipseInspect.luau) on a trusted existing save for a read-only structural report. Pass the actual save Folder to the returned function. It counts channels, visible and authored keys, checks component IDs and reports nil ObjectValues. Inspect unexpected differences and unbound references manually. No project data, GUIDs, scripts, poses or external asset IDs from the example are bundled.

## Choose the output

1. When native authoring is available and authorized, have the installed plugin create a **new** project with its own identity. Record the baseline, bind the intended R6 actor and individual effect objects, add pose, camera, property and event tracks with supported editor operations, and save to the standard saves folder. Keep authoring data out of the client runtime. Never overwrite the example, edit backups, copy IDs, spoof save flags or infer a camera codec from a locomotion save.
2. Close and reopen that new save with the same plugin. Check rig links, scrub beginning, a held key, contact and end, then verify playback and export. Compare visible effects and the inspector's report before and after reopening. Claim native compatibility only after this round trip. If the plugin or its authoring interface is unavailable, say which step is unverified.
3. For a folder-style request or unavailable native editing, use [EditableProject](assets/EditableProject.luau). The function returns a detached, editable Roblox Folder. Choose an authorized non-conflicting location such as `ServerStorage/VFXDrafts`, outside the native saves. If the user requires native output, name the draft as partial progress. A draft is never an import guarantee.

```luau
-- Use the caller's R6 actor, clip and local-space shot table. Optional entries may be nil.
local draft = EditableProject("BlueArc", actor, sequence, shots,
    {{time = 11/30, name = "Impact"}}, {Origin = actor["Right Arm"]}, 60)
```

The draft stores a cloned clip in `Rigs/R6/Animation`, an external `Rig` link, frame and second attributes for `Camera` and `Events`, and existing effect links in `VFX`. Camera positions are relative to the first stage pivot. Include linked assets separately or rebind after moving between places. Preserve original times when changing FPS. For runtime use the project's authorized asset pipeline, export only the required client data, and keep private editor files server-side.

If the owner supplies only an animation ID, pass an `Animation` instance holding the verified `AnimationId` as the sequence argument. The folder sets `ClipReferenceOnly`. Its duration reflects the available camera and event cues. Verify clip length separately and obtain an editable source sequence if pose editing is needed.
