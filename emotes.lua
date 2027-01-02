local K = shared.Kovak
local S = {}
K.mods.emotes = S

local RS = K.Services.RunService
local Players = K.Services.Players
local CFG = K.CFG
local LP = K.LP

S.DEFAULT = {"wave", "point", "dance", "dance2", "dance3", "laugh", "cheer"}
S.candidates = {}
S.PACK = {
    {name = "Let's Go", id = "18450770138"},
    {name = "Silly Dance", id = "18450448457"},
    {name = "Throne", id = "18450697195", loop = "18450698238"},
    {name = ":D", id = "18450597765"},
    {name = "Free Flow", id = "18450531343"},
    {name = "Jiggy", id = "18450480375"},
    {name = "Guided", id = "18459646696"},
    {name = "Stroll", id = "18459518606"},
    {name = "Weaking", id = "18459317750"},
    {name = "Tornado", id = "18459285150"},
    {name = "Kitchen", id = "18459220516"},
    {name = "Void", id = "18459178353", loop = "18459183268"},
    {name = "Drum Major", id = "18418313278"},
    {name = "Take an L", id = "18614546390"},
    {name = "Backwards", id = "17863082627"},
    {name = "Poke Dance", id = "17861884104"},
    {name = "8Bit Celebration", id = "17863041811"},
    {name = "Ohio Dance", id = "17861841334"},
    {name = "Kaz Kick", id = "17861870996"},
    {name = "Stepping Shuffle", id = "17861898789"},
    {name = "Speedy Legs", id = "17863047324"},
    {name = "Excited Shuffle", id = "17863091228"},
    {name = "Arm Sway", id = "17861898147"},
    {name = "Odyssey Dance", id = "17861881962"},
    {name = "Sacred Summoning", id = "17862992081", loop = "17862993552"},
    {name = "Spare Change", id = "17861773600"},
    {name = "Shigure UI Dance", id = "17861893708"},
    {name = "Hand Cross Dance", id = "17861844224"},
    {name = "Cat Dancey", id = "17861842039"},
    {name = "Fresh", id = "17863085690"},
    {name = "Cute Spin", id = "17861849696"},
    {name = "Leapin'", id = "17863299880"},
    {name = "Clubbin'", id = "17861870429"},
    {name = "Club Dance", id = "17861842605"},
    {name = "Signature Shuffle", id = "17877281437"},
    {name = "Thinking", id = "17862470017"},
    {name = "Knife Trick", id = "17862340094"},
    {name = "Rough Snack", id = "17862170658"},
    {name = "Point Shuffle", id = "17861883497"},
    {name = "Watermelon Spin", id = "17863063827"},
    {name = "8Bit Arm Sway Dance", id = "17861873461"},
    {name = "Sassy Walk", id = "17861893094"},
    {name = "Head Tap", id = "17863050431"},
    {name = "Helicopter", id = "17862997402", loop = "17862998594"},
    {name = "Club Shuffle", id = "17861834531"},
    {name = "Listen", id = "17861894459"},
    {name = "Cross", id = "16525536622"},
    {name = "Angry", id = "16526624122"},
    {name = "Party Lover", id = "16528092313"},
    {name = "Prideful", id = "16526164064"},
    {name = "Soccer", id = "16592100518"},
    {name = "Your Grave", id = "16598916589"},
    {name = "Swept Back", id = "16746892678"},
    {name = "What'd You Say", id = "17266193826"},
    {name = "Robot", id = "17086754292"},
    {name = "Shy", id = "16524848169"},
    {name = "Itadori Walk", id = "15962326593"},
    {name = "Mahito Run", id = "15958281277"},
    {name = "Jumping Jacks", id = "16002745906"},
    {name = "March", id = "15962443652"},
}

local current
local moveConn
local spyEntries = {}
local selfConn
local selfLearning = false
local EMOTE_WORDS = {"emote", "dance", "taunt", "pose", "wave", "sit", "laugh", "cheer", "flex", "salute"}

local function hasId(id)
    for _, e in ipairs(K.Emotes) do
        if e.id == id then return true end
    end
    return false
end

local function animator()
    local h = K.getHum()
    if not h then return nil end
    return h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
end

function S.list()
    local names, seen = {}, {}
    for _, src in ipairs({K.Emotes, S.PACK}) do
        for _, e in ipairs(src) do
            if not seen[e.name] then
                seen[e.name] = true
                table.insert(names, e.name)
            end
        end
    end
    return names
end

function S.add(name, id)
    id = tostring(id or ""):match("%d+")
    if not id then return false end
    name = (name and name ~= "") and name or ("emote " .. id)
    if hasId(id) then return false end
    table.insert(K.Emotes, {name = name, id = id})
    K.saveConfig()
    K.fire("EMOTES_CHANGED")
    return true
end

function S.remove(name)
    for i, e in ipairs(K.Emotes) do
        if e.name == name then
            table.remove(K.Emotes, i)
            K.saveConfig()
            K.fire("EMOTES_CHANGED")
            return true
        end
    end
    return false
end

local playToken = 0
function S.stop()
    playToken = playToken + 1
    if current then
        pcall(function() current:Stop(0.15) end)
        current = nil
    end
    if moveConn then moveConn:Disconnect() moveConn = nil end
end

function S.playId(id)
    S.stop()
    local an = animator()
    if not an then return nil end
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. tostring(id)
    local ok, track = pcall(function() return an:LoadAnimation(anim) end)
    if not ok or not track then
        K.notify("Emotes", "Não consegui carregar a animação " .. tostring(id), 4)
        return nil
    end
    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = CFG.EmoteLoop and true or false
    track:Play(0.15)
    current = track
    moveConn = RS.Heartbeat:Connect(function()
        local h = K.getHum()
        if not current or not current.IsPlaying then
            if moveConn then moveConn:Disconnect() moveConn = nil end
            return
        end
        if CFG.EmoteStopOnMove and h and h.MoveDirection.Magnitude > 0.5 then S.stop() end
    end)
    return track
end

local function playEntry(e)
    local track = S.playId(e.id)
    if not track or not e.loop then return track end
    track.Looped = false
    local token = playToken
    task.spawn(function()
        local t0 = tick()
        while track.Length == 0 and tick() - t0 < 2 do task.wait() end
        task.wait(math.max(track.Length - 0.1, 0.5))
        if token ~= playToken then return end
        local nextTrack = S.playId(e.loop)
        if nextTrack then nextTrack.Looped = true end
    end)
    return track
end

function S.play(name)
    for _, src in ipairs({K.Emotes, S.PACK}) do
        for _, e in ipairs(src) do
            if e.name == name then return playEntry(e) end
        end
    end

    local h = K.getHum()
    if h then
        local ok = pcall(function() return h:PlayEmote(name) end)
        if ok then return true end
    end
    return nil
end

local function looksLikeEmote(track, id)
    local nm = (track.Name or ""):lower()
    local an = ""
    pcall(function() an = (track.Animation.Name or ""):lower() end)
    for _, w in ipairs(EMOTE_WORDS) do
        if nm:find(w, 1, true) or an:find(w, 1, true) then return true end
    end
    return false
end

local function record(track, who)
    local id = K.animIdOf(track)
    if not id or K.ATTACK_ANIMS[id] or K.UPPERCUT_ANIMS[id] then return end
    local p = track.Priority
    if p == Enum.AnimationPriority.Core or p == Enum.AnimationPriority.Idle or p == Enum.AnimationPriority.Movement then return end
    local c = S.candidates[id]
    if not c then
        c = {count = 0, name = (track.Name ~= "" and track.Name) or ("anim " .. id), who = who}
        S.candidates[id] = c
        K.fire("EMOTE_CANDIDATE", id)
    end
    c.count = c.count + 1
    if CFG.EmoteAutoClaim and looksLikeEmote(track, id) and not hasId(id) then
        S.add(c.name, id)
        K.notify("Emotes", "Emote coletado: " .. c.name, 3)
    end
end

local function hookPlayer(plr)
    if plr == LP or spyEntries[plr] then return end
    local entry = {}
    spyEntries[plr] = entry
    local function hookChar(char)
        if entry.track then entry.track:Disconnect() entry.track = nil end
        task.spawn(function()
            local hum = char:WaitForChild("Humanoid", 5)
            local an = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
            if an then entry.track = an.AnimationPlayed:Connect(function(t) record(t, plr.Name) end) end
        end)
    end
    entry.char = plr.CharacterAdded:Connect(hookChar)
    if plr.Character then hookChar(plr.Character) end
end

local addedConn
function S.startSpy()
    S.stopSpy()
    CFG.EmoteSpy = true
    for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
    addedConn = Players.PlayerAdded:Connect(hookPlayer)
end

function S.stopSpy()
    CFG.EmoteSpy = false
    if addedConn then addedConn:Disconnect() addedConn = nil end
    for plr, e in pairs(spyEntries) do
        if e.char then e.char:Disconnect() end
        if e.track then e.track:Disconnect() end
        spyEntries[plr] = nil
    end
end

function S.learnMine(seconds)
    if selfLearning then return false end
    local h = K.getHum()
    local an = h and h:FindFirstChildOfClass("Animator")
    if not an then return false end
    selfLearning = true
    K.notify("Emotes", "Use seus emotes agora (" .. seconds .. "s).", seconds)
    selfConn = an.AnimationPlayed:Connect(function(t) record(t, "eu") end)
    task.delay(seconds, function()
        if selfConn then selfConn:Disconnect() selfConn = nil end
        selfLearning = false
        K.notify("Emotes", "Fim. Veja os candidatos na aba Emotes.", 4)
    end)
    return true
end

function S.candidateList()
    local out = {}
    for id, c in pairs(S.candidates) do
        table.insert(out, string.format("%s | %s (%dx, %s)", id, c.name, c.count, c.who or "?"))
    end
    table.sort(out)
    return out
end

function S.stopAll()
    S.stop()
    S.stopSpy()
end

return S
