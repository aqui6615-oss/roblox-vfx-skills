-- Read-only structural audit of an existing Eclipse Animator save.
-- Never evaluates event scripts, follows external paths or modifies any Instance.
local http = game:GetService("HttpService")

local function document(folder)
    assert(folder:GetAttribute("Encoding") == "json-chunks-v1", "Unknown chunk format")
    local count = folder:GetAttribute("ChunkCount")
    assert(type(count) == "number" and count > 0 and count % 1 == 0
        and count <= #folder:GetChildren(), "Invalid chunk count")
    local parts = {}
    for i = 1, count do
        local node = folder:FindFirstChild(string.format("%06d", i))
        assert(node and node:IsA("StringValue"), "Missing chunk")
        local encoding = node:GetAttribute("Encoding")
        local text = node.Value
        if encoding == "buffer-json-chunks-v1" then
            local blob = http:JSONDecode(text)
            assert(typeof(blob) == "buffer", "Buffer wrapper did not decode")
            text = buffer.tostring(blob)
        else
            assert(encoding == nil or encoding == "json-chunks-v1", "Unknown child encoding")
        end
        local size = node:GetAttribute("Bytes")
        assert(not size or #text == size, "Wrong chunk length")
        parts[i] = text
    end
    local content = table.concat(parts)
    assert(#content == folder:GetAttribute("Bytes"), "Wrong document length")
    return http:JSONDecode(content)
end

local function fields(data)
    assert(type(data) == "table" and data.t == "table", "Expected typed table")
    local result = {}
    for _, pair in ipairs(data.v) do result[pair[1]] = pair[2] end
    return result
end

local function countKeys(folder)
    local data = document(folder)
    local count, channels = 0, 0
    if folder.Name == "EclipseKeyframeData" then
        assert(data.version == 2, "Unknown pose schema")
        for _, track in ipairs(data.tracks) do
            channels += 1
            count += #track.keys
        end
    else
        local props = fields(data)
        assert(props.version == 1, "Unknown property schema")
        for _, track in pairs(fields(props.tracks)) do
            channels += 1
            for _ in pairs(fields(fields(track).keys)) do count += 1 end
        end
    end
    return count, channels
end

return function(save)
    assert(save and save:IsA("Folder") and save:FindFirstChild("Rigs"), "Choose an existing save folder")
    local report = {tracks = {}, issues = {}, unbound = 0, fps = save:GetAttribute("FPS"),
        lastFrame = save:GetAttribute("EclipseTimelineEnd")}
    local function issue(text) table.insert(report.issues, text) end
    if not save:GetAttribute("EclipseCompleteSave") then issue("Incomplete or non-native root") end
    local projectId = save:GetAttribute("EclipseProjectId")
    if not projectId then issue("Missing project ID") end
    for _, node in ipairs(save:GetDescendants()) do
        if node:IsA("ObjectValue") and node.Value == nil then report.unbound += 1 end
    end
    local seen = {}
    for _, rig in ipairs(save.Rigs:GetChildren()) do
        local anim = rig:FindFirstChild("Animation")
        local id = rig:GetAttribute("RigId")
        local result = {name = rig.Name, order = rig:GetAttribute("Order"), channels = 0, keys = 0}
        table.insert(report.tracks, result)
        if not id or seen[id] then issue(rig.Name .. " missing or repeated rig ID") end
        if id then seen[id] = true end
        if not anim or not anim:IsA("KeyframeSequence") then
            issue(rig.Name .. " missing sequence")
            continue
        end
        if anim:GetAttribute("EclipseProjectId") ~= projectId or anim:GetAttribute("EclipseAuthoredRigId") ~= id then
            issue(rig.Name .. " identity mismatch")
        end
        result.build = anim:GetAttribute("EclipseBuild")
        result.visibleKeys = #anim:GetKeyframes()
        for _, name in ipairs({"EclipseKeyframeData", "EclipseProperties"}) do
            local folder = anim:FindFirstChild(name)
            if folder then
                local ok, count, channels = pcall(countKeys, folder)
                if ok then
                    result.channels += channels
                    result.keys += count
                else
                    issue(rig.Name .. " cannot verify " .. name .. " encoding or schema")
                end
            end
        end
        if result.keys ~= rig:GetAttribute("EclipseAuthoredKeyCount") then
            issue(rig.Name .. " check authored count")
        end
    end
    return report
end
