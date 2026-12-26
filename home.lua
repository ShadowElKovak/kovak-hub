local K = shared.Kovak
local S = {}
K.mods.home = S

local Players = game:GetService("Players")
local RS = game:GetService("RunService")

local function hex(h) return Color3.fromHex(h) end
local GOOD, BAD = hex("#28c840"), hex("#ff5f57")

local started = os.clock()

function S.build(holder, win, ctx)
    local ui = K.mods.kui
    local make, corner, stroke, label, pad, list, tween = ui.make, ui.corner, ui.stroke, ui.label, ui.pad, ui.list, ui.tween
    local T = ctx.T
    local me = Players.LocalPlayer
    local compat = K.mods.keyui.compat()
    list(holder, 10)

    local function card(order, height)
        local f = make("Frame", holder, {Size = UDim2.new(1, 0, 0, height), LayoutOrder = order}, {BackgroundColor3 = "Element"})
        corner(f, 16)
        return f
    end
    local function line(parent, text, size, key, font, x, y, right)
        return label(parent, text, size, key, font, {Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, -(x + (right or 10)), 0, size + 6),
            AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    end

    local hero = card(1, 118)
    hero.ClipsDescendants = true
    local glow = make("Frame", hero, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8})
    corner(glow, 16)
    local gg = Instance.new("UIGradient")
    gg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, hex("#d6303e")), ColorSequenceKeypoint.new(0.5, hex("#152229")), ColorSequenceKeypoint.new(1, hex("#22a96a"))})
    gg.Rotation = 20
    gg.Parent = glow
    local ring = make("Frame", hero, {Size = UDim2.fromOffset(84, 84), Position = UDim2.fromOffset(16, 17), BackgroundTransparency = 1})
    corner(ring, true)
    local rst = stroke(ring, Color3.new(1, 1, 1), 3)
    local rg = Instance.new("UIGradient")
    rg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, hex("#ffd479")), ColorSequenceKeypoint.new(0.5, hex("#d6303e")), ColorSequenceKeypoint.new(1, hex("#22a96a"))})
    rg.Parent = rst
    local av = make("ImageLabel", ring, {Size = UDim2.fromOffset(74, 74), Position = UDim2.fromOffset(5, 5), BackgroundTransparency = 0,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(me.UserId) .. "&w=150&h=150"}, {BackgroundColor3 = "Background"})
    corner(av, true)
    local hour = tonumber(os.date("%H")) or 12
    local hello = hour < 12 and T("Bom dia", "Good morning") or (hour < 18 and T("Boa tarde", "Good afternoon") or T("Boa noite", "Good evening"))
    line(hero, hello .. ",", 12, "Muted", Enum.Font.Gotham, 116, 16)
    line(hero, me.DisplayName, 22, "Text", Enum.Font.GothamBlack, 116, 34)
    line(hero, "@" .. me.Name .. "  •  " .. tostring(me.AccountAge) .. T(" dias de conta", " days old"), 11, "Muted", Enum.Font.Gotham, 116, 63)
    local badge = make("TextLabel", hero, {Position = UDim2.fromOffset(116, 86), Size = UDim2.fromOffset(92, 20), BackgroundTransparency = 0,
        Text = tostring(K.getUIClass()), TextSize = 11, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1)}, {BackgroundColor3 = "Primary"})
    corner(badge, true)

    local grid = make("Frame", holder, {Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, LayoutOrder = 2})
    local tiles = {}
    local names = {{"gauge", "FPS"}, {"wifi", "Ping"}, {"users", T("Jogadores", "Players")}, {"timer", T("Sessão", "Session")}}
    for i, def in ipairs(names) do
        local f = make("Frame", grid, {Size = UDim2.new(0.25, -6, 1, 0), Position = UDim2.new((i - 1) * 0.25, (i - 1) * 2, 0, 0)}, {BackgroundColor3 = "Element"})
        corner(f, 14)
        ui.icon(f, def[1], 14, "Icon", {Position = UDim2.fromOffset(8, 9)})
        line(f, def[2], 10, "Muted", Enum.Font.Gotham, 26, 8, 4)
        tiles[i] = line(f, "-", 16, "Text", Enum.Font.GothamBlack, 8, 28, 4)
    end

    local passed, total = 0, #compat.checks
    for _, c in ipairs(compat.checks) do if c.ok then passed = passed + 1 end end
    local rows = math.ceil(total / 2)
    local exec = card(3, 78 + rows * 20)
    ui.icon(exec, "cpu", 22, "Icon", {Position = UDim2.fromOffset(14, 14)})
    line(exec, T("Executor: ", "Executor: ") .. tostring(compat.name) .. " " .. tostring(compat.version or ""), 14, "Text", Enum.Font.GothamBold, 44, 9, 70)
    line(exec, tostring(passed) .. "/" .. tostring(total) .. T(" recursos disponíveis", " features available"), 11, "Muted", Enum.Font.Gotham, 44, 30, 70)
    local pct = make("TextLabel", exec, {Position = UDim2.new(1, -74, 0, 12), Size = UDim2.fromOffset(60, 24), Text = compat.score .. "%",
        TextSize = 22, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Right}, {TextColor3 = "Outline"})
    pct.Name = "Score"
    local track = make("Frame", exec, {Position = UDim2.fromOffset(14, 56), Size = UDim2.new(1, -28, 0, 7)}, {BackgroundColor3 = "Background"})
    corner(track, true)
    local fill = make("Frame", track, {Size = UDim2.fromScale(0, 1)}, {BackgroundColor3 = "Toggle"})
    corner(fill, true)
    tween(fill, 1.2, {Size = UDim2.fromScale(math.max(0.04, compat.score / 100), 1)})
    for i, c in ipairs(compat.checks) do
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local dot = make("Frame", exec, {Position = UDim2.new(col * 0.5, 14, 0, 76 + row * 20), Size = UDim2.fromOffset(8, 8),
            BackgroundColor3 = c.ok and GOOD or BAD})
        corner(dot, true)
        label(exec, c.label, 11, c.ok and "Text" or "Muted", Enum.Font.Gotham, {Position = UDim2.new(col * 0.5, 28, 0, 71 + row * 20),
            Size = UDim2.new(0.5, -32, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    end

    local gameCard = card(4, 66)
    local gname = line(gameCard, T("Detectando jogo...", "Detecting game..."), 14, "Text", Enum.Font.GothamBold, 68, 13)
    local gstate = line(gameCard, "-", 11, "Muted", Enum.Font.Gotham, 68, 35)
    local icon = K.mods.keyui.gameInfo(function(name, supported)
        if not gname.Parent then return end
        gname.Text = name or T("Jogo desconhecido", "Unknown game")
        gstate.Text = supported and T("Suportado pelo hub", "Supported by the hub") or T("O hub é feito para o The Strongest Battlegrounds", "The hub is built for The Strongest Battlegrounds")
        gstate.TextColor3 = supported and GOOD or hex("#febc2e")
    end)
    local gi = make("ImageLabel", gameCard, {Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(10, 9), Image = icon})
    corner(gi, 12)

    local actions = make("Frame", holder, {Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = 5})
    local acts = {
        {"circle-stop", T("Parar tudo", "Stop all"), ctx.stop},
        {"save", T("Salvar", "Save"), ctx.save},
        {"sliders-horizontal", T("Calibrar", "Calibrate"), ctx.calibrate},
        {"discord", "Discord", ctx.discord},
    }
    for i, a in ipairs(acts) do
        local b = make("TextButton", actions, {Size = UDim2.new(0.25, -6, 1, 0), Position = UDim2.new((i - 1) * 0.25, (i - 1) * 2, 0, 0)}, {BackgroundColor3 = "Element"})
        corner(b, 14)
        ui.icon(b, a[1], 22, "Icon", {Position = UDim2.new(0.5, -11, 0, 10)})
        label(b, a[2], 11, "Text", Enum.Font.GothamMedium, {Position = UDim2.fromOffset(2, 38), Size = UDim2.new(1, -4, 0, 16),
            AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
        b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundColor3 = ui.theme.ElementHover}) end)
        b.MouseLeave:Connect(function() tween(b, 0.25, {BackgroundColor3 = ui.theme.Element}) end)
        b.MouseButton1Click:Connect(function() if a[3] then task.spawn(a[3]) end end)
    end

    local frames, acc, conn = 0, 0, nil
    conn = RS.RenderStepped:Connect(function(dt)
        if not holder.Parent then conn:Disconnect() return end
        if not win.opened or win.current == nil or not holder.Parent.Visible then return end
        frames, acc = frames + 1, acc + dt
        rg.Rotation = (rg.Rotation + dt * 90) % 360
        if acc < 0.5 then return end
        tiles[1].Text = tostring(math.floor(frames / acc + 0.5))
        tiles[2].Text = tostring(math.floor(K.getPing())) .. "ms"
        tiles[3].Text = tostring(#Players:GetPlayers())
        local t = math.floor(os.clock() - started)
        tiles[4].Text = string.format("%02d:%02d", math.floor(t / 60), t % 60)
        frames, acc = 0, 0
    end)
    win.conns[#win.conns + 1] = conn
end

return S
