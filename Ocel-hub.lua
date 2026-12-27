-- language: Luau | executor: Delta (mobile) | target: Roblox — Wust
-- OCEL HUB · Wust — ESP, chams, silent aim, no recoil, no spread
-- run: paste into Delta, or loadstring(game:HttpGet("<raw-url>"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer

local cfg = {
	esp = true,
	box = true,
	skeleton = true,
	health = true,
	name = true,
	weapon = true,
	distance = true,
	body_chams = false,
	hand_chams = true,
	weapon_chams = true,
	body_color = "Cyan",
	hand_color = "Orange",
	weapon_color = "Mint",
	tracer_color = "Cyan",
	bullet_tracer = true,
	silent_aim = true,
	no_spread = true,
	no_recoil = true,
	cam_aim = false,
	predict = true,
	bullet_speed = 350,
	pred_strength = 100,
	cam_smooth = 16,
	wall_check = false,
	team_check = false,
	sleepers = true,
	hit_part = "Head",
	fov = 160,
}

-- shared state
local cam = Workspace.CurrentCamera
local targets = {}
local aim_target, aim_dir, aim_origin, aim_screen, aim_target_pred = nil, nil, nil, nil, nil
local cam_look = Vector3.new(0, 0, -1)
local last_fire, last_look = 0, 0
local cfg_changed = nil

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

-- ============================================================
-- GUI parent resolution + stale cleanup
-- ============================================================
local gui_parent
do
	local candidates = {}
	local ok, hui = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if ok and hui then
		table.insert(candidates, hui)
	end
	table.insert(candidates, game:GetService("CoreGui"))
	table.insert(candidates, LocalPlayer:WaitForChild("PlayerGui"))
	for _, p in ipairs(candidates) do
		local good = pcall(function()
			local probe = Instance.new("Folder")
			probe.Parent = p
			probe:Destroy()
		end)
		if good then
			gui_parent = p
			break
		end
	end
end

for _, name in ipairs({ "OCEL_HUB", "OCEL_ESP" }) do
	local old = gui_parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
pcall(function()
	local roots = {}
	local wb = Workspace:FindFirstChild("WustBodies")
	if wb then
		roots[#roots + 1] = wb
	end
	local cam0 = Workspace.CurrentCamera
	if cam0 then
		roots[#roots + 1] = cam0
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			roots[#roots + 1] = plr.Character
		end
	end
	for _, root in ipairs(roots) do
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("Highlight") and d.Name == "OCEL_CHAM" then
				d:Destroy()
			end
		end
	end
end)

-- ============================================================
-- OCEL HUB menu (collapsible, draggable, touch-first)
-- ============================================================
local C = {
	panel = Color3.fromRGB(19, 23, 32),
	panel2 = Color3.fromRGB(29, 35, 48),
	bg = Color3.fromRGB(13, 16, 22),
	line = Color3.fromRGB(44, 52, 70),
	text = Color3.fromRGB(232, 236, 244),
	muted = Color3.fromRGB(128, 138, 160),
	accent = Color3.fromRGB(38, 224, 164),
	dark = Color3.fromRGB(8, 12, 14),
}
local F_BOLD = Enum.Font.GothamBold
local F_MED = Enum.Font.Gotham

local root = new("ScreenGui", {
	Name = "OCEL_HUB",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 50,
}, gui_parent)

local PANEL_W, PANEL_H = 304, 396
local main = new("Frame", {
	Name = "Panel",
	Size = UDim2.fromOffset(PANEL_W, PANEL_H),
	Position = UDim2.fromOffset(14, 70),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
}, root)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, main)
new("UIStroke", { Color = C.line, Thickness = 1, Transparency = 0.1 }, main)

local header = new("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundTransparency = 1,
	Active = true,
}, main)
new("TextLabel", {
	Size = UDim2.fromOffset(200, 22),
	Position = UDim2.fromOffset(14, 5),
	BackgroundTransparency = 1,
	RichText = true,
	Font = F_BOLD,
	TextSize = 17,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = '<font color="#26e0a4">OCEL</font> HUB',
}, header)
local subtitle = new("TextLabel", {
	Size = UDim2.fromOffset(230, 14),
	Position = UDim2.fromOffset(15, 24),
	BackgroundTransparency = 1,
	Font = F_MED,
	TextSize = 10,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "wust · mobile suite",
}, header)
local min_btn = new("TextButton", {
	Size = UDim2.fromOffset(30, 30),
	Position = UDim2.new(1, -40, 0, 7),
	BackgroundColor3 = C.bg,
	AutoButtonColor = false,
	Text = "-",
	Font = F_BOLD,
	TextSize = 20,
	TextColor3 = C.text,
}, header)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, min_btn)

local tab_bar = new("Frame", {
	Size = UDim2.new(1, -24, 0, 30),
	Position = UDim2.fromOffset(12, 48),
	BackgroundTransparency = 1,
}, main)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
	VerticalAlignment = Enum.VerticalAlignment.Center,
}, tab_bar)

local tab_names = { "AIM", "PRED", "ESP", "CHAM" }
local tab_btns, pages = {}, {}
for i, name in ipairs(tab_names) do
	local b = new("TextButton", {
		LayoutOrder = i,
		Size = UDim2.new(0.25, -5, 1, 0),
		BackgroundColor3 = C.panel2,
		AutoButtonColor = false,
		Text = name,
		Font = F_BOLD,
		TextSize = 12,
		TextColor3 = C.muted,
		BorderSizePixel = 0,
	}, tab_bar)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	tab_btns[i] = b
end

local page_holder = new("Frame", {
	Size = UDim2.new(1, -24, 0, PANEL_H - 98),
	Position = UDim2.fromOffset(12, 86),
	BackgroundTransparency = 1,
}, main)
for i = 1, #tab_names do
	pages[i] = new("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = (i == 1),
	}, page_holder)
end
local function switch_tab(idx)
	for i = 1, #tab_names do
		local on = (i == idx)
		tab_btns[i].BackgroundColor3 = on and C.accent or C.panel2
		tab_btns[i].TextColor3 = on and C.dark or C.muted
		pages[i].Visible = on
	end
end
for i, b in ipairs(tab_btns) do
	b.Activated:Connect(function()
		switch_tab(i)
	end)
end
switch_tab(1)

-- row builders
local function add_toggle(page, y, label, key)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.fromOffset(0, y),
		BackgroundColor3 = C.bg,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, page)
	new("UICorner", { CornerRadius = UDim.new(0, 9) }, row)
	new("TextLabel", {
		Size = UDim2.new(1, -70, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Font = F_MED,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = label,
	}, row)
	local sw = new("Frame", {
		Size = UDim2.fromOffset(40, 22),
		Position = UDim2.new(1, -50, 0.5, -11),
		BackgroundColor3 = C.panel2,
		BorderSizePixel = 0,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, sw)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = C.muted,
		BorderSizePixel = 0,
	}, sw)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	local function render()
		local on = cfg[key] and true or false
		TweenService:Create(sw, TweenInfo.new(0.14), { BackgroundColor3 = on and C.accent or C.panel2 }):Play()
		TweenService:Create(knob, TweenInfo.new(0.14), {
			Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = on and C.dark or C.muted,
		}):Play()
	end
	render()
	row.Activated:Connect(function()
		cfg[key] = not cfg[key]
		render()
		if cfg_changed then cfg_changed() end
	end)
end

local function add_cycle(page, y, label, key, options)
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.fromOffset(0, y),
		BackgroundColor3 = C.bg,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, page)
	new("UICorner", { CornerRadius = UDim.new(0, 9) }, row)
	new("TextLabel", {
		Size = UDim2.new(1, -140, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Font = F_MED,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = label,
	}, row)
	local val = new("TextLabel", {
		Size = UDim2.fromOffset(110, 1),
		Position = UDim2.new(1, -122, 0, 0),
		BackgroundTransparency = 1,
		Font = F_BOLD,
		TextSize = 12,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(cfg[key]),
	}, row)
	row.Activated:Connect(function()
		local idx = 1
		for i, o in ipairs(options) do
			if o == cfg[key] then
				idx = i
			end
		end
		cfg[key] = options[idx % #options + 1]
		val.Text = tostring(cfg[key])
		if cfg_changed then cfg_changed() end
	end)
end

local function add_slider(page, y, label, key, min_v, max_v)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 58),
		Position = UDim2.fromOffset(0, y),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
	}, page)
	new("UICorner", { CornerRadius = UDim.new(0, 9) }, row)
	new("TextLabel", {
		Size = UDim2.new(1, -90, 0, 22),
		Position = UDim2.fromOffset(12, 4),
		BackgroundTransparency = 1,
		Font = F_MED,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = label,
	}, row)
	local val = new("TextLabel", {
		Size = UDim2.fromOffset(70, 22),
		Position = UDim2.new(1, -82, 0, 4),
		BackgroundTransparency = 1,
		Font = F_BOLD,
		TextSize = 12,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(cfg[key]),
	}, row)
	local track = new("TextButton", {
		Size = UDim2.new(1, -24, 0, 20),
		Position = UDim2.fromOffset(12, 30),
		BackgroundColor3 = C.panel2,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
	}, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
	local fill = new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
	}, track)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = C.text,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
	}, track)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	local function apply(ratio)
		ratio = math.clamp(ratio, 0, 1)
		local v = math.floor(min_v + (max_v - min_v) * ratio + 0.5)
		cfg[key] = v
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(ratio, 0, 0.5, 0)
		val.Text = tostring(v)
		if cfg_changed then cfg_changed() end
	end
	apply((cfg[key] - min_v) / (max_v - min_v))
	local pressing = false
	local function from_input(pos)
		local ax = track.AbsolutePosition.X
		local aw = track.AbsoluteSize.X
		if aw <= 0 then
			return
		end
		apply((pos.X - ax) / aw)
	end
	track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			pressing = true
			from_input(inp.Position)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if pressing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			from_input(inp.Position)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			pressing = false
		end
	end)
end

-- page 1 — AIM
add_toggle(pages[1], 0, "Silent Aim", "silent_aim")
add_toggle(pages[1], 38, "No Spread", "no_spread")
add_toggle(pages[1], 76, "No Recoil", "no_recoil")
add_cycle(pages[1], 114, "Hit Part", "hit_part", { "Head", "Body" })
add_slider(pages[1], 152, "Aim FOV (px)", "fov", 20, 400)
add_toggle(pages[1], 216, "Wall Check", "wall_check")
add_toggle(pages[1], 254, "Team Check", "team_check")

-- page 2 — PRED (camera aimbot + velocity prediction)
add_toggle(pages[2], 0, "Camera Aim", "cam_aim")
add_toggle(pages[2], 38, "Prediction Lead", "predict")
add_slider(pages[2], 76, "Bullet Speed (m/s)", "bullet_speed", 100, 1000)
add_slider(pages[2], 140, "Lead Strength (%)", "pred_strength", 0, 200)
add_slider(pages[2], 204, "Cam Aim Speed", "cam_smooth", 1, 30)

-- page 3 — ESP
add_toggle(pages[3], 0, "ESP Master", "esp")
add_toggle(pages[3], 36, "Boxes", "box")
add_toggle(pages[3], 72, "Skeleton", "skeleton")
add_toggle(pages[3], 108, "Health", "health")
add_toggle(pages[3], 144, "Name", "name")
add_toggle(pages[3], 180, "Weapon", "weapon")
add_toggle(pages[3], 216, "Sleepers", "sleepers")
add_toggle(pages[3], 252, "Distance", "distance")
add_toggle(pages[3], 288, "Bullet Tracer", "bullet_tracer")

-- page 4 — CHAM
add_toggle(pages[4], 0, "Body Chams", "body_chams")
add_toggle(pages[4], 38, "Hands Chams", "hand_chams")
add_toggle(pages[4], 76, "Weapon Chams", "weapon_chams")
local COLOR_LIST = { "Orange", "Mint", "Cyan", "Red", "Purple", "Yellow", "White" }
add_cycle(pages[4], 114, "Body Color", "body_color", COLOR_LIST)
add_cycle(pages[4], 152, "Hands Color", "hand_color", COLOR_LIST)
add_cycle(pages[4], 190, "Weapon Color", "weapon_color", COLOR_LIST)
add_cycle(pages[4], 228, "Tracer Color", "tracer_color", COLOR_LIST)

-- collapsed floating button + drag logic
local float = new("TextButton", {
	Name = "Float",
	Size = UDim2.fromOffset(48, 48),
	Position = main.Position,
	BackgroundColor3 = C.panel,
	AutoButtonColor = false,
	Text = "O",
	Font = F_BOLD,
	TextSize = 22,
	TextColor3 = C.accent,
	Visible = false,
	BorderSizePixel = 0,
}, root)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, float)
new("UIStroke", { Color = C.accent, Thickness = 1.5, Transparency = 0.1 }, float)

min_btn.Activated:Connect(function()
	main.Visible = false
	float.Position = main.Position
	float.Visible = true
end)
float.Activated:Connect(function()
	float.Visible = false
	main.Visible = true
end)

local drag = { active = false, target = nil, start = Vector2.zero, input_start = Vector2.zero }
local function bind_drag(handle)
	handle.Active = true
	handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			local t = main.Visible and main or float
			drag.active = true
			drag.target = t
			drag.start = Vector2.new(t.Position.X.Offset, t.Position.Y.Offset)
			drag.input_start = Vector2.new(inp.Position.X, inp.Position.Y)
		end
	end)
end
bind_drag(header)
bind_drag(float)

UserInputService.InputChanged:Connect(function(inp)
	local is_touch = (inp.UserInputType == Enum.UserInputType.Touch)
	local is_mouse = (inp.UserInputType == Enum.UserInputType.MouseMovement)
	if is_touch or is_mouse then
		if drag.active and drag.target then
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - drag.input_start
			local t = drag.target
			t.Position = UDim2.fromOffset(drag.start.X + delta.X, drag.start.Y + delta.Y)
			if t == main then
				float.Position = t.Position
			else
				main.Position = t.Position
			end
		else
			last_look = os.clock()
		end
	end
end)

UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		drag.active = false
		drag.target = nil
	end
end)

-- ============================================================
-- ESP layer (screen-space, sits under the menu)
-- ============================================================
local esp_gui = new("ScreenGui", {
	Name = "OCEL_ESP",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 10,
}, gui_parent)

local SKEL_MAX = 24
local MIN_BOX_H = 30 -- px: minimum on-screen box height (distant targets)
local visuals = {}
local weapon_name

local function mk_label(size, color, font, text_size)
	return new("TextLabel", {
		Size = size,
		BackgroundTransparency = 1,
		Font = font,
		TextSize = text_size,
		TextColor3 = color,
		TextStrokeTransparency = 0.55,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		Text = "",
		Visible = false,
		ZIndex = 3,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, esp_gui)
end

local function get_visual(plr)
	local v = visuals[plr]
	if v then
		return v
	end
	v = { box = {}, skel = {}, joints = nil, joints_char = nil, joints_t = 0 }
	for i = 1, 4 do
		v.box[i] = new("Frame", { BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, Visible = false, ZIndex = 2 }, esp_gui)
	end
	for i = 1, SKEL_MAX do
		v.skel[i] = new("Frame", { BackgroundColor3 = Color3.fromRGB(225, 228, 236), BorderSizePixel = 0, Visible = false, ZIndex = 2 }, esp_gui)
	end
	v.name = mk_label(UDim2.fromOffset(220, 15), Color3.fromRGB(255, 255, 255), F_BOLD, 13)
	v.weapon = mk_label(UDim2.fromOffset(220, 14), Color3.fromRGB(255, 214, 120), F_MED, 11)
	v.dist = mk_label(UDim2.fromOffset(120, 13), Color3.fromRGB(175, 184, 205), F_MED, 10)
	v.hp_bg = new("Frame", { BackgroundColor3 = Color3.fromRGB(15, 17, 22), BorderSizePixel = 0, Size = UDim2.fromOffset(4, 10), Visible = false, ZIndex = 2 }, esp_gui)
	v.hp_fill = new("Frame", { BackgroundColor3 = Color3.fromRGB(80, 230, 120), BorderSizePixel = 0, Size = UDim2.fromOffset(4, 10), AnchorPoint = Vector2.new(0, 1), Visible = false, ZIndex = 3 }, esp_gui)
	v.joints_t = 0
	visuals[plr] = v
	return v
end

local function draw_line(f, x1, y1, x2, y2, thickness, color)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 0.5 then
		f.Visible = false
		return
	end
	f.Size = UDim2.fromOffset(len, thickness)
	f.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = math.deg(math.atan2(dy, dx))
	if color then
		f.BackgroundColor3 = color
	end
	f.Visible = true
end

local function hide_visual(v)
	for i = 1, 4 do
		v.box[i].Visible = false
	end
	for i = 1, SKEL_MAX do
		v.skel[i].Visible = false
	end
	v.name.Visible = false
	v.weapon.Visible = false
	v.dist.Visible = false
	v.hp_bg.Visible = false
	v.hp_fill.Visible = false
end

local function corners_box(cf, size)
	local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
	local valid = true
	for ix = -1, 1, 2 do
		for iy = -1, 1, 2 do
			for iz = -1, 1, 2 do
				local w = cf * Vector3.new(size.X * 0.5 * ix, size.Y * 0.5 * iy, size.Z * 0.5 * iz)
				local sp = cam:WorldToViewportPoint(w)
				if sp.Z <= 0 then
					valid = false
				end
				if sp.X < minx then minx = sp.X end
				if sp.X > maxx then maxx = sp.X end
				if sp.Y < miny then miny = sp.Y end
				if sp.Y > maxy then maxy = sp.Y end
			end
		end
	end
	if not valid then
		local top = cam:WorldToViewportPoint(cf * Vector3.new(0, size.Y * 0.5, 0))
		local bot = cam:WorldToViewportPoint(cf * Vector3.new(0, -size.Y * 0.5, 0))
		if top.Z <= 0 or bot.Z <= 0 then
			return nil
		end
		local h = math.abs(bot.Y - top.Y)
		local w = h * 0.5
		local cx = (top.X + bot.X) * 0.5
		minx, maxx, miny, maxy = cx - w, cx + w, top.Y, bot.Y
	end
	if maxx - minx > 4000 or maxy - miny > 4000 then
		return nil
	end
	return minx, miny, maxx, maxy
end

local BODY_PART_NAMES = {
	"Head", "UpperTorso", "LowerTorso",
	"LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot",
}
local R6_PART_NAMES = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local SKEL_EDGES = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local SKEL_EDGES_R6 = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

local diag = { bodies = 0, targets = 0, err = nil, mode = "bodies" }

local function part_in_extra(p)
	return p:FindFirstAncestorOfClass("Accessory") ~= nil
		or p:FindFirstAncestorOfClass("Accoutrement") ~= nil
		or p:FindFirstAncestorOfClass("Tool") ~= nil
		or p:FindFirstAncestor("LegCopies") ~= nil
end

local function collect_joints(char)
	local list = {}
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("JointInstance") then
			local a, b = d.Part0, d.Part1
			if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
				if not part_in_extra(a) and not part_in_extra(b) then
					list[#list + 1] = { a, b }
					if #list >= SKEL_MAX then
						break
					end
				end
			end
		end
	end
	return list
end

-- direct R15/R6 children of a model; nested LegCopies / accessories are ignored
local function body_parts(m)
	local map, list = {}, {}
	for _, n in ipairs(BODY_PART_NAMES) do
		local p = m:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			map[n] = p
			list[#list + 1] = p
		end
	end
	if #list == 0 then
		for _, n in ipairs(R6_PART_NAMES) do
			local p = m:FindFirstChild(n)
			if p and p:IsA("BasePart") then
				map[n] = p
				list[#list + 1] = p
			end
		end
	end
	return list, map
end

local function build_edges(m, map)
	local edges = {}
	for _, e in ipairs(SKEL_EDGES) do
		if map[e[1]] and map[e[2]] then
			edges[#edges + 1] = { map[e[1]], map[e[2]] }
		end
	end
	if #edges == 0 then
		for _, e in ipairs(SKEL_EDGES_R6) do
			if map[e[1]] and map[e[2]] then
				edges[#edges + 1] = { map[e[1]], map[e[2]] }
			end
		end
	end
	if #edges == 0 then
		edges = collect_joints(m)
	end
	for i = #edges, SKEL_MAX + 1, -1 do
		edges[i] = nil
	end
	return edges
end

-- project the 8 corners of every body part; corners behind the camera are skipped
local function parts_box(parts)
	local vp = cam.ViewportSize
	local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
	local any = false
	for _, p in ipairs(parts) do
		local cf, sz = p.CFrame, p.Size
		local hx, hy, hz = sz.X * 0.5, sz.Y * 0.5, sz.Z * 0.5
		for ix = -1, 1, 2 do
			for iy = -1, 1, 2 do
				for iz = -1, 1, 2 do
					local sp = cam:WorldToViewportPoint(cf * Vector3.new(hx * ix, hy * iy, hz * iz))
					if sp.Z > 0.05 then
						any = true
						if sp.X < minx then minx = sp.X end
						if sp.X > maxx then maxx = sp.X end
						if sp.Y < miny then miny = sp.Y end
						if sp.Y > maxy then maxy = sp.Y end
					end
				end
			end
		end
	end
	if not any then
		return nil
	end
	if minx < -600 then minx = -600 end
	if maxx > vp.X + 600 then maxx = vp.X + 600 end
	if miny < -600 then miny = -600 end
	if maxy > vp.Y + 600 then maxy = vp.Y + 600 end
	if maxx - minx < 2 then maxx = minx + 2 end
	if maxy - miny < 2 then maxy = miny + 2 end
	return minx, miny, maxx, maxy
end

local function update_esp(list)
	local seen = {}
	if cfg.esp then
		for _, t in ipairs(list) do
			if t.sleeping and not cfg.sleepers then
				seen[t.key] = nil
			else
				seen[t.key] = true
				local v = get_visual(t.key)
				local minx, miny, maxx, maxy = parts_box(t.parts)
				if not minx then
					hide_visual(v)
				else
					-- distant players shrink to a few pixels: keep the box readable by
					-- scaling it up around its center (aspect preserved, height >= MIN_BOX_H)
					local bh0, bw0 = maxy - miny, maxx - minx
					if bh0 < MIN_BOX_H then
						local k = MIN_BOX_H / bh0
						local ccx, ccy = (minx + maxx) * 0.5, (miny + maxy) * 0.5
						local hw, hh = bw0 * 0.5 * k, bh0 * 0.5 * k
						minx, maxx, miny, maxy = ccx - hw, ccx + hw, ccy - hh, ccy + hh
					end
					local cx = (minx + maxx) * 0.5
					local bh = maxy - miny
					if cfg.box then
						draw_line(v.box[1], minx, miny, maxx, miny, 1.2, nil)
						draw_line(v.box[2], minx, maxy, maxx, maxy, 1.2, nil)
						draw_line(v.box[3], minx, miny, minx, maxy, 1.2, nil)
						draw_line(v.box[4], maxx, miny, maxx, maxy, 1.2, nil)
					else
						for i = 1, 4 do
							v.box[i].Visible = false
						end
					end
					if cfg.health and t.hp and t.maxhp and t.maxhp > 0 then
						local ratio = math.clamp(t.hp / t.maxhp, 0, 1)
						local hx = minx - 7
						v.hp_bg.Position = UDim2.fromOffset(hx, miny)
						v.hp_bg.Size = UDim2.fromOffset(4, bh)
						v.hp_bg.Visible = true
						v.hp_fill.Position = UDim2.fromOffset(hx, maxy)
						v.hp_fill.Size = UDim2.fromOffset(4, math.max(1, bh * ratio))
						v.hp_fill.BackgroundColor3 = Color3.fromRGB(255, 82, 82):Lerp(Color3.fromRGB(84, 232, 126), ratio)
						v.hp_fill.Visible = true
					else
						v.hp_bg.Visible = false
						v.hp_fill.Visible = false
					end
					-- labels follow the box height so a far target never looks like a
					-- tiny body under a giant name
					local name_sz = math.clamp(math.floor(bh * 0.34 + 0.5), 9, 14)
					local small_sz = math.clamp(math.floor(bh * 0.27 + 0.5), 8, 11)
					if cfg.name then
						v.name.AnchorPoint = Vector2.new(0.5, 1)
						v.name.Position = UDim2.fromOffset(cx, miny - 3)
						v.name.TextSize = name_sz
						v.name.Text = t.name
						v.name.TextColor3 = t.sleeping and Color3.fromRGB(160, 190, 255) or Color3.fromRGB(255, 255, 255)
						v.name.Visible = true
					else
						v.name.Visible = false
					end
					if cfg.weapon then
						v.weapon.AnchorPoint = Vector2.new(0.5, 0)
						v.weapon.Position = UDim2.fromOffset(cx, maxy + 2)
						v.weapon.TextSize = small_sz
						v.weapon.Text = t.weapon or "—"
						v.weapon.Visible = true
					else
						v.weapon.Visible = false
					end
					if cfg.distance then
						v.dist.AnchorPoint = Vector2.new(0.5, 0)
						v.dist.Position = UDim2.fromOffset(cx, maxy + (cfg.weapon and (small_sz + 4) or 2))
						v.dist.TextSize = small_sz
						local d = (t.hrp.Position - cam.CFrame.Position).Magnitude
						v.dist.Text = tostring(math.floor(d + 0.5))
						v.dist.Visible = true
					else
						v.dist.Visible = false
					end
					local n = 0
					if cfg.skeleton then
						for _, e in ipairs(t.edges or {}) do
							if n >= SKEL_MAX then
								break
							end
							local a = cam:WorldToViewportPoint(e[1].Position)
							local b = cam:WorldToViewportPoint(e[2].Position)
							if a.Z > 0 and b.Z > 0 then
								n = n + 1
								draw_line(v.skel[n], a.X, a.Y, b.X, b.Y, 1.2, nil)
							end
						end
					end
					for i = n + 1, SKEL_MAX do
						v.skel[i].Visible = false
					end
				end
			end
		end
	end
	for plr, v in pairs(visuals) do
		if not seen[plr] then
			hide_visual(v)
		end
	end
end

-- ============================================================
-- target model
-- ============================================================
local function resolve_aim_part(model)
	if cfg.hit_part == "Head" then
		local h = model:FindFirstChild("Head")
		if h and h:IsA("BasePart") then
			return h
		end
	end
	for _, n in ipairs({ "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart" }) do
		local p = model:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return nil
end

weapon_name = function(plr, char)
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool then
		return tool.Name
	end
	local keys = { "Weapon", "CurrentWeapon", "Equipped", "EquippedItem", "HeldItem", "Item" }
	for _, src in ipairs({ char, plr }) do
		if src then
			for _, k in ipairs(keys) do
				local ok, v = pcall(function()
					return src:GetAttribute(k)
				end)
				if ok and type(v) == "string" and #v > 0 then
					return v
				end
			end
		end
	end
	if char then
		for _, d in ipairs(char:GetChildren()) do
			if (d:IsA("StringValue") or d:IsA("ObjectValue")) and string.find(string.lower(d.Name), "weapon", 1, true) then
				if d.Value ~= nil then
					return tostring(d.Value)
				end
			end
		end
	end
	return nil
end

-- velocity memory for prediction lead (weak keys: bodies are rebuilt on stream changes)
local motion = setmetatable({}, { __mode = "k" })

local function update_motion(key, pos, now)
	local m = motion[key]
	if not m then
		motion[key] = { pos = pos, vel = Vector3.zero, t = now }
		return Vector3.zero
	end
	local dt = now - m.t
	if dt > 0.001 and dt < 0.3 then
		local inst = (pos - m.pos) / dt
		if inst.Magnitude < 150 then
			m.vel = m.vel:Lerp(inst, 0.35)
		else
			m.vel = Vector3.zero
		end
	elseif dt >= 0.3 then
		m.vel = Vector3.zero
	end
	m.pos = pos
	m.t = now
	return m.vel
end

local function match_player_for_body(pos)
	local best, best_d = nil, 10
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local c = plr.Character
			if c then
				local torso = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart")
				if torso and torso:IsA("BasePart") then
					local d = (torso.Position - pos).Magnitude
					if d < best_d then
						best, best_d = plr, d
					end
				end
			end
		end
	end
	return best
end

-- Wust keeps every drawn player (online, sleeping, ...) in workspace.WustBodies:
--   RobloxBody_<netId>  — the visible R15 avatar (what the client actually renders)
--   WustBody_<netId>    — the plain fallback rig at the same spot
--   RobloxBody_local / WustBody_local — the local player, skipped
--   RobloxBody_c<num>   — corpses, skipped (handled by the game, not a player)
-- Only the 15 R15 body parts are used: HumanoidRootPart in these rigs is not
-- guaranteed to be placed/sized, so it is never trusted for boxes or positions.
local function body_key_of(m)
	local n = m.Name
	local k = string.match(n, "^RobloxBody_(.+)$") or string.match(n, "^WustBody_(.+)$")
	if not k or k == "local" then
		return nil
	end
	if string.match(k, "^c%d+$") then
		return nil
	end
	return k
end

local function collect_body_models()
	local best = {}
	local function consider(m, prio)
		local k = body_key_of(m)
		if not k then
			return
		end
		local prev = best[k]
		if not prev or prio > prev.prio then
			best[k] = { m = m, prio = prio }
		end
	end
	local folder = Workspace:FindFirstChild("WustBodies")
	if folder then
		for _, m in ipairs(folder:GetChildren()) do
			consider(m, string.match(m.Name, "^RobloxBody_") and 2 or 1)
		end
	end
	-- bodies parented straight into workspace (engine restarts / previews)
	for _, m in ipairs(Workspace:GetChildren()) do
		if string.match(m.Name, "^RobloxBody_") then
			consider(m, 2)
		end
	end
	local out = {}
	for _, e in pairs(best) do
		out[#out + 1] = e.m
	end
	return out
end

local function build_targets()
	local list = {}
	local now = os.clock()
	local bodies = collect_body_models()
	diag.bodies = #bodies
	for _, m in ipairs(bodies) do
		local parts, map = body_parts(m)
		local head = map.Head
		local torso = map.UpperTorso or map.Torso or map.LowerTorso
		if #parts >= 2 and head and torso then
			local plr = match_player_for_body(torso.Position)
			local same_team = false
			if plr and cfg.team_check then
				local a, b = LocalPlayer.Team, plr.Team
				if a ~= nil and b ~= nil and a == b then
					same_team = true
				end
			end
			if not same_team then
				local lying = torso.CFrame.UpVector.Y < 0.45
				local hum = m:FindFirstChildOfClass("Humanoid")
				local hp, maxhp = nil, nil
				local weapon = nil
				local name = lying and "sleeping" or "enemy"
				if plr then
					name = plr.DisplayName
					local ch = plr.Character
					local ph = ch and ch:FindFirstChildOfClass("Humanoid")
					if ph and ph.MaxHealth > 0 then
						hp, maxhp = ph.Health, ph.MaxHealth
					end
					weapon = weapon_name(plr, ch or m) or "unarmed"
				end
				local aim_part = (cfg.hit_part == "Head") and head or torso
				list[#list + 1] = {
					key = m,
					char = m,
					hum = hum,
					hrp = torso,
					torso = torso,
					parts = parts,
					map = map,
					edges = build_edges(m, map),
					aim = aim_part.Position,
					aim_part = aim_part,
					vel = update_motion(m, torso.Position, now),
					hp = hp,
					maxhp = maxhp,
					name = name,
					weapon = weapon,
					sleeping = lying,
				}
			end
		end
	end

	-- fallback: no Wust bodies on screen -> use the standard Roblox characters
	if #list == 0 then
		diag.mode = "chars"
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local char = plr.Character
				if char and char.Parent then
					local hum = char:FindFirstChildOfClass("Humanoid")
					local parts, map = body_parts(char)
					local head = map.Head
					local torso = map.UpperTorso or map.Torso or map.LowerTorso or map.HumanoidRootPart
					if hum and hum.Health > 0 and head and torso and #parts >= 2 then
						local ok_team = true
						if cfg.team_check then
							local a, b = LocalPlayer.Team, plr.Team
							if a ~= nil and b ~= nil and a == b then
								ok_team = false
							end
						end
						if ok_team then
							local aim_part = (cfg.hit_part == "Head") and head or torso
							list[#list + 1] = {
								key = char,
								char = char,
								hum = hum,
								hrp = torso,
								torso = torso,
								parts = parts,
								map = map,
								edges = build_edges(char, map),
								aim = aim_part.Position,
								aim_part = aim_part,
								vel = update_motion(char, torso.Position, now),
								hp = hum.Health,
								maxhp = hum.MaxHealth,
								name = plr.DisplayName,
								weapon = weapon_name(plr, char) or "unarmed",
								sleeping = false,
							}
						end
					end
				end
			end
		end
	else
		diag.mode = "bodies"
	end
	diag.targets = #list
	return list
end

local ray_params = RaycastParams.new()
ray_params.FilterType = Enum.RaycastFilterType.Exclude
ray_params.IgnoreWater = true

local function visible_from_cam(pos, target_char)
	local ex = { cam, target_char }
	local mychar = LocalPlayer.Character
	if mychar then
		ex[#ex + 1] = mychar
	end
	local bodies = Workspace:FindFirstChild("WustBodies")
	if bodies then
		ex[#ex + 1] = bodies
	end
	ray_params.FilterDescendantsInstances = ex
	local origin = cam.CFrame.Position
	local hit = Workspace:Raycast(origin, pos - origin, ray_params)
	return hit == nil
end

local function compute_pred_pos(t, origin)
	local lead = 0
	if cfg.predict then
		lead = math.min((t.aim - origin).Magnitude / math.max(cfg.bullet_speed, 1), 1.5)
	end
	return t.aim + (t.vel or Vector3.zero) * (lead * (cfg.pred_strength / 100))
end

local function pick_aim(list, origin)
	if not (cfg.silent_aim or cfg.cam_aim) then
		return nil
	end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local best, best_d, best_sp, best_pos = nil, cfg.fov, nil, nil
	for _, t in ipairs(list) do
		local sp = cam:WorldToViewportPoint(t.aim)
		if sp.Z > 0 then
			local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
			if d <= best_d then
				if (not cfg.wall_check) or visible_from_cam(t.aim, t.char) then
					best, best_d, best_sp = t, d, sp
					best_pos = compute_pred_pos(t, origin)
				end
			end
		end
	end
	return best, best_sp, best_pos
end

-- ============================================================
-- chams (enemy hands, optional body, own weapon / viewmodel)
-- ============================================================
local hl = {}
local COLOR_PRESETS = {
	Orange = Color3.fromRGB(255, 145, 40),
	Mint = Color3.fromRGB(38, 224, 164),
	Cyan = Color3.fromRGB(80, 170, 255),
	Red = Color3.fromRGB(255, 80, 80),
	Purple = Color3.fromRGB(180, 100, 255),
	Yellow = Color3.fromRGB(255, 220, 70),
	White = Color3.fromRGB(255, 255, 255),
}
local CHAM_COLORS = {
	outline = Color3.fromRGB(255, 255, 255),
}
local ARM_NAMES = {
	LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true,
	["Left Arm"] = true, ["Right Arm"] = true,
}

-- Highlights live in one workspace folder with Adornee = part. Parenting them to the
-- part itself does not render reliably for viewmodel parts sitting inside the Camera.
local cham_folder = nil
local function get_cham_folder()
	if cham_folder and cham_folder.Parent then
		return cham_folder
	end
	local f = Workspace:FindFirstChild("OCEL_CHAMS")
	if f then
		f:Destroy()
	end
	f = Instance.new("Folder")
	f.Name = "OCEL_CHAMS"
	f.Parent = Workspace
	cham_folder = f
	return f
end

local function cam_owned(part)
	if not cam then
		return false
	end
	local cur = part
	for _ = 1, 8 do
		cur = cur.Parent
		if not cur then
			return false
		end
		if cur == cam then
			return true
		end
	end
	return false
end

-- a part as the local player currently sees it (first-person / viewmodel visibility
-- is switched through LocalTransparencyModifier every frame by the game)
local function seen_part(p, ignore_ltm)
	if not (p and p:IsA("BasePart") and p.Transparency < 1) then
		return false
	end
	if ignore_ltm then
		return true
	end
	return p.LocalTransparencyModifier < 0.5
end

local function is_arm_part(p)
	if ARM_NAMES[p.Name] then
		return true
	end
	local par = p.Parent
	for _ = 1, 4 do
		if not par or par == Workspace or par == cam then
			break
		end
		local n = string.lower(par.Name)
		if string.find(n, "arm", 1, true) or string.find(n, "hand", 1, true) then
			return true
		end
		par = par.Parent
	end
	return false
end

local function cham_pass(list)
	local want = {}
	local function want_part(part, fill)
		if part and part:IsA("BasePart") then
			want[part] = fill
		end
	end
	local bodies_folder = Workspace:FindFirstChild("WustBodies")

	local body_col = COLOR_PRESETS[cfg.body_color] or COLOR_PRESETS.Cyan
	local hand_col = COLOR_PRESETS[cfg.hand_color] or COLOR_PRESETS.Orange
	local weapon_col = COLOR_PRESETS[cfg.weapon_color] or COLOR_PRESETS.Mint

	-- enemies: hands (+ optional full body) on the real Wust bodies
	if cfg.body_chams or cfg.hand_chams then
		for _, t in ipairs(list) do
			if cfg.body_chams then
				for _, d in ipairs(t.char:GetDescendants()) do
					if d:IsA("BasePart") and not part_in_extra(d) then
						want_part(d, body_col)
					end
				end
			end
			if cfg.hand_chams then
				for _, name in ipairs({ "LeftHand", "RightHand", "Left Arm", "Right Arm" }) do
					local p = t.char:FindFirstChild(name)
					if p and p:IsA("BasePart") then
						want_part(p, hand_col)
					end
				end
			end
		end
	end

	-- own hands: Wust draws first-person arms from the local body (RobloxBody_local)
	-- in "fp" mode, so only the arm parts the game currently keeps visible are tinted
	if cfg.hand_chams then
		if bodies_folder then
			local own = bodies_folder:FindFirstChild("RobloxBody_local") or bodies_folder:FindFirstChild("WustBody_local")
			if own then
				for _, d in ipairs(own:GetDescendants()) do
					if seen_part(d) and is_arm_part(d) and not part_in_extra(d) then
						want_part(d, hand_col)
					end
				end
			end
		end
		local ch = LocalPlayer.Character
		if ch then
			for _, d in ipairs(ch:GetDescendants()) do
				if seen_part(d) and is_arm_part(d) and not part_in_extra(d) then
					want_part(d, hand_col)
				end
			end
		end
	end

	-- own weapon & viewmodel arms
	if (cfg.weapon_chams or cfg.hand_chams) and cam then
		local cpos = cam.CFrame.Position
		-- 1) anything attached to the camera (WustViewmodel, weapon viewmodel rigs, arms rigs)
		for _, d in ipairs(cam:GetDescendants()) do
			if seen_part(d, true) and cam_owned(d) and (d.Position - cpos).Magnitude < 16 then
				if is_arm_part(d) then
					if cfg.hand_chams then
						want_part(d, hand_col)
					end
				elseif cfg.weapon_chams then
					want_part(d, weapon_col)
				end
			end
		end
		-- 2) held item models the engine parents to workspace.WustBodies
		--    (own item is the one next to the camera; enemy held items are far away)
		if cfg.weapon_chams and bodies_folder then
			for _, m in ipairs(bodies_folder:GetChildren()) do
				local n = m.Name
				if not string.match(n, "^RobloxBody_") and not string.match(n, "^WustBody_") then
					for _, d in ipairs(m:GetDescendants()) do
						if seen_part(d, true) and (d.Position - cpos).Magnitude < 14 then
							want_part(d, weapon_col)
						end
					end
				end
			end
		end
		-- 3) classic Roblox Tool, in case the game falls back to one
		if cfg.weapon_chams then
			local ch = LocalPlayer.Character
			local tool = ch and ch:FindFirstChildOfClass("Tool")
			if tool then
				for _, d in ipairs(tool:GetDescendants()) do
					if d:IsA("BasePart") then
						want_part(d, weapon_col)
					end
				end
			end
		end
	end

	local folder = get_cham_folder()
	for part, h in pairs(hl) do
		if not part.Parent or not want[part] then
			h:Destroy()
			hl[part] = nil
		end
	end
	for part, fill in pairs(want) do
		local h = hl[part]
		if not h or h.Parent ~= folder then
			if h then
				h:Destroy()
			end
			h = Instance.new("Highlight")
			h.Name = "OCEL_CHAM"
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.OutlineColor = CHAM_COLORS.outline
			h.OutlineTransparency = 0
			h.FillTransparency = 0.3
			h.Adornee = part
			h.Parent = folder
			hl[part] = h
		end
		h.Adornee = part
		h.FillColor = fill
		h.Enabled = true
	end
end

-- ============================================================
-- remote hooks: silent aim / no spread / shot detection
-- ============================================================
local tracer_folder = nil
local function get_tracer_folder()
	if tracer_folder and tracer_folder.Parent then
		return tracer_folder
	end
	local f = Workspace:FindFirstChild("OCEL_TRACERS")
	if f then
		f:Destroy()
	end
	f = Instance.new("Folder")
	f.Name = "OCEL_TRACERS"
	f.Parent = Workspace
	tracer_folder = f
	return f
end

local function spawn_tracer(dir)
	if not cfg.bullet_tracer or not cam or not dir or dir.Magnitude < 0.01 then
		return
	end
	local origin = cam.CFrame.Position - Vector3.new(0, 0.25, 0)
	local unit = dir.Unit
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local excl = { cam, get_tracer_folder() }
	if LocalPlayer.Character then
		table.insert(excl, LocalPlayer.Character)
	end
	if cham_folder then
		table.insert(excl, cham_folder)
	end
	rp.FilterDescendantsInstances = excl
	local res = Workspace:Raycast(origin, unit * 600, rp)
	local end_pos = res and res.Position or (origin + unit * 600)
	local dist = (end_pos - origin).Magnitude
	if dist < 0.5 then
		return
	end
	local beam = Instance.new("Part")
	beam.Name = "OCEL_TRACER"
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CanTouch = false
	beam.CastShadow = false
	beam.Material = Enum.Material.Neon
	beam.Color = COLOR_PRESETS[cfg.tracer_color] or C.accent
	beam.Transparency = 0.1
	beam.Size = Vector3.new(0.08, 0.08, dist)
	beam.CFrame = CFrame.lookAt(origin, end_pos) * CFrame.new(0, 0, -dist * 0.5)
	beam.Parent = get_tracer_folder()
	local tw = TweenService:Create(beam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
	})
	tw:Play()
	task.delay(0.38, function()
		if beam and beam.Parent then
			beam:Destroy()
		end
	end)
end

local function is_shot_remote(rem)
	local n = string.lower(rem.Name)
	for _, bad in ipairs({ "look", "cam", "move", "step", "ping", "sync", "turn", "head", "tilt", "lean", "stance", "crouch", "prone", "sprint", "jump", "input", "equip", "reload", "aim" }) do
		if string.find(n, bad, 1, true) then
			return false
		end
	end
	for _, good in ipairs({ "fire", "shoot", "shot", "bullet", "gun", "weapon", "hit", "ray", "cast", "projectile", "attack", "dmg", "damage" }) do
		if string.find(n, good, 1, true) then
			return true
		end
	end
	return nil
end

local function rewrite_args(args)
	local changed, saw_dir, saw_origin, shot_dir = false, false, false, nil
	local function scrub(v, depth)
		local ty = typeof(v)
		if ty == "Vector3" then
			local m = v.Magnitude
			if m > 0.0001 and m < 4 then
				saw_dir = true
				shot_dir = v
				if cfg.silent_aim and aim_dir then
					changed = true
					shot_dir = aim_dir
					return aim_dir
				elseif cfg.no_spread and cam_look.Magnitude > 0.5 then
					changed = true
					shot_dir = cam_look
					return cam_look
				end
			elseif m >= 4 then
				saw_origin = true
			end
		elseif ty == "CFrame" then
			saw_origin = true
		elseif ty == "table" and depth > 0 then
			for k, val in pairs(v) do
				local nv = scrub(val, depth - 1)
				if nv ~= val then
					v[k] = nv
				end
			end
		end
		return v
	end
	for i = 1, args.n do
		local v = args[i]
		local ty = typeof(v)
		if ty == "Vector3" or ty == "CFrame" then
			args[i] = scrub(v, 0)
		elseif ty == "table" then
			scrub(v, 2)
		end
	end
	return changed, saw_dir, saw_origin, shot_dir
end

do
	local ok = pcall(function()
		local old
		old = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if method == "FireServer" or method == "InvokeServer" then
				if typeof(self) == "Instance" then
					local cls = self.ClassName
					if cls == "RemoteEvent" or cls == "UnreliableRemoteEvent" or cls == "RemoteFunction" then
						local args = table.pack(...)
						if cfg.silent_aim or cfg.no_spread or cfg.bullet_tracer then
							local changed, saw, saw_origin, shot_dir = rewrite_args(args)
							if saw then
								local rem_flag = is_shot_remote(self)
								if rem_flag == true then
									last_fire = os.clock()
									if cfg.bullet_tracer and shot_dir then
										task.defer(spawn_tracer, shot_dir)
									end
								end
							end
							if changed then
								return old(self, table.unpack(args, 1, args.n))
							end
						end
					end
				end
			end
			return old(self, ...)
		end)
	end)
	if not ok then
		warn("[OCEL] namecall hook unavailable — silent aim / no spread disabled")
	end
end

-- camera recoil guard: while firing and not actively aiming (no look input),
-- camera orientation writes are pinned to the last orientation.
do
	local ok = pcall(function()
		local old
		old = hookmetamethod(game, "__newindex", function(self, key, value)
			if cfg.no_recoil and key == "CFrame" and typeof(value) == "CFrame" and self == cam then
				local now = os.clock()
				if not (cfg.cam_aim and aim_target) and now - last_fire < 0.45 and now - last_look > 0.06 then
					local cur = self.CFrame
					value = CFrame.new(value.Position) * (cur - cur.Position)
				end
			end
			return old(self, key, value)
		end)
	end)
	if not ok then
		warn("[OCEL] newindex hook unavailable — no recoil disabled")
	end
end

-- ============================================================
-- optional FOV ring via executor Drawing lib
-- ============================================================
local fov_circle = nil
do
	local ok, d = pcall(function()
		return Drawing
	end)
	if ok and type(d) == "table" and type(d.new) == "function" then
		pcall(function()
			fov_circle = d.new("Circle")
			fov_circle.Thickness = 1
			fov_circle.Color = C.accent
			fov_circle.Transparency = 0.7
			fov_circle.Filled = false
			fov_circle.Visible = true
		end)
	end
end

-- ============================================================
-- main loop
-- ============================================================
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	cam = Workspace.CurrentCamera
end)

local esp_accum, cham_accum, diag_accum = 0, 0, 0

local function on_render_step(dt)
	cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local ok_list, list = pcall(build_targets)
	if not ok_list then
		diag.err = tostring(list)
		diag_accum = diag_accum + dt
		if diag_accum >= 0.4 then
			diag_accum = 0
			subtitle.Text = "target err: " .. string.sub(diag.err, 1, 36)
			subtitle.TextColor3 = Color3.fromRGB(255, 120, 120)
		end
		return
	end
	targets = list
	diag.err = nil

	diag_accum = diag_accum + dt
	if diag_accum >= 0.4 then
		diag_accum = 0
		if diag.err then
			subtitle.Text = "err: " .. string.sub(diag.err, 1, 44)
			subtitle.TextColor3 = Color3.fromRGB(255, 120, 120)
		else
			subtitle.Text = string.format("%s · bodies %d · targets %d", diag.mode, diag.bodies, diag.targets)
			subtitle.TextColor3 = C.muted
		end
	end

	local origin = cam.CFrame.Position
	local t, sp, pred_pos = pick_aim(targets, origin)
	aim_target = t
	aim_screen = sp
	aim_target_pred = pred_pos
	aim_origin = origin
	cam_look = cam.CFrame.LookVector
	if t and cfg.silent_aim and pred_pos then
		local d = pred_pos - origin
		aim_dir = (d.Magnitude > 0.05) and d.Unit or nil
	else
		aim_dir = nil
	end

	-- regular aimbot: rotate the real camera onto the predicted point.
	-- runs at Camera priority + 1, so the write survives the camera scripts for this frame.
	if cfg.cam_aim and t and pred_pos then
		local cur = cam.CFrame
		local want = CFrame.lookAt(cur.Position, pred_pos)
		cam.CFrame = cur:Lerp(want, math.clamp(dt * cfg.cam_smooth, 0, 1))
	end

	if fov_circle then
		local vp = cam.ViewportSize
		fov_circle.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		fov_circle.Radius = cfg.fov
		fov_circle.Visible = cfg.silent_aim or cfg.cam_aim
	end

	esp_accum = esp_accum + dt
	if esp_accum >= 0.02 then
		esp_accum = 0
		local ok, err = pcall(update_esp, targets)
		if not ok then
			diag.err = tostring(err)
		end
	end

	cham_accum = cham_accum + dt
	if cham_accum >= 0.15 then
		cham_accum = 0
		local ok, err = pcall(cham_pass, targets)
		if not ok then
			diag.err = tostring(err)
		end
	end
end

pcall(function()
	RunService:UnbindFromRenderStep("OCEL_MAIN")
end)
RunService:BindToRenderStep("OCEL_MAIN", Enum.RenderPriority.Camera.Value + 1, on_render_step)




