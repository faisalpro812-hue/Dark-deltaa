-- Eternity Dark Card Hub (Fixed Version)
-- Key System + Minimize + Floating Icon + Fly & WalkSpeed + Player Troll & Attach

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("EternityKeyHub") then
	playerGui.EternityKeyHub:Destroy()
end

-- ================= CONFIG =================
local Config = {
	ValidKey = "ETERNITY-2026",
	KeyHint = "Key: ETERNITY-2026"
}

-- ================= STATE =================
local State = {
	Unlocked = false,
	SelectedTarget = nil,
	WalkSpeedEnabled = false,
	WalkSpeed = 32,
	FlyEnabled = false,
	FlySpeed = 60,
	AttachMode = nil, -- "Front", "Back", "Top", "Side"
	TrollMode = nil,  -- "Orbit", "Bounce", "Spin"
	ViewingTarget = false,
	NoClip = false,
	InfiniteJump = false,
	AntiAFK = true,
	ESP = false
}

local speedPresets = {16, 32, 60, 100}
local speedIndex = 2

local flySpeedPresets = {35, 60, 100, 150}
local flyIndex = 2

-- ================= SAFE AVATAR HELPER =================
local function getAvatarImage(userId)
	local ok, content = pcall(function()
		return Players:GetUserThumbnailAsync(
			userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
	end)
	if ok and content then
		return content
	end
	return "rbxasset://textures/ui/GuiImagePlaceholder.png"
end

-- ================= STYLING HELPERS =================
local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function border(inst, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col or Color3.fromRGB(58, 62, 74)
	s.Thickness = th or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Custom smooth drag helper (works reliably on PC & Mobile)
local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging = false
	local dragInput, dragStart, startPos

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
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ================= SCREENGUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "EternityKeyHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- ================= FLOATING ICON (MINIMIZED STATE) =================
local floatingIcon = Instance.new("ImageButton")
floatingIcon.Name = "FloatingIcon"
floatingIcon.Size = UDim2.new(0, 56, 0, 56)
floatingIcon.Position = UDim2.new(0.04, 0, 0.45, 0)
floatingIcon.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
floatingIcon.Image = getAvatarImage(player.UserId)
floatingIcon.Visible = false
floatingIcon.ZIndex = 20
floatingIcon.Parent = gui
round(floatingIcon, 28)
border(floatingIcon, Color3.fromRGB(95, 165, 255), 2)
makeDraggable(floatingIcon, floatingIcon)

local iconBadge = Instance.new("TextLabel")
iconBadge.Size = UDim2.new(1, 0, 0, 16)
iconBadge.Position = UDim2.new(0, 0, 1, -16)
iconBadge.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
iconBadge.BackgroundTransparency = 0.2
iconBadge.TextColor3 = Color3.fromRGB(240, 244, 255)
iconBadge.Font = Enum.Font.GothamBold
iconBadge.TextSize = 10
iconBadge.Text = "∞"
iconBadge.Parent = floatingIcon

-- ================= KEY SYSTEM WINDOW =================
local keyFrame = Instance.new("Frame")
keyFrame.Name = "KeySystemFrame"
keyFrame.Size = UDim2.new(0, 360, 0, 215)
keyFrame.Position = UDim2.new(0.5, -180, 0.5, -107)
keyFrame.BackgroundColor3 = Color3.fromRGB(13, 14, 18)
keyFrame.ZIndex = 15
keyFrame.Parent = gui
round(keyFrame, 12)
border(keyFrame, Color3.fromRGB(55, 60, 74), 1)
makeDraggable(keyFrame, keyFrame)

local keyTitle = Instance.new("TextLabel")
keyTitle.Size = UDim2.new(1, -24, 0, 28)
keyTitle.Position = UDim2.new(0, 12, 0, 12)
keyTitle.BackgroundTransparency = 1
keyTitle.TextXAlignment = Enum.TextXAlignment.Left
keyTitle.Font = Enum.Font.GothamBold
keyTitle.TextSize = 15
keyTitle.TextColor3 = Color3.fromRGB(245, 247, 252)
keyTitle.Text = "∞  ETERNITY  •  KEY SYSTEM"
keyTitle.Parent = keyFrame

local keyDesc = Instance.new("TextLabel")
keyDesc.Size = UDim2.new(1, -24, 0, 20)
keyDesc.Position = UDim2.new(0, 12, 0, 40)
keyDesc.BackgroundTransparency = 1
keyDesc.TextXAlignment = Enum.TextXAlignment.Left
keyDesc.Font = Enum.Font.Gotham
keyDesc.TextSize = 11
keyDesc.TextColor3 = Color3.fromRGB(150, 156, 172)
keyDesc.Text = Config.KeyHint
keyDesc.Parent = keyFrame

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -24, 0, 38)
keyBox.Position = UDim2.new(0, 12, 0, 68)
keyBox.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBox.PlaceholderText = "Enter key here..."
keyBox.PlaceholderColor3 = Color3.fromRGB(115, 120, 136)
keyBox.Font = Enum.Font.GothamSemibold
keyBox.TextSize = 12
keyBox.ClearTextOnFocus = false
keyBox.Text = ""
keyBox.Parent = keyFrame
round(keyBox, 8)
border(keyBox, Color3.fromRGB(64, 68, 82), 1)

local keyStatus = Instance.new("TextLabel")
keyStatus.Size = UDim2.new(1, -24, 0, 18)
keyStatus.Position = UDim2.new(0, 12, 0, 112)
keyStatus.BackgroundTransparency = 1
keyStatus.TextXAlignment = Enum.TextXAlignment.Left
keyStatus.Font = Enum.Font.GothamMedium
keyStatus.TextSize = 11
keyStatus.TextColor3 = Color3.fromRGB(170, 175, 190)
keyStatus.Text = "Status: Locked"
keyStatus.Parent = keyFrame

local submitKeyBtn = Instance.new("TextButton")
submitKeyBtn.Size = UDim2.new(0.47, 0, 0, 36)
submitKeyBtn.Position = UDim2.new(0, 12, 1, -48)
submitKeyBtn.BackgroundColor3 = Color3.fromRGB(48, 175, 102)
submitKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
submitKeyBtn.Font = Enum.Font.GothamBold
submitKeyBtn.TextSize = 12
submitKeyBtn.Text = "UNLOCK HUB"
submitKeyBtn.Parent = keyFrame
round(submitKeyBtn, 8)

local fillKeyBtn = Instance.new("TextButton")
fillKeyBtn.Size = UDim2.new(0.47, 0, 0, 36)
fillKeyBtn.Position = UDim2.new(0.51, 0, 1, -48)
fillKeyBtn.BackgroundColor3 = Color3.fromRGB(30, 33, 41)
fillKeyBtn.TextColor3 = Color3.fromRGB(235, 238, 246)
fillKeyBtn.Font = Enum.Font.GothamBold
fillKeyBtn.TextSize = 11
fillKeyBtn.Text = "FILL KEY"
fillKeyBtn.Parent = keyFrame
round(fillKeyBtn, 8)
border(fillKeyBtn, Color3.fromRGB(62, 66, 78), 1)

-- ================= MAIN HUB WINDOW =================
local main = Instance.new("Frame")
main.Name = "MainWindow"
main.Size = UDim2.new(0, 760, 0, 400)
main.Position = UDim2.new(0.5, -380, 0.5, -200)
main.BackgroundColor3 = Color3.fromRGB(12, 13, 16)
main.BackgroundTransparency = 0.06
main.Visible = false
main.ZIndex = 10
main.Parent = gui
round(main, 12)
border(main, Color3.fromRGB(48, 52, 62), 1)

-- Top Header Pill Bar
local topHeader = Instance.new("Frame")
topHeader.Size = UDim2.new(0, 380, 0, 38)
topHeader.Position = UDim2.new(0.5, -190, 0, 10)
topHeader.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
topHeader.Parent = main
round(topHeader, 19)
border(topHeader, Color3.fromRGB(64, 68, 80), 1)
makeDraggable(main, topHeader)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 26, 0, 16)
statusDot.Position = UDim2.new(0, 10, 0.5, -8)
statusDot.BackgroundColor3 = Color3.fromRGB(68, 212, 124)
statusDot.Parent = topHeader
round(statusDot, 8)

local dotKnob = Instance.new("Frame")
dotKnob.Size = UDim2.new(0, 12, 0, 12)
dotKnob.Position = UDim2.new(1, -14, 0.5, -6)
dotKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dotKnob.Parent = statusDot
round(dotKnob, 6)

local headerUser = Instance.new("TextLabel")
headerUser.Size = UDim2.new(1, -92, 1, 0)
headerUser.Position = UDim2.new(0, 44, 0, 0)
headerUser.BackgroundTransparency = 1
headerUser.TextXAlignment = Enum.TextXAlignment.Left
headerUser.Font = Enum.Font.GothamBold
headerUser.TextSize = 12
headerUser.TextColor3 = Color3.fromRGB(240, 242, 248)
headerUser.Text = player.Name .. "  |  Home"
headerUser.Parent = topHeader

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
minimizeBtn.Position = UDim2.new(1, -35, 0.5, -14)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(34, 37, 45)
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 15
minimizeBtn.Text = "-"
minimizeBtn.Parent = topHeader
round(minimizeBtn, 14)

-- Left Sidebar
local leftCol = Instance.new("Frame")
leftCol.Size = UDim2.new(0, 190, 1, -64)
leftCol.Position = UDim2.new(0, 14, 0, 54)
leftCol.BackgroundTransparency = 1
leftCol.Parent = main

local greetCard = Instance.new("Frame")
greetCard.Size = UDim2.new(1, 0, 0, 96)
greetCard.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
greetCard.Parent = leftCol
round(greetCard, 10)
border(greetCard, Color3.fromRGB(48, 52, 62), 1)

local greetText = Instance.new("TextLabel")
greetText.Size = UDim2.new(1, -16, 0, 22)
greetText.Position = UDim2.new(0, 10, 0, 8)
greetText.BackgroundTransparency = 1
greetText.TextXAlignment = Enum.TextXAlignment.Left
greetText.Font = Enum.Font.GothamBold
greetText.TextSize = 13
greetText.TextColor3 = Color3.fromRGB(245, 246, 250)
greetText.Text = "Bonjour"
greetText.Parent = greetCard

local greetSub = Instance.new("TextLabel")
greetSub.Size = UDim2.new(1, -16, 0, 18)
greetSub.Position = UDim2.new(0, 10, 0, 28)
greetSub.BackgroundTransparency = 1
greetSub.TextXAlignment = Enum.TextXAlignment.Left
greetSub.Font = Enum.Font.Gotham
greetSub.TextSize = 11
greetSub.TextColor3 = Color3.fromRGB(150, 155, 170)
greetSub.Text = "@" .. player.Name
greetSub.Parent = greetCard

local targetStatusLbl = Instance.new("TextLabel")
targetStatusLbl.Size = UDim2.new(1, -16, 0, 24)
targetStatusLbl.Position = UDim2.new(0, 10, 1, -30)
targetStatusLbl.BackgroundTransparency = 1
targetStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
targetStatusLbl.Font = Enum.Font.GothamSemibold
targetStatusLbl.TextSize = 11
targetStatusLbl.TextColor3 = Color3.fromRGB(130, 195, 255)
targetStatusLbl.Text = "Target: None"
targetStatusLbl.Parent = greetCard

local navBox = Instance.new("Frame")
navBox.Size = UDim2.new(1, 0, 1, -106)
navBox.Position = UDim2.new(0, 0, 0, 106)
navBox.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
navBox.Parent = leftCol
round(navBox, 10)
border(navBox, Color3.fromRGB(48, 52, 62), 1)

local navGrid = Instance.new("UIGridLayout")
navGrid.CellSize = UDim2.new(0.46, 0, 0, 58)
navGrid.CellPadding = UDim2.new(0.05, 0, 0, 8)
navGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
navGrid.Parent = navBox

local navPad = Instance.new("UIPadding")
navPad.PaddingTop = UDim.new(0, 10)
navPad.PaddingLeft = UDim.new(0, 6)
navPad.PaddingRight = UDim.new(0, 6)
navPad.Parent = navBox

-- Right Content Area
local rightArea = Instance.new("Frame")
rightArea.Size = UDim2.new(1, -220, 1, -64)
rightArea.Position = UDim2.new(0, 212, 0, 54)
rightArea.BackgroundTransparency = 1
rightArea.Parent = main

local tabNames = {"Home", "Movement", "Troll", "Defense", "Visuals", "Misc"}
local tabFrames = {}
local tabButtons = {}

local function bindAutoCanvas(scrollFrame, listLayout)
	local function updateCanvas()
		scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 24)
	end
	listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
	task.defer(updateCanvas)
end

for _, tName in ipairs(tabNames) do
	local panel = Instance.new("Frame")
	panel.Size = UDim2.new(1, 0, 1, 0)
	panel.BackgroundTransparency = 1
	panel.Visible = (tName == "Home")
	panel.Parent = rightArea
	tabFrames[tName] = panel

	local leftCard = Instance.new("ScrollingFrame")
	leftCard.Name = "LeftCard"
	leftCard.Size = UDim2.new(0.49, 0, 1, 0)
	leftCard.Position = UDim2.new(0, 0, 0, 0)
	leftCard.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
	leftCard.ScrollBarThickness = 3
	leftCard.BorderSizePixel = 0
	leftCard.Parent = panel
	round(leftCard, 10)
	border(leftCard, Color3.fromRGB(48, 52, 62), 1)

	local rightCard = Instance.new("ScrollingFrame")
	rightCard.Name = "RightCard"
	rightCard.Size = UDim2.new(0.49, 0, 1, 0)
	rightCard.Position = UDim2.new(0.51, 0, 0, 0)
	rightCard.BackgroundColor3 = Color3.fromRGB(19, 21, 26)
	rightCard.ScrollBarThickness = 3
	rightCard.BorderSizePixel = 0
	rightCard.Parent = panel
	round(rightCard, 10)
	border(rightCard, Color3.fromRGB(48, 52, 62), 1)

	local lList = Instance.new("UIListLayout")
	lList.Padding = UDim.new(0, 7)
	lList.SortOrder = Enum.SortOrder.LayoutOrder
	lList.Parent = leftCard

	local lPad = Instance.new("UIPadding")
	lPad.PaddingTop = UDim.new(0, 10)
	lPad.PaddingLeft = UDim.new(0, 10)
	lPad.PaddingRight = UDim.new(0, 10)
	lPad.Parent = leftCard

	local rList = Instance.new("UIListLayout")
	rList.Padding = UDim.new(0, 7)
	rList.SortOrder = Enum.SortOrder.LayoutOrder
	rList.Parent = rightCard

	local rPad = Instance.new("UIPadding")
	rPad.PaddingTop = UDim.new(0, 10)
	rPad.PaddingLeft = UDim.new(0, 10)
	rPad.PaddingRight = UDim.new(0, 10)
	rPad.Parent = rightCard

	bindAutoCanvas(leftCard, lList)
	bindAutoCanvas(rightCard, rList)

	local tBtn = Instance.new("TextButton")
	tBtn.Font = Enum.Font.GothamBold
	tBtn.TextSize = 11
	tBtn.Text = tName
	tBtn.BackgroundColor3 = (tName == "Home") and Color3.fromRGB(52, 56, 68) or Color3.fromRGB(27, 29, 36)
	tBtn.TextColor3 = (tName == "Home") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 170, 185)
	tBtn.Parent = navBox
	round(tBtn, 8)
	border(tBtn, Color3.fromRGB(58, 62, 74), 1)
	tabButtons[tName] = tBtn

	tBtn.MouseButton1Click:Connect(function()
		headerUser.Text = player.Name .. "  |  " .. tName
		for _, other in ipairs(tabNames) do
			tabFrames[other].Visible = (other == tName)
			local sel = (other == tName)
			tabButtons[other].BackgroundColor3 = sel and Color3.fromRGB(52, 56, 68) or Color3.fromRGB(27, 29, 36)
			tabButtons[other].TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 170, 185)
		end
	end)
end

-- ================= UI BUILDERS =================
local function addSectionTitle(parent, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 22)
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextColor3 = Color3.fromRGB(225, 228, 238)
	lbl.Text = text
	lbl.Parent = parent
	return lbl
end

local function addToggleRow(parent, title, defaultVal, cb)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 36)
	bar.BackgroundColor3 = Color3.fromRGB(28, 31, 38)
	bar.Parent = parent
	round(bar, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.72, 0, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.TextColor3 = Color3.fromRGB(238, 240, 246)
	lbl.Text = title
	lbl.Parent = bar

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.new(0, 44, 0, 22)
	sw.Position = UDim2.new(1, -52, 0.5, -11)
	sw.Font = Enum.Font.GothamBold
	sw.TextSize = 10
	sw.TextColor3 = Color3.fromRGB(255, 255, 255)
	sw.BackgroundColor3 = defaultVal and Color3.fromRGB(48, 175, 102) or Color3.fromRGB(60, 64, 76)
	sw.Text = defaultVal and "ON" or "OFF"
	sw.Parent = bar
	round(sw, 11)

	local state = defaultVal
	sw.MouseButton1Click:Connect(function()
		state = not state
		sw.BackgroundColor3 = state and Color3.fromRGB(48, 175, 102) or Color3.fromRGB(60, 64, 76)
		sw.Text = state and "ON" or "OFF"
		if cb then cb(state) end
	end)
end

local function addActionBtn(parent, title, tag, cb)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(30, 33, 41)
	btn.TextColor3 = Color3.fromRGB(238, 240, 246)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.Text = title .. (tag and ("  [" .. tag .. "]") or "")
	btn.Parent = parent
	round(btn, 8)
	border(btn, Color3.fromRGB(56, 60, 72), 1)

	btn.MouseButton1Click:Connect(function()
		if cb then cb(btn) end
	end)
	return btn
end

-- ================= FLY ENGINE =================
local flyBV, flyBG
local function clearFlyObjects()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
end

local function setFly(enabled)
	State.FlyEnabled = enabled
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	clearFlyObjects()

	if enabled and hrp and hum then
		hum.PlatformStand = true
		flyBV = Instance.new("BodyVelocity")
		flyBV.Name = "EternityFlyVel"
		flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = hrp

		flyBG = Instance.new("BodyGyro")
		flyBG.Name = "EternityFlyGyro"
		flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		flyBG.P = 3000
		flyBG.CFrame = hrp.CFrame
		flyBG.Parent = hrp
	elseif hum then
		hum.PlatformStand = false
	end
end

player.CharacterAdded:Connect(function(newChar)
	clearFlyObjects()
	if State.FlyEnabled then
		task.wait(0.25)
		setFly(true)
	end
end)

-- ================= HOME TAB =================
local hLeft = tabFrames.Home.LeftCard
local hRight = tabFrames.Home.RightCard
addSectionTitle(hLeft, "Account & Session")
addActionBtn(hLeft, "Copy Place ID", tostring(game.PlaceId), function()
	if setclipboard then pcall(setclipboard, tostring(game.PlaceId)) end
end)
addActionBtn(hLeft, "Respawn Character", "RESET", function()
	if player.Character then player.Character:BreakJoints() end
end)

addSectionTitle(hRight, "Quick Server Controls")
addActionBtn(hRight, "Minimize To Icon", "MIN", function()
	main.Visible = false
	floatingIcon.Visible = true
end)
addActionBtn(hRight, "Rejoin Current Server", "RUN", function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)
addActionBtn(hRight, "Stop Attach & Troll", "CLEAR", function()
	State.AttachMode = nil
	State.TrollMode = nil
	State.ViewingTarget = false
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then workspace.CurrentCamera.CameraSubject = hum end
end)

-- ================= MOVEMENT TAB =================
local mLeft = tabFrames.Movement.LeftCard
local mRight = tabFrames.Movement.RightCard

addSectionTitle(mLeft, "WalkSpeed Controls")
addToggleRow(mLeft, "Enable WalkSpeed", State.WalkSpeedEnabled, function(v)
	State.WalkSpeedEnabled = v
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and not v then hum.WalkSpeed = 16 end
end)

local wsPresetBtn
wsPresetBtn = addActionBtn(mLeft, "Cycle WalkSpeed", tostring(State.WalkSpeed), function()
	speedIndex = (speedIndex % #speedPresets) + 1
	State.WalkSpeed = speedPresets[speedIndex]
	wsPresetBtn.Text = "Cycle WalkSpeed  [" .. tostring(State.WalkSpeed) .. "]"
end)

addActionBtn(mLeft, "WalkSpeed +10", "+10", function()
	State.WalkSpeed += 10
	wsPresetBtn.Text = "Cycle WalkSpeed  [" .. tostring(State.WalkSpeed) .. "]"
end)

addSectionTitle(mRight, "Fly Controls")
addToggleRow(mRight, "Enable Fly", State.FlyEnabled, function(v)
	setFly(v)
end)

local flyPresetBtn
flyPresetBtn = addA
