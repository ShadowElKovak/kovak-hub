local K = shared.Kovak
local S = {}
K.mods.xmas = S

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local WS = workspace
local CFG = K.CFG
local LP = K.LP

local function L(pt, en) return (K.getLang and K.getLang() == "en") and en or pt end
local SNOW = Color3.fromRGB(238, 244, 252)

local function folder(name)
    local f = WS:FindFirstChild(name)
    if not f then
        f = Instance.new("Folder")
        f.Name = name
        f.Parent = WS
    end
    return f
end

local function mk(parent, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
    if shape then p.Shape = shape end
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))
local function disc(parent, pos, radius, height, color, material)
    return mk(parent, Vector3.new(height, radius * 2, radius * 2), CFrame.new(pos) * UPRIGHT, color, material, Enum.PartType.Cylinder)
end
local function ball(parent, pos, d, color, material)
    return mk(parent, Vector3.new(d, d, d), CFrame.new(pos), color, material, Enum.PartType.Ball)
end
local function glow(part, color, range)
    local l = Instance.new("PointLight")
    l.Color, l.Range, l.Brightness = color, range, 1.4
    l.Parent = part
end

local LIGHTS = {Color3.fromRGB(255, 60, 70), Color3.fromRGB(70, 255, 130), Color3.fromRGB(255, 210, 70), Color3.fromRGB(90, 170, 255), Color3.fromRGB(255, 110, 220)}
local function bulb(parent, pos, d, i)
    local b = ball(parent, pos, d, LIGHTS[(i % #LIGHTS) + 1], Enum.Material.Neon)
    return b
end

function S.makeTree(parent, base, s)
    local m = Instance.new("Model")
    m.Name = "Arvore"
    m.Parent = parent
    disc(m, base + Vector3.new(0, 1.2 * s, 0), 0.6 * s, 2.4 * s, Color3.fromRGB(96, 62, 38), Enum.Material.Wood)
    local y = 2.4 * s
    for tier = 0, 2 do
        local top = 3.4 - tier * 0.8
        for i = 0, 3 do
            local r = (top - i * 0.55) * s
            if r > 0.2 then
                disc(m, base + Vector3.new(0, y + i * 0.55 * s, 0), r, 0.6 * s, Color3.fromRGB(24, 108 + tier * 14, 58), Enum.Material.Grass)
            end
        end
        disc(m, base + Vector3.new(0, y + 2.2 * s, 0), math.max(0.3, (top - 2.2) * s), 0.18 * s, SNOW, Enum.Material.Snow)
        for k = 0, 5 do
            local a = k * math.pi / 3 + tier * 0.5
            bulb(m, base + Vector3.new(math.cos(a) * top * s, y + 0.1 * s, math.sin(a) * top * s), 0.45 * s, k + tier)
        end
        y = y + 1.9 * s
    end
    local star = ball(m, base + Vector3.new(0, y + 1.1 * s, 0), 0.9 * s, Color3.fromRGB(255, 220, 90), Enum.Material.Neon)
    for k = 0, 2 do
        mk(m, Vector3.new(0.18 * s, 2 * s, 0.18 * s), star.CFrame * CFrame.Angles(0, 0, k * math.pi / 3), Color3.fromRGB(255, 225, 110), Enum.Material.Neon)
    end
    glow(star, Color3.fromRGB(255, 215, 120), 10 * s)
    return m
end

function S.makeSnowman(parent, base, s)
    local m = Instance.new("Model")
    m.Name = "Boneco"
    m.Parent = parent
    ball(m, base + Vector3.new(0, 1.3 * s, 0), 2.8 * s, SNOW, Enum.Material.Snow)
    ball(m, base + Vector3.new(0, 3.3 * s, 0), 2.1 * s, SNOW, Enum.Material.Snow)
    local headPos = base + Vector3.new(0, 4.9 * s, 0)
    ball(m, headPos, 1.5 * s, SNOW, Enum.Material.Snow)
    for _, x in ipairs({-0.25, 0.25}) do ball(m, headPos + Vector3.new(x * s, 0.2 * s, -0.68 * s), 0.18 * s, Color3.new(0, 0, 0)) end
    mk(m, Vector3.new(0.22 * s, 0.22 * s, 0.9 * s), CFrame.new(headPos + Vector3.new(0, -0.05 * s, -1 * s)), Color3.fromRGB(255, 130, 30))
    disc(m, headPos + Vector3.new(0, 0.75 * s, 0), 0.85 * s, 0.15 * s, Color3.fromRGB(20, 20, 24))
    disc(m, headPos + Vector3.new(0, 1.2 * s, 0), 0.55 * s, 0.9 * s, Color3.fromRGB(20, 20, 24))
    disc(m, base + Vector3.new(0, 4.25 * s, 0), 0.85 * s, 0.35 * s, Color3.fromRGB(205, 40, 50), Enum.Material.Fabric)
    for i = 0, 2 do ball(m, base + Vector3.new(0, (2.8 + i * 0.45) * s, -1.02 * s), 0.22 * s, Color3.fromRGB(30, 30, 34)) end
    return m
end

function S.makeGift(parent, base, s, color)
    local m = Instance.new("Model")
    m.Name = "Presente"
    m.Parent = parent
    local c = color or LIGHTS[math.random(1, #LIGHTS)]
    local center = base + Vector3.new(0, 0.9 * s, 0)
    mk(m, Vector3.new(1.8, 1.8, 1.8) * s, CFrame.new(center), c)
    local gold = Color3.fromRGB(255, 215, 110)
    mk(m, Vector3.new(1.86, 1.86, 0.3) * s, CFrame.new(center), gold)
    mk(m, Vector3.new(0.3, 1.86, 1.86) * s, CFrame.new(center), gold)
    ball(m, center + Vector3.new(-0.25 * s, 1.05 * s, 0), 0.45 * s, gold)
    ball(m, center + Vector3.new(0.25 * s, 1.05 * s, 0), 0.45 * s, gold)
    return m
end

function S.makeCane(parent, base, s)
    local m = Instance.new("Model")
    m.Name = "Bengala"
    m.Parent = parent
    local red, white = Color3.fromRGB(214, 36, 48), Color3.fromRGB(250, 250, 250)
    for i = 0, 7 do disc(m, base + Vector3.new(0, (0.3 + i * 0.6) * s, 0), 0.28 * s, 0.6 * s, (i % 2 == 0) and red or white) end
    for i = 1, 6 do
        local a = i * math.pi / 6
        ball(m, base + Vector3.new((0.8 - math.cos(a) * 0.8) * s, (4.7 + math.sin(a) * 0.8) * s, 0), 0.6 * s, (i % 2 == 0) and red or white)
    end
    return m
end

local extra = {}

local function drop(name)
    local e = extra[name]
    if not e then return end
    extra[name] = nil
    for _, c in ipairs(e.conns) do c:Disconnect() end
    for _, o in ipairs(e.objs) do pcall(function() o:Destroy() end) end
end

local function begin(name)
    drop(name)
    local e = {conns = {}, objs = {}}
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = folder("KovakXmas")
    e.folder = f
    e.objs[1] = f
    extra[name] = e
    return e
end

local function hudButton(e, text, y, color, fn)
    local gui = Instance.new("ScreenGui")
    gui.Name = "KV_" .. tostring(math.random(1e6))
    gui.ResetOnSpawn = false
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 132, 0, 40)
    b.Position = UDim2.new(0, 14, 0.5, y)
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Text = text
    b.Parent = gui
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = b
    if fn then b.MouseButton1Click:Connect(fn) end
    gui.Parent = K.getGuiParent()
    e.objs[#e.objs + 1] = gui
    return b
end

local function burst(parent, pos, color, amount, speed, life)
    local p = mk(parent, Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), color)
    p.Transparency = 1
    local pe = Instance.new("ParticleEmitter")
    pe.Rate = 0
    pe.Speed = NumberRange.new(speed * 0.6, speed)
    pe.Lifetime = NumberRange.new(life * 0.6, life)
    pe.SpreadAngle = Vector2.new(180, 180)
    pe.Acceleration = Vector3.new(0, -12, 0)
    pe.Size = NumberSequence.new(0.8)
    pe.Color = ColorSequence.new(color)
    pe.LightEmission = 0.8
    pe.Parent = p
    pe:Emit(amount)
    game:GetService("Debris"):AddItem(p, life + 0.3)
end

local RED, WHITE, GOLD = Color3.fromRGB(196, 32, 44), Color3.fromRGB(245, 246, 250), Color3.fromRGB(255, 208, 80)

function S.setHats(on)
    if not on then drop("Hats") return end
    local e = begin("Hats")
    local hats = {}
    local function build()
        local m = Instance.new("Model")
        m.Parent = e.folder
        local parts = {
            {disc(m, Vector3.zero, 0.72, 0.3, WHITE, Enum.Material.Fabric), CFrame.new(0, 0, 0) * UPRIGHT},
            {disc(m, Vector3.zero, 0.56, 0.35, RED, Enum.Material.Fabric), CFrame.new(0, 0.3, 0) * UPRIGHT},
            {disc(m, Vector3.zero, 0.38, 0.35, RED, Enum.Material.Fabric), CFrame.new(0.08, 0.62, 0) * UPRIGHT},
            {disc(m, Vector3.zero, 0.22, 0.3, RED, Enum.Material.Fabric), CFrame.new(0.2, 0.9, 0) * UPRIGHT},
            {ball(m, Vector3.zero, 0.42, WHITE, Enum.Material.Fabric), CFrame.new(0.36, 1.08, 0)},
        }
        return {model = m, parts = parts}
    end
    e.conns[1] = RS.RenderStepped:Connect(function()
        local seen = {}
        for _, p in ipairs(Players:GetPlayers()) do
            local head = p.Character and p.Character:FindFirstChild("Head")
            if head then
                seen[p] = true
                local h = hats[p]
                if not h then h = build() hats[p] = h end
                local base = head.CFrame * CFrame.new(0, head.Size.Y / 2 + 0.05, 0)
                for _, item in ipairs(h.parts) do item[1].CFrame = base * item[2] end
            end
        end
        for p, h in pairs(hats) do
            if not seen[p] then h.model:Destroy() hats[p] = nil end
        end
    end)
end

function S.setFireworks(on)
    if not on then drop("Fireworks") return end
    local e = begin("Fireworks")
    local rnd = Random.new()
    local nextShot = 0
    e.conns[1] = RS.Heartbeat:Connect(function()
        local r = K.getRoot()
        if not r or tick() < nextShot then return end
        nextShot = tick() + rnd:NextNumber(0.35, 1)
        local a, d = rnd:NextNumber(0, math.pi * 2), rnd:NextNumber(50, 150)
        local pos = r.Position + Vector3.new(math.cos(a) * d, rnd:NextNumber(45, 85), math.sin(a) * d)
        local color = LIGHTS[rnd:NextInteger(1, #LIGHTS)]
        burst(e.folder, pos, color, 90, 32, 1.8)
    end)
end

function S.setSnowball(on)
    if not on then drop("Snowball") return end
    local e = begin("Snowball")
    local last = 0
    hudButton(e, L("BOLA DE NEVE", "SNOWBALL"), -104, Color3.fromRGB(60, 130, 200), function()
        local r, cam = K.getRoot(), WS.CurrentCamera
        if not r or not cam or tick() - last < 0.25 then return end
        last = tick()
        local pos = r.Position + Vector3.new(0, 1.5, 0)
        local enemy = K.closestEnemy(60)
        local dir = cam.CFrame.LookVector
        if enemy then
            local to = enemy.root.Position - pos
            if to.Magnitude > 1 and to.Unit:Dot(dir) > 0.5 then dir = to.Unit end
        end
        local vel = dir * 110 + Vector3.new(0, 10, 0)
        local b = ball(e.folder, pos, 1.3, SNOW, Enum.Material.Snow)
        local life = 0
        local c
        c = RS.Heartbeat:Connect(function(dt)
            life = life + dt
            vel = vel + Vector3.new(0, -60 * dt, 0)
            local step = vel * dt
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {LP.Character, e.folder}
            local hit = b.Parent and WS:Raycast(b.Position, step, params)
            if hit or life > 3 or not b.Parent then
                c:Disconnect()
                if b.Parent then
                    burst(e.folder, hit and hit.Position or b.Position, WHITE, 30, 12, 0.7)
                    b:Destroy()
                end
                return
            end
            b.CFrame = b.CFrame + step
        end)
    end)
end

function S.setPet(on)
    if not on then drop("Pet") return end
    local r = K.getRoot()
    if not r then return end
    local e = begin("Pet")
    local m = Instance.new("Model")
    m.Parent = e.folder
    S.makeSnowman(m, Vector3.zero, 0.45)
    local parts = {}
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") then parts[#parts + 1] = {d, d.CFrame} end
    end
    local pos = r.Position - Vector3.new(0, 3, 0)
    local face = CFrame.new()
    local t = 0
    e.conns[1] = RS.Heartbeat:Connect(function(dt)
        local root = K.getRoot()
        if not root then return end
        t = t + dt
        local goal = root.Position - root.CFrame.LookVector * 5 + root.CFrame.RightVector * 3 - Vector3.new(0, 3, 0)
        local delta = goal - pos
        if delta.Magnitude > 60 then pos = goal
        elseif delta.Magnitude > 0.3 then
            pos = pos + delta * math.min(dt * 5, 1)
            local flat = Vector3.new(delta.X, 0, delta.Z)
            if flat.Magnitude > 0.5 then face = CFrame.lookAt(Vector3.zero, flat) end
        end
        local hop = delta.Magnitude > 1.5 and math.abs(math.sin(t * 9)) * 0.7 or 0
        local base = CFrame.new(pos + Vector3.new(0, hop, 0)) * face
        for _, item in ipairs(parts) do item[1].CFrame = base * item[2] end
    end)
end

S.EXTRAS = {"setHats", "setFireworks", "setSnowball", "setPet"}

function S.stopAll()
    for _, fn in ipairs(S.EXTRAS) do S[fn](false) end
end

return S
