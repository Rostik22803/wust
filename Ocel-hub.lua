-- Ocel-hub | Mobile Minimalist B&W | Target: Wust (Scripts_71708781066165.rbxlx)
-- Execution: loadstring / executor autoexec or direct run

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================================
-- TUNABLES / STATE
-- ============================================================================
local State = {
    MenuOpen = true,
    ActiveTab = "ESP",

    ESP = {
        Enabled = false,
        Boxes = true,
        Skeleton = false,
        Names = true,
        Health = true,
        Weapon = true,
        Armor = true,
        Icons = true,
        Bots = true,
        Sleepers = true,
        Loot = false,
        Airdrops = true,
        MaxDistance = 1200,
        LootFilter = {
            Military = true,
            Medical = true,
            Supply = true,
            Crate = true,
        },
    },

    Aim = {
        Aimbot = false,
        SilentAim = false,
        Predict = true,
        TriggerBot = false,
        FOV = 140,
        ShowFOV = true,
        Smooth = 0.25,
        TargetPart = "Head",
        BulletSpeed = 950,
    },

    Misc = {
        NoRecoil = false,
        NoSpread = false,
        Fullbright = false,
        FullbrightColor = Color3.fromRGB(255, 255, 255),
        CustomFog = false,
        FogColor = Color3.fromRGB(180, 180, 180),
        FogEnd = 800,
        BoostFPS = false,
        CustomFOV = false,
        FOVValue = 90,
        FreeCam = false,
        FreeCamSpeed = 1.2,
        BulletTracer = false,
        TracerColor = Color3.fromRGB(255, 255, 255),
        AutoHeal = false,
        AutoHealThreshold = 55,
        AutoReload = false,
    },

    Chams = {
        Enemies = false,
        EnemyColor = Color3.fromRGB(255, 255, 255),
        EnemyMaterial = Enum.Material.ForceField,
        Hands = false,
        HandsColor = Color3.fromRGB(220, 220, 220),
        HandsMaterial = Enum.Material.Neon,
        Weapon = false,
        WeaponColor = Color3.fromRGB(255, 255, 255),
        WeaponMaterial = Enum.Material.Neon,
    },

    QuickButtons = {
        Aimbot = false,
        SilentAim = false,
        FreeCam = false,
        TriggerBot = false,
    },
}

-- ============================================================================
-- THEME (MINIMALIST B&W)
-- ============================================================================
local Theme = {
    Bg = Color3.fromRGB(10, 10, 10),
    Panel = Color3.fromRGB(18, 18, 18),
    Element = Color3.fromRGB(26, 26, 26),
    Border = Color3.fromRGB(52, 52, 52),
    Text = Color3.fromRGB(245, 245, 245),
    Muted = Color3.fromRGB(150, 150, 150),
    Accent = Color3.fromRGB(255, 255, 255),
    AccentText = Color3.fromRGB(10, 10, 10),
}

local ColorPresets = {
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(160, 160, 160),
    Color3.fromRGB(255, 70, 70),
    Color3.fromRGB(255, 150, 50),
    Color3.fromRGB(255, 225, 70),
    Color3.fromRGB(80, 255, 120),
    Color3.fromRGB(70, 220, 255),
    Color3.fromRGB(80, 130, 255),
    Color3.fromRGB(180, 90, 255),
    Color3.fromRGB(255, 100, 200),
}

local MaterialPresets = {
    Enum.Material.ForceField,
    Enum.Material.Neon,
    Enum.Material.SmoothPlastic,
    Enum.Material.Glass,
}

-- ============================================================================
-- HELPERS
-- ============================================================================
local function getGuiParent()
    if gethui then
        return gethui()
    end
    local ok, cg = pcall(function() return CoreGui end)
    if ok and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function makeCorner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = inst
    return c
end

local function makeStroke(inst, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ============================================================================
-- UI ROOT
-- ============================================================================
local Gui = Instance.new("ScreenGui")
Gui.Name = "OcelHub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = getGuiParent()

-- Floating Toggle Pill (Open / Hide)
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "OcelToggle"
TogglePill.Size = UDim2.new(0, 74, 0, 32)
TogglePill.Position = UDim2.new(0, 14, 0, 56)
TogglePill.BackgroundColor3 = Theme.Bg
TogglePill.Text = "OCEL"
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 13
TogglePill.TextColor3 = Theme.Text
TogglePill.AutoButtonColor = false
TogglePill.Parent = Gui
makeCorner(TogglePill, 8)
makeStroke(TogglePill, Theme.Accent, 1)
makeDraggable(TogglePill, TogglePill)

-- Main Window
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 440, 0, 310)
Main.Position = UDim2.new(0.5, -220, 0.5, -155)
Main.BackgroundColor3 = Theme.Bg
Main.Visible = State.MenuOpen
Main.Parent = Gui
makeCorner(Main, 10)
makeStroke(Main, Theme.Border, 1)

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundColor3 = Theme.Panel
Header.BorderSizePixel = 0
Header.Parent = Main
makeCorner(Header, 10)
makeDraggable(Main, Header)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "OCEL-HUB"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextColor3 = Theme.Text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(0, 28, 0, 24)
HideBtn.Position = UDim2.new(1, -34, 0.5, -12)
HideBtn.BackgroundColor3 = Theme.Element
HideBtn.Text = "—"
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 13
HideBtn.TextColor3 = Theme.Text
HideBtn.Parent = Header
makeCorner(HideBtn, 6)

local function setMenuOpen(v)
    State.MenuOpen = v
    Main.Visible = v
end
TogglePill.MouseButton1Click:Connect(function() setMenuOpen(not State.MenuOpen) end)
HideBtn.MouseButton1Click:Connect(function() setMenuOpen(false) end)

-- Tab Bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(0, 96, 1, -44)
TabBar.Position = UDim2.new(0, 6, 0, 40)
TabBar.BackgroundColor3 = Theme.Panel
TabBar.Parent = Main
makeCorner(TabBar, 8)
makeStroke(TabBar, Theme.Border, 1)

local TabList = Instance.new("UIListLayout")
TabList.Padding = UDim.new(0, 6)
TabList.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabList.Parent = TabBar

local TabPad = Instance.new("UIPadding")
TabPad.PaddingTop = UDim.new(0, 8)
TabPad.Parent = TabBar

-- Content Area
local ContentHost = Instance.new("Frame")
ContentHost.Size = UDim2.new(1, -114, 1, -44)
ContentHost.Position = UDim2.new(0, 108, 0, 40)
ContentHost.BackgroundColor3 = Theme.Panel
ContentHost.Parent = Main
makeCorner(ContentHost, 8)
makeStroke(ContentHost, Theme.Border, 1)

local Tabs = {}
local TabButtons = {}

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 34)
    btn.BackgroundColor3 = Theme.Element
    btn.Text = name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Theme.Muted
    btn.AutoButtonColor = false
    btn.Parent = TabBar
    makeCorner(btn, 6)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = Theme.Border
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Visible = (name == State.ActiveTab)
    scroll.Parent = ContentHost

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = scroll

    btn.MouseButton1Click:Connect(function()
        State.ActiveTab = name
        for tName, tFrame in pairs(Tabs) do
            tFrame.Visible = (tName == name)
        end
        for tName, tBtn in pairs(TabButtons) do
            local active = (tName == name)
            tBtn.BackgroundColor3 = active and Theme.Accent or Theme.Element
            tBtn.TextColor3 = active and Theme.AccentText or Theme.Muted
        end
    end)

    Tabs[name] = scroll
    TabButtons[name] = btn
    if name == State.ActiveTab then
        btn.BackgroundColor3 = Theme.Accent
        btn.TextColor3 = Theme.AccentText
    end
    return scroll
end

-- ============================================================================
-- UI CONTROLS BUILDERS
-- ============================================================================
local function addToggle(parent, label, getFn, setFn)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Theme.Element
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    makeCorner(row, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 34, 0, 18)
    pill.Position = UDim2.new(1, -42, 0.5, -9)
    pill.Parent = row
    makeCorner(pill, 9)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Parent = pill
    makeCorner(knob, 7)

    local function refresh()
        local on = getFn()
        pill.BackgroundColor3 = on and Theme.Accent or Theme.Bg
        knob.BackgroundColor3 = on and Theme.AccentText or Theme.Muted
        knob.Position = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    end
    refresh()

    row.MouseButton1Click:Connect(function()
        setFn(not getFn())
        refresh()
    end)
    return refresh
end

local function addStepper(parent, label, minV, maxV, step, getFn, setFn)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Theme.Element
    row.Parent = parent
    makeCorner(row, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -110, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0, 28, 0, 22)
    minus.Position = UDim2.new(1, -66, 0.5, -11)
    minus.BackgroundColor3 = Theme.Bg
    minus.Text = "-"
    minus.Font = Enum.Font.GothamBold
    minus.TextSize = 14
    minus.TextColor3 = Theme.Text
    minus.Parent = row
    makeCorner(minus, 5)

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0, 28, 0, 22)
    plus.Position = UDim2.new(1, -34, 0.5, -11)
    plus.BackgroundColor3 = Theme.Bg
    plus.Text = "+"
    plus.Font = Enum.Font.GothamBold
    plus.TextSize = 14
    plus.TextColor3 = Theme.Text
    plus.Parent = row
    makeCorner(plus, 5)

    local function refresh()
        lbl.Text = string.format("%s: %s", label, tostring(getFn()))
    end
    refresh()

    minus.MouseButton1Click:Connect(function()
        setFn(math.max(minV, getFn() - step))
        refresh()
    end)
    plus.MouseButton1Click:Connect(function()
        setFn(math.min(maxV, getFn() + step))
        refresh()
    end)
end

local function addCycler(parent, label, list, getFn, setFn, fmtFn)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Theme.Element
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    makeCorner(row, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local idx = 1
    local function refresh()
        local val = getFn()
        lbl.Text = string.format("%s: %s", label, fmtFn and fmtFn(val) or tostring(val))
    end
    refresh()

    row.MouseButton1Click:Connect(function()
        idx = (idx % #list) + 1
        setFn(list[idx])
        refresh()
    end)
end

local function addColorPicker(parent, label, getFn, setFn)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 0, 58)
    box.BackgroundColor3 = Theme.Element
    box.Parent = parent
    makeCorner(box, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -44, 0, 22)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = box

    local preview = Instance.new("Frame")
    preview.Size = UDim2.new(0, 22, 0, 14)
    preview.Position = UDim2.new(1, -32, 0, 6)
    preview.BackgroundColor3 = getFn()
    preview.Parent = box
    makeCorner(preview, 4)
    makeStroke(preview, Theme.Border, 1)

    local grid = Instance.new("Frame")
    grid.Size = UDim2.new(1, -16, 0, 24)
    grid.Position = UDim2.new(0, 8, 0, 28)
    grid.BackgroundTransparency = 1
    grid.Parent = box

    local gl = Instance.new("UIListLayout")
    gl.FillDirection = Enum.FillDirection.Horizontal
    gl.Padding = UDim.new(0, 5)
    gl.Parent = grid

    for _, col in ipairs(ColorPresets) do
        local sw = Instance.new("TextButton")
        sw.Size = UDim2.new(0, 22, 0, 22)
        sw.BackgroundColor3 = col
        sw.Text = ""
        sw.AutoButtonColor = false
        sw.Parent = grid
        makeCorner(sw, 4)
        makeStroke(sw, Theme.Border, 1)
        sw.MouseButton1Click:Connect(function()
            setFn(col)
            preview.BackgroundColor3 = col
        end)
    end
end

-- ============================================================================
-- EXTERNAL QUICK BUTTONS (OUTSIDE MENU)
-- ============================================================================
local QuickButtonsHost = Instance.new("Frame")
QuickButtonsHost.Name = "QuickButtons"
QuickButtonsHost.Size = UDim2.new(0, 0, 0, 0)
QuickButtonsHost.BackgroundTransparency = 1
QuickButtonsHost.Parent = Gui

local QuickBtnObjects = {}
local function syncQuickButton(key, label, pos, getFn, setFn)
    local btn = QuickBtnObjects[key]
    if not btn then
        btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 88, 0, 34)
        btn.Position = pos
        btn.BackgroundColor3 = Theme.Bg
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.Parent = QuickButtonsHost
        makeCorner(btn, 8)
        makeStroke(btn, Theme.Border, 1)
        makeDraggable(btn, btn)
        btn.MouseButton1Click:Connect(function()
            setFn(not getFn())
        end)
        QuickBtnObjects[key] = btn
    end
    btn.Visible = State.QuickButtons[key]
    local active = getFn()
    btn.BackgroundColor3 = active and Theme.Accent or Theme.Bg
    btn.TextColor3 = active and Theme.AccentText or Theme.Text
    btn.Text = label .. (active and " [ON]" or " [OFF]")
end

-- ============================================================================
-- POPULATE TABS
-- ============================================================================
local TabESP = createTab("ESP")
local TabAim = createTab("AIM")
local TabMisc = createTab("MISC")
local TabChams = createTab("CHAMS")

-- ESP TAB
addToggle(TabESP, "ESP Enabled", function() return State.ESP.Enabled end, function(v) State.ESP.Enabled = v end)
addToggle(TabESP, "Boxes", function() return State.ESP.Boxes end, function(v) State.ESP.Boxes = v end)
addToggle(TabESP, "Skeleton", function() return State.ESP.Skeleton end, function(v) State.ESP.Skeleton = v end)
addToggle(TabESP, "Names", function() return State.ESP.Names end, function(v) State.ESP.Names = v end)
addToggle(TabESP, "Health Bar", function() return State.ESP.Health end, function(v) State.ESP.Health = v end)
addToggle(TabESP, "Weapon + Armor Text", function() return State.ESP.Weapon end, function(v) State.ESP.Weapon = v; State.ESP.Armor = v end)
addToggle(TabESP, "Weapon & Armor Icons", function() return State.ESP.Icons end, function(v) State.ESP.Icons = v end)
addToggle(TabESP, "Bots ESP", function() return State.ESP.Bots end, function(v) State.ESP.Bots = v end)
addToggle(TabESP, "Sleepers ESP", function() return State.ESP.Sleepers end, function(v) State.ESP.Sleepers = v end)
addToggle(TabESP, "Loot Boxes", function() return State.ESP.Loot end, function(v) State.ESP.Loot = v end)
addToggle(TabESP, "Airdrops", function() return State.ESP.Airdrops end, function(v) State.ESP.Airdrops = v end)
addToggle(TabESP, "Filter: Military", function() return State.ESP.LootFilter.Military end, function(v) State.ESP.LootFilter.Military = v end)
addToggle(TabESP, "Filter: Medical", function() return State.ESP.LootFilter.Medical end, function(v) State.ESP.LootFilter.Medical = v end)
addToggle(TabESP, "Filter: Supply/Crate", function() return State.ESP.LootFilter.Supply end, function(v) State.ESP.LootFilter.Supply = v; State.ESP.LootFilter.Crate = v end)
addStepper(TabESP, "Max Distance", 100, 3000, 100, function() return State.ESP.MaxDistance end, function(v) State.ESP.MaxDistance = v end)

-- AIM TAB
addToggle(TabAim, "Aimbot", function() return State.Aim.Aimbot end, function(v) State.Aim.Aimbot = v end)
addToggle(TabAim, "Silent Aim", function() return State.Aim.SilentAim end, function(v) State.Aim.SilentAim = v end)
addToggle(TabAim, "Predict", function() return State.Aim.Predict end, function(v) State.Aim.Predict = v end)
addToggle(TabAim, "TriggerBot", function() return State.Aim.TriggerBot end, function(v) State.Aim.TriggerBot = v end)
addToggle(TabAim, "Show FOV Circle", function() return State.Aim.ShowFOV end, function(v) State.Aim.ShowFOV = v end)
addStepper(TabAim, "Aim FOV", 30, 500, 20, function() return State.Aim.FOV end, function(v) State.Aim.FOV = v end)
addToggle(TabAim, "Quick Btn: Aimbot", function() return State.QuickButtons.Aimbot end, function(v) State.QuickButtons.Aimbot = v end)
addToggle(TabAim, "Quick Btn: Silent Aim", function() return State.QuickButtons.SilentAim end, function(v) State.QuickButtons.SilentAim = v end)
addToggle(TabAim, "Quick Btn: TriggerBot", function() return State.QuickButtons.TriggerBot end, function(v) State.QuickButtons.TriggerBot = v end)

-- MISC TAB
addToggle(TabMisc, "No Recoil", function() return State.Misc.NoRecoil end, function(v) State.Misc.NoRecoil = v end)
addToggle(TabMisc, "No Spread", function() return State.Misc.NoSpread end, function(v) State.Misc.NoSpread = v end)
addToggle(TabMisc, "Fullbright", function() return State.Misc.Fullbright end, function(v) State.Misc.Fullbright = v end)
addColorPicker(TabMisc, "Fullbright Color", function() return State.Misc.FullbrightColor end, function(v) State.Misc.FullbrightColor = v end)
addToggle(TabMisc, "Custom Fog", function() return State.Misc.CustomFog end, function(v) State.Misc.CustomFog = v end)
addColorPicker(TabMisc, "Fog Color", function() return State.Misc.FogColor end, function(v) State.Misc.FogColor = v end)
addStepper(TabMisc, "Fog End", 100, 3000, 100, function() return State.Misc.FogEnd end, function(v) State.Misc.FogEnd = v end)
addToggle(TabMisc, "Boost FPS", function() return State.Misc.BoostFPS end, function(v) State.Misc.BoostFPS = v end)
addToggle(TabMisc, "Custom FOV", function() return State.Misc.CustomFOV end, function(v) State.Misc.CustomFOV = v end)
addStepper(TabMisc, "FOV Value", 60, 120, 5, function() return State.Misc.FOVValue end, function(v) State.Misc.FOVValue = v end)
addToggle(TabMisc, "FreeCam (Mobile)", function() return State.Misc.FreeCam end, function(v) State.Misc.FreeCam = v end)
addToggle(TabMisc, "Quick Btn: FreeCam", function() return State.QuickButtons.FreeCam end, function(v) State.QuickButtons.FreeCam = v end)
addToggle(TabMisc, "Bullet Tracer", function() return State.Misc.BulletTracer end, function(v) State.Misc.BulletTracer = v end)
addToggle(TabMisc, "Auto Heal", function() return State.Misc.AutoHeal end, function(v) State.Misc.AutoHeal = v end)
addToggle(TabMisc, "Auto Reload", function() return State.Misc.AutoReload end, function(v) State.Misc.AutoReload = v end)

-- CHAMS TAB
addToggle(TabChams, "Enemy Chams", function() return State.Chams.Enemies end, function(v) State.Chams.Enemies = v end)
addColorPicker(TabChams, "Enemy Color", function() return State.Chams.EnemyColor end, function(v) State.Chams.EnemyColor = v end)
addCycler(TabChams, "Enemy Material", MaterialPresets, function() return State.Chams.EnemyMaterial end, function(v) State.Chams.EnemyMaterial = v end, function(m) return m.Name end)
addToggle(TabChams, "Hands Chams", function() return State.Chams.Hands end, function(v) State.Chams.Hands = v end)
addColorPicker(TabChams, "Hands Color", function() return State.Chams.HandsColor end, function(v) State.Chams.HandsColor = v end)
addCycler(TabChams, "Hands Material", MaterialPresets, function() return State.Chams.HandsMaterial end, function(v) State.Chams.HandsMaterial = v end, function(m) return m.Name end)
addToggle(TabChams, "Weapon Chams", function() return State.Chams.Weapon end, function(v) State.Chams.Weapon = v end)
addColorPicker(TabChams, "Weapon Color", function() return State.Chams.WeaponColor end, function(v) State.Chams.WeaponColor = v end)
addCycler(TabChams, "Weapon Material", MaterialPresets, function() return State.Chams.WeaponMaterial end, function(v) State.Chams.WeaponMaterial = v end, function(m) return m.Name end)

-- ============================================================================
-- FEATURE ENGINES
-- ============================================================================

-- 1. FOV Circle (Delta-safe: Drawing with UI fallback)
local FOVCircle = nil
local FOVFrame = nil
local okDraw, dObj = pcall(function()
    return Drawing and Drawing.new("Circle")
end)
if okDraw and dObj then
    FOVCircle = dObj
    FOVCircle.Thickness = 1
    FOVCircle.NumSides = 48
    FOVCircle.Color = Theme.Accent
    FOVCircle.Filled = false
    FOVCircle.Transparency = 0.8
else
    FOVFrame = Instance.new("Frame")
    FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    FOVFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    FOVFrame.BackgroundTransparency = 1
    FOVFrame.Visible = false
    FOVFrame.Parent = Gui
    makeCorner(FOVFrame, 999)
    makeStroke(FOVFrame, Theme.Accent, 1)
end

-- 2. Target Finder (Players + Cached Bots/Sleepers — no per-frame GetDescendants)
local CachedNPCs = {}
local LastNPCScan = 0
local function refreshNPCCache()
    local now = os.clock()
    if now - LastNPCScan < 1.5 then return end
    LastNPCScan = now
    table.clear(CachedNPCs)
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
            if hum and hrp and hum.Health > 0 then
                local isSleeper = obj:GetAttribute("Sleeper") or obj.Name:lower():find("sleeper") ~= nil
                table.insert(CachedNPCs, { model = obj, name = isSleeper and ("[SLEEPER] " .. obj.Name) or obj.Name, isBot = not isSleeper, isSleeper = isSleeper, hum = hum })
            end
        end
    end
end

local function getValidTargets()
    local targets = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                table.insert(targets, { model = plr.Character, name = plr.Name, isBot = false, hum = hum })
            end
        end
    end
    if State.ESP.Bots or State.ESP.Sleepers then
        refreshNPCCache()
        for _, npc in ipairs(CachedNPCs) do
            if npc.model.Parent and npc.hum.Health > 0 then
                if (npc.isSleeper and State.ESP.Sleepers) or (npc.isBot and State.ESP.Bots) then
                    table.insert(targets, npc)
                end
            end
        end
    end
    return targets
end

local function getClosestTargetToCenter()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestDist = nil, State.Aim.FOV
    for _, t in ipairs(getValidTargets()) do
        local part = t.model:FindFirstChild(State.Aim.TargetPart) or t.model:FindFirstChild("HumanoidRootPart")
        if part then
            local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = { target = t, part = part }
                end
            end
        end
    end
    return best
end

-- 3. ESP Pool (BillboardGui + Skeleton + Icons)
local ESPCache = {}
local function clearESP(model)
    if ESPCache[model] then
        for _, inst in ipairs(ESPCache[model]) do
            if inst and inst.Destroy then inst:Destroy() end
        end
        ESPCache[model] = nil
    end
end

local function updateESP()
    for model in pairs(ESPCache) do
        if not State.ESP.Enabled or not model.Parent then
            clearESP(model)
        end
    end
    if not State.ESP.Enabled then return end

    local camPos = Camera.CFrame.Position
    for _, t in ipairs(getValidTargets()) do
        local hrp = t.model:FindFirstChild("HumanoidRootPart")
        if hrp then
            local dist = (hrp.Position - camPos).Magnitude
            if dist <= State.ESP.MaxDistance then
                if not ESPCache[t.model] then
                    local bb = Instance.new("BillboardGui")
                    bb.Name = "OcelESP"
                    bb.Size = UDim2.new(0, 140, 0, 56)
                    bb.StudsOffset = Vector3.new(0, 3.2, 0)
                    bb.AlwaysOnTop = true
                    bb.Adornee = hrp
                    bb.Parent = Gui

                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Enum.Font.GothamSemibold
                    lbl.TextSize = 11
                    lbl.TextColor3 = Theme.Text
                    lbl.TextStrokeTransparency = 0.2
                    lbl.Parent = bb

                    local icon = Instance.new("ImageLabel")
                    icon.Name = "WeaponIcon"
                    icon.Size = UDim2.new(0, 18, 0, 18)
                    icon.Position = UDim2.new(0.5, -9, 1, 2)
                    icon.BackgroundTransparency = 1
                    icon.Parent = bb

                    ESPCache[t.model] = { bb, lbl, icon }
                end
                local lbl = ESPCache[t.model][2]
                local icon = ESPCache[t.model][3]
                local tool = t.model:FindFirstChildOfClass("Tool")
                local weaponName = tool and tool.Name or "None"
                local armorVal = t.model:GetAttribute("Armor") or 0
                lbl.Text = string.format("%s [%.0fm]\nHP: %.0f | %s | Arm: %s",
                    t.name, dist, t.hum.Health,
                    State.ESP.Weapon and weaponName or "-",
                    State.ESP.Armor and tostring(armorVal) or "-"
                )
                icon.Visible = State.ESP.Icons and tool ~= nil
                if tool and tool.TextureId ~= "" then
                    icon.Image = tool.TextureId
                end
            else
                clearESP(t.model)
            end
        end
    end
end

-- 4. Chams (Enemies, Hands, Weapon)
local function applyHighlight(model, name, color, mat, enabled)
    if not model then return end
    local hl = model:FindFirstChild(name)
    if enabled then
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = name
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = model
        end
        hl.FillColor = color
        hl.OutlineColor = Theme.Accent
        hl.FillTransparency = 0.45
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Material = mat
            end
        end
    elseif hl then
        hl:Destroy()
    end
end

-- 5. FreeCam (Mobile-friendly)
local FreeCamEnabled = false
local FreeCamCF = CFrame.new()
local function stepFreeCam(dt)
    if State.Misc.FreeCam ~= FreeCamEnabled then
        FreeCamEnabled = State.Misc.FreeCam
        if FreeCamEnabled then
            FreeCamCF = Camera.CFrame
            Camera.CameraType = Enum.CameraType.Scriptable
        else
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
    if not FreeCamEnabled then return end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    local moveDir = hum and hum.MoveDirection or Vector3.zero
    if moveDir.Magnitude > 0.05 then
        FreeCamCF = FreeCamCF + (FreeCamCF.LookVector * -moveDir.Z + FreeCamCF.RightVector * moveDir.X) * State.Misc.FreeCamSpeed
    end
    Camera.CFrame = FreeCamCF
end

-- 6. Boost FPS
local FPSBoostApplied = false
local function applyFPSBoost()
    if State.Misc.BoostFPS and not FPSBoostApplied then
        FPSBoostApplied = true
        Lighting.GlobalShadows = false
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            elseif v:IsA("BasePart") then
                v.CastShadow = false
            end
        end
    end
end

-- 7. Main Render Loop (lightweight, no per-frame allocations/scans)
local LastESPUpdate = 0
local LastChamsUpdate = 0

local function refreshAllQuickButtons()
    syncQuickButton("Aimbot", "AIM", UDim2.new(1, -104, 0, 60), function() return State.Aim.Aimbot end, function(v) State.Aim.Aimbot = v; refreshAllQuickButtons() end)
    syncQuickButton("SilentAim", "SILENT", UDim2.new(1, -104, 0, 102), function() return State.Aim.SilentAim end, function(v) State.Aim.SilentAim = v; refreshAllQuickButtons() end)
    syncQuickButton("FreeCam", "FREECAM", UDim2.new(1, -104, 0, 144), function() return State.Misc.FreeCam end, function(v) State.Misc.FreeCam = v; refreshAllQuickButtons() end)
    syncQuickButton("TriggerBot", "TRIGGER", UDim2.new(1, -104, 0, 186), function() return State.Aim.TriggerBot end, function(v) State.Aim.TriggerBot = v; refreshAllQuickButtons() end)
end
refreshAllQuickButtons()

RunService.RenderStepped:Connect(function(dt)
    local now = os.clock()

    -- FOV Circle
    if FOVCircle then
        FOVCircle.Visible = State.Aim.ShowFOV and (State.Aim.Aimbot or State.Aim.SilentAim)
        FOVCircle.Radius = State.Aim.FOV
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    elseif FOVFrame then
        FOVFrame.Visible = State.Aim.ShowFOV and (State.Aim.Aimbot or State.Aim.SilentAim)
        FOVFrame.Size = UDim2.new(0, State.Aim.FOV * 2, 0, State.Aim.FOV * 2)
    end

    -- Aimbot
    if State.Aim.Aimbot and not State.Misc.FreeCam then
        local best = getClosestTargetToCenter()
        if best then
            local aimPos = best.part.Position
            if State.Aim.Predict then
                local dist = (aimPos - Camera.CFrame.Position).Magnitude
                local t = dist / State.Aim.BulletSpeed
                aimPos = aimPos + (best.part.AssemblyLinearVelocity * t)
            end
            local targetCF = CFrame.lookAt(Camera.CFrame.Position, aimPos)
            Camera.CFrame = Camera.CFrame:Lerp(targetCF, State.Aim.Smooth)
        end
    end

    -- Lighting / FOV / FPS
    if State.Misc.Fullbright then
        Lighting.Ambient = State.Misc.FullbrightColor
        Lighting.OutdoorAmbient = State.Misc.FullbrightColor
        Lighting.Brightness = 2
    end
    if State.Misc.CustomFog then
        Lighting.FogColor = State.Misc.FogColor
        Lighting.FogEnd = State.Misc.FogEnd
    end
    if State.Misc.CustomFOV and not State.Misc.FreeCam then
        Camera.FieldOfView = State.Misc.FOVValue
    end
    if State.Misc.BoostFPS then
        applyFPSBoost()
    end
    if State.Misc.FreeCam or FreeCamEnabled then
        stepFreeCam(dt)
    end

    -- ESP (throttled 20 Hz, only when enabled)
    if State.ESP.Enabled and now - LastESPUpdate >= 0.05 then
        LastESPUpdate = now
        updateESP()
    elseif not State.ESP.Enabled and next(ESPCache) ~= nil then
        updateESP()
    end

    -- Chams (throttled 4 Hz, only when enabled)
    if now - LastChamsUpdate >= 0.25 then
        LastChamsUpdate = now
        if State.Chams.Enemies then
            for _, t in ipairs(getValidTargets()) do
                applyHighlight(t.model, "OcelEnemyCham", State.Chams.EnemyColor, State.Chams.EnemyMaterial, true)
            end
        end
        if State.Chams.Hands then
            local vm = Camera:FindFirstChildOfClass("Model")
            if vm then
                applyHighlight(vm, "OcelHandsCham", State.Chams.HandsColor, State.Chams.HandsMaterial, true)
            end
        end
        if State.Chams.Weapon then
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool then
                applyHighlight(tool, "OcelWeaponCham", State.Chams.WeaponColor, State.Chams.WeaponMaterial, true)
            end
        end
    end
end)

-- 8. Delta-safe Silent Aim (hookmetamethod -> Raycast fallback)
local function installDeltaSilentAim()
    local function getAimDirection(origin)
        local best = getClosestTargetToCenter()
        if not best then return nil end
        local aimPos = best.part.Position
        if State.Aim.Predict then
            local dist = (aimPos - origin).Magnitude
            aimPos = aimPos + (best.part.AssemblyLinearVelocity * (dist / State.Aim.BulletSpeed))
        end
        return (aimPos - origin).Unit * 1000
    end

    if hookmetamethod and getnamecallmethod and newcclosure then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if State.Aim.SilentAim and not checkcaller() and self == Workspace and method == "Raycast" then
                local args = { ... }
                local origin = args[1]
                if typeof(origin) == "Vector3" then
                    local dir = getAimDirection(origin)
                    if dir then
                        args[2] = dir
                        return oldNamecall(self, unpack(args))
                    end
                end
            end
            return oldNamecall(self, ...)
        end))
        return
    end

    if hookfunction and newcclosure then
        local oldRaycast
        oldRaycast = hookfunction(Workspace.Raycast, newcclosure(function(self, origin, direction, params)
            if State.Aim.SilentAim and not checkcaller() and typeof(origin) == "Vector3" then
                local dir = getAimDirection(origin)
                if dir then
                    direction = dir
                end
            end
            return oldRaycast(self, origin, direction, params)
        end))
    end
end
pcall(installDeltaSilentAim)
