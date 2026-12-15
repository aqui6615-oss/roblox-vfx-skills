-- Generate a single Studio chunk with tools/studio_check.py.
-- Detached objects and manual time steps exercise the templates without changing a place.
local workspace = Instance.new("Folder")
local callbacks = {}
local fake = {}
function fake:Connect(cb)
    callbacks[cb] = true
    return {Disconnect = function() callbacks[cb] = nil end}
end
local game = {}
function game:GetService(name)
    assert(name == "RunService")
    return {PreRender = fake}
end
local function step(dt)
    for cb in pairs(callbacks) do cb(dt) end
end
local function clean()
    assert(next(callbacks) == nil, "connection leak")
    assert(#workspace:GetChildren() == 0, "root leak")
end
local report = {}

-- INSERT MODULES

-- Detached emitters, using a placeholder URI only for checking property routing.
local layout = Enum.ParticleFlipbookLayout
local uri = "rbxasset://textures/particles/sparkles_main.dds"
FireVortex(CFrame.identity, "Medium", {
    Flame = uri, Grid = layout.Grid4x4,
    Smoke = uri, SmokeGrid = layout.Grid2x2,
    Wind = uri, WindGrid = layout.Grid8x8,
})
local flow = workspace.VFX_FireVortex.Flow
assert(flow.Foot.Foot.FlipbookLayout == layout.Grid4x4)
assert(flow.Flame1.Flame1.FlipbookLayout == layout.Grid4x4)
assert(flow.Exhaust.Exhaust.FlipbookLayout == layout.Grid2x2)
assert(flow.Inflow.Inflow.FlipbookLayout == layout.Grid8x8)
assert(flow.Inflow.Inflow.FlipbookMode == Enum.ParticleFlipbookMode.OneShot)
step(2)
step(1)
clean()

local function visible(p)
    return p.Transparency < 0.99
end
local function verifyPart(p)
    assert(p.Anchored and not (p.CanCollide or p.CanTouch or p.CanQuery or p.CastShadow))
end
local function verifyEmitter(e)
    local seq = e.Transparency.Keypoints
    assert(seq[1].Value == 1 and seq[#seq].Value == 1 and seq[2].Value < 1)
    assert(e.Parent:IsA("Attachment") and e.Parent.Parent:IsA("Part"))
end
for _, tier in ipairs({"Low", "Medium", "High"}) do
    local early = FireVortex(CFrame.identity, tier)
    step(0.09)
    local source = workspace.VFX_FireVortex.Flow.Foot.Foot
    local interrupted = source.Rate
    early()
    step(0.05)
    assert(source.Rate < interrupted and source.Rate > 0)
    step(0.35)
    step(0.7)
    clean()
    local cancel = FireVortex(CFrame.new(1, 2, 3), tier)
    local f = workspace.VFX_FireVortex
    local primary = f.Flow.Foot.Foot
    assert(primary.FlipbookLayout == layout.None)
    assert(not primary.Enabled and primary.Rate == 0)
    step(.1)
    local rising = primary.Rate
    assert(rising > 0)
    step(.83)
    local count, visibleCount, height = 0, 0, 0
    for _, e in f:GetDescendants() do
        if e:IsA("ParticleEmitter") then
            count += 1
            verifyEmitter(e)
            height = math.max(height, e.Parent.Position.Y)
        elseif e:IsA("Part") then
            verifyPart(e)
            if visible(e) then visibleCount += 1 end
        end
    end
    local expected = {Low = 5, Medium = 6, High = 7}
    assert(count == expected[tier] and height > 7 and visibleCount > 0 and primary.Rate > rising)
    assert(f.Flow.Inflow.Inflow.Enabled and f.Flow.Exhaust.Exhaust.Enabled)
    table.insert(report, tier.." vortex emitters="..count.." visible cinders="..visibleCount)
    local peak = primary.Rate
    cancel()
    cancel()
    step(.16)
    assert(primary.Rate < peak and primary.Rate > 0)
    step(.17)
    assert(f.Parent and not primary.Enabled and not visible(f.Cinder1))
    step(.7)
    clean()
    FireVortex(CFrame.identity, tier)
    for i = 1, 90 do step(1/30) end
    clean()
    local rig = Instance.new("Model")
    local h = Instance.new("Humanoid")
    h.RigType = Enum.HumanoidRigType.R6
    h.Parent = rig
    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Parent = rig
    rig.Parent = workspace
    local stop, resume = Orbit(rig, tier, Color3.new(0, 1, 1))
    local tip = workspace.VFX_Orbit
    local wake = tip.Orbit_1.Drift
    verifyEmitter(wake)
    verifyPart(tip)
    assert(tip.Transparency == 1 and not wake.Enabled)
    step(.12)
    local mid = tip.Transparency
    step(.12)
    assert(mid < 1 and mid > tip.Transparency and wake.Rate > 0 and wake.Enabled)
    local beam = tip.Orbit_2.Beam
    assert(beam.Transparency.Keypoints[1].Value < .1)
    local p = tip.Position
    step(4)
    assert((tip.Position-p).Magnitude < .001)
    stop()
    stop()
    step(.16)
    assert(math.abs(tip.Transparency-mid) < .001)
    assert(resume())
    step(.04)
    assert(tip.Transparency < mid and #workspace:GetChildren() == 2)
    root.Position = Vector3.new(50, 0, 0)
    step(.01)
    stop()
    step(.4)
    assert(not wake.Enabled and tip.Transparency == 1 and tip.Parent)
    step(.45)
    assert(not resume() and not tip.Parent)
    Orbit(rig, tier, Color3.new(1, 0, 1), uri, layout.Grid4x4)
    local animated = workspace.VFX_Orbit.Orbit_1.Drift
    assert(animated.FlipbookLayout == layout.Grid4x4)
    assert(animated.FlipbookMode == Enum.ParticleFlipbookMode.OneShot)
    rig:Destroy()
    step(.01)
    clean()
    local age = 0
    local stopBurst = Burst(CFrame.identity, tier, Color3.new(1, 1, 1), nil, function() return age end)
    local b = workspace.VFX_Star:FindFirstChildWhichIsA("Beam", true)
    assert(b.Transparency.Keypoints[1].Value == 1)
    age = .08
    step(.08)
    local peakT = b.Transparency.Keypoints[1].Value
    assert(peakT < .1)
    stopBurst()
    step(.07)
    assert(b.Transparency.Keypoints[1].Value > peakT and b.Transparency.Keypoints[1].Value < 1)
    step(.08)
    clean()
    Burst(CFrame.identity, tier, Color3.new(1, 1, 1))
    step(.4)
    clean()
    table.insert(report, tier.." orbit, burst, cancellation and cleanup OK")
end
workspace:Destroy()
return report
