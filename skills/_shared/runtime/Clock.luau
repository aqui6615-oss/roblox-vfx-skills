-- A presentation owner supplies delta seconds. No listeners read wall time.
local Clock = {}
Clock.__index = Clock

local function valid(x)
    return type(x) == "number" and x >= 0 and x < math.huge
end

local function checkScale(scale)
    assert(valid(scale) and scale <= 1, "Use a scale in [0,1] shared with ParticleEmitter.TimeScale")
end

function Clock.new(scale, holds)
    checkScale(scale)
    local events, last = {}, -1
    for _, h in ipairs(holds) do
        assert(valid(h.at) and h.at > last and valid(h.duration) and h.duration > 0,
            "Expected increasing hitstop times and positive durations")
        table.insert(events, {at = h.at, duration = h.duration, owner = h.owner})
        last = h.at
    end
    local initial = events[1] and events[1].at == 0
    return setmetatable({
        time = 0, scale = scale, holds = events, nextHold = if initial then 2 else 1,
        remaining = if initial then events[1].duration else 0,
        entries = {}, closed = false, updating = false, pending = 0,
    }, Clock)
end

function Clock:rate()
    return if self.closed or self.remaining > 0 then 0 else self.scale
end

local function drop(entry)
    if entry.live then
        entry.live = false
        local release = entry.release
        entry.sample, entry.release = nil, nil
        if release then
            local ok, err = pcall(release)
            if not ok then warn(err) end
        end
    end
end

function Clock:close()
    if self.closed then return end
    self.closed = true
    local entries = self.entries
    self.entries = {}
    for i = #entries, 1, -1 do drop(entries[i]) end
end

local function publish(self, delta)
    self.updating = true
    local list = self.entries
    local n = #list
    local rate = self:rate()
    for i = 1, n do
        local e = list[i]
        if e.live then
            local ok, err = pcall(e.sample, self.time, delta, rate)
            if not ok then
                self.updating = false
                self:close()
                error(err, 0)
            end
        end
    end
    self.updating = false
    if self.dirty then
        local j = 0
        for _, e in ipairs(list) do
            if e.live then
                j += 1
                list[j] = e
            end
        end
        for i = #list, j+1, -1 do list[i] = nil end
        self.dirty = false
    end
end

function Clock:bind(sample, release)
    assert(not self.closed, "Clock closed")
    local entry = {live = true, sample = sample, release = release}
    table.insert(self.entries, entry)
    local function cancel()
        if not entry.live then return end
        self.dirty = true
        drop(entry)
    end
    local ok, err = pcall(sample, self.time, 0, self:rate())
    if not ok then cancel() error(err, 0) end
    return cancel
end

function Clock:setScale(scale)
    checkScale(scale)
    assert(not self.closed and not self.updating, "Change rate outside dispatch")
    if self.scale == scale then return end
    self.scale = scale
    publish(self, 0)
end

function Clock:advance(seconds)
    assert(valid(seconds) and not self.closed and not self.updating, "Invalid clock step")
    local budget = seconds * self.scale
    if budget == 0 then return end
    budget += self.pending
    self.pending = 0
    local before, oldRate = self.time, self:rate()
    while budget > 0 do
        if self.remaining > 0 then
            local used = math.min(budget, self.remaining)
            self.remaining -= used
            budget -= used
        else
            local h = self.holds[self.nextHold]
            if h and h.at <= self.time + budget then
                -- Present the exact hold on at least one sample, even across a stall.
                -- Carry the overshoot so later tracks still share the same elapsed time.
                self.pending = math.max(0, budget - (h.at - self.time))
                self.time, self.remaining = h.at, h.duration
                self.nextHold += 1
                break
            else
                self.time += budget
                budget = 0
            end
        end
    end
    if self.time ~= before or self:rate() ~= oldRate then
        publish(self, self.time - before)
    end
end

-- Remove a skipped sequence's pending stops without ending unrelated tracks.
function Clock:omitHolds(owner)
    assert(not self.closed and not self.updating and owner ~= nil, "Choose a sequence outside dispatch")
    local current = self.holds[self.nextHold-1]
    if self.remaining > 0 and current and current.owner == owner then
        self.pending, self.remaining = 0, 0
        publish(self, 0)
    end
    for i = #self.holds, self.nextHold, -1 do
        if self.holds[i].owner == owner then table.remove(self.holds, i) end
    end
end

-- A track must be loaded, playing, and owned exclusively by this presentation.
-- Absolute time prevents integration drift. Cross authored markers on the clock.
function Clock:track(track, position)
    assert(track.IsPlaying and track.Length > 0, "Load and play the owned clip first")
    track:AdjustSpeed(0)
    return self:bind(function(t)
        assert(track.IsPlaying, "Owned track stopped")
        local p = position(t)
        assert(valid(p) and p <= track.Length, "Clip sample out of range")
        track.TimePosition = p
    end, function()
        if track.IsPlaying then track:Stop(0) end
    end)
end

function Clock:emitter(emitter)
    return self:bind(function(_, _, rate)
        if emitter.TimeScale ~= rate then emitter.TimeScale = rate end
    end, function()
        emitter.Enabled = false
        emitter:Clear()
    end)
end

function Clock:beam(beam, phase)
    beam.TextureSpeed = 0
    return self:bind(function(t)
        beam:SetTextureOffset(phase(t) % 1)
    end, function() beam.Enabled = false end)
end

return Clock
