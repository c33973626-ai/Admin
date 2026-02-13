-- CONFIG
local ADMIN_ID = 9169693047

local player = game.Players.LocalPlayer
if not player or player.UserId ~= ADMIN_ID then return end

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

------------------------------------------------
-- GUI
------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "AdminMenu"
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,300,0,420)
frame.Position = UDim2.new(0.5,-150,0.5,-210)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BorderSizePixel = 0
frame.Visible = false
frame.Parent = gui

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,5)
layout.Parent = frame

local function createButton(text)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1,-10,0,35)
	btn.BackgroundColor3 = Color3.fromRGB(45,45,45)
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Text = text
	btn.Parent = frame
	return btn
end

------------------------------------------------
-- TOGGLE MENU (RightShift)
------------------------------------------------

UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		frame.Visible = not frame.Visible
	end
end)

------------------------------------------------
-- FLY
------------------------------------------------

local flying = false
local flyBtn = createButton("FLY OFF")
local bodyVelocity

flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	flyBtn.Text = flying and "FLY ON" or "FLY OFF"

	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	if flying then
		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(1e5,1e5,1e5)
		bodyVelocity.Parent = hrp

		RunService:BindToRenderStep("FlyMovement", Enum.RenderPriority.Character.Value, function()
			if flying and hrp then
				bodyVelocity.Velocity = workspace.CurrentCamera.CFrame.LookVector * 60
			end
		end)
	else
		RunService:UnbindFromRenderStep("FlyMovement")
		if bodyVelocity then bodyVelocity:Destroy() end
	end
end)

------------------------------------------------
-- SUPER JUMP
------------------------------------------------

local jumpOn = false
local jumpBtn = createButton("SUPER JUMP OFF")

jumpBtn.MouseButton1Click:Connect(function()
	jumpOn = not jumpOn
	jumpBtn.Text = jumpOn and "SUPER JUMP ON" or "SUPER JUMP OFF"

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.JumpPower = jumpOn and 100 or 50
	end
end)

------------------------------------------------
-- SPEED CONTROL
------------------------------------------------

local speed = 16
local speedLabel = createButton("SPEED: 16")
local plusBtn = createButton("SPEED +")
local minusBtn = createButton("SPEED -")

local function updateSpeed()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = speed
	end
	speedLabel.Text = "SPEED: "..speed
end

plusBtn.MouseButton1Click:Connect(function()
	speed = speed + 5
	updateSpeed()
end)

minusBtn.MouseButton1Click:Connect(function()
	speed = math.max(16, speed - 5)
	updateSpeed()
end)

------------------------------------------------
-- ESP
------------------------------------------------

local espOn = false
local espBtn = createButton("ESP OFF")
local highlights = {}

local function addESP(plr)
	if plr == player then return end
	if not plr.Character then return end

	local h = Instance.new("Highlight")
	h.FillColor = Color3.fromRGB(255,0,0)
	h.OutlineTransparency = 1
	h.Parent = plr.Character
	highlights[plr] = h
end

local function removeESP()
	for _,h in pairs(highlights) do
		if h then h:Destroy() end
	end
	highlights = {}
end

espBtn.MouseButton1Click:Connect(function()
	espOn = not espOn
	espBtn.Text = espOn and "ESP ON" or "ESP OFF"

	if espOn then
		for _,plr in pairs(Players:GetPlayers()) do
			addESP(plr)
		end
	else
		removeESP()
	end
end)

------------------------------------------------
-- TELEPORT RANDOM PLAYER
------------------------------------------------

local tpBtn = createButton("TELEPORT RANDOM")

tpBtn.MouseButton1Click:Connect(function()
	local list = Players:GetPlayers()
	for _,target in pairs(list) do
		if target ~= player and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
			player.Character:MoveTo(target.Character.HumanoidRootPart.Position)
			break
		end
	end
end)

------------------------------------------------
-- SPECTATE RANDOM
------------------------------------------------

local spectateBtn = createButton("SPECTATE RANDOM")
local stopSpectateBtn = createButton("STOP SPECTATE")

spectateBtn.MouseButton1Click:Connect(function()
	for _,target in pairs(Players:GetPlayers()) do
		if target ~= player and target.Character then
			workspace.CurrentCamera.CameraSubject = target.Character:FindFirstChildOfClass("Humanoid")
			break
		end
	end
end)

stopSpectateBtn.MouseButton1Click:Connect(function()
	if player.Character then
		workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
	end
end)

------------------------------------------------
-- RESET
------------------------------------------------

local resetBtn = createButton("RESET")

resetBtn.MouseButton1Click:Connect(function()
	if player.Character then
		player.Character:BreakJoints()
	end
end)
