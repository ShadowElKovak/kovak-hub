local K = shared.Kovak
local S = {}
K.mods.legit = S

local CFG = K.CFG
local RS = K.Services.RunService
local WS = K.Services.Workspace
local LP = game:GetService("Players").LocalPlayer

if CFG.LegitSmooth == nil then CFG.LegitSmooth = 100 end
if CFG.LegitHuman == nil then CFG.LegitHuman = true end
if CFG.LegitSide == nil then CFG.LegitSide = "Alternar" end
if CFG.LegitDelay == nil then CFG.LegitDelay = 0 end
if CFG.LegitFinish == nil then CFG.LegitFinish = true end
if CFG.LegitSure == nil then CFG.LegitSure = true end
if CFG.LegitCam == nil then CFG.LegitCam = true end
if type(CFG.TechSel) ~= "table" then CFG.TechSel = {} end
if CFG.LethalExtra == nil then CFG.LethalExtra = 250 end

local UPPER = {["10503381238"] = true, ["13379003796"] = true}
local M4, LETHAL, KYOTO, FRONT = "13294471966", "12296113986", "12273188754", "10479335397"
local BIND = "KovynTechCam"

local running, token, quiet = false, 0, 0
local lastSide = -1
local active

local function flat(v)
    local f = Vector3.new(v.X, 0, v.Z)
    if f.Magnitude < 0.001 then return nil end
    return f.Unit
end

local function wrap(a) return (a + 180) % 360 - 180 end

local function yawOf(v) return math.deg(math.atan2(-v.X, -v.Z)) end

local function face(root, dir, alpha)
    if not root or not dir then return end
    local goal = CFrame.lookAt(root.Position, root.Position + dir)
    root.CFrame = alpha and alpha < 1 and root.CFrame:Lerp(goal, alpha) or goal
end

local function movers(root, v)
    for _, m in ipairs(root:GetChildren()) do
        if m:IsA("BodyVelocity") then
            m.Velocity = v
        elseif m:IsA("LinearVelocity") then
            pcall(function() m.VectorVelocity = v end)
        end
    end
end

local function bend()
    local root = K.getRoot()
    local look = root and flat(root.CFrame.LookVector)
    if not look then return end
    for _, m in ipairs(root:GetChildren()) do
        if m:IsA("BodyVelocity") then
            local v = m.Velocity
            local n = Vector3.new(v.X, 0, v.Z).Magnitude
            if n > 1 then m.Velocity = look * n + Vector3.new(0, v.Y, 0) end
        elseif m:IsA("LinearVelocity") then
            local v = m.VectorVelocity
            local n = Vector3.new(v.X, 0, v.Z).Magnitude
            if n > 1 then pcall(function() m.VectorVelocity = look * n + Vector3.new(0, v.Y, 0) end) end
        end
    end
end

local function minJerk(k) return k * k * k * (10 + k * (-15 + 6 * k)) end

local function dashing()
    local root = K.getRoot()
    if not root then return false end
    for _, m in ipairs(root:GetChildren()) do
        if m:IsA("BodyVelocity") or m:IsA("LinearVelocity") then return true end
    end
    local v = root.AssemblyLinearVelocity
    return Vector3.new(v.X, 0, v.Z).Magnitude > 42
end

local DASH_KEY = {fwd = Enum.KeyCode.W, back = Enum.KeyCode.S, left = Enum.KeyCode.A, right = Enum.KeyCode.D}
local DASH_SLOT = {fwd = "Dash", back = "DashBack", left = "DashLeft", right = "DashRight"}

local function pressDash(dir)
    local UIS = game:GetService("UserInputService")
    if dir == "fwd" and K.askedFrontDash then K.askedFrontDash() end
    local sent = false
    if UIS.KeyboardEnabled and K.keyDown then
        local way = DASH_KEY[dir]
        K.keyDown(way)
        K.key(K.KEYS.Dash)
        task.delay(0.07, function() K.keyUp(way) end)
        sent = true
    elseif K.fireSlot then
        sent = K.fireSlot(DASH_SLOT[dir]) and true or false
    end
    if not sent then K.dash(dir) return end
    task.delay(0.13, function()
        if not dashing() then K.dash(dir) end
    end)
end

local function pushed()
    local root = K.getRoot()
    if not root then return false end
    for _, m in ipairs(root:GetChildren()) do
        if m:IsA("BodyVelocity") or m:IsA("LinearVelocity") then return true end
    end
    return false
end

local function swing(cam, axis, deg)
    local focus = cam.Focus.Position
    cam.CFrame = CFrame.new(focus) * CFrame.fromAxisAngle(axis, math.rad(deg)) * CFrame.new(-focus) * cam.CFrame
end

local function ghost(c)
    local char = LP.Character
    if not char then return end
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") and part.CanCollide then
            c.solid[part] = true
            part.CanCollide = false
        end
    end
end

local function solid(c)
    for part in pairs(c.solid) do
        if part.Parent then part.CanCollide = true end
    end
    c.solid = {}
end

local function level(c)
    local cam = WS.CurrentCamera
    if cam and c.camTilt ~= 0 then
        swing(cam, cam.CFrame.RightVector, -c.camTilt)
        c.camTilt = 0
    end
end

local function eased(q, now)
    if not q then return 0 end
    local k = q.dur > 0 and math.clamp((now - q.t0) / q.dur, 0, 1) or 1
    local e = k
    if q.kind == "flick" then
        local m = k - 1
        e = 1 + 1.9 * m * m * m + 0.9 * m * m
    elseif q.kind == "drag" then
        e = k * k * (3 - 2 * k)
    end
    return q.a + (q.b - q.a) * e
end

local function brake(root)
    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
    movers(root, Vector3.zero)
end

local function drive(dt)
    local c = active
    if not c or c.id ~= token or not c.watching then return end
    local root = K.getRoot()
    if not root then return end
    dt = math.clamp(dt or 1 / 60, 1 / 240, 1 / 20)
    local now = os.clock()
    local at = c:where()
    if at and not c.frozen and c:gap() > 4.5 then
        local to = flat(at - root.Position)
        if to then
            local d = wrap(yawOf(to) - c.base)
            if math.abs(d) < 110 then
                local limit = 360 * dt
                c.base = c.base + math.clamp(d, -limit, limit)
            end
        end
    end
    if CFG.LegitHuman then c.noise = c.noise * 0.9 + (math.random() - 0.5) * 0.5 end
    c.yaw = c.base + eased(c.off, now) + c.noise
    c.tilt = eased(c.lean, now)
    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(c.yaw), 0) * CFrame.Angles(math.rad(c.tilt), 0, 0)
    root.AssemblyAngularVelocity = Vector3.zero
    if c.stopAt == 0 then ghost(c) end
    if c.steer and not c.halt and pushed() then
        local gap = c:gap()
        local near = c.stopAt > 0 and c.stopAt + math.max(0, c.reach)
        if near and (gap <= near or (gap < 14 and c:passed())) then
            c.halt = true
        elseif c.past and gap >= c.past and gap < 20 and c:passed() then
            c.halt = true
        else
            bend()
        end
    end
    if c.halt and pushed() then brake(root) end
end

local function walk()
    local c = active
    if not c or c.id ~= token or not c.step then return end
    if os.clock() > c.step.till then c.step = nil return end
    local hum, root = K.getHum(), K.getRoot()
    if not hum or not root then return end
    local dir
    if c.step.toward then
        local at = c:where()
        dir = at and flat(at - root.Position)
    else
        local look = flat(root.CFrame.LookVector)
        if look then dir = flat(look * c.step.f + Vector3.new(-look.Z, 0, look.X) * c.step.r) end
    end
    if dir then pcall(function() hum:Move(dir, false) end) end
end

local function repose()
    local c = active
    if not c or c.id ~= token or not c.yaw or not c.watching then return end
    local root = K.getRoot()
    if root then root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(c.yaw), 0) * CFrame.Angles(math.rad(c.tilt), 0, 0) end
end

local function camFollow(dt)
    local c = active
    if not c or c.id ~= token or not CFG.LegitCam or not c.watching or not c.yaw then return end
    local cam = WS.CurrentCamera
    if not cam then return end
    dt = math.clamp(dt or 1 / 60, 1 / 240, 1 / 20)
    local look = flat(cam.CFrame.LookVector)
    if not look then return end
    local diff = wrap(c.yaw - yawOf(look))
    local limit = 1500 * dt
    local step = math.clamp(diff * math.min(1, dt * 30), -limit, limit)
    if math.abs(step) > 0.05 then swing(cam, Vector3.yAxis, step) end
    local up = eased(c.pitch, os.clock())
    local more = up - c.camTilt
    if math.abs(more) > 0.05 then
        swing(cam, cam.CFrame.RightVector, more)
        c.camTilt = up
    end
end

local conn
local function bind()
    if conn then return end
    conn = RS.Stepped:Connect(function(_, dt) drive(dt) end)
    pcall(function() RS:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 1, camFollow) end)
    pcall(function() RS:BindToRenderStep(BIND .. "B", Enum.RenderPriority.Camera.Value + 2, repose) end)
    pcall(function() RS:BindToRenderStep(BIND .. "W", Enum.RenderPriority.Input.Value + 1, walk) end)
end

local function unbind()
    local c = active
    if c then solid(c) level(c) end
    active = nil
    if not conn then return end
    conn:Disconnect()
    conn = nil
    pcall(function() RS:UnbindFromRenderStep(BIND) end)
    pcall(function() RS:UnbindFromRenderStep(BIND .. "B") end)
    pcall(function() RS:UnbindFromRenderStep(BIND .. "W") end)
end

local C = {}
C.__index = C

local function down()
    local hum = K.getHum()
    if not hum then return true end
    if hum.PlatformStand then return true end
    local ok, state = pcall(function() return hum:GetState() end)
    return ok and (state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll)
end

function C:alive()
    if self.id ~= token or not K.getRoot() then return false end
    return not (self.watching and down())
end

function C:wait(sec)
    if self.lead then
        sec = sec + self.lead
        self.lead = nil
    end
    if self.human and CFG.LegitHuman then sec = sec + (math.random() - 0.5) * 0.03 end
    local t0 = os.clock()
    repeat task.wait() until os.clock() - t0 >= sec or not self:alive()
    return self:alive()
end

function C:target(range)
    local e = K.closestEnemy(range or 14)
    return e and (e.root or K.getRoot(e.char))
end

function C:lock(range)
    if not self.er or not self.er.Parent then self.er = self:target(range or 40) end
    return self.er ~= nil
end

function C:side()
    if self.way == "Esquerda" then return -1 end
    if self.way == "Direita" then return 1 end
    if not self.pick then
        lastSide = -lastSide
        self.pick = lastSide
    end
    return self.pick
end

function C:where()
    local er = self.er
    if not er or not er.Parent then return nil end
    return er.Position + er.AssemblyLinearVelocity * 0.09
end

function C:gap()
    local er, root = self.er, K.getRoot()
    if not er or not er.Parent or not root then return math.huge end
    local d = er.Position - root.Position
    return Vector3.new(d.X, 0, d.Z).Magnitude
end

function C:air()
    local er, root = self.er, K.getRoot()
    if not er or not er.Parent or not root then return false end
    return er.Position.Y - root.Position.Y > 2 or er.AssemblyLinearVelocity.Y > 14
end

function C:falling()
    local root = K.getRoot()
    return root ~= nil and root.AssemblyLinearVelocity.Y < -3
end

function C:until_(least, most, cond)
    if not self:wait(least) then return false end
    local t0 = os.clock()
    while self:alive() and os.clock() - t0 < most - least and not cond(self) do task.wait() end
    return self:alive()
end

function C:turn(kind, deg, dur, frozen)
    local now = os.clock()
    self.off = {a = eased(self.off, now), b = deg, t0 = now, dur = dur * self.stretch, kind = kind}
    if frozen ~= nil then self.frozen = frozen end
end

function C:look(up, dur)
    local now = os.clock()
    self.pitch = {a = eased(self.pitch, now), b = up, t0 = now, dur = dur * self.stretch, kind = "drag"}
end

function C:flick(deg, dur, up)
    self:turn("flick", deg * self:side() * self.wide, dur)
    if up then self:look(up, dur) end
end

function C:drag(deg, dur, up)
    self:turn("drag", deg * self:side() * self.wide, dur)
    if up then self:look(up, dur) end
end

function C:sweep(deg, dur)
    local from = eased(self.off, os.clock())
    self:turn("line", from + deg * self:side(), dur, true)
end

function C:back(dur, up)
    local root, at = K.getRoot(), self:where()
    local to = root and at and flat(at - root.Position)
    if to then
        local now = os.clock()
        local heading = self.base + eased(self.off, now)
        self.base = yawOf(to)
        self.off = {a = wrap(heading - self.base), b = 0, t0 = now, dur = dur * self.stretch, kind = "flick"}
    end
    self.frozen = false
    if up then self:look(up, dur) end
end

function C:bow(deg, dur)
    local now = os.clock()
    self.lean = {a = eased(self.lean, now), b = deg, t0 = now, dur = dur * self.stretch, kind = "drag"}
end

function C:aim()
    local root = K.getRoot()
    if not root then return end
    local look = flat(root.CFrame.LookVector)
    self.base = look and yawOf(look) or 0
    self.watching = true
    self:back(0.09)
end

function C:beat(sec) return self:wait(sec * self.stretch) end

function C:brake()
    local root = K.getRoot()
    self.steer = false
    self.halt = true
    if root then brake(root) end
end

function C:passed()
    local root, er = K.getRoot(), self.er
    if not root or not er or not er.Parent then return true end
    local look = flat(root.CFrame.LookVector)
    local to = flat(er.Position - root.Position)
    return not look or not to or look:Dot(to) < 0
end

function C:walk(f, r, dur)
    self.step = {f = f, r = r * self:side(), till = os.clock() + dur * self.stretch}
end

function C:approach(dur, range)
    range = (range or 4) + math.max(0, self.reach)
    if self:gap() <= range or self:gap() > 22 then return self:alive() end
    self.step = {toward = true, till = os.clock() + dur}
    local t0 = os.clock()
    while self:alive() and self:gap() > range and os.clock() - t0 < dur do task.wait() end
    if CFG.LegitSure then
        local t1 = os.clock()
        while self:alive() and self:gap() > range and self:gap() < 18 and os.clock() - t1 < 0.16 do
            local root, at = K.getRoot(), self:where()
            local way = root and at and flat(at - root.Position)
            if not way then break end
            root.AssemblyLinearVelocity = Vector3.new(way.X * 46, root.AssemblyLinearVelocity.Y, way.Z * 46)
            RS.Heartbeat:Wait()
        end
    end
    self.step = nil
    return self:alive()
end

function C:leap(margin, hit, power)
    K.jump()
    local v = power
    local root, er = K.getRoot(), self.er
    if not v and CFG.LegitSure and root and er and er.Parent then
        local h = er.Position.Y - root.Position.Y
        if h > 1.5 then
            v = math.clamp((h - (margin or 0) + 0.5 * WS.Gravity * hit * hit) / hit, 50, 75)
        end
    end
    task.wait()
    root = K.getRoot()
    if not root or self.id ~= token then return end
    local now = root.AssemblyLinearVelocity
    if v then
        root.AssemblyLinearVelocity = Vector3.new(now.X, v, now.Z)
    elseif now.Y < 10 then
        root.AssemblyLinearVelocity = Vector3.new(now.X, 50, now.Z)
    end
end

function C:dashReady()
    if CFG.DashGate == false or not K.frontDashReady then return true end
    local ready = K.frontDashReady()
    return ready and true or false
end

function C:dash(dir)
    dir = dir or "fwd"
    if not self.human then K.dash(dir) return end
    self.steer = dir == "fwd"
    self.halt = false
    pressDash(dir)
end

function C:hop_out() self:dash(self:side() < 0 and "left" or "right") end

function C:jump() K.jump() end
function C:m1() K.m1() end
function C:skill(n) K.skill(n) end

function C:finish(range)
    if not self:alive() or not self.er then return end
    range = (range or 6.5) + math.max(0, self.reach)
    self:back(0.07, 0)
    local turned = os.clock()
    self.halt, self.past = false, nil
    self.steer = true
    if self.stopAt == 0 then self.stopAt = 3 end
    solid(self)
    if CFG.LegitSure then self:approach(0.26, 4) end
    if not self:alive() or self:gap() > range then return end
    self:brake()
    if not CFG.LegitFinish then return end
    self:wait(math.max(0.02, turned + 0.09 * self.stretch - os.clock()))
    K.m1()
    self:wait(0.06)
end

function C:spin(deg)
    local root = K.getRoot()
    if not root then return end
    local cam = WS.CurrentCamera
    local rel = cam and root.CFrame:ToObjectSpace(cam.CFrame)
    root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(deg), 0)
    if rel then cam.CFrame = root.CFrame * rel end
end

function C:stick(er, dur, place)
    local t0 = os.clock()
    while self:alive() and er and er.Parent and os.clock() - t0 < dur do
        local root = K.getRoot()
        if not root then break end
        local lead = er.AssemblyLinearVelocity * ((tonumber(K.getPing and K.getPing()) or 80) / 1000 * 0.12)
        local at = er.Position + lead
        if place(root, at, os.clock() - t0, er) == false then break end
        root.AssemblyLinearVelocity = Vector3.zero
        RS.Heartbeat:Wait()
    end
    local root = K.getRoot()
    if root then root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, select(2, root.CFrame:ToOrientation()), 0) end
    return self:alive()
end

local function under(c, er, dur, drop, lay)
    return c:stick(er, dur, function(root, at)
        local cf = CFrame.new(at - Vector3.new(0, drop, 0))
        if lay then root.CFrame = cf * CFrame.Angles(math.rad(90), 0, 0) else root.CFrame = CFrame.lookAt(cf.Position, at) end
    end)
end

local function leap(power)
    K.jump()
    local root = K.getRoot()
    if not root then return end
    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(v.X, power, v.Z)
end

local function aimAt(er)
    local root = K.getRoot()
    if root and er and er.Parent then face(root, flat(er.Position - root.Position)) end
end

local function turnBy(deg)
    local root = K.getRoot()
    if not root then return end
    local cam = WS.CurrentCamera
    root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(deg), 0)
    if cam then
        local p = cam.Focus.Position
        cam.CFrame = CFrame.new(p) * CFrame.Angles(0, math.rad(deg), 0) * CFrame.new(-p) * cam.CFrame
    end
end

local function halt()
    local root = K.getRoot()
    if root then root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0) end
end

local function hop(c, range, delay, power, flickDelay, deg, stop)
    local er = c:target(range)
    if not er or not c:wait(delay) then return end
    aimAt(er)
    leap(power)
    if not c:wait(0.03) then return end
    c:dash()
    if not c:wait(flickDelay) then return end
    if deg == 0 then aimAt(er) else turnBy(deg * c:side()) end
    if c:wait(math.max(0.05, stop - flickDelay)) then halt() end
end

local T = {}
local function tech(d) T[#T + 1] = d end

tech({id = "twisted", name = "Instant Twisted", trig = "m4", front = true, icon = "tornado",
    pt = "Vira 90°, dá o dash e volta no alvo puxando o dash junto.", en = "Turns 90°, dashes and swings back, bending the dash onto the target.",
    raw = function(c)
        local er = c:target(30)
        if er then face(K.getRoot(), flat(er.Position - K.getRoot().Position)) end
        c:spin(90 * c:side())
        if not c:wait(0.05) then return end
        c:dash()
        if not c:wait(0.2) then return end
        local t0 = os.clock()
        while c:alive() and er and er.Parent and os.clock() - t0 < 0.5 do
            local root = K.getRoot()
            local to = er.Position + er.AssemblyLinearVelocity * 0.1 - root.Position
            if Vector3.new(to.X, 0, to.Z).Magnitude <= 4 then
                face(root, flat(to))
            else
                face(root, flat(to), 0.5)
                bend()
            end
            RS.Heartbeat:Wait()
        end
    end,
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        c:beat(0.03)
        c:flick(90, 0.07)
        if not c:beat(0.07) then return end
        c:dash()
        if not c:beat(0.11) then return end
        c.stopAt = 3.2
        c:drag(0, 0.17)
        if not c:beat(0.22) then return end
        c:finish()
    end})

tech({id = "lee", name = "Lee Twisted", trig = "m4", front = true, icon = "tornado",
    pt = "Flick para um lado, volta passando do ponto e segue o alvo.", en = "Flick one way, swing back past it and follow the target.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.17) then return end
        c:dash()
        c:flick(-35, 0.05)
        c:beat(0.07)
        c:flick(-80, 0.07)
        if not c:beat(0.09) then return end
        c:flick(55, 0.11)
        if not c:beat(0.12) then return end
        c:back(0.09)
        c:beat(0.1)
        c:finish()
    end})

tech({id = "drag", name = "Drag Tech", trig = "m4", front = true, icon = "move",
    pt = "Recua, dá o dash e arrasta a mira para o alvo.", en = "Steps back, dashes and drags the aim onto the target.",
    raw = function(c)
        local root = K.getRoot()
        local from = root.CFrame
        local to = from - from.LookVector * 5
        local t0 = os.clock()
        while c:alive() and os.clock() - t0 < 0.2 do
            local k = (os.clock() - t0) / 0.2
            K.getRoot().CFrame = from:Lerp(to, 1 - (1 - k) * (1 - k))
            RS.Heartbeat:Wait()
        end
        c:dash()
        local er = c:target(30)
        local t1 = os.clock()
        while c:alive() and er and er.Parent and os.clock() - t1 < 0.5 do
            face(K.getRoot(), flat(er.Position - K.getRoot().Position), 0.8)
            bend()
            RS.Heartbeat:Wait()
        end
    end,
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        c:walk(-1, 0, 0.17)
        if not c:beat(0.17) then return end
        c:flick(55, 0.06)
        c:dash()
        if not c:beat(0.08) then return end
        c:drag(0, 0.34)
        if not c:beat(0.36) then return end
        c:finish()
    end})

tech({id = "supa5", name = "Supa V5", trig = "upper", front = true, icon = "zap",
    pt = "Dash e fica colado por baixo, subindo em arco no final.", en = "Dash and stick underneath, arcing up at the end.",
    raw = function(c)
        if not c:wait(0.4) then return end
        local er = c:target(40)
        if not er then return end
        c:dash()
        c:stick(er, 0.7, function(root, at, el, e)
            if e.Parent:FindFirstChild("RecentM1Hit") then return false end
            local left = 0.7 - el
            if left <= 0.18 then
                local k = 1 - left / 0.18
                local a = k * math.pi
                root.CFrame = CFrame.lookAt(at + Vector3.new(math.cos(a) * 1.8, 3.5 * k, math.sin(a) * 1.8), at)
            else
                root.CFrame = CFrame.lookAt(at - Vector3.new(0, 2.8, 0), at)
            end
        end)
    end,
    legit = function(c)
        if not c:lock(40) then return end
        c:aim()
        if not c:until_(0.24, 0.4, c.air) then return end
        c.stopAt = 1.2
        c:leap(2.8, 0.38)
        c:beat(0.04)
        c:dash()
        c:flick(12, 0.06, 14)
        if not c:beat(0.14) then return end
        c:drag(0, 0.2, 30)
        if not c:beat(0.22) then return end
        c:flick(-18, 0.08, 34)
        c:beat(0.1)
        c:back(0.08, 10)
        c:beat(0.08)
        c:finish(7)
    end})

tech({id = "supad", name = "Supa Dash", trig = "upper", front = true, icon = "zap",
    pt = "Dash, escorrega para trás e olha para cima para pegar o alvo.", en = "Dash, slide back and look up to catch the target.",
    raw = function(c)
        local er = c:target(20)
        if er then face(K.getRoot(), flat(er.Position - K.getRoot().Position)) end
        if not c:wait(0.285) then return end
        c:dash()
        local back = -K.getRoot().CFrame.LookVector
        local t0, moved = os.clock(), 0
        while c:alive() and os.clock() - t0 < 0.115 do
            local k = math.min(1, (os.clock() - t0) / 0.5)
            local d = 3 * (1 - (1 - k) ^ 3)
            K.getRoot().CFrame = K.getRoot().CFrame + back * (d - moved)
            moved = d
            RS.Heartbeat:Wait()
        end
        local hum = K.getHum()
        if hum then hum.AutoRotate = false end
        local gyro = Instance.new("BodyGyro")
        gyro.P = 20000
        gyro.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
        gyro.CFrame = K.getRoot().CFrame * CFrame.Angles(math.rad(70), 0, 0)
        gyro.Parent = K.getRoot()
        c:wait(0.2)
        gyro:Destroy()
    end,
    legit = function(c)
        if not c:lock(20) then return end
        c:aim()
        if not c:wait(0.27) then return end
        c.stopAt = 3.5
        c:dash()
        if not c:beat(0.12) then return end
        c:brake()
        c:walk(-1, 0, 0.14)
        c:look(18, 0.1)
        if not c:beat(0.1) then return end
        c:look(52, 0.08)
        c:bow(70, 0.1)
        if not c:beat(0.2) then return end
        c:bow(0, 0.08)
        c:back(0.08, 0)
        c:beat(0.06)
        c:finish(7)
    end})

tech({id = "supad2", name = "Supa Dash V2", trig = "upper", front = true, icon = "zap",
    pt = "Dash mais tardio no olhar para cima: recua devagar e só levanta a mira no fim.", en = "Later look up: slides back slowly and lifts the aim at the end.",
    raw = function(c)
        local er = c:target(13)
        if not er then return end
        face(K.getRoot(), flat(er.Position - K.getRoot().Position))
        if not c:wait(0.29) then return end
        c:dash()
        local first = K.getRoot()
        if not first then return end
        local back = -first.CFrame.LookVector
        local t0, moved = os.clock(), 0
        while c:alive() and er.Parent and os.clock() - t0 < 0.44 do
            local root = K.getRoot()
            if not root then return end
            local gap = er.Position - root.Position
            if Vector3.new(gap.X, 0, gap.Z).Magnitude < 5 then
                local k = math.min(1, (os.clock() - t0) / 0.45)
                local d = 3 * (1 - (1 - k) ^ 3)
                root.CFrame = root.CFrame + back * (d - moved)
                moved = d
            end
            RS.Heartbeat:Wait()
        end
        local root, hum = K.getRoot(), K.getHum()
        if not root then return end
        if hum then hum.AutoRotate = false end
        local gyro = Instance.new("BodyGyro")
        gyro.P = 20000
        gyro.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
        gyro.CFrame = root.CFrame * CFrame.Angles(math.rad(70), 0, 0)
        gyro.Parent = root
        c:wait(0.18)
        gyro:Destroy()
        if hum then hum.AutoRotate = true end
    end,
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        if not c:wait(0.29) then return end
        c.stopAt = 4.5
        c:dash()
        if not c:beat(0.2) then return end
        c:brake()
        c:walk(-1, 0, 0.24)
        if not c:beat(0.24) then return end
        c:flick(6, 0.1, 40)
        c:beat(0.1)
        c:look(65, 0.1)
        c:bow(70, 0.12)
        if not c:beat(0.18) then return end
        c:bow(0, 0.1)
        c:back(0.1, 0)
        c:beat(0.06)
        c:finish(7)
    end})

tech({id = "oreo", name = "Oreo Tech", trig = "upper", front = true, icon = "circle-dot",
    pt = "Dash com pulo e câmera no braço do alvo.", en = "Dash with a jump and camera on the target's arm.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.28) then return end
        c:dash()
        c:leap(2, 0.34)
        c:flick(-55, 0.06)
        if not c:beat(0.08) then return end
        c:flick(30, 0.08)
        if not c:beat(0.1) then return end
        c:drag(22, 0.08)
        c:beat(0.08)
        c:back(0.08)
        c:beat(0.06)
        c:finish()
    end})

tech({id = "lix", name = "Lix Tech", trig = "upper", front = true, icon = "arrow-down",
    pt = "Dash, entra por baixo do alvo e sai de lado.", en = "Dash, slip under the target and exit sideways.",
    raw = function(c)
        local er = c:target(20)
        if not er or not c:wait(0.28) then return end
        c:dash()
        if not c:wait(0.08) then return end
        under(c, er, 0.45, 3)
        local root = K.getRoot()
        if root then root.CFrame = root.CFrame + root.CFrame.RightVector * (4 * c:side()) end
    end,
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:until_(0.22, 0.38, c.air) then return end
        c.stopAt, c.past = 0, 2.5
        c:dash()
        c:look(-10, 0.05)
        if not c:until_(0.08, 0.3, c.passed) then return end
        c:beat(0.05)
        c:flick(-40, 0.08, 20)
        c:hop_out()
        if not c:beat(0.18) then return end
        c:back(0.1, 15)
        c:beat(0.08)
        c:finish(8)
    end})

tech({id = "dripz", name = "Dripz Dash", trig = "upper", front = true, icon = "chevrons-right",
    pt = "Dash, pulo logo depois e a mira vai apertando no alvo.", en = "Dash, jump right after and the aim tightens on the target.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.26) then return end
        c:dash()
        c:flick(45, 0.06)
        if not c:beat(0.08) then return end
        c:leap(1.5, 0.3)
        c:flick(-18, 0.09)
        if not c:beat(0.11) then return end
        c:flick(-10, 0.06)
        c:beat(0.07)
        c:back(0.1)
        c:beat(0.08)
        c:finish()
    end})

tech({id = "meow", name = "Meow Tech", trig = "upper", front = true, icon = "sparkles",
    pt = "Dash e gruda deitado no alvo.", en = "Dash and stick to the target lying flat.",
    raw = function(c)
        local er = c:target(12)
        if not er or not c:wait(0.3) then return end
        c:dash()
        under(c, er, 0.3, -1, true)
    end,
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        if not c:wait(0.3) then return end
        c.stopAt = 1.2
        c:dash()
        if not c:beat(0.08) then return end
        c:bow(55, 0.06)
        c:beat(0.08)
        c:bow(84, 0.06)
        if not c:beat(0.2) then return end
        c:bow(0, 0.1)
        c:back(0.08)
        c:beat(0.08)
        c:finish()
    end})

tech({id = "meow2", name = "Meow V2", trig = "upper", front = true, icon = "star",
    pt = "Igual ao Meow, mas por cima.", en = "Like Meow, from above.",
    raw = function(c)
        local er = c:target(12)
        if not er or not c:wait(0.3) then return end
        c:dash()
        under(c, er, 0.3, -3, true)
    end,
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        if not c:until_(0.26, 0.4, c.air) then return end
        c.stopAt = 1.2
        c:leap(-2.5, 0.25)
        c:beat(0.03)
        c:dash()
        if not c:beat(0.09) then return end
        c:bow(40, 0.07)
        c:beat(0.1)
        c:bow(78, 0.08)
        c:look(-25, 0.08)
        if not c:beat(0.18) then return end
        c:bow(0, 0.1)
        c:back(0.1, 0)
        c:beat(0.06)
        c:finish(7)
    end})

tech({id = "floater", name = "Floater", trig = "upper", front = true, icon = "cloud",
    pt = "Pulo, dash no ar e câmera em arco.", en = "Jump, air dash and a camera arc.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.232) then return end
        c:leap(-1, 0.3)
        c:beat(0.04)
        c:dash()
        c:flick(85, 0.08, 10)
        if not c:beat(0.1) then return end
        c:drag(20, 0.1)
        if not c:beat(0.1) then return end
        c:drag(-45, 0.1)
        if not c:beat(0.1) then return end
        c:back(0.13, 0)
        c:beat(0.12)
        c:finish()
    end})

tech({id = "king", name = "K1ng Tech", trig = "upper", front = true, icon = "crown",
    pt = "Dash, pulo e virada de 180°.", en = "Dash, hop and a 180° turn.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.3) then return end
        c.stopAt, c.past = 0, 2.5
        c:dash()
        c:beat(0.02)
        c:leap(-1.5, 0.25)
        c:flick(14, 0.08)
        if not c:until_(0.06, 0.34, c.passed) then return end
        c:beat(0.05)
        c:brake()
        c:back(0.1)
        if not c:beat(0.12) then return end
        c:finish()
    end})

tech({id = "kitty", name = "Kitty Dash", trig = "upper", front = true, icon = "footprints",
    pt = "Pulo, dash com giro e câmera de volta no alvo.", en = "Jump, dash with a flip, camera back on the target.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.1) then return end
        c:jump()
        if not c:wait(0.26) then return end
        c.stopAt, c.past = 0, 2.5
        c:dash()
        c:look(-40, 0.06)
        if not c:beat(0.12) then return end
        c:flick(30, 0.06, -20)
        if not c:until_(0.02, 0.2, c.passed) then return end
        c:brake()
        c:back(0.09, 0)
        c:beat(0.11)
        c:finish()
    end})

tech({id = "kakyo", name = "Kakyo Tech", trig = "upper", icon = "shuffle",
    pt = "Pulo por baixo com a câmera presa no alvo.", en = "Under jump with the camera held on the target.",
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.3) then return end
        c:leap(3, 0.3)
        c:walk(1, 1, 0.14)
        c:flick(28, 0.08, 20)
        if not c:beat(0.14) then return end
        c:drag(10, 0.1)
        c:beat(0.1)
        c:back(0.08, 30)
        c:approach(0.2, 4)
        c:finish()
    end})

tech({id = "flick", name = "Uppercut Flick", trig = "m3", front = true, icon = "rotate-cw",
    pt = "Mini uppercut e dash em curva.", en = "Mini uppercut and a curved dash.",
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        c:jump()
        c:wait(0.04)
        c:m1()
        if not c:wait(0.22) then return end
        c:flick(90, 0.06)
        c:beat(0.04)
        c:dash()
        if not c:beat(0.1) then return end
        c:drag(10, 0.1)
        if not c:beat(0.08) then return end
        c:flick(-40, 0.08)
        c:beat(0.1)
        c:back(0.1)
        c:beat(0.08)
        c:finish()
    end})

tech({id = "updash", name = "Uppercut Dash", trig = "m3", front = true, icon = "orbit",
    pt = "Mini uppercut e dash dando a volta no alvo.", en = "Mini uppercut and a dash around the target.",
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        c:jump()
        c:wait(0.04)
        c:m1()
        if not c:wait(0.16) then return end
        c.stopAt = 0
        c:flick(80, 0.05)
        c:dash()
        if not c:beat(0.05) then return end
        c:sweep(-215, 0.19)
        if not c:beat(0.2) then return end
        c:brake()
        c:back(0.08)
        c:approach(0.3, 4)
        c:finish()
    end})

tech({id = "chip", name = "DMG Chip", trig = "m3", front = true, icon = "hand-fist",
    pt = "Mini uppercut, side dash e dash frontal.", en = "Mini uppercut, side dash and front dash.",
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        c:jump()
        c:wait(0.04)
        c:m1()
        if not c:wait(0.1) then return end
        c:hop_out()
        c:drag(-30, 0.14)
        if not c:beat(0.19) then return end
        c:back(0.07)
        c:dash()
        if not c:beat(0.24) then return end
        c:finish()
    end})

tech({id = "slam", name = "True Downslam", trig = "m2", icon = "arrow-down",
    pt = "Depois do 2º M1: pulo, 3º no ar e downslam.", en = "After the 2nd M1: jump, 3rd in the air, downslam.",
    legit = function(c)
        if not c:lock(14) then return end
        c:aim()
        c:jump()
        if not c:wait(0.13) then return end
        c:m1()
        if not c:until_(0.16, 0.5, c.falling) then return end
        c:look(-20, 0.1)
        c:approach(0.12, 3)
        c:m1()
        c:wait(0.12)
    end})

tech({id = "loop", name = "Loop Dash", trig = "dash", icon = "refresh-cw",
    pt = "No seu dash frontal: dá a volta no alvo e termina de frente.", en = "On your front dash: loop around the target and finish facing it.",
    raw = function(c)
        local er = c:target(40)
        if not er or not c:wait(0.05) then return end
        local start = K.getRoot().Position - er.Position
        local a0 = math.atan2(start.Z, start.X)
        local dir = c:side()
        c:stick(er, 0.45, function(root, at, el)
            local k = minJerk(math.min(1, el / 0.45))
            local r = 8 + (3 - 8) * k
            local a = a0 + dir * 2 * math.pi * k
            local pos = at + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
            root.CFrame = CFrame.lookAt(pos, Vector3.new(at.X, pos.Y, at.Z))
        end)
    end,
    legit = function(c)
        if not c:lock(40) then return end
        c:aim()
        if not c:wait(0.03) then return end
        c.stopAt = 0
        c.steer = true
        c:flick(95, 0.08)
        if not c:beat(0.08) then return end
        c:sweep(-300, 0.34)
        if not c:beat(0.35) then return end
        c:back(0.08)
        c:beat(0.05)
        c:finish()
    end})

tech({id = "upperloop", name = "Uppercut LoopDash", trig = "upper", front = true, icon = "refresh-cw",
    pt = "No uppercut: sobe, dash para frente, gira junto do alvo e para colado.", en = "On uppercut: hop, front dash, keep facing the target and stop right on it.",
    legit = function(c)
        if not c:lock(14) then return end
        c:aim()
        if not c:wait(0.3) then return end
        c.stopAt = 0
        c:leap(0, 0.3)
        c:beat(0.03)
        c:dash()
        c:flick(70, 0.07)
        if not c:beat(0.09) then return end
        c:sweep(-330, 0.42)
        if not c:beat(0.43) then return end
        c:back(0.08)
        c:brake()
        c:finish()
    end})

tech({id = "lethaldash", name = "Lethal Dash", trig = "lethal", front = true, icon = "flame",
    pt = "No fim do Lethal: pulo, dash e virada.", en = "At the end of Lethal: jump, dash and turn.",
    legit = function(c)
        if not c:lock(30) then return end
        if not c:wait(1.7) then return end
        c:aim()
        c:leap(-1, 0.25)
        c:dash()
        c:flick(40, 0.06)
        if not c:beat(0.12) then return end
        c:drag(-32, 0.16)
        if not c:beat(0.18) then return end
        c:back(0.1)
        c:beat(0.08)
        c:finish()
    end})

tech({id = "instalethal", name = "Instant Lethal", trig = "lethal", front = true, icon = "swords",
    pt = "Dash com pulo e câmera no alvo na descida.", en = "Dash with a jump, camera on the target coming down.",
    legit = function(c)
        if not c:lock(30) then return end
        if not c:wait(1.7) then return end
        c:aim()
        c:dash()
        c:leap(-2, 0.25)
        c:flick(80, 0.06, 15)
        if not c:beat(0.1) then return end
        c:drag(25, 0.14, 5)
        if not c:beat(0.14) then return end
        c:back(0.12, -25)
        c:beat(0.14)
        c:finish()
    end})

tech({id = "meowlethal", name = "Meow Lethal", trig = "lethal", front = true, icon = "magnet",
    pt = "No fim do Lethal: dash e gruda no alvo.", en = "At the end of Lethal: dash and stick.",
    raw = function(c)
        if not c:wait(1.7) then return end
        local er = c:target(12)
        if not er then return end
        c:dash()
        under(c, er, 0.5, -1, true)
    end,
    legit = function(c)
        if not c:lock(16) then return end
        if not c:wait(1.65) then return end
        c:aim()
        c.stopAt = 1
        c:dash()
        if not c:beat(0.1) then return end
        c:bow(84, 0.1)
        if not c:beat(0.36) then return end
        c:bow(0, 0.1)
        c:back(0.08)
        c:beat(0.08)
        c:finish()
    end})

tech({id = "boomy", name = "Boomy Lethal", trig = "lethal", front = true, icon = "rocket",
    pt = "Instant lethal com giro e salto alto.", en = "Instant lethal with a flip and a high jump.",
    raw = function(c)
        if not c:wait(1.7) then return end
        if not c:target(12) then return end
        c:dash()
        c:spin(180)
        local root = K.getRoot()
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(v.X, 65, v.Z)
        if not c:wait(0.1) then return end
        c:spin(180)
    end,
    legit = function(c)
        if not c:lock(16) then return end
        if not c:wait(1.7) then return end
        c:aim()
        c:dash()
        c.steer = false
        c:flick(180, 0.06)
        c:leap(nil, nil, 65)
        if not c:beat(0.1) then return end
        c:back(0.1, -20)
        c.steer = true
        if not c:beat(0.24) then return end
        c:finish()
    end})

tech({id = "kyoto", name = "Auto Kyoto", trig = "kyoto", icon = "wind",
    pt = "No fim do Flowing Water: skill 2 e avanço no alvo.", en = "As Flowing Water ends: skill 2 and surge in.",
    raw = function(c)
        if not c:wait(1.6) then return end
        local er = c:target(40)
        if er then face(K.getRoot(), flat(er.Position - K.getRoot().Position)) end
        c:skill(2)
        local t0 = os.clock()
        while c:alive() and os.clock() - t0 < 0.14 do
            local root = K.getRoot()
            local look = flat(root.CFrame.LookVector)
            if look then root.AssemblyLinearVelocity = look * 150 end
            RS.Heartbeat:Wait()
        end
    end,
    legit = function(c)
        if not c:lock(40) then return end
        if not c:wait(1.55) then return end
        c:aim()
        if not c:wait(0.06) then return end
        c:back(0.05)
        c:skill(2)
        if not c:beat(0.04) then return end
        c:approach(0.25, 4)
        c:finish()
    end})

tech({id = "floriz", name = "Floriz", trig = "upper", front = true, icon = "star",
    pt = "Pulo, dash e trava a mira no alvo.", en = "Jump, dash and lock aim on the target.",
    raw = function(c) hop(c, 150, 0.34, 55, 0.25, 0, 0.45) end,
    legit = function(c)
        if not c:lock(30) then return end
        c:aim()
        if not c:wait(0.34) then return end
        c:leap(-1, 0.25)
        c:dash()
        if not c:beat(0.25) then return end
        c:back(0.1, 8)
        c:beat(0.18)
        c:finish()
    end})

tech({id = "legacyoreo", name = "Legacy Oreo", trig = "upper", front = true, icon = "circle-dot",
    pt = "O Oreo antigo: pulo, dash e meia volta.", en = "The old Oreo: jump, dash and half turn.",
    raw = function(c) hop(c, 12, 0.34, 50, 0.2, 180, 0.35) end,
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        if not c:wait(0.34) then return end
        c:leap(0, 0.25)
        c:dash()
        if not c:beat(0.2) then return end
        c.steer = false
        c:flick(170, 0.1)
        if not c:beat(0.14) then return end
        c:back(0.1)
        c:beat(0.06)
        c:finish()
    end})

tech({id = "skibidi", name = "Skibidi", trig = "upper", front = true, icon = "rotate-cw",
    pt = "Pulo alto, dash e giro. É tech de zoeira.", en = "High jump, dash and spin. A joke tech.",
    raw = function(c) hop(c, 12, 0.31, 61, 0.2, 180, 0.39) end,
    legit = function(c)
        if not c:lock(16) then return end
        c:aim()
        if not c:wait(0.31) then return end
        c:leap(nil, nil, 61)
        c:dash()
        if not c:beat(0.2) then return end
        c.steer = false
        c:sweep(360, 0.24)
        if not c:beat(0.26) then return end
        c:back(0.1)
        c:finish()
    end})

tech({id = "flowdash", name = "Flow Dash", trig = "lethal", front = true, icon = "wind",
    pt = "Espera o Lethal acabar, pula, dá o dash e vira.", en = "Waits for Lethal to finish, jumps, dashes and turns.",
    raw = function(c) hop(c, 40, 1.55, 55, 0.2, 180, 0.4) end,
    legit = function(c)
        if not c:lock(40) then return end
        if not c:wait(1.55) then return end
        c:aim()
        c:leap(0, 0.25)
        c:dash()
        c:drag(22, 0.12)
        if not c:beat(0.2) then return end
        c.steer = false
        c:flick(180, 0.1)
        if not c:beat(0.14) then return end
        c:back(0.1)
        c:beat(0.06)
        c:finish()
    end})

tech({id = "lethalpush", name = "Lethal Dash V3", trig = "lethal", front = true, icon = "chevrons-right",
    pt = "Pulo, dash, empurrão até o alvo e meia volta.", en = "Jump, dash, push into the target and half turn.",
    raw = function(c)
        local er = c:target(60)
        if not er or not c:wait(1.61) then return end
        aimAt(er)
        leap(63)
        if not c:wait(0.03) then return end
        c:dash()
        if not c:wait(0.22) then return end
        local t0 = os.clock()
        while c:alive() and er.Parent and os.clock() - t0 < 0.23 do
            local root = K.getRoot()
            if not root then break end
            local to = er.Position + er.AssemblyLinearVelocity * 0.15 - root.Position
            local way = flat(to)
            if not way or Vector3.new(to.X, 0, to.Z).Magnitude < 2 then break end
            root.AssemblyLinearVelocity = Vector3.new(way.X * 75, root.AssemblyLinearVelocity.Y, way.Z * 75)
            face(root, way)
            RS.Heartbeat:Wait()
        end
        halt()
        turnBy(180 * c:side())
    end,
    legit = function(c)
        if not c:lock(60) then return end
        if not c:wait(1.61) then return end
        c:aim()
        c:leap(nil, nil, 63)
        c:dash()
        if not c:beat(0.22) then return end
        c:approach(0.22, 2.5)
        c.steer = false
        c:flick(180, 0.09)
        if not c:beat(0.12) then return end
        c:back(0.1)
        c:beat(0.05)
        c:finish()
    end})

S.LIST = T
local BY_ID = {}
for _, d in ipairs(T) do BY_ID[d.id] = d end

local TRIG = {
    {"upper", "No uppercut", "On uppercut"},
    {"m4", "No 4º M1", "On the 4th M1"},
    {"m3", "No 3º M1", "On the 3rd M1"},
    {"m2", "No 2º M1", "On the 2nd M1"},
    {"lethal", "No Lethal Whirlwind", "On Lethal Whirlwind"},
    {"kyoto", "No Flowing Water", "On Flowing Water"},
    {"dash", "No dash frontal", "On front dash"},
}

local function settle()
    local root, hum = K.getRoot(), K.getHum()
    if root then root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, select(2, root.CFrame:ToOrientation()), 0) end
    return hum
end

function S.cancel()
    token = token + 1
    if running and active then
        settle()
        local hum = K.getHum()
        if hum then hum.AutoRotate = true end
    end
    running = false
    unbind()
end

local function tuneKey(id, what) return "Tune_" .. id .. "_" .. what end
local BASE = {ms = 0, dist = 0, pace = 100, side = "Padrão", stop = 0, behind = 0, mark = "Não", ping = "Não", wheel = "Não"}
for _, d in ipairs(T) do
    for what, v in pairs(BASE) do
        local k = tuneKey(d.id, what)
        if CFG[k] == nil then CFG[k] = v end
    end
end

function S.tuned(id, what) return CFG[tuneKey(id, what)] end

function S.tune(id, what, v)
    if BASE[what] == nil then return end
    CFG[tuneKey(id, what)] = v
    pcall(K.saveConfig)
end

local function options(tab, Tr, d, style, el)
    local id = d.id
    local function num(label, what, min, max, step)
        return {label = label, min = min, max = max, step = step,
            get = function() return tonumber(S.tuned(id, what)) or BASE[what] end,
            set = function(x) S.tune(id, what, x) end}
    end
    local list = {num(Tr("Quando começar (ms, + mais tarde)", "When to start (ms, + is later)"), "ms", -600, 900, 10)}
    if style == "legit" then
        list[#list + 1] = num(Tr("Duração do movimento (%)", "Movement duration (%)"), "pace", 60, 180, 5)
        list[#list + 1] = num(Tr("Parar mais longe (studs)", "Stop farther away (studs)"), "dist", -2, 4, 0.5)
        list[#list + 1] = {label = Tr("Lado", "Side"), list = {"Padrão", "Alternar", "Direita", "Esquerda"},
            get = function() return S.tuned(id, "side") or "Padrão" end,
            set = function(x) S.tune(id, "side", x) end}
    end
    local function yes(label, what)
        return {label = label, list = {"Não", "Sim"},
            get = function() return S.tuned(id, what) or "Não" end,
            set = function(x) S.tune(id, what, x) end}
    end
    list[#list + 1] = num(Tr("Segurar ao colar no alvo (studs, 0 = não)", "Hold when touching target (studs, 0 = off)"), "stop", 0, 6, 0.5)
    if style == "raw" then
        list[#list + 1] = num(Tr("Começar atrás do alvo (studs, 0 = não)", "Start behind target (studs, 0 = off)"), "behind", 0, 12, 0.5)
    end
    list[#list + 1] = yes(Tr("Destacar o alvo", "Highlight the target"), "mark")
    list[#list + 1] = yes(Tr("Ajustar pelo ping", "Adjust for ping"), "ping")
    if d.trig == "upper" then list[#list + 1] = yes(Tr("Entrar no botão Próxima tech", "Include in Next tech button"), "wheel") end
    list[#list + 1] = {label = Tr("Testar agora (inimigo perto)", "Test now (enemy nearby)"), button = true, fn = function() S.run(id, style) end}
    list[#list + 1] = {label = Tr("Voltar ao padrão", "Back to default"), button = true, fn = function()
        for what, v in pairs(BASE) do S.tune(id, what, v) end
        if el and el.SetOptions then el:SetOptions(options(tab, Tr, d, style, el)) end
    end}
    return list
end

local function assist(c, d, human)
    local er = c:target(30)
    local shine, hold
    if er and S.tuned(d.id, "mark") == "Sim" and er.Parent then
        shine = Instance.new("Highlight")
        shine.FillColor = Color3.fromRGB(120, 210, 255)
        shine.FillTransparency = 0.65
        shine.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        shine.Parent = er.Parent
    end
    local back = tonumber(S.tuned(d.id, "behind")) or 0
    local root = K.getRoot()
    if er and root and not human and back > 0 then
        local spot = (er.CFrame * CFrame.new(0, 0, back)).Position
        root.CFrame = CFrame.lookAt(spot, Vector3.new(er.Position.X, spot.Y, er.Position.Z))
    end
    local near = tonumber(S.tuned(d.id, "stop")) or 0
    if er and near > 0 then
        hold = RS.Heartbeat:Connect(function()
            local r = K.getRoot()
            if not r or not er.Parent or c.id ~= token then return end
            local gap = er.Position - r.Position
            if Vector3.new(gap.X, 0, gap.Z).Magnitude <= near then
                r.AssemblyLinearVelocity = Vector3.new(0, r.AssemblyLinearVelocity.Y, 0)
            end
        end)
    end
    return function()
        if hold then hold:Disconnect() end
        if shine then shine:Destroy() end
    end
end

function S.run(id, style, late)
    local d = BY_ID[id]
    style = style or "legit"
    local human = style == "legit"
    local fn = d and d[style]
    if not fn then return false end
    if running or not K.getRoot() then return false end
    token = token + 1
    local c = setmetatable({id = token, human = human, tilt = 0, camTilt = 0, solid = {}, base = 0, noise = 0, stopAt = 3}, C)
    if d.front and not c:dashReady() then return false end
    local ms = tonumber(S.tuned(d.id, "ms")) or 0
    if d.trig == "lethal" then ms = ms + (tonumber(CFG.LethalExtra) or 250) end
    if human then ms = ms + (tonumber(CFG.LegitDelay) or 0) end
    if S.tuned(d.id, "ping") == "Sim" then ms = ms - math.clamp((tonumber(K.getPing()) or 0) / 2, 0, 120) end
    c.lead = ms / 1000 - (late or 0)
    local way = S.tuned(d.id, "side")
    c.way = (way == "Direita" or way == "Esquerda" or way == "Alternar") and way or CFG.LegitSide
    c.pace = (tonumber(CFG.LegitSmooth) or 100) * (tonumber(S.tuned(d.id, "pace")) or 100) / 100
    c.reach = tonumber(S.tuned(d.id, "dist")) or 0
    c.stretch = math.clamp(c.pace / 100, 0.5, 2)
    c.wide = 1
    if human and CFG.LegitHuman then
        c.stretch = c.stretch * (0.95 + math.random() * 0.1)
        c.wide = 0.93 + math.random() * 0.14
    end
    running = true
    if human then
        active = c
        bind()
    end
    task.spawn(function()
        local hum = K.getHum()
        local auto = hum and hum.AutoRotate
        if hum then hum.AutoRotate = false end
        local done = assist(c, d, human)
        local ok, err = pcall(fn, c)
        done()
        c.watching, c.steer, c.step = nil, nil, nil
        solid(c)
        level(c)
        if c.id == token and human then settle() end
        if hum and hum.Parent then hum.AutoRotate = auto end
        if c.id == token then
            running = false
            quiet = os.clock() + 0.6
            unbind()
        end
        if not ok and K.logError then K.logError("Tech " .. d.name, err) end
    end)
    task.delay(6, function()
        if c.id == token and running then S.cancel() end
    end)
    return true
end

function S.isRunning() return running end

local conns, chain, chainAt, seen = {}, 0, 0, {}

local function chosen(trig)
    local v = CFG.TechSel[trig]
    if type(v) ~= "string" then return nil end
    local id, style = v:match("^(%w+):(%a+)$")
    return id, style
end

local function fire(trig, late)
    local id, style = chosen(trig)
    if id then return S.run(id, style, late) end
    return false
end

local function onAnim(anim)
    local aid = anim.Animation and tostring(anim.Animation.AnimationId):match("%d+")
    if aid == LETHAL then seen.lethal = os.clock() elseif aid == KYOTO then seen.kyoto = os.clock() end
    if running or os.clock() < quiet then return end
    local a = anim.Animation
    local id = a and tostring(a.AnimationId):match("%d+")
    if not id then return end
    if id == LETHAL then seen.lethal = os.clock() fire("lethal") return end
    if id == KYOTO then seen.kyoto = os.clock() fire("kyoto") return end
    if id == FRONT then fire("dash") return end
    if not K.getRoot() or not K.closestEnemy(16) then return end
    if UPPER[id] then chain = 0 fire("upper") return end
    local m1 = id == M4 or (K.M1_ANIMS and K.M1_ANIMS[id])
    if not m1 then return end
    local now = os.clock()
    if now - chainAt > 1.1 then chain = 0 end
    chainAt = now
    chain = chain + 1
    if id == M4 then chain = 4 end
    if chain == 2 then fire("m2") elseif chain == 3 then fire("m3") elseif chain >= 4 then chain = 0 fire("m4") end
end

local function unhook()
    for _, c in pairs(conns) do c:Disconnect() end
    conns = {}
end

local function watch(char)
    if conns.anim then conns.anim:Disconnect() conns.anim = nil end
    local h = char and char:WaitForChild("Humanoid", 8)
    local an = h and (h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 5))
    if an then conns.anim = an.AnimationPlayed:Connect(onAnim) end
end

function S.refresh()
    local any = next(CFG.TechSel) ~= nil
    if not any then unhook() K.onGameAction("legit", nil) S.cancel() return end
    if conns.char then return end
    K.onGameAction("legit", function(kind, tool)
        if kind ~= "skill" or not tool or running or os.clock() < quiet then return end
        local name = string.lower(tool)
        local trig = name:find("lethal") and "lethal" or (name:find("flowing") and "kyoto")
        if not trig then return end
        local pressed = os.clock()
        task.delay(0.6, function()
            if running or os.clock() < quiet or (seen[trig] or 0) >= pressed - 0.1 then return end
            fire(trig, 0.6)
        end)
    end)
    conns.char = LP.CharacterAdded:Connect(function(c) S.cancel() watch(c) end)
    if LP.Character then task.spawn(watch, LP.Character) end
end

local toggles = {}

function S.pick(id, style, on)
    local d = BY_ID[id]
    if not d then return end
    local key = id .. ":" .. style
    if on then CFG.TechSel[d.trig] = key
    elseif CFG.TechSel[d.trig] == key then CFG.TechSel[d.trig] = nil end
    for k, t in pairs(toggles) do
        local tid, tstyle = k:match("^(%w+):(%a+)$")
        local other = BY_ID[tid]
        if other then
            local want = CFG.TechSel[other.trig] == k
            if t.value ~= want then pcall(function() t:Set(want, true) end) end
        end
    end
    S.refresh()
    pcall(K.saveConfig)
end

local function group(tab, Tr, style, title, open)
    for _, g in ipairs(TRIG) do
        local list = {}
        for _, d in ipairs(T) do
            if d.trig == g[1] and d[style] then list[#list + 1] = d end
        end
        if #list > 0 then
            local sec = tab:Section({Title = title .. Tr(g[2], g[3]), Opened = open and g[1] == "upper"})
            for _, d in ipairs(list) do
                local key = d.id .. ":" .. style
                local label = style == "raw" and (d.name .. Tr(" (direta)", " (direct)")) or d.name
                local el = sec:Toggle({Title = label, Desc = Tr(d.pt, d.en), Icon = d.icon, Value = CFG.TechSel[d.trig] == key,
                    Callback = function(v) S.pick(d.id, style, v) end})
                toggles[key] = el
                if el and el.SetOptions then el:SetOptions(options(tab, Tr, d, style, el)) end
            end
        end
    end
end

function S.buildTab(tab, Tr)
    local how = tab:Section({Title = Tr("Como funciona", "How it works"), Opened = true})
    how:Paragraph({Title = Tr("Sem botões na tela", "No on-screen buttons"), Desc = Tr(
        "Ligue a tech e jogue normal. No golpe do gatilho ela faz o que sua mão faria: pulo, o dash do próprio jogo, viradas de câmera e passos, sem teleporte, e termina no M1. Cada tech tem a própria sequência. Uma tech por gatilho.",
        "Turn a tech on and play normally. On the trigger move it does what your hand would: jump, the game's own dash, camera flicks and steps, with no teleport, ending in the M1. Every tech has its own sequence. One tech per trigger.")})
    group(tab, Tr, "legit", "", true)
    local swap = tab:Section({Title = Tr("Trocar de tech", "Switch tech"), Opened = false})
    swap:Toggle({Title = Tr("Botão Próxima tech na tela", "Next tech button on screen"), Desc = Tr("Cada toque liga a próxima tech de uppercut. Escolha quais entram na engrenagem de cada uma.", "Each tap turns on the next uppercut tech. Choose which ones join in each tech's settings."), Value = CFG.TechWheel == true,
        Callback = function(v) S.setSwitcher(v) end})
    local cfg = tab:Section({Title = Tr("Jeito da mão", "Hand feel"), Opened = false})
    cfg:Toggle({Title = Tr("Garantir o acerto", "Make it land"), Desc = Tr("Ajusta a altura do pulo ao alvo e, se o dash parar curto, dá o último passo antes do M1.", "Matches the jump height to the target and, if the dash stops short, takes the last step before the M1."), Value = CFG.LegitSure,
        Callback = function(v) CFG.LegitSure = v pcall(K.saveConfig) end})
    cfg:Toggle({Title = Tr("Terminar com M1", "Finish with M1"), Value = CFG.LegitFinish,
        Callback = function(v) CFG.LegitFinish = v pcall(K.saveConfig) end})
    cfg:Toggle({Title = Tr("Mover a câmera junto", "Move the camera too"), Desc = Tr("A câmera vira como a de quem faz a tech na mão. Desligada, a câmera fica toda com você.", "The camera turns like someone doing the tech by hand. Off, the camera is all yours."), Value = CFG.LegitCam,
        Callback = function(v) CFG.LegitCam = v pcall(K.saveConfig) end})
    cfg:Slider({Title = Tr("Duração do movimento (%)", "Movement duration (%)"), Step = 5, Value = {Min = 70, Max = 160, Default = CFG.LegitSmooth},
        Callback = function(v) CFG.LegitSmooth = v pcall(K.saveConfig) end})
    cfg:Slider({Title = Tr("Ajuste de tempo de todas (ms)", "Timing offset for all (ms)"), Step = 5, Value = {Min = -200, Max = 300, Default = CFG.LegitDelay},
        Callback = function(v) CFG.LegitDelay = v pcall(K.saveConfig) end})
    cfg:Slider({Title = Tr("Atraso extra das techs de Lethal (ms)", "Extra delay for Lethal techs (ms)"), Desc = Tr("Se o Lethal ainda sair cedo, aumente. Se sair tarde, diminua.", "If Lethal techs still go early, raise it. If late, lower it."), Step = 10, Value = {Min = -300, Max = 900, Default = CFG.LethalExtra},
        Callback = function(v) CFG.LethalExtra = v pcall(K.saveConfig) end})
    cfg:Dropdown(K.trDD({Title = Tr("Lado", "Side"), Values = {"Alternar", "Direita", "Esquerda"}, Value = CFG.LegitSide,
        Callback = function(v) CFG.LegitSide = v pcall(K.saveConfig) end}))
    cfg:Toggle({Title = Tr("Variar tempo e velocidade", "Vary timing and speed"), Value = CFG.LegitHuman,
        Callback = function(v) CFG.LegitHuman = v pcall(K.saveConfig) end})
    S.refresh()
end

function S.buildRaw(tab, Tr)
    group(tab, Tr, "raw", Tr("Techs novas · ", "New techs · "), false)
end

function S.next()
    local pool, all = {}, {}
    for _, d in ipairs(T) do
        if d.trig == "upper" then
            all[#all + 1] = d
            if S.tuned(d.id, "wheel") == "Sim" then pool[#pool + 1] = d end
        end
    end
    if #pool == 0 then pool = all end
    local now, style = chosen("upper")
    local at = 0
    for i, d in ipairs(pool) do
        if d.id == now then at = i end
    end
    local d = pool[at % #pool + 1]
    local way = (style and d[style]) and style or (d.legit and "legit" or "raw")
    S.pick(d.id, way, true)
    return d.name
end

local wheel
function S.setSwitcher(on)
    CFG.TechWheel = on and true or false
    if wheel then wheel:Destroy() wheel = nil end
    if not on then return end
    wheel = Instance.new("ScreenGui")
    wheel.Name = "KV_" .. tostring(math.random(1e6))
    wheel.ResetOnSpawn = false
    wheel.DisplayOrder = 40
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -12, 0.38, 0)
    b.Size = UDim2.fromOffset(118, 36)
    b.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    b.BackgroundTransparency = 0.15
    b.TextColor3 = Color3.fromRGB(240, 240, 248)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextTruncate = Enum.TextTruncate.AtEnd
    local now = chosen("upper")
    b.Text = now and BY_ID[now] and BY_ID[now].name or (K.getLang() == "en" and "Next tech" or "Próxima tech")
    b.Parent = wheel
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = b
    b.Activated:Connect(function() b.Text = S.next() end)
    wheel.Parent = K.getGuiParent()
end

function S.stopAll()
    S.setSwitcher(false)
    CFG.TechSel = {}
    for _, t in pairs(toggles) do pcall(function() t:Set(false, true) end) end
    unhook()
    K.onGameAction("legit", nil)
    S.cancel()
end

return S
