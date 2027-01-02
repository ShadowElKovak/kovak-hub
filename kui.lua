local K = shared.Kovak
local UI = {}
K.mods.kui = UI

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")

local function hex(h) return Color3.fromHex(h) end
local RED, YELLOW, GREEN = hex("#ff5f57"), hex("#febc2e"), hex("#28c840")
local WHITE = Color3.new(1, 1, 1)

local DEFAULT = {
    Name = "Caderno",
    Background = hex("#f7f6f0"), Sidebar = hex("#ece9df"), Dialog = hex("#fbfaf5"),
    Element = hex("#ffffff"), ElementHover = hex("#eef1f8"), Outline = hex("#8f9bb8"),
    Text = hex("#22263f"), Muted = hex("#3a3f55"), Primary = hex("#5a3fd0"), Primary2 = hex("#d6475a"),
    Toggle = hex("#5a3fd0"), Icon = hex("#3a3f5c"), Accent = hex("#ffe25a"),
    Rule = hex("#c3d4ee"), Margin = hex("#e8858d"), Mark = hex("#ffe25a"), Note = hex("#fff0a3"), Cover = hex("#3b2c78"),
}

UI.themes = {Caderno = DEFAULT}
UI.theme = DEFAULT
UI.blends = {}

local TITLE, HAND, BOLD = Enum.Font.PermanentMarker, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold
local INK = hex("#22263f")

local painted = {}

local SWAP = {
    [Enum.Font.GothamBlack] = TITLE, [Enum.Font.GothamBold] = BOLD,
    [Enum.Font.GothamMedium] = HAND, [Enum.Font.Gotham] = HAND, [Enum.Font.GothamSemibold] = BOLD,
}

local function paint(o, prop, key)
    o[prop] = UI.theme[key]
    painted[#painted + 1] = {o, prop, key}
end

function UI:AddTheme(t)
    local th = {}
    for k, v in pairs(DEFAULT) do th[k] = v end
    th.Name = t.Name
    th.Background = t.Background or th.Background
    th.Sidebar = t.Sidebar or (t.Background and t.Background:Lerp(t.ElementBackground or th.Element, 0.45)) or th.Sidebar
    th.Dialog = t.Dialog or th.Dialog
    th.Element = t.ElementBackground or th.Element
    th.ElementHover = th.Element:Lerp(th.Outline, 0.12)
    th.Outline = t.Outline or th.Outline
    th.Text = t.Text or th.Text
    th.Muted = t.Placeholder or th.Muted
    th.Primary = t.Primary or th.Primary
    th.Primary2 = t.Primary2 or th.Primary2
    th.Toggle = t.Toggle or th.Toggle
    th.Icon = t.Icon or th.Icon
    th.Accent = t.Accent or th.Accent
    th.Rule = t.Rule or th.Rule
    th.Margin = t.Margin or th.Margin
    th.Mark = t.Mark or th.Mark
    th.Note = t.Note or th.Note
    th.Cover = t.Cover or th.Cover
    UI.themes[t.Name] = th
end

function UI:SetTheme(name)
    local th = UI.themes[name]
    if not th then return end
    UI.themeName = name
    if UI.accent then
        local copy = {}
        for k, v in pairs(th) do copy[k] = v end
        copy.Primary, copy.Primary2, copy.Toggle = UI.accent[1], UI.accent[2], UI.accent[1]
        th = copy
    end
    UI.theme = th
    local keep = {}
    for _, p in ipairs(painted) do
        if p[1].Parent ~= nil then
            pcall(function() p[1][p[2]] = th[p[3]] end)
            keep[#keep + 1] = p
        end
    end
    painted = keep
    local alive = {}
    for _, g in ipairs(UI.blends) do
        if g.Parent ~= nil then
            g.Color = ColorSequence.new(th.Primary, th.Primary2)
            alive[#alive + 1] = g
        end
    end
    UI.blends = alive
    if UI.window and UI.window.refresh then UI.window.refresh() end
    if UI.onTheme then pcall(UI.onTheme) end
end

function UI:SetAccent(a, b)
    UI.accent = a and {a, b or a} or nil
    UI:SetTheme(UI.themeName or UI.theme.Name)
end

local function tween(o, t, props, style, dir)
    local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
UI.tween = tween

local function make(class, parent, props, colors)
    local o = Instance.new(class)
    if class == "Frame" or class == "TextButton" or class == "TextLabel" or class == "TextBox" or class == "ScrollingFrame" or class == "ImageLabel" then
        o.BorderSizePixel = 0
    end
    if class == "TextButton" then o.AutoButtonColor = false o.Text = "" end
    if class == "TextLabel" or class == "ImageLabel" then o.BackgroundTransparency = 1 end
    if props then for k, v in pairs(props) do o[k] = v end end
    local written = props and props.Font and SWAP[props.Font]
    if written then
        o.Font = written
        if props.TextSize and props.TextSize < 18 then o.TextSize = props.TextSize + 2 end
    end
    if colors then for prop, key in pairs(colors) do paint(o, prop, key) end end
    o.Parent = parent
    return o
end
UI.make = make

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = r == true and UDim.new(1, 0) or UDim.new(0, r or 10)
    c.Parent = o
    return c
end
UI.corner = corner

local function stroke(o, key, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    if typeof(key) == "Color3" then s.Color = key else paint(s, "Color", key) end
    s.Parent = o
    return s
end
UI.stroke = stroke

local function pad(o, l, t, r, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0)
    p.PaddingTop = UDim.new(0, t or l or 0)
    p.PaddingRight = UDim.new(0, r or l or 0)
    p.PaddingBottom = UDim.new(0, b or t or l or 0)
    p.Parent = o
    return p
end
UI.pad = pad

local function list(o, gap, horizontal, align)
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, gap or 0)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    if horizontal then
        l.FillDirection = Enum.FillDirection.Horizontal
        l.VerticalAlignment = Enum.VerticalAlignment.Center
    end
    if align then l.HorizontalAlignment = align end
    l.Parent = o
    return l
end
UI.list = list

local function TR(s)
    if K.tr then return K.tr(s) end
    return s
end

local function label(parent, text, size, key, font, props)
    local l = make("TextLabel", parent, {
        Text = TR(text), TextSize = size or 13, Font = font or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
        Size = UDim2.new(1, 0, 0, (size or 13) + 4), AutomaticSize = Enum.AutomaticSize.Y,
    }, {TextColor3 = key or "Text"})
    if props then for k, v in pairs(props) do l[k] = v end end
    return l
end
UI.label = label

local function parentGui()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC, cg = pcall(function() local g = game:GetService("CoreGui") local _ = g.Name return g end)
    if okC and cg then return cg end
    return Players.LocalPlayer:WaitForChild("PlayerGui", 10)
end

local function screen(name, order)
    local g = Instance.new("ScreenGui")
    g.Name = name
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = order
    pcall(function() g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
    local ok = pcall(function() g.Parent = parentGui() end)
    if not ok then g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui", 10) end
    return g
end
UI.screen = screen

local function viewport()
    local cam = workspace.CurrentCamera
    local v = cam and cam.ViewportSize
    if not v or v.X < 100 or v.Y < 100 then return 800, 450 end
    return v.X, v.Y
end
UI.viewport = viewport

local atlasAsset, atlasTried
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function decode64(data)
    local map = {}
    for i = 1, 64 do map[string.byte(B64, i)] = i - 1 end
    local out, n, bits, count = {}, 0, 0, 0
    for i = 1, #data do
        local v = map[string.byte(data, i)]
        if v then
            bits = bits * 64 + v
            count = count + 1
            if count == 4 then
                n = n + 1
                out[n] = string.char(math.floor(bits / 65536) % 256, math.floor(bits / 256) % 256, bits % 256)
                bits, count = 0, 0
            end
        end
    end
    if count == 3 then
        out[n + 1] = string.char(math.floor(bits / 1024) % 256, math.floor(bits / 4) % 256)
    elseif count == 2 then
        out[n + 1] = string.char(math.floor(bits / 16) % 256)
    end
    return table.concat(out)
end

local function atlas()
    if atlasTried then return atlasAsset end
    atlasTried = true
    local ic = K.mods.icons
    if not ic then return nil end
    local ok = pcall(function()
        local getter = getcustomasset or getsynasset
        if not getter then return end
        if K.COMPAT and K.COMPAT.virtualFS then return end
        local file = "KovakHUB_icons_" .. ic.ver .. ".png"
        if not (isfile and isfile(file)) then writefile(file, decode64(ic.data)) end
        atlasAsset = getter(file)
    end)
    if not ok then atlasAsset = nil end
    return atlasAsset
end

function UI.icon(parent, name, size, key, props)
    local img = make("ImageLabel", parent, {Size = UDim2.fromOffset(size, size)})
    local ic = K.mods.icons
    local pos = ic and name and ic.map[name]
    local asset = pos and atlas()
    if asset then
        img.Image = asset
        img.ImageRectOffset = Vector2.new(pos[1], pos[2])
        img.ImageRectSize = Vector2.new(ic.cell, ic.cell)
        if typeof(key) == "Color3" then img.ImageColor3 = key else paint(img, "ImageColor3", key or "Icon") end
    else
        local dot = make("Frame", img, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(math.floor(size * 0.4), math.floor(size * 0.4))})
        if typeof(key) == "Color3" then dot.BackgroundColor3 = key else paint(dot, "BackgroundColor3", key or "Icon") end
        corner(dot, true)
    end
    if props then for k, v in pairs(props) do img[k] = v end end
    return img
end


function UI.tile(parent, name, size, color, props)
    local box = make("Frame", parent, {Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1})
    local inner = math.floor(size * 0.78)
    local ic = UI.icon(box, name, inner, color or "Icon", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    if props then for k, v in pairs(props) do box[k] = v end end
    return box, ic
end

local zones, cursorGui, cursorConn, cursorClick, hidIcon = {}, nil, nil, nil, false

function UI.addZone(frame)
    zones[#zones + 1] = frame
end

local function isPC()
    return UIS.MouseEnabled == true and UIS.KeyboardEnabled == true
end
UI.isPC = isPC

local function insideZone(x, y)
    local keep, hit = {}, false
    for _, z in ipairs(zones) do
        if z.Parent ~= nil then
            keep[#keep + 1] = z
            local shown, node = true, z
            while node do
                if node:IsA("GuiObject") and not node.Visible then shown = false break end
                if node:IsA("ScreenGui") then shown = shown and node.Enabled ~= false break end
                node = node.Parent
            end
            if shown then
                local p, sz = z.AbsolutePosition, z.AbsoluteSize
                if x >= p.X - 6 and y >= p.Y - 6 and x <= p.X + sz.X + 6 and y <= p.Y + sz.Y + 6 then hit = true end
            end
        end
    end
    zones = keep
    return hit
end

local function cursorImage()
    local ic = K.mods.icons
    local getter = getcustomasset or getsynasset
    if not ic or not ic.cursor or not getter then return nil end
    local asset
    pcall(function()
        local file = "KovakHUB_cursor_" .. ic.ver .. ".png"
        if not (isfile and isfile(file)) then writefile(file, decode64(ic.cursor)) end
        asset = getter(file)
    end)
    return asset
end

local function showIcon()
    if hidIcon then
        hidIcon = false
        pcall(function() UIS.MouseIconEnabled = true end)
    end
end

function UI.stopCursor()
    if cursorConn then cursorConn:Disconnect() cursorConn = nil end
    if cursorClick then cursorClick:Disconnect() cursorClick = nil end
    if cursorGui then cursorGui:Destroy() cursorGui = nil end
    showIcon()
end

function UI.startCursor()
    if not isPC() or (K.CFG and K.CFG.CustomCursor == false) then return end
    if cursorGui and cursorGui.Parent then return end
    UI.stopCursor()
    cursorGui = screen("KovynCursor", 2000)
    local inset = Vector2.new(0, 0)
    pcall(function() inset = game:GetService("GuiService"):GetGuiInset() end)
    local root = make("Frame", cursorGui, {Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 10})
    local halo = make("Frame", cursorGui, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Visible = false, ZIndex = 8})
    corner(halo, true)
    local hs = stroke(halo, WHITE, 2, 0.35)
    local hg = Instance.new("UIGradient")
    hg.Color = ColorSequence.new(hex("#ff5468"), hex("#ffd479"))
    hg.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0)})
    hg.Parent = hs
    local asset = cursorImage()
    if asset then
        make("ImageLabel", root, {Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(-5, -3), Image = asset, ZIndex = 12})
    else
        local tip = make("Frame", root, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = WHITE, ZIndex = 12})
        corner(tip, true)
        stroke(tip, hex("#d6303e"), 2)
        local tail = make("Frame", root, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(16, 5),
            Rotation = 45, BackgroundColor3 = hex("#ffd479"), ZIndex = 11})
        corner(tail, true)
    end
    local trail, nextDot, last, travelled = {}, 1, nil, 0
    for i = 1, 14 do
        local d = make("Frame", cursorGui, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(5, 5), Rotation = 45,
            BackgroundColor3 = (i % 2 == 0) and hex("#ffd479") or WHITE, BackgroundTransparency = 1, ZIndex = 9})
        corner(d, 2)
        trail[i] = {o = d, life = 0, x = 0, y = 0}
    end
    local hx, hy, clock = 0, 0, 0
    local function mouse()
        local ok, m = pcall(function() return UIS:GetMouseLocation() end)
        if ok then return m end
        return nil
    end
    cursorConn = RS.RenderStepped:Connect(function(dt)
        clock = clock + dt
        local m = mouse()
        if not m then return end
        local over = insideZone(m.X - inset.X, m.Y - inset.Y)
        root.Visible = over
        halo.Visible = over
        if over then
            if UIS.MouseIconEnabled then
                hidIcon = true
                pcall(function() UIS.MouseIconEnabled = false end)
            end
            root.Position = UDim2.fromOffset(m.X, m.Y)
            local k = math.min(1, dt * 16)
            hx, hy = hx + (m.X - hx) * k, hy + (m.Y - hy) * k
            halo.Position = UDim2.fromOffset(hx + 4, hy + 4)
            hg.Rotation = (clock * 260) % 360
            if last then travelled = travelled + (m - last).Magnitude end
            if travelled > 16 then
                travelled = 0
                local t = trail[nextDot]
                nextDot = nextDot % #trail + 1
                t.life, t.x, t.y = 1, m.X + 8 + math.random(-4, 4), m.Y + 12 + math.random(-4, 4)
            end
        else
            showIcon()
        end
        last = m
        for _, t in ipairs(trail) do
            if t.life > 0 then
                t.life = math.max(0, t.life - dt * 2.2)
                t.y = t.y + dt * 26
                t.o.Position = UDim2.fromOffset(t.x, t.y)
                t.o.BackgroundTransparency = 1 - t.life * 0.85
            end
        end
    end)
    cursorClick = UIS.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 or not root.Visible then return end
        local m = mouse()
        if not m then return end
        local ring = make("Frame", cursorGui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(m.X, m.Y),
            Size = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, ZIndex = 9})
        corner(ring, true)
        local st = stroke(ring, hex("#ffd479"), 2)
        tween(ring, 0.35, {Size = UDim2.fromOffset(46, 46)})
        tween(st, 0.35, {Transparency = 1})
        task.delay(0.4, function() ring:Destroy() end)
    end)
end

local inkCache = {}
local function inkAsset(name)
    local had = inkCache[name]
    if had ~= nil then return had or nil end
    local found = false
    local pack = K.mods.ink
    if pack and pack.png[name] then
        pcall(function()
            local getter = getcustomasset or getsynasset
            if not getter then return end
            if K.COMPAT and K.COMPAT.virtualFS then return end
            local file = "KovynInk_" .. pack.ver .. "_" .. name .. ".png"
            if not (isfile and isfile(file)) then writefile(file, decode64(pack.png[name])) end
            found = getter(file) or false
        end)
    end
    inkCache[name] = found
    return found or nil
end

local function tone(o, prop, key)
    if typeof(key) == "Color3" then o[prop] = key else paint(o, prop, key) end
end

local SLICED = {frame = true, paper = true}
local FALL = {check = "✓", arrow = "→", star = "*"}

local function ink(parent, name, key, props)
    local img = make("ImageLabel", parent, props)
    local asset = inkAsset(name)
    if asset then
        img.Image = asset
        tone(img, "ImageColor3", key or "Text")
        if SLICED[name] then
            img.ScaleType = Enum.ScaleType.Slice
            img.SliceCenter = Rect.new(24, 24, 72, 72)
            img.SliceScale = 0.45
        end
    elseif FALL[name] then
        local t = make("TextLabel", img, {Size = UDim2.fromScale(1, 1), Text = FALL[name], TextScaled = true, Font = BOLD, ZIndex = img.ZIndex})
        tone(t, "TextColor3", key or "Text")
    elseif name == "under" then
        local line = make("Frame", img, {Size = UDim2.new(1, -4, 0, 2), Position = UDim2.new(0, 2, 0.5, -1), ZIndex = img.ZIndex})
        tone(line, "BackgroundColor3", key or "Text")
    elseif name == "swipe" or name == "tape" or name == "paper" then
        local fill = make("Frame", img, {Size = UDim2.fromScale(1, 1), ZIndex = img.ZIndex, BackgroundTransparency = name == "paper" and 0 or 0.35})
        tone(fill, "BackgroundColor3", key or "Mark")
        corner(fill, 4)
    else
        local edge = make("Frame", img, {Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundTransparency = 1, ZIndex = img.ZIndex})
        corner(edge, (name == "circle" or name == "ring") and true or 5)
        stroke(edge, key or "Text", 2, 0)
    end
    return img
end
UI.ink = ink

local function scrap(parent, z, width, props)
    local t = ink(parent, "tape", "Accent", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(width or 74, 20), ZIndex = z or 6,
        ImageTransparency = 0.3})
    if props then for k, v in pairs(props) do t[k] = v end end
    return t
end

local toastGui, toastHolder
local toasts, lastToast = {}, {}

local function gradient(o, a, b, rotation)
    local g = Instance.new("UIGradient")
    if not a and not b then UI.blends[#UI.blends + 1] = g end
    g.Color = ColorSequence.new(a or UI.theme.Primary, b or UI.theme.Primary2)
    g.Rotation = rotation or 0
    g.Parent = o
    return g
end
UI.gradient = gradient

function UI:Notify(o)
    local title, content = tostring(o.Title or ""), tostring(o.Content or "")
    local sig = title .. "|" .. content
    local now = os.clock()
    if lastToast[sig] and now - lastToast[sig] < 3 then return end
    lastToast[sig] = now
    if not toastGui or not toastGui.Parent then
        toastGui = screen("KovynToasts", 1001)
        toastHolder = make("Frame", toastGui, {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -14),
            Size = UDim2.new(0, 252, 1, -60), BackgroundTransparency = 1})
        local l = list(toastHolder, 10)
        l.VerticalAlignment = Enum.VerticalAlignment.Bottom
        l.HorizontalAlignment = Enum.HorizontalAlignment.Right
        toasts = {}
    end
    while #toasts >= 3 do
        local old = table.remove(toasts, 1)
        old:Destroy()
    end
    local length = tonumber(o.Duration) or 4
    local wrap = make("Frame", toastHolder, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    local card = make("Frame", wrap, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(290, 0)},
        {BackgroundColor3 = "Note"})
    corner(card, 3)
    scrap(card, 6, 66, {Position = UDim2.new(0.5, 0, 0, 0)})
    local col = make("Frame", card, {Size = UDim2.new(1, -52, 0, 0), Position = UDim2.fromOffset(42, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1})
    list(col, 1)
    pad(col, 0, 11, 0, 12)
    UI.icon(card, o.Icon or "bell-ring", 18, "Primary", {Position = UDim2.fromOffset(13, 15)})
    label(col, title, 16, "Text", TITLE, {LayoutOrder = 1})
    label(col, content, 15, "Text", HAND, {LayoutOrder = 2})
    local line = make("Frame", card, {Size = UDim2.new(1, -16, 0, 2), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -3),
        BackgroundTransparency = 0.45}, {BackgroundColor3 = "Primary2"})
    toasts[#toasts + 1] = wrap
    tween(card, 0.35, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
    tween(line, length, {Size = UDim2.new(0, 0, 0, 2)}, Enum.EasingStyle.Linear)
    task.delay(length, function()
        for i, x in ipairs(toasts) do
            if x == wrap then
                table.remove(toasts, i)
                tween(card, 0.3, {Position = UDim2.fromOffset(290, 0)})
                task.delay(0.32, function() wrap:Destroy() end)
                break
            end
        end
    end)
end

function UI.dots(parent, onRed, onYellow, onGreen)
    local row = make("Frame", parent, {Size = UDim2.fromOffset(78, 30), Position = UDim2.fromOffset(8, 5), BackgroundTransparency = 1})
    local out = {}
    for i, def in ipairs({{hex("#ff8f86"), "x", onRed}, {hex("#ffd75e"), "-", onYellow}, {hex("#8fdc8a"), "+", onGreen}}) do
        local hit = make("TextButton", row, {Size = UDim2.fromOffset(26, 30), Position = UDim2.fromOffset((i - 1) * 25, 0), BackgroundTransparency = 1, ZIndex = 5})
        local dot = make("Frame", hit, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(17, 17), BackgroundColor3 = def[1], ZIndex = 5})
        corner(dot, true)
        ink(dot, "ring", INK, {Size = UDim2.new(1, 9, 1, 3), Position = UDim2.fromOffset(-5, -2), ZIndex = 6, ImageTransparency = 0.25})
        make("TextLabel", dot, {Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, -1), Text = def[2], TextSize = 14,
            Font = BOLD, TextColor3 = INK, ZIndex = 7})
        hit.MouseEnter:Connect(function() tween(dot, 0.12, {Size = UDim2.fromOffset(20, 20)}) end)
        hit.MouseLeave:Connect(function() tween(dot, 0.18, {Size = UDim2.fromOffset(17, 17)}) end)
        hit.MouseButton1Click:Connect(function()
            tween(dot, 0.08, {Size = UDim2.fromOffset(13, 13)})
            task.delay(0.09, function() tween(dot, 0.2, {Size = UDim2.fromOffset(17, 17)}, Enum.EasingStyle.Back) end)
            if def[3] then def[3]() end
        end)
        out[i] = hit
    end
    return row, out
end

function UI.emblem(parent, size, z, image)
    z = z or 20
    local holder = make("Frame", parent, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = z})
    local core = make("Frame", holder, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size - 4, size - 4), ZIndex = z, BackgroundColor3 = Color3.new(1, 1, 1)})
    corner(core, true)
    if image then
        local pic = make("ImageLabel", core, {Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), Image = image,
            ScaleType = Enum.ScaleType.Crop, ZIndex = z + 1})
        corner(pic, true)
    else
        make("TextLabel", core, {Size = UDim2.fromScale(1, 1), Text = "K", TextSize = math.floor(size * 0.55), Font = TITLE, TextColor3 = INK, ZIndex = z + 1})
    end
    local rim = make("Frame", core, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z + 2})
    corner(rim, true)
    stroke(rim, "Primary", 2)
    scrap(holder, z + 3, math.floor(size * 0.6), {Position = UDim2.new(0.5, 0, 0, 3)})
    local function spin(t)
        holder.Rotation = math.sin(t * 1.6) * 5
    end
    return holder, spin
end

local function fire(e, v)
    local cb = e.cfg.Callback
    if type(cb) ~= "function" then return end
    task.spawn(function()
        local ok, err = pcall(cb, v)
        if not ok and K.logError then K.logError("Menu " .. tostring(e.cfg.Title or "?"), err) end
    end)
end

local Element = {}
Element.__index = Element

function Element:SetOptions(fields)
    self.options = fields
    if not fields then self.expanded = false end
    if self.refreshMore then self.refreshMore() end
end

function Element:SetDesc(t)
    self.desc = t ~= nil and tostring(t) or ""
    if self.descLabel then
        self.descLabel.Text = TR(self.desc)
        self.descLabel.Visible = self.desc ~= ""
    end
end

function Element:SetTitle(t)
    self.title = tostring(t)
    if self.titleLabel then self.titleLabel.Text = TR(self.title) end
end

function Element:Set(v, silent)
    local k = self.kind
    if k == "Toggle" then
        v = v and true or false
        self.userOn = v
        if v == self.value then return end
        self.value = v
    elseif k == "Slider" then
        v = tonumber(v)
        if not v then return end
        local step = self.step
        v = math.floor((v - self.min) / step + 0.5) * step + self.min
        v = math.max(self.min, math.min(self.max, v))
        v = math.floor(v * 1000 + 0.5) / 1000
        if v == self.value then return end
        self.value = v
    elseif k == "Dropdown" then
        self.value = v
    elseif k == "Input" then
        self.value = tostring(v or "")
    else
        return
    end
    if self.repaint then self.repaint() end
    if not silent then fire(self, self.value) end
end

function Element:Select(v) self:Set(v) end

function Element:Refresh(values)
    if self.kind ~= "Dropdown" then return end
    self.values = values or {}
    local found = false
    for _, x in ipairs(self.values) do if x == self.value then found = true break end end
    if not found then self.value = self.values[1] end
    if self.close then self.close() end
    if self.repaint then self.repaint() end
end

function Element:Destroy()
    for i, x in ipairs(self.section.items) do
        if x == self then table.remove(self.section.items, i) break end
    end
    if self.frame then self.frame:Destroy() self.frame = nil end
end

local CATS = {
    {id = "inicio", pt = "Início", en = "Home", icon = "house", subs = {
        {id = "painel", pt = "Painel", en = "Panel"}, {id = "conta", pt = "Conta", en = "Account"}, {id = "social", pt = "Comunidade", en = "Community"}}},
    {id = "combate", pt = "Combate", en = "Combat", icon = "swords", subs = {
        {id = "ataque", pt = "Ataque", en = "Attack"}, {id = "defesa", pt = "Defesa", en = "Defense"}, {id = "alvo", pt = "Alvo e hitbox", en = "Target & hitbox"},
        {id = "dash", pt = "Dash", en = "Dash"}}},
    {id = "techs", pt = "Techs", en = "Techs", icon = "legit", subs = {
        {id = "legit", pt = "Legit", en = "Legit"}, {id = "auto", pt = "Automáticas", en = "Automatic"}, {id = "gravar", pt = "Gravar e estúdio", en = "Record & studio"},
        {id = "lib", pt = "Biblioteca", en = "Library"}}},
    {id = "mover", pt = "Mover", en = "Move", icon = "wind", subs = {
        {id = "andar", pt = "Movimento", en = "Movement"}, {id = "tp", pt = "Teleporte e servidor", en = "Teleport & server"}}},
    {id = "farm", pt = "Farm", en = "Farm", icon = "gift", subs = {
        {id = "natal", pt = "Natal", en = "Christmas"}, {id = "auto", pt = "Auto Farm", en = "Auto Farm"}, {id = "lixo", pt = "Trashcan", en = "Trashcan"},
        {id = "build", pt = "Construção", en = "Build"}}},
    {id = "visual", pt = "Visual", en = "Visual", icon = "eye", subs = {
        {id = "mundo", pt = "Mundo e ESP", en = "World & ESP"}, {id = "char", pt = "Personagem", en = "Character"}, {id = "hud", pt = "HUD", en = "HUD"}}},
    {id = "diversao", pt = "Diversão", en = "Fun", icon = "party-popper", subs = {
        {id = "troll", pt = "Troll", en = "Troll"}, {id = "shows", pt = "Shows", en = "Shows"}, {id = "duelo", pt = "Duelos", en = "Duels"},
        {id = "arcade", pt = "Arcade", en = "Arcade"}}},
    {id = "ajustes", pt = "Ajustes", en = "Settings", icon = "sliders-horizontal", subs = {
        {id = "cal", pt = "Calibração", en = "Calibration"}, {id = "ui", pt = "Interface", en = "Interface"}, {id = "prot", pt = "Proteção", en = "Shield"},
        {id = "ultra", pt = "Ultra", en = "Ultra"}}},
}

local HOME = {
    home = "inicio/painel", search = "inicio/painel", legit = "techs/legit", xmas = "farm/natal", combat = "combate/ataque",
    power = "combate/ataque", assist = "combate/dash", arena = "farm/auto", trash = "farm/lixo", shield = "ajustes/prot",
    techs = "techs/auto", tl = "techs/lib", sets = "visual/char", emotes = "visual/char", move = "mover/andar", vis = "visual/mundo",
    live = "visual/hud", arcade = "diversao/arcade", fun = "diversao/shows", troll = "diversao/troll", prem = "combate/ataque",
    exec = "inicio/conta", duel = "diversao/duelo", cal = "ajustes/cal", delta = "ajustes/cal", acc = "inicio/conta",
    discord = "inicio/social", ultra = "ajustes/ultra", preview = "inicio/conta",
}

local RULES = {
    home = {{"avatar", "visual/char"}, {"skins", "visual/char", -10}, {"roda", "ajustes/ui"}, {"notifica", "ajustes/ui"},
        {"compartilhar", "ajustes/ui"}, {"atalhos", "ajustes/ui"}},
    xmas = {{"brincadeiras", "diversao/shows"}, {"constru", "farm/build"}},
    combat = {{"anti-hitbox", "combate/defesa", -30}, {"invis", "combate/defesa", -20}, {"block", "combate/defesa", -10}, {"backdash", "combate/dash"},
        {"lock-on", "combate/alvo", -10}, {"marcadores", "visual/mundo"}, {"animacao do m1", "visual/char"}, {"auto farm", "farm/auto"},
        {"void trap", "combate/alvo"}, {"true down slam", "techs/auto"}, {"emote dash", "combate/dash"}, {"magnet de dash", "combate/dash"},
        {"caminho desenhado", "techs/gravar"}, {"desbloquear", "visual/char"}, {"seguir / tp", "mover/tp"}},
    power = {{"dash sem", "combate/dash"}, {"slam lay", "techs/auto"}, {"sky ghost", "combate/defesa", -15}, {"mobile / pc", "ajustes/ui"}, {"utilidades", "ajustes/ui"}, {"ferramentas", "ajustes/ui"},
        {"esquiva", "combate/defesa"}, {"whitelist", "combate/alvo"}},
    assist = {{"camlock", "combate/alvo"}, {"huds", "visual/hud"}, {"ferramentas", "ajustes/ui"}},
    arena = {{"hitbox", "combate/alvo"}, {"desempenho", "ajustes/ui"}, {"punicao", "combate/ataque"}, {"fuga de ult", "combate/defesa"},
        {"trajet", "techs/gravar"}, {"teleporte", "mover/tp"}},
    techs = {{"gravadas", "techs/gravar"}, {"gravar tech", "techs/gravar"}, {"estúdio", "techs/gravar"}, {"guia", "techs/lib"},
        {"dash: checagem", "combate/dash"}, {"dash e movimento", "combate/dash"}, {"visual local", "visual/char"}},
    move = {{"proteção", "ajustes/prot"}, {"teleporte", "mover/tp"}, {"servidor", "mover/tp"}, {"atalhos do mapa", "mover/tp"}},
    vis = {{"contador de dano", "visual/hud"}, {"aparência do hub", "ajustes/ui"}},
    prem = {{"radar", "visual/hud"}, {"pontos salvos", "mover/tp"}, {"seu estilo", "visual/char"}, {"bloqueado", "inicio/conta"}},
    ultra = {{"defesa", "combate/defesa"}, {"visual", "visual/mundo"}, {"combate", "combate/ataque"}, {"movimento", "mover/andar"},
        {"status", "visual/hud"}, {"sessão", "ajustes/ui"}, {"desempenho", "ajustes/ui"}},
    arcade = {{"botões de tech", "techs/auto"}},
}

local ACCENTS = {["á"] = "a", ["à"] = "a", ["ã"] = "a", ["â"] = "a", ["é"] = "e", ["ê"] = "e", ["í"] = "i", ["ó"] = "o", ["ô"] = "o",
    ["õ"] = "o", ["ú"] = "u", ["ç"] = "c"}

local function plain(s)
    s = string.lower(tostring(s or ""))
    for from, to in pairs(ACCENTS) do s = string.gsub(s, from, to) end
    return s
end

local function english()
    return K.getLang and K.getLang() == "en"
end

UI.plain, UI.english = plain, english

local function word(def) return english() and def.en or def.pt end

local function hairline(parent, order)
    return make("Frame", parent, {Size = UDim2.new(1, -4, 0, 1), LayoutOrder = order, BackgroundTransparency = 0.1}, {BackgroundColor3 = "Rule"})
end

local function holderFor(body, e)
    local holder = make("Frame", body, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = e.order})
    list(holder, 0, false, Enum.HorizontalAlignment.Center)
    e.frame, e.holder = holder, holder
    local rule = hairline(holder, 3)
    rule.Name = "Rule"
    return holder
end

local GUTTER = 44

local function rowBase(body, e, button)
    local row = make(button and "TextButton" or "Frame", holderFor(body, e), {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1, BackgroundTransparency = 1}, {BackgroundColor3 = "Mark"})
    if button then
        row.MouseEnter:Connect(function() tween(row, 0.12, {BackgroundTransparency = 0.9}) end)
        row.MouseLeave:Connect(function() tween(row, 0.18, {BackgroundTransparency = 1}) end)
    end
    return row
end

local function isTouch(input) return input.UserInputType == Enum.UserInputType.Touch end
local function isPress(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or isTouch(input) end

local function slide(win, hit, fromX, grab, release)
    hit.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        local sx, sy = input.Position.X, input.Position.Y
        local engaged, dropped = false, false
        local function engage()
            engaged = true
            win.content.ScrollingEnabled = false
            if grab then grab() end
        end
        win.dragInput = input
        win.drag = function(x, y)
            if dropped then return end
            if not engaged then
                local dx, dy = math.abs(x - sx), math.abs(y - sy)
                if dy > 8 and dy >= dx then dropped = true return end
                if dx <= 8 then return end
                engage()
            end
            fromX(x)
        end
        win.dragEnd = function()
            if not engaged and not dropped then fromX(sx) end
            if release then release() end
        end
        if not isTouch(input) then engage() fromX(sx) end
    end)
end

local function optionRow(win, parent, f, order)
    if f.note then
        label(parent, f.note, 14, "Text", HAND, {LayoutOrder = order})
        return
    end
    if f.min then
        local row = make("Frame", parent, {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = order})
        label(row, f.label, 14, "Text", HAND, {Size = UDim2.new(1, -60, 0, 17), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false,
            TextTruncate = Enum.TextTruncate.AtEnd})
        local val = label(row, "", 15, "Primary", BOLD, {Size = UDim2.fromOffset(56, 17), Position = UDim2.new(1, -56, 0, 0),
            AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right})
        local hit = make("TextButton", row, {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 18), BackgroundTransparency = 1})
        local bar = make("Frame", hit, {Size = UDim2.new(1, -14, 0, 2), Position = UDim2.new(0, 7, 0.5, -1), BackgroundTransparency = 0.2}, {BackgroundColor3 = "Icon"})
        local fill = make("Frame", bar, {Size = UDim2.fromScale(0, 1), Position = UDim2.fromOffset(0, -2)}, {BackgroundColor3 = "Primary"})
        fill.Size = UDim2.new(0, 0, 0, 5)
        corner(fill, true)
        local knob = make("Frame", bar, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(13, 13)},
            {BackgroundColor3 = "Element"})
        corner(knob, true)
        stroke(knob, "Primary", 2)
        local step = f.step or 0.01
        local function show(v)
            v = tonumber(v) or f.min
            local span = f.max - f.min
            local a = span ~= 0 and math.max(0, math.min(1, (v - f.min) / span)) or 0
            fill.Size = UDim2.new(a, 0, 0, 5)
            knob.Position = UDim2.fromScale(a, 0.5)
            val.Text = tostring(math.floor(v * 1000 + 0.5) / 1000)
        end
        show(f.get and f.get())
        slide(win, hit, function(x)
            local w = bar.AbsoluteSize.X
            if w <= 0 then return end
            local a = math.max(0, math.min(1, (x - bar.AbsolutePosition.X) / w))
            local v = math.floor((f.min + (f.max - f.min) * a) / step + 0.5) * step
            v = math.max(f.min, math.min(f.max, v))
            show(v)
            if f.set then f.set(v) end
        end)
        return
    end
    local btn = make("TextButton", parent, {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = order})
    ink(btn, "frame", "Icon", {Size = UDim2.fromScale(1, 1)})
    local text = make("TextLabel", btn, {Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), TextSize = 15, Font = HAND,
        TextTruncate = Enum.TextTruncate.AtEnd}, {TextColor3 = "Text"})
    local function caption()
        local s = TR(tostring(f.label))
        if f.list and f.get then s = s .. ":  " .. TR(tostring(f.get())) end
        text.Text = s
    end
    caption()
    btn.MouseButton1Click:Connect(function()
        if f.list then
            local now, at = f.get and f.get(), 0
            for i, v in ipairs(f.list) do if v == now then at = i end end
            if f.set then f.set(f.list[at % #f.list + 1]) end
            caption()
        elseif f.fn then
            task.spawn(f.fn)
        end
    end)
end

local function drawer(win, e)
    if e.drawerFrame then e.drawerFrame:Destroy() e.drawerFrame = nil end
    if not e.expanded or not e.holder then return end
    local d = make("Frame", e.holder, {Size = UDim2.new(1, -GUTTER, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2},
        {BackgroundColor3 = "Note"})
    corner(d, 3)
    e.drawerFrame = d
    pad(d, 12, 10, 12, 12)
    list(d, 7)
    if (e.desc or "") ~= "" then label(d, e.desc, 14, "Text", HAND, {LayoutOrder = 1}) end
    for i, f in ipairs(e.options or {}) do optionRow(win, d, f, i + 1) end
end

local function moreButton(win, row, e)
    if e.more then e.more:Destroy() e.more = nil end
    local hasOptions = e.options and #e.options > 0
    if not hasOptions and #(e.desc or "") <= 78 then return end
    local more = make("TextButton", row, {Size = UDim2.fromOffset(60, 28), Position = UDim2.new(1, -62, 0, 5), BackgroundTransparency = 1, ZIndex = 4})
    e.more = more
    local word_ = hasOptions and (english() and "adjust" or "ajustar") or (english() and "read" or "ler")
    make("TextLabel", more, {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 3), Text = word_, TextSize = 15, Font = HAND, ZIndex = 4},
        {TextColor3 = hasOptions and "Primary" or "Muted"})
    ink(more, "under", hasOptions and "Primary" or "Muted", {Size = UDim2.new(1, -14, 0, 7), Position = UDim2.fromOffset(7, 19), ZIndex = 4})
    more.MouseButton1Click:Connect(function()
        e.expanded = not e.expanded
        drawer(win, e)
    end)
end

local function titleWithMark(col, e, size)
    local holder = make("Frame", col, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
    local swipe = ink(holder, "swipe", "Mark", {Size = UDim2.new(0, 0, 1, 0), Position = UDim2.fromOffset(-4, 1), ImageTransparency = 0.1, Visible = false})
    e.titleLabel = label(holder, e.title, size or 17, "Text", HAND, {ZIndex = 2})
    return swipe
end

local function descUnder(col, e, win, order)
    local long = #(e.desc or "") > (win.narrow and 34 or 58)
    e.descLabel = label(col, e.desc or "", 13, "Muted", HAND, {LayoutOrder = order or 2, Size = UDim2.new(1, 0, 0, long and 28 or 15),
        AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top})
    e.descLabel.Visible = (e.desc or "") ~= ""
end

local function column(row, left, right)
    local col = make("Frame", row, {Size = UDim2.new(1, -(left + right), 0, 0), Position = UDim2.fromOffset(left, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    list(col, 0)
    pad(col, 0, 8, 0, 9)
    return col
end

local function arrowTo(img, name)
    local ic = K.mods.icons
    local p = ic and ic.map[name]
    if p and img.Image ~= "" then img.ImageRectOffset = Vector2.new(p[1], p[2]) end
end

local RENDER = {}

function RENDER.Toggle(win, body, e)
    local row = rowBase(body, e, true)
    e.row = row
    local box = make("Frame", row, {Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(4, 6), BackgroundTransparency = 1})
    ink(box, "box", "Icon", {Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(2, 2)})
    local clip = make("Frame", box, {Size = UDim2.fromOffset(0, 34), Position = UDim2.fromOffset(1, -3), BackgroundTransparency = 1, ClipsDescendants = true})
    ink(clip, "check", "Primary", {Size = UDim2.fromOffset(34, 34), ZIndex = 2})
    local col = column(row, GUTTER, 66)
    local swipe = titleWithMark(col, e, 17)
    descUnder(col, e, win)
    local function set(instant)
        local on = e.value
        local wide = 0
        if on then
            local bounds = e.titleLabel.TextBounds
            wide = math.min(math.max((bounds and bounds.X or 0), 24) + 10, 320)
        end
        swipe.Visible = on
        if instant then
            clip.Size = UDim2.fromOffset(on and 34 or 0, 34)
            swipe.Size = UDim2.new(0, wide, 1, 0)
        else
            if on then swipe.Size = UDim2.new(0, 0, 1, 0) end
            tween(clip, 0.22, {Size = UDim2.fromOffset(on and 34 or 0, 34)}, Enum.EasingStyle.Quad)
            tween(swipe, 0.3, {Size = UDim2.new(0, wide, 1, 0)}, Enum.EasingStyle.Quad)
        end
    end
    set(true)
    e.repaint = set
    e.titleLabel:GetPropertyChangedSignal("TextBounds"):Connect(function() if e.value then set(true) end end)
    e.refreshMore = function() moreButton(win, row, e) drawer(win, e) end
    e.refreshMore()
    if UI.attach then UI.attach(win, row, e) end
    row.MouseButton1Click:Connect(function()
        if os.clock() - (e.held or 0) < 0.6 then return end
        e:Set(not e.value)
    end)
end

function RENDER.Button(win, body, e)
    local row = rowBase(body, e, true)
    e.row = row
    ink(row, "arrow", "Primary2", {Size = UDim2.fromOffset(30, 22), Position = UDim2.fromOffset(5, 11)})
    local col = column(row, GUTTER, 66)
    local swipe = titleWithMark(col, e, 17)
    ink(col, "under", "Primary2", {Size = UDim2.fromOffset(96, 7), LayoutOrder = 2})
    descUnder(col, e, win, 3)
    e.repaint = function() end
    e.refreshMore = function() moreButton(win, row, e) drawer(win, e) end
    e.refreshMore()
    if UI.attach then UI.attach(win, row, e) end
    row.MouseButton1Click:Connect(function()
        if os.clock() - (e.held or 0) < 0.6 then return end
        swipe.Visible = true
        swipe.Size = UDim2.new(0, 0, 1, 0)
        swipe.ImageTransparency = 0.1
        local bounds = e.titleLabel.TextBounds
        tween(swipe, 0.2, {Size = UDim2.new(0, math.max((bounds and bounds.X or 0), 24) + 10, 1, 0)}, Enum.EasingStyle.Quad)
        task.delay(0.5, function() if swipe.Parent then swipe.Visible = false end end)
        fire(e)
    end)
end

function RENDER.Slider(win, body, e)
    local wrap = holderFor(body, e)
    local hit = make("TextButton", wrap, {Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = 1})
    e.titleLabel = label(hit, e.title, 17, "Text", HAND, {Position = UDim2.fromOffset(GUTTER, 5), Size = UDim2.new(1, -GUTTER - 76, 0, 20),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    local val = label(hit, "", 19, "Primary", BOLD, {Position = UDim2.new(1, -74, 0, 4), Size = UDim2.fromOffset(66, 22),
        AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right})
    local bar = make("Frame", hit, {Size = UDim2.new(1, -GUTTER - 14, 0, 2), Position = UDim2.fromOffset(GUTTER, 38), BackgroundTransparency = 0.15},
        {BackgroundColor3 = "Icon"})
    for i = 0, 10 do
        make("Frame", bar, {Size = UDim2.fromOffset(1, (i % 5 == 0) and 9 or 5), Position = UDim2.new(i / 10, 0, 0, -((i % 5 == 0) and 4 or 2)),
            BackgroundTransparency = 0.4}, {BackgroundColor3 = "Icon"})
    end
    local fill = make("Frame", bar, {Size = UDim2.new(0, 0, 0, 9), Position = UDim2.fromOffset(0, -4), BackgroundTransparency = 0.2}, {BackgroundColor3 = "Mark"})
    corner(fill, true)
    local knob = make("Frame", bar, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(15, 15), ZIndex = 3},
        {BackgroundColor3 = "Element"})
    corner(knob, true)
    stroke(knob, "Primary", 2)
    local function set()
        local span = e.max - e.min
        local a = span ~= 0 and (e.value - e.min) / span or 0
        a = math.max(0, math.min(1, a))
        fill.Size = UDim2.new(a, 0, 0, 9)
        knob.Position = UDim2.fromScale(a, 0.5)
        val.Text = tostring(e.value)
    end
    set()
    e.repaint = set
    slide(win, hit, function(x)
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end
        local a = math.max(0, math.min(1, (x - bar.AbsolutePosition.X) / w))
        e:Set(e.min + (e.max - e.min) * a)
    end, function() tween(knob, 0.1, {Size = UDim2.fromOffset(21, 21)}) end,
    function() tween(knob, 0.15, {Size = UDim2.fromOffset(15, 15)}) end)
end

function RENDER.Dropdown(win, body, e)
    local wrap = holderFor(body, e)
    local row = make("TextButton", wrap, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
    local col = column(row, GUTTER, 144)
    e.titleLabel = label(col, e.title, 17, "Text", HAND)
    local chip = make("Frame", row, {Size = UDim2.fromOffset(134, 28), Position = UDim2.new(1, -138, 0, 7)}, {BackgroundColor3 = "Element"})
    corner(chip, 3)
    stroke(chip, "Outline", 1, 0.3)
    make("Frame", chip, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 5), BackgroundTransparency = 0.3}, {BackgroundColor3 = "Margin"})
    local current = label(chip, "", 15, "Text", HAND, {Size = UDim2.new(1, -28, 1, -6), AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.fromOffset(8, 6), TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    local arrow = UI.icon(chip, "chevron-down", 12, "Icon", {Position = UDim2.new(1, -18, 0, 11)})
    local panel
    local function set() current.Text = e.value ~= nil and TR(tostring(e.value)) or "-" end
    set()
    e.repaint = set
    e.close = function()
        if panel then panel:Destroy() panel = nil arrowTo(arrow, "chevron-down") end
    end
    row.MouseButton1Click:Connect(function()
        if panel then e.close() return end
        arrowTo(arrow, "chevron-up")
        panel = make("ScrollingFrame", wrap, {Size = UDim2.new(1, -GUTTER, 0, math.min(math.max(#e.values, 1) * 31, 170)), LayoutOrder = 2,
            BackgroundTransparency = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y},
            {BackgroundColor3 = "Element"})
        corner(panel, 3)
        list(panel, 0, false, Enum.HorizontalAlignment.Center)
        for i, v in ipairs(e.values) do
            local opt = make("TextButton", panel, {Size = UDim2.new(1, -6, 0, 31), LayoutOrder = i, BackgroundTransparency = v == e.value and 0.45 or 1},
                {BackgroundColor3 = "Mark"})
            make("TextLabel", opt, {Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), Text = TR(tostring(v)), TextSize = 16, Font = HAND,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, {TextColor3 = "Text"})
            make("Frame", opt, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1)}, {BackgroundColor3 = "Rule"})
            opt.MouseButton1Click:Connect(function()
                e.close()
                e:Set(v)
            end)
        end
    end)
end

function RENDER.Input(win, body, e)
    local row = rowBase(body, e, false)
    list(row, 3)
    pad(row, GUTTER, 8, 8, 9)
    local top = make("Frame", row, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
    e.titleLabel = label(top, e.title, 17, "Text", HAND)
    if e.desc and e.desc ~= "" then e.descLabel = label(row, e.desc, 13, "Muted", HAND, {LayoutOrder = 2}) end
    local box = make("TextBox", row, {Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 3, ClearTextOnFocus = false, TextSize = 16,
        Font = HAND, Text = e.value or "", PlaceholderText = TR(tostring(e.cfg.Placeholder or "")), TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1}, {TextColor3 = "Text", PlaceholderColor3 = "Muted"})
    local line = ink(row, "under", "Icon", {Size = UDim2.new(1, 0, 0, 8), LayoutOrder = 4})
    local before = e.value
    box.Focused:Connect(function() before = box.Text if line.Image ~= "" then line.ImageColor3 = UI.theme.Primary end end)
    box.FocusLost:Connect(function(enter)
        if line.Image ~= "" then line.ImageColor3 = UI.theme.Icon end
        e.value = box.Text
        if enter or box.Text ~= before then fire(e, e.value) end
    end)
    e.repaint = function() box.Text = e.value or "" end
end

function RENDER.Paragraph(win, body, e)
    local row = rowBase(body, e, false)
    list(row, 6)
    pad(row, GUTTER, 9, 8, 10)
    local c = e.cfg
    if c.Thumbnail then
        local mat = make("Frame", row, {Size = UDim2.new(1, 0, 0, (tonumber(c.ThumbnailSize) or 120) + 12), BackgroundColor3 = WHITE, LayoutOrder = 1})
        make("ImageLabel", mat, {Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), Image = c.Thumbnail, ScaleType = Enum.ScaleType.Crop})
        scrap(mat, 4, 70, {Position = UDim2.new(0.5, 0, 0, 2)})
    end
    local line = make("Frame", row, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2})
    local left = 0
    if c.Image then
        local size = tonumber(c.ImageSize) or 30
        if tostring(c.Image):find("://", 1, true) then
            make("ImageLabel", line, {Size = UDim2.fromOffset(size, size), Image = c.Image})
        else
            size = 20
            UI.icon(line, c.Image, size, "Icon")
        end
        left = size + 10
    end
    local col = make("Frame", line, {Size = UDim2.new(1, -left, 0, 0), Position = UDim2.fromOffset(left, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    list(col, 1)
    e.titleLabel = label(col, e.title, 17, "Primary", BOLD, {LayoutOrder = 1})
    e.descLabel = label(col, e.desc or "", 15, "Text", HAND, {LayoutOrder = 2})
    e.descLabel.Visible = (e.desc or "") ~= ""
    if c.Buttons then
        local bar = make("Frame", row, {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 3})
        list(bar, 8, true)
        for i, b in ipairs(c.Buttons) do
            local btn = make("TextButton", bar, {Size = UDim2.new(1 / #c.Buttons, -6, 1, 0), BackgroundTransparency = 1, LayoutOrder = i})
            ink(btn, "frame", "Primary", {Size = UDim2.fromScale(1, 1)})
            make("TextLabel", btn, {Size = UDim2.new(1, -10, 1, 0), Position = UDim2.fromOffset(5, 0), Text = TR(tostring(b.Title)), TextSize = 16,
                Font = BOLD, TextTruncate = Enum.TextTruncate.AtEnd}, {TextColor3 = "Primary"})
            btn.MouseButton1Click:Connect(function() if b.Callback then task.spawn(b.Callback) end end)
        end
    end
end

function RENDER.Swatches(win, body, e)
    local row = rowBase(body, e, false)
    list(row, 8)
    pad(row, GUTTER, 9, 8, 12)
    e.titleLabel = label(row, e.title, 17, "Text", HAND, {LayoutOrder = 1})
    local strip = make("Frame", row, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2})
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(32, 32)
    grid.CellPadding = UDim2.fromOffset(7, 7)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = strip
    local rings = {}
    local function set()
        for name, ring in pairs(rings) do ring.Visible = name == e.value end
    end
    for i, c in ipairs(e.cfg.Colors or {}) do
        local cell = make("TextButton", strip, {LayoutOrder = i, BackgroundTransparency = 1})
        local dot = make("Frame", cell, {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = WHITE})
        corner(dot, true)
        gradient(dot, c[2], c[3], 45)
        rings[c[1]] = ink(cell, "ring", "Text", {Size = UDim2.new(1, 6, 1, 0), Position = UDim2.fromOffset(-3, 0), Visible = false, ZIndex = 3})
        cell.MouseButton1Click:Connect(function()
            e.value = c[1]
            set()
            fire(e, c[1])
        end)
    end
    set()
    e.repaint = set
end

local Section = {}
Section.__index = Section

local function renderItem(sec, e)
    local ok, err = pcall(function()
        if e.kind == "Custom" then
            local holder = make("Frame", sec.body, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, LayoutOrder = e.order})
            e.frame = holder
            e.builder(holder)
        else
            RENDER[e.kind](sec.tab.win, sec.body, e)
        end
    end)
    if not ok and K.log then K.log("menu " .. tostring(e.title) .. ": " .. tostring(err)) end
end

local function renderBody(sec)
    if sec.rendered then return end
    sec.rendered = true
    for _, e in ipairs(sec.items) do renderItem(sec, e) end
end

local function add(sec, kind, cfg)
    cfg = cfg or {}
    sec.count = sec.count + 1
    local e = setmetatable({kind = kind, cfg = cfg, section = sec, order = sec.count, title = tostring(cfg.Title or ""),
        desc = cfg.Desc ~= nil and tostring(cfg.Desc) or nil}, Element)
    if kind == "Toggle" then
        local v = cfg.Value
        if v == nil then v = cfg.Default end
        e.value = v and true or false
    elseif kind == "Slider" then
        local v = type(cfg.Value) == "table" and cfg.Value or {}
        e.min, e.max = tonumber(v.Min) or 0, tonumber(v.Max) or 100
        e.step = tonumber(cfg.Step) or 1
        if e.step <= 0 then e.step = 1 end
        e.value = math.max(e.min, math.min(e.max, tonumber(v.Default) or e.min))
    elseif kind == "Dropdown" then
        e.values = cfg.Values or {}
        e.value = cfg.Value
    elseif kind == "Input" then
        e.value = cfg.Value ~= nil and tostring(cfg.Value) or ""
    elseif kind == "Swatches" then
        e.value = cfg.Value
    end
    sec.items[#sec.items + 1] = e
    if sec.rendered then renderItem(sec, e) end
    return e
end

function Section:Toggle(cfg) return add(self, "Toggle", cfg) end
function Section:Button(cfg) return add(self, "Button", cfg) end
function Section:Slider(cfg) return add(self, "Slider", cfg) end
function Section:Dropdown(cfg) return add(self, "Dropdown", cfg) end
function Section:Input(cfg) return add(self, "Input", cfg) end
function Section:Paragraph(cfg) return add(self, "Paragraph", cfg) end
function Section:Swatches(cfg) return add(self, "Swatches", cfg) end

local Tab = {}
Tab.__index = Tab

local Window = {}
Window.__index = Window
UI.Window = Window

local function renderSection(sec, column_)
    if sec.frame then
        sec.frame.Parent = column_
        return
    end
    local win = sec.tab.win
    if sec.custom then
        local holder = make("Frame", column_, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = sec.order})
        sec.frame = holder
        local ok, err = pcall(sec.custom, holder, win)
        if not ok and K.log then K.log("menu painel: " .. tostring(err)) end
        return
    end
    local card = make("Frame", column_, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = sec.order})
    sec.frame = card
    list(card, 2)
    local head = make("TextButton", card, {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 1})
    ink(head, "star", "Primary2", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(12, 8)})
    local title = label(head, sec.title, 17, "Text", TITLE, {Size = UDim2.new(1, -GUTTER - 70, 0, 22), Position = UDim2.fromOffset(GUTTER, 4),
        AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false})
    local under = ink(head, "under", "Primary", {Size = UDim2.fromOffset(120, 9), Position = UDim2.fromOffset(GUTTER, 26)})
    local function fit()
        local bounds = title.TextBounds
        if bounds and bounds.X > 0 then under.Size = UDim2.fromOffset(math.min(bounds.X + 8, 300), 9) end
    end
    fit()
    title:GetPropertyChangedSignal("TextBounds"):Connect(fit)
    local count = make("Frame", head, {Size = UDim2.fromOffset(28, 22), Position = UDim2.new(1, -60, 0.5, -11), Visible = false, BackgroundTransparency = 1})
    ink(count, "ring", "Primary2", {Size = UDim2.fromScale(1, 1)})
    sec.countBadge = count
    sec.countText = label(count, "", 14, "Primary2", BOLD, {Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None,
        TextXAlignment = Enum.TextXAlignment.Center})
    local arrow = UI.icon(head, sec.opened and "chevron-up" or "chevron-down", 15, "Icon", {Position = UDim2.new(1, -24, 0.5, -7)})
    local body = make("Frame", card, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2,
        Visible = sec.opened})
    list(body, 0)
    sec.body = body
    sec.setOpen = function(open)
        sec.opened = open
        if open then renderBody(sec) end
        body.Visible = open
        arrowTo(arrow, open and "chevron-up" or "chevron-down")
    end
    head.MouseButton1Click:Connect(function() sec.setOpen(not sec.opened) end)
    if sec.opened then renderBody(sec) end
end

local function weight(sec)
    if sec.custom then return 420 end
    if not sec.opened then return 50 end
    return 50 + #sec.items * 42
end

function Window:renderPage(sub)
    local page = sub.page
    if not page then
        page = make("Frame", self.content, {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false})
        list(page, 8)
        sub.page = page
        if sub.cat.def.id == "inicio" and sub.def.id == "painel" and self.banner then
            local box = make("Frame", page, {Size = UDim2.new(1, 0, 0, 132), LayoutOrder = 0, BackgroundTransparency = 1})
            local photo = make("Frame", box, {Size = UDim2.fromOffset(188, 120), Position = UDim2.fromOffset(GUTTER, 9), BackgroundColor3 = WHITE})
            stroke(photo, "Outline", 1, 0.5)
            make("ImageLabel", photo, {Size = UDim2.new(1, -14, 1, -30), Position = UDim2.fromOffset(7, 7), Image = self.banner, ScaleType = Enum.ScaleType.Crop})
            make("TextLabel", photo, {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -22), Text = "kovyn hub", TextSize = 16, Font = TITLE,
                TextColor3 = INK})
            scrap(photo, 4, 74, {Position = UDim2.new(0.5, 0, 0, 0)})
            label(box, english() and "hello!" or "e aí!", 24, "Primary", TITLE, {Position = UDim2.fromOffset(GUTTER + 202, 26),
                Size = UDim2.new(1, -GUTTER - 208, 0, 30), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false,
                TextTruncate = Enum.TextTruncate.AtEnd})
            label(box, self.bannerSub or "", 14, "Muted", HAND, {Position = UDim2.fromOffset(GUTTER + 203, 60), Size = UDim2.new(1, -GUTTER - 208, 0, 40),
                AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Top})
        end
        if sub.cat.def.id == "inicio" and sub.def.id == "painel" then
            self.favHost = make("Frame", page, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
            if self.paintFavorites then self:paintFavorites() end
        end
        sub.top = make("Frame", page, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2})
        list(sub.top, 10)
        pad(sub.top, GUTTER - 6, 2, 8, 4)
        sub.col = make("Frame", page, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3})
        list(sub.col, 14)
        local shownOpen = 0
        for _, sec in ipairs(sub.sections) do
            if not sec.custom then
                shownOpen = shownOpen + 1
                sec.opened = shownOpen <= (self.narrow and 1 or 2)
            end
        end
    end
    self:flow(sub)
    return page
end

function Window:flow(sub)
    if not sub.page then return end
    for i, sec in ipairs(sub.sections) do
        sec.order = i
        renderSection(sec, sec.custom and sub.top or sub.col)
        if sec.frame then sec.frame.LayoutOrder = i end
    end
end

function Window:place(tab, sec)
    local key = tab.key or "home"
    local dest, rank = HOME[key] or "inicio/painel", 0
    local title = plain((K.ptOf and K.ptOf[sec.title]) or sec.title)
    for _, rule in ipairs(RULES[key] or {}) do
        if string.find(title, plain(rule[1]), 1, true) then
            dest, rank = rule[2], rule[3] or 0
            break
        end
    end
    local sub = self.subs[dest] or self.subs["inicio/painel"]
    sec.sub = sub
    sec.rank = sec.custom and -100 or rank
    local at = #sub.sections + 1
    while at > 1 and sub.sections[at - 1].rank > sec.rank do at = at - 1 end
    table.insert(sub.sections, at, sec)
    sub.cat.button.Visible = true
    sub.button.Visible = true
    if sub.page then self:flow(sub) end
end

function Tab:Section(cfg)
    cfg = cfg or {}
    self.count = self.count + 1
    local opened = cfg.Opened
    if opened == nil then opened = false end
    local sec = setmetatable({tab = self, title = tostring(cfg.Title or ""), opened = opened, items = {}, count = 0, order = self.count}, Section)
    self.sections[#self.sections + 1] = sec
    self.win:place(self, sec)
    return sec
end

function Tab:Custom(builder)
    self.count = self.count + 1
    local sec = {tab = self, title = "", custom = builder, order = self.count, items = {}}
    self.sections[#self.sections + 1] = sec
    self.win:place(self, sec)
    return sec
end

local function keyFor(cfg, index)
    if cfg.Key then return cfg.Key end
    local icon = cfg.Icon
    if icon == "star" then return "preview" end
    if icon == "palette" then return "preview" end
    return "tab" .. index
end

function Window:Tab(cfg)
    cfg = cfg or {}
    local index = #self.tabs + 1
    local tab = setmetatable({win = self, title = tostring(cfg.Title or ("Tab " .. index)), icon = cfg.Icon, sections = {}, count = 0,
        index = index, key = keyFor(cfg, index)}, Tab)
    self.tabs[index] = tab
    return tab
end

function Window:Divider() end

local TABS = {inicio = hex("#ffd6a5"), combate = hex("#ffadad"), techs = hex("#cab8ff"), mover = hex("#a0e7e5"), farm = hex("#b9fbc0"),
    visual = hex("#fdf6a0"), diversao = hex("#ffc6ff"), ajustes = hex("#dcdcd4")}

function Window:build()
    self.cats, self.subs = {}, {}
    for i, def in ipairs(CATS) do
        local cat = {def = def, subs = {}, color = TABS[def.id] or hex("#dcdcd4")}
        self.cats[i] = cat
        local btn = make("TextButton", self.dock, {Size = UDim2.fromOffset(60, 40), LayoutOrder = i, Visible = false, BackgroundTransparency = 1})
        cat.button = btn
        cat.orb = make("Frame", btn, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = cat.color})
        corner(cat.orb, 8)
        cat.icon = UI.icon(cat.orb, def.icon, 16, INK, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 3, 0, 5)})
        cat.text = make("TextLabel", cat.orb, {Size = UDim2.new(1, -6, 0, 13), Position = UDim2.new(0, 6, 1, -15), Text = word(def), TextSize = 12,
            Font = HAND, TextColor3 = INK, TextTruncate = Enum.TextTruncate.AtEnd})
        cat.badge = make("TextLabel", cat.orb, {Size = UDim2.fromOffset(17, 17), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -1, 0, -3),
            Text = "", TextSize = 12, Font = BOLD, Visible = false, ZIndex = 4, BackgroundTransparency = 0, TextColor3 = WHITE},
            {BackgroundColor3 = "Primary2"})
        corner(cat.badge, true)
        cat.bar = make("Frame", self.strip, {Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
            Visible = false, LayoutOrder = i})
        list(cat.bar, 4, true)
        for j, sdef in ipairs(def.subs) do
            local sub = {def = sdef, cat = cat, sections = {}}
            cat.subs[j] = sub
            self.subs[def.id .. "/" .. sdef.id] = sub
            local pill = make("TextButton", cat.bar, {Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = j,
                Visible = false, BackgroundTransparency = 1})
            sub.line = ink(pill, "circle", "Primary2", {Size = UDim2.new(1, 0, 1, 2), Position = UDim2.fromOffset(0, -1), Visible = false})
            sub.text = make("TextLabel", pill, {Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Text = word(sdef), TextSize = 16,
                Font = HAND, ZIndex = 2}, {TextColor3 = "Muted"})
            pad(sub.text, 13, 0, 13, 0)
            sub.button = pill
            pill.MouseButton1Click:Connect(function() self:show(sub) end)
        end
        btn.MouseButton1Click:Connect(function()
            local target = cat.last
            if not target then
                for _, s in ipairs(cat.subs) do
                    if #s.sections > 0 then target = s break end
                end
            end
            if target then self:show(target) end
        end)
    end
end

function Window:styleDock()
    local n = 0
    for _, cat in ipairs(self.cats) do
        if cat.button.Visible then n = n + 1 end
    end
    n = math.max(1, n)
    for _, cat in ipairs(self.cats) do
        if self.portrait then
            cat.button.Size = UDim2.fromOffset(math.floor(((self.dockLength or 360) - (n - 1) * 2) / n), 46)
            cat.icon.Position = UDim2.new(0.5, 0, 0, 12)
            cat.text.Position = UDim2.new(0, 1, 1, -15)
            cat.text.Size = UDim2.new(1, -2, 0, 13)
            cat.text.TextSize = 11
        else
            cat.button.Size = UDim2.fromOffset(56, math.min(46, math.floor(((self.dockLength or 340) - (n - 1) * 2) / n)))
            cat.icon.Position = UDim2.new(0.5, 4, 0, 5)
            cat.text.Position = UDim2.new(0, 9, 1, -15)
            cat.text.Size = UDim2.new(1, -10, 0, 13)
            cat.text.TextSize = 12
        end
    end
end

function Window:paintNav()
    local now = self.current
    for _, cat in ipairs(self.cats) do
        local on = now ~= nil and now.cat == cat
        local spot
        if self.portrait then spot = UDim2.fromOffset(0, on and 6 or 0) else spot = UDim2.fromOffset(on and 4 or -4, 0) end
        tween(cat.orb, 0.25, {Position = spot, BackgroundColor3 = on and cat.color or cat.color:Lerp(INK, 0.22)}, Enum.EasingStyle.Back)
        cat.bar.Visible = on
        for _, sub in ipairs(cat.subs) do
            local sel = now == sub
            sub.text.TextColor3 = sel and UI.theme.Text or UI.theme.Muted
            sub.line.Visible = sel
        end
    end
    if now and self.heading then self.heading.Text = word(now.cat.def) end
end

function Window:show(sub)
    if not sub then return end
    local old = self.current
    self.current = sub
    sub.cat.last = sub
    if old and old.page and old ~= sub then old.page.Visible = false end
    self:closePanel()
    self:renderPage(sub)
    sub.page.Visible = true
    self:paintNav()
    self:counts()
    self.content.CanvasPosition = Vector2.new(0, 0)
    if old ~= sub then
        sub.page.Position = UDim2.fromOffset(16, 0)
        tween(sub.page, 0.24, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quad)
    end
end

function Window:SelectTab(which)
    local tab = type(which) == "number" and self.tabs[which] or which
    if not tab then return end
    local sec = tab.sections and tab.sections[1]
    self:show(sec and sec.sub or self.subs["inicio/painel"])
end

function Window:active()
    local out = {}
    for _, cat in ipairs(self.cats) do
        for _, sub in ipairs(cat.subs) do
            for _, sec in ipairs(sub.sections) do
                for _, e in ipairs(sec.items) do
                    if e.kind == "Toggle" and e.value and e.userOn then out[#out + 1] = {e = e, sec = sec} end
                end
            end
        end
    end
    return out
end

function Window:counts()
    local running = self:active()
    local total = #running
    local per = {}
    for _, item in ipairs(running) do
        local cat = item.sec.sub.cat
        per[cat] = (per[cat] or 0) + 1
    end
    for _, cat in ipairs(self.cats) do
        cat.badge.Visible = per[cat] ~= nil
        cat.badge.Text = tostring(per[cat] or "")
    end
    if self.narrow then
        self.chip.Text = tostring(total)
    else
        self.chip.Text = tostring(total) .. (english() and " on" or (total == 1 and " ligada" or " ligadas"))
    end
    self.chipRing.Visible = total > 0
    local sub = self.current
    if not sub then return end
    for _, sec in ipairs(sub.sections) do
        if sec.countBadge then
            local n = 0
            for _, e in ipairs(sec.items) do
                if e.kind == "Toggle" and e.value and e.userOn then n = n + 1 end
            end
            sec.countBadge.Visible = n > 0
            sec.countText.Text = tostring(n)
        end
    end
end

function Window:closePanel()
    if self.panel then self.panel:Destroy() self.panel = nil self.panelKind = nil end
end

function Window:openPanel(kind)
    self:closePanel()
    local panel = make("ScrollingFrame", self.body, {Size = UDim2.new(1, 0, 1, 0), ZIndex = 20, BackgroundTransparency = 0, Active = true,
        ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y}, {BackgroundColor3 = "Background", ScrollBarImageColor3 = "Muted"})
    pad(panel, 4, 4, 8, 8)
    list(panel, 0)
    self.panel, self.panelKind = panel, kind
    return panel
end

local function resultRow(panel, order, title, where, color)
    local row = make("TextButton", panel, {Size = UDim2.new(1, 0, 0, 44), LayoutOrder = order, BackgroundTransparency = 1},
        {BackgroundColor3 = "Mark"})
    row.MouseEnter:Connect(function() tween(row, 0.12, {BackgroundTransparency = 0.8}) end)
    row.MouseLeave:Connect(function() tween(row, 0.18, {BackgroundTransparency = 1}) end)
    label(row, title, 17, "Text", HAND, {Position = UDim2.fromOffset(GUTTER, 3), Size = UDim2.new(1, -GUTTER - 40, 0, 21),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    label(row, where, 13, color or "Muted", HAND, {Position = UDim2.fromOffset(GUTTER, 24), Size = UDim2.new(1, -GUTTER - 40, 0, 16),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    make("Frame", row, {Size = UDim2.new(1, -4, 0, 1), Position = UDim2.new(0, 0, 1, -1)}, {BackgroundColor3 = "Rule"})
    return row
end

local function whereIs(sec)
    local sub = sec.sub
    local text = word(sub.cat.def) .. "  ›  " .. word(sub.def)
    if sec.title ~= "" then text = text .. "  ›  " .. TR(sec.title) end
    return text
end

function Window:goTo(sec, e)
    self:show(sec.sub)
    if sec.setOpen and not sec.opened then sec.setOpen(true) end
    task.delay(0.35, function()
        local frame = e.frame
        if not frame or not frame.Parent or self.destroyed then return end
        local scale = math.max(self.scale.Scale, 0.1)
        local y = self.content.CanvasPosition.Y + (frame.AbsolutePosition.Y - self.content.AbsolutePosition.Y) / scale
        self.content.CanvasPosition = Vector2.new(0, math.max(0, y - 30))
        local glow = make("UIStroke", frame, {Thickness = 2, Color = UI.theme.Primary})
        tween(glow, 1.6, {Transparency = 1})
        task.delay(1.7, function() glow:Destroy() end)
    end)
end

function Window:search(text)
    local want = plain(text)
    if #want < 2 then
        if self.panelKind == "search" then self:closePanel() end
        return
    end
    local panel = self:openPanel("search")
    local found = 0
    for _, cat in ipairs(self.cats) do
        for _, sub in ipairs(cat.subs) do
            for _, sec in ipairs(sub.sections) do
                for _, e in ipairs(sec.items) do
                    if found < 25 and e.kind ~= "Paragraph" and string.find(plain(TR(e.title) .. " " .. TR(e.desc or "") .. " " .. TR(sec.title)), want, 1, true) then
                        found = found + 1
                        local row = resultRow(panel, found, TR(e.title), whereIs(sec))
                        UI.icon(row, e.cfg.Icon or cat.def.icon, 16, "Primary", {Position = UDim2.new(1, -32, 0, 13)})
                        row.MouseButton1Click:Connect(function()
                            self.searchBox.Text = ""
                            self:closePanel()
                            self:goTo(sec, e)
                        end)
                    end
                end
            end
        end
    end
    if found == 0 then
        label(panel, english() and "Nothing found. Try another word." or "Nada encontrado. Tente outra palavra.", 16, "Muted", HAND)
    end
end

function Window:showActive()
    if self.panelKind == "active" then self:closePanel() return end
    local panel = self:openPanel("active")
    local found = self:active()
    local top = make("TextButton", panel, {Size = UDim2.new(1, -8, 0, 36), LayoutOrder = 0, BackgroundTransparency = 1})
    ink(top, "frame", "Primary2", {Size = UDim2.fromScale(1, 1)})
    make("TextLabel", top, {Size = UDim2.fromScale(1, 1), Text = english() and "Turn everything off" or "Desligar tudo", TextSize = 17, Font = BOLD},
        {TextColor3 = "Primary2"})
    top.MouseButton1Click:Connect(function()
        for _, item in ipairs(self:active()) do item.e:Set(false) end
        if self.stopAll then task.spawn(self.stopAll) end
        self:closePanel()
        self:counts()
    end)
    for i, item in ipairs(found) do
        local row = resultRow(panel, i, TR(item.e.title), whereIs(item.sec))
        UI.icon(row, "power", 16, "Primary", {Position = UDim2.new(1, -32, 0, 13)})
        row.MouseButton1Click:Connect(function()
            item.e:Set(false)
            row:Destroy()
            self:counts()
        end)
    end
    if #found == 0 then
        label(panel, english() and "Nothing is turned on right now." or "Nenhuma função ligada agora.", 16, "Muted", HAND, {LayoutOrder = 1})
    end
end

function Window:layout(w, h)
    if self.portrait then
        local ph = h - 46
        self.cover.Size = UDim2.fromOffset(w, ph)
        self.cover.Position = UDim2.fromOffset(0, 0)
        self.main.Position = UDim2.fromOffset(18, 6)
        self.main.Size = UDim2.fromOffset(w - 24, ph - 12)
        self.dock.Position = UDim2.fromOffset(20, ph - 12)
        self.dock.Size = UDim2.fromOffset(w - 28, 56)
        self.dockLength = w - 28
        self.dockList.FillDirection = Enum.FillDirection.Horizontal
        self.dockList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    else
        self.cover.Size = UDim2.fromOffset(w - 44, h)
        self.cover.Position = UDim2.fromOffset(0, 0)
        self.main.Position = UDim2.fromOffset(18, 6)
        self.main.Size = UDim2.fromOffset(w - 66, h - 12)
        self.dock.Position = UDim2.fromOffset(w - 56, 46)
        self.dock.Size = UDim2.fromOffset(60, h - 60)
        self.dockLength = h - 60
        self.dockList.FillDirection = Enum.FillDirection.Vertical
        self.dockList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    end
    local page = self.main.Size
    local rings = math.floor((page.Y.Offset - 30) / 34)
    for i, ring in ipairs(self.rings) do
        ring.Visible = i <= rings
        ring.Position = UDim2.fromOffset(6, 24 + (i - 1) * 34)
    end
end

function Window:apply()
    local vx, vy = viewport()
    local portrait = vy > vx
    local w, h = 660, 420
    if portrait then w, h = 392, 640 end
    local fit = math.min((vx - 20) / w, (vy - 16) / h)
    local mobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local s = math.max(0.5, math.min(mobile and 1.05 or 1.2, fit)) * self.userScale
    if self.big then
        w, h = math.floor((vx - 16) / s), math.floor((vy - 16) / s)
    end
    local narrow = w < 500
    self.narrow = narrow
    self.portrait = portrait
    self.scale.Scale = s
    self.root.Size = UDim2.fromOffset(w, h)
    self:layout(w, h)
    self.heading.Visible = not narrow
    self.version.Visible = not narrow and self.version.Text ~= ""
    self.fps.Visible = not narrow
    self.avatar.Visible = not narrow
    local left = narrow and 46 or 168
    local right = narrow and 128 or 208
    self.searchWrap.Position = UDim2.fromOffset(left, 10)
    self.searchWrap.Size = UDim2.new(1, -(left + right), 0, 28)
    self.chip.Position = UDim2.new(1, narrow and -124 or -198, 0, 11)
    self.chip.Size = UDim2.fromOffset(narrow and 34 or 76, 26)
    self:styleDock()
    if self.current then
        self:paintNav()
        self:counts()
    end
end

function Window:IsOpen() return self.opened end

function Window:Open()
    if self.destroyed or self.opened then return end
    self.opened = true
    self.root.Visible = true
    self.bubble.Visible = false
    local s = self.scale.Scale
    self.scale.Scale = s * 0.9
    tween(self.scale, 0.35, {Scale = s}, Enum.EasingStyle.Back)
    for _, fn in ipairs(self.openFns) do task.spawn(fn) end
end

function Window:Close()
    if self.destroyed or not self.opened then return end
    self.opened = false
    self.drag, self.dragEnd, self.dragInput = nil, nil, nil
    self.content.ScrollingEnabled = true
    self.root.Visible = false
    local vx, vy = viewport()
    local p = self.bubble.Position
    local x = math.max(36, math.min(vx - 36, p.X.Scale * vx + p.X.Offset))
    local y = math.max(36, math.min(vy - 36, p.Y.Scale * vy + p.Y.Offset))
    self.bubble.Position = UDim2.fromOffset(x, y)
    self.bubble.Visible = true
end

function Window:Toggle() if self.opened then self:Close() else self:Open() end end
function Window:OnOpen(fn) self.openFns[#self.openFns + 1] = fn end
function Window:OnClose(fn) self.closeFn = fn end
function Window:SetToggleKey(key) self.toggleKey = key end
function Window:SetUIScale(n) self.userScale = math.max(0.6, math.min(1.4, tonumber(n) or 1)) self:apply() end
function Window:ToggleTransparency(on) self.main.BackgroundTransparency = on and 0.14 or 0 end
function Window:Tag(cfg)
    self.version.Text = tostring(cfg.Title or "")
    self.version.Visible = self.version.Text ~= ""
end
function Window:Dialog(cfg) return UI:Popup(cfg) end

function Window:SetBackground(image, transparency)
    if image then self.picture.Image = image end
    if transparency then self.picture.ImageTransparency = math.max(0, math.min(1, transparency)) end
end

function Window:SetSnow(on) self.snow.Visible = on and true or false end
function Window:SetLights(on) self.lights.Visible = on and true or false end

function Window:Destroy()
    if self.destroyed then return end
    self.destroyed = true
    UI.stopCursor()
    if UI.closing then pcall(UI.closing, self) end
    for _, c in ipairs(self.conns) do c:Disconnect() end
    self.conns = {}
    self.gui:Destroy()
    if toastGui then toastGui:Destroy() toastGui = nil end
    if UI.window == self then UI.window = nil end
end

local function draggable(win, handle, target, onTap)
    handle.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        local start, pos = input.Position, target.Position
        local moved = false
        win.dragInput = input
        win.drag = function(x, y)
            local dx, dy = x - start.X, y - start.Y
            if math.abs(dx) + math.abs(dy) > 6 then moved = true end
            if not moved then return end
            local vx, vy = viewport()
            local nx = math.max(-vx * pos.X.Scale + 40, math.min(vx * (1 - pos.X.Scale) - 40, pos.X.Offset + dx))
            local ny = math.max(-vy * pos.Y.Scale + 30, math.min(vy * (1 - pos.Y.Scale) - 30, pos.Y.Offset + dy))
            target.Position = UDim2.new(pos.X.Scale, nx, pos.Y.Scale, ny)
        end
        win.dragEnd = function()
            if not moved and onTap then onTap() end
        end
    end)
end

function UI:CreateWindow(o)
    o = o or {}
    if UI.window then pcall(function() UI.window:Destroy() end) end
    local win = setmetatable({tabs = {}, conns = {}, openFns = {}, userScale = 1, opened = true, narrow = false, grids = {}, rings = {}}, Window)
    UI.window = win
    if o.Theme and UI.themes[o.Theme] then UI.theme = UI.themes[o.Theme] end

    local gui = screen("KovynUI", 60)
    win.gui = gui
    local root = make("Frame", gui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(660, 420), BackgroundTransparency = 1})
    win.root = root
    win.scale = make("UIScale", root)

    local cover = make("Frame", root, {Active = true, ZIndex = 1}, {BackgroundColor3 = "Cover"})
    corner(cover, 14)
    win.cover = cover
    local stitch = make("Frame", cover, {Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundTransparency = 1})
    corner(stitch, 10)
    stroke(stitch, WHITE, 1, 0.75)

    local dock = make("Frame", root, {BackgroundTransparency = 1, ZIndex = 2})
    win.dock, win.dockBack = dock, dock
    win.dockList = list(dock, 2, false)

    local main = make("Frame", root, {Active = true, ZIndex = 3}, {BackgroundColor3 = "Background"})
    corner(main, 8)
    win.main = main
    local picture = make("ImageLabel", main, {Size = UDim2.fromScale(1, 1), Image = o.Background or "", ScaleType = Enum.ScaleType.Crop,
        ImageTransparency = o.BackgroundImageTransparency or 0.85, ZIndex = 0})
    corner(picture, 8)
    win.picture = picture
    make("Frame", main, {Size = UDim2.new(0, 2, 1, -46), Position = UDim2.fromOffset(46, 42), BackgroundTransparency = 0.25, ZIndex = 1},
        {BackgroundColor3 = "Margin"})
    make("Frame", main, {Size = UDim2.new(1, -12, 0, 2), Position = UDim2.fromOffset(6, 44), BackgroundTransparency = 0.1, ZIndex = 1},
        {BackgroundColor3 = "Rule"})

    for i = 1, 24 do
        local ring = make("Frame", root, {Size = UDim2.fromOffset(24, 9), Visible = false, BackgroundColor3 = hex("#c9ccd6"), ZIndex = 6})
        corner(ring, true)
        stroke(ring, hex("#565a6b"), 1, 0.2)
        local hole = make("Frame", ring, {Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(16, 0), BackgroundColor3 = hex("#2a2d3d"),
            BackgroundTransparency = 0.45, ZIndex = 6})
        corner(hole, true)
        win.rings[i] = ring
    end

    local snow = make("Frame", main, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0})
    win.snow = snow
    local flakes = {}
    for i = 1, 12 do
        local d = 8 + (i % 3) * 3
        local f = ink(snow, "star", "Rule", {Size = UDim2.fromOffset(d, d)})
        flakes[i] = {o = f, x = math.random(), y = math.random(), v = 0.02 + d * 0.002, p = math.random() * 6}
    end

    local bar = make("Frame", main, {Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, ZIndex = 4})
    local grab = make("Frame", bar, {Size = UDim2.new(0, 160, 1, 0), BackgroundTransparency = 1, Active = true})
    UI.dots(bar, function()
        UI:Popup({Title = o.CloseTitle or "Kovyn HUB", Content = o.CloseText or "", Buttons = {
            {Title = o.CloseYes or "OK", Variant = "Primary", Callback = function() if win.closeFn then win.closeFn() else win:Destroy() end end},
            {Title = o.CloseNo or "X", Variant = "Tertiary"},
        }})
    end, function() win:Close() end, function() win.big = not win.big win:apply() end).Position = UDim2.new(1, -82, 0, 9)
    local mono = make("TextLabel", bar, {Size = UDim2.fromOffset(34, 30), Position = UDim2.fromOffset(8, 8), Text = "K", TextSize = 28, Font = TITLE},
        {TextColor3 = "Primary"})
    ink(mono, "ring", "Primary2", {Size = UDim2.new(1, 6, 1, 0), Position = UDim2.fromOffset(-3, 0)})
    win.heading = label(bar, "", 21, "Text", TITLE, {Size = UDim2.fromOffset(112, 26), Position = UDim2.fromOffset(52, 5),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    win.version = make("TextLabel", bar, {Size = UDim2.fromOffset(110, 12), Position = UDim2.fromOffset(53, 30), BackgroundTransparency = 1,
        Font = HAND, TextSize = 12, Text = "", TextXAlignment = Enum.TextXAlignment.Left, Visible = false}, {TextColor3 = "Muted"})

    local wrap = make("Frame", bar, {BackgroundTransparency = 1})
    win.searchWrap = wrap
    UI.icon(wrap, "search", 14, "Muted", {Position = UDim2.fromOffset(2, 7)})
    ink(wrap, "under", "Icon", {Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 1, -5)})
    local box = make("TextBox", wrap, {Size = UDim2.new(1, -24, 1, -2), Position = UDim2.fromOffset(22, 0), BackgroundTransparency = 1, Text = "",
        PlaceholderText = english() and "search..." or "procurar...", TextSize = 16, Font = HAND,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left}, {TextColor3 = "Text", PlaceholderColor3 = "Muted"})
    win.searchBox = box
    box:GetPropertyChangedSignal("Text"):Connect(function() win:search(box.Text) end)

    win.chip = make("TextButton", bar, {Size = UDim2.fromOffset(76, 26), Text = "0", TextSize = 15, Font = BOLD, BackgroundTransparency = 1},
        {TextColor3 = "Text"})
    win.chipRing = ink(win.chip, "circle", "Primary2", {Size = UDim2.new(1, 8, 1, 2), Position = UDim2.fromOffset(-4, -1), Visible = false})
    win.chip.MouseButton1Click:Connect(function() win:showActive() end)
    win.fps = make("TextLabel", main, {Size = UDim2.fromOffset(52, 14), Position = UDim2.new(1, -58, 1, -16), ZIndex = 5,
        Font = HAND, TextSize = 12, Text = "FPS", TextXAlignment = Enum.TextXAlignment.Right}, {TextColor3 = "Muted"})

    local me = Players.LocalPlayer
    local avatar = make("TextButton", bar, {Position = UDim2.new(1, -116, 0, 7), Size = UDim2.fromOffset(30, 32), BackgroundTransparency = 0,
        BackgroundColor3 = WHITE})
    stroke(avatar, "Outline", 1, 0.3)
    make("ImageLabel", avatar, {Size = UDim2.new(1, -4, 1, -7), Position = UDim2.fromOffset(2, 2),
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(me and me.UserId or 1) .. "&w=150&h=150"})
    avatar.MouseButton1Click:Connect(function() win:show(win.subs["inicio/conta"]) end)
    win.avatar = avatar

    local holder = make("Frame", main, {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 48), Size = UDim2.new(1, -14, 1, -54), ZIndex = 2})
    win.holder = holder
    local strip = make("ScrollingFrame", holder, {Size = UDim2.new(1, -44, 0, 32), Position = UDim2.fromOffset(42, 0), BackgroundTransparency = 1,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X})
    list(strip, 0, true)
    win.strip = strip
    win.body = make("Frame", holder, {Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -42), BackgroundTransparency = 1})
    local content = make("ScrollingFrame", win.body, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y}, {ScrollBarImageColor3 = "Muted"})
    win.content = content
    win.banner, win.bannerSub = o.Banner, o.BannerSub

    local lights = make("Frame", root, {Size = UDim2.new(1, -140, 0, 16), Position = UDim2.fromOffset(60, -5), BackgroundTransparency = 1, ZIndex = 8})
    win.lights = lights
    make("Frame", lights, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 5), BackgroundColor3 = hex("#2f6b4a"), BackgroundTransparency = 0.25, ZIndex = 8})
    local bulbs = {}
    local BULB = {hex("#ff4d5e"), hex("#ffd479"), hex("#37e08a"), hex("#54a8ff"), hex("#c084fc")}
    for i = 1, 17 do
        local col = BULB[(i - 1) % #BULB + 1]
        local halo = make("Frame", lights, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((i - 0.5) / 17, 0, 0, 9 + (i % 2) * 2),
            Size = UDim2.fromOffset(13, 15), BackgroundColor3 = col, BackgroundTransparency = 0.75, ZIndex = 8})
        corner(halo, true)
        local bulb = make("Frame", halo, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 8),
            BackgroundColor3 = col, ZIndex = 9})
        corner(bulb, true)
        bulbs[i] = {halo, bulb}
    end

    local bubble = make("TextButton", gui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 44, 0.5, 0), Size = UDim2.fromOffset(62, 62),
        BackgroundTransparency = 1, Visible = false, ZIndex = 30})
    win.bubble = bubble
    local mini, spinMini = UI.emblem(bubble, 54, 30, o.Emblem)
    mini.Position = UDim2.fromScale(0.5, 0.5)
    UI.addZone(root)
    UI.addZone(bubble)

    draggable(win, grab, root)
    draggable(win, bubble, bubble, function() win:Open() end)
    win.conns[#win.conns + 1] = UIS.InputChanged:Connect(function(input)
        if not win.drag then return end
        local held = win.dragInput
        if held and isTouch(held) then
            if input ~= held then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        win.drag(input.Position.X, input.Position.Y)
    end)
    win.conns[#win.conns + 1] = UIS.InputEnded:Connect(function(input)
        if not win.drag or not isPress(input) then return end
        local held = win.dragInput
        if held and isTouch(held) and input ~= held then return end
        local fn = win.dragEnd
        win.drag, win.dragEnd, win.dragInput = nil, nil, nil
        content.ScrollingEnabled = true
        if fn then fn() end
    end)
    win.conns[#win.conns + 1] = UIS.InputBegan:Connect(function(input, gp)
        if not gp and win.toggleKey and input.KeyCode == win.toggleKey then win:Toggle() end
    end)
    local clock, frames, since, slow, lastV = 0, 0, 0, 0, ""
    win.conns[#win.conns + 1] = RS.RenderStepped:Connect(function(dt)
        clock = clock + dt
        frames, since = frames + 1, since + dt
        if since >= 0.6 then
            win.fps.Text = math.floor(frames / since + 0.5) .. " FPS"
            frames, since = 0, 0
        end
        if not win.opened then spinMini(clock) return end
        if snow.Visible then
            for _, f in ipairs(flakes) do
                f.y = f.y + f.v * dt
                if f.y > 1.03 then f.y, f.x = -0.03, math.random() end
                f.o.Position = UDim2.fromScale(f.x + math.sin(clock * 0.9 + f.p) * 0.012, f.y)
            end
        end
        if lights.Visible then
            for i, b in ipairs(bulbs) do
                local lit = 0.5 + 0.5 * math.sin(clock * 3.2 + i * 1.7)
                b[1].BackgroundTransparency = 0.92 - lit * 0.34
                b[2].BackgroundTransparency = 0.45 - lit * 0.45
            end
        end
    end)
    win.conns[#win.conns + 1] = RS.Heartbeat:Connect(function(dt)
        local x, y = viewport()
        local v = math.floor(x) .. "x" .. math.floor(y)
        if v ~= lastV then lastV = v win:apply() end
        slow = slow + dt
        if slow > 0.5 then
            slow = 0
            if win.opened then win:counts() end
        end
    end)

    win.refresh = function()
        win:paintNav()
        for _, cat in ipairs(win.cats) do
            for _, sub in ipairs(cat.subs) do
                for _, sec in ipairs(sub.sections) do
                    for _, e in ipairs(sec.items) do
                        if (e.kind == "Toggle" or e.kind == "Slider") and e.repaint then e.repaint(true) end
                    end
                end
            end
        end
    end
    win:build()
    win:apply()
    UI.startCursor()
    if UI.ready then UI.ready(win) end
    local s = win.scale.Scale
    win.scale.Scale = s * 0.86
    tween(win.scale, 0.45, {Scale = s}, Enum.EasingStyle.Back)
    return win
end

function UI:Popup(o)
    local gui = screen("KovynPopup", 1002)
    local dim = make("TextButton", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1})
    tween(dim, 0.2, {BackgroundTransparency = 0.45})
    local card = make("Frame", dim, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Active = true}, {BackgroundColor3 = "Dialog"})
    corner(card, 6)
    local sc = make("UIScale", card, {Scale = 0.85})
    tween(sc, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
    local col = make("Frame", card, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    pad(col, 18, 18, 18, 16)
    list(col, 10)
    scrap(card, 6, 96, {Position = UDim2.new(0.5, 0, 0, 0)})
    local function close() gui:Destroy() end
    label(col, tostring(o.Title or ""), 20, "Text", TITLE, {LayoutOrder = 2})
    if o.Content and o.Content ~= "" then label(col, tostring(o.Content), 16, "Muted", HAND, {LayoutOrder = 3}) end
    for i, b in ipairs(o.Buttons or {{Title = "OK"}}) do
        local primary = b.Variant == "Primary"
        local btn = make("TextButton", col, {Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 3 + i, BackgroundTransparency = 1})
        ink(btn, "frame", primary and "Primary2" or "Outline", {Size = UDim2.fromScale(1, 1)})
        make("TextLabel", btn, {Size = UDim2.new(1, -10, 1, 0), Position = UDim2.fromOffset(5, 0), Text = TR(tostring(b.Title)), TextSize = 17,
            Font = BOLD, TextTruncate = Enum.TextTruncate.AtEnd}, {TextColor3 = primary and "Primary2" or "Muted"})
        btn.MouseButton1Click:Connect(function()
            close()
            if b.Callback then task.spawn(b.Callback) end
        end)
    end
    return {Close = close}
end

return UI
