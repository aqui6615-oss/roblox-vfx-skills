-- Local ModuleScript. Keep the returned stop and resume handles per character.
local RunService = game:GetService("RunService")
local tiers = {
    Low = {segments = 8, rate = 5},
    Medium = {segments = 14, rate = 9},
    High = {segments = 22, rate = 14},
}
local function point(phase, anime)
    local t = 2 * math.pi * phase
    -- Lift the crossing above the head even when the camera is behind the character.
    local height = 1.65 + 1.1 * math.sin(2*t)
    if anime then height += 2.15 * math.cos(t)^2 end
    return Vector3.new(3.35 * math.sin(t), height, 1.45 + 1.05 * math.cos(t))
end

return function(character, tier, tint, texture, grid, style)
    style = style or {}
    assert(style.LoopFPS == nil or style.LoopFPS == 12 or style.LoopFPS == 15, "Use 12 or 15 FPS")
    local hum = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    assert(hum and hum.RigType == Enum.HumanoidRigType.R6 and root, "Expected an R6 character")
    assert(typeof(tint) == "Color3", "Expected Color3")
    local budget = tiers[tier] or tiers.Medium
    local count = budget.segments
    local rim = style.Pale or tint:Lerp(Color3.new(1, 1, 1), 0.72)
    local deep = style.Deep or tint:Lerp(Color3.fromRGB(22, 12, 58), 0.8)
    local tip = Instance.new("Part")
    tip.Name, tip.Shape, tip.Material = "VFX_Orbit", Enum.PartType.Ball, Enum.Material.Neon
    tip.Anchored, tip.CastShadow, tip.Transparency = true, false, 1
    tip.CanCollide, tip.CanTouch, tip.CanQuery = false, false, false
    tip.Color = rim
    local points, beams, outlines = {}, {}, {}
    for i = 1, count + 1 do
        local a = Instance.new("Attachment")
        a.Name, a.Parent = "Orbit_" .. i, tip
        points[i] = a
        if i > 1 then
            local beam = Instance.new("Beam")
            local u = (i - 2) / count
            beam.Attachment0, beam.Attachment1 = points[i-1], a
            beam.FaceCamera, beam.Segments = true, 1
            beam.Width0 = 0.14 * (1 - u)
            beam.Width1 = 0.14 * (1 - (i-1)/count)
            beam.Color = ColorSequence.new(tint:Lerp(rim, (1-u)^4))
            beam.Transparency = NumberSequence.new(1)
            beam.LightEmission = 0.45
            beam.Parent = a
            beams[i-1] = beam
            if style.Anime then
                beam.LightEmission = 0.18
                beam.Segments = if tier == "Low" then 3 else 4
                if tier ~= "Low" then
                    local outline = beam:Clone()
                    outline.Name, outline.LightEmission = "Outline", 0
                    outline.Color, outline.ZOffset = ColorSequence.new(deep), -0.035
                    outline.Width0, outline.Width1 = beam.Width0*1.2, beam.Width1*1.2
                    outline.Parent = a
                    outlines[i-1] = outline
                end
            end
        end
    end
    local wake = Instance.new("ParticleEmitter")
    wake.Name, wake.Enabled, wake.Rate = "Drift", false, 0
    wake.Texture = texture or "rbxasset://textures/particles/sparkles_main.dds"
    if texture and grid then
        -- Each drifting particle plays once. The orbit itself loops independently.
        wake.FlipbookLayout = grid
        if style.LoopFPS then
            wake.FlipbookMode = Enum.ParticleFlipbookMode.Loop
            wake.FlipbookFramerate = NumberRange.new(style.LoopFPS)
        else
            wake.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
        end
    end
    wake.Speed, wake.SpreadAngle = NumberRange.new(0.8, 1.6), Vector2.new(38, 38)
    wake.Lifetime = NumberRange.new(0.24, 0.42)
    wake.LockedToPart, wake.LightEmission = false, 0.35
    wake.Color = ColorSequence.new(rim, tint:Lerp(Color3.new(0,0,0), 0.34))
    wake.Size = NumberSequence.new(0.34, 0.08)
    wake.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.16, 0.18),
        NumberSequenceKeypoint.new(0.58, 0.52),
        NumberSequenceKeypoint.new(1, 1),
    })
    wake.Parent = points[1]
    local ink
    if style.Anime then
        wake.LightInfluence, wake.LightEmission, wake.Brightness, wake.ZOffset = 0, 0.85, 1.5, 0.08
        wake.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, rim),
            ColorSequenceKeypoint.new(0.42, tint),
            ColorSequenceKeypoint.new(1, deep),
        })
        wake.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.12, 0.42),
            NumberSequenceKeypoint.new(0.5, 0.25),
            NumberSequenceKeypoint.new(1, 0),
        })
        ink = wake:Clone()
        ink.Name, ink.Color = "Ink", ColorSequence.new(deep)
        ink.LightEmission, ink.Brightness, ink.ZOffset = 0, 1, -0.1
        ink.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.12, 0.49),
            NumberSequenceKeypoint.new(0.5, 0.29),
            NumberSequenceKeypoint.new(1, 0),
        })
        ink.Parent = points[1]
    end

    local phase, level, drained, connection = 0, 0, 0, nil
    local active, finished = true, false
    local function stop()
        active = false
    end
    local function resume()
        if finished then return false end
        active, drained = true, 0
        return true
    end
    local function dispose()
        finished = true
        if connection then connection:Disconnect() end
        tip:Destroy()
    end
    local previous, lastGain = root.Position, nil
    local function update(dt)
        if root.Parent ~= character or not character.Parent or hum.Parent ~= character
            or hum.Health <= 0 or not tip.Parent then
            dispose()
            return
        end
        if (root.Position - previous).Magnitude > 24 then
            wake:Clear()
            if ink then ink:Clear() end
        end
        previous = root.Position
        phase = (phase + dt/4) % 1
        if not active and level == 0 then
            drained += dt
            if drained >= wake.Lifetime.Max then dispose() return end
        end
        level = math.clamp(level + (if active then dt/0.24 else -dt/0.32), 0, 1)
        local gain = level*level*(3 - 2*level)
        local center = point(phase, style.Anime)
        tip.CFrame = root.CFrame * CFrame.new(center)
        tip.Size = Vector3.one * (0.08 + 0.27*gain)
        tip.Transparency = 1 - 0.94 * gain
        for i, a in ipairs(points) do
            local u = phase - 0.48 * (i-1) / count
            a.Position = point(u, style.Anime) - center
            if style.Anime then
                local angle = 2 * math.pi * u
                local tangent = Vector3.new(-3.35 * math.cos(angle),
                    2.15 * math.sin(2*angle) - 2.2 * math.cos(2*angle), 1.05 * math.sin(angle))
                a.Axis = tangent.Unit
                local handle = tangent.Magnitude * 2 * math.pi * 0.48 / (3*count)
                if beams[i] then beams[i].CurveSize0 = handle end
                if beams[i-1] then beams[i-1].CurveSize1 = handle end
                if outlines[i] then outlines[i].CurveSize0 = handle end
                if outlines[i-1] then outlines[i-1].CurveSize1 = handle end
            end
        end
        if gain ~= lastGain then
            lastGain = gain
            for i, beam in ipairs(beams) do
                local u = (i-1) / count
                beam.Transparency = NumberSequence.new(1 - gain * (0.94 - 0.80*u*u))
                if outlines[i] then outlines[i].Transparency = beam.Transparency end
            end
        end
        local camera = workspace:IsA("Workspace") and workspace.CurrentCamera
        local distance = if camera then (camera.CFrame.Position - root.Position).Magnitude else 0
        local rate = budget.rate * gain * math.clamp((75 - distance)/20, 0, 1)
        wake.Rate, wake.Enabled = rate, rate > 0
        if ink then
            ink.Rate = rate * (if tier == "Low" then 0.4 else 0.8)
            ink.Enabled = ink.Rate > 0
        end
    end
    tip.Parent = workspace
    update(0)
    if not finished then connection = RunService.PreRender:Connect(update) end
    return stop, resume
end
