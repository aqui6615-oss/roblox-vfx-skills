# One clock for a combined move

Use this example to coordinate the camera with body motion. Leave the optional contact callback unset for ordinary camera and pose work. Only the ability skill supplies a burst when the brief calls for one. Use the animation as the source of time when a clip already exists. Preserve its keys and inspect its speed and fade behavior. For a single non-looping performance, bind callbacks first and start the shot from the same origin as the track. Scale authored shot times to that clip before starting. Preview the last frame long enough to see the handoff.

The following example assumes the caller already loaded an authorized `AnimationTrack`, obtained `root` and `shots`, and imported the Shots template. It illustrates the clock and cancellation contract. For a smaller request use just the relevant hook.

```luau
local function direct(track, root, shots, onImpact)
    local stopShot, stopBurst
    local connections = {}
    local closed = false
    local function stop()
        if closed then return end
        closed = true
        for _, c in ipairs(connections) do c:Disconnect() end
        if stopBurst then stopBurst() end
        if stopShot then stopShot() end
    end
    local function clock()
        return track.TimePosition
    end
    if onImpact then
        table.insert(connections, track:GetMarkerReachedSignal("Impact"):Connect(function()
            if closed then return end
            if stopBurst then stopBurst() end
            local start = clock()
            stopBurst = onImpact(function() return clock() - start end)
        end))
    end
    table.insert(connections, track.Stopped:Connect(stop))
    table.insert(connections, root.Destroying:Connect(stop))
    track:Play()
    stopShot = Shots.play(root, shots, nil, clock)
    return stop
end
```

Use `direct(track, root, shots)` for camera and pose playback. Only when a contact effect is explicitly requested, pass a fourth argument such as `function(age) return Burst(sampleContact(), tier, tint, nil, age) end` from the ability module. This callback must return a cancellation function or nil.

If the track is already running, omit `track:Play()` and join at its current phase. Do not play a second copy or synthesize a missed impact. Use the project's existing cue source for animations without markers. The caller owns the track and input. Release on cancellation, respawn or scene replacement. A presentation-only skip may stop the camera while preserving the underlying animation.

Clock callbacks return elapsed seconds. Pausing a clip holds the effect and shot at their current samples. A backwards seek requires cancelling and rebuilding affected transient layers. Leave room for the 0.18 s camera handoff before a normal track stop. If the camera controller knows its live return pose, adapt the template to blend to that pose instead of the stationary preview snapshot.
