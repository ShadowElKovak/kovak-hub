local K = shared.Kovak
local S = {}
K.mods.combat = S

local RS = K.Services.RunService
local UIS = K.Services.UserInputService
local WS = K.Services.Workspace
local Players = K.Services.Players
local CFG = K.CFG
local LP = K.LP

local ATTACK_WORDS = {"punch", "m1", "attack", "ultimate", "counter", "slash", "kick"}
local ACTION_PRIORITIES = {
    [Enum.AnimationPriority.Action] = true,
    [Enum.AnimationPriority.Action2] = true,
    [Enum.AnimationPriority.Action3] = true,
    [Enum.AnimationPriority.Action4] = true,
}

local KNOWN = {}
for _, row in ipairs({
    "100059874351664 103935030103394 104293439261333 10469493270 10469630950 10469639222 10469643643 10470104242",
    "10473653782 10473654583 10473655082 10473655645 10479335397 10480793962 10480796021 104895379416342",
    "10491993682 10503381238 105701432344953 109219612797404 111644455066361 112778933066374 114460992057353 115406134600395",
    "117726521294150 122216590829087 122482492364036 12272894215 12273188754 12295806041 12296113986 12296882427",
    "123005629431309 12307656616 12309835105 12342141464 12351854556 12447247483 12460977270 12461540679",
    "12463072679 12467789963 125361499827663 125881219961499 125882667406347 12684185971 129201566515247 129945907044125",
    "131226430469931 13294471966 13295919399 13295936866 13296577783 13370310513 13378708199 13378751717",
    "13379003796 13379404053 13380255751 13390230973 134775406437626 134822631853770 13491635433 135104210400610",
    "13532562418 13532600125 13532604085 13603396939 13630786846 13631554970 136834606687014 137556620675474",
    "13784794366 13785666020 13813099821 13997092940 14001963401 14004222985 14057231976 14064628358",
    "14136436157 14374357351 14516273501 14798608838 14798721934 14809836765 14809854900 14968326090",
    "15162694192 15240176873 15240216931 15259161390 15957376722 16310343179 16310419285 16515448089",
    "16515503507 16515520431 16552234590 17325510002 17325513870 17325522388 17325537719 17858878027",
    "17858997926 17859015788 17859055671 17889290569 17889458563 17889461810 17889471098 71400733435974",
    "72451715583225 74334194837918 75855998081765 75950488207493 76124491764255 76602138940033 76676838298555 79734628538954",
    "80018033957951 80267896206149 80488470577181 80601239139774 80910065447206 88270693453228 89044067797964 93546004428904",
    "94353845974131 95783637628822 97702234977209 99684244248954",
}) do
    for id in row:gmatch("%d+") do KNOWN[id] = true end
end
local GUARD = {["10470389827"] = true, ["10471478869"] = true, ["13380778193"] = true, ["13935548552"] = true}

function S.isAttackTrack(track)
    if not track then return false end
    local id = K.animIdOf(track)
    if id and (K.ATTACK_ANIMS[id] or K.UPPERCUT_ANIMS[id]) then return true end
    if id and GUARD[id] then return false end
    if id and CFG.BlockKnown ~= false and KNOWN[id] then return true end
    local names = {}
    pcall(function() table.insert(names, tostring(track.Name):lower()) end)
    pcall(function() table.insert(names, tostring(track.Animation.Name):lower()) end)
    for _, nm in ipairs(names) do
        for _, w in ipairs(ATTACK_WORDS) do
            if nm:find(w, 1, true) then return true end
        end
    end
    local okP, prio = pcall(function() return track.Priority end)
    local okL, looped = pcall(function() return track.Looped end)
    if CFG.AttackHeuristic ~= false then
        if okP and okL and not looped and ACTION_PRIORITIES[prio] then return true end
    end

    if CFG.AttackBroad ~= false and okL and not looped then
        local okN, len = pcall(function() return track.Length end)
        if okN and len >= 0.25 and len <= 6 then
            for _, nm in ipairs(names) do
                for _, w in ipairs({"walk", "run", "idle", "jump", "fall", "climb", "swim", "land", "sit", "emote", "dance", "point", "wave", "cheer", "laugh"}) do
                    if nm:find(w, 1, true) then return false end
                end
            end
            if okP and (prio == Enum.AnimationPriority.Movement or prio == Enum.AnimationPriority.Core) then return true end
        end
    end
    return false
end

local attackCbs = {}
local attackCbCount = 0
local watchEntries = {}
local playerAddedConn
local lastAttack = {}

local function onEnemyTrack(plr, track)
    if not S.isAttackTrack(track) then return end
    lastAttack[plr] = tick()
    local myRoot = K.getRoot()
    local root = K.getRoot(plr.Character)
    if not myRoot or not root then return end
    local toMe = myRoot.Position - root.Position
    local dist = toMe.Magnitude
    local facing = dist > 0.01 and (toMe.Unit:Dot(root.CFrame.LookVector) > 0.2)
    for _, cb in pairs(attackCbs) do
        pcall(cb, plr, track, dist, facing)
    end
end

local function hookPlayer(plr)
    if plr == LP or watchEntries[plr] then return end
    local entry = {}
    watchEntries[plr] = entry
    local function hookChar(char)
        if entry.track then entry.track:Disconnect() entry.track = nil end
        task.spawn(function()
            local hum = char:WaitForChild("Humanoid", 5)
            if not hum then return end
            local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
            if not animator then return end
            entry.track = animator.AnimationPlayed:Connect(function(t) onEnemyTrack(plr, t) end)
        end)
    end
    entry.char = plr.CharacterAdded:Connect(hookChar)
    if plr.Character then hookChar(plr.Character) end
end

local npcHooked = {}
local npcConns = {}
local function hookNpc(model)
    if npcHooked[model] or not model:IsA("Model") or Players:GetPlayerFromCharacter(model) or model == LP.Character then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    npcHooked[model] = true
    local fake = {Name = model.Name, Character = model}
    task.spawn(function()
        local an = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 3)
        if an then npcConns[#npcConns + 1] = an.AnimationPlayed:Connect(function(t) onEnemyTrack(fake, t) end) end
    end)
end
local function hookNpcs()
    local live = WS:FindFirstChild("Live")
    if not live then return end
    for _, m in ipairs(live:GetChildren()) do hookNpc(m) end
    npcConns[#npcConns + 1] = live.ChildAdded:Connect(function(m) task.wait(0.3) hookNpc(m) end)
end

local function registerAttackCb(name, fn)
    if attackCbs[name] == nil then attackCbCount = attackCbCount + 1 end
    attackCbs[name] = fn
    if attackCbCount == 1 then
        pcall(hookNpcs)
        for _, plr in ipairs(Players:GetPlayers()) do hookPlayer(plr) end
        playerAddedConn = Players.PlayerAdded:Connect(hookPlayer)
    end
end

local function unregisterAttackCb(name)
    if attackCbs[name] == nil then return end
    attackCbs[name] = nil
    attackCbCount = attackCbCount - 1
    if attackCbCount <= 0 then
        attackCbCount = 0
        if playerAddedConn then playerAddedConn:Disconnect() playerAddedConn = nil end
        for _, cn in ipairs(npcConns) do pcall(function() cn:Disconnect() end) end
        npcConns, npcHooked = {}, {}
        for plr, entry in pairs(watchEntries) do
            if entry.char then entry.char:Disconnect() end
            if entry.track then entry.track:Disconnect() end
            watchEntries[plr] = nil
        end
    end
end

local function myRootHum()
    local char = LP.Character
    if not K.isAlive(char) then return nil end
    return K.getRoot(char), K.getHum(char)
end

local function faceHorizontal(root, targetPos)
    local flat = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z)
    if flat.Magnitude < 0.05 then return end
    root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
end

local function hpFrac(hum)
    return hum.Health / math.max(hum.MaxHealth, 1)
end

local function hasForceField(char)
    return char:FindFirstChildOfClass("ForceField") ~= nil
end

local noclipSaved = {}
local function setCharNoclip(char, on)
    if not char then return end
    if on then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                noclipSaved[p] = true
                p.CanCollide = false
            end
        end
    else
        for p in pairs(noclipSaved) do
            if p.Parent then p.CanCollide = true end
            noclipSaved[p] = nil
        end
    end
end

local features = {}
local STICK = {Underground = true, OrbitStrafe = true, TPBehind = true, Magnet = true, TopLay = true}

local function defineFeature(name, spec)
    local conn
    local active = false
    local acc = 0
    local stop

    local function start()
        if active then stop() end
        active = true
        acc = 0
        if STICK[name] then K.trackActions(true) end
        if spec.onStart then
            local ok, err = pcall(spec.onStart)
            if not ok then K.log("erro ao iniciar " .. name .. ": " .. tostring(err)) end
        end
        if spec.attack then
            registerAttackCb(name, function(plr, track, dist, facing)
                if CFG[spec.flag] then spec.attack(plr, track, dist, facing) end
            end)
        end
        if spec.step then
            conn = RS.Heartbeat:Connect(function(dt)
                if not CFG[spec.flag] then return end
                if STICK[name] and K.actionBusy() then return end
                acc = acc + dt
                if acc < (spec.interval or 0) then return end
                local d = acc
                acc = 0
                local ok, err = pcall(spec.step, d)
                if not ok then K.debugPrint(name, err) end
            end)
        end
    end

    stop = function()
        if conn then conn:Disconnect() conn = nil end
        if spec.attack then unregisterAttackCb(name) end
        if active and spec.onStop then pcall(spec.onStop) end
        if active and STICK[name] then K.trackActions(false) end
        active = false
    end

    S["start" .. name] = start
    S["stop" .. name] = stop
    features[name] = {stop = stop, flag = spec.flag}
end

defineFeature("KillAura", {
    flag = "KillAura", interval = 0.1,
    step = function()
        local root = myRootHum()
        if not root then return end
        local e = K.closestEnemy(CFG.AuraRange)
        if not e then return end
        faceHorizontal(root, e.root.Position)
        K.m1()
    end,
})

defineFeature("Aimbot", {
    flag = "Aimbot",
    step = function()
        local cam = WS.CurrentCamera
        if not cam then return end
        if CFG.AimRequireHold and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
        local camPos = cam.CFrame.Position
        local best, bestAngle
        for _, e in ipairs(K.getEnemiesInRange(CFG.AimRange)) do
            local aim = K.predictPosition(e.root, K.getPing() / 1000)
            local ang = K.angleBetween(cam.CFrame.LookVector, aim - camPos)
            if ang <= CFG.AimFOV / 2 and (not bestAngle or ang < bestAngle) then
                best, bestAngle = aim, ang
            end
        end
        if not best then return end
        local goal = K.lookAt(camPos, best)
        cam.CFrame = cam.CFrame:Lerp(goal, K.clamp(1 / math.max(CFG.AimSmooth, 1), 0.02, 1))
    end,
})

local comboCount = 0
local comboNext = 0

defineFeature("AutoCombo", {
    flag = "AutoCombo",
    onStart = function() comboCount = 0 comboNext = 0 end,
    step = function()
        local root = myRootHum()
        if not root then return end
        local e = K.closestEnemy(CFG.ComboRange)
        if not e then comboCount = 0 return end
        if tick() < comboNext then return end
        faceHorizontal(root, e.root.Position)
        K.m1()
        comboCount = comboCount + 1
        if comboCount >= 4 then
            comboCount = 0
            comboNext = tick() + CFG.ComboPause
        else
            comboNext = tick() + CFG.ComboGap
        end
    end,
})

defineFeature("M1Punish", {
    flag = "M1Punish",
    attack = function(plr, track, dist)
        if dist > CFG.AuraRange + 6 then return end
        task.spawn(function()
            local t0 = tick()
            while track.IsPlaying and tick() - t0 < 3 do task.wait(0.03) end
            if not CFG.M1Punish then return end
            local root = K.getRoot(plr.Character)
            local mine = K.getRoot()
            if root and mine then faceHorizontal(mine, root.Position) end
            for _ = 1, CFG.PunishHits do
                if not CFG.M1Punish then break end
                K.m1()
                task.wait(0.12)
            end
        end)
    end,
})

local blockReleaseAt = 0
local blocking = false
local turnedHum
local threatPos, threatUntil = nil, 0
local blockConn
local reactConn, reactChar

local blockSince = 0
local blockToken = 0
local pendingPressAt = nil
local blockCooldownUntil = 0

local function releaseBlock()
    if blocking then
        blocking = false
        K.block(false)
        if turnedHum then
            if turnedHum.Parent then turnedHum.AutoRotate = true end
            turnedHum = nil
        end
        blockCooldownUntil = tick() + (CFG.BlockRegap or 0.12)
    end
end

local blockMaxCur = nil
local holdTrack = nil
local activeAttacks = {}
K.blockSuppressUntil = 0
local startBlockAtRef
local blockFaceNow
local function markThreat(pos, seconds)
    threatPos, threatUntil = pos, tick() + seconds
end

local focusPlr, focusAt = nil, 0

local function focusRoot()
    local char = focusPlr and focusPlr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and K.getRoot(char)
    local mine = K.getRoot()
    if not root or not mine or not hum or hum.Health <= 0 then return nil end
    if (root.Position - mine.Position).Magnitude > 45 then return nil end
    return root
end

local function allowed(plr)
    if not CFG.BlockOne then return true end
    if focusPlr ~= plr and focusRoot() and tick() - focusAt < 5 then return false end
    focusPlr, focusAt = plr, tick()
    return true
end

local function faceAttacker(activeList)
    if CFG.BlockFace == false or K.bfBusy then return end
    local me, hum = myRootHum()
    if not me or not hum then return end
    local goal = (tick() < threatUntil) and threatPos or nil
    if CFG.BlockOne then
        local er = focusRoot()
        goal = er and er.Position or goal
    end
    if not goal then
        local best = math.huge
        for _, info in pairs(activeList) do
            local er = info.plr and info.plr.Character and info.plr.Character:FindFirstChild("HumanoidRootPart")
            if er then
                local d = (er.Position - me.Position).Magnitude
                if d < best then best, goal = d, er.Position end
            end
        end
    end
    if not goal then return end
    hum.AutoRotate = false
    turnedHum = hum
    faceHorizontal(me, goal)
end

local function threatBlock(pos, pressIn, hold)
    if tick() < K.blockSuppressUntil or K.bfBusy then return end
    markThreat(pos, pressIn + hold)
    local rel = tick() + pressIn + hold
    if rel > blockReleaseAt or not blocking then blockReleaseAt = rel end
    blockMaxCur = nil
    startBlockAtRef(pressIn)
end

local function scheduleBlock(track, dist, facing, er)
    local reach = CFG.ParryRange
    if CFG.PredictiveBlock and er then
        local mine = K.getRoot()
        if mine then
            local toMe = (mine.Position - er.Position)
            if toMe.Magnitude > 0.1 then
                local closing = er.AssemblyLinearVelocity:Dot(toMe.Unit)
                reach = reach + math.clamp(closing * 0.25, 0, 10)
            end
        end
    end
    if dist > reach or not facing then return nil end
    local speed = track.Speed > 0 and track.Speed or 1
    local tth = math.max(0, ((CFG.HitMoment or 0.25) - track.TimePosition) / speed)
    local comp = CFG.PingComp and (K.getPing() / 2000) or 0
    return tth, math.max(0, tth - (CFG.PerfectLead or 0.2) - comp)
end

local projCands, projConn, projAdd, ownConn = {}, nil, nil, nil
local blastConn, dashConn
local function startBlockAt(pressIn)
    if blocking then return end
    local pressAt = tick() + math.max(pressIn, blockCooldownUntil - tick())
    if pendingPressAt and pendingPressAt <= pressAt then return end
    pendingPressAt = pressAt
    blockToken = blockToken + 1
    local tk = blockToken
    task.delay(math.max(0, pressAt - tick()), function()
        if tk ~= blockToken or not CFG.AutoBlock or K.bfBusy then return end
        pendingPressAt = nil
        if tick() < K.blockSuppressUntil then return end
        if not blocking then
            blocking = true
            blockSince = tick()
            K.block(true)
            if blockFaceNow then blockFaceNow() end
        end
    end)
end

startBlockAtRef = startBlockAt
blockFaceNow = function() faceAttacker(activeAttacks) end

local HIT = {}
do
    local function m1(list, back, last)
        for i, v in ipairs(list) do
            HIT[v[1]] = {wind = v[2], fwd = (i == 4 and last) or 7.5, side = 4.42, back = back}
        end
    end
    m1({{"10469493270", 0.183}, {"10469630950", 0.15}, {"10469639222", 0.233}, {"10469643643", 0.183}}, 1.48)
    m1({{"13532562418", 0.182}, {"13532600125", 0.166}, {"13532604085", 0.216}, {"13294471966", 0.28}}, 1.46)
    m1({{"13491635433", 0.184}, {"13296577783", 0.25}, {"13295919399", 0.267}, {"13295936866", 0.297}}, 1.18, 15)
    m1({{"13370310513", 0.234}, {"13390230973", 0.184}, {"13378751717", 0.233}, {"13378708199", 0.2}}, 2.01)
    m1({{"14004222985", 0.217}, {"13997092940", 0.3}, {"14001963401", 0.317}, {"14136436157", 0.367}}, 2.5)
    m1({{"16515503507", 0.15}, {"16515520431", 0.15}, {"16515448089", 0.233}, {"16552234590", 0.183}}, 1.5)
    m1({{"15259161390", 0.234}, {"15240216931", 0.183}, {"15240176873", 0.283}, {"15162694192", 0.233}}, 1.46)
    m1({{"17889458563", 0.183}, {"17889461810", 0.15}, {"17889471098", 0.217}, {"17889290569", 0.183}}, 1.79)
    m1({{"125361499827663", 0.2}, {"105701432344953", 0.2}, {"104293439261333", 0.233}, {"114460992057353", 0.283}}, 1.48)
    m1({{"111644455066361", 0.216}, {"112778933066374", 0.2}, {"80488470577181", 0.25}, {"117726521294150", 0.283}}, 1.75, 11.84)
    m1({{"17325510002", 0.133}, {"17325513870", 0.133}, {"17325522388", 0.099}, {"17325537719", 0.167}}, 1.5)
    m1({{"123005629431309", 0.183}, {"100059874351664", 0.15}, {"104895379416342", 0.217}, {"134775406437626", 0.233}}, 1.54)
    HIT["10503381238"] = {wind = 0.35, fwd = 7.5, side = 4.42, back = 2.5}
    HIT["10479335397"] = {wind = 0.44, fwd = 30, side = 6, back = 1.5, hold = 1.1, dash = true}
    HIT["10466974800"] = {wind = 0, fwd = 10, side = 4.33, back = 1.48, hold = 2.0}
    HIT["12296882427"] = {wind = 0.45, fwd = 9, side = 4.6, back = 1.46, hold = 2.8}
    HIT["12296113986"] = {wind = 0, fwd = 9, side = 4.6, back = 1.46, hold = 1.6}
    HIT["125955606488863"] = {wind = 0.4, fwd = 11.3, side = 4.95, back = 1.46, hold = 1.3}
    for _, s in ipairs({
        {"10479335397", 50, 0.79},
        {"13380255751", 50, 0.79},
        {"10468665991", 50, 0.7},
        {"10466974800", 18, 1.29},
        {"12272894215", 12, 0.55},
        {"12296882427", 12, 0.55},
        {"12509505723", 30, 0.7},
        {"12534735382", 18, 1.29},
        {"12684390285", 50, 1.8},
        {"13294790250", 50, 0.55},
        {"13376869471", 50, 0.8},
        {"13376962659", 70, 2.5},
        {"14046756619", 50, 0.5},
        {"15290930205", 25, 1.27},
        {"15295895753", 20, 0.8},
        {"15295336270", 30, 1},
        {"16139108718", 60, 0.8},
        {"16515850153", 30, 3},
        {"16431491215", 25, 1.7},
        {"17799224866", 15, 1.25},
        {"17857788598", 17, 1.1},
        {"18179181663", 10, 0.66},
        {"77509627104305", 50, 3},
        {"131820095363270", 100, 2},
    }) do
        if not HIT[s[1]] then
            local near = s[2] <= 20
            HIT[s[1]] = {wind = 0.1, fwd = s[2], side = near and s[2] or 8, back = near and 6 or 2, hold = s[3], dash = s[2] >= 40}
        end
    end
end

local function threatens(er, info)
    local mine = K.getRoot()
    if not mine or not er then return false end
    local ahead = info.wind + (CFG.PingComp and (K.getPing() / 1000) or 0.05)
    local myAt = mine.Position + mine.AssemblyLinearVelocity * ahead
    local drift = er.AssemblyLinearVelocity * ahead
    for _, at in ipairs({mine.Position, myAt - drift}) do
        local o = er.CFrame:PointToObjectSpace(at)
        local fwd = -o.Z
        if fwd >= -info.back and fwd <= info.fwd + (CFG.BlockMargin or 1) and math.abs(o.X) <= info.side + 0.6 then
            return true
        end
    end
    return false
end

defineFeature("AutoBlock", {
    flag = "AutoBlock",
    onStart = function()
        blockConn = RS.Heartbeat:Connect(function()
            if not blocking then return end
            faceAttacker(activeAttacks)

            if holdTrack then
                local ok, playing = pcall(function() return holdTrack.IsPlaying end)
                if not ok or not playing then
                    holdTrack = nil
                    blockReleaseAt = math.min(blockReleaseAt, tick() + (CFG.BlockStopLag or 0.05))
                end
            end

            if CFG.BlockUntilEnd ~= false then
                local keep = false
                local me = K.getRoot()
                for tr, info in pairs(activeAttacks) do
                    local ok, playing = pcall(function() return tr.IsPlaying end)
                    local er = info.plr and info.plr.Character and info.plr.Character:FindFirstChild("HumanoidRootPart")
                    if not ok or not playing or not er or tick() - info.born > 6 then
                        activeAttacks[tr] = nil
                    elseif me and (er.Position - me.Position).Magnitude <= (CFG.SkillBlockRange or 60) then
                        keep = true
                    end
                end
                if keep then
                    blockReleaseAt = math.max(blockReleaseAt, tick() + 0.1)
                    blockMaxCur = CFG.BlockHardCap or 6
                end
            end
            if tick() >= blockReleaseAt or tick() - blockSince > (blockMaxCur or CFG.BlockMaxHold or 1.3) then
                holdTrack = nil
                releaseBlock()
            end
        end)

        K.setActionHandler("autoblock", function(id)
            if id == "Counter" then return end
            local pause = (id == "M1") and 0.25 or (CFG.OwnActionBlockPause or 0.5)
            K.blockSuppressUntil = tick() + pause
            blockToken = blockToken + 1
            pendingPressAt = nil
            if blocking then holdTrack = nil releaseBlock() end
        end)

        local function react(char)
            if reactConn then reactConn:Disconnect() end
            reactConn = char:GetAttributeChangedSignal("BlockReact"):Connect(function()
                if not CFG.BlockCounterM1 or not blocking or math.abs(char:GetAttribute("BlockReact") or 0) == 0 then return end
                holdTrack = nil
                releaseBlock()
                task.delay(0.03, function() if CFG.AutoBlock and CFG.BlockCounterM1 then K.m1() end end)
            end)
        end
        if LP.Character then react(LP.Character) end
        reactChar = LP.CharacterAdded:Connect(react)

        blastConn = WS.DescendantAdded:Connect(function(o)
            if CFG.BlockBlast == false or not o:IsA("Explosion") then return end
            task.defer(function()
                local mine = K.getRoot()
                if not mine then return end
                local pos = o.Position
                if (pos - mine.Position).Magnitude <= o.BlastRadius + 14 then threatBlock(pos, 0, 0.7) end
            end)
        end)

        local dashAcc = 0
        dashConn = RS.Heartbeat:Connect(function(dt)
            if CFG.BlockDash == false then return end
            dashAcc = dashAcc + dt
            if dashAcc < 0.05 then return end
            dashAcc = 0
            local mine = K.getRoot()
            if not mine then return end
            for plr, at in pairs(lastAttack) do
                if tick() - at < 1.2 then
                    local er = K.getRoot(plr.Character)
                    if er then
                        local to = mine.Position - er.Position
                        local d = to.Magnitude
                        if d > 6 and d < 70 then
                            local closing = er.AssemblyLinearVelocity:Dot(to.Unit)
                            if closing > 38 and d / closing <= 0.45 and er.CFrame.LookVector:Dot(to.Unit) > 0.4 and allowed(plr) then
                                threatBlock(er.Position, 0, d / closing + 0.35)
                            end
                        end
                    end
                end
            end
        end)

        projCands = {}
        projAdd = WS.DescendantAdded:Connect(function(o)
            if CFG.ProjectileBlock == false or not o:IsA("BasePart") then return end
            local m = o:FindFirstAncestorOfClass("Model")
            if m and m:FindFirstChildOfClass("Humanoid") then return end
            if o:FindFirstAncestor("KovynTrajeto") or o.Size.Magnitude > 60 then return end
            if #projCands < 90 then projCands[#projCands + 1] = {part = o, born = tick()} end
        end)
        local acc = 0
        projConn = RS.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.04 or #projCands == 0 then return end
            acc = 0
            local mine = K.getRoot()
            if not mine then return end
            for i = #projCands, 1, -1 do
                local c = projCands[i]
                local p = c.part
                if not p.Parent or tick() - c.born > 6 then
                    table.remove(projCands, i)
                else
                    local pos = p.Position
                    local to = mine.Position - pos
                    local d = to.Magnitude
                    local vel = p.AssemblyLinearVelocity
                    local now = tick()
                    if vel.Magnitude < 1 and c.last and now > c.at then vel = (pos - c.last) / (now - c.at) end
                    c.last, c.at = pos, now
                    if d > 3 and d < 180 then
                        local closing = vel:Dot(to.Unit)
                        if closing > 28 then
                            local ttl = d / closing
                            local miss = to:Cross(vel.Unit).Magnitude
                            if ttl <= (CFG.PerfectLead or 0.2) + 0.35 and miss <= 7 + p.Size.Magnitude / 2 then
                                threatBlock(pos, math.max(0, ttl - (CFG.PerfectLead or 0.2)), ttl + (CFG.BlockAfter or 0.3))
                            end
                        end
                    end
                end
            end
        end)
    end,
    attack = function(plr, track, dist, facing)
        if K.bfBusy or tick() < K.blockSuppressUntil then return end
        local anim = track.Animation
        local info = anim and HIT[tostring(anim.AnimationId):match("%d+") or ""]
        if info and CFG.MeasuredBlock ~= false then
            if info.wind == 0 and not info.hold then return end
            if info.hold and not info.dash and CFG.SkillBlock == false then return end
            local er = K.getRoot(plr.Character)
            if not threatens(er, info) or not allowed(plr) then return end
            local len = track.Length > 0 and track.Length / math.max(track.Speed, 0.1) or 0
            local span = math.max(info.wind + 0.1, math.min(info.hold or 1.2, len))
            blockMaxCur = info.hold and (info.hold + 0.4) or nil
            holdTrack = track
            local releaseAt = tick() + span + 0.05
            if releaseAt > blockReleaseAt or not blocking then blockReleaseAt = releaseAt end
            activeAttacks[track] = {plr = plr, born = tick()}
            startBlockAt(0)
            return
        end
        local tth, pressIn
        local okLen, len = pcall(function() return track.Length end)
        local isLong = okLen and len >= (CFG.SkillAnimMin or 0.7)

        if not isLong and dist <= (CFG.CloseHoldRange or 9) and okLen and len >= 0.3 then isLong = true end
        if CFG.BlockOne then
            local near = facing and dist <= CFG.ParryRange + 4
            local far = isLong and CFG.SkillBlock ~= false and dist <= 45 and (facing or dist < 24)
            if not (near or far) or not allowed(plr) then return end
        end
        if isLong and CFG.SkillBlock ~= false and dist <= (CFG.SkillBlockRange or 60) and (facing or dist < 24) then

            local speed = track.Speed > 0 and track.Speed or 1
            tth = math.max(0.12, (len - track.TimePosition) / speed)
            pressIn = 0.02
            blockMaxCur = CFG.SkillBlockHold or 4
            holdTrack = track
            local releaseAt = tick() + tth + (CFG.BlockStopLag or 0.05)
            if releaseAt > blockReleaseAt or not blocking then blockReleaseAt = releaseAt end
        else
            tth, pressIn = scheduleBlock(track, dist, facing, K.getRoot(plr.Character))
            if not tth and dist <= (CFG.ParryRange + 4) then

                tth, pressIn = 0.18, 0
            end
            if not tth then return end
            blockMaxCur = nil
            local releaseAt = tick() + tth + (CFG.BlockAfter or 0.3)
            if releaseAt > blockReleaseAt then blockReleaseAt = releaseAt end
        end
        activeAttacks[track] = {plr = plr, born = tick()}
        startBlockAt(pressIn)
    end,
    onStop = function()
        activeAttacks = {}
        focusPlr = nil
        if blockConn then blockConn:Disconnect() blockConn = nil end
        if projConn then projConn:Disconnect() projConn = nil end
        if blastConn then blastConn:Disconnect() blastConn = nil end
        if dashConn then dashConn:Disconnect() dashConn = nil end
        threatUntil = 0
        if projAdd then projAdd:Disconnect() projAdd = nil end
        if reactConn then reactConn:Disconnect() reactConn = nil end
        if reactChar then reactChar:Disconnect() reactChar = nil end
        projCands = {}
        K.setActionHandler("autoblock", function() end)
        blockToken = blockToken + 1
        pendingPressAt = nil
        holdTrack = nil
        releaseBlock()
        pcall(K.restoreTouchUI)
    end,
})

defineFeature("AutoParry", {
    flag = "AutoParry",
    attack = function(plr, track, dist, facing)
        if dist > CFG.ParryRange or not facing or not K.checkCooldown("parry") then return end
        K.addCooldown("parry", 0.5)
        task.delay(CFG.ParryDelay, function()
            if not CFG.AutoParry then return end
            K.block(true)
            task.wait(0.08)
            K.block(false)
        end)
    end,
})

defineFeature("AutoCounter", {
    flag = "AutoCounter",
    attack = function(plr, track, dist, facing)
        if dist > CFG.ParryRange or not facing or not K.checkCooldown("counter") then return end
        K.addCooldown("counter", 1)
        K.counter()
    end,
})

defineFeature("AutoEvade", {
    flag = "AutoEvade",
    attack = function(plr, track, dist, facing)
        if dist > CFG.ParryRange or not facing or not K.checkCooldown("evade") then return end
        K.addCooldown("evade", 0.8)
        K.dash("back")
    end,
})

local escaping = false
local escapePlatform, escapeReturn, escapeStart
K.escaping = false

local function endEscape()
    if escapePlatform then escapePlatform:Destroy() escapePlatform = nil end
    escaping = false
    K.escaping = false
    escapeReturn = nil
end

defineFeature("AutoEscape", {
    flag = "AutoEscape", interval = 0.15,
    step = function()
        local root, hum = myRootHum()
        if not escaping then
            if not root then return end
            local frac = hpFrac(hum)
            if frac < CFG.EscapePct then
                escaping = true
                K.escaping = true
                escapeStart = tick()
                escapeReturn = root.CFrame
                escapePlatform = Instance.new("Part")
                escapePlatform.Name = "KovynEscape"
                escapePlatform.Size = Vector3.new(60, 2, 60)
                escapePlatform.Anchored = true
                escapePlatform.Transparency = 0.6
                escapePlatform.Position = Vector3.new(root.Position.X, root.Position.Y + 2500, root.Position.Z)
                escapePlatform.Parent = WS
                K.safeTeleport(escapePlatform.CFrame * CFrame.new(0, 4, 0))
                K.notify("Auto Escape", "Vida baixa: fugindo para a plataforma.", 3)
            end
            return
        end
        if not root then
            endEscape()
            return
        end
        if hpFrac(hum) >= CFG.EscapeBackPct or tick() - escapeStart > 20 then
            local back = escapeReturn
            endEscape()
            if back then K.safeTeleport(back) end
        end
    end,
    onStop = function()
        if escaping and escapeReturn then K.safeTeleport(escapeReturn) end
        endEscape()
    end,
})

defineFeature("Hitbox", {
    flag = "Hitbox", interval = 0.5,
    onStart = function()
        if K.mods.reach then K.mods.reach.set("combat", true, function() return CFG.HitboxSize end) end
    end,
    step = function() end,
    onStop = function()
        if K.mods.reach then K.mods.reach.set("combat", false) end
    end,
})

local ue = {conns = {}}

local function uePlace()
    local t = ue.target
    local root = K.getRoot()
    if not root or not t or not t.root.Parent then return end
    local tr = t.root
    local pos = tr.Position - Vector3.new(0, CFG.UnderEnemyDepth, 0)
    local cf = CFrame.new(pos)
    if CFG.UnderEnemyFlat then cf = K.lyingCF(pos, tr.CFrame.LookVector) end
    root.CFrame = cf
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function ueRelease()
    local t = ue.target
    ue.target = nil
    local root, h = K.getRoot(), K.getHum()
    K.holdPose = false
    setCharNoclip(LP.Character, false)
    if h then h.AutoRotate = true end
    local cam = WS.CurrentCamera
    if cam and h and CFG.UnderEnemyCam then cam.CameraSubject = h end
    if t and root then
        local p = root.Position + Vector3.new(0, CFG.UnderEnemyDepth + 3, 0)
        root.CFrame = CFrame.new(p)
        root.AssemblyLinearVelocity = Vector3.zero
    end
end

local function ueStop()
    for _, c in ipairs(ue.conns) do c:Disconnect() end
    ue.conns = {}
    ueRelease()
    if ue.void then ue.void = false K.enableVoid() end
end

defineFeature("UnderEnemy", {
    flag = "UnderEnemy",
    onStart = function()
        ue.void = true
        ue.nextM1 = 0
        K.disableVoid()
        ue.conns = {
            RS.Stepped:Connect(function()
                if not ue.target then return end
                setCharNoclip(LP.Character, true)
                uePlace()
            end),
            RS.RenderStepped:Connect(uePlace),
        }
    end,
    step = function()
        if K.escaping then return end
        local root, h = myRootHum()
        if not root or not h then ue.target = nil return end
        local t = K.keepTarget(ue.target, CFG.UnderEnemyRange)
        if not t then
            if ue.target then ueRelease() end
            return
        end
        ue.target = t
        K.holdPose = true
        h.AutoRotate = false
        uePlace()
        local cam = WS.CurrentCamera
        if cam and CFG.UnderEnemyCam and t.hum then cam.CameraSubject = t.hum end
        if CFG.UnderEnemyM1 and tick() >= (ue.nextM1 or 0) then
            ue.nextM1 = tick() + (CFG.FarmGap or 0.24)
            K.m1()
        end
    end,
    onStop = ueStop,
})

local ugBP, ugReturn, ugVoidOff = nil, nil, false

local ugNoclipPrev, ugOcc = nil, nil
local function ugPrepare()
    local mv = K.mods.movement
    ugNoclipPrev = CFG.Noclip and true or false
    if mv and not ugNoclipPrev then mv.toggleNoclip(true) end
    ugOcc = LP.DevCameraOcclusionMode
    pcall(function() LP.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam end)
end
local function ugRestore()
    local mv = K.mods.movement
    if mv and ugNoclipPrev == false then mv.toggleNoclip(false) end
    ugNoclipPrev = nil
    if ugOcc then pcall(function() LP.DevCameraOcclusionMode = ugOcc end) ugOcc = nil end
end

defineFeature("Underground", {
    flag = "Underground",
    onStart = function()
        local root = myRootHum()
        if not root then return end
        ugPrepare()
        ugReturn = root.CFrame
        K.disableVoid()
        ugVoidOff = true
        ugBP = Instance.new("BodyPosition")
        ugBP.MaxForce = Vector3.new(1e8, 1e8, 1e8)
        ugBP.P = 20000
        ugBP.D = 1500
        ugBP.Position = root.Position - Vector3.new(0, CFG.UndergroundDepth, 0)
        ugBP.Parent = root
    end,
    step = function()
        local root = myRootHum()
        if not root or not ugBP or ugBP.Parent ~= root or not ugReturn then return end
        local baseY = ugReturn.Position.Y - CFG.UndergroundDepth
        ugBP.Position = Vector3.new(root.Position.X, baseY, root.Position.Z)
        setCharNoclip(LP.Character, true)
    end,
    onStop = function()
        if ugBP then ugBP:Destroy() ugBP = nil end
        ugRestore()
        setCharNoclip(LP.Character, false)
        local root = K.getRoot()
        if root and ugReturn then
            K.safeTeleport(CFrame.new(root.Position.X, ugReturn.Position.Y + 3, root.Position.Z))
        end
        if ugVoidOff then
            ugVoidOff = false
            K.enableVoid()
        end
        ugReturn = nil
    end,
})

local killTarget
local killNext = 0

local rotIdx, rotNext = 0, 0
function K.rotateSkill()
    if CFG.FarmUseSkills == false or tick() < rotNext then return false end
    rotIdx = rotIdx % 4 + 1
    rotNext = tick() + (CFG.FarmSkillGap or 1.6)
    pcall(K.skill, rotIdx)
    return true
end

defineFeature("AutoKill", {
    flag = "AutoKill", interval = 0.1,
    onStart = function() killTarget = nil killNext = 0 end,
    step = function()
        if K.escaping then return end
        local root = myRootHum()
        if not root then return end
        if killTarget and (not killTarget.Parent or not K.isAlive(killTarget.Character)) then killTarget = nil end
        if not killTarget then
            local best
            for _, e in ipairs(K.getEnemiesInRange(CFG.KillRange)) do
                if not hasForceField(e.char) then
                    if CFG.KillLowestHp then
                        if not best or e.hum.Health < best.hum.Health then best = e end
                    elseif not best then
                        best = e
                    end
                end
            end
            killTarget = best and best.player or nil
            if not killTarget then K.setStatus("Auto Kill: sem alvo") return end
        end
        local tRoot = K.getRoot(killTarget.Character)
        local tHum = K.getHum(killTarget.Character)
        if not tRoot or not tHum then killTarget = nil return end
        local dist = (tRoot.Position - root.Position).Magnitude
        if dist > CFG.KillBehind + 2.5 then
            K.safeTeleport(CFrame.lookAt((tRoot.CFrame * CFrame.new(0, 0, CFG.KillBehind)).Position, tRoot.Position))
        else
            faceHorizontal(root, tRoot.Position)
        end
        K.setStatus(string.format("Auto Kill: %s (%d%%)", killTarget.Name, math.floor(hpFrac(tHum) * 100)))
        if tick() >= killNext then
            K.m1()
            killNext = tick() + CFG.ComboGap
        end
        K.rotateSkill()
    end,
    onStop = function()
        killTarget = nil
        K.setStatus("")
    end,
})

defineFeature("AutoUlt", {
    flag = "AutoUlt", interval = 0.5,
    step = function()
        if not K.checkCooldown("ult") then return end
        if not K.closestEnemy(CFG.AutoUltRange) then return end
        K.addCooldown("ult", 3)
        K.ult()
    end,
})

local espObjs = {}

local function destroyEsp(char)
    local o = espObjs[char]
    if not o then return end
    if o.gui then o.gui:Destroy() end
    if o.hl then o.hl:Destroy() end
    espObjs[char] = nil
end

defineFeature("ESP", {
    flag = "ESP", interval = 0.1,
    attack = function() end,
    step = function()
        local seen = {}
        for _, e in ipairs(K.getEnemiesInRange(CFG.ESPRange)) do
            local char = e.char
            seen[char] = true
            local o = espObjs[char]
            if not o or not o.gui.Parent then
                destroyEsp(char)
                local gui = Instance.new("BillboardGui")
                gui.Name = "KovynESP"
                gui.Size = UDim2.fromOffset(190, 44)
                gui.StudsOffset = Vector3.new(0, 3.6, 0)
                gui.AlwaysOnTop = true
                gui.Adornee = e.root
                gui.Parent = K.getGuiParent()
                local label = K.createLabel(gui, {
                    Size = UDim2.fromScale(1, 1), TextSize = 13,
                    Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.4,
                })
                local hl = Instance.new("Highlight")
                hl.Name = "KovynESPHighlight"
                hl.FillTransparency = 0.8
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Adornee = char
                hl.Parent = char
                o = {gui = gui, label = label, hl = hl}
                espObjs[char] = o
            end
            local frac = K.clamp(hpFrac(e.hum), 0, 1)
            local attacking = tick() - (lastAttack[e.player] or 0) < 0.6
            local color = attacking and Color3.fromRGB(255, 40, 40)
                or Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(80, 255, 120), frac)
            local deaths = (CFG.F_DeathESP ~= false and K.Deaths and e.player and K.Deaths[e.player.Name]) or nil
            o.label.Text = string.format("%s  %d%%  %dm", e.player.Name, math.floor(frac * 100), math.floor(e.dist))
                .. (CFG.F_DeathESP ~= false and e.player and ("\nMortes: " .. tostring(deaths or 0)) or "")
            o.label.TextColor3 = color
            o.hl.FillColor = color
            o.hl.OutlineColor = color
        end
        for char in pairs(espObjs) do
            if not seen[char] then destroyEsp(char) end
        end
    end,
    onStop = function()
        for char in pairs(espObjs) do destroyEsp(char) end
    end,
})

local TRASH_WORDS = {"trash", "garbage", "dumpster", "rubbish", "lixeira"}

local function inAnyCharacter(inst)
    local cur = inst
    while cur and cur ~= WS do
        if cur:IsA("Model") and Players:GetPlayerFromCharacter(cur) then return true end
        cur = cur.Parent
    end
    return false
end

local function matchesTrash(inst)
    local n = inst.Name
    if K.TRASH.name and not K.TRASH.nameMissed then return n == K.TRASH.name end
    local l = n:lower()
    for _, w in ipairs(TRASH_WORDS) do
        if l:find(w, 1, true) then return true end
    end
    return false
end

local trashCache = {t = -100, list = {}}

local function refreshTrash(force)
    if not force and tick() - trashCache.t < 6 then return trashCache.list end
    local list, counted = {}, {}
    local n = 0
    for _, d in ipairs(WS:GetDescendants()) do
        n = n + 1
        if n % 3000 == 0 then task.wait() end
        if (d:IsA("Model") or d:IsA("BasePart")) and matchesTrash(d) and not inAnyCharacter(d) then
            local skip = false
            local a = d.Parent
            while a and a ~= WS do
                if counted[a] then skip = true break end
                a = a.Parent
            end
            if not skip then
                counted[d] = true
                table.insert(list, d)
            end
        end
    end

    if #list == 0 and K.TRASH.name and not K.TRASH.nameMissed then
        K.TRASH.nameMissed = true
        trashCache = {t = tick(), list = list}
        return refreshTrash(true)
    end
    trashCache = {t = tick(), list = list}
    return list
end

local function canPosition(can)
    if can:IsA("Model") then
        local ok, cf = pcall(function() return can:GetPivot() end)
        if ok then return cf.Position end
    elseif can:IsA("BasePart") then
        return can.Position
    end
    return nil
end

function S.findTrashcans(force)
    return refreshTrash(force)
end

function S.trashCount()
    return #refreshTrash(true)
end

function S.trashCandidates()
    local root = K.getRoot()
    if not root then return {} end
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    local parts = WS:GetPartBoundsInRadius(root.Position, 16, params)
    local best = {}
    for _, p in ipairs(parts) do
        if p.Size.Magnitude <= 25 and p ~= WS.Terrain and not inAnyCharacter(p) then
            local obj = p
            local m = p:FindFirstAncestorOfClass("Model")
            if m and not Players:GetPlayerFromCharacter(m) and m:GetExtentsSize().Magnitude <= 25 then obj = m end
            local d = (p.Position - root.Position).Magnitude
            local cur = best[obj.Name]
            if not cur or d < cur.dist then best[obj.Name] = {name = obj.Name, dist = d, class = obj.ClassName} end
        end
    end
    local list = {}
    for _, v in pairs(best) do table.insert(list, v) end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

function S.useTrashName(name)
    if type(name) ~= "string" or name == "" then return 0 end
    K.TRASH.name = name
    K.saveConfig()
    return S.trashCount()
end

function S.clearTrashName()
    K.TRASH.name = nil
    K.saveConfig()
    trashCache = {t = -100, list = {}}
end

local function holdingTrash()
    local char = LP.Character
    if not char then return false end
    for _, d in ipairs(char:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Tool")) and matchesTrash(d) then return true end
    end
    return false
end

local trashRun = 0
local trashTarget
local trashHeld = false
local trashKills = 0
local trashBlacklist = {}
local trashWarned = false

local trashThrows, trashHits, trashTargets, trashStart = 0, 0, 0, os.clock()
function S.getTrashKills() return trashKills end
function S.getTrashStats()
    return {kills = trashKills, throws = trashThrows, hits = trashHits, targets = trashTargets,
        seconds = os.clock() - trashStart, target = trashTarget and trashTarget.Name or nil}
end
function S.resetTrashStats()
    trashKills, trashThrows, trashHits, trashTargets, trashStart = 0, 0, 0, 0, os.clock()
end

local function pickTrashTarget()
    local best, bestFrac
    for _, e in ipairs(K.getEnemiesInRange(nil)) do
        local f = hpFrac(e.hum)
        if not hasForceField(e.char) and (CFG.TrashAny or f < CFG.TrashHpPct) then
            if not bestFrac or f < bestFrac then best, bestFrac = e.player, f end
        end
    end
    return best
end

local function nearestFreeCan(fromPos)
    local best, bestDist
    for _, can in ipairs(refreshTrash(false)) do
        if can.Parent and (trashBlacklist[can] or 0) < tick() then
            local pos = canPosition(can)
            if pos then
                local d = (pos - fromPos).Magnitude
                if not bestDist or d < bestDist then best, bestDist = can, d end
            end
        end
    end
    return best
end

local throwPlan = {1, 2, 3, 4}
local throwIdx = 1

local function throwShape(n)
    local base = math.clamp(CFG.TrashBehind or 6, 3, 12)
    if n == 2 then return math.max(base - 3, 2.5), 0 end
    if n == 3 then return math.min(base + 3, 13), 0 end
    if n == 4 then return math.max(base - 2, 3), 1.6 end
    return base, 0
end

local function trashCycle(token)
    local root = K.getRoot()
    if not K.isAlive(LP.Character) or not root then
        K.setStatus("Trashcan: aguardando respawn")
        task.wait(0.5)
        return
    end
    if K.escaping then task.wait(0.3) return end

    if trashTarget then
        local ch = trashTarget.Character
        local hm = ch and K.getHum(ch)
        if not trashTarget.Parent then
            trashTarget = nil
        elseif hm and hm.Health <= 0 then
            trashKills = trashKills + 1
            K.notify("Auto Trashcan", "Alvo eliminado (" .. trashKills .. "). Procurando outro...", 3)
            trashTarget = nil
            task.wait(0.8)
            return
        elseif not hm or not K.getRoot(ch) then
            trashTarget = nil
        end
    end
    if not trashTarget then
        trashTarget = pickTrashTarget()
        if trashTarget then trashTargets = trashTargets + 1 end
        if not trashTarget then
            K.setStatus(string.format("Trashcan: ninguém abaixo de %d%% de vida", math.floor(CFG.TrashHpPct * 100)))
            task.wait(0.4)
            return
        end
    end
    local tChar = trashTarget.Character
    local tRoot, tHum = K.getRoot(tChar), K.getHum(tChar)
    if not tRoot or not tHum then trashTarget = nil return end

    if not (trashHeld or holdingTrash()) then
        local can = nearestFreeCan(root.Position)
        if not can then
            K.setStatus("Trashcan: nenhuma lixeira encontrada (registre uma na aba Trashcan)")
            if not trashWarned then
                trashWarned = true
                K.notify("Auto Trashcan", "Nenhuma lixeira encontrada. Fique perto de uma e registre na aba Trashcan.", 7)
            end
            task.wait(1)
            return
        end
        local cpos = canPosition(can)
        local stand = cpos + Vector3.new(2.5, 1.5, 0)
        K.setStatus(string.format("Trashcan: pegando lixeira (alvo %s %d%%)", trashTarget.Name, math.floor(hpFrac(tHum) * 100)))
        K.safeTeleport(CFrame.lookAt(stand, Vector3.new(cpos.X, stand.Y, cpos.Z)))
        task.wait(0.12)
        local got = false
        for i = 1, 4 do
            if token ~= trashRun or not CFG.AutoTrash then return end
            K.m1()
            task.wait(CFG.TrashPunchGap)
            local gone = (not can.Parent) or (canPosition(can) and (canPosition(can) - cpos).Magnitude > 6)
            if holdingTrash() or gone or (CFG.TrashAssumeHold and i >= 2) then
                got = true
                break
            end
        end
        if got then
            trashHeld = true
            trashBlacklist[can] = tick() + 30
        else
            trashBlacklist[can] = tick() + 15
            K.setStatus("Trashcan: não consegui confirmar que peguei; tentando outra")
        end
        return
    end

    K.setStatus(string.format("Trashcan: jogando em %s (%d%%) | kills %d", trashTarget.Name, math.floor(hpFrac(tHum) * 100), trashKills))
    local cam = WS.CurrentCamera
    local hpBefore = hpFrac(tHum)
    local t0 = os.clock()
    local fired = false

    local ping = math.clamp(K.getPing() / 1000, 0.02, 0.5)
    local settle = math.max(CFG.TrashSettle or 0.14, ping * 1.4 + 0.08)
    local release = math.max(CFG.TrashHold or 0.65, 0.3) + ping
    local dist, lift = throwShape(throwPlan[throwIdx])
    while true do
        if token ~= trashRun or not CFG.AutoTrash then K.aimOverride = nil K.blinking = false return end
        local r = K.getRoot()
        tRoot = K.getRoot(tChar)
        if not r or not tRoot or tHum.Health <= 0 then break end
        local elapsed = os.clock() - t0
        if fired and elapsed >= settle + release then break end
        local aimPos, vel = K.predict(tRoot, CFG.TrashLead or 0.12)
        local flat = Vector3.new(vel.X, 0, vel.Z)
        if flat.Magnitude < 6 then
            local look = tRoot.CFrame.LookVector
            flat = Vector3.new(look.X, 0, look.Z)
        end
        if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
        local from = aimPos - flat.Unit * dist + Vector3.new(0, lift, 0)
        K.blinking = true
        r.CFrame = CFrame.lookAt(from, Vector3.new(aimPos.X, from.Y, aimPos.Z))
        r.AssemblyLinearVelocity = Vector3.zero
        if cam then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aimPos) end
        K.aimOverride = aimPos
        if not fired and elapsed >= settle then
            fired = true
            K.m1()
            trashThrows = trashThrows + 1
            trashHeld = false
        end
        RS.Heartbeat:Wait()
    end
    K.aimOverride = nil
    K.blinking = false
    task.wait(CFG.TrashThrowGap)
    local hm2 = K.getHum(tChar)
    if hm2 and hpFrac(hm2) < hpBefore - 0.001 then
        trashHits = trashHits + 1
    elseif fired then
        throwIdx = throwIdx % #throwPlan + 1
    end
end

defineFeature("AutoTrash", {
    flag = "AutoTrash",
    onStart = function()
        trashRun = trashRun + 1
        local token = trashRun
        trashTarget, trashHeld, trashWarned = nil, false, false
        trashStart = trashStart or os.clock()
        task.spawn(function()
            while CFG.AutoTrash and token == trashRun do
                local ok, err = pcall(trashCycle, token)
                if not ok then
                    K.debugPrint("trash", err)
                    task.wait(0.5)
                end
                task.wait(0.03)
            end
        end)
    end,
    onStop = function()
        trashRun = trashRun + 1
        trashTarget, trashHeld = nil, false
        K.setStatus("")
    end,
})

defineFeature("AntiStun", {
    flag = "AntiStun",
    onStart = function() K.stunGuard("combat", true) end,
    onStop = function() K.stunGuard("combat", false) end,
})

local strafeAngle = 0
defineFeature("OrbitStrafe", {
    flag = "OrbitStrafe",
    step = function(dt)
        local root = K.getRoot()
        local e = root and K.closestEnemy(CFG.StrafeRange or 40)
        if not root or not e then return end
        strafeAngle = strafeAngle + dt * (CFG.StrafeSpeed or 2.5)
        local c = e.root.Position
        local r = CFG.StrafeRadius or 7
        local pos = Vector3.new(c.X + math.cos(strafeAngle) * r, root.Position.Y, c.Z + math.sin(strafeAngle) * r)
        root.CFrame = CFrame.lookAt(pos, Vector3.new(c.X, pos.Y, c.Z))
        root.AssemblyLinearVelocity = Vector3.zero
    end,
})

defineFeature("TPBehind", {
    flag = "TPBehind",
    interval = 0.1,
    step = function()
        local root = K.getRoot()
        local e = root and K.closestEnemy(CFG.TPBehindRange or 60)
        if not root or not e then return end
        local look = e.root.CFrame.LookVector
        local pos = e.root.Position - Vector3.new(look.X, 0, look.Z).Unit * (CFG.TPBehindDist or 3)
        pos = Vector3.new(pos.X, e.root.Position.Y, pos.Z)
        root.CFrame = CFrame.lookAt(pos, Vector3.new(e.root.Position.X, pos.Y, e.root.Position.Z))
        root.AssemblyLinearVelocity = Vector3.zero
        task.wait(CFG.TPBehindGap or 1.2)
    end,
})

defineFeature("Magnet", {
    flag = "Magnet",
    step = function()
        local root = K.getRoot()
        local e = root and K.closestEnemy(CFG.MagnetRange or 80)
        if not root or not e then return end
        local look = e.root.CFrame.LookVector
        local pos = e.root.Position - Vector3.new(look.X, 0, look.Z).Unit * (CFG.MagnetDist or 3.5)
        pos = Vector3.new(pos.X, e.root.Position.Y, pos.Z)
        root.CFrame = CFrame.lookAt(pos, Vector3.new(e.root.Position.X, pos.Y, e.root.Position.Z))
        root.AssemblyLinearVelocity = Vector3.zero
    end,
})

defineFeature("TopLay", {
    flag = "TopLay",
    onStart = function() K.disableVoid() end,
    onStop = function() K.enableVoid() end,
    step = function()
        local root = K.getRoot()
        local e = root and K.closestEnemy(CFG.TopRange or 80)
        if not root or not e then return end
        local head = e.char:FindFirstChild("Head")
        local hp = head and head.Position or (e.root.Position + Vector3.new(0, 1.5, 0))
        local above = hp + Vector3.new(0, CFG.TopHeight or 3.2, 0)

        local yaw = CFrame.lookAt(above, Vector3.new(hp.X, above.Y, hp.Z) + Vector3.new(0.001, 0, 0))
        root.CFrame = yaw * CFrame.Angles(-math.pi / 2, 0, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end,
})

local bfLast = 0
defineFeature("AutoBlackFlash", {
    flag = "AutoBlackFlash",
    onStart = function()
        K.setActionHandler("blackflash", function(id)
            K.blockSuppressUntil = math.max(K.blockSuppressUntil or 0, tick() + ((id == "M1") and 0.6 or 0.9))
        end)
    end,
    attack = function(plr, track, dist, facing)
        if K.bfBusy or tick() - bfLast < (CFG.BFCooldown or 4) then return end

        if tick() < K.blockSuppressUntil or (K.actionBusy and K.actionBusy()) then return end
        local okLen, len = pcall(function() return track.Length end)
        if okLen and len >= (CFG.SkillAnimMin or 0.7) then return end
        local er = K.getRoot(plr.Character)
        local tth, pressIn = scheduleBlock(track, dist, facing, er)
        if not tth and dist <= 10 then tth, pressIn = 0.2, 0 end
        if not tth or not er then return end
        K.bfBusy = true
        bfLast = tick()
        K.setStatus("Black Flash: perfect block em " .. plr.Name)
        task.spawn(function()
            local ok, err = pcall(function()
                task.wait(pressIn)
                if not CFG.AutoBlackFlash or tick() < K.blockSuppressUntil then return end
                K.block(true)
                task.wait((tth - pressIn) + (CFG.BFAfterHit or 0.12))
                K.block(false)
                local mine = K.getRoot()
                local h = K.getHum()
                if not mine or not h or h.Health <= 0 then return end
                for _ = 1, 2 do
                    mine = K.getRoot()
                    er = K.getRoot(plr.Character)
                    if not mine or not er or not CFG.AutoBlackFlash then return end

                    if (mine.Position - er.Position).Magnitude > 9 then return end
                    faceHorizontal(mine, er.Position)
                    K.m1()
                    task.wait(CFG.BFGap or 0.3)
                end
            end)
            if not ok then K.log("blackflash: " .. tostring(err)) end
            K.bfBusy = false
            K.setStatus("")
        end)
    end,
    onStop = function()
        K.setActionHandler("blackflash", function() end)
        if K.bfBusy then K.block(false) end
        K.bfBusy = false
    end,
})

local rcLast = 0
defineFeature("AutoRagdollCancel", {
    flag = "AutoRagdollCancel",
    step = function()
        local root, h = K.getRoot(), K.getHum()
        if not root or not h or h.Health <= 0 or tick() - rcLast < 1.2 then return end
        local st = h:GetState()
        local down = h.PlatformStand or st == Enum.HumanoidStateType.Ragdoll
            or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics
        if not down then return end
        local vy = root.AssemblyLinearVelocity.Y
        if vy > -8 then return end
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = {LP.Character}
        params.FilterType = Enum.RaycastFilterType.Exclude
        local hit = WS:Raycast(root.Position, Vector3.new(0, -60, 0), params)
        if not hit then return end
        local t = (root.Position.Y - hit.Position.Y - 2.5) / -vy
        if t <= (CFG.RagdollLead or 0.12) then
            rcLast = tick()
            K.dash("fwd")
        end
    end,
})

local skillCd = {0, 0, 0, 0}
local skillIdx = 0
local function fireNextSkill(range)
    local root = K.getRoot()
    local e = root and K.closestEnemy(range)
    if not root or not e then return false end
    for _ = 1, 4 do
        skillIdx = skillIdx % 4 + 1
        if CFG["AutoSkill" .. skillIdx] and tick() >= skillCd[skillIdx] then
            faceHorizontal(root, e.root.Position)
            K.skill(skillIdx)
            skillCd[skillIdx] = tick() + (CFG.SkillGap or 3)
            return true
        end
    end
    return false
end

defineFeature("AutoSkills", {
    flag = "AutoSkills",
    interval = 0.25,
    step = function()
        if K.escaping then return end
        fireNextSkill(CFG.SkillRange or 25)
    end,
})

local farmTarget, farmLastHp
local farmKills, farmSwings, farmHits, farmTargets, farmStart = 0, 0, 0, 0, os.clock()
local farmNextM1 = 0
local farmNextSkill = 0

function S.getFarmStats()
    return {kills = farmKills, throws = farmSwings, hits = farmHits, targets = farmTargets,
        seconds = os.clock() - farmStart, target = farmTarget and farmTarget.player.Name or nil}
end
function S.resetFarmStats()
    farmKills, farmSwings, farmHits, farmTargets, farmStart = 0, 0, 0, 0, os.clock()
end

local function pickFarmTarget()
    local best, bestScore
    for _, e in ipairs(K.getEnemiesInRange(CFG.FarmRange or 400)) do
        local ok = (e.dummy and CFG.FarmDummies) or ((not e.dummy) and CFG.FarmPlayers)
        local wanted = (CFG.FarmName or ""):lower()
        if wanted ~= "" then
            local nm = tostring(e.player.Name):lower()
            local dn = tostring(e.player.DisplayName or ""):lower()
            ok = ok and (nm:find(wanted, 1, true) or dn:find(wanted, 1, true)) and true or false
        end
        if ok and e.hum and e.hum.Health > 0 and not e.char:FindFirstChildOfClass("ForceField") then
            local score = e.dist
            if CFG.FarmLowest and e.hum.MaxHealth > 0 then
                score = (e.hum.Health / e.hum.MaxHealth) * 1000 + e.dist * 0.01
            end
            if not bestScore or score < bestScore then best, bestScore = e, score end
        end
    end
    return best
end

local farm = {angle = 0, evadeUntil = 0, idleSince = nil, camOn = false}

local function farmUnder(tr, depth)
    local pos = K.predict(tr) - Vector3.new(0, depth, 0)
    return K.lyingCF(pos, tr.CFrame.LookVector)
end

local function farmCamBack()
    if not farm.camOn then return end
    farm.camOn = false
    local cam, h = WS.CurrentCamera, K.getHum()
    if cam and h then cam.CameraSubject = h end
end

local function farmOrbit(tr)
    local root = K.getRoot()
    if not root then return end
    local r = CFG.FarmRadius or 4
    local c, v = K.predict(tr)
    if Vector3.new(v.X, 0, v.Z).Magnitude > 30 then
        local dir = Vector3.new(v.X, 0, v.Z).Unit
        local pos = c - dir * 1.2
        root.CFrame = CFrame.lookAt(pos, pos + dir)
        root.AssemblyLinearVelocity = Vector3.zero
        return
    end
    local pos = Vector3.new(c.X + math.cos(farm.angle) * r, c.Y, c.Z + math.sin(farm.angle) * r)
    root.CFrame = CFrame.lookAt(pos, Vector3.new(c.X, pos.Y, c.Z))
    root.AssemblyLinearVelocity = Vector3.zero
end

local function farmPlace(dt)
    local root = K.getRoot()
    local tr = farmTarget and K.getRoot(farmTarget.char)
    if not root or not tr then return end
    local evading = tick() < farm.evadeUntil
    if CFG.FarmMode == "piscada" then
        local home = root.CFrame
        root.CFrame = farmUnder(tr, 8)
        RS.Stepped:Wait()
        if root.Parent then
            root.CFrame = home
            root.AssemblyLinearVelocity = Vector3.zero
        end
        return
    end
    if CFG.FarmMode == "embaixo" or evading then
        root.CFrame = farmUnder(tr, 5)
        root.AssemblyLinearVelocity = Vector3.zero
        return
    end
    farm.angle = (farm.angle + dt * (CFG.FarmSpin or 18)) % (math.pi * 2)
    farmOrbit(tr)
end

local function farmHop()
    local mv = K.mods.movement
    if not mv or not mv.serverHop then return end
    local q = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    if q and K.BASE_URL then
        pcall(q, 'loadstring(game:HttpGet("' .. K.BASE_URL .. 'loader.lua"))()')
    end
    mv.serverHop("cheio")
end

defineFeature("AutoFarm", {
    flag = "AutoFarm",
    onStart = function()
        farmTarget, farmLastHp = nil, nil
        farm.angle, farm.evadeUntil, farm.idleSince = 0, 0, nil
        K.disableVoid()
        farm.void = true
        if farm.follow then farm.follow:Disconnect() end
        farm.follow = RS.Heartbeat:Connect(function(dt)
            local r = K.getRoot()
            if r and not r.Anchored and CFG.AutoFarm and CFG.FarmMode ~= "piscada" and not K.escaping and farmTarget then farmPlace(dt) end
        end)
    end,
    attack = function(plr, _, dist)
        if CFG.FarmEvade and farmTarget and dist <= 14 then farm.evadeUntil = tick() + 0.6 end
    end,
    step = function(dt)
        if K.escaping then return end
        local root = K.getRoot()
        if not root or not K.isAlive(LP.Character) then return end
        if farmTarget then
            local hm = farmTarget.hum
            local tr = K.getRoot(farmTarget.char)
            if not farmTarget.char.Parent or not hm or hm.Health <= 0 or not tr
                or tr.Position.Y < K.realVoidHeight() + 40 then
                if hm and hm.Health <= 0 then farmKills = farmKills + 1 end
                farmTarget = nil
            end
        end
        if not farmTarget then
            farmTarget = pickFarmTarget()
            if not farmTarget then
                farmCamBack()
                K.setStatus("Farm: sem alvo")
                farm.idleSince = farm.idleSince or tick()
                if CFG.FarmHop and tick() - farm.idleSince >= (CFG.FarmHopSecs or 60) then
                    farm.idleSince = tick() + 120
                    farmHop()
                end
                return
            end
            farmTargets = farmTargets + 1
            farmLastHp = farmTarget.hum.Health
        end
        farm.idleSince = nil
        local cam = WS.CurrentCamera
        if cam and CFG.FarmCam then cam.CameraSubject = farmTarget.hum farm.camOn = true end
        K.setStatus(string.format("Farm: %s (%d%%) | kills %d", farmTarget.player.Name,
            math.floor(100 * farmTarget.hum.Health / math.max(farmTarget.hum.MaxHealth, 1)), farmKills))
        local hp = farmTarget.hum.Health
        if farmLastHp and hp < farmLastHp - 0.01 then farmHits = farmHits + 1 end
        farmLastHp = hp
        if tick() >= farmNextM1 then
            farmNextM1 = tick() + (CFG.FarmGap or 0.24)
            K.m1()
            farmSwings = farmSwings + 1
        end
        if CFG.FarmSkills and tick() >= farmNextSkill then
            farmNextSkill = tick() + 0.5
            K.rotateSkill()
        end
        farmPlace(CFG.FarmMode == "piscada" and dt or 0)
    end,
    onStop = function()
        if farm.follow then farm.follow:Disconnect() farm.follow = nil end
        farmTarget = nil
        farmCamBack()
        if farm.void then farm.void = false K.enableVoid() end
        K.setStatus("")
    end,
})

local CHAR_PROFILES = {
    garou = {label = "Garou", slots = {2, 3},
        kw = {"flowing water", "whirlwind", "hunter's grasp", "hunters grasp", "prey's peril", "raging fist", "angry bomb", "water stream"},
        grab = {"whirlwind", "grasp", "raging"}},
    atomic = {label = "Atomic Samurai", slots = {2},
        kw = {"atomic slash", "sunrise slash", "fencing stance", "focus slash", "atmos", "quick slice", "sun blade"},
        grab = {"atomic slash", "atmos"}},
    tatsumaki = {label = "Tatsumaki", slots = {1, 2, 4},
        kw = {"psychic crush", "telekinesis", "psychic storm", "gravity core"},
        grab = {"crush", "telekinesis", "gravity"}},
}
S.CHAR_PROFILES = CHAR_PROFILES

local function toolNames()
    local out = {}
    for _, holder in ipairs({LP:FindFirstChildOfClass("Backpack"), LP.Character}) do
        if holder then
            for _, t in ipairs(holder:GetChildren()) do
                if t:IsA("Tool") then table.insert(out, {tool = t, name = t.Name:lower()}) end
            end
        end
    end
    return out
end

function S.detectCharacter()
    local names = toolNames()
    local best, bestScore
    for id, p in pairs(CHAR_PROFILES) do
        local score = 0
        for _, e in ipairs(names) do
            for _, k in ipairs(p.kw) do
                if e.name:find(k, 1, true) then score = score + 1 break end
            end
        end
        if score > 0 and (not bestScore or score > bestScore) then best, bestScore = id, score end
    end
    return best, best and CHAR_PROFILES[best].label or nil
end

local function activeProfile()
    local id = CFG.VoidChar
    if not id or id == "auto" then id = S.detectCharacter() end
    return id and CHAR_PROFILES[id], id
end

local vtBusy = false
local vtHandlers = {}
local vtLast = 0

function S.voidTrapNow()
    if vtBusy then return false end
    local root = K.getRoot()
    local hum = K.getHum()
    if not root or not hum or hum.Health <= 0 then return false end
    vtBusy = true
    K.voidTrapActive = true
    local origin = root.CFrame
    local victimInfo = K.closestEnemy(40)
    local victim = victimInfo and victimInfo.root
    local y = WS.FallenPartsDestroyHeight + (CFG.VoidMargin or 25)
    K.setStatus("Void Trap: indo para o void" .. (victimInfo and (" com " .. victimInfo.player.Name) or ""))
    task.spawn(function()
        local ok, err = pcall(function()
            local vpos = Vector3.new(origin.X, y, origin.Z)
            local rot = origin - origin.Position
            local t0 = os.clock()
            local grabbed = false
            local maxHold = CFG.VoidHold or 4
            local graceUntil = t0 + (CFG.VoidGrab or 1.2)
            while os.clock() - t0 < maxHold and vtBusy do
                local r = K.getRoot()
                local h = K.getHum()
                if not r or not h or h.Health <= 0 then break end
                r.CFrame = CFrame.new(vpos) * rot
                r.AssemblyLinearVelocity = Vector3.zero
                if victim and victim.Parent then
                    local d = (victim.Position - r.Position).Magnitude
                    if d < 20 then grabbed = true end
                    if grabbed and (d > 28 or victim.Position.Y < r.Position.Y - 8) then break end
                    if not grabbed and os.clock() > graceUntil then break end
                else
                    if os.clock() > graceUntil then break end
                end
                task.wait()
            end
            task.wait(CFG.VoidReturnDelay or 0.1)
            local r = K.getRoot()
            if r then
                r.AssemblyLinearVelocity = Vector3.zero
                r.CFrame = origin
            end
        end)
        if not ok then K.log("voidTrap: " .. tostring(err)) end
        vtBusy = false
        K.voidTrapActive = false
        K.setStatus("")
    end)
    return true
end

local function triggerVoid(why)
    if not CFG.VoidTrap or vtBusy or tick() - vtLast < 1.2 then return end
    vtLast = tick()
    task.delay(CFG.VoidDelay or 0.35, function()
        if CFG.VoidTrap then S.voidTrapNow() end
    end)
    K.debugPrint("voidTrap", why)
end

local function slotIsGrab(n)

    local manual = false
    for i = 1, 4 do if CFG["VoidSkill" .. i] == true then manual = true end end
    if manual then return CFG["VoidSkill" .. tostring(n)] == true end
    local p = activeProfile()
    if p then
        for _, s in ipairs(p.slots) do
            if s == n then return true end
        end
    end
    return false
end

local function toolIsGrab(name)
    name = name:lower()
    local p = activeProfile()
    if p then
        for _, k in ipairs(p.grab) do
            if name:find(k, 1, true) then return true end
        end
    end
    return false
end

local keyMap = {[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4}

function S.startVoidTrap()
    S.stopVoidTrap()
    CFG.VoidTrap = true

    K.watchSkills(true)
    local h1 = function(id, n)
        if slotIsGrab(n) then triggerVoid("skill " .. n) end
    end
    K.on("SKILL_USED", h1)
    table.insert(vtHandlers, function() K.off("SKILL_USED", h1) end)

    local KEYN = {[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4}
    local h2 = function(args)
        local a = args and args[1]
        if type(a) ~= "table" then return end
        local n = a.Key and KEYN[a.Key]
        if not n and typeof(a.Tool) == "Instance" then
            local nm = a.Tool.Name
            for i = 1, 4 do
                local t = K.toolByHotbar(i)
                if t and t.Name == nm then n = i break end
            end
            if not n and toolIsGrab(nm) then triggerVoid("tool " .. nm) return end
        end
        if n and slotIsGrab(n) then triggerVoid("remote " .. n) end
    end
    K.on("REMOTE_OUT", h2)
    table.insert(vtHandlers, function() K.off("REMOTE_OUT", h2) end)

    local toolConns = {}
    local function hookTool(t)
        if not t:IsA("Tool") or toolConns[t] then return end
        local c1 = t.Activated:Connect(function() if toolIsGrab(t.Name) then triggerVoid("tool " .. t.Name) end end)
        local c2 = t.Equipped:Connect(function() if toolIsGrab(t.Name) then triggerVoid("equip " .. t.Name) end end)
        toolConns[t] = {c1, c2}
    end
    local function hookHolder(holder)
        if not holder then return end
        for _, t in ipairs(holder:GetChildren()) do hookTool(t) end
        local c = holder.ChildAdded:Connect(hookTool)
        table.insert(vtHandlers, function() c:Disconnect() end)
    end
    hookHolder(LP:FindFirstChildOfClass("Backpack"))
    hookHolder(LP.Character)
    local cc = LP.CharacterAdded:Connect(function(ch) task.wait(1) hookHolder(ch) hookHolder(LP:FindFirstChildOfClass("Backpack")) end)
    table.insert(vtHandlers, function() cc:Disconnect() end)
    table.insert(vtHandlers, function()
        for _, list in pairs(toolConns) do for _, c in ipairs(list) do c:Disconnect() end end
    end)

    local ic = UIS.InputBegan:Connect(function(input)
        local n = keyMap[input.KeyCode]
        if n and slotIsGrab(n) then triggerVoid("tecla " .. n) end
    end)
    table.insert(vtHandlers, function() ic:Disconnect() end)
    local p, id = activeProfile()
    K.notify("Void Trap", p and ("Personagem: " .. p.label .. " - dispara nos golpes " .. table.concat(p.slots, ", ") .. ".")
        or "Personagem não identificado: marque os golpes manualmente ou escolha o personagem.", 6)
end

function S.stopVoidTrap()
    CFG.VoidTrap = false
    vtBusy = false
    for _, f in ipairs(vtHandlers) do pcall(f) end
    vtHandlers = {}
end

function S.stopAll()
    S.stopVoidTrap()
    for _, f in pairs(features) do
        CFG[f.flag] = false
        pcall(f.stop)
    end
    K.holdM1(false)
    K.suppressM1Until = 0
    K.setStatus("")
end

S.registerAttackCb = registerAttackCb
S.unregisterAttackCb = unregisterAttackCb

return S
