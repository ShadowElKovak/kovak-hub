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
    Name = "Kovak Natal",
    Background = hex("#0d0e11"), Sidebar = hex("#111216"), Dialog = hex("#16171c"),
    Element = hex("#17181d"), ElementHover = hex("#202127"), Outline = hex("#ffffff"),
    Text = hex("#ededf0"), Muted = hex("#8a8d98"), Primary = hex("#e5484d"),
    Toggle = hex("#e5484d"), Icon = hex("#a4a7b1"), Accent = hex("#1f2026"),
}

UI.themes = {["Kovak Natal"] = DEFAULT}
UI.theme = DEFAULT

local painted = {}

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
    th.ElementHover = th.Element:Lerp(WHITE, 0.07)
    th.Outline = t.Outline or th.Outline
    th.Text = t.Text or th.Text
    th.Muted = t.Placeholder or th.Muted
    th.Primary = t.Primary or th.Primary
    th.Toggle = t.Toggle or th.Toggle
    th.Icon = t.Icon or th.Icon
    th.Accent = t.Accent or th.Accent
    UI.themes[t.Name] = th
end

function UI:SetTheme(name)
    local th = UI.themes[name]
    if not th then return end
    UI.theme = th
    local keep = {}
    for _, p in ipairs(painted) do
        if p[1].Parent ~= nil then
            pcall(function() p[1][p[2]] = th[p[3]] end)
            keep[#keep + 1] = p
        end
    end
    painted = keep
    if UI.window and UI.window.refresh then UI.window.refresh() end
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
    cursorGui = screen("KovakCursor", 2000)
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

local toastGui, toastHolder
local toasts, lastToast = {}, {}

function UI:Notify(o)
    local title, content = tostring(o.Title or ""), tostring(o.Content or "")
    local sig = title .. "|" .. content
    local now = os.clock()
    if lastToast[sig] and now - lastToast[sig] < 3 then return end
    lastToast[sig] = now
    if not toastGui or not toastGui.Parent then
        toastGui = screen("KovakToasts", 1001)
        toastHolder = make("Frame", toastGui, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 44),
            Size = UDim2.new(0, 250, 1, -60), BackgroundTransparency = 1})
        list(toastHolder, 8)
        toasts = {}
    end
    while #toasts >= 3 do
        local old = table.remove(toasts, 1)
        old:Destroy()
    end
    local card = make("Frame", toastHolder, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1},
        {BackgroundColor3 = "Dialog"})
    corner(card, 12)
    local st = stroke(card, "Outline", 1, 1)
    pad(card, 26, 8, 10, 8)
    list(card, 2)
    local dot = make("Frame", card, {Size = UDim2.fromOffset(0, 0)})
    dot.BackgroundTransparency = 1
    local d = make("Frame", dot, {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(-16, 4)}, {BackgroundColor3 = "Primary"})
    corner(d, true)
    local t = label(card, title, 13, "Text", Enum.Font.GothamBold, {LayoutOrder = 1, TextTransparency = 1})
    local c = label(card, content, 12, "Muted", nil, {LayoutOrder = 2, TextTransparency = 1})
    toasts[#toasts + 1] = card
    tween(card, 0.3, {BackgroundTransparency = 0.04})
    tween(st, 0.3, {Transparency = 0.65})
    tween(t, 0.3, {TextTransparency = 0})
    tween(c, 0.3, {TextTransparency = 0})
    task.delay(tonumber(o.Duration) or 4, function()
        for i, x in ipairs(toasts) do
            if x == card then
                table.remove(toasts, i)
                tween(card, 0.25, {BackgroundTransparency = 1})
                tween(st, 0.25, {Transparency = 1})
                tween(t, 0.25, {TextTransparency = 1})
                tween(c, 0.25, {TextTransparency = 1})
                task.delay(0.3, function() card:Destroy() end)
                break
            end
        end
    end)
end

function UI.dots(parent, onRed, onYellow, onGreen)
    local row = make("Frame", parent, {Size = UDim2.fromOffset(78, 30), Position = UDim2.fromOffset(8, 5), BackgroundTransparency = 1})
    local out = {}
    for i, def in ipairs({{RED, "x", onRed}, {YELLOW, "-", onYellow}, {GREEN, "+", onGreen}}) do
        local hit = make("TextButton", row, {Size = UDim2.fromOffset(26, 30), Position = UDim2.fromOffset((i - 1) * 24, 0), BackgroundTransparency = 1, ZIndex = 5})
        local dot = make("Frame", hit, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(14, 14), BackgroundColor3 = def[1], ZIndex = 5})
        corner(dot, true)
        local mark = make("TextLabel", dot, {Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, -1), Text = def[2], TextSize = 13,
            Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(70, 40, 10), TextTransparency = 1, ZIndex = 6})
        hit.MouseEnter:Connect(function() tween(mark, 0.12, {TextTransparency = 0.1}) end)
        hit.MouseLeave:Connect(function() tween(mark, 0.18, {TextTransparency = 1}) end)
        hit.MouseButton1Click:Connect(function()
            tween(dot, 0.08, {Size = UDim2.fromOffset(11, 11)})
            task.delay(0.09, function() tween(dot, 0.2, {Size = UDim2.fromOffset(14, 14)}, Enum.EasingStyle.Back) end)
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
        Size = UDim2.fromOffset(size - 8, size - 8), ZIndex = z}, {BackgroundColor3 = "Dialog"})
    corner(core, true)
    local ring = make("Frame", holder, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size - 2, size - 2), BackgroundTransparency = 1, ZIndex = z})
    corner(ring, true)
    local rs = stroke(ring, "Primary", 2)
    local grad = Instance.new("UIGradient")
    grad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.9), NumberSequenceKeypoint.new(1, 1)})
    grad.Parent = rs
    if image then
        local pic = make("ImageLabel", core, {Size = UDim2.fromScale(1, 1), Image = image, ScaleType = Enum.ScaleType.Crop, ZIndex = z + 1})
        corner(pic, true)
    end
    local function spin(t)
        grad.Rotation = (t * 120) % 360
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

local function hairline(parent, order)
    local line = make("Frame", parent, {Size = UDim2.new(1, -24, 0, 1), LayoutOrder = order, BackgroundTransparency = 0.93}, {BackgroundColor3 = "Outline"})
    return line
end

local function holderFor(body, e)
    local holder = make("Frame", body, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = e.order})
    list(holder, 0, false, Enum.HorizontalAlignment.Center)
    hairline(holder, 0)
    e.frame, e.holder = holder, holder
    return holder
end

local function rowBase(body, e, button)
    local row = make(button and "TextButton" or "Frame", holderFor(body, e), {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 1, BackgroundTransparency = 1}, {BackgroundColor3 = "Outline"})
    if button then
        row.MouseEnter:Connect(function() tween(row, 0.12, {BackgroundTransparency = 0.955}) end)
        row.MouseLeave:Connect(function() tween(row, 0.18, {BackgroundTransparency = 1}) end)
    end
    return row
end

local function optionRow(win, parent, f, order)
    if f.note then
        label(parent, f.note, 11, "Muted", Enum.Font.Gotham, {LayoutOrder = order})
        return
    end
    if f.min then
        local row = make("Frame", parent, {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = order})
        label(row, f.label, 11, "Muted", Enum.Font.Gotham, {Size = UDim2.new(1, -60, 0, 15), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false,
            TextTruncate = Enum.TextTruncate.AtEnd})
        local val = label(row, "", 11, "Text", Enum.Font.GothamBold, {Size = UDim2.fromOffset(56, 15), Position = UDim2.new(1, -56, 0, 0),
            AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right})
        local hit = make("TextButton", row, {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 16), BackgroundTransparency = 1})
        local bar = make("Frame", hit, {Size = UDim2.new(1, -12, 0, 4), Position = UDim2.new(0, 6, 0.5, -2), BackgroundTransparency = 0.88}, {BackgroundColor3 = "Outline"})
        corner(bar, true)
        local fill = make("Frame", bar, {Size = UDim2.fromScale(0, 1)}, {BackgroundColor3 = "Primary"})
        corner(fill, true)
        local step = f.step or 0.01
        local function show(v)
            v = tonumber(v) or f.min
            local span = f.max - f.min
            fill.Size = UDim2.fromScale(span ~= 0 and math.max(0, math.min(1, (v - f.min) / span)) or 0, 1)
            val.Text = tostring(math.floor(v * 1000 + 0.5) / 1000)
        end
        show(f.get and f.get())
        local function fromX(x)
            local w = bar.AbsoluteSize.X
            if w <= 0 then return end
            local a = math.max(0, math.min(1, (x - bar.AbsolutePosition.X) / w))
            local v = math.floor((f.min + (f.max - f.min) * a) / step + 0.5) * step
            v = math.max(f.min, math.min(f.max, v))
            show(v)
            if f.set then f.set(v) end
        end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                win.drag = fromX
                win.content.ScrollingEnabled = false
                fromX(input.Position.X)
            end
        end)
        return
    end
    local btn = make("TextButton", parent, {Size = UDim2.new(1, 0, 0, 30), TextSize = 11, Font = Enum.Font.GothamMedium, LayoutOrder = order,
        BackgroundTransparency = 0.93, TextTruncate = Enum.TextTruncate.AtEnd}, {BackgroundColor3 = "Outline", TextColor3 = "Text"})
    corner(btn, 7)
    local function caption()
        local text = TR(tostring(f.label))
        if f.list and f.get then text = text .. ":  " .. TR(tostring(f.get())) end
        btn.Text = text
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
    local d = make("Frame", e.holder, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2})
    e.drawerFrame = d
    pad(d, 14, 0, 14, 10)
    list(d, 6)
    if (e.desc or "") ~= "" then e.descLabel = label(d, e.desc, 11, "Muted", Enum.Font.Gotham, {LayoutOrder = 1}) end
    for i, f in ipairs(e.options or {}) do optionRow(win, d, f, i + 1) end
end

local function moreButton(win, row, e, right)
    if e.more then e.more:Destroy() e.more = nil end
    local hasOptions = e.options and #e.options > 0
    if not hasOptions and (e.desc or "") == "" then return end
    local more = make("TextButton", row, {Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -right - 30, 0, 5), BackgroundTransparency = 1})
    e.more = more
    local ic = UI.icon(more, hasOptions and "sliders-horizontal" or "chevron-down", 13, hasOptions and "Text" or "Muted",
        {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)})
    ic.ImageTransparency = hasOptions and 0 or 0.4
    more.MouseButton1Click:Connect(function()
        e.expanded = not e.expanded
        drawer(win, e)
    end)
end

local function textColumn(row, e, left, right)
    local col = make("Frame", row, {Size = UDim2.new(1, -(left + right), 0, 0), Position = UDim2.fromOffset(left, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    list(col, 1)
    pad(col, 0, 12, 0, 12)
    e.titleLabel = label(col, e.title, 13, "Text", Enum.Font.GothamMedium, {LayoutOrder = 1})
    return col
end

local RENDER = {}

local function sheen(o, from, to, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(from, to)
    g.Rotation = rotation or 0
    g.Parent = o
    return g
end

function RENDER.Toggle(win, body, e)
    local row = rowBase(body, e, true)
    local left = 14
    if e.cfg.Icon then
        UI.tile(row, e.cfg.Icon, 20, nil, {Position = UDim2.fromOffset(12, 10)})
        left = 42
    end
    textColumn(row, e, left, 92)
    local track = make("Frame", row, {Size = UDim2.fromOffset(40, 22), Position = UDim2.new(1, -54, 0, 9)})
    corner(track, true)
    stroke(track, "Outline", 1, 0.9)
    local knob = make("Frame", track, {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = WHITE})
    corner(knob, true)
    local function set(instant)
        local col = e.value and UI.theme.Toggle or UI.theme.Muted:Lerp(UI.theme.Background, 0.6)
        local pos = e.value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
        if instant then track.BackgroundColor3 = col knob.Position = pos
        else
            tween(track, 0.16, {BackgroundColor3 = col})
            tween(knob, 0.18, {Position = pos})
        end
    end
    set(true)
    e.repaint = set
    e.refreshMore = function() moreButton(win, row, e, 56) drawer(win, e) end
    e.refreshMore()
    row.MouseButton1Click:Connect(function() e:Set(not e.value) end)
end

function RENDER.Button(win, body, e)
    local row = rowBase(body, e, true)
    local left = 14
    if e.cfg.Icon then
        UI.tile(row, e.cfg.Icon, 20, nil, {Position = UDim2.fromOffset(12, 10)})
        left = 42
    end
    textColumn(row, e, left, 70)
    UI.icon(row, "chevron-right", 13, "Muted", {Position = UDim2.new(1, -26, 0, 14)})
    e.refreshMore = function() moreButton(win, row, e, 34) drawer(win, e) end
    e.refreshMore()
    row.MouseButton1Click:Connect(function()
        tween(row, 0.05, {BackgroundTransparency = 0.88})
        task.delay(0.08, function() tween(row, 0.25, {BackgroundTransparency = 1}) end)
        fire(e)
    end)
end

function RENDER.Slider(win, body, e)
    local row = rowBase(body, e, false)
    list(row, 0)
    pad(row, 12, 8, 12, 6)
    local head = make("Frame", row, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
    e.titleLabel = label(head, e.title, 13, "Text", nil, {Size = UDim2.new(1, -56, 0, 17)})
    local val = label(head, "", 12, "Muted", Enum.Font.GothamBold, {Size = UDim2.fromOffset(52, 17), Position = UDim2.new(1, -52, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Right})
    local hit = make("TextButton", row, {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 2})
    local bar = make("Frame", hit, {Size = UDim2.new(1, -16, 0, 6), Position = UDim2.new(0, 8, 0.5, -3)}, {BackgroundColor3 = "Background"})
    corner(bar, true)
    local fill = make("Frame", bar, {Size = UDim2.fromScale(0, 1)}, {BackgroundColor3 = "Primary"})
    corner(fill, true)
    local knob = make("Frame", bar, {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = WHITE})
    corner(knob, true)
    local function set()
        local span = e.max - e.min
        local a = span ~= 0 and (e.value - e.min) / span or 0
        a = math.max(0, math.min(1, a))
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.fromScale(a, 0.5)
        val.Text = tostring(e.value)
    end
    set()
    e.repaint = set
    local function fromX(x)
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end
        local a = math.max(0, math.min(1, (x - bar.AbsolutePosition.X) / w))
        e:Set(e.min + (e.max - e.min) * a)
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            win.drag = fromX
            win.content.ScrollingEnabled = false
            tween(knob, 0.1, {Size = UDim2.fromOffset(18, 18)})
            win.dragEnd = function() tween(knob, 0.15, {Size = UDim2.fromOffset(14, 14)}) end
            fromX(input.Position.X)
        end
    end)
end

function RENDER.Dropdown(win, body, e)
    local wrap = holderFor(body, e)
    local row = make("TextButton", wrap, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
    textColumn(row, e, 12, 160)
    local current = label(row, "", 12, "Muted", Enum.Font.GothamBold, {Size = UDim2.fromOffset(126, 18), AutomaticSize = Enum.AutomaticSize.None,
        Position = UDim2.new(1, -154, 0, 9), TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    local arrow = UI.icon(row, "chevron-down", 14, "Muted", {Position = UDim2.new(1, -24, 0, 11)})
    local panel
    local function set() current.Text = e.value ~= nil and TR(tostring(e.value)) or "-" end
    set()
    e.repaint = set
    e.close = function()
        if panel then panel:Destroy() panel = nil arrow.Rotation = 0 end
    end
    row.MouseButton1Click:Connect(function()
        if panel then e.close() return end
        arrow.Rotation = 180
        panel = make("ScrollingFrame", wrap, {Size = UDim2.new(1, -16, 0, math.min(math.max(#e.values, 1) * 34, 170)), LayoutOrder = 2,
            BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Position = UDim2.fromOffset(8, 0)})
        list(panel, 3, false, Enum.HorizontalAlignment.Center)
        pad(panel, 0, 0, 0, 6)
        for i, v in ipairs(e.values) do
            local opt = make("TextButton", panel, {Size = UDim2.new(1, -8, 0, 31), Text = TR(tostring(v)), TextSize = 12, Font = Enum.Font.GothamMedium,
                TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = i}, {BackgroundColor3 = "Background", TextColor3 = "Text"})
            corner(opt, 8)
            if v == e.value then stroke(opt, "Primary", 1.5) end
            opt.MouseButton1Click:Connect(function()
                e.close()
                e:Set(v)
            end)
        end
    end)
end

function RENDER.Input(win, body, e)
    local row = rowBase(body, e, false)
    list(row, 6)
    pad(row, 12, 9, 12, 10)
    local left = make("Frame", row, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1})
    e.titleLabel = label(left, e.title, 13, "Text")
    if e.desc and e.desc ~= "" then e.descLabel = label(row, e.desc, 11, "Muted", Enum.Font.Gotham, {LayoutOrder = 2}) end
    local box = make("TextBox", row, {Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 3, ClearTextOnFocus = false, TextSize = 13,
        Font = Enum.Font.Gotham, Text = e.value or "", PlaceholderText = TR(tostring(e.cfg.Placeholder or "")), TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd}, {BackgroundColor3 = "Background", TextColor3 = "Text", PlaceholderColor3 = "Muted"})
    corner(box, 8)
    pad(box, 10, 0, 10, 0)
    local st = stroke(box, "Primary", 1.2, 0.8)
    box.Focused:Connect(function() tween(st, 0.15, {Transparency = 0}) end)
    box.FocusLost:Connect(function()
        tween(st, 0.2, {Transparency = 0.8})
        e.value = box.Text
        fire(e, e.value)
    end)
    e.repaint = function() box.Text = e.value or "" end
end

function RENDER.Paragraph(win, body, e)
    local row = rowBase(body, e, false)
    list(row, 6)
    pad(row, 12, 10, 12, 10)
    local c = e.cfg
    if c.Thumbnail then
        local th = make("ImageLabel", row, {Size = UDim2.new(1, 0, 0, tonumber(c.ThumbnailSize) or 120), Image = c.Thumbnail,
            ScaleType = Enum.ScaleType.Crop, LayoutOrder = 1})
        corner(th, 8)
    end
    local line = make("Frame", row, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2})
    local left = 0
    if c.Image then
        local size = tonumber(c.ImageSize) or 30
        if tostring(c.Image):find("://", 1, true) then
            local im = make("ImageLabel", line, {Size = UDim2.fromOffset(size, size), Image = c.Image})
            corner(im, 10)
        else
            size = 20
            UI.icon(line, c.Image, size, "Icon")
        end
        left = size + 10
    end
    local col = make("Frame", line, {Size = UDim2.new(1, -left, 0, 0), Position = UDim2.fromOffset(left, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
    list(col, 3)
    e.titleLabel = label(col, e.title, 13, "Text", Enum.Font.GothamBold, {LayoutOrder = 1})
    e.descLabel = label(col, e.desc or "", 12, "Muted", Enum.Font.Gotham, {LayoutOrder = 2})
    e.descLabel.Visible = (e.desc or "") ~= ""
    if c.Buttons then
        local bar = make("Frame", row, {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3})
        list(bar, 8, true)
        for i, b in ipairs(c.Buttons) do
            local btn = make("TextButton", bar, {Size = UDim2.new(1 / #c.Buttons, -6, 1, 0), Text = TR(tostring(b.Title)), TextSize = 12,
                Font = Enum.Font.GothamBold, TextColor3 = WHITE, LayoutOrder = i}, {BackgroundColor3 = "Primary"})
            corner(btn, 8)
            btn.MouseButton1Click:Connect(function() if b.Callback then task.spawn(b.Callback) end end)
        end
    end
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

local Tab = {}
Tab.__index = Tab

local function renderSection(tab, sec)
    if sec.frame then return end
    if sec.custom then
        local holder = make("Frame", tab.page, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = sec.order})
        sec.frame = holder
        local ok, err = pcall(sec.custom, holder, tab.win)
        if not ok and K.log then K.log("menu painel: " .. tostring(err)) end
        return
    end
    local card = make("Frame", tab.page, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0.04,
        LayoutOrder = sec.order}, {BackgroundColor3 = "Element"})
    corner(card, 12)
    stroke(card, "Outline", 1, 0.9)
    sheen(card, WHITE, Color3.fromRGB(214, 216, 226), 90)
    sec.frame = card
    list(card, 0)
    local head = make("TextButton", card, {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 1})
    local mark = make("Frame", head, {Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(12, 12)}, {BackgroundColor3 = "Primary"})
    corner(mark, true)
    label(head, sec.title, 13, "Text", Enum.Font.GothamBold, {Size = UDim2.new(1, -58, 1, 0), Position = UDim2.fromOffset(23, 0),
        AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false})
    local arrow = UI.icon(head, sec.opened and "chevron-up" or "chevron-down", 13, "Muted", {Position = UDim2.new(1, -27, 0, 14)})
    local body = make("Frame", card, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2,
        Visible = sec.opened})
    list(body, 0)
    sec.body = body
    head.MouseButton1Click:Connect(function()
        sec.opened = not sec.opened
        if sec.opened then renderBody(sec) end
        body.Visible = sec.opened
        local ic = K.mods.icons
        local p = ic and ic.map[sec.opened and "chevron-up" or "chevron-down"]
        if p and arrow.Image ~= "" then arrow.ImageRectOffset = Vector2.new(p[1], p[2]) end
    end)
    if sec.opened then renderBody(sec) end
end

local function renderTab(tab)
    if tab.page then return end
    local page = make("Frame", tab.win.content, {Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false})
    list(page, 8)
    tab.page = page
    if tab.index == 1 and tab.win.banner then
        local box = make("Frame", page, {Size = UDim2.new(1, 0, 0, 92), LayoutOrder = -1, BackgroundTransparency = 1})
        local art = make("ImageLabel", box, {Size = UDim2.fromScale(1, 1), Image = tab.win.banner, ScaleType = Enum.ScaleType.Crop, BackgroundTransparency = 1})
        corner(art, 10)
        local veil = make("Frame", box, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0)})
        corner(veil, 10)
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.7, 0.85), NumberSequenceKeypoint.new(1, 1)})
        g.Parent = veil
        label(box, "KOVAK HUB", 22, "Text", Enum.Font.GothamBlack, {Position = UDim2.fromOffset(16, 36), Size = UDim2.new(1, -32, 0, 26),
            AutomaticSize = Enum.AutomaticSize.None})
        label(box, tab.win.bannerSub or "", 11, "Muted", Enum.Font.GothamMedium, {Position = UDim2.fromOffset(17, 64), Size = UDim2.new(1, -32, 0, 14),
            AutomaticSize = Enum.AutomaticSize.None})
    end
    for _, sec in ipairs(tab.sections) do renderSection(tab, sec) end
end

function Tab:Section(cfg)
    cfg = cfg or {}
    self.count = self.count + 1
    local opened = cfg.Opened
    if opened == nil then opened = false end
    local sec = setmetatable({tab = self, title = tostring(cfg.Title or ""), opened = opened, items = {}, count = 0, order = self.count}, Section)
    self.sections[#self.sections + 1] = sec
    if self.page then renderSection(self, sec) end
    return sec
end

function Tab:Custom(builder)
    self.count = self.count + 1
    local sec = {custom = builder, order = self.count, items = {}}
    self.sections[#self.sections + 1] = sec
    if self.page then renderSection(self, sec) end
    return sec
end

local Window = {}
Window.__index = Window

function Window:Tab(cfg)
    cfg = cfg or {}
    local index = #self.tabs + 1
    local tab = setmetatable({win = self, title = tostring(cfg.Title or ("Tab " .. index)), icon = cfg.Icon, sections = {}, count = 0, index = index}, Tab)
    self.tabs[index] = tab
    self.sideCount = self.sideCount + 1
    local btn = make("TextButton", self.side, {Size = UDim2.new(1, 0, 0, 32), LayoutOrder = self.sideCount, BackgroundTransparency = 1},
        {BackgroundColor3 = "Primary"})
    corner(btn, 9)
    local fade = Instance.new("UIGradient")
    fade.Transparency = NumberSequence.new(0, 0.85)
    fade.Parent = btn
    local bar = make("Frame", btn, {Size = UDim2.fromOffset(2, 14), Position = UDim2.fromOffset(0, 9), BackgroundTransparency = 1}, {BackgroundColor3 = "Primary"})
    corner(bar, true)
    local ic, glyph = UI.tile(btn, cfg.Icon or "circle", 20, nil, {Position = UDim2.fromOffset(9, 6)})
    local txt = label(btn, tab.title, 12, "Muted", Enum.Font.GothamMedium, {Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(36, 0),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    tab.button, tab.bar, tab.iconImage, tab.text, tab.glyph = btn, bar, ic, txt, glyph
    btn.MouseButton1Click:Connect(function() self:SelectTab(tab) end)
    if self.compact then txt.Visible = false ic.Position = UDim2.new(0.5, -10, 0, 6) end
    return tab
end

function Window:Divider()
    self.sideCount = self.sideCount + 1
    local d = make("Frame", self.side, {Size = UDim2.new(1, -16, 0, 1), LayoutOrder = self.sideCount, BackgroundTransparency = 0.85}, {BackgroundColor3 = "Outline"})
    return d
end

function Window:SelectTab(which)
    local tab = type(which) == "number" and self.tabs[which] or which
    if not tab or not tab.button then return end
    local old = self.current
    self.current = tab
    if old and old ~= tab then
        old.button.BackgroundTransparency = 1
        old.bar.BackgroundTransparency = 1
        old.text.TextColor3 = UI.theme.Muted
        if old.glyph then old.glyph.ImageColor3 = UI.theme.Icon end
        if old.page then old.page.Visible = false end
    end
    renderTab(tab)
    tab.page.Visible = true
    tab.button.BackgroundTransparency = 0.8
    tab.bar.BackgroundTransparency = 0
    tab.text.TextColor3 = UI.theme.Text
    if tab.glyph then tab.glyph.ImageColor3 = UI.theme.Primary end
    self.title.Text = tab.title
    self.title.TextTransparency = 1
    tween(self.title, 0.3, {TextTransparency = 0})
    self.content.CanvasPosition = Vector2.new(0, 0)
    tab.page.Position = UDim2.fromOffset(18, 0)
    tween(tab.page, 0.3, {Position = UDim2.fromOffset(0, 0)})
end

function Window:apply()
    local vx, vy = viewport()
    local portrait = vy > vx
    local w, h = 660, 420
    if portrait then w, h = 400, 560 end
    local fit = math.min((vx - 36) / w, (vy - 36) / h)
    local mobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local s = math.max(0.5, math.min(mobile and 1.05 or 1.2, fit)) * self.userScale
    if self.big then
        w, h = math.floor((vx - 24) / s), math.floor((vy - 24) / s)
    end
    local compact = portrait or (mobile and vx < 700)
    self.compact = compact
    local sw = compact and 48 or 164
    self.scale.Scale = s
    self.root.Size = UDim2.fromOffset(w, h)
    self.side.Size = UDim2.new(0, sw, 1, -48)
    self.holder.Position = UDim2.fromOffset(sw + 14, 44)
    self.holder.Size = UDim2.new(1, -(sw + 20), 1, -50)
    for _, t in ipairs(self.tabs) do
        t.text.Visible = not compact
        t.iconImage.Position = compact and UDim2.new(0.5, -12, 0, 5) or UDim2.fromOffset(7, 5)
    end
end

function Window:IsOpen() return self.opened end

function Window:Open()
    if self.destroyed or self.opened then return end
    self.opened = true
    self.root.Visible = true
    self.bubble.Visible = false
    local s = self.scale.Scale
    self.scale.Scale = s * 0.86
    tween(self.scale, 0.35, {Scale = s}, Enum.EasingStyle.Back)
    for _, fn in ipairs(self.openFns) do task.spawn(fn) end
end

function Window:Close()
    if self.destroyed or not self.opened then return end
    self.opened = false
    self.drag = nil
    self.root.Visible = false
    self.bubble.Visible = true
end

function Window:Toggle() if self.opened then self:Close() else self:Open() end end
function Window:OnOpen(fn) self.openFns[#self.openFns + 1] = fn end
function Window:OnClose(fn) self.closeFn = fn end
function Window:SetToggleKey(key) self.toggleKey = key end
function Window:SetUIScale(n) self.userScale = math.max(0.6, math.min(1.4, tonumber(n) or 1)) self:apply() end
function Window:ToggleTransparency(on) self.main.BackgroundTransparency = on and 0.14 or 0 end
function Window:Tag(cfg)
    self.tag.Text = tostring(cfg.Title or "")
    self.tag.Visible = self.tag.Text ~= ""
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
    for _, c in ipairs(self.conns) do c:Disconnect() end
    self.conns = {}
    self.gui:Destroy()
    if toastGui then toastGui:Destroy() toastGui = nil end
    if UI.window == self then UI.window = nil end
end

local function draggable(win, handle, target, onTap)
    handle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local start, pos = input.Position, target.Position
        local moved = false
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
    local win = setmetatable({tabs = {}, conns = {}, openFns = {}, sideCount = 0, userScale = 1, opened = true}, Window)
    UI.window = win
    if o.Theme and UI.themes[o.Theme] then UI.theme = UI.themes[o.Theme] end

    local gui = screen("KovakUI", 60)
    win.gui = gui
    local root = make("Frame", gui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(660, 420), BackgroundTransparency = 1})
    win.root = root
    win.scale = make("UIScale", root)

    for i = 1, 3 do
        local sh = make("Frame", root, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, i * 3),
            Size = UDim2.new(1, i * 6, 1, i * 6), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.78 + i * 0.06, ZIndex = 0})
        corner(sh, 12 + i * 3)
    end

    local main = make("Frame", root, {Size = UDim2.fromScale(1, 1), Active = true}, {BackgroundColor3 = "Background"})
    corner(main, 12)
    win.main = main
    local picture = make("ImageLabel", main, {Size = UDim2.fromScale(1, 1), Image = o.Background or "", ScaleType = Enum.ScaleType.Crop,
        ImageTransparency = o.BackgroundImageTransparency or 0.2, ZIndex = 0})
    corner(picture, 12)
    win.picture = picture
    local shade = make("Frame", main, {Size = UDim2.fromScale(1, 1), ZIndex = 0, BackgroundTransparency = 0.18}, {BackgroundColor3 = "Background"})
    corner(shade, 12)
    local rail = make("Frame", main, {Size = UDim2.new(0, 158, 1, -44), Position = UDim2.fromOffset(0, 44), BackgroundTransparency = 0.35, ZIndex = 0},
        {BackgroundColor3 = "Sidebar"})
    corner(rail, 12)
    make("Frame", main, {Size = UDim2.new(0, 1, 1, -44), Position = UDim2.fromOffset(158, 44), BackgroundTransparency = 0.92, ZIndex = 0},
        {BackgroundColor3 = "Outline"})
    local snow = make("Frame", main, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0})
    win.snow = snow
    local flakes = {}
    for i = 1, 14 do
        local d = 2 + (i % 2)
        local f = make("Frame", snow, {Size = UDim2.fromOffset(d, d), BackgroundColor3 = WHITE, BackgroundTransparency = 0.6 + (i % 3) * 0.1})
        corner(f, true)
        flakes[i] = {o = f, x = math.random(), y = math.random(), v = 0.03 + d * 0.01, p = math.random() * 6}
    end
    local edge = stroke(main, "Outline", 1.4, 0.45)
    local glow = Instance.new("UIGradient")
    glow.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, hex("#e5484d")), ColorSequenceKeypoint.new(0.45, hex("#2a2d36")),
        ColorSequenceKeypoint.new(1, hex("#8b6cff"))})
    glow.Rotation = 35
    glow.Parent = edge

    local bar = make("Frame", main, {Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true})
    make("Frame", main, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 44), BackgroundTransparency = 0.92, ZIndex = 2}, {BackgroundColor3 = "Outline"})
    local brand = label(bar, "", 14, "Text", Enum.Font.GothamBlack, {Size = UDim2.fromOffset(92, 44), Position = UDim2.fromOffset(98, 0),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false})
    brand.Text = "KOVAK"
    win.title = label(bar, tostring(o.Subtitle or ""), 12, "Muted", Enum.Font.GothamMedium, {Size = UDim2.new(1, -320, 0, 44), Position = UDim2.fromOffset(172, 0),
        AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd})
    win.tag = make("TextLabel", bar, {Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -104, 0, 12), BackgroundTransparency = 0.85,
        Font = Enum.Font.GothamBold, TextSize = 11, Text = "", Visible = false}, {BackgroundColor3 = "Primary", TextColor3 = "Text"})
    corner(win.tag, 6)
    UI.dots(bar, function()
        UI:Popup({Title = o.CloseTitle or "Kovak HUB", Content = o.CloseText or "", Buttons = {
            {Title = o.CloseYes or "OK", Variant = "Primary", Callback = function() if win.closeFn then win.closeFn() else win:Destroy() end end},
            {Title = o.CloseNo or "X", Variant = "Tertiary"},
        }})
    end, function() win:Close() end, function() win.big = not win.big win:apply() end)

    local side = make("ScrollingFrame", main, {Position = UDim2.fromOffset(8, 52), Size = UDim2.new(0, 142, 1, -60), BackgroundTransparency = 1,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y})
    list(side, 2)
    win.side = side

    win.holder = make("Frame", main, {Position = UDim2.fromOffset(167, 52), Size = UDim2.new(1, -173, 1, -58), BackgroundTransparency = 1, ClipsDescendants = true})
    local content = make("ScrollingFrame", win.holder, {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 2,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y}, {ScrollBarImageColor3 = "Muted"})
    win.content = content
    win.banner, win.bannerSub = o.Banner, o.BannerSub

    local lights = make("Frame", root, {Size = UDim2.new(1, -110, 0, 16), Position = UDim2.fromOffset(40, -6), BackgroundTransparency = 1, ZIndex = 8})
    win.lights = lights
    make("Frame", lights, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 5), BackgroundColor3 = hex("#2f6b4a"), BackgroundTransparency = 0.25, ZIndex = 8})
    local bulbs = {}
    local BULB = {hex("#ff4d5e"), hex("#ffd479"), hex("#37e08a"), hex("#54a8ff"), hex("#c084fc")}
    for i = 1, 17 do
        local col = BULB[(i - 1) % #BULB + 1]
        local glow = make("Frame", lights, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((i - 0.5) / 17, 0, 0, 9 + (i % 2) * 2),
            Size = UDim2.fromOffset(13, 15), BackgroundColor3 = col, BackgroundTransparency = 0.75, ZIndex = 8})
        corner(glow, true)
        local bulb = make("Frame", glow, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 8),
            BackgroundColor3 = col, ZIndex = 9})
        corner(bulb, true)
        bulbs[i] = {glow, bulb}
    end
    local emblem, spin = UI.emblem(root, 46, 20, o.Emblem)
    emblem.Position = UDim2.new(1, -10, 0, 10)

    local bubble = make("TextButton", gui, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 44, 0.5, 0), Size = UDim2.fromOffset(62, 62),
        BackgroundTransparency = 1, Visible = false, ZIndex = 30})
    win.bubble = bubble
    local mini, spinMini = UI.emblem(bubble, 52, 30, o.Emblem)
    mini.Position = UDim2.fromScale(0.5, 0.5)
    UI.addZone(main)
    UI.addZone(bubble)

    draggable(win, bar, root)
    draggable(win, bubble, bubble, function() win:Open() end)

    win.conns[#win.conns + 1] = UIS.InputChanged:Connect(function(input)
        if win.drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            win.drag(input.Position.X, input.Position.Y)
        end
    end)
    win.conns[#win.conns + 1] = UIS.InputEnded:Connect(function(input)
        if win.drag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            win.drag = nil
            content.ScrollingEnabled = true
            local fn = win.dragEnd
            win.dragEnd = nil
            if fn then fn() end
        end
    end)
    win.conns[#win.conns + 1] = UIS.InputBegan:Connect(function(input, gp)
        if not gp and win.toggleKey and input.KeyCode == win.toggleKey then win:Toggle() end
    end)
    local clock, lastV = 0, ""
    win.conns[#win.conns + 1] = RS.RenderStepped:Connect(function(dt)
        clock = clock + dt
        if not win.opened then spinMini(clock) return end
        spin(clock)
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
    win.conns[#win.conns + 1] = RS.Heartbeat:Connect(function()
        local x, y = viewport()
        local v = math.floor(x) .. "x" .. math.floor(y)
        if v ~= lastV then lastV = v win:apply() end
    end)

    win.refresh = function()
        for _, t in ipairs(win.tabs) do t.text.TextColor3 = (t == win.current) and UI.theme.Text or UI.theme.Muted end
        for _, t in ipairs(win.tabs) do
            for _, sec in ipairs(t.sections) do
                for _, e in ipairs(sec.items) do
                    if e.kind == "Toggle" and e.repaint then e.repaint(true) end
                end
            end
        end
    end
    win:apply()
    UI.startCursor()
    local s = win.scale.Scale
    win.scale.Scale = s * 0.8
    tween(win.scale, 0.45, {Scale = s}, Enum.EasingStyle.Back)
    return win
end

function UI:Popup(o)
    local gui = screen("KovakPopup", 1002)
    local dim = make("TextButton", gui, {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1})
    tween(dim, 0.2, {BackgroundTransparency = 0.45})
    local card = make("Frame", dim, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Active = true}, {BackgroundColor3 = "Dialog"})
    corner(card, 16)
    stroke(card, "Outline", 1, 0.6)
    local sc = make("UIScale", card, {Scale = 0.85})
    tween(sc, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
    pad(card, 16, 8, 16, 14)
    list(card, 10)
    local function close() gui:Destroy() end
    local top = make("Frame", card, {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 1})
    local row = UI.dots(top, close, close, close)
    row.Position = UDim2.fromOffset(-12, -3)
    label(card, tostring(o.Title or ""), 16, "Text", Enum.Font.GothamBold, {LayoutOrder = 2})
    if o.Content and o.Content ~= "" then label(card, tostring(o.Content), 12, "Muted", Enum.Font.Gotham, {LayoutOrder = 3}) end
    for i, b in ipairs(o.Buttons or {{Title = "OK"}}) do
        local primary = b.Variant == "Primary"
        local btn = make("TextButton", card, {Size = UDim2.new(1, 0, 0, 36), Text = TR(tostring(b.Title)), TextSize = 13, Font = Enum.Font.GothamBold,
            LayoutOrder = 3 + i}, {BackgroundColor3 = primary and "Primary" or "Element", TextColor3 = primary and "Text" or "Muted"})
        corner(btn, 10)
        btn.MouseButton1Click:Connect(function()
            close()
            if b.Callback then task.spawn(b.Callback) end
        end)
    end
    return {Close = close}
end

return UI
