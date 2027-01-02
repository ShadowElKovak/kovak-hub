local K = shared.Kovak
local S = {}
K.mods.plus = S

local CFG = K.CFG
local LP = K.LP
local WS = K.Services.Workspace
local RS = K.Services.RunService
local UIS = K.Services.UserInputService
local Prompts = game:GetService("ProximityPromptService")

local ESP_KEYS = {"P_EspBox", "P_EspBar", "P_EspLine", "P_EspArrow"}
local BLOCK_IDS = {["10470389827"] = true, ["13380778193"] = true, ["13935548552"] = true}
local links = {}

local PLACES = {
    {"Meio", "Middle", 143, 441, 32},
    {"Boneco de treino", "Dummy", 141, 441, 28},
    {"Montanha", "Mountain", 2, 653, -332},
    {"Montanha 2", "Mountain 2", 300, 671, 381},
    {"Túnel", "Tunnel", 14, 440, -302},
    {"Túnel 2", "Tunnel 2", 289, 440, 368},
    {"Parque", "Carnival", 626, 614, -766},
    {"Doces", "Candy Roll", 561, 446, -440},
    {"Átomo", "Atom", -52, 1605, 25257},
    {"Baseplate", "Baseplate", 151, 1469, 25471},
    {"Sala do Death Counter", "Death counter room", -65, 29, 20347},
    {"Placar de doações", "Donation board", 218, 441, -61},
    {"Campeões de sempre", "All time champions", 60, 441, 92},
    {"Campeões do mês", "Monthly champions", 231, 441, -7},
    {"Campeões por personagem", "Character champions", 49, 441, 43},
}

local function link(name, conn)
    if links[name] then links[name]:Disconnect() end
    links[name] = conn
end

local function screen(order)
    local g = Instance.new("ScreenGui")
    g.Name = "KV_" .. tostring(math.random(1e6))
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = order
    g.Parent = K.getGuiParent()
    return g
end

local function box(parent, props)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    for k, v in pairs(props) do f[k] = v end
    f.Parent = parent
    return f
end

local function outline(parent, color, thick)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thick or 1.5
    s.Parent = parent
    return s
end

local function round(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = parent
end

local espGui
local marks = {}

local function wantsEsp()
    for _, k in ipairs(ESP_KEYS) do
        if CFG[k] then return true end
    end
    return false
end

local function makeMark()
    local m = {}
    m.box = box(espGui, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false})
    m.edge = outline(m.box, Color3.new(1, 1, 1))
    m.bar = box(espGui, {BackgroundColor3 = Color3.fromRGB(20, 20, 24), AnchorPoint = Vector2.new(1, 0.5), Visible = false})
    m.fill = box(m.bar, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 1)})
    m.line = box(espGui, {AnchorPoint = Vector2.new(0.5, 0.5), Visible = false})
    local a = Instance.new("TextLabel")
    a.BackgroundTransparency = 1
    a.AnchorPoint = Vector2.new(0.5, 0.5)
    a.Size = UDim2.fromOffset(26, 26)
    a.Font = Enum.Font.GothamBold
    a.Text = "▲"
    a.TextSize = 20
    a.TextStrokeTransparency = 0.4
    a.Visible = false
    a.Parent = espGui
    m.arrow = a
    return m
end

local function dropMark(char)
    local m = marks[char]
    if not m then return end
    m.box:Destroy()
    m.bar:Destroy()
    m.line:Destroy()
    m.arrow:Destroy()
    marks[char] = nil
end

local function drawEsp()
    local cam = WS.CurrentCamera
    if not cam then return end
    local view = cam.ViewportSize
    local seen = {}
    for _, e in ipairs(K.getEnemiesInRange(tonumber(CFG.ESPRange) or 500)) do
        local char, root, hum = e.char, e.root, e.hum
        if char and root and hum then
            seen[char] = true
            local m = marks[char] or makeMark()
            marks[char] = m
            local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local color = Color3.fromRGB(255, 82, 82):Lerp(Color3.fromRGB(96, 230, 128), frac)
            local at = cam:WorldToViewportPoint(root.Position)
            local on = at.Z > 0 and at.X > 0 and at.X < view.X and at.Y > 0 and at.Y < view.Y
            local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
            local bottom = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
            local h = math.clamp(math.abs(bottom.Y - top.Y), 10, 600)
            local w = h * 0.6
            m.box.Visible = on and CFG.P_EspBox == true
            if m.box.Visible then
                m.box.Position = UDim2.fromOffset(at.X, at.Y)
                m.box.Size = UDim2.fromOffset(w, h)
                m.edge.Color = color
            end
            m.bar.Visible = on and CFG.P_EspBar == true
            if m.bar.Visible then
                m.bar.Position = UDim2.fromOffset(at.X - w / 2 - 3, at.Y)
                m.bar.Size = UDim2.fromOffset(3, h)
                m.fill.Size = UDim2.fromScale(1, frac)
                m.fill.BackgroundColor3 = color
            end
            m.line.Visible = on and CFG.P_EspLine == true
            if m.line.Visible then
                local from = Vector2.new(view.X / 2, view.Y)
                local to = Vector2.new(at.X, at.Y + h / 2)
                local d = to - from
                m.line.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
                m.line.Size = UDim2.fromOffset(d.Magnitude, 1)
                m.line.Rotation = math.deg(math.atan2(d.Y, d.X))
                m.line.BackgroundColor3 = color
            end
            m.arrow.Visible = not on and CFG.P_EspArrow == true
            if m.arrow.Visible then
                local mid = view / 2
                local d = Vector2.new(at.X - mid.X, at.Y - mid.Y)
                if at.Z < 0 then d = -d end
                if d.Magnitude < 1 then d = Vector2.new(0, 1) end
                local u = d.Unit
                local spot = mid + u * math.min(view.X, view.Y) * 0.36
                m.arrow.Position = UDim2.fromOffset(spot.X, spot.Y)
                m.arrow.Rotation = math.deg(math.atan2(u.Y, u.X)) + 90
                m.arrow.TextColor3 = color
            end
        end
    end
    for char in pairs(marks) do
        if not seen[char] then dropMark(char) end
    end
end

local function stopEsp()
    link("esp", nil)
    for char in pairs(marks) do dropMark(char) end
    if espGui then espGui:Destroy() espGui = nil end
end

function S.setEsp(key, on)
    CFG[key] = on and true or false
    if not wantsEsp() then stopEsp() return end
    if not espGui then espGui = screen(20) end
    if not links.esp then link("esp", RS.RenderStepped:Connect(drawEsp)) end
end

local function trashList()
    local map = WS:FindFirstChild("Map")
    local folder = (map and map:FindFirstChild("Trash")) or WS:FindFirstChild("Trash")
    return folder and folder:GetChildren() or {}
end

local function partOf(o)
    if o:IsA("BasePart") then return o end
    return o:FindFirstChildWhichIsA("BasePart", true)
end

local trashMarks = {}
local trashRun = 0

local function clearTrashMarks()
    for o, h in pairs(trashMarks) do
        h:Destroy()
        trashMarks[o] = nil
    end
end

function S.setTrashEsp(on)
    CFG.P_TrashEsp = on and true or false
    trashRun = trashRun + 1
    local mine = trashRun
    if not on then clearTrashMarks() return end
    task.spawn(function()
        while CFG.P_TrashEsp and mine == trashRun and K.running ~= false do
            local n = 0
            for _, o in ipairs(trashList()) do
                if not trashMarks[o] and n < 28 and partOf(o) then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(163, 230, 53)
                    h.OutlineColor = Color3.fromRGB(230, 255, 190)
                    h.FillTransparency = 0.7
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Adornee = o
                    h.Parent = o
                    trashMarks[o] = h
                end
                if trashMarks[o] then n = n + 1 end
            end
            for o, h in pairs(trashMarks) do
                if not o.Parent then h:Destroy() trashMarks[o] = nil end
            end
            task.wait(1.5)
        end
        if mine == trashRun then clearTrashMarks() end
    end)
end

local keysGui
local caps = {}

local function cap(parent, name, text, x, y, w)
    local f = box(parent, {BackgroundColor3 = Color3.fromRGB(22, 22, 28), BackgroundTransparency = 0.25,
        Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w or 34, 30)})
    round(f, 6)
    outline(f, Color3.fromRGB(200, 200, 215), 1)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.fromScale(1, 1)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 13
    t.TextColor3 = Color3.fromRGB(240, 240, 248)
    t.Text = text
    t.Parent = f
    caps[name] = {frame = f, label = t, lit = false}
end

local function light(name, on)
    local c = caps[name]
    if not c or c.lit == on then return end
    c.lit = on
    c.frame.BackgroundColor3 = on and Color3.fromRGB(240, 240, 248) or Color3.fromRGB(22, 22, 28)
    c.label.TextColor3 = on and Color3.fromRGB(22, 22, 28) or Color3.fromRGB(240, 240, 248)
end

local function keysStep()
    local hum, cam = K.getHum(), WS.CurrentCamera
    local f, r = 0, 0
    if hum and cam then
        local move = hum.MoveDirection
        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if move.Magnitude > 0.1 and look.Magnitude > 0.01 then
            look = look.Unit
            f = move:Dot(look)
            r = move:Dot(Vector3.new(-look.Z, 0, look.X))
        end
    end
    local down = function(k) return UIS:IsKeyDown(Enum.KeyCode[k]) end
    light("W", down("W") or f > 0.4)
    light("S", down("S") or f < -0.4)
    light("D", down("D") or r > 0.4)
    light("A", down("A") or r < -0.4)
    light("Q", down("Q"))
    light("F", down("F"))
    light("M1", UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))
    light("SPACE", down("Space") or (hum ~= nil and hum:GetState() == Enum.HumanoidStateType.Jumping))
    for i, k in ipairs({"One", "Two", "Three", "Four"}) do light(tostring(i), down(k)) end
end

function S.setKeys(on)
    CFG.P_Keys = on and true or false
    link("keys", nil)
    if keysGui then keysGui:Destroy() keysGui = nil caps = {} end
    if not on then return end
    keysGui = screen(30)
    local holder = box(keysGui, {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 14, 0.62, 0), Size = UDim2.fromOffset(150, 134)})
    cap(holder, "1", "1", 0, 0)
    cap(holder, "2", "2", 38, 0)
    cap(holder, "3", "3", 76, 0)
    cap(holder, "4", "4", 114, 0)
    cap(holder, "Q", "Q", 0, 34)
    cap(holder, "W", "W", 38, 34)
    cap(holder, "F", "F", 76, 34)
    cap(holder, "M1", "M1", 114, 34)
    cap(holder, "A", "A", 0, 68)
    cap(holder, "S", "S", 38, 68)
    cap(holder, "D", "D", 76, 68)
    cap(holder, "SPACE", "___", 0, 102, 110)
    link("keys", RS.RenderStepped:Connect(keysStep))
end

local function hideBlock(track)
    local a = track.Animation
    local id = a and tostring(a.AnimationId):match("%d+")
    if id and BLOCK_IDS[id] then pcall(function() track:Stop(0) end) end
end

local function watchBlock(char)
    local hum = char and char:WaitForChild("Humanoid", 8)
    local an = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
    if not an or not CFG.P_HideBlock then return end
    link("block", an.AnimationPlayed:Connect(hideBlock))
    for _, t in ipairs(an:GetPlayingAnimationTracks()) do hideBlock(t) end
end

function S.setHideBlock(on)
    CFG.P_HideBlock = on and true or false
    link("block", nil)
    link("blockChar", nil)
    if not on then return end
    link("blockChar", LP.CharacterAdded:Connect(watchBlock))
    if LP.Character then task.spawn(watchBlock, LP.Character) end
end

function S.setInstantPrompt(on)
    CFG.P_Prompt = on and true or false
    link("prompt", nil)
    if not on then return end
    local ok, conn = pcall(function()
        return Prompts.PromptButtonHoldBegan:Connect(function(p)
            if fireproximityprompt then
                p.HoldDuration = 0
                pcall(fireproximityprompt, p)
            end
        end)
    end)
    if ok then link("prompt", conn) end
end

local slotRun = 0
function S.setEmoteSlots(on)
    CFG.P_Slots = on and true or false
    slotRun = slotRun + 1
    local mine = slotRun
    if not on then return end
    task.spawn(function()
        while CFG.P_Slots and mine == slotRun and K.running ~= false do
            pcall(function() LP:SetAttribute("EmoteSlots", 99) end)
            task.wait(2)
        end
    end)
end

local pushUntil, pushing = 0, false
local function pushThrow()
    pushUntil = os.clock() + 0.25
    if pushing then return end
    pushing = true
    while os.clock() < pushUntil and CFG.P_Throw do
        local root = K.getRoot()
        if root then
            local v = root.CFrame.LookVector * (tonumber(CFG.P_ThrowPower) or 100)
            root.AssemblyLinearVelocity = Vector3.new(v.X, root.AssemblyLinearVelocity.Y, v.Z)
        end
        RS.Heartbeat:Wait()
    end
    pushing = false
end

function S.setThrowPush(on)
    CFG.P_Throw = on and true or false
    link("throw", nil)
    if not on then return end
    link("throw", WS.DescendantAdded:Connect(function(o)
        if o.Name ~= "ThrowTrashcan" then return end
        local char = LP.Character
        if not char then return end
        local root = K.getRoot()
        local p = o.Parent and partOf(o.Parent)
        if o:IsDescendantOf(char) or (root and p and (p.Position - root.Position).Magnitude < 14) then task.spawn(pushThrow) end
    end))
end

function S.placeNames(en)
    local out = {}
    for i, p in ipairs(PLACES) do out[i] = en and p[2] or p[1] end
    return out
end

function S.goPlace(name)
    local root = K.getRoot()
    if not root then return false end
    for _, p in ipairs(PLACES) do
        if p[1] == name or p[2] == name then
            root.AssemblyLinearVelocity = Vector3.zero
            K.safeTeleport(CFrame.new(p[3], p[4], p[5]))
            return true
        end
    end
    return false
end

function S.goTrash()
    local root = K.getRoot()
    if not root then return false end
    local best, far
    for _, o in ipairs(trashList()) do
        local p = partOf(o)
        if p then
            local d = (p.Position - root.Position).Magnitude
            if d > 6 and (not far or d < far) then best, far = p, d end
        end
    end
    if not best then return false end
    K.safeTeleport(best.CFrame + Vector3.new(0, 4, 0))
    return true
end

function S.stopAll()
    for _, k in ipairs(ESP_KEYS) do CFG[k] = false end
    stopEsp()
    S.setTrashEsp(false)
    S.setKeys(false)
    S.setHideBlock(false)
    S.setInstantPrompt(false)
    S.setEmoteSlots(false)
    S.setThrowPush(false)
end

return S
