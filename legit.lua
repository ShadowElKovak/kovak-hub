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
if type(CFG.TechSel) ~= "table" then CFG.TechSel = {} end

local UPPER = {["10503381238"] = true, ["13379003796"] = true}
local M4, LETHAL, KYOTO, FRONT = "13294471966", "12296113986", "12273188754", "10479335397"
local BIND = "KovakTechCam"

local running, token, quiet = false, 0, 0
local yawStep, pitchStep = 0, 0
local bound, lastSide = false, -1

local function flat(v)
    local f = Vector3.new(v.X, 0, v.Z)
    if f.Magnitude < 0.001 then return nil end
    return f.Unit
end

local function camStep()
    if yawStep == 0 and pitchStep == 0 then return end
    local cam, root = WS.CurrentCamera, K.getRoot()
    local y, p = yawStep, pitchStep
    yawStep, pitchStep = 0, 0
    if not cam or not root then return end
    local o = root.Position
    local turn = CFrame.Angles(0, -math.rad(y), 0)
    if p ~= 0 then turn = turn * CFrame.fromAxisAngle(cam.CFrame.RightVector, math.rad(p)) end
    cam.CFrame = CFrame.new(o) * turn * CFrame.new(-o) * cam.CFrame
end

local function bind()
    if bound then return end
    bound = true
    RS:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 1, camStep)
end

local function unbind()
    if not bound then return end
    bound, yawStep, pitchStep = false, 0, 0
    pcall(function() RS:UnbindFromRenderStep(BIND) end)
end

local function face(root, dir, alpha)
    if not root or not dir then return end
    local goal = CFrame.lookAt(root.Position, root.Position + dir)
    root.CFrame = alpha and alpha < 1 and root.CFrame:Lerp(goal, alpha) or goal
end

local function followCam()
    local cam, root = WS.CurrentCamera, K.getRoot()
    if cam and root then face(root, flat(cam.CFrame.LookVector)) end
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

local C = {}
C.__index = C

function C:alive() return self.id == token and K.getRoot() ~= nil end

function C:wait(sec)
    if self.soft and CFG.LegitHuman then sec = sec + (math.random() - 0.5) * 0.028 end
    local t0 = os.clock()
    repeat
        task.wait()
        if self.follow then followCam() end
    until os.clock() - t0 >= sec or not self:alive()
    return self:alive()
end

function C:target(range)
    local e = K.closestEnemy(range or 14)
    return e and (e.root or K.getRoot(e.char))
end

function C:side()
    if CFG.LegitSide == "Esquerda" then return -1 end
    if CFG.LegitSide == "Direita" then return 1 end
    if not self.pick then
        lastSide = -lastSide
        self.pick = lastSide
    end
    return self.pick
end

function C:sweep(deg, pitch, dur)
    local over = 0
    if self.soft then
        dur = dur * (CFG.LegitSmooth or 100) / 100
        if CFG.LegitHuman then
            dur = dur * (0.9 + math.random() * 0.22)
            if math.abs(deg) < 300 then
                deg = deg * (0.96 + math.random() * 0.08)
                if math.abs(deg) > 60 then over = deg * (0.03 + math.random() * 0.04) end
            end
        end
    end
    dur = math.max(dur, 0.035)
    local function run(yaw, tilt, len)
        local doneY, doneP, t0 = 0, 0, os.clock()
        while self:alive() do
            local k = math.min(1, (os.clock() - t0) / len)
            local e = minJerk(k)
            yawStep = yawStep + (yaw * e - doneY)
            pitchStep = pitchStep + (tilt * e - doneP)
            doneY, doneP = yaw * e, tilt * e
            task.wait()
            followCam()
            if k >= 1 then break end
        end
    end
    run(deg + over, pitch, dur)
    if over ~= 0 then run(-over, 0, 0.07) end
    return self:alive()
end

function C:turn(deg, dur) return self:sweep(deg, 0, dur) end

function C:dip(deg, dur)
    self:sweep(0, -deg, dur * 0.5)
    return self:sweep(0, deg, dur * 0.5)
end

function C:aim(dur, speed, part)
    local er = self:target(40)
    if not er then return self:wait(dur) end
    local model = er.Parent
    local at = model and part and model:FindFirstChild(part) or er
    local t0, last = os.clock(), os.clock()
    while self:alive() and at.Parent and os.clock() - t0 < dur do
        local cam = WS.CurrentCamera
        local look = cam and flat(cam.CFrame.LookVector)
        local root = K.getRoot()
        local to = root and flat(at.Position - root.Position)
        local now = os.clock()
        local dt = math.min(0.05, now - last)
        last = now
        if look and to then
            local a = math.deg(math.atan2(look.X * to.Z - look.Z * to.X, look.X * to.X + look.Z * to.Z))
            local cap = (speed or 600) * dt
            local step = a * math.min(1, dt * 14)
            yawStep = yawStep + math.max(-cap, math.min(cap, step))
        end
        task.wait()
        followCam()
    end
    return self:alive()
end

function C:ride(dur, speed)
    local t0 = os.clock()
    while self:alive() and os.clock() - t0 < dur do
        self:aim(0.03, speed or 420)
        bend()
    end
    return self:alive()
end

function C:dashReady()
    if CFG.DashGate == false or not K.frontDashReady then return true end
    local ready = K.frontDashReady()
    return ready and true or false
end

function C:dash(dir) K.dash(dir or "fwd") end
function C:jump() K.jump() end
function C:m1() K.m1() end
function C:skill(n) K.skill(n) end

function C:back(sec)
    local hum, root = K.getHum(), K.getRoot()
    local dir = root and flat(-root.CFrame.LookVector)
    local t0 = os.clock()
    while hum and dir and self:alive() and os.clock() - t0 < sec do
        hum:Move(dir, false)
        task.wait()
    end
    if hum then hum:Move(Vector3.zero, false) end
    return self:alive()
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
            if Vector3.new(to.X, 0, to.Z).Magnitude <= 4 then break end
            face(root, flat(to), 0.5)
            bend()
            RS.Heartbeat:Wait()
        end
    end,
    legit = function(c)
        c.follow = true
        if not c:turn(88 * c:side(), 0.085) then return end
        c:dash()
        if not c:wait(0.17) then return end
        c:ride(0.42, 620)
    end})

tech({id = "lee", name = "Lee Twisted", trig = "m4", front = true, icon = "tornado",
    pt = "Flick para um lado, volta passando do ponto e segue o alvo.", en = "Flick one way, swing back past it and follow the target.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.19) then return end
        c:dash()
        if not c:wait(0.18) then return end
        c:turn(-90 * c:side(), 0.06)
        c:turn(112 * c:side(), 0.075)
        c:ride(0.3)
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
        c.follow = true
        if not c:back(0.14) then return end
        c:turn(34 * c:side(), 0.07)
        c:dash()
        c:ride(0.45)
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
        c.follow = true
        c:aim(0.12, 500)
        if not c:wait(0.17) then return end
        c:dash()
        if not c:wait(0.1) then return end
        c:dip(-24, 0.26)
        c:aim(0.2, 420)
    end})

tech({id = "oreo", name = "Oreo Tech", trig = "upper", front = true, icon = "circle-dot",
    pt = "Dash com pulo e câmera no braço do alvo.", en = "Dash with a jump and camera on the target's arm.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.3) then return end
        c:dash()
        c:jump()
        c:dip(14, 0.3)
        if not c:wait(0.2) then return end
        c:aim(0.22, 700, "Right Arm")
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
        c.follow = true
        if not c:wait(0.3) then return end
        c:dash()
        c:dip(20, 0.24)
        c:turn(-40 * c:side(), 0.1)
        c:aim(0.22, 600)
    end})

tech({id = "dripz", name = "Dripz Dash", trig = "upper", front = true, icon = "chevrons-right",
    pt = "Dash, pulo logo depois e a mira vai apertando no alvo.", en = "Dash, jump right after and the aim tightens on the target.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.26) then return end
        c:dash()
        if not c:wait(0.08) then return end
        c:jump()
        c:aim(0.12, 160)
        c:aim(0.12, 340)
        c:aim(0.18, 620)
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
        c.follow = true
        if not c:wait(0.3) then return end
        c:dash()
        c:dip(26, 0.2)
        c:aim(0.3, 700)
    end})

tech({id = "meow2", name = "Meow V2", trig = "upper", front = true, icon = "star",
    pt = "Igual ao Meow, mas por cima.", en = "Like Meow, from above.",
    raw = function(c)
        local er = c:target(12)
        if not er or not c:wait(0.3) then return end
        c:dash()
        under(c, er, 0.3, -3, true)
    end})

tech({id = "floater", name = "Floater", trig = "upper", front = true, icon = "cloud",
    pt = "Pulo, dash no ar e câmera em arco.", en = "Jump, air dash and a camera arc.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.232) then return end
        c:jump()
        c:turn(55 * c:side(), 0.11)
        c:dash()
        c:turn(-55 * c:side(), 0.2)
        c:aim(0.14, 600)
    end})

tech({id = "king", name = "K1ng Tech", trig = "upper", front = true, icon = "crown",
    pt = "Dash, pulo e virada de 180°.", en = "Dash, hop and a 180° turn.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.3) then return end
        c:dash()
        c:jump()
        if not c:wait(0.2) then return end
        c:turn(180 * c:side(), 0.09)
    end})

tech({id = "kitty", name = "Kitty Dash", trig = "upper", front = true, icon = "footprints",
    pt = "Pulo, dash com giro e câmera de volta no alvo.", en = "Jump, dash with a flip, camera back on the target.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.1) then return end
        c:jump()
        if not c:wait(0.3) then return end
        c:dash()
        c:turn(180 * c:side(), 0.08)
        c:aim(0.24, 900, "Left Arm")
    end})

tech({id = "kakyo", name = "Kakyo Tech", trig = "upper", icon = "shuffle",
    pt = "Pulo por baixo com a câmera presa no alvo.", en = "Under jump with the camera held on the target.",
    legit = function(c)
        c.follow = true
        if not c:wait(0.3) then return end
        c:jump()
        c:dip(18, 0.3)
        c:aim(0.3, 800, "Right Arm")
    end})

tech({id = "flick", name = "Uppercut Flick", trig = "m3", front = true, icon = "rotate-cw",
    pt = "Mini uppercut e dash em curva.", en = "Mini uppercut and a curved dash.",
    legit = function(c)
        c.follow = true
        c:jump()
        c:wait(0.04)
        c:m1()
        if not c:wait(0.22) then return end
        c:turn(70 * c:side(), 0.11)
        c:dash()
        c:turn(-70 * c:side(), 0.2)
        c:aim(0.12, 600)
    end})

tech({id = "updash", name = "Uppercut Dash", trig = "m3", front = true, icon = "orbit",
    pt = "Mini uppercut e dash dando a volta no alvo.", en = "Mini uppercut and a dash around the target.",
    legit = function(c)
        c.follow = true
        c:jump()
        c:wait(0.04)
        c:m1()
        if not c:wait(0.16) then return end
        c:dash()
        c:turn(360 * c:side(), 0.46)
        c:aim(0.12, 600)
    end})

tech({id = "chip", name = "DMG Chip", trig = "m3", front = true, icon = "hand-fist",
    pt = "Mini uppercut, side dash e dash frontal.", en = "Mini uppercut, side dash and front dash.",
    legit = function(c)
        c.follow = true
        c:jump()
        c:wait(0.04)
        c:m1()
        if not c:wait(0.1) then return end
        c:dash(c:side() < 0 and "left" or "right")
        if not c:wait(0.3) then return end
        c:aim(0.14, 600)
        c:dash()
    end})

tech({id = "slam", name = "True Downslam", trig = "m2", icon = "arrow-down",
    pt = "Depois do 2º M1: pulo, 3º no ar e downslam.", en = "After the 2nd M1: jump, 3rd in the air, downslam.",
    legit = function(c)
        c.follow = true
        c:jump()
        if not c:wait(0.14) then return end
        c:m1()
        if not c:wait(0.33) then return end
        c:dip(16, 0.16)
        c:m1()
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
        c.follow = true
        if not c:wait(0.05) then return end
        local dir = c:side()
        for _ = 1, 4 do
            if not c:turn(90 * dir, 0.1) then return end
            bend()
        end
        c:aim(0.14, 700)
    end})

tech({id = "lethaldash", name = "Lethal Dash", trig = "lethal", front = true, icon = "flame",
    pt = "No fim do Lethal: pulo, dash e virada.", en = "At the end of Lethal: jump, dash and turn.",
    legit = function(c)
        c.follow = true
        if not c:wait(1.7) then return end
        c:jump()
        c:dash()
        if not c:wait(0.2) then return end
        c:turn(180 * c:side(), 0.09)
    end})

tech({id = "instalethal", name = "Instant Lethal", trig = "lethal", front = true, icon = "swords",
    pt = "Dash com pulo e câmera no alvo na descida.", en = "Dash with a jump, camera on the target coming down.",
    legit = function(c)
        c.follow = true
        if not c:wait(1.7) then return end
        c:dash()
        c:jump()
        if not c:wait(0.5) then return end
        c:aim(0.3, 700, "Right Arm")
    end})

tech({id = "meowlethal", name = "Meow Lethal", trig = "lethal", front = true, icon = "magnet",
    pt = "No fim do Lethal: dash e gruda no alvo.", en = "At the end of Lethal: dash and stick.",
    raw = function(c)
        if not c:wait(1.7) then return end
        local er = c:target(12)
        if not er then return end
        c:dash()
        under(c, er, 0.5, -1, true)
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
        c.follow = true
        if not c:wait(1.6) then return end
        c:aim(0.12, 600)
        c:skill(2)
        if not c:wait(0.1) then return end
        c:dash()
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

function S.cancel()
    token = token + 1
    running = false
    unbind()
end

function S.run(id, style)
    local d = BY_ID[id]
    local fn = d and d[style or "legit"]
    if not fn then return false end
    if running or not K.getRoot() then return false end
    token = token + 1
    local c = setmetatable({id = token, soft = style == "legit"}, C)
    if d.front and not c:dashReady() then return false end
    running = true
    if c.soft then c.wait = function(self, sec) return C.wait(self, math.max(0, sec + (CFG.LegitDelay or 0) / 1000)) end end
    bind()
    task.spawn(function()
        local hum = K.getHum()
        local auto = hum and hum.AutoRotate
        if hum then hum.AutoRotate = false end
        local ok, err = pcall(fn, c)
        if hum and hum.Parent then hum.AutoRotate = auto end
        if c.id == token then
            running = false
            quiet = os.clock() + 0.6
            task.wait()
            if not running then unbind() end
        end
        if not ok and K.logError then K.logError("Tech " .. d.name, err) end
    end)
    return true
end

function S.isRunning() return running end

local conns, chain, chainAt = {}, 0, 0

local function chosen(trig)
    local v = CFG.TechSel[trig]
    if type(v) ~= "string" then return nil end
    local id, style = v:match("^(%w+):(%a+)$")
    return id, style
end

local function fire(trig)
    local id, style = chosen(trig)
    if id then return S.run(id, style) end
    return false
end

local function onAnim(anim)
    if running or os.clock() < quiet then return end
    local a = anim.Animation
    local id = a and tostring(a.AnimationId):match("%d+")
    if not id then return end
    if id == LETHAL then fire("lethal") return end
    if id == KYOTO then fire("kyoto") return end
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
    if h then conns.anim = h.AnimationPlayed:Connect(onAnim) end
end

function S.refresh()
    local any = next(CFG.TechSel) ~= nil
    if not any then unhook() S.cancel() return end
    if conns.char then return end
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
                toggles[key] = sec:Toggle({Title = d.name, Desc = Tr(d.pt, d.en), Icon = d.icon, Value = CFG.TechSel[d.trig] == key,
                    Callback = function(v) S.pick(d.id, style, v) end})
            end
        end
    end
end

function S.buildTab(tab, Tr)
    local how = tab:Section({Title = Tr("Como funciona", "How it works"), Opened = true})
    how:Paragraph({Title = Tr("Sem botões na tela", "No on-screen buttons"), Desc = Tr(
        "Ligue a tech e jogue normal. Quando você faz o golpe do gatilho, o resto sai com a sua câmera virando e os comandos normais do jogo, sem teleporte. Uma tech por gatilho.",
        "Turn a tech on and play normally. When you do the trigger move, the rest plays out with your camera turning and the game's normal inputs, no teleport. One tech per trigger.")})
    group(tab, Tr, "legit", "", true)
    local cfg = tab:Section({Title = Tr("Jeito da mão", "Hand feel"), Opened = false})
    cfg:Slider({Title = Tr("Lentidão da câmera (%)", "Camera slowness (%)"), Step = 5, Value = {Min = 60, Max = 180, Default = CFG.LegitSmooth},
        Callback = function(v) CFG.LegitSmooth = v end})
    cfg:Slider({Title = Tr("Ajuste de tempo (ms)", "Timing offset (ms)"), Step = 5, Value = {Min = -120, Max = 200, Default = CFG.LegitDelay},
        Callback = function(v) CFG.LegitDelay = v end})
    cfg:Dropdown(K.trDD({Title = Tr("Lado", "Side"), Values = {"Alternar", "Direita", "Esquerda"}, Value = CFG.LegitSide,
        Callback = function(v) CFG.LegitSide = v pcall(K.saveConfig) end}))
    cfg:Toggle({Title = Tr("Variar tempo e ângulo", "Vary timing and angle"), Value = CFG.LegitHuman,
        Callback = function(v) CFG.LegitHuman = v end})
    S.refresh()
end

function S.buildRaw(tab, Tr)
    group(tab, Tr, "raw", Tr("Techs novas · ", "New techs · "), false)
end

function S.stopAll()
    CFG.TechSel = {}
    for _, t in pairs(toggles) do pcall(function() t:Set(false, true) end) end
    unhook()
    S.cancel()
end

return S
