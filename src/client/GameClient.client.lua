local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local harvestRequest = ReplicatedStorage:WaitForChild("FS2_Remotes"):WaitForChild("HarvestCrop")

local gui = Instance.new("ScreenGui")
gui.Name = "FS2_HUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "StatsPanel"
panel.Size = UDim2.fromOffset(360, 64)
panel.Position = UDim2.new(0.5, -180, 0, 16)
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
statsLabel.TextSize = 17
statsLabel.Text = "Loading farm..."
statsLabel.Parent = panel

local hint = Instance.new("TextLabel")
hint.Name = "Hint"
hint.Size = UDim2.fromOffset(360, 34)
hint.Position = UDim2.new(0.5, -180, 1, -54)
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
