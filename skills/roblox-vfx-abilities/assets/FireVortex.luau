-- Local ModuleScript. Supply a world-space origin, Y up, at the foot of the column.
-- Supply verified Flame, Smoke and Wind URIs. Set Grid, SmokeGrid and WindGrid
-- independently for animated sheets. Leave the corresponding grid nil for static art.
local RunService = game:GetService("RunService")
local tiers = {
    Low = {lanes = 2, embers = 3, rate = 0.55},
    Medium = {lanes = 3, embers = 5, rate = 0.8},
    High = {lanes = 4, embers = 7, rate = 1},
}
local hot = Color3.fromRGB(255, 233, 150)
local orange = Color3.fromRGB(255, 105, 19)
local red = Color3.fromRGB(155, 26, 18)
local ash = Color3.fromRGB(55, 39, 55)
local function smooth(u)
    u = math.clamp(u, 0, 1)
    return u*u*(3 - 2*u)
end

local function part(parent, name, frame)
    local p = Instance.new("Part")
    p.Name, p.CFrame = name, frame
    p.Size = Vector3.new(0.1, 0.1, 0.1)
    p.Anchored, p.CastShadow, p.Transparency = true, false, 1
    p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
    p.Parent = parent
    return p
end

local function source(host, name, texture, colors, life, size, alpha, speed, grid)
    local a = Instance.new("Attachment")
    a.Name, a.Parent = name, host
    local e = Instance.new("ParticleEmitter")
    e.Enabled, e.Rate = false, 0
    e.Name, e.Texture, e.Color = name, texture, colors
    if grid then
        e.FlipbookLayout = grid
        e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
    end
    e.EmissionDirection = Enum.NormalId.Front
    e.SpreadAngle = Vector2.new(12, 12)
    e.Lifetime, e.Speed = NumberRange.new(0.75 * life, life), speed
    e.LockedToPart, e.VelocityInheritance = false, 0
    e.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, size * 0.35),
        NumberSequenceKeypoint.new(0.42, size),
        NumberSequenceKeypoint.new(1, size * 0.6),
    })
    e.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.14, alpha),
        NumberSequenceKeypoint.new(0.54, alpha + 0.16),
        NumberSequenceKeypoint.new(1, 1),
    })
    e.Parent = a
    return e
end

local function aim(e, position, velocity, rate)
    e.Parent.CFrame = CFrame.lookAt(position, position + velocity)
    e.Rate = rate
    e.Enabled = rate > 0
end

return function(origin, tier, art, container)
    assert(typeof(origin) == "CFrame", "Expected a world CFrame")
    local budget = tiers[tier] or tiers.Medium
    art = art or {}
    local folder = Instance.new("Folder")
    folder.Name = "VFX_FireVortex"
    local root = part(folder, "Flow", origin)
    local flameColors = ColorSequence.new({
        ColorSequenceKeypoint.new(0, hot),
        ColorSequenceKeypoint.new(0.38, orange),
        ColorSequenceKeypoint.new(1, red),
    })
    local function flameStyle(e)
        e.LightInfluence = 0
        e.LightEmission = if art.Flame then 0.15 else 0.82
        e.Brightness = if art.Flame then 1.3 else 2.4
    end
    local lanes, embers = {}, {}
    for i = 1, budget.lanes do
        local fire = source(root, "Flame" .. i, art.Flame or "rbxasset://textures/particles/fire_main.dds",
            flameColors, 0.48, 2.2 + 1.6*i/budget.lanes, 0.07, NumberRange.new(3, 6), art.Flame and art.Grid)
        flameStyle(fire)
        fire.Acceleration = origin.UpVector * 6
        fire.Squash = NumberSequence.new(0.45)
        fire.Orientation = Enum.ParticleOrientation.VelocityParallel
        lanes[i] = fire
    end
    local core = source(root, "Foot", art.Flame or "rbxasset://textures/particles/fire_main.dds",
        flameColors, 0.46, 2.65, 0.11, NumberRange.new(6, 9), art.Flame and art.Grid)
    flameStyle(core)
    local smoke = source(root, "Exhaust", art.Smoke or "rbxasset://textures/particles/smoke_main.dds",
        ColorSequence.new(Color3.fromRGB(155, 84, 62), ash), 0.68, 3.6, 0.49, NumberRange.new(2, 4),
        art.Smoke and art.SmokeGrid)
    smoke.LightEmission, smoke.Drag = 0, 1.3
    smoke.RotSpeed = NumberRange.new(-60, 30)
    smoke.Size = NumberSequence.new(1.2, 4.2)
    local wind = source(root, "Inflow", art.Wind or "rbxasset://textures/particles/smoke_main.dds",
        ColorSequence.new(Color3.fromRGB(211, 172, 130), orange), 0.28, 1.4, 0.63, NumberRange.new(8, 11),
        art.Wind and art.WindGrid)
    wind.Orientation = Enum.ParticleOrientation.VelocityParallel
    wind.Squash = NumberSequence.new(-1.6)
    for i = 1, budget.embers do
        local p = part(folder, "Cinder" .. i, origin)
        p.Material, p.Shape = Enum.Material.Neon, Enum.PartType.Wedge
        embers[i] = p
    end

    -- Two tapered contours keep the funnel legible between particle clusters.
    local contours = {}
    for side = 1, 2 do
        local points = {}
        for j = 0, 5 do
            local a = Instance.new("Attachment")
            a.Name, a.Parent = "Edge" .. side .. "_" .. j, root
            if j > 0 then
                local b = Instance.new("Beam")
                b.Attachment0, b.Attachment1 = points[j].anchor, a
                b.FaceCamera, b.Segments = true, 5
                local width = if side == 1 then 0.4 else 0.19
                b.Width0 = width * math.sin(math.pi*(j-1)/5)
                b.Width1 = width * math.sin(math.pi*j/5)
                b.Color = ColorSequence.new(if side == 1 then orange else red)
                b.LightEmission, b.Transparency, b.Parent = 0.1, NumberSequence.new(1), a
                points[j].beam = b
            end
            points[j+1] = {anchor = a}
        end
        contours[side] = points
    end

    local t, release, drainedAt, connection = 0, nil, nil, nil
    local tail = math.max(core.Lifetime.Max, smoke.Lifetime.Max, wind.Lifetime.Max, lanes[1].Lifetime.Max)
    local function cancel()
        release = release or t
    end
    local function update(dt)
        t += dt
        if t >= 1.55 then release = release or 1.55 end
        local decay = if release then t - release else 0
        if not folder.Parent or not root.Parent or (drainedAt and t - drainedAt >= tail) then
            if connection then connection:Disconnect() end
            folder:Destroy()
            return
        end
        if drainedAt then return end
        if decay >= 0.32 then drainedAt = t end
        -- Freeze growth at interruption. Keep the flow moving through the fade.
        local age = release or t
        local lift = smooth((age - 0.16) / 0.67)
        local energy = smooth(age / 0.21) * (1 - smooth(decay / 0.32))
        local spin = t * 5.4
        aim(core, Vector3.new(0, 0.16, 0), Vector3.new(0.05, 1, 0), 24 * budget.rate * energy)
        local edgeFade = NumberSequence.new(1 - 0.85 * energy * lift)
        for side, points in ipairs(contours) do
            for j, node in ipairs(points) do
                local h = lift * (j-1)/5
                local theta = spin - h*7.4 + (if side == 1 then 0 else 0.62)
                local out = Vector3.new(math.cos(theta), 0, math.sin(theta))
                local radius = 0.5 + h*h*3.35
                local tangent = out*(6.7*h) + Vector3.new(-out.Z,0,out.X)*(-radius*7.4) + Vector3.yAxis*8
                node.anchor.Position = out*radius + Vector3.yAxis*(0.24 + h*8)
                node.anchor.Axis = tangent.Unit
                local handle = tangent.Magnitude * lift / 15
                if node.beam then
                    node.beam.CurveSize0 = handle
                    node.beam.Transparency = edgeFade
                end
                if j > 1 then points[j-1].beam.CurveSize1 = handle end
            end
        end
        for i, fire in ipairs(lanes) do
            -- Lift successive bands and keep a hot column between floor and crown.
            local u = (i - 0.45) / #lanes
            local h = lift * (0.9*u + 0.035*math.sin(t*7 + i))
            local theta = spin - h * 7.4 + 0.6
            local out = Vector3.new(math.cos(theta), 0, math.sin(theta))
            local tangent = Vector3.new(-out.Z, 0, out.X)
            local pos = out * (0.44 + h*h*3.25) + Vector3.yAxis * (0.3 + 8*h)
            local weight = smooth((age - 0.26*u) / 0.17)
            aim(fire, pos, tangent*0.95 + Vector3.yAxis, 43 * budget.rate * weight * energy)
        end
        local radial = Vector3.new(math.cos(spin), 0, math.sin(spin))
        local tangent = Vector3.new(-radial.Z, 0, radial.X)
        aim(wind, radial*3 + Vector3.yAxis*0.24, tangent - radial*1.4 + Vector3.yAxis*0.3,
            20 * budget.rate * energy * (1 - 0.65*lift))
        aim(smoke, Vector3.new(0, 0.7 + 7.25*lift, 0.9), Vector3.new(0.45, 1, 0.28),
            10 * budget.rate * smooth((age - 0.52)/0.35) * (1 - smooth(decay/0.25)))
        for i, p in ipairs(embers) do
            local u = (t * 0.96 + (i-1)/#embers) % 1
            local theta = spin + 1.6*u + i*2.4
            local radius = 0.6 + lift*u*u*3.25
            local pos = Vector3.new(math.cos(theta)*radius, 0.22 + 9*lift*u, math.sin(theta)*radius)
            local dir = Vector3.new(-math.sin(theta), 0.8, math.cos(theta))
            p.CFrame = origin * CFrame.lookAt(pos, pos + dir)
            p.Size = Vector3.new(0.11, 0.16, 0.45 + 0.95*lift)
            p.Color = hot:Lerp(orange, u)
            p.Transparency = 1 - 0.92 * energy * smooth(u/0.14) * smooth((1-u)/0.25)
        end
    end
    folder.Parent = container or workspace
    update(0)
    connection = RunService.PreRender:Connect(update)
    return cancel
end
