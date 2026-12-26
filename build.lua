local K = shared.Kovak
local S = {}
K.mods.build = S

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local HttpService = game:GetService("HttpService")
local WS = workspace
local LP = K.LP

local function L(pt, en) return (K.getLang and K.getLang() == "en") and en or pt end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local MAX_OBJECTS = 1500
local DIR = "KovakHUB_Builds"
local INDEX = "KovakHUB_Builds_index.txt"

local function folder()
    local f = WS:FindFirstChild("KovakBuild")
    if not f then
        f = Instance.new("Folder")
        f.Name = "KovakBuild"
        f.Parent = WS
    end
    return f
end

local function mk(parent, name, size, cf, color, material, shape, props)
    local p = Instance.new((shape == "Wedge") and "WedgePart" or "Part")
    if shape == "Ball" then p.Shape = Enum.PartType.Ball elseif shape == "Cylinder" then p.Shape = Enum.PartType.Cylinder end
    p.Name = name
    p.Anchored = true
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = Enum.Material[material or "SmoothPlastic"]
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    if props then
        for k, v in pairs(props) do p[k] = v end
    end
    p.Parent = parent
    return p
end
local function light(part, color, range, kind)
    local l = Instance.new(kind or "PointLight")
    l.Color, l.Range, l.Brightness = color, range, 2
    if kind == "SpotLight" then l.Face = Enum.NormalId.Front end
    l.Parent = part
end
local function label(part, face, text, color)
    local g = Instance.new("SurfaceGui")
    g.Face = face
    g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    g.PixelsPerStud = 30
    g.Parent = part
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBlack
    t.TextScaled = true
    t.TextColor3 = color
    t.Text = text
    t.Parent = g
end

local CATS = {
    {id = "blocks", pt = "Blocos", en = "Blocks"},
    {id = "shapes", pt = "Formas", en = "Shapes"},
    {id = "house", pt = "Casa", en = "House"},
    {id = "tech", pt = "Tecnologia", en = "Tech"},
    {id = "cars", pt = "Veículos", en = "Vehicles"},
    {id = "ready", pt = "Prontos", en = "Ready-made"},
}
local ITEMS, ORDER = {}, {}
local function def(cat, id, pt, en, size, color, material, extra)
    local it = {cat = cat, id = id, pt = pt, en = en, size = size, color = color, material = material or "SmoothPlastic"}
    if extra then for k, v in pairs(extra) do it[k] = v end end
    ITEMS[id] = it
    ORDER[#ORDER + 1] = it
end

local CUBE = Vector3.new(4, 4, 4)
def("blocks", "wood", "Madeira", "Wood", CUBE, rgb(150, 100, 62), "WoodPlanks")
def("blocks", "brick", "Tijolo", "Brick", CUBE, rgb(170, 70, 55), "Brick")
def("blocks", "stone", "Pedra", "Stone", CUBE, rgb(140, 142, 148), "Cobblestone")
def("blocks", "concrete", "Concreto", "Concrete", CUBE, rgb(175, 175, 180), "Concrete")
def("blocks", "marble", "Mármore", "Marble", CUBE, rgb(235, 235, 240), "Marble")
def("blocks", "metal", "Metal", "Metal", CUBE, rgb(160, 170, 182), "Metal")
def("blocks", "gold", "Ouro", "Gold", CUBE, rgb(255, 196, 50), "Metal", {reflect = 0.3})
def("blocks", "diamond", "Diamante", "Diamond", CUBE, rgb(110, 225, 255), "Glass", {reflect = 0.35, transparency = 0.15})
def("blocks", "ice", "Gelo", "Ice", CUBE, rgb(185, 225, 255), "Ice", {transparency = 0.2})
def("blocks", "snow", "Neve", "Snow", CUBE, rgb(240, 246, 255), "Snow")
def("blocks", "grass", "Grama", "Grass", CUBE, rgb(78, 150, 62), "Grass")
def("blocks", "sand", "Areia", "Sand", CUBE, rgb(220, 196, 140), "Sand")
def("blocks", "glass", "Vidro", "Glass", CUBE, rgb(200, 235, 255), "Glass", {transparency = 0.6})
def("blocks", "neon", "Neon", "Neon", CUBE, rgb(120, 90, 255), "Neon")

def("shapes", "slab", "Laje", "Slab", Vector3.new(8, 1, 8), rgb(175, 175, 180), "Concrete")
def("shapes", "wall", "Parede", "Wall", Vector3.new(12, 10, 1), rgb(228, 214, 190), "SmoothPlastic")
def("shapes", "pillar", "Pilar", "Pillar", Vector3.new(2, 12, 2), rgb(235, 235, 240), "Marble")
def("shapes", "beam", "Viga", "Beam", Vector3.new(12, 1, 2), rgb(150, 100, 62), "Wood")
def("shapes", "wedge", "Rampa", "Ramp", Vector3.new(4, 4, 8), rgb(175, 175, 180), "Concrete", {shape = "Wedge"})
def("shapes", "ball", "Bola", "Ball", CUBE, rgb(255, 90, 100), "SmoothPlastic", {shape = "Ball"})
def("shapes", "cylinder", "Cilindro", "Cylinder", CUBE, rgb(90, 180, 255), "SmoothPlastic", {build = function(m, at, s, color, rec, it)
    mk(m, "Body", Vector3.new(4, 4, 4) * s, at(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), color, it.material, "Cylinder")
end})
def("shapes", "stairs", "Escada", "Stairs", Vector3.new(6, 8, 8), rgb(150, 100, 62), "WoodPlanks", {build = function(m, at, s, color, rec, it)
    for i = 0, 7 do
        mk(m, "Step", Vector3.new(6, i + 1, 1) * s, at(0, -4 + (i + 1) / 2, 3.5 - i), color, it.material)
    end
end})
def("shapes", "fence", "Cerca", "Fence", Vector3.new(8, 4, 1), rgb(245, 245, 245), "Wood", {build = function(m, at, s, color, rec, it)
    for i = -3, 3, 1.5 do mk(m, "Post", Vector3.new(0.5, 4, 0.5) * s, at(i, 0, 0), color, it.material) end
    for _, y in ipairs({0.8, -0.8}) do mk(m, "Rail", Vector3.new(8, 0.4, 0.3) * s, at(0, y, 0), color, it.material) end
end})

local function buildDoor(m, at, s, color)
    local wood = rgb(120, 76, 44)
    mk(m, "Frame", Vector3.new(0.6, 9, 1) * s, at(-3.3, 0, 0), wood, "Wood")
    mk(m, "Frame", Vector3.new(0.6, 9, 1) * s, at(3.3, 0, 0), wood, "Wood")
    mk(m, "Frame", Vector3.new(7.2, 0.6, 1) * s, at(0, 4.2, 0), wood, "Wood")
    mk(m, "Panel", Vector3.new(6, 8.4, 0.5) * s, at(0, -0.3, 0), color, "WoodPlanks")
    mk(m, "Knob", Vector3.new(0.5, 0.5, 0.9) * s, at(2.2, -0.3, 0), rgb(255, 200, 60), "Metal")
end
def("house", "door", "Porta (abre sozinha)", "Door (auto opens)", Vector3.new(7.2, 9, 1), rgb(160, 104, 62), "Wood", {build = buildDoor, special = "door"})
def("house", "window", "Janela", "Window", Vector3.new(8, 8, 1), rgb(245, 245, 245), "Wood", {build = function(m, at, s, color)
    for _, x in ipairs({-3.7, 0, 3.7}) do mk(m, "Frame", Vector3.new(0.6, 8, 1) * s, at(x, 0, 0), color, "Wood") end
    for _, y in ipairs({-3.7, 0, 3.7}) do mk(m, "Frame", Vector3.new(8, 0.6, 1) * s, at(0, y, 0), color, "Wood") end
    mk(m, "Glass", Vector3.new(7.4, 7.4, 0.2) * s, at(0, 0, 0), rgb(180, 225, 255), "Glass", nil, {Transparency = 0.6})
end})
def("house", "roof", "Telhado", "Roof", Vector3.new(12, 4, 10), rgb(160, 48, 48), "Slate", {build = function(m, at, s, color, rec, it)
    mk(m, "Roof", Vector3.new(12, 4, 5) * s, at(0, 0, -2.5), color, it.material, "Wedge")
    mk(m, "Roof", Vector3.new(12, 4, 5) * s, at(0, 0, 2.5) * CFrame.Angles(0, math.pi, 0), color, it.material, "Wedge")
end})
def("house", "lamp", "Poste de luz", "Street lamp", Vector3.new(2, 12, 2), rgb(40, 42, 50), "Metal", {build = function(m, at, s, color)
    mk(m, "Pole", Vector3.new(0.6, 11, 0.6) * s, at(0, -0.5, 0), color, "Metal")
    local b = mk(m, "Bulb", Vector3.new(1.8, 1.8, 1.8) * s, at(0, 5.5, 0), rgb(255, 220, 150), "Neon", "Ball")
    light(b, rgb(255, 214, 150), 28)
end})
def("house", "bed", "Cama", "Bed", Vector3.new(6, 3, 10), rgb(200, 50, 60), "Fabric", {build = function(m, at, s, color)
    mk(m, "Base", Vector3.new(6, 1.5, 10) * s, at(0, -0.75, 0), rgb(120, 76, 44), "Wood")
    mk(m, "Blanket", Vector3.new(5.6, 0.9, 7) * s, at(0, 0.45, 1.2), color, "Fabric")
    mk(m, "Pillow", Vector3.new(4, 0.9, 2) * s, at(0, 0.45, -3.6), rgb(250, 250, 250), "Fabric")
end})
def("house", "table", "Mesa", "Table", Vector3.new(8, 4, 6), rgb(150, 100, 62), "WoodPlanks", {build = function(m, at, s, color)
    mk(m, "Top", Vector3.new(8, 0.6, 6) * s, at(0, 1.7, 0), color, "WoodPlanks")
    for _, o in ipairs({{-3.5, -2.5}, {3.5, -2.5}, {-3.5, 2.5}, {3.5, 2.5}}) do
        mk(m, "Leg", Vector3.new(0.6, 3.4, 0.6) * s, at(o[1], -0.3, o[2]), color, "Wood")
    end
end})
def("house", "chair", "Cadeira", "Chair", Vector3.new(3, 6, 3), rgb(150, 100, 62), "Wood", {build = function(m, at, s, color)
    mk(m, "Seat", Vector3.new(3, 0.5, 3) * s, at(0, -0.8, 0), color, "Wood")
    mk(m, "Back", Vector3.new(3, 3.5, 0.5) * s, at(0, 1.2, 1.25), color, "Wood")
    for _, o in ipairs({{-1.2, -1.2}, {1.2, -1.2}, {-1.2, 1.2}, {1.2, 1.2}}) do
        mk(m, "Leg", Vector3.new(0.4, 2, 0.4) * s, at(o[1], -2, o[2]), color, "Wood")
    end
end})
def("house", "fireplace", "Lareira", "Fireplace", Vector3.new(8, 8, 3), rgb(170, 70, 55), "Brick", {build = function(m, at, s, color)
    mk(m, "Side", Vector3.new(2, 6, 3) * s, at(-3, -1, 0), color, "Brick")
    mk(m, "Side", Vector3.new(2, 6, 3) * s, at(3, -1, 0), color, "Brick")
    mk(m, "Top", Vector3.new(8, 2, 3) * s, at(0, 3, 0), color, "Brick")
    mk(m, "Back", Vector3.new(4, 6, 0.5) * s, at(0, -1, 1.25), rgb(30, 24, 24), "Slate")
    local log = mk(m, "Log", Vector3.new(3, 0.8, 0.8) * s, at(0, -3.6, 0), rgb(90, 55, 35), "Wood", "Cylinder")
    local fire = Instance.new("Fire")
    fire.Size, fire.Heat = 4 * s, 6
    fire.Parent = log
    light(log, rgb(255, 150, 70), 20)
end})

def("tech", "panel", "Painel neon", "Neon panel", Vector3.new(8, 8, 0.5), rgb(30, 220, 255), "Neon", {build = function(m, at, s, color)
    mk(m, "Back", Vector3.new(8, 8, 0.5) * s, at(0, 0, 0), rgb(18, 20, 30), "Metal")
    for _, y in ipairs({-3, -1, 1, 3}) do mk(m, "Line", Vector3.new(6.5, 0.35, 0.6) * s, at(0, y, 0), color, "Neon") end
end})
def("tech", "screen", "Tela / placa", "Screen / sign", Vector3.new(12, 6, 0.6), rgb(16, 20, 34), "Glass", {build = function(m, at, s, color, rec)
    local p = mk(m, "Screen", Vector3.new(12, 6, 0.6) * s, at(0, 0, 0), color, "Glass")
    label(p, Enum.NormalId.Front, rec.text or "KOVAK", rgb(120, 255, 220))
    label(p, Enum.NormalId.Back, rec.text or "KOVAK", rgb(120, 255, 220))
    light(p, rgb(120, 255, 220), 12)
end})
def("tech", "laser", "Portão laser", "Laser gate", Vector3.new(10, 9, 1), rgb(255, 50, 80), "Neon", {special = "laser", build = function(m, at, s, color)
    for _, x in ipairs({-4.5, 4.5}) do mk(m, "Post", Vector3.new(1, 9, 1) * s, at(x, 0, 0), rgb(50, 54, 66), "Metal") end
    for _, y in ipairs({-3, -1, 1, 3}) do mk(m, "Beam", Vector3.new(8, 0.3, 0.3) * s, at(0, y, 0), color, "Neon") end
end})
def("tech", "teleport", "Teleporte (coloque 2+)", "Teleporter (place 2+)", Vector3.new(6, 1, 6), rgb(150, 90, 255), "Neon", {special = "teleport", build = function(m, at, s, color)
    mk(m, "Pad", Vector3.new(6, 0.6, 6) * s, at(0, -0.2, 0), rgb(30, 26, 50), "Metal")
    local ring = mk(m, "Ring", Vector3.new(0.3, 5, 5) * s, at(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), color, "Neon", "Cylinder", {CanCollide = false})
    light(ring, color, 14)
end})
def("tech", "jumppad", "Trampolim", "Jump pad", Vector3.new(6, 1, 6), rgb(80, 255, 140), "Neon", {special = "jump", build = function(m, at, s, color)
    mk(m, "Pad", Vector3.new(6, 0.7, 6) * s, at(0, -0.15, 0), rgb(26, 40, 34), "Metal")
    mk(m, "Glow", Vector3.new(4.5, 0.3, 4.5) * s, at(0, 0.35, 0), color, "Neon")
end})
def("tech", "boost", "Acelerador", "Speed pad", Vector3.new(6, 1, 10), rgb(255, 190, 40), "Neon", {special = "boost", build = function(m, at, s, color)
    mk(m, "Pad", Vector3.new(6, 0.7, 10) * s, at(0, -0.15, 0), rgb(40, 34, 22), "Metal")
    for _, z in ipairs({-3, 0, 3}) do
        mk(m, "Arrow", Vector3.new(3, 0.3, 0.6) * s, at(-0.9, 0.35, z) * CFrame.Angles(0, math.rad(35), 0), color, "Neon")
        mk(m, "Arrow", Vector3.new(3, 0.3, 0.6) * s, at(0.9, 0.35, z) * CFrame.Angles(0, math.rad(-35), 0), color, "Neon")
    end
end})
def("tech", "conveyor", "Esteira", "Conveyor", Vector3.new(6, 1, 16), rgb(60, 64, 76), "DiamondPlate", {special = "conveyor", build = function(m, at, s, color)
    mk(m, "Belt", Vector3.new(6, 1, 16) * s, at(0, 0, 0), color, "DiamondPlate")
    for _, x in ipairs({-3.1, 3.1}) do mk(m, "Edge", Vector3.new(0.3, 1.2, 16) * s, at(x, 0.1, 0), rgb(30, 220, 255), "Neon") end
end})
def("tech", "elevator", "Elevador", "Elevator", Vector3.new(8, 1, 8), rgb(70, 80, 100), "Metal", {special = "elevator", build = function(m, at, s, color)
    mk(m, "Platform", Vector3.new(8, 1, 8) * s, at(0, 0, 0), color, "Metal")
    mk(m, "Glow", Vector3.new(8.2, 0.3, 8.2) * s, at(0, -0.3, 0), rgb(30, 220, 255), "Neon", nil, {CanCollide = false})
end})
def("tech", "fan", "Turbina", "Turbine", Vector3.new(8, 10, 2), rgb(200, 210, 225), "Metal", {special = "spin", build = function(m, at, s, color)
    mk(m, "Pole", Vector3.new(0.8, 6, 0.8) * s, at(0, -2, 0.5), rgb(60, 64, 76), "Metal")
    mk(m, "Hub", Vector3.new(1.4, 1.4, 1.4) * s, at(0, 1, 0), rgb(30, 220, 255), "Neon", "Ball")
    mk(m, "Blade", Vector3.new(8, 0.9, 0.2) * s, at(0, 1, -0.4), color, "Metal")
    mk(m, "Blade", Vector3.new(0.9, 8, 0.2) * s, at(0, 1, -0.4), color, "Metal")
end})
def("tech", "drone", "Drone que te segue", "Follower drone", Vector3.new(3, 1.5, 3), rgb(30, 34, 46), "Metal", {special = "drone", build = function(m, at, s, color)
    mk(m, "Body", Vector3.new(2, 0.8, 2) * s, at(0, 0, 0), color, "Metal", nil, {CanCollide = false})
    local eye = mk(m, "Eye", Vector3.new(0.6, 0.6, 0.6) * s, at(0, 0, -1.1), rgb(255, 60, 80), "Neon", "Ball", {CanCollide = false})
    light(eye, rgb(120, 200, 255), 18)
    for _, o in ipairs({{-1.4, -1.4}, {1.4, -1.4}, {-1.4, 1.4}, {1.4, 1.4}}) do
        mk(m, "Rotor", Vector3.new(0.1, 1.6, 1.6) * s, at(o[1], 0.5, o[2]) * CFrame.Angles(0, 0, math.rad(90)), rgb(30, 220, 255), "Neon", "Cylinder", {Transparency = 0.45, CanCollide = false})
    end
end})

local function wheels(m, at, s, xs, zs, d, y)
    for _, x in ipairs(xs) do
        for _, z in ipairs(zs) do
            mk(m, "Wheel", Vector3.new(1.2, d, d) * s, at(x, y, z), rgb(24, 24, 28), "Rubber", "Cylinder")
            mk(m, "Wheel", Vector3.new(1.3, d * 0.45, d * 0.45) * s, at(x, y, z), rgb(200, 205, 215), "Metal", "Cylinder")
        end
    end
end
def("cars", "car", "Carro", "Car", Vector3.new(8, 6, 14), rgb(220, 40, 55), "SmoothPlastic", {vehicle = true, speed = 45, build = function(m, at, s, color)
    mk(m, "Body", Vector3.new(7, 2, 14) * s, at(0, -0.8, 0), color)
    mk(m, "Cabin", Vector3.new(6.6, 2.4, 6) * s, at(0, 1.4, 1), rgb(160, 220, 255), "Glass", nil, {Transparency = 0.55})
    mk(m, "Roof", Vector3.new(6.8, 0.4, 6.2) * s, at(0, 2.7, 1), color)
    for _, x in ipairs({-2.4, 2.4}) do
        local h = mk(m, "Head", Vector3.new(1.4, 0.8, 0.3) * s, at(x, -0.6, -7.1), rgb(255, 245, 200), "Neon")
        light(h, rgb(255, 240, 200), 40, "SpotLight")
        mk(m, "Tail", Vector3.new(1.4, 0.8, 0.3) * s, at(x, -0.6, 7.1), rgb(255, 30, 40), "Neon")
    end
    wheels(m, at, s, {-3.8, 3.8}, {-4.6, 4.6}, 3, -1.5)
end})
def("cars", "bike", "Moto", "Bike", Vector3.new(3, 5, 9), rgb(40, 120, 255), "SmoothPlastic", {vehicle = true, speed = 60, build = function(m, at, s, color)
    mk(m, "Body", Vector3.new(1.6, 1.6, 6) * s, at(0, -0.4, 0), color)
    mk(m, "Seat", Vector3.new(1.4, 0.5, 2.6) * s, at(0, 0.65, 1), rgb(25, 25, 30), "Fabric")
    mk(m, "Handle", Vector3.new(3, 0.3, 0.3) * s, at(0, 1.6, -2.6), rgb(190, 195, 205), "Metal")
    mk(m, "Fork", Vector3.new(0.4, 2.6, 0.4) * s, at(0, 0.3, -2.9), rgb(190, 195, 205), "Metal")
    local h = mk(m, "Head", Vector3.new(0.9, 0.7, 0.3) * s, at(0, 0.6, -3.3), rgb(255, 245, 200), "Neon")
    light(h, rgb(255, 240, 200), 36, "SpotLight")
    wheels(m, at, s, {0}, {-3.2, 3.2}, 3, -1)
end})
def("cars", "truck", "Caminhão", "Truck", Vector3.new(9, 9, 20), rgb(30, 140, 80), "Metal", {vehicle = true, speed = 35, build = function(m, at, s, color)
    mk(m, "Chassis", Vector3.new(8, 1.4, 20) * s, at(0, -2, 0), rgb(40, 42, 50), "Metal")
    mk(m, "Cab", Vector3.new(8, 6, 6) * s, at(0, 1.6, -7), color, "Metal")
    mk(m, "Windshield", Vector3.new(7, 2.4, 0.3) * s, at(0, 2.8, -10.1), rgb(160, 220, 255), "Glass", nil, {Transparency = 0.45})
    mk(m, "Cargo", Vector3.new(8.4, 5.4, 12) * s, at(0, 1.4, 3), rgb(235, 235, 240), "Metal")
    wheels(m, at, s, {-4.4, 4.4}, {-6.5, 3, 7.5}, 3.4, -2.8)
end})
def("cars", "hover", "Nave (voa)", "Hover ship (flies)", Vector3.new(10, 4, 12), rgb(225, 230, 245), "Metal", {vehicle = true, fly = true, speed = 70, build = function(m, at, s, color)
    mk(m, "Disc", Vector3.new(1.4, 11, 11) * s, at(0, -0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), color, "Metal", "Cylinder")
    mk(m, "Ring", Vector3.new(0.4, 12, 12) * s, at(0, -1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(30, 220, 255), "Neon", "Cylinder", {Transparency = 0.2})
    mk(m, "Dome", Vector3.new(5, 5, 5) * s, at(0, 0.4, 1), rgb(160, 220, 255), "Glass", "Ball", {Transparency = 0.6})
    local h = mk(m, "Nose", Vector3.new(2, 0.6, 1) * s, at(0, -0.4, -5.5), rgb(255, 80, 200), "Neon")
    light(h, rgb(255, 80, 200), 24)
end})

local function xm(fn, sc)
    return function(m, at, s)
        local x = K.mods.xmas
        if x and x[fn] then
            local base = at(0, 0, 0).Position - Vector3.new(0, m:GetAttribute("Half") or 0, 0)
            x[fn](m, base, (sc or 1) * s)
            for _, d in ipairs(m:GetDescendants()) do
                if d:IsA("BasePart") then d.CanQuery = true end
            end
        end
    end
end
def("ready", "house", "Casa pronta", "Ready house", Vector3.new(24, 16, 20), rgb(228, 214, 190), "SmoothPlastic", {build = function(m, at, s, color)
    local function P(sz, pos, col, mat, shape, props) return mk(m, "Piece", sz * s, at(pos.X, pos.Y, pos.Z), col, mat, shape, props) end
    P(Vector3.new(24, 1, 20), Vector3.new(0, -7.5, 0), rgb(150, 100, 62), "WoodPlanks")
    P(Vector3.new(24, 10, 1), Vector3.new(0, -2, 9.5), color, "SmoothPlastic")
    P(Vector3.new(1, 10, 20), Vector3.new(-11.5, -2, 0), color, "SmoothPlastic")
    P(Vector3.new(1, 10, 20), Vector3.new(11.5, -2, 0), color, "SmoothPlastic")
    P(Vector3.new(8.4, 10, 1), Vector3.new(-7.8, -2, -9.5), color, "SmoothPlastic")
    P(Vector3.new(8.4, 10, 1), Vector3.new(7.8, -2, -9.5), color, "SmoothPlastic")
    P(Vector3.new(7.2, 1, 1), Vector3.new(0, 2.5, -9.5), color, "SmoothPlastic")
    for _, x in ipairs({-7.8, 7.8}) do P(Vector3.new(4, 4, 1.2), Vector3.new(x, -1.5, -9.5), rgb(180, 225, 255), "Glass", nil, {Transparency = 0.4}) end
    mk(m, "Roof", Vector3.new(26, 6, 11) * s, at(0, 6, -5.5), rgb(160, 48, 48), "Slate", "Wedge")
    mk(m, "Roof", Vector3.new(26, 6, 11) * s, at(0, 6, 5.5) * CFrame.Angles(0, math.pi, 0), rgb(160, 48, 48), "Slate", "Wedge")
    local lamp = P(Vector3.new(1.5, 1.5, 1.5), Vector3.new(0, 2, 0), rgb(255, 220, 150), "Neon", "Ball", {CanCollide = false})
    light(lamp, rgb(255, 214, 150), 30)
    buildDoor(m, function(x, y, z) return at(x, y - 2.5, z - 9.5) end, s, rgb(160, 104, 62))
end, special = "door"})
def("ready", "tower", "Torre", "Tower", Vector3.new(12, 40, 12), rgb(140, 142, 148), "Cobblestone", {build = function(m, at, s, color)
    for i = 0, 3 do
        mk(m, "Floor", Vector3.new(12, 1, 12) * s, at(0, -9.5 + i * 10, 0), color, "Cobblestone")
    end
    for _, o in ipairs({{-5.5, -5.5}, {5.5, -5.5}, {-5.5, 5.5}, {5.5, 5.5}}) do
        mk(m, "Pillar", Vector3.new(1, 40, 1) * s, at(o[1], 0, o[2]), color, "Cobblestone")
    end
    local truss = Instance.new("TrussPart")
    truss.Anchored = true
    truss.Size = Vector3.new(2, 40, 2) * s
    truss.CFrame = at(0, 0, 7)
    truss.Color = rgb(150, 100, 62)
    truss.Name = "Ladder"
    truss.Parent = m
end})
def("ready", "bridge", "Ponte", "Bridge", Vector3.new(10, 4, 40), rgb(150, 100, 62), "WoodPlanks", {build = function(m, at, s, color)
    mk(m, "Deck", Vector3.new(10, 1, 40) * s, at(0, -1.5, 0), color, "WoodPlanks")
    for _, x in ipairs({-4.7, 4.7}) do
        mk(m, "Rail", Vector3.new(0.5, 0.5, 40) * s, at(x, 1.5, 0), color, "Wood")
        for z = -18, 18, 6 do mk(m, "Post", Vector3.new(0.6, 3, 0.6) * s, at(x, 0, z), color, "Wood") end
    end
end})
def("ready", "tree", "Árvore de Natal", "Christmas tree", Vector3.new(8, 12, 8), rgb(30, 120, 60), "Grass", {build = xm("makeTree", 1.2)})
def("ready", "snowman", "Boneco de neve", "Snowman", Vector3.new(4, 7, 4), rgb(240, 246, 255), "Snow", {build = xm("makeSnowman", 1)})
def("ready", "gift", "Presente", "Gift", Vector3.new(2, 3, 2), rgb(220, 40, 55), "SmoothPlastic", {build = xm("makeGift", 1)})

local records, byId, nextId, nextGroup = {}, {}, 1, 1
local undo = {}
local state = {on = false, mode = "build", item = "wood", cat = "blocks", rot = 0, grid = 2, scale = 1, color = nil, text = "KOVAK"}
local drive = nil

local function countRecords()
    local n = 0
    for _ in pairs(byId) do n = n + 1 end
    return n
end

local function realize(rec)
    local it = ITEMS[rec.item]
    if not it then return nil end
    local s = rec.scale or 1
    local m = Instance.new("Model")
    m.Name = rec.item
    m:SetAttribute("Half", it.size.Y * s / 2)
    local cf = CFrame.new(rec.x, rec.y, rec.z) * CFrame.Angles(0, math.rad(rec.yaw or 0), 0)
    local pivot = mk(m, "Pivot", it.size * s, cf, it.color, "SmoothPlastic", nil, {Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false})
    m.PrimaryPart = pivot
    local function at(x, y, z) return cf * CFrame.new(x * s, y * s, z * s) end
    local color = rec.color or it.color
    if it.build then
        it.build(m, at, s, color, rec, it)
    else
        local p = mk(m, "Body", it.size * s, cf, color, it.material, it.shape)
        if it.transparency then p.Transparency = it.transparency end
        if it.reflect then p.Reflectance = it.reflect end
        if it.id == "neon" then light(p, color, 14) end
    end
    rec.rel = {}
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") then
            d:SetAttribute("KB", rec.id)
            if d ~= pivot then rec.rel[d] = cf:ToObjectSpace(d.CFrame) end
        end
    end
    rec.model = m
    rec.anim = 0
    m.Parent = folder()
    return m
end

local function addRecord(rec, silent)
    if countRecords() >= MAX_OBJECTS then
        K.notify("Build", L("Limite de peças atingido.", "Part limit reached."), 3)
        return nil
    end
    rec.id = nextId
    nextId = nextId + 1
    if not realize(rec) then return nil end
    records[#records + 1] = rec
    byId[rec.id] = rec
    if not silent then undo[#undo + 1] = {kind = "add", id = rec.id} end
    return rec
end

local function removeRecord(rec, silent)
    if not rec or not byId[rec.id] then return end
    byId[rec.id] = nil
    for i, r in ipairs(records) do if r == rec then table.remove(records, i) break end end
    if rec.model then rec.model:Destroy() rec.model = nil end
    if not silent then
        local copy = {}
        for k, v in pairs(rec) do copy[k] = v end
        undo[#undo + 1] = {kind = "del", rec = copy}
    end
end

local function repaint(rec, color)
    if rec.model then rec.model:Destroy() end
    rec.color = color
    realize(rec)
end

function S.undo()
    local u = table.remove(undo)
    if not u then return end
    if u.kind == "add" then
        removeRecord(byId[u.id], true)
    elseif u.kind == "del" then
        u.rec.model, u.rec.rel = nil, nil
        addRecord(u.rec, true)
    elseif u.kind == "paint" then
        local rec = byId[u.id]
        if rec then repaint(rec, u.color) end
    end
    if S.refreshHud then S.refreshHud() end
end

function S.clearAll()
    S.exitVehicle()
    for i = #records, 1, -1 do removeRecord(records[i], true) end
    records, byId, undo = {}, {}, {}
    if S.refreshHud then S.refreshHud() end
end

local ghost = nil
local function rayFrom(x, y)
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local ray = cam:ScreenPointToRay(x, y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local skip = {}
    if LP.Character then skip[#skip + 1] = LP.Character end
    if ghost then skip[#skip + 1] = ghost end
    for _ = 1, 6 do
        params.FilterDescendantsInstances = skip
        local hit = WS:Raycast(ray.Origin, ray.Direction * 600, params)
        if not hit then return nil end
        local p = hit.Instance
        if p:IsA("Terrain") or p.Transparency < 0.95 or p:GetAttribute("KB") then return hit end
        skip[#skip + 1] = p
    end
end

local function snap(v, size, g)
    if g <= 0 then return v end
    return math.floor((v - size / 2) / g + 0.5) * g + size / 2
end

local function placement(hit)
    local it = ITEMS[state.item]
    local s = state.scale
    local sz = it.size * s
    local turned = (state.rot % 180) == 90
    local rs = Vector3.new(turned and sz.Z or sz.X, sz.Y, turned and sz.X or sz.Z)
    local n = hit.Normal
    local axis = "Y"
    if math.abs(n.X) > math.abs(n.Y) and math.abs(n.X) > math.abs(n.Z) then axis = "X"
    elseif math.abs(n.Z) > math.abs(n.Y) then axis = "Z" end
    local p = hit.Position
    local out = {X = p.X, Y = p.Y, Z = p.Z}
    for _, a in ipairs({"X", "Y", "Z"}) do
        if a == axis then
            out[a] = p[a] + (n[a] >= 0 and 1 or -1) * rs[a] / 2
        elseif a ~= "Y" then
            out[a] = snap(p[a], rs[a], state.grid)
        else
            out[a] = snap(p[a], rs[a], math.min(state.grid, 1))
        end
    end
    return Vector3.new(out.X, out.Y, out.Z), rs
end

local function recordOf(hit)
    local id = hit and hit.Instance:GetAttribute("KB")
    return id and byId[id] or nil
end

local controls
local function moveVector()
    if controls == nil then
        local ok, c = pcall(function() return require(LP.PlayerScripts:WaitForChild("PlayerModule", 3)):GetControls() end)
        controls = ok and c or false
    end
    local cam = WS.CurrentCamera
    if controls and cam then
        local ok, v = pcall(function() return controls:GetMoveVector() end)
        if ok and v and v.Magnitude > 0.05 then
            local look = cam.CFrame.LookVector
            local yaw = math.atan2(-look.X, -look.Z)
            return CFrame.Angles(0, yaw, 0):VectorToWorldSpace(v)
        end
    end
    local hum = K.getHum()
    return hum and hum.MoveDirection or Vector3.zero
end

local function members(rec)
    if not rec.group then return {rec} end
    local out = {}
    for _, r in ipairs(records) do if r.group == rec.group then out[#out + 1] = r end end
    return out
end

local function seatOf(rec)
    for _, r in ipairs(members(rec)) do
        if r.seat or (ITEMS[r.item] and ITEMS[r.item].vehicle) then return r end
    end
    return nil
end

local function touching(a, b)
    local function half(r)
        local it = ITEMS[r.item]
        local s = r.scale or 1
        local turned = ((r.yaw or 0) % 180) == 90
        local x, z = it.size.X * s / 2, it.size.Z * s / 2
        if turned then x, z = z, x end
        return x, it.size.Y * s / 2, z
    end
    local ax, ay, az = half(a)
    local bx, by, bz = half(b)
    return math.abs(a.x - b.x) <= ax + bx + 0.6 and math.abs(a.y - b.y) <= ay + by + 0.6 and math.abs(a.z - b.z) <= az + bz + 0.6
end

function S.makeVehicle(rec)
    if not rec then return end
    local group, queue, seen = nextGroup, {rec}, {[rec.id] = true}
    nextGroup = nextGroup + 1
    local i = 1
    while i <= #queue and #queue <= 250 do
        local a = queue[i]
        a.group, a.seat = group, nil
        for _, b in ipairs(records) do
            if not seen[b.id] and touching(a, b) then
                seen[b.id] = true
                queue[#queue + 1] = b
            end
        end
        i = i + 1
    end
    rec.seat = true
    K.notify("Build", L("Veículo criado com ", "Vehicle made from ") .. #queue .. L(" peças. Toque nele no modo Dirigir.", " parts. Tap it in Drive mode."), 4)
end

function S.exitVehicle()
    K.seated = false
    local d = drive
    if not d then return end
    drive = nil
    if d.conn then d.conn:Disconnect() end
    for part, was in pairs(d.collide) do if part.Parent then part.CanCollide = was end end
    local hum, r = K.getHum(), K.getRoot()
    if hum then hum.PlatformStand = false end
    if r then
        r.AssemblyLinearVelocity = Vector3.zero
        r.CFrame = d.root * CFrame.new(d.width / 2 + 4, 3, 0)
    end
    if S.driveHud then S.driveHud(false) end
end

function S.drive(rec)
    local seat = rec and seatOf(rec)
    local r, hum = K.getRoot(), K.getHum()
    if not seat or not r or not hum then return end
    S.exitVehicle()
    local list = members(seat)
    local it = ITEMS[seat.item]
    local yaw = math.rad(seat.yaw or 0)
    local pos = Vector3.new(seat.x, seat.y, seat.z)
    local root = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
    local d = {root = root, rel = {}, collide = {}, speed = 0, lift = 0, fly = it.fly == true, max = it.speed or 40, spin = 0, width = 0}
    local skip = {}
    local low = seat.y
    for _, m in ipairs(list) do
        d.rel[m] = root:ToObjectSpace(CFrame.new(m.x, m.y, m.z) * CFrame.Angles(0, math.rad(m.yaw or 0), 0))
        local mi = ITEMS[m.item]
        low = math.min(low, m.y - mi.size.Y * (m.scale or 1) / 2)
        d.width = math.max(d.width, mi.size.X * (m.scale or 1) + math.abs(d.rel[m].X) * 2)
        skip[#skip + 1] = m.model
        for _, p in ipairs(m.model:GetDescendants()) do
            if p:IsA("BasePart") then d.collide[p] = p.CanCollide p.CanCollide = false end
        end
    end
    d.height = seat.y - low + 0.2
    d.seatTop = (it.vehicle and 0.5 or it.size.Y * (seat.scale or 1) / 2) + 1.6
    if LP.Character then skip[#skip + 1] = LP.Character end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = skip
    drive = d
    hum.PlatformStand = true
    K.seated = true
    d.conn = RS.Heartbeat:Connect(function(dt)
        local rr, h = K.getRoot(), K.getHum()
        if not rr or not h or h.Health <= 0 then S.exitVehicle() return end
        dt = math.min(dt, 0.05)
        local mv = moveVector()
        local flat = Vector3.new(mv.X, 0, mv.Z)
        local target = 0
        if flat.Magnitude > 0.1 then
            local want = math.atan2(-flat.X, -flat.Z)
            local diff = math.atan2(math.sin(want - yaw), math.cos(want - yaw))
            if math.abs(diff) > math.rad(140) and not d.fly then
                target = -d.max * 0.4
                diff = math.atan2(math.sin(want + math.pi - yaw), math.cos(want + math.pi - yaw))
            else
                target = d.max * math.min(flat.Magnitude, 1)
            end
            yaw = yaw + math.clamp(diff, -2.6 * dt, 2.6 * dt)
        end
        d.speed = d.speed + math.clamp(target - d.speed, -70 * dt, 45 * dt)
        local fwd = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
        local step = fwd * d.speed * dt
        if step.Magnitude > 0.001 then
            local ahead = WS:Raycast(pos, step.Unit * (step.Magnitude + 5), params)
            if ahead and ahead.Normal.Y < 0.6 and ahead.Instance.CanCollide then d.speed = 0 step = Vector3.zero end
        end
        pos = pos + step
        if d.fly then
            local up = d.lift
            if UIS:IsKeyDown(Enum.KeyCode.Space) then up = 1 elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then up = -1 end
            pos = pos + Vector3.new(0, up * 30 * dt, 0)
        else
            local hit = WS:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -300, 0), params)
            if hit then
                local y = hit.Position.Y + d.height
                pos = Vector3.new(pos.X, pos.Y + (y - pos.Y) * math.min(1, dt * 10), pos.Z)
            end
        end
        d.root = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
        d.spin = d.spin - d.speed * dt / 1.5
        for _, m in ipairs(list) do
            if m.model then
                local cf = d.root * d.rel[m]
                m.x, m.y, m.z = cf.X, cf.Y, cf.Z
                m.yaw = math.deg(math.atan2(-cf.LookVector.X, -cf.LookVector.Z))
                m.model.PrimaryPart.CFrame = cf
                for part, rel in pairs(m.rel) do
                    if part.Name == "Wheel" then part.CFrame = cf * rel * CFrame.Angles(d.spin, 0, 0) else part.CFrame = cf * rel end
                end
            end
        end
        rr.CFrame = d.root * CFrame.new(0, d.seatTop + 1, 0.8)
        rr.AssemblyLinearVelocity = Vector3.zero
        rr.AssemblyAngularVelocity = Vector3.zero
    end)
    if S.driveHud then S.driveHud(true, d) end
end

local cooldown = 0
local function movePieces(rec, cf)
    rec.model.PrimaryPart.CFrame = cf
    for part, rel in pairs(rec.rel) do part.CFrame = cf * rel end
end
local specialConn
local function baseCF(rec) return CFrame.new(rec.x, rec.y, rec.z) * CFrame.Angles(0, math.rad(rec.yaw or 0), 0) end

local function onPad(rec, pos)
    local it = ITEMS[rec.item]
    local lp = baseCF(rec):PointToObjectSpace(pos)
    local s = rec.scale or 1
    return math.abs(lp.X) <= it.size.X * s / 2 and math.abs(lp.Z) <= it.size.Z * s / 2 and lp.Y > 0 and lp.Y < 6
end

local function startSpecials()
    if specialConn then return end
    local t = 0
    specialConn = RS.Heartbeat:Connect(function(dt)
        t = t + dt
        local r = K.getRoot()
        local pos = r and r.Position
        local pads = {}
        for _, rec in ipairs(records) do
            local it = ITEMS[rec.item]
            local sp = it and it.special
            if sp and rec.model and not (drive and drive.rel[rec]) then
                if sp == "door" then
                    local center = baseCF(rec) * CFrame.new(0, 0, (rec.item == "house") and -9.5 * (rec.scale or 1) or 0)
                    local open = pos and (center.Position - pos).Magnitude < 10 * (rec.scale or 1)
                    local goal = open and 1 or 0
                    local a = rec.anim + math.clamp(goal - rec.anim, -dt * 3, dt * 3)
                    if a ~= rec.anim then
                        rec.anim = a
                        local cf = baseCF(rec)
                        for part, rel in pairs(rec.rel) do
                            if part.Name == "Panel" or part.Name == "Knob" then
                                local s = rec.scale or 1
                                local z = (rec.item == "house") and -9.5 * s or 0
                                local hinge = CFrame.new(-3 * s, 0, z)
                                part.CFrame = cf * hinge * CFrame.Angles(0, a * math.rad(100), 0) * hinge:Inverse() * rel
                                part.CanCollide = a < 0.3
                            end
                        end
                    end
                elseif sp == "laser" then
                    local open = pos and (Vector3.new(rec.x, rec.y, rec.z) - pos).Magnitude < 12 * (rec.scale or 1)
                    for part in pairs(rec.rel) do
                        if part.Name == "Beam" then
                            part.Transparency = open and 0.85 or (0.1 + math.abs(math.sin(t * 6)) * 0.2)
                            part.CanCollide = not open
                        end
                    end
                elseif sp == "teleport" then
                    pads[#pads + 1] = rec
                elseif sp == "jump" then
                    if pos and onPad(rec, pos) and pos.Y - rec.y < 4.5 and t > cooldown then
                        cooldown = t + 0.6
                        local v = r.AssemblyLinearVelocity
                        r.AssemblyLinearVelocity = Vector3.new(v.X, 95, v.Z)
                    end
                elseif sp == "boost" then
                    if pos and onPad(rec, pos) and pos.Y - rec.y < 4.5 then
                        local f = baseCF(rec).LookVector
                        r.AssemblyLinearVelocity = Vector3.new(f.X * 90, r.AssemblyLinearVelocity.Y, f.Z * 90)
                    end
                elseif sp == "conveyor" then
                    local belt = rec.model:FindFirstChild("Belt")
                    if belt then belt.AssemblyLinearVelocity = baseCF(rec).LookVector * 30 end
                elseif sp == "elevator" then
                    local up = (math.sin(t * 0.6 - math.pi / 2) + 1) * 0.5 * 24
                    local riding = pos and onPad(rec, pos - Vector3.new(0, rec.anim, 0)) and (pos.Y - rec.y - rec.anim) < 4.8
                    local delta = up - rec.anim
                    rec.anim = up
                    movePieces(rec, baseCF(rec) + Vector3.new(0, up, 0))
                    if riding then r.CFrame = r.CFrame + Vector3.new(0, delta, 0) end
                elseif sp == "spin" then
                    local cf = baseCF(rec)
                    local s = rec.scale or 1
                    local axis = CFrame.new(0, s, 0)
                    for part, rel in pairs(rec.rel) do
                        if part.Name == "Blade" then part.CFrame = cf * axis * CFrame.Angles(0, 0, t * 5) * axis:Inverse() * rel end
                    end
                elseif sp == "drone" and pos then
                    local goal = r.CFrame * CFrame.new(4, 4 + math.sin(t * 2) * 0.4, 3)
                    local now = rec.model.PrimaryPart.Position
                    local p = now:Lerp(goal.Position, math.min(1, dt * 4))
                    rec.x, rec.y, rec.z = p.X, p.Y, p.Z
                    local look = r.CFrame.LookVector
                    rec.yaw = math.deg(math.atan2(-look.X, -look.Z))
                    movePieces(rec, baseCF(rec))
                end
            end
        end
        if pos and #pads >= 2 and t > cooldown then
            for i, rec in ipairs(pads) do
                if onPad(rec, pos) and pos.Y - rec.y < 4.5 then
                    local n = pads[(i % #pads) + 1]
                    cooldown = t + 2.5
                    r.CFrame = CFrame.new(n.x, n.y + 4, n.z) * (r.CFrame - r.CFrame.Position)
                    break
                end
            end
        end
    end)
end

local function sanitize(name)
    name = tostring(name or ""):gsub("[^%w_%- ]", ""):sub(1, 30)
    if name:gsub("%s", "") == "" then name = "casa" end
    return name
end

function S.list()
    local out, seen = {}, {}
    local ok, text = pcall(function() return isfile(INDEX) and readfile(INDEX) or "" end)
    if ok then
        for line in tostring(text):gmatch("[^\n]+") do
            if not seen[line] then seen[line] = true out[#out + 1] = line end
        end
    end
    return out
end
local function saveIndex(list)
    pcall(writefile, INDEX, table.concat(list, "\n"))
end

function S.encode()
    if #records == 0 then return nil end
    local ox, oy, oz = 0, math.huge, 0
    for _, r in ipairs(records) do
        ox, oz = ox + r.x, oz + r.z
        oy = math.min(oy, r.y - ITEMS[r.item].size.Y * (r.scale or 1) / 2)
    end
    ox, oz = ox / #records, oz / #records
    local function q(n) return math.floor(n * 100 + 0.5) / 100 end
    local data = {v = 1, o = {q(ox), q(oy), q(oz)}, items = {}}
    for _, r in ipairs(records) do
        local e = {i = r.item, x = q(r.x - ox), y = q(r.y - oy), z = q(r.z - oz), r = q(r.yaw or 0), s = r.scale, g = r.group, st = r.seat, t = r.text}
        if r.color then e.c = {math.floor(r.color.R * 255 + 0.5), math.floor(r.color.G * 255 + 0.5), math.floor(r.color.B * 255 + 0.5)} end
        data.items[#data.items + 1] = e
    end
    local ok, js = pcall(function() return HttpService:JSONEncode(data) end)
    return ok and js or nil
end

function S.decode(js, here)
    local ok, data = pcall(function() return HttpService:JSONDecode(js) end)
    if not ok or type(data) ~= "table" or type(data.items) ~= "table" or type(data.o) ~= "table" then
        K.notify("Build", L("Construção inválida.", "Invalid build data."), 3)
        return 0
    end
    local origin = Vector3.new(tonumber(data.o[1]) or 0, tonumber(data.o[2]) or 0, tonumber(data.o[3]) or 0)
    local r = K.getRoot()
    if here and r then
        local look = r.CFrame.LookVector
        origin = r.Position + Vector3.new(look.X, 0, look.Z) * 30 - Vector3.new(0, 3, 0)
    end
    local groups, n = {}, 0
    for _, e in ipairs(data.items) do
        if type(e) == "table" and ITEMS[e.i] then
            local rec = {item = e.i, x = origin.X + (tonumber(e.x) or 0), y = origin.Y + (tonumber(e.y) or 0), z = origin.Z + (tonumber(e.z) or 0),
                yaw = tonumber(e.r) or 0, scale = math.clamp(tonumber(e.s) or 1, 0.25, 4), seat = e.st == true or nil, text = type(e.t) == "string" and e.t:sub(1, 40) or nil}
            if type(e.c) == "table" then rec.color = rgb(tonumber(e.c[1]) or 255, tonumber(e.c[2]) or 255, tonumber(e.c[3]) or 255) end
            if e.g then
                if not groups[e.g] then groups[e.g] = nextGroup nextGroup = nextGroup + 1 end
                rec.group = groups[e.g]
            end
            if addRecord(rec, true) then n = n + 1 end
            if n % 60 == 0 then task.wait() end
        end
    end
    startSpecials()
    if S.refreshHud then S.refreshHud() end
    return n
end

function S.save(name)
    local js = S.encode()
    if not js then K.notify("Build", L("Nada para salvar.", "Nothing to save."), 3) return false end
    name = sanitize(name)
    pcall(function() if makefolder and not (isfolder and isfolder(DIR)) then makefolder(DIR) end end)
    local ok = pcall(writefile, DIR .. "/" .. name .. ".json", js)
    if not ok then K.notify("Build", L("Não consegui salvar.", "Could not save."), 3) return false end
    local list = S.list()
    local found = false
    for _, v in ipairs(list) do if v == name then found = true end end
    if not found then list[#list + 1] = name saveIndex(list) end
    K.notify("Build", L("Salvo: ", "Saved: ") .. name, 3)
    return true
end

function S.load(name, here)
    local ok, js = pcall(function() return readfile(DIR .. "/" .. sanitize(name) .. ".json") end)
    if not ok then K.notify("Build", L("Arquivo não encontrado.", "File not found."), 3) return end
    task.spawn(function()
        local n = S.decode(js, here)
        K.notify("Build", L("Carregadas ", "Loaded ") .. n .. L(" peças.", " parts."), 3)
    end)
end

function S.delete(name)
    local list = S.list()
    for i, v in ipairs(list) do if v == name then table.remove(list, i) break end end
    saveIndex(list)
    pcall(function() if delfile then delfile(DIR .. "/" .. sanitize(name) .. ".json") end end)
end

local function act(x, y)
    if not state.on or state.mode == "off" or drive then return end
    local hit = rayFrom(x, y)
    if not hit then return end
    local rec = recordOf(hit)
    if state.mode == "build" then
        local r = K.getRoot()
        if r and (hit.Position - r.Position).Magnitude > 300 then return end
        local pos = placement(hit)
        addRecord({item = state.item, x = pos.X, y = pos.Y, z = pos.Z, yaw = state.rot, scale = state.scale, color = state.color,
            text = (state.item == "screen") and state.text or nil})
        startSpecials()
    elseif state.mode == "erase" then
        removeRecord(rec)
    elseif state.mode == "paint" then
        if rec then
            undo[#undo + 1] = {kind = "paint", id = rec.id, color = rec.color}
            repaint(rec, state.color)
        end
    elseif state.mode == "join" then
        S.makeVehicle(rec)
    elseif state.mode == "drive" then
        if rec and seatOf(rec) then S.drive(rec) else K.notify("Build", L("Isso não é um veículo. Use 'Virar veículo' antes.", "Not a vehicle. Use 'Make vehicle' first."), 3) end
    end
    if S.refreshHud then S.refreshHud() end
end

local tool
local function makeTool()
    local t = Instance.new("Tool")
    t.Name = L("Pá Kovak", "Kovak Shovel")
    t.CanBeDropped = false
    t.ToolTip = L("Construir", "Build")
    local function piece(name, size, offset, color, material, shape)
        local p = Instance.new("Part")
        p.Name = name
        if shape then p.Shape = shape end
        p.Size = size
        p.Color = color
        p.Material = material
        p.CanCollide, p.Massless, p.Anchored = false, true, false
        p.CFrame = offset
        p.Parent = t
        return p
    end
    local handle = piece("Handle", Vector3.new(0.3, 3, 0.3), CFrame.new(), rgb(130, 84, 48), Enum.Material.Wood)
    local function weld(p)
        local w = Instance.new("WeldConstraint")
        w.Part0, w.Part1 = handle, p
        w.Parent = p
    end
    weld(piece("Grip", Vector3.new(1, 0.25, 0.3), CFrame.new(0, 1.6, 0), rgb(210, 40, 50), Enum.Material.SmoothPlastic))
    weld(piece("Neck", Vector3.new(0.45, 0.4, 0.45), CFrame.new(0, -1.55, 0), rgb(255, 205, 80), Enum.Material.Metal))
    weld(piece("Blade", Vector3.new(1.2, 1.3, 0.15), CFrame.new(0, -2.35, 0), rgb(190, 200, 215), Enum.Material.Metal))
    weld(piece("Tip", Vector3.new(0.15, 1.2, 1.2), CFrame.new(0, -3, 0) * CFrame.Angles(0, math.rad(90), 0), rgb(190, 200, 215), Enum.Material.Metal, Enum.PartType.Cylinder))
    t.Grip = CFrame.new(0, -0.6, 0) * CFrame.Angles(math.rad(-90), 0, 0)
    return t
end
local function giveTool()
    local bp = LP:FindFirstChildOfClass("Backpack")
    local hum = K.getHum()
    if not bp or not hum then return end
    if not tool or not tool.Parent then
        tool = makeTool()
        tool.Parent = bp
    end
    pcall(function() hum:EquipTool(tool) end)
end
local function takeTool()
    if tool then tool:Destroy() tool = nil end
end

local hud, conns = nil, {}
local RED, GREEN, GOLD, BG, BG2, TXT = rgb(214, 48, 62), rgb(34, 160, 92), rgb(255, 205, 96), rgb(14, 22, 30), rgb(28, 42, 52), rgb(244, 248, 252)
local COLORS = {rgb(255, 255, 255), rgb(30, 32, 38), rgb(214, 48, 62), rgb(255, 140, 40), rgb(255, 214, 64), rgb(72, 190, 90), rgb(20, 120, 90),
    rgb(64, 200, 255), rgb(60, 100, 235), rgb(140, 90, 255), rgb(255, 110, 190), rgb(150, 100, 62)}

local function corner(o, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = o end
local function button(parent, text, w, color, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 30)
    b.BackgroundColor3 = color or BG2
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = TXT
    b.Text = text
    b.Parent = parent
    corner(b)
    if fn then b.MouseButton1Click:Connect(fn) end
    return b
end
local function row(parent, y, h)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, -16, 0, h or 34)
    f.Position = UDim2.fromOffset(8, y)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 2
    f.ScrollingDirection = Enum.ScrollingDirection.X
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.X
    f.Parent = parent
    local l = Instance.new("UIListLayout")
    l.FillDirection = Enum.FillDirection.Horizontal
    l.Padding = UDim.new(0, 5)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = f
    return f
end
local function clearRow(f)
    for _, c in ipairs(f:GetChildren()) do if c:IsA("GuiButton") then c:Destroy() end end
end

local function updateGhost()
    if not state.on or state.mode ~= "build" or drive then
        if ghost then ghost.Parent = nil end
        return
    end
    local cam = WS.CurrentCamera
    if not cam then return end
    local x, y
    if UIS.MouseEnabled then
        local m = UIS:GetMouseLocation()
        x, y = m.X, m.Y - game:GetService("GuiService"):GetGuiInset().Y
    else
        x, y = cam.ViewportSize.X / 2, cam.ViewportSize.Y * 0.4
    end
    local hit = rayFrom(x, y)
    if not hit then if ghost then ghost.Parent = nil end return end
    if not ghost then
        ghost = Instance.new("Part")
        ghost.Name = "KovakGhost"
        ghost.Anchored, ghost.CanCollide, ghost.CanQuery, ghost.CanTouch = true, false, false, false
        ghost.Material = Enum.Material.Neon
        ghost.Transparency = 0.72
        local box = Instance.new("SelectionBox")
        box.Adornee, box.LineThickness, box.Color3 = ghost, 0.06, GOLD
        box.Parent = ghost
    end
    local pos, rs = placement(hit)
    ghost.Size = rs
    ghost.Color = state.color or ITEMS[state.item].color
    ghost.CFrame = CFrame.new(pos)
    ghost.Parent = folder()
end

local function disconnectAll()
    for _, c in ipairs(conns) do c:Disconnect() end
    conns = {}
    pcall(function() CAS:UnbindAction("KovakBuildClick") end)
end

local function destroyHud()
    disconnectAll()
    if hud then hud:Destroy() hud = nil end
    S.refreshHud, S.driveHud = nil, nil
end

local function buildHud()
    destroyHud()
    hud = Instance.new("ScreenGui")
    hud.Name = "KovakBuildHUD"
    hud.ResetOnSpawn = false
    hud.DisplayOrder = 60
    hud.Parent = K.getGuiParent()

    local vp = WS.CurrentCamera and WS.CurrentCamera.ViewportSize or Vector2.new(800, 450)
    local W = math.clamp(vp.X - 180, 320, 560)
    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(0.5, 0)
    panel.Position = UDim2.new(0.5, 0, 0, 6)
    panel.Size = UDim2.fromOffset(W, 186)
    panel.BackgroundColor3 = BG
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Parent = hud
    corner(panel, 14)
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = RED, 1.6
    stroke.Parent = panel

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -200, 0, 26)
    title.Position = UDim2.fromOffset(12, 4)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 13
    title.TextColor3 = GOLD
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local top = Instance.new("Frame")
    top.BackgroundTransparency = 1
    top.Size = UDim2.fromOffset(184, 30)
    top.AnchorPoint = Vector2.new(1, 0)
    top.Position = UDim2.new(1, -8, 0, 4)
    top.Parent = panel
    local tl = Instance.new("UIListLayout")
    tl.FillDirection = Enum.FillDirection.Horizontal
    tl.HorizontalAlignment = Enum.HorizontalAlignment.Right
    tl.Padding = UDim.new(0, 5)
    tl.SortOrder = Enum.SortOrder.LayoutOrder
    tl.Parent = top

    local catRow = row(panel, 36)
    local itemRow = row(panel, 74)
    local modeRow = row(panel, 112)
    local colorRow = row(panel, 150, 30)

    local saves = Instance.new("Frame")
    saves.Visible = false
    saves.AnchorPoint = Vector2.new(0.5, 0)
    saves.Position = UDim2.new(0.5, 0, 0, 198)
    saves.Size = UDim2.fromOffset(math.min(W, 380), 190)
    saves.BackgroundColor3 = BG
    saves.BorderSizePixel = 0
    saves.Active = true
    saves.Parent = hud
    corner(saves, 12)

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -110, 0, 30)
    input.Position = UDim2.fromOffset(8, 8)
    input.BackgroundColor3 = BG2
    input.BorderSizePixel = 0
    input.Font = Enum.Font.Gotham
    input.TextSize = 12
    input.TextColor3 = TXT
    input.PlaceholderText = L("nome da construção", "build name")
    input.Text = ""
    input.ClearTextOnFocus = false
    input.Parent = saves
    corner(input)

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -16, 0, 100)
    list.Position = UDim2.fromOffset(8, 44)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = saves
    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 4)
    ll.Parent = list

    local function refreshSaves()
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for _, name in ipairs(S.list()) do
            local f = Instance.new("Frame")
            f.Size = UDim2.new(1, -6, 0, 30)
            f.BackgroundTransparency = 1
            f.Parent = list
            local n = button(f, name, 100, BG2, function() input.Text = name end)
            n.Size = UDim2.new(1, -150, 1, 0)
            local a = button(f, L("Aqui", "Here"), 58, GREEN, function() S.load(name, true) end)
            a.Position = UDim2.new(1, -146, 0, 0)
            local b = button(f, L("Original", "Original"), 58, BG2, function() S.load(name, false) end)
            b.Position = UDim2.new(1, -86, 0, 0)
            local x = button(f, "X", 24, RED, function() S.delete(name) refreshSaves() end)
            x.Position = UDim2.new(1, -24, 0, 0)
        end
    end

    local sv = button(saves, L("Salvar", "Save"), 92, GREEN, function() if S.save(input.Text) then refreshSaves() end end)
    sv.Position = UDim2.new(1, -100, 0, 8)
    local copy = button(saves, L("Copiar código", "Copy code"), 110, BG2, function()
        local js = S.encode()
        if js and K.copyText(js) then K.notify("Build", L("Código copiado.", "Code copied."), 3) end
    end)
    copy.Position = UDim2.fromOffset(8, 152)
    local paste = button(saves, L("Importar do nome", "Import from box"), 120, BG2, function()
        if input.Text:sub(1, 1) == "{" then task.spawn(S.decode, input.Text, true) input.Text = ""
        else K.notify("Build", L("Cole o código no campo do nome.", "Paste the code in the name box."), 3) end
    end)
    paste.Position = UDim2.fromOffset(124, 152)
    local armed = 0
    local wipe
    wipe = button(saves, L("Apagar tudo", "Clear all"), 100, RED, function()
        if os.clock() - armed < 3 then
            armed = 0
            S.clearAll()
            wipe.Text = L("Apagar tudo", "Clear all")
        else
            armed = os.clock()
            wipe.Text = L("Toque de novo", "Tap again")
        end
    end)
    wipe.Position = UDim2.new(1, -108, 0, 152)

    local paused = false
    local body = {catRow, itemRow, modeRow, colorRow}
    button(top, "💾", 36, BG2, function() saves.Visible = not saves.Visible if saves.Visible then refreshSaves() end end).LayoutOrder = 1
    local minB
    minB = button(top, "-", 30, BG2, function()
        paused = not paused
        for _, f in ipairs(body) do f.Visible = not paused end
        saves.Visible = false
        panel.Size = UDim2.fromOffset(W, paused and 38 or 186)
        state.mode = paused and "off" or "build"
        minB.Text = paused and "+" or "-"
        if S.refreshHud then S.refreshHud() end
    end)
    minB.LayoutOrder = 2
    button(top, L("Pá", "Shovel"), 46, BG2, function()
        if tool and tool.Parent == LP.Character then
            local h = K.getHum() if h then h:UnequipTools() end
        else giveTool() end
    end).LayoutOrder = 3
    button(top, "X", 30, RED, function() S.setMode(false) end).LayoutOrder = 4

    local function setMode(m)
        state.mode = m
        S.refreshHud()
    end

    S.refreshHud = function()
        if not hud then return end
        title.Text = L("Construção", "Build") .. "  •  " .. countRecords()
        clearRow(catRow)
        for i, c in ipairs(CATS) do
            button(catRow, L(c.pt, c.en), 82, state.cat == c.id and RED or BG2, function() state.cat = c.id S.refreshHud() end).LayoutOrder = i
        end
        clearRow(itemRow)
        local i = 0
        for _, it in ipairs(ORDER) do
            if it.cat == state.cat then
                i = i + 1
                local b = button(itemRow, L(it.pt, it.en), math.clamp(#L(it.pt, it.en) * 7 + 18, 64, 150), state.item == it.id and GREEN or BG2, function()
                    state.item = it.id
                    state.mode = "build"
                    S.refreshHud()
                end)
                b.LayoutOrder = i
            end
        end
        clearRow(modeRow)
        local modes = {
            {"build", L("🔨 Construir", "🔨 Build"), 88}, {"erase", L("🧽 Apagar", "🧽 Erase"), 80}, {"paint", L("🎨 Pintar", "🎨 Paint"), 76},
            {"join", L("🔗 Virar veículo", "🔗 Make vehicle"), 112}, {"drive", L("🚗 Dirigir", "🚗 Drive"), 76},
        }
        for n, m in ipairs(modes) do
            button(modeRow, m[2], m[3], state.mode == m[1] and GREEN or BG2, function() setMode(m[1]) end).LayoutOrder = n
        end
        button(modeRow, L("↻ ", "↻ ") .. state.rot .. "°", 54, BG2, function() state.rot = (state.rot + 90) % 360 S.refreshHud() end).LayoutOrder = 10
        button(modeRow, L("Grade ", "Grid ") .. state.grid, 62, BG2, function()
            state.grid = ({[0] = 1, [1] = 2, [2] = 4, [4] = 0})[state.grid] or 2
            S.refreshHud()
        end).LayoutOrder = 11
        button(modeRow, L("Tam ", "Size ") .. state.scale .. "x", 66, BG2, function()
            state.scale = ({[0.5] = 1, [1] = 1.5, [1.5] = 2, [2] = 3, [3] = 0.5})[state.scale] or 1
            S.refreshHud()
        end).LayoutOrder = 12
        button(modeRow, L("↩ Desfazer", "↩ Undo"), 82, BG2, function() S.undo() end).LayoutOrder = 13
        clearRow(colorRow)
        local std = button(colorRow, L("cor padrão", "default"), 76, state.color == nil and GREEN or BG2, function() state.color = nil S.refreshHud() end)
        std.LayoutOrder = 0
        std.Size = UDim2.fromOffset(76, 26)
        for n, c in ipairs(COLORS) do
            local b = button(colorRow, state.color == c and "✓" or "", 26, c, function() state.color = c S.refreshHud() end)
            b.Size = UDim2.fromOffset(26, 26)
            b.LayoutOrder = n
            if c.R > 0.8 and c.G > 0.8 then b.TextColor3 = rgb(20, 20, 24) end
        end
    end

    local dp = Instance.new("Frame")
    dp.Visible = false
    dp.AnchorPoint = Vector2.new(1, 0.5)
    dp.Position = UDim2.new(1, -10, 0.45, 0)
    dp.Size = UDim2.fromOffset(92, 150)
    dp.BackgroundTransparency = 1
    dp.Parent = hud
    local dl = Instance.new("UIListLayout")
    dl.Padding = UDim.new(0, 6)
    dl.SortOrder = Enum.SortOrder.LayoutOrder
    dl.Parent = dp
    button(dp, L("Sair", "Exit"), 92, RED, function() S.exitVehicle() end).LayoutOrder = 1
    local function hold(text, v, order)
        local b = button(dp, text, 92, BG2)
        b.LayoutOrder = order
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then if drive then drive.lift = v end end
        end)
        b.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then if drive then drive.lift = 0 end end
        end)
        return b
    end
    local up = hold(L("▲ Subir", "▲ Up"), 1, 2)
    local down = hold(L("▼ Descer", "▼ Down"), -1, 3)
    local fast = button(dp, "", 92, BG2)
    fast.LayoutOrder = 4
    fast.MouseButton1Click:Connect(function()
        if not drive then return end
        drive.max = (drive.max >= 140) and 25 or (drive.max + 20)
        fast.Text = L("Vel. ", "Speed ") .. drive.max
    end)
    S.driveHud = function(on, d)
        dp.Visible = on
        panel.Visible = not on
        saves.Visible = false
        if on and d then
            up.Visible, down.Visible = d.fly, d.fly
            fast.Text = L("Vel. ", "Speed ") .. d.max
        end
    end

    conns[#conns + 1] = UIS.TouchTapInWorld:Connect(function(p, processed)
        if not processed then act(p.X, p.Y) end
    end)
    if UIS.MouseEnabled then
        CAS:BindActionAtPriority("KovakBuildClick", function(_, inputState, input2)
            if not state.on or state.mode == "off" or drive then return Enum.ContextActionResult.Pass end
            if inputState == Enum.UserInputState.Begin then act(input2.Position.X, input2.Position.Y) end
            return Enum.ContextActionResult.Sink
        end, false, 3000, Enum.UserInputType.MouseButton1)
        conns[#conns + 1] = UIS.InputBegan:Connect(function(i, gp)
            if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if i.KeyCode == Enum.KeyCode.R then state.rot = (state.rot + 90) % 360 S.refreshHud()
            elseif i.KeyCode == Enum.KeyCode.Z then S.undo() end
        end)
    end
    local last = 0
    conns[#conns + 1] = RS.RenderStepped:Connect(function()
        if os.clock() - last < 0.05 then return end
        last = os.clock()
        updateGhost()
    end)
    conns[#conns + 1] = LP.CharacterAdded:Connect(function()
        task.wait(1.5)
        if state.on then tool = nil giveTool() end
    end)
    S.refreshHud()
end

function S.setMode(on)
    on = on and true or false
    if on == state.on then return end
    state.on = on
    if on then
        state.mode = "build"
        buildHud()
        giveTool()
        startSpecials()
        K.notify("Build", L("Toque (ou clique) no chão para construir. As peças aparecem só para você.", "Tap (or click) the ground to build. Only you can see the parts."), 5)
    else
        S.exitVehicle()
        destroyHud()
        takeTool()
        if ghost then ghost:Destroy() ghost = nil end
        if K.uiToggle then pcall(K.uiToggle, {key = "BuildMode"}, false) end
    end
end

function S.setText(v) state.text = tostring(v or ""):sub(1, 40) end
function S.count() return countRecords() end

function S.stopAll()
    S.setMode(false)
end

return S
