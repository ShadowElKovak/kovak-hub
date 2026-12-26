local K = shared.Kovak
local S = {}
K.mods.event = S

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local CFG = K.CFG
local LP = K.LP
local WS = workspace
local VIM = K.Services.VirtualInputManager
local Http = K.Services.HttpService

local FILE = "KovakHUB_Event.json"
local DUMP = "KovakHUB_Evento_dump.txt"

local function L(pt, en) return (K.getLang and K.getLang() == "en") and en or pt end
local function say(msg, t) K.notify(L("Evento", "Event"), msg, t or 4) end

local data = {route = {}, spots = {}}
pcall(function()
    if isfile and isfile(FILE) then
        local d = Http:JSONDecode(readfile(FILE))
        if type(d) == "table" then
            data.route = type(d.route) == "table" and d.route or {}
            data.spots = type(d.spots) == "table" and d.spots or {}
        end
    end
end)
local function save()
    pcall(function() writefile(FILE, Http:JSONEncode(data)) end)
end

S.stats = {fish = 0, presents = 0, races = 0, bossHits = 0}
S.status = {fish = "", race = "", boss = ""}

local tokens = {}
local function begin(name)
    tokens[name] = (tokens[name] or 0) + 1
    local t = tokens[name]
    return function() return tokens[name] == t end
end
local function cancel(name) tokens[name] = (tokens[name] or 0) + 1 end

local function low(s) return string.lower(tostring(s or "")) end
local function has(text, words)
    text = low(text)
    for _, w in ipairs(words) do
        if string.find(text, w, 1, true) then return true end
    end
    return false
end

local function playerGui() return LP:FindFirstChildOfClass("PlayerGui") end

local function shown(g)
    local cur = g
    while cur do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("LayerCollector") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return true
end

local function center()
    local cam = WS.CurrentCamera
    local v = cam and cam.ViewportSize or Vector2.new(800, 600)
    return v.X * 0.78, v.Y * 0.55
end

local holding = false
local function press(down, x, y)
    if down == holding then return end
    holding = down
    local cx, cy = center()
    x, y = x or cx, y or cy
    if CFG.EvTouch then
        pcall(function() VIM:SendTouchEvent(7, down and 0 or 2, x, y) end)
    else
        pcall(function() VIM:SendMouseButtonEvent(x, y, 0, down, game, 0) end)
    end
end

local function tap(x, y)
    press(false)
    press(true, x, y)
    task.wait(0.05)
    press(false, x, y)
end

local function partPos(inst)
    if not inst then return nil end
    if inst:IsA("Attachment") then return inst.WorldPosition end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        return ok and cf.Position or nil
    end
    return partPos(inst.Parent)
end

local promptCache, promptAt = {}, 0
local function prompts()
    if tick() - promptAt > 4 then
        promptAt = tick()
        promptCache = {}
        for _, d in ipairs(WS:GetDescendants()) do
            if d:IsA("ProximityPrompt") then promptCache[#promptCache + 1] = d end
        end
    end
    return promptCache
end

local function findPrompt(words)
    local root = K.getRoot()
    local best, bestD
    for _, p in ipairs(prompts()) do
        if p.Parent and p.Enabled then
            local text = p.ActionText .. " " .. p.ObjectText .. " " .. p.Name .. " " .. p.Parent.Name
                .. " " .. (p.Parent.Parent and p.Parent.Parent.Name or "")
            if has(text, words) then
                local pos = partPos(p.Parent)
                local d = (pos and root) and (pos - root.Position).Magnitude or math.huge
                if not best or d < bestD then best, bestD = p, d end
            end
        end
    end
    return best, bestD
end

local function usePrompt(p)
    local hold = p.HoldDuration or 0
    local ok = pcall(function()
        p:InputHoldBegin()
        task.wait(hold + 0.12)
        p:InputHoldEnd()
    end)
    if not ok and fireproximityprompt then pcall(fireproximityprompt, p) end
end

local SPOTS = {
    lake = {words = {"lake", "fish", "pond", "pesc", "lago"}, pt = "Lago", en = "Lake"},
    shop = {words = {"shop", "keeper", "store", "loja"}, pt = "Loja", en = "Shop"},
    race = {words = {"race", "racing", "corrida"}, pt = "Corrida", en = "Race"},
    tree = {words = {"tree", "donat", "arvore"}, pt = "Árvore global", en = "Global tree"},
}
S.SPOTS = SPOTS

function S.markSpot(id)
    local r = K.getRoot()
    if not r then return end
    local p = r.Position
    data.spots[id] = {p.X, p.Y, p.Z}
    save()
    say(L("Lugar salvo: ", "Spot saved: ") .. L(SPOTS[id].pt, SPOTS[id].en))
end

local function modelSpot(words)
    for _, d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and has(d.Name, words)
            and not d:FindFirstAncestorOfClass("Tool") and not (d:FindFirstAncestor("KovakBuild")) then
            local model = d:FindFirstAncestorOfClass("Model")
            if not (model and model:FindFirstChildOfClass("Humanoid")) then
                local pos = partPos(d)
                if pos then return pos end
            end
        end
    end
end

function S.goSpot(id)
    local def = SPOTS[id]
    if not def then return false end
    local pos
    local saved = data.spots[id]
    if saved then
        pos = Vector3.new(saved[1], saved[2], saved[3])
    else
        local p = findPrompt(def.words)
        pos = p and partPos(p.Parent) or modelSpot(def.words)
        if pos then pos = pos + Vector3.new(0, 3, 4) end
    end
    if not pos then
        say(L("Não achei: ", "Not found: ") .. L(def.pt, def.en) .. L(". Vá até lá e use Marcar aqui.", ". Walk there and use Mark here."), 6)
        return false
    end
    K.safeTeleport(CFrame.new(pos))
    return true
end

local function equipRod()
    local char, hum = LP.Character, K.getHum()
    if not char or not hum then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and has(t.Name, {"rod", "fish", "vara"}) then return t end
    end
    local bp = LP:FindFirstChildOfClass("Backpack")
    for _, t in ipairs(bp and bp:GetChildren() or {}) do
        if t:IsA("Tool") and has(t.Name, {"rod", "fish", "vara"}) then
            pcall(function() hum:EquipTool(t) end)
            task.wait(0.35)
            return t
        end
    end
end

local function looksLikeBite(d)
    local root = K.getRoot()
    if not root then return false end
    local board = d:IsA("BillboardGui") and d or d:FindFirstAncestorOfClass("BillboardGui")
    local anchor = board and (board.Adornee or board.Parent)
    local pos = anchor and partPos(anchor)
    if pos and (pos - root.Position).Magnitude > 14 then return false end
    if d:IsA("TextLabel") then
        local t = d.Text:gsub("%s", "")
        if t == "!" or t == "❗" or t == "‼" then return shown(d) end
    end
    if has(d.Name, {"exclam", "bite", "alert", "fisgou"}) then return true end
    if pos and d:IsA("ImageLabel") then
        local c = d.ImageColor3
        if c.R > 0.7 and c.G < 0.3 and c.B < 0.3 then return true end
    end
    return false
end

local function waitBite(timeout, alive)
    local found = false
    local fresh = {}
    local conns = {}
    local function watch(container)
        if not container then return end
        conns[#conns + 1] = container.DescendantAdded:Connect(function(d)
            if d:IsA("GuiObject") or d:IsA("BillboardGui") then
                fresh[#fresh + 1] = d
                for _, c in ipairs(d:IsA("BillboardGui") and d:GetDescendants() or {}) do fresh[#fresh + 1] = c end
            end
        end)
    end
    watch(WS)
    watch(playerGui())
    local t0 = tick()
    while alive() and not found and tick() - t0 < timeout do
        task.wait(0.04)
        for i = #fresh, 1, -1 do
            local d = fresh[i]
            if not d.Parent then
                table.remove(fresh, i)
            elseif looksLikeBite(d) then
                found = true
                break
            end
        end
    end
    for _, c in ipairs(conns) do c:Disconnect() end
    return found
end

local function teal(c)
    return c.G > 0.35 and c.B > 0.35 and c.G - c.R > 0.12 and c.B - c.R > 0.08 and math.abs(c.G - c.B) < 0.32
end

local function reelParts()
    local roots = {playerGui(), LP.Character}
    for _, rootGui in ipairs(roots) do
        if rootGui then
            for _, g in ipairs(rootGui:GetDescendants()) do
                if g:IsA("Frame") or g:IsA("ImageLabel") then
                    local col = g:IsA("Frame") and g.BackgroundTransparency < 0.85 and g.BackgroundColor3
                        or (g:IsA("ImageLabel") and g.ImageTransparency < 0.85 and g.ImageColor3)
                    local size = g.AbsoluteSize
                    if col and teal(col) and size.Y > 14 and size.X > 4 and size.Y >= size.X * 0.9 and shown(g) then
                        local track = g.Parent
                        if track and track:IsA("GuiObject") and track.AbsoluteSize.Y > size.Y * 1.3 then
                            for _, f in ipairs(track:GetDescendants()) do
                                if f ~= g and f:IsA("ImageLabel") and not f:IsDescendantOf(g)
                                    and f.AbsoluteSize.Y < track.AbsoluteSize.Y * 0.45 and shown(f) then
                                    return g, f
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

local function reel(alive)
    local zone, fish
    local t0 = tick()
    while alive() and tick() - t0 < 3 do
        zone, fish = reelParts()
        if zone then break end
        task.wait(0.08)
    end
    if not zone then return false end
    local lastZ, lastF, vz, vf = nil, nil, 0, 0
    local started, lost = tick(), 0
    while alive() and tick() - started < 45 do
        local dt = RS.Heartbeat:Wait()
        if not (zone and zone.Parent and fish.Parent and shown(zone)) then
            lost = lost + dt
            if lost > 0.35 then break end
            zone, fish = reelParts()
            lastZ = nil
        else
            lost = 0
            local z = zone.AbsolutePosition.Y + zone.AbsoluteSize.Y / 2
            local f = fish.AbsolutePosition.Y + fish.AbsoluteSize.Y / 2
            if lastZ and dt > 0 then
                vz = vz * 0.6 + ((z - lastZ) / dt) * 0.4
                vf = vf * 0.6 + ((f - lastF) / dt) * 0.4
            end
            lastZ, lastF = z, f
            local err = (z - f) + (vz - vf) * (CFG.FishLook or 0.12)
            if err > 2.5 then press(true) elseif err < -2.5 then press(false) end
        end
    end
    press(false)
    return true
end

local function openPresent()
    local pg = playerGui()
    if not pg then return end
    for _, g in ipairs(pg:GetDescendants()) do
        if (g:IsA("TextButton") or g:IsA("TextLabel")) and has(g.Text, {"open present", "abrir presente"}) and shown(g) then
            local btn = g:IsA("GuiButton") and g or g:FindFirstAncestorWhichIsA("GuiButton")
            local done = false
            if btn and firesignal then
                done = pcall(function()
                    firesignal(btn.MouseButton1Click)
                    firesignal(btn.Activated)
                end)
            end
            if not done then
                local p = g.AbsolutePosition + g.AbsoluteSize / 2
                local inset = K.Services.GuiService:GetGuiInset()
                tap(p.X, p.Y + inset.Y)
            end
            S.stats.presents = S.stats.presents + 1
            return
        end
    end
end

local function fishOnce(alive)
    if not K.isAlive(LP.Character) then task.wait(1) return end
    local rod = equipRod()
    local p, dist = findPrompt(SPOTS.lake.words)
    if p and dist > (p.MaxActivationDistance or 10) + 2 then
        if CFG.FishAutoGo then
            S.goSpot("lake")
            task.wait(0.8)
            p = findPrompt(SPOTS.lake.words)
        else
            S.status.fish = L("chegue perto do lago", "walk up to the lake")
            task.wait(1)
            return
        end
    end
    S.status.fish = L("lançando", "casting")
    if p then
        usePrompt(p)
    else
        K.key(Enum.KeyCode.E, CFG.FishCastHold or 0.85)
        if K.IS_MOBILE and rod then pcall(function() rod:Activate() end) end
    end
    task.wait(0.6)
    if not alive() then return end
    S.status.fish = L("esperando o !", "waiting for the !")
    if not waitBite(CFG.FishBiteTimeout or 18, alive) then
        S.status.fish = L("sem fisgada, tentando de novo", "no bite, trying again")
        return
    end
    tap()
    S.status.fish = L("puxando", "reeling")
    if reel(alive) then
        S.stats.fish = S.stats.fish + 1
        task.wait(0.9)
        openPresent()
        local hum, r = K.getHum(), K.getRoot()
        if hum and r and not findPrompt(SPOTS.lake.words) then
            hum:Move(r.CFrame.LookVector, false)
            task.wait(0.08)
            hum:Move(Vector3.zero, false)
        end
    else
        S.status.fish = L("não achei a barra: use Ler nomes da tela", "bar not found: use Read screen names")
        task.wait(1.5)
    end
end

function S.setFish(on)
    if not on then
        cancel("fish")
        press(false)
        S.status.fish = ""
        return
    end
    local alive = begin("fish")
    task.spawn(function()
        while alive() do
            local ok, err = pcall(fishOnce, alive)
            if not ok then K.log("pesca: " .. tostring(err)) press(false) task.wait(1) end
            task.wait(0.4)
        end
    end)
end

local recording
function S.setRecord(on)
    if not on then
        if recording then
            recording = false
            if #data.route > 5 then
                save()
                say(L("Rota salva: ", "Route saved: ") .. string.format("%.1f s", data.route[#data.route][1]))
            end
        end
        cancel("record")
        return
    end
    local alive = begin("record")
    recording = true
    data.route = {}
    local t0 = tick()
    say(L("Gravando. Corra o percurso inteiro e desligue no final.", "Recording. Run the whole track, then turn this off."), 6)
    task.spawn(function()
        while alive() and recording do
            local r = K.getRoot()
            if r then
                local cf = r.CFrame
                local look = cf.LookVector
                data.route[#data.route + 1] = {tick() - t0, cf.X, cf.Y, cf.Z, look.X, look.Z}
            end
            if #data.route > 6000 then break end
            task.wait(0.08)
        end
    end)
end

local function frameAt(f)
    local p = Vector3.new(f[2], f[3], f[4])
    local look = Vector3.new(f[5], 0, f[6])
    if look.Magnitude < 0.05 then return CFrame.new(p) end
    return CFrame.lookAt(p, p + look)
end

local function vehicleOf(hum)
    local seat = hum and hum.SeatPart
    if not seat then return nil end
    local m = seat:FindFirstAncestorOfClass("Model")
    if m and m ~= WS then return m, seat end
    return nil, seat
end

local function waitGo(alive, timeout)
    local pg = playerGui()
    if not pg then return true end
    local t0 = tick()
    while alive() and tick() - t0 < timeout do
        for _, g in ipairs(pg:GetDescendants()) do
            if g:IsA("TextLabel") then
                local t = low(g.Text):gsub("[%s%!]", "")
                if (t == "go" or t == "vai" or t == "já") and shown(g) then return true end
            end
        end
        task.wait(0.06)
    end
    return false
end

local function runRoute(alive)
    local route = data.route
    local first = route[1]
    local r = K.getRoot()
    if not r then return end
    local start = Vector3.new(first[2], first[3], first[4])
    if (r.Position - start).Magnitude > 18 then
        S.status.race = L("indo para a largada", "going to the start")
        K.safeTeleport(frameAt(first))
        task.wait(0.8)
    end
    local p, d = findPrompt(SPOTS.race.words)
    if p and d <= (p.MaxActivationDistance or 10) + 2 then usePrompt(p) end
    if CFG.RaceWaitGo ~= false then
        S.status.race = L("esperando o GO", "waiting for GO")
        if not waitGo(alive, 60) then return end
    end
    S.status.race = L("correndo", "racing")
    local speed = math.clamp((CFG.RaceSpeed or 100) / 100, 0.5, 1.5)
    local i, t = 1, 0
    while alive() and i < #route do
        local dt = RS.Heartbeat:Wait()
        t = t + dt * speed
        while i < #route - 1 and route[i + 1][1] <= t do i = i + 1 end
        local a, b = route[i], route[i + 1]
        local span = math.max(b[1] - a[1], 0.001)
        local alpha = math.clamp((t - a[1]) / span, 0, 1)
        local goal = frameAt(a):Lerp(frameAt(b), alpha)
        local root, hum = K.getRoot(), K.getHum()
        if not root or not K.isAlive(LP.Character) then return end
        local vel = (Vector3.new(b[2], b[3], b[4]) - Vector3.new(a[2], a[3], a[4])) / span * speed
        local car, seat = vehicleOf(hum)
        if car then
            local offset = car:GetPivot():ToObjectSpace(root.CFrame)
            car:PivotTo(goal * offset:Inverse())
            seat.AssemblyLinearVelocity = vel
        else
            root.CFrame = goal
            root.AssemblyLinearVelocity = vel
        end
        if t >= route[#route][1] then break end
    end
    if alive() then
        S.stats.races = S.stats.races + 1
        S.status.race = L("chegou", "finished")
    end
end

function S.hasRoute() return #data.route > 5 end

function S.setRace(on)
    if not on then
        cancel("race")
        S.status.race = ""
        return
    end
    if not S.hasRoute() then
        say(L("Grave a rota primeiro: ligue Gravar rota e corra uma vez.", "Record the route first: turn on Record route and run it once."), 6)
        return false
    end
    local alive = begin("race")
    task.spawn(function()
        repeat
            local ok, err = pcall(runRoute, alive)
            if not ok then K.log("corrida: " .. tostring(err)) end
            task.wait(CFG.RaceCooldown or 4)
        until not alive() or not CFG.RaceLoop
    end)
end

local function bossTarget()
    local holder = WS:FindFirstChild("Live") or WS
    local root = K.getRoot()
    local best, bestScore
    for _, m in ipairs(holder:GetChildren()) do
        local h = m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
        local r = h and m:FindFirstChild("HumanoidRootPart")
        if r and h.Health > 0 and not Players:GetPlayerFromCharacter(m) and not has(m.Name, {"dummy"}) then
            local named = has(m.Name, {"boss", "shinji", "event"})
            if named or h.MaxHealth >= (CFG.BossMinHp or 200) then
                local score = (named and 1e6 or 0) + h.MaxHealth - (root and (r.Position - root.Position).Magnitude * 0.1 or 0)
                if not best or score > bestScore then best, bestScore = m, score end
            end
        end
    end
    return best
end

function S.setBoss(on)
    if not on then
        cancel("boss")
        S.status.boss = ""
        return
    end
    local alive = begin("boss")
    task.spawn(function()
        local lastM1, lastSkill, n = 0, 0, 0
        while alive() do
            local m = bossTarget()
            local r = K.getRoot()
            if not m or not r or not K.isAlive(LP.Character) then
                S.status.boss = L("procurando chefe", "looking for the boss")
                task.wait(1)
            else
                S.status.boss = m.Name
                local er = m:FindFirstChild("HumanoidRootPart")
                while alive() and er and er.Parent and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChildOfClass("Humanoid").Health > 0 do
                    r = K.getRoot()
                    if not r or not K.isAlive(LP.Character) then break end
                    local back = er.CFrame * CFrame.new(0, 0, CFG.BossDist or 4)
                    r.CFrame = CFrame.lookAt(back.Position, Vector3.new(er.Position.X, back.Position.Y, er.Position.Z))
                    r.AssemblyLinearVelocity = Vector3.zero
                    if tick() - lastM1 > 0.32 then lastM1 = tick() K.m1() S.stats.bossHits = S.stats.bossHits + 1 end
                    if CFG.BossSkills ~= false and tick() - lastSkill > 1.6 then
                        lastSkill = tick()
                        n = n % 4 + 1
                        K.skill(n)
                    end
                    RS.Heartbeat:Wait()
                end
                task.wait(0.2)
            end
        end
    end)
end

local rain = {}
function S.setNoRain(on)
    if not on then
        cancel("rain")
        for inst, v in pairs(rain) do
            pcall(function()
                if inst:IsA("Sound") then inst.Volume = v else inst.Enabled = v end
            end)
        end
        rain = {}
        return
    end
    local alive = begin("rain")
    task.spawn(function()
        while alive() do
            local n = 0
            for _, holder in ipairs({WS, K.Services.SoundService, K.Services.Lighting}) do
                for _, d in ipairs(holder:GetDescendants()) do
                    n = n + 1
                    if n % 3000 == 0 then task.wait() end
                    if not alive() then return end
                    if has(d.Name, {"rain", "chuva"}) or (d.Parent and has(d.Parent.Name, {"rain", "chuva"})) then
                        if (d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")) and d.Enabled then
                            rain[d] = d.Enabled
                            d.Enabled = false
                        elseif d:IsA("Sound") and d.Volume > 0 then
                            rain[d] = d.Volume
                            d.Volume = 0
                        end
                    end
                end
            end
            task.wait(3)
        end
    end)
end

function S.gingerbread()
    local function number(v)
        local s = tostring(v):gsub("[%s%.,]", "")
        return tonumber(s:match("%d+"))
    end
    local ls = LP:FindFirstChild("leaderstats")
    for _, v in ipairs(ls and ls:GetChildren() or {}) do
        if has(v.Name, {"ginger"}) then return number(v.Value) end
    end
    for k, v in pairs(LP:GetAttributes()) do
        if has(k, {"ginger"}) then return number(v) end
    end
    local pg = playerGui()
    for _, g in ipairs(pg and pg:GetDescendants() or {}) do
        if g:IsA("TextLabel") and shown(g) then
            local path = g.Name .. " " .. g.Parent.Name .. " " .. (g.Parent.Parent and g.Parent.Parent.Name or "")
            if has(path, {"ginger"}) then
                local n = number(g.Text)
                if n then return n end
            end
        end
    end
end

local first, firstAt
function S.report()
    local now = S.gingerbread()
    local line
    if now then
        if not first or now < first then first, firstAt = now, tick() end
        local mins = (tick() - firstAt) / 60
        local rate = mins > 0.5 and math.floor((now - first) / mins * 60) or 0
        line = L("Gingerbread: ", "Gingerbread: ") .. now .. "  (+" .. (now - first) .. L(", por hora ", ", per hour ") .. rate .. ")"
    else
        line = L("Saldo de gingerbread: não encontrado na tela", "Gingerbread balance: not found on screen")
    end
    line = line .. "\n" .. L("Peixes ", "Fish ") .. S.stats.fish .. " · " .. L("presentes ", "presents ") .. S.stats.presents
        .. " · " .. L("corridas ", "races ") .. S.stats.races
    for _, k in ipairs({"fish", "race", "boss"}) do
        if S.status[k] ~= "" then
            local label = k == "fish" and L("Pesca", "Fishing") or k == "race" and L("Corrida", "Race") or L("Chefe", "Boss")
            line = line .. "\n" .. label .. ": " .. S.status[k]
        end
    end
    return line
end

function S.setReader(on)
    if not on then cancel("reader") return end
    local alive = begin("reader")
    task.spawn(function()
        local out, seen = {}, 0
        local function add(s) if #out < 700 then out[#out + 1] = s end end
        for _, p in ipairs(prompts()) do
            add("PROMPT " .. p:GetFullName() .. " | " .. p.ActionText .. " | " .. p.ObjectText .. " | " .. tostring(p.HoldDuration))
        end
        local conns = {}
        local function watch(c)
            if not c then return end
            conns[#conns + 1] = c.DescendantAdded:Connect(function(d)
                if seen > 300 then return end
                if d:IsA("GuiObject") or d:IsA("BillboardGui") or d:IsA("ProximityPrompt") or d:IsA("Model") or d:IsA("Tool") then
                    seen = seen + 1
                    local extra = ""
                    pcall(function()
                        if d:IsA("GuiObject") then
                            local col = d.BackgroundColor3
                            extra = string.format(" size=%d,%d col=%.2f,%.2f,%.2f", d.AbsoluteSize.X, d.AbsoluteSize.Y, col.R, col.G, col.B)
                            if d:IsA("TextLabel") or d:IsA("TextButton") then extra = extra .. " text=" .. d.Text end
                        end
                    end)
                    add("NEW " .. d.ClassName .. " " .. d:GetFullName() .. extra)
                end
            end)
        end
        watch(playerGui())
        watch(WS)
        say(L("Lendo por 40 s. Pesque ou corra uma vez normalmente.", "Reading for 40 s. Fish or race once as usual."), 6)
        local t0 = tick()
        while alive() and tick() - t0 < 40 do task.wait(0.5) end
        for _, c in ipairs(conns) do c:Disconnect() end
        local text = table.concat(out, "\n")
        pcall(function() writefile(DUMP, text) end)
        pcall(function() (setclipboard or toclipboard)(text) end)
        say(L("Pronto: copiado e salvo em ", "Done: copied and saved to ") .. DUMP, 8)
    end)
end

function S.stopAll()
    S.setFish(false)
    S.setRecord(false)
    S.setRace(false)
    S.setBoss(false)
    S.setNoRain(false)
    S.setReader(false)
end

return S
