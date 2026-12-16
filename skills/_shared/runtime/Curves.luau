-- Scalar or vector control points. All shape and timing inputs come from the caller.
local Curves = {}

function Curves.bezier(a, b, c, d, u)
    local v = 1 - u
    return a*(v*v*v) + b*(3*v*v*u) + c*(3*v*u*u) + d*(u*u*u)
end

-- Invert the time axis of a monotone cubic. Value handles may overshoot.
function Curves.ease(x1, y1, x2, y2)
    assert(0 <= x1 and x1 <= 1 and 0 <= x2 and x2 <= 1, "Time handles outside interval")
    return function(x)
        if x <= 0 then return 0 end
        if x >= 1 then return 1 end
        local lo, hi = 0, 1
        for _ = 1, 24 do
            local u = (lo + hi)/2
            if Curves.bezier(0, x1, x2, 1, u) < x then lo = u else hi = u end
        end
        return Curves.bezier(0, y1, y2, 1, (lo + hi)/2)
    end
end

function Curves.noise(t, frequency, offset, channel)
    return math.noise(t * frequency + offset, channel, 0)
end

function Curves.sample(keys, t, blend)
    local last = keys[1]
    assert(last, "Empty channel")
    if t <= last.time then return last.value end
    for i = 2, #keys do
        local k = keys[i]
        assert(k.time > last.time, "Channel times must increase")
        if t < k.time then
            return blend(last.value, k.value, last.ease((t-last.time)/(k.time-last.time)))
        end
        last = k
    end
    return last.value
end

return Curves
