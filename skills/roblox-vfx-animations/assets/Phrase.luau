-- Editable R6 keys in joint space. The returned sequence is unparented.
local Phrase = {}
local cues = { "Gather", "TrailOn", "Impact", "TrailOff", "Settle" }
-- Frame, torso turn, arm swing, shoulder spread, leg counter, marker.
local keys = {
    {0, 0, 0, 0, 0},
    {6, -21, -42, 16, 10, "Gather"},
    {9, -21, -42, 16, 10, "TrailOn"},
    {11, 28, 86, 7, -9, "Impact"},
    {15, 34, 103, 10, -12, "TrailOff"},
    {21, 7, 18, 4, -3},
    {26, 0, 0, 0, 0, "Settle"},
}

local function pose(name, x, y, z)
    local p = Instance.new("Pose")
    p.Name = name
    p.CFrame = CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
    return p
end

function Phrase.create()
    local seq = Instance.new("KeyframeSequence")
    seq.Name, seq.Loop, seq.Priority = "ShoulderArc", false, Enum.AnimationPriority.Action
    for _, row in ipairs(keys) do
        local f, turn, swing, spread, counter, marker = table.unpack(row)
        local k = Instance.new("Keyframe")
        k.Time, k.Name = f / 30, "F" .. f
        local root = pose("HumanoidRootPart", 0, 0, 0)
        local torso = pose("Torso", -math.abs(turn)*0.16, 0, turn)
        root:AddSubPose(torso)
        torso:AddSubPose(pose("Head", 0, 0, -turn*0.55))
        torso:AddSubPose(pose("Right Arm", spread, 0, swing))
        torso:AddSubPose(pose("Left Arm", -spread, 0, swing*0.32))
        torso:AddSubPose(pose("Right Leg", 0, 0, counter))
        torso:AddSubPose(pose("Left Leg", 0, 0, counter*0.65))
        k:AddPose(root)
        if marker then
            local m = Instance.new("KeyframeMarker")
            m.Name, m.Value = marker, tostring(f)
            k:AddMarker(m)
        end
        seq:AddKeyframe(k)
    end
    return seq
end

-- Connect before Play. Call the returned function on cancellation or character removal.
function Phrase.bind(track, onCue, onStop)
    local connections = {}
    local closed = false
    local function close()
        if closed then return end
        closed = true
        for _, connection in ipairs(connections) do connection:Disconnect() end
        if onStop then onStop() end
    end
    for _, name in ipairs(cues) do
        table.insert(connections, track:GetMarkerReachedSignal(name):Connect(function(value)
            if not closed then onCue(name, value) end
        end))
    end
    table.insert(connections, track.Stopped:Connect(close))
    table.insert(connections, track.Destroying:Connect(close))
    return close
end

return Phrase
