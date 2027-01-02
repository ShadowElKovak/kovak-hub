local K = shared.Kovak
local S = {}
K.mods.moves = S

local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CFG = K.CFG
local LP = K.LP
local WS = workspace

local CLIMB_ANIM = "180436334"
local FRONT_DASH_ANIM = "10479335397"

local hooks = {}
local charConns = {}
local respawn

local function clear()
    for _, c in ipairs(charConns) do c:Disconnect() end
    charConns = {}
end

local function wired()
    for _ in pairs(hooks) do return true end
    return false
end

local function attach(char)
    clear()
    local hum = char and char:WaitForChild("Humanoid", 5)
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
    if not animator then return end
    charConns[1] = animator.AnimationPlayed:Connect(function(track)
        for _, fn in pairs(hooks) do task.spawn(fn, track) end
    end)
end

local function setHook(name, fn)
    hooks[name] = fn
    if wired() then
        if not respawn then
            respawn = LP.CharacterAdded:Connect(function(c) task.spawn(attach, c) end)
            if LP.Character then task.spawn(attach, LP.Character) end
        end
    else
        if respawn then respawn:Disconnect() respawn = nil end
        clear()
    end
end

local function animId(track)
    local a = track.Animation
    return a and tostring(a.AnimationId):match("%d+") or ""
end

local function wallAhead()
    local root, char = K.getRoot(), LP.Character
    if not root then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    local hit = WS:Raycast(root.Position, root.CFrame.LookVector * 6, params)
    if not hit then return false end
    local m = hit.Instance:FindFirstAncestorOfClass("Model")
    return not (m and m:FindFirstChildOfClass("Humanoid"))
end

local flip, lastClimb = false, 0
local function climbSide()
    local mode = CFG.ClimbSide or "alt"
    if mode == "left" then return "left" end
    if mode == "right" then return "right" end
    flip = not flip
    return flip and "right" or "left"
end

local climbBusy = false
local function onClimb(track)
    if animId(track) ~= CLIMB_ANIM or climbBusy or tick() - lastClimb < 0.8 or not wallAhead() then return end
    climbBusy = true
    task.wait(CFG.ClimbDelay or 0.35)
    climbBusy = false
    local root, hum = K.getRoot(), K.getHum()
    if not CFG.ClimbDash or not root or not hum or not wallAhead() then return end
    lastClimb = tick()
    pcall(function() track:Stop(0) end)
    hum:ChangeState(Enum.HumanoidStateType.Freefall)
    K.dash(climbSide())
    local look = root.CFrame.LookVector
    look = Vector3.new(look.X, 0, look.Z).Unit
    local up, total = CFG.ClimbPower or 180, 0.45
    local t = 0
    while t < total and root.Parent do
        local dt = RS.Heartbeat:Wait()
        t = t + dt
        local k = math.max(0, 1 - t / total)
        root.AssemblyLinearVelocity = look * (8 * k) + Vector3.new(0, up * k, 0)
    end
end

function S.setClimbDash(on)
    CFG.ClimbDash = on and true or false
    setHook("climb", on and onClimb or nil)
end

local function onFront(track)
    if animId(track) ~= FRONT_DASH_ANIM then return end
    task.wait(CFG.FrontCutTime or 0.3)
    local root = K.getRoot()
    if not CFG.FrontCut or not root then return end
    local m = root:FindFirstChild("moveme")
    if m then m:Destroy() end
    root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
end

function S.setFrontCut(on)
    CFG.FrontCut = on and true or false
    setHook("front", on and onFront or nil)
end

local lastPattern = 0
local function pattern(kind)
    if tick() - lastPattern < 1.5 then return end
    lastPattern = tick()
    local delay = kind == "trinity" and (CFG.TrinityDelay or 4.1) or (CFG.GraveDelay or 0.18)
    task.delay(delay, function()
        if (kind == "trinity" and not CFG.TrinityDash) or (kind == "grave" and not CFG.GraveDash) then return end
        local d = K.mods.draw
        if d and d.run then d.run() end
    end)
end

local function checkName(name)
    name = string.lower(tostring(name))
    if CFG.TrinityDash and name:find("trinity", 1, true) then pattern("trinity") end
    if CFG.GraveDash and name:find("grave", 1, true) then pattern("grave") end
end

local function onPatternAnim(track)
    local a = track.Animation
    checkName((a and a.Name or "") .. " " .. tostring(track.Name))
end

local function onRemote(args)
    local a = args and args[1]
    if type(a) == "table" and a.Goal == "Console Move" and typeof(a.Tool) == "Instance" then checkName(a.Tool.Name) end
end

local remoteOn = false
local function refreshPattern()
    local want = CFG.TrinityDash or CFG.GraveDash
    setHook("pattern", want and onPatternAnim or nil)
    if want and not remoteOn and K.CAN_RECORD and K.watchSkills(true) then
        remoteOn = true
        K.on("REMOTE_OUT", onRemote)
    elseif not want and remoteOn then
        remoteOn = false
        K.off("REMOTE_OUT", onRemote)
    end
end

function S.setTrinity(on) CFG.TrinityDash = on and true or false refreshPattern() end
function S.setGrave(on) CFG.GraveDash = on and true or false refreshPattern() end

local graySaved, grayAtm, grayToken = nil, nil, 0
function S.setGraySky(on)
    grayToken = grayToken + 1
    if not on then
        if graySaved then
            for k, v in pairs(graySaved.props) do pcall(function() Lighting[k] = v end) end
            for inst, rec in pairs(graySaved.skies) do
                pcall(function() for k, v in pairs(rec) do inst[k] = v end end)
            end
            for inst, parent in pairs(graySaved.atm) do pcall(function() inst.Parent = parent end) end
            graySaved = nil
        end
        if grayAtm then grayAtm:Destroy() grayAtm = nil end
        return
    end
    local props = {ClockTime = 14, Ambient = Color3.fromRGB(128, 128, 128), OutdoorAmbient = Color3.fromRGB(128, 128, 128), FogColor = Color3.fromRGB(150, 150, 150), FogEnd = 100000}
    graySaved = {props = {}, skies = {}, atm = {}}
    for k in pairs(props) do graySaved.props[k] = Lighting[k] end
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("Sky") then
            local rec = {}
            for _, k in ipairs({"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}) do
                pcall(function() rec[k] = c[k] c[k] = "" end)
            end
            graySaved.skies[c] = rec
        elseif c:IsA("Atmosphere") then
            graySaved.atm[c] = c.Parent
            c.Parent = nil
        end
    end
    for k, v in pairs(props) do pcall(function() Lighting[k] = v end) end
    grayAtm = Instance.new("Atmosphere")
    grayAtm.Density, grayAtm.Offset, grayAtm.Haze, grayAtm.Glare = 0.3, 1, 0, 0
    grayAtm.Color = Color3.fromRGB(160, 160, 160)
    grayAtm.Parent = Lighting
end

local legState, headState, legConn, headConn = {}, {}, nil, nil
local LEG_MESH, LEG_TEX = "rbxassetid://101851696", "rbxassetid://101851254"

local function applyLeg(char, on)
    if not char then return end
    local r6 = char:FindFirstChild("Right Leg")
    if r6 then
        local mesh = r6:FindFirstChild("KVLeg")
        if on and not mesh then
            mesh = Instance.new("SpecialMesh")
            mesh.Name = "KVLeg"
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId, mesh.TextureId = LEG_MESH, LEG_TEX
            mesh.Parent = r6
        elseif not on and mesh then
            mesh:Destroy()
        end
        return
    end
    local foot = char:FindFirstChild("RightFoot")
    local leg = char:FindFirstChild("KVLeg")
    if on and not leg and foot then
        leg = Instance.new("Part")
        leg.Name = "KVLeg"
        leg.Size = Vector3.new(1, 2, 1)
        leg.CanCollide, leg.CanTouch, leg.CanQuery, leg.Massless = false, false, false, true
        leg.CFrame = foot.CFrame * CFrame.new(0, 0.85, 0)
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId, mesh.TextureId = LEG_MESH, LEG_TEX
        mesh.Parent = leg
        local weld = Instance.new("Weld")
        weld.Part0, weld.Part1, weld.C0 = foot, leg, CFrame.new(0, 0.85, 0)
        weld.Parent = leg
        leg.Parent = char
    elseif not on and leg then
        leg:Destroy()
    end
    for _, n in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
        local p = char:FindFirstChild(n)
        if p then
            if on then
                if legState[p] == nil then legState[p] = p.Transparency end
                p.Transparency = 1
            elseif legState[p] ~= nil then
                p.Transparency = legState[p]
                legState[p] = nil
            end
        end
    end
end

local function applyHead(char, on)
    local head = char and char:FindFirstChild("Head")
    if not head then return end
    local list = {head}
    for _, c in ipairs(head:GetChildren()) do if c:IsA("Decal") then list[#list + 1] = c end end
    for _, p in ipairs(list) do
        if on then
            if headState[p] == nil then headState[p] = p.Transparency end
            p.Transparency = 1
        elseif headState[p] ~= nil then
            p.Transparency = headState[p]
            headState[p] = nil
        end
    end
end

function S.setLeg(on)
    if legConn then legConn:Disconnect() legConn = nil end
    applyLeg(LP.Character, on)
    if on then legConn = LP.CharacterAdded:Connect(function(c) task.wait(1) applyLeg(c, true) end) end
end

function S.setHeadless(on)
    if headConn then headConn:Disconnect() headConn = nil end
    applyHead(LP.Character, on)
    if on then headConn = LP.CharacterAdded:Connect(function(c) task.wait(1) applyHead(c, true) end) end
end

function S.stopAll()
    S.setClimbDash(false)
    S.setFrontCut(false)
    S.setTrinity(false)
    S.setGrave(false)
    S.setGraySky(false)
    S.setLeg(false)
    S.setHeadless(false)
end

return S
