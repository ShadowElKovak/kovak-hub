local GITHUB_USER = "ShadowElKovak"
local GITHUB_REPO = "kovak-hub"
local GITHUB_BRANCH = "main"

local BASE_URL = "https://raw.githubusercontent.com/" .. GITHUB_USER .. "/" .. GITHUB_REPO
    .. "/" .. GITHUB_BRANCH .. "/"
shared.KovakBaseUrl = BASE_URL

local MODULES = {
    "utils", "reach", "i18n", "combat", "movement", "techs", "techlib", "troll",
    "executor", "sukuna", "emotes", "extras", "power", "shield", "ultra", "arena", "swapset", "v1", "v25", "chess", "duel", "fun", "v3", "draw", "mix", "xmas", "event", "variant", "moves", "build", "autos", "utech", "arcade", "delta", "preview", "icons", "kui", "keyui", "home", "legit", "ui",
}

local OPTIONAL = {reach = true, i18n = true, arena = true, swapset = true, v1 = true, v25 = true, chess = true, duel = true, fun = true, v3 = true, draw = true, mix = true, xmas = true, event = true, variant = true, moves = true, build = true, autos = true, utech = true, arcade = true, delta = true, icons = true, legit = true}
local MIRROR = "https://cdn.jsdelivr.net/gh/" .. GITHUB_USER .. "/" .. GITHUB_REPO .. "@" .. GITHUB_BRANCH .. "/"

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local function getGuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and hui then return hui end
    local okCore = pcall(function() return CoreGui.Name end)
    if okCore then return CoreGui end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function loaderLang()
    local lang
    pcall(function()
        if isfile and isfile("KovakHUB_Lang.txt") then
            local v = tostring(readfile("KovakHUB_Lang.txt")):lower()
            if v:find("en") then lang = "en" elseif v:find("pt") then lang = "pt" end
        end
    end)
    if not lang then
        pcall(function()
            local loc = tostring(game:GetService("LocalizationService").RobloxLocaleId):lower()
            lang = loc:sub(1, 2) == "pt" and "pt" or "en"
        end)
    end
    return lang or "pt"
end
local LLANG = loaderLang()
local function LT(pt, en) return LLANG == "en" and en or pt end

local function showErrorGui(failed, titleText, titleColor)
    local gui = Instance.new("ScreenGui")
    gui.Name = "KovakLoaderError"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.Parent = getGuiParent()

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(460, 40 + #failed * 36 + 52)
    frame.Position = UDim2.new(0.5, -230, 0.3, 0)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -16, 0, 32)
    title.Position = UDim2.fromOffset(8, 4)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextColor3 = titleColor or Color3.fromRGB(255, 80, 80)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = titleText or LT("Kovak HUB: falha ao carregar módulos", "Kovak HUB: failed to load modules")
    title.Parent = frame

    for i, f in ipairs(failed) do
        local row = Instance.new("TextLabel")
        row.Size = UDim2.new(1, -16, 0, 32)
        row.Position = UDim2.fromOffset(8, 36 + (i - 1) * 36)
        row.BackgroundTransparency = 1
        row.Font = Enum.Font.Gotham
        row.TextSize = 13
        row.TextColor3 = Color3.fromRGB(230, 230, 235)
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextWrapped = true
        row.Text = f.name .. ": " .. tostring(f.err):gsub("https?://[^%s]+", "[link]")
        row.Parent = frame
    end

    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(100, 30)
    close.Position = UDim2.new(1, -108, 1, -38)
    close.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 13
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Text = LT("Fechar", "Close")
    close.Parent = frame
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local retry = close:Clone()
    retry.Text = LT("Tentar de novo", "Retry")
    retry.Size = UDim2.fromOffset(130, 30)
    retry.Position = UDim2.new(1, -246, 1, -38)
    retry.BackgroundColor3 = Color3.fromRGB(34, 160, 105)
    retry.Parent = frame
    retry.MouseButton1Click:Connect(function()
        gui:Destroy()
        pcall(function() loadstring(game:HttpGet(shared.KovakBaseUrl .. "loader.lua?t=" .. tostring(os.time())))() end)
    end)
end

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local function createLoadingScreen(total)
    local ok, api = pcall(function()
        local VIOLET, MINT = Color3.fromRGB(214, 48, 62), Color3.fromRGB(34, 190, 116)
        local gui = Instance.new("ScreenGui")
        gui.Name = "KovakLoading"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 998
        gui.Parent = getGuiParent()

        local dim = Instance.new("Frame")
        dim.Size = UDim2.fromScale(1, 1)
        dim.BackgroundColor3 = Color3.fromRGB(6, 14, 20)
        dim.BackgroundTransparency = 1
        dim.BorderSizePixel = 0
        dim.ClipsDescendants = true
        dim.Parent = gui
        TweenService:Create(dim, TweenInfo.new(0.5), {BackgroundTransparency = 0.12}):Play()

        local rnd = Random.new()
        local parts = {}
        for i = 1, 38 do
            local d = Instance.new("Frame")
            local sz = rnd:NextInteger(2, 6)
            d.Size = UDim2.fromOffset(sz, sz)
            d.Position = UDim2.fromScale(rnd:NextNumber(), rnd:NextNumber())
            d.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
            d.BackgroundTransparency = rnd:NextNumber(0.35, 0.85)
            d.BorderSizePixel = 0
            d.Parent = dim
            Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
            parts[i] = {f = d, vx = rnd:NextNumber(-0.01, 0.01), vy = rnd:NextNumber(0.03, 0.11), x = d.Position.X.Scale, y = d.Position.Y.Scale}
        end

        local card = Instance.new("Frame")
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Position = UDim2.fromScale(0.5, 0.5)
        card.Size = UDim2.fromOffset(340, 190)
        card.BackgroundColor3 = Color3.fromRGB(14, 28, 34)
        card.BackgroundTransparency = 0.05
        card.BorderSizePixel = 0
        card.Parent = gui
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)
        local stroke = Instance.new("UIStroke", card)
        stroke.Thickness = 2.5
        stroke.Color = Color3.new(1, 1, 1)
        local sg = Instance.new("UIGradient", stroke)
        sg.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, VIOLET), ColorSequenceKeypoint.new(0.35, MINT),
            ColorSequenceKeypoint.new(0.7, VIOLET), ColorSequenceKeypoint.new(1, MINT),
        })
        for i, c in ipairs({Color3.fromRGB(255, 95, 87), Color3.fromRGB(254, 188, 46), Color3.fromRGB(40, 200, 64)}) do
            local d = Instance.new("Frame")
            d.Size = UDim2.fromOffset(11, 11)
            d.Position = UDim2.fromOffset(14 + (i - 1) * 18, 12)
            d.BackgroundColor3 = c
            d.BorderSizePixel = 0
            d.Parent = card
            Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
        end
        local scale = Instance.new("UIScale", card)
        scale.Scale = 0.5
        TweenService:Create(scale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

        local function ring(size, thick, speed)
            local r = Instance.new("Frame")
            r.AnchorPoint = Vector2.new(0.5, 0.5)
            r.Position = UDim2.new(0.5, 0, 0, 52)
            r.Size = UDim2.fromOffset(size, size)
            r.BackgroundTransparency = 1
            r.Parent = card
            Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)
            local st = Instance.new("UIStroke", r)
            st.Thickness = thick
            st.Color = Color3.new(1, 1, 1)
            local g = Instance.new("UIGradient", st)
            g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, VIOLET), ColorSequenceKeypoint.new(1, MINT)})
            g.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0.2)})
            return {g = g, speed = speed}
        end
        local rings = {ring(70, 3, 220), ring(54, 2, -300)}

        local word = "KOVAK"
        local letters = {}
        local lw = 30
        for i = 1, #word do
            local l = Instance.new("TextLabel")
            l.Size = UDim2.fromOffset(lw, 40)
            l.AnchorPoint = Vector2.new(0.5, 0.5)
            l.Position = UDim2.new(0.5, (i - (#word + 1) / 2) * (lw + 2), 0, 52)
            l.BackgroundTransparency = 1
            l.Font = Enum.Font.GothamBlack
            l.TextSize = 34
            l.Text = word:sub(i, i)
            l.TextColor3 = Color3.new(1, 1, 1)
            l.TextTransparency = 1
            l.Parent = card
            local lg = Instance.new("UIGradient", l)
            lg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 214)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 212, 121))})
            lg.Rotation = 90
            letters[i] = l
            task.delay(0.12 * i, function()
                TweenService:Create(l, TweenInfo.new(0.35, Enum.EasingStyle.Back), {TextTransparency = 0, Position = UDim2.new(0.5, (i - (#word + 1) / 2) * (lw + 2), 0, 52)}):Play()
            end)
            l.Position = l.Position + UDim2.fromOffset(0, -18)
        end
        local badge = Instance.new("TextLabel")
        badge.Size = UDim2.fromOffset(74, 18)
        badge.AnchorPoint = Vector2.new(0.5, 0)
        badge.Position = UDim2.new(0.5, 0, 0, 82)
        badge.BackgroundColor3 = VIOLET
        badge.BackgroundTransparency = 0.15
        badge.Font = Enum.Font.GothamBold
        badge.TextSize = 11
        badge.TextColor3 = Color3.new(1, 1, 1)
        badge.Text = "HUB  V3"
        badge.Parent = card
        Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(1, -24, 0, 16)
        status.Position = UDim2.fromOffset(12, 112)
        status.BackgroundTransparency = 1
        status.Font = Enum.Font.GothamMedium
        status.TextSize = 12
        status.TextColor3 = Color3.fromRGB(190, 184, 220)
        status.Text = LT("Iniciando...", "Starting...")
        status.Parent = card

        local back = Instance.new("Frame")
        back.Size = UDim2.new(1, -44, 0, 10)
        back.Position = UDim2.fromOffset(22, 136)
        back.BackgroundColor3 = Color3.fromRGB(28, 48, 56)
        back.BorderSizePixel = 0
        back.ClipsDescendants = true
        back.Parent = card
        Instance.new("UICorner", back).CornerRadius = UDim.new(1, 0)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(0, 1)
        fill.BackgroundColor3 = Color3.new(1, 1, 1)
        fill.BorderSizePixel = 0
        fill.Parent = back
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
        local fg = Instance.new("UIGradient", fill)
        fg.Color = ColorSequence.new(VIOLET, MINT)
        local shine = Instance.new("Frame")
        shine.Size = UDim2.fromOffset(40, 10)
        shine.BackgroundColor3 = Color3.new(1, 1, 1)
        shine.BackgroundTransparency = 0.7
        shine.BorderSizePixel = 0
        shine.Parent = back

        local pct = Instance.new("TextLabel")
        pct.Size = UDim2.new(1, 0, 0, 14)
        pct.Position = UDim2.fromOffset(0, 152)
        pct.BackgroundTransparency = 1
        pct.Font = Enum.Font.GothamBold
        pct.TextSize = 11
        pct.TextColor3 = Color3.fromRGB(150, 144, 190)
        pct.Text = "0%"
        pct.Parent = card

        local tips = {
            {"Dica: ligue uma tech para abrir o mini painel.", "Tip: enable a tech to open its mini panel."},
            {"Dica: 'Gravar tech' copia a sua tech de verdade.", "Tip: 'Record tech' copies your real tech."},
            {"Dica: peça ajuda para a Delta.", "Tip: ask Delta for help."},
            {"Dica: calibre o dash para as techs não falharem.", "Tip: calibrate the dash so techs never misfire."},
        }
        local tipIndex = 1
        local tip = Instance.new("TextLabel")
        tip.Size = UDim2.new(1, -20, 0, 14)
        tip.Position = UDim2.new(0, 10, 1, -20)
        tip.BackgroundTransparency = 1
        tip.Font = Enum.Font.Gotham
        tip.TextSize = 10
        tip.TextColor3 = Color3.fromRGB(125, 118, 165)
        tip.Text = LT(tips[1][1], tips[1][2])
        tip.Parent = card

        local alive = true
        local displayed = 0
        local target = 0
        local conn = RunService.RenderStepped:Connect(function(dt)
            local t = os.clock()
            sg.Rotation = (t * 140) % 360
            for _, r in ipairs(rings) do r.g.Rotation = (t * r.speed) % 360 end
            fg.Offset = Vector2.new(math.sin(t * 3) * 0.2, 0)
            displayed = displayed + (target - displayed) * math.min(1, dt * 8)
            fill.Size = UDim2.fromScale(math.clamp(displayed, 0, 1), 1)
            pct.Text = math.floor(displayed * 100 + 0.5) .. "%"
            local bw = back.AbsoluteSize.X
            shine.Position = UDim2.fromOffset(((t * 0.9) % 1.4 - 0.2) * bw, 0)
            for _, p in ipairs(parts) do
                p.x = p.x + p.vx * dt
                p.y = p.y + p.vy * dt
                if p.y > 1.05 then p.y = -0.05 p.x = rnd:NextNumber() end
                p.f.Position = UDim2.fromScale(p.x % 1, p.y)
            end
            badge.BackgroundTransparency = 0.15 + math.sin(t * 4) * 0.12
        end)
        task.spawn(function()
            while alive do
                task.wait(1.8)
                if not alive then break end
                tipIndex = tipIndex % #tips + 1
                tip.Text = LT(tips[tipIndex][1], tips[tipIndex][2])
            end
        end)

        local obj = {}
        function obj.step(i, name)
            if not alive then return end
            status.Text = LT("Carregando ", "Loading ") .. tostring(name) .. "..."
            target = i / total
        end

        local function fitScale(w, h)
            local cam = workspace.CurrentCamera
            local v = cam and cam.ViewportSize
            if not v or v.X < 10 then return 1 end
            return math.max(0.55, math.min(1, (v.X - 24) / w, (v.Y - 24) / h))
        end

        local function box(parent, props, radius)
            local f = Instance.new(props.Class or "Frame")
            props.Class = nil
            f.BorderSizePixel = 0
            for k, v in pairs(props) do f[k] = v end
            f.Parent = parent
            if radius then Instance.new("UICorner", f).CornerRadius = radius == true and UDim.new(1, 0) or UDim.new(0, radius) end
            return f
        end

        local function flagBR(parent)
            local f = box(parent, {Size = UDim2.fromOffset(78, 52), BackgroundColor3 = Color3.fromRGB(0, 151, 57)}, 9)
            box(f, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34),
                Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 205, 41)}, 3)
            local globe = box(f, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22),
                BackgroundColor3 = Color3.fromRGB(1, 33, 105)}, true)
            box(globe, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(21, 3),
                Rotation = 10, BackgroundColor3 = Color3.new(1, 1, 1)}, true)
            return f
        end

        local function flagUS(parent)
            local f = box(parent, {Size = UDim2.fromOffset(78, 52), BackgroundColor3 = Color3.new(1, 1, 1)}, 9)
            local keys = {}
            for i = 0, 6 do
                local c = i % 2 == 0 and Color3.fromRGB(198, 40, 58) or Color3.fromRGB(245, 245, 248)
                keys[#keys + 1] = ColorSequenceKeypoint.new(i == 0 and 0 or i / 7 + 0.001, c)
                keys[#keys + 1] = ColorSequenceKeypoint.new(i == 6 and 1 or (i + 1) / 7, c)
            end
            local g = Instance.new("UIGradient", f)
            g.Color = ColorSequence.new(keys)
            g.Rotation = 90
            local canton = box(f, {Size = UDim2.fromOffset(36, 30), BackgroundColor3 = Color3.fromRGB(10, 49, 97)}, 7)
            for row = 0, 2 do
                for col = 0, 3 do
                    box(canton, {Position = UDim2.fromOffset(5 + col * 8, 6 + row * 8), Size = UDim2.fromOffset(3, 3),
                        BackgroundColor3 = Color3.new(1, 1, 1)}, true)
                end
            end
            return f
        end

        function obj.askLang()
            local choice, skip = nil, false
            local selected = LLANG == "en" and "en" or "pt"
            for _, o in ipairs({status, back, pct, tip, shine}) do o.Visible = false end
            local quad = Enum.EasingStyle.Quart
            TweenService:Create(card, TweenInfo.new(0.4, quad), {Size = UDim2.fromOffset(460, 326)}):Play()
            TweenService:Create(scale, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Scale = fitScale(460, 326)}):Play()

            local pane = box(card, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 224), Position = UDim2.fromOffset(0, 100)})
            local question = box(pane, {Class = "TextLabel", BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 0),
                Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.fromRGB(246, 250, 248), Text = ""})

            local cards = {}
            local function option(code, x, title, sub, drawFlag)
                local b = box(pane, {Class = "TextButton", Size = UDim2.fromOffset(198, 112), AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromOffset(x, 92), BackgroundColor3 = Color3.fromRGB(20, 38, 46), Text = "", AutoButtonColor = false}, 14)
                local st = Instance.new("UIStroke", b)
                st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                st.Color = MINT
                st.Thickness = 2
                st.Transparency = 0.85
                local sc = Instance.new("UIScale", b)
                sc.Scale = 0.7
                local flag = drawFlag(b)
                flag.AnchorPoint = Vector2.new(0.5, 0)
                flag.Position = UDim2.new(0.5, 0, 0, 13)
                box(b, {Class = "TextLabel", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 72),
                    Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), Text = title})
                box(b, {Class = "TextLabel", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 91),
                    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(143, 167, 156), Text = sub})
                local badge2 = box(b, {Class = "TextLabel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0, 16),
                    Size = UDim2.fromOffset(20, 20), BackgroundColor3 = MINT, Font = Enum.Font.GothamBlack, TextSize = 13,
                    TextColor3 = Color3.new(1, 1, 1), Text = "✓", Visible = false}, true)
                cards[code] = {btn = b, stroke = st, scale = sc, badge = badge2}
                return b
            end

            local row, track, knob, rowText, go, hint
            local function refresh()
                for code, c in pairs(cards) do
                    local on = code == selected
                    TweenService:Create(c.stroke, TweenInfo.new(0.2), {Transparency = on and 0 or 0.85}):Play()
                    TweenService:Create(c.btn, TweenInfo.new(0.2), {BackgroundColor3 = on and Color3.fromRGB(27, 58, 56) or Color3.fromRGB(20, 38, 46)}):Play()
                    TweenService:Create(c.scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Scale = on and 1.04 or 0.95}):Play()
                    c.badge.Visible = on
                end
                local en = selected == "en"
                question.Text = en and "Choose your language" or "Escolha seu idioma"
                rowText.Text = en and "Don't ask again" or "Não perguntar de novo"
                go.Text = en and "Continue  ›" or "Continuar  ›"
                hint.Text = en and "Keyboard: 1 / 2 to pick, Enter to continue" or "Teclado: 1 / 2 para escolher, Enter para continuar"
            end

            row = box(pane, {Class = "TextButton", BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 164), Size = UDim2.fromOffset(200, 40), Text = "", AutoButtonColor = false})
            track = box(row, {Size = UDim2.fromOffset(38, 22), Position = UDim2.fromOffset(0, 9), BackgroundColor3 = Color3.fromRGB(46, 66, 74)}, true)
            knob = box(track, {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1)}, true)
            rowText = box(row, {Class = "TextLabel", BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -46, 1, 0),
                Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(190, 208, 200), Text = ""})
            go = box(pane, {Class = "TextButton", Position = UDim2.fromOffset(250, 164), Size = UDim2.fromOffset(186, 40), BackgroundColor3 = Color3.new(1, 1, 1),
                Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = true}, 12)
            local gg = Instance.new("UIGradient", go)
            gg.Color = ColorSequence.new(VIOLET, Color3.fromRGB(232, 92, 70))
            hint = box(pane, {Class = "TextLabel", BackgroundTransparency = 1, Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 208),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(105, 130, 122), Text = ""})

            option("pt", 123, "Português", "Brasil e Portugal", flagBR).MouseButton1Click:Connect(function() selected = "pt" refresh() end)
            option("en", 337, "English", "United States", flagUS).MouseButton1Click:Connect(function() selected = "en" refresh() end)
            local UIS = game:GetService("UserInputService")
            hint.Visible = UIS.KeyboardEnabled and true or false

            row.MouseButton1Click:Connect(function()
                skip = not skip
                TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Position = UDim2.fromOffset(skip and 18 or 2, 2)}):Play()
                TweenService:Create(track, TweenInfo.new(0.2), {BackgroundColor3 = skip and MINT or Color3.fromRGB(46, 66, 74)}):Play()
            end)
            go.MouseButton1Click:Connect(function() choice = selected end)
            local keys = UIS.InputBegan:Connect(function(input)
                local k = input.KeyCode
                if k == Enum.KeyCode.One or k == Enum.KeyCode.Left then
                    selected = "pt" refresh()
                elseif k == Enum.KeyCode.Two or k == Enum.KeyCode.Right then
                    selected = "en" refresh()
                elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter then
                    choice = selected
                end
            end)
            refresh()

            while not choice and alive do task.wait(0.05) end
            keys:Disconnect()
            pane:Destroy()
            TweenService:Create(card, TweenInfo.new(0.35, quad), {Size = UDim2.fromOffset(340, 190)}):Play()
            TweenService:Create(scale, TweenInfo.new(0.35, quad), {Scale = fitScale(340, 190)}):Play()
            for _, o in ipairs({status, back, pct, tip, shine}) do o.Visible = true end
            local chosen = choice or selected
            tip.Text = chosen == "en" and tips[tipIndex][2] or tips[tipIndex][1]
            status.Text = chosen == "en" and "Loading..." or "Carregando..."
            return chosen, skip
        end

        function obj.pause() if alive then gui.Enabled = false end end
        function obj.resume() if alive then gui.Enabled = true end end
        function obj.say(text) if alive then status.Text = text end end
        function obj.done(text)
            if not alive then return end
            gui.Enabled = true
            alive = false
            target = 1
            status.Text = text or LT("Pronto!", "Ready!")
            task.delay(0.6, function()

                local burst = Instance.new("Frame")
                burst.AnchorPoint = Vector2.new(0.5, 0.5)
                burst.Position = UDim2.fromScale(0.5, 0.5)
                burst.Size = UDim2.fromOffset(60, 60)
                burst.BackgroundTransparency = 1
                burst.Parent = gui
                Instance.new("UICorner", burst).CornerRadius = UDim.new(1, 0)
                local bs = Instance.new("UIStroke", burst)
                bs.Thickness = 4
                bs.Color = MINT
                TweenService:Create(burst, TweenInfo.new(0.6, Enum.EasingStyle.Quad), {Size = UDim2.fromOffset(900, 900)}):Play()
                TweenService:Create(bs, TweenInfo.new(0.6), {Transparency = 1}):Play()
                TweenService:Create(scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0.05}):Play()
                TweenService:Create(dim, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
                task.delay(0.65, function()
                    conn:Disconnect()
                    gui:Destroy()
                end)
            end)
        end
        return obj
    end)
    if ok then return api end
    return {step = function() end, done = function() end, askLang = function() return LLANG, false end, pause = function() end, resume = function() end, say = function() end}
end

local function probeExecutor()
    local name, ver = "desconhecido", ""
    pcall(function()
        local n, v = identifyexecutor()
        name, ver = tostring(n or name), tostring(v or "")
    end)
    local function fn(v) return type(v) == "function" end
    local net = fn(request) or fn(http_request) or (type(syn) == "table" and fn(syn.request)) or (type(http) == "table" and fn(http.request))
    local checks = {
        {22, "Calibrar e gravar", "Calibrate and record", fn(hookmetamethod) and fn(getnamecallmethod)},
        {18, "Salvar arquivos", "Save files", fn(writefile) and fn(readfile) and fn(isfile)},
        {12, "Ambiente global", "Global environment", fn(getgenv)},
        {12, "Rede extra", "Extra network", net},
        {10, "Ícones do menu", "Menu icons", fn(getcustomasset) or fn(getsynasset)},
        {10, "Interface protegida", "Protected interface", fn(gethui)},
        {8, "Copiar texto", "Copy text", fn(setclipboard) or fn(toclipboard) or fn(set_clipboard)},
        {4, "Trocar de servidor", "Server hop", fn(queue_on_teleport) or fn(queueonteleport)},
        {4, "Filtros extras", "Extra filters", fn(hookfunction)},
    }
    local score, out = 0, {}
    for i, c in ipairs(checks) do
        local ok = c[4] and true or false
        if ok then score = score + c[1] end
        out[i] = {label = LT(c[2], c[3]), pt = c[2], en = c[3], ok = ok}
    end
    local essential = fn(loadstring) and pcall(function() return game.HttpGet end)
    return {name = name, version = ver, score = score, checks = out, ok = essential and score >= 30}
end

local compat = probeExecutor()
shared.KovakCompat = compat
if not compat.ok then
    local msg = LT("executor não compatível, tente outro executor", "incompatible executor, try another executor")
    pcall(function() Players.LocalPlayer:Kick(msg) end)
    return
end

local loaded = {}
local failed = {}
local missingOptional = {}

local function validBody(r)
    return type(r) == "string" and #r > 0 and not r:match("^%s*404") and not r:match("^%s*<!DOCTYPE")
end

local function rawGet(url)
    local ok, r = pcall(function() return game:HttpGet(url) end)
    if ok and validBody(r) then return r end
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if req then
        local ok2, r2 = pcall(req, {Url = url, Method = "GET"})
        if ok2 and type(r2) == "table" and validBody(r2.Body) and (r2.StatusCode == nil or r2.StatusCode == 200) then return r2.Body end
    end
    return nil
end

local function race(urls, timeout, accept)
    local result, pending, nextUrl, lastStart = nil, 0, 1, 0
    local t0 = tick()
    local function start()
        local url = urls[nextUrl]
        nextUrl = nextUrl + 1
        lastStart = tick()
        pending = pending + 1
        task.spawn(function()
            local r = rawGet(url)
            if r and result == nil then
                if accept then
                    if accept(r) then result = r end
                else
                    result = r
                end
            end
            pending = pending - 1
        end)
    end
    start()
    while result == nil and tick() - t0 < timeout do
        if urls[nextUrl] and (pending == 0 or tick() - lastStart > 3.5) then start() end
        if pending == 0 and not urls[nextUrl] then break end
        task.wait(0.05)
    end
    return result
end

local function fetch(name)
    local src = race({
        BASE_URL .. name .. ".lua?t=" .. tostring(os.time()),
        MIRROR .. name .. ".lua",
        BASE_URL .. name .. ".lua",
    }, 14)
    if src then return src, nil end
    return nil, LT("sem resposta", "no response")
end

local loadScreen = createLoadingScreen(#MODULES)

local srcs, errs = {}, {}
local CACHE = "KovakHUB_cache_bundle.txt"
local SEP = "\n--@@KOVAK:"

local function unpackBundle(text, version)
    if type(text) ~= "string" or text:sub(1, 11) ~= "--@@VERSION" then return nil end
    local ver = text:match("^%-%-@@VERSION (%S+)")
    if not ver or (version and ver ~= version) then return nil end
    if not text:find("\n--@@END--", math.max(1, #text - 20), true) then return nil end
    local out, count = {}, 0
    local pos = text:find(SEP, 1, true)
    while pos do
        local lineEnd = text:find("\n", pos + #SEP, true)
        if not lineEnd then break end
        local name = (text:sub(pos + #SEP, lineEnd - 1):gsub("\r", ""))
        local nextPos = text:find(SEP, lineEnd, true)
        local stop = nextPos or text:find("\n--@@END--", lineEnd, true)
        if not stop then break end
        out[name] = text:sub(lineEnd + 1, stop - 1)
        count = count + 1
        pos = nextPos
    end
    return count > 0 and out or nil
end

local function downloadEach(list)
    local nextIdx = 1
    for _ = 1, 8 do
        task.spawn(function()
            while true do
                local idx = nextIdx
                nextIdx = nextIdx + 1
                local name = list[idx]
                if not name then return end
                local src, err = fetch(name)
                srcs[name] = src or false
                errs[name] = err
            end
        end)
    end
end

local stage = {"Verificando versão", "Checking version"}
task.spawn(function()
    local cached
    pcall(function()
        if isfile and isfile(CACHE) then cached = readfile(CACHE) end
    end)
    local versionText = race({
        BASE_URL .. "version.txt?t=" .. tostring(os.time()),
        MIRROR .. "version.txt",
    }, 9, function(r) return #r < 64 end)
    local version = versionText and versionText:match("^%s*([%w%.%-_]+)%s*$")
    local pack = cached and unpackBundle(cached, version)
    if not pack and version then
        stage = {"Baixando o hub", "Downloading the hub"}
        race({
            BASE_URL .. "kovak.bundle.lua?v=" .. version,
            MIRROR .. "kovak.bundle.lua",
        }, 28, function(r)
            local p = unpackBundle(r, version)
            if not p then return false end
            pack = p
            if writefile then pcall(writefile, CACHE, r) end
            return true
        end)
    end
    if not pack and cached then pack = unpackBundle(cached, nil) end

    local missing = {}
    for _, name in ipairs(MODULES) do
        if pack and pack[name] then srcs[name] = pack[name] else missing[#missing + 1] = name end
    end
    if #missing > 0 then
        stage = {"Baixando arquivo por arquivo", "Downloading file by file"}
        downloadEach(missing)
    end
end)

do
    local saved, skipAsk
    pcall(function() saved = isfile and isfile("KovakHUB_Lang.txt") and tostring(readfile("KovakHUB_Lang.txt")) or nil end)
    pcall(function() skipAsk = isfile and isfile("KovakHUB_LangSkip.txt") end)
    if saved ~= "en" and saved ~= "pt" then saved = nil end
    if skipAsk and saved then
        LLANG = saved
    else
        local lang, skip = loadScreen.askLang()
        LLANG = lang
        if writefile then
            pcall(writefile, "KovakHUB_Lang.txt", lang)
            if skip then pcall(writefile, "KovakHUB_LangSkip.txt", "1") end
        end
    end
    shared.KovakLang = LLANG
    for _, c in ipairs(compat.checks) do c.label = LT(c.pt, c.en) end
end

local function finishLoad()
    if shared.KovakLoadFinished then return end
    shared.KovakLoadFinished = true
    loadScreen.done(#failed > 0 and LT("Alguns módulos falharam", "Some modules failed") or LT("Pronto!", "Ready!"))
end
shared.KovakLoadFinished = nil

shared.KovakLoadResume = function()
    loadScreen.resume()
    loadScreen.say(LT("Montando a interface...", "Building the interface..."))
    task.delay(20, finishLoad)
end
shared.KovakLoadHide = function() loadScreen.pause() end

local startedAt = tick()
local DEADLINE = startedAt + 75

for idx, name in ipairs(MODULES) do
    loadScreen.step(idx, name)
    local lastSay = 0
    while srcs[name] == nil and tick() < DEADLINE do
        if tick() - lastSay > 0.4 then
            lastSay = tick()
            loadScreen.say(LT(stage[1], stage[2]) .. "... " .. tostring(math.floor(tick() - startedAt)) .. "s")
        end
        task.wait(0.05)
    end
    local src, err = srcs[name] or nil, errs[name]
    if not src then
        if OPTIONAL[name] then
            table.insert(missingOptional, {name = name .. ".lua", err = LT("não baixou (confira se está no GitHub)", "not downloaded (check it is on GitHub)")})
        else
            table.insert(failed, {name = name, err = LT("não baixou: ", "not downloaded: ") .. tostring(err or LT("tempo esgotado", "timed out"))})
        end
    else
        local fn, compileErr = loadstring(src, "=" .. name)
        if not fn then
            table.insert(failed, {name = name, err = "loadstring: " .. tostring(compileErr)})
        else
            if name == "ui" then
                loaded[name] = true
                loadScreen.say(LT("Montando a interface...", "Building the interface..."))
                task.wait()
                local okUi, errUi = pcall(fn)
                if not okUi then table.insert(failed, {name = "ui", err = LT("execução: ", "execution: ") .. tostring(errUi)}) end
                finishLoad()
            else
                local okRun, result = pcall(fn)
                if okRun then
                    loaded[name] = result
                else
                    table.insert(OPTIONAL[name] and missingOptional or failed, {name = name, err = LT("execução: ", "execution: ") .. tostring(result)})
                end
                if idx % 3 == 0 then task.wait() end
            end
        end
    end

    if name == "utils" and not loaded.utils then break end
end

if not loaded.ui then finishLoad() end

if shared.Kovak then
    shared.Kovak.modules = loaded
    local names = {}
    for _, f in ipairs(failed) do names[#names + 1] = f.name end
    for _, f in ipairs(missingOptional) do names[#names + 1] = f.name end
    shared.Kovak.failedModules = names
end

if #failed > 0 then
    showErrorGui(failed)
elseif #missingOptional > 0 then
    showErrorGui(missingOptional, LT("Kovak HUB abriu sem alguns módulos extras", "Kovak HUB opened without some extra modules"), Color3.fromRGB(255, 200, 70))
end
