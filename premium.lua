local K = shared.Kovak
local S = {}
K.mods.premium = S

local CFG = K.CFG
local RS = K.Services.RunService
local WS = K.Services.Workspace
local LP = K.LP

local DEF = {
    DMG_Hud = false, PRE_Reflex = false, PRE_ReflexRange = 14, PRE_Execute = false, PRE_ExecPct = 25,
    PRE_ExecRange = 40, PRE_Blitz = false, PRE_BlitzEvery = 5, PRE_BlitzRange = 60,
    PRE_Color = "Roxo", PRE_Splash = false, PRE_KillText = "DESTRUÍDO", PRE_Tag = "", PRE_Trail = false, PRE_Cross = false,
}
for k, v in pairs(DEF) do if CFG[k] == nil then CFG[k] = v end end

local COLORS = {
    Roxo = Color3.fromRGB(150, 90, 255), Vermelho = Color3.fromRGB(235, 60, 70), Azul = Color3.fromRGB(70, 150, 255),
    Verde = Color3.fromRGB(50, 210, 130), Dourado = Color3.fromRGB(245, 190, 60), Rosa = Color3.fromRGB(240, 100, 190),
    Branco = Color3.fromRGB(235, 235, 245),
}
S.COLOR_NAMES = {"Roxo", "Vermelho", "Azul", "Verde", "Dourado", "Rosa", "Branco"}

local function L2(pt, en) return (K.getLang and K.getLang() == "en") and en or pt end
local function premiumOk() return K.canUseUI("PREMIUM") end
function S.color() return COLORS[premiumOk() and CFG.PRE_Color or "Roxo"] or COLORS.Roxo end
K.accentColor = S.color

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function screen(order)
    local g = Instance.new("ScreenGui")
    g.Name = "KV_" .. tostring(math.random(1e6))
    g.ResetOnSpawn = false
    g.DisplayOrder = order or 20
    g.Parent = K.getGuiParent()
    return g
end

local dmg = {total = 0, combo = 0, hits = 0, best = 0, kos = 0, lastHit = 0, recent = {}}
local seenHp = setmetatable({}, {__mode = "k"})
local trackConn, attrConns, hud, hudText, splashGui

function S.getDamage() return dmg end

function S.resetDamage()
    dmg.total, dmg.combo, dmg.hits, dmg.best, dmg.kos, dmg.recent = 0, 0, 0, 0, 0, {}
end

local function markAttack() K.lastAttackAt = os.clock() end

local function splash()
    if not (CFG.PRE_Splash and premiumOk()) then return end
    if splashGui then splashGui:Destroy() end
    local g = screen(40)
    splashGui = g
    local l = make("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3),
        Size = UDim2.fromScale(0.8, 0.09), Font = Enum.Font.GothamBlack, TextScaled = true,
        TextColor3 = S.color(), Text = tostring(CFG.PRE_KillText or ""), TextStrokeTransparency = 0.3,
    }, g)
    make("UITextSizeConstraint", {MaxTextSize = 46}, l)
    task.delay(1.3, function()
        if splashGui == g then splashGui = nil end
        g:Destroy()
    end)
end

local function refreshHud()
    if not hudText then return end
    local now, dps = os.clock(), 0
    for i = #dmg.recent, 1, -1 do
        local r = dmg.recent[i]
        if now - r[1] > 5 then table.remove(dmg.recent, i) else dps = dps + r[2] end
    end
    if now - dmg.lastHit > 2.5 then dmg.combo, dmg.hits = 0, 0 end
    hudText.Text = string.format("%s  %d\nCombo  %d  (%dx)\n%s  %d\nDPS  %.1f   KO  %d",
        L2("Dano", "Damage"), math.floor(dmg.total), math.floor(dmg.combo), dmg.hits,
        L2("Recorde", "Best"), math.floor(dmg.best), dps / 5, dmg.kos)
end

local function scan()
    local now = os.clock()
    local root = K.getRoot()
    if not root then return end
    local from = (K.ghostPosition and K.ghostPosition()) or (K.realPosition and K.realPosition()) or root.Position
    for _, e in ipairs(K.getEnemiesInRange(90)) do
        local hum = e.hum
        local hp = hum.Health
        local last = seenHp[hum]
        seenHp[hum] = hp
        local drop = last and last - hp or 0
        if drop > 0.05 and now - (K.lastAttackAt or -10) <= 4 and (e.root.Position - from).Magnitude <= 24 then
            drop = math.min(drop, last)
            dmg.total = dmg.total + drop
            if now - dmg.lastHit > 2.5 then dmg.combo, dmg.hits = 0, 0 end
            dmg.combo, dmg.hits, dmg.lastHit = dmg.combo + drop, dmg.hits + 1, now
            dmg.best = math.max(dmg.best, dmg.combo)
            dmg.recent[#dmg.recent + 1] = {now, drop}
            if hp <= 0 then
                dmg.kos = dmg.kos + 1
                splash()
            end
        end
    end
end

local function tracking()
    local want = CFG.DMG_Hud or (CFG.PRE_Splash and premiumOk())
    if want and not trackConn then
        local acc, ui = 0, 0
        trackConn = RS.Heartbeat:Connect(function(dt)
            acc, ui = acc + dt, ui + dt
            if acc < 0.06 then return end
            acc = 0
            pcall(scan)
            if ui >= 0.2 then ui = 0 refreshHud() end
        end)
        K.onGameAction("damage", function(kind)
            if kind == "m1" or kind == "skill" or kind == "key" then markAttack() end
        end)
        attrConns = {}
        local function watch(c)
            if attrConns.char then attrConns.char:Disconnect() end
            attrConns.char = c:GetAttributeChangedSignal("LastM1Fire"):Connect(markAttack)
        end
        attrConns.added = LP.CharacterAdded:Connect(watch)
        if LP.Character then watch(LP.Character) end
    elseif not want and trackConn then
        trackConn:Disconnect()
        trackConn = nil
        K.onGameAction("damage", nil)
        for _, c in pairs(attrConns or {}) do c:Disconnect() end
        attrConns = nil
    end
end

function S.setDamageHud(on)
    CFG.DMG_Hud = on and true or false
    if hud then hud:Destroy() hud, hudText = nil, nil end
    if CFG.DMG_Hud then
        hud = screen(25)
        local box = make("Frame", {
            Size = UDim2.fromOffset(170, 92), Position = UDim2.new(1, -182, 0, 96),
            BackgroundColor3 = Color3.fromRGB(14, 12, 22), BackgroundTransparency = 0.18,
            BorderSizePixel = 0, Active = true, Draggable = true,
        }, hud)
        make("UICorner", {CornerRadius = UDim.new(0, 12)}, box)
        make("UIStroke", {Color = S.color(), Thickness = 1.5, Transparency = 0.2}, box)
        hudText = make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -18, 1, -12),
            Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(240, 238, 250),
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        }, box)
        refreshHud()
    end
    tracking()
end

local lock = false
local function free()
    return not lock and not K.escaping and not K.holdPose and not K.farming and not CFG.AutoFarm
end

local function behind(root, er, dist)
    local at = K.predict(er)
    local look = er.CFrame.LookVector
    local back = Vector3.new(-look.X, 0, -look.Z)
    back = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
    local spot = at + back * (dist or 3)
    root.CFrame = CFrame.lookAt(spot, Vector3.new(at.X, spot.Y, at.Z))
    root.AssemblyLinearVelocity = Vector3.zero
end

local function strike(e, secs, skills, goHome)
    if not free() then return end
    local root = K.getRoot()
    if not root then return end
    lock = true
    local home = root.CFrame
    task.spawn(function()
        K.farming = true
        local t0, nextHit, n = os.clock(), 0, 0
        local ok, err = pcall(function()
            while os.clock() - t0 < secs and e.hum.Health > 0 and e.root.Parent do
                local r = K.getRoot()
                if not r or K.escaping then break end
                behind(r, e.root, 2.8)
                if os.clock() >= nextHit then
                    nextHit = os.clock() + 0.22
                    n = n + 1
                    markAttack()
                    K.m1()
                    if skills and n % 3 == 0 then K.skill(math.floor(n / 3 - 1) % 4 + 1) end
                end
                RS.Heartbeat:Wait()
            end
        end)
        if not ok then K.log("premium: " .. tostring(err)) end
        local r = K.getRoot()
        if goHome and r and r == root then
            r.CFrame = home
            r.AssemblyLinearVelocity = Vector3.zero
        end
        K.farming = false
        lock = false
    end)
end

local function open(e)
    return e and e.hum.Health > 0 and not e.char:FindFirstChildOfClass("ForceField")
end

local reflexAt = 0
local function onEnemyAttack(plr, _, dist, facing)
    if not CFG.PRE_Reflex or not premiumOk() or not free() then return end
    if dist > (CFG.PRE_ReflexRange or 14) or facing == false or os.clock() - reflexAt < 1.6 then return end
    local ch = plr.Character
    local er, hum, root = ch and K.getRoot(ch), ch and K.getHum(ch), K.getRoot()
    if not er or not hum or not root then return end
    reflexAt = os.clock()
    strike({root = er, hum = hum, char = ch}, 0.55, false, false)
end

function S.setReflex(on)
    CFG.PRE_Reflex = on and true or false
    local combat = K.mods.combat
    if not combat or not combat.registerAttackCb then return end
    if CFG.PRE_Reflex then combat.registerAttackCb("premium_reflex", onEnemyAttack)
    else combat.unregisterAttackCb("premium_reflex") end
end

local loopConn, blitzAt = nil, 0
local function loop()
    local want = premiumOk() and (CFG.PRE_Execute or CFG.PRE_Blitz)
    if want and not loopConn then
        local acc = 0
        loopConn = RS.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.2 then return end
            acc = 0
            local h = K.getHum()
            if not free() or not h or h.Health <= 0 then return end
            if CFG.PRE_Execute then
                for _, e in ipairs(K.getEnemiesInRange(CFG.PRE_ExecRange or 40)) do
                    if open(e) and e.hum.Health / math.max(e.hum.MaxHealth, 1) * 100 <= (CFG.PRE_ExecPct or 25) then
                        strike(e, 3, true, true)
                        return
                    end
                end
            end
            if CFG.PRE_Blitz and os.clock() - blitzAt >= (CFG.PRE_BlitzEvery or 5) then
                for _, e in ipairs(K.getEnemiesInRange(CFG.PRE_BlitzRange or 60)) do
                    if open(e) then
                        blitzAt = os.clock()
                        strike(e, 0.95, false, true)
                        return
                    end
                end
            end
        end)
    elseif not want and loopConn then
        loopConn:Disconnect()
        loopConn = nil
    end
end

function S.setExecute(on) CFG.PRE_Execute = on and true or false loop() end
function S.setBlitz(on) CFG.PRE_Blitz = on and true or false loop() end

local tagGui, crossGui, trailParts, trailConn

function S.setSplash(on) CFG.PRE_Splash = on and true or false tracking() end

function S.setTag(text)
    CFG.PRE_Tag = tostring(text or ""):sub(1, 24)
    if tagGui then tagGui:Destroy() tagGui = nil end
    if CFG.PRE_Tag == "" or not premiumOk() then return end
    tagGui = screen(15)
    local l = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(0, 26),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(14, 12, 22), BackgroundTransparency = 0.25,
        Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = S.color(), Text = "PREMIUM  •  " .. CFG.PRE_Tag,
    }, tagGui)
    make("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, l)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, l)
    make("UIStroke", {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = S.color(), Thickness = 1.2}, l)
end

function S.setCross(on)
    CFG.PRE_Cross = on and true or false
    if crossGui then crossGui:Destroy() crossGui = nil end
    if not CFG.PRE_Cross or not premiumOk() then return end
    crossGui = screen(16)
    for _, d in ipairs({{0, -9, 2, 7}, {0, 9, 2, 7}, {-9, 0, 7, 2}, {9, 0, 7, 2}, {0, 0, 2, 2}}) do
        make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, d[1], 0.5, d[2]),
            Size = UDim2.fromOffset(d[3], d[4]), BackgroundColor3 = S.color(), BorderSizePixel = 0,
        }, crossGui)
    end
end

local function clearTrail()
    for _, o in ipairs(trailParts or {}) do o:Destroy() end
    trailParts = nil
end

local function buildTrail(char)
    clearTrail()
    local root = char and char:WaitForChild("HumanoidRootPart", 8)
    if not root or not CFG.PRE_Trail then return end
    local a = make("Attachment", {Position = Vector3.new(0, 0.9, 0.4)}, root)
    local b = make("Attachment", {Position = Vector3.new(0, -2.2, 0.4)}, root)
    local t = make("Trail", {
        Attachment0 = a, Attachment1 = b, Color = ColorSequence.new(S.color()), Lifetime = 0.35,
        LightEmission = 1, Transparency = NumberSequence.new(0.25, 1),
    }, root)
    trailParts = {a, b, t}
end

function S.setTrail(on)
    CFG.PRE_Trail = on and true or false
    if trailConn then trailConn:Disconnect() trailConn = nil end
    clearTrail()
    if not CFG.PRE_Trail or not premiumOk() then return end
    trailConn = LP.CharacterAdded:Connect(function(c) task.spawn(buildTrail, c) end)
    if LP.Character then task.spawn(buildTrail, LP.Character) end
end

function S.setColor(name)
    if COLORS[name] then CFG.PRE_Color = name end
    if CFG.DMG_Hud then S.setDamageHud(true) end
    S.setTag(CFG.PRE_Tag)
    S.setCross(CFG.PRE_Cross)
    S.setTrail(CFG.PRE_Trail)
end

function S.reapply()
    if CFG.DMG_Hud then S.setDamageHud(true) end
    if not premiumOk() then return end
    if CFG.PRE_Reflex then S.setReflex(true) end
    loop()
    tracking()
    S.setTag(CFG.PRE_Tag)
    S.setCross(CFG.PRE_Cross)
    S.setTrail(CFG.PRE_Trail)
end

function S.stopAll()
    S.setReflex(false)
    S.setExecute(false)
    S.setBlitz(false)
    S.setDamageHud(false)
    S.setSplash(false)
    S.setTrail(false)
    S.setCross(false)
    if tagGui then tagGui:Destroy() tagGui = nil end
end

return S
