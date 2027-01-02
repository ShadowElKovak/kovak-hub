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

if not CFG.EvV5 then
    CFG.FishAutoGo = true
    CFG.EvTouch = K.IS_MOBILE and true or false
    CFG.EvV5 = true
end
if (CFG.EvV7 or 0) ~= 1 then
    CFG.EvV7 = 1
    CFG.RaceAutoSpeed = 110
end

local data = {spots = {}}
pcall(function()
    if isfile and isfile(FILE) then
        local d = Http:JSONDecode(readfile(FILE))
        if type(d) == "table" then
            data.spots = type(d.spots) == "table" and d.spots or {}
            data.balance = type(d.balance) == "string" and d.balance or nil
        end
    end
end)
local function save()
    pcall(function() writefile(FILE, Http:JSONEncode(data)) end)
end

S.stats = {fish = 0, presents = 0, races = 0, bossHits = 0, drops = 0, kills = 0}
S.status = {fish = "", race = "", boss = "", farm = ""}

local tokens = {}
local active = {}
local function begin(name)
    tokens[name] = (tokens[name] or 0) + 1
    local t = tokens[name]
    active[name] = true
    return function() return tokens[name] == t end
end
local function cancel(name)
    tokens[name] = (tokens[name] or 0) + 1
    active[name] = nil
end

function S.busy()
    return active.fish or active.race or active.drops or active.ginger or active.boss or false
end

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
    return v.X * 0.62, v.Y * 0.42
end

local UIS = game:GetService("UserInputService")
local holding, route, worked, pressId = false, 1, false, 0

local function touchDevice()
    return CFG.EvTouch or (UIS.TouchEnabled and not UIS.KeyboardEnabled)
end

local function methods()
    return touchDevice() and {"touch", "script"} or {"mouse", "script"}
end

local function fakeInput(down, x, y)
    return {
        UserInputType = touchDevice() and Enum.UserInputType.Touch or Enum.UserInputType.MouseButton1,
        UserInputState = down and Enum.UserInputState.Begin or Enum.UserInputState.End,
        KeyCode = Enum.KeyCode.Unknown,
        Position = Vector3.new(x, y, 0),
        Delta = Vector3.zero,
    }
end

local function fishingCode(fn)
    local ok, src = pcall(debug.info, fn, "s")
    src = ok and string.lower(tostring(src)) or ""
    return src:find("fish") ~= nil or src:find("rod") ~= nil
end

local function callConnections(signal, ...)
    if not getconnections then return false end
    local ok, list = pcall(getconnections, signal)
    if not ok or type(list) ~= "table" then return false end
    local hit = false
    for _, c in ipairs(list) do
        local fn = c.Function
        if type(fn) == "function" and fishingCode(fn) then
            task.spawn(pcall, fn, ...)
            hit = true
        end
    end
    return hit
end

local function scripted(down, x, y)
    local input = fakeInput(down, x, y)
    local hit = callConnections(down and UIS.InputBegan or UIS.InputEnded, input, false)
    if touchDevice() then
        hit = callConnections(down and UIS.TouchStarted or UIS.TouchEnded, input, false) or hit
    end
    local mouse = LP:GetMouse()
    if mouse then
        hit = callConnections(down and mouse.Button1Down or mouse.Button1Up) or hit
    end
    return hit
end

local function send(method, down, x, y)
    if method == "touch" then
        return (pcall(function() VIM:SendTouchEvent(7, down and 0 or 2, x, y) end))
    elseif method == "mouse" then
        return (pcall(function() VIM:SendMouseButtonEvent(x, y, 0, down, game, 0) end))
    end
    return scripted(down, x, y)
end

local used = nil
local press

function press(down, x, y)
    if down == holding then return end
    holding = down
    pressId = pressId + 1
    local cx, cy = center()
    x, y = x or cx, y or cy
    if not down then
        if used then send(used, false, x, y) used = nil end
        return
    end
    used = methods()[route]
    send(used, true, x, y)
    local id = pressId
    task.delay(2.5, function()
        if holding and id == pressId then press(false) end
    end)
end

local function tap(x, y)
    press(false)
    press(true, x, y)
    task.wait(0.12)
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

local function usePrompt(p, least)
    local hold = math.max(p.HoldDuration or 0, least or 0)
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
            and not d:FindFirstAncestorOfClass("Tool") and not (d:FindFirstAncestor("KovynBuild")) then
            local model = d:FindFirstAncestorOfClass("Model")
            if not (model and model:FindFirstChildOfClass("Humanoid")) then
                local pos = partPos(d)
                if pos then return pos end
            end
        end
    end
end

function S.goSpot(id, quiet)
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
        if quiet then return false end
        say(L("Não achei: ", "Not found: ") .. L(def.pt, def.en) .. L(". Vá até lá e use Marcar aqui.", ". Walk there and use Mark here."), 6)
        return false
    end
    K.safeTeleport(CFrame.new(pos))
    return true
end

local ROD_WORDS = {"rod", "fishing", "vara", "pole"}

local function heldRod()
    local char, hum = LP.Character, K.getHum()
    if not char or not hum then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and has(t.Name, ROD_WORDS) then return t end
    end
    local bp = LP:FindFirstChildOfClass("Backpack")
    for _, t in ipairs(bp and bp:GetChildren() or {}) do
        if t:IsA("Tool") and has(t.Name, ROD_WORDS) then
            pcall(function() hum:EquipTool(t) end)
            task.wait(0.35)
            return t
        end
    end
end

local function pressButton(g)
    local btn = g:IsA("GuiButton") and g or g:FindFirstAncestorWhichIsA("GuiButton")
    if btn and firesignal then
        local ok = pcall(function()
            firesignal(btn.MouseButton1Down)
            firesignal(btn.MouseButton1Click)
            firesignal(btn.MouseButton1Up)
            firesignal(btn.Activated)
        end)
        if ok then return end
    end
    local p = g.AbsolutePosition + g.AbsoluteSize / 2
    local inset = K.Services.GuiService:GetGuiInset()
    tap(p.X, p.Y + inset.Y)
end

local function rodButton()
    local pg = playerGui()
    if not pg then return false end
    for _, g in ipairs(pg:GetDescendants()) do
        if g:IsA("GuiObject") and shown(g) and g.AbsoluteSize.X > 8 then
            local text = g.Name
            if g:IsA("TextLabel") or g:IsA("TextButton") then text = text .. " " .. g.Text end
            if has(text, {"fishing rod", "fishingrod", "equip rod", "vara"})
                and (g:IsA("GuiButton") or g:FindFirstAncestorWhichIsA("GuiButton")) then
                pressButton(g)
                task.wait(0.5)
                return true
            end
        end
    end
    return false
end

local function getRod()
    local rod = heldRod()
    if rod then return rod end
    if rodButton() then return heldRod() end
    local prompt = findPrompt({"rod", "vara", "take rod", "get rod"})
    local pos = prompt and partPos(prompt.Parent)
    if not pos then
        for _, d in ipairs(WS:GetDescendants()) do
            if (d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart")) and has(d.Name, {"fishingrod", "fishing rod", "rodgiver", "rod giver"})
                and not (LP.Character and d:IsDescendantOf(LP.Character)) then
                pos = partPos(d:IsA("Tool") and d:FindFirstChild("Handle") or d)
                if pos then break end
            end
        end
    end
    if not pos then return nil end
    S.status.fish = L("pegando a vara", "getting the rod")
    K.safeTeleport(CFrame.new(pos + Vector3.new(0, 2.5, 2.5), pos))
    task.wait(0.6)
    if prompt then usePrompt(prompt) end
    task.wait(0.6)
    rodButton()
    return heldRod()
end

local function lakePrompt()
    local p, d = findPrompt(SPOTS.lake.words)
    if p and d <= (p.MaxActivationDistance or 10) + 2 then return p end
end

local function waterNear(pos)
    local best, bd
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and (d.Material == Enum.Material.Water or has(d.Name, {"water", "lake", "pond", "lago"}))
            and d.Size.X > 8 and d.Size.Z > 8 then
            local dist = pos and (d.Position - pos).Magnitude or 0
            if not best or dist < bd then best, bd = d, dist end
        end
    end
    return best
end

local bank

local function standAtLake(alive)
    if lakePrompt() then return true end
    if bank then
        K.safeTeleport(bank)
        task.wait(0.7)
        if lakePrompt() then return true end
    end
    if not CFG.FishAutoGo then return false end
    local went = S.goSpot("lake", true)
    task.wait(0.8)
    if lakePrompt() then return true end
    local root = K.getRoot()
    local water = root and waterNear(went and root.Position or nil)
    if not water then return went end
    local c = water.Position
    local radius = math.min(water.Size.X, water.Size.Z) / 2
    S.status.fish = L("procurando a beira do lago", "looking for the lake edge")
    for _, extra in ipairs({2, -2, 6}) do
        for i = 0, 11 do
            if not alive() then return false end
            local a = i / 12 * math.pi * 2
            local spot = c + Vector3.new(math.cos(a) * (radius + extra), water.Size.Y / 2 + 4, math.sin(a) * (radius + extra))
            local cf = CFrame.lookAt(spot, Vector3.new(c.X, spot.Y, c.Z))
            K.safeTeleport(cf)
            task.wait(0.35)
            if lakePrompt() then
                bank = cf
                return true
            end
        end
    end
    K.safeTeleport(CFrame.lookAt(c + Vector3.new(radius + 2, water.Size.Y / 2 + 4, 0), c + Vector3.new(0, water.Size.Y / 2 + 4, 0)))
    return true
end

local spot, broke

local function lineOut()
    local char = LP.Character
    return char ~= nil and char:FindFirstChild("FishingRod") ~= nil
end

local function mark()
    local root, hum = K.getRoot(), K.getHum()
    broke = false
    spot = root and hum and {at = root.Position, hp = hum.Health, char = LP.Character} or nil
end

local function interrupted()
    if broke then return true end
    local root, hum = K.getRoot(), K.getHum()
    if not spot or not root or not hum or LP.Character ~= spot.char or hum.Health <= 0 then broke = true return true end
    local d = root.Position - spot.at
    if hum.Health < spot.hp - 0.5 or Vector3.new(d.X, 0, d.Z).Magnitude > 9 then broke = true end
    spot.hp = math.max(spot.hp, hum.Health)
    return broke
end

local function minigame()
    local pg = playerGui()
    local gui = pg and pg:FindFirstChild("FishingMinigame")
    local root = gui and gui:FindFirstChild("Root")
    local bar = root and root:FindFirstChild("Bar")
    local track = bar and bar:FindFirstChild("Track")
    local zone = track and track:FindFirstChild("Hook")
    local fish = track and track:FindFirstChild("Fish")
    if zone and fish and shown(zone) then return zone, fish end
end

local function myMark(model)
    local root = K.getRoot()
    local pos = root and model.Parent and partPos(model)
    return pos ~= nil and (pos - root.Position).Magnitude < 40
end

local function waitBite(timeout, alive)
    local found, missing = false, 0
    local seen = {}
    local conn
    local thrown = WS:FindFirstChild("Thrown")
    if thrown then
        conn = thrown.DescendantAdded:Connect(function(d)
            if d.Name == "ExclamationMark" then seen[d] = os.clock() end
        end)
    end
    local t0, last = tick(), tick()
    while alive() and not found and tick() - t0 < timeout do
        task.wait(0.03)
        local dt = tick() - last
        last = tick()
        if interrupted() then break end
        missing = lineOut() and 0 or missing + dt
        if missing > 1.5 then broke = true break end
        for model, at in pairs(seen) do
            if not model.Parent then
                seen[model] = nil
            elseif myMark(model) then
                found = true
                break
            elseif os.clock() - at > 1 then
                seen[model] = nil
            end
        end
        if minigame() then found = true end
    end
    if conn then conn:Disconnect() end
    return found and not broke
end

local function strike(alive)
    local first = route
    for attempt = 1, 3 do
        if minigame() then return true end
        if not alive() or interrupted() then return false end
        tap()
        local t0 = tick()
        while tick() - t0 < 0.5 do
            if minigame() then return true end
            task.wait(0.03)
        end
        route = route % 2 + 1
    end
    route = first
    return minigame() ~= nil
end

local function reel(alive)
    local zone, fish = minigame()
    if not zone then return false end
    local caught = false
    local pg = playerGui()
    local conn = pg and pg.DescendantAdded:Connect(function(d)
        if d:FindFirstAncestor("CatchPopup") then caught = true end
    end)
    local lastZ, lastF, vz, vf = nil, nil, 0, 0
    local started, lost, changed = tick(), 0, 0
    local heldSince, heldAt
    while alive() and not caught and tick() - started < 45 do
        local dt = RS.Heartbeat:Wait()
        if interrupted() then break end
        zone, fish = minigame()
        if not zone then
            press(false)
            lost = lost + dt
            if lost > 0.4 then break end
            lastZ = nil
        else
            lost = 0
            local size = zone.AbsoluteSize.Y
            local z = zone.AbsolutePosition.Y + size / 2
            local f = fish.AbsolutePosition.Y + fish.AbsoluteSize.Y / 2
            if lastZ and dt > 0 then
                vz = vz * 0.6 + ((z - lastZ) / dt) * 0.4
                vf = vf * 0.6 + ((f - lastF) / dt) * 0.4
            end
            lastZ, lastF = z, f
            if holding then
                if not heldSince then
                    heldSince, heldAt = tick(), z
                elseif heldAt - z > 12 then
                    worked = true
                elseif not worked and tick() - heldSince > 0.7 and z - f > size * 0.4 then
                    press(false)
                    route = route % 2 + 1
                    heldSince = nil
                end
            else
                heldSince = nil
            end
            local err = (z - f) + (vz - vf) * math.max(CFG.FishLook or 0.12, 0.16)
            if tick() - changed >= 0.06 then
                if err > size * 0.08 then
                    if not holding then changed = tick() press(true) end
                elseif err < -size * 0.08 and holding then
                    changed = tick()
                    press(false)
                end
            end
        end
    end
    press(false)
    local t0 = tick()
    while not caught and not broke and tick() - t0 < 1.5 do task.wait(0.05) end
    if conn then conn:Disconnect() end
    return true, caught
end

local function openPresent()
    local pg = playerGui()
    if not pg then return end
    for _, g in ipairs(pg:GetDescendants()) do
        if (g:IsA("TextButton") or g:IsA("TextLabel")) and has(g.Text, {"open present", "abrir presente"}) and shown(g) then
            pressButton(g)
            S.stats.presents = S.stats.presents + 1
            return
        end
    end
end

local function fishDirect(alive)
    local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Fishing")
    local rem = folder and folder:FindFirstChild("FishingRemote")
    if not rem then
        S.status.fish = L("remote de pesca não existe neste servidor", "fishing remote not found in this server")
        return false
    end
    S.status.fish = L("pesca direta", "direct fishing")
    local t0 = os.clock()
    while alive() and CFG.FishDirect and os.clock() - t0 < 6 do
        pcall(function() rem:FireServer("Reel") end)
        pcall(function() rem:FireServer("Cast") end)
        task.wait(0.2)
    end
    openPresent()
    return true
end

local function fishOnce(alive)
    if not K.isAlive(LP.Character) then task.wait(1) return end
    if not minigame() then
        if not lineOut() then
            S.status.fish = L("indo ao lago", "going to the lake")
            if not standAtLake(alive) then
                S.status.fish = L("chegue perto do lago ou use Marcar aqui", "walk to the lake or use Mark here")
                task.wait(2)
                return
            end
            if not alive() then return end
            if CFG.FishDirect and fishDirect(alive) then return end
            S.status.fish = L("lançando", "casting")
            for _ = 1, 3 do
                local p = lakePrompt()
                if p then usePrompt(p, CFG.FishCastHold or 0.85) end
                local t0 = tick()
                while tick() - t0 < 1.5 and not lineOut() do task.wait(0.05) end
                if lineOut() or not alive() then break end
            end
            if not lineOut() then
                S.status.fish = L("a linha não saiu", "the line did not go out")
                task.wait(1.5)
                return "fail"
            end
        end
        mark()
        S.status.fish = L("esperando o !", "waiting for the !")
        if not waitBite(math.max(CFG.FishBiteTimeout or 18, 18), alive) then
            if broke then
                S.status.fish = L("interrompido, recomeçando", "interrupted, starting over")
                task.wait(2)
                return
            end
            S.status.fish = L("sem fisgada, tentando de novo", "no bite, trying again")
            return "fail"
        end
        if not strike(alive) then
            S.status.fish = broke and L("interrompido, recomeçando", "interrupted, starting over")
                or L("o toque no ! não abriu a barra", "the tap on ! did not open the bar")
            task.wait(1.5)
            return not broke and "fail" or nil
        end
    else
        mark()
    end
    S.status.fish = L("puxando", "reeling") .. " (" .. methods()[route] .. ")"
    local ran, caught = reel(alive)
    if broke then
        S.status.fish = L("interrompido, não contei", "interrupted, not counted")
        task.wait(2)
    elseif caught then
        S.stats.fish = S.stats.fish + 1
        S.status.fish = L("pegou! total: ", "caught! total: ") .. S.stats.fish
        task.wait(1.2)
        openPresent()
    elseif ran then
        S.status.fish = L("o peixe escapou, não contei", "the fish got away, not counted")
        task.wait(1.5)
        return "fail"
    end
end

function S.pill()
    if S.pillOn then return end
    S.pillOn = true
    local gui = Instance.new("ScreenGui")
    gui.Name = "KV_" .. tostring(math.random(1e6))
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 55
    local l = Instance.new("TextLabel")
    l.AnchorPoint = Vector2.new(0.5, 0)
    l.Size = UDim2.new(0, 280, 0, 26)
    l.Position = UDim2.new(0.5, 0, 0, 78)
    l.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
    l.BackgroundTransparency = 0.18
    l.TextColor3 = Color3.fromRGB(235, 240, 255)
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 12
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Visible = false
    l.Parent = gui
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = l
    gui.Parent = K.getGuiParent()
    task.spawn(function()
        local idle = 0
        while idle < 3 and K.running ~= false do
            local text = {}
            if S.status.farm ~= "" then text[#text + 1] = "Farm: " .. S.status.farm end
            if S.status.race ~= "" then text[#text + 1] = L("Corrida: ", "Race: ") .. S.status.race end
            if S.status.fish ~= "" then text[#text + 1] = L("Pesca: ", "Fishing: ") .. S.status.fish end
            l.Visible = #text > 0
            l.Text = text[#text] or ""
            idle = #text == 0 and idle + 1 or 0
            task.wait(0.5)
        end
        gui:Destroy()
        S.pillOn = false
    end)
end

function S.setFish(on)
    if not on then
        cancel("fish")
        press(false)
        S.status.fish = ""
        return
    end
    local alive = begin("fish")
    S.status.fish = L("começando", "starting")
    S.pill()
    task.spawn(function()
        local fails = 0
        while alive() do
            local ok, err = pcall(fishOnce, alive)
            if not ok then K.log("pesca: " .. tostring(err)) press(false) task.wait(1) end
            fails = (ok and err == "fail") and fails + 1 or 0
            if fails >= 3 and alive() then
                S.setFish(false)
                say(L("Parei a pesca: 3 tentativas sem conseguir. Ligue Ler nomes da tela, pesque uma vez na mão e me mande o texto.", "Stopped fishing: 3 failed tries. Turn on Read screen names, fish once by hand and send me the text."), 10)
                break
            end
            task.wait(0.4)
        end
    end)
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

local MARK_WORDS = {"checkpoint", "check point", "racepoint", "waypoint"}
local END_WORDS = {"finishline", "finish line", "finish", "chegada", "endline"}

local function inRaceFolder(d)
    local cur = d
    while cur and cur ~= WS do
        if has(cur.Name, {"race", "racing", "corrida", "track", "kart", "sleigh"}) then return true end
        cur = cur.Parent
    end
    return false
end

local function solid(d)
    if d:IsA("BasePart") then return d end
    if d:IsA("Model") then return d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true) end
end

local function numberOf(name)
    return tonumber(string.match(name, "%d+"))
end

local function checkpoints()
    local best, finish = {}, nil
    local loose, seen = {}, {}
    for _, d in ipairs(WS:GetDescendants()) do
        local name = low(d.Name)
        if (d:IsA("Folder") or d:IsA("Model")) and has(name, MARK_WORDS) then
            local set = {}
            for _, c in ipairs(d:GetChildren()) do
                local part, n = solid(c), numberOf(c.Name)
                if part and n then set[#set + 1] = {part = part, n = n} end
            end
            if #set > #best then best = set end
        end
        if (d:IsA("BasePart") or d:IsA("Model")) and inRaceFolder(d) then
            local part = solid(d)
            if part and not seen[part] then
                if has(name, END_WORDS) then
                    finish, seen[part] = part, true
                elseif numberOf(name) and (has(name, MARK_WORDS) or string.match(name, "^cp%s*%d+$")) then
                    seen[part] = true
                    loose[#loose + 1] = {part = part, n = numberOf(name)}
                end
            end
        end
    end
    if #loose > #best then best = loose end
    table.sort(best, function(x, y) return x.n < y.n end)
    local order = {}
    for _, c in ipairs(best) do
        if c.part ~= finish then order[#order + 1] = c.part end
    end
    if finish then order[#order + 1] = finish end
    return order
end

local function touch(part)
    local r = K.getRoot()
    if r and firetouchinterest then
        pcall(firetouchinterest, r, part, 0)
        pcall(firetouchinterest, r, part, 1)
    end
end

local function flatOf(v)
    local f = Vector3.new(v.X, 0, v.Z)
    if f.Magnitude < 0.001 then return nil end
    return f.Unit
end

local function body()
    local root, hum = K.getRoot(), K.getHum()
    if not root then return nil end
    local _, seat = vehicleOf(hum)
    return seat or root, seat, hum
end

local function release(seat)
    if seat and seat:IsA("VehicleSeat") then
        seat.ThrottleFloat = 0
        seat.SteerFloat = 0
    end
end

local function steer(goal, speed, dt, seat, part, hum)
    local want = flatOf(goal - part.Position)
    if not want then return end
    local now = flatOf(part.CFrame.LookVector) or want
    local angle = math.atan2(now:Cross(want).Y, math.clamp(now:Dot(want), -1, 1))
    local limit = 3.4 * dt
    local turn = math.clamp(angle, -limit, limit)
    local heading = CFrame.Angles(0, turn, 0):VectorToWorldSpace(now)
    if seat then
        local pace = speed * math.clamp(1 - math.abs(angle) * 0.45, 0.35, 1)
        part.AssemblyLinearVelocity = Vector3.new(heading.X * pace, part.AssemblyLinearVelocity.Y, heading.Z * pace)
        part.AssemblyAngularVelocity = Vector3.new(0, math.clamp(angle * 4, -3.4, 3.4), 0)
        if seat:IsA("VehicleSeat") then
            seat.ThrottleFloat = 1
            seat.SteerFloat = math.clamp(-angle * 1.6, -1, 1)
        end
    elseif hum then
        hum:Move(want, false)
    end
end

local function driveTo(goal, speed, alive, near)
    local mark, markAt, stuck = nil, tick(), 0
    local t0 = tick()
    while alive() and tick() - t0 < 40 do
        local part, seat, hum = body()
        if not part or not K.isAlive(LP.Character) then return false end
        local d = goal - part.Position
        if Vector3.new(d.X, 0, d.Z).Magnitude < near and math.abs(d.Y) < 25 then return true end
        local dt = RS.Heartbeat:Wait()
        steer(goal, speed, dt, seat, part, hum)
        if tick() - markAt > 1.2 then
            if mark and (part.Position - mark).Magnitude < 4 then
                stuck = stuck + 1
                local back = flatOf(part.CFrame.LookVector)
                if back and seat then
                    release(seat)
                    part.AssemblyLinearVelocity = back * -25
                    task.wait(0.5)
                end
                if hum and not seat then hum.Jump = true end
                if stuck >= 3 then
                    release(seat)
                    return false
                end
            end
            mark, markAt = part.Position, tick()
        end
    end
    return false
end

local function route(goal)
    local part, seat = body()
    if not part then return {goal} end
    local ok, points = pcall(function()
        local path = game:GetService("PathfindingService"):CreatePath({AgentRadius = seat and 5 or 2, AgentHeight = 5, AgentCanJump = not seat})
        path:ComputeAsync(part.Position, goal)
        if path.Status ~= Enum.PathStatus.Success then return nil end
        return path:GetWaypoints()
    end)
    if not ok or not points or #points < 2 then return {goal} end
    local list = {}
    for i = 2, #points do list[#list + 1] = points[i].Position end
    list[#list + 1] = goal
    return list
end

local function followRacers(alive, speed)
    local trails, t0, sampled = {}, tick(), 0
    local lead, index = nil, 1
    S.status.race = L("seguindo quem está na pista", "following the other racers")
    while alive() and tick() - t0 < 150 do
        local part, seat, hum = body()
        if not part or not seat then break end
        local dt = RS.Heartbeat:Wait()
        if tick() - sampled > 0.15 then
            sampled = tick()
            for _, plr in ipairs(Players:GetPlayers()) do
                local h = plr ~= LP and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                local other = h and h.SeatPart
                if other and (other.Position - part.Position).Magnitude < 600 then
                    local trail = trails[plr] or {len = 0}
                    local last = trail[#trail]
                    if not last or (other.Position - last).Magnitude > 3 then
                        trail.len = trail.len + (last and (other.Position - last).Magnitude or 0)
                        trail[#trail + 1] = other.Position
                    end
                    trails[plr] = trail
                end
            end
        end
        if not lead or (index > #trails[lead] and tick() - sampled < 0.02) then
            local best = lead
            for plr, trail in pairs(trails) do
                if trail.len > 40 and (not best or trail.len > trails[best].len + 60) then best = plr end
            end
            if best and best ~= lead then
                lead, index = best, 1
                local near = math.huge
                for i, p in ipairs(trails[lead]) do
                    local gap = (p - part.Position).Magnitude
                    if gap < near then near, index = gap, i end
                end
            end
        end
        local trail = lead and trails[lead]
        if trail then
            while index <= #trail and (trail[index] - part.Position).Magnitude < 12 do index = index + 1 end
            local goal = trail[index]
            if goal then
                steer(goal, speed, dt, seat, part, hum)
            else
                release(seat)
            end
        end
        if not lead and tick() - t0 > 30 then break end
    end
    release(select(2, body()))
    return lead ~= nil
end

local function joinButton()
    local pg = playerGui()
    for _, g in ipairs(pg and pg:GetDescendants() or {}) do
        if (g:IsA("TextButton") or g:IsA("TextLabel")) and shown(g) then
            local t = low(g.Text)
            if has(t, {"join race", "enter race", "entrar na corrida"}) or ((t == "join" or t == "entrar") and inRaceFolder(g)) then
                return g
            end
        end
    end
end

local function seated()
    local hum = K.getHum()
    return hum and hum.SeatPart ~= nil
end

local function enterRace(alive)
    if seated() then return true end
    local btn = joinButton()
    if btn then
        pressButton(btn)
        task.wait(0.8)
        if seated() then return true end
    end
    local p, d = findPrompt(SPOTS.race.words)
    if p and p.Parent then
        local pos = partPos(p.Parent)
        if pos and d > (p.MaxActivationDistance or 10) then
            K.safeTeleport(CFrame.new(pos + Vector3.new(0, 3, 3)))
            task.wait(0.5)
        end
        usePrompt(p)
    elseif not btn then
        S.goSpot("race", true)
    end
    local t0 = tick()
    while alive() and tick() - t0 < 8 do
        if seated() then return true end
        local again = joinButton()
        if again then pressButton(again) end
        task.wait(0.4)
    end
    return btn ~= nil or p ~= nil
end

local function runRace(alive)
    if not K.getRoot() then return false end
    S.status.race = L("entrando na corrida", "joining the race")
    enterRace(alive)
    if CFG.RaceWaitGo ~= false and seated() then
        S.status.race = L("esperando o GO", "waiting for GO")
        waitGo(alive, 25)
    end
    local speed = math.clamp(CFG.RaceAutoSpeed or 110, 40, 300)
    local list = checkpoints()
    if #list == 0 then
        if seated() and followRacers(alive, speed) then return true end
        S.status.race = L("não achei a pista: use Ler nomes da tela durante a corrida", "track not found: use Read screen names during a race")
        return false
    end
    for i, part in ipairs(list) do
        if not alive() then return false end
        if part.Parent then
            S.status.race = L("checkpoint ", "checkpoint ") .. i .. "/" .. #list
            local points = route(part.Position)
            for j, point in ipairs(points) do
                if not driveTo(point, speed, alive, j == #points and 8 or 10) then
                    release(select(2, body()))
                    S.status.race = L("travei na pista, parei para não te bagunçar", "got stuck on the track, stopped so I don't shake you around")
                    return false
                end
            end
            touch(part)
        end
    end
    release(select(2, body()))
    S.stats.races = S.stats.races + 1
    S.status.race = L("chegou", "finished")
    return true
end

function S.setRace(on)
    if not on then
        cancel("race")
        S.status.race = ""
        return
    end
    local alive = begin("race")
    S.pill()
    task.spawn(function()
        repeat
            local ok, err = pcall(runRace, alive)
            if not ok then K.log("corrida: " .. tostring(err)) end
            task.wait(CFG.RaceCooldown or 4)
        until not alive() or CFG.RaceLoop == false
        if alive() then active.race = nil end
    end)
end

local DROP_WORDS = {"ginger", "cookie", "present", "gift", "orb", "shinji", "biscoito", "presente"}
local drops, visited, deathSpots = {}, setmetatable({}, {__mode = "k"}), {}
local dropConns = {}

local function collectable(d)
    if not (d:IsA("BasePart") or d:IsA("Model")) then return nil end
    local part = solid(d)
    if not part or part.Size.Magnitude > 12 then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and part:IsDescendantOf(plr.Character) then return nil end
    end
    if d:FindFirstAncestor("KovynBuild") or part:FindFirstAncestorOfClass("Tool") then return nil end
    local touchable = part:FindFirstChildOfClass("TouchTransmitter") or d:FindFirstChildWhichIsA("ProximityPrompt", true)
    local named = has(d.Name, DROP_WORDS) or (d.Parent ~= WS and d.Parent and has(d.Parent.Name, DROP_WORDS))
    if named and (touchable or not part.Anchored or part.Size.Magnitude < 7) then return part end
    if touchable then
        local now = os.clock()
        for _, s in ipairs(deathSpots) do
            if now - s[2] < 5 and (part.Position - s[1]).Magnitude < 18 then return part end
        end
    end
end

local function consider(d)
    local part = collectable(d)
    if part and (visited[part] or 0) < 3 then drops[part] = true end
end

local function watchDeaths()
    local function onChar(ch)
        local h = ch:WaitForChild("Humanoid", 5)
        if not h then return end
        dropConns[#dropConns + 1] = h.Died:Connect(function()
            local r = ch:FindFirstChild("HumanoidRootPart")
            if r then
                deathSpots[#deathSpots + 1] = {r.Position, os.clock()}
                if #deathSpots > 12 then table.remove(deathSpots, 1) end
            end
        end)
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            if p.Character then task.spawn(onChar, p.Character) end
            dropConns[#dropConns + 1] = p.CharacterAdded:Connect(onChar)
        end
    end
    dropConns[#dropConns + 1] = Players.PlayerAdded:Connect(function(p)
        dropConns[#dropConns + 1] = p.CharacterAdded:Connect(onChar)
    end)
end

local function nextDrop(from)
    local best, bd
    for part in pairs(drops) do
        if not part.Parent or (visited[part] or 0) >= 3 then
            drops[part] = nil
        else
            local d = (part.Position - from).Magnitude
            if d < 3000 and (not bd or d < bd) then best, bd = part, d end
        end
    end
    return best
end

local function collect(part)
    local root = K.getRoot()
    if not root then return end
    local home = root.CFrame
    K.collecting = true
    visited[part] = (visited[part] or 0) + 1
    local ok = pcall(function()
        for _ = 1, 6 do
            local r = K.getRoot()
            if not r or not part.Parent then break end
            r.CFrame = CFrame.new(part.Position + Vector3.new(0, 1.2, 0))
            r.AssemblyLinearVelocity = Vector3.zero
            touch(part)
            RS.Heartbeat:Wait()
        end
        local prompt = part.Parent and part.Parent:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and prompt.Enabled then usePrompt(prompt) end
    end)
    if ok and not part.Parent then S.stats.drops = S.stats.drops + 1 end
    local r = K.getRoot()
    if r and not (K.mods.arena and K.mods.arena.farmIsOn and K.mods.arena.farmIsOn()) then r.CFrame = home end
    K.collecting = false
end

local function stopWatch()
    for _, c in ipairs(dropConns) do c:Disconnect() end
    dropConns, drops = {}, {}
end

local function startWatch(alive)
    stopWatch()
    watchDeaths()
    dropConns[#dropConns + 1] = WS.DescendantAdded:Connect(function(d)
        task.delay(0.15, function() if alive() and d.Parent then consider(d) end end)
    end)
    task.spawn(function()
        for i, d in ipairs(WS:GetDescendants()) do
            if i % 3000 == 0 then task.wait() end
            if not alive() then return end
            consider(d)
        end
    end)
end

local function grabNearest()
    local root = K.getRoot()
    local part = root and K.isAlive(LP.Character) and nextDrop(root.Position)
    if not part then return false end
    S.status.farm = L("pegando ", "picking up ") .. part.Name
    collect(part)
    return true
end

function S.setDrops(on)
    if not on then
        cancel("drops")
        stopWatch()
        K.collecting = false
        S.status.farm = ""
        return
    end
    local alive = begin("drops")
    S.pill()
    startWatch(alive)
    task.spawn(function()
        while alive() do
            if grabNearest() then
                task.wait(0.1)
            else
                S.status.farm = L("esperando drop", "waiting for drops")
                task.wait(0.4)
            end
            openPresent()
        end
    end)
end

local function lowTarget()
    local limit = (CFG.EvKillHp or 45) / 100
    local root = K.getRoot()
    local best, score
    for _, p in ipairs(Players:GetPlayers()) do
        local ch = p ~= LP and p.Character
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        if root and h and r and h.Health > 0 and h.MaxHealth > 0 and r.Position.Y > -80
            and not ch:FindFirstChildOfClass("ForceField") and not ch:FindFirstChild("AbsoluteImmortal") and not ch:FindFirstChild("Counter") then
            local frac = h.Health / h.MaxHealth
            if frac <= limit then
                local value = frac * 1000 + (r.Position - root.Position).Magnitude * 0.2
                if not score or value < score then best, score = {char = ch, hum = h, root = r, name = p.Name}, value end
            end
        end
    end
    return best
end

local function finish(e, alive)
    local t0, lastM1, lastSkill, n, angle = tick(), 0, 0, 0, 0
    local back = K.getRoot() and K.getRoot().CFrame
    K.farming = true
    while alive() and tick() - t0 < 9 do
        local r, hum = K.getRoot(), K.getHum()
        if not r or not hum or hum.Health <= 0 or not e.root.Parent or e.hum.Health <= 0 then break end
        if hum.Health / math.max(hum.MaxHealth, 1) < 0.2 then break end
        local dt = RS.Heartbeat:Wait()
        angle = angle + dt * 14
        local at = e.root.Position + e.root.AssemblyLinearVelocity * 0.1
        local spot = at + Vector3.new(math.cos(angle) * 3.5, 0, math.sin(angle) * 3.5)
        r.CFrame = CFrame.lookAt(spot, Vector3.new(at.X, spot.Y, at.Z))
        r.AssemblyLinearVelocity = Vector3.zero
        if tick() - lastM1 > 0.28 then lastM1 = tick() K.m1() end
        if tick() - lastSkill > 1.1 then
            lastSkill = tick()
            n = n % 4 + 1
            K.skill(n)
        end
    end
    K.farming = false
    local dead = not e.hum.Parent or e.hum.Health <= 0
    if dead then
        S.stats.kills = (S.stats.kills or 0) + 1
        task.wait(0.5)
        for _ = 1, 4 do if not grabNearest() then break end end
    end
    local r = K.getRoot()
    if r and back and not dead then r.CFrame = back end
end

local nextRace = 0

function S.setGingerFarm(on)
    if not on then
        cancel("ginger")
        cancel("fish")
        stopWatch()
        press(false)
        K.farming, K.collecting = false, false
        S.status.farm, S.status.race, S.status.fish = "", "", ""
        return
    end
    local alive = begin("ginger")
    S.pill()
    startWatch(alive)
    task.spawn(function()
        while alive() do
            local ok, err = pcall(function()
                local hum = K.getHum()
                if not K.isAlive(LP.Character) or not hum then return task.wait(1) end
                if grabNearest() then return end
                openPresent()
                if CFG.EvGingerRace ~= false and tick() >= nextRace then
                    local won = runRace(alive)
                    nextRace = tick() + (won and 20 or 75)
                    return
                end
                if hum.Health / math.max(hum.MaxHealth, 1) < 0.25 then
                    S.status.farm = L("vida baixa, esperando curar", "low health, waiting to heal")
                    local r = K.getRoot()
                    if r then r.CFrame = r.CFrame + Vector3.new(0, 250, 0) end
                    local t0 = tick()
                    while alive() and tick() - t0 < 8 and hum.Parent and hum.Health / hum.MaxHealth < 0.5 do
                        local me = K.getRoot()
                        if me then me.AssemblyLinearVelocity = Vector3.zero end
                        task.wait()
                    end
                    if r and r.Parent then r.CFrame = r.CFrame - Vector3.new(0, 250, 0) end
                    return
                end
                local e = CFG.EvGingerKill ~= false and lowTarget()
                if e then
                    S.status.farm = L("finalizando ", "finishing ") .. e.name
                    finish(e, alive)
                    return
                end
                S.status.farm = L("ninguém com pouca vida, esperando", "nobody low on health, waiting")
                if CFG.EvGingerFish and tick() < nextRace then
                    fishOnce(alive)
                else
                    task.wait(0.3)
                end
            end)
            if not ok then K.log("farm: " .. tostring(err)) K.farming, K.collecting = false, false task.wait(1) end
            task.wait(0.05)
        end
    end)
end

function S.grabAll()
    task.spawn(function()
        local found = {}
        for i, d in ipairs(WS:GetDescendants()) do
            if i % 3000 == 0 then task.wait() end
            local part = collectable(d)
            if part then found[part] = true end
        end
        local count = 0
        for part in pairs(found) do
            if part.Parent and K.isAlive(LP.Character) then
                collect(part)
                count = count + 1
                task.wait(0.05)
            end
        end
        say(L("Itens visitados: ", "Items visited: ") .. count)
    end)
end

function S.finishRace()
    task.spawn(function()
        local list = checkpoints()
        if #list == 0 then
            say(L("Não achei os checkpoints.", "No checkpoints found."))
            return
        end
        for _, part in ipairs(list) do
            local root = K.getRoot()
            if not root then return end
            if part.Parent then
                local car = vehicleOf(K.getHum())
                local cf = CFrame.new(part.Position + Vector3.new(0, 1.5, 0))
                if car then car:PivotTo(cf) else root.CFrame = cf end
                touch(part)
                task.wait(0.12)
            end
        end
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

local function number(v)
    local raw = tostring(v):gsub("<[^>]->", ""):gsub("[%s%.,]", "")
    return tonumber(raw:match("%d+"))
end

local function valueOf(inst)
    if inst:IsA("ValueBase") then return number(inst.Value) end
    if inst:IsA("TextLabel") or inst:IsA("TextButton") then return number(inst.Text) end
end

local function byPath(path)
    local cur = game
    for name in string.gmatch(path, "[^\1]+") do
        cur = cur and cur:FindFirstChild(name)
    end
    return cur
end

local function pathOf(inst)
    local parts = {}
    while inst and inst ~= game do
        table.insert(parts, 1, inst.Name)
        inst = inst.Parent
    end
    return table.concat(parts, "\1")
end

function S.calibrate(text)
    local want = number(text)
    if not want then return end
    local found
    for _, root in ipairs({LP, K.Services.ReplicatedStorage}) do
        for _, d in ipairs(root and root:GetDescendants() or {}) do
            local ok, v = pcall(valueOf, d)
            if ok and v == want and (not found or has(d.Name, {"ginger", "cookie", "currency", "balance"})) then found = d end
        end
    end
    if found then
        data.balance = pathOf(found)
        save()
        say(L("Contador ligado ao saldo: ", "Counter linked to the balance: ") .. found.Name)
    else
        say(L("Não achei esse número no jogo. Abra a loja de Natal e tente de novo.", "That number was not found. Open the Christmas shop and try again."), 6)
    end
end

function S.gingerbread()
    if data.balance then
        local d = byPath(data.balance)
        if d then
            local v = valueOf(d)
            if v then return v end
        end
    end
    local words = {"ginger", "cookie"}
    for _, d in ipairs(LP:GetDescendants()) do
        if d:IsA("ValueBase") and has(d.Name, words) then
            local v = number(d.Value)
            if v then return v end
        end
    end
    for k, v in pairs(LP:GetAttributes()) do
        if has(k, words) and number(v) then return number(v) end
    end
    local pg = playerGui()
    for _, g in ipairs(pg and pg:GetDescendants() or {}) do
        if g:IsA("TextLabel") then
            local path = g.Name .. " " .. g.Parent.Name .. " " .. (g.Parent.Parent and g.Parent.Parent.Name or "")
            if has(path, words) or has(g.Text, {"gingerbread"}) then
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
        .. " · " .. L("corridas ", "races ") .. S.stats.races .. " · " .. L("drops ", "drops ") .. S.stats.drops
        .. " · " .. L("abates ", "KOs ") .. S.stats.kills
    for _, k in ipairs({"farm", "fish", "race", "boss"}) do
        if S.status[k] ~= "" then
            local label = k == "farm" and "Farm" or k == "fish" and L("Pesca", "Fishing") or k == "race" and L("Corrida", "Race") or L("Chefe", "Boss")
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
    S.setGingerFarm(false)
    S.setFish(false)
    S.setDrops(false)
    S.setRace(false)
    S.setBoss(false)
    S.setNoRain(false)
    S.setReader(false)
end

return S
