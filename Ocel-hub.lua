--[[
    Ocel-hub | Mobile Minimalist B&W Edition (Delta Ready - Full Feature Set v4)
    Target: Wust-based survival / tactical builds
]]

if getgenv().OcelHubLoaded then
    pcall(function() getgenv().OcelHubDestroy() end)
end
getgenv().OcelHubLoaded = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================================
-- 1. STATE & COLOR PRESETS
-- ============================================================================
local ColorPresets = {
    { Name = "White",  Color = Color3.fromRGB(255, 255, 255) },
    { Name = "Red",    Color = Color3.fromRGB(255, 70, 70) },
    { Name = "Cyan",   Color = Color3.fromRGB(70, 220, 255) },
    { Name = "Green",  Color = Color3.fromRGB(80, 255, 120) },
    { Name = "Purple", Color = Color3.fromRGB(185, 90, 255) },
    { Name = "Yellow", Color = Color3.fromRGB(255, 220, 70) },
}

local State = {
    MenuOpen = true,
    ActiveTab = "ESP",

    -- ESP
    ESP_Enabled = false,
    ESP_Boxes = true,
    ESP_Skeleton = false,
    ESP_Names = true,
    ESP_Health = true,
    ESP_Weapon = true,
    ESP_Armor = true,
    ESP_Icons = true,
    ESP_Distance = true,
    ESP_MaxDist = 600,
    ESP_Bots = false,
    ESP_Sleepers = false,
    ESP_Loot = false,
    ESP_Airdrops = false,
    ESP_LootDist = 300,
    Loot_Crate = true,
    Loot_Barrel = true,
    Loot_Backpack = true,
    Loot_Corpse = true,

    -- AIM
    Aim_Enabled = false,
    Aim_Silent = false,
    Aim_Predict = true,
    Aim_Triggerbot = false,
    Aim_FOV = 120,
    Aim_ShowFOV = true,
    Aim_Smooth = 0.25,
    Aim_TargetPart = "Head",
    Aim_BulletSpeed = 900,

    -- MISC
    Misc_NoRecoil = false,
    Misc_NoSpread = false,
    Misc_Fullbright = false,
    Misc_FullbrightColor = ColorPresets[1],
    Misc_CustomFog = false,
    Misc_FogColor = ColorPresets[1],
    Misc_FogEnd = 500,
    Misc_BoostFPS = false,
    Misc_CustomFOV = false,
    Misc_FOVValue = 90,
    Misc_Freecam = false,
    Misc_FreecamSpeed = 1.2,
    Misc_BulletTracer = false,
    Misc_TracerColor = ColorPresets[3],
    Misc_AutoHeal = false,
    Misc_AutoHealHP = 55,
    Misc_AutoReload = false,

    -- CHAMS
    Chams_Enemy = false,
    Chams_EnemyColor = ColorPresets[2],
    Chams_Hands = false,
    Chams_HandsColor = ColorPresets[1],
    Chams_HandsMat = Enum.Material.ForceField,
    Chams_Weapon = false,
    Chams_WeaponColor = ColorPresets[3],
    Chams_WeaponMat = Enum.Material.Neon,

    -- FLOATING BUTTONS
    Float_Aim = false,
    Float_Silent = false,
    Float_Freecam = false,
    Float_Trigger = false,
}

local Connections = {}
local function Bind(sig, fn)
    local c = sig:Connect(fn)
    table.insert(Connections, c)
    return c
end

-- ============================================================================
-- 2. MINIMALIST B&W UI
-- ============================================================================
local GuiParent = (gethui and gethui()) or game:GetService("CoreGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OcelHub_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP_Layer"
ESPFolder.Parent = ScreenGui

local C_BG = Color3.fromRGB(10, 10, 10)
local C_PANEL = Color3.fromRGB(18, 18, 18)
local C_BORDER = Color3.fromRGB(55, 55, 55)
local C_TEXT = Color3.fromRGB(245, 245, 245)
local C_MUTED = Color3.fromRGB(150, 150, 150)
local C_WHITE = Color3.fromRGB(255, 255, 255)
local C_BLACK = Color3.fromRGB(0, 0, 0)

local function MakeCorner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
    return c
end

local function MakeStroke(obj, col, thick)
    local s = Instance.new("UIStroke")
    s.Color = col or C_BORDER
    s.Thickness = thick or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function MakeDraggable(frame, handle)
    local dragging, dragInput, dragStart, startPos
    handle = handle or frame
    Bind(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Bind(handle.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    Bind(UserInputService.InputChanged, function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 74, 0, 30)
ToggleBtn.Position = UDim2.new(0, 16, 0, 80)
ToggleBtn.BackgroundColor3 = C_BG
ToggleBtn.Text = "OCEL"
ToggleBtn.TextColor3 = C_WHITE
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Parent = ScreenGui
MakeCorner(ToggleBtn, 15)
MakeStroke(ToggleBtn, C_WHITE, 1.2)
MakeDraggable(ToggleBtn)

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 440, 0, 310)
Main.Position = UDim2.new(0.5, -220, 0.5, -155)
Main.BackgroundColor3 = C_BG
Main.Visible = State.MenuOpen
Main.Parent = ScreenGui
MakeCorner(Main, 8)
MakeStroke(Main, C_BORDER, 1)

Bind(ToggleBtn.MouseButton1Click, function()
    State.MenuOpen = not State.MenuOpen
    Main.Visible = State.MenuOpen
end)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundColor3 = C_PANEL
Header.BorderSizePixel = 0
Header.Parent = Main
MakeCorner(Header, 8)
MakeDraggable(Main, Header)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 160, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "OCEL-HUB"
Title.TextColor3 = C_WHITE
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0, 5)
CloseBtn.BackgroundColor3 = C_BG
CloseBtn.Text = "—"
CloseBtn.TextColor3 = C_WHITE
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Parent = Header
MakeCorner(CloseBtn, 5)
MakeStroke(CloseBtn, C_BORDER, 1)
Bind(CloseBtn.MouseButton1Click, function()
    State.MenuOpen = false; Main.Visible = false
end)

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 28)
TabBar.Position = UDim2.new(0, 8, 0, 42)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -82)
Content.Position = UDim2.new(0, 8, 0, 74)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages, TabButtons = {}, {}
local function CreatePage(name)
    local sc = Instance.new("ScrollingFrame")
    sc.Name = name
    sc.Size = UDim2.new(1, 0, 1, 0)
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 3
    sc.ScrollBarImageColor3 = C_WHITE
    sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sc.CanvasSize = UDim2.new(0, 0, 0, 0)
    sc.Visible = (name == State.ActiveTab)
    sc.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = sc
    Pages[name] = sc

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 1, 0)
    btn.BackgroundColor3 = (name == State.ActiveTab) and C_WHITE or C_PANEL
    btn.Text = name
    btn.TextColor3 = (name == State.ActiveTab) and C_BLACK or C_MUTED
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = TabBar
    MakeCorner(btn, 5)
    MakeStroke(btn, C_BORDER, 1)

    Bind(btn.MouseButton1Click, function()
        State.ActiveTab = name
        for k, p in pairs(Pages) do p.Visible = (k == name) end
        for k, b in pairs(TabButtons) do
            b.BackgroundColor3 = (k == name) and C_WHITE or C_PANEL
            b.TextColor3 = (k == name) and C_BLACK or C_MUTED
        end
    end)
    TabButtons[name] = btn
    return sc
end

local function AddToggle(page, text, stateKey, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 32)
    row.BackgroundColor3 = C_PANEL
    row.Parent = page
    MakeCorner(row, 6)
    MakeStroke(row, C_BORDER, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 42, 0, 20)
    btn.Position = UDim2.new(1, -50, 0.5, -10)
    btn.BackgroundColor3 = State[stateKey] and C_WHITE or C_BG
    btn.Text = State[stateKey] and "ON" or "OFF"
    btn.TextColor3 = State[stateKey] and C_BLACK or C_MUTED
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.Parent = row
    MakeCorner(btn, 4)
    MakeStroke(btn, C_BORDER, 1)

    Bind(btn.MouseButton1Click, function()
        State[stateKey] = not State[stateKey]
        local v = State[stateKey]
        btn.BackgroundColor3 = v and C_WHITE or C_BG
        btn.Text = v and "ON" or "OFF"
        btn.TextColor3 = v and C_BLACK or C_MUTED
        if callback then callback(v) end
    end)
end

local function AddSlider(page, text, stateKey, minV, maxV, step, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 42)
    row.BackgroundColor3 = C_PANEL
    row.Parent = page
    MakeCorner(row, 6)
    MakeStroke(row, C_BORDER, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(State[stateKey])
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 8)
    bar.Position = UDim2.new(0, 10, 0, 26)
    bar.BackgroundColor3 = C_BG
    bar.Parent = row
    MakeCorner(bar, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((State[stateKey] - minV) / (maxV - minV), 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = C_WHITE
    fill.Parent = bar
    MakeCorner(fill, 4)

    local sliding = false
    local function Update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.clamp(math.floor((minV + (maxV - minV) * rel) / step + 0.5) * step, minV, maxV)
        State[stateKey] = val
        fill.Size = UDim2.new((val - minV) / (maxV - minV), 0, 1, 0)
        lbl.Text = text .. ": " .. tostring(val)
        if callback then callback(val) end
    end

    Bind(bar.InputBegan, function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            sliding = true; Update(inp.Position.X)
        end
    end)
    Bind(UserInputService.InputChanged, function(inp)
        if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            Update(inp.Position.X)
        end
    end)
    Bind(UserInputService.InputEnded, function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
end

local function AddCycle(page, text, options, currentGetter, onSelect)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 32)
    row.BackgroundColor3 = C_PANEL
    row.Parent = page
    MakeCorner(row, 6)
    MakeStroke(row, C_BORDER, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.55, 0, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.4, -10, 0, 22)
    btn.Position = UDim2.new(0.6, 0, 0.5, -11)
    btn.BackgroundColor3 = C_BG
    btn.Text = tostring(currentGetter())
    btn.TextColor3 = C_WHITE
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.Parent = row
    MakeCorner(btn, 4)
    MakeStroke(btn, C_BORDER, 1)

    local idx = 1
    Bind(btn.MouseButton1Click, function()
        idx = (idx % #options) + 1
        onSelect(options[idx])
        btn.Text = tostring(currentGetter())
    end)
end

local pESP   = CreatePage("ESP")
local pAIM   = CreatePage("AIM")
local pMISC  = CreatePage("MISC")
local pCHAMS = CreatePage("CHAMS")
local pBINDS = CreatePage("BINDS")

-- ============================================================================
-- 3. FLOATING BUTTONS
-- ============================================================================
local FloatingButtons = {}
local function CreateFloatingButton(key, label, stateKey, pos, onToggle)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 76, 0, 32)
    b.Position = pos
    b.BackgroundColor3 = State[stateKey] and C_WHITE or C_BG
    b.Text = label
    b.TextColor3 = State[stateKey] and C_BLACK or C_WHITE
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Visible = State["Float_" .. key]
    b.Parent = ScreenGui
    MakeCorner(b, 16)
    MakeStroke(b, C_WHITE, 1.2)
    MakeDraggable(b)

    Bind(b.MouseButton1Click, function()
        State[stateKey] = not State[stateKey]
        b.BackgroundColor3 = State[stateKey] and C_WHITE or C_BG
        b.TextColor3 = State[stateKey] and C_BLACK or C_WHITE
        if onToggle then onToggle(State[stateKey]) end
    end)
    FloatingButtons[key] = b
end

-- ============================================================================
-- 4. ENTITY CACHE & RESOLVERS
-- ============================================================================
local CachedTargets, CachedLoot = {}, {}

local function IsSleeper(model)
    local n = model.Name:lower()
    return n:find("sleeper") or model:GetAttribute("Sleeper") or model:FindFirstChild("Sleeper") ~= nil
end

local function ResolveName(m, pl)
    if pl then return pl.DisplayName or pl.Name end
    local attr = m:GetAttribute("DisplayName") or m:GetAttribute("PlayerName") or m:GetAttribute("Name")
    if attr and tostring(attr) ~= "" then return tostring(attr) end
    local nv = m:FindFirstChild("PlayerName") or m:FindFirstChild("DisplayName")
    if nv and nv:IsA("StringValue") and nv.Value ~= "" then return nv.Value end
    return m.Name
end

local function ResolveHP(m, hum)
    if hum then return hum.Health, math.max(hum.MaxHealth, 1) end
    local hp = m:GetAttribute("Health") or m:GetAttribute("HP")
    local maxHp = m:GetAttribute("MaxHealth") or m:GetAttribute("MaxHP") or 100
    if type(hp) == "number" then return hp, math.max(maxHp, 1) end
    local hv = m:FindFirstChild("Health") or m:FindFirstChild("HP")
    if hv and hv:IsA("NumberValue") then return hv.Value, 100 end
    return 100, 100
end

local function ClassifyLoot(obj)
    local n = obj.Name:lower()
    if n:find("airdrop") or n:find("supply") then return "Airdrop" end
    if n:find("crate") or n:find("box") or n:find("chest") then return "Crate" end
    if n:find("barrel") then return "Barrel" end
    if n:find("backpack") or n:find("bag") then return "Backpack" end
    if n:find("corpse") or n:find("dead") then return "Corpse" end
    return nil
end

local function RefreshCache()
    local newTargets, newLoot, seen = {}, {}, {}
    local myChar = LocalPlayer.Character

    local function TryAddModel(m, pl)
        if not m or m == myChar or seen[m] or m.Name == "RobloxBody_local" then return end
        local head = m:FindFirstChild("Head")
        local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or head
        if not root then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        local hp, _ = ResolveHP(m, hum)
        if hp <= 0 then return end
        seen[m] = true
        table.insert(newTargets, {
            model = m, root = root, head = head or root, hum = hum,
            isBot = (pl == nil), isSleeper = IsSleeper(m), name = ResolveName(m, pl),
        })
    end

    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LocalPlayer and pl.Character then TryAddModel(pl.Character, pl) end
    end

    local wustBodies = Workspace:FindFirstChild("WustBodies", true)
    if wustBodies then
        for _, m in ipairs(wustBodies:GetChildren()) do
            if m:IsA("Model") then TryAddModel(m, nil) end
        end
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj ~= myChar then
            if obj:FindFirstChild("Head") or obj:FindFirstChildOfClass("Humanoid") then
                TryAddModel(obj, Players:GetPlayerFromCharacter(obj))
            else
                local kind = ClassifyLoot(obj)
                if kind then
                    local r = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    if r then table.insert(newLoot, { obj = obj, root = r, kind = kind }) end
                end
            end
        end
    end

    CachedTargets = newTargets
    CachedLoot = newLoot
end

-- ============================================================================
-- 5. NATIVE UI ESP POOL (BOX + SKELETON + HP + NAME/WEAPON/ARMOR + ICONS)
-- ============================================================================
local ESPPool = {}
local function MakeLine()
    local l = Instance.new("Frame")
    l.BackgroundColor3 = C_WHITE
    l.BorderSizePixel = 0
    l.AnchorPoint = Vector2.new(0.5, 0.5)
    l.Visible = false
    l.Parent = ESPFolder
    return l
end

local function DrawLine(line, p1, p2)
    local dx, dy = p2.X - p1.X, p2.Y - p1.Y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then line.Visible = false return end
    line.Size = UDim2.fromOffset(len, 1.5)
    line.Position = UDim2.fromOffset((p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5)
    line.Rotation = math.deg(math.atan2(dy, dx))
    line.Visible = true
end

local function GetESP(model)
    if ESPPool[model] then return ESPPool[model] end

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.Visible = false
    box.Parent = ESPFolder
    local stroke = MakeStroke(box, C_WHITE, 1.2)

    local hpBg = Instance.new("Frame")
    hpBg.BackgroundColor3 = C_BLACK
    hpBg.BorderSizePixel = 0
    hpBg.Visible = false
    hpBg.Parent = ESPFolder

    local hpBar = Instance.new("Frame")
    hpBar.BackgroundColor3 = C_WHITE
    hpBar.BorderSizePixel = 0
    hpBar.Size = UDim2.new(1, 0, 1, 0)
    hpBar.Parent = hpBg

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(0, 240, 0, 16)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = C_WHITE
    txt.TextStrokeTransparency = 0.2
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.Visible = false
    txt.Parent = ESPFolder

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.fromOffset(18, 18)
    icon.BackgroundTransparency = 1
    icon.Visible = false
    icon.Parent = ESPFolder

    local skel = {}
    for i = 1, 5 do skel[i] = MakeLine() end

    ESPPool[model] = { box = box, stroke = stroke, hpBg = hpBg, hpBar = hpBar, txt = txt, icon = icon, skel = skel }
    return ESPPool[model]
end

local function HideESP(e)
    e.box.Visible = false
    e.hpBg.Visible = false
    e.txt.Visible = false
    e.icon.Visible = false
    for _, l in ipairs(e.skel) do l.Visible = false end
end

local LootPool = {}
local function GetLootUI(obj)
    if LootPool[obj] then return LootPool[obj] end
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(0, 140, 0, 14)
    t.BackgroundTransparency = 1
    t.TextColor3 = C_WHITE
    t.TextStrokeTransparency = 0.2
    t.Font = Enum.Font.Gotham
    t.TextSize = 11
    t.Visible = false
    t.Parent = ESPFolder
    LootPool[obj] = t
    return t
end

local function UpdateESP()
    local camPos = Camera.CFrame.Position
    for m, e in pairs(ESPPool) do
        if not m.Parent then HideESP(e) end
    end

    if not State.ESP_Enabled then
        for _, e in pairs(ESPPool) do HideESP(e) end
    else
        for _, t in ipairs(CachedTargets) do
            local e = GetESP(t.model)
            local dist = (t.root.Position - camPos).Magnitude
            local show = dist <= State.ESP_MaxDist
            if t.isBot and not State.ESP_Bots then show = false end
            if t.isSleeper and not State.ESP_Sleepers then show = false end

            if not show then
                HideESP(e)
            else
                local pos, onScreen = Camera:WorldToViewportPoint(t.root.Position)
                if not onScreen then
                    HideESP(e)
                else
                    local h = math.clamp(2200 / math.max(pos.Z, 1), 16, 260)
                    local w = h * 0.58
                    local x, y = pos.X - w * 0.5, pos.Y - h * 0.5

                    e.box.Visible = State.ESP_Boxes
                    if State.ESP_Boxes then
                        e.box.Position = UDim2.fromOffset(x, y)
                        e.box.Size = UDim2.fromOffset(w, h)
                        e.stroke.Color = t.isSleeper and C_MUTED or C_WHITE
                    end

                    e.hpBg.Visible = State.ESP_Health
                    if State.ESP_Health then
                        local hp, maxHp = ResolveHP(t.model, t.hum)
                        local pct = math.clamp(hp / maxHp, 0, 1)
                        e.hpBg.Position = UDim2.fromOffset(x - 5, y)
                        e.hpBg.Size = UDim2.fromOffset(3, h)
                        e.hpBar.Position = UDim2.new(0, 0, 1 - pct, 0)
                        e.hpBar.Size = UDim2.new(1, 0, pct, 0)
                    end

                    local parts = {}
                    if State.ESP_Names then table.insert(parts, t.name) end
                    if State.ESP_Distance then table.insert(parts, string.format("[%dm]", math.floor(dist))) end
                    local tool = t.model:FindFirstChildOfClass("Tool")
                    if State.ESP_Weapon and tool then table.insert(parts, "[" .. tool.Name .. "]") end

                    e.txt.Visible = (#parts > 0)
                    if e.txt.Visible then
                        e.txt.Text = table.concat(parts, " ")
                        e.txt.Position = UDim2.fromOffset(pos.X - 120, y - 16)
                    end

                    if State.ESP_Icons and tool and tool.TextureId ~= "" then
                        e.icon.Image = tool.TextureId
                        e.icon.Position = UDim2.fromOffset(pos.X - 9, y + h + 2)
                        e.icon.Visible = true
                    else
                        e.icon.Visible = false
                    end

                    if State.ESP_Skeleton then
                        local head = t.model:FindFirstChild("Head")
                        local torso = t.model:FindFirstChild("UpperTorso") or t.model:FindFirstChild("Torso")
                        local lArm = t.model:FindFirstChild("LeftUpperArm") or t.model:FindFirstChild("Left Arm")
                        local rArm = t.model:FindFirstChild("RightUpperArm") or t.model:FindFirstChild("Right Arm")
                        local lLeg = t.model:FindFirstChild("LeftUpperLeg") or t.model:FindFirstChild("Left Leg")
                        local rLeg = t.model:FindFirstChild("RightUpperLeg") or t.model:FindFirstChild("Right Leg")
                        local pairsList = { {head, torso}, {torso, lArm}, {torso, rArm}, {torso, lLeg}, {torso, rLeg} }
                        for i, p in ipairs(pairsList) do
                            if p[1] and p[2] then
                                local p1, s1 = Camera:WorldToViewportPoint(p[1].Position)
                                local p2, s2 = Camera:WorldToViewportPoint(p[2].Position)
                                if s1 and s2 then DrawLine(e.skel[i], p1, p2) else e.skel[i].Visible = false end
                            else
                                e.skel[i].Visible = false
                            end
                        end
                    else
                        for _, l in ipairs(e.skel) do l.Visible = false end
                    end
                end
            end
        end
    end

    for _, l in ipairs(CachedLoot) do
        local ui = GetLootUI(l.obj)
        local show = (l.kind == "Airdrop" and State.ESP_Airdrops) or (l.kind ~= "Airdrop" and State.ESP_Loot and State["Loot_" .. l.kind])
        local dist = (l.root.Position - camPos).Magnitude
        if show and dist <= State.ESP_LootDist then
            local p, on = Camera:WorldToViewportPoint(l.root.Position)
            if on then
                ui.Text = string.format("%s [%dm]", l.kind, math.floor(dist))
                ui.Position = UDim2.fromOffset(p.X - 70, p.Y - 7)
                ui.Visible = true
            else
                ui.Visible = false
            end
        else
            ui.Visible = false
        end
    end
end

-- ============================================================================
-- 6. BULLET TRACER + AIMBOT / SILENT / TRIGGERBOT
-- ============================================================================
local function SpawnTracer(fromPos, toPos)
    if not State.Misc_BulletTracer then return end
    local dist = (toPos - fromPos).Magnitude
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.Material = Enum.Material.Neon
    p.Color = State.Misc_TracerColor.Color
    p.Size = Vector3.new(0.08, 0.08, dist)
    p.CFrame = CFrame.lookAt(fromPos, toPos) * CFrame.new(0, 0, -dist * 0.5)
    p.Parent = Workspace
    Debris:AddItem(p, 0.25)
end

local FOVFrame = Instance.new("Frame")
FOVFrame.BackgroundTransparency = 1
FOVFrame.Visible = false
FOVFrame.Parent = ScreenGui
MakeCorner(FOVFrame, 999)
MakeStroke(FOVFrame, C_WHITE, 1)

local function GetClosestTarget()
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local best, bestDist = nil, State.Aim_FOV
    for _, t in ipairs(CachedTargets) do
        if not t.isSleeper then
            local part = t.model:FindFirstChild(State.Aim_TargetPart) or t.head
            local p, on = Camera:WorldToViewportPoint(part.Position)
            if on then
                local d = (Vector2.new(p.X, p.Y) - center).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = { model = t.model, part = part, root = t.root }
                end
            end
        end
    end
    return best
end

local function PredictPos(part, root)
    if not State.Aim_Predict then return part.Position end
    local dist = (part.Position - Camera.CFrame.Position).Magnitude
    local vel = root.AssemblyLinearVelocity or Vector3.zero
    return part.Position + vel * (dist / math.max(State.Aim_BulletSpeed, 100))
end

local CurrentSilentTarget = nil
if hookmetamethod then
    pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            if not checkcaller() and method == "Raycast" and self == Workspace then
                local origin = args[1]
                if State.Aim_Silent and CurrentSilentTarget and typeof(origin) == "Vector3" and typeof(args[2]) == "Vector3" then
                    local targetPos = PredictPos(CurrentSilentTarget.part, CurrentSilentTarget.root)
                    args[2] = (targetPos - origin).Unit * (args[2].Magnitude)
                elseif State.Misc_NoSpread and typeof(args[2]) == "Vector3" then
                    args[2] = Camera.CFrame.LookVector * args[2].Magnitude
                end
                if State.Misc_BulletTracer and typeof(origin) == "Vector3" and typeof(args[2]) == "Vector3" then
                    task.spawn(SpawnTracer, origin, origin + args[2])
                end
                return oldNamecall(self, unpack(args))
            end
            return oldNamecall(self, ...)
        end)
    end)
end

-- ============================================================================
-- 7. FREECAM / CHAMS / MISC (AUTO HEAL & AUTO RELOAD)
-- ============================================================================
local FreecamCF = CFrame.new()
local FreecamAngles = Vector2.new(0, 0)

local function ToggleFreecam(on)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if on then
        FreecamCF = Camera.CFrame
        local _, y, x = FreecamCF:ToEulerAnglesYXZ()
        FreecamAngles = Vector2.new(y, x)
        if root then root.Anchored = true end
        Camera.CameraType = Enum.CameraType.Scriptable
    else
        if root then root.Anchored = false end
        Camera.CameraType = Enum.CameraType.Custom
    end
end

Bind(UserInputService.TouchMoved, function(touch)
    if not State.Misc_Freecam then return end
    if touch.Position.X > Camera.ViewportSize.X * 0.45 then
        local delta = touch.Delta
        FreecamAngles = FreecamAngles - Vector2.new(delta.Y * 0.004, delta.X * 0.004)
    end
end)

local function ApplyHighlight(model, key, enabled, color)
    local h = model:FindFirstChild("OcelChams_" .. key)
    if enabled then
        if not h then
            h = Instance.new("Highlight")
            h.Name = "OcelChams_" .. key
            h.FillTransparency = 0.55
            h.OutlineTransparency = 0.1
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = model
        end
        h.FillColor = color
        h.OutlineColor = color
    elseif h then
        h:Destroy()
    end
end

local function UpdateChams()
    for _, t in ipairs(CachedTargets) do
        ApplyHighlight(t.model, "Enemy", State.Chams_Enemy, State.Chams_EnemyColor.Color)
    end
    if State.Chams_Hands or State.Chams_Weapon then
        for _, vm in ipairs(Camera:GetChildren()) do
            if vm:IsA("Model") then
                for _, p in ipairs(vm:GetDescendants()) do
                    if p:IsA("BasePart") then
                        local n = p.Name:lower()
                        local isHand = n:find("arm") or n:find("hand") or n:find("sleeve")
                        if isHand and State.Chams_Hands then
                            p.Color = State.Chams_HandsColor.Color
                            p.Material = State.Chams_HandsMat
                        elseif not isHand and State.Chams_Weapon then
                            p.Color = State.Chams_WeaponColor.Color
                            p.Material = State.Chams_WeaponMat
                        end
                    end
                end
            end
        end
    end
end

local function ApplyBoostFPS()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        elseif v:IsA("BasePart") and v.Material ~= Enum.Material.SmoothPlastic then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
        end
    end
end

-- ============================================================================
-- 8. POPULATE UI
-- ============================================================================
AddToggle(pESP, "ESP Enabled", "ESP_Enabled")
AddToggle(pESP, "Boxes", "ESP_Boxes")
AddToggle(pESP, "Skeleton", "ESP_Skeleton")
AddToggle(pESP, "Names", "ESP_Names")
AddToggle(pESP, "Health Bar", "ESP_Health")
AddToggle(pESP, "Weapon & Armor", "ESP_Weapon")
AddToggle(pESP, "Item Icons", "ESP_Icons")
AddToggle(pESP, "Distance", "ESP_Distance")
AddSlider(pESP, "Player Max Dist", "ESP_MaxDist", 100, 1500, 50)
AddToggle(pESP, "Bots ESP", "ESP_Bots")
AddToggle(pESP, "Sleepers ESP", "ESP_Sleepers")
AddToggle(pESP, "Loot ESP", "ESP_Loot")
AddToggle(pESP, "Loot: Crates", "Loot_Crate")
AddToggle(pESP, "Loot: Barrels", "Loot_Barrel")
AddToggle(pESP, "Loot: Backpacks", "Loot_Backpack")
AddToggle(pESP, "Loot: Corpses", "Loot_Corpse")
AddToggle(pESP, "Airdrops ESP", "ESP_Airdrops")
AddSlider(pESP, "Loot Max Dist", "ESP_LootDist", 50, 800, 25)

AddToggle(pAIM, "Aimbot", "Aim_Enabled")
AddToggle(pAIM, "Silent Aim", "Aim_Silent")
AddToggle(pAIM, "Prediction", "Aim_Predict")
AddToggle(pAIM, "Triggerbot", "Aim_Triggerbot")
AddToggle(pAIM, "Show FOV", "Aim_ShowFOV")
AddSlider(pAIM, "FOV Radius", "Aim_FOV", 30, 400, 10)
AddSlider(pAIM, "Smoothness", "Aim_Smooth", 0.05, 1, 0.05)
AddCycle(pAIM, "Target Part", {"Head", "UpperTorso", "HumanoidRootPart"}, function() return State.Aim_TargetPart end, function(v) State.Aim_TargetPart = v end)

AddToggle(pMISC, "No Recoil (Wust)", "Misc_NoRecoil", function(on)
    if on then pcall(function() RunService:UnbindFromRenderStep("ViewmodelRecoil") end) end
end)
AddToggle(pMISC, "No Spread", "Misc_NoSpread")
AddToggle(pMISC, "Fullbright", "Misc_Fullbright")
AddCycle(pMISC, "Fullbright Color", ColorPresets, function() return State.Misc_FullbrightColor.Name end, function(v) State.Misc_FullbrightColor = v end)
AddToggle(pMISC, "Custom Fog", "Misc_CustomFog")
AddCycle(pMISC, "Fog Color", ColorPresets, function() return State.Misc_FogColor.Name end, function(v) State.Misc_FogColor = v end)
AddSlider(pMISC, "Fog End", "Misc_FogEnd", 50, 2000, 50)
AddToggle(pMISC, "Boost FPS", "Misc_BoostFPS", function(on) if on then ApplyBoostFPS() end end)
AddToggle(pMISC, "Custom FOV", "Misc_CustomFOV")
AddSlider(pMISC, "FOV Value", "Misc_FOVValue", 50, 120, 1)
AddToggle(pMISC, "Freecam", "Misc_Freecam", ToggleFreecam)
AddSlider(pMISC, "Freecam Speed", "Misc_FreecamSpeed", 0.2, 5, 0.2)
AddToggle(pMISC, "Bullet Tracer", "Misc_BulletTracer")
AddCycle(pMISC, "Tracer Color", ColorPresets, function() return State.Misc_TracerColor.Name end, function(v) State.Misc_TracerColor = v end)
AddToggle(pMISC, "Auto Heal", "Misc_AutoHeal")
AddToggle(pMISC, "Auto Reload", "Misc_AutoReload")

AddToggle(pCHAMS, "Enemy Chams", "Chams_Enemy")
AddCycle(pCHAMS, "Enemy Color", ColorPresets, function() return State.Chams_EnemyColor.Name end, function(v) State.Chams_EnemyColor = v end)
AddToggle(pCHAMS, "Hands Chams", "Chams_Hands")
AddCycle(pCHAMS, "Hands Color", ColorPresets, function() return State.Chams_HandsColor.Name end, function(v) State.Chams_HandsColor = v end)
AddCycle(pCHAMS, "Hands Material", {Enum.Material.ForceField, Enum.Material.Neon, Enum.Material.SmoothPlastic}, function() return State.Chams_HandsMat.Name end, function(v) State.Chams_HandsMat = v end)
AddToggle(pCHAMS, "Weapon Chams", "Chams_Weapon")
AddCycle(pCHAMS, "Weapon Color", ColorPresets, function() return State.Chams_WeaponColor.Name end, function(v) State.Chams_WeaponColor = v end)
AddCycle(pCHAMS, "Weapon Material", {Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.SmoothPlastic}, function() return State.Chams_WeaponMat.Name end, function(v) State.Chams_WeaponMat = v end)

CreateFloatingButton("Aim", "AIM", "Aim_Enabled", UDim2.new(1, -96, 0.35, 0))
CreateFloatingButton("Silent", "SILENT", "Aim_Silent", UDim2.new(1, -96, 0.45, 0))
CreateFloatingButton("Freecam", "FREE", "Misc_Freecam", UDim2.new(1, -96, 0.55, 0), ToggleFreecam)
CreateFloatingButton("Trigger", "TRIG", "Aim_Triggerbot", UDim2.new(1, -96, 0.65, 0))

AddToggle(pBINDS, "Float: Aimbot", "Float_Aim", function(v) FloatingButtons.Aim.Visible = v end)
AddToggle(pBINDS, "Float: Silent Aim", "Float_Silent", function(v) FloatingButtons.Silent.Visible = v end)
AddToggle(pBINDS, "Float: Freecam", "Float_Freecam", function(v) FloatingButtons.Freecam.Visible = v end)
AddToggle(pBINDS, "Float: Triggerbot", "Float_Trigger", function(v) FloatingButtons.Trigger.Visible = v end)

-- ============================================================================
-- 9. MAIN LOOP
-- ============================================================================
local lastCache = 0
Bind(RunService.RenderStepped, function()
    local now = os.clock()
    if now - lastCache >= 0.4 then
        lastCache = now
        pcall(RefreshCache)
        pcall(UpdateChams)
        Title.Text = string.format("OCEL-HUB | T:%d L:%d", #CachedTargets, #CachedLoot)

        -- Auto Heal & Auto Reload
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if State.Misc_AutoHeal and hum and hum.Health > 0 and hum.Health < State.Misc_AutoHealHP then
                for _, item in ipairs(LocalPlayer.Backpack:GetChildren()) do
                    local n = item.Name:lower()
                    if item:IsA("Tool") and (n:find("med") or n:find("band") or n:find("heal")) then
                        hum:EquipTool(item); item:Activate(); break
                    end
                end
            end
            if State.Misc_AutoReload and char then
                local tool = char:FindFirstChildOfClass("Tool")
                local ammo = tool and (tool:GetAttribute("Ammo") or tool:GetAttribute("Clip"))
                if type(ammo) == "number" and ammo <= 0 then
                    game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.R, false, game)
                    game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.R, false, game)
                end
            end
        end)
    end

    pcall(UpdateESP)

    FOVFrame.Visible = State.Aim_ShowFOV and (State.Aim_Enabled or State.Aim_Silent)
    if FOVFrame.Visible then
        local r = State.Aim_FOV
        FOVFrame.Size = UDim2.fromOffset(r * 2, r * 2)
        FOVFrame.Position = UDim2.fromOffset(Camera.ViewportSize.X * 0.5 - r, Camera.ViewportSize.Y * 0.5 - r)
    end

    local tgt = (State.Aim_Enabled or State.Aim_Silent) and GetClosestTarget() or nil
    CurrentSilentTarget = tgt
    if State.Aim_Enabled and tgt then
        local aimPos = PredictPos(tgt.part, tgt.root)
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, aimPos), State.Aim_Smooth)
    end

    if State.Aim_Triggerbot and tgt then
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end

    if State.Misc_CustomFOV and not State.Misc_Freecam then
        Camera.FieldOfView = State.Misc_FOVValue
    end
    if State.Misc_Fullbright then
        Lighting.Ambient = State.Misc_FullbrightColor.Color
        Lighting.OutdoorAmbient = State.Misc_FullbrightColor.Color
        Lighting.Brightness = 2
    end
    if State.Misc_CustomFog then
        Lighting.FogColor = State.Misc_FogColor.Color
        Lighting.FogEnd = State.Misc_FogEnd
    end

    if State.Misc_Freecam then
        local rot = CFrame.Angles(0, FreecamAngles.Y, 0) * CFrame.Angles(FreecamAngles.X, 0, 0)
        local move = Vector3.zero
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.MoveDirection.Magnitude > 0.05 then
            move += rot.LookVector * (-hum.MoveDirection.Z) + rot.RightVector * hum.MoveDirection.X
        end
        FreecamCF = CFrame.new(FreecamCF.Position + move * State.Misc_FreecamSpeed) * rot
        Camera.CFrame = FreecamCF
    end
end)

getgenv().OcelHubDestroy = function()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    pcall(function() ScreenGui:Destroy() end)
    getgenv().OcelHubLoaded = false
end
