-- Pure R6 joint-space math. No authored key, marker, pose or timing is bundled.
local Rig = {}
local limbs = {"Head", "Right Arm", "Left Arm", "Right Leg", "Left Leg"}

function Rig.inspect(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    assert(hum and hum.RigType == Enum.HumanoidRigType.R6, "Expected R6")
    local root, torso = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChild("Torso")
    assert(root and torso and root:IsA("BasePart") and torso:IsA("BasePart"), "Incomplete R6")
    local map = {}
    for _, j in model:GetDescendants() do
        if j:IsA("Motor6D") and j.Part1 and j.Part0 then
            local part = j.Part1
            if (j.Part0 == root and part == torso)
                or (j.Part0 == torso and table.find(limbs, part.Name) and part.Parent == model) then
                assert(not map[part.Name], "Ambiguous joint")
                map[part.Name] = j
            end
        end
    end
    assert(map.Torso, "Root joint missing")
    for _, name in ipairs(limbs) do assert(map[name], "Missing joint to " .. name) end
    return map
end

-- Blend overlapping time-mapped sequences by joint. Channel data uses local transforms.
function Rig.mix(curves, clips, t, base)
    local result, weights = {}, {}
    local function interpolate(a, b, u) return a:Lerp(b, u) end
    for _, clip in ipairs(clips) do
        if t >= clip.start and t <= clip.finish then
            local u = clip.mapTime(t - clip.start)
            local w = clip.weight(t - clip.start)
            assert(w >= 0 and w < math.huge, "Invalid clip weight")
            if w > 0 then
                for joint, channel in pairs(clip.channels) do
                    local frame = curves.sample(channel, u, interpolate)
                    local total = (weights[joint] or 0) + w
                    result[joint] = if result[joint] then result[joint]:Lerp(frame, w/total) else frame
                    weights[joint] = total
                end
            end
        end
    end
    for joint, rest in pairs(base) do
        local weight = weights[joint] or 0
        if weight == 0 then
            result[joint] = rest
        elseif weight < 1 then
            result[joint] = rest:Lerp(result[joint], weight)
        end
    end
    for joint, weight in pairs(weights) do
        assert(weight >= 1 or base[joint], "Partial channel needs a live base pose")
    end
    return result
end

function Rig.world(parent, joint, pose)
    return parent * joint.C0 * pose * joint.C1:Inverse()
end

function Rig.localPose(parent, joint, world)
    return joint.C0:Inverse() * parent:Inverse() * world * joint.C1
end

-- Target is a world CFrame at the sole. sole is that point in leg-local space.
-- Transfer the requested weight in the support plane, then solve both contacts.
function Rig.correct(root, joints, authored, support, balance, maxShift, contacts)
    assert(balance >= 0 and balance <= 1 and maxShift >= 0, "Invalid balance constraints")
    local out = table.clone(authored)
    local torso = Rig.world(root, joints.Torso, assert(out.Torso, "Missing torso channel"))
    if support then
        assert(support.normal.Magnitude > 0, "Invalid support plane")
        local normal = support.normal.Unit
        local delta = support.target - torso.Position
        local tangent = (delta-normal*delta:Dot(normal))*balance
        if tangent.Magnitude > maxShift then tangent = tangent.Unit*maxShift end
        torso += tangent
        out.Torso = Rig.localPose(root, joints.Torso, torso)
    end
    local errors = {}
    for name, c in pairs(contacts) do
        assert(name == "Left Leg" or name == "Right Leg", "Expected R6 leg")
        assert(c.weight >= 0 and c.weight <= 1 and c.limit >= 0, "Invalid contact constraints")
        local joint = joints[name]
        local leg = Rig.world(torso, joint, assert(out[name], "Missing contact channel"))
        local target = c.target * c.sole:Inverse()
        local offset = target.Position-leg.Position
        if offset.Magnitude > c.limit then
            target = target.Rotation + (leg.Position + offset.Unit*c.limit)
        end
        local corrected = leg:Lerp(target, c.weight)
        out[name] = Rig.localPose(torso, joint, corrected)
        errors[name] = ((corrected*c.sole).Position-c.target.Position).Magnitude
    end
    return out, errors
end

function Rig.sequence(name, looping, priority, keys)
    assert(type(looping) == "boolean" and priority and #keys > 0, "Supply the clip settings")
    local sequence = Instance.new("KeyframeSequence")
    sequence.Name, sequence.Loop, sequence.Priority = name, looping, priority
    local last = -1
    local function add(parent, part, transform)
        local pose = Instance.new("Pose")
        pose.Name, pose.CFrame = part, transform
        pose.EasingStyle = Enum.PoseEasingStyle.Linear
        pose.Parent = parent
        return pose
    end
    for _, row in ipairs(keys) do
        assert(row.time >= 0 and row.time > last and row.time < math.huge, "Invalid key time")
        last = row.time
        local key = Instance.new("Keyframe")
        key.Time, key.Name = row.time, row.name
        local base = add(key, "HumanoidRootPart", row.root)
        local torso = add(base, "Torso", row.poses.Torso)
        for _, limb in ipairs(limbs) do
            if row.poses[limb] then add(torso, limb, row.poses[limb]) end
        end
        for _, cue in ipairs(row.markers) do
            local marker = Instance.new("KeyframeMarker")
            marker.Name, marker.Value = cue.name, cue.value
            key:AddMarker(marker)
        end
        sequence:AddKeyframe(key)
    end
    return sequence
end

return Rig
