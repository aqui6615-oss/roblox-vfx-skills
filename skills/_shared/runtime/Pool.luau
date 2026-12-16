-- One pool per compatible, inert resource type. Caller resets all mutable state.
local Pool = {}
Pool.__index = Pool

local function silence(object)
    if object:IsA("ParticleEmitter") or object:IsA("Trail") then
        object.Enabled = false
        object:Clear()
    elseif object:IsA("Beam") or object:IsA("Light") or object:IsA("PostEffect") then
        object.Enabled = false
    end
end

local function retire(root)
    root.Parent = nil
    silence(root)
    for _, item in root:GetDescendants() do silence(item) end
end

function Pool.new(capacity, create, reset)
    assert(capacity > 0 and capacity % 1 == 0, "Expected positive finite capacity")
    return setmetatable({capacity = capacity, create = create, reset = reset,
        available = {}, active = {}, count = 0, closed = false}, Pool)
end

function Pool:acquire()
    assert(not self.closed, "Pool closed")
    local root = table.remove(self.available)
    if not root then
        if self.count >= self.capacity then return nil end
        root = self.create()
        assert(typeof(root) == "Instance" and not root.Parent and not self.active[root],
            "Pool factory must return a new detached instance")
        self.count += 1
    end
    local function release()
        if self.active[root] ~= release then return end
        self.active[root] = nil
        local ok, err = pcall(function()
            retire(root)
            self.reset(root)
            assert(not root.Parent, "Reset must leave resource detached")
        end)
        if not ok or self.closed then
            self.count -= 1
            root:Destroy()
            if not ok then warn(err) end
        else
            table.insert(self.available, root)
        end
    end
    self.active[root] = release
    return root, release
end

function Pool:close()
    if self.closed then return end
    self.closed = true
    local pending = table.clone(self.active)
    for _, release in pairs(pending) do release() end
    for _, root in ipairs(self.available) do root:Destroy() end
    table.clear(self.available)
    self.count = 0
end

return Pool
