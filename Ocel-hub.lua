--[[
    Ocel-hub | Mobile Minimalist B&W Edition (Delta Ready)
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
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================================
-- 1. TUNABLES & STATE
-- ============================================================================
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
    ESP_LootFilter = {
        Crate = true,
        Barrel = true,
        Backpack = true,
        Corpse = true,
        Airdrop = true,
    },

    -- AIM
    Aim_Enabled = false,
    Aim_Silent = false,
    Aim_Predict = true,
    Aim_Triggerbot = false,
    Aim_FOV = 120,
    Aim_ShowFOV = true,
    Aim_Smooth = 0.25,
    Aim_TargetPart = "Head",
    Aim_TeamCheck = false,
    Aim_BulletSpeed = 900,

    -- MISC
    Misc_NoRecoil = false,
    Misc_NoSpread = false,
    Misc_Fullbright = false,
    Misc_FullbrightColor = Color3.fromRGB(255, 255, 255),
    Misc_CustomFog = false,
    Misc_FogColor = Color3.fromRGB(180, 180, 180),
    Misc_FogEnd = 500,
    Misc_BoostFPS = false,
    Misc_CustomFOV = false,
    Misc_FOVValue = 90,
    Misc_Freecam = false,
    Misc_FreecamSpeed = 1.2,
    Misc_BulletTracer = false,
    Misc_TracerColor = Color3.fromRGB(255, 255, 255),
    Misc_AutoHeal = false,
    Misc_AutoHealThreshold = 55,
    Misc_AutoReload = false,

    -- CHAMS
    Chams_Enemy = false,
    Chams_EnemyColor = Color3.fromRGB(255, 255, 255),
    Chams_EnemyMat = Enum.Material.ForceField,
    Chams_Hands = false,
    Chams_HandsColor = Color3.fromRGB(220, 220, 220),
    Chams_HandsMat = Enum.Material.ForceField,
    Chams_Weapon = false,
    Chams_WeaponColor = Color3.fromRGB(255, 255, 255),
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
-- 2. MINIMALIST B&W UI (MOBILE / DELTA)
-- ============================================================================
local GuiParent = (gethui and gethui()) or game:GetService("CoreGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OcelHub_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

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
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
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

-- Toggle Pill (Always accessible)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "OcelToggle"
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

-- Main Window
local Main = Instance.new("Frame")
Main.Name = "Main"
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

-- Header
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
    State.MenuOpen = false
    Main.Visible = false
end)

-- Tab Bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 28)
TabBar.Position = UDim2.new(0, 8, 0, 42)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabBar

-- Content Container
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -82)
Content.Position = UDim2.new(0, 8, 0, 74)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}
local TabButtons = {}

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

    local function Refresh()
        local v = State[stateKey]
        btn.BackgroundColor3 = v and C_WHITE or C_BG
        btn.Text = v and "ON" or "OFF"
        btn.TextColor3 = v and C_BLACK or C_MUTED
    end

    Bind(btn.MouseButton1Click, function()
        State[stateKey] = not State[stateKey]
        Refresh()
        if callback then callback(State[stateKey]) end
    end)
    return Refresh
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
    local pct = math.clamp((State[stateKey] - minV) / (maxV - minV), 0, 1)
    fill.Size = UDim2.new(pct, 0, 1, 0)
    fill.BackgroundColor3 = C_WHITE
    fill.Parent = bar
    MakeCorner(fill, 4)

    local sliding = false
    local function Update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local raw = minV + (maxV - minV) * rel
        local val = math.floor(raw / step + 0.5) * step
        val = math.clamp(val, minV, maxV)
        State[stateKey] = val
        fill.Size = UDim2.new((val - minV) / (maxV - minV), 0, 1, 0)
        lbl.Text = text .. ": " .. tostring(val)
        if callback then callback(val) end
    end

    Bind(bar.InputBegan, function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            Update(inp.Position.X)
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
-- 3. FLOATING INTERACTIVE BUTTONS (OUTSIDE MENU)
-- ============================================================================
local FloatingButtons = {}
local function CreateFloatingButton(key, label, stateKey, pos, onToggle)
    local b = Instance.new("TextButton")
    b.Name = "Float_" .. key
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
-- 4. ENTITY CACHE & ESP ENGINE (OPTIMIZED, ZERO-FREEZE)
-- ============================================================================
local CachedTargets = {} -- {model, root, hum, isBot, isSleeper, name}
local CachedLoot = {}    -- {obj, root, kind, name}

local function IsSleeper(model)
    local n = model.Name:lower()
    if n:find("sleeper") or model:GetAttribute("Sleeper") or model:FindFirstChild("Sleeper") then
        return true
    end
    return false
end

local function IsBot(model)
    if Players:GetPlayerFromCharacter(model) then return false end
    local n = model.Name:lower()
    if n:find("bot") or n:find("npc") or n:find("scientist") or n:find("bandit") or model:GetAttribute("IsBot") then
        return true
    end
    return model:FindFirstChildOfClass("Humanoid") ~= nil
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
    local newTargets, newLoot = {}, {}
    local myChar = LocalPlayer.Character

    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LocalPlayer and pl.Character then
            local root = pl.Character:FindFirstChild("HumanoidRootPart") or pl.Character:FindFirstChild("UpperTorso") or pl.Character:FindFirstChild("Torso")
            local hum = pl.Character:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 then
                table.insert(newTargets, {
                    model = pl.Character,
                    root = root,
                    hum = hum,
                    isBot = false,
                    isSleeper = IsSleeper(pl.Character),
                    name = pl.DisplayName or pl.Name,
                })
            end
        end
    end

    for _, desc in ipairs(Workspace:GetChildren()) do
        if desc ~= myChar and desc:IsA("Model") then
            local hum = desc:FindFirstChildOfClass("Humanoid")
            local root = desc:FindFirstChild("HumanoidRootPart") or desc:FindFirstChild("Torso") or desc.PrimaryPart
            if hum and root and hum.Health > 0 and not Players:GetPlayerFromCharacter(desc) then
                table.insert(newTargets, {
                    model = desc,
                    root = root,
                    hum = hum,
                    isBot = IsBot(desc),
                    isSleeper = IsSleeper(desc),
                    name = desc.Name,
                })
            else
                local kind = ClassifyLoot(desc)
                if kind and (desc.PrimaryPart or desc:FindFirstChildWhichIsA("BasePart")) then
                    table.insert(newLoot, {
                        obj = desc,
                        root = desc.PrimaryPart or desc:FindFirstChildWhichIsA("BasePart"),
                        kind = kind,
                        name = desc.Name,
                    })
                end
            end
        end
    end

    CachedTargets = newTargets
    CachedLoot = newLoot
end

-- Drawing / Billboard Pool
local ESPPool = {}
local function GetESP(model)
    if ESPPool[model] then return ESPPool[model] end
    local box = Drawing.new("Square")
    box.Thickness = 1.2
    box.Filled = false
    box.Color = C_WHITE
    box.Visible = false

    local txt = Drawing.new("Text")
    txt.Size = 13
    txt.Center = true
    txt.Outline = true
    txt.Color = C_WHITE
    txt.Visible = false

    local hpBg = Drawing.new("Line")
    hpBg.Thickness = 3
    hpBg.Color = C_BLACK
    hpBg.Visible = false

    local hpBar = Drawing.new("Line")
    hpBar.Thickness = 1.5
    hpBar.Color = C_WHITE
    hpBar.Visible = false

    local skel = {}
    for i = 1, 6 do
        local l = Drawing.new("Line")
        l.Thickness = 1
        l.Color = C_WHITE
        l.Visible = false
        skel[i] = l
    end

    ESPPool[model] = { box = box, txt = txt, hpBg = hpBg, hpBar = hpBar, skel = skel }
    return ESPPool[model]
end

local function HideESP(e)
    e.box.Visible = false
    e.txt.Visible = false
    e.hpBg.Visible = false
    e.hpBar.Visible = false
    for _, l in ipairs(e.skel) do l.Visible = false end
end

local LootLabels = {}
local function GetLootDraw(obj)
    if LootLabels[obj] then return LootLabels[obj] end
    local t = Drawing.new("Text")
    t.Size = 12
    t.Center = true
    t.Outline = true
    t.Color = C_WHITE
    t.Visible = false
    LootLabels[obj] = t
    return t
end

local function GetWeaponAndArmorInfo(model)
    local weaponName = "None"
    local tool = model:FindFirstChildOfClass("Tool")
    if tool then weaponName = tool.Name end

    local armorList = {}
    for _, ch in ipairs(model:GetChildren()) do
        local n = ch.Name:lower()
        if n:find("helmet") or n:find("vest") or n:find("armor") or n:find("chestplate") then
            table.insert(armorList, ch.Name)
        end
    end
    local armorStr = (#armorList > 0) and table.concat(armorList, ",") or "None"
    return weaponName, armorStr
end

local function UpdateESP()
    local camPos = Camera.CFrame.Position

    -- Cleanup stale
    for m, e in pairs(ESPPool) do
        if not m.Parent then
            HideESP(e)
        end
    end

    if not State.ESP_Enabled then
        for _, e in pairs(ESPPool) do HideESP(e) end
    else
        for _, t in ipairs(CachedTargets) do
            local e = GetESP(t.model)
            local show = true
            if t.isBot and not State.ESP_Bots then show = false end
            if t.isSleeper and not State.ESP_Sleepers then show = false end

            local dist = (t.root.Position - camPos).Magnitude
            if dist > State.ESP_MaxDist then show = false end

            if not show then
                HideESP(e)
            else
                local pos, onScreen = Camera:WorldToViewportPoint(t.root.Position)
                if not onScreen then
                    HideESP(e)
                else
                    local h = math.clamp(2200 / math.max(pos.Z, 1), 16, 260)
                    local w = h * 0.58
                    local x = pos.X - w * 0.5
                    local y = pos.Y - h * 0.5

                    e.box.Visible = State.ESP_Boxes
                    if State.ESP_Boxes then
                        e.box.Size = Vector2.new(w, h)
                        e.box.Position = Vector2.new(x, y)
                        e.box.Color = t.isSleeper and C_MUTED or C_WHITE
                    end

                    local hpPct = math.clamp(t.hum.Health / math.max(t.hum.MaxHealth, 1), 0, 1)
                    e.hpBg.Visible = State.ESP_Health
                    e.hpBar.Visible = State.ESP_Health
                    if State.ESP_Health then
                        e.hpBg.From = Vector2.new(x - 5, y)
                        e.hpBg.To = Vector2.new(x - 5, y + h)
                        e.hpBar.From = Vector2.new(x - 5, y + h)
                        e.hpBar.To = Vector2.new(x - 5, y + h - (h * hpPct))
                    end

                    local parts = {}
                    if State.ESP_Names then table.insert(parts, t.name) end
                    if State.ESP_Distance then table.insert(parts, string.format("[%dm]", math.floor(dist))) end
                    if State.ESP_Weapon or State.ESP_Armor then
                        local wName, aName = GetWeaponAndArmorInfo(t.model)
                        if State.ESP_Weapon and wName ~= "None" then table.insert(parts, "[" .. wName .. "]") end
                        if State.ESP_Armor and aName ~= "None" then table.insert(parts, "{" .. aName .. "}") end
                    end
                    e.txt.Visible = (#parts > 0)
                    if e.txt.Visible then
                        e.txt.Text = table.concat(parts, " ")
                        e.txt.Position = Vector2.new(pos.X, y - 16)
                    end

                    -- Skeleton (Head-Torso-Limbs)
                    if State.ESP_Skeleton then
                        local head = t.model:FindFirstChild("Head")
                        local torso = t.model:FindFirstChild("UpperTorso") or t.model:FindFirstChild("Torso")
                        local lArm = t.model:FindFirstChild("LeftUpperArm") or t.model:FindFirstChild("Left Arm")
                        local rArm = t.model:FindFirstChild("RightUpperArm") or t.model:FindFirstChild("Right Arm")
                        local lLeg = t.model:FindFirstChild("LeftUpperLeg") or t.model:FindFirstChild("Left Leg")
                        local rLeg = t.model:FindFirstChild("RightUpperLeg") or t.model:FindFirstChild("Right Leg")
                        local pairsList = {
                            {head, torso}, {torso, lArm}, {torso, rArm}, {torso, lLeg}, {torso, rLeg}
                        }
                        for i, p in ipairs(pairsList) do
                            local line = e.skel[i]
                            if p[1] and p[2] then
                                local p1, s1 = Camera:WorldToViewportPoint(p[1].Position)
                                local p2, s2 = Camera:WorldToViewportPoint(p[2].Position)
                                if s1 and s2 then
                                    line.From = Vector2.new(p1.X, p1.Y)
                                    line.To = Vector2.new(p2.X, p2.Y)
                                    line.Visible = true
                                else
                                    line.Visible = false
                                end
                            else
                                line.Visible = false
                            end
                        end
                    else
                        for _, l in ipairs(e.skel) do l.Visible = false end
                    end
                end
            end
        end
    end

    -- Loot & Airdrops
    for _, l in ipairs(CachedLoot) do
        local d = GetLootDraw(l.obj)
        local show = (l.kind == "Airdrop" and State.ESP_Airdrops) or (l.kind ~= "Airdrop" and State.ESP_Loot and State.ESP_LootFilter[l.kind])
        local dist = (l.root.Position - camPos).Magnitude
        if show and dist <= State.ESP_LootDist then
            local p, on = Camera:WorldToViewportPoint(l.root.Position)
            if on then
                d.Text = string.format("%s [%dm]", l.kind, math.floor(dist))
                d.Position = Vector2.new(p.X, p.Y)
                d.Visible = true
            else
                d.Visible = false
            end
        else
            d.Visible = false
        end
    end
end

-- ============================================================================
-- 5. AIMBOT / SILENT AIM / PREDICT / TRIGGERBOT
-- ============================================================================
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.NumSides = 48
FOVCircle.Color = C_WHITE
FOVCircle.Filled = false
FOVCircle.Visible = false

local function GetClosestTarget()
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local best, bestDist = nil, State.Aim_FOV
    for _, t in ipairs(CachedTargets) do
        if not t.isSleeper then
            local part = t.model:FindFirstChild(State.Aim_TargetPart) or t.root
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
    local t = dist / math.max(State.Aim_BulletSpeed, 100)
    local vel = root.AssemblyLinearVelocity or Vector3.zero
    return part.Position + vel * t
end

-- Silent Aim hook (namecall)
local CurrentSilentTarget = nil
if hookmetamethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        if State.Aim_Silent and CurrentSilentTarget and not checkcaller() then
            if method == "Raycast" and self == Workspace then
                local origin = args[1]
                local targetPos = PredictPos(CurrentSilentTarget.part, CurrentSilentTarget.root)
                args[2] = (targetPos - origin).Unit * (args[2].Magnitude)
                return oldNamecall(self, unpack(args))
            elseif method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" then
                local ray = args[1]
                local targetPos = PredictPos(CurrentSilentTarget.part, CurrentSilentTarget.root)
                args[1] = Ray.new(ray.Origin, (targetPos - ray.Origin).Unit * ray.Direction.Magnitude)
                return oldNamecall(self, unpack(args))
            end
        end
        return oldNamecall(self, ...)
    end)
end

-- ============================================================================
-- 6. FREECAM (MOBILE & PC FRIENDLY)
-- ============================================================================
local FreecamCF = CFrame.new()
local FreecamAngles = Vector2.new(0, 0)
local FreecamTouchLast = nil

local function ToggleFreecam(on)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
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

-- ============================================================================
-- 7. CHAMS (ENEMY / HANDS / WEAPON)
-- ============================================================================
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
        ApplyHighlight(t.model, "Enemy", State.Chams_Enemy, State.Chams_EnemyColor)
    end
    local char = LocalPlayer.Character
    if char then
        for _, p in ipairs(char:GetChildren()) do
            if p:IsA("BasePart") and p.Name:lower():find("arm") or p.Name:lower():find("hand") then
                if State.Chams_Hands then
                    p.Color = State.Chams_HandsColor
                    p.Material = State.Chams_HandsMat
                end
            elseif p:IsA("Tool") then
                ApplyHighlight(p, "Weapon", State.Chams_Weapon, State.Chams_WeaponColor)
            end
        end
    end
end

-- ============================================================================
-- 8. MISC: FULLBRIGHT / FOG / BOOST FPS / AUTO HEAL / AUTO RELOAD
-- ============================================================================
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
-- 9. POPULATE UI TABS
-- ============================================================================
AddToggle(pESP, "ESP Enabled", "ESP_Enabled")
AddToggle(pESP, "Boxes", "ESP_Boxes")
AddToggle(pESP, "Skeleton", "ESP_Skeleton")
AddToggle(pESP, "Names", "ESP_Names")
AddToggle(pESP, "Health Bar", "ESP_Health")
AddToggle(pESP, "Weapon", "ESP_Weapon")
AddToggle(pESP, "Armor", "ESP_Armor")
AddToggle(pESP, "Distance", "ESP_Distance")
AddSlider(pESP, "Player Max Dist", "ESP_MaxDist", 100, 1500, 50)
AddToggle(pESP, "Bots ESP", "ESP_Bots")
AddToggle(pESP, "Sleepers ESP", "ESP_Sleepers")
AddToggle(pESP, "Loot ESP", "ESP_Loot")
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

AddToggle(pMISC, "No Recoil", "Misc_NoRecoil")
AddToggle(pMISC, "No Spread", "Misc_NoSpread")
AddToggle(pMISC, "Fullbright", "Misc_Fullbright")
AddToggle(pMISC, "Custom Fog", "Misc_CustomFog")
AddSlider(pMISC, "Fog End", "Misc_FogEnd", 50, 2000, 50)
AddToggle(pMISC, "Boost FPS", "Misc_BoostFPS", function(on) if on then ApplyBoostFPS() end end)
AddToggle(pMISC, "Custom FOV", "Misc_CustomFOV")
AddSlider(pMISC, "FOV Value", "Misc_FOVValue", 50, 120, 1)
AddToggle(pMISC, "Freecam", "Misc_Freecam", ToggleFreecam)
AddSlider(pMISC, "Freecam Speed", "Misc_FreecamSpeed", 0.2, 5, 0.2)
AddToggle(pMISC, "Bullet Tracer", "Misc_BulletTracer")
AddToggle(pMISC, "Auto Heal", "Misc_AutoHeal")
AddToggle(pMISC, "Auto Reload", "Misc_AutoReload")

AddToggle(pCHAMS, "Enemy Chams", "Chams_Enemy")
AddToggle(pCHAMS, "Hands Chams", "Chams_Hands")
AddToggle(pCHAMS, "Weapon Chams", "Chams_Weapon")
AddCycle(pCHAMS, "Hands Material", {Enum.Material.ForceField, Enum.Material.Neon, Enum.Material.SmoothPlastic}, function() return State.Chams_HandsMat.Name end, function(v) State.Chams_HandsMat = v end)

CreateFloatingButton("Aim", "AIM", "Aim_Enabled", UDim2.new(1, -96, 0.35, 0))
CreateFloatingButton("Silent", "SILENT", "Aim_Silent", UDim2.new(1, -96, 0.45, 0))
CreateFloatingButton("Freecam", "FREE", "Misc_Freecam", UDim2.new(1, -96, 0.55, 0), ToggleFreecam)
CreateFloatingButton("Trigger", "TRIG", "Aim_Triggerbot", UDim2.new(1, -96, 0.65, 0))

AddToggle(pBINDS, "Float: Aimbot", "Float_Aim", function(v) FloatingButtons.Aim.Visible = v end)
AddToggle(pBINDS, "Float: Silent Aim", "Float_Silent", function(v) FloatingButtons.Silent.Visible = v end)
AddToggle(pBINDS, "Float: Freecam", "Float_Freecam", function(v) FloatingButtons.Freecam.Visible = v end)
AddToggle(pBINDS, "Float: Triggerbot", "Float_Trigger", function(v) FloatingButtons.Trigger.Visible = v end)

-- ============================================================================
-- 10. MAIN LOOPS (THROTTLED CACHE + RENDERSTEPPED)
-- ============================================================================
local lastCache = 0
Bind(RunService.RenderStepped, function(dt)
    local now = os.clock()
    if now - lastCache >= 0.35 then
        lastCache = now
        RefreshCache()
        UpdateChams()
    end

    UpdateESP()

    -- FOV Circle
    FOVCircle.Visible = State.Aim_ShowFOV and (State.Aim_Enabled or State.Aim_Silent)
    if FOVCircle.Visible then
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
        FOVCircle.Radius = State.Aim_FOV
    end

    -- Aimbot & Silent Target
    local tgt = (State.Aim_Enabled or State.Aim_Silent) and GetClosestTarget() or nil
    CurrentSilentTarget = tgt
    if State.Aim_Enabled and tgt then
        local aimPos = PredictPos(tgt.part, tgt.root)
        local goal = CFrame.lookAt(Camera.CFrame.Position, aimPos)
        Camera.CFrame = Camera.CFrame:Lerp(goal, State.Aim_Smooth)
    end

    -- Custom FOV
    if State.Misc_CustomFOV and not State.Misc_Freecam then
        Camera.FieldOfView = State.Misc_FOVValue
    end

    -- Fullbright & Fog
    if State.Misc_Fullbright then
        Lighting.Ambient = State.Misc_FullbrightColor
        Lighting.OutdoorAmbient = State.Misc_FullbrightColor
        Lighting.Brightness = 2
    end
    if State.Misc_CustomFog then
        Lighting.FogColor = State.Misc_FogColor
        Lighting.FogEnd = State.Misc_FogEnd
    end

    -- Freecam movement
    if State.Misc_Freecam then
        local rot = CFrame.Angles(0, FreecamAngles.Y, 0) * CFrame.Angles(FreecamAngles.X, 0, 0)
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rot.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rot.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rot.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rot.RightVector end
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
    for _, e in pairs(ESPPool) do HideESP(e) end
    for _, l in pairs(LootLabels) do l.Visible = false end
    FOVCircle.Visible = false
    pcall(function() ScreenGui:Destroy() end)
    getgenv().OcelHubLoaded = false
end
