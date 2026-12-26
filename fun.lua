local K = shared.Kovak
local S = {}
K.mods.fun = S

local CFG = K.CFG
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer

local function L2(pt, en) return (K.getLang and K.getLang() == "en") and en or pt end

local DEFAULTS = {
    F_FlingPower = 500000, F_FlingTime = 2.5,
    F_Touch = false, F_TouchPower = 10000,
    F_Heli = false, F_HeliSpeed = 18, F_HeliHeight = 8, F_GhostY = 0,
    F_Dead = false, F_Hover = false, F_HoverHeight = 6,
    F_Disco = false, F_Rings = false, F_Shadows = false,
    F_DeathESP = true,
}
for k, v in pairs(DEFAULTS) do if CFG[k] == nil then CFG[k] = v end end
pcall(K.loadConfig)

local conns = {}
local function unbind(n) if conns[n] then conns[n]:Disconnect() conns[n] = nil end end
local function root() return K.getRoot() end

K.Deaths = K.Deaths or {}
local watched = {}
local function watchChar(plr, char)
    local hum = char:WaitForChild("Humanoid", 8)
    if not hum or watched[hum] then return end
    watched[hum] = true
    local counted = false
    hum.Died:Connect(function()
        if counted then return end
        counted = true
        K.Deaths[plr.Name] = (K.Deaths[plr.Name] or 0) + 1
    end)
end
local function watchPlayer(plr)
    if plr.Character then task.spawn(watchChar, plr, plr.Character) end
    plr.CharacterAdded:Connect(function(c) task.spawn(watchChar, plr, c) end)
end
for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end
Players.PlayerAdded:Connect(watchPlayer)
function S.deaths(plr) return K.Deaths[typeof(plr) == "Instance" and plr.Name or tostring(plr)] or 0 end

local flinging = false
local function setPhys(r, on)
    if on then
        r.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5, 1, 1)
    else
        r.CustomPhysicalProperties = nil
    end
end

function S.fling(plr, dur)
    if flinging then return false end
    local r = root()
    local tr = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    local hum = plr and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
    if not r or not tr or not hum or hum.Health <= 0 then
        K.notify("Fling", L2("Alvo inválido ou morto.", "Invalid or dead target."), 3)
        return false
    end
    flinging = true
    local home = r.CFrame
    local power = CFG.F_FlingPower or 500000
    local limit = dur or CFG.F_FlingTime or 2.5
    local myHum = K.getHum()
    local savedState
    if myHum then savedState = myHum.PlatformStand end
    setPhys(r, true)
    local t0 = tick()
    local c
    local done = false
    local function finish()
        if done then return end
        done = true
        if c then c:Disconnect() end
        task.spawn(function()
            for _ = 1, 8 do
                local rr = root()
                if rr then
                    rr.AssemblyLinearVelocity = Vector3.zero
                    rr.AssemblyAngularVelocity = Vector3.zero
                    rr.CFrame = home
                end
                RS.Heartbeat:Wait()
            end
            local rr = root()
            if rr then setPhys(rr, false) end
            if myHum and myHum.Parent then myHum.PlatformStand = savedState or false end
            flinging = false
        end)
    end
    c = RS.Heartbeat:Connect(function()
        local rr = root()
        local t = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        local th = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        if not rr or not t or not th or th.Health <= 0 or tick() - t0 > limit then finish() return end

        if t.AssemblyLinearVelocity.Magnitude > 600 or (t.Position - home.Position).Magnitude > 1500 then finish() return end
        local lead = t.AssemblyLinearVelocity * 0.08
        rr.CFrame = CFrame.new(t.Position + lead + Vector3.new(0, math.sin(tick() * 40) * 0.8, 0)) * CFrame.Angles(math.rad(math.random(0, 360)), 0, math.rad(math.random(0, 360)))
        rr.AssemblyLinearVelocity = Vector3.new(power, power, power) * (math.random() > 0.5 and 1 or -1)
        rr.AssemblyAngularVelocity = Vector3.new(power, power, power)
    end)
    return true
end

function S.flingByName(name)
    local lower = tostring(name or ""):lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and (p.Name:lower() == lower or p.DisplayName:lower() == lower) then return S.fling(p) end
    end
    K.notify("Fling", L2("Jogador não encontrado.", "Player not found."), 3)
    return false
end

function S.flingNearest()
    local e = K.closestEnemy(300)
    if not e then K.notify("Fling", L2("Ninguém por perto.", "Nobody nearby."), 3) return false end
    return S.fling(e.player)
end

function S.flingAll()
    if flinging then return end
    task.spawn(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and not K.isWhitelisted(p) and p.Character then
                S.fling(p, 1.6)
                local t0 = tick()
                while flinging and tick() - t0 < 6 do task.wait(0.1) end
                task.wait(0.15)
            end
        end
    end)
end

function S.playerNames()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then t[#t + 1] = p.Name end end
    table.sort(t)
    if #t == 0 then t[1] = "(ninguém)" end
    return t
end

local touchToken = 0
function S.setTouch(on)
    CFG.F_Touch = on and true or false
    touchToken = touchToken + 1
    if not on then return end
    local my = touchToken
    task.spawn(function()
        while CFG.F_Touch and touchToken == my do
            RS.Heartbeat:Wait()
            local r = root()
            if r and not flinging then
                local vel = r.AssemblyLinearVelocity
                local p = CFG.F_TouchPower or 10000
                r.AssemblyLinearVelocity = vel * p + Vector3.new(0, p, 0)
                RS.RenderStepped:Wait()
                r = root()
                if r then r.AssemblyLinearVelocity = vel end
                RS.Stepped:Wait()
                r = root()
                if r then r.AssemblyLinearVelocity = vel + Vector3.new(0, 0.1, 0) end
            end
        end
    end)
end

function S.setHeli(on)
    CFG.F_Heli = on and true or false
    unbind("heli")
    local hum = K.getHum()
    if not on then
        if hum then hum.AutoRotate = true end
        return
    end
    local r = root()
    if not r then return end
    if hum then hum.AutoRotate = false end
    local base = r.Position.Y
    local ang = 0
    conns.heli = RS.Heartbeat:Connect(function(dt)
        local rr = root()
        if not rr then return end
        ang = ang + dt * (CFG.F_HeliSpeed or 18)
        local p = rr.Position
        local want = base + (CFG.F_HeliHeight or 8) + math.sin(tick() * 2) * 0.8
        rr.CFrame = CFrame.new(p.X, p.Y + (want - p.Y) * math.min(1, dt * 6), p.Z) * CFrame.Angles(0, ang, 0)
        local v = rr.AssemblyLinearVelocity
        rr.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end)
end

function S.setDead(on)
    CFG.F_Dead = on and true or false
    unbind("dead")
    local hum = K.getHum()
    if not on then
        K.playingDead = false
        if hum then hum.PlatformStand = false hum.AutoRotate = true end
        local r = root()
        if r then
            local _, ry = r.CFrame:ToEulerAnglesYXZ()
            r.CFrame = CFrame.new(r.Position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, ry, 0)
        end
        return
    end
    K.playingDead = true
        if hum then hum.PlatformStand = true hum.AutoRotate = false end
    local r = root()
    if not r then return end
    local _, ry0 = r.CFrame:ToEulerAnglesYXZ()
    conns.dead = RS.Heartbeat:Connect(function()
        local rr = root()
        if not rr then return end
        local p = rr.Position
        rr.CFrame = CFrame.new(p) * CFrame.Angles(0, ry0, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
        rr.AssemblyAngularVelocity = Vector3.zero
    end)
end

function S.setHover(on)
    CFG.F_Hover = on and true or false
    unbind("hover")
    if not on then return end
    local r = root()
    if not r then return end
    local base = r.Position.Y
    conns.hover = RS.Heartbeat:Connect(function(dt)
        local rr = root()
        if not rr then return end
        local p = rr.Position
        local want = base + (CFG.F_HoverHeight or 6) + math.sin(tick() * 1.6) * 0.7
        rr.CFrame = CFrame.new(p.X, p.Y + (want - p.Y) * math.min(1, dt * 5), p.Z) * (rr.CFrame - p)
        local v = rr.AssemblyLinearVelocity
        rr.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
    end)
end

local discoSaved
function S.setDisco(on)
    CFG.F_Disco = on and true or false
    unbind("disco")
    if not on then
        if discoSaved then
            pcall(function()
                Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = discoSaved.a, discoSaved.o, discoSaved.t
            end)
            local cam = WS.CurrentCamera
            if cam and discoSaved.fov then cam.FieldOfView = discoSaved.fov end
            discoSaved = nil
        end
        return
    end
    local cam = WS.CurrentCamera
    discoSaved = {a = Lighting.Ambient, o = Lighting.OutdoorAmbient, t = Lighting.ColorShift_Top, fov = cam and cam.FieldOfView}
    local t0 = tick()
    conns.disco = RS.RenderStepped:Connect(function()
        local t = tick() - t0
        local col = Color3.fromHSV((t * 0.35) % 1, 0.85, 1)
        Lighting.Ambient = col
        Lighting.OutdoorAmbient = col
        Lighting.ColorShift_Top = col
        local c = WS.CurrentCamera
        if c and discoSaved and discoSaved.fov and CFG.FOVOn ~= true then
            c.FieldOfView = discoSaved.fov + math.abs(math.sin(t * 4)) * 8
        end
    end)
end

local ringParts = {}
local function clearRings() for _, p in ipairs(ringParts) do pcall(function() p:Destroy() end) end ringParts = {} end
function S.setRings(on)
    CFG.F_Rings = on and true or false
    unbind("rings")
    clearRings()
    if not on then return end
    local folder = Instance.new("Folder")
    folder.Name = "KovakRings"
    folder.Parent = WS
    ringParts[1] = folder
    local balls = {}
    for ring = 1, 3 do
        for i = 1, 12 do
            local p = Instance.new("Part")
            p.Shape = Enum.PartType.Ball
            p.Size = Vector3.new(0.7, 0.7, 0.7)
            p.Material = Enum.Material.Neon
            p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
            p.Parent = folder
            balls[#balls + 1] = {p = p, ring = ring, i = i}
        end
    end
    conns.rings = RS.RenderStepped:Connect(function()
        local r = root()
        if not r then return end
        local t = tick()
        for _, b in ipairs(balls) do
            local a = b.i / 12 * math.pi * 2 + t * (1.2 + b.ring * 0.5) * (b.ring % 2 == 0 and -1 or 1)
            local rad = 3 + b.ring * 1.1
            local tilt = CFrame.Angles(math.rad(b.ring * 35), t * 0.6, 0)
            b.p.CFrame = CFrame.new(r.Position) * tilt * CFrame.new(math.cos(a) * rad, 0, math.sin(a) * rad)
            b.p.Color = Color3.fromHSV((b.i / 12 + t * 0.2 + b.ring * 0.15) % 1, 0.8, 1)
        end
    end)
end

function S.setShadows(on)
    CFG.F_Shadows = on and true or false
    unbind("shadows")
    if not on then return end
    local acc = 0
    conns.shadows = RS.Heartbeat:Connect(function(dt)
        acc = acc + dt
        if acc < 0.07 then return end
        acc = 0
        local char = LP.Character
        local r = root()
        if not char or not r or r.AssemblyLinearVelocity.Magnitude < 6 then return end
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 0.9 then
                local g = Instance.new("Part")
                g.Size = part.Size
                g.CFrame = part.CFrame
                g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch = true, false, false, false
                g.Material = Enum.Material.Neon
                g.Color = Color3.fromHSV((tick() * 0.4) % 1, 0.7, 1)
                g.Transparency = 0.4
                g.Parent = WS
                game:GetService("TweenService"):Create(g, TweenInfo.new(0.45), {Transparency = 1}):Play()
                game:GetService("Debris"):AddItem(g, 0.5)
            end
        end
    end)
end

function S.confetti()
    local r = root()
    if not r then return end
    local att = Instance.new("Attachment")
    att.Parent = r
    local pe = Instance.new("ParticleEmitter")
    pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    pe.Rate = 0
    pe.Lifetime = NumberRange.new(1.5, 2.6)
    pe.Speed = NumberRange.new(25, 45)
    pe.SpreadAngle = Vector2.new(180, 180)
    pe.Acceleration = Vector3.new(0, -35, 0)
    pe.Size = NumberSequence.new(0.7)
    pe.RotSpeed = NumberRange.new(-300, 300)
    pe.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 120)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 220, 70)),
        ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 220, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 100, 255)),
    })
    pe.LightEmission = 0.7
    pe.Parent = att
    pe:Emit(120)
    game:GetService("Debris"):AddItem(att, 3)
end

local ghost = {on = false, conns = {}}
local GHOST_ANIM = "rbxassetid://71181015443030"
local POSE_BIND = "kv_pose"

local function disconnectAll()
    for _, c in ipairs(ghost.conns) do c:Disconnect() end
    ghost.conns = {}
end

local function loadPose()
    ghost.track = nil
    local hum = K.getHum()
    local an = hum and hum:FindFirstChildOfClass("Animator")
    if not an then return end
    local a = Instance.new("Animation")
    a.AnimationId = GHOST_ANIM
    local ok, tr = pcall(function() return an:LoadAnimation(a) end)
    if ok and tr then
        tr.Priority = Enum.AnimationPriority.Action4
        ghost.track, ghost.trackHum = tr, hum
    end
end

local function marker(on)
    if ghost.mark then ghost.mark:Destroy() ghost.mark = nil end
    if not on or not LP.Character then return end
    local h = Instance.new("Highlight")
    h.FillColor = Color3.fromRGB(120, 200, 255)
    h.FillTransparency = 0.75
    h.OutlineTransparency = 0.2
    h.Adornee = LP.Character
    h.Parent = K.getGuiParent()
    ghost.mark = h
end

local function startPose()
    loadPose()
    marker(true)
    table.insert(ghost.conns, RS.Heartbeat:Connect(function()
        local hum = K.getHum()
        if not hum or hum.Health <= 0 then return end
        if hum ~= ghost.trackHum or not ghost.track then loadPose() marker(true) end
        local tr = ghost.track
        if not tr then return end
        if LP.Character then LP.Character:SetAttribute("NoHeadLerp", true) end
        pcall(function()
            tr:Play(0, 1, 0)
            tr.TimePosition = 13.45
            tr:AdjustSpeed(0)
            tr:AdjustWeight(2e9, 0)
        end)
    end))
    RS:BindToRenderStep(POSE_BIND, Enum.RenderPriority.First.Value, function()
        local tr = ghost.track
        if tr and tr.IsPlaying then tr:Stop(0) end
    end)
end

local function stopPose()
    pcall(function() RS:UnbindFromRenderStep(POSE_BIND) end)
    if ghost.track then pcall(function() ghost.track:Stop(0) end) ghost.track = nil end
    ghost.trackHum = nil
    if LP.Character then LP.Character:SetAttribute("NoHeadLerp", false) end
    marker(false)
end

local function groundAt(pos, skip)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = skip
    return WS:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -40, 0), params)
end

local function makeCopy(char)
    local old = char.Archivable
    char.Archivable = true
    local ok, copy = pcall(function() return char:Clone() end)
    char.Archivable = old
    if not ok or not copy then return nil end
    for _, d in ipairs(copy:GetDescendants()) do
        if d:IsA("BaseScript") or d:IsA("ModuleScript") or d:IsA("Sound") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
            if d.Name ~= "HumanoidRootPart" then d.Transparency = math.max(d.Transparency, 0.5) end
        end
    end
    copy.Name = "KV_" .. tostring(math.random(1e6))
    copy.Parent = WS.CurrentCamera
    return copy
end

local function strikeButton(on)
    if ghost.gui then ghost.gui:Destroy() ghost.gui = nil end
    if not on then return end
    local gui = Instance.new("ScreenGui")
    gui.Name = "KV_" .. tostring(math.random(1e6))
    gui.ResetOnSpawn = false
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 74, 0, 74)
    b.Position = UDim2.new(1, -96, 0.5, 20)
    b.BackgroundColor3 = Color3.fromRGB(150, 30, 40)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 15
    b.Text = L2("GOLPE", "HIT")
    b.Parent = gui
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = b
    b.MouseButton1Click:Connect(function()
        if K.mods.reach and K.mods.reach.fire() then task.wait(0.12) end
        K.m1()
    end)
    gui.Parent = K.getGuiParent()
    ghost.gui = gui
end

local function startUnder()
    local root = K.getRoot()
    ghost.pos = root.Position
    ghost.depth = CFG.GhostDepth or 30
    ghost.copy = makeCopy(LP.Character)
    local anchor = Instance.new("Part")
    anchor.Name = "KV_" .. tostring(math.random(1e6))
    anchor.Anchored, anchor.CanCollide, anchor.CanQuery = true, false, false
    anchor.Transparency = 1
    anchor.Size = Vector3.new(1, 1, 1)
    anchor.CFrame = CFrame.new(ghost.pos + Vector3.new(0, 1.5, 0))
    anchor.Parent = WS
    ghost.anchor = anchor
    ghost.look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
    K.disableVoid()
    ghost.void = true
    K.holdPose = false
    K.ghostPosition = function() return ghost.on and ghost.pos or nil end

    table.insert(ghost.conns, RS.Stepped:Connect(function(_, dt)
        local r, h = K.getRoot(), K.getHum()
        if not r or not h or h.Health <= 0 then return end
        local md = h.MoveDirection
        if md.Magnitude > 0.1 then
            local speed = math.max(K.wantedSpeed() or 0, 24)
            local try = ghost.pos + md * speed * dt
            local hit = groundAt(try, {LP.Character, ghost.copy, ghost.anchor})
            if hit and math.abs(hit.Position.Y + 3 - ghost.pos.Y) < 14 then
                ghost.pos = Vector3.new(try.X, hit.Position.Y + 3, try.Z)
                ghost.look = md
            end
        end
        local face = CFrame.lookAt(ghost.pos, ghost.pos + (ghost.look.Magnitude > 0.1 and ghost.look or Vector3.new(0, 0, -1)))
        if ghost.copy then ghost.copy:PivotTo(face) end
        anchor.CFrame = CFrame.new(ghost.pos + Vector3.new(0, 1.5, 0))
        local cam = WS.CurrentCamera
        if cam and cam.CameraSubject ~= anchor then cam.CameraSubject = anchor end
        if not K.blinking then
            for _, p in ipairs(LP.Character:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            r.CFrame = face - Vector3.new(0, ghost.depth, 0)
            r.AssemblyLinearVelocity = Vector3.zero
        end
    end))
    if K.mods.reach then K.mods.reach.set("ghost", true) end
    strikeButton(true)
end

local function stopUnder()
    if not ghost.anchor then return end
    if K.mods.reach then K.mods.reach.set("ghost", false) end
    K.ghostPosition = nil
    strikeButton(false)
    local r, h = K.getRoot(), K.getHum()
    if r and ghost.pos then
        r.AssemblyLinearVelocity = Vector3.zero
        r.CFrame = CFrame.new(ghost.pos + Vector3.new(0, 0.5, 0))
    end
    local cam = WS.CurrentCamera
    if cam and h then cam.CameraSubject = h end
    if ghost.copy then ghost.copy:Destroy() ghost.copy = nil end
    ghost.anchor:Destroy()
    ghost.anchor = nil
    if ghost.void then ghost.void = false K.enableVoid() end
end

function S.setGhost(on)
    on = on and true or false
    if on == ghost.on then return end
    if on then
        local r, hum = K.getRoot(), K.getHum()
        if not r or not hum or hum.Health <= 0 then
            K.notify("Fantasma", L2("Sem personagem vivo.", "No living character."), 3)
            return
        end
        ghost.on = true
        ghost.mode = CFG.GhostMode
        if ghost.mode == "sob o chao" then
            startUnder()
            table.insert(ghost.conns, LP.CharacterAdded:Connect(function() S.setGhost(false) end))
        else
            startPose()
        end
        K.notify("Fantasma", L2("Invisível ligado.", "Invisible on."), 3)
    else
        ghost.on = false
        disconnectAll()
        stopPose()
        stopUnder()
    end
end

function S.stopAll()
    S.setGhost(false)
    S.setTouch(false) S.setHeli(false) S.setDead(false) S.setHover(false)
    S.setDisco(false) S.setRings(false) S.setShadows(false)
    flinging = false
end
