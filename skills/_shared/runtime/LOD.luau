-- One arbiter per viewer. Resolve the whole visible set before allocating.
local LOD = {}
LOD.__index = LOD

local function valid(n)
    return type(n) == "number" and n >= 0 and n < math.huge
end

local function grant(limit, used, cost)
    for k, n in pairs(cost) do
        if (used[k] or 0) + n > limit[k] then return false end
    end
    return true
end

local function debit(used, cost)
    for k, n in pairs(cost) do used[k] = (used[k] or 0) + n end
end

function LOD.new(screen, actor)
    assert(next(screen), "Specify finite budgets")
    for k, n in pairs(screen) do assert(valid(n) and valid(actor[k]), "Invalid limits") end
    return setmetatable({screen = table.clone(screen), actor = table.clone(actor),
        active = {}, closed = false}, LOD)
end

local function rank(a, b)
    if a.priority ~= b.priority then return a.priority > b.priority end
    if a.distance ~= b.distance then return a.distance < b.distance end
    return a.key < b.key
end

local function drop(slot)
    if slot.unbind then
        local ok, err = pcall(slot.unbind)
        if not ok then warn(err) end
    end
    slot.release()
end

function LOD:close()
    if self.closed then return end
    self.closed = true
    for _, slot in pairs(self.active) do drop(slot) end
    table.clear(self.active)
end

local function resolve(self, list, t)
    local seen, work, selected, ordered, total, actors = {}, {}, {}, {}, {}, {}
    for _, item in ipairs(list) do
        local k = item.key
        assert(type(k) == "string" and not seen[k] and item.actor ~= nil, "Non-unique layer or missing actor")
        seen[k] = true
        assert(valid(item.enter) and valid(item.exit) and item.enter <= item.exit
            and valid(item.distance) and valid(item.priority), "Invalid LOD inputs")
        for kind, count in pairs(item.cost) do
            assert(self.screen[kind] and valid(count), "Missing or invalid budget dimension")
        end
        for kind in pairs(self.screen) do assert(item.cost[kind] ~= nil, "Incomplete cost") end
        local old = self.active[k]
        local keep = old and old.actor == item.actor and old.pool == item.pool
        if item.visible and item.distance <= (if keep then item.exit else item.enter) then
            table.insert(work, item)
        end
    end
    table.sort(work, rank)
    for _, item in ipairs(work) do
        local personal = actors[item.actor] or {}
        if grant(self.screen, total, item.cost) and grant(self.actor, personal, item.cost) then
            debit(total, item.cost)
            debit(personal, item.cost)
            actors[item.actor] = personal
            selected[item.key] = item
            table.insert(ordered, item)
        end
    end
    for k, old in pairs(self.active) do
        local item = selected[k]
        if not item or old.actor ~= item.actor or old.pool ~= item.pool then
            self.active[k] = nil
            drop(old)
        end
    end
    local misses = 0
    for _, item in ipairs(ordered) do
        local slot = self.active[item.key]
        if not slot then
            local root, release = item.pool:acquire()
            if root then
                slot = {root = root, release = release, actor = item.actor, pool = item.pool}
                self.active[item.key] = slot
                slot.unbind = item.mount(root, t)
            else
                misses += 1
            end
        end
        if slot then item.sample(slot.root, t) end
    end
    return {reserved = total, actors = actors, misses = misses}
end

function LOD:apply(list, t)
    assert(not self.closed, "LOD closed")
    local ok, result = pcall(resolve, self, list, t)
    if not ok then self:close() error(result, 0) end
    return result
end

return LOD
