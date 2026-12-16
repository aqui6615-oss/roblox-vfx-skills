-- Reverse ownership order. A stale handle cannot dispose a newer scope.
local Scope = {}
Scope.__index = Scope

function Scope.new()
    return setmetatable({stack = {}, closed = false}, Scope)
end

function Scope:defer(fn)
    if self.closed then fn() else table.insert(self.stack, fn) end
    return fn
end

function Scope:close()
    if self.closed then return end
    self.closed = true
    for i = #self.stack, 1, -1 do
        local ok, err = pcall(self.stack[i])
        if not ok then warn(err) end
    end
    table.clear(self.stack)
end

return Scope
