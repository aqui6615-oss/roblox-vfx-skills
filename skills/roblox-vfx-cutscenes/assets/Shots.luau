-- Local ModuleScript. Use one module instance for all shots of a given viewer.
local RunService = game:GetService("RunService")
local Shots = {}
local v = Vector3.new
local active
Shots.example = {
    {time = 0, eye = v(3, 2, -7), focus = v(0, 1, 0), fov = 56},
    {time = 0.52, eye = v(2, 1.6, -5), focus = v(0, 1, 0), fov = 45},
    {time = 0.70, eye = v(5, -0.8, -10), focus = v(0, 1.8, 0), fov = 62, cut = true},
    {time = 1.55, eye = v(8, 1.3, -8), focus = v(0, 2.4, 0), fov = 62},
    {time = 2.40, eye = v(5, 3.2, 9), focus = v(0, 1.2, 0), fov = 70},
}

function Shots.sample(stage, shots, t)
    local left, right = shots[1], nil
    for i = 2, #shots do
        if t < shots[i].time then right = shots[i] break end
        left = shots[i]
    end
    local u = 0
    if right and not right.cut then
        u = math.clamp((t - left.time)/(right.time - left.time), 0, 1)
        u = u*u*(3 - 2*u)
    else
        right = left
    end
    local eye = stage:PointToWorldSpace(left.eye:Lerp(right.eye, u))
    local focus = stage:PointToWorldSpace(left.focus:Lerp(right.focus, u))
    local delta = focus - eye
    assert(delta.Magnitude > 0.01, "Eye intersects focus")
    local up = if math.abs(delta.Unit.Y) > 0.999 then Vector3.zAxis else Vector3.yAxis
    return CFrame.lookAt(eye, focus, up), CFrame.new(focus), left.fov + (right.fov-left.fov)*u
end

function Shots.play(root, shots, onFinish, clock)
    assert(#shots >= 2 and shots[1].time == 0, "Expected shots starting at time zero")
    for i, k in ipairs(shots) do
        assert(i == 1 or k.time > shots[i-1].time, "Shot times must increase")
        assert(k.fov >= 1 and k.fov <= 120 and typeof(k.eye) == "Vector3" and typeof(k.focus) == "Vector3",
            "Invalid shot key")
    end
    if active then active() end
    local camera = assert(workspace.CurrentCamera, "No current camera")
    local actor = assert(root.Parent, "Missing stage actor")
    local humanoid = actor:FindFirstChildOfClass("Humanoid")
    local stage = root.CFrame
    local oldType, oldFov = camera.CameraType, camera.FieldOfView
    local oldFrame, oldFocus = camera.CFrame, camera.Focus
    local connection, elapsed, closed = nil, 0, false
    local handoff = nil
    local function finish()
        if closed then return end
        closed = true
        if connection then connection:Disconnect() end
        if active == finish then
            active = nil
            if workspace.CurrentCamera == camera and camera.CameraType == Enum.CameraType.Scriptable then
                camera.CFrame, camera.Focus, camera.FieldOfView = oldFrame, oldFocus, oldFov
                camera.CameraType = oldType
            end
        end
        if onFinish then onFinish() end
    end
    local function step(dt)
        if root.Parent ~= actor or not actor.Parent or (humanoid and humanoid.Health <= 0)
            or workspace.CurrentCamera ~= camera or camera.CameraType ~= Enum.CameraType.Scriptable then
            finish()
            return
        end
        if handoff then
            handoff += dt
            local u = math.clamp(handoff / 0.18, 0, 1)
            local cf, focus, fov = Shots.sample(stage, shots, shots[#shots].time)
            camera.CFrame, camera.Focus = cf:Lerp(oldFrame, u), focus:Lerp(oldFocus, u)
            camera.FieldOfView = fov + (oldFov-fov)*u
            if u >= 1 then finish() end
            return
        end
        if clock then
            local valid, now = pcall(clock)
            if not valid or type(now) ~= "number" or not (now >= 0 and now < math.huge) then
                finish()
                return
            end
            elapsed = now
        else
            elapsed += dt
        end
        local ok, cf, focus, fov = pcall(Shots.sample, stage, shots, elapsed)
        if not ok then
            finish()
            warn(cf)
            return
        end
        camera.CFrame, camera.Focus, camera.FieldOfView = cf, focus, fov
        -- Let the final composition render before returning camera control.
        if elapsed >= shots[#shots].time then handoff = 0 end
    end
    active = finish
    camera.CameraType = Enum.CameraType.Scriptable
    step(0)
    if not closed then connection = RunService.PreRender:Connect(step) end
    return finish
end

return Shots
