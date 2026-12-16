-- Optional offline harness. These adapters check API dispatch, never rendering.
local rb = require("@lune/roblox")
local CFrame, Vector2, Vector3, Enum = rb.CFrame, rb.Vector2, rb.Vector3, rb.Enum
local Instance = {}
function Instance.new(kind, parent)
    local item = rb.Instance.new(kind)
    item.Parent = parent
    return item
end
rb.implementMethod("Beam", "SetTextureOffset", function(_, offset)
    assert(offset >= 0 and offset <= 1)
end)
rb.implementMethod("ParticleEmitter", "Clear", function(self) assert(not self.Enabled) end)
rb.implementMethod("Keyframe", "AddMarker", function(self, marker) marker.Parent = self end)
rb.implementMethod("KeyframeSequence", "AddKeyframe", function(self, key) key.Parent = self end)
local function childrenOf(kind)
    return function(self)
        local result = {}
        for _, node in self:GetChildren() do
            if node:IsA(kind) then table.insert(result, node) end
        end
        return result
    end
end
rb.implementMethod("Keyframe", "GetMarkers", childrenOf("KeyframeMarker"))
rb.implementMethod("KeyframeSequence", "GetKeyframes", childrenOf("Keyframe"))
