-- Camera math and ownership only. The production supplies every path and target.
local Framing = {}

function Framing.follow(curves, pivot, points, u)
    return pivot:PointToWorldSpace(curves.bezier(points[1], points[2], points[3], points[4], u))
end

-- focus is the centre of the intended safe rectangle. depth is its near-side extent.
function Framing.fit(view, viewport)
    assert(viewport.X > 0 and viewport.Y > 0 and view.fov >= 1 and view.fov <= 120,
        "Expected a usable viewport and vertical FOV")
    assert(view.half.X >= 0 and view.half.Y >= 0 and view.depth >= 0, "Invalid bounds")
    local slope = math.tan(math.rad(view.fov)/2)
    local fit = view.depth + math.max(view.half.Y, view.half.X*viewport.Y/viewport.X)/slope
    local v = view.eye - view.focus
    assert(v.Magnitude > 0, "Coincident eye and target")
    local eye = view.focus + v.Unit * math.max(fit, v.Magnitude)
    assert((eye-view.focus):Cross(view.up).Magnitude > 0, "Degenerate camera up vector")
    return {frame = CFrame.lookAt(eye, view.focus, view.up), focus = view.focus, fov = view.fov,
        minimum = fit}
end

function Framing.sweep(world, params, radius, clearance)
    assert(radius > 0 and clearance >= 0, "Expected a sphere radius and clearance")
    return function(focus, offset)
        local hit = world:Spherecast(focus, radius, offset, params)
        return if hit then math.max(0, hit.Distance - clearance) else offset.Magnitude
    end
end

local function constrain(view, sweep)
    local offset = view.frame.Position - view.focus
    local distance = offset.Magnitude
    if distance == 0 then return nil end
    local free = sweep(view.focus, offset)
    local epsilon = math.max(1, view.focus.Magnitude, view.minimum) * 2^-22
    if free <= 0 or free + epsilon < view.minimum then return nil end
    local eye = view.focus + offset.Unit * math.min(free, distance)
    return {frame = view.frame.Rotation + eye, focus = view.focus, fov = view.fov, minimum = view.minimum}
end

local function blend(a, b, u)
    if u >= 1 then return b end
    local frame = a.frame:Lerp(b.frame, u)
    local da = (a.frame.Position-a.focus).Magnitude
    local db = (b.frame.Position-b.focus).Magnitude
    return {frame = frame, fov = a.fov+(b.fov-a.fov)*u,
        focus = frame.Position + frame.LookVector * (da+(db-da)*u),
        minimum = a.minimum+(b.minimum-a.minimum)*u}
end

-- options.gameView obtains a fresh controller solution for the current character.
-- An external lease covers camera type, subject, FOV mode, input and UI.
function Framing.attach(clock, options)
    local camera = options.camera
    assert(options.finish >= clock.time and options.duration > 0 and options.duration < math.huge,
        "Define the end of the take and a positive return interval")
    local started, source, last, released, cancel
    local function write(view)
        camera.CFrame = view.frame
        camera.Focus = CFrame.new(view.focus)
        camera.FieldOfView = view.fov
        last = view
    end
    local function done()
        if released then return end
        released = true
        if options.owns() then options.release() end
    end
    local function stop()
        done()
        if cancel then cancel() end
    end
    local function sample(t, dt)
        if released then return end
        if not options.owns() then stop() return end
        if last and dt == 0 then return end
        if not started and t >= options.finish then
            started = options.finish
            source = last
        end
        local view
        if started then
            local current = options.gameView()
            if not current then stop() return end
            local u = math.clamp((t-started)/options.duration, 0, 1)
            view = if source and u < 1 then blend(source, current, options.ease(u)) else current
        else
            view = Framing.fit(options.direct(t), options.viewport())
        end
        local safe = constrain(view, options.sweep)
        if not safe then
            local alt = options.reframe(t, view, started ~= nil)
            safe = alt and constrain(alt, options.sweep)
        end
        if not safe then stop() return end
        write(safe)
        if started and t >= started + options.duration then stop() end
    end
    cancel = clock:bind(sample, done)
    if released then cancel() end
    local function skip()
        if not released and not started then started, source = clock.time, last end
    end
    return skip, cancel
end

return Framing
