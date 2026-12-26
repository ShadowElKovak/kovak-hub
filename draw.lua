local K = shared.Kovak
local S = {}
K.mods.draw = S

local Players = K.Services.Players
local RS = K.Services.RunService
local UIS = K.Services.UserInputService
local TweenService = K.Services.TweenService
local CFG = K.CFG
local LP = K.LP

local LETHAL_ANIM = "10503381238"
local DEFAULTS = {
    DR_Delay = 0.285, DR_PathDelay = 0.1, DR_PatternTime = 0.25, DR_MaxSpeed = 160, DR_Smooth = 5.8,
    DR_AimOffset = 1, DR_Range = 8, DR_Cancel = 0.4, DR_LockTime = 0.1, DR_Predict = 0.05, DR_ArmSmooth = 10,
    DR_Blue = "0,-3", DR_Red = "0,3", DR_Path = "",
}
for k, v in pairs(DEFAULTS) do
    if CFG[k] == nil then CFG[k] = v end
end

local function parsePoint(str, fallback)
    local x, y = tostring(str or ""):match("^(%-?[%d%.]+),(%-?[%d%.]+)$")
    if not x then return fallback end
    return {math.clamp(tonumber(x), -60, 60), math.clamp(tonumber(y), -60, 60)}
end
local function packPoint(p) return string.format("%.2f,%.2f", p[1], p[2]) end
local function readPath()
    local out = {}
    for entry in string.gmatch(tostring(CFG.DR_Path or ""), "[^;]+") do
        local p = parsePoint(entry)
        if p and #out < 400 then out[#out + 1] = p end
    end
    return #out >= 2 and out or {}
end
local function writePath(list)
    local parts = {}
    for i, p in ipairs(list) do parts[i] = packPoint(p) end
    CFG.DR_Path = table.concat(parts, ";")
    if K.saveConfig then pcall(K.saveConfig) end
end
local function getBlue() return parsePoint(CFG.DR_Blue, {0, -3}) end
local function getRed() return parsePoint(CFG.DR_Red, {0, 3}) end

local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local function resample(path, smooth)
    local spacing = 0.25
    local cum = {0}
    for i = 2, #path do cum[i] = cum[i - 1] + (path[i] - path[i - 1]).Magnitude end
    local length = cum[#path]
    local count = math.max(math.ceil(length / spacing), 2)
    local even, j = {}, 1
    for k = 0, count do
        local s = length * k / count
        while j < #path - 1 and cum[j + 1] < s do j = j + 1 end
        local seg = cum[j + 1] - cum[j]
        even[k + 1] = path[j]:Lerp(path[j + 1], seg > 0 and math.clamp((s - cum[j]) / seg, 0, 1) or 0)
    end
    local radius = math.clamp(tonumber(smooth) or 5.8, 0, 500)
    local whole = math.floor(radius)
    local frac = radius - whole
    local function avg(i, r)
        r = math.min(r, i - 1, #even - i)
        local sum = Vector3.zero
        for o = -r, r do sum = sum + even[i + o] end
        return sum / (2 * r + 1)
    end
    local out = {}
    for i = 1, #even do
        local base = avg(i, whole)
        out[i] = frac > 0 and base:Lerp(avg(i, whole + 1), frac) or base
    end
    return out, length
end

local function buildPath(root, target)
    local toTarget = flat(target.Position - root.Position)
    if toTarget.Magnitude < 0.05 then
        toTarget = flat(root.CFrame.LookVector)
        if toTarget.Magnitude < 0.05 then toTarget = Vector3.new(0, 0, -1) end
    end
    local forward = toTarget.Unit
    local left = Vector3.new(forward.Z, 0, -forward.X)
    local width = math.max(toTarget.Magnitude, 1)
    local blue, red, drawn = getBlue(), getRed(), readPath()
    local bx, by = red[1] - blue[1], red[2] - blue[2]
    local baseline = math.max(math.sqrt(bx * bx + by * by), 0.5)
    local ux, uy = bx / baseline, by / baseline
    local path = {flat(root.Position - target.Position)}
    for _, p in ipairs(drawn) do
        local dx, dy = p[1] - blue[1], p[2] - blue[2]
        local along = (dx * ux + dy * uy) / baseline
        local side = dy * ux - dx * uy
        path[#path + 1] = forward * ((along - 1) * width) + left * side
    end
    path[#path + 1] = Vector3.zero
    local offsets, total = resample(path, CFG.DR_Smooth)
    local ptime = tonumber(CFG.DR_PatternTime) or 0.25
    local maxSpeed = tonumber(CFG.DR_MaxSpeed) or 160
    local speed = ptime > 0 and total / ptime or 1000
    if maxSpeed > 0 then speed = math.min(speed, maxSpeed) end
    return forward, offsets, math.min(speed, 1000), total
end

local function armOf(model)
    return model:FindFirstChild("Right Arm") or model:FindFirstChild("RightUpperArm")
        or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart")
end
local function bodyOf(model)
    return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
end
local function findTarget()
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    local range = tonumber(CFG.DR_Range) or 8
    local best, bestBody, dist = nil, nil, range
    for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, range, params)) do
        local model = part:FindFirstAncestorOfClass("Model")
        local h = model and model:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 and model ~= char then
            local arm = armOf(model)
            if arm then
                local d = (root.Position - arm.Position).Magnitude
                if d < dist then dist, best, bestBody = d, arm, bodyOf(model) or arm end
            end
        end
    end
    return best, bestBody
end

local running, enabled = false, false
local conns = {}
local noclipOn = false
local changed = {}
local cancelFn

local function restoreCollide()
    for part in pairs(changed) do
        if part and part.Parent then part.CanCollide = true end
        changed[part] = nil
    end
end

local function runDash()
    if running or not enabled then return end
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end
    local target, body = findTarget()
    if not target then return end
    running = true

    local bv, bav, conn
    local finished = false
    local function finish(forced)
        if finished then return end
        finished = true
        cancelFn = nil
        if conn then conn:Disconnect() end
        if bv then bv:Destroy() end
        if bav then bav:Destroy() end
        noclipOn = false
        restoreCollide()
        if root and root.Parent then
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(0, math.min(v.Y, 0), 0)
        end
        if hum and hum.Parent then hum.AutoRotate = true end
        running = false
    end
    cancelFn = function() finish(true) end

    task.wait(math.max(tonumber(CFG.DR_Delay) or 0, 0))
    if not enabled or not root.Parent or hum.Health <= 0 then finish(true) return end
    local t2, b2 = findTarget()
    if t2 then target, body = t2, b2
    elseif not target.Parent then finish(true) return end

    pcall(function()
        local toward = flat(target.Position - root.Position)
        if toward.Magnitude > 0.05 then
            hum.AutoRotate = false
            root.CFrame = CFrame.lookAt(root.Position, root.Position + toward.Unit)
        end
    end)
    K.directDash("fwd")
    local pd = math.max(tonumber(CFG.DR_PathDelay) or 0, 0)
    if pd > 0 then
        task.wait(pd)
        if not enabled or not root.Parent or hum.Health <= 0 or not target.Parent then finish(true) return end
    end

    local forward, offsets, speed, total
    local ok = pcall(function()
        forward, offsets, speed, total = buildPath(root, target)
        noclipOn = true
        hum.AutoRotate = false
        root.CFrame = CFrame.lookAt(root.Position, root.Position + forward)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.P = 1e5
        bv.Velocity = Vector3.zero
        bv.Parent = root
        bav = Instance.new("BodyAngularVelocity")
        bav.MaxTorque = Vector3.new(0, 1e6, 0)
        bav.P = 15000
        bav.Parent = root
    end)
    if not ok then finish(true) return end

    local startT = os.clock()
    local maxT = math.max(1.5, total / math.max(speed, 1) * 2)
    local trav, locked, lockT0 = 0, false, 0
    local hitDist = 0.1
    local cancelT = tonumber(CFG.DR_Cancel) or 0.4
    local lockTime = math.max(tonumber(CFG.DR_LockTime) or 0, 0)
    local predT = math.max(tonumber(CFG.DR_Predict) or 0, 0)
    local armK = math.max(tonumber(CFG.DR_ArmSmooth) or 10, 0)
    local prevBody = (body or target).Position
    local armLocal = (body or target).CFrame:PointToObjectSpace(target.Position)
    local tVel = Vector3.zero

    local function pathAt(s)
        local f = math.clamp(s / total, 0, 1) * (#offsets - 1)
        local i = math.floor(f)
        return offsets[i + 1]:Lerp(offsets[math.min(i + 2, #offsets)], f - i)
    end
    local function faceDir(dir)
        local look = flat(root.CFrame.LookVector)
        if look.Magnitude > 0.01 then
            look = look.Unit
            bav.AngularVelocity = Vector3.new(0, math.atan2(look:Cross(dir).Y, look:Dot(dir)) * 30, 0)
        end
    end

    local function step(dt)
        if finished then return end
        if not enabled or not target.Parent or not root.Parent or hum.Health <= 0 then finish(false) return end
        local th = target.Parent:FindFirstChildOfClass("Humanoid")
        if th and th.Health <= 0 then finish(false) return end
        local elapsed = os.clock() - startT
        local rootPos = root.Position
        local targetPos, bodyPos
        if body and body.Parent then
            local cf = body.CFrame
            bodyPos = cf.Position
            armLocal = armLocal:Lerp(cf:PointToObjectSpace(target.Position), armK > 0 and (1 - math.exp(-armK * dt)) or 1)
            targetPos = cf:PointToWorldSpace(armLocal)
        else
            targetPos = target.Position
            bodyPos = targetPos
        end
        hum.AutoRotate = false
        if dt > 0 then
            local m = (bodyPos - prevBody) / dt
            if m.Magnitude > 200 then m = m.Unit * 200 end
            tVel = tVel:Lerp(m, 1 - math.exp(-30 * dt))
        end
        prevBody = bodyPos
        local lead = predT + math.clamp(LP:GetNetworkPing(), 0, 0.4)
        local shift = tVel * lead
        if shift.Magnitude > 30 then shift = shift.Unit * 30 end
        local aimPos = targetPos + shift
        local progress = math.clamp(trav / total, 0, 1)
        local anchor = targetPos + shift * (progress * progress)
        local toAim = flat(aimPos - rootPos)
        local aimDist = toAim.Magnitude
        local velocity = bv.Velocity

        if trav >= total - 0.3 then

            if not locked and aimDist <= hitDist + 1 then locked, lockT0 = true, os.clock() end
            local drift = flat(tVel)
            local closing = Vector3.zero
            if aimDist > hitDist then
                closing = toAim.Unit * math.clamp((aimDist - hitDist) * math.min(60, 0.9 / math.max(dt, 1 / 240)), 0, speed)
            end
            velocity = Vector3.new(drift.X + closing.X, 0, drift.Z + closing.Z)
            bav.AngularVelocity = Vector3.zero
            if aimDist > 0.75 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + toAim.Unit)
            end
        else
            local d = math.clamp(dt, 1 / 240, 1 / 20)
            local here = pathAt(trav)
            local nextAt = math.min(trav + speed * d, total)
            local fix = flat(anchor + here - rootPos) * math.min(30, 0.3 / d)
            if fix.Magnitude > speed * 0.3 then fix = fix.Unit * speed * 0.3 end
            local want = flat(pathAt(nextAt) - here) / d + fix
            trav = nextAt
            if want.Magnitude > speed * 1.5 then want = want.Unit * speed * 1.5 end
            if want.Magnitude > 0.05 then
                velocity = Vector3.new(want.X, 0, want.Z)
                faceDir(want.Unit)
            end
        end

        local climb = math.clamp((aimPos.Y + (tonumber(CFG.DR_AimOffset) or 1) - rootPos.Y) * 30, -120, 120)
        bv.Velocity = Vector3.new(velocity.X, climb, velocity.Z)

        if locked and elapsed > cancelT and os.clock() - lockT0 >= lockTime then finish(true) return end
        if elapsed > maxT then finish(false) end
    end
    conn = RS.PreSimulation and RS.PreSimulation:Connect(function(dt)
        if not pcall(step, dt) then finish(true) end
    end) or RS.Heartbeat:Connect(function(dt)
        if not pcall(step, dt) then finish(true) end
    end)
end

local function hookChar(char)
    local h = char:WaitForChild("Humanoid", 10)
    if not h or not enabled then return end
    table.insert(conns, h.AnimationPlayed:Connect(function(track)
        if K.animIdOf(track) == LETHAL_ANIM then task.spawn(runDash) end
    end))
end

function S.setEnabled(on)
    CFG.DR_On = on and true or false
    enabled = on and true or false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    if cancelFn then pcall(cancelFn) end
    noclipOn = false
    restoreCollide()
    if not enabled then return end
    table.insert(conns, RS.Stepped:Connect(function()
        if not noclipOn then return end
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char}
        for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 20, params)) do
            if part.CanCollide then
                local model = part:FindFirstAncestorOfClass("Model")
                if model and model:FindFirstChildOfClass("Humanoid") then
                    part.CanCollide = false
                    changed[part] = true
                end
            end
        end
    end))
    table.insert(conns, LP.CharacterAdded:Connect(function(c) task.spawn(hookChar, c) end))
    if LP.Character then task.spawn(hookChar, LP.Character) end
end

function S.run()
    local was = enabled
    enabled = true
    runDash()
    enabled = was
end

function S.stopAll()
    S.setEnabled(false)
    S.closeEditor()
end

function S.resetDefaults()
    for k, v in pairs(DEFAULTS) do CFG[k] = v end
    if K.saveConfig then pcall(K.saveConfig) end
end

local editorGui
function S.closeEditor()
    if editorGui then pcall(function() editorGui:Destroy() end) editorGui = nil end
end

function S.openEditor()
    S.closeEditor()
    local PPS = 9
    local W, H = 300, 330
    local sg = Instance.new("ScreenGui")
    sg.Name = "KovakDraw" sg.ResetOnSpawn = false sg.DisplayOrder = 95
    sg.Parent = K.getGuiParent()
    editorGui = sg

    local win = Instance.new("Frame")
    win.AnchorPoint = Vector2.new(0.5, 0.5) win.Position = UDim2.fromScale(0.5, 0.5)
    win.Size = UDim2.fromOffset(W, H) win.BackgroundColor3 = Color3.fromRGB(14, 9, 28) win.Parent = sg
    Instance.new("UICorner", win).CornerRadius = UDim.new(0, 14)
    local st = Instance.new("UIStroke", win) st.Color = Color3.fromRGB(139, 92, 246) st.Thickness = 2

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1 title.Position = UDim2.fromOffset(14, 8) title.Size = UDim2.new(1, -28, 0, 22)
    title.Font = Enum.Font.GothamBold title.TextSize = 15 title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(235, 228, 255)
    title.Text = K.getLang and K.getLang() == "en" and "Draw the dash path" or "Desenhe o caminho do dash"
    title.Parent = win

    local function chip(label, idx, fn)
        label = K.tr(label)
        local b = Instance.new("TextButton")
        b.Position = UDim2.new(0.25 * (idx - 1), 6, 0, 36) b.Size = UDim2.new(0.25, -8, 0, 28)
        b.BackgroundColor3 = Color3.fromRGB(44, 30, 84) b.Text = label b.Font = Enum.Font.GothamBold b.TextSize = 11
        b.TextColor3 = Color3.new(1, 1, 1) b.AutoButtonColor = true b.Parent = win
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.MouseButton1Click:Connect(function() pcall(fn, b) end)
        return b
    end

    local canvas = Instance.new("Frame")
    canvas.Position = UDim2.fromOffset(10, 70) canvas.Size = UDim2.new(1, -20, 1, -80)
    canvas.BackgroundColor3 = Color3.fromRGB(8, 5, 18) canvas.ClipsDescendants = true canvas.Parent = win
    Instance.new("UICorner", canvas).CornerRadius = UDim.new(0, 10)
    local cs = Instance.new("UIStroke", canvas) cs.Color = Color3.fromRGB(70, 50, 120) cs.Thickness = 1

    local hint = Instance.new("TextLabel")
    hint.BackgroundTransparency = 1 hint.Size = UDim2.new(1, 0, 0, 14) hint.Position = UDim2.fromOffset(0, 4)
    hint.Font = Enum.Font.Gotham hint.TextSize = 10 hint.TextColor3 = Color3.fromRGB(160, 150, 190)
    hint.Text = K.tr("Segure o círculo azul, arraste até o vermelho e solte")
    hint.Parent = canvas

    local function dot(color)
        local d = Instance.new("TextButton")
        d.AnchorPoint = Vector2.new(0.5, 0.5) d.Size = UDim2.fromOffset(20, 20) d.BackgroundColor3 = color
        d.Text = "" d.AutoButtonColor = false d.ZIndex = 4 d.Parent = canvas
        Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
        return d
    end
    local blueDot, redDot = dot(Color3.fromRGB(55, 138, 221)), dot(Color3.fromRGB(226, 75, 74))
    local function place(d, p) d.Position = UDim2.new(0.5, p[1] * PPS, 0.5, -p[2] * PPS) end

    local segs = {}
    local function clearSegs() for _, f in ipairs(segs) do f:Destroy() end segs = {} end
    local function addSeg(a, b)
        local ax, ay, bx, by = a[1] * PPS, -a[2] * PPS, b[1] * PPS, -b[2] * PPS
        local dx, dy = bx - ax, by - ay
        local len = math.sqrt(dx * dx + dy * dy)
        if len < 0.5 then return end
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5) f.BorderSizePixel = 0
        f.Position = UDim2.new(0.5, (ax + bx) / 2, 0.5, (ay + by) / 2)
        f.Size = UDim2.fromOffset(len + 2, 3) f.Rotation = math.deg(math.atan2(dy, dx))
        f.BackgroundColor3 = Color3.fromRGB(245, 245, 255) f.ZIndex = 2 f.Parent = canvas
        segs[#segs + 1] = f
    end
    local function redraw()
        clearSegs()
        local path = readPath()
        for i = 2, #path do addSeg(path[i - 1], path[i]) end
        place(blueDot, getBlue()) place(redDot, getRed())
    end
    redraw()

    local function refit(newBlue, newRed)
        local blue, red = getBlue(), getRed()
        local ox, oy = red[1] - blue[1], red[2] - blue[2]
        local nx, ny = newRed[1] - newBlue[1], newRed[2] - newBlue[2]
        local len2 = ox * ox + oy * oy
        if len2 < 0.01 then return end
        local cr, ci = (nx * ox + ny * oy) / len2, (ny * ox - nx * oy) / len2
        local moved = {}
        for i, p in ipairs(readPath()) do
            local dx, dy = p[1] - blue[1], p[2] - blue[2]
            moved[i] = {math.clamp(newBlue[1] + dx * cr - dy * ci, -60, 60), math.clamp(newBlue[2] + dx * ci + dy * cr, -60, 60)}
        end
        if #moved >= 2 then moved[1], moved[#moved] = {newBlue[1], newBlue[2]}, {newRed[1], newRed[2]} end
        CFG.DR_Blue, CFG.DR_Red = packPoint(newBlue), packPoint(newRed)
        writePath(moved)
    end

    local moveMode = false
    local moveBtn
    chip("VOLTAR", 1, function() S.closeEditor() end)
    chip("LIMPAR", 2, function() writePath({}) redraw() end)
    moveBtn = chip("MOVER: NÃO", 3, function(b)
        moveMode = not moveMode
        b.Text = K.tr(moveMode and "MOVER: SIM" or "MOVER: NÃO")
        hint.Text = K.tr(moveMode and "Arraste os círculos para mudar de lugar" or "Segure o círculo azul, arraste até o vermelho e solte")
    end)
    chip("PADRÃO", 4, function()
        refit({0, -3}, {0, 3}) writePath({}) redraw()
    end)

    local cur, mode, origin, p0, which, draft, dragPoint
    local function pointer(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
    local function begin(input, w)
        if cur or not pointer(input) then return end
        if moveMode then mode = "move" elseif w == "blue" then mode = "draw" else return end
        cur, origin, which = input, input.Position, w
        p0 = w == "blue" and getBlue() or getRed()
        dragPoint = {p0[1], p0[2]}
        clearSegs()
        if mode == "draw" then draft = {{p0[1], p0[2]}} end
    end
    blueDot.InputBegan:Connect(function(i) begin(i, "blue") end)
    redDot.InputBegan:Connect(function(i) begin(i, "red") end)
    local c1 = UIS.InputChanged:Connect(function(input)
        if not cur then return end
        local mouse = cur.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
        if input ~= cur and not mouse then return end
        local size = canvas.AbsoluteSize
        local lx, ly = math.max((size.X / 2 - 10) / PPS, 1), math.max((size.Y / 2 - 10) / PPS, 1)
        local p = {
            math.clamp(p0[1] + (input.Position.X - origin.X) / PPS, -lx, lx),
            math.clamp(p0[2] - (input.Position.Y - origin.Y) / PPS, -ly, ly),
        }
        if mode == "draw" then
            local last = draft[#draft]
            if #draft < 380 and (p[1] - last[1]) ^ 2 + (p[2] - last[2]) ^ 2 >= 0.1225 then
                draft[#draft + 1] = p
                addSeg(last, p)
            end
        else
            dragPoint = p
            place(which == "blue" and blueDot or redDot, p)
        end
    end)
    local c2 = UIS.InputEnded:Connect(function(input)
        if not cur then return end
        local same = input == cur or (cur.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
        if not same then return end
        cur = nil
        if mode == "draw" then
            if #draft >= 3 then
                local r = getRed()
                draft[#draft + 1] = {r[1], r[2]}
                writePath(draft)
            end
        else
            local nb = which == "blue" and dragPoint or getBlue()
            local nr = which == "red" and dragPoint or getRed()
            if (nr[1] - nb[1]) ^ 2 + (nr[2] - nb[2]) ^ 2 >= 2.25 then refit(nb, nr) end
        end
        draft = nil
        redraw()
    end)
    win.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() end)

    local dragWin, dStart, dPos
    title.Active = true
    title.InputBegan:Connect(function(i)
        if pointer(i) then dragWin, dStart, dPos = i, i.Position, win.Position end
    end)
    local c3 = UIS.InputChanged:Connect(function(i)
        if dragWin and (i == dragWin or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - dStart
            win.Position = UDim2.new(dPos.X.Scale, dPos.X.Offset + d.X, dPos.Y.Scale, dPos.Y.Offset + d.Y)
        end
    end)
    local c4 = UIS.InputEnded:Connect(function(i) if dragWin and (i == dragWin or i.UserInputType == Enum.UserInputType.MouseButton1) then dragWin = nil end end)
    win.Destroying:Connect(function() c3:Disconnect() c4:Disconnect() end)
end

return S
