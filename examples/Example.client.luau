-- LocalScript. Expects the IdleKit folder in ReplicatedStorage.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local IdleKit = ReplicatedStorage:WaitForChild("IdleKit")
local IdleTween = require(IdleKit:WaitForChild("IdleTween"))
local OnScreen = require(IdleKit:WaitForChild("OnScreen"))

-- 1) A pulsing label that stops tweening while its ScreenGui is disabled
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Size = UDim2.fromOffset(200, 50)
label.Position = UDim2.fromScale(0.5, 0.1)
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.Text = "Claim!"
label.Parent = gui

local info = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
IdleTween.Play(TweenService:Create(label, info, { Rotation = 6 }))

-- 2) A spinning part that only updates while the camera can see it
local part = Instance.new("Part")
part.Anchored = true
part.Size = Vector3.new(4, 4, 4)
part.Position = Vector3.new(0, 10, 0)
part.Parent = workspace

local home = part.CFrame
RunService.RenderStepped:Connect(function()
	OnScreen.Begin()
	if OnScreen.Visible(part.Position, 4) then
		part.CFrame = home * CFrame.Angles(0, os.clock() % (2 * math.pi), 0)
	end
end)
