local K = shared.Kovak
local S = {}
K.mods.keyui = S

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

local function hex(h) return Color3.fromHex(h) end
local GOOD, BAD, WARN = hex("#28c840"), hex("#ff5f57"), hex("#febc2e")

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
    local make, corner, stroke, label, pad, list, tween = ui.make, ui.corner, ui.stroke, ui.label, ui.pad, ui.list, ui.tween
    local me = Players.LocalPlayer
    local compat = S.compat()
    local result, finished = nil, false

    local gui = ui.screen("KovakKey", 1000)
    local dim = make("Frame", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#03080a"), BackgroundTransparency = 1, Active = true})
    tween(dim, 0.4, {BackgroundTransparency = 0.25})

    local rnd = Random.new()
    local flakes = {}
    for i = 1, 26 do
        local size = rnd:NextInteger(2, 5)
        local f = make("Frame", dim, {Size = UDim2.fromOffset(size, size), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = rnd:NextNumber(0.4, 0.8)})
        corner(f, true)
        flakes[i] = {f = f, x = rnd:NextNumber(), y = rnd:NextNumber(), v = rnd:NextNumber(0.03, 0.1), w = rnd:NextNumber(0, 6)}
    end

    local vx, vy = ui.viewport()
    local tall = vy > vx
    local W, H = 620, 372
    if tall then W, H = 340, 640 end
    local fit = math.max(0.45, math.min(1.15, (vx - 40) / W, (vy - 36) / H))

    local root = make("Frame", dim, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1})
    local scale = make("UIScale", root, {Scale = fit * 0.82})
    tween(scale, 0.5, {Scale = fit}, Enum.EasingStyle.Back)
    local card = make("Frame", root, {Size = UDim2.fromScale(1, 1), Active = true}, {BackgroundColor3 = "Background"})
    corner(card, 20)
    local edge = stroke(card, Color3.new(1, 1, 1), 1.6, 0.1)
    local eg = Instance.new("UIGradient")
    eg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, hex("#d6303e")), ColorSequenceKeypoint.new(0.5, hex("#1b2c33")), ColorSequenceKeypoint.new(1, hex("#22a96a"))})
    eg.Parent = edge

    local picture = make("ImageLabel", card, {Size = UDim2.fromScale(1, 1), Image = "rbxthumb://type=Asset&id=106130959455775&w=768&h=432",
        ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.72, ZIndex = 0})
    corner(picture, 20)
    ui.addZone(card)
    ui.startCursor()

    local emblem, spin = ui.emblem(root, 70, 20, "rbxthumb://type=Asset&id=106130959455775&w=150&h=150")
    emblem.Position = UDim2.new(1, -10, 0, 10)

    local conn
    local function finish(class)
        if finished then return end
        finished = true
        result = class
        if conn then conn:Disconnect() end
        tween(scale, 0.3, {Scale = fit * 0.85}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(dim, 0.3, {BackgroundTransparency = 1})
        task.delay(0.3, function() gui:Destroy() end)
    end

    local zoom = false
    ui.dots(card, function() finish(nil) end, function()
        tween(scale, 0.3, {Scale = fit * 0.72})
        zoom = false
    end, function()
        zoom = not zoom
        tween(scale, 0.3, {Scale = zoom and fit * 1.12 or fit}, Enum.EasingStyle.Back)
    end)

    local left = make("Frame", card, {Position = tall and UDim2.fromOffset(12, 328) or UDim2.fromOffset(12, 44),
        Size = tall and UDim2.new(1, -24, 0, 300) or UDim2.new(0, 232, 1, -56)}, {BackgroundColor3 = "Sidebar"})
    corner(left, 14)
    pad(left, 10)
    list(left, 8)

    local function box(order, height)
        local f = make("Frame", left, {Size = UDim2.new(1, 0, 0, height), LayoutOrder = order}, {BackgroundColor3 = "Element"})
        corner(f, 12)
        return f
    end
    local function line(parent, text, size, key, font, x, y, w)
        return label(parent, text, size, key, font, {Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, -(w or x + 8), 0, size + 6),
            AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    end

    local gameBox = box(1, 62)
    local gameName = line(gameBox, T("Detectando jogo...", "Detecting game..."), 12, "Text", Enum.Font.GothamBold, 60, 12)
    local gameState = line(gameBox, "-", 11, "Muted", Enum.Font.Gotham, 60, 32)
    local icon = S.gameInfo(function(name, supported)
        if not gameName.Parent then return end
        gameName.Text = name or T("Jogo desconhecido", "Unknown game")
        gameState.Text = supported and T("Suportado", "Supported") or T("Feito para o TSB", "Built for TSB")
        gameState.TextColor3 = supported and GOOD or WARN
    end)
    local gi = make("ImageLabel", gameBox, {Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(9, 9), Image = icon})
    corner(gi, 10)

    local exBox = box(2, 70)
    ui.icon(exBox, "cpu", 18, "Icon", {Position = UDim2.fromOffset(10, 10)})
    line(exBox, tostring(compat.name), 12, "Text", Enum.Font.GothamBold, 36, 8, 90)
    local pct = line(exBox, tostring(compat.score) .. "%", 12, "Outline", Enum.Font.GothamBlack, 0, 8, 10)
    pct.Position = UDim2.fromOffset(0, 8)
    pct.TextXAlignment = Enum.TextXAlignment.Right
    local track = make("Frame", exBox, {Position = UDim2.fromOffset(10, 36), Size = UDim2.new(1, -20, 0, 6)}, {BackgroundColor3 = "Background"})
    corner(track, true)
    local fill = make("Frame", track, {Size = UDim2.fromScale(0, 1), BackgroundColor3 = compat.score >= 75 and GOOD or WARN})
    corner(fill, true)
    tween(fill, 1.1, {Size = UDim2.fromScale(math.max(0.04, compat.score / 100), 1)})
    line(exBox, compat.score >= 75 and T("Compatível", "Compatible") or T("Compatível com limitações", "Works with limits"), 11, "Muted", Enum.Font.Gotham, 10, 48)

    local stBox = box(3, 34)
    local stDot = make("Frame", stBox, {Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(12, 13), BackgroundColor3 = WARN})
    corner(stDot, true)
    local stText = line(stBox, T("Aguardando key", "Waiting for key"), 12, "Text", Enum.Font.GothamMedium, 28, 8)

    local function card2(order, iconName, title, sub, onTap)
        local b = make("TextButton", left, {Size = UDim2.new(1, 0, 0, 46), LayoutOrder = order}, {BackgroundColor3 = "Element"})
        corner(b, 12)
        ui.icon(b, iconName, 20, "Icon", {Position = UDim2.fromOffset(10, 13)})
        line(b, title, 12, "Text", Enum.Font.GothamBold, 40, 6)
        local s2 = line(b, sub, 10, "Muted", Enum.Font.Gotham, 40, 25)
        b.MouseButton1Click:Connect(function() onTap(s2) end)
        return b
    end
    card2(4, "discord", "Discord", tostring(K.DISCORD_INVITE):gsub("https://", ""), function(sub)
        sub.Text = K.copyText(K.DISCORD_INVITE) and T("Convite copiado", "Invite copied") or tostring(K.DISCORD_INVITE)
    end)
    local infos = {
        T("Key libera FREE e EXECUTOR.", "Keys unlock FREE and EXECUTOR."),
        T("PREMIUM é pelo seu nome de usuário.", "PREMIUM is by your username."),
        T("A key fica salva neste aparelho.", "The key is saved on this device."),
    }
    local n = 0
    card2(5, "info", T("Informações", "Information"), T("Toque para ver", "Tap to view"), function(sub)
        n = n % #infos + 1
        sub.Text = infos[n]
    end)

    local right = make("Frame", card, {Position = tall and UDim2.fromOffset(16, 40) or UDim2.fromOffset(262, 20),
        Size = tall and UDim2.new(1, -32, 0, 282) or UDim2.new(1, -282, 1, -36), BackgroundTransparency = 1})

    label(right, "KOVAK", 30, "Text", Enum.Font.GothamBlack, {Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, -40, 0, 34),
        AutomaticSize = Enum.AutomaticSize.None})
    label(right, T("Acesso ao hub  •  ", "Hub access  •  ") .. tostring(K.VERSION), 12, "Muted", Enum.Font.GothamMedium,
        {Position = UDim2.fromOffset(2, 44), Size = UDim2.new(1, -20, 0, 16), AutomaticSize = Enum.AutomaticSize.None})

    local who = make("Frame", right, {Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 0, 56)}, {BackgroundColor3 = "Sidebar"})
    corner(who, 28)
    local av = make("ImageLabel", who, {Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(6, 6),
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(me.UserId) .. "&w=150&h=150", BackgroundTransparency = 0}, {BackgroundColor3 = "Element"})
    corner(av, true)
    stroke(av, "Outline", 1.5)
    line(who, T("Que bom te ver,", "Good to see you,"), 11, "Muted", Enum.Font.Gotham, 60, 10)
    line(who, me.DisplayName, 15, "Text", Enum.Font.GothamBold, 60, 27)

    local pill = make("Frame", right, {Position = UDim2.fromOffset(0, 142), Size = UDim2.new(1, 0, 0, 48)}, {BackgroundColor3 = "Element"})
    corner(pill, 24)
    local ps = stroke(pill, "Outline", 1.4, 0.75)
    ui.icon(pill, "key-round", 20, "Icon", {Position = UDim2.fromOffset(16, 14)})
    local input = make("TextBox", pill, {Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
        ClearTextOnFocus = false, TextSize = 14, Font = Enum.Font.GothamMedium, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
        PlaceholderText = T("Cole sua key aqui", "Paste your key here")}, {TextColor3 = "Text", PlaceholderColor3 = "Muted"})
    input.Focused:Connect(function() tween(ps, 0.2, {Transparency = 0}) end)

    local msg = label(right, "", 12, "Muted", Enum.Font.GothamMedium, {Position = UDim2.fromOffset(4, 252), Size = UDim2.new(1, -8, 0, 30),
        AutomaticSize = Enum.AutomaticSize.None})

    local function button(x, width, offset, iconName, text, colorKey, fn)
        local b = make("TextButton", right, {Position = UDim2.new(x, offset, 0, 200), Size = UDim2.new(width, -5, 0, 44)}, {BackgroundColor3 = colorKey})
        corner(b, 22)
        ui.icon(b, iconName, 18, "Text", {Position = UDim2.fromOffset(16, 13)})
        label(b, text, 13, "Text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -46, 1, 0),
            AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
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
            stDot.BackgroundColor3 = GOOD
            stText.Text = T("Liberado: ", "Unlocked: ") .. class
            msg.TextColor3 = GOOD
            msg.Text = T("Tudo certo, abrindo o hub...", "All set, opening the hub...")
            task.delay(0.8, function() finish(class) end)
        else
            stDot.BackgroundColor3 = BAD
            stText.Text = T("Key recusada", "Key refused")
            msg.TextColor3 = BAD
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
    button(0, 0.55, 0, "lock-open", T("Desbloquear", "Unlock"), "Primary", submit)
    button(0.55, 0.45, 5, "link", T("Pegar key", "Get a key"), "Element", function()
        msg.TextColor3 = GOOD
        msg.Text = K.copyText(K.DISCORD_INVITE) and T("Convite do Discord copiado. A key fica lá.", "Discord invite copied. The key is there.")
            or tostring(K.DISCORD_INVITE)
    end)
    input.FocusLost:Connect(function(enter)
        tween(ps, 0.2, {Transparency = 0.75})
        if enter then submit() end
    end)

    local clock = 0
    conn = RS.RenderStepped:Connect(function(dt)
        clock = clock + dt
        spin(clock)
        eg.Rotation = (clock * 45) % 360
        for _, p in ipairs(flakes) do
            p.y = p.y + p.v * dt
            if p.y > 1.03 then p.y = -0.03 end
            p.f.Position = UDim2.fromScale(p.x + math.sin(clock + p.w) * 0.01, p.y)
        end
    end)

    while not finished do task.wait(0.1) end
    return result
end

return S
