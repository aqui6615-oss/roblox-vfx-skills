-- No reference to the place, live camera, player, network or frame callbacks.
local report = {}
local function near(a, b)
    assert(math.abs(a-b) < 1e-5, tostring(a) .. " vs " .. tostring(b))
end
local function linear(x) return x end
local v = Vector3.new

do
    local clock = Clock.new(1, {{at = 0.25, duration = 0.5}, {at = 1, duration = 0.25}})
    local track = {IsPlaying = true, Length = 10, Speed = 1}
    function track:AdjustSpeed(n) self.Speed = n end
    function track:Stop() self.IsPlaying = false end
    local emitter, beam = Instance.new("ParticleEmitter"), Instance.new("Beam")
    clock:track(track, linear)
    clock:emitter(emitter)
    clock:beam(beam, linear)
    local tally, hit = 0, 0
    clock:bind(function(t, dt)
        if dt > 0 and t-dt < .25 and t >= .25 then hit += 1 end
        tally += dt
    end)
    clock:advance(.375)
    near(clock.time, .25)
    near(emitter.TimeScale, 0)
    near(track.Speed, 0)
    clock:setScale(0)
    clock:advance(1)
    near(track.TimePosition, .25)
    clock:setScale(.5)
    clock:advance(.75)
    near(clock.time, .25)
    near(emitter.TimeScale, .5)
    clock:advance(2.5)
    near(track.TimePosition, 1)
    near(emitter.TimeScale, 0)
    clock:advance(.25)
    near(track.TimePosition, 1.375)
    near(tally, 1.375)
    assert(hit == 1)
    clock:close()
    clock:close()
    assert(not emitter.Enabled and not beam.Enabled and not track.IsPlaying)
    emitter:Destroy()
    beam:Destroy()
    local shared = Clock.new(1, {{at=.1, duration=.2, owner="a"}, {at=.3, duration=.5, owner="a"},
        {at=.4, duration=.2, owner="b"}})
    shared:advance(.15)
    near(shared:rate(), 0)
    shared:omitHolds("a")
    near(shared:rate(), 1)
    shared:advance(.6)
    near(shared.time, .4)
    near(shared:rate(), 0)
    shared:close()
    assert(not pcall(Clock.new, 0/0, {}))
    local order = {}
    local scope = Scope.new()
    local broken = Clock.new(1, {})
    scope:defer(function() table.insert(order, 1) end)
    scope:defer(function() table.insert(order, 2) end)
    broken:bind(function(t) assert(t == 0) end, function() scope:close() end)
    assert(not pcall(function() broken:advance(1) end) and broken.closed)
    scope:close()
    assert(order[1] == 2 and order[2] == 1 and #order == 2)
    table.insert(report, "time scale, freeze, crossed holds, cancellation, fault teardown")
end

do
    local bin = Instance.new("Folder")
    local pool = Pool.new(2, function()
        local p = Instance.new("Part")
        Instance.new("Beam", p)
        return p
    end, function(p)
        assert(not p.Beam.Enabled and not p.Parent)
    end)
    local x, release = pool:acquire()
    release()
    local y, back = pool:acquire()
    release()
    assert(x == y and pool.active[y])
    back()
    local lod = LOD.new({parts=2, beams=2}, {parts=1, beams=1})
    local function item(k, actor, priority)
        return {key=k, actor=actor, priority=priority, pool=pool, enter=7, exit=9,
            distance=3, cost={parts=1, beams=1}, visible=true,
            mount=function(p) p.Parent=bin p.Beam.Enabled=true end,
            sample=function(p,t) p:SetAttribute("time", t) end}
    end
    local a, b, c, d = item("a", 1, 4), item("b", 1, 3), item("c", 2, 2), item("d", 3, 1)
    local list = {d, c, b, a}
    local stats = lod:apply(list, 0)
    assert(stats.reserved.beams == 2 and stats.actors[1].parts == 1)
    assert(lod.active.a and lod.active.c and not lod.active.b and not lod.active.d)
    local first = lod.active.a.root
    a.distance = 8
    lod:apply(list, 1)
    assert(lod.active.a.root == first)
    for _, layer in list do layer.distance = 100 end
    lod:apply(list, 2)
    assert(not next(lod.active) and not first.Parent and not first.Beam.Enabled)
    assert(#bin:GetChildren() == 0 and #pool.available == 2)
    b.distance = 8
    lod:apply(list, 3)
    assert(not next(lod.active))
    b.distance = 5
    lod:apply(list, 4)
    assert(lod.active.b.root:GetAttribute("time") == 4 and pool.count == 2)
    lod:close()
    pool:close()
    assert(#bin:GetChildren() == 0 and pool.count == 0)
    bin:Destroy()
    table.insert(report, "actor and screen quotas, hysteresis, culling, reuse, stale release")
end

do
    local eye, focus, up = v(0,0,2), Vector3.zero, Vector3.yAxis
    local view = {eye=eye, focus=focus, up=up, fov=90, half=Vector2.new(2,1), depth=0}
    local fit = Framing.fit(view, Vector2.new(100,200))
    near(fit.frame.Z, 4)
    near(Framing.fit(view, Vector2.new(200,100)).frame.Z, 2)
    local distant = {eye=v(0,0,101), focus=v(0,0,100), fov=70,
        half=Vector2.new(1,2), up=up, depth=0}
    local checkCamera, checkClock = Instance.new("Camera"), Clock.new(1, {})
    local releasedEarly = false
    Framing.attach(checkClock, {camera=checkCamera, finish=1, duration=1,
        direct=function() return distant end, viewport=function() return Vector2.new(100,100) end,
        owns=function() return true end, release=function() releasedEarly=true end,
        reframe=function() error("False collision from roundoff") end,
        sweep=function(_,offset) return offset.Magnitude end})
    assert(not releasedEarly and checkCamera.CFrame.Z > 102)
    checkClock:close()
    checkCamera:Destroy()
    local world = {}
    function world:Spherecast(_, radius, offset, _params)
        assert(radius > 0 and offset.Magnitude > 0)
        return {Distance=1.5}
    end
    near(Framing.sweep(world, {}, .1, .25)(focus,eye), 1.25)
    local points = {focus, v(1,0,0), v(2,0,0), v(3,0,0)}
    near(Framing.follow(Curves, CFrame.new(20,0,0), points, .5).X, 21.5)
    for _, skipTest in {true, false} do
        local c, clock = Instance.new("Camera"), Clock.new(1, {})
        local x, released, owns, blocked = 0, 0, true, true
        local function live()
            return {frame=CFrame.new(x,0,6), focus=v(x,0,0), fov=80, minimum=0}
        end
        local skip, cancel = Framing.attach(clock, {
            camera=c, owns=function() return owns end,
            release=function() owns=false released+=1 end,
            viewport=function() return Vector2.new(200,100) end,
            direct=function() return view end, finish=2, duration=1, ease=linear,
            gameView=live, sweep=function(_, offset)
                return if blocked then 1.25 else offset.Magnitude
            end, reframe=function() error("Unexpected obstruction") end,
        })
        near(c.CFrame.Z,1.25)
        blocked = false
        if skipTest then skip() else clock:advance(2) end
        x = 20
        clock:setScale(.5)
        clock:advance(1)
        near(c.CFrame.X,10)
        x = 32
        clock:setScale(0)
        clock:advance(10)
        near(c.CFrame.X,10)
        clock:setScale(1)
        clock:advance(.5)
        near(c.CFrame.X,32)
        near(c.Focus.X,32)
        near(c.FieldOfView,80)
        cancel()
        clock:close()
        assert(released == 1)
        c:Destroy()
    end
    table.insert(report, "portrait fit, sweep, moving target, normal and skip handoff, frozen return")
end

do
    local rig = Instance.new("Model")
    local hum = Instance.new("Humanoid", rig)
    hum.RigType = Enum.HumanoidRigType.R6
    local root = Instance.new("Part", rig)
    root.Name = "HumanoidRootPart"
    local poses = {}
    for _, name in {"Torso","Head","Left Arm","Right Arm","Left Leg","Right Leg"} do
        local part = Instance.new("Part",rig)
        part.Name = name
        local m = Instance.new("Motor6D",part)
        m.Part0, m.Part1 = if name=="Torso" then root else rig.Torso, part
        m.C0 = CFrame.Angles(.12, .3, -.22)
        m.C1 = CFrame.new(1,0,0)
        poses[name] = CFrame.identity
    end
    local joints = Rig.inspect(rig)
    local ease = Curves.ease(.3,0,.7,1)
    near(ease(.5),.5)
    local function clip(x)
        return {start=0, finish=1, mapTime=linear, weight=function() return 1 end,
            channels={Torso={{time=0,value=CFrame.identity,ease=ease},{time=1,value=CFrame.new(x,0,0)}}}}
    end
    local sample = Rig.mix(Curves, {clip(2),clip(6)}, .5, poses)
    near(sample.Torso.X,2)
    local subtle = clip(2)
    subtle.weight = function() return .01 end
    near(Rig.mix(Curves, {subtle}, .5, poses).Torso.X, .01)
    assert(Rig.mix(Curves, {}, .5, poses).Head == poses.Head)
    poses.Torso = sample.Torso
    local sole = CFrame.new(0,-1,0)
    local goal = CFrame.new(1,-2,2)
    local corrected, errors = Rig.correct(CFrame.identity, joints, poses,
        {normal=Vector3.yAxis,target=Vector3.zero}, .5, .4,
        {["Right Leg"]={weight=1, limit=10, sole=sole, target=goal}})
    near(errors["Right Leg"],0)
    local torso = Rig.world(CFrame.identity, joints.Torso, corrected.Torso)
    local leg = Rig.world(torso, joints["Right Leg"], corrected["Right Leg"])
    near(((leg*sole).Position-goal.Position).Magnitude,0)
    local sequence = Rig.sequence("test",false,Enum.AnimationPriority.Action,
        {{time=0, root=CFrame.identity, name="key", poses=corrected, markers={{name="test",value="1"}}}})
    assert(sequence:GetKeyframes()[1]:GetMarkers()[1].Value == "1")
    local draft = EditableProject("test",rig,sequence,{},{{time=.5,name="test"}},{},48)
    assert(draft:GetAttribute("LastFrame") == 24 and draft.Rigs.R6.Rig.Value == rig)
    draft:Destroy()
    sequence:Destroy()
    rig:Destroy()
    table.insert(report, "R6 FK, weight transfer, sole lock, overlapping channels, editable data")
end
return report
