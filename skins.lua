local K = shared.Kovak
local S = {}
K.mods.skins = S

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local CFG = K.CFG
local FILE = "KovakHUB_Skin.json"

local function L(pt, en)
    if K.getLang and K.getLang() == "en" then return en end
    return pt
end

local function say(pt, en, secs)
    K.notify(L("Skins", "Skins"), L(pt, en), secs or 4)
end

local function service(name)
    local ok, s = pcall(function() return game:GetService(name) end)
    return ok and s or nil
end

local function call(obj, names, ...)
    if not obj then return false, "indisponivel" end
    local err = "indisponivel"
    for _, name in ipairs(names) do
        local found, fn = pcall(function() return obj[name] end)
        if found and type(fn) == "function" then
            local res = table.pack(pcall(fn, obj, ...))
            if res[1] then return true, res[2] end
            err = res[2]
        end
    end
    return false, err
end

local CLOTHES = {"Shirt", "Pants", "ShirtGraphic"}
local PROPS = {"Shirt", "Pants", "GraphicTShirt", "Face", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
local COLORS = {"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}

local worn = nil
local undos = {}
local folder = nil
local wornChar = nil
local desc, own, history = nil, nil, {}
local busy = false
local names = {}

local function push(fn) undos[#undos + 1] = fn end

local function set(inst, prop, value)
    local ok, old = pcall(function() return inst[prop] end)
    if not ok then return end
    pcall(function() inst[prop] = value end)
    push(function() pcall(function() inst[prop] = old end) end)
end

local function detach(inst)
    local parent = inst.Parent
    inst.Parent = nil
    push(function()
        if parent and parent.Parent then inst.Parent = parent else inst:Destroy() end
    end)
end

local function attach(inst, parent)
    inst.Parent = parent
    push(function() inst:Destroy() end)
end

local function unwear()
    for i = #undos, 1, -1 do pcall(undos[i]) end
    undos = {}
    if folder then folder:Destroy() end
    folder, wornChar = nil, nil
end

local function loose(part)
    part.Anchored = false
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
end

local function weld(part, base, c0, c1)
    local w = Instance.new("Weld")
    w.Part0 = base
    w.Part1 = part
    w.C0 = c0
    w.C1 = c1
    w.Parent = part
    pcall(function() part.CFrame = base.CFrame * c0 * c1:Inverse() end)
    part.Parent = folder
end

local function stripJoints(part)
    for _, o in ipairs(part:GetDescendants()) do
        if o:IsA("JointInstance") or o:IsA("Constraint") or o:IsA("WeldConstraint") or o:IsA("LuaSourceContainer") then o:Destroy() end
    end
end

local function bodyAttachment(char, name)
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            local a = p:FindFirstChild(name)
            if a and a:IsA("Attachment") then return p, a end
        end
    end
end

local function addAccessory(char, acc)
    local handle = acc:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then return end
    local part = handle:Clone()
    stripJoints(part)
    part.Name = "KovynSkinPart"
    loose(part)
    local mine = part:FindFirstChildOfClass("Attachment")
    local base, other
    if mine then base, other = bodyAttachment(char, mine.Name) end
    if base then
        weld(part, base, other.CFrame, mine.CFrame)
        return
    end
    local head = char:FindFirstChild("Head")
    if not head then part:Destroy() return end
    local point = CFrame.new()
    pcall(function() point = acc.AttachmentPoint end)
    weld(part, head, CFrame.new(0, 0.5, 0), point)
end

local function cover(real, source)
    local part = source:Clone()
    stripJoints(part)
    for _, o in ipairs(part:GetChildren()) do
        if o:IsA("Attachment") then o:Destroy() end
    end
    part.Name = "KovynSkinPart"
    loose(part)
    weld(part, real, CFrame.new(), CFrame.new())
    set(real, "Transparency", 1)
end

local function dressHead(char, model)
    local head, src = char:FindFirstChild("Head"), model:FindFirstChild("Head")
    if not head or not src then return end
    local face = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
    local newFace = src:FindFirstChild("face") or src:FindFirstChildOfClass("Decal")
    local mesh = head:FindFirstChildOfClass("SpecialMesh")
    local newMesh = src:FindFirstChildOfClass("SpecialMesh")
    if src:IsA("MeshPart") then
        cover(head, src)
        if face then set(face, "Transparency", 1) end
        return
    end
    if newMesh then
        if mesh then detach(mesh) end
        attach(newMesh:Clone(), head)
    end
    if face and newFace then
        set(face, "Texture", newFace.Texture)
    elseif face then
        set(face, "Transparency", 1)
    elseif newFace then
        attach(newFace:Clone(), head)
    end
end

local function dress(model)
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
    unwear()
    folder = Instance.new("Model")
    folder.Name = "KovynSkin"
    folder.Parent = char
    wornChar = char
    for _, o in ipairs(char:GetChildren()) do
        if o:IsA("Accessory") or o:IsA("CharacterMesh") or o:IsA("BodyColors") or table.find(CLOTHES, o.ClassName) then
            detach(o)
        end
    end
    for _, o in ipairs(model:GetChildren()) do
        if table.find(CLOTHES, o.ClassName) or o:IsA("CharacterMesh") or o:IsA("BodyColors") then
            attach(o:Clone(), char)
        elseif o:IsA("Accessory") then
            addAccessory(char, o)
        end
    end
    for _, o in ipairs(model:GetChildren()) do
        if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" then
            local real = char:FindFirstChild(o.Name)
            if real and real:IsA("BasePart") then
                pcall(function() set(real, "Color", o.Color) end)
                if o.Name ~= "Head" and o:IsA("MeshPart") then cover(real, o) end
            end
        end
    end
    dressHead(char, model)
    return true
end

local function adopt(model)
    if worn and worn ~= model then worn:Destroy() end
    worn = model
    return dress(model)
end

local function ownDescription()
    if own then return own end
    local ok, d = call(Players, {"GetHumanoidDescriptionFromUserIdAsync", "GetHumanoidDescriptionFromUserId"}, LP.UserId)
    if not (ok and d) then
        local hum = K.getHum()
        ok, d = call(hum, {"GetAppliedDescription"})
    end
    if ok and d then own = d end
    return own
end

local function current()
    if desc then return desc end
    local base = ownDescription()
    if base then desc = base:Clone() end
    return desc
end

local function build(d)
    local hum = K.getHum()
    local rig = hum and hum.RigType or Enum.HumanoidRigType.R6
    return call(Players, {"CreateHumanoidModelFromDescriptionAsync", "CreateHumanoidModelFromDescription"}, d, rig)
end

function S.apply(candidate, remember)
    if busy then say("Espere a skin anterior carregar.", "Wait for the previous skin to load.", 3) return false end
    if not candidate then return false end
    busy = true
    local ok, model = build(candidate)
    if not ok or not model then
        busy = false
        say("Não deu pra carregar esse item.", "Couldn't load that item.")
        return false
    end
    if remember and desc then
        history[#history + 1] = desc:Clone()
        if #history > 20 then table.remove(history, 1) end
    end
    desc = candidate
    local done = adopt(model)
    busy = false
    if S.onChange then S.onChange() end
    if not done then say("Sem personagem agora. A skin entra quando você renascer.", "No character right now. The skin applies when you respawn.") end
    return done
end

function S.restore()
    unwear()
    if worn then worn:Destroy() end
    worn, history = nil, {}
    desc = nil
    if S.onChange then S.onChange() end
end

function S.undo()
    local prev = table.remove(history)
    if not prev then say("Nada pra desfazer.", "Nothing to undo.", 3) return end
    S.apply(prev, false)
end

local function liveClone(plr)
    local char = plr and plr.Character
    if not char then return nil end
    local ok, clone = pcall(function()
        local before = char.Archivable
        char.Archivable = true
        local c = char:Clone()
        char.Archivable = before
        return c
    end)
    return ok and clone or nil
end

function S.wearUser(userId, label)
    local ok, d = call(Players, {"GetHumanoidDescriptionFromUserIdAsync", "GetHumanoidDescriptionFromUserId"}, userId)
    local done = false
    if ok and d then done = S.apply(d:Clone(), true) end
    if not done then
        local model = liveClone(Players:GetPlayerByUserId(userId))
        if model then done = adopt(model) end
    end
    if done then
        say("Visual copiado: " .. tostring(label), "Copied look: " .. tostring(label))
    else
        say("Não consegui copiar esse visual.", "Couldn't copy that look.")
    end
    return done
end

local function typeName(value)
    if typeof(value) == "EnumItem" then return value.Name end
    if type(value) == "string" and not tonumber(value) then return value end
    local found
    pcall(function()
        for _, item in ipairs(Enum.AssetType:GetEnumItems()) do
            if item.Value == tonumber(value) then found = item.Name end
        end
    end)
    return found
end

local SINGLE = {Shirt = "Shirt", Pants = "Pants", TShirt = "GraphicTShirt", Face = "Face", Head = "Head", DynamicHead = "Head",
    Torso = "Torso", LeftArm = "LeftArm", RightArm = "RightArm", LeftLeg = "LeftLeg", RightLeg = "RightLeg"}
local WEAR = {Hat = "Hat", HairAccessory = "Hair", FaceAccessory = "Face", NeckAccessory = "Neck", ShoulderAccessory = "Shoulder",
    FrontAccessory = "Front", BackAccessory = "Back", WaistAccessory = "Waist", TShirtAccessory = "TShirt", ShirtAccessory = "Shirt",
    PantsAccessory = "Pants", JacketAccessory = "Jacket", SweaterAccessory = "Sweater", ShortsAccessory = "Shorts",
    LeftShoeAccessory = "LeftShoe", RightShoeAccessory = "RightShoe", DressSkirtAccessory = "DressSkirt",
    EyebrowAccessory = "Eyebrow", EyelashAccessory = "Eyelash"}
local LAYERED = {TShirt = true, Shirt = true, Pants = true, Jacket = true, Sweater = true, Shorts = true, LeftShoe = true, RightShoe = true, DressSkirt = true}

local function info(id)
    local ok, d = call(service("AvatarEditorService"), {"GetItemDetailsAsync", "GetItemDetails"}, id, Enum.AvatarItemType.Asset)
    if ok and d and d.AssetType ~= nil then return typeName(d.AssetType), d.Name end
    ok, d = call(service("MarketplaceService"), {"GetProductInfoAsync", "GetProductInfo"}, id)
    if ok and d then return typeName(d.AssetTypeId), d.Name end
end

function S.addAsset(id)
    local base = current()
    if not base then say("Não consegui ler o seu avatar.", "Couldn't read your avatar.") return false end
    local kind, name = info(id)
    if not kind then say("Item não encontrado. Confira o ID.", "Item not found. Check the ID.") return false end
    local d = base:Clone()
    if SINGLE[kind] then
        d[SINGLE[kind]] = id
    elseif WEAR[kind] then
        local list = d:GetAccessories(true)
        for _, item in ipairs(list) do
            if item.AssetId == id then say("Você já está com esse item.", "You're already wearing it.", 3) return false end
        end
        local slot = WEAR[kind]
        local item = {AssetId = id, AccessoryType = Enum.AccessoryType[slot]}
        if LAYERED[slot] and kind ~= "Hat" then
            item.IsLayered = true
            item.Order = #list + 1
        end
        list[#list + 1] = item
        d:SetAccessories(list, true)
    else
        say("Esse tipo de item não dá pra vestir: " .. kind, "That item type can't be worn: " .. kind)
        return false
    end
    names[id] = name
    return S.apply(d, true)
end

function S.addBundle(id)
    local ok, details = call(service("AssetService"), {"GetBundleDetailsAsync"}, id)
    if ok and details then
        for _, item in ipairs(details.Items or {}) do
            if item.Type == "UserOutfit" then
                local good, pack = call(Players, {"GetHumanoidDescriptionFromOutfitIdAsync", "GetHumanoidDescriptionFromOutfitId"}, item.Id)
                local base = current()
                if good and pack and base then
                    local d = base:Clone()
                    for _, prop in ipairs(PROPS) do
                        if (pack[prop] or 0) > 0 then d[prop] = pack[prop] end
                    end
                    local list = d:GetAccessories(true)
                    for _, extra in ipairs(pack:GetAccessories(true)) do
                        local have = false
                        for _, mine in ipairs(list) do
                            if mine.AssetId == extra.AssetId then have = true end
                        end
                        if not have then list[#list + 1] = extra end
                    end
                    d:SetAccessories(list, true)
                    return S.apply(d, true)
                end
            end
        end
    end
    say("Esse pacote não tem um visual pra vestir.", "That bundle has no wearable look.")
    return false
end

function S.wearText(text)
    text = tostring(text or ""):match("^%s*(.-)%s*$")
    if text == "" then return false end
    local bundle = text:match("/bundles/(%d+)") or text:lower():match("^bundle%s+(%d+)$")
    if bundle then return S.addBundle(tonumber(bundle)) end
    local id = text:match("^%d+$") or text:match("/catalog/(%d+)") or text:match("^rbxassetid://(%d+)$")
    if not id then say("Cole um ID ou um link do catálogo.", "Paste an ID or a catalog link.") return false end
    return S.addAsset(tonumber(id))
end

function S.setSkinColor(color)
    local base = current()
    if not base then return false end
    local d = base:Clone()
    for _, key in ipairs(COLORS) do d[key] = color end
    return S.apply(d, true)
end

function S.list()
    local out = {}
    if not desc then return out end
    for _, item in ipairs(desc:GetAccessories(true)) do
        out[#out + 1] = {id = item.AssetId, kind = item.AccessoryType.Name}
    end
    for _, prop in ipairs(PROPS) do
        if (desc[prop] or 0) > 0 then out[#out + 1] = {id = desc[prop], kind = prop, prop = prop} end
    end
    return out
end

function S.remove(entry)
    local base = current()
    if not base then return false end
    local d = base:Clone()
    if entry.prop then
        d[entry.prop] = 0
    else
        local list = d:GetAccessories(true)
        for i = #list, 1, -1 do
            if list[i].AssetId == entry.id then table.remove(list, i) end
        end
        d:SetAccessories(list, true)
    end
    return S.apply(d, true)
end

function S.save()
    if not desc then say("Vista alguma coisa antes de salvar.", "Wear something before saving.") return false end
    local ok = pcall(function()
        local data = {props = {}, colors = {}, acc = {}}
        for _, key in ipairs(PROPS) do data.props[key] = desc[key] end
        for _, key in ipairs(COLORS) do
            local c = desc[key]
            data.colors[key] = {c.R, c.G, c.B}
        end
        for _, item in ipairs(desc:GetAccessories(true)) do
            data.acc[#data.acc + 1] = {id = item.AssetId, type = item.AccessoryType.Name, layered = item.IsLayered, order = item.Order}
        end
        writefile(FILE, HttpService:JSONEncode(data))
    end)
    if ok then say("Skin salva.", "Skin saved.") else say("Não consegui salvar (writefile).", "Couldn't save (writefile).") end
    return ok
end

function S.load(quiet)
    local base = ownDescription()
    local ok, d = pcall(function()
        local data = HttpService:JSONDecode(readfile(FILE))
        local d = base:Clone()
        for _, key in ipairs(PROPS) do
            if data.props[key] then d[key] = data.props[key] end
        end
        for _, key in ipairs(COLORS) do
            local c = data.colors[key]
            if c then d[key] = Color3.new(c[1], c[2], c[3]) end
        end
        local list = {}
        for _, item in ipairs(data.acc) do
            list[#list + 1] = {AssetId = item.id, AccessoryType = Enum.AccessoryType[item.type], IsLayered = item.layered or nil, Order = item.order}
        end
        d:SetAccessories(list, true)
        return d
    end)
    if not ok then
        if not quiet then say("Nenhuma skin salva ainda.", "No saved skin yet.") end
        return false
    end
    return S.apply(d, true)
end

K._conns[#K._conns + 1] = LP.CharacterAdded:Connect(function(char)
    if wornChar == char then return end
    undos, folder, wornChar = {}, nil, nil
    if not worn then return end
    if CFG.SkinKeep == "nao" then
        worn, desc, history = nil, nil, {}
        return
    end
    task.spawn(function()
        if not char:WaitForChild("HumanoidRootPart", 10) then return end
        task.wait(1.2)
        if worn and LP.Character == char then dress(worn) end
    end)
end)

local panel

function S.closeStudio()
    if not panel then return end
    for _, c in ipairs(panel.conns) do pcall(function() c:Disconnect() end) end
    panel.gui:Destroy()
    panel = nil
    S.onChange = nil
end

local CATS = {
    {"Tudo", "All"},
    {"Cabelo", "Hair", types = {"HairAccessory"}},
    {"Chapéu", "Hat", types = {"Hat"}},
    {"Rosto", "Face acc.", types = {"FaceAccessory"}},
    {"Pescoço", "Neck", types = {"NeckAccessory"}},
    {"Ombro", "Shoulder", types = {"ShoulderAccessory"}},
    {"Frente", "Front", types = {"FrontAccessory"}},
    {"Costas", "Back", types = {"BackAccessory"}},
    {"Cintura", "Waist", types = {"WaistAccessory"}},
    {"Camisa", "Shirt", types = {"Shirt"}},
    {"Calça", "Pants", types = {"Pants"}},
    {"Estampa", "T-Shirt", types = {"TShirt"}},
    {"Jaqueta", "Jacket", types = {"JacketAccessory"}},
    {"Carinha", "Face", types = {"Face"}},
    {"Cabeça", "Head", types = {"Head", "DynamicHead"}},
    {"Pacotes", "Bundles", bundles = true},
    {"Cor da pele", "Skin color", colors = true},
    {"Vestindo", "Wearing", mine = true},
}

local TONES = {"#fce0c4", "#f5cd30", "#eab892", "#cc8e69", "#a05f35", "#694028", "#3e2a1f", "#f8f8f8", "#a3a2a5",
    "#1b2a35", "#c4281c", "#ff66cc", "#6b327c", "#0d69ac", "#80bbdb", "#287f47", "#a4bd47", "#da8541"}

function S.openStudio()
    if panel then S.closeStudio() return end
    local UI = K.mods.kui
    local make, corner, stroke = UI.make, UI.corner, UI.stroke
    local vw, vh = UI.viewport()
    local W, H = 340, 420
    local scale = math.min(1, (vw - 16) / W, (vh - 16) / H)
    local gui = UI.screen("KovynSkins", 70)
    local conns = {}
    panel = {gui = gui, conns = conns}

    local root = make("Frame", gui, {Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Active = true}, {BackgroundColor3 = "Background"})
    corner(root, 3)
    UI.ink(root, "frame", "Outline", {Size = UDim2.new(1, 8, 1, 8), Position = UDim2.fromOffset(-4, -4), ZIndex = 6})
    UI.ink(root, "tape", "Muted", {Size = UDim2.fromOffset(74, 22), Position = UDim2.new(0.5, -37, 0, -12), ZIndex = 7})
    make("UIScale", root, {Scale = scale})

    local head = make("Frame", root, {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Active = true})
    make("TextLabel", head, {Text = L("Provador de skins", "Skin studio"), Font = Enum.Font.PermanentMarker, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1}, {TextColor3 = "Text"})

    local function button(parent, text, size, position, key)
        local b = make("TextButton", parent, {Text = text, Size = size, Position = position or UDim2.new(), Font = Enum.Font.GothamBold, TextSize = 12,
            AutoButtonColor = true}, {BackgroundColor3 = key or "Element", TextColor3 = "Text"})
        corner(b, 3)
        return b
    end

    local close = button(head, "X", UDim2.fromOffset(28, 28), UDim2.new(1, -36, 0, 6))
    close.Activated:Connect(S.closeStudio)

    local cats = make("ScrollingFrame", root, {Position = UDim2.fromOffset(10, 42), Size = UDim2.new(1, -20, 0, 30), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(0, #CATS * 79, 0, 0), ScrollingDirection = Enum.ScrollingDirection.X})
    UI.list(cats, 5, true)

    local box = make("TextBox", root, {Position = UDim2.fromOffset(10, 80), Size = UDim2.new(1, -90, 0, 30), Text = "", ClearTextOnFocus = false,
        PlaceholderText = L("Nome, ID ou link", "Name, ID or link"), Font = Enum.Font.Gotham, TextSize = 12}, {BackgroundColor3 = "Element", TextColor3 = "Text", PlaceholderColor3 = "Muted"})
    corner(box, 3)
    local go = button(root, L("Buscar", "Search"), UDim2.fromOffset(66, 30), UDim2.new(1, -76, 0, 80), "Primary")

    local grid = make("ScrollingFrame", root, {Position = UDim2.fromOffset(10, 118), Size = UDim2.new(1, -20, 1, -188), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, CanvasSize = UDim2.new()})
    local layout = make("UIGridLayout", grid, {CellSize = UDim2.fromOffset(75, 100), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder})

    local status = make("TextLabel", root, {Position = UDim2.new(0, 12, 1, -66), Size = UDim2.new(1, -24, 0, 18), Text = "", Font = Enum.Font.Gotham, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1}, {TextColor3 = "Muted"})
    local foot = make("Frame", root, {Position = UDim2.new(0, 10, 1, -44), Size = UDim2.new(1, -20, 0, 34), BackgroundTransparency = 1})
    UI.list(foot, 5, true)

    local cat, pages, count, version = CATS[1], nil, 0, 0
    local pills = {}
    local refresh

    local function canvas()
        grid.CanvasSize = UDim2.fromOffset(0, math.ceil((#grid:GetChildren() - 1) / 4) * 105 + 6)
    end
    conns[#conns + 1] = layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canvas)

    local function clear()
        for _, c in ipairs(grid:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        grid.CanvasPosition = Vector2.new(0, 0)
        count = 0
    end

    local function card(image, text, onTap)
        count = count + 1
        local b = make("TextButton", grid, {Text = "", LayoutOrder = count, AutoButtonColor = true}, {BackgroundColor3 = "Element"})
        corner(b, 3)
        if image then
            make("ImageLabel", b, {Image = image, Position = UDim2.fromOffset(5, 4), Size = UDim2.fromOffset(65, 65), BackgroundTransparency = 1})
        end
        make("TextLabel", b, {Text = tostring(text), Position = UDim2.fromOffset(4, image and 70 or 4), Size = UDim2.new(1, -8, 0, image and 27 or 92),
            Font = Enum.Font.GothamMedium, TextSize = 10, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1}, {TextColor3 = "Text"})
        b.Activated:Connect(function()
            status.Text = L("Carregando...", "Loading...")
            task.spawn(function()
                onTap()
                if panel and panel.gui == gui then status.Text = "" end
            end)
        end)
        return b
    end

    local function showPage(mine)
        if not pages or mine ~= version then return end
        local ok, items = pcall(function() return pages:GetCurrentPage() end)
        if not ok then return end
        for _, item in ipairs(items) do
            local isBundle = item.ItemType == "Bundle" or item.ItemType == Enum.AvatarItemType.Bundle
            local id = item.Id
            names[id] = item.Name
            card("rbxthumb://type=" .. (isBundle and "BundleThumbnail" or "Asset") .. "&id=" .. id .. "&w=150&h=150", item.Name, function()
                if isBundle then S.addBundle(id) else S.addAsset(id) end
            end)
        end
        if not pages.IsFinished then
            local more
            more = card(nil, L("Mais itens", "More items"), function()
                local good = pcall(function() pages:AdvanceToNextPageAsync() end)
                if good and mine == version then
                    more:Destroy()
                    count = count - 1
                    showPage(mine)
                end
            end)
        end
        status.Text = count > 0 and "" or L("Nada encontrado.", "Nothing found.")
        canvas()
    end

    local function search()
        version = version + 1
        local mine = version
        pages = nil
        clear()
        local query = box.Text:match("^%s*(.-)%s*$")
        if query:match("^%d+$") or query:find("/catalog/") or query:find("/bundles/") or query:find("rbxassetid://") then
            status.Text = L("Carregando...", "Loading...")
            task.spawn(function()
                S.wearText(query)
                if mine == version then status.Text = "" end
            end)
            return
        end
        status.Text = L("Buscando no catálogo...", "Searching the catalog...")
        task.spawn(function()
            local ok, result = pcall(function()
                local params = CatalogSearchParams.new()
                params.SearchKeyword = query
                params.IncludeOffSale = true
                params.Limit = 30
                if cat.bundles then
                    params.BundleTypes = {Enum.BundleType.BodyParts}
                    pcall(function() params.BundleTypes = {Enum.BundleType.BodyParts, Enum.BundleType.DynamicHead} end)
                end
                if cat.types then
                    local kinds = {}
                    for _, n in ipairs(cat.types) do
                        pcall(function() kinds[#kinds + 1] = Enum.AvatarAssetType[n] end)
                    end
                    params.AssetTypes = kinds
                end
                local good, p = call(service("AvatarEditorService"), {"SearchCatalogAsync", "SearchCatalog"}, params)
                if not good then error(p, 0) end
                return p
            end)
            if mine ~= version then return end
            if not ok then
                status.Text = L("A busca falhou. Cole o ID ou o link do item.", "Search failed. Paste the item ID or link.")
                return
            end
            pages = result
            showPage(mine)
        end)
    end

    refresh = function()
        if cat.mine then
            version = version + 1
            pages = nil
            clear()
            for _, e in ipairs(S.list()) do
                card("rbxthumb://type=Asset&id=" .. e.id .. "&w=150&h=150", L("Tirar: ", "Remove: ") .. tostring(names[e.id] or e.kind), function() S.remove(e) end)
            end
            status.Text = count > 0 and L("Toque num item para tirar.", "Tap an item to remove it.") or L("Você ainda não vestiu nada aqui.", "Nothing worn from here yet.")
            canvas()
        end
    end
    S.onChange = refresh

    local function choose(c)
        cat = c
        for other, pill in pairs(pills) do
            pill.BackgroundColor3 = other == c and UI.theme.Primary or UI.theme.Element
        end
        if c.colors then
            version = version + 1
            pages = nil
            clear()
            for _, tone in ipairs(TONES) do
                local color = Color3.fromHex(tone)
                local b = card(nil, "", function() S.setSkinColor(color) end)
                b.BackgroundColor3 = color
            end
            status.Text = L("Toque numa cor.", "Tap a color.")
            canvas()
        elseif c.mine then
            current()
            refresh()
        else
            search()
        end
    end

    for i, c in ipairs(CATS) do
        local pill = button(cats, L(c[1], c[2]), UDim2.fromOffset(74, 28))
        pill.LayoutOrder = i
        pills[c] = pill
        pill.Activated:Connect(function() task.spawn(choose, c) end)
    end

    go.Activated:Connect(search)
    box.FocusLost:Connect(function(enter)
        if enter then search() end
    end)

    local function action(order, text, fn)
        local b = button(foot, text, UDim2.fromOffset(76, 32))
        b.LayoutOrder = order
        b.Activated:Connect(function() task.spawn(fn) end)
    end
    action(1, L("Desfazer", "Undo"), S.undo)
    action(2, L("Original", "Original"), S.restore)
    action(3, L("Salvar", "Save"), S.save)
    action(4, L("Carregar", "Load"), S.load)

    local drag, from, at
    head.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag, from, at = input, input.Position, root.Position
        end
    end)
    conns[#conns + 1] = UIS.InputChanged:Connect(function(input)
        if drag and (input == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            local d = input.Position - from
            root.Position = UDim2.new(at.X.Scale, at.X.Offset + d.X, at.Y.Scale, at.Y.Offset + d.Y)
        end
    end)
    conns[#conns + 1] = UIS.InputEnded:Connect(function(input)
        if drag and (input == drag or input.UserInputType == Enum.UserInputType.MouseButton1) then drag = nil end
    end)

    task.spawn(choose, CATS[1])
end

function S.buildSection(sec, plainToggle, T)
    sec:Button({Title = T("Abrir provador de skins", "Open skin studio"), Icon = "sparkles",
        Desc = T("Catálogo com busca por nome, ID ou link. Veste na hora, só na sua tela.", "Catalog with search by name, ID or link. Wears instantly, only on your screen."),
        Callback = function() S.openStudio() end})
    sec:Input({Title = T("Vestir por ID ou link", "Wear by ID or link"), Placeholder = "ID", Callback = function(v)
        task.spawn(S.wearText, v)
    end})
    sec:Toggle({Title = T("Manter a skin ao renascer", "Keep the skin after respawn"), Value = CFG.SkinKeep ~= "nao", Callback = function(v)
        CFG.SkinKeep = v and "sim" or "nao"
        K.saveConfig()
    end})
    sec:Toggle({Title = T("Vestir a skin salva ao abrir o hub", "Wear the saved skin when the hub opens"), Value = CFG.SkinAuto == "sim", Callback = function(v)
        CFG.SkinAuto = v and "sim" or "nao"
        K.saveConfig()
    end})
    sec:Button({Title = T("Salvar skin atual", "Save current skin"), Icon = "save", Callback = function() S.save() end})
    sec:Button({Title = T("Carregar skin salva", "Load saved skin"), Icon = "download", Callback = function() task.spawn(S.load) end})
    sec:Button({Title = T("Voltar ao meu visual", "Back to my look"), Icon = "undo-2", Callback = function() S.restore() end})
    if CFG.SkinAuto == "sim" then
        task.delay(2, function() S.load(true) end)
    end
end

function S.stopAll()
    S.closeStudio()
    S.restore()
end

return S
