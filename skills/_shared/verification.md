# Capture, compare and correct

Choose the actual evidence for the job. Keep raw footage, reports and frame sheets in a local take directory outside the distributed skill. Save each revision separately.

## Record

- Capture an authorized Play session in the intended place, with a repeatable camera, cue log, rig, environment and start marker. Include lead-in and the longest fade. Test both the authored view and an ordinary play view. Run a Low mobile-sized take and a High desktop take when available. Record actual resolution, FPS, tier and whether the device was simulated.
- Discover the current Studio capture tools. Use a video to judge timing. Use original-resolution client stills for color if a tool compresses or downsamples its video. Prefer a local recording of just the authorized game window. Watch can check `capture_capabilities` and record `window:<exact title>` where supported. Do not capture other windows or the whole desktop without specific permission. If there is no usable video, inspect timed stills and logs and say which checks remain open. Stop only sessions you started and restore the camera and simulator.
- Inspect each important transition frame by frame. Log onset, pose hold, first contact, peak, secondaries, disappearance and any camera cut. Compare elapsed times from the same cue. On the loop, check the last-to-first transition and motion direction. For two actors, check their contact in a side view.

## Measure local clips

The [comparison script](scripts/compare.py) takes local paths, Python 3.10+, Pillow 9.1+ and FFmpeg. Detect what is available and request approval before any missing download. Run relative to this file's directory. Select matching events, including quiet frames. Crop each clip to equivalent gameplay areas. Values are normalized left, top, width, height. A portrait TikTok with a horizontal viewport may need a central band. Inspect the resulting sheet before accepting any number.

```sh
python scripts/compare.py ref.mp4 take.mp4 --ref-crop 0.02,0.332,0.96,0.337 --take-crop 0,0,1,1 --beat hold=0.80,0.73 --beat contact=0.967,0.90 --beat release=5.20,5.18 --out takes/pass01
```

Use `--ffmpeg PATH` when the executable is outside PATH. Each `--beat label=referenceSeconds,takeSeconds` specifies independent seek points. The output includes `comparison.png` and `metrics.json`. Use a fresh directory. The script samples decoded frames at or after the requested time, fits the crop within 480 × 360 while preserving aspect ratio and reports percentages on that image. Timestamps are requests, not measured presentation timestamps. For exact counts inspect the source frames separately.

| Field | Definition and interpretation |
| --- | --- |
| dark | Share with rounded 8-bit luma Y′ ≤ 51 using weights 0.2126, 0.7152, 0.0722. Look for lost ink gaps. |
| white | Share with all RGB channels ≥ 245. This is a near-white proxy. Inspect colored clipping separately. |
| saturation | Mean HSV saturation among pixels with V ≥ 51/255. Null when none meet that threshold. |
| change | Mean absolute luma difference as a percentage of 255 against the same clip 80 ms earlier. Change `--interval` in seconds. Null before enough history exists. Camera movement and cuts contribute. |
| offset_ms | Requested take time minus reference time. Subtract the opening offset to compare pacing. |
| delta_pp | Take minus reference for each image metric in percentage points. |

## Review loop

Use the reference's own values and composition at equivalent beats. Compare timing first, silhouette and depth second, luminance and palette third, then fine detail and cost. With no external reference, compare successive takes against the design and label the baseline. Never fabricate target percentages or reduce quality to a single score.

If timing drifts, fix the clock or marker. If the shape disappears, reduce overlapping fills and check the camera. If the core washes out, trim its area or emission before dimming every layer. If alpha edges look dirty, inspect the mask. Adjust the largest visible mismatch, record again, then check the same beats. Stop when the agreed criteria pass, a real dependency blocks testing, or additional passes stop improving the result. Report unresolved deviations and keep the best take.
