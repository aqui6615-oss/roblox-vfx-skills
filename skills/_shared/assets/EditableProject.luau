-- Portable authoring folder only. Never registers itself as an Eclipse save.
-- All returned Instances are detached from the DataModel. References stay external.
local function child(parent, class, name)
    local item = Instance.new(class)
    item.Name, item.Parent = name, parent
    return item
end

return function(name, rig, sequence, cameraKeys, events, effects, fps)
    assert(type(fps) == "number" and fps > 0 and fps % 1 == 0 and name ~= "", "Expected a name and positive integer FPS")
    local hum = rig:FindFirstChildOfClass("Humanoid")
    assert(hum and hum.RigType == Enum.HumanoidRigType.R6, "An R6 rig is required")
    local project = child(nil, "Folder", name)
    project:SetAttribute("Format", "R6-VFX-Editable-1")
    project:SetAttribute("FPS", fps)
    local last = 0
    local function timing(node, time)
        assert(time >= 0 and time < math.huge, "Invalid cue time")
        local frame = math.round(time * fps)
        node:SetAttribute("Frame", frame)
        node:SetAttribute("Seconds", time)
        last = math.max(last, frame)
    end
    local actor = child(child(project, "Folder", "Rigs"), "Folder", "R6")
    child(actor, "ObjectValue", "Rig").Value = rig
    if sequence then
        assert((sequence:IsA("KeyframeSequence") or sequence:IsA("Animation")) and sequence.Archivable,
            "Expected a cloneable KeyframeSequence or Animation")
        local clip = sequence:Clone()
        clip.Name, clip.Parent = "Animation", actor
        if clip:IsA("KeyframeSequence") then
            for _, k in ipairs(clip:GetKeyframes()) do last = math.max(last, math.round(k.Time * fps)) end
            project:SetAttribute("Loop", clip.Loop)
            project:SetAttribute("AnimationPriority", clip.Priority.Name)
        else
            project:SetAttribute("ClipReferenceOnly", true)
        end
    end
    local camera = child(project, "Folder", "Camera")
    for i, shot in ipairs(cameraKeys or {}) do
        local node = child(camera, "Folder", string.format("Shot%03d", i))
        timing(node, shot.time)
        node:SetAttribute("Eye", shot.eye)
        node:SetAttribute("Focus", shot.focus)
        node:SetAttribute("FOV", shot.fov)
        node:SetAttribute("Cut", shot.cut == true)
    end
    local cues = child(project, "Folder", "Events")
    for i, event in ipairs(events or {}) do
        local node = child(cues, "StringValue", string.format("Event%03d", i))
        timing(node, event.time)
        node.Value = event.name
    end
    local vfx = child(project, "Folder", "VFX")
    for role, effect in pairs(effects or {}) do
        child(vfx, "ObjectValue", role).Value = effect
    end
    project:SetAttribute("LastFrame", last)
    return project
end
