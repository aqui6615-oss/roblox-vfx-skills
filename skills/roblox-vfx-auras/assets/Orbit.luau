-- Local ModuleScript. The caller owns one stop handle per active character.
local RunService = game:GetService("RunService")
local counts = { Low = 8, Medium = 14, High = 22 }
local tau = math.pi * 2

local function point(phase)
    local t = tau * phase
    -- Positive local Z puts the crossing behind the face.
    return Vector3.new(3.35 * math.sin(t), 1.65 + 1.1 * math.sin(2*t), 1.45 + 1.05 * math.cos(t))
end

return function(character, tier, tint)
    local hum = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    assert(hum and hum.RigType == Enum.HumanoidRigType.R6 and root, "Expected an R6 character")
    assert(typeof(tint) == "Color3", "Expected Color3")
    local count = counts[tier] or counts.Medium
    local points = {}
    for i = 1, count + 1 do
        local a = Instance.new("Attachment")
        a.Name = "Orbit_" .. i
        a.Parent = root
        points[i] = a
        if i > 1 then
            local beam = Instance.new("Beam")
            local u = (i - 2) / count
            beam.Attachment0, beam.Attachment1 = points[i-1], a
            beam.FaceCamera, beam.Segments = true, 1
            beam.Width0 = 0.16 * (1 - u)
            beam.Width1 = 0.16 * (1 - (i-1)/count)
            beam.Color = ColorSequence.new(tint:Lerp(Color3.new(1,1,1), (1-u)^4))
            beam.Transparency = NumberSequence.new(0.06 + 0.80 * u^2)
            beam.LightEmission = 0.65
            beam.Parent = a
        end
    end

    local elapsed, connection = 0, nil
    local stopped = false
    local function stop()
        if stopped then return end
        stopped = true
        if connection then connection:Disconnect() end
        for _, a in ipairs(points) do a:Destroy() end
    end
    local function update(dt)
        if root.Parent ~= character or not character.Parent or hum.Parent ~= character or hum.Health <= 0 then
            stop()
            return
        end
        elapsed = (elapsed + dt) % 4
        for i, a in ipairs(points) do
            if not a.Parent then stop() return end
            a.Position = point(elapsed / 4 - 0.48 * (i-1) / count)
        end
    end
    update(0)
    if not stopped then connection = RunService.PreRender:Connect(update) end
    return stop
end
