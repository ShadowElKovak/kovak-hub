local K = shared.Kovak
local S = {}
K.mods.reach = S

local RS = K.Services.RunService
local WS = K.Services.Workspace
local CFG = K.CFG
local LP = K.LP

local IGNORE = {
    ["10479335397"] = true, ["13380255751"] = true, ["10480793962"] = true,
    ["10480796021"] = true, ["10491993682"] = true, ["71181015443030"] = true,
}

if CFG.HitboxV5 ~= 1 then
    CFG.HitboxSize = math.max(tonumber(CFG.HitboxSize) or 0, 30)
    CFG.ReachHold = math.max(tonumber(CFG.ReachHold) or 0, 0.55)
    CFG.HitboxV5 = 1
end

local holders = {}
local sizes = {}
local boxes = {}
local boxConn, folder
local conns = {}
local busyUntil = 0
local running = false
local anchor

S.prefer = nil

local function originPos()
    if K.ghostPosition then
        local p = K.ghostPosition()
        if p then return p, true end
    end
    local root = K.getRoot()
    return root and ((K.realPosition and K.realPosition()) or root.Position), false
end

local function sizeOf(tag)
    local fn = sizes[tag]
    return fn and tonumber(fn()) or nil
end

local function boxSize()
    local best
    for tag in pairs(holders) do
        if tag ~= "arenaBtn" then
            local v = sizeOf(tag)
            if v and (not best or v > best) then best = v end
        end
    end
    return best
end

local function reachRange()
    local size = boxSize()
    local range = size and size / 2 + 5 or 0
    if holders.ghost or not size then range = math.max(range, CFG.ReachRange or 30) end
    return range
end

local function preferred()
    local p = S.prefer
    local ch = p and p.Character
    if not ch then return nil end
    local r = ch:FindFirstChild("HumanoidRootPart")
    local h = ch:FindFirstChildOfClass("Humanoid")
    if r and h and h.Health > 0 then return r end
end

local function pick(from)
    local r = preferred()
    if r then
        local size = sizeOf("arenaBtn") or boxSize()
        local range = size and size / 2 + 5 or reachRange() * 1.5
        if (r.Position - from).Magnitude <= range then return r end
    end
    local e = K.getEnemiesInRange(reachRange(), from)[1]
    return e and e.root
end

local function clearBoxes()
    if folder then folder:Destroy() folder = nil end
    boxes = {}
end

local function drawBoxes()
    local want = {}
    local size = boxSize()
    if size then
        local shown = math.min(size, 60)
        for _, e in ipairs(K.getEnemiesInRange(math.max(CFG.HitboxRange or 40, size / 2 + 5))) do
            want[e.root] = shown
        end
    end
    local r = holders.arenaBtn and preferred()
    if r then want[r] = math.min(sizeOf("arenaBtn") or 12, 60) end

    if next(want) and (not folder or not folder.Parent) then
        clearBoxes()
        folder = Instance.new("Folder")
        folder.Name = "KV_" .. tostring(math.random(1e6))
        folder.Parent = K.getGuiParent()
    end
    for part, s in pairs(want) do
        local b = boxes[part]
        if not b then
            b = Instance.new("BoxHandleAdornment")
            b.Adornee = part
            b.ZIndex = 0
            b.Color3 = K.accentColor and K.accentColor() or Color3.fromRGB(150, 90, 255)
            b.Parent = folder
            boxes[part] = b
        end
        b.Size = Vector3.new(s, s, s)
        b.Transparency = math.clamp(CFG.HitboxTransparency or 0.7, 0.3, 1)
    end
    for part, b in pairs(boxes) do
        if not want[part] then
            b:Destroy()
            boxes[part] = nil
        end
    end
end

local function dropAnchor()
    if anchor then anchor:Destroy() anchor = nil end
end

local function holdFor(long)
    local ping = math.min((K.getPing() or 80) / 1000, 0.4)
    return math.max(CFG.ReachHold or 0.55, 0.45) + ping + (long and 0.45 or 0)
end

function S.fire(long)
    if running then
        busyUntil = math.max(busyUntil, tick() + holdFor(long))
        return true
    end
    local root, hum = K.getRoot(), K.getHum()
    local from, ghosting = originPos()
    if not root or not hum or not from or K.holdPose or K.escaping or K.farming or CFG.AutoFarm then return false end
    local target = pick(from)
    if not target then return false end
    if not ghosting and (target.Position - root.Position).Magnitude <= 4.5 then return false end

    running = true
    K.blinking = true
    busyUntil = tick() + holdFor(long)
    local home = root.CFrame
    local cam = WS.CurrentCamera
    local prevSubject = cam and cam.CameraSubject
    if cam and not ghosting then
        anchor = Instance.new("Part")
        anchor.Name = "KV_" .. tostring(math.random(1e6))
        anchor.Anchored = true
        anchor.CanCollide = false
        anchor.CanQuery = false
        anchor.Transparency = 1
        anchor.Size = Vector3.new(1, 1, 1)
        anchor.CFrame = CFrame.new(root.Position + Vector3.new(0, 2, 0))
        anchor.Parent = WS
        cam.CameraSubject = anchor
    end

    local last
    local function place()
        local r = K.getRoot()
        if not r or not target.Parent then return end
        local tp = K.predict(target)
        local dir = Vector3.new(from.X - tp.X, 0, from.Z - tp.Z)
        if dir.Magnitude < 0.1 then dir = -target.CFrame.LookVector end
        last = tp + Vector3.new(dir.X, 0, dir.Z).Unit * 2.5
        r.CFrame = CFrame.lookAt(last, Vector3.new(tp.X, last.Y, tp.Z))
        r.AssemblyLinearVelocity = Vector3.zero
    end
    place()
    local step = RS.Stepped:Connect(place)

    task.spawn(function()
        while tick() < busyUntil and target.Parent and K.getRoot() == root do task.wait() end
        step:Disconnect()
        if K.getRoot() == root and last and (root.Position - last).Magnitude < 14 then
            root.CFrame = home
            root.AssemblyLinearVelocity = Vector3.zero
        end
        if anchor then
            local h = K.getHum()
            if cam then cam.CameraSubject = h or prevSubject end
            dropAnchor()
        end
        running = false
        K.blinking = false
    end)
    return true
end

local function isAttack(track)
    local id = K.animIdOf(track)
    if not id or IGNORE[id] then return false end
    return K.M1_ANIMS[id] or K.ATTACK_ANIMS[id] or K.UPPERCUT_ANIMS[id] or false
end

local function watch(char)
    if conns.anim then conns.anim:Disconnect() conns.anim = nil end
    if conns.attr then conns.attr:Disconnect() conns.attr = nil end
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 5)
        local an = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
        if not an or not next(holders) then return end
        if conns.anim then conns.anim:Disconnect() end
        conns.anim = an.AnimationPlayed:Connect(function(t)
            if isAttack(t) then S.fire() end
        end)
        conns.attr = char:GetAttributeChangedSignal("LastM1Fire"):Connect(function() S.fire() end)
    end)
end

function S.set(tag, on, size)
    local was = next(holders) ~= nil
    holders[tag] = on and true or nil
    sizes[tag] = on and size or nil
    local now = next(holders) ~= nil
    if now and not boxConn then
        local acc = 0
        boxConn = RS.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.1 then return end
            acc = 0
            drawBoxes()
        end)
    elseif not now and boxConn then
        boxConn:Disconnect()
        boxConn = nil
        clearBoxes()
    end
    if now == was then return end
    if now then
        conns.char = LP.CharacterAdded:Connect(watch)
        watch(LP.Character)
        K.onGameAction("reach", function(kind)
            if kind == "m1" then S.fire() elseif kind == "skill" then S.fire(true) end
        end)
    else
        K.onGameAction("reach", nil)
        for k, c in pairs(conns) do c:Disconnect() conns[k] = nil end
        busyUntil = 0
    end
end

function S.stopAll()
    for tag in pairs(holders) do S.set(tag, false) end
end

return S
