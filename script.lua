-- swax.cc — SLR Build | True Silent Aim (ray redirect) | Realistic Sakura/Black Hole | 0 Recoil
-- Insert = menu | End = unload | Keys customizable in Settings

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

pcall(function()
	for _, v in ipairs(CoreGui:GetChildren()) do
		if v.Name == "swax_ui" then v:Destroy() end
	end
end)

-- Base64
local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64encode(data)
	local out, i, n = {}, 1, #data
	while i <= n do
		local a = data:byte(i) or 0
		local b = data:byte(i + 1)
		local c = data:byte(i + 2)
		local triple = a * 65536 + (b or 0) * 256 + (c or 0)
		out[#out + 1] = b64chars:sub(math.floor(triple / 262144) % 64 + 1, math.floor(triple / 262144) % 64 + 1)
		out[#out + 1] = b64chars:sub(math.floor(triple / 4096) % 64 + 1, math.floor(triple / 4096) % 64 + 1)
		out[#out + 1] = b and b64chars:sub(math.floor(triple / 64) % 64 + 1, math.floor(triple / 64) % 64 + 1) or "="
		out[#out + 1] = c and b64chars:sub(triple % 64 + 1, triple % 64 + 1) or "="
		i = i + 3
	end
	return table.concat(out)
end
local function b64decode(data)
	data = data:gsub("[^" .. b64chars .. "=]", "")
	local out, i = {}, 1
	while i <= #data do
		local c1 = b64chars:find(data:sub(i, i), 1, true) - 1
		local c2 = b64chars:find(data:sub(i + 1, i + 1), 1, true) - 1
		local ch3 = data:sub(i + 2, i + 2)
		local ch4 = data:sub(i + 3, i + 3)
		local c3 = ch3 == "=" and 0 or (b64chars:find(ch3, 1, true) - 1)
		local c4 = ch4 == "=" and 0 or (b64chars:find(ch4, 1, true) - 1)
		local triple = (c1 or 0) * 262144 + (c2 or 0) * 4096 + (c3 or 0) * 64 + (c4 or 0)
		out[#out + 1] = string.char(math.floor(triple / 65536) % 256)
		if ch3 ~= "=" then out[#out + 1] = string.char(math.floor(triple / 256) % 256) end
		if ch4 ~= "=" then out[#out + 1] = string.char(triple % 256) end
		i = i + 4
	end
	return table.concat(out)
end

-- Game detect
local DetectedGame = { name = "Universal", mode = "UNIVERSAL", placeId = game.PlaceId }
pcall(function()
	local gname = ""
	pcall(function() gname = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
	local low = (gname or ""):lower()
	if game.PlaceId == 2788229376 or low:find("da hood", 1, true) then
		DetectedGame = { name = "Da Hood", mode = "DAHOOD", placeId = game.PlaceId }
	elseif low:find("london", 1, true) then
		DetectedGame = { name = "South London Remastered", mode = "SLR", placeId = game.PlaceId }
	else
		DetectedGame = { name = gname ~= "" and gname or "Universal", mode = "UNIVERSAL", placeId = game.PlaceId }
	end
end)
pcall(function() getgenv().swax_game = DetectedGame end)

local BLUE = Color3.fromRGB(70, 150, 255)
local BG = Color3.fromRGB(11, 13, 19)
local PANEL = Color3.fromRGB(16, 19, 28)
local CARD = Color3.fromRGB(21, 25, 37)
local TEXT = Color3.fromRGB(220, 230, 245)
local MUTED = Color3.fromRGB(110, 125, 150)

local ColorOptions = {"Blue", "Green", "Red", "Yellow", "Purple", "Cyan", "Pink", "White", "Rainbow"}
local AccentOptions = {"Blue", "Pink", "Purple", "Cyan", "Red", "Yellow", "Green", "Orange", "Sakura", "Violet", "Gold", "Rainbow"}
local ThemeOptions = {"Dark", "Sakura", "Galaxy", "Black Hole"}

local Config = {
	SilentAim = false, SilentKey = "None",
	Aimbot = false, AimbotKey = "None",
	AimbotPart = "Head", LockLegs = false,
	Activation = "Always Active",
	Hitpart = "Closest Part",
	Prediction = 0.12, HitpartChance = 100,
	WallCheck = false, TeamCheck = false,
	Priority = "Distance", Smoothness = 0.35,
	HitboxExpand = false, HitboxPart = "Head",
	ShowFOV = false, FOVRadius = 150,
	FOVColor = "Blue",
	TracerColor = "Green",

	RapidFire = false, RapidKey = "None", RapidSpeed = 200,
	NoSpread = false, InstantHit = false,
	KillAura = false, AuraKey = "None", AuraRange = 15,

	AutoFire = false, AutoKey = "None", AutoFireSpeed = 15,
	NoRecoil = false, NoShake = false,
	Triggerbot = false, TriggerKey = "None", TriggerRadius = 10,
	InfAmmoVis = false,

	ESP = false, ESPKey = "None",
	ESPName = false, ESP_HP = false, ESP_Armor = false,
	Tracers = false, HeadDot = false, DistanceText = false,
	HealthRed = 0, HealthGreen = 168, HealthBlue = 107, ArmorRed = 0,
	Sky = "None",

	Theme = "Dark",
	AccentName = "Blue",
	PanelTransparency = 20,

	AntiAFK = false, AntiLegs = false, AutoRejoin = false,
	WalkSpeed = 16, SpeedEnabled = false,
	Fly = false, FlyKey = "None", FlySpeed = 60,
	MenuKey = "Insert", UnloadKey = "End",
}
pcall(function() getgenv().swax = Config end)

local colorMap = {
	Blue = Color3.fromRGB(70, 150, 255), Green = Color3.fromRGB(60, 255, 120),
	Red = Color3.fromRGB(255, 70, 70), Yellow = Color3.fromRGB(255, 220, 60),
	Purple = Color3.fromRGB(180, 90, 255), Cyan = Color3.fromRGB(60, 240, 255),
	Pink = Color3.fromRGB(255, 90, 200), White = Color3.fromRGB(240, 245, 255),
	Orange = Color3.fromRGB(255, 160, 60), Sakura = Color3.fromRGB(255, 120, 180),
	Violet = Color3.fromRGB(150, 110, 255), Gold = Color3.fromRGB(255, 190, 70),
}
local function resolveColor(name)
	if name == "Rainbow" then return Color3.fromHSV((tick() * 0.5) % 1, 1, 1) end
	return colorMap[name] or colorMap.Blue
end

local accentColor = resolveColor(Config.AccentName)
local accentTargets = { titles = {}, sliderFills = {} }
local allCards, allBars, tabButtons = {}, {}, {}
local activeTabButton = nil
local lastTheme, lastAccent, lastTrans = nil, nil, nil
local themeAnim = {}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "swax_ui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local fovFrame = Instance.new("Frame")
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.fromOffset(0, 0)
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.ZIndex = 3
fovFrame.Parent = gui
Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = BLUE
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.2
fovStroke.Parent = fovFrame

local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(760, 560)
main.BackgroundColor3 = BG
main.BackgroundTransparency = 1
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.ZIndex = 5
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mStroke = Instance.new("UIStroke")
mStroke.Color = accentColor
mStroke.Transparency = 0.45
mStroke.Thickness = 1.5
mStroke.Parent = main

local themeLayer = Instance.new("Frame")
themeLayer.Size = UDim2.fromScale(1, 1)
themeLayer.BackgroundColor3 = BG
themeLayer.BorderSizePixel = 0
themeLayer.ClipsDescendants = true
themeLayer.ZIndex = 1
themeLayer.Parent = main
Instance.new("UICorner", themeLayer).CornerRadius = UDim.new(0, 12)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 40)
top.BackgroundColor3 = PANEL
top.BackgroundTransparency = 0.1
top.BorderSizePixel = 0
top.ZIndex = 6
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)
allBars[#allBars + 1] = top

local brand = Instance.new("TextLabel")
brand.Size = UDim2.fromOffset(160, 24)
brand.Position = UDim2.fromOffset(14, 8)
brand.BackgroundTransparency = 1
brand.Text = "swax.cc"
brand.TextColor3 = accentColor
brand.TextSize = 15
brand.Font = Enum.Font.GothamBold
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.ZIndex = 7
brand:SetAttribute("AccentText", true)
brand.Parent = top
accentTargets.titles[#accentTargets.titles + 1] = brand

local activeLbl = Instance.new("TextLabel")
activeLbl.Size = UDim2.fromOffset(300, 24)
activeLbl.Position = UDim2.new(1, -314, 0, 8)
activeLbl.BackgroundTransparency = 1
activeLbl.Text = string.format("Detected: %s [%s]", DetectedGame.name, DetectedGame.mode)
activeLbl.TextColor3 = MUTED
activeLbl.TextSize = 11
activeLbl.Font = Enum.Font.GothamBold
activeLbl.TextXAlignment = Enum.TextXAlignment.Right
activeLbl.ZIndex = 7
activeLbl.Parent = top

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 34)
tabBar.Position = UDim2.fromOffset(0, 40)
tabBar.BackgroundColor3 = Color3.fromRGB(13, 16, 24)
tabBar.BackgroundTransparency = 0.1
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 6
tabBar.Parent = main
allBars[#allBars + 1] = tabBar

local tabList = Instance.new("UIListLayout")
tabList.FillDirection = Enum.FillDirection.Horizontal
tabList.Padding = UDim.new(0, 6)
tabList.VerticalAlignment = Enum.VerticalAlignment.Center
tabList.Parent = tabBar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -118)
content.Position = UDim2.fromOffset(0, 74)
content.BackgroundTransparency = 1
content.ZIndex = 6
content.Parent = main

local bottomBar = Instance.new("Frame")
bottomBar.Size = UDim2.new(1, 0, 0, 44)
bottomBar.Position = UDim2.new(0, 0, 1, -44)
bottomBar.BackgroundColor3 = PANEL
bottomBar.BackgroundTransparency = 0.1
bottomBar.BorderSizePixel = 0
bottomBar.ZIndex = 7
bottomBar.Parent = main
Instance.new("UICorner", bottomBar).CornerRadius = UDim.new(0, 10)
allBars[#allBars + 1] = bottomBar

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.fromOffset(32, 32)
avatar.Position = UDim2.fromOffset(12, 6)
avatar.BackgroundColor3 = Color3.fromRGB(30, 35, 50)
avatar.ZIndex = 8
avatar.Parent = bottomBar
Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

local userLbl = Instance.new("TextLabel")
userLbl.Size = UDim2.fromOffset(280, 16)
userLbl.Position = UDim2.fromOffset(52, 5)
userLbl.BackgroundTransparency = 1
userLbl.Text = string.format("%s (@%s)", LocalPlayer.DisplayName, LocalPlayer.Name)
userLbl.TextColor3 = TEXT
userLbl.TextSize = 12
userLbl.Font = Enum.Font.GothamBold
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.ZIndex = 8
userLbl.Parent = bottomBar

local gameSub = Instance.new("TextLabel")
gameSub.Size = UDim2.fromOffset(340, 16)
gameSub.Position = UDim2.fromOffset(52, 22)
gameSub.BackgroundTransparency = 1
gameSub.Text = "Playing: " .. DetectedGame.name
gameSub.TextColor3 = MUTED
gameSub.TextSize = 11
gameSub.Font = Enum.Font.Gotham
gameSub.TextXAlignment = Enum.TextXAlignment.Left
gameSub.ZIndex = 8
gameSub.Parent = bottomBar

task.spawn(function()
	pcall(function()
		local img = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		if img then avatar.Image = img end
	end)
end)

local pages = {}
local tabDefs = { "Combat", "Hardcore Mode", "Weapon Mods", "Visuals", "Misc", "Settings" }
local uiRegistry = { toggles = {}, sliders = {}, dropdowns = {}, keys = {} }

local function makeCard(parent, title, x, y, w, h)
	local card = Instance.new("Frame")
	card.Position = UDim2.fromOffset(x, y)
	card.Size = UDim2.fromOffset(w, h)
	card.BackgroundColor3 = CARD
	card.BackgroundTransparency = Config.PanelTransparency / 100
	card.BorderSizePixel = 0
	card.ZIndex = 7
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local t = Instance.new("TextLabel")
	t.Position = UDim2.fromOffset(12, 6)
	t.Size = UDim2.new(1, -24, 0, 22)
	t.BackgroundTransparency = 1
	t.Text = title
	t.TextColor3 = accentColor
	t.TextSize = 13
	t.Font = Enum.Font.GothamBold
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 8
	t:SetAttribute("AccentText", true)
	t.Parent = card
	accentTargets.titles[#accentTargets.titles + 1] = t
	allCards[#allCards + 1] = card
	return card
end

local function setToggleVisual(key, btn, knob)
	local on = Config[key]
	btn.BackgroundColor3 = on and accentColor or Color3.fromRGB(50, 55, 70)
	knob.Position = on and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = on and Color3.fromRGB(240, 245, 255) or Color3.fromRGB(180, 190, 210)
end

local function addToggle(parent, label, key, y)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -50, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(36, 18)
	btn.Position = UDim2.new(1, -36, 0.5, -9)
	btn.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 9
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.fromRGB(180, 190, 210)
	knob.BorderSizePixel = 0
	knob.ZIndex = 10
	knob.Parent = btn
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	btn.MouseButton1Click:Connect(function()
		Config[key] = not Config[key]
		setToggleVisual(key, btn, knob)
	end)
	setToggleVisual(key, btn, knob)
	uiRegistry.toggles[key] = function() setToggleVisual(key, btn, knob) end
end

local function addSlider(parent, label, key, minV, maxV, y, isFloat)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(0, 130, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -180, 0, 4)
	bar.Position = UDim2.new(0, 130, 0.5, -2)
	bar.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
	bar.BorderSizePixel = 0
	bar.ZIndex = 8
	bar.Parent = row
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((Config[key] - minV) / (maxV - minV), 0, 1, 0)
	fill.BackgroundColor3 = accentColor
	fill.BorderSizePixel = 0
	fill.ZIndex = 9
	fill.Parent = bar
	accentTargets.sliderFills[#accentTargets.sliderFills + 1] = fill
	local val = Instance.new("TextLabel")
	val.Size = UDim2.fromOffset(36, 26)
	val.Position = UDim2.new(1, -36, 0, 0)
	val.BackgroundTransparency = 1
	val.Text = tostring(Config[key])
	val.TextColor3 = TEXT
	val.TextSize = 12
	val.Font = Enum.Font.GothamBold
	val.TextXAlignment = Enum.TextXAlignment.Right
	val.ZIndex = 8
	val.Parent = row
	local function refresh()
		local pct = math.clamp((Config[key] - minV) / (maxV - minV), 0, 1)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		val.Text = tostring(Config[key])
	end
	local dragging = false
	local function update(input)
		local pos = input.Position.X - bar.AbsolutePosition.X
		local pct = math.clamp(pos / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = minV + pct * (maxV - minV)
		if isFloat then v = math.floor(v * 100) / 100 else v = math.floor(v + 0.5) end
		Config[key] = v
		refresh()
	end
	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(inp)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			update(inp)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	uiRegistry.sliders[key] = refresh
end

local function addDropdown(parent, label, key, options, y)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -100, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(92, 20)
	btn.Position = UDim2.new(1, -92, 0.5, -10)
	btn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
	btn.Text = tostring(Config[key])
	btn.TextColor3 = TEXT
	btn.TextSize = 11
	btn.Font = Enum.Font.Gotham
	btn.ZIndex = 9
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
	local idx = 1
	for i, o in ipairs(options) do if o == Config[key] then idx = i end end
	btn.MouseButton1Click:Connect(function()
		idx = idx + 1
		if idx > #options then idx = 1 end
		Config[key] = options[idx]
		btn.Text = options[idx]
	end)
	uiRegistry.dropdowns[key] = function() btn.Text = tostring(Config[key]) end
end

local function addKeybind(parent, label, key, y)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 24)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -90, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local keyBtn = Instance.new("TextButton")
	keyBtn.Size = UDim2.fromOffset(80, 20)
	keyBtn.Position = UDim2.new(1, -80, 0.5, -10)
	keyBtn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
	keyBtn.Text = tostring(Config[key])
	keyBtn.TextColor3 = TEXT
	keyBtn.TextSize = 11
	keyBtn.Font = Enum.Font.Gotham
	keyBtn.ZIndex = 9
	keyBtn.Parent = row
	Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 5)
	local listening = false
	keyBtn.MouseButton1Click:Connect(function()
		listening = true
		keyBtn.Text = "Press key..."
	end)
	UserInputService.InputBegan:Connect(function(input, gp)
		if not listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
				Config[key] = "None"
			else
				Config[key] = input.KeyCode.Name
			end
			keyBtn.Text = Config[key]
			listening = false
		end
	end)
	uiRegistry.keys[key] = function() keyBtn.Text = tostring(Config[key]) end
end

for i, name in ipairs(tabDefs) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(100, 24)
	btn.BackgroundColor3 = i == 1 and accentColor or Color3.fromRGB(20, 24, 34)
	btn.Text = name
	btn.TextColor3 = TEXT
	btn.TextSize = 11
	btn.Font = Enum.Font.Gotham
	btn.AutoButtonColor = false
	btn.ZIndex = 7
	btn.LayoutOrder = i
	btn.Parent = tabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	tabButtons[#tabButtons + 1] = btn

	local page = Instance.new("Frame")
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.ZIndex = 6
	page.Parent = content
	page.Visible = (i == 1)
	pages[name] = page

	btn.MouseButton1Click:Connect(function()
		for n, p in pairs(pages) do p.Visible = (n == name) end
		for _, b in ipairs(tabButtons) do b.BackgroundColor3 = Color3.fromRGB(20, 24, 34) end
		btn.BackgroundColor3 = accentColor
		activeTabButton = btn
	end)
	if i == 1 then activeTabButton = btn end
end

-- Combat
local combat = pages["Combat"]
local c1 = makeCard(combat, "aimbot & silent", 12, 10, 340, 370)
addToggle(c1, "Silent Aim (Ray Redirect)", "SilentAim", 32)
addKeybind(c1, "Silent Aim Toggle Key", "SilentKey", 58)
addToggle(c1, "Aimbot (Cursor Lock)", "Aimbot", 86)
addKeybind(c1, "Aimbot Toggle Key", "AimbotKey", 112)
addDropdown(c1, "Aimbot Part", "AimbotPart", {"Head", "Torso", "Legs"}, 140)
addToggle(c1, "Lock Legs (Crosshair Legs)", "LockLegs", 166)
addDropdown(c1, "Activation", "Activation", {"Always Active", "Hold Key", "Toggle"}, 194)
addDropdown(c1, "Target Hitpart", "Hitpart", {"Closest Part", "Head", "Torso", "Legs"}, 220)
addDropdown(c1, "Target Priority", "Priority", {"Distance", "Lowest HP", "Crosshair"}, 246)
addSlider(c1, "Prediction", "Prediction", 0, 1, 272, true)
addSlider(c1, "Hitpart Chance %", "HitpartChance", 0, 100, 298)
addSlider(c1, "Aimbot Smoothness", "Smoothness", 0.05, 1, 324, true)

local c2 = makeCard(combat, "fov & checks", 366, 10, 340, 200)
addToggle(c2, "Wall Check", "WallCheck", 34)
addToggle(c2, "Team Check", "TeamCheck", 62)
addToggle(c2, "Show FOV Circle", "ShowFOV", 90)
addSlider(c2, "FOV Radius", "FOVRadius", 50, 400, 118)

local c3 = makeCard(combat, "hitbox", 366, 220, 340, 100)
addToggle(c3, "Hitbox Expander", "HitboxExpand", 34)
addDropdown(c3, "Expand Part", "HitboxPart", {"Head", "Torso", "HumanoidRootPart"}, 62)

-- Hardcore
local hardcore = pages["Hardcore Mode"]
local h1 = makeCard(hardcore, "fire rate", 12, 10, 340, 170)
addToggle(h1, "Rapid Fire", "RapidFire", 34)
addKeybind(h1, "Rapid Fire Toggle Key", "RapidKey", 60)
addSlider(h1, "Rapid Speed (shots/sec)", "RapidSpeed", 1, 1000, 88)
addToggle(h1, "Instant Hit", "InstantHit", 118)

local h2 = makeCard(hardcore, "accuracy", 366, 10, 340, 100)
addToggle(h2, "No Spread (Pinpoint)", "NoSpread", 34)

local h3 = makeCard(hardcore, "kill aura", 12, 190, 340, 150)
addToggle(h3, "Kill Aura (Instant Kill)", "KillAura", 34)
addKeybind(h3, "Kill Aura Toggle Key", "AuraKey", 60)
addSlider(h3, "Aura Range (studs)", "AuraRange", 5, 50, 88)

-- Weapon Mods
local wmods = pages["Weapon Mods"]
local w1 = makeCard(wmods, "weapon", 12, 10, 340, 300)
addToggle(w1, "Auto-Fire (Full-Auto)", "AutoFire", 34)
addKeybind(w1, "Auto-Fire Toggle Key", "AutoKey", 60)
addSlider(w1, "Auto-Fire Speed (shots/sec)", "AutoFireSpeed", 1, 100, 88)
addToggle(w1, "Triggerbot (Crosshair Auto-Click)", "Triggerbot", 116)
addKeybind(w1, "Triggerbot Toggle Key", "TriggerKey", 142)
addSlider(w1, "Trigger Radius (px)", "TriggerRadius", 2, 40, 170)
addToggle(w1, "Infinite Ammo (Visual)", "InfAmmoVis", 198)
addToggle(w1, "No Recoil (0% Recoil)", "NoRecoil", 224)
addToggle(w1, "No Camera Shake / Bob", "NoShake", 250)

-- Visuals
local visuals = pages["Visuals"]
local v1 = makeCard(visuals, "player esp", 12, 10, 340, 250)
addToggle(v1, "Player ESP", "ESP", 34)
addKeybind(v1, "ESP Toggle Key", "ESPKey", 60)
addToggle(v1, "Show Name", "ESPName", 88)
addToggle(v1, "Show HP Numbers", "ESP_HP", 114)
addToggle(v1, "Show Armor Numbers", "ESP_Armor", 140)
addToggle(v1, "Tracers", "Tracers", 166)
addToggle(v1, "Head Dot", "HeadDot", 192)
addToggle(v1, "Distance Text", "DistanceText", 218)

local v2 = makeCard(visuals, "custom bar colors", 366, 10, 340, 170)
addSlider(v2, "Health Red", "HealthRed", 0, 255, 34)
addSlider(v2, "Health Green", "HealthGreen", 0, 255, 62)
addSlider(v2, "Health Blue", "HealthBlue", 0, 255, 90)
addSlider(v2, "Armor Red", "ArmorRed", 0, 255, 118)

local v3 = makeCard(visuals, "custom sky", 366, 190, 340, 110)
addDropdown(v3, "Sky Preset", "Sky", {"None", "Galaxy Sky", "Anime Sky", "Red Aurora", "Blue Aurora"}, 34)

local v4 = makeCard(visuals, "esp & fov colors", 12, 270, 340, 110)
addDropdown(v4, "Tracer Color", "TracerColor", ColorOptions, 34)
addDropdown(v4, "FOV Circle Color", "FOVColor", ColorOptions, 62)

-- Misc
local misc = pages["Misc"]
local m1 = makeCard(misc, "movement", 12, 10, 340, 210)
addToggle(m1, "WalkSpeed Override", "SpeedEnabled", 34)
addSlider(m1, "WalkSpeed", "WalkSpeed", 16, 200, 62)
addToggle(m1, "Fly", "Fly", 90)
addKeybind(m1, "Fly Toggle Key", "FlyKey", 116)
addSlider(m1, "Fly Speed", "FlySpeed", 20, 300, 144)

local m2 = makeCard(misc, "protection", 366, 10, 340, 150)
addToggle(m2, "Anti AFK", "AntiAFK", 34)
addToggle(m2, "Anti Legs (Anti Ragdoll)", "AntiLegs", 62)
addToggle(m2, "Auto Rejoin", "AutoRejoin", 90)

-- Settings
local settings = pages["Settings"]
local s1 = makeCard(settings, "controls", 12, 10, 340, 200)
addKeybind(s1, "Menu Key", "MenuKey", 34)
addKeybind(s1, "Unload Key", "UnloadKey", 62)

local s2 = makeCard(settings, "config codes", 366, 10, 340, 290)
local cfgBox = Instance.new("TextBox")
cfgBox.Position = UDim2.fromOffset(12, 32)
cfgBox.Size = UDim2.new(1, -24, 0, 120)
cfgBox.BackgroundColor3 = Color3.fromRGB(14, 17, 25)
cfgBox.TextColor3 = TEXT
cfgBox.PlaceholderText = "Paste config code here..."
cfgBox.PlaceholderColor3 = MUTED
cfgBox.Text = ""
cfgBox.TextSize = 11
cfgBox.Font = Enum.Font.Code
cfgBox.ZIndex = 9
cfgBox.Parent = s2
Instance.new("UICorner", cfgBox).CornerRadius = UDim.new(0, 6)

local function makeBtn(parent, txt, x, y, w)
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, 24)
	b.BackgroundColor3 = Color3.fromRGB(30, 36, 52)
	b.Text = txt
	b.TextColor3 = TEXT
	b.TextSize = 11
	b.Font = Enum.Font.Gotham
	b.ZIndex = 9
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end

local function generateCode()
	local payload = HttpService:JSONEncode(Config)
	return "SWAX-" .. string.format("%04X", math.random(0, 65535)) .. "-" .. b64encode(payload)
end

local function applyCode(code)
	pcall(function()
		local parts = code:split("-")
		if #parts < 3 or parts[1] ~= "SWAX" then return end
		local data = HttpService:JSONDecode(b64decode(parts[3]))
		for k, v in pairs(data) do
			if Config[k] ~= nil then Config[k] = v end
		end
		for _, fn in pairs(uiRegistry.toggles) do fn() end
		for _, fn in pairs(uiRegistry.sliders) do fn() end
		for _, fn in pairs(uiRegistry.dropdowns) do fn() end
		for _, fn in pairs(uiRegistry.keys) do fn() end
		lastTheme, lastAccent, lastTrans = nil, nil, nil
	end)
end

local saveBtn = makeBtn(s2, "Save Code", 12, 162, 96)
local loadBtn = makeBtn(s2, "Load Code", 116, 162, 96)
local copyBtn = makeBtn(s2, "Copy Code", 220, 162, 96)
local statusLbl = Instance.new("TextLabel")
statusLbl.Position = UDim2.fromOffset(12, 196)
statusLbl.Size = UDim2.new(1, -24, 0, 20)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "status: idle"
statusLbl.TextColor3 = MUTED
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.Code
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.ZIndex = 8
statusLbl.Parent = s2

saveBtn.MouseButton1Click:Connect(function()
	cfgBox.Text = generateCode()
	statusLbl.Text = "generated config code"
end)
loadBtn.MouseButton1Click:Connect(function()
	applyCode(cfgBox.Text)
	statusLbl.Text = "loaded config code"
end)
copyBtn.MouseButton1Click:Connect(function()
	pcall(function() if setclipboard then setclipboard(cfgBox.Text) end end)
	statusLbl.Text = "copied to clipboard"
end)

local s3 = makeCard(settings, "detected game", 366, 310, 340, 80)
local gameLbl = Instance.new("TextLabel")
gameLbl.Position = UDim2.fromOffset(12, 30)
gameLbl.Size = UDim2.new(1, -24, 0, 44)
gameLbl.BackgroundTransparency = 1
gameLbl.Text = string.format("Game: %s | Mode: %s | ID: %d", DetectedGame.name, DetectedGame.mode, DetectedGame.placeId)
gameLbl.TextColor3 = TEXT
gameLbl.TextSize = 11
gameLbl.Font = Enum.Font.Code
gameLbl.TextXAlignment = Enum.TextXAlignment.Left
gameLbl.TextYAlignment = Enum.TextYAlignment.Top
gameLbl.ZIndex = 8
gameLbl.Parent = s3

local sTheme = makeCard(settings, "theme & colors", 12, 220, 340, 185)
addDropdown(sTheme, "GUI Theme", "Theme", ThemeOptions, 34)
addDropdown(sTheme, "Accent Color", "AccentName", AccentOptions, 62)
addSlider(sTheme, "Panel Transparency %", "PanelTransparency", 0, 80, 90)

local swatchFrame = Instance.new("Frame")
swatchFrame.Position = UDim2.fromOffset(12, 124)
swatchFrame.Size = UDim2.new(1, -24, 0, 24)
swatchFrame.BackgroundTransparency = 1
swatchFrame.ZIndex = 8
swatchFrame.Parent = sTheme
local swatchList = Instance.new("UIListLayout")
swatchList.FillDirection = Enum.FillDirection.Horizontal
swatchList.Padding = UDim.new(0, 5)
swatchList.Parent = swatchFrame

local swatchColors = {
	{"Pink", Color3.fromRGB(255, 90, 200)}, {"Purple", Color3.fromRGB(180, 90, 255)},
	{"Cyan", Color3.fromRGB(60, 240, 255)}, {"Red", Color3.fromRGB(255, 70, 70)},
	{"Yellow", Color3.fromRGB(255, 220, 60)}, {"Green", Color3.fromRGB(60, 255, 120)},
	{"Blue", Color3.fromRGB(70, 150, 255)}, {"Orange", Color3.fromRGB(255, 160, 60)},
	{"Sakura", Color3.fromRGB(255, 120, 180)},
}
for _, sw in ipairs(swatchColors) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(24, 24)
	b.BackgroundColor3 = sw[2]
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = 9
	b.Parent = swatchFrame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function()
		Config.AccentName = sw[1]
		if uiRegistry.dropdowns["AccentName"] then uiRegistry.dropdowns["AccentName"]() end
		lastAccent = nil
	end)
end

local resetBtn = makeBtn(sTheme, "Reset GUI Defaults", 12, 154, 150)
resetBtn.MouseButton1Click:Connect(function()
	Config.Theme = "Dark"
	Config.AccentName = "Blue"
	Config.PanelTransparency = 20
	if uiRegistry.dropdowns["Theme"] then uiRegistry.dropdowns["Theme"]() end
	if uiRegistry.dropdowns["AccentName"] then uiRegistry.dropdowns["AccentName"]() end
	if uiRegistry.sliders["PanelTransparency"] then uiRegistry.sliders["PanelTransparency"]() end
	lastTheme, lastAccent, lastTrans = nil, nil, nil
end)

local unloadBtn = makeBtn(settings, "Uninject (Unload)", 366, 398, 340)
unloadBtn.BackgroundColor3 = Color3.fromRGB(45, 20, 25)
unloadBtn.MouseButton1Click:Connect(function()
	pcall(function() getgenv().swax = nil end)
	gui:Destroy()
end)

-- drag
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- keys
local heldKeys = {}
UserInputService.InputBegan:Connect(function(input, processed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local name = input.KeyCode.Name
	heldKeys[name] = true
	if Config.MenuKey ~= "None" and name == Config.MenuKey then
		main.Visible = not main.Visible
	elseif Config.UnloadKey ~= "None" and name == Config.UnloadKey then
		pcall(function() getgenv().swax = nil end)
		gui:Destroy()
	end
	if Config.SilentKey ~= "None" and name == Config.SilentKey then Config.SilentAim = not Config.SilentAim end
	if Config.AimbotKey ~= "None" and name == Config.AimbotKey then Config.Aimbot = not Config.Aimbot end
	if Config.RapidKey ~= "None" and name == Config.RapidKey then Config.RapidFire = not Config.RapidFire end
	if Config.AuraKey ~= "None" and name == Config.AuraKey then Config.KillAura = not Config.KillAura end
	if Config.AutoKey ~= "None" and name == Config.AutoKey then Config.AutoFire = not Config.AutoFire end
	if Config.TriggerKey ~= "None" and name == Config.TriggerKey then Config.Triggerbot = not Config.Triggerbot end
	if Config.ESPKey ~= "None" and name == Config.ESPKey then Config.ESP = not Config.ESP end
	if Config.FlyKey ~= "None" and name == Config.FlyKey then Config.Fly = not Config.Fly end
	for _, fn in pairs(uiRegistry.toggles) do fn() end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		heldKeys[input.KeyCode.Name] = false
	end
end)

-- ESP + tracers
local espFolder = Instance.new("Folder")
espFolder.Name = "swax_esp"
espFolder.Parent = gui
local tracerLayer = Instance.new("Frame")
tracerLayer.Size = UDim2.fromScale(1, 1)
tracerLayer.BackgroundTransparency = 1
tracerLayer.ZIndex = 1
tracerLayer.ClipsDescendants = false
tracerLayer.Parent = gui
local espCache = {}

local function createESP(p)
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundTransparency = 1
	box.ZIndex = 2
	box.Visible = false
	box.Parent = espFolder
	local stroke = Instance.new("UIStroke")
	stroke.Color = BLUE
	stroke.Thickness = 1.5
	stroke.Parent = box
	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, 0, 0, 14)
	nameLbl.Position = UDim2.new(0, 0, 0, -18)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = p.Name
	nameLbl.TextColor3 = TEXT
	nameLbl.TextSize = 11
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.ZIndex = 3
	nameLbl.Parent = box
	local hpBar = Instance.new("Frame")
	hpBar.AnchorPoint = Vector2.new(1, 1)
	hpBar.Position = UDim2.new(0, -4, 1, 0)
	hpBar.Size = UDim2.new(0, 3, 1, 0)
	hpBar.BackgroundColor3 = Color3.fromRGB(Config.HealthRed, Config.HealthGreen, Config.HealthBlue)
	hpBar.BorderSizePixel = 0
	hpBar.ZIndex = 3
	hpBar.Parent = box
	local hpLbl = Instance.new("TextLabel")
	hpLbl.Size = UDim2.new(1, 0, 0, 12)
	hpLbl.Position = UDim2.new(0, 0, 1, 2)
	hpLbl.BackgroundTransparency = 1
	hpLbl.TextColor3 = TEXT
	hpLbl.TextSize = 10
	hpLbl.Font = Enum.Font.Gotham
	hpLbl.ZIndex = 3
	hpLbl.Parent = box
	local distLbl = Instance.new("TextLabel")
	distLbl.Size = UDim2.new(1, 0, 0, 12)
	distLbl.Position = UDim2.new(0, 0, 0, -30)
	distLbl.BackgroundTransparency = 1
	distLbl.TextColor3 = MUTED
	distLbl.TextSize = 10
	distLbl.Font = Enum.Font.Gotham
	distLbl.ZIndex = 3
	distLbl.Parent = box
	local headDot = Instance.new("Frame")
	headDot.Size = UDim2.fromOffset(6, 6)
	headDot.AnchorPoint = Vector2.new(0.5, 0.5)
	headDot.Position = UDim2.new(0.5, 0, 0, -8)
	headDot.BackgroundColor3 = BLUE
	headDot.BorderSizePixel = 0
	headDot.Visible = false
	headDot.ZIndex = 4
	headDot.Parent = box
	Instance.new("UICorner", headDot).CornerRadius = UDim.new(1, 0)
	local tracer = Instance.new("Frame")
	tracer.AnchorPoint = Vector2.new(0, 0.5)
	tracer.BackgroundColor3 = colorMap.Green
	tracer.BorderSizePixel = 0
	tracer.ZIndex = 1
	tracer.Visible = false
	tracer.Parent = tracerLayer
	return {box = box, stroke = stroke, name = nameLbl, hpBar = hpBar, hpLbl = hpLbl, distLbl = distLbl, headDot = headDot, tracer = tracer}
end

local function hasLOS(part)
	local origin = Camera.CFrame.Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local excl = {}
	if LocalPlayer.Character then excl[#excl + 1] = LocalPlayer.Character end
	excl[#excl + 1] = part
	excl[#excl + 1] = part.Parent
	params.FilterDescendantsInstances = excl
	local result = workspace:Raycast(origin, part.Position - origin, params)
	return result == nil or result.Instance:IsDescendantOf(part.Parent)
end

local function teamOK(p)
	if not Config.TeamCheck then return true end
	if not LocalPlayer.Team then return true end
	return p.Team ~= LocalPlayer.Team
end

local function getBoxBounds(character)
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local found = false
	local vp = Camera.ViewportSize
	for _, d in ipairs(character:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Head" or d.Name == "Torso" or d.Name == "UpperTorso" or d.Name == "LowerTorso" or d.Name == "HumanoidRootPart" or d.Name:find("Leg") or d.Name:find("Arm")) then
			local pos, onScreen = Camera:WorldToViewportPoint(d.Position)
			if onScreen and pos.X >= 0 and pos.X <= vp.X and pos.Y >= 0 and pos.Y <= vp.Y then
				local offset = math.clamp(1200 / math.max(1, (Camera.CFrame.Position - d.Position).Magnitude), 2, 40)
				minX = math.min(minX, pos.X - offset)
				maxX = math.max(maxX, pos.X + offset)
				minY = math.min(minY, pos.Y - offset * 1.5)
				maxY = math.max(maxY, pos.Y + offset * 1.5)
				found = true
			end
		end
	end
	if not found then return nil end
	return minX, minY, maxX, maxY
end

local function updateESP()
	local vp = Camera.ViewportSize
	local startX, startY = vp.X / 2, vp.Y
	local tColor = resolveColor(Config.TracerColor)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and teamOK(p) then
			local root = p.Character:FindFirstChild("HumanoidRootPart")
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 then
				local entry = espCache[p]
				if not entry then entry = createESP(p); espCache[p] = entry end
				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
				local inBounds = onScreen and pos.X >= 0 and pos.X <= vp.X and pos.Y >= 0 and pos.Y <= vp.Y
				local los = hasLOS(root)
				local visible = inBounds and (not Config.WallCheck or los)
				if Config.ESP and visible then
					local minX, minY, maxX, maxY = getBoxBounds(p.Character)
					if minX then
						entry.box.Visible = true
						entry.box.Position = UDim2.fromOffset((minX + maxX) / 2, (minY + maxY) / 2)
						entry.box.Size = UDim2.fromOffset(math.max(maxX - minX, 12), math.max(maxY - minY, 24))
					else
						local dist = (Camera.CFrame.Position - root.Position).Magnitude
						local scale = math.clamp(800 / dist, 24, 140)
						entry.box.Visible = true
						entry.box.Position = UDim2.fromOffset(pos.X, pos.Y)
						entry.box.Size = UDim2.fromOffset(scale, scale * 2)
					end
					entry.stroke.Color = los and BLUE or Color3.fromRGB(255, 80, 80)
					entry.name.Visible = Config.ESPName
					entry.name.Text = p.Name
					entry.hpBar.BackgroundColor3 = Color3.fromRGB(Config.HealthRed, Config.HealthGreen, Config.HealthBlue)
					local frac = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
					entry.hpBar.Size = UDim2.new(0, 3, frac, 0)
					entry.hpLbl.Visible = Config.ESP_HP
					entry.hpLbl.Text = tostring(math.floor(hum.Health))
					local dist = (Camera.CFrame.Position - root.Position).Magnitude
					entry.distLbl.Visible = Config.DistanceText
					entry.distLbl.Text = string.format("%dm", math.floor(dist))
					entry.headDot.Visible = Config.HeadDot
				else
					entry.box.Visible = false
					entry.headDot.Visible = false
					entry.distLbl.Visible = false
				end

				if Config.Tracers and visible then
					local dx = pos.X - startX
					local dy = pos.Y - startY
					local len = math.sqrt(dx * dx + dy * dy)
					local ang = math.deg(math.atan2(dy, dx))
					entry.tracer.Visible = true
					entry.tracer.Position = UDim2.fromOffset(startX, startY)
					entry.tracer.Size = UDim2.fromOffset(len, 2)
					entry.tracer.Rotation = ang
					entry.tracer.BackgroundColor3 = tColor
				else
					entry.tracer.Visible = false
				end
			end
		elseif espCache[p] then
			espCache[p].box.Visible = false
			espCache[p].tracer.Visible = false
		end
	end
end

Players.PlayerRemoving:Connect(function(p)
	if espCache[p] then
		espCache[p].box:Destroy()
		espCache[p].tracer:Destroy()
		espCache[p] = nil
	end
end)

-- targeting helpers
local function partFor(character, forcedPart)
	local mode = forcedPart or Config.Hitpart
	if Config.LockLegs and not forcedPart then mode = "Legs" end
	local part
	if mode == "Head" then
		part = character:FindFirstChild("Head")
	elseif mode == "Torso" then
		part = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	elseif mode == "Legs" then
		for _, n in ipairs({"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftLeg","RightLeg"}) do
			local c = character:FindFirstChild(n)
			if c then part = c; break end
		end
	end
	if not part then part = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head") end
	return part
end

local function getCursorPos()
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter and UserInputService.GetMouseLocation then
		local ok, loc = pcall(function() return UserInputService:GetMouseLocation() end)
		if ok and loc then return loc end
	end
	return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end

local function getTarget(forcedPart)
	local cursor = getCursorPos()
	local best, bestScore = nil, math.huge
	local vp = Camera.ViewportSize
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and teamOK(p) then
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			local part = partFor(p.Character, forcedPart)
			if part and hum and hum.Health > 0 then
				local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen and screen.X >= 0 and screen.X <= vp.X and screen.Y >= 0 and screen.Y <= vp.Y then
					local d = (Vector2.new(screen.X, screen.Y) - cursor).Magnitude
					if d <= Config.FOVRadius then
						if not Config.WallCheck or hasLOS(part) then
							local score = d
							if Config.Priority == "Lowest HP" then score = hum.Health end
							if score < bestScore then
								best = part
								bestScore = score
							end
						end
					end
				end
			end
		end
	end
	return best
end

-- True silent aim: ray redirection without moving cursor
local function silentAimAllowed()
	if not Config.SilentAim then return false end
	if Config.Activation == "Hold Key" then
		return Config.SilentKey ~= "None" and heldKeys[Config.SilentKey] or false
	end
	return true
end

local function fireWeaponOnce()
	local char = LocalPlayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function() tool:Deactivate() end)
		pcall(function() tool:Activate() end)
	end
	pcall(function() mouse1click() end)
end

local currentSilentTarget = nil
local hookBusy = false

local function computeSilentTarget()
	if not silentAimAllowed() then return nil end
	local t = getTarget()
	if not t then return nil end
	return t
end

local function redirectedPoint(origin)
	local t = currentSilentTarget or computeSilentTarget()
	if not t then return nil end
	if math.random(1, 100) > Config.HitpartChance then return nil end
	local predicted = t.Position + (t.Velocity * Config.Prediction)
	if Config.WallCheck and not hasLOS(t) then return nil end
	return predicted
end

-- workspace.Raycast hook
pcall(function()
	if hookfunction then
		local oldRaycast = workspace.Raycast
		local hooked = hookfunction(oldRaycast, function(...)
			local args = {...}
			local isMethod = typeof(args[1]) == "Instance"
			local origin = isMethod and args[2] or args[1]
			local direction = isMethod and args[3] or args[2]
			local params = isMethod and args[4] or args[3]
			if not hookBusy and Config.SilentAim and silentAimAllowed() and typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
				local camPos = workspace.CurrentCamera.CFrame.Position
				if (origin - camPos).Magnitude < 25 and direction.Magnitude > 1 then
					local look = workspace.CurrentCamera.CFrame.LookVector
					if direction.Unit:Dot(look) > 0.2 then
						local target = redirectedPoint(origin)
						if target then
							direction = (target - origin)
							if isMethod then args[3] = direction else args[2] = direction end
						end
					end
				end
			end
			hookBusy = true
			local ok, res = pcall(function() return oldRaycast(table.unpack(args)) end)
			hookBusy = false
			if ok then return res end
			return oldRaycast(...)
		end)
		-- fallback if hookfunction returns nothing/fails silently
	end
end)

-- mouse metatable hook (no cursor movement)
pcall(function()
	local mouse = LocalPlayer:GetMouse()
	local mt = getrawmetatable and getrawmetatable(mouse)
	local oldIndex = mt and mt.__index
	if mt and oldIndex and setreadonly then
		setreadonly(mt, false)
		mt.__index = function(self, key)
			if self == mouse and silentAimAllowed() then
				local t = currentSilentTarget or computeSilentTarget()
				if t and math.random(1, 100) <= Config.HitpartChance then
					local predicted = t.Position + (t.Velocity * Config.Prediction)
					local camPos = Camera.CFrame.Position
					if key == "Hit" then return CFrame.new(predicted)
					elseif key == "Target" then return t
					elseif key == "UnitRay" then return Ray.new(camPos, (predicted - camPos).Unit)
					elseif key == "Origin" then return camPos end
				end
			end
			return oldIndex(self, key)
		end
		setreadonly(mt, true)
	end
end)

-- try camera ray hooks (some executors support)
pcall(function()
	if hookfunction then
		local cam = workspace.CurrentCamera
		local oldSP = cam.ScreenPointToRay
		if oldSP then
			hookfunction(oldSP, function(...)
				local args = {...}
				if Config.SilentAim and silentAimAllowed() then
					local camPos = workspace.CurrentCamera.CFrame.Position
					local t = currentSilentTarget or computeSilentTarget()
					if t and math.random(1, 100) <= Config.HitpartChance then
						local predicted = t.Position + (t.Velocity * Config.Prediction)
						return Ray.new(camPos, (predicted - camPos).Unit)
					end
				end
				return oldSP(...)
			end)
		end
	end
end)

local mouseDown = false
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 then
		mouseDown = true
	end
end)
UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 then mouseDown = false end
end)

-- update silent target continuously
RunService.RenderStepped:Connect(function()
	pcall(function()
		Camera = workspace.CurrentCamera
		currentSilentTarget = computeSilentTarget()
	end)
end)

-- Aimbot cursor lock
RunService:BindToRenderStep("swax_aimbot", Enum.RenderPriority.Camera.Value + 1, function(dt)
	pcall(function()
		Camera = workspace.CurrentCamera
		local cursor = getCursorPos()
		fovFrame.Visible = Config.ShowFOV
		fovStroke.Color = resolveColor(Config.FOVColor)
		if Config.ShowFOV then
			fovFrame.Position = UDim2.fromOffset(cursor.X, cursor.Y)
			fovFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
		end

		if Config.Aimbot then
			local active = true
			if Config.Activation == "Hold Key" then
				active = Config.AimbotKey ~= "None" and heldKeys[Config.AimbotKey] or false
			end
			if active then
				local target = getTarget(Config.AimbotPart)
				if target and math.random(1, 100) <= Config.HitpartChance then
					local predicted = target.Position + (target.Velocity * Config.Prediction)
					local screen, onScreen = Camera:WorldToViewportPoint(predicted)
					if onScreen then
						local dx = screen.X - cursor.X
						local dy = screen.Y - cursor.Y
						local smooth = math.clamp(Config.Smoothness, 0.05, 1)
						if mousemoverel then
							pcall(function() mousemoverel(dx * smooth, dy * smooth) end)
						else
							Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, predicted), smooth)
						end
					end
				end
			end
		end
	end)
end)

-- Recoil camera cancellation (0 recoil while firing)
local aimYaw, aimPitch = 0, 0
local prevMouseDelta = Vector2.new(0, 0)
local syncAim = true
RunService:BindToRenderStep("swax_recoil", Enum.RenderPriority.Camera.Value + 2, function(dt)
	pcall(function()
		Camera = workspace.CurrentCamera
		local md = UserInputService:GetMouseDelta()
		local look = Camera.CFrame.LookVector
		local curYaw = math.atan2(-look.X, -look.Z)
		local curPitch = math.asin(math.clamp(look.Y, -1, 1))

		if Config.NoRecoil and mouseDown then
			if syncAim then
				aimYaw, aimPitch = curYaw, curPitch
				syncAim = false
			end
			local sens = math.clamp(UserInputService.MouseDeltaSensitivity or 1, 0.1, 5) * 0.003
			aimYaw -= md.X * sens
			aimPitch = math.clamp(aimPitch - md.Y * sens, -math.rad(85), math.rad(85))
			Camera.CFrame = CFrame.new(Camera.CFrame.Position) * CFrame.fromOrientation(aimPitch, aimYaw, 0)
		else
			syncAim = true
		end
	end)
end)

-- hitbox
local hitboxCache, origSizes = {}, {}
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.HitboxExpand then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character and teamOK(p) then
					local part = p.Character:FindFirstChild(Config.HitboxPart)
					if part and part:IsA("BasePart") then
						if not origSizes[part] then origSizes[part] = part.Size end
						part.Size = origSizes[part] * 2.5
						hitboxCache[part] = true
					end
				end
			end
		else
			for part in pairs(hitboxCache) do
				if part.Parent and origSizes[part] then part.Size = origSizes[part] end
				hitboxCache[part] = nil
				origSizes[part] = nil
			end
		end
	end)
end)

-- kill aura
local auraCooldown = 0
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.KillAura then
			if tick() - auraCooldown < 0.06 then return end
			local char = LocalPlayer.Character
			if not char then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local best, bestDist = nil, Config.AuraRange
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character and teamOK(p) then
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					local pr = p.Character:FindFirstChild("HumanoidRootPart")
					if hum and pr and hum.Health > 0 then
						local d = (root.Position - pr.Position).Magnitude
						if d <= bestDist then best = pr; bestDist = d end
					end
				end
			end
			if best then
				root.CFrame = CFrame.new(best.Position + Vector3.new(0, 1, 0), best.Position)
				for _ = 1, 6 do fireWeaponOnce() end
			end
			auraCooldown = tick()
		end
	end)
end)

-- fly
local flyBV, flyBG
RunService.Heartbeat:Connect(function()
	pcall(function()
		local char = LocalPlayer.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return end
		if Config.SpeedEnabled then hum.WalkSpeed = Config.WalkSpeed end
		if Config.Fly then
			hum.PlatformStand = true
			if not flyBV or flyBV.Parent ~= root then
				if flyBV then flyBV:Destroy() end
				if flyBG then flyBG:Destroy() end
				flyBV = Instance.new("BodyVelocity")
				flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				flyBV.Velocity = Vector3.zero
				flyBV.Parent = root
				flyBG = Instance.new("BodyGyro")
				flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
				flyBG.P = 1000
				flyBG.D = 50
				flyBG.Parent = root
			end
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
			if dir.Magnitude > 0 then dir = dir.Unit end
			flyBV.Velocity = dir * Config.FlySpeed
			flyBG.CFrame = Camera.CFrame
		else
			if flyBV then flyBV:Destroy(); flyBV = nil end
			if flyBG then flyBG:Destroy(); flyBG = nil end
			if hum.PlatformStand then hum.PlatformStand = false end
		end
	end)
end)

-- anti legs
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.AntiLegs then
			local char = LocalPlayer.Character
			if char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum and not Config.Fly then
					hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
					hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
					hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
					hum.PlatformStand = false
					if hum.Sit then hum.Sit = false end
					if hum:GetState() == Enum.HumanoidStateType.Ragdoll or hum:GetState() == Enum.HumanoidStateType.FallingDown then
						hum:ChangeState(Enum.HumanoidStateType.Running)
					end
					for _, c in ipairs(char:GetDescendants()) do
						if c:IsA("BallSocketConstraint") or c:IsA("NoCollisionConstraint") or c:IsA("BodyAngularVelocity") then
							c:Destroy()
						end
					end
				end
			end
		end
	end)
end)

-- rapid / auto / trigger (improved semi-auto handling)
task.spawn(function()
	local rapidAcc, autoAcc = 0, 0
	while gui.Parent do
		local step = task.wait(0.004)
		pcall(function()
			local char = LocalPlayer.Character
			local tool = char and char:FindFirstChildOfClass("Tool")

			if Config.AutoFire and mouseDown then
				autoAcc += step
				local interval = 1 / math.max(1, Config.AutoFireSpeed)
				while autoAcc >= interval do
					if tool then
						pcall(function() tool:Deactivate() end)
						pcall(function() tool:Activate() end)
					end
					pcall(function()
						if mouse1press and mouse1release then
							mouse1press()
							task.wait(0.005)
							mouse1release()
						else
							mouse1click()
						end
					end)
					autoAcc -= interval
				end
			else
				autoAcc = 0
			end

			if Config.RapidFire and mouseDown then
				rapidAcc += step
				local interval = 1 / math.max(1, Config.RapidSpeed)
				while rapidAcc >= interval do
					if tool then
						pcall(function() tool:Deactivate() end)
						pcall(function() tool:Activate() end)
					end
					pcall(function() mouse1click() end)
					rapidAcc -= interval
				end
			else
				rapidAcc = 0
			end

			if Config.Triggerbot then
				local cursor = getCursorPos()
				local target = getTarget(Config.AimbotPart)
				if target then
					local screen, onScreen = Camera:WorldToViewportPoint(target.Position)
					if onScreen then
						local d = (Vector2.new(screen.X, screen.Y) - cursor).Magnitude
						if d <= Config.TriggerRadius then
							fireWeaponOnce()
						end
					end
				end
			end
		end)
	end
end)

-- recoil / spread / ammo (stronger zeroing)
RunService.Heartbeat:Connect(function()
	pcall(function()
		local char = LocalPlayer.Character
		if not char then return end
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			if Config.NoSpread then
				for _, d in ipairs(tool:GetDescendants()) do
					if d:IsA("NumberValue") or d:IsA("IntValue") then
						local n = d.Name:lower()
						if n:find("spread") or n:find("accuracy") then pcall(function() d.Value = 0 end) end
					end
				end
				pcall(function() tool:SetAttribute("Spread", 0) end)
			end
			if Config.NoRecoil then
				for _, d in ipairs(tool:GetDescendants()) do
					if d:IsA("NumberValue") or d:IsA("IntValue") then
						local n = d.Name:lower()
						if n:find("recoil") or n:find("kick") or n:find("shake") or n:find("camera") then
							pcall(function() d.Value = 0 end)
						end
					end
				end
				pcall(function() tool:SetAttribute("Recoil", 0) end)
				pcall(function() tool:SetAttribute("RecoilX", 0) end)
				pcall(function() tool:SetAttribute("RecoilY", 0) end)
			end
		end
		if Config.NoRecoil or Config.NoShake then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then hum.CameraOffset = hum.CameraOffset:Lerp(Vector3.zero, 0.7) end
		end
	end)
end)

RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.InfAmmoVis then
			local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
			local char = LocalPlayer.Character
			local function patch(container)
				if not container then return end
				for _, t in ipairs(container:GetChildren()) do
					if t:IsA("Tool") then
						for _, d in ipairs(t:GetDescendants()) do
							if (d:IsA("IntValue") or d:IsA("NumberValue")) and (d.Name:lower():find("ammo") or d.Name:lower():find("mag")) then
								pcall(function() d.Value = 30 end)
							end
						end
					end
				end
			end
			patch(bp); patch(char)
		end
	end)
end)

-- skies
local skyObjects = {}
local function clearSky()
	for _, obj in pairs(skyObjects) do pcall(function() obj:Destroy() end) end
	skyObjects = {}
end
local function applySky(preset)
	clearSky()
	if preset == "None" then return end
	local presets = {
		["Galaxy Sky"] = { tex = "rbxassetid://1594083967", fog = Color3.fromRGB(25, 10, 50), ambient = Color3.fromRGB(80, 50, 140), cc = Color3.fromRGB(150, 120, 255), bloom = 0.6 },
		["Anime Sky"] = { tex = "rbxassetid://271042910", fog = Color3.fromRGB(255, 180, 220), ambient = Color3.fromRGB(255, 220, 240), cc = Color3.fromRGB(255, 180, 230), bloom = 0.4 },
		["Red Aurora"] = { tex = "rbxassetid://271042910", fog = Color3.fromRGB(120, 20, 30), ambient = Color3.fromRGB(200, 80, 90), cc = Color3.fromRGB(255, 120, 120), bloom = 0.5 },
		["Blue Aurora"] = { tex = "rbxassetid://271042910", fog = Color3.fromRGB(20, 60, 120), ambient = Color3.fromRGB(80, 150, 220), cc = Color3.fromRGB(120, 200, 255), bloom = 0.5 },
	}
	local p = presets[preset]
	if not p then return end
	local sky = Instance.new("Sky")
	sky.SkyboxBk = p.tex; sky.SkyboxBt = p.tex; sky.SkyboxLf = p.tex
	sky.SkyboxRt = p.tex; sky.SkyboxFr = p.tex; sky.SkyboxUp = p.tex
	sky.Parent = Lighting
	skyObjects[#skyObjects + 1] = sky
	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor = p.cc
	cc.Parent = Lighting
	skyObjects[#skyObjects + 1] = cc
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.3
	atmo.Color = p.ambient
	atmo.Parent = Lighting
	skyObjects[#skyObjects + 1] = atmo
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = p.bloom
	bloom.Parent = Lighting
	skyObjects[#skyObjects + 1] = bloom
	Lighting.FogColor = p.fog
	Lighting.OutdoorAmbient = p.ambient
end

local lastSky = "None"
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.Sky ~= lastSky then
			lastSky = Config.Sky
			applySky(Config.Sky)
		end
	end)
end)

-- THEME SYSTEM (upgraded Sakura & Black Hole)
local function makeRect(color, transparency, pos, size, rot, corner)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = color
	f.BackgroundTransparency = transparency or 0
	f.BorderSizePixel = 0
	f.Position = pos or UDim2.fromOffset(0, 0)
	f.Size = size or UDim2.fromOffset(10, 10)
	f.Rotation = rot or 0
	f.ZIndex = 2
	f.Parent = themeLayer
	if corner then
		local c = Instance.new("UICorner")
		c.CornerRadius = corner
		c.Parent = f
	end
	return f
end

local function addGradient(frame, colorSeq, rot)
	local g = Instance.new("UIGradient")
	g.Color = colorSeq
	g.Rotation = rot or 0
	g.Parent = frame
	return g
end

local function clearTheme()
	for _, c in ipairs(themeLayer:GetChildren()) do c:Destroy() end
	themeAnim = {}
end

local function buildSakura()
	themeLayer.BackgroundColor3 = Color3.fromRGB(255, 232, 244)
	local bg = makeRect(Color3.fromRGB(255, 220, 238), 0, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), 0, UDim.new(0, 12))
	bg.ZIndex = 1
	addGradient(bg, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 190, 220)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 225, 240)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 245, 250)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 210, 228)),
	}), 90)

	-- soft sun glow
	for i = 1, 5 do
		local glow = makeRect(Color3.fromRGB(255, 245, 235), 0.75 - i * 0.08, UDim2.fromOffset(520 - i * 30, 60 - i * 30), UDim2.fromOffset(160 + i * 60, 160 + i * 60), 0, UDim.new(1, 0))
		glow.ZIndex = 2
	end

	-- distant soft hills
	for i = 1, 3 do
		local hill = makeRect(Color3.fromRGB(255, 200, 222), 0.65, UDim2.fromOffset(-80 + i * 80, 360 + i * 18), UDim2.fromOffset(420, 260), -6 + i * 4, UDim.new(0.5, 0.5))
		hill.ZIndex = 2
	end

	local function drawBranch(x, y, len, thick, angle, depth, col)
		local bx, by = x, y
		for seg = 1, math.max(2, math.floor(len / 28)) do
			local t = seg / math.max(2, math.floor(len / 28))
			local segLen = 26
			local rot = angle
			local br = makeRect(col, 0.15, UDim2.fromOffset(bx, by), UDim2.fromOffset(segLen, thick * (1 - t * 0.4)), rot, UDim.new(0, 6))
			br.ZIndex = depth
			bx += math.cos(math.rad(rot)) * segLen
			by += math.sin(math.rad(rot)) * segLen
		end
		if depth > 1 then
			drawBranch(bx, by, len * 0.65, thick * 0.7, angle - math.random(18, 42), depth - 1, col)
			drawBranch(bx, by, len * 0.65, thick * 0.7, angle + math.random(18, 42), depth - 1, col)
			if math.random() < 0.7 then
				drawBranch(bx, by, len * 0.55, thick * 0.6, angle + math.random(-15, 15), depth - 1, col)
			end
		end
		return bx, by
	end

	local function blossomCluster(cx, cy, radius, count, z)
		for i = 1, count do
			local ang = math.random() * math.pi * 2
			local dist = math.random() * radius
			local bx = cx + math.cos(ang) * dist
			local by = cy + math.sin(ang) * dist
			local sz = math.random(12, 34)
			local b = makeRect(Color3.fromRGB(255, math.random(140, 200), math.random(190, 235)), math.random(8, 35) / 100, UDim2.fromOffset(bx - sz / 2, by - sz / 2), UDim2.fromOffset(sz, sz), math.random(0, 360), UDim.new(1, 0))
			b.ZIndex = z
			local g = addGradient(b, ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 175, 215)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 170)),
			}), math.random(0, 360))
			-- inner bright dot
			local core = makeRect(Color3.fromRGB(255, 245, 250), 0.2, UDim2.fromOffset(bx - sz / 5, by - sz / 5), UDim2.fromOffset(sz * 0.4, sz * 0.4), 0, UDim.new(1, 0))
			core.ZIndex = z + 1
		end
	end

	local function tree(baseX, baseY, dir, scale, z, trunkCol, blossomRadius, blossomCount)
		-- root/trunk with layered segments
		local trunkH = 260 * scale
		local tw = 26 * scale
		for i = 0, 7 do
			local t = i / 7
			local wx = tw * (1 - t * 0.55)
			local seg = makeRect(trunkCol, 0.1, UDim2.fromOffset(baseX - wx / 2 + dir * t * 18, baseY - t * trunkH), UDim2.fromOffset(wx, trunkH / 7 + 4), dir * (4 - t * 6), UDim.new(0, 5))
			seg.ZIndex = z
		end
		local topX = baseX + dir * 22
		local topY = baseY - trunkH
		local b1x, b1y = drawBranch(topX, topY + 10, 150 * scale, tw * 0.65, dir > 0 and -150 or -30, 3, trunkCol)
		local b2x, b2y = drawBranch(topX, topY + 40, 130 * scale, tw * 0.55, dir > 0 and -30 or -150, 3, trunkCol)
		blossomCluster(b1x, b1y, blossomRadius, blossomCount, z + 1)
		blossomCluster(b2x, b2y, blossomRadius * 0.9, blossomCount * 0.8, z + 1)
		blossomCluster(topX, topY - 10, blossomRadius * 0.8, blossomCount * 0.6, z + 2)
	end

	-- back tree (paler)
	tree(95, 560, -1, 0.9, 3, Color3.fromRGB(92, 62, 72), 85, 42)
	-- front right tree (richer)
	tree(690, 580, 1, 1.1, 4, Color3.fromRGB(62, 40, 48), 100, 55)

	-- bottom fog
	local fog = makeRect(Color3.fromRGB(255, 235, 245), 0.35, UDim2.fromOffset(0, 430), UDim2.fromScale(1, 130), 0, UDim.new(0, 0))
	fog.ZIndex = 5
	addGradient(fog, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 248)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 220, 238)),
	}), 90)

	-- falling petals
	for i = 1, 45 do
		local sz = math.random(6, 14)
		local p = makeRect(Color3.fromRGB(255, math.random(140, 190), math.random(200, 235)), math.random(8, 40) / 100, UDim2.fromOffset(math.random(0, 760), math.random(-560, 0)), UDim2.fromOffset(sz, sz), math.random(0, 360), UDim.new(1, 0))
		p.ZIndex = 6
		addGradient(p, ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 180)),
		}), 45)
		themeAnim[#themeAnim + 1] = { frame = p, x = p.Position.X.Offset, y = p.Position.Y.Offset, speed = math.random(28, 75), drift = math.random(-18, 18), rot = math.random(-45, 45), sway = math.random() * 6.28 }
	end
end

local function buildGalaxy()
	themeLayer.BackgroundColor3 = Color3.fromRGB(18, 14, 42)
	local bg = makeRect(Color3.fromRGB(20, 14, 46), 0, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), 0, UDim.new(0, 12))
	bg.ZIndex = 1
	addGradient(bg, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 10, 30)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(50, 30, 110)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(120, 70, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 140, 220)),
	}), 55)
	for i = 1, 6 do
		local neb = makeRect(Color3.fromRGB(math.random(120, 210), math.random(70, 140), 255), 0.78, UDim2.fromOffset(math.random(-140, 560), math.random(-120, 360)), UDim2.fromOffset(math.random(240, 380), math.random(180, 320)), math.random(0, 360), UDim.new(1, 0))
		neb.ZIndex = 2
		addGradient(neb, ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 60, 200)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 110, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 230)),
		}), math.random(0, 360))
	end
	for i = 1, 65 do
		local sz = math.random(2, 5)
		local star = makeRect(Color3.fromRGB(255, 255, 255), math.random(0, 35) / 100, UDim2.fromOffset(math.random(0, 760), math.random(0, 560)), UDim2.fromOffset(sz, sz), 0, UDim.new(1, 0))
		star.ZIndex = 3
		themeAnim[#themeAnim + 1] = { frame = star, star = true, phase = math.random() * 6.28, speed = math.random(2, 6) }
	end
end

local function buildBlackHole()
	themeLayer.BackgroundColor3 = Color3.fromRGB(4, 5, 10)
	local bg = makeRect(Color3.fromRGB(4, 5, 10), 0, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), 0, UDim.new(0, 12))
	bg.ZIndex = 1
	addGradient(bg, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 5, 12)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 10, 30)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 6, 20)),
	}), 90)

	-- starfield
	for i = 1, 80 do
		local sz = math.random(1, 4)
		local star = makeRect(Color3.fromRGB(235, 240, 255), math.random(0, 50) / 100, UDim2.fromOffset(math.random(0, 760), math.random(0, 560)), UDim2.fromOffset(sz, sz), 0, UDim.new(1, 0))
		star.ZIndex = 2
		themeAnim[#themeAnim + 1] = { frame = star, star = true, phase = math.random() * 6.28, speed = math.random(1, 4) }
	end

	local cx, cy = 380, 275
	-- faint outer lens halo
	for i = 1, 3 do
		local halo = makeRect(Color3.fromRGB(150, 130, 255), 1, UDim2.fromOffset(cx - (190 + i * 30), cy - (190 + i * 30)), UDim2.fromOffset((380 + i * 60), (380 + i * 60)), 0, UDim.new(1, 0))
		halo.ZIndex = 2
		local st = Instance.new("UIStroke")
		st.Color = i == 1 and Color3.fromRGB(180, 160, 255) or Color3.fromRGB(120, 100, 220)
		st.Thickness = 1
		st.Transparency = 0.75 + i * 0.04
		st.Parent = halo
		themeAnim[#themeAnim + 1] = { frame = halo, ring = true, rotSpeed = 0, pulse = true, phase = math.random() * 6.28 }
	end

	-- tilted accretion disk streaks (front/back layering)
	local diskAngle = -0.28 -- tilt radians (~ -16 deg)
	local count = 90
	for i = 1, count do
		local ang = (i / count) * math.pi * 2
		local rx = 250
		local ry = 58
		local szW = math.random(26, 62)
		local szH = math.random(2, 5)
		local col = Color3.fromRGB(255, 255, 255)
		if i % 5 == 0 then col = Color3.fromRGB(255, 190, 240)
		elseif i % 3 == 0 then col = Color3.fromRGB(170, 140, 255)
		elseif i % 7 == 0 then col = Color3.fromRGB(120, 190, 255) end
		local s = makeRect(col, math.random(0, 30) / 100, UDim2.fromOffset(cx, cy), UDim2.fromOffset(szW, szH), 0, UDim.new(1, 0))
		themeAnim[#themeAnim + 1] = {
			frame = s, orbit = true, angle = ang, rx = rx, ry = ry, tilt = diskAngle,
			cx = cx, cy = cy, speed = math.random(35, 75) / 100, elong = szW,
		}
	end

	-- bright photon ring
	local photon = makeRect(Color3.new(), 1, UDim2.fromOffset(cx - 74, cy - 74), UDim2.fromOffset(148, 148), 0, UDim.new(1, 0))
	photon.ZIndex = 5
	local phStroke = Instance.new("UIStroke")
	phStroke.Color = Color3.fromRGB(235, 225, 255)
	phStroke.Thickness = 5
	phStroke.Transparency = 0.05
	phStroke.Parent = photon
	themeAnim[#themeAnim + 1] = { frame = photon, stroke = phStroke, pulse = true, phase = 0 }

	-- inner black event horizon
	local hole = makeRect(Color3.fromRGB(0, 0, 0), 0, UDim2.fromOffset(cx - 70, cy - 70), UDim2.fromOffset(140, 140), 0, UDim.new(1, 0))
	hole.ZIndex = 6
	local holeStroke = Instance.new("UIStroke")
	holeStroke.Color = Color3.fromRGB(80, 70, 120)
	holeStroke.Thickness = 2
	holeStroke.Transparency = 0.4
	holeStroke.Parent = hole
	themeAnim[#themeAnim + 1] = { frame = hole, stroke = holeStroke, pulse = true, phase = 1.2 }

	-- vertical lensing arcs
	for i = 1, 2 do
		local arc = makeRect(Color3.new(), 1, UDim2.fromOffset(cx - 95, cy - 115), UDim2.fromOffset(190, 230), 0, UDim.new(1, 0))
		arc.ZIndex = i == 1 and 3 or 4
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(210, 190, 255)
		st.Thickness = 2
		st.Transparency = 0.55
		st.Parent = arc
		themeAnim[#themeAnim + 1] = { frame = arc, ring = true, rotSpeed = i == 1 and 0.6 or -0.6 }
	end

	-- orbiting sparkles
	for i = 1, 35 do
		local sz = math.random(2, 5)
		local p = makeRect(Color3.fromRGB(235, 220, 255), math.random(0, 30) / 100, UDim2.fromOffset(cx, cy), UDim2.fromOffset(sz, sz), 0, UDim.new(1, 0))
		p.ZIndex = 4
		themeAnim[#themeAnim + 1] = { frame = p, orbit = true, angle = math.random() * 6.28, rx = math.random(190, 280), ry = math.random(40, 80), tilt = diskAngle, cx = cx, cy = cy, speed = math.random(55, 120) / 100, elong = sz }
	end
end

local function applyTheme(name)
	clearTheme()
	if name == "Sakura" then buildSakura()
	elseif name == "Galaxy" then buildGalaxy()
	elseif name == "Black Hole" then buildBlackHole()
	else themeLayer.BackgroundColor3 = BG end
end

function refreshAccent()
	accentColor = resolveColor(Config.AccentName)
	mStroke.Color = accentColor
	for _, t in ipairs(accentTargets.titles) do t.TextColor3 = accentColor end
	for _, f in ipairs(accentTargets.sliderFills) do f.BackgroundColor3 = accentColor end
	for _, fn in pairs(uiRegistry.toggles) do fn() end
	if activeTabButton then activeTabButton.BackgroundColor3 = accentColor end
	for _, tb in ipairs(tabButtons) do
		if tb ~= activeTabButton then
			tb.BackgroundColor3 = (Config.Theme == "Dark") and Color3.fromRGB(20, 24, 34) or Color3.fromRGB(235, 235, 248)
		end
	end
end

local function applyThemeVisuals()
	local darkTheme = (Config.Theme == "Dark")
	local trans = math.clamp(Config.PanelTransparency / 100, 0, 0.85)
	local cardColor = darkTheme and CARD or Color3.fromRGB(250, 250, 255)
	local cardTrans = darkTheme and trans or math.clamp(0.10 + trans * 0.8, 0.10, 0.85)
	for _, c in ipairs(allCards) do
		c.BackgroundColor3 = cardColor
		c.BackgroundTransparency = cardTrans
	end
	for _, b in ipairs(allBars) do
		b.BackgroundColor3 = darkTheme and PANEL or Color3.fromRGB(246, 246, 253)
		b.BackgroundTransparency = darkTheme and trans or math.clamp(0.14 + trans * 0.7, 0.14, 0.8)
	end
	for _, tb in ipairs(tabButtons) do
		if tb ~= activeTabButton then
			tb.BackgroundColor3 = darkTheme and Color3.fromRGB(20, 24, 34) or Color3.fromRGB(235, 235, 248)
			tb.BackgroundTransparency = darkTheme and 0 or 0.25
		else
			tb.BackgroundColor3 = accentColor
			tb.BackgroundTransparency = 0
		end
	end
	mStroke.Color = accentColor
	local textCol = darkTheme and Color3.fromRGB(220, 230, 245) or Color3.fromRGB(18, 20, 32)
	local mutedCol = darkTheme and MUTED or Color3.fromRGB(75, 80, 100)
	for _, d in ipairs(main:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			if not d:GetAttribute("AccentText") then
				if d.ClassName == "TextBox" then
					d.TextColor3 = textCol
					d.PlaceholderColor3 = mutedCol
					if darkTheme then
						d.BackgroundColor3 = Color3.fromRGB(14, 17, 25)
						d.BackgroundTransparency = 0
					else
						d.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						d.BackgroundTransparency = 0.25
					end
				else
					d.TextColor3 = textCol
				end
			end
		end
	end
	if activeTabButton then activeTabButton.TextColor3 = Color3.fromRGB(255, 255, 255) end
	for _, d in ipairs(main:GetDescendants()) do
		if d:IsA("TextButton") and d ~= activeTabButton then
			local n = d.Text
			if n == "Save Code" or n == "Load Code" or n == "Copy Code" or n == "Reset GUI Defaults" or n == "Uninject (Unload)" then
				d.BackgroundColor3 = darkTheme and Color3.fromRGB(30, 36, 52) or Color3.fromRGB(225, 225, 242)
				d.BackgroundTransparency = darkTheme and 0 or 0.15
			end
		end
	end
	refreshAccent()
end

-- theme animation
RunService.RenderStepped:Connect(function(dt)
	pcall(function()
		local t = tick()
		for _, a in ipairs(themeAnim) do
			if a.star then
				local v = t * a.speed + a.phase
				a.frame.BackgroundTransparency = 0.15 + 0.55 * math.abs(math.sin(v))
			elseif a.orbit then
				a.angle = a.angle + a.speed * dt
				local ex = math.cos(a.angle) * a.rx
				local ey = math.sin(a.angle) * a.ry
				local ct, st = math.cos(a.tilt), math.sin(a.tilt)
				local px = a.cx + ex * ct - ey * st
				local py = a.cy + ex * st + ey * ct
				a.frame.Position = UDim2.fromOffset(px - a.elong / 2, py)
				-- tangent angle
				local dx = -math.sin(a.angle) * a.rx * ct - math.cos(a.angle) * a.ry * st
				local dy = -math.sin(a.angle) * a.rx * st + math.cos(a.angle) * a.ry * ct
				a.frame.Rotation = math.deg(math.atan2(dy, dx))
				a.frame.ZIndex = (math.sin(a.angle) > 0) and 7 or 3
			elseif a.pulse then
				if a.stroke then
					a.stroke.Transparency = 0.05 + 0.25 * (0.5 + 0.5 * math.sin(t * 2.2 + (a.phase or 0)))
					a.stroke.Thickness = 4 + 1.2 * math.sin(t * 2.2 + (a.phase or 0))
				end
			elseif a.ring then
				a.frame.Rotation = a.frame.Rotation + (a.rotSpeed or 0) * dt * 60
			else
				a.sway = (a.sway or 0) + dt * 2
				a.y = a.y + a.speed * dt
				a.x = a.x + (a.drift + math.sin(a.sway) * 12) * dt
				if a.y > 570 then a.y = -20; a.x = math.random(0, 760) end
				if a.x > 780 then a.x = -20 elseif a.x < -20 then a.x = 780 end
				a.frame.Position = UDim2.fromOffset(a.x, a.y)
				a.frame.Rotation = a.frame.Rotation + a.rot * dt
			end
		end
	end)
end)

RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.Theme ~= lastTheme then
			lastTheme = Config.Theme
			applyTheme(Config.Theme)
			applyThemeVisuals()
		end
		if Config.AccentName ~= lastAccent then
			lastAccent = Config.AccentName
			refreshAccent()
		end
		if Config.PanelTransparency ~= lastTrans then
			lastTrans = Config.PanelTransparency
			applyThemeVisuals()
		end
		if Config.AccentName == "Rainbow" then refreshAccent() end
	end)
end)

applyTheme(Config.Theme)
applyThemeVisuals()

RunService.RenderStepped:Connect(function()
	pcall(function()
		Camera = workspace.CurrentCamera
		updateESP()
	end)
end)

task.spawn(function()
	while gui.Parent do
		task.wait(1)
		if Config.AntiAFK and LocalPlayer.Character then
			pcall(function()
				local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum:ChangeState(Enum.HumanoidStateType.Running) end
			end)
		end
	end
end)

pcall(function()
	LocalPlayer.OnTeleport:Connect(function(state)
		if Config.AutoRejoin and state == Enum.TeleportState.Failed then
			pcall(function()
				game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
			end)
		end
	end)
end)
