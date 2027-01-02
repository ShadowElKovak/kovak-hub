local GITHUB_USER = "ShadowElKovak"
local GITHUB_REPO = "kovak-hub"
local GITHUB_BRANCH = "main"

local BASE_URL = "https://raw.githubusercontent.com/" .. GITHUB_USER .. "/" .. GITHUB_REPO
    .. "/" .. GITHUB_BRANCH .. "/"
shared.KovakBaseUrl = BASE_URL

local MODULES = {
    "utils", "reach", "i18n", "combat", "movement", "techs", "techlib", "troll",
    "executor", "sukuna", "emotes", "extras", "power", "shield", "ultra", "arena", "swapset", "v1", "v25", "chess", "duel", "fun", "v3", "draw", "mix", "xmas", "event", "variant", "moves", "build", "autos", "utech", "arcade", "delta", "preview", "icons", "ink", "kui", "kfx", "keyui", "home", "legit", "premium", "gone", "skins", "plus", "ui",
}

local OPTIONAL = {reach = true, i18n = true, arena = true, swapset = true, v1 = true, v25 = true, chess = true, duel = true, fun = true, v3 = true, draw = true, mix = true, xmas = true, event = true, variant = true, moves = true, build = true, autos = true, utech = true, arcade = true, delta = true, icons = true, ink = true, legit = true, premium = true, gone = true, skins = true, kfx = true}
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
    gui.Name = "KovynLoaderError"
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
    title.Text = titleText or LT("Kovyn HUB: falha ao carregar módulos", "Kovyn HUB: failed to load modules")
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
        local function hex(h) return Color3.fromHex(h) end
        local PAPER, INK, MUTED = hex("#f7f6f0"), hex("#22263f"), hex("#6f7487")
        local VIOLET, RED, RULE = hex("#5a3fd0"), hex("#d6475a"), hex("#c3d4ee")
        local MARK, NOTE, BLUE, COVER = hex("#ffe25a"), hex("#fff0a3"), hex("#cfe8ff"), hex("#3b2c78")
        local TITLE, HAND, PEN = Enum.Font.PermanentMarker, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold
        local quad = Enum.EasingStyle.Quart

        local gui = Instance.new("ScreenGui")
        gui.Name = "KovynLoading"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 998
        gui.Parent = getGuiParent()

        local function box(parent, props, radius)
            local f = Instance.new(props.Class or "Frame")
            props.Class = nil
            f.BorderSizePixel = 0
            for k, v in pairs(props) do f[k] = v end
            f.Parent = parent
            if radius then Instance.new("UICorner", f).CornerRadius = radius == true and UDim.new(1, 0) or UDim.new(0, radius) end
            return f
        end
        local function words(parent, text, size, font, color, props)
            props.Class, props.BackgroundTransparency, props.Text = "TextLabel", 1, text
            props.TextSize, props.Font, props.TextColor3 = size, font, color
            return box(parent, props)
        end
        local function outline(o, color, thick)
            local st = Instance.new("UIStroke")
            st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            st.Color, st.Thickness = color, thick
            st.Parent = o
            return st
        end
        local function go(o, t, props, style, dir)
            TweenService:Create(o, TweenInfo.new(t, style or quad, dir or Enum.EasingDirection.Out), props):Play()
        end

        local dim = box(gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#15162a"), BackgroundTransparency = 1})
        
        local function fitScale(w, h)
            local cam = workspace.CurrentCamera
            local v = cam and cam.ViewportSize
            if not v or v.X < 10 then return 1 end
            return math.max(0.55, math.min(1, (v.X - 36) / w, (v.Y - 30) / h))
        end

        local book = box(gui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.75), Size = UDim2.fromOffset(340, 206),
            BackgroundTransparency = 1, Rotation = -4})
        local scale = box(book, {Class = "UIScale", Scale = fitScale(340, 206)})
        go(book, 0.55, {Position = UDim2.fromScale(0.5, 0.5), Rotation = 0}, Enum.EasingStyle.Back)
        box(book, {Size = UDim2.new(1, 14, 1, 14), Position = UDim2.fromOffset(-10, -6), BackgroundColor3 = COVER}, 10)
        local card = box(book, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPER}, 5)
        for i = 0, 5 do
            box(card, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromScale(0, 0.34 + i * 0.118), BackgroundColor3 = RULE, BackgroundTransparency = 0.35})
        end
        box(card, {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundColor3 = hex("#e8858d")})
        for i = 0, 5 do
            local y = 18 + i * 32
            box(book, {Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(10, y), BackgroundColor3 = COVER, ZIndex = 3}, true)
            box(book, {Size = UDim2.fromOffset(24, 5), Position = UDim2.fromOffset(-10, y + 2), BackgroundColor3 = hex("#aab0c4"), ZIndex = 4}, true)
        end

        words(card, "kovyn hub", 36, TITLE, INK, {Size = UDim2.new(1, -56, 0, 42), Position = UDim2.fromOffset(48, 16),
            TextXAlignment = Enum.TextXAlignment.Left, Rotation = -2})
        words(card, "V5.5", 17, PEN, RED, {Size = UDim2.fromOffset(50, 20), Position = UDim2.new(1, -62, 0, 14), Rotation = 7})
        box(card, {Size = UDim2.fromOffset(150, 3), Position = UDim2.fromOffset(50, 60), BackgroundColor3 = VIOLET, Rotation = -1}, true)

        local status = words(card, LT("Abrindo o caderno...", "Opening the notebook..."), 18, HAND, INK,
            {Size = UDim2.new(1, -60, 0, 22), Position = UDim2.fromOffset(46, 84), TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd})

        local back = box(card, {Size = UDim2.new(1, -74, 0, 18), Position = UDim2.fromOffset(46, 118), BackgroundTransparency = 1})
        box(back, {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -3), BackgroundColor3 = hex("#8f9bb8")}, true)
        local fill = box(back, {Size = UDim2.new(0, 0, 0, 13), Position = UDim2.fromOffset(0, 2), BackgroundColor3 = MARK}, 3)
        local pencil = box(back, {Size = UDim2.fromOffset(34, 9), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = hex("#f2b134"),
            Position = UDim2.fromOffset(0, 6), Rotation = -38, ZIndex = 3}, 2)
        box(pencil, {Size = UDim2.fromOffset(7, 9), Position = UDim2.new(1, -2, 0, 0), BackgroundColor3 = hex("#f28ca0"), ZIndex = 3}, 3)
        box(pencil, {Size = UDim2.fromOffset(6, 5), Position = UDim2.fromOffset(-4, 2), BackgroundColor3 = INK, ZIndex = 3}, 2)

        local pct = words(card, "0%", 16, PEN, VIOLET, {Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -88, 0, 138),
            TextXAlignment = Enum.TextXAlignment.Right})

        local tips = {
            {"anotação: ligue uma tech e jogue normal.", "note: turn a tech on and just play."},
            {"anotação: segure uma função para favoritar.", "note: hold a feature to favourite it."},
            {"anotação: a Delta responde suas dúvidas.", "note: Delta can answer your questions."},
            {"anotação: calibre o dash uma vez só.", "note: calibrate the dash once."},
        }
        local tipIndex = 1
        local tip = words(card, LT(tips[1][1], tips[1][2]), 15, HAND, MUTED, {Size = UDim2.new(1, -56, 0, 18), Position = UDim2.new(0, 46, 1, -30),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})

        local alive = true
        local displayed, target = 0, 0
        local conn = RunService.RenderStepped:Connect(function(dt)
            displayed = displayed + (target - displayed) * math.min(1, dt * 8)
            local p = math.clamp(displayed, 0, 1)
            fill.Size = UDim2.new(p, 0, 0, 13)
            pencil.Position = UDim2.new(p, math.sin(os.clock() * 14) * 2, 0, 8)
            pct.Text = math.floor(p * 100 + 0.5) .. "%"
        end)
        task.spawn(function()
            while alive do
                task.wait(2.4)
                if not alive then break end
                tipIndex = tipIndex % #tips + 1
                tip.Text = LT(tips[tipIndex][1], tips[tipIndex][2])
            end
        end)

        local obj = {}
        function obj.step(i, name)
            if not alive then return end
            status.Text = LT("Copiando ", "Copying ") .. tostring(name) .. "..."
            target = i / total
        end

        local function flagBR(parent)
            local f = box(parent, {Size = UDim2.fromOffset(74, 50), BackgroundColor3 = Color3.fromRGB(0, 151, 57)}, 4)
            box(f, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(32, 32),
                Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 205, 41)}, 3)
            local globe = box(f, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20),
                BackgroundColor3 = Color3.fromRGB(1, 33, 105)}, true)
            box(globe, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(19, 3),
                Rotation = 10, BackgroundColor3 = Color3.new(1, 1, 1)}, true)
            outline(f, INK, 2)
            return f
        end

        local function flagUS(parent)
            local f = box(parent, {Size = UDim2.fromOffset(74, 50), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true}, 4)
            for i = 0, 6, 2 do
                box(f, {Size = UDim2.new(1, 0, 1 / 7, 0), Position = UDim2.fromScale(0, i / 7), BackgroundColor3 = Color3.fromRGB(198, 40, 58)})
            end
            local canton = box(f, {Size = UDim2.fromOffset(34, 28), BackgroundColor3 = Color3.fromRGB(10, 49, 97)})
            for row = 0, 2 do
                for col = 0, 3 do
                    box(canton, {Position = UDim2.fromOffset(4 + col * 8, 5 + row * 8), Size = UDim2.fromOffset(3, 3),
                        BackgroundColor3 = Color3.new(1, 1, 1)}, true)
                end
            end
            outline(f, INK, 2)
            return f
        end

        function obj.askLang()
            local choice, skip = nil, false
            local selected = LLANG == "en" and "en" or "pt"
            for _, o in ipairs({status, back, pct, tip}) do o.Visible = false end
            go(book, 0.4, {Size = UDim2.fromOffset(440, 316)})
            go(scale, 0.45, {Scale = fitScale(440, 316)}, Enum.EasingStyle.Back)

            local pane = box(card, {BackgroundTransparency = 1, Size = UDim2.new(1, -44, 0, 232), Position = UDim2.fromOffset(40, 76)})
            local question = words(pane, "", 21, PEN, INK, {Size = UDim2.new(1, -8, 0, 26), Position = UDim2.fromOffset(6, 0),
                TextXAlignment = Enum.TextXAlignment.Left})

            local cards = {}
            local function option(code, x, tilt, paper, title, sub, drawFlag)
                local b = box(pane, {Class = "TextButton", Size = UDim2.fromOffset(170, 118), AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(x, 0, 0, 96), BackgroundColor3 = paper, Text = "", AutoButtonColor = false, Rotation = tilt}, 2)
                local sc = box(b, {Class = "UIScale", Scale = 0.8})
                box(b, {Size = UDim2.fromOffset(46, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0),
                    BackgroundColor3 = hex("#d9d2b8"), BackgroundTransparency = 0.25, Rotation = -tilt * 2})
                local flag = drawFlag(b)
                flag.AnchorPoint = Vector2.new(0.5, 0)
                flag.Position = UDim2.new(0.5, 0, 0, 16)
                words(b, title, 20, TITLE, INK, {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 72)})
                words(b, sub, 15, HAND, INK, {Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 96)})
                local ring = box(b, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 12, 1, 10),
                    BackgroundTransparency = 1, Rotation = tilt < 0 and 3 or -3}, 26)
                outline(ring, VIOLET, 3)
                local tick = words(b, "X", 30, TITLE, VIOLET, {Size = UDim2.fromOffset(30, 34), Position = UDim2.new(1, -28, 0, -8), Rotation = 8})
                cards[code] = {btn = b, scale = sc, ring = ring, tick = tick, tilt = tilt}
                return b
            end

            local row, mark, rowText, confirm, hint
            local function refresh()
                for code, c in pairs(cards) do
                    local on = code == selected
                    c.ring.Visible, c.tick.Visible = on, on
                    go(c.scale, 0.3, {Scale = on and 1.04 or 0.92}, Enum.EasingStyle.Back)
                    go(c.btn, 0.3, {Rotation = on and 0 or c.tilt})
                end
                local en = selected == "en"
                question.Text = en and "Which language do you want?" or "Em qual idioma você quer?"
                rowText.Text = en and "don't ask again" or "não perguntar de novo"
                confirm.Text = en and "Continue" or "Continuar"
                hint.Text = en and "keys 1 and 2 pick, Enter confirms" or "teclas 1 e 2 escolhem, Enter confirma"
            end

            row = box(pane, {Class = "TextButton", BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 174), Size = UDim2.fromOffset(200, 38),
                Text = "", AutoButtonColor = false})
            local square = box(row, {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(2, 9), BackgroundTransparency = 1, Rotation = -3}, 3)
            outline(square, INK, 2)
            mark = words(row, "X", 24, TITLE, VIOLET, {Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(-3, 4), Visible = false, Rotation = -6})
            rowText = words(row, "", 16, HAND, MUTED, {Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -32, 1, 0),
                TextXAlignment = Enum.TextXAlignment.Left})
            confirm = box(pane, {Class = "TextButton", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 172), Size = UDim2.fromOffset(150, 42),
                BackgroundColor3 = VIOLET, Font = PEN, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = true, Rotation = -1}, 8)
            hint = words(pane, "", 14, HAND, MUTED, {Size = UDim2.new(1, -8, 0, 16), Position = UDim2.fromOffset(6, 216),
                TextXAlignment = Enum.TextXAlignment.Left})

            option("pt", 0.25, -3, NOTE, "Português", "Brasil e Portugal", flagBR).MouseButton1Click:Connect(function() selected = "pt" refresh() end)
            option("en", 0.75, 3, BLUE, "English", "United States", flagUS).MouseButton1Click:Connect(function() selected = "en" refresh() end)
            local UIS = game:GetService("UserInputService")
            hint.Visible = UIS.KeyboardEnabled and true or false

            row.MouseButton1Click:Connect(function()
                skip = not skip
                mark.Visible = skip
            end)
            confirm.MouseButton1Click:Connect(function() choice = selected end)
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
            go(book, 0.35, {Size = UDim2.fromOffset(340, 206)})
            go(scale, 0.35, {Scale = fitScale(340, 206)})
            for _, o in ipairs({status, back, pct, tip}) do o.Visible = true end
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
                go(book, 0.45, {Position = UDim2.fromScale(0.5, -0.4), Rotation = 6}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                go(dim, 0.45, {BackgroundTransparency = 1})
                task.delay(0.5, function()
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
    showErrorGui(missingOptional, LT("Kovyn HUB abriu sem alguns módulos extras", "Kovyn HUB opened without some extra modules"), Color3.fromRGB(255, 200, 70))
end
