--[[
    ╔══════════════════════════════════════════╗
    ║      Universal Animation Changer         ║
    ║      FE Compatible • LocalScript         ║
    ║      RightCtrl → Toggle UI               ║
    ╚══════════════════════════════════════════╝

    Kullanım:
      • Script'i executor ile çalıştır
      • Sağ Ctrl ile paneli aç/kapat
      • Anims tabından her animasyonu ayrı ayarla
      • Emotes tabından emote oyna
      • Config tabından speed/jump/toggle ayarla
--]]

-- ══════════════════════════════════════════════════════════════
-- SERVICES
-- ══════════════════════════════════════════════════════════════

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local UserInputService= game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")

local LP  = Players.LocalPlayer
local Char= LP.Character or LP.CharacterAdded:Wait()

-- ══════════════════════════════════════════════════════════════
-- DEFAULT ANIMATION IDS
-- ══════════════════════════════════════════════════════════════

local DefaultAnims = {
    Idle      = { id = "507766388",  icon = "🧍", label = "Idle"       },
    Walk      = { id = "507777826",  icon = "🚶", label = "Walk"       },
    Run       = { id = "507767714",  icon = "🏃", label = "Run"        },
    Jump      = { id = "507765000",  icon = "⬆️",  label = "Jump"       },
    Fall      = { id = "507767916",  icon = "⬇️",  label = "Fall"       },
    Swim      = { id = "507784897",  icon = "🏊", label = "Swim"       },
    SwimIdle  = { id = "507785072",  icon = "🫧", label = "Swim Idle"  },
    Climb     = { id = "507765644",  icon = "🧗", label = "Climb"      },
    Sit       = { id = "2506281703", icon = "🪑", label = "Sit"        },
    Death     = { id = "507776361",  icon = "💀", label = "Death"      },
    ToolNone  = { id = "507768375",  icon = "🔧", label = "Tool"       },
}

-- Animate script'teki path haritası
local AnimatePaths = {
    Idle     = { folder = "idle",     anims = {"Animation1", "Animation2"} },
    Walk     = { folder = "walk",     anims = {"WalkAnim"}                 },
    Run      = { folder = "run",      anims = {"RunAnim"}                  },
    Jump     = { folder = "jump",     anims = {"JumpAnim"}                 },
    Fall     = { folder = "fall",     anims = {"FallAnim"}                 },
    Swim     = { folder = "swim",     anims = {"SwimAnim"}                 },
    SwimIdle = { folder = "swimidle", anims = {"SwimIdleAnim"}             },
    Climb    = { folder = "climb",    anims = {"ClimbAnim"}                },
    Sit      = { folder = "sit",      anims = {"SitAnim"}                  },
    Death    = { folder = "death",    anims = {"DeathAnim1", "DeathAnim2"} },
    ToolNone = { folder = "toolnone", anims = {"ToolNoneAnim"}             },
}

-- Kullanıcının seçtiği ID'ler (başlangıçta default)
local CurrentAnims = {}
for k, v in pairs(DefaultAnims) do
    CurrentAnims[k] = v.id
end

-- ══════════════════════════════════════════════════════════════
-- EMOTES DATABASE
-- ══════════════════════════════════════════════════════════════

local Emotes = {
    { name = "Dance",        id = "507771019",  icon = "🕺" },
    { name = "Dance 2",      id = "507776043",  icon = "💃" },
    { name = "Dance 3",      id = "507777268",  icon = "🎵" },
    { name = "Wave",         id = "507770239",  icon = "👋" },
    { name = "Point",        id = "507770453",  icon = "👉" },
    { name = "Cheer",        id = "507770677",  icon = "🎉" },
    { name = "Laugh",        id = "507770818",  icon = "😂" },
    { name = "Shrug",        id = "3544773591", icon = "🤷" },
    { name = "Salute",       id = "3360689775", icon = "🫡" },
    { name = "Agree",        id = "4474547488", icon = "👍" },
    { name = "Disagree",     id = "4474549046", icon = "👎" },
    { name = "Hello",        id = "3576968026", icon = "😊" },
    { name = "Breakdance",   id = "182435998",  icon = "💫" },
    { name = "Air Guitar",   id = "182491223",  icon = "🎸" },
    { name = "Zombie Walk",  id = "616010382",  icon = "🧟" },
    { name = "Ninja Run",    id = "616163682",  icon = "🥷" },
    { name = "Robot",        id = "616041989",  icon = "🤖" },
    { name = "Superhero",    id = "616072947",  icon = "🦸" },
    { name = "Astronaut",    id = "616091451",  icon = "🧑‍🚀" },
    { name = "Werewolf",     id = "616098312",  icon = "🐺" },
    { name = "Mage",         id = "616161997",  icon = "🧙" },
    { name = "Knight",       id = "616186188",  icon = "⚔️" },
    { name = "Pirate",       id = "616197942",  icon = "🏴‍☠️" },
    { name = "Princess",     id = "616187554",  icon = "👸" },
    { name = "Stylish Idle", id = "616000283",  icon = "😎" },
    { name = "Snowflake",    id = "613596576",  icon = "❄️" },
    { name = "Tilt",         id = "3360692915", icon = "😏" },
    { name = "Stadium",      id = "3360686498", icon = "🏟️" },
    { name = "Swim Emote",   id = "182491952",  icon = "🏊" },
    { name = "Jailbreak",    id = "1018553897", icon = "🚔" },
    { name = "Rthro Idle",   id = "2510235063", icon = "🧍" },
    { name = "Float",        id = "2510258419", icon = "🌊" },
    { name = "Bow",          id = "507768375",  icon = "🙇" },
    { name = "Clap",         id = "507770238",  icon = "👏" },
    { name = "Spin",         id = "507770908",  icon = "🌀" },
}

-- ══════════════════════════════════════════════════════════════
-- ANIMATION ENGINE
-- ══════════════════════════════════════════════════════════════

local CurrentEmoteTrack = nil

local function GetAnimator()
    local char = LP.Character
    if not char then return nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil, nil end
    local anim = hum:FindFirstChildOfClass("Animator")
    return hum, anim
end

local function ApplyAnimation(animType, animId)
    local char = LP.Character
    if not char then return false end

    local hum, animator = GetAnimator()
    if not hum or not animator then return false end

    local animate = char:FindFirstChild("Animate")
    if not animate then return false end

    local pathData = AnimatePaths[animType]
    if not pathData then return false end

    -- Animate scriptindeki animasyonu güncelle
    local folder = animate:FindFirstChild(pathData.folder)
    if folder then
        for _, animName in ipairs(pathData.anims) do
            local animObj = folder:FindFirstChild(animName)
            if animObj and animObj:IsA("Animation") then
                animObj.AnimationId = "rbxassetid://" .. animId
            end
        end
    end

    -- Çalan track'leri durdur (yeniden yüklensin)
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local tid = track.Animation.AnimationId:match("%d+")
        if tid == CurrentAnims[animType] or tid == DefaultAnims[animType].id then
            track:Stop(0)
        end
    end

    -- Humanoid state yenile
    local state = hum:GetState()
    hum:ChangeState(Enum.HumanoidStateType.None)
    task.wait(0.05)
    hum:ChangeState(state)

    CurrentAnims[animType] = animId
    return true
end

local function PlayEmote(animId)
    local hum, animator = GetAnimator()
    if not animator then return end

    if CurrentEmoteTrack then
        CurrentEmoteTrack:Stop(0.2)
        CurrentEmoteTrack = nil
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. animId
    local track = animator:LoadAnimation(anim)
    track.Priority = Enum.AnimationPriority.Action4
    track:Play(0.15)
    CurrentEmoteTrack = track
end

local function StopEmote()
    if CurrentEmoteTrack then
        CurrentEmoteTrack:Stop(0.25)
        CurrentEmoteTrack = nil
    end
end

local function ResetAllAnimations()
    for animType, data in pairs(DefaultAnims) do
        ApplyAnimation(animType, data.id)
    end
end

-- ══════════════════════════════════════════════════════════════
-- UI HELPERS
-- ══════════════════════════════════════════════════════════════

local C = {
    BG       = Color3.fromRGB(10,  10,  14 ),
    Surface  = Color3.fromRGB(16,  16,  22 ),
    Panel    = Color3.fromRGB(20,  20,  28 ),
    Card     = Color3.fromRGB(26,  26,  36 ),
    Accent   = Color3.fromRGB(99,  102, 241),
    AccentHi = Color3.fromRGB(122, 125, 255),
    AccentDm = Color3.fromRGB(45,  46,  110),
    Success  = Color3.fromRGB(34,  197, 94 ),
    Danger   = Color3.fromRGB(239, 68,  68 ),
    Warn     = Color3.fromRGB(251, 191, 36 ),
    T1       = Color3.fromRGB(240, 240, 255),
    T2       = Color3.fromRGB(150, 150, 175),
    T3       = Color3.fromRGB(80,  80,  105),
    Border   = Color3.fromRGB(38,  38,  52 ),
    InputBg  = Color3.fromRGB(13,  13,  20 ),
}

local F = {
    Bold   = Enum.Font.GothamBold,
    Semi   = Enum.Font.GothamSemibold,
    Reg    = Enum.Font.Gotham,
    Mono   = Enum.Font.Code,
}

local function New(cls, props)
    local o = Instance.new(cls)
    for k, v in pairs(props) do
        if k ~= "Parent" then o[k] = v end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

local function Tween(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    ):Play()
end

local function Corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
    return c
end

local function Stroke(p, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col or C.Border
    s.Thickness = th or 1
    s.Parent = p
    return s
end

local function Pad(p, top, bot, left, right)
    local u = Instance.new("UIPadding")
    u.PaddingTop    = UDim.new(0, top   or 8)
    u.PaddingBottom = UDim.new(0, bot   or 8)
    u.PaddingLeft   = UDim.new(0, left  or 8)
    u.PaddingRight  = UDim.new(0, right or 8)
    u.Parent = p
end

local function List(p, gap, dir)
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, gap or 6)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.FillDirection = dir or Enum.FillDirection.Vertical
    l.Parent = p
    return l
end

-- ══════════════════════════════════════════════════════════════
-- SCREEN GUI
-- ══════════════════════════════════════════════════════════════

local gui = New("ScreenGui", {
    Name             = "UAC_GUI",
    ResetOnSpawn     = false,
    ZIndexBehavior   = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset   = true,
    Parent           = (RunService:IsStudio() and LP.PlayerGui)
                       or game:GetService("CoreGui"),
})

-- ──────────────────── MAIN WINDOW ────────────────────────────

local Main = New("Frame", {
    Name             = "Main",
    Size             = UDim2.new(0, 470, 0, 570),
    Position         = UDim2.new(0.5, -235, 0.5, -285),
    BackgroundColor3 = C.BG,
    BorderSizePixel  = 0,
    Parent           = gui,
})
Corner(Main, 14)
Stroke(Main, C.Border, 1)

-- Soft glow shadow
New("ImageLabel", {
    Size             = UDim2.new(1, 60, 1, 60),
    Position         = UDim2.new(0, -30, 0, -30),
    BackgroundTransparency = 1,
    Image            = "rbxassetid://5028857084",
    ImageColor3      = Color3.fromRGB(0, 0, 0),
    ImageTransparency= 0.55,
    ZIndex           = -1,
    Parent           = Main,
})

-- ──────────────────── TITLE BAR ──────────────────────────────

local TBar = New("Frame", {
    Size             = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = C.Surface,
    BorderSizePixel  = 0,
    Parent           = Main,
})
Corner(TBar, 14)
-- Fix bottom round
New("Frame", {
    Size             = UDim2.new(1, 0, 0, 14),
    Position         = UDim2.new(0, 0, 1, -14),
    BackgroundColor3 = C.Surface,
    BorderSizePixel  = 0,
    Parent           = TBar,
})

-- Logo
local LogoBg = New("Frame", {
    Size             = UDim2.new(0, 30, 0, 30),
    Position         = UDim2.new(0, 11, 0.5, -15),
    BackgroundColor3 = C.Accent,
    BorderSizePixel  = 0,
    Parent           = TBar,
})
Corner(LogoBg, 8)
New("TextLabel", {
    Size             = UDim2.new(1,0,1,0),
    BackgroundTransparency = 1,
    Text             = "✦",
    TextColor3       = C.T1,
    TextSize         = 15,
    Font             = F.Bold,
    Parent           = LogoBg,
})

-- Title
New("TextLabel", {
    Size             = UDim2.new(0, 160, 0, 20),
    Position         = UDim2.new(0, 50, 0, 8),
    BackgroundTransparency = 1,
    Text             = "AnimChanger",
    TextColor3       = C.T1,
    TextSize         = 15,
    Font             = F.Bold,
    TextXAlignment   = Enum.TextXAlignment.Left,
    Parent           = TBar,
})
New("TextLabel", {
    Size             = UDim2.new(0, 160, 0, 14),
    Position         = UDim2.new(0, 50, 0, 27),
    BackgroundTransparency = 1,
    Text             = "Universal  •  FE  •  RCtrl Toggle",
    TextColor3       = C.T3,
    TextSize         = 10,
    Font             = F.Reg,
    TextXAlignment   = Enum.TextXAlignment.Left,
    Parent           = TBar,
})

-- Window buttons
local function WinBtn(xOff, col, lbl)
    local b = New("TextButton", {
        Size             = UDim2.new(0, 26, 0, 26),
        Position         = UDim2.new(1, xOff, 0.5, -13),
        BackgroundColor3 = col,
        Text             = lbl,
        TextColor3       = C.T1,
        TextSize         = 11,
        Font             = F.Semi,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Parent           = TBar,
    })
    Corner(b, 7)
    b.MouseEnter:Connect(function() Tween(b, {BackgroundTransparency = 0.3}, 0.1) end)
    b.MouseLeave:Connect(function() Tween(b, {BackgroundTransparency = 0}, 0.1) end)
    return b
end

local BtnClose = WinBtn(-12,  C.Danger,  "✕")
local BtnMin   = WinBtn(-44,  C.Warn,    "—")

-- ──────────────────── TAB BAR ────────────────────────────────

local TabBar = New("Frame", {
    Size             = UDim2.new(1, -20, 0, 34),
    Position         = UDim2.new(0, 10, 0, 54),
    BackgroundColor3 = C.Surface,
    BorderSizePixel  = 0,
    Parent           = Main,
})
Corner(TabBar, 10)
Pad(TabBar, 4, 4, 4, 4)
List(TabBar, 4, Enum.FillDirection.Horizontal)

-- ──────────────────── CONTENT AREA ───────────────────────────

local ContentArea = New("Frame", {
    Size             = UDim2.new(1, -20, 1, -100),
    Position         = UDim2.new(0, 10, 0, 94),
    BackgroundColor3 = C.Surface,
    BorderSizePixel  = 0,
    ClipsDescendants = true,
    Parent           = Main,
})
Corner(ContentArea, 12)

-- ══════════════════════════════════════════════════════════════
-- TAB SYSTEM
-- ══════════════════════════════════════════════════════════════

local TabList    = {}
local ActiveTab  = nil
local TAB_COUNT  = 3  -- Anims, Emotes, Config

local function MakeTab(icon, label)
    local btnW = math.floor((TabBar.AbsoluteSize.X - 16 - 4*(TAB_COUNT-1)) / TAB_COUNT)

    local btn = New("TextButton", {
        Size             = UDim2.new(0, btnW, 1, 0),
        BackgroundColor3 = C.Panel,
        Text             = icon.." "..label,
        TextColor3       = C.T3,
        TextSize         = 12,
        Font             = F.Semi,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Parent           = TabBar,
    })
    Corner(btn, 7)

    local scroll = New("ScrollingFrame", {
        Size                  = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency= 1,
        BorderSizePixel       = 0,
        ScrollBarThickness    = 3,
        ScrollBarImageColor3  = C.Accent,
        CanvasSize            = UDim2.new(0,0,0,0),
        AutomaticCanvasSize   = Enum.AutomaticSize.Y,
        Visible               = false,
        Parent                = ContentArea,
    })
    Pad(scroll, 10, 12, 10, 10)
    List(scroll, 8)

    local tab = { btn = btn, scroll = scroll, name = label }

    btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(TabList) do
            Tween(t.btn, { BackgroundColor3 = C.Panel, TextColor3 = C.T3 }, 0.15)
            t.scroll.Visible = false
        end
        Tween(btn, { BackgroundColor3 = C.Accent, TextColor3 = C.T1 }, 0.15)
        scroll.Visible = true
        ActiveTab = tab
    end)

    btn.MouseEnter:Connect(function()
        if ActiveTab ~= tab then Tween(btn, {BackgroundColor3 = C.Card, TextColor3 = C.T2}, 0.1) end
    end)
    btn.MouseLeave:Connect(function()
        if ActiveTab ~= tab then Tween(btn, {BackgroundColor3 = C.Panel, TextColor3 = C.T3}, 0.1) end
    end)

    table.insert(TabList, tab)
    return tab
end

-- ══════════════════════════════════════════════════════════════
-- COMPONENT BUILDERS
-- ══════════════════════════════════════════════════════════════

local function SectionLabel(parent, text, order)
    local f = New("Frame", {
        Size             = UDim2.new(1,0,0,18),
        BackgroundTransparency = 1,
        LayoutOrder      = order or 0,
        Parent           = parent,
    })
    New("TextLabel", {
        Size             = UDim2.new(1,0,1,0),
        BackgroundTransparency = 1,
        Text             = ("  "..text):upper(),
        TextColor3       = C.T3,
        TextSize         = 9,
        Font             = F.Semi,
        TextXAlignment   = Enum.TextXAlignment.Left,
        LetterSpacingOffset = 3,
        Parent           = f,
    })
    -- separator line
    New("Frame", {
        Size             = UDim2.new(1,-8,0,1),
        Position         = UDim2.new(0,4,1,-1),
        BackgroundColor3 = C.Border,
        BorderSizePixel  = 0,
        Parent           = f,
    })
    return f
end

-- ─────── ANIM CARD ──────────────────────────────────────────

local AnimCardRefs = {}  -- to update label after apply

local function AnimCard(parent, animType, order)
    local data = DefaultAnims[animType]

    local card = New("Frame", {
        Name             = animType.."Card",
        Size             = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = C.Card,
        BorderSizePixel  = 0,
        LayoutOrder      = order,
        Parent           = parent,
    })
    Corner(card, 10)
    Stroke(card, C.Border, 1)

    -- Icon bg
    local iconBg = New("Frame", {
        Size             = UDim2.new(0, 38, 0, 38),
        Position         = UDim2.new(0, 10, 0.5, -19),
        BackgroundColor3 = C.AccentDm,
        BorderSizePixel  = 0,
        Parent           = card,
    })
    Corner(iconBg, 9)
    New("TextLabel", {
        Size             = UDim2.new(1,0,1,0),
        BackgroundTransparency = 1,
        Text             = data.icon,
        TextSize         = 19,
        Font             = F.Reg,
        Parent           = iconBg,
    })

    -- Name label
    New("TextLabel", {
        Size             = UDim2.new(0, 120, 0, 17),
        Position         = UDim2.new(0, 57, 0, 8),
        BackgroundTransparency = 1,
        Text             = data.label,
        TextColor3       = C.T1,
        TextSize         = 13,
        Font             = F.Semi,
        TextXAlignment   = Enum.TextXAlignment.Left,
        Parent           = card,
    })

    -- Current ID
    local curIdLabel = New("TextLabel", {
        Size             = UDim2.new(0, 200, 0, 13),
        Position         = UDim2.new(0, 57, 0, 27),
        BackgroundTransparency = 1,
        Text             = "rbxassetid://"..data.id,
        TextColor3       = C.T3,
        TextSize         = 9,
        Font             = F.Mono,
        TextXAlignment   = Enum.TextXAlignment.Left,
        Parent           = card,
    })

    -- Input row
    local inputBg = New("Frame", {
        Size             = UDim2.new(1, -110, 0, 22),
        Position         = UDim2.new(0, 57, 1, -30),
        BackgroundColor3 = C.InputBg,
        BorderSizePixel  = 0,
        Parent           = card,
    })
    Corner(inputBg, 6)
    local inputStroke = Stroke(inputBg, C.Border, 1)

    local inputBox = New("TextBox", {
        Size             = UDim2.new(1, -8, 1, 0),
        Position         = UDim2.new(0, 4, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText  = "ID gir...",
        PlaceholderColor3= C.T3,
        Text             = "",
        TextColor3       = C.T1,
        TextSize         = 10,
        Font             = F.Mono,
        TextXAlignment   = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent           = inputBg,
    })

    -- Apply btn
    local applyBtn = New("TextButton", {
        Size             = UDim2.new(0, 46, 0, 22),
        Position         = UDim2.new(1, -100, 1, -30),
        BackgroundColor3 = C.Accent,
        Text             = "Apply",
        TextColor3       = C.T1,
        TextSize         = 10,
        Font             = F.Semi,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Parent           = card,
    })
    Corner(applyBtn, 6)

    -- Reset btn
    local resetBtn = New("TextButton", {
        Size             = UDim2.new(0, 22, 0, 22),
        Position         = UDim2.new(1, -50, 1, -30),
        BackgroundColor3 = C.Panel,
        Text             = "↺",
        TextColor3       = C.T2,
        TextSize         = 13,
        Font             = F.Semi,
        BorderSizePixel  = 0,
        AutoButtonColor  = false,
        Parent           = card,
    })
    Corner(resetBtn, 6)

    -- Status bar (left edge)
    local statusBar = New("Frame", {
        Size             = UDim2.new(0, 3, 0, 30),
        Position         = UDim2.new(0, 0, 0.5, -15),
        BackgroundColor3 = C.AccentDm,
        BorderSizePixel  = 0,
        Parent           = card,
    })
    Corner(statusBar, 2)

    -- Interactions
    inputBox.Focused:Connect(function()
        inputStroke.Color = C.Accent
        Tween(inputBg, {BackgroundColor3 = Color3.fromRGB(18,18,28)}, 0.12)
    end)
    inputBox.FocusLost:Connect(function()
        inputStroke.Color = C.Border
        Tween(inputBg, {BackgroundColor3 = C.InputBg}, 0.12)
    end)

    applyBtn.MouseEnter:Connect(function() Tween(applyBtn, {BackgroundColor3 = C.AccentHi}, 0.1) end)
    applyBtn.MouseLeave:Connect(function() Tween(applyBtn, {BackgroundColor3 = C.Accent}, 0.1) end)

    local function flashCard(success)
        local col = success and Color3.fromRGB(18,38,22) or Color3.fromRGB(40,18,18)
        local barCol = success and C.Success or C.Danger
        Tween(card, {BackgroundColor3 = col}, 0.12)
        Tween(statusBar, {BackgroundColor3 = barCol}, 0.12)
        task.delay(0.45, function()
            Tween(card, {BackgroundColor3 = C.Card}, 0.3)
            Tween(statusBar, {BackgroundColor3 = C.AccentDm}, 0.3)
        end)
    end

    applyBtn.MouseButton1Click:Connect(function()
        local raw = inputBox.Text
        local id  = raw:match("(%d+)")
        if id and #id >= 5 then
            local ok = ApplyAnimation(animType, id)
            if ok then
                curIdLabel.Text = "rbxassetid://"..id
                inputBox.Text   = ""
                flashCard(true)
            else
                flashCard(false)
            end
        else
            flashCard(false)
        end
    end)

    -- Enter key apply
    inputBox.FocusLost:Connect(function(enter)
        if enter then applyBtn.MouseButton1Click:Fire() end
    end)

    resetBtn.MouseButton1Click:Connect(function()
        local defId = DefaultAnims[animType].id
        ApplyAnimation(animType, defId)
        curIdLabel.Text = "rbxassetid://"..defId
        Tween(resetBtn, {BackgroundColor3 = C.Success}, 0.1)
        task.delay(0.4, function() Tween(resetBtn, {BackgroundColor3 = C.Panel}, 0.3) end)
    end)

    AnimCardRefs[animType] = { idLabel = curIdLabel }
    return card
end

-- ─────── TOGGLE ────────────────────────────────────────────

local function Toggle(parent, icon, label, default, cb, order)
    local card = New("Frame", {
        Size             = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = C.Card,
        BorderSizePixel  = 0,
        LayoutOrder      = order or 0,
        Parent           = parent,
    })
    Corner(card, 10)
    Stroke(card, C.Border, 1)

    New("TextLabel", {
        Size             = UDim2.new(0, 28, 1, 0),
        Position         = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text             = icon,
        TextSize         = 17,
        Parent           = card,
    })
    New("TextLabel", {
        Size             = UDim2.new(1, -90, 1, 0),
        Position         = UDim2.new(0, 44, 0, 0),
        BackgroundTransparency = 1,
        Text             = label,
        TextColor3       = C.T1,
        TextSize         = 13,
        Font             = F.Semi,
        TextXAlignment   = Enum.TextXAlignment.Left,
        Parent           = card,
    })

    local on = default
    local tBg = New("Frame", {
        Size             = UDim2.new(0, 42, 0, 22),
        Position         = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = on and C.Accent or C.Panel,
        BorderSizePixel  = 0,
        Parent           = card,
    })
    Corner(tBg, 11)
    local tDot = New("Frame", {
        Size             = UDim2.new(0, 16, 0, 16),
        Position         = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = C.T1,
        BorderSizePixel  = 0,
        Parent           = tBg,
    })
    Corner(tDot, 8)

    local clk = New("TextButton", {
        Size             = UDim2.new(1,0,1,0),
        BackgroundTransparency = 1,
        Text             = "",
        Parent           = card,
    })

    clk.MouseButton1Click:Connect(function()
        on = not on
        Tween(tBg,  { BackgroundColor3 = on and C.Accent or C.Panel }, 0.2)
        Tween(tDot, { Position = on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8) }, 0.2)
        if cb then cb(on) end
    end)

    return card
end

-- ─────── SLIDER ────────────────────────────────────────────

local ActiveSlider = nil

local function Slider(parent, icon, label, minVal, maxVal, defaultVal, cb, order)
    local card = New("Frame", {
        Size             = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = C.Card,
        BorderSizePixel  = 0,
        LayoutOrder      = order or 0,
        Parent           = parent,
    })
    Corner(card, 10)
    Stroke(card, C.Border, 1)

    New("TextLabel", {
        Size             = UDim2.new(0, 28, 0, 24),
        Position         = UDim2.new(0, 10, 0, 10),
        BackgroundTransparency = 1,
        Text             = icon,
        TextSize         = 17,
        Parent           = card,
    })
    New("TextLabel", {
        Size             = UDim2.new(0, 180, 0, 24),
        Position         = UDim2.new(0, 42, 0, 10),
        BackgroundTransparency = 1,
        Text             = label,
        TextColor3       = C.T1,
        TextSize         = 13,
        Font             = F.Semi,
        TextXAlignment   = Enum.TextXAlignment.Left,
        Parent           = card,
    })

    local valLabel = New("TextLabel", {
        Size             = UDim2.new(0, 50, 0, 24),
        Position         = UDim2.new(1, -58, 0, 10),
        BackgroundTransparency = 1,
        Text             = tostring(defaultVal),
        TextColor3       = C.Accent,
        TextSize         = 13,
        Font             = F.Semi,
        TextXAlignment   = Enum.TextXAlignment.Right,
        Parent           = card,
    })

    local track = New("Frame", {
        Size             = UDim2.new(1, -22, 0, 5),
        Position         = UDim2.new(0, 11, 1, -22),
        BackgroundColor3 = C.Panel,
        BorderSizePixel  = 0,
        Parent           = card,
    })
    Corner(track, 3)

    local ratio0 = (defaultVal - minVal) / (maxVal - minVal)
    local fill = New("Frame", {
        Size             = UDim2.new(ratio0, 0, 1, 0),
        BackgroundColor3 = C.Accent,
        BorderSizePixel  = 0,
        Parent           = track,
    })
    Corner(fill, 3)

    local thumb = New("Frame", {
        Size             = UDim2.new(0, 14, 0, 14),
        Position         = UDim2.new(ratio0, -7, 0.5, -7),
        BackgroundColor3 = C.T1,
        BorderSizePixel  = 0,
        Parent           = track,
    })
    Corner(thumb, 7)

    -- Click on track to jump
    local clickBtn = New("TextButton", {
        Size             = UDim2.new(1, 0, 3, 0),
        Position         = UDim2.new(0, 0, 0, -10),
        BackgroundTransparency = 1,
        Text             = "",
        Parent           = track,
    })

    local function setRatio(r)
        r = math.clamp(r, 0, 1)
        local val = math.floor(minVal + r * (maxVal - minVal))
        fill.Size     = UDim2.new(r, 0, 1, 0)
        thumb.Position= UDim2.new(r, -7, 0.5, -7)
        valLabel.Text = tostring(val)
        if cb then cb(val) end
    end

    local dragging = false

    thumb.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            ActiveSlider = track
        end
    end)
    clickBtn.MouseButton1Click:Connect(function()
        local mx = UserInputService:GetMouseLocation().X
        local r  = (mx - track.AbsolutePosition.X) / track.AbsoluteSize.X
        setRatio(r)
    end)

    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            if ActiveSlider == track then
                dragging = false
                ActiveSlider = nil
            end
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local mx = inp.Position.X
            local r  = (mx - track.AbsolutePosition.X) / track.AbsoluteSize.X
            setRatio(r)
        end
    end)

    return card
end

-- ══════════════════════════════════════════════════════════════
-- BUILD TABS
-- ══════════════════════════════════════════════════════════════

local TabAnims  = MakeTab("🎭", "Anims")
local TabEmotes = MakeTab("💃", "Emotes")
local TabConfig = MakeTab("⚙️",  "Config")

-- ─────────────────── ANIMS TAB ───────────────────────────────

SectionLabel(TabAnims.scroll, "Movement", 0)
local animOrder = {"Idle","Walk","Run","Jump","Fall","Swim","SwimIdle","Climb","Sit","Death","ToolNone"}
for i, aType in ipairs(animOrder) do
    AnimCard(TabAnims.scroll, aType, i)
end

-- Reset All
local resetAllBtn = New("TextButton", {
    Size             = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(50, 20, 20),
    Text             = "↺   Reset All Animations",
    TextColor3       = C.Danger,
    TextSize         = 12,
    Font             = F.Semi,
    BorderSizePixel  = 0,
    AutoButtonColor  = false,
    LayoutOrder      = 99,
    Parent           = TabAnims.scroll,
})
Corner(resetAllBtn, 9)
Stroke(resetAllBtn, C.Danger, 1)

resetAllBtn.MouseEnter:Connect(function() Tween(resetAllBtn, {BackgroundColor3 = Color3.fromRGB(70,25,25)}, 0.1) end)
resetAllBtn.MouseLeave:Connect(function() Tween(resetAllBtn, {BackgroundColor3 = Color3.fromRGB(50,20,20)}, 0.1) end)
resetAllBtn.MouseButton1Click:Connect(function()
    ResetAllAnimations()
    for _, ref in pairs(AnimCardRefs) do
        -- labels will update after next apply
    end
    Tween(resetAllBtn, {BackgroundColor3 = Color3.fromRGB(20,50,25)}, 0.15)
    task.delay(0.5, function() Tween(resetAllBtn, {BackgroundColor3 = Color3.fromRGB(50,20,20)}, 0.3) end)
end)

-- ─────────────────── EMOTES TAB ──────────────────────────────

-- Search bar
local searchBg = New("Frame", {
    Size             = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = C.InputBg,
    BorderSizePixel  = 0,
    LayoutOrder      = 0,
    Parent           = TabEmotes.scroll,
})
Corner(searchBg, 9)
local searchStroke = Stroke(searchBg, C.Border, 1)

New("TextLabel", {
    Size             = UDim2.new(0, 28, 1, 0),
    BackgroundTransparency = 1,
    Text             = "🔍",
    TextSize         = 14,
    Parent           = searchBg,
})

local searchBox = New("TextBox", {
    Size             = UDim2.new(1, -36, 1, 0),
    Position         = UDim2.new(0, 30, 0, 0),
    BackgroundTransparency = 1,
    PlaceholderText  = "Emote ara...",
    PlaceholderColor3= C.T3,
    Text             = "",
    TextColor3       = C.T1,
    TextSize         = 13,
    Font             = F.Reg,
    TextXAlignment   = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    Parent           = searchBg,
})

searchBox.Focused:Connect(function()
    searchStroke.Color = C.Accent
    Tween(searchBg, {BackgroundColor3 = Color3.fromRGB(16,16,24)}, 0.1)
end)
searchBox.FocusLost:Connect(function()
    searchStroke.Color = C.Border
    Tween(searchBg, {BackgroundColor3 = C.InputBg}, 0.1)
end)

-- Stop emote
local stopBtn = New("TextButton", {
    Size             = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = Color3.fromRGB(50,20,20),
    Text             = "⬛   Stop Emote",
    TextColor3       = C.Danger,
    TextSize         = 12,
    Font             = F.Semi,
    BorderSizePixel  = 0,
    AutoButtonColor  = false,
    LayoutOrder      = 1,
    Parent           = TabEmotes.scroll,
})
Corner(stopBtn, 9)
Stroke(stopBtn, C.Danger, 1)
stopBtn.MouseButton1Click:Connect(StopEmote)
stopBtn.MouseEnter:Connect(function() Tween(stopBtn, {BackgroundColor3 = Color3.fromRGB(70,25,25)}, 0.1) end)
stopBtn.MouseLeave:Connect(function() Tween(stopBtn, {BackgroundColor3 = Color3.fromRGB(50,20,20)}, 0.1) end)

-- Emotes grid
local emoteGrid = New("Frame", {
    Size             = UDim2.new(1, 0, 0, 0),
    AutomaticSize    = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    LayoutOrder      = 2,
    Parent           = TabEmotes.scroll,
})

New("UIGridLayout", {
    CellSize         = UDim2.new(0.5, -4, 0, 48),
    CellPaddingHorizontal = UDim.new(0, 8),
    CellPaddingVertical   = UDim.new(0, 6),
    SortOrder        = Enum.SortOrder.LayoutOrder,
    Parent           = emoteGrid,
})

local EmoteCards = {}

for idx, emote in ipairs(Emotes) do
    local card = New("TextButton", {
        Name             = emote.name,
        BackgroundColor3 = C.Card,
        BorderSizePixel  = 0,
        Text             = "",
        AutoButtonColor  = false,
        LayoutOrder      = idx,
        Parent           = emoteGrid,
    })
    Corner(card, 9)
    Stroke(card, C.Border, 1)

    New("TextLabel", {
        Size             = UDim2.new(0, 30, 0, 30),
        Position         = UDim2.new(0, 7, 0.5, -15),
        BackgroundTransparency = 1,
        Text             = emote.icon,
        TextSize         = 20,
        Parent           = card,
    })
    New("TextLabel", {
        Size             = UDim2.new(1, -46, 0, 16),
        Position         = UDim2.new(0, 43, 0, 7),
        BackgroundTransparency = 1,
        Text             = emote.name,
        TextColor3       = C.T1,
        TextSize         = 12,
        Font             = F.Semi,
        TextXAlignment   = Enum.TextXAlignment.Left,
        Parent           = card,
    })
    New("TextLabel", {
        Size             = UDim2.new(1, -46, 0, 11),
        Position         = UDim2.new(0, 43, 0, 25),
        BackgroundTransparency = 1,
        Text             = emote.id,
        TextColor3       = C.T3,
        TextSize         = 9,
        Font             = F.Mono,
        TextXAlignment   = Enum.TextXAlignment.Left,
        Parent           = card,
    })

    card.MouseEnter:Connect(function() Tween(card, {BackgroundColor3 = C.AccentDm}, 0.1) end)
    card.MouseLeave:Connect(function() Tween(card, {BackgroundColor3 = C.Card}, 0.1) end)

    card.MouseButton1Click:Connect(function()
        PlayEmote(emote.id)
        Tween(card, {BackgroundColor3 = C.Accent}, 0.1)
        task.delay(0.35, function() Tween(card, {BackgroundColor3 = C.Card}, 0.25) end)
    end)

    table.insert(EmoteCards, {card = card, data = emote})
end

-- Search filter
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = searchBox.Text:lower()
    for _, ec in ipairs(EmoteCards) do
        ec.card.Visible = (q == "" or ec.data.name:lower():find(q, 1, true) ~= nil)
    end
end)

-- ─────────────────── CONFIG TAB ──────────────────────────────

SectionLabel(TabConfig.scroll, "Character Stats", 0)

Slider(TabConfig.scroll, "🏃", "Walk Speed", 0, 100, 16, function(v)
    local c = LP.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end
end, 1)

Slider(TabConfig.scroll, "⬆️", "Jump Power", 0, 200, 50, function(v)
    local c = LP.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then h.JumpPower = v end
    end
end, 2)

Slider(TabConfig.scroll, "🔭", "Field of View", 30, 120, 70, function(v)
    LP.CameraMaxZoomDistance = v
    workspace.CurrentCamera.FieldOfView = v
end, 3)

SectionLabel(TabConfig.scroll, "Player Tweaks", 4)

local noclipConn = nil
Toggle(TabConfig.scroll, "🔮", "Noclip", false, function(on)
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            local c = LP.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                    p.CanCollide = true
                end
            end
        end
    end
end, 5)

Toggle(TabConfig.scroll, "👁️", "Invisible", false, function(on)
    local c = LP.Character
    if c then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                p.LocalTransparencyModifier = on and 1 or 0
            end
        end
    end
end, 6)

Toggle(TabConfig.scroll, "🌙", "Infinite Jump", false, function(on)
    if on then
        UserInputService.JumpRequest:Connect(function()
            local c = LP.Character
            if c then
                local h = c:FindFirstChildOfClass("Humanoid")
                if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end)
    end
end, 7)

SectionLabel(TabConfig.scroll, "About", 8)
New("TextLabel", {
    Size             = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
    Text             = "Universal AnimChanger  •  FE  •  RCtrl = Toggle",
    TextColor3       = C.T3,
    TextSize         = 10,
    Font             = F.Mono,
    LayoutOrder      = 9,
    Parent           = TabConfig.scroll,
})

-- ══════════════════════════════════════════════════════════════
-- DRAG SYSTEM
-- ══════════════════════════════════════════════════════════════

local dragging, dragStart, winStart = false, nil, nil

TBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = inp.Position
        winStart  = Main.Position
    end
end)
TBar.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local d = inp.Position - dragStart
        Main.Position = UDim2.new(
            winStart.X.Scale, winStart.X.Offset + d.X,
            winStart.Y.Scale, winStart.Y.Offset + d.Y
        )
    end
end)

-- ══════════════════════════════════════════════════════════════
-- WINDOW CONTROLS
-- ══════════════════════════════════════════════════════════════

local visible    = true
local minimized  = false

BtnClose.MouseButton1Click:Connect(function()
    visible = false
    Tween(Main, {
        Size     = UDim2.new(0,0,0,0),
        Position = UDim2.new(0.5,0,0.5,0)
    }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(0.32, function()
        Main.Visible = false
        Main.Size     = UDim2.new(0,470,0,570)
        Main.Position = UDim2.new(0.5,-235,0.5,-285)
    end)
end)

BtnMin.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween(Main, {Size = UDim2.new(0,470,0,48)}, 0.3, Enum.EasingStyle.Quart)
    else
        Tween(Main, {Size = UDim2.new(0,470,0,570)}, 0.35, Enum.EasingStyle.Back)
    end
end)

-- RightCtrl toggle
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightControl then
        visible = not visible
        if visible then
            Main.Visible = true
            minimized     = false
            Main.Size     = UDim2.new(0,0,0,0)
            Main.Position = UDim2.new(0.5,0,0.5,0)
            Tween(Main, {
                Size     = UDim2.new(0,470,0,570),
                Position = UDim2.new(0.5,-235,0.5,-285)
            }, 0.45, Enum.EasingStyle.Back)
        else
            Tween(Main, {
                Size     = UDim2.new(0,0,0,0),
                Position = UDim2.new(0.5,0,0.5,0)
            }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            task.delay(0.32, function() Main.Visible = false end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════════
-- CHARACTER RESPAWN — anim'leri yeniden uygula
-- ══════════════════════════════════════════════════════════════

LP.CharacterAdded:Connect(function(char)
    Char = char
    task.wait(1.2)  -- Animate script yüklensin
    for animType, id in pairs(CurrentAnims) do
        if id ~= DefaultAnims[animType].id then
            ApplyAnimation(animType, id)
        end
    end
end)

-- ══════════════════════════════════════════════════════════════
-- INIT — İlk tab aktif et + giriş animasyonu
-- ══════════════════════════════════════════════════════════════

-- İlk tab'ı aktive et
Tween(TabAnims.btn, {BackgroundColor3 = C.Accent, TextColor3 = C.T1}, 0.15)
TabAnims.scroll.Visible = true
ActiveTab = TabAnims

-- Giriş animasyonu
Main.Size     = UDim2.new(0, 0, 0, 0)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Tween(Main, {
    Size     = UDim2.new(0, 470, 0, 570),
    Position = UDim2.new(0.5, -235, 0.5, -285)
}, 0.55, Enum.EasingStyle.Back)

print("✦ UniversalAnimChanger loaded | RightCtrl to toggle")
