-- Local ModuleScript. Call once at the start of a cast or transformation.
-- Supply a sampled world CFrame, verified static Image URIs and an optional clean ring mesh.
local RunService = game:GetService("RunService")
local budgets = {Low = 3, Medium = 6, High = 9}
local currentView
local function outQuint(u)
    return 1 - (1 - math.clamp(u, 0, 1))^5
end

local function emitter(parent, name, uri, colors, life, peak)
    local e = Instance.new("ParticleEmitter")
    e.Name, e.Enabled, e.Rate = name, false, 0
    e.Texture, e.Color = uri, colors
    e.LightInfluence, e.LightEmission, e.Brightness = 0, 0.86, 1.6
    e.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.12, peak),
        NumberSequenceKeypoint.new(0.5, peak*0.6), NumberSequenceKeypoint.new(1, 0),
    })
    e.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.08, 0.05),
        NumberSequenceKeypoint.new(0.44, 0.25), NumberSequenceKeypoint.new(1, 1),
    })
    e.Lifetime, e.Speed = NumberRange.new(life), NumberRange.new(0)
    e.Parent = parent
    return e
end

local function gather(root, uri, colors, duration, count)
    if not uri or duration <= 0 then return end
    for i = 1, count do
        local a = Instance.new("Attachment")
        a.CFrame = CFrame.Angles(0, i*2*math.pi/count, 0) * CFrame.new(0, 0.3, 3)
        a.Parent = root
        local e = emitter(a, "Gather", uri, colors, duration, 0.55)
        e.EmissionDirection = Enum.NormalId.Front
        e.Speed = NumberRange.new(3/duration)
        e:Emit(1)
    end
end

local function flash(anchor, uri)
    if not uri then return end
    local e = emitter(anchor, "Flash", uri, ColorSequence.new(Color3.new(1,1,1)), 2/60, 4)
    e.ZOffset, e.Brightness = 0.18, 2
    e:Emit(1)
end

local function streaks(anchor, uri, colors, count)
    if not uri then return end
    local e = emitter(anchor, "Streaks", uri, colors, 0.24, 0.55)
    e.Speed, e.SpreadAngle = NumberRange.new(14, 23), Vector2.new(23, 23)
    e.Orientation = Enum.ParticleOrientation.VelocityParallel
    e.Squash = NumberSequence.new(-2)
    e:Emit(count)
end

local function sparks(anchor, uri, colors, count)
    if not uri then return end
    local e = emitter(anchor, "Sparks", uri, colors, 0.54, 0.26)
    e.Speed, e.SpreadAngle = NumberRange.new(8, 16), Vector2.new(105, 105)
    e.Drag, e.Acceleration = 1.4, Vector3.new(0, -34, 0)
    e:Emit(count)
end

local function shockwave(root, template, color)
    if not template then return end
    -- Clone only an inert, flat XZ ring with no scripts, joints or effects.
    local ring = template:Clone()
    ring.Name, ring.Anchored, ring.CastShadow = "Wave", true, false
    ring.CanCollide, ring.CanTouch, ring.CanQuery = false, false, false
    ring.Material, ring.Color, ring.Transparency = Enum.Material.Neon, color, 1
    ring.CFrame = root.CFrame * CFrame.new(0, 0.06, 0)
    ring.Parent = root
    return function(age, strength)
        local u = math.clamp(age/0.42, 0, 1)
        local width = 0.2 + 10*outQuint(u)
        ring.Size = Vector3.new(width, 0.08, width)
        ring.Transparency = 1 - strength * outQuint(u/0.12) * (1-u*u)
    end
end

local function pulse(anchor, color)
    local light = Instance.new("PointLight")
    light.Name, light.Color, light.Range = "Pulse", color, 9
    light.Shadows, light.Brightness, light.Parent = false, 0, anchor
    return function(age, strength)
        light.Brightness = 3 * math.exp(-18*age) * strength
        light.Enabled = light.Brightness > 0.01
    end
end

-- Own one local view impulse. Restore only values this module still controls.
local function impactView(options, high)
    local camera, track = options.Camera, options.Track
    if not camera and not track then return end
    if currentView then currentView() end
    local reduced = options.ReducedFlash
    local motion = camera and not options.ReducedMotion
    local fov, pose, writtenFov, writtenPose, bloom, grade, speed
    local mask = camera and not reduced and options.Vignette
    local originalMask = mask and mask.ImageTransparency
    local lastMask
    if camera and not reduced and high then
        bloom = Instance.new("BloomEffect")
        bloom.Intensity, bloom.Size, bloom.Threshold = 0, 28, 1.05
        bloom.Parent = camera
    end
    if camera and not reduced and (high or options.Monochrome) then
        grade = Instance.new("ColorCorrectionEffect")
        grade.Parent = camera
    end
    if track and not options.ReducedMotion and track.IsPlaying and track.Speed ~= 0 then
        speed = track.Speed
        track:AdjustSpeed(0)
    end
    local function resume()
        if speed and track.IsPlaying and track.Speed == 0 then track:AdjustSpeed(speed) end
        speed = nil
    end
    local function clear()
        if currentView ~= clear then return end
        currentView = nil
        resume()
        if writtenFov and camera.FieldOfView == writtenFov then camera.FieldOfView = fov end
        if writtenPose and camera.CFrame == writtenPose then camera.CFrame = pose end
        if mask and mask.ImageTransparency == lastMask then mask.ImageTransparency = originalMask end
        if bloom then bloom:Destroy() end
        if grade then grade:Destroy() end
    end
    currentView = clear
    return function(age)
        if currentView ~= clear then return end
        if age >= 3/60 then resume() end
        if age >= 0.3 or (camera and workspace:IsA("Workspace") and workspace.CurrentCamera ~= camera) then
            clear()
            return
        end
        local gain = 1 - outQuint(age/0.3)
        if motion then
            if camera.FieldOfView ~= writtenFov then fov = camera.FieldOfView end
            if camera.CFrame ~= writtenPose then pose = camera.CFrame end
            camera.FieldOfView = math.min(120, fov + 10*gain)
            local shake = 0.075 * math.exp(-20*age) * math.clamp((0.22-age)/0.04, 0, 1)
            camera.CFrame = pose * CFrame.new(math.sin(117*age)*shake, math.cos(83*age)*shake, 0)
            writtenFov, writtenPose = camera.FieldOfView, camera.CFrame
        end
        if mask then
            mask.ImageTransparency = originalMask * (1 - 0.38*gain)
            lastMask = mask.ImageTransparency
        end
        if bloom then bloom.Intensity = 0.8 * gain end
        if grade then
            local ink = if options.Monochrome then 1-outQuint((age-0.06)/0.15) else 0
            grade.Contrast = ink + (1-ink)*0.22*gain
            grade.Saturation = -ink + (1-ink)*0.15*gain
            grade.Brightness = 0.1*ink
        end
    end, clear
end

return function(frame, tier, options)
    local o = options or {}
    local duration = o.Charge or 0.4
    assert(typeof(frame) == "CFrame" and duration >= 0 and duration <= 0.6, "Expected a CFrame and 0 to 0.6 s charge")
    if o.Ring then
        assert(o.Ring:IsA("MeshPart") and o.Ring.Archivable and #o.Ring:GetChildren() == 0, "Use a bare ring MeshPart")
    end
    local pal = o.Palette or {}
    local hot = pal.Pale or Color3.fromRGB(255,242,194)
    local mid = pal.Mid or Color3.fromRGB(255,106,0)
    local deep = pal.Deep or Color3.fromRGB(58,10,0)
    local colors = ColorSequence.new({
        ColorSequenceKeypoint.new(0, hot), ColorSequenceKeypoint.new(0.4, mid),
        ColorSequenceKeypoint.new(1, deep),
    })
    local count = budgets[tier] or budgets.Medium
    local root = Instance.new("Part")
    root.Name, root.Transparency, root.Anchored, root.CastShadow = "VFX_Impact", 1, true, false
    root.CanCollide, root.CanTouch, root.CanQuery = false, false, false
    root.Size, root.CFrame = Vector3.one*0.1, frame
    local anchor = Instance.new("Attachment")
    anchor.Name, anchor.Parent = "Peak", root
    root.Parent = o.Container or workspace
    local function nearby()
        local c = workspace:IsA("Workspace") and workspace.CurrentCamera
        return not c or (c.CFrame.Position-frame.Position).Magnitude < (o.DetailDistance or 75)
    end
    if nearby() then gather(root, o.Gather, colors, duration, count) end
    local t, fired, stoppedAt, connection = 0, false, nil, nil
    local wave, light, view, clearView
    local function cancel()
        stoppedAt = stoppedAt or t
        if clearView then clearView() end
    end
    local function update(dt)
        t += dt
        local age = t - duration
        if not root.Parent or age >= 0.68 or (stoppedAt and t-stoppedAt >= 0.62) then
            cancel()
            if connection then connection:Disconnect() end
            root:Destroy()
            return
        end
        if age < 0 then return end
        if not fired and not stoppedAt then
            fired = true
            wave = shockwave(root, o.Ring, mid)
            if nearby() and age < 0.12 then
                if not o.ReducedFlash and age < 0.05 then
                    flash(anchor, o.Flash)
                    if tier ~= "Low" then light = pulse(anchor, mid) end
                end
                streaks(anchor, o.Streak, colors, count)
                sparks(anchor, o.Spark, colors, count)
                if age < 0.05 then view, clearView = impactView(o, tier == "High") end
            end
        end
        local strength = if stoppedAt then 1-outQuint((t-stoppedAt)/0.14) else 1
        if wave then wave(age, strength) end
        if light then light(age, strength) end
        if view then view(age) end
    end
    connection = RunService.PreRender:Connect(update)
    update(0)
    return cancel
end
