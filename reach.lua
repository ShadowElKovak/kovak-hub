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

local holders = {}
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
    return root and root.Position, false
end

local function pick(from)
    local range = CFG.ReachRange or 30
    if S.prefer and S.prefer.Character then
        local r = S.prefer.Character:FindFirstChild("HumanoidRootPart")
        local h = S.prefer.Character:FindFirstChildOfClass("Humanoid")
        if r and h and h.Health > 0 and (r.Position - from).Magnitude <= range * 1.5 then return r end
    end
    local e = K.getEnemiesInRange(range, from)[1]
    return e and e.root
end

local function dropAnchor()
    if anchor then anchor:Destroy() anchor = nil end
end

function S.fire()
    if running then
        busyUntil = tick() + (CFG.ReachHold or 0.35)
        return true
    end
    local root, hum = K.getRoot(), K.getHum()
    local from, ghosting = originPos()
    if not root or not hum or not from or K.holdPose or K.escaping or CFG.AutoFarm then return false end
    local target = pick(from)
    if not target then return false end
    if not ghosting and (target.Position - root.Position).Magnitude <= 4.5 then return false end

    running = true
    K.blinking = true
    busyUntil = tick() + (CFG.ReachHold or 0.35)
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
        local tp = target.Position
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
        conns.anim = an.AnimationPlayed:Connect(function(t)
            if isAttack(t) then S.fire() end
        end)
        conns.attr = char:GetAttributeChangedSignal("LastM1Fire"):Connect(function() S.fire() end)
    end)
end

function S.set(tag, on)
    local was = next(holders) ~= nil
    holders[tag] = on and true or nil
    local now = next(holders) ~= nil
    if now == was then return end
    if now then
        conns.char = LP.CharacterAdded:Connect(watch)
        watch(LP.Character)
        K.setActionHandler("reach", function(id)
            if id == "M1" or id == "Ult" or id:sub(1, 5) == "Skill" then S.fire() end
        end)
    else
        K.setActionHandler("reach", nil)
        for k, c in pairs(conns) do c:Disconnect() conns[k] = nil end
        busyUntil = 0
    end
end

function S.stopAll()
    for tag in pairs(holders) do S.set(tag, false) end
end

return S
