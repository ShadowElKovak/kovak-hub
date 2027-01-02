local K = shared.Kovak
local X = {}
K.mods.kfx = X

local UI = K.mods.kui
if not UI then return X end

local CFG = K.CFG
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Stats = game:GetService("Stats")

local make, corner, stroke, list, pad, label, tween = UI.make, UI.corner, UI.stroke, UI.list, UI.pad, UI.label, UI.tween
local WHITE = Color3.new(1, 1, 1)

if CFG.UIFav == nil then CFG.UIFav = "" end
if CFG.UIPins == nil then CFG.UIPins = "" end
if CFG.UIBinds == nil then CFG.UIBinds = "" end
if CFG.UIMark == nil then CFG.UIMark = "sim" end
if CFG.UIArray == nil then CFG.UIArray = "nao" end

local function say(pt, en) return UI.english() and en or pt end

local function parse(text)
    local out, order = {}, {}
    for line in tostring(text or ""):gmatch("[^\n]+") do
        local id, value = line:match("^([^\t]+)\t?(.*)$")
        if id and out[id] == nil then
            out[id] = value or ""
            order[#order + 1] = id
        end
    end
    return out, order
end

local function store(key, map, order)
    local lines, seen = {}, {}
    for _, id in ipairs(order) do
        if map[id] ~= nil and not seen[id] then
            seen[id] = true
            lines[#lines + 1] = map[id] ~= "" and (id .. "\t" .. map[id]) or id
        end
    end
    CFG[key] = table.concat(lines, "\n")
    pcall(K.saveConfig)
end

local function setEntry(key, id, value)
    local map, order = parse(CFG[key])
    if value ~= nil and map[id] == nil then order[#order + 1] = id end
    map[id] = value
    store(key, map, order)
end

local function has(key, id) return parse(CFG[key])[id] end

local function original(text)
    return UI.plain((K.ptOf and K.ptOf[text]) or text)
end

local function idOf(e)
    local sec = e.section
    return tostring(sec.tab.key) .. "/" .. original(sec.title) .. "/" .. original(e.title)
end
X.idOf = idOf

local function index(win)
    local out = {}
    for _, cat in ipairs(win.cats or {}) do
        for _, sub in ipairs(cat.subs) do
            for _, sec in ipairs(sub.sections) do
                for _, e in ipairs(sec.items) do
                    if (e.kind == "Toggle" or e.kind == "Button") and e.section then out[idOf(e)] = {e = e, sec = sec} end
                end
            end
        end
    end
    return out
end
X.index = index

local function use(win, item)
    local e = item.e
    if e.kind == "Toggle" then
        e:Set(not e.value)
    else
        local cb = e.cfg.Callback
        if cb then
            task.spawn(function()
                local ok, err = pcall(cb)
                if not ok and K.logError then K.logError("Atalho " .. tostring(e.title), err) end
            end)
        end
    end
    pcall(function() win:counts() end)
end

local function short(text)
    local t = K.tr and K.tr(text) or text
    t = tostring(t):gsub("%b()", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return t
end

local menuGui
local PEN = Color3.fromHex("#22263f")

local function closeMenu()
    if menuGui then menuGui:Destroy() menuGui = nil end
    X.listening = nil
end

local function place(card, x, y, w, h)
    local vx, vy = UI.viewport()
    card.Position = UDim2.fromOffset(math.max(8, math.min(vx - w - 8, x)), math.max(8, math.min(vy - h - 8, y)))
end

function X.menu(win, e, x, y)
    closeMenu()
    local id = idOf(e)
    menuGui = UI.screen("KovynMenu", 1003)
    local dim = make("TextButton", menuGui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.65})
    dim.MouseButton1Click:Connect(closeMenu)
    local card = make("Frame", dim, {Size = UDim2.fromOffset(232, 0), AutomaticSize = Enum.AutomaticSize.Y, Active = true}, {BackgroundColor3 = "Note"})
    corner(card, 3)
    pad(card, 12, 12, 12, 10)
    list(card, 2)
    label(card, short(e.title), 16, "Text", Enum.Font.PermanentMarker, {LayoutOrder = 1, TextColor3 = PEN})
    local rows = 0
    local function option(icon, text, fn)
        rows = rows + 1
        local b = make("TextButton", card, {Size = UDim2.new(1, 0, 0, 34), LayoutOrder = rows + 1, BackgroundTransparency = 1})
        UI.icon(b, icon, 15, "Primary2", {Position = UDim2.fromOffset(4, 10)})
        make("Frame", b, {Size = UDim2.new(1, -4, 0, 1), Position = UDim2.new(0, 2, 1, -1), BackgroundTransparency = 0.75, BackgroundColor3 = PEN})
        local t = label(b, text, 15, "Text", Enum.Font.BuilderSansMedium, {Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(28, 0), TextColor3 = PEN,
            AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
        b.MouseButton1Click:Connect(function() fn(t) end)
        return t
    end
    option("star", has("UIFav", id) and say("Tirar dos favoritos", "Remove favourite") or say("Favoritar", "Favourite"), function()
        setEntry("UIFav", id, (not has("UIFav", id)) and "" or nil)
        closeMenu()
        win:paintFavorites()
    end)
    option("map-pin", has("UIPins", id) and say("Tirar botão da tela", "Remove screen button") or say("Botão na tela", "Screen button"), function()
        setEntry("UIPins", id, (not has("UIPins", id)) and "" or nil)
        closeMenu()
        X.paintPins(win)
    end)
    if UIS.KeyboardEnabled then
        local now = has("UIBinds", id)
        option("keyboard", now and (say("Tecla: ", "Key: ") .. now .. say(" (trocar)", " (change)")) or say("Atalho de tecla", "Key shortcut"), function(t)
            t.Text = say("Aperte uma tecla...", "Press a key...")
            X.listening = function(key)
                if key ~= "Escape" then setEntry("UIBinds", id, key) end
                closeMenu()
            end
        end)
        if now then
            option("x", say("Remover atalho", "Remove shortcut"), function()
                setEntry("UIBinds", id, nil)
                closeMenu()
            end)
        end
    end
    local h = 46 + rows * 36
    place(card, x or 200, y or 120, 232, h)
end

function UI.attach(win, row, e)
    local holding
    row.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind == Enum.UserInputType.MouseButton2 then
            X.menu(win, e, input.Position.X, input.Position.Y)
            return
        end
        if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
        local token = {}
        holding = token
        local sx, sy = input.Position.X, input.Position.Y
        local scroll = win.content and win.content.CanvasPosition.Y
        local ended
        ended = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
                holding = nil
                if ended then ended:Disconnect() end
            end
        end)
        task.delay(0.55, function()
            if holding ~= token or not row.Parent then return end
            holding = nil
            if ended then ended:Disconnect() end
            local p = input.Position
            if math.abs(p.X - sx) > 9 or math.abs(p.Y - sy) > 9 then return end
            if scroll and math.abs(win.content.CanvasPosition.Y - scroll) > 4 then return end
            e.held = os.clock()
            X.menu(win, e, p.X - 112, p.Y + 10)
        end)
    end)
    row.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if os.clock() - (e.held or 0) < 1.5 then e.held = os.clock() end
            holding = nil
        end
    end)
end

local favSig

function UI.Window:paintFavorites()
    local host = self.favHost
    if not host or not host.Parent then return end
    local map, order = parse(CFG.UIFav)
    local found = index(self)
    local sig = {}
    for _, id in ipairs(order) do
        local item = found[id]
        if item then sig[#sig + 1] = id .. (item.e.value == true and "+" or "-") end
    end
    local text = table.concat(sig, "|") .. "#" .. tostring(#order) .. tostring(UI.theme.Primary)
    if text == favSig and host:FindFirstChildOfClass("Frame") then return end
    favSig = text
    for _, c in ipairs(host:GetChildren()) do c:Destroy() end
    local card = make("Frame", host, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    pad(card, 40, 4, 8, 10)
    list(card, 8)
    local head = make("Frame", card, {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 1})
    UI.ink(head, "star", "Primary2", {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(2, 2)})
    UI.ink(head, "under", "Primary", {Size = UDim2.fromOffset(110, 12), Position = UDim2.fromOffset(26, 18)})
    label(head, say("Favoritos", "Favourites"), 17, "Text", Enum.Font.PermanentMarker, {Size = UDim2.new(1, -28, 0, 22), Position = UDim2.fromOffset(28, 0),
        AutomaticSize = Enum.AutomaticSize.None})
    if #sig == 0 then
        label(card, say("Segure qualquer função (ou clique com o botão direito) e escolha Favoritar. Ela aparece aqui.",
            "Hold any feature (or right-click it) and choose Favourite. It shows up here."), 14, "Muted", Enum.Font.BuilderSansMedium, {LayoutOrder = 2})
        return
    end
    local grid = make("Frame", card, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2})
    local layout = Instance.new("UIGridLayout")
    layout.CellSize = UDim2.new(self.narrow and 1 or 0.5, -6, 0, 40)
    layout.CellPadding = UDim2.fromOffset(10, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = grid
    for i, id in ipairs(order) do
        local item = found[id]
        if item then
            local toggle = item.e.kind == "Toggle"
            local on = toggle and item.e.value
            local b = make("TextButton", grid, {LayoutOrder = i, BackgroundTransparency = 0}, {BackgroundColor3 = on and "Mark" or "Note"})
            corner(b, 3)
            if toggle then
                UI.ink(b, "box", "Text", {Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(9, 10)})
                if on then UI.ink(b, "check", "Primary", {Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(8, 2), ZIndex = 2}) end
            else
                UI.ink(b, "arrow", "Primary2", {Size = UDim2.fromOffset(26, 18), Position = UDim2.fromOffset(6, 11)})
            end
            label(b, short(item.e.title), 14, "Text", Enum.Font.BuilderSansBold, {Size = UDim2.new(1, -46, 1, 0), Position = UDim2.fromOffset(38, 0),
                TextColor3 = Color3.fromHex("#22263f"), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
            local held
            b.MouseButton2Click:Connect(function() X.menu(self, item.e, b.AbsolutePosition.X, b.AbsolutePosition.Y + 40) end)
            b.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.Touch then return end
                local token = {}
                held = token
                task.delay(0.55, function()
                    if held == token and b.Parent then
                        item.e.held = os.clock()
                        X.menu(self, item.e, b.AbsolutePosition.X, b.AbsolutePosition.Y + 40)
                    end
                end)
            end)
            b.InputEnded:Connect(function() held = nil end)
            b.MouseButton1Click:Connect(function()
                if os.clock() - (item.e.held or 0) < 0.8 then return end
                use(self, item)
                self:paintFavorites()
            end)
        end
    end
end

local pinGui
local pins = {}

local function pinSpot(value, slot)
    local x, y = tostring(value or ""):match("^(%-?%d+),(%-?%d+)$")
    local vx, vy = UI.viewport()
    if x then return math.max(30, math.min(vx - 30, tonumber(x))), math.max(30, math.min(vy - 30, tonumber(y))) end
    local row = (slot - 1) % 4
    local col = math.floor((slot - 1) / 4)
    return vx - 46 - col * 64, math.floor(vy * 0.24) + row * 66
end

function X.paintPins(win)
    local map, order = parse(CFG.UIPins)
    local found = index(win)
    local alive = {}
    local slot = 0
    for _, id in ipairs(order) do
        local item = found[id]
        if item then
            slot = slot + 1
            alive[id] = true
            local pin = pins[id]
            if pin and pin.item.e ~= item.e then pin.button:Destroy() pin = nil end
            if not pin then
                if not pinGui or not pinGui.Parent then pinGui = UI.screen("KovynPins", 58) end
                local x, y = pinSpot(map[id], slot)
                local b = make("TextButton", pinGui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(60, 60),
                    BackgroundTransparency = 0.08}, {BackgroundColor3 = "Note"})
                corner(b, true)
                local ring = UI.ink(b, "circle", "Primary", {Size = UDim2.new(1, 12, 1, 12), Position = UDim2.fromOffset(-6, -6)})
                local ic = UI.icon(b, item.e.cfg.Icon or "zap", 18, "Text", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10)})
                ic.ImageColor3 = PEN
                local caption = label(b, short(item.e.title), 10, "Text", Enum.Font.BuilderSansBold, {Size = UDim2.new(1, -8, 0, 14), Position = UDim2.fromOffset(4, 33),
                    AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = PEN,
                    TextXAlignment = Enum.TextXAlignment.Center})
                pin = {button = b, ring = ring, icon = ic, caption = caption, item = item}
                pins[id] = pin
                local press, dragged, moveConn, endConn
                b.InputBegan:Connect(function(input)
                    local kind = input.UserInputType
                    if kind == Enum.UserInputType.MouseButton2 then X.menu(win, item.e, b.AbsolutePosition.X - 170, b.AbsolutePosition.Y) return end
                    if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
                    local token = {}
                    press, dragged = token, false
                    local start, pos = input.Position, b.Position
                    if moveConn then moveConn:Disconnect() end
                    if endConn then endConn:Disconnect() end
                    moveConn = UIS.InputChanged:Connect(function(m)
                        if kind == Enum.UserInputType.Touch and m ~= input then return end
                        if kind ~= Enum.UserInputType.Touch and m.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                        local dx, dy = m.Position.X - start.X, m.Position.Y - start.Y
                        if math.abs(dx) + math.abs(dy) > 8 then dragged = true end
                        if dragged then b.Position = UDim2.fromOffset(pos.X.Offset + dx, pos.Y.Offset + dy) end
                    end)
                    endConn = UIS.InputEnded:Connect(function(m)
                        if kind == Enum.UserInputType.Touch and m ~= input then return end
                        if m.UserInputType ~= kind then return end
                        moveConn:Disconnect()
                        endConn:Disconnect()
                        local was = press == token
                        press = nil
                        if not was then return end
                        if dragged then
                            setEntry("UIPins", id, math.floor(b.Position.X.Offset) .. "," .. math.floor(b.Position.Y.Offset))
                        else
                            tween(b, 0.08, {Size = UDim2.fromOffset(52, 52)})
                            task.delay(0.09, function() tween(b, 0.2, {Size = UDim2.fromOffset(60, 60)}, Enum.EasingStyle.Back) end)
                            use(win, pin.item)
                            X.sync(win)
                        end
                    end)
                    task.delay(0.7, function()
                        if press == token and not dragged then
                            press = nil
                            X.menu(win, item.e, b.AbsolutePosition.X - 170, b.AbsolutePosition.Y)
                        end
                    end)
                end)
            end
        end
    end
    for id, pin in pairs(pins) do
        if not alive[id] then
            pin.button:Destroy()
            pins[id] = nil
        end
    end
    X.sync(win)
end

function X.sync()
    for _, pin in pairs(pins) do
        local on = pin.item.e.kind == "Toggle" and pin.item.e.value
        pin.ring.Visible = on and true or false
        pin.button.BackgroundColor3 = on and UI.theme.Mark or UI.theme.Note
        pin.icon.ImageColor3 = PEN
        pin.caption.TextColor3 = PEN
    end
end

local overlay, mark, markText, arrayHost
local arraySig = ""
local frames, since, fps = 0, 0, 60

local function ping()
    local v
    pcall(function() v = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if not v and K.getPing then
        local ok, p = pcall(K.getPing)
        if ok then v = p end
    end
    return math.floor(tonumber(v) or 0)
end

local function ensureOverlay(win)
    if overlay and overlay.Parent then return end
    overlay = UI.screen("KovynOverlay", 55)
    mark = make("TextButton", overlay, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.1, Visible = false}, {BackgroundColor3 = "Note"})
    corner(mark, 2)
    pad(mark, 14, 0, 14, 0)
    markText = make("TextLabel", mark, {Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Font = Enum.Font.BuilderSansBold, TextSize = 14,
        Text = "kovyn", BackgroundTransparency = 1, TextColor3 = PEN})
    mark.MouseButton1Click:Connect(function()
        if win.opened then win:Close() else win:Open() end
    end)
    arrayHost = make("Frame", overlay, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 46), Size = UDim2.new(0, 220, 0.6, 0),
        BackgroundTransparency = 1, Visible = false})
    local l = list(arrayHost, 2)
    l.HorizontalAlignment = Enum.HorizontalAlignment.Right
    arraySig = ""
end

local function paintArray(win)
    local names = {}
    for _, item in ipairs(win:active()) do names[#names + 1] = short(item.e.title) end
    table.sort(names, function(a, b) if #a ~= #b then return #a > #b end return a < b end)
    local sig = table.concat(names, "|") .. tostring(UI.theme.Primary)
    if sig == arraySig then return end
    arraySig = sig
    for _, c in ipairs(arrayHost:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for i, name in ipairs(names) do
        if i > 14 then break end
        local row = make("Frame", arrayHost, {Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i,
            BackgroundTransparency = 0.12}, {BackgroundColor3 = i % 2 == 0 and "Mark" or "Note"})
        corner(row, 2)
        pad(row, 9, 0, 9, 0)
        make("TextLabel", row, {Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = name,
            TextSize = 14, Font = Enum.Font.BuilderSansBold, TextColor3 = PEN})
    end
end

function UI.Window:SetWatermark(on)
    CFG.UIMark = on and "sim" or "nao"
    pcall(K.saveConfig)
    if mark then mark.Visible = on and true or false end
end

function UI.Window:SetArrayList(on)
    CFG.UIArray = on and "sim" or "nao"
    pcall(K.saveConfig)
    arraySig = ""
    if arrayHost then arrayHost.Visible = on and true or false end
end

function UI.ready(win)
    ensureOverlay(win)
    mark.Visible = CFG.UIMark ~= "nao"
    arrayHost.Visible = CFG.UIArray == "sim"
    local slow = 0
    win.conns[#win.conns + 1] = RS.RenderStepped:Connect(function(dt)
        frames, since = frames + 1, since + dt
        if since >= 0.5 then
            fps = math.floor(frames / since + 0.5)
            frames, since = 0, 0
        end
    end)
    win.conns[#win.conns + 1] = RS.Heartbeat:Connect(function(dt)
        slow = slow + dt
        if slow < 0.6 then return end
        slow = 0
        if mark.Visible then
            markText.Text = "kovyn   " .. fps .. " fps   " .. ping() .. " ms   " .. os.date("%H:%M")
        end
        if arrayHost.Visible then paintArray(win) end
        if CFG.UIPins ~= "" or next(pins) then X.paintPins(win) end
        if win.opened and win.current and win.current.cat.def.id == "inicio" and win.current.def.id == "painel" then win:paintFavorites() end
    end)
    win.conns[#win.conns + 1] = UIS.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local key = input.KeyCode.Name
        if X.listening then X.listening(key) return end
        if processed or UIS:GetFocusedTextBox() then return end
        local map = parse(CFG.UIBinds)
        local found
        for id, bound in pairs(map) do
            if bound == key then
                found = found or index(win)
                if found[id] then use(win, found[id]) end
            end
        end
    end)
end

function UI.closing()
    closeMenu()
    if pinGui then pinGui:Destroy() pinGui = nil end
    pins = {}
    if overlay then overlay:Destroy() overlay, mark, markText, arrayHost = nil, nil, nil, nil end
    favSig = nil
end

return X
