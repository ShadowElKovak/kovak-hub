local K = shared.Kovak
local S = {}
K.mods.variant = S

local UIS = game:GetService("UserInputService")
local CFG = K.CFG
local LP = K.LP
local VIM = K.Services.VirtualInputManager
local Http = K.Services.HttpService

local FILE = "KovakHUB_Variantes.json"
local function L(pt, en) return (K.getLang and K.getLang() == "en") and en or pt end

local MOVES = {
    {"Flowing Water", 0.45},
    {"Crushing Pull", 0.35},
    {"Stone Coffin", 0.6},
    {"Terrible Tornado", 0.35},
    {"Death Counter", 0.15},
    {"Explosive Shuriken", 0.35},
    {"Trinity Tear", 0.35},
    {"Quick Slice", 0.3},
    {"Sunset", 0.35},
    {"Homerun", 0.15},
    {"Home Run", 0.15},
    {"Death Blow", 0.25},
}
local DEFAULT = {}
for _, m in ipairs(MOVES) do
    DEFAULT[string.lower(m[1])] = m[2]
end
S.MOVES = MOVES
local RAGE_TOOLS = {"Thrashing", "Twister", "Foul Play"}

local learned = {}
pcall(function()
    if isfile and isfile(FILE) then
        local d = Http:JSONDecode(readfile(FILE))
        if type(d) == "table" then learned = d end
    end
end)
local function save()
    pcall(function() writefile(FILE, Http:JSONEncode(learned)) end)
end

local ownPressAt = 0
local pending
S.last = ""

local function mobileButton()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    for _, g in ipairs(pg:GetDescendants()) do
        if g:IsA("GuiButton") and g.Visible and g.AbsoluteSize.X > 0 then
            local n = string.lower(g.Name .. " " .. g.Parent.Name)
            if string.find(n, "special", 1, true) then return g end
        end
    end
end

function S.press(hold)
    hold = hold or 0.06
    ownPressAt = tick()
    if K.hasSlot("Special") and K.fireSlot("Special") then return end
    if K.IS_MOBILE then
        local b = mobileButton()
        if b then
            local p = b.AbsolutePosition + b.AbsoluteSize / 2
            local inset = K.Services.GuiService:GetGuiInset()
            pcall(function() VIM:SendMouseButtonEvent(p.X, p.Y + inset.Y, 0, true, game, 0) end)
            task.wait(hold)
            pcall(function() VIM:SendMouseButtonEvent(p.X, p.Y + inset.Y, 0, false, game, 0) end)
            return
        end
    end
    K.key(Enum.KeyCode.R, hold)
end

local function delayFor(name)
    local key = string.lower(name)
    if learned[key] then return learned[key] end
    if DEFAULT[key] then return DEFAULT[key] end
    if CFG.VarAll then return (CFG.VarDelay or 350) / 1000 end
end

local lastMove, lastMoveAt = "", 0
function S.onMove(name)
    if not name or name == "" then return end
    if name == lastMove and tick() - lastMoveAt < 0.4 then return end
    lastMove, lastMoveAt = name, tick()
    if CFG.VarLearn then
        pending = {name = name, at = tick()}
        S.last = name .. L(": agora aperte o especial", ": now press the special")
        return
    end
    if not CFG.AutoVariant then return end
    local d = delayFor(name)
    if not d then return end
    S.last = name .. string.format(" +%.2fs", d)
    task.delay(d, function()
        if CFG.AutoVariant and K.isAlive(LP.Character) then S.press() end
    end)
end

local function learnPress()
    if not CFG.VarLearn or not pending or tick() - ownPressAt < 0.3 then return end
    local d = tick() - pending.at
    if d <= 6 then
        learned[string.lower(pending.name)] = math.floor(d * 100 + 0.5) / 100
        save()
        K.notify(L("Variante", "Variant"), pending.name .. string.format(L(": especial depois de %.2f s", ": special after %.2f s"), d), 4)
        S.last = ""
    end
    pending = nil
end

local function onRemote(args)
    local a = args and args[1]
    if type(a) ~= "table" then return end
    if a.Goal == "Console Move" and typeof(a.Tool) == "Instance" then
        S.onMove(a.Tool.Name)
    elseif a.Key == Enum.KeyCode.R and a.Goal == "KeyPress" then
        learnPress()
    end
end

local KEY_SLOT = {One = 1, Two = 2, Three = 3, Four = 4}
local wired, inputConn = false, nil
local function refresh()
    local want = CFG.AutoVariant or CFG.VarLearn
    if want and not wired then
        wired = true
        if K.CAN_RECORD and K.watchSkills(true) then K.on("REMOTE_OUT", onRemote) end
        inputConn = UIS.InputBegan:Connect(function(input, gp)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if input.KeyCode == Enum.KeyCode.R and not gp then learnPress() return end
            local n = KEY_SLOT[input.KeyCode.Name]
            if n and not gp then
                local t = K.toolByHotbar(n)
                if t then S.onMove(t.Name) end
            end
        end)
    elseif not want and wired then
        wired = false
        pcall(K.off, "REMOTE_OUT", onRemote)
        if inputConn then inputConn:Disconnect() inputConn = nil end
        pending = nil
        S.last = ""
    end
end

function S.setAuto(on) CFG.AutoVariant = on and true or false refresh() end
function S.setLearn(on) CFG.VarLearn = on and true or false refresh() end

function S.forget()
    learned = {}
    save()
    K.notify(L("Variante", "Variant"), L("Tempos aprendidos apagados.", "Learned timings cleared."), 3)
end

function S.summary()
    local out = {}
    for name, d in pairs(learned) do out[#out + 1] = name .. " " .. string.format("%.2fs", d) end
    table.sort(out)
    if #out == 0 then return L("Nenhum tempo aprendido ainda.", "No timing learned yet.") end
    return table.concat(out, "\n")
end

local function hasTool(names)
    local bp = LP:FindFirstChildOfClass("Backpack")
    for _, holder in ipairs({bp, LP.Character}) do
        for _, n in ipairs(names) do
            if holder and holder:FindFirstChild(n) then return true end
        end
    end
    return false
end

local oldSkill = K.skill
K.skill = function(n)
    local tool = (CFG.AutoVariant and n) and K.toolByHotbar(n)
    oldSkill(n)
    if tool then S.onMove(tool.Name) end
end

local rageToken = 0
function S.setRage(on)
    CFG.AutoRage = on and true or false
    rageToken = rageToken + 1
    if not on then return end
    local token = rageToken
    task.spawn(function()
        local nextAt = 0
        while token == rageToken do
            task.wait(0.3)
            local hum = K.getHum()
            if hum and hum.Health > 0 and tick() >= nextAt and hasTool({"Homerun", "Home Run", "Death Blow", "Brutal Beatdown", "Grand Slam", "Foul Ball", "Beatdown"})
                and not hasTool(RAGE_TOOLS) and hum.Health / hum.MaxHealth * 100 >= (CFG.RageHp or 60) then
                S.press(CFG.RageHold or 2)
                nextAt = tick() + 4
            end
        end
    end)
end

function S.stopAll()
    S.setAuto(false)
    S.setLearn(false)
    S.setRage(false)
end

return S
