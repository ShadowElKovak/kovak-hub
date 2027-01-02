local K = shared.Kovak
local mods = K.mods
local CFG = K.CFG
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

if K.UI and K.UI.destroy then pcall(K.UI.destroy) end

local WindUI = mods.kui
if not WindUI then
    K.notify("Kovyn HUB", "kui.lua não foi carregado. Suba o arquivo no GitHub.", 8)
    return
end
K.UILib = WindUI

local function hex(h) return Color3.fromHex(h) end
do
    local function mk(name, bg, side, dialog, el, outline, text, muted, primary, second, icon, rule, margin, mark, note, cover)
        WindUI:AddTheme({
            Name = name, Background = hex(bg), Sidebar = hex(side), Dialog = hex(dialog), ElementBackground = hex(el), Outline = hex(outline),
            Text = hex(text), Placeholder = hex(muted), Primary = hex(primary), Primary2 = hex(second), Toggle = hex(primary), Icon = hex(icon),
            Accent = hex("#ffe25a"), Rule = hex(rule), Margin = hex(margin), Mark = hex(mark), Note = hex(note), Cover = hex(cover),
        })
    end
    mk("Caderno preto", "#1f2027", "#17181d", "#26272f", "#2b2c35", "#8e93a8", "#ecebe4", "#9ea1b0", "#a897ff", "#ff8b98", "#d8d6cc", "#39425a", "#8a4750", "#6d5f17", "#3b3822", "#101014")
    mk("Caderno kraft", "#e8d4ad", "#d9c294", "#f0e0bd", "#f6e9cc", "#8a7658", "#33261a", "#6e5c42", "#8a3b1f", "#1f5f8b", "#4a3a28", "#c4a878", "#b4533c", "#ffd84d", "#fff3b8", "#5a3d22")
    mk("Caderno menta", "#f1f8f4", "#e2efe8", "#f8fcfa", "#ffffff", "#8fae9f", "#173328", "#5c7a6d", "#0f8a68", "#d9534f", "#285040", "#c2e0d3", "#e89a9a", "#c8f56a", "#e4ffc2", "#12503d")
    mk("Caderno rosa", "#fff5f7", "#fbe6ec", "#fffafb", "#ffffff", "#c29aa8", "#3d1f2e", "#8a6272", "#c2417c", "#7a4fd0", "#5a3345", "#f0cdd9", "#e8858d", "#ffc2d8", "#ffe0ec", "#8a2c58")
end

if CFG.UIRev ~= 10 then
    if CFG.UIRev ~= 6 and CFG.UIRev ~= 7 and CFG.UIRev ~= 8 and CFG.UIRev ~= 9 then CFG.GhostMode = "no lugar" end
    CFG.UITheme = "Caderno"
    CFG.MenuBgTransparency = 100
    CFG.MenuSnow = false
    CFG.UIRev = 10
    pcall(function() K.saveConfig() end)
end

local ACCENTS = {
    {"tema", hex("#5a5560"), hex("#8b8590")}, {"ametista", hex("#a86be0"), hex("#e2a9f1")}, {"oceano", hex("#2f80ed"), hex("#38d5e8")},
    {"esmeralda", hex("#12a67a"), hex("#6ee7b7")}, {"rubi", hex("#e11d48"), hex("#fb7185")}, {"ouro", hex("#d98a0b"), hex("#f7c948")},
    {"rosa", hex("#e0408c"), hex("#ff9ecb")}, {"neon", hex("#7c5cff"), hex("#22d3ee")},
}
local function useAccent(name)
    for _, a in ipairs(ACCENTS) do
        if a[1] == name and name ~= "tema" then WindUI:SetAccent(a[2], a[3]) return end
    end
    WindUI:SetAccent(nil)
end
if CFG.UIAccent == nil then CFG.UIAccent = "tema" end

local LANG = "pt"
K.ptOf = K.ptOf or {}
local function T(pt, en)
    if LANG ~= "en" then return pt end
    K.ptOf[en] = pt
    return en
end
function K.getLang() return LANG end

local function safeGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC = pcall(function() return game:GetService("CoreGui").Name end)
    if okC then return game:GetService("CoreGui") end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local TweenService = game:GetService("TweenService")

local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function askMode()
    local done = false
    local chosen = "normal"
    local function hex(h) return Color3.fromHex(h) end
    local PAPER, INK, MUTED, VIOLET = hex("#f7f6f0"), hex("#22263f"), hex("#6f7487"), hex("#5a3fd0")
    local TITLE, HAND, PEN = Enum.Font.PermanentMarker, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold

    local gui = Instance.new("ScreenGui")
    gui.Name = "KovynModal"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = safeGuiParent()

    local function box(class, parent, props, radius)
        local o = Instance.new(class)
        if class ~= "UIScale" then o.BorderSizePixel = 0 end
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        if radius then Instance.new("UICorner", o).CornerRadius = radius == true and UDim.new(1, 0) or UDim.new(0, radius) end
        return o
    end
    local function words(parent, text, size, font, color, props)
        props.BackgroundTransparency, props.Text, props.TextSize, props.Font, props.TextColor3 = 1, text, size, font, color
        return box("TextLabel", parent, props)
    end

    local dim = box("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#15162a"), BackgroundTransparency = 1})

    local W, H = 380, 330
    local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    local fit = 1
    if view and view.X > 10 then fit = math.max(0.55, math.min(1, (view.X - 36) / W, (view.Y - 30) / H)) end

    local book = box("Frame", dim, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1, Rotation = 3})
    local scale = box("UIScale", book, {Scale = fit * 0.9})
    tween(book, 0.5, {Position = UDim2.fromScale(0.5, 0.5), Rotation = 0}, Enum.EasingStyle.Back)
    tween(scale, 0.4, {Scale = fit}, Enum.EasingStyle.Back)
    box("Frame", book, {Size = UDim2.new(1, 14, 1, 14), Position = UDim2.fromOffset(-10, -6), BackgroundColor3 = hex("#3b2c78")}, 10)
    local card = box("Frame", book, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPER}, 5)
    box("Frame", card, {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundColor3 = hex("#e8858d")})
    for i = 0, 8 do
        local y = 18 + i * 35
        box("Frame", book, {Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(10, y), BackgroundColor3 = hex("#3b2c78"), ZIndex = 3}, true)
        box("Frame", book, {Size = UDim2.fromOffset(24, 5), Position = UDim2.fromOffset(-10, y + 2), BackgroundColor3 = hex("#aab0c4"), ZIndex = 4}, true)
    end

    words(card, T("Como você quer jogar?", "How do you want to play?"), 21, TITLE, INK,
        {Size = UDim2.new(1, -52, 0, 30), Position = UDim2.fromOffset(44, 16), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = false})
    words(card, T("dá para trocar depois na aba Conta", "you can change it later in the Account tab"), 15, HAND, MUTED,
        {Size = UDim2.new(1, -52, 0, 18), Position = UDim2.fromOffset(46, 48), TextXAlignment = Enum.TextXAlignment.Left})

    local opts = {
        {"lite", "LITE", T("menos funções, para aparelho fraco", "fewer features, for weak devices"), hex("#cfe8ff"), -1.5},
        {"normal", "NORMAL", T("todas as funções padrão", "all standard features"), hex("#d5f2cf"), 1},
        {"ultra", "ULTRA", T("tudo, mais o pacote extra", "everything plus the extra pack"), hex("#fff0a3"), -1},
    }
    local rows = {}
    local function refresh()
        for code, r in pairs(rows) do
            local sel = code == chosen
            r.ring.Visible, r.tick.Visible = sel, sel
            tween(r.btn, 0.25, {Rotation = sel and 0 or r.tilt}, Enum.EasingStyle.Back)
        end
    end
    for i, o in ipairs(opts) do
        local b = box("TextButton", card, {Size = UDim2.new(1, -66, 0, 58), Position = UDim2.fromOffset(46, 78 + (i - 1) * 66),
            Text = "", AutoButtonColor = false, BackgroundColor3 = o[4], Rotation = o[5]}, 2)
        local square = box("Frame", b, {Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(12, 17), BackgroundTransparency = 1, Rotation = -4}, 3)
        local edge = Instance.new("UIStroke")
        edge.Color, edge.Thickness = INK, 2
        edge.Parent = square
        local tick = mods.kui.ink(b, "check", VIOLET, {Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(10, 4), ZIndex = 3, Visible = false})
        words(b, o[2], 20, TITLE, INK, {Size = UDim2.new(1, -54, 0, 24), Position = UDim2.fromOffset(48, 6), TextXAlignment = Enum.TextXAlignment.Left})
        words(b, o[3], 16, HAND, INK, {Size = UDim2.new(1, -54, 0, 18), Position = UDim2.fromOffset(48, 33), TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd})
        local ring = box("Frame", b, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 10, 1, 8),
            BackgroundTransparency = 1, Rotation = i == 2 and -0.8 or 0.8, Visible = false}, 22)
        local loop = Instance.new("UIStroke")
        loop.Color, loop.Thickness = VIOLET, 3
        loop.Parent = ring
        rows[o[1]] = {btn = b, ring = ring, tick = tick, tilt = o[5]}
        b.MouseButton1Click:Connect(function() chosen = o[1] refresh() end)
    end
    refresh()

    local go = box("TextButton", card, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 278), Size = UDim2.fromOffset(160, 40),
        BackgroundColor3 = VIOLET, Font = PEN, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), Text = T("Continuar", "Continue"), Rotation = -1}, 8)
    go.MouseButton1Click:Connect(function()
        if done then return end
        pcall(writefile, "KovakHUB_Mode.txt", chosen)
        done = true
        tween(book, 0.35, {Position = UDim2.fromScale(0.5, -0.4), Rotation = -5}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(dim, 0.35, {BackgroundTransparency = 1})
        task.delay(0.4, function() gui:Destroy() end)
    end)
    while not done do task.wait(0.1) end
    return chosen
end

if shared.KovakLang == "en" or shared.KovakLang == "pt" then
    LANG = shared.KovakLang
else
    pcall(function()
        local v = isfile("KovakHUB_Lang.txt") and readfile("KovakHUB_Lang.txt") or nil
        if v == "en" or v == "pt" then LANG = v end
    end)
end

if not K.KEY_CLASS then
    if shared.KovakLoadHide then pcall(shared.KovakLoadHide) end
    mods.keyui.ask(T)
    if not K.KEY_CLASS then
        if shared.KovakLoadResume then pcall(shared.KovakLoadResume) end
        return
    end
end

local MODE = "normal"
do
    local saved
    pcall(function() saved = isfile("KovakHUB_Mode.txt") and readfile("KovakHUB_Mode.txt") or nil end)
    if saved == "lite" or saved == "normal" or saved == "ultra" then MODE = saved else MODE = askMode() end
end
K.MODE = MODE
if shared.KovakLoadResume then pcall(shared.KovakLoadResume) end
local BG_IDS = {lite = "89696692377381", normal = "106130959455775", ultra = "128008937859953"}
local BG_ID = BG_IDS[K.MODE] or BG_IDS.normal
if CFG.MenuBgTransparency == nil then CFG.MenuBgTransparency = 100 end
local showPicture = CFG.MenuBgTransparency < 100
if CFG.MenuLights == nil then CFG.MenuLights = false end

local Window = WindUI:CreateWindow({
    Title = "Kovyn HUB",
    Subtitle = "The Strongest Battlegrounds • " .. K.VERSION,
    Background = "rbxthumb://type=Asset&id=" .. BG_ID .. "&w=768&h=432",
    BackgroundImageTransparency = CFG.MenuBgTransparency / 100,
    Banner = showPicture and ("rbxthumb://type=Asset&id=" .. BG_ID .. "&w=768&h=432") or nil,
    BannerSub = "The Strongest Battlegrounds  ·  " .. K.VERSION,
    Emblem = showPicture and ("rbxthumb://type=Asset&id=" .. BG_ID .. "&w=150&h=150") or nil,
    Theme = (type(CFG.UITheme) == "string" and WindUI.themes[CFG.UITheme]) and CFG.UITheme or "Caderno",
    CloseTitle = T("Fechar o Kovyn HUB?", "Close Kovyn HUB?"),
    CloseText = T("Todas as funções ligadas serão desligadas.", "Every enabled feature will be turned off."),
    CloseYes = T("Fechar e desligar tudo", "Close and turn everything off"),
    CloseNo = T("Cancelar", "Cancel"),
})

useAccent(CFG.UIAccent)
if not CFG.MenuLights then Window:SetLights(false) end
if CFG.MenuSnow == false then Window:SetSnow(false) end

do
    local TR_KEYS = {"Title", "Desc", "Placeholder", "Content", "Name"}
    local function trCfg(cfg)
        if type(cfg) == "table" then
            if LANG == "en" then
                for _, k in ipairs(TR_KEYS) do
                    if type(cfg[k]) == "string" then cfg[k] = K.tr(cfg[k]) end
                end
            end

            local cb = cfg.Callback
            if type(cb) == "function" then
                local label = tostring(cfg.Title or cfg.Name or "?")
                cfg.Callback = function(...)
                    local ok, err = pcall(cb, ...)
                    if not ok and K.logError then K.logError("UI: " .. label, err) end
                end
            end
        end
        return cfg
    end
    local function wrapObj(obj, depth)
        return setmetatable({}, {
            __index = function(_, key)
                local v = obj[key]
                if type(v) == "function" then
                    return function(_, ...)
                        local args = {...}
                        trCfg(args[1])
                        local r = v(obj, table.unpack(args, 1, select("#", ...)))
                        if (key == "Tab" or key == "Section") and type(r) == "table" and depth < 3 then return wrapObj(r, depth + 1) end
                        return r
                    end
                end
                return v
            end,
            __newindex = function(_, key, val) obj[key] = val end,
        })
    end
    Window = wrapObj(Window, 0)
end

pcall(function() Window:SetToggleKey(Enum.KeyCode.RightShift) end)
pcall(function() Window:Tag({Title = K.VERSION}) end)

if mods.sukuna and mods.sukuna.init then mods.sukuna.init() end
K.broadcastTier()

local statusHandlers = {}
local slotHandlers = {}
local animHandlers = {}
local emoteHandlers = {}
local uiToggles = {}
local startFarm

local function copyDiscord()
    if K.copyText(K.DISCORD_INVITE) then
        K.notify("Kovyn", "Discord copiado.", 3)
    else
        K.notify("Kovyn", "Sem setclipboard no executor. Link: " .. K.DISCORD_INVITE, 8)
    end
end

K.PREMIUM_AD = {price = "500 ROBUX", minGapMin = 90, chance = 0.35}
local premAdGui
function K.closePremiumAd()
    if premAdGui then pcall(function() premAdGui:Destroy() end) premAdGui = nil end
end
function K.showPremiumAd()
    K.closePremiumAd()
    local TSv, RSv = K.Services.TweenService, K.Services.RunService
    local ok, err = pcall(function()
        local sg = Instance.new("ScreenGui")
        sg.Name = "KovynPremiumAd" sg.ResetOnSpawn = false sg.DisplayOrder = 90 sg.IgnoreGuiInset = true
        pcall(function() sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
        sg.Parent = K.getGuiParent()
        premAdGui = sg
        local conns = {}
        local function close()
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            if premAdGui == sg then premAdGui = nil end
            pcall(function() sg:Destroy() end)
        end
        local dim = Instance.new("TextButton")
        dim.Size = UDim2.fromScale(1, 1) dim.BackgroundColor3 = Color3.new(0, 0, 0) dim.BackgroundTransparency = 0.35
        dim.Text = "" dim.AutoButtonColor = false dim.Parent = sg

        local card = Instance.new("Frame")
        card.AnchorPoint = Vector2.new(0.5, 0.5) card.Position = UDim2.fromScale(0.5, 0.5)
        card.Size = UDim2.fromOffset(330, 420) card.BackgroundColor3 = Color3.fromRGB(12, 8, 24)
        card.ClipsDescendants = true card.Parent = sg
        local lim = Instance.new("UISizeConstraint") lim.MaxSize = Vector2.new(360, 440) lim.Parent = card
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 20)
        local bgGrad = Instance.new("UIGradient", card)
        bgGrad.Color = ColorSequence.new(Color3.fromRGB(34, 12, 64), Color3.fromRGB(8, 6, 20))
        bgGrad.Rotation = 90
        local st = Instance.new("UIStroke", card) st.Thickness = 2.5 st.Color = Color3.new(1, 1, 1)
        local stg = Instance.new("UIGradient", st)
        stg.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 90)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 90, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 90)),
        })

        math.randomseed(os.clock() * 1000)
        for i = 1, 16 do
            local sp = Instance.new("Frame")
            local sz = math.random(4, 8)
            sp.Size = UDim2.fromOffset(sz, sz) sp.Rotation = 45 sp.BorderSizePixel = 0
            sp.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 220, 110) or Color3.fromRGB(200, 130, 255)
            sp.BackgroundTransparency = 1 sp.Parent = card
            task.spawn(function()
                task.wait(math.random() * 2)
                while sp.Parent do
                    local x = math.random(10, 310)
                    sp.Position = UDim2.fromOffset(x, 420)
                    sp.BackgroundTransparency = 0.2
                    local dur = 2.5 + math.random() * 2
                    local tw = TSv:Create(sp, TweenInfo.new(dur, Enum.EasingStyle.Sine), {Position = UDim2.fromOffset(x + math.random(-30, 30), math.random(20, 140)), BackgroundTransparency = 1})
                    tw:Play() tw.Completed:Wait()
                end
            end)
        end

        local titleHolder = Instance.new("Frame")
        titleHolder.BackgroundTransparency = 1 titleHolder.Position = UDim2.fromOffset(0, 26) titleHolder.Size = UDim2.new(1, 0, 0, 40)
        titleHolder.Parent = card
        local tl = Instance.new("UIListLayout", titleHolder)
        tl.FillDirection = Enum.FillDirection.Horizontal tl.HorizontalAlignment = Enum.HorizontalAlignment.Center
        tl.VerticalAlignment = Enum.VerticalAlignment.Center tl.Padding = UDim.new(0, 2)
        local letters = {}
        for _, ch in ipairs(string.split("KOVYN PREMIUM", "")) do
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1 l.Size = UDim2.fromOffset(ch == " " and 10 or 22, 40)
            l.Text = ch l.Font = Enum.Font.GothamBlack l.TextSize = 28 l.TextColor3 = Color3.new(1, 1, 1)
            l.Parent = titleHolder
            local ls = Instance.new("UIStroke", l) ls.Thickness = 1.5 ls.Color = Color3.fromRGB(30, 10, 60)
            table.insert(letters, l)
        end
        local t0 = os.clock()
        table.insert(conns, RSv.RenderStepped:Connect(function()
            local t = os.clock() - t0
            for i, l in ipairs(letters) do
                l.TextColor3 = Color3.fromHSV((t * 0.22 + i * 0.045) % 1, 0.7, 1)
                l.Position = UDim2.fromOffset(0, math.sin(t * 3 + i * 0.6) * 2)
            end
            stg.Rotation = (t * 90) % 360
        end))

        local sub = Instance.new("TextLabel")
        sub.BackgroundTransparency = 1 sub.Position = UDim2.fromOffset(16, 70) sub.Size = UDim2.new(1, -32, 0, 22)
        sub.Text = T("Desbloqueie o hub no máximo", "Unlock the hub at full power") sub.Font = Enum.Font.GothamMedium
        sub.TextSize = 14 sub.TextColor3 = Color3.fromRGB(210, 190, 255) sub.Parent = card

        local price = Instance.new("Frame")
        price.AnchorPoint = Vector2.new(0.5, 0) price.Position = UDim2.new(0.5, 0, 0, 100) price.Size = UDim2.fromOffset(210, 52)
        price.BackgroundColor3 = Color3.fromRGB(255, 255, 255) price.ClipsDescendants = true price.Parent = card
        Instance.new("UICorner", price).CornerRadius = UDim.new(0, 14)
        local pg = Instance.new("UIGradient", price)
        pg.Color = ColorSequence.new(Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 120, 40)) pg.Rotation = 20
        local pt = Instance.new("TextLabel")
        pt.BackgroundTransparency = 1 pt.Size = UDim2.fromScale(1, 1) pt.Text = K.PREMIUM_AD.price
        pt.Font = Enum.Font.GothamBlack pt.TextSize = 28 pt.TextColor3 = Color3.fromRGB(40, 14, 0) pt.Parent = price
        local shine = Instance.new("Frame")
        shine.Size = UDim2.new(0, 26, 1.6, 0) shine.Rotation = 20 shine.BorderSizePixel = 0 shine.AnchorPoint = Vector2.new(0, 0.5)
        shine.Position = UDim2.new(-0.3, 0, 0.5, 0) shine.BackgroundColor3 = Color3.new(1, 1, 1) shine.BackgroundTransparency = 0.55
        shine.Parent = price
        task.spawn(function()
            while shine.Parent do
                shine.Position = UDim2.new(-0.3, 0, 0.5, 0)
                local tw = TSv:Create(shine, TweenInfo.new(1.1, Enum.EasingStyle.Quad), {Position = UDim2.new(1.2, 0, 0.5, 0)})
                tw:Play() tw.Completed:Wait()
                task.wait(1.2)
            end
        end)

        local perks = {
            T("Aba Troll completa e alvos selecionáveis", "Full Troll tab with selectable targets"),
            T("Radar de inimigos na tela (só PREMIUM)", "On-screen enemy radar (PREMIUM only)"),
            T("Espiar e ir até qualquer jogador", "Spectate and go to any player"),
            T("Novidades antes de todo mundo", "New stuff before everyone else"),
        }
        local y = 168
        for _, txt in ipairs(perks) do
            local dot = Instance.new("Frame")
            dot.Size = UDim2.fromOffset(7, 7) dot.Rotation = 45 dot.Position = UDim2.fromOffset(24, y + 8) dot.BorderSizePixel = 0
            dot.BackgroundColor3 = Color3.fromRGB(255, 205, 80) dot.Parent = card
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1 l.Position = UDim2.fromOffset(40, y) l.Size = UDim2.new(1, -56, 0, 22)
            l.Text = txt l.Font = Enum.Font.GothamMedium l.TextSize = 13 l.TextXAlignment = Enum.TextXAlignment.Left
            l.TextColor3 = Color3.fromRGB(235, 228, 255) l.Parent = card
            y = y + 25
        end

        local how = Instance.new("TextLabel")
        how.BackgroundTransparency = 1 how.Position = UDim2.fromOffset(18, 274) how.Size = UDim2.new(1, -36, 0, 54)
        how.TextWrapped = true how.Font = Enum.Font.Gotham how.TextSize = 12 how.TextColor3 = Color3.fromRGB(190, 175, 225)
        how.Text = T("Como pegar: entre no Discord, pegue o link do item, compre e mande seu usuário do Roblox. Seu nome é liberado no hub.",
            "How to get it: join the Discord, grab the item link, buy it and send your Roblox username. Your name gets unlocked in the hub.")
        how.Parent = card

        local function btn(txt, yy, c1, c2, fn)
            local b = Instance.new("TextButton")
            b.Position = UDim2.fromOffset(18, yy) b.Size = UDim2.new(1, -36, 0, 40) b.Text = txt
            b.Font = Enum.Font.GothamBold b.TextSize = 15 b.TextColor3 = Color3.new(1, 1, 1) b.AutoButtonColor = true
            b.BackgroundColor3 = Color3.new(1, 1, 1) b.Parent = card
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
            local g = Instance.new("UIGradient", b) g.Color = ColorSequence.new(c1, c2) g.Rotation = 0
            b.MouseButton1Click:Connect(function() pcall(fn) end)
            return b
        end
        btn(T("Copiar convite do Discord", "Copy Discord invite"), 338, Color3.fromRGB(88, 101, 242), Color3.fromRGB(160, 80, 220), function()
            copyDiscord()
        end)
        btn(T("Agora não", "Not now"), 384, Color3.fromRGB(60, 50, 90), Color3.fromRGB(40, 34, 64), close)
        dim.MouseButton1Click:Connect(close)

        card.Size = UDim2.fromOffset(280, 360) card.BackgroundTransparency = 1
        TSv:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(330, 420), BackgroundTransparency = 0}):Play()
    end)
    if not ok then K.log("anúncio premium: " .. tostring(err)) end
end

function K.maybeShowPremiumAd(force)
    if K.canUse("PREMIUM") then return end
    local now = os.time()
    if not force then
        if (CFG.PremAdLast or 0) + K.PREMIUM_AD.minGapMin * 60 > now then return end
        if math.random() > K.PREMIUM_AD.chance then return end
    end
    CFG.PremAdLast = now
    if K.saveConfig then pcall(K.saveConfig) end
    K.showPremiumAd()
end

do
    local hooked = pcall(function()
        Window:OnOpen(function() task.delay(0.5, K.maybeShowPremiumAd) end)
    end)
    if not hooked then task.delay(4, K.maybeShowPremiumAd) end
end

local function callModule(mod, fnName, ...)
    local f = mod and mod[fnName]
    if f then
        local ok, err = pcall(f, ...)
        if not ok then K.log(fnName .. ": " .. tostring(err)) end
    else
        K.log("função ausente: " .. tostring(fnName))
    end
end

local UIINDEX = {}
local ACC = {["á"]="a",["à"]="a",["â"]="a",["ã"]="a",["é"]="e",["ê"]="e",["í"]="i",["ó"]="o",["ô"]="o",["õ"]="o",["ú"]="u",["ç"]="c"}
local function deacc(s) return (tostring(s):lower():gsub("[\195][\128-\191]", function(c) return ACC[c] or c end)) end
function K.uiSearch(q)
    q = deacc(q)
    local out = {}
    if q == "" then return out end
    local words = {}
    for w in q:gmatch("%S+") do words[#words + 1] = w end
    for _, e in ipairs(UIINDEX) do
        local hay = deacc(e.title .. " " .. (e.desc or "") .. " " .. (e.key or ""))
        local okAll = true
        for _, w in ipairs(words) do if not hay:find(w, 1, true) then okAll = false break end end
        if okAll then out[#out + 1] = e end
    end
    local tl = K.mods.techlib
    if tl and tl.search then
        for _, n in ipairs(tl.search(q)) do out[#out + 1] = {title = "Tech: " .. n, desc = "Tech da biblioteca", tech = n} end
    end
    return out
end

function K.uiToggle(entry, v)
    if not entry or not (entry.fn or entry.key) then return false end
    local t = entry.key and uiToggles[entry.key]
    if t and t.Set then
        local ok = pcall(function() t:Set(v) end)
        if ok then return true end
    end
    if not entry.fn then return false end
    return (pcall(entry.fn, v))
end

function K.uiToggleList()
    local out, seen = {}, {}
    for _, e in ipairs(UIINDEX) do
        if e.key and uiToggles[e.key] and not seen[e.key] and not tostring(e.key):find("^V25_") then
            seen[e.key] = true
            out[#out + 1] = {key = e.key, title = tostring(e.title)}
        end
    end
    return out
end

local function addToggle(section, title, cfgKey, mod, name, desc, icon)
    UIINDEX[#UIINDEX + 1] = {title = title, desc = desc, key = cfgKey, fn = function(v)
        CFG[cfgKey] = v
        if v then callModule(mod, "start" .. name) else callModule(mod, "stop" .. name) end
    end}
    local t = section:Toggle({
        Title = title, Desc = desc, Icon = icon, Value = false,
        Callback = function(v)
            CFG[cfgKey] = v
            if v then callModule(mod, "start" .. name) else callModule(mod, "stop" .. name) end
        end,
    })
    uiToggles[cfgKey] = t
    return t
end

local pendingOptions, panelOwner = {}, {}
local PANEL_KEY = {au_clip = "AU_DashClip", au_surf = "AU_Surf", au_dunk = "AU_Dunk", au_catch = "AU_M1Catch", au_grasp = "AU_Grasp",
    v1_loop = "LoopOn", v1_floater = "FloatOn", sidedash = "U_SideDash"}

K.panel = function(id, title, fields, opts)
    local key = PANEL_KEY[id] or id:match("^ut_(.+)$")
    if id:match("^ut_") then key = "UT_" .. key end
    local element = opts and opts.element
    if element then
        element.expanded = true
        element:SetOptions(fields)
        return
    end
    if not key then return end
    panelOwner[id] = key
    pendingOptions[key] = fields
    if uiToggles[key] and uiToggles[key].SetOptions then uiToggles[key]:SetOptions(fields) end
end

K.closePanel = function(id)
    local key = panelOwner[id]
    if not key then return end
    panelOwner[id], pendingOptions[key] = nil, nil
    if uiToggles[key] and uiToggles[key].SetOptions then uiToggles[key]:SetOptions(nil) end
end

local function plainToggle(section, title, cfgKey, fn, desc, icon, default)
    if default == nil and cfgKey then default = CFG[cfgKey] == true end
    UIINDEX[#UIINDEX + 1] = {title = title, desc = desc, key = cfgKey, fn = function(v)
        if cfgKey then CFG[cfgKey] = v end
        pcall(fn, v)
    end}
    local t = section:Toggle({
        Title = title, Desc = desc, Icon = icon, Value = default or false,
        Callback = function(v)
            if cfgKey then CFG[cfgKey] = v end
            local ok, err = pcall(fn, v)
            if not ok then K.log(title .. ": " .. tostring(err)) end
        end,
    })
    if cfgKey then
        uiToggles[cfgKey] = t
        if pendingOptions[cfgKey] then t:SetOptions(pendingOptions[cfgKey]) end
    end
    return t
end

local function addSlider(section, title, cfgKey, min, max, step, apply)
    section:Slider({
        Title = title, Step = step,
        Value = {Min = min, Max = max, Default = CFG[cfgKey]},
        Callback = function(v)
            CFG[cfgKey] = v
            if apply then apply() end
        end,
    })
end

local function addPctSlider(section, title, cfgKey, minPct, maxPct)
    section:Slider({
        Title = title, Step = 1,
        Value = {Min = minPct, Max = maxPct, Default = math.floor(CFG[cfgKey] * 100 + 0.5)},
        Callback = function(v) CFG[cfgKey] = v / 100 end,
    })
end

local function setDesc(obj, text)
    pcall(function() obj:SetDesc(K.tr(text)) end)
end

local function lockedSection(tab, title, tierLabel)
    local sec = tab:Section({Title = title .. T(" · bloqueado", " · locked"), Opened = true})
    sec:Paragraph({Title = T("Disponível em ", "Available in ") .. tierLabel, Desc = T("Entre no Discord: ", "Join the Discord: ") .. K.DISCORD_INVITE})
    sec:Button({Title = T("Copiar Discord", "Copy Discord"), Icon = "copy", Callback = copyDiscord})
    return sec
end

local function playerNames()
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= K.LP then table.insert(out, p.Name) end
    end
    if #out == 0 then out = {"(ninguém)"} end
    return out
end

local function confirm(title, content, onYes)
    local ok = pcall(function()
        Window:Dialog({
            Title = title, Content = content,
            Buttons = {
                {Title = T("Confirmar", "Confirm"), Variant = "Primary", Callback = onYes},
                {Title = T("Cancelar", "Cancel"), Variant = "Tertiary"},
            },
        })
    end)
    if not ok then onYes() end
end

local stopEverything
stopEverything = function()
    for _, name in ipairs({"combat", "movement", "techs", "techlib", "ultra", "troll", "executor", "sukuna", "movesets", "emotes", "extras", "power", "shield", "arena", "swapset", "autos", "utech", "arcade", "v1", "fun", "v3", "draw", "mix", "build", "xmas", "event", "variant", "moves", "premium", "gone", "reach", "plus"}) do
        local m = mods[name]
        if m and m.stopAll then pcall(m.stopAll) end
    end
    for _, t in pairs(uiToggles) do
        pcall(function() t:Set(false) end)
    end
    K.setStatus("")
    K.notify("Kovyn", "Tudo parado.", 3)
end
K.stopEverything = stopEverything
Window.stopAll = stopEverything

local farmGui, farmConn
local farmPaused = false
local farmKind
local FARMS = {
    trash = {flag = "AutoTrash", title = {"Modo Farm Trashcan", "Trashcan Farm Mode"}, thrown = {"Lixeiras jogadas: ", "Cans thrown: "}},
    kill = {flag = "AutoFarm", title = {"Modo Auto Farm", "Auto Farm Mode"}, thrown = {"Golpes: ", "Swings: "}},
}

local function farmApi(kind)
    local cb = mods.combat
    if kind == "trash" then
        return cb.startAutoTrash, cb.stopAutoTrash, cb.getTrashStats, cb.resetTrashStats
    end
    return cb.startAutoFarm, cb.stopAutoFarm, cb.getFarmStats, cb.resetFarmStats
end

local function stopFarm(backToHub)
    if farmConn then farmConn:Disconnect() farmConn = nil end
    if farmGui then farmGui:Destroy() farmGui = nil end
    farmPaused = false
    if backToHub and farmKind then
        local def = FARMS[farmKind]
        local _, stop = farmApi(farmKind)
        CFG[def.flag] = false
        pcall(stop)
        pcall(function() uiToggles[def.flag]:Set(false) end)
        pcall(function() Window:Open() end)
    end
    farmKind = nil
end

startFarm = function(kind)
    if not true then return end
    stopFarm(false)
    farmKind = kind
    local def = FARMS[kind]
    local start, stop, stats, reset = farmApi(kind)
    reset()
    CFG[def.flag] = true
    start()
    pcall(function() Window:Close() end)

    farmGui = Instance.new("ScreenGui")
    farmGui.Name = "KovynFarm"
    farmGui.ResetOnSpawn = false
    farmGui.DisplayOrder = 30
    farmGui.Parent = K.getGuiParent()
    local box = Instance.new("Frame")
    box.Size = UDim2.fromOffset(250, 250)
    box.Position = UDim2.fromOffset(12, 70)
    box.BackgroundColor3 = Color3.fromRGB(16, 12, 28)
    box.BackgroundTransparency = 0.1
    box.Active = true
    box.Draggable = true
    box.Parent = farmGui
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", box)
    st.Color, st.Thickness = Color3.fromRGB(34, 211, 166), 2

    local function label(y, size, bold)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -20, 0, size + 4)
        l.Position = UDim2.fromOffset(10, y)
        l.BackgroundTransparency = 1
        l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
        l.TextSize = size
        l.TextColor3 = Color3.fromRGB(245, 242, 255)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextTruncate = Enum.TextTruncate.AtEnd
        l.Parent = box
        return l
    end
    local title = label(8, 16, true)
    title.Text = "Kovyn • " .. T(def.title[1], def.title[2])
    title.TextColor3 = Color3.fromRGB(34, 211, 166)
    local lines = {}
    for i = 1, 7 do lines[i] = label(34 + (i - 1) * 22, 13, false) end
    local statusLbl = label(34 + 7 * 22, 11, false)
    statusLbl.TextColor3 = Color3.fromRGB(170, 160, 200)

    local function button(x, w, text, color, fn)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 34)
        b.Position = UDim2.new(0, x, 1, -42)
        b.BackgroundColor3 = color
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Text = text
        b.Parent = box
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.MouseButton1Click:Connect(fn)
        return b
    end
    local pauseBtn
    pauseBtn = button(10, 110, T("Pausar", "Pause"), Color3.fromRGB(124, 58, 237), function()
        farmPaused = not farmPaused
        if farmPaused then
            CFG[def.flag] = false
            pcall(stop)
            pauseBtn.Text = T("Retomar", "Resume")
        else
            CFG[def.flag] = true
            start()
            pauseBtn.Text = T("Pausar", "Pause")
        end
    end)
    button(130, 110, T("Voltar ao script", "Back to script"), Color3.fromRGB(190, 60, 80), function() stopFarm(true) end)

    local function fmt(sec)
        sec = math.floor(sec)
        return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
    end
    local acc, active = 0, 0
    farmConn = RS.Heartbeat:Connect(function(dt)
        acc = acc + dt
        if not farmPaused then active = active + dt end
        if acc < 0.4 then return end
        acc = 0
        local s2 = stats()
        local pct = s2.throws > 0 and math.floor(s2.hits / s2.throws * 100) or 0
        local perHour = active > 5 and math.floor(s2.kills / active * 3600) or 0
        lines[1].Text = T("Tempo ativo: ", "Uptime: ") .. fmt(active)
        lines[2].Text = "Kills: " .. s2.kills
        lines[3].Text = T("Alvos escolhidos: ", "Targets picked: ") .. s2.targets
        lines[4].Text = T(def.thrown[1], def.thrown[2]) .. s2.throws
        lines[5].Text = T("Acertos: ", "Hits: ") .. s2.hits .. " (" .. pct .. "%)"
        lines[6].Text = T("Kills por hora: ", "Kills per hour: ") .. perHour
        lines[7].Text = T("Alvo atual: ", "Current target: ") .. (s2.target or "-")
        statusLbl.Text = farmPaused and T("Pausado", "Paused") or (K.status ~= "" and K.status or "...")
    end)
end

local NULL
NULL = setmetatable({}, {__index = function() return NULL end, __call = function() return NULL end})
local LITE_SKIP = {Fun = true, Arena = true, Arcade = true, Trash = true, Techs = true, Emotes = true, Assist = true, Power = true, MoveSets = true, Troll = true, Vis = true, Exec = true}
local function mkTab(key, props)
    if MODE == "lite" and LITE_SKIP[key] then return NULL end
    return Window:Tab(props)
end

local function onStatus(text)
    if text ~= "" and K.debugPrint then K.debugPrint("status", text) end
end
K.on("STATUS", onStatus)
table.insert(statusHandlers, onStatus)

local Home = Window:Tab({Key = "home", Title = "Home", Icon = "house"})
local SearchTab = Window:Tab({Key = "search", Title = T("Buscar", "Search"), Icon = "search"})
local LegitTab = Window:Tab({Key = "legit", Title = "Legit", Icon = "legit"})
local XmasTab = Window:Tab({Key = "xmas", Title = T("Evento e Construção", "Event & Build"), Icon = "gift"})
pcall(function() Window:Divider() end)
local Combat = Window:Tab({Key = "combat", Title = T("Combate", "Combat"), Icon = "swords"})
local PowerTab = mkTab("Power", {Key = "power", Title = T("Poder", "Power"), Icon = "zap"})
local AssistTab = mkTab("Assist", {Key = "assist", Title = T("Assistentes", "Assists"), Icon = "navigation"})
local ArenaTab = mkTab("Arena", {Key = "arena", Title = T("Hitbox e Farm", "Hitbox & Farm"), Icon = "crosshair"})
local TrashTab = mkTab("Trash", {Key = "trash", Title = "Trashcan", Icon = "trash-2"})
local ShieldTab = Window:Tab({Key = "shield", Title = T("Proteção", "Shield"), Icon = "shield"})
pcall(function() Window:Divider() end)
local TechTab = mkTab("Techs", {Key = "techs", Title = "Techs", Icon = "zap"})
local TLTab = Window:Tab({Key = "tl", Title = "Tech Lib", Icon = "library"})
local MoveSetTab = mkTab("MoveSets", {Key = "sets", Title = "Movesets", Icon = "wand-sparkles"})
local EmoteTab = mkTab("Emotes", {Key = "emotes", Title = "Emotes", Icon = "sparkles"})
pcall(function() Window:Divider() end)
local MoveTab = Window:Tab({Key = "move", Title = T("Movimento", "Movement"), Icon = "wind"})
local VisTab = mkTab("Vis", {Key = "vis", Title = "Visual", Icon = "eye"})
local LiveTab = mkTab("Live", {Key = "live", Title = T("Ao vivo", "Live"), Icon = "radar"})
local ArcTab = mkTab("Arcade", {Key = "arcade", Title = "Arcade", Icon = "gamepad-2"})
pcall(function() Window:Divider() end)
local FunTab = mkTab("Fun", {Key = "fun", Title = T("Diversão", "Fun"), Icon = "party-popper"})
local TrollTab = mkTab("Troll", {Key = "troll", Title = "Troll", Icon = "skull"})
local PremTab = mkTab("Premium", {Key = "prem", Title = "Premium", Icon = "crown"})
local ExecTab = mkTab("Exec", {Key = "exec", Title = "Executor", Icon = "crown"})
local DuelTab = mkTab("Duel", {Key = "duel", Title = T("Duelos", "Duels"), Icon = "swords"})
pcall(function() Window:Divider() end)
local CalTab = Window:Tab({Key = "cal", Title = T("Calibração", "Calibration"), Icon = "sliders-horizontal"})
local DeltaTab = Window:Tab({Key = "delta", Title = "Delta", Icon = "sparkles"})
local AccTab = Window:Tab({Key = "acc", Title = T("Conta", "Account"), Icon = "key-round"})
local DiscordTab = Window:Tab({Key = "discord", Title = "Discord", Icon = "message-circle"})

do
    local sec = SearchTab:Section({Title = T("Pesquisar funções do hub", "Search hub functions"), Opened = true})
    local results, picked = {}, nil
    local info
    local dd
    sec:Input({Title = T("Digite o que procura", "Type what you need"), Placeholder = "hitbox, block, tech, lag...", Callback = function(v)
        results = K.uiSearch(v)
        local names = {}
        for i, e in ipairs(results) do names[i] = e.title end
        if #names == 0 then names = {T("(nada encontrado)", "(nothing found)")} end
        pcall(function() dd:Refresh(names) end)
        picked = results[1]
        if picked then
            pcall(function() dd:Select(picked.title) end)
            setDesc(info, picked.desc or "")
        else
            setDesc(info, T("Nada encontrado. Tente outra palavra.", "Nothing found. Try another word."))
        end
    end})
    dd = sec:Dropdown({Title = T("Resultados", "Results"), Values = {T("(pesquise acima)", "(search above)")}, Callback = function(v)
        for _, e in ipairs(results) do if e.title == v then picked = e break end end
        if picked then setDesc(info, picked.desc or "") end
    end})
    info = sec:Paragraph({Title = T("Descrição", "Description"), Desc = "-"})
    local function setState(v)
        if not picked then return end
        if picked.tech then
            if v and mods.techlib then mods.techlib.run(picked.tech) end
            return
        end
        local t = picked.key and uiToggles[picked.key]
        if t then pcall(function() t:Set(v) end) else pcall(picked.fn, v) end
        K.notify(T("Buscar", "Search"), picked.title .. (v and " ON" or " OFF"), 2)
    end
    sec:Button({Title = T("Ligar / executar", "Turn on / run"), Icon = "power", Callback = function() setState(true) end})
    sec:Button({Title = T("Desligar", "Turn off"), Icon = "power-off", Callback = function() setState(false) end})
end

do
    Home:Custom(function(holder, win)
        mods.home.build(holder, win, {
            T = T,
            stop = stopEverything,
            save = function() K.notify("Kovyn", K.saveConfig() and T("Configurações salvas.", "Settings saved.") or T("Falha ao salvar.", "Save failed."), 3) end,
            calibrate = function() pcall(function() Window:SelectTab(mods.home.calTab) end) end,
            discord = copyDiscord,
        })
    end)
    local hs = Home:Section({Title = T("Painel", "Panel"), Opened = false})
    hs:Button({Title = T("Restaurar botões do jogo", "Restore game buttons"), Icon = "refresh-cw", Callback = function()
        K.restoreTouchUI() K.notify("Hub", T("Botões restaurados.", "Buttons restored."), 3)
    end})
    local statusPara = hs:Paragraph({Title = T("Status ao vivo", "Live status"), Desc = T("Tudo parado.", "Everything stopped.")})
    local function homeStatus(text)
        setDesc(statusPara, (text ~= "" and text) or "Tudo parado.")
    end
    K.on("STATUS", homeStatus)
    table.insert(statusHandlers, homeStatus)

    local act = Home:Section({Title = T("Ações rápidas", "Quick actions"), Opened = false})
    act:Button({Title = T("Parar tudo", "Stop everything"), Icon = "circle-stop", Callback = stopEverything})
    act:Button({Title = T("Salvar configurações", "Save settings"), Icon = "save", Callback = function()
        K.notify("Kovyn", K.saveConfig() and "Config salva." or "Falha ao salvar (writefile).", 3)
    end})
    act:Button({Title = T("Copiar Discord", "Copy Discord"), Icon = "copy", Callback = copyDiscord})
    do
        local v25 = mods.v25
        if v25 then
            local qs = Home:Section({Title = T("Roda rápida e perfis", "Quick wheel & profiles"), Opened = false})
            qs:Toggle({Title = T("Roda rápida (botão K arrastável)", "Quick wheel (draggable K button)"), Default = CFG.V25_WheelOn == true, Callback = function(v) v25.setWheel(v) end})
            local favPara = qs:Paragraph({Title = T("Favoritos da roda", "Wheel favorites"), Desc = "-"})
            local function showFav()
                local l = v25.favTitles()
                setDesc(favPara, #l > 0 and table.concat(l, ", ") or T("(vazio)", "(empty)"))
            end
            local list, titles, pick = {}, {}, nil
            local function rebuild()
                list = {{key = "@stop", title = T("Parar tudo", "Stop everything")}}
                for _, e in ipairs(K.uiToggleList()) do list[#list + 1] = e end
                titles = {}
                for _, e in ipairs(list) do titles[#titles + 1] = e.title end
            end
            rebuild()
            local favDD = qs:Dropdown({Title = T("Escolher função para a roda", "Pick a function for the wheel"), Values = titles, Value = titles[1], Callback = function(v) pick = v end})
            qs:Button({Title = T("Adicionar à roda (máx. 8)", "Add to wheel (max 8)"), Icon = "plus", Callback = function()
                rebuild()
                pcall(function() favDD:Refresh(titles) end)
                for _, e in ipairs(list) do
                    if e.title == (pick or titles[1]) then v25.favAdd(e.key) break end
                end
                showFav()
            end})
            qs:Button({Title = T("Remover o último", "Remove last"), Icon = "minus", Callback = function() v25.favRemoveLast() showFav() end})
            qs:Button({Title = T("Limpar favoritos", "Clear favorites"), Icon = "trash-2", Callback = function() v25.favClear() showFav() end})
            showFav()

            local pname = ""
            local profDD
            local chosen
            qs:Input({Title = T("Nome do perfil", "Profile name"), Placeholder = "duelo", Callback = function(v) pname = tostring(v or "") end})
            qs:Button({Title = T("Salvar funções ligadas como perfil", "Save enabled functions as profile"), Icon = "save", Callback = function()
                local ok, n = v25.profileSave(pname)
                if ok then
                    K.notify("Kovyn", T("Perfil salvo: ", "Profile saved: ") .. pname .. " (" .. tostring(n) .. ")", 4)
                    pcall(function() profDD:Refresh(v25.profileNames()) end)
                else
                    K.notify("Kovyn", tostring(n), 4)
                end
            end})
            local names0 = v25.profileNames()
            profDD = qs:Dropdown({Title = T("Perfis salvos", "Saved profiles"), Values = #names0 > 0 and names0 or {"-"}, Value = names0[1] or "-", Callback = function(v) chosen = v end})
            qs:Button({Title = T("Carregar perfil", "Load profile"), Icon = "play", Callback = function()
                local c = chosen or v25.profileNames()[1]
                if c then v25.profileLoad(c) end
            end})
            qs:Button({Title = T("Apagar perfil", "Delete profile"), Icon = "trash-2", Callback = function()
                local c = chosen or v25.profileNames()[1]
                if c then v25.profileDelete(c) pcall(function() profDD:Refresh(v25.profileNames()) end) end
            end})

            local dg = Home:Section({Title = T("Notificações e diagnóstico", "Notifications & diagnostics"), Opened = false})
            dg:Toggle({Title = T("Modo silencioso (corta avisos de ult, dicas e repetidos)", "Quiet mode (cuts ult alerts, tips and repeats)"), Default = CFG.V25_Quiet ~= false, Callback = function(v) CFG.V25_Quiet = v end})
            dg:Toggle({Title = T("Notificações animadas", "Animated notifications"), Default = CFG.V25_Toasts ~= false, Callback = function(v) CFG.V25_Toasts = v end})
            dg:Button({Title = T("Copiar relatório de diagnóstico", "Copy diagnostics report"), Icon = "copy", Callback = function() v25.copyReport() end})
            dg:Button({Title = T("Limpar log de erros", "Clear error log"), Icon = "trash-2", Callback = function() v25.clearErrors() end})
            task.defer(function() pcall(v25.reapply) end)
        end
    end

    local share = Home:Section({Title = T("Compartilhar configuração", "Share configuration"), Opened = false})
    share:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Exportar copia um código KOVYN1:... com seus ajustes, golpes gravados, câmeras das techs, emotes e waypoints. A sua key NÃO vai junto. Quem receber cola em Importar.",
            "Export copies a KOVYN1:... code with your settings, recorded moves, tech cameras, emotes and waypoints. Your key is NOT included. The receiver pastes it in Import."),
    })
    share:Button({Title = T("Exportar (copiar código)", "Export (copy code)"), Icon = "copy", Callback = function()
        local code = K.exportConfigCode()
        if not code then K.notify("Kovyn", "Falha ao gerar o código.", 4) return end
        if K.copyText(code) then
            K.notify("Kovyn", T("Código copiado (", "Code copied (") .. #code .. " chars)", 4)
        else
            pcall(writefile, "KovakHUB_Share.txt", code)
            K.notify("Kovyn", "Sem setclipboard: código salvo em KovakHUB_Share.txt", 6)
        end
    end})
    local pasted = ""
    share:Input({Title = T("Colar código para importar", "Paste code to import"), Placeholder = "KOVYN1:...",
        Callback = function(v) pasted = tostring(v or "") end})
    share:Button({Title = T("Importar configuração", "Import configuration"), Icon = "download", Callback = function()
        confirm(T("Importar configuração", "Import configuration"),
            T("Isto substitui seus ajustes e gravações atuais pelos do código. Continuar?", "This replaces your current settings and recordings with the code's. Continue?"),
            function()
                local ok, err = K.importConfigCode(pasted)
                if ok then
                    K.notify("Kovyn", T("Importado. Recarregando a interface...", "Imported. Reloading the interface..."), 4)
                    task.delay(0.6, function() if K.reloadUI then K.reloadUI() end end)
                else
                    K.notify("Kovyn", tostring(err), 5)
                end
            end)
    end})
    act:Button({Title = T("O que falta calibrar? (console)", "What is left to calibrate? (console)"), Icon = "info", Callback = function() K.reportUnset() end})
end

do
    local cb = mods.combat

    local inv = Combat:Section({Title = T("Invisível", "Invisible"), Opened = true})
    plainToggle(inv, T("Ficar invisível e atacar", "Go invisible and attack"), "InvisAttack", function(v)
        if mods.fun then
            mods.fun.setGhost(v)
        else
            K.notify("Fantasma", T("fun.lua não foi carregado.", "fun.lua not loaded."), 3)
        end
    end, T("Os outros não veem você. O aviso no topo mostra se está invisível agora.", "Others do not see you. The badge at the top shows whether you are invisible right now."), "ghost")
    plainToggle(inv, T("Só aparecer se o golpe sair", "Show only if the hit comes out"), "GhostConfirm", function() end,
        T("Toque solto ou botão que não vira golpe não tira o invisível. Desligue se o seu M1 parar de acertar.", "A stray tap or a button that does not become a hit keeps you invisible. Turn off if your M1 stops landing."), "shield", CFG.GhostConfirm ~= false)
    plainToggle(inv, T("Aparecer na hora do golpe", "Show myself while hitting"), "GhostAttack", function() end,
        T("Desligado: invisível o tempo todo. Ligue só se os golpes não saírem.", "Off: invisible the whole time. Turn on only if moves do not come out."), "swords", CFG.GhostAttack == true)

    inv:Dropdown({Title = T("Modo do invisível", "Invisibility mode"), Values = {"no lugar", "sob o chao"}, Value = CFG.GhostMode or "no lugar",
        Callback = function(v)
            CFG.GhostMode = v
            K.saveConfig()
            if mods.fun then mods.fun.setGhost(false) end
        end})

    local gn = mods.gone
    if gn then
        local ah = Combat:Section({Title = T("Anti-hitbox e anti golpes", "Anti-hitbox and anti moves"), Opened = true})
        plainToggle(ah, T("Anti-hitbox (sem hitbox)", "Anti-hitbox (no hitbox)"), "V4_AntiHit", function(v) gn.setAntiHit(v) end,
            T("Os outros te veem no alto e não te alcançam. No seu M1, dash para frente ou habilidade você aparece colado atrás do inimigo, só pelo tempo do golpe.", "Others see you up high and cannot reach you. On your M1, front dash or skill you appear right behind the enemy, only while the hit happens."), "ghost", CFG.V4_AntiHit)
        addSlider(ah, T("Altura do esconderijo", "Hiding height"), "AH_Height", 60, 500, 10)
        addSlider(ah, T("Alcance dos seus golpes", "Your attack range"), "AH_Range", 8, 40, 1)
        addSlider(ah, T("Distância atrás do inimigo", "Distance behind the enemy"), "AH_Behind", 1.5, 6, 0.5)
        addSlider(ah, T("Atraso antes do golpe (ms)", "Delay before the hit (ms)"), "AH_Delay", 40, 250, 10)
        plainToggle(ah, T("Anti golpes (aprende sozinho)", "Anti moves (learns by itself)"), "V4_AntiMove", function(v) gn.setAntiMove(v) end,
            T("O golpe que te acertar uma vez é guardado. Na próxima você sobe até ele terminar. Vale para Shinji, Fly Ball e outros.", "A move that hits you once is remembered. Next time you go up until it ends. Works for Shinji, Fly Ball and others."), "shield", CFG.V4_AntiMove)
        ah:Button({Title = T("Esquecer golpes aprendidos", "Forget learned moves"), Icon = "trash-2", Callback = function()
            gn.forget()
        end})

        local bd = Combat:Section({Title = T("Backdash cancel", "Backdash cancel"), Opened = true})
        plainToggle(bd, "Backdash cancel", "BD_On", function(v) gn.setBackDash(v) end,
            T("No backdash, vira para o inimigo e usa a habilidade escolhida.", "On backdash, faces the enemy and uses the chosen move."), "zap", CFG.BD_On)
        addSlider(bd, T("Habilidade do cancel (1 a 4)", "Cancel move (1 to 4)"), "BD_Slot", 1, 4, 1)
        plainToggle(bd, T("Cancel: alternar habilidades", "Cancel: rotate moves"), "BD_Rotate", function() end, nil, nil, CFG.BD_Rotate)

        local lk = Combat:Section({Title = T("Lock-on e mira", "Lock-on and aim"), Opened = true})
        plainToggle(lk, T("Lock-on de console (botão LOCK ou Z)", "Console lock-on (LOCK button or Z)"), "V5_Lock", function(v) gn.setLockOn(v) end, T("Trava a câmera no inimigo mais perto até ele morrer ou se afastar.", "Locks the camera on the nearest enemy until they die or get far."), "locate-fixed", CFG.V5_Lock)
        plainToggle(lk, T("Virar para o inimigo ao atacar", "Face the enemy when attacking"), "V5_Face", function(v) gn.setSkillFace(v) end, nil, "crosshair", CFG.V5_Face)

        local mk = Combat:Section({Title = T("Marcadores de estado", "State markers"), Opened = true})
        plainToggle(mk, T("Marcar counter, imunidade e ult", "Mark counter, immunity and ult"), "V5_Esp", function(v) gn.setStateEsp(v) end,
            T("Vermelho: counter. Azul: imune. Amarelo: ult.", "Red: counter. Blue: immune. Yellow: ult."), "scan-eye", CFG.V5_Esp)

        local m1a = Combat:Section({Title = T("Animação do M1", "M1 animation"), Opened = true})
        plainToggle(m1a, T("M1 personalizado (só animação)", "Custom M1 (animation only)"), "V5_M1On", function(v) gn.setCustomM1(v) end,
            T("1 KJ, 2 Saitama, 3 Garou, 4 Genos, 5 Sonic, 6 Metal Bat, 7 Blade, 8 Tatsumaki, 9 Suiryu, 10 Tech Prodigy.",
              "1 KJ, 2 Saitama, 3 Garou, 4 Genos, 5 Sonic, 6 Metal Bat, 7 Blade, 8 Tatsumaki, 9 Suiryu, 10 Tech Prodigy."), "swords", CFG.V5_M1On == 1)
        addSlider(m1a, T("Qual M1", "Which M1"), "V5_M1", 1, 10, 1)
        task.defer(function() pcall(gn.reapply) end)
    end

    local def = Combat:Section({Title = T("Block, parry e fuga", "Block, parry and escape"), Opened = true})
    addToggle(def, "Auto Block", "AutoBlock", cb, "AutoBlock", "Segura o block quando um inimigo de frente ataca", "shield")
    plainToggle(def, T("Block: focar em um inimigo só", "Block: lock on one enemy only"), "BlockOne", function() end,
        T("Bloqueia e vira só para um inimigo de cada vez, sem ficar trocando quando tem vários perto.",
          "Blocks and faces one enemy at a time, so it does not flick between several people near you."), "user", CFG.BlockOne)
    plainToggle(def, T("Block: virar para o atacante", "Block: face the attacker"), "BlockFace", function() end, nil, nil, CFG.BlockFace)
    plainToggle(def, T("Block: lista pronta de golpes", "Block: built-in attack list"), nil, function(v) CFG.BlockKnown = v end,
        T("Reconhece 132 animações de ataque sem precisar calibrar.", "Knows 132 attack animations without calibrating."), "shield", CFG.BlockKnown ~= false)
    plainToggle(def, T("Block: explosões e projéteis", "Block: explosions and projectiles"), "BlockBlast", function(v) CFG.ProjectileBlock = v end, nil, nil, CFG.BlockBlast)
    plainToggle(def, T("Block: investidas de longe", "Block: long range rushes"), "BlockDash", function() end, nil, nil, CFG.BlockDash)
    plainToggle(def, "Block pelo tempo real de cada golpe", "MeasuredBlock", function() end,
        "Usa o tempo e o alcance medidos de cada M1, dash e golpe especial", "timer", CFG.MeasuredBlock ~= false)
    plainToggle(def, "M1 depois de bloquear", "BlockCounterM1", function() end, "Solta o block e bate quando seu block segura um golpe", "swords", CFG.BlockCounterM1)
    addToggle(def, "Auto Parry", "AutoParry", cb, "AutoParry", "Toque curto de block no golpe")
    addToggle(def, "Auto Counter", "AutoCounter", cb, "AutoCounter", "Usa o counter gravado")
    addToggle(def, "Auto Evade", "AutoEvade", cb, "AutoEvade", "Dash para trás ao ser atacado")
    addToggle(def, "Auto Escape", "AutoEscape", cb, "AutoEscape", "Foge para uma plataforma com vida baixa", "heart-pulse")
    addSlider(def, "Alcance de reação", "ParryRange", 6, 40, 1)
    plainToggle(def, "Block preditivo (soma a velocidade do inimigo)", "PredictiveBlock", function() end,
        "Aumenta o alcance quando o inimigo vem correndo na sua direção", "radar", CFG.PredictiveBlock)
    addSlider(def, "Momento do impacto na animação (s)", "HitMoment", 0.05, 0.8, 0.01)
    addSlider(def, "Antecedência do block (s) - perfect block ~0.2", "PerfectLead", 0.05, 0.4, 0.01)
    addSlider(def, "Segurar depois do golpe (s)", "BlockAfter", 0.1, 0.8, 0.05)
    addSlider(def, "Máximo com block aberto (s)", "BlockMaxHold", 0.4, 3, 0.1)
    addToggle(def, "Auto Ragdoll Cancel", "AutoRagdollCancel", cb, "AutoRagdollCancel", "Dash ~0.1s antes de tocar o chão quando você é lançado (precisa do Dash gravado)", "tornado")
    addPctSlider(def, "Fugir abaixo de (% de vida)", "EscapePct", 5, 60)
    plainToggle(def, "Heurística de ataque", "AttackHeuristic", function() end,
        "Detecta ataques sem calibrar (animação de ação não repetitiva). Pode dar falso positivo.", "radar", CFG.AttackHeuristic)

    local free = Combat:Section({Title = T("Treino e utilidades (FREE)", "Training and utilities (FREE)"), Opened = false})
    plainToggle(free, "Alvejar dummies (bonecos de treino)", "TargetDummies", function() end,
        "Faz Kill Aura, Supa Tech, Auto Kill, ESP etc. enxergarem os dummies, para você testar", "bot", CFG.TargetDummies)
    plainToggle(free, "Olhar para o inimigo mais próximo", "FaceNearest", function(v) mods.movement.toggleFaceNearest(v) end,
        "Vira seu personagem para o alvo (30 studs)", "locate-fixed")

    addToggle(free, "Anti-Stun", "AntiStun", cb, "AntiStun", "Mantém 31 de velocidade em loop e tira o ragdoll", "shield")
    addToggle(free, "Orbit Strafe (circular o inimigo)", "OrbitStrafe", cb, "OrbitStrafe", "Gira em volta do inimigo mais próximo olhando para ele", "rotate-cw")
    addSlider(free, "Raio do strafe", "StrafeRadius", 3, 20, 1)
    addSlider(free, "Velocidade do strafe", "StrafeSpeed", 0.5, 8, 0.1)
    addToggle(free, "TP Behind (teleporta atrás do inimigo)", "TPBehind", cb, "TPBehind", "Repete a cada alguns segundos", "navigation")
    addSlider(free, "Intervalo do TP Behind (s)", "TPBehindGap", 0.2, 4, 0.1)

    local atk = Combat:Section({Title = T("Ataque", "Attack"), Opened = false})
    addToggle(atk, "Kill Aura", "KillAura", cb, "KillAura", "Ataca o inimigo mais próximo", "flame")
    addSlider(atk, "Alcance da aura", "AuraRange", 4, 40, 1)
    addToggle(atk, "Auto Combo", "AutoCombo", cb, "AutoCombo", nil, "hand-fist")
    addToggle(atk, "Aimbot de câmera", "Aimbot", cb, "Aimbot", "Trava a câmera no inimigo dentro do FOV", "crosshair")
    plainToggle(atk, "Exigir botão direito (PC)", "AimRequireHold", function() end, "Desligue no celular", nil, CFG.AimRequireHold)
    addSlider(atk, "FOV do aimbot", "AimFOV", 10, 180, 1)
    addSlider(atk, "Suavização", "AimSmooth", 1, 20, 1)
    if mods.gone then
        plainToggle(atk, T("Wall combo automático", "Auto wall combo"), "V5_Wall", function(v) mods.gone.setWallCombo(v) end, nil, "swords", CFG.V5_Wall)
    end

    if true then
        local v = Combat:Section({Title = "VIP+", Opened = false})
        addToggle(v, "M1 Punish", "M1Punish", cb, "M1Punish", "M1 logo após o ataque inimigo acabar", "zap")
        addToggle(v, "Auto Ult", "AutoUlt", cb, "AutoUlt", "Tenta a ultimate com inimigo perto (grave a Ultimate)", "sparkles")
        addToggle(v, "Auto Skills (rodízio dos golpes gravados)", "AutoSkills", cb, "AutoSkills", "Usa Golpe 1-4 gravados no inimigo mais próximo", "swords")
        addSlider(v, "Intervalo por golpe (s)", "SkillGap", 0.5, 10, 0.1)
        addToggle(v, "Magnet (colado atrás do inimigo)", "Magnet", cb, "Magnet", "Acompanha cada movimento do alvo", "magnet")
        addSlider(v, "Distância do magnet", "MagnetDist", 2, 10, 0.5)
    else
        lockedSection(Combat, "M1 Punish e Auto Ult", "VIP+")
    end

    if true then
        local p = Combat:Section({Title = "PREMIUM+", Opened = false})
        addToggle(p, "Hitbox", "Hitbox", cb, "Hitbox", "Caixa em volta do inimigo: atacando dentro dela, o golpe acerta", "scan-eye")
        addSlider(p, "Tamanho da hitbox", "HitboxSize", 8, 120, 2)
        addSlider(p, "Alcance do golpe", "ReachRange", 8, 80, 1)
        addSlider(p, "Tempo colado no golpe (s)", "ReachHold", 0.15, 1.2, 0.05)
        addToggle(p, "Underground", "Underground", cb, "Underground", "Desativa o void enquanto ativo")
        addToggle(p, "Under Enemy", "UnderEnemy", cb, "UnderEnemy", "Grudado embaixo do inimigo o tempo todo")
        addSlider(p, "Studs abaixo do inimigo", "UnderEnemyDepth", 2, 12, 0.5)
        plainToggle(p, "Under Enemy: deitado olhando para cima", "UnderEnemyFlat", function() end, nil, nil, CFG.UnderEnemyFlat)
        plainToggle(p, "Under Enemy: bater sozinho", "UnderEnemyM1", function() end, nil, nil, CFG.UnderEnemyM1)
        addToggle(p, "Auto Black Flash", "AutoBlackFlash", cb, "AutoBlackFlash",
            "Parry perfeito no M1 inimigo, depois 2 M1 seguidos (Critical -> Black Flash, janela de 4s)", "zap")
        addSlider(p, "Intervalo entre os 2 M1 (s)", "BFGap", 0.1, 0.8, 0.02)
        local af = Combat:Section({Title = T("Auto Farm (PREMIUM+)", "Auto Farm (PREMIUM+)"), Opened = false})
        af:Paragraph({Title = T("O que faz", "What it does"), Desc = T("Escolhe alvo (dummy e/ou jogador), vai atrás dele, bate sem parar, usa seus golpes gravados e troca ao matar. Combine com Auto Block e Auto Escape.", "Picks a target (dummy and/or player), goes behind it, hits non-stop, uses your recorded moves and switches after a kill. Combine with Auto Block and Auto Escape.")})
        addToggle(af, "Auto Farm", "AutoFarm", cb, "AutoFarm", nil, "bot")
        plainToggle(af, "Alvejar dummies", "FarmDummies", function() end, nil, nil, CFG.FarmDummies)
        plainToggle(af, "Alvejar jogadores", "FarmPlayers", function() end, nil, nil, CFG.FarmPlayers)
        plainToggle(af, "Priorizar menor vida", "FarmLowest", function() end, nil, nil, CFG.FarmLowest)
        plainToggle(af, "Usar golpes gravados", "FarmSkills", function() end, nil, nil, CFG.FarmSkills)
        addSlider(af, "Intervalo entre M1 (s)", "FarmGap", 0.1, 0.8, 0.02)
        af:Dropdown({Title = T("Modo do farm", "Farm mode"), Values = {"girar", "embaixo", "piscada"}, Value = CFG.FarmMode,
            Callback = function(v) CFG.FarmMode = v K.saveConfig() end})
        addSlider(af, "Velocidade do giro", "FarmSpin", 4, 40, 1)
        addSlider(af, "Raio do giro", "FarmRadius", 2, 8, 0.5)
        plainToggle(af, "Descer quando o inimigo atacar", "FarmEvade", function() end, nil, nil, CFG.FarmEvade)
        plainToggle(af, "Câmera no alvo", "FarmCam", function() end, nil, nil, CFG.FarmCam)
        af:Input({Title = T("Farmar só este jogador (vazio = todos)", "Farm only this player (empty = all)"), Placeholder = T("nome", "name"),
            Callback = function(v) CFG.FarmName = tostring(v or "") K.saveConfig() end})
        plainToggle(af, "Trocar de servidor sem alvo", "FarmHop", function() end, nil, nil, CFG.FarmHop)
        addSlider(af, "Segundos sem alvo para trocar", "FarmHopSecs", 20, 300, 10)
        af:Button({Title = T("Abrir Modo Farm (painel)", "Open Farm Mode (panel)"), Icon = "play", Callback = function() startFarm("kill") end})
        addToggle(p, "Top Lay (deitado em cima do inimigo)", "TopLay", cb, "TopLay", "Fica de bruços sobre a cabeça do alvo, rosto virado para ele", "ghost")
        addSlider(p, "Altura sobre o alvo", "TopHeight", 1.5, 8, 0.1)

        local vt = Combat:Section({Title = T("Void Trap (PREMIUM+)", "Void Trap (PREMIUM+)"), Opened = false})
        vt:Paragraph({
            Title = T("Para golpes que prendem/puxam o inimigo", "For moves that grab/pull the enemy"),
            Desc = T("Detecta seu personagem (Garou: golpes 2 e 3; Atomic Samurai: golpe 2) e, ao usar o golpe, leva você e o inimigo preso para perto do void. Quando ele é solto, você volta e ele cai. Os nomes dos golpes são suposições: se não detectar, marque os golpes abaixo ou grave-os na Calibração.", "Detects your character (Garou: moves 2 and 3; Atomic Samurai: move 2) and, when you use the move, takes you and the grabbed enemy near the void. When released you return and he falls. Move names are guesses: if not detected, tick the moves below or record them in Calibration."),
        })
        local detPara = vt:Paragraph({Title = T("Personagem detectado", "Detected character"), Desc = T("Toque em Detectar (precisa estar com os golpes na hotbar).", "Tap Detect (the moves must be on the hotbar).")})
        vt:Button({Title = T("Detectar personagem", "Detect character"), Icon = "scan-eye", Callback = function()
            local id, label = cb.detectCharacter()
            setDesc(detPara, label and (label .. " (dispara nos golpes " .. table.concat(cb.CHAR_PROFILES[id].slots, ", ") .. ")") or "Não identificado: escolha abaixo ou marque os golpes manualmente.")
        end})
        vt:Dropdown({
            Title = T("Personagem", "Character"), Values = {"auto", "garou", "atomic", "tatsumaki"}, Value = CFG.VoidChar,
            Callback = function(v) CFG.VoidChar = v end,
        })
        plainToggle(vt, "Void Trap automático", "VoidTrap", function(v)
            if v then cb.startVoidTrap() else cb.stopVoidTrap() end
        end, nil, "skull")
        for n = 1, 4 do
            plainToggle(vt, "Disparar no Golpe " .. n, "VoidSkill" .. n, function() end, nil, nil, CFG["VoidSkill" .. n])
        end
        addSlider(vt, "Atraso até o golpe prender (s)", "VoidDelay", 0, 1.5, 0.05)
        addSlider(vt, "Tempo máximo no void (s)", "VoidHold", 1, 10, 0.1)
        addSlider(vt, "Espera para o golpe prender (s)", "VoidGrab", 0.3, 3, 0.1)
        addSlider(vt, "Altura sobre o fundo do void (studs)", "VoidMargin", 8, 80, 1)
        vt:Button({Title = T("Void Trap agora (manual)", "Void Trap now (manual)"), Icon = "zap", Callback = function()
            if not cb.voidTrapNow() then K.notify("Void Trap", "Já em andamento ou sem personagem.", 3) end
        end})
    else
        lockedSection(Combat, "Hitbox, Underground e Under Enemy", "PREMIUM+")
    end

    if K.canUseUI("ADMIN") then
        local a = Combat:Section({Title = "ADMIN+", Opened = false})
        addToggle(a, "Auto Kill", "AutoKill", cb, "AutoKill", "Alvo de menos vida, fica atrás e ataca; troca ao matar", "skull")
        addSlider(a, "Alcance de busca", "KillRange", 50, 1000, 10)
        addSlider(a, "Distância atrás do alvo", "KillBehind", 2, 10, 1)
        plainToggle(a, "Priorizar menor vida", "KillLowestHp", function() end, nil, nil, CFG.KillLowestHp)
    else
        lockedSection(Combat, "Auto Kill", "ADMIN+")
    end
end

if true then
    local cb = mods.combat
    local ts = TrashTab:Section({Title = T("Auto Trashcan (PREMIUM+)", "Auto Trashcan (PREMIUM+)"), Opened = true})
    ts:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Acha um alvo com pouca vida, pega uma lixeira (socando), teleporta para trás dele, joga e repete até ele morrer. Depois escolhe outro alvo. Antes de usar: grave M1 e registre a lixeira abaixo.", "Finds a low-health target, grabs a trashcan (punching it), teleports behind him, throws and repeats until he dies. Then picks another target. Before using: record M1 and register the trashcan below."),
    })
    addToggle(ts, "Ativar Auto Trashcan", "AutoTrash", cb, "AutoTrash", nil, "trash-2")
    local trashStatus = ts:Paragraph({Title = "Status", Desc = T("Parado.", "Stopped.")})
    local function trashStatusHandler(text)
        setDesc(trashStatus, (text ~= "" and text) or "Parado.")
    end
    K.on("STATUS", trashStatusHandler)
    table.insert(statusHandlers, trashStatusHandler)

    local tune = TrashTab:Section({Title = T("Ajustes", "Tuning"), Opened = false})
    addPctSlider(tune, "Atacar quem tem menos de (% de vida)", "TrashHpPct", 5, 100)
    plainToggle(tune, "Qualquer alvo (ignorar limite de vida)", "TrashAny", function() end, nil, nil, CFG.TrashAny)
    addSlider(tune, "Distância atrás do alvo (studs)", "TrashBehind", 2, 12, 1)
    addSlider(tune, "Antecipação da mira (s)", "TrashLead", 0, 0.4, 0.01)
    addSlider(tune, "Segurar a mira no arremesso (s)", "TrashHold", 0.3, 1.5, 0.05)
    addSlider(tune, "Intervalo entre socos (s)", "TrashPunchGap", 0.1, 0.8, 0.05)
    addSlider(tune, "Espera após jogar (s)", "TrashThrowGap", 0.3, 2, 0.05)
    plainToggle(tune, "Assumir que peguei após socar", "TrashAssumeHold", function() end,
        "Ligue se o hub não conseguir confirmar que você está segurando a lixeira", nil, CFG.TrashAssumeHold)

    local farm = TrashTab:Section({Title = T("Modo Farm", "Farm Mode"), Opened = false})
    farm:Paragraph({
        Title = T("Painel de farm", "Farm panel"),
        Desc = T("Esconde o hub e abre um painel com tempo ativo, kills, lançamentos, acertos e kills/hora. O botão Voltar traz o script normal.",
            "Hides the hub and opens a panel with uptime, kills, throws, hits and kills/hour. The Back button brings the normal script back."),
    })
    farm:Button({Title = T("Iniciar Modo Farm", "Start Farm Mode"), Icon = "play", Callback = function() startFarm("trash") end})

    local reg = TrashTab:Section({Title = T("Lixeiras do mapa", "Map trashcans"), Opened = false})
    local countPara = reg:Paragraph({
        Title = T("Registro", "Log"),
        Desc = K.TRASH.name and ("Registrada: " .. K.TRASH.name) or "Nenhuma registrada: usando busca genérica por nome (trash/garbage/dumpster).",
    })
    reg:Button({Title = T("Contar lixeiras no mapa", "Count trashcans on the map"), Icon = "locate-fixed", Callback = function()
        task.spawn(function()
            local n = cb.trashCount()
            setDesc(countPara, n .. " lixeira(s) encontrada(s) com o nome atual.")
            K.notify("Trashcan", n .. " lixeira(s) encontrada(s).", 4)
        end)
    end})
    local picked
    local candDrop = reg:Dropdown({
        Title = T("Objetos perto de você", "Objects near you"), Values = {"(escaneie perto de uma lixeira)"},
        Callback = function(v) picked = v end,
    })
    reg:Button({Title = T("Escanear perto de mim", "Scan near me"), Icon = "scan-eye", Callback = function()
        local list = cb.trashCandidates()
        local names = {}
        for _, c in ipairs(list) do
            table.insert(names, c.name)
        end
        if #names == 0 then names = {"(nada perto)"} end
        pcall(function() candDrop:Refresh(names) end)
        K.notify("Trashcan", #list .. " objeto(s) perto. Escolha a lixeira na lista.", 5)
    end})
    reg:Button({Title = T("Registrar o selecionado como lixeira", "Register selected as trashcan"), Icon = "check", Callback = function()
        if not picked or picked:sub(1, 1) == "(" then
            K.notify("Trashcan", "Escaneie e escolha um objeto primeiro.", 4)
            return
        end
        task.spawn(function()
            local n = cb.useTrashName(picked)
            setDesc(countPara, "Registrada: " .. picked .. " (" .. n .. " no mapa)")
            K.notify("Trashcan", picked .. " registrada: " .. n .. " no mapa.", 5)
        end)
    end})
    reg:Button({Title = T("Limpar registro", "Clear log"), Icon = "undo", Callback = function()
        cb.clearTrashName()
        setDesc(countPara, "Nenhuma registrada: usando busca genérica por nome.")
    end})
else
    lockedSection(TrashTab, "Auto Trashcan", "PREMIUM+")
end

if true then
    local tc = mods.techs
    local sel = tc.PRESETS[1]
    local ts = TechTab:Section({Title = T("Techs gravadas (PREMIUM+)", "Recorded techs (PREMIUM+)"), Opened = true})
    ts:Paragraph({
        Title = T("Como usar", "How to use"),
        Desc = T("Escolha a tech, toque em Gravar, e faça a tech inteira no jogo dentro de 8 segundos. Depois toque em Executar. Cada tech fica salva na sua config.", "Pick the tech, tap Record, and do the whole tech in-game within 8 seconds. Then tap Run. Each tech is saved in your config."),
    })
    local techStatus = ts:Paragraph({Title = T("Tech selecionada", "Selected tech"), Desc = sel .. ": " .. tc.status(sel)})
    local function refreshTech()
        setDesc(techStatus, sel .. ": " .. tc.status(sel))
    end
    ts:Dropdown({
        Title = "Tech", Values = tc.PRESETS, Value = sel,
        Callback = function(v)
            sel = v
            refreshTech()
        end,
    })
    ts:Button({Title = T("Executar", "Run"), Icon = "play", Callback = function() tc.play(sel) end})
    ts:Button({Title = T("Gravar", "Record"), Icon = "video", Callback = function() tc.record(sel) end})
    ts:Button({Title = T("Cancelar execução", "Cancel run"), Icon = "circle-stop", Callback = function() tc.cancel() end})
    ts:Button({Title = T("Apagar gravação", "Delete recording"), Icon = "trash-2", Callback = function()
        tc.clear(sel)
        refreshTech()
    end})
    local techHandler = function() refreshTech() end
    K.on("SLOT_CHANGED", techHandler)
    table.insert(slotHandlers, techHandler)

    local guide = TechTab:Section({Title = T("Guia das techs (wiki da comunidade)", "Tech guide (community wiki)"), Opened = false})
    guide:Paragraph({Title = "Twisted", Desc = T("Acerte os 4 M1, ande um pouco para trás e dê dash para frente antes do alvo cair no chão. Grave exatamente isso.", "Land the 4 M1s, walk back a little and dash forward before the target hits the ground. Record exactly that.")})
    guide:Paragraph({Title = "Supa (Martial Artist)", Desc = T("Uppercut do dragão a ~45 graus andando para o inimigo. Depois: Earth Splitting Strike a 3/4 da altura do pulo, com a câmera virada para o dragão.", "Dragon uppercut at ~45 degrees walking toward the enemy. Then: Earth Splitting Strike at 3/4 of the jump height, camera facing the dragon.")})
    guide:Paragraph({Title = "Oreo, K1MG, King, Kiba", Desc = T("Não achei passos confiáveis e escritos dessas techs. Faça você mesmo uma vez com a gravação (8s): o hub repete idêntico depois.", "I found no reliable written steps for these techs. Do it yourself once with the recorder (8s): the hub repeats it identically.")})
    local cfgSec = TechTab:Section({Title = T("Ajustes", "Tuning"), Opened = false})
    local supa = TechTab:Section({Title = T("Supa Tech automática", "Automatic Supa Tech"), Opened = false})
    plainToggle(supa, T("Supa Tech (dash colado após uppercut)", "Supa Tech (stuck dash after uppercut)"), "SupaOn", function(v)
        if v then tc.startSupaTech() else tc.stopSupaTech() end
    end, T("Ao fazer seu uppercut, dá dash sozinho (se o dash estiver pronto) e fica colado no inimigo. Precisa do uppercut aprendido na Calibração.", "On your uppercut it dashes by itself (if the dash is ready) and sticks to the enemy. Needs the uppercut learned in Calibration."), "tornado")
    supa:Slider({Title = T("Espera pós-uppercut (s)", "Wait after uppercut (s)"), Step = 0.02, Value = {Min = 0, Max = 0.6, Default = CFG.SupaDelay}, Callback = function(v) CFG.SupaDelay = v end})
    supa:Slider({Title = T("Duração (s)", "Duration (s)"), Step = 0.05, Value = {Min = 0.2, Max = 2, Default = CFG.SupaTime}, Callback = function(v) CFG.SupaTime = v end})
    supa:Slider({Title = T("Intervalo entre dashes (s)", "Gap between dashes (s)"), Step = 0.01, Value = {Min = 0.05, Max = 0.6, Default = CFG.SupaGap}, Callback = function(v) CFG.SupaGap = v end})
    supa:Slider({Title = T("Distância para colar (studs)", "Stick distance (studs)"), Step = 0.5, Value = {Min = 2, Max = 8, Default = CFG.SupaStick}, Callback = function(v) CFG.SupaStick = v end})
    local v1 = mods.v1
    if v1 then

        local rs = TechTab:Section({Title = T("Gravar tech (grave de verdade)", "Record tech (real recording)"), Opened = false})
        rs:Paragraph({Title = T("Como usar", "How to use"), Desc = T(
            "1) Fique perto de um inimigo ou dummy. 2) Toque em Começar a gravar. 3) Faça a tech inteira no jogo: dash, M1, golpes, movimento. 4) Toque em Parar e salvar. O hub guarda o que o jogo enviou e o seu caminho em relação ao inimigo, e reproduz igual (colando no alvo). Sem montar passos em listas.",
            "1) Stand near an enemy or dummy. 2) Tap Start recording. 3) Do the whole tech in game: dash, M1, moves, movement. 4) Tap Stop & save. The hub stores what the game sent and your path relative to the enemy, and replays it the same way (sticking to the target). No step lists to build.")})
        local macroName, macroSel = "", nil
        rs:Dropdown({Title = T("Tipo da tech", "Tech type"), Values = v1.KINDS, Value = CFG.TechKind, Callback = function(v) CFG.TechKind = v end})
        rs:Input({Title = T("Nome da tech", "Tech name"), Placeholder = T("ex.: MinhaTech", "e.g. MyTech"), Callback = function(v) macroName = tostring(v or "") end})
        rs:Button({Title = T("Começar a gravar", "Start recording"), Icon = "circle-dot", Callback = function() v1.macroStart() end})
        local macroDD
        local function macroList()
            local l = v1.macroNames()
            local out = {}
            for _, n in ipairs(l) do if n:sub(1, 2) ~= "__" then out[#out + 1] = n end end
            if #out == 0 then out = {T("(nenhuma)", "(none)")} end
            return out
        end
        rs:Button({Title = T("Parar e salvar", "Stop & save"), Icon = "square", Callback = function()
            local nm = v1.macroStop(macroName)
            if nm then
                pcall(function() macroDD:Refresh(macroList()) end)
                macroSel = nm
            end
        end})
        rs:Button({Title = T("Cancelar gravação", "Cancel recording"), Icon = "x", Callback = function() v1.macroCancel() end})
        macroDD = rs:Dropdown({Title = T("Techs gravadas/desenhadas", "Recorded/drawn techs"), Values = macroList(), Callback = function(v) macroSel = v end})
        rs:Button({Title = T("Atualizar lista", "Refresh list"), Icon = "refresh-cw", Callback = function() pcall(function() macroDD:Refresh(macroList()) end) end})
        local function selMacro()
            if not macroSel or not K.Macros[macroSel] then K.notify("Tech", T("Escolha uma tech da lista.", "Pick a tech from the list."), 3) return nil end
            return macroSel
        end
        rs:Button({Title = T("Executar", "Run"), Icon = "play", Callback = function()
            local n = selMacro()
            if n then
                local ok, why = v1.macroPlay(n)
                if not ok then K.notify("Tech", tostring(why), 3) end
            end
        end})
        local tuneButton
        tuneButton = rs:Button({Title = T("Ajustar tech", "Tune tech"), Icon = "sliders-horizontal", Callback = function()
            local n = selMacro()
            if not n then return end
            local m = K.Macros[n]
            K.panel("macro_" .. n, n, {
                {label = T("Seguir o caminho", "Follow path"), list = {"sim", "não"}, get = function() return (m.follow ~= false) and "sim" or "não" end,
                    set = function(v) m.follow = (v == "sim") pcall(K.saveConfig) end},
                {label = T("Executar", "Run"), button = true, fn = function() v1.macroPlay(n) end},
                {label = T("Parar", "Stop"), button = true, color = Color3.fromRGB(239, 68, 68), fn = function() v1.macroCancelPlay() end},
                {note = T("Dica: se a tech escorregar, desligue 'Seguir o caminho' e deixe só os golpes gravados.", "Tip: if the tech drifts, turn off 'Follow path' and keep only the recorded moves.")},
            }, {element = tuneButton})
        end})
        rs:Button({Title = T("Parar execução", "Stop run"), Icon = "circle-stop", Callback = function() v1.macroCancelPlay() end})
        rs:Button({Title = T("Apagar a selecionada", "Delete selected"), Icon = "trash-2", Callback = function()
            local n = selMacro()
            if n then v1.macroDelete(n) macroSel = nil pcall(function() macroDD:Refresh(macroList()) end) end
        end})
        K.on("MACROS_CHANGED", function() pcall(function() macroDD:Refresh(macroList()) end) end)

        local dr = TechTab:Section({Title = T("Estúdio de Techs: ver, desenhar e testar", "Tech Studio: view, draw and test"), Opened = true})
        dr:Paragraph({Title = T("Como usar", "How to use"), Desc = T(
            "Todas as trajetórias salvas ficam na lista do estúdio, com o tipo (Twisted, Oreo, Supa...). Toque numa para ver o desenho, ▶ para testar perto de um dummy e 'Ver no chão' para enxergar o caminho no jogo. Para criar: escolha o tipo, use Traçar a partir do ponto verde e depois marque Dash, M1, golpes etc. sobre o caminho.",
            "Every saved path is in the studio list, with its type (Twisted, Oreo, Supa...). Tap one to view it, ▶ to test near a dummy, and 'Show in game' to see the path on the ground. To create: pick the type, use Draw starting at the green dot, then drop Dash, M1, moves etc. on the path.")})
        dr:Button({Title = T("Abrir Estúdio de Techs", "Open Tech Studio"), Icon = "route", Callback = function() v1.drawOpen() end})
        dr:Button({Title = T("Fechar quadro", "Close board"), Icon = "x", Callback = function() v1.drawClose() end})
        addSlider(dr, T("Velocidade do caminho (studs/s)", "Path speed (studs/s)"), "DrawSpeed", 10, 120, 1)
        addSlider(dr, T("Suavizar o traço (0 = como desenhou)", "Smooth the stroke (0 = as drawn)"), "PathSmooth", 0, 12, 1)
        addSlider(dr, T("Velocidade máxima ao tocar (0 = sem limite)", "Max speed when playing (0 = no limit)"), "PathMaxSpeed", 0, 400, 5)

        local dh = TechTab:Section({Title = T("Dash: checagem e recarga", "Dash: check and cooldown"), Opened = false})
        dh:Paragraph({Title = T("Para que serve", "What it is for"), Desc = T(
            "Antes de uma tech que usa dash, o hub vê se o seu dash para frente já voltou. Se ainda estiver em recarga, ele espera um pouco ou não executa a tech (assim ela não sai pela metade). O detector aprende pelos seus dashes de verdade.",
            "Before a tech that dashes, the hub checks whether your forward dash is back. If still on cooldown it waits a little or skips the tech (so it never runs half done). The detector learns from your real dashes.")})
        plainToggle(dh, T("Lock-on: dash vai para o inimigo", "Lock-on: dash goes to the enemy"), "TechLock", function() end,
            T("No Twisted e nas outras techs, o dash segue o inimigo mesmo se a câmera estiver para outro lado", "Twisted and other techs dash at the enemy even if the camera looks elsewhere"), "crosshair", CFG.TechLock ~= false)
        plainToggle(dh, T("Câmera gira junto no Twisted", "Camera turns with Twisted"), "TwistCam", function() end, nil, "rotate-cw", CFG.TwistCam ~= false)
        plainToggle(dh, T("Esperar o dash para frente voltar", "Wait for front dash cooldown"), "FrontDashGate", function() end,
            T("Techs com dash para frente não disparam durante a recarga", "Front-dash techs do not fire during cooldown"), "gauge", CFG.FrontDashGate ~= false)
        addSlider(dh, T("Recarga do dash para frente (s)", "Front dash cooldown (s)"), "FrontDashCD", 1, 10, 0.5)
        plainToggle(dh, T("Mostrar medidor do dash", "Show dash meter"), "DashHud", function() end, nil, "gauge", CFG.DashHud ~= false)
        plainToggle(dh, T("Checar o dash antes das techs", "Check dash before techs"), "DashGate", function() end, nil, "gauge", CFG.DashGate ~= false)
        plainToggle(dh, T("Detector de dash ligado", "Dash detector on"), "DashWatch", function() end, nil, "radar", CFG.DashWatch ~= false)
        dh:Button({Title = T("Calibrar recarga do dash (10 s)", "Calibrate dash cooldown (10 s)"), Icon = "timer", Callback = function() v1.learnDashCD() end})
        dh:Button({Title = T("O dash está pronto?", "Is the dash ready?"), Icon = "info", Callback = function()
            local ok, rem = K.dashReady()
            K.notify("Dash", ok and T("Pronto.", "Ready.") or (T("Em recarga: ", "On cooldown: ") .. string.format("%.1fs", rem)), 3)
        end})
        addSlider(dh, T("Recarga do dash (s)", "Dash cooldown (s)"), "DashCD", 0.3, 8, 0.05)
        addSlider(dh, T("Esperar até (s) antes de desistir", "Wait up to (s) before giving up"), "DashWait", 0, 2, 0.05)
        addSlider(dh, T("Sensibilidade do detector", "Detector sensitivity"), "DashSpike", 10, 80, 1)
        plainToggle(dh, T("Techs giram só o personagem (sem Shift Lock)", "Techs turn only the character (no Shift Lock)"), "UT_CharTurn", function() end, nil, "move", CFG.UT_CharTurn ~= false)
        plainToggle(dh, T("Tech Lib desliga o Shift Lock ao executar", "Tech Lib disables Shift Lock when it runs"), "AutoNoShiftlock", function() end, nil, "lock-open", CFG.AutoNoShiftlock ~= false)
        plainToggle(dh, T("Dash sem endlag", "No-endlag dash"), "V1_NoEndlag", function(v) v1.setNoEndlag(v) end,
            T("Ao dar dash cancela o deslize/animação do dash anterior e tenta repetir o dash para frente se o jogo ainda estiver em recarga. Teste no jogo.",
              "When you dash it cancels the previous dash slide/animation and tries to repeat the forward dash if the game is still on cooldown. Test in-game."), "zap", false)
        plainToggle(dh, T("Floater (após o uppercut)", "Floater (after the uppercut)"), "FloatOn", function(v) v1.setFloater(v) end,
            T("Depois do uppercut: espera, salta, dá o dash e contorna o inimigo em arco até colar nele. Só gira o personagem, a câmera não mexe. Os ajustes e o botão Executar agora ficam embaixo da função.",
              "After the uppercut: waits, jumps, dashes and arcs around the enemy until close. Turns only the character, camera untouched. Settings and the Run now button sit under the feature."), "move", false)
        plainToggle(dh, T("Loop em curva (dash em laço até o inimigo)", "Curved loop (looping dash ending on the enemy)"), "LoopOn", function(v) v1.setLoop(v) end,
            T("O personagem faz uma reta, um laço, um flick e termina virado para o inimigo mais próximo (só gira o personagem, a câmera não mexe). Os ajustes ficam embaixo da função.",
              "Your character runs a straight, a loop, a flick and ends facing the nearest enemy (turns only the character, camera untouched). Settings sit under the feature."), "repeat", false)
    end

    cfgSec:Slider({Title = T("Multiplicador de delay", "Delay multiplier"), Step = 0.05,
        Value = {Min = 0.1, Max = 3, Default = CFG.TechDelayMul},
        Callback = function(v) CFG.TechDelayMul = v end})
    plainToggle(cfgSec, "Auto-tech no uppercut (Oreo)", nil, function(v)
        if v then tc.startAutoUppercutTech("Oreo") else tc.stopAutoUppercutTech() end
    end, "Requer aprender o uppercut na aba Calibração e gravar a tech Oreo", "repeat")
    cfgSec:Slider({Title = T("Atraso da auto-tech (s)", "Auto-tech delay (s)"), Step = 0.01,
        Value = {Min = 0, Max = 1, Default = CFG.OreoStart},
        Callback = function(v) CFG.OreoStart = v end})
else
    lockedSection(TechTab, "Techs", "PREMIUM+")
end

if mods.techlib then
    local tl = mods.techlib
    pcall(tl.syncCustom)
    local sel = tl.ORDER[1]
    local loading = false
    local cat = "Todas"
    local ctl = {}
    local info
    local function names()
        local out = {}
        for _, n in ipairs(tl.byCategory(cat)) do table.insert(out, n) end
        return out
    end
    local function describe()
        local d = tl.DEF[sel]
        local ok, bad = tl.stats()
        setDesc(info, sel .. " [" .. K.tr(d.status) .. "] · " .. K.tr(d.cat) .. "\n" .. K.tr(d.desc) ..
            T("\nGatilho: ", "\nTrigger: ") .. K.tr(tl.getTrigger(sel)) .. T(" · Sucesso ", " · Success ") .. ok .. T(" / Falha ", " / Fail ") .. bad)
    end
    local function loadSel()
        loading = true
        local p = tl.getP(sel)
        pcall(function() ctl.d1:Set(p.d1) end)
        pcall(function() ctl.d2:Set(p.d2) end)
        pcall(function() ctl.sens:Set(p.sens) end)
        pcall(function() ctl.steps:Set(p.steps) end)
        pcall(function() ctl.yaw:Set(p.yaw) end)
        pcall(function() ctl.turns:Set(p.turns) end)
        pcall(function() ctl.up:Set(p.up) end)
        pcall(function() ctl.up2:Set(p.up2) end)
        pcall(function() ctl.dir:Select(K.tr(p.dir == "L" and "Esquerda" or "Direita")) end)
        pcall(function() ctl.curve:Select(K.tr(p.curve == "linear" and "Linear" or "Curva")) end)
        pcall(function() ctl.prog:Set(tl.getProg(sel)) end)
        pcall(function() ctl.hot:Set(tl.getHotkey(sel) or "") end)
        pcall(function()
            local cur = tl.getTrigger(sel)
            local vals = {"manual", "m1:2", "m1:3", "m1:4", "uppercut"}
            local seen = {}
            for _, x in ipairs(vals) do seen[x] = true end
            if not seen[cur] then vals[#vals + 1] = cur end
            ctl.trig:Refresh(vals)
            ctl.trig:Select(cur)
        end)
        pcall(function() tl.setActive(sel) end)
        loading = false
        describe()
    end
    local function setP(k) return function(v) if not loading then tl.setP(sel, k, v) end end end

    local sec = TLTab:Section({Title = T("Biblioteca de techs", "Tech library"), Opened = true})
    info = sec:Paragraph({Title = T("Tech selecionada", "Selected tech"), Desc = "-"})
    sec:Paragraph({Title = T("Aviso", "Note"), Desc = T(
        "Os programas são aproximações editáveis. Ajuste os tempos e use os gravadores da Calibração se preferir.",
        "Programs are editable approximations. Tune timings or use the Calibration recorders.")})
    sec:Dropdown(K.trDD({Title = T("Categoria", "Category"), Values = tl.CATS, Value = "Todas", Callback = function(v)
        cat = v
        local l = names()
        pcall(function() ctl.pick:Refresh(l) end)
        if l[1] then sel = l[1]; pcall(function() ctl.pick:Select(sel) end); loadSel() end
    end}))
    sec:Input({Title = T("Buscar", "Search"), Placeholder = "oreo, twisted, backdash...", Callback = function(v)
        local l = tl.search(v)
        if #l > 0 then pcall(function() ctl.pick:Refresh(l) end); sel = l[1]; pcall(function() ctl.pick:Select(sel) end); loadSel() end
    end})
    ctl.pick = sec:Dropdown({Title = "Tech", Values = names(), Value = sel, Callback = function(v) sel = v loadSel() end})
    sec:Button({Title = T("Executar", "Run"), Icon = "play", Callback = function()
        local ok, err = tl.run(sel)
        if not ok then K.notify("TechLib", tostring(err), 3) end
    end})
    sec:Button({Title = T("Testar no dummy/alvo", "Test on dummy/target"), Icon = "crosshair", Callback = function() tl.test(sel) end})
    sec:Button({Title = T("CANCELAR (emergência)", "CANCEL (emergency)"), Icon = "circle-stop", Callback = tl.cancel})
    sec:Button({Title = T("Marcar sucesso", "Mark success"), Icon = "check", Callback = function() tl.mark(sel, true) describe() end})
    sec:Button({Title = T("Marcar falha", "Mark failure"), Icon = "x", Callback = function() tl.mark(sel, false) describe() end})
    sec:Toggle({Title = T("Favorita", "Favorite"), Default = false, Callback = function(v) if not loading then tl.setFav(sel, v) end end})
    local histPara = sec:Paragraph({Title = T("Histórico", "History"), Desc = "-"})
    sec:Button({Title = T("Atualizar histórico", "Refresh history"), Icon = "refresh-cw", Callback = function()
        local h = tl.history()
        setDesc(histPara, #h > 0 and table.concat(h, "\n") or "-")
        describe()
    end})

    local par = TLTab:Section({Title = T("Parâmetros da tech", "Tech parameters"), Opened = false})
    local function sl(key, title, mn, mx, st)
        ctl[key] = par:Slider({Title = title, Step = st, Value = {Min = mn, Max = mx, Default = mn}, Callback = setP(key)})
    end
    sl("d1", T("Atraso antes (s)", "Delay before (s)"), 0, 1, 0.01)
    sl("d2", T("Atraso depois (s)", "Delay after (s)"), 0, 1, 0.01)
    sl("sens", T("Sensibilidade da câmera (x)", "Camera sensitivity (x)"), 0.2, 3, 0.05)
    sl("steps", T("Passos do flick", "Flick steps"), 1, 24, 1)
    sl("yaw", T("Ângulo do flick (graus)", "Flick angle (deg)"), 0, 360, 5)
    sl("turns", T("Giros (multi-turn)", "Turns (multi-turn)"), 1, 4, 1)
    sl("up", T("Skill principal (0 = nenhuma)", "Main skill (0 = none)"), 0, 4, 1)
    sl("up2", T("Skill secundária (0 = nenhuma)", "Second skill (0 = none)"), 0, 4, 1)
    ctl.dir = par:Dropdown(K.trDD({Title = T("Direção", "Direction"), Values = {"Direita", "Esquerda"}, Value = "Direita", Callback = function(v)
        if not loading then tl.setP(sel, "dir", v == "Esquerda" and "L" or "R") end
    end}))
    ctl.curve = par:Dropdown(K.trDD({Title = T("Câmera", "Camera"), Values = {"Curva", "Linear"}, Value = "Curva", Callback = function(v)
        if not loading then tl.setP(sel, "curve", v == "Linear" and "linear" or "curve") end
    end}))
    ctl.prog = par:Input({Title = T("Programa (editável)", "Program (editable)"), Placeholder = "w:0.1,dash,...", Callback = function(v)
        if not loading and tostring(v or "") ~= "" then tl.setProg(sel, tostring(v)) end
    end})
    ctl.hot = par:Input({Title = T("Tecla (só PC, ex: G)", "Hotkey (PC only, e.g. G)"), Placeholder = "G", Callback = function(v)
        if not loading then tl.setHotkey(sel, tostring(v or ""):upper()) end
    end})
    ctl.trig = par:Dropdown({Title = T("Gatilho (celular e PC)", "Trigger (mobile & PC)"), Values = {"manual", "m1:2", "m1:3", "m1:4", "uppercut", "anim:13294471966", "anim:10479335397|13380255751", "anim:10491993682"}, Value = "manual", Callback = function(v)
        if not loading then tl.setTrigger(sel, v) describe() end
    end})
    par:Button({Title = T("Restaurar padrão", "Reset to default"), Icon = "undo-2", Callback = function() tl.reset(sel) loadSel() end})

    local au = TLTab:Section({Title = T("Execução automática", "Auto trigger"), Opened = false})
    au:Paragraph({Title = T("Como funciona", "How it works"), Desc = T(
        "Ligue para a tech selecionada disparar sozinha pelo gatilho (uppercut, 2-4 M1 ou animação). Se o gatilho estiver em 'manual', o hub usa 'uppercut'.",
        "Turn on to make the selected tech fire by itself from its trigger (uppercut, 2-4 M1 or animation). If the trigger is 'manual', the hub uses 'uppercut'.")})
    ctl.auto = au:Toggle({Title = T("Executar sozinha (gatilho)", "Auto-run (trigger)"), Default = false, Callback = function(v)
        if loading then return end
        if v then
            if tl.getTrigger(sel) == "manual" then
                tl.setTrigger(sel, "uppercut")
                pcall(function() ctl.trig:Select("uppercut") end)
            end
            tl.setActive(sel)
            tl.setAuto(true, sel)
            K.notify("TechLib", sel .. " → " .. tl.getTrigger(sel), 4)
        else
            tl.setAuto(false)
        end
        describe()
    end})
    local sx = TLTab:Section({Title = T("Shift Lock e giro", "Shift Lock & spin"), Opened = false})
    sx:Paragraph({Title = "Spin Dash", Desc = T(
        "Tira o Shift Lock, dá o dash, gira o personagem e religa. Use as techs 'Spin Dash'. Passos novos: slx (Shift Lock off), slr (volta), spin:graus:seg:passos, home+:vel / home- (guiar até o alvo).",
        "Turns Shift Lock off, dashes, spins the character, turns it back on. Use the 'Spin Dash' techs. New steps: slx, slr, spin:deg:sec:steps, home+:speed / home-.")})
    sx:Toggle({Title = T("Face Lock (olhar o inimigo mais próximo)", "Face Lock (face nearest enemy)"), Default = false, Callback = function(v) tl.setFaceLock(v) end})
    sx:Button({Title = T("Shift Lock OFF agora", "Shift Lock OFF now"), Icon = "x", Callback = function() tl.forceShiftlock("off") end})
    sx:Button({Title = T("Shift Lock ON agora", "Shift Lock ON now"), Icon = "check", Callback = function() tl.forceShiftlock("on") end})
    sx:Button({Title = T("Shift Lock padrão do jogo", "Game default Shift Lock"), Icon = "undo-2", Callback = function() tl.forceShiftlock("game") end})
    task.defer(loadSel)
end

do
    local gs = TLTab:Section({Title = T("Entrada direta e golpes por nome", "Direct input & moves by name"), Opened = false})
    gs:Paragraph({Title = T("Para que serve", "What it does"), Desc = T(
        "Entrada direta: M1, block e dash saem pelo canal do próprio personagem (funciona no celular sem teclado). Golpes por nome usam a ferramenta do golpe, sem depender da tecla.",
        "Direct input: M1, block and dash go through your character's channel (works on mobile). Moves by name use the move tool, no key needed.")})
    gs:Toggle({Title = T("Entrada direta (M1/Block/Dash)", "Direct input (M1/Block/Dash)"), Default = CFG.DirectInput ~= false, Callback = function(v)
        CFG.DirectInput = v CFG.DirectDash = v
    end})
    gs:Toggle({Title = T("Skills 1-4 pela ordem das ferramentas", "Skills 1-4 by tool order"), Default = CFG.SkillByTool == true, Callback = function(v) CFG.SkillByTool = v end})
    local picked
    local dd = gs:Dropdown({Title = T("Suas ferramentas/golpes", "Your tools/moves"), Values = K.toolList(), Callback = function(v) picked = v end})
    gs:Button({Title = T("Atualizar lista", "Refresh"), Icon = "refresh-cw", Callback = function() pcall(function() dd:Refresh(K.toolList()) end) end})
    gs:Button({Title = T("Usar golpe selecionado", "Use selected move"), Icon = "play", Callback = function()
        if picked and K.useTool(picked) then K.notify("Golpe", picked, 2) else K.notify("Golpe", T("Escolha um golpe da lista.", "Pick a move."), 3) end
    end})
end

if mods.techlib then
    local tl = mods.techlib
    local csec = TLTab:Section({Title = T("Tech em texto (avançado)", "Text program (advanced)"), Opened = false})
    local cname, cprog = "", ""
    local cprogBox
    csec:Paragraph({Title = T("Criar tech de verdade", "Real tech creation"), Desc = T(
        "Para criar sua tech sem escolher nada em lista: vá na aba Techs e use 'Gravar tech' (você luta e o hub grava ações, tempos, dash e a trajetória) ou 'Desenhar tech' (desenhe o caminho no quadro). Aqui embaixo fica só o modo avançado: gravar como programa em texto e editar à mão. O gatilho da tech se escolhe ao armá-la (painel pequeno).",
        "To create your tech without picking from lists: open the Techs tab and use 'Record tech' (you fight and the hub records actions, timing, dash and the path) or 'Draw tech' (draw the path on the board). This section is only the advanced mode: record as a text program and edit by hand. The tech trigger is chosen when you arm it (small panel).")})
    csec:Button({Title = T("Gravar como texto", "Record as text"), Callback = function()
        tl.recStart()
        if mods.arena then
            mods.arena.onRecStopped = function(p) cprog = p pcall(function() cprogBox:Set(p) end) end
            pcall(mods.arena.recHud, true)
        end
        K.notify("TechLib", T("Gravando... faça a sequência (ou use o painel de botões) e toque em Parar.", "Recording... do the sequence (or use the button panel) then tap Stop."), 4)
    end})
    csec:Button({Title = T("Parar gravação", "Stop recording"), Callback = function()
        cprog = tl.recStop()
        if mods.arena then pcall(mods.arena.recHud, false) end
        pcall(function() cprogBox:Set(cprog) end)
        K.notify("TechLib", T("Gravado: ", "Recorded: ") .. (cprog ~= "" and cprog or "(vazio)"), 5)
    end})
    cprogBox = csec:Input({Title = T("Programa (editável)", "Program (editable)"), Placeholder = "m1,w:0.1,dash,s2", Callback = function(v) cprog = v end})
    csec:Input({Title = T("Nome da tech", "Tech name"), Placeholder = T("Minha tech 1", "My tech 1"), Callback = function(v) cname = v end})
    csec:Button({Title = T("Salvar tech", "Save tech"), Callback = function()
        local ok, err = tl.createCustom(cname, cprog, "")
        if ok then
            pcall(K.saveConfig)
            K.notify("TechLib", T("Salva em 'Minhas techs'. Reabra a aba para ver na lista.", "Saved in 'Minhas techs'. Re-open the tab to see it."), 5)
        else K.notify("TechLib", tostring(err), 5) end
    end})
    csec:Button({Title = T("Testar programa agora", "Test program now"), Callback = function()
        local ok = tl.createCustom("__teste", cprog, "")
        if ok then tl.run("__teste") task.delay(8, function() tl.deleteCustom("__teste") end) end
    end})
    if K.getUIClass() == "ADMIN" or K.getUIClass() == "EXECUTOR" then
        csec:Button({Title = T("Prévia da trajetória do programa", "Preview program trajectory"), Icon = "route", Callback = function()
            local ok = tl.createCustom("__prev", cprog, "")
            if not ok then return end
            local okP, info = tl.previewPath("__prev")
            tl.deleteCustom("__prev")
            K.notify("Trajetória", okP and (T("Linha azul por ", "Blue line for ") .. tostring(info) .. T(" deslocamentos (estimativa).", " moves (estimate).")) or tostring(info), 5)
        end})
    end
    csec:Button({Title = T("Apagar tech própria (nome acima)", "Delete own tech (name above)"), Callback = function()
        K.notify("TechLib", tl.deleteCustom(cname) and "Apagada." or "Nenhuma tech própria com esse nome.", 4)
        pcall(K.saveConfig)
    end})
end

if mods.v1 then
    local v1 = mods.v1
    local lv = LiveTab:Section({Title = T("HUD dinâmico", "Dynamic HUD"), Opened = true})
    lv:Paragraph({Title = T("O que é", "What it is"), Desc = T(
        "Radar redondo com os inimigos (cor pela vida), setas vermelhas que apontam quem está atacando você e um medidor com DPS, dano total e barra de recarga do dash. Todos arrastáveis.",
        "Round radar with enemies (color by health), red arrows pointing to whoever is attacking you and a meter with DPS, total damage and a dash cooldown bar. All draggable.")})
    plainToggle(lv, T("Radar redondo (cor pela vida)", "Round radar (color by health)"), "V1_Radar", function(v) v1.setRadar(v) end, nil, "radar", CFG.V1_Radar)
    addSlider(lv, T("Alcance do radar (studs)", "Radar range (studs)"), "V1_RadarRange", 40, 400, 10)
    plainToggle(lv, T("Alerta de perigo (setas)", "Danger alert (arrows)"), "V1_Danger", function(v) v1.setDanger(v) end, nil, "bell-ring", CFG.V1_Danger)
    addSlider(lv, T("Alcance do alerta (studs)", "Alert range (studs)"), "V1_DangerRange", 15, 150, 5)
    plainToggle(lv, T("Medidor DPS + dash", "DPS + dash meter"), "V1_Stats", function(v) v1.setStats(v) end, nil, "gauge", CFG.V1_Stats)
    task.defer(function() pcall(v1.reapply) end)
else
    local lv = LiveTab:Section({Title = T("Módulo ausente", "Module missing"), Opened = false})
    lv:Paragraph({Title = "v1.lua", Desc = T(
        "O módulo v1.lua não foi carregado, então esta aba está vazia. Confira se o arquivo v1.lua está no seu repositório (mesmo nome, mesma pasta do loader) e execute de novo.",
        "The v1.lua module did not load, so this tab is empty. Make sure v1.lua is in your repository (same name, same folder as the loader) and run again.")})
end

do
    local em = mods.emotes
    local sel, candSel
    local lib = EmoteTab:Section({Title = T("Biblioteca de emotes", "Emote library"), Opened = true})
    lib:Paragraph({
        Title = T("Todos os emotes, mesmo sem ter", "All emotes, even if you don't own them"),
        Desc = T("A animação toca no seu personagem e os outros jogadores veem. Para ter os IDs: ligue Espionar (copia os emotes que os outros usam) ou digite um ID.",
            "The animation plays on your character and other players see it. To get IDs: enable Spy (copies emotes others use) or type an ID."),
    })
    local dd = lib:Dropdown({
        Title = "Emote", Values = em.list(),
        Callback = function(v) sel = v end,
    })
    local function refreshLib()
        local names = em.list()
        if #names == 0 then names = {"(vazio)"} end
        pcall(function() dd:Refresh(names) end)
    end
    lib:Button({Title = T("Tocar", "Play"), Icon = "play", Callback = function()
        if not sel or sel == "(vazio)" then K.notify("Emotes", "Escolha um emote.", 3) return end
        if not em.play(sel) then K.notify("Emotes", "Não deu para tocar.", 3) end
    end})
    lib:Button({Title = T("Parar emote", "Stop emote"), Icon = "circle-stop", Callback = function() em.stop() end})
    lib:Button({Title = T("Apagar da biblioteca", "Delete from library"), Icon = "trash-2", Callback = function()
        if sel then em.remove(sel) end
    end})
    plainToggle(lib, T("Repetir (loop)", "Loop"), "EmoteLoop", function() end, nil, "repeat", CFG.EmoteLoop)
    plainToggle(lib, T("Parar ao andar", "Stop when moving"), "EmoteStopOnMove", function() end, nil, nil, CFG.EmoteStopOnMove)
    local defDD = lib:Dropdown({Title = T("Emotes padrão do Roblox", "Default Roblox emotes"), Values = em.DEFAULT,
        Callback = function(v) em.play(v) end})

    local add = EmoteTab:Section({Title = T("Adicionar por ID", "Add by ID"), Opened = false})
    local nm, idv = "", ""
    add:Input({Title = T("Nome", "Name"), Callback = function(v) nm = tostring(v or "") end})
    add:Input({Title = "ID", Callback = function(v) idv = tostring(v or "") end})
    add:Button({Title = T("Salvar emote", "Save emote"), Icon = "save", Callback = function()
        if em.add(nm, idv) then K.notify("Emotes", "Salvo.", 3) else K.notify("Emotes", "ID inválido ou já existe.", 3) end
    end})
    add:Button({Title = T("Testar o ID", "Test the ID"), Icon = "play", Callback = function() em.playId(idv:match("%d+")) end})

    local spy = EmoteTab:Section({Title = T("Espionar e coletar", "Spy and collect"), Opened = false})
    plainToggle(spy, T("Espionar emotes dos outros", "Spy on others' emotes"), "EmoteSpy", function(v)
        if v then em.startSpy() else em.stopSpy() end
    end, T("Lista as animações de ação que os outros tocam", "Lists action animations others play"), "eye")
    plainToggle(spy, T("Auto-coletar (salva sozinho o que parece emote)", "Auto-collect (saves what looks like an emote)"), "EmoteAutoClaim",
        function() end, T("Salva na biblioteca animações com nome emote/dance/taunt...", "Saves animations named emote/dance/taunt..."), "download", CFG.EmoteAutoClaim)
    spy:Button({Title = T("Aprender os meus emotes (10s)", "Learn my emotes (10s)"), Icon = "brain", Callback = function() em.learnMine(10) end})
    local cdd = spy:Dropdown({Title = T("Candidatos coletados", "Collected candidates"), Values = {"(vazio)"}, Callback = function(v) candSel = v end})
    spy:Button({Title = T("Atualizar candidatos", "Refresh candidates"), Icon = "refresh-cw", Callback = function()
        local l = em.candidateList()
        if #l == 0 then l = {"(vazio)"} end
        pcall(function() cdd:Refresh(l) end)
    end})
    spy:Button({Title = T("Testar candidato", "Preview candidate"), Icon = "play", Callback = function()
        local id = candSel and candSel:match("^(%d+)")
        if id then em.playId(id) end
    end})
    spy:Button({Title = T("Salvar candidato na biblioteca", "Save candidate to library"), Icon = "save", Callback = function()
        local id = candSel and candSel:match("^(%d+)")
        if not id then return end
        local c = em.candidates[id]
        em.add(c and c.name or nil, id)
    end})
    local emH = function() refreshLib() end
    K.on("EMOTES_CHANGED", emH)
    table.insert(emoteHandlers, emH)
end

do
    local ex = mods.extras
    local dash = AssistTab:Section({Title = "Dash Assist", Opened = true})
    dash:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Quando VOCÊ dá um dash, o hub vira o personagem e a câmera para o inimigo mais próximo (funciona com shiftlock). No side dash, o lado do dash aponta para o inimigo; no dash normal, você vai de frente nele. Precisa gravar Dash, Dash Esquerda e Dash Direita na Calibração para o hub reconhecer qual você usou.",
            "When YOU dash, the hub turns your character and camera to the nearest enemy (works with shiftlock). On a side dash the dash side points at the enemy; on a front dash you go straight at them. Record Dash, Dash Left and Dash Right in Calibration so the hub can tell which one you used."),
    })
    plainToggle(dash, "Dash Assist", "DashAssist", function(v) ex.setDashAssist(v) end, nil, "navigation")
    plainToggle(dash, T("Assistir side dash", "Assist side dash"), "DashAssistSide", function() end, nil, nil, CFG.DashAssistSide)
    plainToggle(dash, T("Assistir dash normal (frente)", "Assist front dash"), "DashAssistFront", function() end, nil, nil, CFG.DashAssistFront)
    addSlider(dash, T("Alcance do lock-on", "Lock-on range"), "DashAssistRange", 10, 120, 1)
    addSlider(dash, T("Ângulo do side dash (0 = direto no inimigo)", "Side dash angle (0 = straight at enemy)"), "DashAssistAngle", 0, 80, 1)
    addSlider(dash, T("Duração do lock (s)", "Lock duration (s)"), "DashAssistTime", 0.15, 1, 0.05)

    if mods.power and mods.power.setInfSideDash then
        local pw2 = mods.power
        local inf = AssistTab:Section({Title = T("Side dash infinito", "Infinite side dash"), Opened = false})
        inf:Paragraph({
            Title = T("Como funciona", "How it works"),
            Desc = T("Side dash sem esperar cooldown: quando o jogo recusa seu dash, o hub dispara o comando e desliza você para o lado em volta do inimigo. Grave Dash Esquerda e Dash Direita na Calibração. O deslize é local; animação e i-frames só vêm se o servidor aceitar o comando.",
                "Side dash without waiting for cooldown: when the game refuses your dash, the hub fires the command and slides you sideways around the enemy. Record Dash Left and Dash Right in Calibration. The slide is local; animation and i-frames only come if the server accepts the command."),
        })
        plainToggle(inf, T("Side dash infinito", "Infinite side dash"), "InfSideDash", function(v) pw2.setInfSideDash(v) end, nil, "chevrons-right")
        addSlider(inf, T("Distância (studs)", "Distance (studs)"), "InfDashDist", 4, 40, 1)
        addSlider(inf, T("Duração (s)", "Duration (s)"), "InfDashTime", 0.08, 0.5, 0.01)
        addSlider(inf, T("Intervalo mínimo (s)", "Minimum gap (s)"), "InfDashGap", 0.05, 0.6, 0.01)
        addSlider(inf, T("Alcance para achar o inimigo (studs)", "Range to find the enemy (studs)"), "InfDashRange", 10, 120, 1)
        plainToggle(inf, T("Girar em volta do inimigo", "Circle around the enemy"), "InfDashFace", function() end, nil, nil, CFG.InfDashFace)
        plainToggle(inf, T("Limpar cooldown local do dash", "Clear local dash cooldown"), "InfDashClean", function() end, nil, nil, CFG.InfDashClean)
        plainToggle(inf, T("Auto strafe (dash lateral sozinho perto de inimigo)", "Auto strafe (side dash on its own near an enemy)"), "InfDashAuto", function() end, nil, nil, CFG.InfDashAuto)
        addSlider(inf, T("Intervalo do auto strafe (s)", "Auto strafe gap (s)"), "InfDashAutoGap", 0.15, 1.2, 0.05)
    end

    local cam = AssistTab:Section({Title = "Camlock", Opened = false})
    plainToggle(cam, "Camlock", "Camlock", function(v) ex.setCamlock(v) end,
        T("Trava a câmera no inimigo mais próximo e mantém nele; funciona com shiftlock", "Locks the camera onto the nearest enemy and sticks to it; works with shiftlock"), "locate-fixed")
    addSlider(cam, T("Alcance", "Range"), "CamlockRange", 15, 200, 1)
    addSlider(cam, T("Suavização (1 = instantâneo)", "Smoothing (1 = instant)"), "CamlockSmooth", 0.05, 1, 0.05)
    addSlider(cam, T("Antecipação da mira (s)", "Aim lead (s)"), "CamlockLead", 0, 0.3, 0.01)

    local hud = AssistTab:Section({Title = "HUDs", Opened = false})
    plainToggle(hud, "Target HUD", "TargetHUD", function(v) ex.setTargetHUD(v) end, T("Vida, distância, DPS, dano total e combo do alvo", "Target HP, distance, DPS, total damage and combo"), "crosshair")
    plainToggle(hud, T("Radar simples", "Simple radar"), "Radar", function(v) ex.setRadar(v) end, T("Mini-mapa com inimigos (dummies em amarelo)", "Minimap with enemies (dummies in yellow)"), "radar")
    addSlider(hud, T("Alcance do radar", "Radar range"), "RadarRange", 40, 400, 5)
    plainToggle(hud, "Tracers", "Tracers", function(v) ex.setTracers(v) end, T("Linhas até cada inimigo", "Lines to every enemy"), "eye")
    plainToggle(hud, T("Números de dano", "Damage numbers"), "DamageNumbers", function(v) ex.setDamageNumbers(v) end, nil, "flame")

    local tools = AssistTab:Section({Title = T("Ferramentas", "Tools"), Opened = false})
    plainToggle(tools, T("Modo streamer (esconde nomes)", "Streamer mode (hide names)"), "Streamer", function(v) ex.setStreamer(v) end, nil, "eye-off")
    plainToggle(tools, "Auto Rejoin", "AutoRejoin", function(v) ex.setAutoRejoin(v) end, T("Volta ao jogo sozinho se você cair", "Rejoins automatically if you disconnect"), "refresh-cw")
    plainToggle(tools, T("Botão de pânico na tela", "On-screen panic button"), "PanicButton", function(v) ex.setPanicButton(v) end,
        T("Para tudo e te leva para a zona segura com um toque", "Stops everything and sends you to the safe zone in one tap"), "shield")

    if true then
        local sd = AssistTab:Section({Title = "PREMIUM+", Opened = false})
        plainToggle(sd, "Side Dodge", "SideDodge", function(v) ex.setSideDodge(v) end,
            T("Dá side dash (alterna os lados) ao ser atacado. Precisa de Dash Esquerda/Direita gravados.", "Side dashes (alternating sides) when attacked. Needs Dash Left/Right recorded."), "wind")
        addSlider(sd, T("Intervalo mínimo (s)", "Minimum gap (s)"), "SideDodgeGap", 1, 8, 0.1)
    else
        lockedSection(AssistTab, "Side Dodge", "PREMIUM+")
    end
    if true then
        local tn = AssistTab:Section({Title = "VIP+", Opened = false})
        plainToggle(tn, "Auto Taunt", "AutoTaunt", function(v) ex.setAutoTaunt(v) end,
            T("Toca um emote da sua biblioteca quando um inimigo perto de você morre", "Plays an emote from your library when a nearby enemy dies"), "message-circle")
    else
        lockedSection(AssistTab, "Auto Taunt", "VIP+")
    end
end

do
    local pw = mods.power
    local LP = Players.LocalPlayer
    local function setList(keys)
        for _, k in ipairs(keys) do
            local t = uiToggles[k]
            if t then pcall(function() t:Set(true) end) end
        end
    end
    local pre = PowerTab:Section({Title = T("Presets (1 toque)", "Presets (1 tap)"), Opened = true})
    pre:Paragraph({
        Title = T("O que fazem", "What they do"),
        Desc = T("Ligam vários recursos de uma vez (só os que sua classe pode usar). Para desligar, use Parar tudo no Início.",
            "Turn several features on at once (only those your class can use). Use Stop everything on Home to turn off."),
    })
    pre:Button({Title = T("Duelo", "Duel"), Icon = "swords", Callback = function()
        setList({"AutoBlock", "AutoBlackFlash", "M1Magnet", "SkillAssist", "DashBoost", "NoKnockback", "PingComp", "DashAssist", "Camlock"})
    end})
    pre:Button({Title = T("Defesa total", "Full defense"), Icon = "shield", Callback = function()
        setList({"AutoBlock", "BlinkDodge", "FaceAttacker", "NoKnockback", "PingComp", "AutoRagdollCancel", "AntiStun"})
    end})
    pre:Button({Title = T("Caçador", "Hunter"), Icon = "crosshair", Callback = function()
        setList({"KillSteal", "M1Magnet", "PunishTP", "AutoBlock", "NoKnockback"})
    end})

    local off = PowerTab:Section({Title = T("Assistentes de ataque", "Attack assists"), Opened = false})
    off:Paragraph({
        Title = T("Importante", "Important"),
        Desc = T("Estes recursos agem na hora em que VOCÊ usa M1, golpe, ult ou dash. Para o hub reconhecer cada ação, grave-as antes na Calibração (M1, Golpe 1-4, Ult, Dash...). Exigem executor com hookmetamethod.",
            "These act the moment YOU use M1, a skill, ult or dash. Record each action first in Calibration (M1, Skill 1-4, Ult, Dash...). Need an executor with hookmetamethod."),
    })
    if true then
        plainToggle(off, "Skill Assist", "SkillAssist", function(v) pw.setSkillAssist(v) end,
            T("Seus golpes 1-4 viram e travam a câmera no inimigo mais próximo", "Skills 1-4 turn you and lock the camera onto the nearest enemy"), "target")
        plainToggle(off, "Ult Assist", "UltAssist", function(v) pw.setUltAssist(v) end,
            T("A ult mira no inimigo mais próximo (trava mais longa)", "Ult aims at the nearest enemy (longer lock)"), "sparkles")
        plainToggle(off, T("Aproximar ao usar golpe", "Close in on skill"), "AssistClose", function() end,
            T("Se o inimigo estiver longe, teleporta para perto antes do golpe", "If the enemy is far, teleports next to them before the skill"), "move")
        addSlider(off, T("Alcance dos assistentes", "Assist range"), "AssistRange", 10, 120, 1)
        plainToggle(off, "M1 Magnet", "M1Magnet", function(v) pw.setM1Magnet(v) end,
            T("Seu M1 nunca erra: cola atrás do inimigo e mira", "Your M1 never misses: snaps behind the enemy and aims"), "magnet")
        addSlider(off, T("Alcance do M1 Magnet", "M1 Magnet range"), "M1MagnetRange", 5, 40, 1)
        plainToggle(off, "Dash Boost", "DashBoost", function(v) pw.setDashBoost(v) end,
            T("Seus dashes vão mais longe (frente, lado e trás)", "Your dashes travel further (front, side, back)"), "chevrons-right")
        addSlider(off, T("Extra dash frente (studs)", "Front dash extra (studs)"), "DashBoostFront", 0, 30, 1)
        addSlider(off, T("Extra dash lado (studs)", "Side dash extra (studs)"), "DashBoostSide", 0, 30, 1)
        addSlider(off, T("Extra dash trás (studs)", "Back dash extra (studs)"), "DashBoostBack", 0, 30, 1)
        plainToggle(off, "Air Combo Lock", "AirLock", function(v) pw.setAirLock(v) end,
            T("Se você e o inimigo estão no ar, acompanha a altura dele", "When you and the enemy are airborne, follows his height"), "feather")
    else
        lockedSection(PowerTab, T("Assistentes de ataque", "Attack assists"), "PREMIUM+")
    end
    plainToggle(off, "M1 Spam", "M1Spam", function(v) pw.setM1Spam(v) end,
        T("M1 em velocidade máxima", "M1 at max speed"), "mouse-pointer-click")
    plainToggle(off, T("M1 Spam só perto de inimigo", "M1 Spam only near enemy"), "M1SpamNear", function() end, nil, nil, CFG.M1SpamNear)
    addSlider(off, T("Intervalo do M1 Spam (s)", "M1 Spam gap (s)"), "M1SpamGap", 0.03, 0.3, 0.01)

    if mods.ultra then
        local ul = mods.ultra
        local nd = PowerTab:Section({Title = T("Dash sem cooldown e anti-status", "No dash cooldown & anti-status"), Opened = false})
        for _, f in ipairs(ul.FEATURES) do
            if f[1] == "Status" then
                plainToggle(nd, T(f[3], f[4]), f[2], function(v) f[5](v) end, f[6], nil, CFG[f[2]])
            end
        end
    end

    local mob = PowerTab:Section({Title = T("Mobile / PC (automático)", "Mobile / PC (automatic)"), Opened = false})
    mob:Paragraph({
        Title = T("Dispositivo detectado: ", "Detected device: ") .. K.PLATFORM,
        Desc = K.IS_MOBILE
            and T("Modo celular: botão flutuante de Camera TP (arraste e toque), dash infinito pelo botão real do jogo, sem teclas.", "Mobile mode: floating Camera TP button (drag and tap), infinite dash through the game's real button, no keys.")
            or T("Modo PC: Camera TP na tecla T, dash infinito pela tecla Q com A/D, teclas Z/X/V nos movesets.", "PC mode: Camera TP on the T key, infinite dash on Q with A/D, Z/X/V keys for movesets."),
    })
    plainToggle(mob, "Camera TP", "CamTP", function(v) pw.setCamTP(v) end,
        K.IS_MOBILE and T("Botão flutuante com a imagem do hub: toque e você teleporta para onde a câmera olha", "Floating button with the hub image: tap to teleport where the camera looks")
            or T("Aperte T para teleportar para onde a câmera olha", "Press T to teleport where the camera looks"), "locate-fixed")
    addSlider(mob, T("Alcance do Camera TP", "Camera TP range"), "CamTPRange", 50, 800, 10)

    if true then
        local adv = PowerTab:Section({Title = T("Slam Lay e Twisted", "Slam Lay and Twisted"), Opened = false})
        plainToggle(adv, "Slam Lay", "SlamLay", function(v) pw.setSlamLay(v) end,
            T("Depois do seu golpe, se o inimigo cai no chão você deita em cima dele (rosto na cabeça), dá dash e, quando o dash pega, volta ao normal. Precisa do Dash gravado.",
                "After your hit, if the enemy drops to the ground you lie on top of him (face on his head), dash, and when the dash connects you return to normal. Needs Dash recorded."), "layers")
        addSlider(adv, T("Atraso até o dash (s)", "Delay before dash (s)"), "SlamDashDelay", 0.02, 0.5, 0.01)
        plainToggle(adv, T("Twisted por M1 seguidos", "Twisted after an M1 streak"), "InstantTwisted", function(v) pw.setInstantTwisted(v) end,
            T("Depois de 4 M1 seguidos espera um instante e dá dash para frente sozinho. Precisa do Dash gravado.",
                "After 4 straight M1s waits a moment and dashes forward by itself. Needs Dash recorded."), "zap")
        addSlider(adv, T("M1 seguidos para disparar", "M1s in a row to trigger"), "TwistedHits", 2, 8, 1)
        addSlider(adv, T("Espera antes do dash (s) - original: 0.36 celular / 0.53 mouse", "Wait before dash (s) - original: 0.36 mobile / 0.53 mouse"), "TwistedDelay", 0.05, 1, 0.01)
        addSlider(adv, T("Janela entre M1 (s)", "Window between M1s (s)"), "TwistedWindow", 0.5, 3, 0.1)
        local sky = PowerTab:Section({Title = "Sky Ghost", Opened = false})
        sky:Paragraph({
            Title = T("Sky Ghost (experimental)", "Sky Ghost (experimental)"),
            Desc = T("Seu personagem real fica no alto; você vê um fantasma transparente embaixo (só você) e a câmera fica lá embaixo. Ao usar M1/golpe/ult o personagem desce na hora, o comando é enviado já embaixo (acerta de verdade, sem hitbox maior) e ele sobe de novo. Grave M1 e os golpes na Calibração.",
                "Your real character stays high up; you see a transparent ghost below (only you) and the camera stays down there. On M1/skill/ult the character drops instantly, the command is sent while it is down (real hit, no bigger hitbox) and it goes back up. Record M1 and skills in Calibration."),
        })
        plainToggle(sky, "Sky Ghost", "SkyGhost", function(v) pw.setSkyGhost(v) end, nil, "ghost")
        addSlider(sky, T("Altura (studs)", "Height (studs)"), "SkyHeight", 20, 150, 5)
        addSlider(sky, T("Tempo embaixo após o golpe (s)", "Time down after hit (s)"), "SkyHold", 0.15, 1, 0.05)
    end

    local def = PowerTab:Section({Title = T("Esquiva e anti-knockback", "Dodge and anti-knockback"), Opened = false})
    plainToggle(def, T("Bloquear habilidades inimigas (golpes longos)", "Block enemy skills (long moves)"), "SkillBlock", function() end,
        T("Para golpes/habilidades longos, segura o block do início ao fim da animação", "For long moves/skills, holds block from start to end of the animation"), "shield-alert", CFG.SkillBlock)
    addSlider(def, T("Alcance para bloquear habilidades", "Skill block range"), "SkillBlockRange", 12, 60, 1)
    addSlider(def, T("Pausa dos TPs ao usar golpe (s)", "TP pause when using a move (s)"), "ActionPause", 0.1, 1.2, 0.05)
    plainToggle(def, T("Compensar ping no Perfect Block", "Ping compensation (Perfect Block)"), "PingComp", function() end,
        T("Aperta o block mais cedo pela metade do seu ping", "Presses block earlier by half your ping"), "wifi")
    plainToggle(def, "Always Block", "AlwaysBlock", function(v) pw.setAlwaysBlock(v) end,
        T("Mantém o block aberto perto de inimigos (reabre entre ciclos)", "Keeps block up near enemies (reopens between cycles)"), "shield-check")
    addSlider(def, T("Alcance do Always Block", "Always Block range"), "AlwaysBlockRange", 8, 80, 1)
    plainToggle(def, "No Knockback", "NoKnockback", function(v) pw.setNoKnockback(v) end,
        T("Corta a velocidade quando você é lançado/ragdoll", "Cuts your velocity when launched/ragdolled"), "anchor")
    plainToggle(def, "Auto Face Attacker", "FaceAttacker", function(v) pw.setFaceAttacker(v) end,
        T("Vira para quem está te atacando", "Turns to whoever is attacking you"), "refresh-cw")
    if true then
        plainToggle(def, "Blink Dodge", "BlinkDodge", function(v) pw.setBlinkDodge(v) end,
            T("Teleporta de lado no instante do golpe inimigo (sem dash)", "Teleports sideways at the instant of the enemy hit (no dash)"), "zap")
        addSlider(def, T("Distância do blink (studs)", "Blink distance (studs)"), "BlinkDist", 4, 16, 1)
        addSlider(def, T("Intervalo mínimo do blink (s)", "Blink minimum gap (s)"), "BlinkGap", 0.3, 3, 0.1)
        plainToggle(def, "Punish TP", "PunishTP", function(v) pw.setPunishTP(v) end,
            T("Quando o golpe do inimigo termina, vai atrás dele e dá 3 M1", "When the enemy attack ends, goes behind him and hits 3x M1"), "swords")
    end

    if true then
        local ag = PowerTab:Section({Title = T("Agressivo (PREMIUM+)", "Aggressive (PREMIUM+)"), Opened = false})
        plainToggle(ag, "Hit & Run", "HitAndRun", function(v) pw.setHitAndRun(v) end,
            T("Aparece atrás, M1, dash para trás e repete. Precisa do Dash gravado.", "Appears behind, M1, dashes back and repeats. Needs Dash recorded."), "repeat")
        addSlider(ag, T("Espera após o M1 (s)", "Wait after M1 (s)"), "HitRunHit", 0.1, 0.8, 0.02)
        addSlider(ag, T("Espera após o dash (s)", "Wait after dash (s)"), "HitRunBack", 0.2, 2, 0.05)
        plainToggle(ag, "Fling Aura", "FlingAura", function(v) pw.setFlingAura(v) end,
            T("Arremessa quem chegar perto (só alvos de classe menor que a sua)", "Flings anyone who gets close (only targets of a lower class)"), "tornado")
        addSlider(ag, T("Alcance do Fling Aura", "Fling Aura range"), "FlingAuraRange", 6, 40, 1)
        local sel
        local function names()
            local out = {}
            for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(out, p.Name) end end
            if #out == 0 then out = {"(ninguém)"} end
            return out
        end
        local dd = ag:Dropdown({Title = T("Jogador para Loop TP", "Player for Loop TP"), Values = names(),
            Callback = function(v) sel = v end})
        ag:Button({Title = T("Atualizar lista", "Refresh list"), Icon = "refresh-cw", Callback = function()
            pcall(function() dd:Refresh(names()) end)
        end})
        local front = false
        ag:Toggle({Title = T("Loop TP pela frente (padrão: atrás)", "Loop TP in front (default: behind)"), Value = false,
            Callback = function(v) front = v end})
        local ltp = ag:Toggle({Title = "Loop TP", Value = false, Desc = T("Fica colado no jogador escolhido", "Stays glued to the chosen player"),
            Callback = function(v)
                CFG.LoopTP = v
                if v and not sel then K.notify("Loop TP", T("Escolha um jogador.", "Pick a player."), 3) end
                pw.loopTP(sel, front and "front" or "behind", v and sel ~= nil)
            end})
        uiToggles.LoopTP = ltp
    end
    if true then
        local ks = PowerTab:Section({Title = T("VIP+: finalização", "VIP+: finishers"), Opened = false})
        plainToggle(ks, "Kill Steal", "KillSteal", function(v) pw.setKillSteal(v) end,
            T("Vai terminar jogadores com pouca vida, em qualquer lugar do mapa", "Goes to finish low-HP players anywhere on the map"), "skull")
        addSlider(ks, T("Vida máxima do alvo (%)", "Max target HP (%)"), "KillStealPct", 0.05, 0.6, 0.01)
    end

    local ut = PowerTab:Section({Title = T("Utilidades", "Utilities"), Opened = false})
    plainToggle(ut, "Air Walk", "AirWalk", function(v) pw.setAirWalk(v) end,
        T("Plataforma invisível sob seus pés (local)", "Invisible platform under your feet (local)"), "cloud")
    ut:Button({Title = T("Air Walk: subir", "Air Walk: up"), Icon = "arrow-up", Callback = function() pw.airWalkShift(4) end})
    ut:Button({Title = T("Air Walk: descer", "Air Walk: down"), Icon = "arrow-down", Callback = function() pw.airWalkShift(-4) end})
    plainToggle(ut, T("Gravidade lunar", "Moon gravity"), "MoonGravity", function(v) pw.setMoonGravity(v) end,
        T("Reduz a gravidade (local)", "Lowers gravity (local)"), "moon")
    addSlider(ut, T("Valor da gravidade", "Gravity value"), "GravityValue", 20, 190, 1, function()
        if CFG.MoonGravity then pw.setMoonGravity(true) end
    end)
    plainToggle(ut, T("Painel de botões (celular)", "Button pad (mobile)"), "Pad", function(v) pw.setPad(v) end,
        T("Painel arrastável com M1, Block, Dash, golpes, ult e suas techs gravadas", "Draggable pad with M1, Block, Dash, skills, ult and your recorded techs"), "layout-grid")

    local more = PowerTab:Section({Title = T("Mais ferramentas", "More tools"), Opened = false})
    do
        local msel
        local function pnames()
            local out = {}
            for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(out, p.Name) end end
            table.sort(out)
            if #out == 0 then out = {"(ninguém)"} end
            return out
        end
        local pd = more:Dropdown({Title = T("Jogador", "Player"), Values = pnames(), Callback = function(v) msel = v end})
        more:Button({Title = T("Atualizar lista", "Refresh list"), Icon = "refresh-cw", Callback = function()
            pcall(function() pd:Refresh(pnames()) end)
        end})
        more:Button({Title = T("Assistir jogador", "Spectate player"), Icon = "eye", Callback = function() pw.spectate(msel) end})
        more:Button({Title = T("Parar de assistir", "Stop spectating"), Icon = "eye-off", Callback = function() pw.spectate(nil) end})
        plainToggle(more, T("Seguir jogador (andando)", "Follow player (walking)"), "Follow", function(v)
            if v and not msel then K.notify("Seguir", T("Escolha um jogador.", "Pick a player."), 3) end
            pw.follow(msel, v and msel ~= nil)
        end, nil, "footprints")
        plainToggle(more, T("HUD de kills/mortes", "Kills/deaths HUD"), "StatsHUD", function(v) pw.setStatsHUD(v) end,
            T("Conta mortes de inimigos perto de você e suas mortes", "Counts enemy deaths near you and your own deaths"), "chart-column")
        more:Button({Title = "Server Hop", Icon = "shuffle", Callback = function() pw.serverHop() end})
        more:Button({Title = "Rejoin", Icon = "refresh-cw", Callback = function() pw.rejoin() end})
    end

    local wl = PowerTab:Section({Title = "Whitelist", Opened = false})
    wl:Paragraph({
        Title = T("Amigos protegidos", "Protected friends"),
        Desc = T("Quem estiver na lista nunca é alvo de nenhum recurso de combate do hub (auto farm, kill, magnet...). Separe nomes por vírgula.",
            "Anyone on the list is never targeted by any combat feature of the hub (auto farm, kill, magnet...). Separate names with commas."),
    })
    wl:Input({Title = T("Nomes", "Names"), Value = CFG.WhitelistCsv or "", Placeholder = T("amigo1, amigo2", "friend1, friend2"),
        Callback = function(v) CFG.WhitelistCsv = tostring(v or "") end})
    plainToggle(wl, T("Proteger meus amigos do Roblox", "Protect my Roblox friends"), "WhitelistFriends", function() end, nil, "users", CFG.WhitelistFriends)
end

do
    local sh = mods.shield
    local s1 = ShieldTab:Section({Title = T("Proteções do cliente", "Client protections"), Opened = true})
    s1:Paragraph({
        Title = T("Importante", "Important"),
        Desc = T("Essas proteções reduzem o que o jogo consegue ver ou fazer com você, mas não são garantia contra detecção.",
            "These protections reduce what the game can see or do to you, but they are not a guarantee against detection."),
    })
    plainToggle(s1, "Anti-Kick", "AntiKick", function(v) sh.setAntiKick(v) end,
        T("Bloqueia o kick vindo do jogo (precisa de hookmetamethod)", "Blocks game-side kicks (needs hookmetamethod)"), "shield-off", CFG.AntiKick)
    plainToggle(s1, T("Nomes aleatórios nas janelas", "Random window names"), "RandomNames", function(v) sh.setRandomNames(v) end,
        T("Troca os nomes das janelas do hub por texto aleatório", "Replaces hub window names with random text"), "shuffle", CFG.RandomNames)
    local s2 = ShieldTab:Section({Title = "Staff", Opened = false})
    plainToggle(s2, T("Alerta de staff", "Staff alert"), "StaffAlert", function(v) sh.setStaffAlert(v) end,
        T("Avisa quando entra alguém com rank alto no grupo do jogo ou com nome da sua lista", "Warns when someone with a high group rank or a name on your list joins"), "bell")
    plainToggle(s2, T("Trocar de servidor ao detectar staff", "Server hop on staff"), "StaffLeave", function() end, nil, "log-out", CFG.StaffLeave)
    s2:Input({Title = T("Nomes de staff conhecidos", "Known staff names"), Value = CFG.StaffNames or "", Placeholder = T("nome1, nome2", "name1, name2"),
        Callback = function(v) CFG.StaffNames = tostring(v or "") end})
    addSlider(s2, T("Rank mínimo no grupo", "Minimum group rank"), "StaffRank", 2, 255, 1)
    local s3 = ShieldTab:Section({Title = T("Extras", "Extras"), Opened = false})
    plainToggle(s3, T("Som de kill", "Kill sound"), "KillSound", function(v) sh.setKillSound(v) end,
        T("Toca um som quando um inimigo morre perto de você", "Plays a sound when an enemy dies near you"), "volume-2")
end

if mods.arena then
    local ar = mods.arena
    local groups, order = {}, {}
    for _, f in ipairs(ar.FEATURES) do
        local g = f[1]
        if not (g == "Trajetória" and not (K.getUIClass() == "ADMIN" or K.getUIClass() == "EXECUTOR")) then
            if not groups[g] then groups[g] = {} table.insert(order, g) end
            table.insert(groups[g], f)
        end
    end
    local fs = ArenaTab:Section({Title = T("Hit Farm (Suiryu / qualquer personagem)", "Hit Farm (Suiryu / any character)"), Opened = true})
    fs:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Vai até cada inimigo, fica nas costas dele (prevendo para onde ele corre) e usa M1, skills e ult. Se não tirar vida em 6 s, passa para o próximo. Com pouca vida, sobe para curar e volta. Mostra tempo, mortes vistas e permite trocar de servidor.",
            "Goes to each enemy, stays on their back (predicting where they run) and uses M1, skills and ult. If no damage for 6 s it moves on. Low health: flies up to heal and returns. Shows time, deaths seen and lets you hop servers."),
    })
    fs:Input({Title = T("Nome da ferramenta da ult (opcional)", "Ult tool name (optional)"), Placeholder = T("ex.: nome exato do golpe", "e.g. exact move name"), Callback = function(v) CFG.A_FarmUltName = tostring(v or "") end})
    plainToggle(fs, T("Trocar de servidor automaticamente", "Auto server hop"), "A_FarmHop", function() end, T("Troca após o tempo definido ou se tiver poucos inimigos e retoma o farm sozinho.", "Hops after the set time or when few enemies and resumes the farm."), nil, CFG.A_FarmHop)
    plainToggle(fs, T("Usar M1", "Use M1"), "A_FarmM1", function() end, nil, nil, CFG.A_FarmM1)
    plainToggle(fs, T("Usar skills 1-4", "Use skills 1-4"), "A_FarmSkills", function() end, nil, nil, CFG.A_FarmSkills)
    fs:Button({Title = T("Iniciar Hit Farm", "Start Hit Farm"), Icon = "play", Callback = function()
        pcall(function() Window:Close() end)
        ar.farmStart()
    end})
    fs:Button({Title = T("Parar Hit Farm", "Stop Hit Farm"), Icon = "square", Callback = function() ar.farmStop(true) end})
    for _, g in ipairs(order) do
        local sec = ArenaTab:Section({Title = g, Opened = false})
        for _, f in ipairs(groups[g]) do
            plainToggle(sec, T(f[3], f[4]), f[2], function(v) f[5](v) end, f[6], nil, CFG[f[2]])
        end
        if g == "Desempenho" then
            sec:Dropdown({Title = T("Nível do anti-lag", "Anti-lag level"), Values = {"1", "2", "3"}, Value = tostring(CFG.A_AntiLagLevel or 2),
                Callback = function(v)
                    CFG.A_AntiLagLevel = tonumber(v) or 2
                    if CFG.A_AntiLag then ar.setAntiLag(true) end
                end})
        end
    end
    if mods.autos then
        local au = mods.autos
        local asec = TechTab:Section({Title = T("Automatismos de golpe", "Move automations"), Opened = false})
        for _, f in ipairs(au.FEATURES) do
            plainToggle(asec, T(f[2], f[3]), f[1], function(v) f[4](v) end, f[5], nil, CFG[f[1]])
        end
        asec:Input({Title = T("Upper Grasp: nome da ferramenta", "Upper Grasp: tool name"), Placeholder = CFG.AU_GraspTool or "", Callback = function(v) if tostring(v or "") ~= "" then CFG.AU_GraspTool = tostring(v) end end})
        asec:Paragraph({Title = T("Gatilhos", "Triggers"), Desc = T("Cada automatismo tem os ajustes embaixo dele. Se um não disparar, use 'Aprender gatilho' e faça o golpe uma vez.", "Each automation keeps its settings right under it. If one does not fire, use 'Learn trigger' and do the move once.")})
        for _, kd in ipairs({{"surf", "Hunter Surf"}, {"dunk", "Lethal Dunk"}, {"grasp", "Upper Grasp"}, {"clip", "DashClip"}}) do
            asec:Button({Title = T("Aprender gatilho: ", "Learn trigger: ") .. kd[2], Icon = "target", Callback = function() au.learn(kd[1]) end})
        end
        task.defer(function() pcall(au.reapply) end)
    end
    if mods.utech then
        local ut = mods.utech
        local usec = TechTab:Section({Title = T("Techs de uppercut / lethal / twisted", "Uppercut / lethal / twisted techs"), Opened = false})
        usec:Paragraph({Title = T("Como funciona", "How it works"), Desc = T(
            "Cada tech reage à sua animação (uppercut calibrado, Lethal Whirlwind ou Twisted M1-4): espera, dá dash, pula, vira ou segue a câmera no alvo e pode colar no inimigo. Só a primeira tech ligada daquele gatilho roda. Calibre seu uppercut em Calibração. Os tempos iniciais podem precisar de ajuste.",
            "Each tech reacts to your animation (calibrated uppercut, Lethal Whirlwind or Twisted M4): waits, dashes, jumps, turns or follows the camera on the target and can stick to the enemy. Only the first enabled tech per trigger runs. Calibrate your uppercut first. Starting timings may need tuning.")})
        for _, f in ipairs(ut.FEATURES) do
            plainToggle(usec, T(f[2], f[3]), f[1], function(v) f[4](v) end, f[5], nil, CFG[f[1]])
        end
        usec:Paragraph({Title = T("Ajuste", "Tuning"), Desc = T("Todos os tempos e o alcance ficam embaixo de cada tech, no botão de ajustes.", "All timings and range sit under each tech, behind the settings button.")})
        task.defer(function() pcall(ut.reapply) end)
    end
    local tps = ArenaTab:Section({Title = T("Teleporte para jogador", "Teleport to player"), Opened = false})
    local tpName
    local function plist()
        local l = {}
        for _, pl in ipairs(K.Services.Players:GetPlayers()) do if pl ~= K.LP then l[#l + 1] = pl.Name end end
        return l
    end
    local tpDD = tps:Dropdown({Title = T("Jogador", "Player"), Values = plist(), Callback = function(v) tpName = v end})
    tps:Button({Title = T("Atualizar lista", "Refresh list"), Icon = "refresh-cw", Callback = function() pcall(function() tpDD:Refresh(plist()) end) end})
    tps:Button({Title = T("Teleportar", "Teleport"), Icon = "navigation", Callback = function()
        local pl = tpName and K.Services.Players:FindFirstChild(tpName)
        local r, mr = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"), K.getRoot()
        if r and mr then mr.CFrame = r.CFrame * CFrame.new(0, 0, 3) else K.notify("TP", T("Jogador não encontrado.", "Player not found."), 3) end
    end})
    local sl = ArenaTab:Section({Title = T("Ajustes", "Tuning"), Opened = false})
    for _, d in ipairs(ar.SLIDERS) do addSlider(sl, T(d[2], d[3]), d[1], d[4], d[5], d[6]) end
    sl:Input({Title = T("IDs extras de animação de ult inimiga (separe por vírgula)", "Extra enemy ult anim IDs (comma separated)"), Placeholder = "123456, 789012", Callback = function(v) CFG.A_UltIds = tostring(v or "") end})
    if K.getUIClass() == "ADMIN" or K.getUIClass() == "EXECUTOR" then
        sl:Button({Title = T("Limpar linhas de trajetória", "Clear trajectory lines"), Icon = "eraser", Callback = ar.clearPaths})
        plainToggle(sl, T("Rastro sempre (não só durante techs)", "Always trail (not only during techs)"), "A_TrailAlways", function() end, nil, nil, CFG.A_TrailAlways)
    end
    task.defer(function() pcall(ar.reapply) end)
end

if MoveSetTab ~= NULL and mods.swapset then
    local sw = mods.swapset
    local ss = MoveSetTab:Section({Title = T("Meu moveset (troca de animações)", "My moveset (animation swap)"), Opened = false})
    ss:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Você cria regras: quando SEU personagem tocar a animação-gatilho, o motor para ela e toca outra no lugar (a partir do tempo e velocidade que escolher), com efeitos locais opcionais: partículas nos braços, texto, som e empurrão. É só visual para você: dano e cooldown continuam os do golpe original. Use o 'Modo aprender' para descobrir o ID da animação de cada golpe e cole em Gatilho. O ID da animação nova precisa ser de uma animação pública que o jogo consiga carregar.",
            "Create rules: when YOUR character plays the trigger animation, the engine stops it and plays another in its place (from the time and speed you pick), with optional local effects: arm particles, text, sound and push. It is visual for you only: damage and cooldown stay those of the original move. Use Learn mode to find each move's animation ID and paste it in Trigger. The new animation ID must be a public animation the game can load."),
    })
    for _, f in ipairs(sw.FEATURES) do
        plainToggle(ss, T(f[2], f[3]), f[1], function(v) f[4](v) end, f[5], nil, CFG[f[1]])
    end
    ss:Dropdown(K.trDD({Title = T("Cor da barra de vida", "Health bar color"), Values = sw.COLOR_NAMES, Value = CFG.SW_HPColor or "azul", Callback = function(v) CFG.SW_HPColor = v end}))
    ss:Input({Title = T("Título da barra de vida", "Health bar title"), Placeholder = CFG.SW_HPText or "Limitless", Callback = function(v) CFG.SW_HPText = tostring(v or "") end})
    local packSel = "Gojo"
    ss:Dropdown(K.trDD({Title = T("Pacote pronto", "Ready pack"), Values = sw.packNames(), Value = "Gojo", Callback = function(v) packSel = v end}))
    ss:Button({Title = T("Instalar pacote (liga o motor e renomeia a hotbar)", "Install pack (enables engine, renames hotbar)"), Icon = "wand-sparkles", Callback = function()
        local ok = sw.installPack(packSel)
        pcall(function() uiToggles.SW_On:Set(true) end)
        K.notify("Moveset", ok and (packSel .. T(" instalado. Dê os golpes para ver as trocas.", " installed. Use your moves to see the swaps.")) or T("Pacote não encontrado.", "Pack not found."), 5)
    end})
    local form = {name = "minha regra", trigger = "", replace = "", start = 0, speed = 1, dur = 0, text = "", color = "nenhum", sound = "", push = 0, pushDur = 0.5, hold = 0, killOthers = true}
    local inputs = {}
    local function num(k) return function(v) form[k] = tonumber(v) or 0 end end
    local function field(key, title, ph, numeric)
        inputs[key] = ss:Input({Title = title, Placeholder = ph, Callback = numeric and num(key) or function(v) form[key] = tostring(v or "") end})
    end
    field("name", T("Nome da regra", "Rule name"), "minha regra")
    field("trigger", T("Gatilho: ID da animação original", "Trigger: original animation ID"), "10469643643")
    field("replace", T("ID da animação nova (opcional)", "New animation ID (optional)"), "13294471966")
    field("start", T("Começar em (segundos)", "Start at (seconds)"), "0", true)
    field("speed", T("Velocidade", "Speed"), "1", true)
    field("dur", T("Parar após (s, 0 = até o fim)", "Stop after (s, 0 = natural end)"), "0", true)
    field("text", T("Texto sobre a cabeça (opcional)", "Overhead text (optional)"), "")
    field("sound", T("ID de som (opcional)", "Sound ID (optional)"), "")
    field("push", T("Empurrão para frente (studs)", "Forward push (studs)"), "0", true)
    field("pushDur", T("Duração do empurrão (s)", "Push duration (s)"), "0.5", true)
    field("hold", T("Ficar parado (s)", "Stand still (s)"), "0", true)
    ss:Dropdown(K.trDD({Title = T("Cor das partículas", "Particle color"), Values = sw.COLOR_NAMES, Value = "nenhum", Callback = function(v) form.color = v end}))
    plainToggle(ss, T("Parar as outras animações de ação", "Stop other action animations"), nil, function(v) form.killOthers = v end, nil, nil, true)
    ss:Button({Title = T("Usar último ID visto como gatilho", "Use last seen ID as trigger"), Icon = "target", Callback = function()
        local id = sw.lastLearned()
        if not id then K.notify("Moveset", T("Ligue o modo aprender e dê um golpe.", "Enable learn mode and attack."), 4) return end
        form.trigger = id
        pcall(function() inputs.trigger:Set(id) end)
        K.notify("Moveset", T("Gatilho: ", "Trigger: ") .. id, 3)
    end})
    local presetNames = {}
    for n in pairs(sw.PRESETS) do presetNames[#presetNames + 1] = n end
    table.sort(presetNames)
    ss:Dropdown(K.trDD({Title = T("Carregar modelo no formulário", "Load template into form"), Values = presetNames, Callback = function(v)
        local pr = sw.PRESETS[v]
        if not pr then return end
        for k, val in pairs(pr) do form[k] = val end
        for k, box in pairs(inputs) do pcall(function() box:Set(tostring(form[k] or "")) end) end
        K.notify("Moveset", T("Modelo carregado (confira antes de salvar).", "Template loaded (review before saving)."), 4)
    end}))
    ss:Button({Title = T("Salvar regra", "Save rule"), Icon = "save", Callback = function()
        local ok, err = sw.addRule(form)
        K.notify("Moveset", ok and T("Regra salva.", "Rule saved.") or tostring(err), 4)
    end})
    ss:Button({Title = T("Listar regras", "List rules"), Icon = "list", Callback = function()
        local l = sw.listNames()
        K.notify("Regras", #l > 0 and table.concat(l, ", ") or T("Nenhuma.", "None."), 6)
    end})
    ss:Button({Title = T("Apagar regra (nome acima)", "Delete rule (name above)"), Icon = "trash-2", Callback = function()
        K.notify("Moveset", sw.removeRule(form.name) and T("Apagada.", "Deleted.") or T("Não achei essa regra.", "Rule not found."), 3)
    end})
    local nm = sw.getNames()
    local hn = MoveSetTab:Section({Title = T("Nomes na hotbar (1-4)", "Hotbar names (1-4)"), Opened = false})
    local newNames = {nm[1] or "", nm[2] or "", nm[3] or "", nm[4] or ""}
    for i = 1, 4 do
        hn:Input({Title = T("Nome do slot ", "Slot name ") .. i, Placeholder = newNames[i] ~= "" and newNames[i] or "", Callback = function(v) newNames[i] = tostring(v or "") end})
    end
    hn:Button({Title = T("Aplicar nomes", "Apply names"), Icon = "check", Callback = function() sw.setNames(newNames) end})
    task.defer(function() pcall(sw.reapply) end)
end

if mods.delta then
    local dl = mods.delta
    local sec = DeltaTab:Section({Title = T("Delta", "Delta"), Opened = true})
    sec:Paragraph({
        Title = "Delta",
        Desc = T("Procura scripts (só links), acha funções do hub, dá dicas de lag, block, techs, hitbox, farm e moveset, e mostra seu status.",
            "Looks up scripts (links only), finds hub functions, gives lag, block, tech, hitbox, farm and moveset tips, and shows your status."),
        Image = "rbxthumb://type=Asset&id=132532131563553&w=420&h=420",
        ImageSize = 120,
    })
    plainToggle(sec, T("Delta ligada", "Delta enabled"), "DeltaOn", function(v) dl.setOn(v) end, nil, "sparkles", CFG.DeltaOn ~= false)
    local logP = sec:Paragraph({Title = T("Conversa", "Chat"), Desc = "-"})
    local log = {}
    local function push(line)
        log[#log + 1] = line
        while #log > 8 do table.remove(log, 1) end
        setDesc(logP, table.concat(log, "\n"))
    end
    local function ask(txt)
        push(T("Você: ", "You: ") .. txt)
        dl.ask(txt, function(reply) push("Delta: " .. reply) end)
    end
    sec:Input({Title = T("Pergunte à Delta", "Ask Delta"), Placeholder = "procure script tsb", Callback = function(v)
        v = tostring(v or "")
        if v ~= "" then ask(v) end
    end})
    local qs = DeltaTab:Section({Title = T("Atalhos", "Shortcuts"), Opened = false})
    for _, q in ipairs({"status", T("como reduzir lag", "how to reduce lag"), T("procure script the strongest battlegrounds", "search script the strongest battlegrounds"),
        T("dica de block", "block tip"), T("ajuda", "help")}) do
        qs:Button({Title = q, Callback = function() ask(q) end})
    end
end

if mods.arcade then
    local ac = mods.arcade
    local s1 = ArcTab:Section({Title = T("Leitura de luta e conforto", "Fight reading and comfort"), Opened = true})
    local elsewhere = {AR_AntiFling = true, AR_AntiVoid = true, AR_FlingMax = true, AR_VoidY = true}
    for _, f in ipairs(ac.FEATURES) do
        if not elsewhere[f[1]] then plainToggle(s1, T(f[2], f[3]), f[1], function(v) f[4](v) end, f[5], nil, CFG[f[1]]) end
    end
    s1:Input({Title = T("Mensagem do Auto-GG", "Auto-GG message"), Placeholder = CFG.AR_GGText or "gg", Callback = function(v) CFG.AR_GGText = tostring(v or "gg") end})
    local s2 = ArcTab:Section({Title = T("Botões de tech na tela (celular)", "On-screen tech buttons (mobile)"), Opened = false})
    s2:Paragraph({Title = T("Como funciona", "How it works"), Desc = T(
        "Escolha uma tech da biblioteca e toque em Adicionar: aparece um botão arrastável na tela que executa a tech com um toque. Ficam salvos.",
        "Pick a library tech and tap Add: a draggable on-screen button appears that runs the tech with one tap. They are saved.")})
    local pick
    local names = mods.techlib and mods.techlib.search("") or {}
    s2:Dropdown({Title = T("Tech", "Tech"), Values = names, Callback = function(v) pick = v end})
    s2:Button({Title = T("Adicionar botão", "Add button"), Icon = "plus", Callback = function()
        if pick and ac.addTechBtn(pick) then K.notify("Arcade", T("Botão criado: ", "Button created: ") .. pick, 3)
        else K.notify("Arcade", T("Escolha uma tech (ou ela já tem botão).", "Pick a tech (or it already has a button)."), 3) end
    end})
    s2:Button({Title = T("Remover botão", "Remove button"), Icon = "minus", Callback = function()
        K.notify("Arcade", (pick and ac.removeTechBtn(pick)) and T("Removido.", "Removed.") or T("Nada para remover.", "Nothing to remove."), 3)
    end})
    s2:Button({Title = T("Ver botões criados", "List buttons"), Icon = "list", Callback = function()
        local l = ac.listTechBtns()
        K.notify("Arcade", #l > 0 and table.concat(l, ", ") or T("Nenhum.", "None."), 6)
    end})
    local s3 = ArcTab:Section({Title = T("Ajustes", "Tuning"), Opened = false})
    for _, d in ipairs(ac.SLIDERS) do if not elsewhere[d[1]] then addSlider(s3, T(d[2], d[3]), d[1], d[4], d[5], d[6]) end end
    task.defer(function() pcall(ac.reapply) end)
end

do
    local tr = mods.troll
    local premium = K.canUseUI("PREMIUM")
    local selected
    local function simpleNames()
        local out = {}
        for _, p in ipairs(tr.getSimplePlayers()) do table.insert(out, p.Name) end
        table.sort(out)
        if #out == 0 then out = {"(nenhum alvo permitido)"} end
        return out
    end
    local lastKey = ""
    local TS = TrollTab:Section({Title = T("Alvo", "Target"), Opened = true})
    local dropdown = TS:Dropdown({
        Title = T("Jogador", "Player"), Values = simpleNames(),
        Callback = function(v) selected = Players:FindFirstChild(v) end,
    })
    local function refreshTargets(force)
        local names = simpleNames()
        local key = table.concat(names, "|")
        if key == lastKey and not force then return end
        lastKey = key
        pcall(function() dropdown:Refresh(names) end)
        if selected and not table.find(names, selected.Name) then selected = nil end
    end
    lastKey = table.concat(simpleNames(), "|")
    TS:Button({Title = T("Atualizar lista", "Refresh list"), Icon = "refresh-cw", Callback = function() refreshTargets(true) end})
    Players.PlayerAdded:Connect(function() task.delay(1, refreshTargets) end)
    Players.PlayerRemoving:Connect(function() task.delay(0.3, refreshTargets) end)
    task.spawn(function()
        while Window and task.wait(5) do refreshTargets() end
    end)
    TS:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Os trolls simples valem para qualquer jogador, exceto usuários do hub de classe maior que a sua. Quem usa o hub é detectado por um canal de animação, sem chat. Quem não é detectado conta como FREE.", "Simple trolls work on any player except hub users of a higher class than yours. Hub users are detected through an animation channel, no chat. Anyone not detected counts as FREE."),
    })
    TS:Button({Title = T("Quem usa o hub aqui?", "Who uses the hub here?"), Icon = "users", Callback = function()
        K.notify("Hub", tr.hubUsersText(), 8)
    end})

    local function need(fn)
        return function()
            if not selected then K.notify("Troll", "Selecione um alvo.", 3) return end
            fn(selected)
        end
    end
    local act = TrollTab:Section({Title = T("Trolls simples (FREE)", "Simple trolls (FREE)"), Opened = false})
    plainToggle(act, T("Orbitar o alvo", "Orbit target"), nil, function(v)
        if not selected then K.notify("Troll", "Selecione um alvo.", 3) return end
        tr.orbitPlayer(selected, v)
    end, nil, "rotate-cw")
    plainToggle(act, T("Sentar na cabeça", "Sit on head"), nil, function(v)
        if not selected then K.notify("Troll", "Selecione um alvo.", 3) return end
        tr.sitOnHead(selected, v)
    end, nil, "arrow-up")
    act:Button({Title = T("Observar o alvo", "Spectate target"), Icon = "eye", Callback = need(function(p)
        if not tr.canSimple(p) then return end
        if not mods.movement.spectate(p) then K.notify("Troll", "Alvo sem personagem.", 3) end
    end)})
    act:Button({Title = T("Parar de observar", "Stop spectating"), Icon = "undo", Callback = function() mods.movement.stopSpectate() end})
    act:Button({Title = T("Teleportar até o alvo", "Teleport to target"), Icon = "map-pin", Callback = need(function(p)
        if tr.canSimple(p) then mods.movement.tpToPlayer(p) end
    end)})
    act:Button({Title = T("Parar tudo (troll)", "Stop everything (troll)"), Icon = "circle-stop", Callback = function() tr.stopAll() end})

    if premium then
        local pr = TrollTab:Section({Title = T("Trolls PREMIUM+", "PREMIUM+ trolls"), Opened = false})
        pr:Paragraph({Title = T("Só em quem tem classe menor", "Only on lower-class targets"), Desc = T("Vale para jogadores sem o hub (contam como FREE) e usuários do hub de classe estritamente menor que a sua.", "Works on players without the hub (count as FREE) and hub users of a strictly lower class than yours.")})
        pr:Button({Title = "Fling", Icon = "tornado", Callback = need(tr.flingPlayer)})
        pr:Button({Title = T("Lançar para cima", "Launch upward"), Icon = "rocket", Callback = need(tr.flingUp)})
        plainToggle(pr, "Loop fling", nil, function(v)
            if not selected then K.notify("Troll", "Selecione um alvo.", 3) return end
            tr.loopFling(selected, v)
        end, T("Repete o fling até o alvo morrer ou sair", "Repeats the fling until the target dies or leaves"), "repeat")
        pr:Button({Title = T("Fling em todos os permitidos", "Fling everyone allowed"), Icon = "wind", Callback = function() tr.flingAll() end})
    else
        lockedSection(TrollTab, "Trolls PREMIUM (fling e mais)", "PREMIUM+")
    end
end

if K.canUseUI("PREMIUM") then
    local v3p = mods.v3
    local rd = PremTab:Section({Title = T("Radar de combate", "Combat radar"), Opened = true})
    plainToggle(rd, T("Radar premium (com painel do alvo)", "Premium radar (with target panel)"), "V3_Radar", function(v) if v3p then v3p.setRadar(v) end end,
        T("Círculo na tela com todos os jogadores em volta (gira com a câmera) e um painel do mais próximo com nome, distância e vida. Vermelho = perto.", "On-screen circle with every player around you (rotates with the camera) and a panel for the nearest one with name, distance and health. Red = close."), "crosshair")
    addSlider(rd, T("Alcance do radar", "Radar range"), "V3_RadarRange", 40, 400, 10)
    addSlider(rd, T("Tamanho do radar (aplica ao religar)", "Radar size (applies on re-enable)"), "V3_RadarSize", 100, 260, 10)

    local wp = PremTab:Section({Title = T("Pontos salvos", "Saved spots"), Opened = false})
    local wpName, wpSel = "", nil
    local wpDrop = wp:Dropdown({Title = T("Ponto", "Spot"), Values = v3p and v3p.wpNames() or {}, Callback = function(v) wpSel = v end})
    local function wpRefresh() if v3p then pcall(function() wpDrop:Refresh(v3p.wpNames()) end) end end
    wp:Input({Title = T("Nome do ponto novo", "New spot name"), Placeholder = "ex: meio", Callback = function(v) wpName = tostring(v or "") end})
    wp:Button({Title = T("Salvar onde estou", "Save my position"), Icon = "map-pin", Callback = function()
        if v3p and v3p.wpSave(wpName) then wpRefresh() K.notify("Premium", T("Ponto salvo.", "Spot saved."), 3)
        else K.notify("Premium", T("Escreva um nome e esteja com personagem vivo.", "Type a name and have a living character."), 4) end
    end})
    wp:Button({Title = T("Ir até o ponto", "Go to spot"), Icon = "chevrons-right", Callback = function()
        if not (v3p and wpSel and v3p.wpGo(wpSel)) then K.notify("Premium", T("Escolha um ponto.", "Pick a spot."), 3) end
    end})
    wp:Button({Title = T("Apagar o ponto", "Delete spot"), Icon = "x", Callback = function()
        if v3p and wpSel then v3p.wpDelete(wpSel) wpSel = nil wpRefresh() end
    end})

    local pm = mods.premium
    if pm then
        local op = PremTab:Section({Title = T("Exclusivas PREMIUM", "PREMIUM exclusives"), Opened = true})
        plainToggle(op, T("Reflexo Fantasma", "Ghost Reflex"), "PRE_Reflex", function(v) pm.setReflex(v) end,
            T("Alguém te atacou: você some para as costas dele e revida na hora.", "Someone swings at you: you appear behind them and hit back."), "zap", CFG.PRE_Reflex)
        addSlider(op, T("Alcance do reflexo (studs)", "Reflex range (studs)"), "PRE_ReflexRange", 6, 30, 1)
        plainToggle(op, T("Execução automática", "Auto execute"), "PRE_Execute", function(v) pm.setExecute(v) end,
            T("Inimigo com pouca vida por perto: vai até ele, finaliza com M1 e skills e volta.", "Low enemy nearby: goes in, finishes with M1 and skills and returns."), "swords", CFG.PRE_Execute)
        addSlider(op, T("Executar abaixo de (% vida)", "Execute below (% health)"), "PRE_ExecPct", 5, 60, 5)
        addSlider(op, T("Alcance da execução", "Execute range"), "PRE_ExecRange", 10, 200, 5)
        plainToggle(op, T("Golpe relâmpago", "Lightning strike"), "PRE_Blitz", function(v) pm.setBlitz(v) end,
            T("De tempos em tempos vai no inimigo mais perto, acerta um combo e volta para onde você estava.", "Every few seconds jumps to the nearest enemy, lands a combo and comes back."), "flame", CFG.PRE_Blitz)
        addSlider(op, T("A cada (s)", "Every (s)"), "PRE_BlitzEvery", 2, 20, 1)
        addSlider(op, T("Alcance do relâmpago", "Strike range"), "PRE_BlitzRange", 10, 300, 5)

        local st = PremTab:Section({Title = T("Seu estilo (só na sua tela)", "Your style (your screen only)"), Opened = false})
        st:Dropdown(K.trDD({Title = T("Cor do premium", "Premium colour"), Values = pm.COLOR_NAMES, Value = CFG.PRE_Color,
            Callback = function(v) pm.setColor(v) pcall(K.saveConfig) end}))
        st:Input({Title = T("Seu nome na tela", "Your on-screen name"), Value = CFG.PRE_Tag,
            Callback = function(v) pm.setTag(v) pcall(K.saveConfig) end})
        plainToggle(st, T("Frase grande ao matar", "Big text on KO"), "PRE_Splash", function(v) pm.setSplash(v) end, nil, "sparkles", CFG.PRE_Splash)
        st:Input({Title = T("Frase do abate", "KO text"), Value = CFG.PRE_KillText,
            Callback = function(v) CFG.PRE_KillText = tostring(v or ""):sub(1, 30) pcall(K.saveConfig) end})
        plainToggle(st, T("Rastro colorido", "Coloured trail"), "PRE_Trail", function(v) pm.setTrail(v) end, nil, "wind", CFG.PRE_Trail)
        plainToggle(st, T("Mira no centro", "Centre crosshair"), "PRE_Cross", function(v) pm.setCross(v) end, nil, "crosshair", CFG.PRE_Cross)
    end

else
    lockedSection(PremTab, "Premium", "PREMIUM+")
end

if mods.premium then
    local pm = mods.premium
    local dc = VisTab:Section({Title = T("Contador de dano (FREE)", "Damage counter (FREE)"), Opened = true})
    plainToggle(dc, T("Contador de dano na tela", "On-screen damage counter"), "DMG_Hud", function(v) pm.setDamageHud(v) end,
        T("Dano total, combo, recorde, DPS e abates. Conta a vida que sai de inimigos perto de você logo depois dos seus golpes.",
            "Total damage, combo, best, DPS and KOs. Counts health lost by nearby enemies right after your attacks."), "chart-column", CFG.DMG_Hud)
    dc:Button({Title = T("Zerar contador", "Reset counter"), Icon = "refresh-cw", Callback = function() pm.resetDamage() end})
    task.defer(function() pcall(pm.reapply) end)
end

do
    local mv = mods.movement
    local sec = MoveTab:Section({Title = T("Movimento", "Movement"), Opened = true})
    plainToggle(sec, "Speed", "SpeedOn", function() mv.applySpeed() end, nil, "zap")
    addSlider(sec, "Velocidade", "Speed", 16, 200, 1)
    plainToggle(sec, "Speed por CFrame (alternativo)", "SpeedCFrame", function() if CFG.SpeedOn then mv.applySpeed() end end,
        "Desligado usa WalkSpeed em loop.", nil, CFG.SpeedCFrame)
    plainToggle(sec, "Jump Power", "JumpOn", function() mv.applyJumpPower() end)
    addSlider(sec, "Força do pulo", "JumpPower", 50, 300, 1, function() if CFG.JumpOn then mv.applyJumpPower() end end)
    plainToggle(sec, "Fly", "Fly", function(v) if v then mv.startFly() else mv.stopFly() end end, nil, "wind")
    addSlider(sec, "Velocidade do fly", "FlySpeed", 10, 300, 1)
    plainToggle(sec, "Noclip", "Noclip", function(v) mv.toggleNoclip(v) end)
    plainToggle(sec, "Pulo infinito", "InfJump", function(v) mv.toggleInfJump(v) end)
    plainToggle(sec, "No Slow (experimental)", "NoSlow", function(v) mv.toggleNoSlow(v) end,
        "Impede o jogo de reduzir sua velocidade de andar")

    local prot = MoveTab:Section({Title = T("Proteção", "Protection"), Opened = false})
    plainToggle(prot, "Anti-AFK", "AntiAFK", function(v) mv.toggleAntiAFK(v) end, nil, "shield")
    plainToggle(prot, "Anti-Fling", "AntiFling", function(v) mv.toggleAntiFling(v) end,
        T("Zera velocidade absurda e tira a colisão dos outros jogadores.", "Cancels extreme velocity and turns off collision with other players."), "shield")
    plainToggle(prot, "AFK safe zone", "AFKSafeZone", function(v) mv.toggleAFKSafeZone(v) end,
        "Leva você a uma plataforma no alto e volta ao desligar")

    local fx = MoveTab:Section({Title = T("Extras (FREE)", "Extras (FREE)"), Opened = false})
    plainToggle(fx, "Anti-Void (volta ao último chão seguro)", "AntiVoid", function(v) mv.toggleAntiVoid(v) end, nil, "shield")
    plainToggle(fx, T("Escudo do vazio (imune, sem teleportar)", "Void shield (immune, no teleport)"), "V3_VoidShield", function(v) if mods.v3 then mods.v3.setVoidShield(v) end end,
        T("Um piso invisível segue você logo acima da altura onde o servidor apaga as peças: se cair no vazio, você para em cima dele e fica vivo no mesmo lugar.", "An invisible floor follows you just above the height where the server deletes parts: if you fall into the void you stop on it and stay alive in place."), "shield")
    plainToggle(fx, "Girar (spin)", "Spin", function(v) mv.toggleSpin(v) end, nil, "rotate-cw")
    addSlider(fx, "Velocidade do giro", "SpinSpeed", 1, 40, 1)
    plainToggle(fx, "Zoom da câmera ilimitado", "MaxZoom", function(v) mv.toggleMaxZoom(v) end)

    local tp = MoveTab:Section({Title = T("Teleporte", "Teleport"), Opened = false})
    tp:Button({Title = T("TP para onde a câmera mira", "TP where the camera aims"), Icon = "map-pin", Callback = function()
        if not mv.tpToAim() then K.notify("TP", "Nada na mira.", 3) end
    end})
    plainToggle(tp, "Click TP (Ctrl + clique, só PC)", "ClickTP", function(v) mv.toggleClickTP(v) end)
    local wpName = "ponto1"
    tp:Input({Title = T("Nome do waypoint", "Waypoint name"), Value = wpName, Callback = function(v) wpName = v end})
    tp:Button({Title = T("Salvar waypoint aqui", "Save waypoint here"), Icon = "check", Callback = function()
        if K.saveWaypoint(wpName) then K.notify("Waypoint", "Salvo: " .. wpName, 3) end
    end})
    tp:Button({Title = T("Ir ao waypoint", "Go to waypoint"), Callback = function()
        if not K.teleportWaypoint(wpName) then K.notify("Waypoint", "Não existe: " .. wpName, 3) end
    end})
    tp:Button({Title = T("Apagar waypoint", "Delete waypoint"), Icon = "trash-2", Callback = function() K.deleteWaypoint(wpName) end})

    local px = mods.plus
    if px then
        local en = K.getLang and K.getLang() == "en"
        local places = px.placeNames(en)
        local place = places[1]
        tp:Dropdown({Title = T("Lugar do mapa", "Map place"), Values = places, Value = place, Callback = function(v) place = v end})
        tp:Button({Title = T("Ir ao lugar", "Go to place"), Icon = "map-pin", Callback = function() px.goPlace(place) end})
        tp:Button({Title = T("Ir à lixeira mais próxima", "Go to nearest trash can"), Icon = "trash-2", Callback = function()
            if not px.goTrash() then K.notify("TP", T("Nenhuma lixeira no mapa.", "No trash can on the map."), 3) end
        end})
        plainToggle(fx, T("Esconder sua pose de block", "Hide your block pose"), "P_HideBlock", function(v) px.setHideBlock(v) end,
            T("Você continua bloqueando, só a animação some.", "You still block, only the animation is gone."), "shield", false)
        plainToggle(fx, T("Prompts instantâneos (sem segurar)", "Instant prompts (no hold)"), "P_Prompt", function(v) px.setInstantPrompt(v) end, nil, "zap", false)
        plainToggle(fx, T("Mais espaços de emote", "More emote slots"), "P_Slots", function(v) px.setEmoteSlots(v) end,
            T("Só muda no seu aparelho; o jogo pode não aceitar.", "Changes on your device only; the game may ignore it."), "sparkles", false)
        plainToggle(fx, T("Impulso ao arremessar lixeira", "Push forward when throwing a trash can"), "P_Throw", function(v) px.setThrowPush(v) end, nil, "trash-2", false)
        CFG.P_ThrowPower = CFG.P_ThrowPower or 100
        addSlider(fx, T("Força do impulso", "Push strength"), "P_ThrowPower", 20, 300, 10)
    end

    local srv = MoveTab:Section({Title = T("Servidor", "Server"), Opened = false})
    srv:Button({Title = T("Rejoin (mesmo servidor)", "Rejoin (same server)"), Icon = "refresh-cw", Callback = function() mv.rejoin() end})
    srv:Button({Title = T("Server hop: mais cheio", "Server hop: fullest"), Icon = "users", Callback = function() mv.serverHop("cheio") end})
    srv:Button({Title = T("Server hop: mais vazio", "Server hop: emptiest"), Icon = "server", Callback = function() mv.serverHop("vazio") end})
end

do
    local mv, cb = mods.movement, mods.combat
    local es = VisTab:Section({Title = "ESP", Opened = true})
    addToggle(es, "ESP (nome, vida, distância)", "ESP", cb, "ESP", "Fica vermelho forte quando o inimigo ataca", "eye")
    addSlider(es, "Alcance do ESP", "ESPRange", 50, 2000, 10)
    es:Toggle({Title = T("Contador de mortes no ESP", "Death counter on ESP"), Icon = "skull", Default = CFG.F_DeathESP ~= false,
        Desc = T("Mostra quantas vezes cada jogador morreu desde que você entrou no servidor.", "Shows how many times each player died since you joined the server."),
        Callback = function(v) CFG.F_DeathESP = v end})

    local px = mods.plus
    if px then
        plainToggle(es, T("ESP: caixa", "ESP: box"), "P_EspBox", function(v) px.setEsp("P_EspBox", v) end, nil, "eye", false)
        plainToggle(es, T("ESP: barra de vida", "ESP: health bar"), "P_EspBar", function(v) px.setEsp("P_EspBar", v) end, nil, "eye", false)
        plainToggle(es, T("ESP: linha até o inimigo", "ESP: line to enemy"), "P_EspLine", function(v) px.setEsp("P_EspLine", v) end, nil, "eye", false)
        plainToggle(es, T("ESP: setas para quem está fora da tela", "ESP: arrows for off-screen enemies"), "P_EspArrow", function(v) px.setEsp("P_EspArrow", v) end, nil, "navigation", false)
        plainToggle(es, T("ESP de lixeiras", "Trash can ESP"), "P_TrashEsp", function(v) px.setTrashEsp(v) end, nil, "trash-2", false)
        plainToggle(es, T("Teclas na tela", "Keystrokes on screen"), "P_Keys", function(v) px.setKeys(v) end,
            T("Mostra WASD, pulo e golpes. No celular acompanha o analógico.", "Shows WASD, jump and moves. On mobile it follows the thumbstick."), "eye", false)
    end

    local cs = VisTab:Section({Title = T("Câmera e luz", "Camera and light"), Opened = false})
    plainToggle(cs, "Campo de visão (FOV)", "FOVOn", function(v) mv.toggleFOV(v) end)
    addSlider(cs, "Valor do FOV", "FOV", 30, 120, 1)
    plainToggle(cs, "Fullbright", "Fullbright", function(v) mv.toggleFullbright(v) end)
    plainToggle(cs, "FPS boost", "FPSBoost", function(v) mv.toggleFPSBoost(v) end, "Reduz qualidade e partículas")
    plainToggle(cs, "Antilag", "Antilag", function(v) mv.toggleAntilag(v) end)

    local wx = VisTab:Section({Title = T("Mundo (FREE)", "World (FREE)"), Opened = false})
    plainToggle(wx, "Raio-X (paredes transparentes)", "Xray", function(v) mv.toggleXray(v) end, nil, "scan-eye")
    plainToggle(wx, "Sem neblina", "NoFog", function(v) mv.toggleNoFog(v) end)
    plainToggle(wx, "Sem efeitos (blur, bloom, cor)", "NoEffects", function(v)
        if mods.gone then mods.gone.setNoScreenFx(v) else mv.toggleNoEffects(v) end
    end)
    plainToggle(wx, "Controlar a hora do dia", "ClockOn", function(v) mv.toggleClock(v) end, nil, "star")
    addSlider(wx, "Hora (0-24)", "ClockTime", 0, 24, 0.5)

    local th = VisTab:Section({Title = T("Aparência do hub", "Hub appearance"), Opened = false})
    local themeNames = {}
    for name in pairs(WindUI.themes) do themeNames[#themeNames + 1] = name end
    table.sort(themeNames)
    th:Dropdown({
        Title = T("Tema", "Theme"), Values = themeNames,
        Value = (type(CFG.UITheme) == "string" and WindUI.themes[CFG.UITheme]) and CFG.UITheme or "Caderno",
        Callback = function(v) CFG.UITheme = v pcall(K.saveConfig) pcall(function() WindUI:SetTheme(v) end) end,
    })
    if th.Swatches then
        th:Swatches({Title = T("Cor de destaque (a primeira usa a do tema)", "Accent colour (the first one follows the theme)"), Colors = ACCENTS, Value = CFG.UIAccent,
            Callback = function(v) CFG.UIAccent = v pcall(K.saveConfig) pcall(useAccent, v) end})
    end
    if mods.kfx and Window.SetWatermark then
        th:Toggle({Title = T("Marca d'água (FPS, ping, hora)", "Watermark (FPS, ping, time)"), Icon = "gauge", Value = CFG.UIMark ~= "nao",
            Callback = function(v) Window:SetWatermark(v) end})
        th:Toggle({Title = T("Lista de funções ativas na tela", "On-screen list of active features"), Icon = "list", Value = CFG.UIArray == "sim",
            Callback = function(v) Window:SetArrayList(v) end})
        th:Button({Title = T("Limpar favoritos, botões e atalhos", "Clear favourites, buttons and shortcuts"), Icon = "trash-2", Callback = function()
            CFG.UIFav, CFG.UIPins, CFG.UIBinds = "", "", ""
            pcall(K.saveConfig)
            pcall(function() mods.kfx.paintPins(Window) Window:paintFavorites() end)
        end})
    end
    th:Toggle({Title = T("Imagem do Kovyn HUB", "Kovyn HUB picture"), Icon = "image", Value = CFG.MenuBgTransparency < 100,
        Desc = T("Liga a imagem no fundo. O banner e o emblema voltam na próxima execução.", "Turns the background picture on. Banner and emblem come back on the next run."),
        Callback = function(v) CFG.MenuBgTransparency = v and 82 or 100 pcall(K.saveConfig) pcall(function() Window:SetBackground(nil, CFG.MenuBgTransparency / 100) end) end})
    th:Slider({Title = T("Transparência da imagem de fundo (%)", "Background picture transparency (%)"), Step = 5, Value = {Min = 0, Max = 100, Default = CFG.MenuBgTransparency},
        Callback = function(v) CFG.MenuBgTransparency = v pcall(K.saveConfig) pcall(function() Window:SetBackground(nil, v / 100) end) end})
    th:Toggle({Title = T("Luzes de Natal no menu", "Christmas lights on the menu"), Icon = "lightbulb", Value = CFG.MenuLights ~= false,
        Callback = function(v) CFG.MenuLights = v pcall(K.saveConfig) pcall(function() Window:SetLights(v) end) end})
    th:Toggle({Title = T("Neve no menu", "Snow on the menu"), Icon = "snowflake", Value = CFG.MenuSnow ~= false,
        Callback = function(v) CFG.MenuSnow = v pcall(K.saveConfig) pcall(function() Window:SetSnow(v) end) end})
    if K.mods.kui and K.mods.kui.isPC() then
        th:Toggle({Title = T("Cursor do Kovyn (PC)", "Kovyn cursor (PC)"), Icon = "navigation", Value = CFG.CustomCursor ~= false,
            Callback = function(v)
                CFG.CustomCursor = v
                pcall(K.saveConfig)
                if v then K.mods.kui.startCursor() else K.mods.kui.stopCursor() end
            end})
    end
    th:Slider({Title = T("Tamanho da interface (%)", "Interface size (%)"), Step = 5, Value = {Min = 60, Max = 130, Default = 100},
        Callback = function(v) pcall(function() Window:SetUIScale((tonumber(v) or 100) / 100) end) end})
    plainToggle(th, "Janela transparente", nil, function(v)
        pcall(function() Window:ToggleTransparency(v) end)
    end, nil, "palette", true)
end

do
    local fn = mods.fun
    if not fn then
        local ms = FunTab:Section({Title = T("Módulo ausente", "Module missing"), Opened = true})
        ms:Paragraph({Title = "fun.lua", Desc = T("Suba o arquivo fun.lua no seu GitHub (mesma pasta do loader) e execute de novo.", "Upload fun.lua to your GitHub (same folder as the loader) and run again.")})
    else
        local fl = FunTab:Section({Title = T("Fling", "Fling"), Opened = false})
        fl:Paragraph({Title = T("Como funciona", "How it works"), Desc = T(
            "Fling: seu personagem gira com força e gruda no alvo por uns segundos; o alvo é arremessado. Depois você volta pro lugar. Touch fling: quem encostar em você voa. Funciona pela física do seu personagem, então depende do servidor aceitar.",
            "Fling: your character spins hard and sticks to the target for a few seconds; the target gets launched. Then you return to your spot. Touch fling: anyone who touches you flies. It uses your character physics, so it depends on the server accepting it.")})
        local chosen
        local dd
        dd = fl:Dropdown({Title = T("Jogador", "Player"), Values = fn.playerNames(), Callback = function(v) chosen = v end})
        fl:Button({Title = T("Atualizar lista de jogadores", "Refresh player list"), Icon = "refresh-cw", Callback = function()
            pcall(function() dd:Refresh(fn.playerNames()) end)
        end})
        fl:Button({Title = T("Fling no jogador escolhido", "Fling chosen player"), Icon = "rocket", Callback = function()
            if not chosen then K.notify("Fling", T("Escolha um jogador na lista.", "Pick a player in the list."), 3) return end
            fn.flingByName(chosen)
        end})
        fl:Button({Title = T("Fling no mais próximo", "Fling nearest"), Icon = "target", Callback = function() fn.flingNearest() end})
        fl:Button({Title = T("Fling em todos (um por vez)", "Fling everyone (one by one)"), Icon = "tornado", Callback = function() fn.flingAll() end})
        addSlider(fl, T("Potência do fling", "Fling power"), "F_FlingPower", 50000, 5000000, 50000)
        addSlider(fl, T("Tempo máximo por alvo (s)", "Max time per target (s)"), "F_FlingTime", 0.8, 6, 0.1)
        plainToggle(fl, T("Touch fling (quem encosta voa)", "Touch fling (anyone touching you flies)"), "F_Touch", function(v) fn.setTouch(v) end, nil, "wind")
        addSlider(fl, T("Potência do touch fling", "Touch fling power"), "F_TouchPower", 1000, 100000, 1000)

        local sh = FunTab:Section({Title = T("Para mostrar pros amigos", "To show your friends"), Opened = false})
        plainToggle(sh, T("Helicóptero (gira e flutua)", "Helicopter (spin and float)"), "F_Heli", function(v) fn.setHeli(v) end, T("Os outros jogadores veem você girando no ar.", "Other players see you spinning in the air."), "tornado")
        addSlider(sh, T("Velocidade do giro", "Spin speed"), "F_HeliSpeed", 4, 60, 1)
        addSlider(sh, T("Altura", "Height"), "F_HeliHeight", 3, 40, 1)
        plainToggle(sh, T("Levitar (flutua e balança)", "Hover (float and bob)"), "F_Hover", function(v) fn.setHover(v) end, nil, "ghost")
        addSlider(sh, T("Altura da levitação", "Hover height"), "F_HoverHeight", 2, 30, 1)
        plainToggle(sh, T("Fingir de morto", "Play dead"), "F_Dead", function(v) fn.setDead(v) end, T("Você cai deitado e fica parado. Desligue para levantar.", "You drop flat and stay still. Turn off to get up."), "skull")
        plainToggle(sh, T("Anéis de energia (só na sua tela)", "Energy rings (your screen only)"), "F_Rings", function(v) fn.setRings(v) end, nil, "orbit")
        plainToggle(sh, T("Rastro de sombras (só na sua tela)", "Shadow trail (your screen only)"), "F_Shadows", function(v) fn.setShadows(v) end, nil, "sparkles")
        plainToggle(sh, T("Modo disco (luz arco-íris)", "Disco mode (rainbow light)"), "F_Disco", function(v) fn.setDisco(v) end, T("Só na sua tela. Bom para gravar vídeo.", "Your screen only. Good for recording video."), "disc-3")
        sh:Button({Title = T("Confete!", "Confetti!"), Icon = "party-popper", Callback = function() fn.confetti() end})
    end
end

do
    local v3 = mods.v3
    if v3 then
        local th = TechTab:Section({Title = T("Ajudante de tech", "Tech helper"), Opened = false})
        plainToggle(th, T("Ajudante de tech (inclina na curva)", "Tech helper (tilts in the curve)"), "V3_TechHelper", function(v) v3.setTechHelper(v) end,
            T("Depois do dash/lethal o corpo inclina para cima por um instante mantendo a velocidade.", "After the dash/lethal the body tilts up for a moment keeping its speed."), "zap")
        addSlider(th, T("Espera antes (s)", "Wait before (s)"), "V3_THDelay", 0, 1, 0.01)
        addSlider(th, T("Tempo inclinado (s)", "Tilt time (s)"), "V3_THHold", 0.03, 0.6, 0.01)
        addSlider(th, T("Inclinação (%)", "Tilt (%)"), "V3_THPercent", 0, 100, 1)

        local cx = PowerTab:Section({Title = T("Combate extra", "Extra combat"), Opened = false})
        plainToggle(cx, T("Sem lentidão ao bloquear", "No slowdown while blocking"), "V3_NoBlockSlow", function(v) v3.setNoBlockSlow(v) end, nil, "zap")
        plainToggle(cx, T("Side dash curto", "Short side dash"), "V3_InstantSide", function(v) v3.setInstantSide(v) end,
            T("Corta a animação do side dash logo depois do começo.", "Cuts the side dash animation shortly after it starts."), "chevrons-right")
        addSlider(cx, T("Corte do side dash (s)", "Side dash cut (s)"), "V3_SideStop", 0.05, 0.6, 0.01)
        plainToggle(cx, T("M1 sem animação (só na sua tela)", "M1 without animation (your screen only)"), "V3_InvisM1", function(v) v3.setInvisM1(v) end, nil, "ghost")
        plainToggle(cx, T("Sem braços do Barrage (Careca)", "No Barrage arms (Bald)"), "V3_NoBarrage", function(v) v3.setNoBarrage(v) end, nil, "skull")

        local fk = FunTab:Section({Title = T("Dash falso e de cabeça para baixo", "Fake dash and upside down"), Opened = false})
        fk:Button({Title = T("Dash falso (sem recarga)", "Fake dash (no cooldown)"), Icon = "chevrons-right", Callback = function() v3.fakeDash() end})
        addSlider(fk, T("Distância do dash falso", "Fake dash distance"), "V3_FakeDist", 8, 80, 1)
        addSlider(fk, T("Velocidade do dash falso", "Fake dash speed"), "V3_FakeSpeed", 40, 250, 5)
        plainToggle(fk, T("De cabeça para baixo (os outros veem)", "Upside down (others see it)"), "V3_Upside", function(v) v3.setUpsideDown(v) end,
            T("Seu corpo aparece invertido para os outros; a sua câmera desce para acompanhar.", "Your body looks flipped to others; your camera drops to match."), "ghost")

        plainToggle(fk, T("Sem cabeça (só na sua tela)", "Headless (your screen only)"), "V3_Headless", function(v) v3.setHeadless(v) end, nil, "skull")

        local kb = VisTab:Section({Title = T("Visual extra (só na sua tela)", "Extra visuals (your screen only)"), Opened = false})
        plainToggle(kb, T("Perna Korblox", "Korblox leg"), "V3_Korblox", function(v) v3.setKorblox(v) end,
            T("Troca a perna direita por uma perna Korblox só para você.", "Swaps your right leg for a Korblox leg, for you only."), "skull")
        plainToggle(kb, T("Barra de ult personalizada", "Custom ult bar"), "V3_UltBar", function(v) v3.setUltBar(v) end,
            T("Muda a cor da barra de ult e dos cooldowns (e o nome da ult, se você escrever um).", "Changes the ult bar and cooldown colour (and the ult name if you type one)."), "zap")
        addSlider(kb, T("Cor: vermelho", "Colour: red"), "V3_UBR", 0, 255, 1)
        addSlider(kb, T("Cor: verde", "Colour: green"), "V3_UBG", 0, 255, 1)
        addSlider(kb, T("Cor: azul", "Colour: blue"), "V3_UBB", 0, 255, 1)
        kb:Input({Title = T("Nome da ult (opcional)", "Ult name (optional)"), Value = CFG.V3_UBText or "", Callback = function(v)
            CFG.V3_UBText = tostring(v or "") v3.refreshUltBar()
        end})
        kb:Button({Title = T("Aplicar cor agora", "Apply colour now"), Icon = "zap", Callback = function() v3.refreshUltBar() end})

        local td = Combat:Section({Title = "True Down Slam", Opened = false})
        td:Button({Title = T("Fazer o True Down Slam agora", "Do True Down Slam now"), Icon = "chevrons-right", Callback = function() task.spawn(v3.trueDownSlam) end})
        plainToggle(td, T("True Down Slam automático", "Automatic True Down Slam"), "V3_TDSAuto", function(v) v3.setTDSAuto(v) end,
            T("Pula e solta o M1 quando a animação do 2º M1 toca. Se não disparar, troque o ID abaixo.", "Jumps and releases M1 when the 2nd-M1 animation plays. If it does not fire, change the ID below."), "zap")
        td:Input({Title = T("ID da animação que dispara", "Trigger animation ID"), Value = tostring(CFG.V3_TDSAnim or "10469630950"), Callback = function(v)
            local id = tostring(v or ""):match("%d+")
            if id then CFG.V3_TDSAnim = id end
        end})
        local ed = Combat:Section({Title = "Emote Dash", Opened = false})
        ed:Dropdown({Title = T("Tipo", "Type"), Values = {"Straight", "Right", "Left"}, Callback = function(v) CFG.V3_EDType = v end})
        addSlider(ed, T("Atraso (s)", "Delay (s)"), "V3_EDDelay", 0, 0.3, 0.005)
        ed:Button({Title = T("Fazer o Emote Dash", "Do Emote Dash"), Icon = "chevrons-right", Callback = function() task.spawn(v3.emoteDash) end})
        local dp = Combat:Section({Title = T("Caminho desenhado (Lethal)", "Drawn path (Lethal)"), Opened = false})
        local draw = mods.draw
        if draw then
            plainToggle(dp, T("Caminho desenhado", "Drawn path"), "DR_On", function(v) draw.setEnabled(v) end,
                T("Ao tocar a animação do Lethal, dá o dash e leva você pelo caminho desenhado até a mão do alvo.", "When the Lethal animation plays, dashes and takes you along the drawn path to the target's arm."), "zap")
            dp:Button({Title = T("Abrir o quadro de desenho", "Open the drawing board"), Icon = "pencil", Callback = function() draw.openEditor() end})
            addSlider(dp, T("Atraso inicial (s)", "Start delay (s)"), "DR_Delay", 0, 1, 0.005)
            addSlider(dp, T("Atraso do caminho (s)", "Path delay (s)"), "DR_PathDelay", 0, 0.5, 0.01)
            addSlider(dp, T("Tempo do desenho (s, 0 = máx.)", "Pattern time (s, 0 = max)"), "DR_PatternTime", 0, 1, 0.01)
            addSlider(dp, T("Velocidade máxima", "Max speed"), "DR_MaxSpeed", 0, 400, 5)
            addSlider(dp, T("Suavização das curvas", "Curve smoothing"), "DR_Smooth", 0, 30, 0.1)
            addSlider(dp, T("Altura acima da mão do alvo", "Height above target arm"), "DR_AimOffset", -3, 5, 0.1)
            addSlider(dp, T("Alcance para achar alvo", "Target range"), "DR_Range", 3, 20, 1)
            addSlider(dp, T("Cancelar depois de (s)", "Cancel after (s)"), "DR_Cancel", 0.1, 1.5, 0.05)
            addSlider(dp, T("Tempo travado (s)", "Lock time (s)"), "DR_LockTime", 0, 0.5, 0.01)
            addSlider(dp, T("Previsão extra (s)", "Extra prediction (s)"), "DR_Predict", 0, 0.3, 0.01)
            dp:Button({Title = T("Restaurar padrões", "Restore defaults"), Icon = "rotate-ccw", Callback = function() draw.resetDefaults() K.notify("Draw", T("Padrões restaurados (reabra a aba para ver).", "Defaults restored (reopen the tab to see)."), 4) end})
        end

        local dmS = Combat:Section({Title = T("Magnet de dash", "Dash magnet"), Opened = false})
        plainToggle(dmS, T("Magnet de dash (teleporta no contato)", "Dash magnet (teleport on contact)"), "V3_DashMagnet", function(v) v3.setDashMagnet(v) end,
            T("Durante o dash, prevê quando você passa perto de um inimigo e teleporta no torso dele um instante antes.", "During a dash, predicts when you pass near an enemy and teleports to their torso an instant before."), "zap")
        plainToggle(dmS, T("Modo instantâneo", "Instant mode"), "V3_DMInstant", function() end, T("Teleporta assim que o dash começa, sem prever.", "Teleports as soon as the dash starts, without predicting."), "chevrons-right")
        addSlider(dmS, T("Alcance (studs)", "Range (studs)"), "V3_DMRange", 10, 80, 1)
        addSlider(dmS, T("Antecedência (s)", "Lead time (s)"), "V3_DMLead", 0.05, 0.5, 0.01)
        addSlider(dmS, T("Raio de acerto", "Hit radius"), "V3_DMHit", 3, 20, 1)
        dmS:Button({Title = T("Teleportar no mais próximo agora", "Teleport to closest now"), Icon = "map-pin", Callback = function() v3.dashMagnetTP() end})

        local ka = Combat:Section({Title = T("Matar todos", "Kill all"), Opened = false})
        plainToggle(ka, T("Matar todos (rodízio rápido)", "Kill all (fast rotation)"), "V3_KillAll", function(v) v3.setKillAll(v) end,
            T("Vai atrás de cada jogador vivo, bate em rajada e troca de alvo quando morre ou resiste. O dano é decidido pelo servidor.", "Goes after each living player, hits in bursts and switches when they die or resist. Damage is decided by the server."), "skull")
        addSlider(ka, T("Golpes por frame", "Hits per frame"), "V3_KABurst", 1, 10, 1)
        addSlider(ka, T("Tempo máximo por alvo (s)", "Max time per target (s)"), "V3_KAMax", 0.5, 6, 0.1)
        addSlider(ka, T("Distância atrás do alvo", "Distance behind target"), "V3_KABehind", 2, 6, 0.1)
        plainToggle(ka, T("Tela preta (FPS máximo)", "Black screen (max FPS)"), "V3_BlackScreen", function(v) v3.setBlackScreen(v) end,
            T("Desliga a imagem 3D para o aparelho não travar; o jogo e o hub continuam rodando.", "Turns the 3D image off so a weak device does not choke; the game and hub keep running."), "ghost")

        local ua = Combat:Section({Title = T("Desbloquear tudo", "Unlock everything"), Opened = false})
        plainToggle(ua, T("Desbloquear tudo (emotes, cosméticos, passes)", "Unlock all (emotes, cosmetics, passes)"), "V3_UnlockAll", function(v) v3.setUnlockAll(v) end,
            T("Libera no seu cliente: respostas de gamepass/asset, valores de posse e cadeados da interface.", "Unlocks on your client: gamepass/asset answers, ownership values and UI locks."), "zap")
        ua:Button({Title = T("Varrer e liberar agora", "Scan and unlock now"), Icon = "zap", Callback = function()
            K.notify(T("Desbloquear", "Unlock"), tostring(v3.unlockScan()) .. T(" itens/cadeados liberados.", " items/locks unlocked."), 4)
        end})
        addSlider(ua, T("Profundidade do fantasma sob o chão", "Ghost depth under the floor"), "GhostDepth", 12, 80, 2)

        plainToggle(cx, T("Sem fadiga", "No fatigue"), "V3_NoFatigue", function(v) v3.setNoFatigue(v) end,
            T("Liga o atributo NoFatigue que o jogo lê.", "Turns on the NoFatigue attribute the game reads."), "zap")
        plainToggle(cx, T("Girar durante os golpes", "Turn during moves"), "V3_BypassRotate", function(v) v3.setBypassRotate(v) end,
            T("Remove as travas NoRotate que o jogo coloca no seu personagem.", "Removes the NoRotate locks the game puts on your character."), "rotate-cw")
        plainToggle(cx, T("Frame Cancel", "Frame Cancel"), "V3_FrameCancel", function(v) v3.setFrameCancel(v) end,
            T("Apaga os marcadores Unrag e iframe assim que aparecem. Depende do servidor aceitar.", "Deletes the Unrag and iframe markers as they appear. Depends on the server accepting it."), "zap")

        local ml = MoveTab:Section({Title = T("Atalhos do mapa", "Map shortcuts"), Opened = false})
        local pick = v3.locationNames()[1]
        ml:Dropdown({Title = T("Local", "Place"), Values = v3.locationNames(), Callback = function(v) pick = v end})
        ml:Button({Title = T("Ir para o local", "Go to place"), Icon = "map-pin", Callback = function()
            if not v3.gotoLocation(pick) then K.notify("TP", T("Sem personagem.", "No character."), 3) end
        end})
        ml:Toggle({Title = T("Voltar onde morreu", "Respawn where you died"), Icon = "skull", Default = false,
            Callback = function(v) v3.setRespawnAtDeath(v) end})
    end
end

if K.canUseUI("EXECUTOR") then
    local ex = mods.executor
    local es = ExecTab:Section({Title = "Executor", Opened = true})
    plainToggle(es, "Animações próprias", nil, function(v)
        if v then ex.startExecutorAnims() else ex.stopExecutorAnims() end
    end, nil, "wind")
    es:Input({Title = "Walk ID", Value = CFG.WalkId, Callback = function(v) ex.setWalkId(v) end})
    es:Input({Title = "Fly ID", Value = CFG.FlyId, Callback = function(v) ex.setFlyId(v) end})
    es:Input({Title = "Idle ID", Value = CFG.IdleId, Callback = function(v) ex.setIdleId(v) end})
    local auraNames, auraIds = {}, {}
    for _, a in ipairs(ex.AURAS) do
        table.insert(auraNames, a.label)
        auraIds[a.label] = a.id
    end
    es:Dropdown({
        Title = T("Estilo da aura", "Aura style"), Values = auraNames, Value = ex.AURAS[1].label,
        Callback = function(v) ex.setAuraStyle(auraIds[v]) end,
    })
    plainToggle(es, "Aura (outros com o hub também veem)", nil, function(v) ex.createAura(v) end,
        "Partículas, anéis, rochas, raios e ondas de choque que vazam para fora do corpo", "sparkles")
    local sx = ExecTab:Section({Title = T("Surreal", "Surreal"), Opened = false})
    plainToggle(sx, "Modo Deus (fly + speed + aura + clones)", nil, function(v) ex.godMode(v) end, nil, "crown")
    plainToggle(sx, "Clones de sombra", "Clones", function(v) ex.startClones(v) end, "Rastro de imagens ao correr", "ghost")
    plainToggle(sx, "Chuva de meteoros (visual)", "Meteors", function(v) ex.startMeteors(v) end, "Só você vê", "flame")
    plainToggle(sx, "Corpo arco-íris (visual)", "Rainbow", function(v) ex.startRainbow(v) end, "Só você vê", "palette")
    plainToggle(es, "Trail", nil, function(v) ex.createTrail(v) end)
    plainToggle(es, "Invisibilidade (só no seu cliente)", nil, function(v) ex.startRealInvis(v) end, "Esconde seu corpo na SUA tela. O Roblox não deixa o cliente se esconder dos outros jogadores.", "eye-off")
    es:Button({Title = T("ESP permanente", "Permanent ESP"), Icon = "eye", Callback = function() ex.enablePermanentInstinct() end})
    plainToggle(es, "Cortes Sukuna nos M1", "SukunaM1", function(v)
        if v then mods.sukuna.startBroadcast() else mods.sukuna.stopBroadcast() end
    end, "Quem tem o hub vê os cortes no seu personagem", "flame", CFG.SukunaM1)
    plainToggle(es, "Ver VFX de outros", "SukunaVFX", function() end, nil, nil, CFG.SukunaVFX)
else
    lockedSection(ExecTab, "Executor", "EXECUTOR")
end

do
    local intro = CalTab:Section({Title = T("Ensine o hub a jogar no seu celular", "Teach the hub to play on your phone"), Opened = true})
    intro:Paragraph({
        Title = T("Como funciona", "How it works"),
        Desc = T("Toque em Gravar e faça a ação no jogo dentro do tempo. O hub guarda exatamente o que o jogo envia ao servidor e reproduz depois. Isso faz Block, Counter, Dash, M1 e Techs funcionarem no celular, sem teclado.", "Tap Record and perform the action in-game within the time. The hub stores exactly what the game sends to the server and replays it. This makes Block, Counter, Dash, M1 and Techs work on mobile, without a keyboard."),
    })
    if not K.CAN_RECORD then
        intro:Paragraph({
            Title = T("⚠ Executor sem suporte", "⚠ Unsupported executor"),
            Desc = T("Seu executor não expõe hookmetamethod/getnamecallmethod, então não consigo gravar. As funções só usarão teclado (PC).", "Your executor does not expose hookmetamethod/getnamecallmethod, so I cannot record. Functions will only use the keyboard (PC)."),
        })
    end

    local rs = CalTab:Section({Title = T("Comandos", "Commands"), Opened = false})
    local slotButtons = {}
    local function slotDesc(def)
        local s = K.Slots[def.id]
        local state = K.hasSlot(def.id) and ("✅ gravado (" .. #s.calls .. ")") or "❌ não gravado"
        return state .. " • " .. def.hint
    end
    for _, def in ipairs(K.SLOT_DEFS) do
        slotButtons[def.id] = rs:Button({
            Title = T("Gravar: ", "Record: ") .. def.label, Desc = slotDesc(def), Icon = "video",
            Callback = function() K.recordSlot(def.id) end,
        })
    end
    local function onSlotChanged(id)
        for _, def in ipairs(K.SLOT_DEFS) do
            if def.id == id and slotButtons[id] then setDesc(slotButtons[id], slotDesc(def)) end
        end
    end
    K.on("SLOT_CHANGED", onSlotChanged)
    table.insert(slotHandlers, onSlotChanged)

    local an = CalTab:Section({Title = T("Animações de ataque", "Attack animations"), Opened = false})
    local animPara = an:Paragraph({
        Title = T("Aprendidas", "Learned"),
        Desc = K.countSet(K.ATTACK_ANIMS) .. T(" de ataque, ", " attack, ") .. K.countSet(K.UPPERCUT_ANIMS) .. T(" de uppercut", " uppercut"),
    })
    local function onAnims()
        setDesc(animPara, K.countSet(K.ATTACK_ANIMS) .. T(" de ataque, ", " attack, ") .. K.countSet(K.UPPERCUT_ANIMS) .. T(" de uppercut", " uppercut"))
    end
    K.on("ANIMS_CHANGED", onAnims)
    table.insert(animHandlers, onAnims)
    an:Paragraph({
        Title = T("Para que serve", "What it is for"),
        Desc = T("O hub passa a reconhecer esses ataques nos inimigos (mesmo personagem = mesmas animações). Faça SÓ os ataques durante a janela, sem andar ou dar dash.", "The hub learns to recognize these attacks on enemies (same character = same animations). Do ONLY the attacks during the window, no walking or dashing."),
    })
    an:Button({Title = T("Aprender meus ataques (8s)", "Learn my attacks (8s)"), Icon = "brain", Callback = function() K.learnAnimations("attack", 8) end})
    an:Button({Title = T("Aprender meu uppercut (5s)", "Learn my uppercut (5s)"), Icon = "arrow-up", Callback = function() K.learnAnimations("uppercut", 5) end})
    an:Button({Title = T("Esquecer ataques aprendidos", "Forget learned attacks"), Icon = "trash-2", Callback = function() K.clearLearned("attack") end})
    an:Button({Title = T("Esquecer uppercut aprendido", "Forget learned uppercut"), Icon = "trash-2", Callback = function() K.clearLearned("uppercut") end})

    local dg = CalTab:Section({Title = T("Diagnóstico", "Diagnostics"), Opened = false})
    local monPara = dg:Paragraph({Title = T("Monitor de ações", "Action monitor"), Desc = T("Desligado.", "Off.")})
    dg:Toggle({Title = T("Monitor: ver o que o jogo manda e se o hub reconheceu", "Monitor: see what the game sends and whether the hub recognised it"), Default = false, Callback = function(v)
        K.setActionMonitor(v)
        setDesc(monPara, v and T("Ligado. Faça M1, dash e skills e toque em Atualizar.", "On. Do M1, dash and skills, then tap Refresh.") or T("Desligado.", "Off."))
    end})
    dg:Button({Title = T("Atualizar monitor", "Refresh monitor"), Icon = "refresh-cw", Callback = function()
        setDesc(monPara, K.actionMonitorText(8))
    end})
    dg:Button({Title = T("Copiar monitor", "Copy monitor"), Icon = "copy", Callback = function()
        K.copyText(K.actionMonitorText(30))
    end})
    dg:Button({Title = T("Relatório no console", "Console report"), Icon = "list-checks", Callback = function() K.reportUnset() end})
    dg:Button({Title = T("Salvar calibração", "Save calibration"), Icon = "save", Callback = function()
        K.notify("Kovyn", K.saveConfig() and "Salvo." or "Falha ao salvar (writefile).", 3)
    end})
    dg:Button({Title = T("Apagar TODA a calibração", "Delete ALL calibration"), Icon = "trash-2", Callback = function()
        confirm("Apagar calibração", "Remove comandos gravados, techs, animações e a lixeira registrada.", function()
            for id in pairs(K.Slots) do K.Slots[id] = nil end
            for id in pairs(K.ATTACK_ANIMS) do K.ATTACK_ANIMS[id] = nil end
            for id in pairs(K.UPPERCUT_ANIMS) do K.UPPERCUT_ANIMS[id] = nil end
            K.TRASH.name = nil
            K.saveConfig()
            K.fire("SLOT_CHANGED", "*")
            K.fire("ANIMS_CHANGED", "attack")
            K.notify("Kovyn", "Calibração apagada.", 4)
            for _, def in ipairs(K.SLOT_DEFS) do onSlotChanged(def.id) end
        end)
    end})
end

do
    local mx = mods.mix
    if mx then
        local sec = Combat:Section({Title = T("Seguir / TP em passos / Lethal", "Follow / step TP / Lethal"), Opened = false})
        sec:Input({Title = T("Alvo (nome, vazio = mais próximo)", "Target (name, empty = nearest)"), Icon = "user", Value = CFG.MX_Target or "",
            Callback = function(v) CFG.MX_Target = tostring(v or "") end})
        sec:Dropdown({Title = T("Posição ao seguir", "Follow position"), Values = {"behind", "front", "orbit", "up", "down"},
            Value = CFG.MX_Mode or "behind", Callback = function(v) CFG.MX_Mode = v end})
        addSlider(sec, T("Distância", "Distance"), "MX_Dist", 1, 20, 0.5)
        addSlider(sec, T("Altura", "Height"), "MX_Height", -5, 10, 0.5)
        addSlider(sec, T("Velocidade da órbita", "Orbit speed"), "MX_Speed", 1, 30, 1)
        plainToggle(sec, T("Seguir alvo", "Follow target"), nil, function(v) mx.setFollow(v) end,
            T("Fica colado no alvo (só jogadores sem o hub ou de classe menor, ou NPCs)", "Sticks to the target (only non-hub or lower-class players, or NPCs)"), "footprints")
        sec:Input({Title = T("Passos do TP (studs,atraso,suave;...)", "TP steps (studs,delay,smooth;...)"), Icon = "list", Value = CFG.MX_Steps or "",
            Callback = function(v) CFG.MX_Steps = tostring(v or "") end})
        addSlider(sec, T("Alcance do TP", "TP range"), "MX_TPRange", 10, 300, 5)
        plainToggle(sec, T("TP também em NPCs", "TP on NPCs too"), "MX_TPNpc", function() end, nil, "bot", CFG.MX_TPNpc ~= false)
        sec:Button({Title = T("TP em passos", "Step TP"), Icon = "zap", Callback = function() mx.tpSteps() end})
        addSlider(sec, T("Lethal: altura do pulo", "Lethal: jump power"), "KL_Jump", 0, 90, 1)
        addSlider(sec, T("Lethal: precisão", "Lethal: accuracy"), "KL_Accuracy", 5, 45, 1)
        plainToggle(sec, T("Lethal instantâneo", "Instant lethal"), nil, function(v) mx.setLethal(v) end,
            T("Dispara o dash+giro quando a animação do lethal está acabando", "Fires the dash+spin when the lethal animation is about to end"), "crosshair")
    end
end

do
    local xm, bd, ev, vr = mods.xmas, mods.build, mods.event, mods.variant
    if ev or bd then
        local hb = Home:Section({Title = T("Atalhos", "Shortcuts"), Opened = true})
        if ev then hb:Button({Title = T("Ir ao lago", "Go to the lake"), Icon = "navigation", Callback = function() ev.goSpot("lake") end}) end
        if bd then hb:Button({Title = T("Abrir modo construção", "Open build mode"), Icon = "hammer", Callback = function()
            if not K.uiToggle({key = "BuildMode"}, true) then bd.setMode(true) end
        end}) end
    end
    if ev then
        local farm = XmasTab:Section({Title = T("Gingerbread", "Gingerbread"), Opened = true})
        local panel = farm:Paragraph({Title = T("Sessão", "Session"), Desc = T("Ligue alguma função abaixo para começar.", "Turn a feature on to start.")})
        local counting = false
        local function live()
            if counting then return end
            counting = true
            task.spawn(function()
                while K.running ~= false do
                    if CFG.EvCounterOn or CFG.EvFarm or CFG.EvFish or CFG.EvRace or CFG.EvDrops then
                        pcall(function() panel:SetDesc(ev.report()) end)
                    end
                    task.wait(1)
                end
                counting = false
            end)
        end
        task.defer(live)
        plainToggle(farm, T("Contador ao vivo", "Live counter"), "EvCounterOn", function()
            pcall(function() panel:SetDesc(ev.report()) end)
        end, nil, "gift")
        farm:Input({Title = T("Calibrar contador: digite seu saldo atual", "Calibrate counter: type your balance"), Placeholder = "1234",
            Callback = function(v) ev.calibrate(v) end})
        plainToggle(farm, T("Autofarm de Gingerbread (tudo em um)", "Gingerbread autofarm (all in one)"), "EvFarm", function(v) ev.setGingerFarm(v) end,
            T("Recolhe drops e presentes, entra nas corridas e finaliza quem está com pouca vida.", "Picks up drops and presents, joins races and finishes off low-health players."), "gift")
        plainToggle(farm, T("No autofarm: finalizar vida baixa", "In autofarm: finish low health"), "EvGingerKill", function() end, nil, "crosshair", CFG.EvGingerKill ~= false)
        addSlider(farm, T("Vida máxima do alvo (%)", "Target max health (%)"), "EvKillHp", 10, 100, 5)
        plainToggle(farm, T("No autofarm: entrar nas corridas", "In autofarm: join races"), "EvGingerRace", function() end, nil, "zap", CFG.EvGingerRace ~= false)
        plainToggle(farm, T("No autofarm: pescar nas horas vagas", "In autofarm: fish when idle"), "EvGingerFish", function() end, nil, "gift", CFG.EvGingerFish)
        plainToggle(farm, T("Só recolher drops e presentes", "Only pick up drops and presents"), "EvDrops", function(v) ev.setDrops(v) end, nil, "magnet")
        plainToggle(farm, T("Pesca automática", "Auto fishing"), "EvFish", function(v) ev.setFish(v) end,
            T("Vai ao lago, pega a vara, lança, clica no ! e segura a barra em cima do peixe. Feche o menu enquanto pesca.", "Goes to the lake, gets the rod, casts, clicks on the ! and keeps the bar over the fish. Close the menu while fishing."), "gift")
        plainToggle(farm, T("Auto completar corrida", "Auto complete race"), "EvRace", function(v) ev.setRace(v) end,
            T("Passa por todos os checkpoints até a chegada, sem gravar nada.", "Goes through every checkpoint to the finish, nothing to record."), "zap")
        farm:Button({Title = T("Pegar todo gingerbread agora", "Grab all gingerbread now"), Icon = "magnet", Callback = function() ev.grabAll() end})
        farm:Button({Title = T("Terminar corrida agora", "Finish race now"), Icon = "zap", Callback = function() ev.finishRace() end})
        if mods.gone then
            plainToggle(farm, T("Auto pegar orb do Shinji", "Auto grab Shinji orb"), "V4_Shinji", function(v) mods.gone.setShinji(v) end,
                T("Pega o orb quando aparecer e te devolve ao lugar.", "Grabs the orb when it appears and puts you back."), "magnet", CFG.V4_Shinji)
        end
        plainToggle(farm, T("Caçar chefe do evento", "Hunt the event boss"), "EvBoss", function(v) ev.setBoss(v) end, nil, "crosshair")

        local rt = XmasTab:Section({Title = T("Corrida: ajustes", "Race: tuning"), Opened = false})
        plainToggle(rt, T("Esperar o GO", "Wait for GO"), nil, function(v) CFG.RaceWaitGo = v end, nil, "timer", CFG.RaceWaitGo ~= false)
        plainToggle(rt, T("Repetir sem parar", "Loop"), nil, function(v) CFG.RaceLoop = v end, nil, "refresh-cw", CFG.RaceLoop ~= false)
        addSlider(rt, T("Velocidade no percurso", "Track speed"), "RaceAutoSpeed", 40, 300, 10)

        local fs = XmasTab:Section({Title = T("Pesca: ajustes", "Fishing: tuning"), Opened = false})
        plainToggle(fs, T("Ir sozinho até o lago", "Walk to the lake by itself"), nil, function(v) CFG.FishAutoGo = v end, nil, "navigation", CFG.FishAutoGo)
        plainToggle(fs, T("Pesca direta (remote do jogo)", "Direct fishing (game remote)"), nil, function(v) CFG.FishDirect = v end,
            T("Lança e puxa sem tocar na tela. Se não contar peixe, desligue.", "Casts and reels without screen taps. If no fish counts, turn it off."), "zap", CFG.FishDirect == true)
        plainToggle(fs, T("Puxar com toque (se o clique não funcionar)", "Reel with touch (if clicks fail)"), nil, function(v) CFG.EvTouch = v end, nil, "smartphone", CFG.EvTouch)
        addSlider(fs, T("Espera máxima pela fisgada (s)", "Max wait for a bite (s)"), "FishBiteTimeout", 8, 40, 1)
        addSlider(fs, T("Antecipação da barra", "Bar look-ahead"), "FishLook", 0, 0.3, 0.01)

        local tp = XmasTab:Section({Title = T("Ir para", "Go to"), Opened = false})
        for _, id in ipairs({"lake", "shop", "race", "tree"}) do
            local d = ev.SPOTS[id]
            tp:Button({Title = T(d.pt, d.en), Icon = "map-pin", Callback = function() ev.goSpot(id) end})
        end
        local mark = "lake"
        local names = {}
        for _, id in ipairs({"lake", "shop", "race", "tree"}) do names[#names + 1] = T(ev.SPOTS[id].pt, ev.SPOTS[id].en) end
        tp:Dropdown({Title = T("Marcar aqui como", "Mark here as"), Values = names, Value = names[1], Callback = function(v)
            for _, id in ipairs({"lake", "shop", "race", "tree"}) do
                if T(ev.SPOTS[id].pt, ev.SPOTS[id].en) == v then mark = id end
            end
        end})
        tp:Button({Title = T("Marcar aqui", "Mark here"), Icon = "pin", Callback = function() ev.markSpot(mark) end})

        local extra = XmasTab:Section({Title = T("Clima e diagnóstico", "Weather and diagnostics"), Opened = false})
        plainToggle(extra, T("Sem chuva", "No rain"), "EvNoRain", function(v) ev.setNoRain(v) end, nil, "cloud-snow")
        plainToggle(extra, T("Ler nomes da tela (40 s)", "Read screen names (40 s)"), "EvReader", function(v) ev.setReader(v) end,
            T("Use se a pesca ou a corrida não reagirem. Copia os nomes do jogo para você me mandar.", "Use it if fishing or racing do not react. Copies the game names so you can send them."), "list")
    end
    if xm then
        local fun = XmasTab:Section({Title = T("Brincadeiras", "Fun"), Opened = false})
        plainToggle(fun, T("Gorro em todo mundo", "Santa hats on everyone"), "XmasHats", function(v) xm.setHats(v) end, nil, "crown")
        plainToggle(fun, T("Fogos de artifício", "Fireworks"), "XmasFireworks", function(v) xm.setFireworks(v) end, nil, "sparkles")
        plainToggle(fun, T("Jogar bola de neve (botão na tela)", "Snowballs (on-screen button)"), "XmasSnowball", function(v) xm.setSnowball(v) end, nil, "circle")
        plainToggle(fun, T("Boneco de neve te seguindo", "Snowman that follows you"), "XmasPet", function(v) xm.setPet(v) end, nil, "snowflake")
    end
    if vr then
        CFG.AutoVariant, CFG.VarLearn, CFG.AutoRage = false, false, false
        local sec = TechTab:Section({Title = T("Variantes (especial)", "Variants (special)"), Opened = true})
        local info = sec:Paragraph({Title = T("Como acertar o tempo", "How to get the timing"), Desc = T("Ligue Aprender, use o golpe e aperte o especial na hora certa. O hub guarda o tempo e repete no Auto variante. Os tempos que já vêm prontos são chute meu.",
            "Turn on Learn, use the move and press special at the right moment. The hub stores the timing and Auto variant repeats it. The built-in timings are my guesses.")})
        plainToggle(sec, T("Auto variante", "Auto variant"), "AutoVariant", function(v) vr.setAuto(v) end, nil, "zap")
        plainToggle(sec, T("Aprender variante", "Learn variant"), "VarLearn", function(v) vr.setLearn(v) end, nil, "target")
        plainToggle(sec, T("Tentar em todos os golpes", "Try on every move"), nil, function(v) CFG.VarAll = v end, nil, "list", CFG.VarAll)
        addSlider(sec, T("Tempo padrão (ms)", "Default timing (ms)"), "VarDelay", 50, 2000, 50)
        sec:Button({Title = T("Ver tempos aprendidos", "Show learned timings"), Icon = "list", Callback = function() info:SetDesc(vr.summary()) end})
        sec:Button({Title = T("Apagar tempos aprendidos", "Clear learned timings"), Icon = "trash-2", Callback = function() vr.forget() end})
        local rage = TechTab:Section({Title = T("Brutal Demon: Rage", "Brutal Demon: Rage"), Opened = false})
        plainToggle(rage, T("Auto Rage (segura o especial)", "Auto Rage (holds special)"), "AutoRage", function(v) vr.setRage(v) end,
            T("Só com o moveset do bastão, fora do rage e com vida acima do limite. O rage custa vida.", "Only with the bat moveset, out of rage and above the health limit. Rage costs health."), "flame")
        addSlider(rage, T("Vida mínima (%)", "Minimum health (%)"), "RageHp", 20, 95, 5)
        addSlider(rage, T("Segurar por (s)", "Hold for (s)"), "RageHold", 0.5, 5, 0.25)
    end
    if bd then
        local sec = XmasTab:Section({Title = T("Modo Construção", "Build mode"), Opened = false})
        sec:Paragraph({Title = T("Como usar", "How to use"), Desc = T("Ligue, escolha a peça no painel de cima e toque no chão. 'Virar veículo' junta as peças encostadas; depois use 'Dirigir'. O disquete salva e carrega. As construções são visíveis só para você.",
            "Turn it on, pick a part on the top panel and tap the ground. 'Make vehicle' joins touching parts; then use 'Drive'. The disk icon saves and loads. Only you can see builds.")})
        plainToggle(sec, T("Modo Construção (pá)", "Build mode (shovel)"), "BuildMode", function(v) bd.setMode(v) end, nil, "hammer")
        sec:Input({Title = T("Texto da próxima placa", "Text for the next sign"), Icon = "type", Value = "KOVYN", Callback = function(v) bd.setText(v) end})
        sec:Button({Title = T("Desfazer última peça", "Undo last part"), Icon = "undo", Callback = function() bd.undo() end})
    end
end

do
    local hk = CalTab:Section({Title = T("Atalhos de teclado (PC)", "Keyboard shortcuts (PC)"), Opened = false})
    local ACTIONS = {
        {id = "MagnetTP", pt = "Magnet de dash (TP no inimigo)", en = "Dash magnet (TP to enemy)", fn = function() local m = mods.v3 if m then m.dashMagnetTP() end end},
        {id = "TDS", pt = "True Down Slam", en = "True Down Slam", fn = function() local m = mods.v3 if m then m.trueDownSlam() end end},
        {id = "EmoteDash", pt = "Emote Dash", en = "Emote Dash", fn = function() local m = mods.v3 if m then m.emoteDash() end end},
        {id = "Ghost", pt = "Fantasma liga/desliga", en = "Ghost on/off", fn = function() local m = mods.fun if m then m.setGhost(not (CFG.HK_GhostState == true)) CFG.HK_GhostState = not (CFG.HK_GhostState == true) end end},
        {id = "Stop", pt = "Parar tudo", en = "Stop everything", fn = function() if K.stopEverything then K.stopEverything() end end},
        {id = "M1", pt = "M1 do hub", en = "Hub M1", fn = function() K.m1() end},
    }
    local names = {}
    for _, a in ipairs(ACTIONS) do names[#names + 1] = T(a.pt, a.en) end
    local picked = ACTIONS[1]
    hk:Paragraph({Title = T("Como usar", "How to use"), Desc = T("Escolha a função, digite o nome da tecla (ex.: T, G, F, X, Z, C, V, B) e toque em Definir. Funciona só no PC e ignora quando você está digitando no chat.", "Pick the function, type the key name (e.g. T, G, F, X, Z, C, V, B) and tap Set. PC only; ignored while typing in chat.")})
    hk:Dropdown({Title = T("Função", "Function"), Values = names, Value = names[1], Callback = function(v)
        for _, a in ipairs(ACTIONS) do if T(a.pt, a.en) == v then picked = a end end
    end})
    local keyName = ""
    hk:Input({Title = T("Tecla", "Key"), Placeholder = "T", Callback = function(v) keyName = tostring(v or "") end})
    hk:Button({Title = T("Definir tecla", "Set key"), Icon = "keyboard", Callback = function()
        local k = keyName:gsub("%s", "")
        local ok = k ~= "" and pcall(function() return Enum.KeyCode[k:sub(1, 1):upper() .. k:sub(2)] end) and Enum.KeyCode[k:sub(1, 1):upper() .. k:sub(2)]
        if not ok then K.notify("Atalho", T("Tecla inválida.", "Invalid key."), 3) return end
        CFG["HK_" .. picked.id] = k:sub(1, 1):upper() .. k:sub(2)
        K.saveConfig()
        K.notify("Atalho", T(picked.pt, picked.en) .. " = " .. CFG["HK_" .. picked.id], 3)
    end})
    hk:Button({Title = T("Limpar todos os atalhos", "Clear all shortcuts"), Icon = "trash-2", Callback = function()
        for _, a in ipairs(ACTIONS) do CFG["HK_" .. a.id] = "" end
        K.saveConfig()
    end})
    table.insert(K._conns, UIS.InputBegan:Connect(function(input, gp)
        if gp or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        for _, a in ipairs(ACTIONS) do
            local k = CFG["HK_" .. a.id]
            if type(k) == "string" and k ~= "" and input.KeyCode.Name == k then
                local ok, err = pcall(a.fn)
                if not ok then K.log("Atalho " .. a.id .. ": " .. tostring(err)) end
            end
        end
    end))
end

if mods.moves then
    local mo = mods.moves
    CFG.ClimbDash, CFG.FrontCut, CFG.TrinityDash, CFG.GraveDash = false, false, false, false
    local mv = TechTab:Section({Title = T("Dash e movimento", "Dash and movement"), Opened = false})
    plainToggle(mv, T("Side dash ao escalar", "Climb side dash"), "ClimbDash", function(v) mo.setClimbDash(v) end,
        T("Escalando uma parte do mapa, dá o side dash e te joga para cima.", "While climbing a map part, side dashes and flings you up."), "zap")
    local sides = {T("Alternar", "Alternate"), T("Esquerda", "Left"), T("Direita", "Right")}
    mv:Dropdown({Title = T("Lado", "Side"), Values = sides, Value = sides[1], Callback = function(v)
        CFG.ClimbSide = v == sides[2] and "left" or v == sides[3] and "right" or "alt"
    end})
    addSlider(mv, T("Espera antes do dash (s)", "Wait before dash (s)"), "ClimbDelay", 0, 3, 0.05)
    addSlider(mv, T("Força para cima", "Upward force"), "ClimbPower", 60, 260, 10)
    plainToggle(mv, T("Cortar o dash frontal", "Cut the front dash"), "FrontCut", function(v) mo.setFrontCut(v) end, nil, "zap")
    addSlider(mv, T("Cortar depois de (s)", "Cut after (s)"), "FrontCutTime", 0.05, 1, 0.01)
    plainToggle(mv, T("Dash desenhado no Trinity Tear", "Drawn dash on Trinity Tear"), "TrinityDash", function(v) mo.setTrinity(v) end, nil, "route")
    addSlider(mv, T("Atraso do Trinity (s)", "Trinity delay (s)"), "TrinityDelay", 0, 6, 0.05)
    plainToggle(mv, T("Dash desenhado no Grave Dash", "Drawn dash on Grave Dash"), "GraveDash", function(v) mo.setGrave(v) end, nil, "route")
    addSlider(mv, T("Atraso do Grave (s)", "Grave delay (s)"), "GraveDelay", 0, 3, 0.01)
    local lk = TechTab:Section({Title = T("Visual local", "Local looks"), Opened = false})
    plainToggle(lk, T("Céu cinza", "Gray sky"), "GraySky", function(v) mo.setGraySky(v) end, nil, "cloud-snow")
    plainToggle(lk, T("Perna Korblox (só você vê)", "Korblox leg (only you see it)"), "LocalLeg", function(v) mo.setLeg(v) end, nil, "footprints")
    plainToggle(lk, T("Sem cabeça (só você vê)", "Headless (only you see it)"), "LocalHead", function(v) mo.setHeadless(v) end, nil, "eye-off")
end

if mods.legit then
    mods.legit.buildTab(LegitTab, T, Window)
    mods.legit.buildRaw(TechTab, T)
end

local reloadUI

local UltraTab = (MODE == "ultra") and Window:Tab({Key = "ultra", Title = "Ultra", Icon = "rocket"}) or NULL
if MODE == "ultra" and mods.ultra then
    local ul = mods.ultra
    local groups, order = {}, {}
    local elsewhere = {U_InfJump = true, U_AntiVoid = true, U_AntiFling = true, U_SpinBot = true, U_DeathTP = true, U_FOV = true,
        U_Crosshair = true, U_NoEffects = true, U_VoidY = true, U_SpinSpeed = true, U_FOVValue = true}
    for _, f in ipairs(ul.FEATURES) do
        if f[1] ~= "Status" and not elsewhere[f[2]] then
            if not groups[f[1]] then groups[f[1]] = {} table.insert(order, f[1]) end
            table.insert(groups[f[1]], f)
        end
    end
    for _, g in ipairs(order) do
        local sec = UltraTab:Section({Title = g, Opened = true})
        for _, f in ipairs(groups[g]) do
            plainToggle(sec, T(f[3], f[4]), f[2], function(v) f[5](v) end, f[6], nil, CFG[f[2]])
        end
    end
    local sl = UltraTab:Section({Title = T("Ajustes", "Tuning"), Opened = false})
    for _, d in ipairs(ul.SLIDERS) do
        if not elsewhere[d[1]] then addSlider(sl, T(d[2], d[3]), d[1], d[4], d[5], d[6]) end
    end
    sl:Slider({Title = "FPS cap (0 = padrão)", Step = 5, Value = {Min = 0, Max = 240, Default = CFG.U_FPSCap or 0}, Callback = function(v) ul.setFPSCap(v) end})
    local tools = UltraTab:Section({Title = T("Ferramentas", "Tools"), Opened = false})
    tools:Input({Title = T("Alt farm: nome da conta principal", "Alt farm: main account name"), Placeholder = T("Usuario", "User"), Callback = function(v) CFG.U_AltMain = tostring(v or "") end})
    tools:Input({Title = T("Alt farm: nomes das alts (vírgula)", "Alt farm: alt names (comma)"), Placeholder = "alt1, alt2", Callback = function(v) CFG.U_AltNames = tostring(v or "") end})
    tools:Button({Title = T("Copiar IDs de animação registrados", "Copy logged animation IDs"), Icon = "copy", Callback = ul.copyAnimLog})
    tools:Button({Title = T("Salvar local", "Save spot"), Icon = "map-pin", Callback = ul.saveSpot})
    tools:Button({Title = T("Voltar ao local salvo", "Go to saved spot"), Icon = "navigation", Callback = ul.goSpot})
    tools:Button({Title = T("Trocar para servidor vazio", "Hop to a small server"), Icon = "server", Callback = ul.hopSmall})
    local prof = ""
    tools:Input({Title = T("Nome do perfil", "Profile name"), Placeholder = "pvp1", Callback = function(v) prof = tostring(v or "") end})
    tools:Button({Title = T("Salvar perfil", "Save profile"), Icon = "save", Callback = function() ul.saveProfile(prof) end})
    tools:Button({Title = T("Carregar perfil", "Load profile"), Icon = "download", Callback = function() ul.loadProfile(prof) end})
    tools:Button({Title = T("Listar perfis", "List profiles"), Icon = "list", Callback = function()
        local l = ul.listProfiles()
        K.notify("Perfis", #l > 0 and table.concat(l, ", ") or T("Nenhum perfil.", "No profiles."), 6)
    end})
    task.defer(function() pcall(ul.reapply) end)
end

do
    local PL = K.Services.Players
    local me = K.LP
    local av = Home:Section({Title = T("Copiar avatar", "Copy avatar"), Opened = false})
    av:Paragraph({Title = T("Como funciona", "How it works"), Desc = T(
        "Veste a aparência de outro jogador no seu personagem, só na sua tela. Escolha pela lista, pelo mais próximo ou pelo nome de qualquer conta do Roblox.",
        "Puts another player's look on your character, only on your screen. Pick from the list, the nearest one, or any Roblox username.")})
    local function applyUserId(uid, label)
        if not mods.skins then return end
        task.spawn(mods.skins.wearUser, uid, label)
    end
    local function plist()
        local l = {}
        for _, p in ipairs(PL:GetPlayers()) do if p ~= me then l[#l + 1] = p.Name end end
        table.sort(l)
        return l
    end
    local picked
    local dd = av:Dropdown({Title = T("Jogadores do servidor", "Server players"), Values = plist(), Callback = function(v) picked = v end})
    av:Button({Title = T("Atualizar lista", "Refresh list"), Icon = "refresh-cw", Callback = function()
        pcall(function() dd:Refresh(plist()) end)
    end})
    av:Button({Title = T("Copiar avatar do selecionado", "Copy selected avatar"), Icon = "copy", Callback = function()
        local p = picked and PL:FindFirstChild(picked)
        if p then applyUserId(p.UserId, p.Name) else K.notify("Avatar", T("Escolha um jogador.", "Pick a player."), 3) end
    end})
    av:Button({Title = T("Copiar do mais próximo", "Copy nearest"), Icon = "users", Callback = function()
        local e = K.closestEnemy(80)
        local p = e and e.player
        if p and p.UserId then applyUserId(p.UserId, p.Name) else K.notify("Avatar", T("Ninguém (jogador) por perto.", "No player nearby."), 3) end
    end})
    av:Input({Title = T("Pelo nome (qualquer conta Roblox)", "By username (any Roblox account)"), Placeholder = "Roblox", Callback = function(v)
        if not v or v == "" then return end
        local ok, uid = pcall(function() return PL:GetUserIdFromNameAsync(v) end)
        if ok and uid then applyUserId(uid, v) else K.notify("Avatar", T("Nome não encontrado.", "Name not found."), 4) end
    end})
    av:Button({Title = T("Voltar ao meu avatar", "Restore my avatar"), Icon = "undo-2", Callback = function() if mods.skins then mods.skins.restore() end end})
    if mods.skins then
        mods.skins.buildSection(Home:Section({Title = T("Provador de skins", "Skin studio"), Opened = true}), plainToggle, T)
    end
end

do
    local ms = AccTab:Section({Title = T("Modo do hub", "Hub mode"), Opened = true})
    ms:Paragraph({Title = T("Modo atual: ", "Current mode: ") .. string.upper(MODE),
        Desc = T("Lite = leve; Normal = padrão; Ultra = tudo + pacote extra. Trocar exige executar o loader de novo.", "Lite = light; Normal = default; Ultra = everything + extra pack. Switching needs re-running the loader.")})
    for _, m in ipairs({"lite", "normal", "ultra"}) do
        ms:Button({Title = T("Mudar para ", "Switch to ") .. string.upper(m), Icon = "refresh-cw", Callback = function()
            pcall(writefile, "KovakHUB_Mode.txt", m)
            K.notify("Modo", T("Salvo: ", "Saved: ") .. m .. T(". Execute o loader de novo.", ". Run the loader again."), 6)
        end})
    end
    local as = AccTab:Section({Title = T("Sua classe", "Your class"), Opened = false})
    as:Paragraph({
        Title = tostring(K.KEY_CLASS),
        Desc = T("Key só vale para FREE e EXECUTOR. PREMIUM, VIP e ADMIN são liberados pelo seu nome de usuário: peça no Discord.", "Keys only work for FREE and EXECUTOR. PREMIUM, VIP and ADMIN are unlocked by your username: ask on Discord."),
    })
    if not K.canUseUI("PREMIUM") then
        as:Button({Title = T("Ver a oferta PREMIUM", "See the PREMIUM offer"), Icon = "crown", Callback = function() K.maybeShowPremiumAd(true) end})
    end
    local pending = ""
    as:Input({Title = T("Nova key", "New key"), Placeholder = T("cole aqui", "paste here"), Callback = function(v) pending = tostring(v or "") end})
    as:Button({Title = T("Resgatar key", "Redeem key"), Icon = "check", Callback = function()
        local class = K.setKey(pending)
        if class then
            K.notify("Kovyn", "Classe atual: " .. class .. ". Recarregando a interface...", 4)
            K.broadcastTier()
            if mods.sukuna and mods.sukuna.init then mods.sukuna.init() end
            task.delay(0.5, function() if reloadUI then reloadUI() end end)
        else
            K.notify("Kovyn", "Key inválida.", 4)
        end
    end})
    as:Button({Title = T("Idioma: Português", "Language: Portuguese"), Icon = "globe", Callback = function()
        pcall(writefile, "KovakHUB_Lang.txt", "pt")
        K.notify("Kovyn", "Idioma salvo. Reabra o hub para aplicar.", 4)
    end})
    as:Button({Title = "Language: English", Icon = "globe", Callback = function()
        pcall(writefile, "KovakHUB_Lang.txt", "en")
        K.notify("Kovyn", "Language saved. Reopen the hub to apply.", 4)
    end})
    as:Button({Title = T("Perguntar o idioma de novo na próxima vez", "Ask for the language again next time"), Icon = "refresh-cw", Callback = function()
        pcall(function() if isfile("KovakHUB_LangSkip.txt") then delfile("KovakHUB_LangSkip.txt") end end)
        K.notify("Kovyn", "Vou perguntar o idioma na próxima execução.", 4)
    end})
    as:Button({Title = T("Sair da conta (apagar key salva)", "Log out (delete saved key)"), Icon = "log-out", Callback = function()
        confirm("Sair da conta", "A key salva será apagada. Na próxima execução o painel de key aparece de novo.", function()
            pcall(writefile, K.KEY_FILE, "")
            K.notify("Kovyn", "Key apagada. Execute o hub de novo.", 5)
        end)
    end})
end

do
    local D = mods.duel
    if not D then
        DuelTab:Section({Title = T("Duelos", "Duels"), Opened = true}):Paragraph({Title = T("Módulo ausente", "Module missing"),
            Desc = T("Suba duel.lua e chess.lua no GitHub para ativar os duelos.", "Upload duel.lua and chess.lua to GitHub to enable duels.")})
    else
        local how = DuelTab:Section({Title = T("Como funciona", "How it works"), Opened = false})
        how:Paragraph({Title = T("Regras", "Rules"), Desc = D.rulesText()})

        local sv = DuelTab:Section({Title = T("Servidores privados", "Private servers"), Opened = false})
        local stat = sv:Paragraph({Title = T("Situação", "Status"), Desc = D.statusText()})
        local myLink, oppLink = D.getLinks()
        sv:Input({Title = T("Link do SEU servidor privado", "Your private server link"), Placeholder = "https://www.roblox.com/games/...?privateServerLinkCode=...", Value = myLink,
            Callback = function(v) myLink = tostring(v or "") D.setLinks(myLink, oppLink) end})
        sv:Input({Title = T("Link do servidor do OPONENTE", "OPPONENT's server link"), Placeholder = "https://www.roblox.com/games/...?privateServerLinkCode=...", Value = oppLink,
            Callback = function(v) oppLink = tostring(v or "") D.setLinks(myLink, oppLink) end})
        local drawRes = sv:Paragraph({Title = T("Servidor sorteado", "Drawn server"), Desc = T("Toque em Sortear servidor.", "Tap Draw server.")})
        local drawn
        sv:Button({Title = T("Sortear servidor", "Draw server"), Icon = "shuffle", Callback = function()
            local who, why = D.draw(myLink, oppLink)
            drawn = who
            if who == "me" then setDesc(drawRes, T("O duelo será no SEU servidor. Fique nele e espere o oponente entrar.\n", "The duel will be in YOUR server. Stay and wait for the opponent.\n") .. why)
            elseif who == "opp" then setDesc(drawRes, T("O duelo será no servidor do OPONENTE. Toque em Entrar no servidor sorteado.\n", "The duel will be in the OPPONENT's server. Tap Join drawn server.\n") .. why)
            else setDesc(drawRes, why) end
        end})
        sv:Button({Title = T("Entrar no servidor sorteado", "Join drawn server"), Icon = "log-in", Callback = function()
            if drawn == "opp" then D.openServer(oppLink)
            elseif drawn == "me" then D.openServer(myLink)
            else K.notify("Duelos", T("Sorteie primeiro.", "Draw first."), 3) end
        end})
        sv:Button({Title = T("Copiar meu link", "Copy my link"), Icon = "copy", Callback = function()
            if myLink ~= "" and K.copyText(myLink) then K.notify("Duelos", T("Link copiado.", "Link copied."), 3) end
        end})
        sv:Button({Title = T("Atualizar situação", "Refresh status"), Icon = "refresh-cw", Callback = function() setDesc(stat, D.statusText()) end})

        local du = DuelTab:Section({Title = T("Duelo", "Duel"), Opened = false})
        du:Paragraph({Title = T("No servidor do duelo", "In the duel server"), Desc = T(
            "Os dois abrem esta aba e tocam em Entrar no duelo. O hub acha o outro jogador, abre o lobby (modo, funções, xadrez) e só começa quando os dois estiverem prontos.",
            "Both open this tab and tap Enter duel. The hub finds the other player, opens the lobby (mode, functions, chess) and only starts when both are ready.")})
        du:Button({Title = T("Entrar no duelo", "Enter duel"), Icon = "swords", Callback = function()
            D.search() setDesc(stat, D.statusText())
        end})
        du:Button({Title = T("Mostrar painel do duelo", "Show duel panel"), Icon = "panel-top", Callback = function() D.openPanel() end})
        du:Button({Title = T("Sair / cancelar", "Leave / cancel"), Icon = "circle-stop", Callback = function() D.cancel() setDesc(stat, D.statusText()) end})
        du:Toggle({Title = T("Passar do limite = derrota imediata", "Crossing the limit = instant loss"), Default = CFG.D_RingInstant ~= false, Callback = function(v) CFG.D_RingInstant = v end})
        du:Toggle({Title = T("Sincronizar pelo chat (só se o duelo não achar o oponente)", "Sync through chat (only if the duel cannot find the opponent)"), Default = CFG.D_ChatSync == true, Callback = function(v) CFG.D_ChatSync = v end})
        du:Toggle({Title = T("Vigiar o oponente (anti-cheat)", "Watch the opponent (anti-cheat)"), Default = CFG.D_Watch ~= false, Callback = function(v) CFG.D_Watch = v end})
        du:Paragraph({Title = T("As duas opções acima valem para os dois lados", "Both options above matter on both sides"), Desc = T(
            "Combine com o oponente antes: se um desliga a vigilância, o outro continua vigiando.",
            "Agree with the opponent first: if one turns the watch off, the other keeps watching.")})

        local rk = DuelTab:Section({Title = T("Ranking e pontos", "Ranking & points"), Opened = false})
        local rkP = rk:Paragraph({Title = T("Seu ranking", "Your ranking"), Desc = D.rankText()})
        local hiP = rk:Paragraph({Title = T("Últimos duelos", "Recent duels"), Desc = D.historyText()})
        local rvP = rk:Paragraph({Title = T("Rivais", "Rivals"), Desc = D.rivalsText()})
        rk:Button({Title = T("Atualizar", "Refresh"), Icon = "refresh-cw", Callback = function()
            setDesc(rkP, D.rankText()) setDesc(hiP, D.historyText()) setDesc(rvP, D.rivalsText())
        end})
        rk:Paragraph({Title = T("Sobre o ranking", "About the ranking"), Desc = T(
            "Não existe servidor central: o ranking é local (salvo no seu executor) e usa Elo com a pontuação que o oponente declara. Faixas: Bronze, Prata (1100), Ouro (1300), Platina (1500), Diamante (1700), Mestre (1900).",
            "There is no central server: the ranking is local (saved on your executor) and uses Elo with the rating the opponent reports. Tiers: Bronze, Silver (1100), Gold (1300), Platinum (1500), Diamond (1700), Master (1900).")})
        rk:Button({Title = T("Zerar ranking", "Reset ranking"), Icon = "trash-2", Callback = function()
            confirm(T("Zerar ranking?", "Reset ranking?"), T("Pontos, vitórias e histórico serão apagados.", "Points, wins and history will be erased."), function()
                D.resetRanking()
                setDesc(rkP, D.rankText()) setDesc(hiP, D.historyText()) setDesc(rvP, D.rivalsText())
            end)
        end})
    end
end

do
    local HS = K.Services.HttpService
    local INVITE_IMG = "rbxthumb://type=Asset&id=101891633518497&w=420&h=420"
    local INVITE_IMG_ALT = "rbxassetid://101891633518497"
    local function inviteLink() return tostring(K.DISCORD_INVITE or "") end

    local function promoText()
        return T(
            "Kovyn HUB - o hub mais completo para The Strongest Battlegrounds (celular e PC): techs, assistentes, duelos com ranking e muito mais. Entra na comunidade: ",
            "Kovyn HUB - the most complete hub for The Strongest Battlegrounds (mobile and PC): techs, assists, ranked duels and much more. Join the community: ") .. inviteLink()
    end
    local function serverLink()
        local pid, jid = game.PlaceId, game.JobId
        if game.PrivateServerId and game.PrivateServerId ~= "" then return nil end
        if not jid or jid == "" then return nil end
        return string.format("roblox://experiences/start?placeId=%d&gameInstanceId=%s", pid, jid)
    end
    local function copyTo(txt, okPt, okEn)
        local ok = K.copyText(txt)
        K.notify("Discord", ok and T(okPt, okEn) or (T("Seu executor não tem área de transferência. Link: ", "Your executor has no clipboard. Link: ") .. inviteLink()), 5)
        return ok
    end
    local function joinDiscord()

        local joined = false
        pcall(function()
            local req = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
            if not req or K.IS_MOBILE then return end
            local code = inviteLink():match("[^/]+$")
            local r = req({Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
                Headers = {["Content-Type"] = "application/json", ["Origin"] = "https://discord.com"},
                Body = HS:JSONEncode({cmd = "INVITE_BROWSER", args = {code = code}, nonce = HS:GenerateGUID(false)})})
            if r and (r.StatusCode == 200 or r.Success) then joined = true end
        end)
        if joined then
            K.notify("Discord", T("Abrindo o convite no app do Discord.", "Opening the invite in the Discord app."), 4)
        else
            copyTo(inviteLink(), "Convite copiado. Cole no navegador ou no Discord.", "Invite copied. Paste it in your browser or Discord.")
        end
    end
    local function inviteFriends()
        local done = false
        pcall(function()
            local SS = game:GetService("SocialService")
            local me = Players.LocalPlayer
            if SS:CanSendGameInviteAsync(me) then SS:PromptGameInvite(me) done = true end
        end)
        if not done then
            local l = serverLink()
            if l then
                copyTo(l, "Link do servidor copiado. Mande para os amigos entrarem com você.", "Server link copied. Send it to friends so they can join you.")
            else
                K.notify("Discord", T("O convite do Roblox não abriu aqui. Use 'Copiar mensagem da comunidade'.", "Roblox invite did not open here. Use 'Copy community message'."), 5)
            end
        end
    end

    local inviteGui
    local function closeInviteCard() if inviteGui then pcall(function() inviteGui:Destroy() end) inviteGui = nil end end
    local function openInviteCard()
        closeInviteCard()
        local ok, err = pcall(function()
            local sg = Instance.new("ScreenGui")
            sg.Name = "KovynInvite" sg.ResetOnSpawn = false sg.DisplayOrder = 80 sg.IgnoreGuiInset = true
            pcall(function() sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
            sg.Parent = K.getGuiParent()
            inviteGui = sg
            local dim = Instance.new("TextButton")
            dim.Size = UDim2.fromScale(1, 1) dim.BackgroundColor3 = Color3.new(0, 0, 0) dim.BackgroundTransparency = 0.45
            dim.Text = "" dim.AutoButtonColor = false dim.Parent = sg
            dim.MouseButton1Click:Connect(closeInviteCard)
            local card = Instance.new("Frame")
            card.AnchorPoint = Vector2.new(0.5, 0.5) card.Position = UDim2.fromScale(0.5, 0.5)
            card.Size = UDim2.new(0, 340, 0, 400) card.BackgroundColor3 = Color3.fromRGB(14, 12, 26)
            card.ClipsDescendants = true card.Parent = sg
            local sc = Instance.new("UISizeConstraint") sc.MaxSize = Vector2.new(360, 420) sc.Parent = card
            local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(0, 18) cc.Parent = card
            local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(114, 137, 218) st.Thickness = 2 st.Parent = card
            local bg = Instance.new("ImageLabel")
            bg.Size = UDim2.new(1, 0, 0, 190) bg.BackgroundColor3 = Color3.fromRGB(40, 30, 90) bg.BorderSizePixel = 0
            bg.Image = INVITE_IMG bg.ScaleType = Enum.ScaleType.Crop bg.Parent = card
            local g = Instance.new("UIGradient")
            g.Color = ColorSequence.new(Color3.fromRGB(88, 101, 242), Color3.fromRGB(170, 60, 200))
            g.Rotation = 35 g.Parent = bg
            task.delay(2.5, function()

                pcall(function() if bg.Parent and not bg.IsLoaded then bg.Image = INVITE_IMG_ALT end end)
            end)
            local fade = Instance.new("Frame")
            fade.Size = UDim2.new(1, 0, 0, 80) fade.Position = UDim2.new(0, 0, 0, 110) fade.BorderSizePixel = 0
            fade.BackgroundColor3 = Color3.fromRGB(14, 12, 26) fade.Parent = card
            local fg = Instance.new("UIGradient")
            fg.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
            fg.Rotation = 90 fg.Parent = fade
            local function lbl(txt, y, h, size, col, bold)
                local l = Instance.new("TextLabel")
                l.BackgroundTransparency = 1 l.Position = UDim2.new(0, 18, 0, y) l.Size = UDim2.new(1, -36, 0, h)
                l.Text = txt l.TextSize = size l.TextColor3 = col l.TextWrapped = true
                l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
                l.TextXAlignment = Enum.TextXAlignment.Left l.Parent = card
                return l
            end
            lbl("Kovyn HUB", 150, 30, 26, Color3.fromRGB(255, 255, 255), true)
            lbl(T("Comunidade oficial: novidades, suporte, sugestões e keys.", "Official community: news, support, suggestions and keys."), 184, 40, 14, Color3.fromRGB(190, 190, 215), false)
            local link = lbl(inviteLink(), 226, 22, 15, Color3.fromRGB(125, 150, 255), true)
            local function btn(txt, y, col, fn)
                local b = Instance.new("TextButton")
                b.Position = UDim2.new(0, 18, 0, y) b.Size = UDim2.new(1, -36, 0, 38) b.BackgroundColor3 = col
                b.Text = txt b.TextSize = 15 b.Font = Enum.Font.GothamBold b.TextColor3 = Color3.new(1, 1, 1)
                b.AutoButtonColor = true b.Parent = card
                local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 10) c.Parent = b
                b.MouseButton1Click:Connect(function() pcall(fn) end)
                return b
            end
            btn(T("Entrar no Discord", "Join Discord"), 262, Color3.fromRGB(88, 101, 242), joinDiscord)
            btn(T("Convidar amigos para o jogo", "Invite friends to the game"), 306, Color3.fromRGB(60, 150, 110), inviteFriends)
            btn(T("Copiar mensagem da comunidade", "Copy community message"), 350, Color3.fromRGB(70, 60, 120), function()
                copyTo(promoText(), "Mensagem copiada. Cole onde quiser divulgar.", "Message copied. Paste it wherever you want to share.")
            end)
            local x = Instance.new("TextButton")
            x.AnchorPoint = Vector2.new(1, 0) x.Position = UDim2.new(1, -10, 0, 10) x.Size = UDim2.new(0, 30, 0, 30)
            x.BackgroundColor3 = Color3.fromRGB(0, 0, 0) x.BackgroundTransparency = 0.4 x.Text = "X" x.TextSize = 14
            x.Font = Enum.Font.GothamBold x.TextColor3 = Color3.new(1, 1, 1) x.Parent = card
            local xc = Instance.new("UICorner") xc.CornerRadius = UDim.new(1, 0) xc.Parent = x
            x.MouseButton1Click:Connect(closeInviteCard)
            card.Size = UDim2.new(0, 300, 0, 350) card.BackgroundTransparency = 1
            local TSv = K.Services.TweenService
            TSv:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 340, 0, 400), BackgroundTransparency = 0}):Play()
        end)
        if not ok then K.log("convite: " .. tostring(err)) end
    end

    local hero = DiscordTab:Section({Title = T("Entre na comunidade", "Join the community"), Opened = true})
    hero:Paragraph({
        Title = "Kovyn HUB  -  Discord",
        Desc = T("Novidades, suporte, sugestões, keys e duelos. Entre, tire dúvidas e chame os amigos.", "News, support, suggestions, keys and duels. Join, ask questions and bring your friends.") .. "\n" .. inviteLink(),
        Thumbnail = INVITE_IMG, ThumbnailSize = 150,
        Image = "message-circle",
        Buttons = {
            {Title = T("Entrar", "Join"), Icon = "log-in", Callback = joinDiscord},
            {Title = T("Copiar convite", "Copy invite"), Icon = "copy", Callback = function() copyTo(inviteLink(), "Convite copiado.", "Invite copied.") end},
        },
    })
    hero:Button({Title = T("Abrir cartão do convite", "Open invite card"), Icon = "panel-top", Callback = openInviteCard})

    local share = DiscordTab:Section({Title = T("Enviar para amigos e comunidade", "Send to friends and community"), Opened = false})
    share:Paragraph({Title = T("Como divulgar", "How to share"), Desc = T(
        "Convidar amigos abre o convite do Roblox (ou copia o link do seu servidor). A mensagem da comunidade já vem pronta com o convite do Discord.",
        "Invite friends opens the Roblox invite (or copies your server link). The community message comes ready with the Discord invite.")})
    share:Button({Title = T("Convidar amigos para o jogo", "Invite friends to the game"), Icon = "users", Callback = inviteFriends})
    share:Button({Title = T("Copiar link do meu servidor", "Copy my server link"), Icon = "link", Callback = function()
        local l = serverLink()
        if l then copyTo(l, "Link do servidor copiado.", "Server link copied.")
        else K.notify("Discord", T("Servidor privado ou sem id: não dá para gerar link direto.", "Private server or no id: cannot build a direct link."), 4) end
    end})
    share:Button({Title = T("Copiar mensagem da comunidade", "Copy community message"), Icon = "copy", Callback = function()
        copyTo(promoText(), "Mensagem copiada. Cole onde quiser divulgar.", "Message copied. Paste it wherever you want to share.")
    end})

    local ds = DiscordTab:Section({Title = T("Servidor ao vivo", "Live server"), Opened = false})
    local live = ds:Paragraph({Title = T("Membros", "Members"), Desc = T("Toque em Atualizar para ver quantos membros estão online.", "Tap Refresh to see how many members are online.")})
    local function refreshLive()
        task.spawn(function()
            local ok, data = pcall(function()
                return HS:JSONDecode(K.httpGet("https://discord.com/api/v9/invites/" .. inviteLink():match("[^/]+$") .. "?with_counts=true"))
            end)
            if ok and type(data) == "table" and data.approximate_member_count then
                setDesc(live, T("Membros: ", "Members: ") .. tostring(data.approximate_member_count) .. T("  ·  Online: ", "  ·  Online: ") .. tostring(data.approximate_presence_count or "?")
                    .. "\n" .. inviteLink())
            else
                setDesc(live, T("Não consegui consultar o Discord agora. Convite: ", "Could not reach Discord now. Invite: ") .. inviteLink())
            end
        end)
    end
    ds:Button({Title = T("Atualizar contagem", "Refresh count"), Icon = "refresh-cw", Callback = refreshLive})
    task.defer(refreshLive)

    local sup = DiscordTab:Section({Title = T("Suporte rápido", "Quick support"), Opened = false})
    sup:Paragraph({Title = T("Relatório de bug", "Bug report"), Desc = T(
        "Copia um resumo com versão, classe, plataforma, executor, modo, módulos que falharam e a lista de funções ligadas. Cole no canal de suporte.",
        "Copies a summary with version, class, platform, executor, mode, failed modules and the list of enabled features. Paste it in the support channel.")})
    local bugText = ""
    sup:Input({Title = T("O que aconteceu?", "What happened?"), Placeholder = T("ex.: Supa não cola no inimigo", "e.g. Supa does not stick to the enemy"), Callback = function(v) bugText = tostring(v or "") end})
    sup:Button({Title = T("Copiar relatório", "Copy report"), Icon = "bug", Callback = function()
        local exec = "?"
        pcall(function() exec = tostring(identifyexecutor()) end)
        local on = {}
        for k, v in pairs(CFG) do if v == true then on[#on + 1] = k end end
        table.sort(on)
        local failed = K.failedModules and #K.failedModules > 0 and table.concat(K.failedModules, ", ") or T("nenhum", "none")
        local txt = table.concat({
            "**Kovyn HUB " .. tostring(K.VERSION) .. " - " .. T("relatório", "report") .. "**",
            T("Problema: ", "Issue: ") .. (bugText ~= "" and bugText or "-"),
            T("Classe: ", "Class: ") .. tostring(K.getUIClass()) .. " | " .. tostring(K.PLATFORM) .. " | " .. tostring(MODE) .. " | " .. exec,
            T("Módulos com falha: ", "Failed modules: ") .. failed,
            T("Funções ligadas: ", "Enabled features: ") .. (#on > 0 and table.concat(on, ", ") or "-"),
            T("Recarga do dash: ", "Dash cooldown: ") .. tostring(CFG.DashCD),
        }, "\n")
        local ok = K.copyText(txt)
        K.notify("Discord", ok and T("Relatório copiado. Cole no suporte.", "Report copied. Paste it in support.") or T("Seu executor não tem área de transferência.", "Your executor has no clipboard."), 4)
    end})
    local sugText = ""
    sup:Input({Title = T("Sugestão de função", "Feature suggestion"), Placeholder = T("ex.: tech nova com dash lateral", "e.g. new tech with side dash"), Callback = function(v) sugText = tostring(v or "") end})
    sup:Button({Title = T("Copiar sugestão", "Copy suggestion"), Icon = "lightbulb", Callback = function()
        if sugText == "" then K.notify("Discord", T("Escreva a sugestão primeiro.", "Write the suggestion first."), 3) return end
        K.copyText("**" .. T("Sugestão para o Kovyn HUB ", "Suggestion for Kovyn HUB ") .. tostring(K.VERSION) .. "**\n" .. sugText)
        K.notify("Discord", T("Sugestão copiada. Cole no canal de sugestões.", "Suggestion copied. Paste it in the suggestions channel."), 4)
    end})

    local nw = DiscordTab:Section({Title = T("Novidades da V3", "What's new in V3"), Opened = false})
    nw:Paragraph({Title = "V3", Desc = T(
        "• Fantasma: invisível para os outros\n• Techs novos: Tech King, Twisted 4 giros, Solitude, Frog Jump\n• Lethal aceita mais animações\n• Infinite dash dispara na hora\n• Aba Diversão (fling, touch fling, shows)\n• Contador de mortes no ESP\n• Ajudante de tech, side dash curto, dash falso, de cabeça para baixo, atalhos do mapa e voltar onde morreu",
        "• Ghost: invisible to others\n• New techs: Tech King, Twisted 4-spin, Solitude, Frog Jump\n• Lethal accepts more animations\n• Infinite dash fires instantly\n• Fun tab (fling, touch fling, shows)\n• Death counter on ESP\n• Tech helper, short side dash, fake dash, upside down, map shortcuts and respawn where you died")})
    nw:Paragraph({Title = "V2.5", Desc = T(
        "• Aba Duelos (servidor privado, ranking, xadrez na espera)\n• Roda rápida, perfis e avisos animados\n• M1 Reset gruda a mira no oponente\n• Lixeira teleguiada\n• Side dash infinito e alcance do dash lateral\n• Anti-Kick com aviso na tela\n• Tela de carregamento com idioma e key",
        "• Duels tab (private server, ranking, chess while waiting)\n• Quick wheel, profiles and animated toasts\n• M1 Reset sticks the aim on the opponent\n• Homing trashcan\n• Infinite side dash and side dash range\n• Anti-Kick with on-screen alert\n• Loading screen with language and key")})
    nw:Paragraph({Title = "V2", Desc = T(
        "• Mini painel ao ligar cada tech\n• Checagem de dash antes de techs com dash\n• Techs giram só o personagem, sem Shift Lock\n• Gravar tech de verdade e desenhar tech\n• Radar, alerta de perigo e medidor de DPS\n• Auto block segura até o golpe acabar\n• Inglês completo",
        "• Mini panel when you enable each tech\n• Dash check before techs that dash\n• Techs turn only the character, no Shift Lock\n• Real tech recording and tech drawing\n• Radar, danger alerts and DPS meter\n• Auto block holds until the attack ends\n• Full English")})
    local rl = DiscordTab:Section({Title = T("Regras da comunidade", "Community rules"), Opened = false})
    rl:Paragraph({Title = T("Respeito", "Respect"), Desc = T("Sem spam, sem pedir key de graça, sem vazar o hub. Bugs e ideias vão nos canais certos.", "No spam, no begging for free keys, no leaking the hub. Bugs and ideas go in the right channels.")})
end

if K.getUIClass() == "FREE" then
    if MODE ~= "lite" then mods.preview.createPreviewTab(Window, WindUI) end
end

local function destroyUI()
    for _, h in ipairs(statusHandlers) do K.off("STATUS", h) end
    for _, h in ipairs(slotHandlers) do K.off("SLOT_CHANGED", h) end
    for _, h in ipairs(animHandlers) do K.off("ANIMS_CHANGED", h) end
    for _, h in ipairs(emoteHandlers) do K.off("EMOTES_CHANGED", h) end
    emoteHandlers = {}
    statusHandlers, slotHandlers, animHandlers = {}, {}, {}
    pcall(function() Window:Destroy() end)
    K.UILib = nil
    K.UI = nil
end

reloadUI = function()
    local src
    local ok = pcall(function() src = game:HttpGet(K.BASE_URL .. "ui.lua") end)
    if not ok or type(src) ~= "string" or #src == 0 then
        K.notify("Kovyn", "Falha ao baixar ui.lua para recarregar.", 5)
        return
    end
    destroyUI()
    task.defer(function()
        local fn, err = loadstring(src, "=ui")
        if fn then
            local okRun, runErr = pcall(fn)
            if not okRun then K.log("reload ui: " .. tostring(runErr)) end
        else
            K.log("reload ui: " .. tostring(err))
        end
    end)
end
K.reloadUI = reloadUI
K.UI = {destroy = destroyUI}

mods.preview.onRedeem = function()
    pcall(function() Window:SelectTab(mods.home.accTab) end)
    K.notify("Kovyn", "Abra a aba Conta e cole sua key.", 5)
end

if K.KEY_CLASS == "EXECUTOR" then
    local PrevTab = Window:Tab({Key = "preview", Title = "Class Preview", Icon = "palette"})
    local ps = PrevTab:Section({Title = T("Simular classe (só visual)", "Simulate class (visual only)"), Opened = true})
    ps:Paragraph({Title = T("Aviso", "Notice"), Desc = T("Muda apenas o que a UI mostra. Permissões reais continuam as da sua key.", "Only changes what the UI shows. Real permissions stay those of your key.")})
    local choice = K.getUIClass()
    ps:Dropdown({
        Title = T("Classe", "Class"), Values = {"FREE", "PREMIUM", "VIP", "ADMIN", "EXECUTOR"}, Value = choice,
        Callback = function(v) choice = v end,
    })
    ps:Button({Title = T("Aplicar", "Apply"), Icon = "check", Callback = function()
        if choice == "EXECUTOR" then
            pcall(writefile, K.SIMULATE_FILE, "")
            K.SIMULATED_CLASS = nil
        else
            pcall(writefile, K.SIMULATE_FILE, choice)
            K.SIMULATED_CLASS = choice
        end
        reloadUI()
    end})
    ps:Button({Title = T("Resetar", "Reset"), Icon = "undo", Callback = function()
        pcall(writefile, K.SIMULATE_FILE, "")
        K.SIMULATED_CLASS = nil
        reloadUI()
    end})
end

mods.home.calTab = CalTab.index
mods.home.accTab = AccTab.index
Window:OnClose(function()
    pcall(stopEverything)
    destroyUI()
end)
Window:SelectTab(Home.index)
