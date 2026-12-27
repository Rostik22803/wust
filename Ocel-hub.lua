-- Ocel-hub | Clean Mobile B&W (Delta)
if getgenv and getgenv().OcelHubDestroy then pcall(getgenv().OcelHubDestroy) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local State = {
    MenuOpen = true,
    ActiveTab = "ESP",
    ESP_Enabled = false,
    ESP_Boxes = true,
    ESP_Skeleton = false,
    ESP_Names = true,
    ESP_Health = true,
    ESP_Distance = true,
    ESP_MaxDist = 600,
    ESP_Bots = false,
    ESP_Sleepers = false,
    ESP_Loot = false,
    ESP_Airdrops = false,
    ESP_LootDist = 300,

    Aim_Enabled = false,
    Aim_Silent = false,
    Aim_Predict = true,
    Aim_Triggerbot = false,
    Aim_FOV = 120,
    Aim_ShowFOV = true,
    Aim_Smooth = 0.25,
    Aim_TargetPart = "Head",

    Misc_NoRecoil = false,
    Misc_Fullbright = false,
    Misc_CustomFog = false,
    Misc_FogEnd = 500,
    Misc_BoostFPS = false,
    Misc_CustomFOV = false,
    Misc_FOVValue = 90,
    Misc_Freecam = false,
    Misc_FreecamSpeed = 1.2,

    Chams_Enemy = false,
    Chams_Hands = false,
    Chams_Weapon = false,

    Float_Aim = false,
    Float_Silent = false,
    Float_Freecam = false,
}

local Conns = {}
local function Bind(s, f) local c = s:Connect(f); table.insert(Conns, c); return c end

local Gui = Instance.new("ScreenGui")
Gui.Name = "OcelHub_UI"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local ESPLayer = Instance.new("Folder", Gui)
local C_BG, C_PN, C_BD, C_WH, C_BK = Color3.fromRGB(10,10,10), Color3.fromRGB(20,20,20), Color3.fromRGB(60,60,60), Color3.fromRGB(255,255,255), Color3.fromRGB(0,0,0)

local function Corner(o, r) local c = Instance.new("UICorner", o); c.CornerRadius = UDim.new(0, r or 6) end
local function Stroke(o, col) local s = Instance.new("UIStroke", o); s.Color = col or C_BD; s.Thickness = 1; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; return s end
local function Drag(f, h)
    local d, di, ds, sp; h = h or f
    Bind(h.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            d = true; ds = i.Position; sp = f.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then d = false end end)
        end
    end)
    Bind(h.InputChanged, function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then di = i end end)
    Bind(UserInputService.InputChanged, function(i)
        if i == di and d then
            local dl = i.Position - ds
            f.Position = UDim2.new(sp.X.Scale, sp.X.Offset + dl.X, sp.Y.Scale, sp.Y.Offset + dl.Y)
        end
    end)
end

local Pill = Instance.new("TextButton", Gui)
Pill.Size = UDim2.new(0, 70, 0, 28)
Pill.Position = UDim2.new(0, 16, 0, 80)
Pill.BackgroundColor3 = C_BG
Pill.Text = "OCEL"
Pill.TextColor3 = C_WH
Pill.Font = Enum.Font.GothamBold
Pill.TextSize = 12
Corner(Pill, 14); Stroke(Pill, C_WH); Drag(Pill)

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 420, 0, 300)
Main.Position = UDim2.new(0.5, -210, 0.5, -150)
Main.BackgroundColor3 = C_BG
Corner(Main, 8); Stroke(Main, C_BD)

Bind(Pill.MouseButton1Click, function() State.MenuOpen = not State.MenuOpen; Main.Visible = State.MenuOpen end)

local Top = Instance.new("Frame", Main)
Top.Size = UDim2.new(1, 0, 0, 34); Top.BackgroundColor3 = C_PN; Top.BorderSizePixel = 0
Corner(Top, 8); Drag(Main, Top)

local Title = Instance.new("TextLabel", Top)
Title.Size = UDim2.new(1, -40, 1, 0); Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1; Title.Text = "OCEL-HUB"; Title.TextColor3 = C_WH
Title.Font = Enum.Font.GothamBold; Title.TextSize = 13; Title.TextXAlignment = Enum.TextXAlignment.Left

local Tabs = Instance.new("Frame", Main)
Tabs.Size = UDim2.new(1, -16, 0, 26); Tabs.Position = UDim2.new(0, 8, 0, 38); Tabs.BackgroundTransparency = 1
local TL = Instance.new("UIListLayout", Tabs); TL.FillDirection = Enum.FillDirection.Horizontal; TL.Padding = UDim.new(0, 5)

local Body = Instance.new("Frame", Main)
Body.Size = UDim2.new(1, -16, 1, -74); Body.Position = UDim2.new(0, 8, 0, 68); Body.BackgroundTransparency = 1

local Pages, TabBtns = {}, {}
local function Page(name)
    local s = Instance.new("ScrollingFrame", Body)
    s.Size = UDim2.new(1, 0, 1, 0); s.BackgroundTransparency = 1; s.BorderSizePixel = 0
    s.ScrollBarThickness = 3; s.AutomaticCanvasSize = Enum.AutomaticSize.Y; s.CanvasSize = UDim2.new(0,0,0,0)
    s.Visible = (name == State.ActiveTab)
    local l = Instance.new("UIListLayout", s); l.Padding = UDim.new(0, 5)
    Pages[name] = s

    local b = Instance.new("TextButton", Tabs)
    b.Size = UDim2.new(0, 76, 1, 0); b.Text = name; b.Font = Enum.Font.GothamBold; b.TextSize = 11
    b.BackgroundColor3 = (name == State.ActiveTab) and C_WH or C_PN
    b.TextColor3 = (name == State.ActiveTab) and C_BK or C_WH
    Corner(b, 5); Stroke(b)
    Bind(b.MouseButton1Click, function()
        State.ActiveTab = name
        for k, p in pairs(Pages) do p.Visible = (k == name) end
        for k, tb in pairs(TabBtns) do
            tb.BackgroundColor3 = (k == name) and C_WH or C_PN
            tb.TextColor3 = (k == name) and C_BK or C_WH
        end
    end)
    TabBtns[name] = b
    return s
end

local function Toggle(p, txt, key, cb)
    local r = Instance.new("Frame", p); r.Size = UDim2.new(1, -4, 0, 30); r.BackgroundColor3 = C_PN; Corner(r, 5); Stroke(r)
    local l = Instance.new("TextLabel", r); l.Size = UDim2.new(1, -54, 1, 0); l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1; l.Text = txt; l.TextColor3 = C_WH; l.Font = Enum.Font.Gotham; l.TextSize = 12; l.TextXAlignment = Enum.TextXAlignment.Left
    local b = Instance.new("TextButton", r); b.Size = UDim2.new(0, 40, 0, 20); b.Position = UDim2.new(1, -46, 0.5, -10)
    b.BackgroundColor3 = State[key] and C_WH or C_BG; b.Text = State[key] and "ON" or "OFF"
    b.TextColor3 = State[key] and C_BK or C_WH; b.Font = Enum.Font.GothamBold; b.TextSize = 10; Corner(b, 4); Stroke(b)
    Bind(b.MouseButton1Click, function()
        State[key] = not State[key]
        b.BackgroundColor3 = State[key] and C_WH or C_BG; b.Text = State[key] and "ON" or "OFF"
        b.TextColor3 = State[key] and C_BK or C_WH
        if cb then cb(State[key]) end
    end)
end

local pESP, pAIM, pMISC, pCHAMS, pBINDS = Page("ESP"), Page("AIM"), Page("MISC"), Page("CHAMS"), Page("BINDS")

-- Cache & ESP
local Targets, Loot = {}, {}
local function Refresh()
    local nt, nl, seen = {}, {}, {}
    local mc = LocalPlayer.Character
    local function Add(m, pl)
        if not m or m == mc or seen[m] or m.Name == "RobloxBody_local" then return end
        local head = m:FindFirstChild("Head")
        local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or head
        if not root then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return end
        seen[m] = true
        table.insert(nt, { m = m, r = root, h = head or root, hum = hum, bot = (pl == nil), name = pl and pl.Name or m.Name })
    end
    for _, pl in ipairs(Players:GetPlayers()) do if pl ~= LocalPlayer and pl.Character then Add(pl.Character, pl) end end
    local wb = Workspace:FindFirstChild("WustBodies", true)
    if wb then for _, m in ipairs(wb:GetChildren()) do if m:IsA("Model") then Add(m, nil) end end end
    for _, o in ipairs(Workspace:GetChildren()) do
        if o:IsA("Model") and o ~= mc and (o:FindFirstChild("Head") or o:FindFirstChildOfClass("Humanoid")) then
            Add(o, Players:GetPlayerFromCharacter(o))
        end
    end
    Targets, Loot = nt, nl
end

local Pool = {}
local function GetESP(m)
    if Pool[m] then return Pool[m] end
    local box = Instance.new("Frame", ESPLayer); box.BackgroundTransparency = 1; box.Visible = false; Stroke(box, C_WH)
    local txt = Instance.new("TextLabel", ESPLayer); txt.Size = UDim2.new(0, 180, 0, 14); txt.BackgroundTransparency = 1
    txt.TextColor3 = C_WH; txt.TextStrokeTransparency = 0.2; txt.Font = Enum.Font.GothamBold; txt.TextSize = 11; txt.Visible = false
    local hpBg = Instance.new("Frame", ESPLayer); hpBg.BackgroundColor3 = C_BK; hpBg.BorderSizePixel = 0; hpBg.Visible = false
    local hpBar = Instance.new("Frame", hpBg); hpBar.BackgroundColor3 = C_WH; hpBar.BorderSizePixel = 0; hpBar.Size = UDim2.new(1,0,1,0)
    Pool[m] = { box = box, txt = txt, hpBg = hpBg, hpBar = hpBar }
    return Pool[m]
end

local function UpdateESP()
    local cp = Camera.CFrame.Position
    for m, e in pairs(Pool) do if not m.Parent then e.box.Visible = false; e.txt.Visible = false; e.hpBg.Visible = false end end
    if not State.ESP_Enabled then
        for _, e in pairs(Pool) do e.box.Visible = false; e.txt.Visible = false; e.hpBg.Visible = false end
        return
    end
    for _, t in ipairs(Targets) do
        local e = GetESP(t.m)
        local d = (t.r.Position - cp).Magnitude
        local pos, on = Camera:WorldToViewportPoint(t.r.Position)
        if not on or d > State.ESP_MaxDist or (t.bot and not State.ESP_Bots) then
            e.box.Visible = false; e.txt.Visible = false; e.hpBg.Visible = false
        else
            local h = math.clamp(2200 / math.max(pos.Z, 1), 16, 260); local w = h * 0.58
            local x, y = pos.X - w * 0.5, pos.Y - h * 0.5
            e.box.Visible = State.ESP_Boxes; e.box.Position = UDim2.new(0, x, 0, y); e.box.Size = UDim2.new(0, w, 0, h)
            e.hpBg.Visible = State.ESP_Health and t.hum ~= nil
            if e.hpBg.Visible then
                local pct = math.clamp(t.hum.Health / math.max(t.hum.MaxHealth, 1), 0, 1)
                e.hpBg.Position = UDim2.new(0, x - 5, 0, y); e.hpBg.Size = UDim2.new(0, 3, 0, h)
                e.hpBar.Position = UDim2.new(0, 0, 1 - pct, 0); e.hpBar.Size = UDim2.new(1, 0, pct, 0)
            end
            e.txt.Visible = State.ESP_Names or State.ESP_Distance
            e.txt.Text = (State.ESP_Names and t.name or "") .. (State.ESP_Distance and string.format(" [%dm]", math.floor(d)) or "")
            e.txt.Position = UDim2.new(0, pos.X - 90, 0, y - 16)
        end
    end
end

-- Populate
Toggle(pESP, "ESP Enabled", "ESP_Enabled")
Toggle(pESP, "Boxes", "ESP_Boxes")
Toggle(pESP, "Names", "ESP_Names")
Toggle(pESP, "Health Bar", "ESP_Health")
Toggle(pESP, "Distance", "ESP_Distance")
Toggle(pESP, "Bots ESP", "ESP_Bots")

Toggle(pAIM, "Aimbot", "Aim_Enabled")
Toggle(pAIM, "Silent Aim", "Aim_Silent")
Toggle(pAIM, "Show FOV", "Aim_ShowFOV")

Toggle(pMISC, "No Recoil", "Misc_NoRecoil", function(on) if on then pcall(function() RunService:UnbindFromRenderStep("ViewmodelRecoil") end) end end)
Toggle(pMISC, "Fullbright", "Misc_Fullbright")
Toggle(pMISC, "Boost FPS", "Misc_BoostFPS")
Toggle(pMISC, "Custom FOV", "Misc_CustomFOV")
Toggle(pMISC, "Freecam", "Misc_Freecam")

Toggle(pCHAMS, "Enemy Chams", "Chams_Enemy")
Toggle(pCHAMS, "Hands Chams", "Chams_Hands")
Toggle(pCHAMS, "Weapon Chams", "Chams_Weapon")

local last = 0
Bind(RunService.RenderStepped, function()
    local now = os.clock()
    if now - last >= 0.4 then
        last = now
        pcall(Refresh)
        Title.Text = string.format("OCEL-HUB | T:%d", #Targets)
    end
    pcall(UpdateESP)
end)

if getgenv then getgenv().OcelHubDestroy = function() for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end; pcall(function() Gui:Destroy() end) end end
