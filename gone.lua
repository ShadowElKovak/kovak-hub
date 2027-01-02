local K = shared.Kovak
local S = {}
K.mods.gone = S

local CFG = K.CFG
local LP = K.LP
local Players = K.Services.Players
local RS = K.Services.RunService
local Lighting = K.Services.Lighting
local WS = workspace

local BACKDASH_ANIM = "10491993682"
local COUNTERS = {"counter", "peril", "crossfire", "spiraling", "unkillable"}

local conns = {}
local function bind(name, signal, fn)
    if conns[name] then conns[name]:Disconnect() end
    conns[name] = signal:Connect(fn)
end
local function unbind(name)
    if conns[name] then conns[name]:Disconnect() conns[name] = nil end
end

local function perCharacter(name, fn)
    unbind(name .. "_c")
    local function run(char)
        task.spawn(function()
            local hum = char:WaitForChild("Humanoid", 5)
            if hum then fn(char, hum) end
        end)
    end
    if LP.Character then run(LP.Character) end
    bind(name .. "_c", LP.CharacterAdded, run)
end

local function off(name)
    unbind(name)
    unbind(name .. "_c")
end

local function busy()
    return K.farming or K.collecting or K.escaping or K.holdPose
end

local bdAt, bdSlot = 0, 1
local function backDash()
    if os.clock() - bdAt < 0.1 then return end
    bdAt = os.clock()
    local tools = K.toolList()
    if #tools == 0 then return end
    local slot
    if CFG.BD_Rotate then
        slot = (bdSlot - 1) % #tools + 1
        bdSlot = bdSlot + 1
    else
        slot = math.clamp(math.floor(CFG.BD_Slot or 1), 1, #tools)
    end
    local root = K.getRoot()
    local target = K.getEnemiesInRange(25)[1]
    if root and target then
        local to = Vector3.new(target.root.Position.X, root.Position.Y, target.root.Position.Z)
        if (to - root.Position).Magnitude > 0.1 then root.CFrame = CFrame.lookAt(root.Position, to) end
    end
    K.useTool(tools[slot])
end

function S.setBackDash(on)
    CFG.BD_On = on and true or false
    off("bd")
    if not on then return end
    perCharacter("bd", function(_, hum)
        bind("bd", hum.AnimationPlayed, function(track)
            if K.animIdOf(track) == BACKDASH_ANIM then backDash() end
        end)
    end)
end

local dodge
local function stopDodge()
    local d = dodge
    if not d then return end
    dodge = nil
    unbind("dodge")
    if K.ghostGate == d.gate then K.ghostGate = nil end
    local root, hum = K.getRoot(), K.getHum()
    if root and hum and hum.Health > 0 then
        root.CFrame = d.home
        root.AssemblyLinearVelocity = Vector3.zero
    end
    if hum then hum.CameraOffset = d.camera end
    K.escaping = false
end

local function startDodge(offset, duration, keep)
    if dodge or busy() then return end
    local root, hum = K.getRoot(), K.getHum()
    if not root or not hum or hum.Health <= 0 then return end
    local d = {home = root.CFrame, camera = hum.CameraOffset, ends = os.clock() + duration}
    dodge = d
    K.escaping = true
    d.gate = function(kind)
        if kind == "m1" or kind == "skill" or kind == "dash" then
            stopDodge()
            return 0.11
        end
        return 0
    end
    if not K.ghostGate then K.ghostGate = d.gate end
    bind("dodge", RS.Heartbeat, function()
        local r = K.getRoot()
        if not r or os.clock() >= d.ends or (keep and not keep()) then return stopDodge() end
        r.CFrame = d.home + offset
        r.AssemblyLinearVelocity = Vector3.zero
        hum.CameraOffset = d.camera - d.home:VectorToObjectSpace(offset)
    end)
end

local counterAt = -10
local function onAction(kind, tool)
    if kind == "skill" and tool then
        local n = tostring(tool):lower()
        for _, w in ipairs(COUNTERS) do
            if n:find(w, 1, true) then counterAt = os.clock() end
        end
    end
    if dodge and (kind == "m1" or kind == "skill" or kind == "dash") then stopDodge() end
end

local learned = {}
for id in tostring(CFG.V4_Learned or ""):gmatch("%d+") do learned[id] = true end
local recent = {}

local function saveLearned()
    local list = {}
    for id in pairs(learned) do list[#list + 1] = id end
    CFG.V4_Learned = table.concat(list, ",")
    pcall(K.saveConfig)
end

function S.learnedCount()
    local n = 0
    for _ in pairs(learned) do n = n + 1 end
    return n
end

function S.forget()
    learned, recent = {}, {}
    saveLearned()
end

local function onEnemyMove(_, track, dist)
    local id = K.animIdOf(track)
    if not id then return end
    if CFG.V4_AntiMove and learned[id] and dist <= 80 and os.clock() - counterAt > 2 then
        startDodge(Vector3.new(0, 45, 0), 4, function() return track.IsPlaying end)
        return
    end
    if CFG.V4_AntiMove and dist <= 60 and track.Length > 0.7 and not (K.M1_ANIMS and K.M1_ANIMS[id]) then
        recent[#recent + 1] = {id = id, at = os.clock()}
        if #recent > 8 then table.remove(recent, 1) end
    end
end

local function watchHealth()
    off("hp")
    if not CFG.V4_AntiMove then return end
    perCharacter("hp", function(_, hum)
        local last = hum.Health
        bind("hp", hum.HealthChanged, function(health)
            if last - health >= 4 then
                local now, found = os.clock(), false
                for _, r in ipairs(recent) do
                    if now - r.at < 2 and not learned[r.id] then learned[r.id], found = true, true end
                end
                recent = {}
                if found then saveLearned() end
            end
            last = health
        end)
    end)
end

local function refreshDefense()
    local combat = K.mods.combat
    local want = CFG.V4_AntiMove
    if combat and combat.registerAttackCb then
        if want then combat.registerAttackCb("v4_defense", onEnemyMove)
        else combat.unregisterAttackCb("v4_defense") end
    end
    if K.onGameAction then K.onGameAction("v4", want and onAction or nil) end
    if not want then stopDodge() end
    watchHealth()
end

function S.setAntiMove(on)
    CFG.V4_AntiMove = on and true or false
    refreshDefense()
end

local orbs, orbBusy = {}, false
local function orbPart(d)
    local n = d.Name:lower()
    if not (n:find("shinji", 1, true) or n:find("orb", 1, true)) then return nil end
    local part = d:IsA("BasePart") and d or (d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true)))
    if not part or part.Size.Magnitude > 14 then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and part:IsDescendantOf(plr.Character) then return nil end
    end
    if not (part:FindFirstChildOfClass("TouchTransmitter") or d:FindFirstChildWhichIsA("ProximityPrompt", true)) then return nil end
    return part
end

local function grab(part)
    local root = K.getRoot()
    if orbBusy or not root or busy() then return false end
    orbBusy, K.collecting = true, true
    local home = root.CFrame
    pcall(function()
        for _ = 1, 8 do
            local r = K.getRoot()
            if not r or not part.Parent then break end
            r.CFrame = CFrame.new(part.Position)
            r.AssemblyLinearVelocity = Vector3.zero
            if firetouchinterest then
                firetouchinterest(r, part, 0)
                firetouchinterest(r, part, 1)
            end
            local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and fireproximityprompt then fireproximityprompt(prompt) end
            RS.Heartbeat:Wait()
        end
    end)
    local r = K.getRoot()
    if r then r.CFrame = home end
    orbBusy, K.collecting = false, false
    return true
end

function S.setShinji(on)
    CFG.V4_Shinji = on and true or false
    unbind("orb")
    orbs = {}
    if not on then return end
    local function consider(d)
        local part = orbPart(d)
        if part then orbs[part] = 0 end
    end
    bind("orb", WS.DescendantAdded, function(d)
        task.delay(0.2, function() if CFG.V4_Shinji and d.Parent then consider(d) end end)
    end)
    task.spawn(function()
        for i, d in ipairs(WS:GetDescendants()) do
            if i % 3000 == 0 then task.wait() end
            consider(d)
        end
        while CFG.V4_Shinji and K.running ~= false do
            for part, tries in pairs(orbs) do
                if not part.Parent or tries >= 3 then
                    orbs[part] = nil
                elseif grab(part) then
                    orbs[part] = tries + 1
                end
                break
            end
            task.wait(0.3)
        end
    end)
end

local hidden = {}
local EFFECTS = {BlurEffect = true, ColorCorrectionEffect = true, BloomEffect = true, DepthOfFieldEffect = true}
local function hide(e)
    if not EFFECTS[e.ClassName] or hidden[e] ~= nil then return end
    hidden[e] = e.Enabled
    e.Enabled = false
    conns[e] = e:GetPropertyChangedSignal("Enabled"):Connect(function()
        if e.Enabled then e.Enabled = false end
    end)
end

function S.setNoScreenFx(on)
    CFG.V4_NoFx = on and true or false
    unbind("fxL")
    unbind("fxC")
    for e, was in pairs(hidden) do
        unbind(e)
        if e.Parent then e.Enabled = was end
    end
    hidden = {}
    if not on then return end
    local cam = WS.CurrentCamera
    for _, holder in ipairs({Lighting, cam}) do
        if holder then
            for _, e in ipairs(holder:GetChildren()) do hide(e) end
        end
    end
    bind("fxL", Lighting.ChildAdded, hide)
    if cam then bind("fxC", cam.ChildAdded, hide) end
end

function S.setWallCombo(on)
    CFG.V5_Wall = on and true or false
    if not on then return end
    task.spawn(function()
        while CFG.V5_Wall and K.running ~= false do
            local char = LP.Character
            local rem = char and char:FindFirstChild("Communicate")
            if rem then pcall(function() rem:FireServer({Goal = "Wall Combo"}) end) end
            if char then pcall(function() char:SetAttribute("WallComboReady", true) end) end
            task.wait(0.25)
        end
    end)
end

local marks = {}
local function clearMarks()
    for char, h in pairs(marks) do
        h:Destroy()
        marks[char] = nil
    end
end

local function stateColor(char)
    if char:FindFirstChild("Counter") then return Color3.fromRGB(255, 50, 50) end
    if char:FindFirstChild("AbsoluteImmortal") or char:FindFirstChildOfClass("ForceField") then return Color3.fromRGB(0, 230, 255) end
    if char:GetAttribute("Ulted") == true then return Color3.fromRGB(255, 225, 0) end
    return nil
end

function S.setStateEsp(on)
    CFG.V5_Esp = on and true or false
    if not on then clearMarks() return end
    task.spawn(function()
        while CFG.V5_Esp and K.running ~= false do
            for _, plr in ipairs(Players:GetPlayers()) do
                local char = plr ~= LP and plr.Character
                if char then
                    local color = stateColor(char)
                    local h = marks[char]
                    if color and not (h and h.Parent) then
                        h = Instance.new("Highlight")
                        h.FillTransparency = 0.5
                        h.Parent = char
                        marks[char] = h
                    end
                    if color then
                        h.FillColor = color
                    elseif h then
                        h:Destroy()
                        marks[char] = nil
                    end
                end
            end
            task.wait(0.3)
        end
        if not CFG.V5_Esp then clearMarks() end
    end)
end

function S.setSkillFace(on)
    CFG.V5_Face = on and true or false
    off("face")
    if not on then return end
    perCharacter("face", function(_, hum)
        bind("face", hum.AnimationPlayed, function(track)
            local id = K.animIdOf(track)
            if not id or busy() or not (K.ATTACK_ANIMS[id] or (K.M1_ANIMS and K.M1_ANIMS[id])) and track.Priority ~= Enum.AnimationPriority.Action then return end
            local target = K.getEnemiesInRange(30)[1]
            if not target then return end
            local ends = os.clock() + 0.6
            bind("faceStep", RS.RenderStepped, function()
                local root = K.getRoot()
                if not root or not target.root.Parent or not track.IsPlaying or os.clock() > ends then
                    unbind("faceStep")
                    return
                end
                local to = Vector3.new(target.root.Position.X, root.Position.Y, target.root.Position.Z)
                if (to - root.Position).Magnitude > 0.1 then root.CFrame = CFrame.lookAt(root.Position, to) end
            end)
        end)
    end)
end

local M1_SETS = {
    {10469493270, 17325513870, 17325522388, 17325537719},
    {10469493270, 10469630950, 10469639222, 10469643643},
    {13532562418, 13532600125, 13532604085, 13294471966},
    {13491635433, 13296577783, 13295919399, 13295936866},
    {13370310513, 13390230973, 13378751717, 13378708199},
    {14004222985, 13997092940, 14001963401, 14136436157},
    {15259161390, 15240216931, 15240176873, 15162694192},
    {16515503507, 16515520431, 16515448089, 16552234590},
    {17889458563, 17889461810, 17889471098, 17889290569},
    {123005629431309, 100059874351664, 104895379416342, 134775406437626},
}

local M1_SLOT = {}
for _, set in ipairs(M1_SETS) do
    for i, id in ipairs(set) do
        M1_SLOT[string.format("%.0f", id)] = i
    end
end

function S.setCustomM1(on)
    CFG.V5_M1On = on and 1 or 0
    off("m1")
    if not on then return end
    perCharacter("m1", function(_, hum)
        local loaded, mine = {}, {}
        bind("m1", hum.AnimationPlayed, function(track)
            if mine[track] then return end
            local slot = M1_SLOT[K.animIdOf(track) or ""]
            local set = M1_SETS[math.floor(tonumber(CFG.V5_M1) or 1)]
            if not slot or not set then return end
            local id = string.format("%.0f", set[slot])
            if id == K.animIdOf(track) then return end
            local new = loaded[id]
            if not new then
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://" .. id
                new = hum:LoadAnimation(anim)
                loaded[id] = new
                mine[new] = true
            end
            local speed = track.Speed
            track:Stop(0)
            new.Priority = Enum.AnimationPriority.Action4
            new:Play(0.05, 1, speed > 0 and speed or 1)
        end)
    end)
end

local lock = {}

local function lockDrop()
    lock.root = nil
    if lock.mark then lock.mark:Destroy() lock.mark = nil end
end

local function lockPick()
    local root = K.getRoot()
    if not root then return end
    local best, dist = nil, 60
    local function try(model)
        if not model or model == LP.Character then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        local part = model:FindFirstChild("HumanoidRootPart")
        if not hum or not part or hum.Health <= 0 then return end
        local d = (part.Position - root.Position).Magnitude
        if d < dist then best, dist = part, d end
    end
    for _, p in ipairs(Players:GetPlayers()) do try(p.Character) end
    local live = WS:FindFirstChild("Live")
    if live then try(live:FindFirstChild("Weakest Dummy")) end
    if not best then return end
    lock.root = best
    local mark = Instance.new("BillboardGui")
    mark.Name = "KV_" .. tostring(math.random(1e6))
    mark.Size = UDim2.fromOffset(22, 22)
    mark.AlwaysOnTop = true
    mark.Adornee = best
    local ring = Instance.new("Frame")
    ring.Size = UDim2.fromScale(1, 1)
    ring.BackgroundTransparency = 1
    ring.Parent = mark
    local round = Instance.new("UICorner")
    round.CornerRadius = UDim.new(1, 0)
    round.Parent = ring
    local line = Instance.new("UIStroke")
    line.Color = Color3.fromRGB(139, 92, 246)
    line.Thickness = 2.5
    line.Parent = ring
    mark.Parent = K.getGuiParent()
    lock.mark = mark
end

local function lockButton(on)
    if lock.gui then lock.gui:Destroy() lock.gui = nil end
    if not on then return end
    local gui = Instance.new("ScreenGui")
    gui.Name = "KV_" .. tostring(math.random(1e6))
    gui.ResetOnSpawn = false
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(58, 58)
    b.Position = UDim2.new(0, 14, 1, -150)
    b.BackgroundColor3 = Color3.fromRGB(17, 19, 38)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Text = "LOCK"
    b.Parent = gui
    local round = Instance.new("UICorner")
    round.CornerRadius = UDim.new(1, 0)
    round.Parent = b
    b.MouseButton1Click:Connect(function()
        if lock.root then lockDrop() else lockPick() end
    end)
    gui.Parent = K.getGuiParent()
    lock.gui = gui
end

function S.setLockOn(on)
    CFG.V5_Lock = on and true or false
    pcall(function() RS:UnbindFromRenderStep("kv_lock") end)
    unbind("lockkey")
    lockDrop()
    lockButton(CFG.V5_Lock)
    if not CFG.V5_Lock then return end
    bind("lockkey", game:GetService("UserInputService").InputBegan, function(input, used)
        if used or input.KeyCode ~= Enum.KeyCode.Z then return end
        if lock.root then lockDrop() else lockPick() end
    end)
    RS:BindToRenderStep("kv_lock", Enum.RenderPriority.Camera.Value + 2, function()
        local part, root, cam = lock.root, K.getRoot(), WS.CurrentCamera
        if not part then return end
        local hum = part.Parent and part.Parent:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 or (part.Position - root.Position).Magnitude > 100 then lockDrop() return end
        local legit = K.mods.legit
        if cam and cam.CameraType ~= Enum.CameraType.Scriptable and not (legit and legit.isRunning()) then
            cam.CFrame = CFrame.new(cam.CFrame.Position, part.Position)
        end
    end)
end

local hb = {ends = 0, cap = 0, mute = 0, since = 0, conns = {}}
local HB_BIND = "kv_hb"
local HB_WINDOW = {m1 = 0.45, dash = 0.7, skill = 1.1, ult = 1.6}
local HB_IGNORE = {["71181015443030"] = true}

local function hbBlocked()
    local hum, root = K.getHum(), K.getRoot()
    if not hum or not root or hum.Health <= 0 or root.Anchored or hum.SeatPart then return true end
    if K.farming or K.collecting or K.escaping or K.holdPose or K.blinking or CFG.AutoFarm then return true end
    if K.ghostPosition and K.ghostPosition() or CFG.SkyGhost then return true end
    local legit, event = K.mods.legit, K.mods.event
    if legit and legit.isRunning and legit.isRunning() then return true end
    if event and event.busy and event.busy() then return true end
    return false
end

local function hbRestore()
    local fake, real, part = hb.fake, hb.real, hb.part
    hb.fake, hb.real, hb.part = nil, nil, nil
    if not fake or not part or not part.Parent then return end
    local moved = part.Position - fake.Position
    if moved.Magnitude < 20 then part.CFrame = real + moved end
end

local function hbShow(state)
    if not hb.text or hb.shown == state then return end
    hb.shown = state
    local en = K.getLang and K.getLang() == "en"
    if state == "hidden" then
        hb.text.Text, hb.text.TextColor3 = en and "NO HITBOX" or "SEM HITBOX", Color3.fromRGB(110, 255, 170)
    elseif state == "strike" then
        hb.text.Text, hb.text.TextColor3 = en and "HITTING" or "NO GOLPE", Color3.fromRGB(255, 185, 90)
    else
        hb.text.Text, hb.text.TextColor3 = en and "PAUSED" or "PAUSADO", Color3.fromRGB(170, 176, 190)
    end
end

local function hbPill(on)
    if hb.gui then hb.gui:Destroy() hb.gui, hb.text, hb.shown = nil, nil, nil end
    if not on then return end
    local gui = Instance.new("ScreenGui")
    gui.Name = "KV_" .. tostring(math.random(1e6))
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 61
    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromOffset(150, 26)
    l.Position = UDim2.new(0.5, -75, 0, 80)
    l.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
    l.BackgroundTransparency = 0.15
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.Text = ""
    l.Parent = gui
    local round = Instance.new("UICorner")
    round.CornerRadius = UDim.new(1, 0)
    round.Parent = l
    gui.Parent = K.getGuiParent()
    hb.gui, hb.text = gui, l
end

local function hbPick(pos, look)
    local range = CFG.AH_Range or 22
    local held = lock.root
    if held and held.Parent and (held.Position - pos).Magnitude <= range then return held end
    local best, score
    for _, e in ipairs(K.getEnemiesInRange(range, pos)) do
        local to = e.root.Position - pos
        local s = e.dist
        if to.Magnitude > 0.1 then s = s - 4 * look:Dot(to.Unit) end
        if not score or s < score then best, score = e.root, s end
    end
    return best
end

local function hbAlive(part, pos)
    if not part or not part.Parent then return false end
    local hum = part.Parent:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0 and (part.Position - pos).Magnitude <= (CFG.AH_Range or 22) * 1.8
end

local function hbBehind(victim)
    local f = victim.CFrame.LookVector
    f = Vector3.new(f.X, 0, f.Z)
    f = f.Magnitude > 0.05 and f.Unit or Vector3.new(0, 0, -1)
    local at = victim.Position + victim.AssemblyLinearVelocity * 0.1
    local pos = at - f * (CFG.AH_Behind or 3)
    return CFrame.lookAt(pos, Vector3.new(at.X, pos.Y, at.Z))
end

local function hbStep()
    hbRestore()
    hb.paused = hbBlocked()
    if hb.paused then
        hb.victim = nil
        return hbShow("paused")
    end
    local root = K.getRoot()
    local real = root.CFrame
    local now = os.clock()
    local striking = now < hb.ends or (hb.track ~= nil and now < hb.cap and hb.track.IsPlaying)
    local target
    if striking then
        if not hbAlive(hb.victim, real.Position) then hb.victim = hbPick(real.Position, real.LookVector) end
        hbShow("strike")
        if not hb.victim then return end
        target = hbBehind(hb.victim)
    else
        hb.victim = nil
        target = real + Vector3.new(0, CFG.AH_Height or 180, 0)
        hbShow("hidden")
    end
    hb.part, hb.real, hb.fake = root, real, target
    root.CFrame = target
end

local function hbGate(kind, payload)
    if kind == "m1up" then return hb.lag or 0 end
    if kind == "keyup" then
        return (payload and payload.Key == Enum.KeyCode.Q and os.clock() - hb.since < 0.5) and (hb.lag or 0) or 0
    end
    local win = HB_WINDOW[kind]
    if not win or hb.paused then return 0 end
    if kind == "dash" and payload and payload.Dash ~= Enum.KeyCode.W then return 0 end
    local now = os.clock()
    if now >= hb.ends then
        if K.canReach and not K.canReach(kind, CFG.AH_Range or 22) then
            hb.lag = 0
            return 0
        end
        if CFG.GhostConfirm ~= false and kind == "m1" and not (hb.swung and now - hb.swung < 0.15) then
            hb.want = now + 0.45
            hb.lag = 0.06
            return hb.lag
        end
        hb.since = now
        hb.victim = nil
    end
    hb.ends = math.max(hb.ends, now + win)
    if kind ~= "m1" then hb.cap, hb.track = now + 4, nil end
    hb.lag = math.max(0, (CFG.AH_Delay or 110) / 1000 - (now - hb.since))
    return hb.lag
end

local function hbAnim(track)
    local id = K.animIdOf(track)
    local now = os.clock()
    if not id or HB_IGNORE[id] or now < hb.mute then return end
    if not (K.M1_ANIMS[id] or K.ATTACK_ANIMS[id]) then
        local pri = track.Priority
        if track.Looped or pri == Enum.AnimationPriority.Core or pri.Value < Enum.AnimationPriority.Action.Value then return end
    end
    hb.swung = now
    if now >= hb.ends and hb.want and now < hb.want then
        hb.want = nil
        hb.ends = now + HB_WINDOW.m1
        hb.since = now
        hb.victim = nil
    end
    if now >= hb.ends then
        if K.gameSeen or (K.canReach and not K.canReach("m1", CFG.AH_Range or 22)) then return end
        hb.ends = now + 0.35
        hb.since = now
        hb.victim = nil
    end
    if now < hb.cap or not (K.hookReady and K.hookReady()) then
        hb.track = track
        hb.cap = math.max(hb.cap, now + 1.2)
    end
end

function S.setAntiHit(on)
    CFG.V4_AntiHit = on and true or false
    pcall(function() RS:UnbindFromRenderStep(HB_BIND) end)
    off("hbStep") off("hbSafe") off("hbAnim") off("hbHurt")
    hbRestore()
    K.hitGate, K.realPosition = nil, nil
    hbPill(CFG.V4_AntiHit)
    if not CFG.V4_AntiHit then return end
    hb.ends, hb.cap, hb.mute, hb.since, hb.lag, hb.track, hb.victim, hb.paused = 0, 0, 0, 0, 0, nil, nil, false
    K.hitGate = hbGate
    K.realPosition = function() return hb.real and hb.real.Position end
    if K.hookReady then K.hookReady() end
    perCharacter("hbAnim", function(_, hum)
        bind("hbAnim", hum.AnimationPlayed, hbAnim)
    end)
    perCharacter("hbHurt", function(_, hum)
        local last = hum.Health
        bind("hbHurt", hum.HealthChanged, function(health)
            if last - health >= 1 then
                hb.ends, hb.cap, hb.track = 0, 0, nil
                hb.mute = os.clock() + 0.8
            end
            last = health
        end)
    end)
    bind("hbStep", RS.Heartbeat, hbStep)
    bind("hbSafe", RS.Stepped, hbRestore)
    RS:BindToRenderStep(HB_BIND, Enum.RenderPriority.First.Value, hbRestore)
end

function S.reapply()
    if CFG.V5_Lock then S.setLockOn(true) end
    if CFG.BD_On then S.setBackDash(true) end
    if CFG.V4_AntiHit then S.setAntiHit(true) end
    if CFG.V4_AntiMove then refreshDefense() end
    if CFG.V4_Shinji then S.setShinji(true) end
    if CFG.V4_NoFx then S.setNoScreenFx(true) end
    if CFG.V5_Wall then S.setWallCombo(true) end
    if CFG.V5_Esp then S.setStateEsp(true) end
    if CFG.V5_Face then S.setSkillFace(true) end
    if CFG.V5_M1On == 1 then S.setCustomM1(true) end
end

function S.stopAll()
    S.setLockOn(false)
    S.setBackDash(false)
    S.setAntiHit(false)
    CFG.V4_AntiMove = false
    refreshDefense()
    S.setShinji(false)
    S.setNoScreenFx(false)
    S.setWallCombo(false)
    S.setStateEsp(false)
    S.setSkillFace(false)
    off("m1")
    unbind("faceStep")
end

return S
