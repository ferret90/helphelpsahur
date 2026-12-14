local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))

local remotes = ReplicatedStorage:FindFirstChild("FS2_Remotes") or Instance.new("Folder")
remotes.Name = "FS2_Remotes"
remotes.Parent = ReplicatedStorage

local harvestRequest = remotes:FindFirstChild("HarvestCrop") or Instance.new("RemoteEvent")
harvestRequest.Name = "HarvestCrop"
harvestRequest.Parent = remotes

local world = workspace:FindFirstChild("FS2_World")
if world then
	world:Destroy()
end

world = Instance.new("Folder")
world.Name = "FS2_World"
world.Parent = workspace

local plotsFolder = Instance.new("Folder")
plotsFolder.Name = "CropPlots"
plotsFolder.Parent = world

local function makePart(parent, name, size, position, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Anchored = true
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- A simple 3D version of the original farm screen: one fixed play area,
-- visible crop beds, and no free-roaming camera.
makePart(world, "FarmGround", Vector3.new(110, 1, 82), Vector3.new(0, -0.6, 0),
	Color3.fromRGB(104, 157, 76), Enum.Material.Grass)

makePart(world, "FarmPath", Vector3.new(12, 0.15, 62), Vector3.new(0, 0.02, 0),
	Color3.fromRGB(194, 170, 124), Enum.Material.Ground)

local function createCropPlot(index, x, z)
	local model = Instance.new("Model")
	model.Name = "CropPlot_" .. index
	model:SetAttribute("PlotId", index)
	model:SetAttribute("Ready", true)
	model.Parent = plotsFolder

	local soil = makePart(model, "Soil", Vector3.new(12, 0.8, 10), Vector3.new(x, 0.35, z),
		Color3.fromRGB(104, 67, 43), Enum.Material.Ground)
	model.PrimaryPart = soil

	makePart(model, "SoilTop", Vector3.new(11.5, 0.12, 9.5), Vector3.new(x, 0.82, z),
		Color3.fromRGB(125, 82, 49), Enum.Material.Ground)

	local plant = Instance.new("Model")
	plant.Name = "CarrotPlant"
	plant.Parent = model

	makePart(plant, "Carrot", Vector3.new(0.8, 2.3, 0.8), Vector3.new(x, 1.8, z),
		Color3.fromRGB(242, 126, 35), Enum.Material.SmoothPlastic)

	makePart(plant, "Leaf1", Vector3.new(0.35, 2.2, 0.35), Vector3.new(x - 0.35, 3.2, z),
		Color3.fromRGB(58, 145, 54), Enum.Material.Grass)
	makePart(plant, "Leaf2", Vector3.new(0.35, 2.4, 0.35), Vector3.new(x + 0.35, 3.25, z + 0.15),
		Color3.fromRGB(72, 165, 61), Enum.Material.Grass)
	makePart(plant, "Leaf3", Vector3.new(0.35, 1.9, 0.35), Vector3.new(x, 3.1, z - 0.3),
		Color3.fromRGB(48, 132, 48), Enum.Material.Grass)

	-- Store the plant so the server can hide it during the regrow timer.
	plant.Name = "CropVisual"
	return model, plant
end

local plotIndex = 0
for row = 1, 3 do
	for column = 1, 3 do
		plotIndex += 1
		local x = (column - 2) * 19
		local z = (row - 2) * 16
		createCropPlot(plotIndex, x, z)
	end
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "FarmSpawn"
spawn.Size = Vector3.new(6, 1, 6)
spawn.Position = Vector3.new(0, 1, 32)
spawn.Anchored = true
spawn.Neutral = true
spawn.Color = Color3.fromRGB(235, 220, 170)
spawn.Parent = world

local function createStats(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local money = Instance.new("IntValue")
	money.Name = "Money"
	money.Value = Config.StartingMoney
	money.Parent = leaderstats

	local diamonds = Instance.new("IntValue")
	diamonds.Name = "Diamonds"
	diamonds.Value = Config.StartingDiamonds
	diamonds.Parent = leaderstats

	local experience = Instance.new("IntValue")
	experience.Name = "EXP"
	experience.Value = Config.StartingExperience
	experience.Parent = leaderstats

	local farmLevel = Instance.new("IntValue")
	farmLevel.Name = "Farm Level"
	farmLevel.Value = Config.StartingFarmLevel
	farmLevel.Parent = leaderstats
end

Players.PlayerAdded:Connect(createStats)

for _, player in Players:GetPlayers() do
	if not player:FindFirstChild("leaderstats") then
		createStats(player)
	end
end

local lastHarvest = {}
harvestRequest.OnServerEvent:Connect(function(player, plot)
	if typeof(plot) ~= "Instance" or not plot:IsA("Model") then
		return
	end
	if not plot:IsDescendantOf(plotsFolder) or plot:GetAttribute("Ready") ~= true then
		return
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not plot.PrimaryPart then
		return
	end
	if (root.Position - plot.PrimaryPart.Position).Magnitude > 55 then
		return
	end

	local now = os.clock()
	if lastHarvest[player] and now - lastHarvest[player] < 0.2 then
		return
	end
	lastHarvest[player] = now

	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		return
	end

	plot:SetAttribute("Ready", false)
	local visual = plot:FindFirstChild("CropVisual")
	if visual then
		for _, item in visual:GetDescendants() do
			if item:IsA("BasePart") then
				item.Transparency = 1
				item.CanQuery = false
			end
		end
	end

	stats.Money.Value += Config.HarvestReward
	stats.EXP.Value += Config.ExperiencePerHarvest

	local nextLevelAt = stats["Farm Level"].Value * Config.ExperiencePerLevel
	if stats.EXP.Value >= nextLevelAt then
		stats.EXP.Value -= nextLevelAt
		stats["Farm Level"].Value += 1
	end

	task.delay(Config.CropRegrowSeconds, function()
		if not plot.Parent then
			return
		end
		if visual then
			for _, item in visual:GetDescendants() do
				if item:IsA("BasePart") then
					item.Transparency = 0
					item.CanQuery = true
				end
			end
		end
		plot:SetAttribute("Ready", true)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	lastHarvest[player] = nil
end)
