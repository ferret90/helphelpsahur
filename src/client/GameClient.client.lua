local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local harvestRequest = ReplicatedStorage:WaitForChild("FS2_Remotes"):WaitForChild("HarvestCrop")

-- Hide Roblox's default player list so the game HUD has a clean widescreen layout.
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)

local gui = Instance.new("ScreenGui")
gui.Name = "FS2_HUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Name = "ResponsiveScale"
scale.Parent = gui

local function updateScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local viewport = camera.ViewportSize
	-- Design against a 1920x1080 (16:9) reference, scaling down on smaller screens.
	scale.Scale = math.clamp(math.min(viewport.X / 1920, viewport.Y / 1080), 0.72, 1.08)
end

local panel = Instance.new("Frame")
panel.Name = "StatsPanel"
panel.Size = UDim2.fromOffset(460, 64)
panel.Position = UDim2.new(0.5, 0, 0, 22)
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.BackgroundColor3 = Color3.fromRGB(42, 55, 38)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(166, 190, 126)
stroke.Thickness = 2
stroke.Parent = panel

local statsLabel = Instance.new("TextLabel")
statsLabel.Name = "Stats"
statsLabel.Size = UDim2.new(1, -20, 1, -12)
statsLabel.Position = UDim2.fromOffset(10, 6)
statsLabel.BackgroundTransparency = 1
statsLabel.Font = Enum.Font.GothamBold
statsLabel.TextColor3 = Color3.fromRGB(255, 247, 220)
statsLabel.TextSize = 18
statsLabel.TextScaled = true
statsLabel.Text = "Loading farm..."
statsLabel.Parent = panel

local textLimit = Instance.new("UITextSizeConstraint")
textLimit.MinTextSize = 13
textLimit.MaxTextSize = 18
textLimit.Parent = statsLabel

local hint = Instance.new("TextLabel")
hint.Name = "Hint"
hint.Size = UDim2.fromOffset(420, 38)
hint.Position = UDim2.new(0.5, 0, 1, -28)
hint.AnchorPoint = Vector2.new(0.5, 1)
hint.BackgroundColor3 = Color3.fromRGB(42, 55, 38)
hint.BackgroundTransparency = 0.12
hint.BorderSizePixel = 0
hint.Font = Enum.Font.GothamMedium
hint.TextColor3 = Color3.fromRGB(255, 247, 220)
hint.TextSize = 15
hint.Text = "Click a ripe carrot to harvest it"
hint.Parent = gui

local hintCorner = Instance.new("UICorner")
hintCorner.CornerRadius = UDim.new(0, 9)
hintCorner.Parent = hint

local function refreshStats()
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		return
	end
	local money = stats:FindFirstChild("Money")
	local diamonds = stats:FindFirstChild("Diamonds")
	local exp = stats:FindFirstChild("EXP")
	local level = stats:FindFirstChild("Farm Level")
	if money and diamonds and exp and level then
		statsLabel.Text = string.format("Money: %d     Diamonds: %d     Farm Lv. %d  |  EXP: %d",
			money.Value, diamonds.Value, level.Value, exp.Value)
	end
end

local function watchStats()
	local stats = player:WaitForChild("leaderstats")
	for _, value in stats:GetChildren() do
		if value:IsA("ValueBase") then
			value.Changed:Connect(refreshStats)
		end
	end
	refreshStats()
end

task.spawn(watchStats)

local function getPlotFromTarget(target)
	local current = target
	while current and current ~= workspace do
		if current:IsA("Model") and current:GetAttribute("PlotId") ~= nil then
			return current
		end
		current = current.Parent
	end
	return nil
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end
	local plot = getPlotFromTarget(mouse.Target)
	if plot then
		harvestRequest:FireServer(plot)
	end
end)

updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	task.wait()
	updateScale()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
end)
