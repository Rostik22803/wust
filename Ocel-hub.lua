--[[
    Ocel-hub | Minimalist Black & White Mobile Hub (Delta Executor)
    Features: ESP (Boxes, Skeleton, Name, HP, Weapon/Armor + Icons, Bots, Sleepers, Loot/Airdrops),
              Aim (Aimbot, Silent Aim, Predict, TriggerBot),
              Misc (No Recoil, No Spread, Fullbright, Custom Fog, Boost FPS, Custom FOV, Freecam, Bullet Tracer, Auto Heal, Auto Reload),
              Chams (Enemies, Arms, Weapon with custom Color & Material),
              Floating External Buttons (Aim, Silent, Freecam, Trigger, ESP)
]]

if getgenv and getgenv().OcelHubLoaded then
    pcall(function()
        if game:GetService("CoreGui"):FindFirstChild("OcelHubUI") then
            game:GetService("CoreGui").OcelHubUI:Destroy()
        end
    end)
end
if getgenv then getgenv().OcelHubLoaded = true end

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Safe Parent for Delta / Mobile
local function getGuiParent()
    local ok, res = pcall(function()
        if gethui then return gethui() end
        return CoreGui
    end)
    if ok and res then return res end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Config State
local Config = {
    ESP = {
        Enabled = false,
        Boxes = true,
        Skeleton = true,
        Names = true,
        HP = true,
        Weapon = true,
        Armor = true,
        Icons = true,
        Bots = false,
        Sleepers = false,
        Loot = false,
        LootDistance = 600,
        LootFilters = {
            Airdrop = true,
            Crate = true,
            Backpack = true,
            Ore = false,
        },
        TeamCheck = false,
        MaxDistance = 1000,
        PlayerColor = Color3.fromRGB(255, 255, 255),
        BotColor = Color3.fromRGB(200, 200, 200),
        SleeperColor = Color3.fromRGB(140, 140, 140),
        LootColor = Color3.fromRGB(230, 230, 230),
    },
    AIM = {
        Aimbot = false,
        SilentAim = false,
        Predict = false,
        TriggerBot = false,
        ShowFOV = true,
        FOV = 120,
        Smoothness = 0.25,
        BulletSpeed = 800,
        Gravity = 196.2,
        TargetPart = "Head",
        WallCheck = false,
        TeamCheck = false,
    },
    MISC = {
        NoRecoil = false,
        NoSpread = false,
        Fullbright = false,
        FullbrightColor = Color3.fromRGB(255, 255, 255),
        CustomFog = false,
        FogColor = Color3.fromRGB(180, 180, 180),
        FogEnd = 400,
        BoostFPS = false,
        CustomFOV = false,
        FOVValue = 90,
        Freecam = false,
        FreecamSpeed = 1.5,
        BulletTracer = false,
        TracerColor = Color3.fromRGB(255, 255, 255),
        AutoHeal = false,
        HealThreshold = 55,
        AutoReload = false,
    },
    CHAMS = {
        Enemies = false,
        EnemyColor = Color3.fromRGB(255, 255, 255),
        EnemyTransparency = 0.4,
        Arms = false,
        ArmsColor = Color3.fromRGB(220, 220, 220),
        ArmsMaterial = Enum.Material.ForceField,
        Weapon = false,
        WeaponColor = Color3.fromRGB(255, 255, 255),
        WeaponMaterial = Enum.Material.Neon,
    },
    BUTTONS = {
        Aimbot = false,
        SilentAim = false,
        Freecam = false,
        TriggerBot = false,
        ESP = false,
    }
}

-- Utility: Draggable (Touch + Mouse)
local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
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
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- UI Construction (Minimalist Black & White)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OcelHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = getGuiParent()

-- Toggle Pill (Open/Close)
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "TogglePill"
TogglePill.Size = UDim2.new(0, 72, 0, 32)
TogglePill.Position = UDim2.new(0, 16, 0, 60)
TogglePill.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
TogglePill.Text = "OCEL"
TogglePill.TextColor3 = Color3.fromRGB(255, 255, 255)
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 13
TogglePill.AutoButtonColor = false
TogglePill.Parent = ScreenGui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(1, 0)
local pillStroke = Instance.new("UIStroke", TogglePill)
pillStroke.Color = Color3.fromRGB(255, 255, 255)
pillStroke.Thickness = 1.2
makeDraggable(TogglePill)

-- Main Window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 310)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -155)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(60, 60, 60)
mainStroke.Thickness = 1

-- TopBar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 36)
TopBar.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)
makeDraggable(MainFrame, TopBar)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 160, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "OCEL-HUB"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 4)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "—"
CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = TopBar

local function toggleMenu()
    MainFrame.Visible = not MainFrame.Visible
end
TogglePill.MouseButton1Click:Connect(toggleMenu)
CloseBtn.MouseButton1Click:Connect(toggleMenu)

-- Tab Bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(0, 100, 1, -44)
TabBar.Position = UDim2.new(0, 8, 0, 40)
TabBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 8)
local tabLayout = Instance.new("UIListLayout", TabBar)
tabLayout.Padding = UDim.new(0, 4)
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local tabPad = Instance.new("UIPadding", TabBar)
tabPad.PaddingTop = UDim.new(0, 6)

-- Content Container
local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -122, 1, -44)
ContentHolder.Position = UDim2.new(0, 114, 0, 40)
ContentHolder.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 8)

local Tabs = {}
local TabButtons = {}

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 88, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(160, 160, 160)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -10, 1, -10)
    scroll.Position = UDim2.new(0, 5, 0, 5)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Visible = false
    scroll.Parent = ContentHolder

    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 6)
    local pad = Instance.new("UIPadding", scroll)
    pad.PaddingRight = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        for tName, tScroll in pairs(Tabs) do
            tScroll.Visible = (tName == name)
        end
        for bName, bObj in pairs(TabButtons) do
            if bName == name then
                bObj.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                bObj.TextColor3 = Color3.fromRGB(10, 10, 10)
            else
                bObj.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
                bObj.TextColor3 = Color3.fromRGB(160, 160, 160)
            end
        end
    end)

    Tabs[name] = scroll
    TabButtons[name] = btn
    return scroll
end

-- UI Component Builders
local ToggleUpdaters = {}

local function addToggle(parent, text, default, callback, keyId)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(235, 235, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local box = Instance.new("TextButton")
    box.Size = UDim2.new(0, 38, 0, 20)
    box.Position = UDim2.new(1, -46, 0.5, -10)
    box.BackgroundColor3 = default and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 40, 40)
    box.Text = ""
    box.AutoButtonColor = false
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(1, 0)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = default and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    dot.BackgroundColor3 = default and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(180, 180, 180)
    dot.Parent = box
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local state = default
    local function setState(val)
        state = val
        box.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 40, 40)
        dot.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        dot.BackgroundColor3 = state and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(180, 180, 180)
        callback(state)
    end

    box.MouseButton1Click:Connect(function()
        setState(not state)
    end)

    if keyId then
        ToggleUpdaters[keyId] = setState
    end
    return setState
end

local function addSlider(parent, text, minVal, maxVal, default, step, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 20)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default)
    lbl.TextColor3 = Color3.fromRGB(235, 235, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 28)
    bar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    bar.Parent = row
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function update(input)
        local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local raw = minVal + (maxVal - minVal) * rel
        local val = math.floor(raw / step + 0.5) * step
        val = math.clamp(val, minVal, maxVal)
        fill.Size = UDim2.new((val - minVal) / (maxVal - minVal), 0, 1, 0)
        lbl.Text = text .. ": " .. string.format(step < 1 and "%.2f" or "%d", val)
        callback(val)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function addColorPresets(parent, text, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 120, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local colors = {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(255, 70, 70),
        Color3.fromRGB(80, 255, 120),
        Color3.fromRGB(80, 170, 255),
        Color3.fromRGB(255, 210, 70),
        Color3.fromRGB(190, 90, 255),
    }
    for i, c in ipairs(colors) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 18, 0, 18)
        btn.Position = UDim2.new(1, -24 * (#colors - i + 1), 0.5, -9)
        btn.BackgroundColor3 = c
        btn.Text = ""
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
        btn.MouseButton1Click:Connect(function() callback(c) end)
    end
end

local function addMaterialPicker(parent, text, callback)
    local mats = { Enum.Material.ForceField, Enum.Material.Neon, Enum.Material.Glass, Enum.Material.SmoothPlastic, Enum.Material.Metal }
    local idx = 1
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
    btn.Text = text .. ": " .. mats[idx].Name
    btn.TextColor3 = Color3.fromRGB(240, 240, 240)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        idx = (idx % #mats) + 1
        btn.Text = text .. ": " .. mats[idx].Name
        callback(mats[idx])
    end)
end

-- Create Tabs
local TabESP = createTab("ESP")
local TabAIM = createTab("AIM")
local TabMISC = createTab("MISC")
local TabCHAMS = createTab("CHAMS")
local TabBTNS = createTab("BUTTONS")

-- Activate first tab
TabESP.Visible = true
TabButtons["ESP"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TabButtons["ESP"].TextColor3 = Color3.fromRGB(10, 10, 10)

-- Populate ESP Tab
addToggle(TabESP, "ESP Master", Config.ESP.Enabled, function(v) Config.ESP.Enabled = v end, "ESP")
addToggle(TabESP, "Boxes", Config.ESP.Boxes, function(v) Config.ESP.Boxes = v end)
addToggle(TabESP, "Skeleton", Config.ESP.Skeleton, function(v) Config.ESP.Skeleton = v end)
addToggle(TabESP, "Names & Distance", Config.ESP.Names, function(v) Config.ESP.Names = v end)
addToggle(TabESP, "HP Bar", Config.ESP.HP, function(v) Config.ESP.HP = v end)
addToggle(TabESP, "Weapon & Armor", Config.ESP.Weapon, function(v) Config.ESP.Weapon = v; Config.ESP.Armor = v end)
addToggle(TabESP, "Weapon/Armor Icons", Config.ESP.Icons, function(v) Config.ESP.Icons = v end)
addToggle(TabESP, "Bots / NPC ESP", Config.ESP.Bots, function(v) Config.ESP.Bots = v end)
addToggle(TabESP, "Sleepers ESP", Config.ESP.Sleepers, function(v) Config.ESP.Sleepers = v end)
addToggle(TabESP, "Loot / Airdrops ESP", Config.ESP.Loot, function(v) Config.ESP.Loot = v end)
addToggle(TabESP, "Filter: Airdrops (SupplyDrop)", Config.ESP.LootFilters.Airdrop, function(v) Config.ESP.LootFilters.Airdrop = v end)
addToggle(TabESP, "Filter: Crates", Config.ESP.LootFilters.Crate, function(v) Config.ESP.LootFilters.Crate = v end)
addToggle(TabESP, "Filter: Backpacks / Loot", Config.ESP.LootFilters.Backpack, function(v) Config.ESP.LootFilters.Backpack = v end)
addToggle(TabESP, "Filter: Ore / Nodes", Config.ESP.LootFilters.Ore, function(v) Config.ESP.LootFilters.Ore = v end)
addSlider(TabESP, "Loot Distance", 50, 2000, Config.ESP.LootDistance, 50, function(v) Config.ESP.LootDistance = v end)
addSlider(TabESP, "Player Distance", 100, 2000, Config.ESP.MaxDistance, 50, function(v) Config.ESP.MaxDistance = v end)

-- Populate AIM Tab
addToggle(TabAIM, "Aimbot", Config.AIM.Aimbot, function(v) Config.AIM.Aimbot = v end, "Aimbot")
addToggle(TabAIM, "Silent Aim", Config.AIM.SilentAim, function(v) Config.AIM.SilentAim = v end, "SilentAim")
addToggle(TabAIM, "Prediction", Config.AIM.Predict, function(v) Config.AIM.Predict = v end)
addToggle(TabAIM, "TriggerBot", Config.AIM.TriggerBot, function(v) Config.AIM.TriggerBot = v end, "TriggerBot")
addToggle(TabAIM, "Show FOV Circle", Config.AIM.ShowFOV, function(v) Config.AIM.ShowFOV = v end)
addToggle(TabAIM, "Wall Check", Config.AIM.WallCheck, function(v) Config.AIM.WallCheck = v end)
addToggle(TabAIM, "Team Check", Config.AIM.TeamCheck, function(v) Config.AIM.TeamCheck = v end)
addSlider(TabAIM, "FOV Radius", 30, 400, Config.AIM.FOV, 5, function(v) Config.AIM.FOV = v end)
addSlider(TabAIM, "Smoothness", 0.05, 1, Config.AIM.Smoothness, 0.05, function(v) Config.AIM.Smoothness = v end)
addSlider(TabAIM, "Bullet Speed", 200, 2000, Config.AIM.BulletSpeed, 50, function(v) Config.AIM.BulletSpeed = v end)

-- Populate MISC Tab
addToggle(TabMISC, "No Recoil", Config.MISC.NoRecoil, function(v) Config.MISC.NoRecoil = v end)
addToggle(TabMISC, "No Spread", Config.MISC.NoSpread, function(v) Config.MISC.NoSpread = v end)
addToggle(TabMISC, "Fullbright", Config.MISC.Fullbright, function(v) Config.MISC.Fullbright = v end)
addColorPresets(TabMISC, "Fullbright Color", function(c) Config.MISC.FullbrightColor = c end)
addToggle(TabMISC, "Custom Fog", Config.MISC.CustomFog, function(v) Config.MISC.CustomFog = v end)
addColorPresets(TabMISC, "Fog Color", function(c) Config.MISC.FogColor = c end)
addSlider(TabMISC, "Fog End", 50, 2000, Config.MISC.FogEnd, 50, function(v) Config.MISC.FogEnd = v end)
addToggle(TabMISC, "Boost FPS", Config.MISC.BoostFPS, function(v) Config.MISC.BoostFPS = v end)
addToggle(TabMISC, "Custom FOV", Config.MISC.CustomFOV, function(v) Config.MISC.CustomFOV = v end)
addSlider(TabMISC, "Camera FOV", 60, 120, Config.MISC.FOVValue, 1, function(v) Config.MISC.FOVValue = v end)
addToggle(TabMISC, "Freecam", Config.MISC.Freecam, function(v) Config.MISC.Freecam = v end, "Freecam")
addSlider(TabMISC, "Freecam Speed", 0.5, 5, Config.MISC.FreecamSpeed, 0.25, function(v) Config.MISC.FreecamSpeed = v end)
addToggle(TabMISC, "Bullet Tracer", Config.MISC.BulletTracer, function(v) Config.MISC.BulletTracer = v end)
addColorPresets(TabMISC, "Tracer Color", function(c) Config.MISC.TracerColor = c end)
addToggle(TabMISC, "Auto Heal", Config.MISC.AutoHeal, function(v) Config.MISC.AutoHeal = v end)
addSlider(TabMISC, "Heal Threshold HP", 10, 90, Config.MISC.HealThreshold, 5, function(v) Config.MISC.HealThreshold = v end)
addToggle(TabMISC, "Auto Reload", Config.MISC.AutoReload, function(v) Config.MISC.AutoReload = v end)

-- Populate CHAMS Tab
addToggle(TabCHAMS, "Enemy Chams", Config.CHAMS.Enemies, function(v) Config.CHAMS.Enemies = v end)
addColorPresets(TabCHAMS, "Enemy Color", function(c) Config.CHAMS.EnemyColor = c end)
addToggle(TabCHAMS, "My Arms Chams", Config.CHAMS.Arms, function(v) Config.CHAMS.Arms = v end)
addColorPresets(TabCHAMS, "Arms Color", function(c) Config.CHAMS.ArmsColor = c end)
addMaterialPicker(TabCHAMS, "Arms Material", function(m) Config.CHAMS.ArmsMaterial = m end)
addToggle(TabCHAMS, "My Weapon Chams", Config.CHAMS.Weapon, function(v) Config.CHAMS.Weapon = v end)
addColorPresets(TabCHAMS, "Weapon Color", function(c) Config.CHAMS.WeaponColor = c end)
addMaterialPicker(TabCHAMS, "Weapon Material", function(m) Config.CHAMS.WeaponMaterial = m end)

-- External Floating Buttons
local FloatingButtons = {}
local function createFloatingButton(label, keyId, defaultPos, getter, setter)
    local btn = Instance.new("TextButton")
    btn.Name = "Float_" .. keyId
    btn.Size = UDim2.new(0, 62, 0, 62)
    btn.Position = defaultPos
    btn.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    btn.BackgroundTransparency = 0.15
    btn.Text = label
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Visible = false
    btn.Parent = ScreenGui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local st = Instance.new("UIStroke", btn)
    st.Color = Color3.fromRGB(110, 110, 110)
    st.Thickness = 1.5
    makeDraggable(btn)

    local function syncVisual()
        local active = getter()
        st.Color = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(90, 90, 90)
        btn.BackgroundColor3 = active and Color3.fromRGB(35, 35, 35) or Color3.fromRGB(12, 12, 12)
    end

    btn.MouseButton1Click:Connect(function()
        local nextVal = not getter()
        setter(nextVal)
        if ToggleUpdaters[keyId] then
            ToggleUpdaters[keyId](nextVal)
        end
        syncVisual()
    end)

    FloatingButtons[keyId] = { Button = btn, Sync = syncVisual }
    return btn
end

createFloatingButton("AIM", "Aimbot", UDim2.new(1, -85, 0.35, 0), function() return Config.AIM.Aimbot end, function(v) Config.AIM.Aimbot = v end)
createFloatingButton("SILENT", "SilentAim", UDim2.new(1, -85, 0.48, 0), function() return Config.AIM.SilentAim end, function(v) Config.AIM.SilentAim = v end)
createFloatingButton("FREE\nCAM", "Freecam", UDim2.new(1, -85, 0.61, 0), function() return Config.MISC.Freecam end, function(v) Config.MISC.Freecam = v end)
createFloatingButton("TRIG", "TriggerBot", UDim2.new(1, -155, 0.48, 0), function() return Config.AIM.TriggerBot end, function(v) Config.AIM.TriggerBot = v end)
createFloatingButton("ESP", "ESP", UDim2.new(1, -155, 0.35, 0), function() return Config.ESP.Enabled end, function(v) Config.ESP.Enabled = v end)

addToggle(TabBTNS, "Button: Aimbot", false, function(v) FloatingButtons.Aimbot.Button.Visible = v; FloatingButtons.Aimbot.Sync() end)
addToggle(TabBTNS, "Button: Silent Aim", false, function(v) FloatingButtons.SilentAim.Button.Visible = v; FloatingButtons.SilentAim.Sync() end)
addToggle(TabBTNS, "Button: Freecam", false, function(v) FloatingButtons.Freecam.Button.Visible = v; FloatingButtons.Freecam.Sync() end)
addToggle(TabBTNS, "Button: TriggerBot", false, function(v) FloatingButtons.TriggerBot.Button.Visible = v; FloatingButtons.TriggerBot.Sync() end)
addToggle(TabBTNS, "Button: ESP", false, function(v) FloatingButtons.ESP.Button.Visible = v; FloatingButtons.ESP.Sync() end)

-- ============================================================================
-- CORE LOGIC: ESP, AIM, MISC, CHAMS
-- ============================================================================

local hasDrawing = pcall(function() return Drawing.new("Line") end)
local FOVCircle = hasDrawing and Drawing.new("Circle") or nil
if FOVCircle then
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Thickness = 1
    FOVCircle.NumSides = 64
    FOVCircle.Filled = false
    FOVCircle.Transparency = 0.7
end

-- Helper: Get Character Info (Weapon, Armor, Icon)
local function getEquipmentInfo(char)
    local weaponName, armorName, iconId = "None", "None", ""
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") then
            weaponName = child.Name
            if child.TextureId and child.TextureId ~= "" then
                iconId = child.TextureId
            end
        elseif child:IsA("Accessory") or child:IsA("Model") then
            local n = child.Name:lower()
            if n:find("armor") or n:find("vest") or n:find("helmet") or n:find("chest") or n:find("hazmat") then
                armorName = child.Name
            end
        end
    end
    return weaponName, armorName, iconId
end

-- ESP Pool
local ESPCache = {}
local function createESPObject()
    if not hasDrawing then return nil end
    local obj = {
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text"),
        Info = Drawing.new("Text"),
        HPBar = Drawing.new("Line"),
        HPBack = Drawing.new("Line"),
        Skeleton = {},
    }
    obj.Box.Thickness = 1
    obj.Box.Filled = false
    obj.Name.Size = 13
    obj.Name.Center = true
    obj.Name.Outline = true
    obj.Info.Size = 11
    obj.Info.Center = true
    obj.Info.Outline = true
    obj.HPBack.Thickness = 3
    obj.HPBack.Color = Color3.fromRGB(15, 15, 15)
    obj.HPBar.Thickness = 2
    for i = 1, 14 do
        local l = Drawing.new("Line")
        l.Thickness = 1
        table.insert(obj.Skeleton, l)
    end
    return obj
end

local function hideESP(obj)
    if not obj then return end
    obj.Box.Visible = false
    obj.Name.Visible = false
    obj.Info.Visible = false
    obj.HPBar.Visible = false
    obj.HPBack.Visible = false
    for _, l in ipairs(obj.Skeleton) do l.Visible = false end
end

local R15Pairs = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}

-- Icon Billboard Cache
local IconBillboards = {}
local function updateIconBillboard(char, show, iconId)
    local head = char:FindFirstChild("Head")
    if not head then return end
    local bb = IconBillboards[char]
    if not show or iconId == "" then
        if bb then bb.Enabled = false end
        return
    end
    if not bb then
        bb = Instance.new("BillboardGui")
        bb.Name = "OcelIcon"
        bb.Size = UDim2.new(0, 28, 0, 28)
        bb.StudsOffset = Vector3.new(0, 2.8, 0)
        bb.AlwaysOnTop = true
        bb.Parent = head
        local img = Instance.new("ImageLabel", bb)
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Fit
        IconBillboards[char] = bb
    end
    bb.Enabled = true
    bb:FindFirstChildOfClass("ImageLabel").Image = iconId
end

-- World / Loot / Bots / Sleepers Scanner (throttled)
local WorldTargets = { Bots = {}, Sleepers = {}, Loot = {} }
task.spawn(function()
    while task.wait(1.2) do
        local bots, sleepers, loot = {}, {}, {}
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("Model") and not Players:GetPlayerFromCharacter(inst) then
                local n = inst.Name:lower()
                local hum = inst:FindFirstChildOfClass("Humanoid")
                local root = inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart
                if hum and root and hum.Health > 0 then
                    if n:find("sleeper") or inst:GetAttribute("Sleeper") then
                        table.insert(sleepers, inst)
                    else
                        table.insert(bots, inst)
                    end
                elseif Config.ESP.Loot then
                    local cat = nil
                    if Config.ESP.LootFilters.Airdrop and (n:find("supplydrop") or n:find("airdrop")) then
                        cat = "Airdrop"
                    elseif Config.ESP.LootFilters.Crate and (n:find("crate") or n:find("military") or n:find("elite")) then
                        cat = "Crate"
                    elseif Config.ESP.LootFilters.Backpack and (n:find("backpack") or n:find("loot") or n:find("stash")) then
                        cat = "Loot"
                    elseif Config.ESP.LootFilters.Ore and (n:find("ore") or n:find("sulfur") or n:find("metal") or n:find("stone")) then
                        cat = "Ore"
                    end
                    if cat then
                        local posPart = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
                        if posPart then
                            table.insert(loot, { Model = inst, Part = posPart, Category = cat })
                        end
                    end
                end
            end
        end
        WorldTargets.Bots = bots
        WorldTargets.Sleepers = sleepers
        WorldTargets.Loot = loot
    end
end)

-- Aimbot Target Finder
local function getClosestTarget()
    local bestTarget, bestDist = nil, Config.AIM.FOV
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            if Config.AIM.TeamCheck and plr.Team == LocalPlayer.Team then continue end
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local part = plr.Character:FindFirstChild(Config.AIM.TargetPart) or plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < bestDist then
                        if Config.AIM.WallCheck then
                            local rayParams = RaycastParams.new()
                            rayParams.FilterType = Enum.RaycastFilterType.Exclude
                            rayParams.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
                            local res = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, rayParams)
                            if res and not res.Instance:IsDescendantOf(plr.Character) then
                                continue
                            end
                        end
                        bestDist = dist
                        bestTarget = part
                    end
                end
            end
        end
    end
    return bestTarget
end

local function predictPosition(part)
    if not Config.AIM.Predict then return part.Position end
    local dist = (part.Position - Camera.CFrame.Position).Magnitude
    local t = dist / Config.AIM.BulletSpeed
    local vel = part.AssemblyLinearVelocity or Vector3.zero
    local drop = 0.5 * Config.AIM.Gravity * (t * t)
    return part.Position + vel * t + Vector3.new(0, drop * 0.15, 0)
end

-- Silent Aim Hook (Safe pcall for Delta)
pcall(function()
    if hookmetamethod and newcclosure then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            if Config.AIM.SilentAim and not checkcaller() and self == Workspace and method == "Raycast" then
                local target = getClosestTarget()
                if target and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
                    local aimPos = predictPosition(target)
                    args[2] = (aimPos - args[1]).Unit * args[2].Magnitude
                    return oldNamecall(self, unpack(args))
                end
            end
            return oldNamecall(self, ...)
        end))
    end
end)

-- No Recoil / No Spread (getgc scanner)
task.spawn(function()
    while task.wait(2) do
        if (Config.MISC.NoRecoil or Config.MISC.NoSpread) and getgc then
            pcall(function()
                for _, v in ipairs(getgc(true)) do
                    if type(v) == "table" then
                        if Config.MISC.NoRecoil then
                            if rawget(v, "Recoil") ~= nil then rawset(v, "Recoil", 0) end
                            if rawget(v, "recoil") ~= nil then rawset(v, "recoil", 0) end
                            if rawget(v, "RecoilX") ~= nil then rawset(v, "RecoilX", 0) end
                            if rawget(v, "RecoilY") ~= nil then rawset(v, "RecoilY", 0) end
                        end
                        if Config.MISC.NoSpread then
                            if rawget(v, "Spread") ~= nil then rawset(v, "Spread", 0) end
                            if rawget(v, "spread") ~= nil then rawset(v, "spread", 0) end
                        end
                    end
                end
            end)
        end
    end
end)

-- Boost FPS
local fpsApplied = false
local function applyBoostFPS()
    if fpsApplied then return end
    fpsApplied = true
    Lighting.GlobalShadows = false
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj.Transparency = 1
        end
    end
end

-- Freecam State
local freecamActive = false
local freecamCF = CFrame.new()

-- Auto Heal & Auto Reload
task.spawn(function()
    while task.wait(0.35) do
        local char = LocalPlayer.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if Config.MISC.AutoHeal and hum and hum.Health > 0 and hum.Health < Config.MISC.HealThreshold then
            for _, container in ipairs({ char, LocalPlayer.Backpack }) do
                for _, item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") then
                        local n = item.Name:lower()
                        if n:find("bandage") or n:find("medkit") or n:find("syringe") or n:find("heal") then
                            hum:EquipTool(item)
                            pcall(function() item:Activate() end)
                            break
                        end
                    end
                end
            end
        end
        if Config.MISC.AutoReload then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then
                local ammo = tool:GetAttribute("Ammo") or (tool:FindFirstChild("Ammo") and tool.Ammo.Value)
                if type(ammo) == "number" and ammo <= 0 and VirtualInputManager then
                    pcall(function()
                        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
                        task.wait(0.05)
                        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
                    end)
                end
            end
        end
    end

    -- World ESP: Bots, Sleepers, Loot
    for _, t in pairs(WorldESPCache) do t.Visible = false end
    if Config.ESP.Enabled then
        if Config.ESP.Bots then
            for _, bot in ipairs(WorldTargets.Bots) do
                local root = bot:FindFirstChild("HumanoidRootPart") or bot.PrimaryPart
                if root then
                    local dist = (root.Position - Camera.CFrame.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                    if onScreen and pos.Z > 0.1 and dist <= Config.ESP.MaxDistance then
                        local t = getWorldText(bot, Config.ESP.BotColor)
                        if t then
                            t.Visible = true
                            t.Text = string.format("[BOT] %s [%dm]", bot.Name, math.floor(dist))
                            t.Position = Vector2.new(pos.X, pos.Y)
                        end
                    end
                end
            end
        end
        if Config.ESP.Sleepers then
            for _, slp in ipairs(WorldTargets.Sleepers) do
                local root = slp:FindFirstChild("HumanoidRootPart") or slp.PrimaryPart
                if root then
                    local dist = (root.Position - Camera.CFrame.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                    if onScreen and pos.Z > 0.1 and dist <= Config.ESP.MaxDistance then
                        local t = getWorldText(slp, Config.ESP.SleeperColor)
                        if t then
                            t.Visible = true
                            t.Text = string.format("[SLEEPER] %s [%dm]", slp.Name, math.floor(dist))
                            t.Position = Vector2.new(pos.X, pos.Y)
                        end
                    end
                end
            end
        end
        if Config.ESP.Loot then
            for _, item in ipairs(WorldTargets.Loot) do
                if item.Part and item.Part.Parent then
                    local dist = (item.Part.Position - Camera.CFrame.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(item.Part.Position)
                    if onScreen and pos.Z > 0.1 and dist <= Config.ESP.LootDistance then
                        local t = getWorldText(item.Model, Config.ESP.LootColor)
                        if t then
                            t.Visible = true
                            t.Text = string.format("[%s] %s [%dm]", item.Category, item.Model.Name, math.floor(dist))
                            t.Position = Vector2.new(pos.X, pos.Y)
                        end
                    end
                end
            end
        end
    end
    end)
end)

-- Bullet Tracer
UserInputService.InputBegan:Connect(function(input, gp)
    if gp or not Config.MISC.BulletTracer then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local origin = Camera.CFrame.Position + Camera.CFrame.LookVector * 2
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
        local res = Workspace:Raycast(Camera.CFrame.Position, Camera.CFrame.LookVector * 600, rayParams)
        local hitPos = res and res.Position or (Camera.CFrame.Position + Camera.CFrame.LookVector * 600)

        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.Material = Enum.Material.Neon
        p.Color = Config.MISC.TracerColor
        local dist = (hitPos - origin).Magnitude
        p.Size = Vector3.new(0.08, 0.08, dist)
        p.CFrame = CFrame.lookAt(origin, hitPos) * CFrame.new(0, 0, -dist / 2)
        p.Parent = Workspace
        task.delay(0.25, function() p:Destroy() end)
    end
end)

-- Chams Updater
local function applyChamsToModel(model, enabled, color, material, transparency)
    if not model then return end
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            if enabled then
                part.Color = color
                if material then part.Material = material end
                if transparency then part.Transparency = transparency end
            end
        end
    end
end

-- Main Render Loop
local WorldESPCache = {}
local function getWorldText(key, color)
    if not hasDrawing then return nil end
    if not WorldESPCache[key] then
        local t = Drawing.new("Text")
        t.Size = 13
        t.Center = true
        t.Outline = true
        t.Color = color
        t.Visible = false
        WorldESPCache[key] = t
    end
    return WorldESPCache[key]
end

RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then return end
    pcall(function()
    -- FOV Circle
    if FOVCircle then
        FOVCircle.Visible = Config.AIM.ShowFOV and (Config.AIM.Aimbot or Config.AIM.SilentAim)
        FOVCircle.Radius = Config.AIM.FOV
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end

    -- Custom FOV
    if Config.MISC.CustomFOV then
        Camera.FieldOfView = Config.MISC.FOVValue
    end

    -- Fullbright & Fog
    if Config.MISC.Fullbright then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Config.MISC.FullbrightColor
        Lighting.OutdoorAmbient = Config.MISC.FullbrightColor
    end
    if Config.MISC.CustomFog then
        Lighting.FogEnd = Config.MISC.FogEnd
        Lighting.FogColor = Config.MISC.FogColor
    end
    if Config.MISC.BoostFPS then
        applyBoostFPS()
    end

    -- Freecam
    if Config.MISC.Freecam then
        if not freecamActive then
            freecamActive = true
            freecamCF = Camera.CFrame
            Camera.CameraType = Enum.CameraType.Scriptable
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.Anchored = true
            end
        end
        local move = Vector3.zero
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.MoveDirection.Magnitude > 0 then
            move = move + Camera.CFrame.LookVector * Config.MISC.FreecamSpeed
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector * Config.MISC.FreecamSpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector * Config.MISC.FreecamSpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector * Config.MISC.FreecamSpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector * Config.MISC.FreecamSpeed end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, Config.MISC.FreecamSpeed, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, Config.MISC.FreecamSpeed, 0) end
        freecamCF = CFrame.new(freecamCF.Position + move) * Camera.CFrame.Rotation
        Camera.CFrame = freecamCF
    elseif freecamActive then
        freecamActive = false
        Camera.CameraType = Enum.CameraType.Custom
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Anchored = false
        end
    end

    -- Aimbot
    if Config.AIM.Aimbot then
        local target = getClosestTarget()
        if target then
            local aimPos = predictPosition(target)
            local targetCF = CFrame.lookAt(Camera.CFrame.Position, aimPos)
            Camera.CFrame = Camera.CFrame:Lerp(targetCF, Config.AIM.Smoothness)
        end
    end

    -- TriggerBot
    if Config.AIM.TriggerBot then
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
        local res = Workspace:Raycast(Camera.CFrame.Position, Camera.CFrame.LookVector * 500, rayParams)
        if res and res.Instance then
            local model = res.Instance:FindFirstAncestorOfClass("Model")
            local plr = model and Players:GetPlayerFromCharacter(model)
            if plr and plr ~= LocalPlayer and (not Config.AIM.TeamCheck or plr.Team ~= LocalPlayer.Team) then
                if mouse1click then pcall(mouse1click) end
            end
        end
    end

    -- Viewmodel Chams (Arms & Weapon)
    if Config.CHAMS.Arms or Config.CHAMS.Weapon then
        local vm = Camera:FindFirstChild("Viewmodel") or Camera:FindFirstChildWhichIsA("Model")
        if vm then
            for _, child in ipairs(vm:GetChildren()) do
                local n = child.Name:lower()
                if Config.CHAMS.Arms and (n:find("arm") or n:find("hand")) then
                    applyChamsToModel(child, true, Config.CHAMS.ArmsColor, Config.CHAMS.ArmsMaterial)
                elseif Config.CHAMS.Weapon and not (n:find("arm") or n:find("hand")) then
                    applyChamsToModel(child, true, Config.CHAMS.WeaponColor, Config.CHAMS.WeaponMaterial)
                end
            end
        end
    end

    -- Player ESP & Enemy Chams
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        local esp = ESPCache[plr]
        if not esp and hasDrawing then
            esp = createESPObject()
            ESPCache[plr] = esp
        end

        if not char or not Config.ESP.Enabled or (Config.ESP.TeamCheck and plr.Team == LocalPlayer.Team) then
            hideESP(esp)
            if char then updateIconBillboard(char, false, "") end
            continue
        end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then
            hideESP(esp)
            updateIconBillboard(char, false, "")
            continue
        end

        -- Enemy Chams
        local hl = char:FindFirstChild("OcelCham")
        if Config.CHAMS.Enemies then
            if not hl then
                hl = Instance.new("Highlight", char)
                hl.Name = "OcelCham"
            end
            hl.FillColor = Config.CHAMS.EnemyColor
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.FillTransparency = Config.CHAMS.EnemyTransparency
        elseif hl then
            hl:Destroy()
        end

        local dist = (root.Position - Camera.CFrame.Position).Magnitude
        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
        if not onScreen or pos.Z <= 0.1 or dist > Config.ESP.MaxDistance then
            hideESP(esp)
            updateIconBillboard(char, false, "")
            continue
        end

        local h = math.clamp(2200 / pos.Z, 18, 220)
        local w = h * 0.6
        local x, y = pos.X - w / 2, pos.Y - h / 2

        if esp then
            esp.Box.Visible = Config.ESP.Boxes
            esp.Box.Size = Vector2.new(w, h)
            esp.Box.Position = Vector2.new(x, y)
            esp.Box.Color = Config.ESP.PlayerColor

            esp.Name.Visible = Config.ESP.Names
            esp.Name.Text = string.format("%s [%dm]", plr.Name, math.floor(dist))
            esp.Name.Position = Vector2.new(pos.X, y - 16)
            esp.Name.Color = Config.ESP.PlayerColor

            local weap, armor, iconId = getEquipmentInfo(char)
            esp.Info.Visible = Config.ESP.Weapon
            esp.Info.Text = string.format("%s | %s", weap, armor)
            esp.Info.Position = Vector2.new(pos.X, y + h + 2)
            esp.Info.Color = Color3.fromRGB(200, 200, 200)
            updateIconBillboard(char, Config.ESP.Icons, iconId)

            local hpFrac = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            esp.HPBack.Visible = Config.ESP.HP
            esp.HPBack.From = Vector2.new(x - 5, y)
            esp.HPBack.To = Vector2.new(x - 5, y + h)
            esp.HPBar.Visible = Config.ESP.HP
            esp.HPBar.From = Vector2.new(x - 5, y + h)
            esp.HPBar.To = Vector2.new(x - 5, y + h - (h * hpFrac))
            esp.HPBar.Color = Color3.fromRGB(255 * (1 - hpFrac), 255 * hpFrac, 80)

            -- Skeleton
            for i, pair in ipairs(R15Pairs) do
                local line = esp.Skeleton[i]
                if Config.ESP.Skeleton then
                    local p1 = char:FindFirstChild(pair[1])
                    local p2 = char:FindFirstChild(pair[2])
                    if p1 and p2 then
                        local v1, on1 = Camera:WorldToViewportPoint(p1.Position)
                        local v2, on2 = Camera:WorldToViewportPoint(p2.Position)
                        if on1 and on2 then
                            line.Visible = true
                            line.From = Vector2.new(v1.X, v1.Y)
                            line.To = Vector2.new(v2.X, v2.Y)
                            line.Color = Config.ESP.PlayerColor
                        else
                            line.Visible = false
                        end
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            end
        end
    end

    -- World ESP: Bots, Sleepers, Loot
    for _, t in pairs(WorldESPCache) do t.Visible = false end
    if Config.ESP.Enabled then
        if Config.ESP.Bots then
            for _, bot in ipairs(WorldTargets.Bots) do
                local root = bot:FindFirstChild("HumanoidRootPart") or bot.PrimaryPart
                if root then
                    local dist = (root.Position - Camera.CFrame.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                    if onScreen and pos.Z > 0.1 and dist <= Config.ESP.MaxDistance then
                        local t = getWorldText(bot, Config.ESP.BotColor)
                        if t then
                            t.Visible = true
                            t.Text = string.format("[BOT] %s [%dm]", bot.Name, math.floor(dist))
                            t.Position = Vector2.new(pos.X, pos.Y)
                        end
                    end
                end
            end
        end
        if Config.ESP.Sleepers then
            for _, slp in ipairs(WorldTargets.Sleepers) do
                local root = slp:FindFirstChild("HumanoidRootPart") or slp.PrimaryPart
                if root then
                    local dist = (root.Position - Camera.CFrame.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                    if onScreen and pos.Z > 0.1 and dist <= Config.ESP.MaxDistance then
                        local t = getWorldText(slp, Config.ESP.SleeperColor)
                        if t then
                            t.Visible = true
                            t.Text = string.format("[SLEEPER] %s [%dm]", slp.Name, math.floor(dist))
                            t.Position = Vector2.new(pos.X, pos.Y)
                        end
                    end
                end
            end
        end
        if Config.ESP.Loot then
            for _, item in ipairs(WorldTargets.Loot) do
                if item.Part and item.Part.Parent then
                    local dist = (item.Part.Position - Camera.CFrame.Position).Magnitude
                    local pos, onScreen = Camera:WorldToViewportPoint(item.Part.Position)
                    if onScreen and pos.Z > 0.1 and dist <= Config.ESP.LootDistance then
                        local t = getWorldText(item.Model, Config.ESP.LootColor)
                        if t then
                            t.Visible = true
                            t.Text = string.format("[%s] %s [%dm]", item.Category, item.Model.Name, math.floor(dist))
                            t.Position = Vector2.new(pos.X, pos.Y)
                        end
                    end
                end
            end
        end
    end
    end)
end)
