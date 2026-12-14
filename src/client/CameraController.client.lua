local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))

local function lockCamera()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	-- Keep the same vertical framing while allowing the view to expand
	-- horizontally on a 16:9 screen instead of cropping the farm.
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = Config.CameraFieldOfView
	camera.CFrame = CFrame.lookAt(Config.CameraPosition, Config.CameraFocus)
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(lockCamera)
player.CharacterAdded:Connect(function()
	task.wait(0.2)
	lockCamera()
end)

lockCamera()
