local K = shared.Kovak
local S = {}
K.mods.keyui = S

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

local function hex(h) return Color3.fromHex(h) end

function S.compat()
    local c = shared.KovakCompat
    if type(c) == "table" then return c end
    local name = "?"
    pcall(function() name = tostring(identifyexecutor()) end)
    return {name = name, version = "", score = 0, checks = {}, ok = true}
end

function S.gameInfo(onName)
    local icon = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
    task.spawn(function()
        local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
        local name = ok and type(info) == "table" and tostring(info.Name) or nil
        onName(name, name ~= nil and name:find("Strongest Battlegrounds", 1, true) ~= nil)
    end)
    return icon
end

function S.ask(T)
    local ui = K.mods.kui
    local make, corner, stroke, label, tween = ui.make, ui.corner, ui.stroke, ui.label, ui.tween
    local me = Players.LocalPlayer
    local compat = S.compat()
    local result, finished = nil, false
    local INK, TITLE, HAND, PEN = hex("#22263f"), Enum.Font.PermanentMarker, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold

    local gui = ui.screen("KovynKey", 1000)
    local dim = make("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#15162a"), BackgroundTransparency = 1})

    local vx, vy = ui.viewport()
    local tall = vy > vx
    local W, H = 600, 356
    if tall then W, H = 344, 596 end
    local fit = math.max(0.45, math.min(1.15, (vx - 48) / W, (vy - 40) / H))

    local root = make("Frame", dim, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1, Rotation = -3})
    local scale = make("UIScale", root, {Scale = fit * 0.88})
    tween(scale, 0.5, {Scale = fit}, Enum.EasingStyle.Back)
    tween(root, 0.5, {Position = UDim2.fromScale(0.5, 0.5), Rotation = 0}, Enum.EasingStyle.Back)

    make("Frame", root, {Size = UDim2.new(1, 16, 1, 16), Position = UDim2.fromOffset(-8, -6)}, {BackgroundColor3 = "Cover"})
    local card = make("Frame", root, {Size = UDim2.fromScale(1, 1), Active = true}, {BackgroundColor3 = "Background"})
    corner(card, 5)
    ui.addZone(card)
    ui.startCursor()

    for i = 1, tall and 13 or 7 do
        make("Frame", card, {Size = UDim2.new(1, -20, 0, 1), Position = UDim2.fromOffset(10, 40 + i * 42), BackgroundTransparency = 0.4},
            {BackgroundColor3 = "Rule"})
    end

    local function ring(x, y, w, h)
        make("Frame", root, {Size = UDim2.fromOffset(w, h), Position = UDim2.new(x, -w / 2, y, -h / 2), BackgroundColor3 = hex("#aab0c4"), ZIndex = 8})
    end
    if tall then
        for i = 1, 9 do ring((i - 0.5) / 9, 0, 5, 24) end
    else
        make("Frame", card, {Size = UDim2.new(0, 2, 1, -16), Position = UDim2.fromOffset(240, 8), BackgroundTransparency = 0.5},
            {BackgroundColor3 = "Outline"})
        for i = 1, 8 do ring(240 / W, (i - 0.5) / 8, 26, 5) end
    end

    local emblem, spin = ui.emblem(root, 66, 20, (K.CFG.MenuBgTransparency or 100) < 100 and "rbxthumb://type=Asset&id=106130959455775&w=150&h=150" or nil)
    emblem.Position = UDim2.new(1, -8, 0, 8)

    local conn
    local function finish(class)
        if finished then return end
        finished = true
        result = class
        if conn then conn:Disconnect() end
        tween(root, 0.3, {Position = UDim2.fromScale(0.5, -0.5), Rotation = 5}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(dim, 0.3, {BackgroundTransparency = 1})
        task.delay(0.35, function() gui:Destroy() end)
    end

    local zoom = false
    ui.dots(card, function() finish(nil) end, function()
        tween(scale, 0.3, {Scale = fit * 0.72})
        zoom = false
    end, function()
        zoom = not zoom
        tween(scale, 0.3, {Scale = zoom and fit * 1.12 or fit}, Enum.EasingStyle.Back)
    end)

    local function line(parent, text, size, key, font, x, y, w)
        return label(parent, text, size, key, font, {Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, -(x + (w or 8)), 0, size + 8),
            AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    end

    local left = make("Frame", card, {Position = tall and UDim2.fromOffset(20, 340) or UDim2.fromOffset(18, 38),
        Size = tall and UDim2.new(1, -40, 0, 246) or UDim2.fromOffset(206, 310), BackgroundTransparency = 1})

    local photo = make("Frame", left, {Size = UDim2.fromOffset(86, 100), Position = UDim2.fromOffset(2, 8), BackgroundColor3 = Color3.new(1, 1, 1), Rotation = -4})
    stroke(photo, "Rule", 1, 0)
    make("ImageLabel", photo, {Size = UDim2.fromOffset(74, 74), Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 0,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(me.UserId) .. "&w=150&h=150"}, {BackgroundColor3 = "Sidebar"})
    make("TextLabel", photo, {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 81), Text = T("você", "you"), TextSize = 14,
        Font = TITLE, TextColor3 = INK})
    ui.ink(left, "tape", "Muted", {Size = UDim2.fromOffset(52, 16), Position = UDim2.fromOffset(20, 0), ZIndex = 4})
    line(left, T("oi,", "hi,"), 16, "Muted", HAND, 100, 30)
    line(left, me.DisplayName, 18, "Text", TITLE, 100, 52, 0)

    local gameState
    local function note(y, height, paper, tilt)
        local f = make("Frame", left, {Size = UDim2.new(1, -4, 0, height), Position = UDim2.fromOffset(2, y), BackgroundColor3 = hex(paper), Rotation = tilt})
        corner(f, 2)
        return f
    end
    local function small(parent, text, size, font, y)
        return make("TextLabel", parent, {Size = UDim2.new(1, -16, 0, size + 6), Position = UDim2.fromOffset(9, y), Text = text, TextSize = size, Font = font,
            TextColor3 = INK, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
    end

    local exNote = note(118, 66, "#d5f2cf", -1)
    small(exNote, tostring(compat.name) .. "  " .. tostring(compat.score) .. "%", 17, PEN, 7)
    small(exNote, compat.score >= 75 and T("seu executor roda tudo", "your executor runs everything")
        or T("roda, com algumas limitações", "runs, with some limits"), 15, HAND, 34)
    local gameNote = note(192, 50, "#cfe8ff", 1)
    local gameName = small(gameNote, T("vendo qual é o jogo...", "checking the game..."), 15, PEN, 4)
    gameState = small(gameNote, "", 14, HAND, 25)
    S.gameInfo(function(name, supported)
        if not gameName.Parent then return end
        gameName.Text = name or T("Jogo desconhecido", "Unknown game")
        gameState.Text = supported and T("o hub funciona aqui", "the hub works here") or T("o hub é feito para o TSB", "the hub is built for TSB")
    end)

    local right = make("Frame", card, {Position = tall and UDim2.fromOffset(20, 36) or UDim2.fromOffset(262, 22),
        Size = tall and UDim2.new(1, -40, 0, 296) or UDim2.new(1, -282, 1, -30), BackgroundTransparency = 1})

    label(right, "kovyn hub", 38, "Text", TITLE, {Position = UDim2.fromOffset(2, 8), Size = UDim2.new(1, -40, 0, 46),
        AutomaticSize = Enum.AutomaticSize.None, Rotation = -2})
    ui.ink(right, "under", "Primary", {Size = UDim2.fromOffset(190, 14), Position = UDim2.fromOffset(2, 52)})
    label(right, tostring(K.VERSION), 16, "Primary2", PEN,
        {Position = UDim2.fromOffset(204, 44), Size = UDim2.fromOffset(60, 20), AutomaticSize = Enum.AutomaticSize.None, Rotation = 6})

    local stText = label(right, T("escreva sua key na linha:", "write your key on the line:"), 18, "Muted", HAND,
        {Position = UDim2.fromOffset(4, 84), Size = UDim2.new(1, -8, 0, 24), AutomaticSize = Enum.AutomaticSize.None})

    local pill = make("Frame", right, {Position = UDim2.fromOffset(0, 112), Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1})
    local under = make("Frame", pill, {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -4), Rotation = -0.4}, {BackgroundColor3 = "Text"})
    ui.icon(pill, "key-round", 22, "Primary", {Position = UDim2.fromOffset(6, 12)})
    local input = make("TextBox", pill, {Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -44, 1, -4), BackgroundTransparency = 1,
        ClearTextOnFocus = false, TextSize = 21, Font = PEN, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
        PlaceholderText = T("cole aqui", "paste it here")}, {TextColor3 = "Text", PlaceholderColor3 = "Muted"})
    input.Focused:Connect(function() tween(under, 0.2, {Size = UDim2.new(1, 0, 0, 4)}) end)

    local msg = label(right, "", 16, "Muted", HAND, {Position = UDim2.fromOffset(4, 230), Size = UDim2.new(1, -8, 0, 24),
        AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Top})

    local function button(x, width, offset, iconName, text, colorKey, ink, fn)
        local b = make("TextButton", right, {Position = UDim2.new(x, offset, 0, 178), Size = UDim2.new(width, -6, 0, 44)}, {BackgroundColor3 = colorKey})
        corner(b, 8)
        local pic = ui.icon(b, iconName, 18, "Text", {Position = UDim2.fromOffset(14, 13)})
        local caption = label(b, text, 18, "Text", PEN, {Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -42, 1, 0),
            AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
        if ink then
            pic.ImageColor3 = ink
            caption.TextColor3 = ink
        end
        b.MouseButton1Click:Connect(fn)
        return b
    end

    local busy = false
    local function submit()
        if busy or finished then return end
        busy = true
        local text = ((input.Text or ""):gsub("^%s+", "")):gsub("%s+$", "")
        local class = K.setKey(text)
        if class then
            stText.Text = T("liberado: ", "unlocked: ") .. class
            msg.TextColor3 = hex("#1f8a45")
            msg.Text = T("Tudo certo, abrindo o hub...", "All set, opening the hub...")
            task.delay(0.8, function() finish(class) end)
        else
            stText.Text = T("essa não abriu.", "that one did not open.")
            msg.TextColor3 = hex("#c2334a")
            msg.Text = text == "" and T("Digite ou cole a key primeiro.", "Type or paste the key first.") or T("Essa key não vale. Confira no Discord.", "That key is not valid. Check the Discord.")
            local base = root.Position
            task.spawn(function()
                for _, dx in ipairs({11, -10, 7, -5, 2, 0}) do
                    tween(root, 0.04, {Position = base + UDim2.fromOffset(dx, 0)})
                    task.wait(0.045)
                end
                busy = false
            end)
        end
    end
    button(0, 0.55, 0, "lock-open", T("Desbloquear", "Unlock"), "Primary", Color3.new(1, 1, 1), submit)
    button(0.55, 0.45, 6, "link", T("Pegar key", "Get a key"), "Note", INK, function()
        msg.TextColor3 = hex("#1f8a45")
        msg.Text = K.copyText(K.DISCORD_INVITE) and T("Convite do Discord copiado. A key fica lá.", "Discord invite copied. The key is there.")
            or tostring(K.DISCORD_INVITE)
    end)
    input.FocusLost:Connect(function(enter)
        tween(under, 0.2, {Size = UDim2.new(1, 0, 0, 2)})
        if enter then submit() end
    end)

    label(right, T("FREE e EXECUTOR usam key, PREMIUM é pelo seu usuário. A key fica salva aqui.",
        "FREE and EXECUTOR use a key, PREMIUM is by username. The key stays saved here."), 14, "Muted", HAND,
        {Position = UDim2.new(0, 4, 1, -36), Size = UDim2.new(1, -8, 0, 36), AutomaticSize = Enum.AutomaticSize.None})

    local clock = 0
    conn = RS.RenderStepped:Connect(function(dt)
        clock = clock + dt
        spin(clock)
    end)

    while not finished do task.wait(0.1) end
    return result
end

return S
