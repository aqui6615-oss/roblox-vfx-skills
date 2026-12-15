-- Local ModuleScript. Cosmetic star in the contact frame's XY plane.
local RunService = game:GetService("RunService")
local counts = { Low = 5, Medium = 9, High = 14 }

return function(contactFrame, tier, tint, container, clock)
    assert(typeof(contactFrame) == "CFrame" and typeof(tint) == "Color3", "Expected CFrame and Color3")
    local host = Instance.new("Part")
    host.Name = "VFX_Star"
    host.Size, host.CFrame = Vector3.new(0.1, 0.1, 0.1), contactFrame
    host.Anchored, host.Transparency, host.CastShadow = true, 1, false
    host.CanCollide, host.CanTouch, host.CanQuery = false, false, false
    local rays = {}
    for i = 1, counts[tier] or counts.Medium do
        local a, b = Instance.new("Attachment"), Instance.new("Attachment")
        a.Parent, b.Parent = host, host
        local beam = Instance.new("Beam")
        beam.FaceCamera, beam.Segments = true, 1
        beam.Attachment0, beam.Attachment1 = a, b
        beam.Width1, beam.LightEmission = 0, 0.78
        beam.Color = ColorSequence.new(tint:Lerp(Color3.new(1,1,1), 0.85), tint)
        beam.Transparency = NumberSequence.new(1)
        beam.Parent = a
        -- Add rays in golden-angle order so Low keeps the same main silhouette.
        local angle = (i-1) * 2.399963 + 0.24
        local length = if i <= 3 then 5.5 - i*0.55 else 1.4 + (i % 4)*0.43
        rays[i] = {a, b, beam, Vector3.new(math.cos(angle), math.sin(angle), 0) * length}
    end
    host.Parent = container or workspace
    local elapsed, connection = 0, nil
    local stopped, release = false, nil
    local function cancel()
        release = release or 0
    end
    local function dispose()
        if stopped then return end
        stopped = true
        if connection then connection:Disconnect() end
        host:Destroy()
    end
    local function update(dt)
        if release then
            release += dt
        elseif clock then
            local valid, age = pcall(clock)
            if not valid or type(age) ~= "number" or not (age >= 0) then dispose() return end
            elapsed = age
        else
            elapsed += dt
        end
        if elapsed >= 0.36 or (release and release >= 0.14) or not host.Parent then dispose() return end
        local alpha = math.clamp((elapsed - 0.07)/0.29, 0, 1)
        local u = (release or 0)/0.14
        local gain = (1 - alpha*alpha*(3 - 2*alpha)) * (1 - u*u*(3 - 2*u))
        for i, ray in ipairs(rays) do
            local delay = if i <= 3 then 0 else 0.011 * (i % 4)
            local spread = 1 - (1 - math.clamp((elapsed-delay)/0.07, 0, 1))^3
            ray[1].Position = ray[4] * (0.07 + alpha * 0.86) * spread
            ray[2].Position = ray[4] * (1 + 0.14 * alpha) * spread
            ray[3].Width0 = (if i <= 3 then 0.29 else 0.11) * spread * (1-alpha)
            ray[3].Transparency = NumberSequence.new(1 - 0.94 * spread * gain)
        end
    end
    update(0)
    if not stopped then connection = RunService.PreRender:Connect(update) end
    return cancel
end
