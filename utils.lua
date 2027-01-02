local previous = shared.Kovak
if type(previous) == "table" and type(previous.destroyAll) == "function" then
    pcall(previous.destroyAll)
end

local COMPAT = {}
do
    local env
    pcall(function() env = getgenv and getgenv() end)
    if type(env) ~= "table" then env = (getfenv and getfenv(0)) or _G end
    local function get(n) local ok, v = pcall(function() return env[n] end) if ok then return v end end
    local function put(n, v) if v ~= nil and get(n) == nil then pcall(function() env[n] = v end) end end
    local function sub(tbl, n) local t = get(tbl) if type(t) == "table" then return t[n] end end

    put("request", get("http_request") or sub("syn", "request") or sub("http", "request") or sub("fluxus", "request"))
    put("http_request", get("request"))

    put("setclipboard", get("toclipboard") or get("set_clipboard") or get("writeclipboard") or sub("Clipboard", "set"))
    put("toclipboard", get("setclipboard"))

    put("queue_on_teleport", get("queueonteleport") or sub("syn", "queue_on_teleport") or sub("fluxus", "queue_on_teleport"))

    put("cloneref", function(x) return x end)
    put("newcclosure", function(f) return f end)
    put("checkcaller", function() return false end)
    put("getgenv", function() return env end)
    if get("gethui") == nil then COMPAT.noGethui = true end

    local hasFS = type(get("writefile")) == "function" and type(get("readfile")) == "function" and type(get("isfile")) == "function"
    if not hasFS then
        COMPAT.virtualFS = true
        local mem = {}
        put("writefile", function(n, c) mem[tostring(n)] = tostring(c) end)
        put("readfile", function(n) local v = mem[tostring(n)] if v == nil then error("arquivo inexistente", 0) end return v end)
        put("isfile", function(n) return mem[tostring(n)] ~= nil end)
        put("delfile", function(n) mem[tostring(n)] = nil end)
        put("appendfile", function(n, c) mem[tostring(n)] = (mem[tostring(n)] or "") .. tostring(c) end)
        put("isfolder", function() return true end)
        put("makefolder", function() end)
        put("listfiles", function() local t = {} for k in pairs(mem) do t[#t + 1] = k end return t end)
    else
        put("appendfile", function(n, c)
            local old = ""
            pcall(function() if isfile(n) then old = readfile(n) end end)
            writefile(n, old .. tostring(c))
        end)
        put("isfolder", function() return false end)
        put("makefolder", function() end)
    end

    local name, ver = "?", nil
    pcall(function() name, ver = identifyexecutor() end)
    COMPAT.name = tostring(name or "?")
    COMPAT.version = ver and tostring(ver) or nil
    local low = COMPAT.name:lower()
    COMPAT.family = "generic"
    for _, f in ipairs({"delta", "fluxus", "xeno", "wave", "arceus", "codex", "krnl", "synapse", "solara", "velocity", "volcano", "swift", "seliware", "hydrogen", "ronix", "cryptic"}) do
        if low:find(f, 1, true) then COMPAT.family = f break end
    end
    COMPAT.needed = {
        {"hookmetamethod", "Anti-Kick, assistentes de ataque, calibragem automática", "Anti-Kick, attack assists, auto calibration"},
        {"hookfunction", "proteção extra do Anti-Kick e filtros", "extra Anti-Kick protection and filters"},
        {"writefile", "salvar config, key e idioma entre sessões", "saving config, key and language between sessions"},
        {"setclipboard", "copiar convite, relatório e link do servidor", "copying invite, report and server link"},
        {"request", "plano B de rede quando HttpGet falha", "network fallback when HttpGet fails"},
        {"queue_on_teleport", "reexecutar ao trocar de servidor", "re-execute when changing server"},
        {"getconnections", "limpar sinais do jogo em algumas funções", "clearing game signals in some features"},
    }
    COMPAT.missing = {}
    for _, n in ipairs(COMPAT.needed) do
        local v = get(n[1])
        if n[1] == "writefile" then v = COMPAT.virtualFS and nil or v end
        if type(v) ~= "function" then COMPAT.missing[#COMPAT.missing + 1] = n end
    end
end

local K = {}
K.COMPAT = COMPAT
K.EXECUTOR = COMPAT.name
K.VERSION = "V5.5"
K.BASE_URL = shared.KovakBaseUrl or "https://raw.githubusercontent.com/ShadowElKovak/kovak-hub/main/"
K.mods = {}
K._conns = {}

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    if ok then return s end
    return nil
end

K.Services = {
    Players = svc("Players"),
    RunService = svc("RunService"),
    Workspace = svc("Workspace"),
    UserInputService = svc("UserInputService"),
    Lighting = svc("Lighting"),
    TweenService = svc("TweenService"),
    VirtualUser = svc("VirtualUser"),
    VirtualInputManager = svc("VirtualInputManager"),
    StarterGui = svc("StarterGui"),
    TeleportService = svc("TeleportService"),
    GuiService = svc("GuiService"),
    CoreGui = svc("CoreGui"),
    ReplicatedStorage = svc("ReplicatedStorage"),
    HttpService = svc("HttpService"),
    SoundService = svc("SoundService"),
    ContentProvider = svc("ContentProvider"),
    Debris = svc("Debris"),
    TextChatService = svc("TextChatService"),
}

local Players = K.Services.Players
local RS = K.Services.RunService
local WS = K.Services.Workspace
local UIS = K.Services.UserInputService
K.IS_MOBILE = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and true or false
K.PLATFORM = K.IS_MOBILE and "Mobile" or "PC"
local VIM = K.Services.VirtualInputManager
local RepStorage = K.Services.ReplicatedStorage
local LP = Players.LocalPlayer
K.LP = LP

K.ClassOrder = {FREE = 1, PREMIUM = 2, VIP = 3, ADMIN = 4, EXECUTOR = 5}
K.ClassColors = {
    FREE = Color3.fromRGB(120, 120, 140),
    PREMIUM = Color3.fromRGB(180, 100, 255),
    VIP = Color3.fromRGB(255, 200, 50),
    ADMIN = Color3.fromRGB(255, 80, 80),
    EXECUTOR = Color3.fromRGB(0, 255, 200),
}
K.KEY_CLASS = nil
K.SIMULATED_CLASS = nil

K.CLASS_KEYS = {
    ["Luffy777"] = "EXECUTOR",
    ["ElHero"] = "FREE",
}

K.ACCESS = {
    ["jpgostaderapazes"] = "ADMIN",
}
function K.accessClass()
    local lp = K.LP
    if not lp then return nil end
    local c = K.ACCESS[string.lower(lp.Name)] or K.ACCESS[lp.UserId]
    return (c and K.ClassOrder[c]) and c or nil
end

function K.applyAccess()
    local c = K.accessClass()
    if c and (K.ClassOrder[K.KEY_CLASS] or 0) < K.ClassOrder[c] then K.KEY_CLASS = c end
end
K.KEY_FILE = "KovakHUB_Key.txt"
K.SIMULATE_FILE = "KovakHUB_Simulate.txt"
K.CONFIG_FILE = "KovakHUB_Config.json"
K.DETECTED_TIERS = {}

function K.canUse(required)
    return (K.ClassOrder[K.KEY_CLASS] or 0) >= (K.ClassOrder[required] or 99)
end

function K.getUIClass()
    return K.SIMULATED_CLASS or K.KEY_CLASS
end

function K.canUseUI(required)
    return (K.ClassOrder[K.getUIClass()] or 0) >= (K.ClassOrder[required] or 99)
end

K.DISCORD_INVITE = "https://discord.gg/324ZRneWac"
K.ATTACK_ANIMS = {}
K.UPPERCUT_ANIMS = {["10503381238"] = true, ["13379003796"] = true}
K.Slots = {}
K.TRASH = {name = nil}
K.status = ""
K.RECORD_REMOTE = "Communicate"

K.SLOT_DEFS = {
    {id = "M1", label = "M1 (soco)", seconds = 5, hint = "Dê UM soco normal"},
    {id = "Block", label = "Block", seconds = 6, hint = "Segure o block por 1s e solte"},
    {id = "Counter", label = "Counter", seconds = 5, hint = "Use o counter"},
    {id = "Special", label = "Especial (R)", seconds = 6, hint = "Aperte o botão de especial"},
    {id = "Dash", label = "Dash para frente", seconds = 5, hint = "Dê um dash para frente"},
    {id = "DashBack", label = "Dash para trás", seconds = 5, hint = "Dê um dash para trás (opcional)"},
    {id = "DashLeft", label = "Dash esquerda", seconds = 5, hint = "Dê um dash para a esquerda (opcional)"},
    {id = "DashRight", label = "Dash direita", seconds = 5, hint = "Dê um dash para a direita (opcional)"},
    {id = "Ult", label = "Ultimate", seconds = 6, hint = "Ative a ultimate (precisa estar pronta)"},
    {id = "Skill1", label = "Golpe 1", seconds = 5, hint = "Use o golpe 1"},
    {id = "Skill2", label = "Golpe 2", seconds = 5, hint = "Use o golpe 2"},
    {id = "Skill3", label = "Golpe 3", seconds = 5, hint = "Use o golpe 3"},
    {id = "Skill4", label = "Golpe 4", seconds = 5, hint = "Use o golpe 4"},
}

K.KEYS = {
    Block = Enum.KeyCode.F, Dash = Enum.KeyCode.Q, Ult = Enum.KeyCode.G,
    Skill1 = Enum.KeyCode.One, Skill2 = Enum.KeyCode.Two,
    Skill3 = Enum.KeyCode.Three, Skill4 = Enum.KeyCode.Four,
}

K.CFG = {
    FishAutoGo = true, EvTouch = false, EvV5 = false, RaceAutoSpeed = 110, LethalExtra = 250, EvKillHp = 45, FishCastHold = 0.85, FishBiteTimeout = 18, FishLook = 0.12,
    RaceWaitGo = true, RaceLoop = false, RaceSpeed = 100, RaceCooldown = 4,
    BossMinHp = 200, BossDist = 4, BossSkills = true,
    AutoVariant = false, VarLearn = false, VarAll = false, VarDelay = 350,
    AutoRage = false, RageHp = 60, RageHold = 2,
    ClimbDash = false, ClimbSide = "alt", ClimbDelay = 0.35, ClimbPower = 180,
    FrontCut = false, FrontCutTime = 0.3,
    TrinityDash = false, TrinityDelay = 4.1, GraveDash = false, GraveDelay = 0.18,

    Speed = 16, SpeedOn = false, JumpPower = 50, JumpOn = false,
    Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    Fullbright = false, FPSBoost = false, Antilag = false, AFKSafeZone = false,
    AntiAFK = false, DirectDash = true, DirectInput = true, SkillByTool = false, ShowHUD = true, FaceLock = false, FaceLockRange = 40, ClickTP = false, FOVOn = false, FOV = 70,
    AntiFling = false, NoSlow = false, NoSlowSpeed = 16,

    AutoBlock = false, AutoParry = false, AutoCounter = false, AutoEvade = false,
    SkillAssist = false, UltAssist = false, AssistRange = 40, AssistClose = false,
    M1Magnet = false, M1MagnetRange = 14, DashBoost = false, DashBoostFront = 8, DashBoostSide = 8, DashBoostBack = 8,
    BlinkDodge = false, BlinkGap = 0.8, BlinkDist = 9, PunishTP = false, PunishRange = 30, FaceAttacker = false,
    M1Spam = false, M1SpamGap = 0.07, M1SpamNear = true, AlwaysBlock = false, AlwaysBlockRange = 30,
    NoKnockback = false, KnockbackLimit = 25, AirLock = false, HitAndRun = false, HitRunHit = 0.22, HitRunBack = 0.6,
    KillSteal = false, KillStealPct = 0.25, KillStealRange = 250, FlingAura = false, FlingAuraRange = 15,
    LoopTP = false, LoopTPDist = 3, AirWalk = false, MoonGravity = false, GravityValue = 60, Pad = false,
    PathSmooth = 2, PathMaxSpeed = 0,
    InfSideDash = false, InfDashDist = 14, InfDashTime = 0.18, InfDashGap = 0.12, InfDashFace = true, InfDashRange = 60,
    InfDashPad = true, InfDashAuto = false, InfDashAutoGap = 0.35, InfDashClean = true,
    Follow = false, StatsHUD = false, StatsRange = 30,
    PingComp = false, WhitelistCsv = "", WhitelistFriends = false,
    ParryRange = 14, ParryDelay = 0.05, BlockHold = 0.45, AttackHeuristic = true,
    AutoEscape = false, EscapePct = 0.3, EscapeBackPct = 0.8,

    KillAura = false, AuraRange = 12,
    Aimbot = false, AimRange = 80, AimFOV = 90, AimSmooth = 4, AimRequireHold = true,
    AutoCombo = false, ComboRange = 10, ComboGap = 0.22, ComboPause = 0.7,
    M1Punish = false, PunishHits = 3,
    AutoUlt = false, AutoUltRange = 30,
    Hitbox = false, HitboxSize = 30, HitboxV5 = 0, HitboxRange = 40, HitboxTransparency = 0.7,
    UnderEnemy = false, UnderEnemyDepth = 5, UnderEnemyRange = 60, UnderEnemyFlat = true, UnderEnemyCam = true, UnderEnemyM1 = true,
    FarmMode = "girar", FarmSpin = 18, FarmRadius = 4, FarmCam = true, FarmEvade = true, FarmName = "", FarmHop = false, FarmHopSecs = 60,
    ReachRange = 30, ReachHold = 0.55, GhostMode = "no lugar", GhostDepth = 30, AH_Height = 180, AH_Range = 22, AH_Behind = 3, AH_Delay = 110, U_NoStunSpeed = 31, Rev = 0,
    Underground = false, UndergroundDepth = 20,
    AutoKill = false, KillRange = 500, KillBehind = 4, KillLowestHp = true,

    AutoTrash = false, TrashHpPct = 0.4, TrashAny = false, TrashBehind = 6, TrashSettle = 0.14, TrashHold = 0.65,
    TrashPunchGap = 0.25, TrashThrowGap = 0.7, TrashAssumeHold = false,

    ESP = false, ESPRange = 500,

    FlingPower = 50000, OrbitRadius = 8, OrbitSpeed = 3,

    AntiKick = true, RandomNames = true, StaffAlert = false, StaffLeave = false, StaffRank = 100, StaffNames = "", KillSound = false,
    MoveReal = true, MoveRange = 60,
    ActionPause = 0.55, SupaDelay = 0.2, SkillBlock = true, SkillBlockRange = 60, SkillAnimMin = 0.7, SkillBlockHold = 4,
    TechLock = true, TwistCam = true, FrontDashGate = true, FrontDashCD = 5, DashHud = true, InstantTwisted = false, TwistedHits = 4, TwistedWindow = 1.5, TwistedDelay = 0.36,
    SlamLay = false, SlamDashDelay = 0.1, SlamMax = 1.8, CamTP = false, CamTPRange = 400, SkyGhost = false, SkyHeight = 60, SkyHold = 0.35,
    TechDelayMul = 1, OreoStart = 0.1,
    AntiStun = false, OrbitStrafe = false, StrafeRadius = 7, StrafeSpeed = 2.5, StrafeRange = 40,
    TPBehind = false, TPBehindGap = 1.2, TPBehindDist = 3, TPBehindRange = 60,
    Magnet = false, MagnetDist = 3.5, MagnetRange = 80,
    TopLay = false, TopHeight = 3.2, TopRange = 80,

    DashAssist = false, DashAssistFront = true, DashAssistSide = true, DashAssistRange = 45,
    DashAssistAngle = 0, DashAssistTime = 0.4,
    Camlock = false, CamlockRange = 70, CamlockSmooth = 0.35, CamlockLead = 0.06,
    SideDodge = false, SideDodgeGap = 3.5,
    TargetHUD = false, Radar = false, RadarRange = 120, Tracers = false, DamageNumbers = false,
    AutoRejoin = false, AutoTaunt = false, Streamer = false, PanicButton = false,

    HitMoment = 0.25, PerfectLead = 0.2, BlockAfter = 0.3, BlockRegap = 0.04, BlockUntilEnd = true, BlockFace = true, BlockOne = false, GhostConfirm = true, BlockBlast = true, BlockDash = true, FarmUseSkills = true, FarmSkillGap = 1.6, BlockHardCap = 6, BlockMaxHold = 1.3, PredictiveBlock = true,
    AutoBlackFlash = false, BFGap = 0.1, BFAfterHit = 0.03,
    AutoRagdollCancel = false, RagdollLead = 0.12,
    EmoteLoop = false, EmoteStopOnMove = true, EmoteAutoClaim = false, EmoteSpy = false,
    AutoSkills = false, SkillGap = 3, SkillRange = 25,
    AutoSkill1 = true, AutoSkill2 = true, AutoSkill3 = true, AutoSkill4 = true,
    AutoFarm = false, FarmDummies = true, FarmPlayers = true, FarmLowest = false,
    FarmGap = 0.24, FarmBehind = 3, FarmSkills = true, FarmRange = 400,
    SpeedCFrame = false,

    VoidTrap = false, VoidHold = 4, VoidGrab = 1.2, VoidChar = "auto", TrashLead = 0.12, VoidDelay = 0.35, VoidMargin = 25, VoidReturnDelay = 0.1,
    VoidSkill1 = false, VoidSkill2 = true, VoidSkill3 = false, VoidSkill4 = false,

    TargetDummies = true,

    Xray = false, NoFog = false, ClockOn = false, ClockTime = 14, MaxZoom = false,
    Spin = false, SpinSpeed = 10, AntiVoid = false, NoEffects = false, FaceNearest = false,
    Movesets = false, UltChargeRate = 3, UltChargePerHit = 4,

    AuraStyle = "destruicao", Clones = false, Meteors = false, Rainbow = false,
    SupaTime = 0.8, SupaGap = 0.15, SupaRange = 25, SupaStick = 3.5,

    SukunaM1 = true, SukunaVFX = true,
    WalkId = "rbxassetid://656117400",
    FlyId = "rbxassetid://616006778",
    IdleId = "rbxassetid://616006778",
}

K.PENDING = {}
K.KEEP = {MenuSnow = true, MenuLights = true, CustomCursor = true, LegitHuman = true, LegitFinish = true, LegitSure = true, LegitCam = true,
    DashGate = true, FrontDashGate = true, DirectDash = true, DirectInput = true}
setmetatable(K.CFG, {__newindex = function(t, k, v)
    local p = K.PENDING[k]
    if p ~= nil and type(p) == type(v) then
        K.PENDING[k] = nil
        v = p
    end
    rawset(t, k, v)
end})

K.errLog = {}
local lastErrToast = 0
local errSeen = {}
function K.logError(where, err)
    local e = {t = os.time(), where = tostring(where), err = tostring(err)}
    table.insert(K.errLog, e)
    if #K.errLog > 80 then table.remove(K.errLog, 1) end

    local key = e.where .. "|" .. e.err
    local now = tick()
    if errSeen[key] and now - errSeen[key] < 60 then return end
    errSeen[key] = now
    if now - lastErrToast > 8 then
        lastErrToast = now
        local short = e.err:gsub("^.-:%d+:%s*", ""):sub(1, 70)
        if K.notify then pcall(K.notify, "Erro", e.where .. " -> " .. short, 5) end
    end
end

local debugOn = false
local logBuffer = {}

function K.log(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    local line = table.concat(parts, " ")
    table.insert(logBuffer, line)
    if #logBuffer > 200 then table.remove(logBuffer, 1) end
    print("[Kovyn] " .. line)
end

function K.debugPrint(...)
    if debugOn then K.log("[dbg]", ...) end
end

function K.setDebug(on)
    debugOn = on and true or false
end

K.tr = K.tr or function(s) return s end
function K.getLang() return shared.KovakLang == "en" and "en" or "pt" end
K.trDD = K.trDD or function(p) return p end

function K.noiseNotify(title, text)
    local t, x = tostring(title):lower(), tostring(text):lower()
    if t:find("ult", 1, true) and (t == "ult!" or t == "ult" or t:find("ultimate", 1, true)) then return true end
    if x:find("usou ult", 1, true) or x:find("used ult", 1, true) or x:find("ultimate", 1, true) then return true end
    if (x:find("confira", 1, true) or x:find("check ", 1, true) or t:find("confira", 1, true)) and (x:find("jogador", 1, true) or x:find("player", 1, true) or t:find("player", 1, true) or t:find("jogador", 1, true)) then return true end
    if t == "player" or t == "jogador" or t == "alerta" or t == "aviso" then return true end
    return false
end

function K.notify(title, text, duration)
    duration = duration or 4
    title, text = K.tr(title), K.tr(text)
    if K.noiseNotify(title, text) then return end
    if K.UILib then
        local ok = pcall(function()
            K.UILib:Notify({Title = tostring(title), Content = tostring(text), Duration = duration})
        end)
        if ok then return end
    end
    local ok = pcall(function()
        K.Services.StarterGui:SetCore("SendNotification", {
            Title = tostring(title), Text = tostring(text), Duration = duration,
        })
    end)
    if not ok then K.log(title, text) end
end

function K.clamp(v, lo, hi)
    return math.max(lo, math.min(hi, v))
end

function K.round(v, dec)
    local m = 10 ^ (dec or 0)
    return math.floor(v * m + 0.5) / m
end

function K.lerp(a, b, t)
    return a + (b - a) * t
end

function K.lerpVec(a, b, t)
    return a:Lerp(b, t)
end

function K.distance(a, b)
    return (a - b).Magnitude
end

function K.normalizeSafe(v)
    if v.Magnitude < 1e-6 then return Vector3.zero end
    return v.Unit
end

local fpsValue = 60
local fpsConn = RS.Heartbeat:Connect(function(dt)
    if dt > 0 then fpsValue = fpsValue + ((1 / dt) - fpsValue) * 0.1 end
end)
table.insert(K._conns, fpsConn)

function K.getFPS()
    return fpsValue
end

function K.getPing()
    local ok, v = pcall(function()
        return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(v) == "number" then return v end
    return 0
end

do
    local track = setmetatable({}, {__mode = "k"})
    local conn
    local function step()
        local now, any = os.clock(), false
        for part, e in pairs(track) do
            if now - e.used > 2 or not part.Parent then
                track[part] = nil
            else
                any = true
                local dt = now - e.t
                if dt >= 1 / 40 then
                    local pos = part.Position
                    local move = pos - e.p
                    if move.Magnitude > 60 or dt > 0.5 then
                        e.v = Vector3.zero
                    else
                        e.v = e.v:Lerp(move / dt, 0.55)
                    end
                    e.t, e.p = now, pos
                end
            end
        end
        if not any and conn then conn:Disconnect() conn = nil end
    end
    function K.enemyVelocity(part)
        if not part then return Vector3.zero end
        local now = os.clock()
        local e = track[part]
        if not e then
            e = {t = now, p = part.Position, v = part.AssemblyLinearVelocity, used = now}
            track[part] = e
            if not conn then conn = RS.Heartbeat:Connect(step) end
        end
        e.used = now
        local own = part.AssemblyLinearVelocity
        return e.v.Magnitude > own.Magnitude and e.v or own
    end
    function K.predict(part, extra)
        local v = K.enemyVelocity(part)
        local lead = math.clamp((K.getPing() or 80) / 1000 + 0.09 + (extra or 0), 0.05, 0.45)
        local flat = Vector3.new(v.X, v.Y * 0.35, v.Z) * lead
        if flat.Magnitude > 35 then flat = flat.Unit * 35 end
        return part.Position + flat, v
    end
end

function K.angleBetween(a, b)
    if a.Magnitude < 1e-6 or b.Magnitude < 1e-6 then return 0 end
    return math.deg(math.acos(K.clamp(a.Unit:Dot(b.Unit), -1, 1)))
end

function K.vectorFromAngle(yawDeg, pitchDeg)
    local y, p = math.rad(yawDeg), math.rad(pitchDeg)
    return Vector3.new(math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p))
end

function K.randomVector(mag)
    local v = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1)
    return K.normalizeSafe(v) * (mag or 1)
end

function K.rotateVector(v, axis, deg)
    return CFrame.fromAxisAngle(K.normalizeSafe(axis), math.rad(deg)):VectorToWorldSpace(v)
end

function K.vectorToCFrame(pos, look)
    if look.Magnitude < 1e-6 then return CFrame.new(pos) end
    return CFrame.lookAt(pos, pos + look)
end

function K.cframeToVector(cf)
    return cf.Position, cf.LookVector
end

function K.lookAt(from, to)
    if (to - from).Magnitude < 1e-4 then return CFrame.new(from) end
    return CFrame.lookAt(from, to)
end

function K.noise(x, y, z)
    return math.noise(x or 0, y or 0, z or 0)
end

function K.smoothNoise(t, freq)
    return (math.noise(t * (freq or 1), 0, 0) + 1) / 2
end

function K.clean(s)
    return (tostring(s):gsub("https?://[^%s\"']+", function(u)
        local l = u:lower()
        if l:find("github") or l:find("jsdelivr") then return "[link]" end
    end))
end

function K.httpGet(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and #res > 0 then return res end
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if req then
        local ok2, r = pcall(req, {Url = url, Method = "GET"})
        if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then return r.Body end
    end
    error("falha de rede", 0)
end

function K.getRoot(char)
    if type(char) == "table" then
        if char.root and char.root.Parent then return char.root end
        char = char.char
    end
    char = char or LP.Character
    return char and char:FindFirstChild("HumanoidRootPart") or nil
end

function K.getHRP(plr)
    plr = plr or LP
    return K.getRoot(plr.Character)
end

function K.getHum(char)
    if type(char) == "table" then
        if char.hum and char.hum.Parent then return char.hum end
        char = char.char
    end
    char = char or LP.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function K.isAlive(char)
    local hum = K.getHum(char)
    return hum ~= nil and hum.Health > 0 and K.getRoot(char) ~= nil
end

local function enemyInfo(plr, origin)
    local char = plr.Character
    if not K.isAlive(char) then return nil end
    local root = K.getRoot(char)
    local pos = root.Position
    if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z then return nil end
    return {
        player = plr, char = char, root = root, hum = K.getHum(char),
        dist = (pos - origin).Magnitude,
    }
end

local dummyCache, dummyT, dummyWrap = {}, 0, {}
local function scanDummies()
    if tick() - dummyT < 2 then return dummyCache end
    dummyT = tick()
    local out = {}
    for _, h in ipairs(WS:GetDescendants()) do
        if h:IsA("Humanoid") and h.Health > 0 then
            local m = h.Parent
            if m and m:IsA("Model") and m ~= LP.Character
                and not Players:GetPlayerFromCharacter(m) and m:FindFirstChild("HumanoidRootPart") then
                table.insert(out, m)
            end
        end
    end
    dummyCache = out
    return out
end

local function dummyInfo(model, origin)
    if not K.isAlive(model) then return nil end
    local root = K.getRoot(model)
    if not root then return nil end
    local pseudo = dummyWrap[model]
    if not pseudo then
        pseudo = {Name = model.Name, DisplayName = model.Name, UserId = 0, Character = model, IsDummy = true}
        dummyWrap[model] = pseudo
    end
    return {player = pseudo, char = model, root = root, hum = K.getHum(model), dist = (root.Position - origin).Magnitude, dummy = true}
end

local wlCache, wlCsv = {}, nil
local friendCache = {}
function K.isWhitelisted(plr)
    local csv = K.CFG.WhitelistCsv or ""
    if csv ~= wlCsv then
        wlCsv = csv
        wlCache = {}
        for name in string.gmatch(csv, "[^,;%s]+") do wlCache[string.lower(name)] = true end
    end
    if wlCache[string.lower(plr.Name)] or wlCache[string.lower(plr.DisplayName)] then return true end
    if K.CFG.WhitelistFriends then
        local v = friendCache[plr.UserId]
        if v == nil then
            local ok, r = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
            v = ok and r or false
            friendCache[plr.UserId] = v
        end
        return v
    end
    return false
end

function K.getEnemiesInRange(range, origin)
    local myRoot = K.getRoot()
    if not myRoot then return {} end
    origin = origin or (K.realPosition and K.realPosition()) or myRoot.Position
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and not K.isWhitelisted(plr) then
            local info = enemyInfo(plr, origin)
            if info and info.dist <= (range or math.huge) then table.insert(list, info) end
        end
    end
    if K.CFG.TargetDummies ~= false then
        for _, m in ipairs(scanDummies()) do
            local info = dummyInfo(m, origin)
            if info and info.dist <= (range or math.huge) then table.insert(list, info) end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

function K.closestEnemy(range)
    return K.getEnemiesInRange(range)[1]
end

function K.getLowestHpEnemy(range)
    local best
    for _, e in ipairs(K.getEnemiesInRange(range)) do
        if not best or e.hum.Health < best.hum.Health then best = e end
    end
    return best
end

function K.getHighestHpEnemy(range)
    local best
    for _, e in ipairs(K.getEnemiesInRange(range)) do
        if not best or e.hum.Health > best.hum.Health then best = e end
    end
    return best
end

function K.getFarthestEnemy(range)
    local list = K.getEnemiesInRange(range)
    return list[#list]
end

function K.getEnemiesInDirection(range, minDot)
    local myRoot = K.getRoot()
    if not myRoot then return {} end
    local out = {}
    for _, e in ipairs(K.getEnemiesInRange(range)) do
        local dir = K.normalizeSafe(e.root.Position - myRoot.Position)
        if dir:Dot(myRoot.CFrame.LookVector) >= (minDot or 0.5) then table.insert(out, e) end
    end
    return out
end

K.suppressM1Until = 0
K.seqCancel = false

local DIR_KEYS = {
    fwd = Enum.KeyCode.W, back = Enum.KeyCode.S,
    left = Enum.KeyCode.A, right = Enum.KeyCode.D,
}
local DASH_SLOT = {fwd = "Dash", back = "DashBack", left = "DashLeft", right = "DashRight"}
local warnedSlots = {}

function K.keyDown(kc)
    if not kc then return end
    pcall(VIM.SendKeyEvent, VIM, true, kc, false, game)
end

function K.keyUp(kc)
    if not kc then return end
    pcall(VIM.SendKeyEvent, VIM, false, kc, false, game)
end

function K.key(kc, hold)
    if not kc then return end
    K.keyDown(kc)
    if hold and hold > 0 then task.wait(hold) end
    K.keyUp(kc)
end

local function screenCenter()
    local cam = WS.CurrentCamera
    if cam then return cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2 end
    return 400, 300
end

function K.getDashRemote()
    local char = LP.Character
    local r = char and char:FindFirstChild(K.RECORD_REMOTE)
    if r and r:IsA("RemoteEvent") then return r end
    r = RepStorage:FindFirstChild(K.RECORD_REMOTE, true)
    if r and r:IsA("RemoteEvent") then return r end
    return nil
end

function K.hasSlot(id)
    local s = K.Slots[id]
    return s ~= nil and s.calls ~= nil and #s.calls > 0
end

local function liveInstance(v)
    if v.Parent ~= nil and v:IsDescendantOf(game) then return v end
    local char, bp = LP.Character, LP:FindFirstChildOfClass("Backpack")
    for _, holder in ipairs({char, bp}) do
        if holder then
            local f = holder:FindFirstChild(v.Name)
            if f and f.ClassName == v.ClassName then return f end
        end
    end
    return v
end

local function remapArg(v, depth)
    local tv = typeof(v)
    if tv == "Instance" then return liveInstance(v) end

    if K.aimOverride then
        if tv == "Vector3" then return K.aimOverride end
        if tv == "CFrame" then
            local r = K.getRoot()
            if r then return CFrame.lookAt(r.Position, K.aimOverride) end
        end
    end
    if tv == "table" and depth < 5 then
        local out = {}
        for k, x in pairs(v) do out[k] = remapArg(x, depth + 1) end
        return out
    end
    return v
end

local REACH = {m1 = 14, dash = 38, skill = 48, ult = 70, block = 18}

function K.canReach(kind, least)
    local range = REACH[kind]
    if not range then return true end
    range = math.max(range, least or 0)
    local root = K.getRoot()
    if not root then return false end
    local from = (K.realPosition and K.realPosition()) or (K.ghostPosition and K.ghostPosition()) or root.Position
    for _, e in ipairs(K.getEnemiesInRange(range + 220, from)) do
        local d = e.root.Position - from
        if Vector3.new(d.X, 0, d.Z).Magnitude <= range and math.abs(d.Y) <= 40 then return true end
    end
    return false
end

local function gateWait(kind, payload, fromGame)
    local wait = 0
    if fromGame then K.gameSeen = true end
    if K.ghostGate then
        local ok, d = pcall(K.ghostGate, kind, fromGame, payload)
        if ok and type(d) == "number" then wait = d end
    end
    if K.hitGate then
        local ok, d = pcall(K.hitGate, kind, payload)
        if ok and type(d) == "number" then wait = math.max(wait, d) end
    end
    return wait
end

K.gateWait = gateWait

local function fireArgs(args)
    local r = K.getDashRemote()
    if not r then return false end
    local n = args.n or #args
    local mapped = {}
    for i = 1, n do mapped[i] = remapArg(args[i], 0) end
    local function send()
        local ok, err = pcall(function()
            r:FireServer(table.unpack(mapped, 1, n))
        end)
        if not ok then K.debugPrint("fireArgs", err) end
        return ok
    end
    local kind = (K.ghostGate or K.hitGate) and K.goalKind and K.goalKind(mapped[1])
    local wait = kind and gateWait(kind, mapped[1]) or 0
    if wait > 0 then task.delay(wait, send) return true end
    return send()
end

function K.replay(calls, i0, i1, cancelable)
    i0 = i0 or 1
    i1 = i1 or #calls
    local mul = cancelable and (K.CFG.TechDelayMul or 1) or 1
    local t0, acc = os.clock(), 0
    for i = i0, i1 do
        local c = calls[i]
        if cancelable and K.seqCancel then return false end
        if i > i0 then acc = acc + (c.dt or 0) * mul end
        while os.clock() - t0 < acc do
            if cancelable and K.seqCancel then return false end
            RS.Heartbeat:Wait()
        end
        fireArgs(c.args)
    end
    return true
end

function K.fireSlot(id)
    local s = K.Slots[id]
    if not s or not s.calls or #s.calls == 0 then return false end
    if #s.calls == 1 then return fireArgs(s.calls[1].args) end
    task.spawn(K.replay, s.calls, 1, #s.calls, false)
    return true
end

function K.needSlot(id)
    if warnedSlots[id] then return end
    warnedSlots[id] = true
    K.notify("Calibração", K.tr("Grave \"") .. id .. K.tr("\" na aba Calibração. Sem isso a função só funciona com teclado (PC)."), 7)
end

local function ownComm()
    local char = LP.Character
    local rem = char and char:FindFirstChild("Communicate")
    if rem and rem:IsA("RemoteEvent") then return rem end
end
local function sendAs(kind, rem, payload)
    if kind == "m1" or kind == "skill" then K.lastAttackAt = os.clock() end
    local wait = gateWait(kind, payload)
    if wait > 0 then
        task.delay(wait, function() pcall(function() rem:FireServer(payload) end) end)
        return true
    end
    return (pcall(function() rem:FireServer(payload) end))
end

function K.directM1()
    if K.CFG.DirectInput == false then return false end
    local rem = ownComm()
    if not rem then return false end
    if not sendAs("m1", rem, {Mobile = true, Goal = "LeftClick"}) then return false end
    task.delay(0.05, function() sendAs("m1up", rem, {Mobile = true, Goal = "LeftClickRelease"}) end)
    return true
end
function K.directBlock(on)
    if K.CFG.DirectInput == false then return false end
    local rem = ownComm()
    if not rem then return false end
    return sendAs(on and "block" or "blockup", rem, {Goal = on and "KeyPress" or "KeyRelease", Key = Enum.KeyCode.F})
end

function K.useTool(name)
    local rem = ownComm()
    if not rem then return false end
    local tool = LP.Backpack:FindFirstChild(name) or (LP.Character and LP.Character:FindFirstChild(name))
    if not tool then return false end
    return sendAs("skill", rem, {Tool = tool, Goal = "Console Move"})
end
function K.toolList()
    local out = {}
    for _, t in ipairs(LP.Backpack:GetChildren()) do if t:IsA("Tool") then out[#out + 1] = t.Name end end
    if LP.Character then for _, t in ipairs(LP.Character:GetChildren()) do if t:IsA("Tool") then out[#out + 1] = t.Name end end end
    return out
end
local COUNTER_TOOLS = {"Split Second Counter", "Prey's Peril", "Death Counter"}
function K.m1()
    if tick() < K.suppressM1Until then return end

    if UIS.KeyboardEnabled and K.hasSlot("M1") and K.fireSlot("M1") then return end
    if K.directM1() then return end
    if K.fireSlot("M1") then return end
    if not UIS.KeyboardEnabled then K.needSlot("M1") end
    local x, y = screenCenter()
    pcall(VIM.SendMouseButtonEvent, VIM, x, y, 0, true, game, 0)
    pcall(VIM.SendMouseButtonEvent, VIM, x, y, 0, false, game, 0)
end

local m1Held = false
function K.holdM1(on)
    local x, y = screenCenter()
    if on and not m1Held then
        m1Held = true
        pcall(VIM.SendMouseButtonEvent, VIM, x, y, 0, true, game, 0)
    elseif not on and m1Held then
        m1Held = false
        pcall(VIM.SendMouseButtonEvent, VIM, x, y, 0, false, game, 0)
    end
end

function K.block(on)
    if K.directBlock(on) then return end
    local s = K.Slots.Block
    if s and s.calls and #s.calls > 0 then
        if on then
            fireArgs(s.calls[1].args)
        elseif #s.calls > 1 then
            fireArgs(s.calls[#s.calls].args)
        end
        return
    end
    if not UIS.KeyboardEnabled then K.needSlot("Block") end
    if on then K.keyDown(K.KEYS.Block) else K.keyUp(K.KEYS.Block) end
end

local DIRECT_KEY = {fwd = Enum.KeyCode.W, back = Enum.KeyCode.S, left = Enum.KeyCode.A, right = Enum.KeyCode.D}
function K.directDash(dir)
    if K.CFG.DirectDash == false then return false end
    local char = LP.Character
    local rem = char and char:FindFirstChild("Communicate")
    if not rem or not rem:IsA("RemoteEvent") then return false end
    return sendAs("dash", rem, {Dash = DIRECT_KEY[dir] or Enum.KeyCode.W, Key = Enum.KeyCode.Q, Goal = "KeyPress"})
end

local FRONT_DASH_ANIMS = {["10479335397"] = true, ["13380255751"] = true}
K.frontDashAt = 0
local frontAskedAt = 0
function K.markFrontDash() K.frontDashAt = tick() frontAskedAt = 0 end
function K.frontDashReady()
    if K.CFG.FrontDashGate == false then return true, 0 end
    if workspace:GetAttribute("NoDashCooldown") == true then return true, 0 end
    local rem = (tonumber(K.CFG.FrontDashCD) or 5) - (tick() - K.frontDashAt)
    if rem <= 0 then return true, 0 end
    return false, rem
end
do
    local function hook(c)
        local h = c:WaitForChild("Humanoid", 8)
        if not h then return end
        h.AnimationPlayed:Connect(function(track)
            local a = track.Animation
            local id = a and tostring(a.AnimationId):match("%d+")
            if id and FRONT_DASH_ANIMS[id] then K.markFrontDash() end
        end)
    end
    if LP.Character then task.spawn(hook, LP.Character) end
    LP.CharacterAdded:Connect(function(c) K.frontDashAt = 0 hook(c) end)

    local last = 0
    RS.Heartbeat:Connect(function()
        if frontAskedAt == 0 then return end
        if tick() - frontAskedAt > 0.5 then frontAskedAt = 0 return end
        local r = K.getRoot()
        if not r then return end
        local v = r.AssemblyLinearVelocity
        local sp = Vector3.new(v.X, 0, v.Z).Magnitude
        if sp >= 55 and sp - last > 20 then K.markFrontDash() end
        last = sp
    end)
    function K.askedFrontDash() if K.frontDashReady() then frontAskedAt = tick() end end
end

do
    local gui, pill, readyUntil = nil, nil, 0
    local waiting = false
    local acc = 0
    RS.Heartbeat:Connect(function(dt)
        acc = acc + dt
        if acc < 0.1 then return end
        acc = 0
        if K.CFG.DashHud == false then if gui then gui.Enabled = false end return end
        local ready, rem = K.frontDashReady()
        if ready and waiting then waiting = false readyUntil = tick() + 1 end
        if not ready then waiting = true end
        local show = (not ready) or tick() < readyUntil
        if not show then if gui then gui.Enabled = false end return end
        if not gui or not gui.Parent then
            gui = Instance.new("ScreenGui")
            gui.Name = "KovynDash"
            gui.ResetOnSpawn = false
            pill = Instance.new("TextLabel")
            pill.AnchorPoint = Vector2.new(0.5, 1)
            pill.Position = UDim2.new(0.5, 0, 0.74, 0)
            pill.Size = UDim2.fromOffset(112, 24)
            pill.Font = Enum.Font.GothamBold
            pill.TextSize = 12
            pill.BorderSizePixel = 0
            pill.BackgroundTransparency = 0.15
            pill.TextColor3 = Color3.new(1, 1, 1)
            pill.Parent = gui
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(1, 0)
            c.Parent = pill
            gui.Parent = K.getGuiParent()
        end
        gui.Enabled = true
        pill.BackgroundColor3 = ready and Color3.fromRGB(34, 160, 92) or Color3.fromRGB(150, 40, 52)
        pill.Text = ready and "DASH ✓" or ("DASH " .. string.format("%.1f", rem) .. "s")
    end)
end

local lockToken = 0
function K.lockDash(er, dur, opts)
    opts = opts or {}
    lockToken = lockToken + 1
    local token = lockToken
    local name = "KovynDashLock" .. token
    local t0 = tick()
    local hum = K.getHum()
    local faced = opts.face ~= false
    if faced and hum then hum.AutoRotate = false end
    local conn, camOn
    local function finish()
        if conn then conn:Disconnect() conn = nil end
        if camOn then pcall(function() RS:UnbindFromRenderStep(name) end) camOn = false end
        if faced and hum and hum.Parent then hum.AutoRotate = true end
    end
    local function dirTo()
        local r = K.getRoot()
        if not r or not er or not er.Parent then return nil end
        local d = er.Position + er.AssemblyLinearVelocity * 0.08 - r.Position
        d = Vector3.new(d.X, 0, d.Z)
        if d.Magnitude < 0.4 then return nil, r end
        return d.Unit, r, d.Magnitude
    end
    conn = RS.Heartbeat:Connect(function()
        if token ~= lockToken or tick() - t0 >= dur or not er or not er.Parent then finish() return end
        local dir, r, dist = dirTo()
        if not dir then return end
        local yaw = opts.yaw and math.rad(opts.yaw()) or 0
        if faced then r.CFrame = CFrame.lookAt(r.Position, r.Position + dir) * CFrame.Angles(0, yaw, 0) end
        if dist > 3 then
            for _, m in ipairs(r:GetChildren()) do
                if m:IsA("BodyVelocity") then
                    local v = m.Velocity
                    local mag = Vector3.new(v.X, 0, v.Z).Magnitude
                    if mag > 5 then m.Velocity = dir * mag + Vector3.new(0, v.Y, 0) end
                elseif m:IsA("LinearVelocity") and m.RelativeTo == Enum.ActuatorRelativeTo.World then
                    local v = m.VectorVelocity
                    local mag = Vector3.new(v.X, 0, v.Z).Magnitude
                    if mag > 5 then m.VectorVelocity = dir * mag + Vector3.new(0, v.Y, 0) end
                end
            end
            local v = r.AssemblyLinearVelocity
            local mag = Vector3.new(v.X, 0, v.Z).Magnitude
            if mag > 24 then r.AssemblyLinearVelocity = dir * mag + Vector3.new(0, v.Y, 0) end
        end
    end)
    if opts.cam then
        camOn = true
        RS:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 2, function(dt)
            local cam = workspace.CurrentCamera
            local dir, r = dirTo()
            if not cam or not dir then return end
            local yaw = opts.yaw and math.rad(opts.yaw()) or 0
            local focus = r.Position + Vector3.new(0, 1.5, 0)
            local cf = cam.CFrame
            local dist = math.max((cf.Position - focus).Magnitude, 4)
            local pitch = math.asin(math.clamp(cf.LookVector.Y, -0.9, 0.9))
            local want = math.atan2(-dir.X, -dir.Z) + yaw
            local cur = math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
            local diff = math.atan2(math.sin(want - cur), math.cos(want - cur))
            local y = cur + diff * math.min(1, dt * (opts.camSpeed or 18))
            local rot = CFrame.Angles(0, y, 0) * CFrame.Angles(pitch, 0, 0)
            cam.CFrame = CFrame.new(focus) * rot * CFrame.new(0, 0, dist)
        end)
    end
    return finish
end

function K.dash(dir)
    dir = dir or "fwd"
    local id = DASH_SLOT[dir] or "Dash"
    if dir == "fwd" and K.askedFrontDash then K.askedFrontDash() end
    if K.directDash(dir) then return end
    if K.fireSlot(id) then return end
    if id ~= "Dash" and K.fireSlot("Dash") then return end
    local dk = DIR_KEYS[dir]
    if dk then K.keyDown(dk) end
    K.key(K.KEYS.Dash)
    if dk then task.delay(0.06, function() K.keyUp(dk) end) end
end
K.fireQ = K.dash

function K.counter()
    for _, n in ipairs(COUNTER_TOOLS) do if K.useTool(n) then return end end
    if not K.fireSlot("Counter") then K.needSlot("Counter") end
end

function K.ult()
    if K.fireSlot("Ult") then return end
    K.key(K.KEYS.Ult)
end

function K.toolByHotbar(n)
    local nm
    pcall(function()
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        local slot = pg.Hotbar.Backpack.Hotbar:FindFirstChild(tostring(n))
        nm = slot and slot.Base.ToolName.Text
    end)
    local function find(name)
        return LP.Backpack:FindFirstChild(name) or (LP.Character and LP.Character:FindFirstChild(name))
    end
    local t = nm and nm ~= "" and find(nm)
    if t and t:IsA("Tool") then return t end
    local list = {}
    for _, x in ipairs(LP.Backpack:GetChildren()) do if x:IsA("Tool") then list[#list + 1] = x end end
    if LP.Character then for _, x in ipairs(LP.Character:GetChildren()) do if x:IsA("Tool") then list[#list + 1] = x end end end
    return list[n]
end

function K.skill(n)
    local id = "Skill" .. tostring(n)
    if K.hasSlot(id) and K.fireSlot(id) then return end

    local tool = K.toolByHotbar(n)
    if tool and K.useTool(tool.Name) then return end
    if K.fireSlot(id) then return end
    K.key(K.KEYS[id])
end

function K.jump()
    local hum = K.getHum()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end

function K.techWait(t)
    task.wait((t or 0) * (K.CFG.TechDelayMul or 1))
end

K.CAN_RECORD = (typeof(hookmetamethod) == "function") and (typeof(getnamecallmethod) == "function")

local recState = nil
local hookInstalled = false
local watchOut = false
local skillWired = false

local function copyArg(v, depth)
    if type(v) == "table" then
        if depth > 5 then return nil end
        local out = {}
        for k, x in pairs(v) do
            local tk = type(k)
            if tk == "string" or tk == "number" then out[k] = copyArg(x, depth + 1) end
        end
        return out
    end
    return v
end

local function goalKind(t)
    if type(t) ~= "table" then return nil end
    local g = t.Goal
    if g == "LeftClick" then return "m1" end
    if g == "LeftClickRelease" then return "m1up" end
    if g == "Console Move" then return "skill" end
    if g == "KeyPress" then
        if t.Dash then return "dash" end
        if t.Key == Enum.KeyCode.G then return "ult" end
        return t.Key == Enum.KeyCode.F and "block" or "key"
    end
    if g == "KeyRelease" then return t.Key == Enum.KeyCode.F and "blockup" or "keyup" end
    return nil
end
K.goalKind = goalKind

local gameActions = {}

local function installHook()
    if hookInstalled then return true end
    if not K.CAN_RECORD then return false end
    local old
    local function handler(self, ...)
        local method = getnamecallmethod()
        if K.dashHook and method == "FireServer" and typeof(self) == "Instance"
            and self.Name == K.RECORD_REMOTE and not (checkcaller and checkcaller()) then
            local packed = table.pack(...)
            local okC, kind = pcall(function()
                local copy = {n = packed.n}
                for i = 1, packed.n do copy[i] = copyArg(packed[i], 0) end
                return K.classifyDash and K.classifyDash(copy)
            end)
            if okC and kind then pcall(K.dashHook, kind) end
        end
        if K.actionHook and method == "FireServer" and typeof(self) == "Instance"
            and self.Name == K.RECORD_REMOTE and not (checkcaller and checkcaller()) then
            local packed = table.pack(...)
            local okC, kind = pcall(function()
                local copy = {n = packed.n}
                for i = 1, packed.n do copy[i] = copyArg(packed[i], 0) end
                return K.classifyAction and K.classifyAction(copy)
            end)
            if not okC then kind = nil end
            if kind then
                pcall(K.actionHook, kind)

                local okD, d = false, nil
                if K.actionDelay then okD, d = pcall(K.actionDelay, kind) end
                if okD and type(d) == "number" and d > 0 then
                    task.delay(d, function()
                        pcall(function() self.FireServer(self, table.unpack(packed, 1, packed.n)) end)
                    end)
                    return
                end
            end
        end
        if watchOut and method == "FireServer" and typeof(self) == "Instance"
            and self.Name == K.RECORD_REMOTE and not (checkcaller and checkcaller()) then
            local packed = table.pack(...)
            local copy = {n = packed.n}
            for i = 1, packed.n do copy[i] = copyArg(packed[i], 0) end
            task.defer(function() K.fire("REMOTE_OUT", copy) end)
        end
        local rs = recState
        if rs and method == "FireServer" and typeof(self) == "Instance"
            and not (checkcaller and checkcaller()) then
            local nm = self.Name
            if nm == K.RECORD_REMOTE then
                local packed = table.pack(...)
                local copy = {n = packed.n}
                for i = 1, packed.n do copy[i] = copyArg(packed[i], 0) end
                local now = tick()
                rs.firstAt = rs.firstAt or now
                table.insert(rs.calls, {args = copy, dt = rs.last and math.min(now - rs.last, 2) or 0})
                rs.last = now
            else
                rs.seen[nm] = true
            end
        end
        if method == "FireServer" and (K.ghostGate or K.hitGate or next(gameActions)) and typeof(self) == "Instance"
            and self.Name == K.RECORD_REMOTE and not (checkcaller and checkcaller()) then
            local packed = table.pack(...)
            local kind = goalKind(packed[1])
            if kind then
                local tool = kind == "skill" and packed[1].Tool
                local toolName = tool and tool.Name or nil
                for _, f in pairs(gameActions) do task.defer(f, kind, toolName) end
                local d = gateWait(kind, packed[1], true)
                if d > 0 then
                    local send = self.FireServer
                    task.delay(d, function() pcall(send, self, table.unpack(packed, 1, packed.n)) end)
                    return
                end
            end
        end
        if setnamecallmethod then setnamecallmethod(method) end
        return old(self, ...)
    end
    local fn = handler
    if newcclosure then
        local okW, wrapped = pcall(newcclosure, handler)
        if okW and wrapped then fn = wrapped end
    end
    local ok, res = pcall(hookmetamethod, game, "__namecall", fn)
    if ok and res then
        old = res
        hookInstalled = true
    end
    return hookInstalled
end

local function sameArgs(a, b)
    if not a or not b or a.n ~= b.n then return false end
    for i = 1, a.n do
        local x, y = a[i], b[i]
        local tx = typeof(x)
        if tx ~= typeof(y) then return false end
        if tx == "table" then
            for k, v in pairs(x) do
                local tv = typeof(v)
                if tv ~= "table" and tv ~= "Instance" and tv ~= "Vector3" and tv ~= "CFrame" and y[k] ~= v then
                    return false
                end
            end
        elseif tx ~= "Instance" and tx ~= "Vector3" and tx ~= "CFrame" and x ~= y then
            return false
        end
    end
    return true
end

local function looseValue(x, y, anyNum)
    local tx = typeof(x)
    if tx ~= typeof(y) then return false end
    if tx == "string" or tx == "boolean" or tx == "EnumItem" then return x == y end
    if tx == "Instance" then return x.Name == y.Name end
    if tx == "number" and not anyNum then
        if x == math.floor(x) and y == math.floor(y) then return x == y end
    end
    return true
end
local function looseArgs(a, b, anyNum)
    if not a or not b or a.n ~= b.n then return false end
    for i = 1, a.n do
        local x, y = a[i], b[i]
        if typeof(x) == "table" and typeof(y) == "table" then
            for k, v in pairs(x) do
                local tv = typeof(v)
                if tv == "string" or tv == "boolean" or tv == "EnumItem" or tv == "Instance" or tv == "number" then
                    if not looseValue(v, y[k], anyNum) then return false end
                end
            end
        elseif not looseValue(x, y, anyNum) then
            return false
        end
    end
    return true
end

local function matchSlot(args, ids)
    local function slotArgs(id)
        local slot = K.Slots[type(id) == "table" and id[1] or id]
        return slot and slot.calls and slot.calls[1] and slot.calls[1].args
    end
    for _, id in ipairs(ids) do
        local ra = slotArgs(id)
        if ra and sameArgs(args, ra) then return id end
    end
    for _, id in ipairs(ids) do
        local ra = slotArgs(id)
        if ra and looseArgs(args, ra, false) then return id end
    end
    local found, count = nil, 0
    for _, id in ipairs(ids) do
        local ra = slotArgs(id)
        if ra and looseArgs(args, ra, true) then found = id count = count + 1 end
    end
    if count == 1 then return found end
    return nil
end
K._matchSlot = matchSlot

function K.classifyDash(args)
    local hit = matchSlot(args, {{"DashLeft", "left"}, {"DashRight", "right"}, {"DashBack", "back"}, {"Dash", "front"}})
    return hit and hit[2] or nil
end

function K.classifyAction(args)
    return matchSlot(args, {"Ult", "Skill1", "Skill2", "Skill3", "Skill4", "Counter",
        "DashLeft", "DashRight", "DashBack", "Dash", "M1"})
end

local monLog, monOn = {}, false
local function brief(v, d)
    local t = typeof(v)
    if t == "table" then
        if (d or 0) > 1 then return "{...}" end
        local parts = {}
        for k, x in pairs(v) do
            if k ~= "n" then parts[#parts + 1] = tostring(k) .. "=" .. brief(x, (d or 0) + 1) end
            if #parts >= 8 then break end
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif t == "Instance" then return v.ClassName .. ":" .. v.Name
    elseif t == "number" then return string.format("%.2f", v)
    end
    return tostring(v)
end
local function monHandler(args)
    local id = K.classifyAction(args)
    local parts = {}
    for i = 1, math.min(args.n or 0, 3) do parts[#parts + 1] = brief(args[i], 0) end
    local line = (id and ("OK " .. id) or "NÃO RECONHECIDO") .. " <- " .. table.concat(parts, " | ")
    table.insert(monLog, line)
    if #monLog > 30 then table.remove(monLog, 1) end
end
function K.setActionMonitor(on)
    on = on and true or false
    if on == monOn then return end
    monOn = on
    if on then
        if not K.watchSkills(true) then monOn = false return end
        K.on("REMOTE_OUT", monHandler)
    else
        K.off("REMOTE_OUT", monHandler)
    end
end
function K.actionMonitorText(n)
    n = n or 8
    local out = {}
    for i = math.max(1, #monLog - n + 1), #monLog do out[#out + 1] = monLog[i] end
    return #out > 0 and table.concat(out, "\n") or K.tr("Nada visto ainda. Ligue o monitor e faça M1, dash, skill.")
end

local actionHandlers = {}
local function actionDispatch(id)
    for _, f in pairs(actionHandlers) do pcall(f, id) end
end

function K.setActionHandler(name, fn)
    actionHandlers[name] = fn
    if next(actionHandlers) then
        if not K.actionHook then
            K.actionHook = actionDispatch
            if not installHook() then
                K.actionHook = nil
                return false
            end
        end
    else
        K.actionHook = nil
    end
    return true
end

K.actionBusyUntil = 0
local trackCount, trackAnimConn = 0, nil
function K.actionBusy() return tick() < K.actionBusyUntil end
function K.trackActions(on)
    trackCount = math.max(0, trackCount + (on and 1 or -1))
    if trackCount == 1 and on then
        K.setActionHandler("busy", function(id)
            if id == "M1" then return end
            K.actionBusyUntil = math.max(K.actionBusyUntil, tick() + (K.CFG.ActionPause or 0.55))
        end)

        local function watchChar(char)
            if trackAnimConn then trackAnimConn:Disconnect() trackAnimConn = nil end
            local hum = char and char:WaitForChild("Humanoid", 5)
            local an = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
            if an then
                trackAnimConn = an.AnimationPlayed:Connect(function(tr)
                    local okL, len = pcall(function() return tr.Length end)
                    local okP, looped = pcall(function() return tr.Looped end)
                    if okL and okP and not looped and len >= 0.5 then
                        K.actionBusyUntil = math.max(K.actionBusyUntil, tick() + math.min(len, 1.0) * 0.8)
                    end
                end)
            end
        end
        task.spawn(watchChar, LP.Character)
        K.trackCharConn = LP.CharacterAdded:Connect(function(c) task.spawn(watchChar, c) end)
    elseif trackCount == 0 then
        K.setActionHandler("busy", nil)
        if trackAnimConn then trackAnimConn:Disconnect() trackAnimConn = nil end
        if K.trackCharConn then K.trackCharConn:Disconnect() K.trackCharConn = nil end
    end
end

function K.onGameAction(name, fn)
    gameActions[name] = fn
    if fn then return installHook() end
    return true
end

function K.hookReady()
    return installHook()
end

function K.enableActionHook(fn)
    return K.setActionHandler("legacy", fn)
end

function K._oldEnableActionHook(fn)
    K.actionHook = fn
    if fn then
        if not installHook() then
            K.notify("Power", "Executor sem hookmetamethod: assistentes por ação indisponíveis.", 6)
            K.actionHook = nil
            return false
        end
    end
    return true
end

function K.enableDashHook(fn)
    K.dashHook = fn
    if fn then
        if not installHook() then
            K.notify("Dash Assist", "Executor sem hookmetamethod: não dá para interceptar o dash.", 6)
            K.dashHook = nil
            return false
        end
    end
    return true
end

function K.watchSkills(on)
    watchOut = on and true or false
    if on then
        if not installHook() then
            K.notify("Skills", "Executor sem hookmetamethod: use o botão manual.", 6)
            watchOut = false
            return false
        end
        if not skillWired then
            skillWired = true
            K.on("REMOTE_OUT", function(args)
                local id = matchSlot(args, {"Skill1", "Skill2", "Skill3", "Skill4"})
                if id then K.fire("SKILL_USED", id, tonumber(string.sub(id, 6))) end
            end)
        end
    end
    return true
end

function K.startRecording(seconds, onDone)
    if recState then
        K.notify("Calibração", "Já existe uma gravação em andamento.", 3)
        return false
    end
    if not K.CAN_RECORD then
        K.notify("Calibração", "Seu executor não tem hookmetamethod/getnamecallmethod: não dá para gravar.", 8)
        return false
    end
    if not installHook() then
        K.notify("Calibração", "Falha ao instalar o hook de remotes.", 6)
        return false
    end
    local rs = {calls = {}, last = nil, seen = {}, t0 = tick(), onDone = onDone}
    recState = rs
    task.delay(seconds, function()
        if recState ~= rs then return end
        recState = nil
        if onDone then onDone(rs.calls, rs.seen, rs) end
    end)
    return true
end

function K.cancelRecording()
    recState = nil
end

function K.finishRecording()
    local rs = recState
    if not rs then return false end
    recState = nil
    if rs.onDone then pcall(rs.onDone, rs.calls, rs.seen, rs) end
    return true
end
function K.isRecording() return recState ~= nil end

local function hasSpatial(v, depth)
    local t = typeof(v)
    if t == "Vector3" or t == "CFrame" then return true end
    if t == "table" and depth < 5 then
        for _, x in pairs(v) do
            if hasSpatial(x, depth + 1) then return true end
        end
    end
    return false
end

function K.callsHaveSpatial(calls)
    for _, c in ipairs(calls) do
        if hasSpatial(c.args, 0) then return true end
    end
    return false
end

function K.recordSlot(id, label, hint, seconds)
    local def
    for _, d in ipairs(K.SLOT_DEFS) do
        if d.id == id then def = d break end
    end
    label = label or (def and def.label) or id
    hint = hint or (def and def.hint) or "Faça a ação"
    seconds = seconds or (def and def.seconds) or 6
    local camSamples, camConn
    local isTech = tostring(id):sub(1, 5) == "tech:"
    local started = K.startRecording(seconds, function(calls, seen, rs)
        if camConn then camConn:Disconnect() camConn = nil end
        if #calls == 0 then
            local names = {}
            for nm in pairs(seen) do table.insert(names, nm) end
            local extra = #names > 0 and (" Outros remotes vistos: " .. table.concat(names, ", ") .. ".") or ""
            K.notify("Calibração", K.tr("Nada capturado para ") .. label .. K.tr(". Faça a ação logo depois de tocar em Gravar.") .. extra, 9)
            K.fire("SLOT_RESULT", id, false)
            return
        end
        local slot = {calls = calls}
        if isTech and camSamples and #camSamples > 1 then
            local off = (rs and rs.firstAt and rs.t0) and (rs.firstAt - rs.t0) or 0
            local out = {}
            for _, s in ipairs(camSamples) do
                if s.t - off >= -0.6 then
                    table.insert(out, {t = math.floor((s.t - off) * 1000) / 1000, x = s.x, y = s.y, z = s.z})
                end
            end
            if #out > 1 then slot.cam = out end
        end
        K.Slots[id] = slot
        K.saveConfig()
        local warn = K.callsHaveSpatial(calls) and K.tr(" Atenção: o comando carrega posição/direção gravada.") or ""
        K.notify("Calibração", label .. K.tr(" gravado (") .. #calls .. K.tr(" chamada(s)).") .. warn, 6)
        K.fire("SLOT_CHANGED", id)
    end)
    if started and isTech then
        camSamples = {}
        local t0, acc = tick(), 0
        camConn = RS.Heartbeat:Connect(function(dt)
            acc = acc + dt
            if acc < 0.05 then return end
            acc = 0
            local cam = WS.CurrentCamera
            if cam then
                local l = cam.CFrame.LookVector
                table.insert(camSamples, {t = tick() - t0, x = math.floor(l.X * 1e4) / 1e4, y = math.floor(l.Y * 1e4) / 1e4, z = math.floor(l.Z * 1e4) / 1e4})
            end
        end)
    end
    if started then
        K.notify("Gravando: " .. label, hint .. ". Você tem " .. seconds .. "s. AGORA!", seconds)
    end
    return started
end

function K.playCam(cam, mul)
    if not cam or #cam < 2 then return end
    mul = (mul and mul > 0) and mul or 1
    local name = "KovynCam"
    pcall(function() RS:UnbindFromRenderStep(name) end)
    local start = os.clock()
    local idx = 1
    RS:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
        local c = WS.CurrentCamera
        local t = (os.clock() - start) / mul
        if not c or K.seqCancel or t > cam[#cam].t + 0.1 then
            pcall(function() RS:UnbindFromRenderStep(name) end)
            return
        end
        while idx < #cam - 1 and cam[idx + 1].t < t do idx = idx + 1 end
        local a, b = cam[idx], cam[idx + 1]
        local span = b.t - a.t
        local f = span > 0 and math.clamp((t - a.t) / span, 0, 1) or 0
        local look = Vector3.new(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.z + (b.z - a.z) * f)
        if look.Magnitude < 0.01 then return end
        look = look.Unit
        local focus = c.Focus.Position
        local dist = math.max((c.CFrame.Position - focus).Magnitude, 0.5)
        c.CFrame = CFrame.lookAt(focus - look * dist, focus)
    end)
end

function K.clearSlot(id)
    K.Slots[id] = nil
    K.saveConfig()
    K.fire("SLOT_CHANGED", id)
end

function K.animIdOf(track)
    local ok, id = pcall(function() return track.Animation.AnimationId end)
    if not ok or type(id) ~= "string" then return nil end
    return id:match("%d+")
end

local learnState = nil
local animConn
function K.hookAnimations(char)
    if animConn then animConn:Disconnect() animConn = nil end
    char = char or LP.Character
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then return end
        local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 10)
        if not animator then return end
        animConn = animator.AnimationPlayed:Connect(function(track)
            local id = K.animIdOf(track)
            if not id then return end
            if learnState and not track.Looped then learnState.found[id] = true end
            if K.UPPERCUT_ANIMS[id] then
                K.didUppercut = tick()
                K.fire("UPPERCUT", id)
            end
        end)
    end)
end

function K.initAnimHook()
    table.insert(K._conns, LP.CharacterAdded:Connect(function(c) K.hookAnimations(c) end))
    if LP.Character then K.hookAnimations(LP.Character) end
end

function K.learnAnimations(kind, seconds, onDone)
    if learnState then return false end
    local target = (kind == "uppercut") and K.UPPERCUT_ANIMS or K.ATTACK_ANIMS
    local st = {found = {}}
    learnState = st
    K.notify("Aprendendo animações", "Faça SÓ o ataque agora (" .. seconds .. "s).", seconds)
    task.delay(seconds, function()
        learnState = nil
        local n = 0
        for id in pairs(st.found) do
            if not target[id] then
                target[id] = true
                n = n + 1
            end
        end
        if n > 0 then K.saveConfig() end
        K.notify("Calibração", n .. K.tr(" animação(ões) nova(s) aprendida(s)."), 5)
        K.fire("ANIMS_CHANGED", kind)
        if onDone then onDone(n) end
    end)
    return true
end

function K.clearLearned(kind)
    local target = (kind == "uppercut") and K.UPPERCUT_ANIMS or K.ATTACK_ANIMS
    for id in pairs(target) do target[id] = nil end
    K.saveConfig()
    K.fire("ANIMS_CHANGED", kind)
end

function K.countSet(set)
    local n = 0
    for _ in pairs(set) do n = n + 1 end
    return n
end

K.Waypoints = {}
K.Emotes = {}
K.Builds = {}
K.Macros = K.Macros or {}

local function serValue(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "string" or t == "number" or t == "boolean" then return v end
    if t == "EnumItem" then return {__t = "enum", e = tostring(v.EnumType), n = v.Name} end
    if t == "Vector3" then return {__t = "v3", c = {v.X, v.Y, v.Z}} end
    if t == "Vector2" then return {__t = "v2", c = {v.X, v.Y}} end
    if t == "CFrame" then return {__t = "cf", c = {v:GetComponents()}} end
    if t == "table" and depth < 6 then
        local entries = {}
        for k, x in pairs(v) do
            local tk = type(k)
            if tk == "string" or tk == "number" then
                table.insert(entries, {k = k, v = serValue(x, depth + 1)})
            end
        end
        return {__t = "tbl", e = entries}
    end
    return {__t = "x"}
end

local partialFlag = false

local function deserValue(v)
    if type(v) ~= "table" then return v end
    local t = v.__t
    if t == "enum" then
        local ok, item = pcall(function() return Enum[v.e][v.n] end)
        if ok and item then return item end
        partialFlag = true
        return nil
    elseif t == "v3" then
        return Vector3.new(v.c[1], v.c[2], v.c[3])
    elseif t == "v2" then
        return Vector2.new(v.c[1], v.c[2])
    elseif t == "cf" then
        return CFrame.new(table.unpack(v.c))
    elseif t == "tbl" then
        local out = {}
        for _, ent in ipairs(v.e or {}) do out[ent.k] = deserValue(ent.v) end
        return out
    end
    partialFlag = true
    return nil
end

local function setToList(set)
    local out = {}
    for id in pairs(set) do table.insert(out, id) end
    table.sort(out)
    return out
end

function K.buildConfigData()
    local slots = {}
    for id, s in pairs(K.Slots) do
        local calls = {}
        for _, c in ipairs(s.calls) do
            table.insert(calls, {dt = c.dt or 0, args = serValue(c.args)})
        end
        slots[id] = calls
    end
    local cams = {}
    for id, s in pairs(K.Slots) do
        if s.cam then cams[id] = s.cam end
    end
    local data = {
        Cams = cams, Emotes = K.Emotes or {}, Builds = K.Builds or {}, TechLib = K.TechLib or {},
        Macros = (function()
            local out = {}
            for name, m in pairs(K.Macros or {}) do
                local calls = {}
                for _, c in ipairs(m.calls or {}) do calls[#calls + 1] = {t = c.t, args = serValue(c.args)} end
                out[name] = {calls = calls, path = m.path, events = m.events, dur = m.dur, follow = m.follow}
            end
            return out
        end)(),
        Settings = {}, Waypoints = K.Waypoints, Slots = slots,
        Attack = setToList(K.ATTACK_ANIMS), Uppercut = setToList(K.UPPERCUT_ANIMS),
        Trash = K.TRASH.name or "",
    }
    for k, v in pairs(K.CFG) do
        if type(v) == "number" or type(v) == "string" or (type(v) == "boolean" and K.KEEP[k]) then data.Settings[k] = v end
    end
    return data
end

function K.saveConfig()
    local data = K.buildConfigData()
    local ok, json = pcall(function() return K.Services.HttpService:JSONEncode(data) end)
    if not ok then
        K.log("saveConfig: " .. tostring(json))
        return false
    end
    return (pcall(writefile, K.CONFIG_FILE, json))
end

function K.loadConfig()
    local okF, exists = pcall(isfile, K.CONFIG_FILE)
    if not okF or not exists then return false end
    local okR, raw = pcall(readfile, K.CONFIG_FILE)
    if not okR then return false end
    local okD, data = pcall(function() return K.Services.HttpService:JSONDecode(raw) end)
    if not okD or type(data) ~= "table" then return false end
    return K.applyConfigData(data)
end

function K.applyConfigData(data)
    for k, v in pairs(data.Settings or {}) do
        if type(v) == "string" then v = v:gsub("^Kovak ", "Kovyn ") end
        if type(K.CFG[k]) == type(v) then K.CFG[k] = v
        elseif K.CFG[k] == nil and (type(v) == "number" or type(v) == "string" or (type(v) == "boolean" and K.KEEP[k])) then K.PENDING[k] = v end
    end
    if type(data.Waypoints) == "table" then K.Waypoints = data.Waypoints end
    for id, calls in pairs(data.Slots or {}) do
        partialFlag = false
        local list = {}
        for _, c in ipairs(calls) do
            local args = deserValue(c.args)
            if type(args) == "table" then
                args.n = tonumber(args.n) or #args
                table.insert(list, {args = args, dt = tonumber(c.dt) or 0})
            end
        end
        if #list > 0 then K.Slots[id] = {calls = list, partial = partialFlag} end
    end
    for id, cam in pairs(data.Cams or {}) do
        if K.Slots[id] and type(cam) == "table" then K.Slots[id].cam = cam end
    end
    if type(data.Emotes) == "table" then K.Emotes = data.Emotes end
    if type(data.Builds) == "table" then K.Builds = data.Builds end
    if type(data.TechLib) == "table" then K.TechLib = data.TechLib end
    if type(data.Macros) == "table" then
        K.Macros = {}
        for name, m in pairs(data.Macros) do
            if type(m) == "table" then
                local calls = {}
                for _, c in ipairs(m.calls or {}) do
                    local args = deserValue(c.args)
                    if type(args) == "table" then
                        args.n = tonumber(args.n) or #args
                        calls[#calls + 1] = {t = tonumber(c.t) or 0, args = args}
                    end
                end
                K.Macros[name] = {calls = calls, path = m.path or {}, events = m.events or {}, dur = tonumber(m.dur) or 0, follow = m.follow ~= false}
            end
        end
    end
    for _, id in ipairs(data.Attack or {}) do K.ATTACK_ANIMS[tostring(id)] = true end
    for _, id in ipairs(data.Uppercut or {}) do K.UPPERCUT_ANIMS[tostring(id)] = true end
    if type(data.Trash) == "string" and data.Trash ~= "" then K.TRASH.name = data.Trash end
    return true
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function b64enc(s)
    local out = {}
    for i = 1, #s, 3 do
        local a, b, c = s:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local c1, c2, c3, c4 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
        table.insert(out, B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1)
            .. (b and B64:sub(c3 + 1, c3 + 1) or "=") .. (c and B64:sub(c4 + 1, c4 + 1) or "="))
    end
    return table.concat(out)
end

local function b64dec(s)
    s = s:gsub("[^%w%+/=]", "")
    local out = {}
    for i = 1, #s, 4 do
        local n, pad = 0, 0
        for j = 0, 3 do
            local ch = s:sub(i + j, i + j)
            local v = (ch == "=" or ch == "") and 0 or ((B64:find(ch, 1, true) or 1) - 1)
            if ch == "=" or ch == "" then pad = pad + 1 end
            n = n * 64 + v
        end
        local a, b, c = math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256
        local chunk = string.char(a, b, c)
        table.insert(out, chunk:sub(1, 3 - pad))
    end
    return table.concat(out)
end

function K.exportConfigCode()
    local data = K.buildConfigData()
    local ok, json = pcall(function() return K.Services.HttpService:JSONEncode(data) end)
    if not ok then return nil end
    return "KOVYN1:" .. b64enc(json)
end

function K.importConfigCode(code)
    if type(code) ~= "string" then return false, "código vazio" end
    code = code:gsub("%s+", "")
    if code:sub(1, 7) ~= "KOVYN1:" and code:sub(1, 7) ~= "KOVAK1:" then return false, "código inválido (precisa começar com KOVYN1:)" end
    local okD, data = pcall(function()
        return K.Services.HttpService:JSONDecode(b64dec(code:sub(8)))
    end)
    if not okD or type(data) ~= "table" then return false, "código corrompido" end
    K.applyConfigData(data)
    K.saveConfig()
    return true
end

function K.saveWaypoint(name)
    local root = K.getRoot()
    if not root or type(name) ~= "string" or name == "" then return false end
    local p = root.Position
    K.Waypoints[name] = {x = p.X, y = p.Y, z = p.Z}
    K.saveConfig()
    return true
end

function K.teleportWaypoint(name)
    local w = K.Waypoints[name]
    if not w then return false end
    K.safeTeleport(CFrame.new(w.x, w.y, w.z))
    return true
end

function K.listWaypoints()
    local names = {}
    for n in pairs(K.Waypoints) do table.insert(names, n) end
    table.sort(names)
    return names
end

function K.deleteWaypoint(name)
    if K.Waypoints[name] == nil then return false end
    K.Waypoints[name] = nil
    K.saveConfig()
    return true
end

local voidRefs = 0
local voidOriginal = nil

local function setVoidHeight(v)
    local ok = pcall(function() WS.FallenPartsDestroyHeight = v end)
    if not ok and sethiddenproperty then
        pcall(sethiddenproperty, WS, "FallenPartsDestroyHeight", v)
    end
end

function K.disableVoid()
    if voidRefs == 0 then
        local ok, cur = pcall(function() return WS.FallenPartsDestroyHeight end)
        voidOriginal = ok and cur or nil
    end
    voidRefs = voidRefs + 1
    setVoidHeight(-1e9)
end

function K.enableVoid()
    voidRefs = math.max(0, voidRefs - 1)
    if voidRefs == 0 and voidOriginal ~= nil then
        setVoidHeight(voidOriginal)
        voidOriginal = nil
    end
end

function K.realVoidHeight()
    if voidOriginal ~= nil then return voidOriginal end
    local ok, cur = pcall(function() return WS.FallenPartsDestroyHeight end)
    if ok and type(cur) == "number" and cur > -5000 then return cur end
    return -500
end

function K.safeTeleport(target)
    local root = K.getRoot()
    if not root then return false end
    local cf = target
    if typeof(target) == "Vector3" then cf = CFrame.new(target) end
    if typeof(cf) ~= "CFrame" then return false end
    K.disableVoid()
    root.CFrame = cf
    root.AssemblyLinearVelocity = Vector3.zero
    task.delay(0.3, K.enableVoid)
    return true
end

function K.waitForCharacter(timeout)
    local t0 = tick()
    while tick() - t0 < (timeout or 10) do
        local c = LP.Character
        if c and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChildOfClass("Humanoid") then return c end
        task.wait(0.1)
    end
    return nil
end

local handlers = {}
local lastSeen = {}
local listening = false
local hookedRemotes = {}

function K.on(kind, fn)
    handlers[kind] = handlers[kind] or {}
    table.insert(handlers[kind], fn)
end

function K.off(kind, fn)
    local list = handlers[kind]
    if not list then return end
    for i = #list, 1, -1 do
        if list[i] == fn then table.remove(list, i) end
    end
end

function K.fire(kind, ...)
    local list = handlers[kind]
    if not list then return end
    for _, fn in ipairs({table.unpack(list)}) do
        local ok, err = pcall(fn, ...)
        if not ok then
            K.debugPrint("handler", kind, err)
            if K.logError then K.logError("evento " .. tostring(kind), err) end
        end
    end
end

function K.broadcastMessage(payload)
    if not (payload:sub(1, 5) == "DUEL:" and K.CFG.D_ChatSync == true) then return end
    local msg = "KOVYN_V25:" .. payload .. ":" .. LP.Name
    pcall(function()
        local ev = RepStorage:FindFirstChild("DefaultChatSystemChatEvents")
        local say = ev and ev:FindFirstChild("SayMessageRequest")
        if say then say:FireServer("/e " .. msg, "All") end
    end)
    pcall(function()
        local tcs = K.Services.TextChatService
        if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
            local chans = tcs:FindFirstChild("TextChannels")
            local ch = chans and chans:FindFirstChild("RBXGeneral")
            if ch then ch:SendAsync(msg) end
        end
    end)
end

local MARK_ID = "178130996"
local TIER_PULSES = {FREE = 2, PREMIUM = 3, VIP = 4, ADMIN = 5, EXECUTOR = 6}
local PULSE_TIER = {}
for tier, n in pairs(TIER_PULSES) do PULSE_TIER[n] = tier end
K.HUB_USERS = {}
local pulsing = false

local function pulseOnce()
    if pulsing or not K.KEY_CLASS then return end
    local n = TIER_PULSES[K.KEY_CLASS]
    local h = K.getHum()
    if not n or not h or h.Health <= 0 then return end
    pulsing = true

    local function busy()
        local c = LP.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return true end
        if tick() < (K.actionBusyUntil or 0) then return true end
        if c:GetAttribute("Blocking") or c:FindFirstChild("Freeze") or c:FindFirstChild("Stunned") then return true end
        local okT, tracks = pcall(function() return hum:GetPlayingAnimationTracks() end)
        if okT then
            for _, t in ipairs(tracks) do
                if t.IsPlaying and t.Priority ~= Enum.AnimationPriority.Core and t.Priority ~= Enum.AnimationPriority.Idle
                    and t.Priority ~= Enum.AnimationPriority.Movement then
                    return true
                end
            end
        end
        local r = c:FindFirstChild("HumanoidRootPart")
        if r and r.AssemblyLinearVelocity.Magnitude > 22 then return true end
        return false
    end
    local waited = 0
    while busy() and waited < 25 do task.wait(0.5) waited = waited + 0.5 end
    if busy() then pulsing = false return end
    local track
    local ok = pcall(function()
        local a = Instance.new("Animation")
        a.AnimationId = "rbxassetid://" .. MARK_ID
        local animator = h:FindFirstChildOfClass("Animator") or h
        track = animator:LoadAnimation(a)
        track.Priority = Enum.AnimationPriority.Core
        track.Looped = false
    end)
    if ok and track then
        for _ = 1, n do
            if busy() then break end
            pcall(function() track:Play(0, 0.01, 1) end)
            task.wait(0.14)
            pcall(function() track:Stop(0) end)
            task.wait(0.26)
        end
        pcall(function() track:Destroy() end)
    end
    pulsing = false
end

function K.broadcastTier()
    task.spawn(pulseOnce)
end

function K.isHubUser(plr)
    local name = typeof(plr) == "Instance" and plr.Name or tostring(plr)
    local t = K.HUB_USERS[name]
    return t ~= nil and os.clock() - t < 180
end
function K.hubTierOf(plr)
    local name = typeof(plr) == "Instance" and plr.Name or tostring(plr)
    if K.isHubUser(name) then return K.DETECTED_TIERS[name] or "FREE" end
    return nil
end

local presenceConns = {}
local function watchPresence(plr)
    if plr == LP or presenceConns[plr] then return end
    local list = {}
    presenceConns[plr] = list
    local function hook(char)
        local h = char:WaitForChild("Humanoid", 10)
        if not h then return end
        local animator = h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 5) or h
        local count, token = 0, 0
        table.insert(list, animator.AnimationPlayed:Connect(function(track)
            if K.animIdOf(track) ~= MARK_ID then return end
            count = count + 1
            token = token + 1
            local mine = token
            task.delay(1.1, function()
                if mine ~= token then return end
                local tier = PULSE_TIER[count]
                count = 0
                if tier then
                    K.HUB_USERS[plr.Name] = os.clock()
                    K.DETECTED_TIERS[plr.Name] = tier
                end
            end)
        end))
    end
    table.insert(list, plr.CharacterAdded:Connect(function(c) task.spawn(hook, c) end))
    if plr.Character then task.spawn(hook, plr.Character) end
end
function K.startPresenceListener()
    for _, plr in ipairs(Players:GetPlayers()) do watchPresence(plr) end
    table.insert(K._conns, Players.PlayerAdded:Connect(function(plr)
        watchPresence(plr)
        task.delay(4, K.broadcastTier)
    end))
    table.insert(K._conns, Players.PlayerRemoving:Connect(function(plr)
        local l = presenceConns[plr]
        if l then for _, c in ipairs(l) do pcall(function() c:Disconnect() end) end presenceConns[plr] = nil end
        K.HUB_USERS[plr.Name] = nil
        K.DETECTED_TIERS[plr.Name] = nil
    end))
end

function K.parseMessage(msg)
    if type(msg) ~= "string" then return end
    msg = msg:gsub("^/e%s+", "")
    local kind, data, sender = msg:match("^KOV%u%u_V%d*:(%w+):(.+):([%w_]+)$")
    if not kind or sender == LP.Name then return end
    local now = tick()
    if lastSeen[msg] and now - lastSeen[msg] < 0.1 then return end
    lastSeen[msg] = now
    if kind == "TIER" then
        if K.ClassOrder[data] then K.DETECTED_TIERS[sender] = data end
    elseif kind == "SUKUNA" then
        K.fire("SUKUNA", sender, data)
    elseif kind == "MOVE" then
        K.fire("MOVE", sender, data)
    elseif kind == "AURA" then
        K.fire("AURA", sender, data)
    elseif kind == "DUEL" then
        K.fire("DUEL", sender, data)
    end
end

local function parseArgs(...)
    for _, a in ipairs({...}) do
        if type(a) == "string" then K.parseMessage(a) end
    end
end

local function hookRemote(r)
    if hookedRemotes[r] or not r:IsA("RemoteEvent") then return end
    hookedRemotes[r] = true
    local ok, conn = pcall(function() return r.OnClientEvent:Connect(parseArgs) end)
    if ok then table.insert(K._conns, conn) end
end

local function hookChatted(plr)
    local ok, conn = pcall(function()
        return plr.Chatted:Connect(function(m) K.parseMessage(m) end)
    end)
    if ok then table.insert(K._conns, conn) end
end

function K.startMessageListener()
    if listening then return end
    listening = true

    local function hookDash()
        local r = K.getDashRemote()
        if r then hookRemote(r) end
    end
    hookDash()
    table.insert(K._conns, LP.CharacterAdded:Connect(function()
        task.wait(1)
        hookDash()
    end))

    local n = 0
    for _, d in ipairs(RepStorage:GetDescendants()) do
        n = n + 1
        if n > 400 then break end
        if d:IsA("RemoteEvent") then hookRemote(d) end
    end
    table.insert(K._conns, RepStorage.DescendantAdded:Connect(function(d)
        if d:IsA("RemoteEvent") then hookRemote(d) end
    end))

    for _, plr in ipairs(Players:GetPlayers()) do hookChatted(plr) end
    table.insert(K._conns, Players.PlayerAdded:Connect(function(plr)
        hookChatted(plr)
    end))
    K.startPresenceListener()

    pcall(function()
        local tcs = K.Services.TextChatService
        if tcs.OnIncomingMessage == nil then
            tcs.OnIncomingMessage = function(m)
                if type(m.Text) == "string" and m.Text:find("^KOV%u%u_V%d*:") then
                    local props = Instance.new("TextChatMessageProperties")
                    props.Text = ""
                    return props
                end
            end
        end
        table.insert(K._conns, tcs.MessageReceived:Connect(function(m)
            K.parseMessage(m.Text)
        end))
    end)
end

local tierBroadcastOn = false
function K.startTierBroadcast()
    if tierBroadcastOn then return end
    tierBroadcastOn = true
    task.spawn(function()
        while tierBroadcastOn do
            K.broadcastTier()
            task.wait(45)
        end
    end)
end

local cooldowns = {}

function K.addCooldown(name, seconds)
    cooldowns[name] = tick() + seconds
end

function K.checkCooldown(name)
    return tick() >= (cooldowns[name] or 0)
end

function K.removeCooldown(name)
    cooldowns[name] = nil
end

function K.getCooldownRemaining(name)
    return math.max(0, (cooldowns[name] or 0) - tick())
end

local priorities = {}

function K.setPriority(plr, level)
    priorities[plr.Name] = level
end

function K.getPriority(plr)
    return priorities[plr.Name] or 0
end

function K.getPriorityTarget(range)
    local best
    for _, e in ipairs(K.getEnemiesInRange(range)) do
        if not best or K.getPriority(e.player) > K.getPriority(best.player) then best = e end
    end
    return best
end

function K.predictPosition(root, t)
    return root.Position + root.AssemblyLinearVelocity * (t or 0)
end

function K.raycastFromCamera(dist, ignore)
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore or {LP.Character}
    return WS:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * (dist or 500), params)
end

function K.raycastToTarget(from, to, ignore)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore or {LP.Character}
    return WS:Raycast(from, to - from, params)
end

function K.playSound(id, parent, volume)
    local s = Instance.new("Sound")
    s.SoundId = tostring(id):find("rbxassetid") and tostring(id) or ("rbxassetid://" .. tostring(id))
    s.Volume = volume or 1
    s.Parent = parent or K.Services.SoundService
    s:Play()
    K.Services.Debris:AddItem(s, 10)
    return s
end

function K.createParticle(parent, props)
    local p = Instance.new("ParticleEmitter")
    for k, v in pairs(props or {}) do pcall(function() p[k] = v end) end
    p.Parent = parent
    return p
end

function K.removeParticle(p)
    if p and p.Parent then p:Destroy() end
end

local highlights = setmetatable({}, {__mode = "k"})

function K.createHighlight(char, fill, outline)
    if not char then return nil end
    local h = highlights[char]
    if not h or not h.Parent then
        h = Instance.new("Highlight")
        h.Name = "KovynHighlight"
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = char
        h.Parent = char
        highlights[char] = h
    end
    h.FillColor = fill or Color3.new(1, 1, 1)
    h.OutlineColor = outline or fill or Color3.new(1, 1, 1)
    return h
end

function K.removeHighlight(char)
    local h = highlights[char]
    if h then h:Destroy() end
    highlights[char] = nil
end

local function applyProps(inst, props)
    for k, v in pairs(props or {}) do pcall(function() inst[k] = v end) end
end

function K.createFrame(parent, props)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    applyProps(f, props)
    f.Parent = parent
    return f
end

function K.createLabel(parent, props)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextColor3 = Color3.new(1, 1, 1)
    applyProps(l, props)
    l.Parent = parent
    return l
end

function K.createButton(parent, props)
    local b = Instance.new("TextButton")
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.TextColor3 = Color3.new(1, 1, 1)
    b.AutoButtonColor = true
    applyProps(b, props)
    b.Parent = parent
    return b
end

function K.createImage(parent, props)
    local i = Instance.new("ImageLabel")
    i.BackgroundTransparency = 1
    applyProps(i, props)
    i.Parent = parent
    return i
end

function K.restoreTouchUI()
    pcall(function()
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        local tg = pg and pg:FindFirstChild("TouchGui")
        if tg then tg.Enabled = true end
        local sg = K.Services.StarterGui
        sg:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
        local cam = workspace.CurrentCamera
        if cam and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
    end)
end

function K.getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC = pcall(function() return K.Services.CoreGui.Name end)
    if okC then return K.Services.CoreGui end
    return LP:WaitForChild("PlayerGui")
end

function K.copyText(text)
    local fn = setclipboard or toclipboard or set_clipboard
    if not fn and type(Clipboard) == "table" then fn = Clipboard.set end
    if not fn then return false end
    return (pcall(fn, tostring(text)))
end

local counters = {}
local queues = {}

function K.incrementCounter(name, by)
    counters[name] = (counters[name] or 0) + (by or 1)
    return counters[name]
end

function K.getCounter(name)
    return counters[name] or 0
end

function K.resetCounter(name)
    counters[name] = 0
end

function K.enqueue(name, item)
    queues[name] = queues[name] or {}
    table.insert(queues[name], item)
end

function K.dequeue(name)
    local q = queues[name]
    if not q or #q == 0 then return nil end
    return table.remove(q, 1)
end

function K.queueSize(name)
    return queues[name] and #queues[name] or 0
end

function K.setKey(key)
    if type(key) ~= "string" then return nil end
    key = key:gsub("^%s+", ""):gsub("%s+$", "")
    local class = K.CLASS_KEYS[key]
    if not class then return nil end
    K.KEY_CLASS = class
    pcall(writefile, K.KEY_FILE, key)
    K.applyAccess()
    return K.KEY_CLASS
end

function K.loadKey()
    local okF, exists = pcall(isfile, K.KEY_FILE)
    if okF and exists then
        local okR, raw = pcall(readfile, K.KEY_FILE)
        if okR and type(raw) == "string" then
            raw = raw:gsub("^%s+", ""):gsub("%s+$", "")
            K.KEY_CLASS = K.CLASS_KEYS[raw]
        end
    end
    K.applyAccess()

    if K.KEY_CLASS == "EXECUTOR" then
        local okS, ex = pcall(isfile, K.SIMULATE_FILE)
        if okS and ex then
            local okR, raw = pcall(readfile, K.SIMULATE_FILE)
            raw = okR and type(raw) == "string" and raw:gsub("%s+", "") or ""
            if K.ClassOrder[raw] and raw ~= "EXECUTOR" then K.SIMULATED_CLASS = raw end
        end
    end
end

function K.setStatus(text)
    text = K.tr(tostring(text or ""))
    if K.status == text then return end
    K.status = text
    K.fire("STATUS", text)
end

function K.reportUnset()
    local missing = {}
    for _, d in ipairs(K.SLOT_DEFS) do
        if not K.hasSlot(d.id) then table.insert(missing, d.label) end
    end
    K.log("Não gravados: " .. (#missing > 0 and table.concat(missing, ", ") or "nenhum")
        .. " | ataques aprendidos: " .. K.countSet(K.ATTACK_ANIMS)
        .. " | lixeira: " .. tostring(K.TRASH.name or "não registrada"))
    return missing
end

function K.destroyAll()
    for _, mod in pairs(K.mods) do
        if type(mod) == "table" and type(mod.stopAll) == "function" then pcall(mod.stopAll) end
    end
    if K.UI and K.UI.destroy then pcall(K.UI.destroy) end
    tierBroadcastOn = false
    K.cancelRecording()
    for _, c in ipairs(K._conns) do pcall(function() c:Disconnect() end) end
    K._conns = {}
    K.holdM1(false)
end

if not UIS.KeyboardEnabled then

    K.log("Teclado não detectado (mobile?): input virtual pode não chegar ao jogo.")
end

K.loadKey()
local CFG = K.CFG
K.M1_ANIMS = {
    ["10469493270"] = true, ["10469630950"] = true, ["10469639222"] = true, ["10469643643"] = true,
    ["13532562418"] = true, ["13532600125"] = true, ["13532604085"] = true, ["13294471966"] = true,
    ["13295919399"] = true,
}

local speedHold, speedConn = {}, nil

function K.wantedSpeed()
    local best
    for _, v in pairs(speedHold) do
        local n = v
        if type(v) == "function" then n = v() end
        if n and (not best or n > best) then best = n end
    end
    return best
end

local function speedStep(dt)
    local want = K.wantedSpeed()
    local h, root = K.getHum(), K.getRoot()
    if not want or not h or not root or h.Health <= 0 then return end
    local cframeMode = CFG.SpeedCFrame and speedHold.speed ~= nil and speedHold.stun == nil
    local md = h.MoveDirection
    if cframeMode then
        if h.WalkSpeed < 16 then h.WalkSpeed = 16 end
        if md.Magnitude > 0.1 and not root.Anchored then
            root.CFrame = root.CFrame + md.Unit * math.max(want - 16, 0) * dt
        end
        return
    end
    if h.WalkSpeed ~= want then h.WalkSpeed = want end
    if CFG.Fly or md.Magnitude <= 0.1 or root.Anchored then return end
    local v = root.AssemblyLinearVelocity
    local moving = Vector3.new(v.X, 0, v.Z).Magnitude
    if moving >= want * 0.6 then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    if WS:Raycast(root.Position, md.Unit * 2.5, params) then return end
    root.CFrame = root.CFrame + md.Unit * (want - moving) * dt
end

function K.loopSpeed(tag, value)
    local had = speedHold[tag] ~= nil
    speedHold[tag] = value
    if next(speedHold) then
        if not speedConn then speedConn = game:GetService("RunService").Heartbeat:Connect(speedStep) end
    else
        if speedConn then speedConn:Disconnect() speedConn = nil end
        local h = K.getHum()
        if had and h then h.WalkSpeed = 16 end
    end
end

local function stunSpeed() return CFG.U_NoStunSpeed or 31 end

local guards, guardConn = {}, nil
local function guardStep()
    local c = LP.Character
    local h, root = K.getHum(), K.getRoot()
    if not c or not h or h.Health <= 0 then return end
    local marked = c:FindFirstChild("Freeze") or c:FindFirstChild("Stunned") or c:FindFirstChild("ComboStun")
    if h.PlatformStand and not CFG.U_SpinBot and not CFG.Fly and not K.holdPose and not K.seated and not K.playingDead then h.PlatformStand = false end
    local st = h:GetState()
    if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
        h:ChangeState(Enum.HumanoidStateType.Running)
    end
    if marked and root and root.Anchored then root.Anchored = false end
    if c:GetAttribute("Stun") then c:SetAttribute("Stun", 0) end
end

function K.stunGuard(tag, on)
    guards[tag] = on and true or nil
    if next(guards) then
        K.loopSpeed("stun", stunSpeed)
        if not guardConn then guardConn = game:GetService("RunService").Heartbeat:Connect(guardStep) end
    else
        K.loopSpeed("stun", nil)
        if guardConn then guardConn:Disconnect() guardConn = nil end
    end
end

function K.keepTarget(current, range)
    if current and current.char.Parent and current.hum.Health > 0 and current.root.Parent then
        local root = K.getRoot()
        if root and (current.root.Position - root.Position).Magnitude <= (range or 60) * 1.5 then return current end
    end
    return K.closestEnemy(range)
end

function K.lyingCF(pos, look)
    return CFrame.new(pos) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0) * CFrame.Angles(math.rad(90), 0, 0)
end

K.loadConfig()
if (CFG.Rev or 0) < 2 then
    CFG.Rev = 2
    CFG.UnderEnemyDepth = 5
    CFG.SpeedCFrame = false
end
K.initAnimHook()
K.startMessageListener()
K.startTierBroadcast()
shared.Kovak = K
return K
