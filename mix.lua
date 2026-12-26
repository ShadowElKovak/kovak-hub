local K = shared.Kovak
local S = {}
K.mods.mix = S

local Players = K.Services.Players
local RS = K.Services.RunService
local WS = workspace
local CFG = K.CFG
local LP = K.LP

local DEFAULTS = {
    MX_Mode = "behind", MX_Dist = 4.5, MX_Height = 0, MX_Speed = 5, MX_Target = "",
    MX_Steps = "-5,0,0;3.7,0,0.34", MX_TPRange = 100, MX_TPNpc = true, MX_Noclip = 0.16,
    KL_Jump = 55, KL_Accuracy = 15, KL_Range = 8, KL_Cancel = 0.4, KL_Anim = "12296113986",
}
for k, v in pairs(DEFAULTS) do if CFG[k] == nil then CFG[k] = v end end

local function root(m) return m and (m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Torso")) end
local function alive(m)
    local h = m and m:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end
local function myRoot() return root(LP.Character) end

local function allowed(p)
    local tr = K.mods.troll
    if tr and tr.canSimple then
        local ok, r = pcall(tr.canSimple, p)
        return ok and r
    end
    return true
end
local function findByName(q)
    q = tostring(q or ""):lower()
    if q == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and allowed(p) and (p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q) then
            return p.Character
        end
    end
end
local function nearest(range, withNpc)
    local r = myRoot()
    if not r then return nil end
    local best, bd = nil, range or math.huge
    local function consider(m)
        if m == LP.Character or not alive(m) then return end
        local t = root(m)
        if not t then return end
        local d = (t.Position - r.Position).Magnitude
        if d < bd then best, bd = m, d end
    end
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and p.Character and allowed(p) then consider(p.Character) end end
    if withNpc then
        local live = WS:FindFirstChild("Live")
        if live then
            for _, m in ipairs(live:GetChildren()) do
                if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then consider(m) end
            end
        end
    end
    return best
end
function S.playerNames()
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then out[#out + 1] = p.Name end end
    return out
end

local follow = {on = false, conn = nil, angle = 0}
local function offsetFor(mode, t)
    local d, h = tonumber(CFG.MX_Dist) or 4.5, tonumber(CFG.MX_Height) or 0
    if mode == "front" then return CFrame.lookAt(Vector3.new(0, h, -d), Vector3.new(0, h, 0)) end
    if mode == "up" then return CFrame.new(0, d, 0) * CFrame.Angles(-math.pi / 2, 0, 0) end
    if mode == "down" then return CFrame.new(0, -d, 0) * CFrame.Angles(math.pi / 2, 0, math.pi) end
    if mode == "orbit" then
        local a = follow.angle
        local pos = Vector3.new(math.cos(a) * d, h, math.sin(a) * d)
        return CFrame.lookAt(pos, Vector3.new(0, h, 0))
    end
    return CFrame.new(0, h, d)
end
function S.setFollow(on)
    on = on and true or false
    if on == follow.on then return end
    follow.on = on
    if follow.conn then follow.conn:Disconnect() follow.conn = nil end
    if not on then
        local hum = K.getHum()
        if hum then hum.AutoRotate = true end
        return
    end
    follow.conn = RS.Heartbeat:Connect(function(dt)
        local r, hum = myRoot(), K.getHum()
        if not r or not hum or hum.Health <= 0 then return end
        local tgt = findByName(CFG.MX_Target)
        if not alive(tgt) then tgt = nearest(300, true) end
        local t = tgt and root(tgt)
        if not t then return end
        follow.angle = follow.angle + dt * (tonumber(CFG.MX_Speed) or 5)
        hum.AutoRotate = false
        r.CFrame = t.CFrame * offsetFor(CFG.MX_Mode, t)
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
    end)
end
function S.setMode(m) CFG.MX_Mode = m end

local function parseSteps()
    local out = {}
    for entry in string.gmatch(tostring(CFG.MX_Steps or ""), "[^;]+") do
        local a, b, c = entry:match("^%s*(%-?[%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*$")
        if a and #out < 20 then
            out[#out + 1] = {stud = math.clamp(tonumber(a), -100, 100), delay = math.clamp(tonumber(b), 0, 5), smooth = math.clamp(tonumber(c), 0, 2)}
        end
    end
    if #out == 0 then out = {{stud = -5, delay = 0, smooth = 0}, {stud = 3.7, delay = 0, smooth = 0.34}} end
    return out
end
local tpBusy, noclipConn, noclipParts = false, nil, {}
local function noclipOn()
    if noclipConn then return end
    noclipConn = RS.Stepped:Connect(function()
        local c = LP.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then noclipParts[p] = true p.CanCollide = false end
        end
    end)
end
local function noclipOff()
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    for p in pairs(noclipParts) do if p.Parent then p.CanCollide = true end noclipParts[p] = nil end
end
local function setPos(r, pos)
    r.CFrame = CFrame.new(pos) * (r.CFrame - r.CFrame.Position)
    r.AssemblyLinearVelocity = Vector3.zero
    r.AssemblyAngularVelocity = Vector3.zero
end
function S.tpSteps()
    if tpBusy then return end
    local tgt = findByName(CFG.MX_Target)
    if not alive(tgt) then tgt = nearest(tonumber(CFG.MX_TPRange) or 100, CFG.MX_TPNpc ~= false) end
    if not tgt or not root(tgt) then K.notify("TP", K.tr("Sem alvo por perto."), 2) return end
    tpBusy = true
    local useNoclip = (tonumber(CFG.MX_Noclip) or 0) >= 0
    if useNoclip then noclipOn() end
    task.spawn(function()
        local ok = true
        for _, st in ipairs(parseSteps()) do
            local r, t = myRoot(), root(tgt)
            if not r or not t then ok = false break end
            if st.smooth > 0 then
                local from, t0 = r.Position, os.clock()
                while true do
                    r, t = myRoot(), root(tgt)
                    if not r or not t then ok = false break end
                    local a = math.clamp((os.clock() - t0) / st.smooth, 0, 1)
                    local e = a * a * (3 - 2 * a)
                    setPos(r, from:Lerp(t.Position + Vector3.new(0, st.stud, 0), e))
                    if a >= 1 then break end
                    RS.Heartbeat:Wait()
                end
            else
                setPos(r, t.Position + Vector3.new(0, st.stud, 0))
            end
            if not ok then break end
            local t0 = os.clock()
            while os.clock() - t0 < st.delay do
                r, t = myRoot(), root(tgt)
                if not r or not t then ok = false break end
                setPos(r, t.Position + Vector3.new(0, st.stud, 0))
                RS.Heartbeat:Wait()
            end
            if not ok then break end
        end
        tpBusy = false
        task.delay(tonumber(CFG.MX_Noclip) or 0.16, noclipOff)
    end)
end

local kl = {on = false, conn = nil, busy = false, seq = 0}
local function stopSpin(av) if av then pcall(function() av:Destroy() end) end end
local function lethalRun()
    if kl.busy then return end
    local r, hum = myRoot(), K.getHum()
    if not r or not hum then return end
    local tgt = nearest(tonumber(CFG.KL_Range) or 8, true)
    local t = tgt and root(tgt)
    if not t then return end
    kl.busy = true
    r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, tonumber(CFG.KL_Jump) or 55, r.AssemblyLinearVelocity.Z)
    K.directDash("fwd")
    local t0 = tick()
    local dir = (t.Position - r.Position).Unit
    local perp = Vector3.new(-dir.Z, 0, dir.X)
    local av = Instance.new("BodyAngularVelocity")
    av.MaxTorque = Vector3.new(0, 1e6, 0)
    av.P = 15000
    av.Parent = r
    local conn
    local function finish()
        stopSpin(av)
        hum.AutoRotate = true
        kl.busy = false
        if conn then conn:Disconnect() end
    end
    conn = RS.Heartbeat:Connect(function()
        if not kl.on or not t.Parent or not r.Parent then finish() return end
        local el = tick() - t0
        hum.AutoRotate = false
        local ang = (el / 0.45) * (math.pi / 1.5)
        local off = (tonumber(CFG.KL_Accuracy) or 15) * (1 - math.clamp(el / 0.45, 0, 1))
        local aim = t.Position + (perp * math.cos(ang) + dir * math.sin(ang)) * off
        local look = CFrame.lookAt(r.Position, Vector3.new(aim.X, r.Position.Y, aim.Z))
        local _, yaw = (r.CFrame:Inverse() * look):ToEulerAnglesXYZ()
        if av.Parent then av.AngularVelocity = Vector3.new(0, yaw * 30, 0) end
        local hd = (Vector2.new(r.Position.X, r.Position.Z) - Vector2.new(t.Position.X, t.Position.Z)).Magnitude
        if el > (tonumber(CFG.KL_Cancel) or 0.4) and hd < 2.2 then
            for _, c in ipairs(r:GetChildren()) do
                if c:IsA("BodyVelocity") or c:IsA("LinearVelocity") then c:Destroy() end
            end
            r.AssemblyLinearVelocity = Vector3.zero
            finish()
        elseif el > 1.5 then
            finish()
        end
    end)
end
local function animId(track)
    local a = track and track.Animation
    return a and tostring(a.AnimationId):match("%d+")
end
local function hookChar(c)
    local h = c:WaitForChild("Humanoid", 8)
    if not h then return end
    h.AnimationPlayed:Connect(function(track)
        if not kl.on or animId(track) ~= tostring(CFG.KL_Anim) then return end
        kl.seq = kl.seq + 1
        local mine = kl.seq
        task.spawn(function()
            local deadline = tick() + 2
            while track.IsPlaying and track.Length <= 0 and tick() < deadline do task.wait() end
            while track.IsPlaying and kl.on and mine == kl.seq do
                if track.Length > 0 and track.Length - track.TimePosition <= 0.3 then
                    lethalRun()
                    return
                end
                task.wait()
            end
        end)
    end)
end
local klHooked = false
function S.setLethal(on)
    kl.on = on and true or false
    if kl.on and not klHooked then
        klHooked = true
        if LP.Character then task.spawn(hookChar, LP.Character) end
        LP.CharacterAdded:Connect(function(c) task.spawn(hookChar, c) end)
    end
end

function S.stopAll()
    S.setFollow(false)
    S.setLethal(false)
    noclipOff()
end

return S
