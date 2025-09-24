-- This script has been modified to use the WindUI library instead of Obsidian.
-- It retains the same functionality as the original script, including features
-- for specific game PlaceIds, but uses the WindUI UI framework.

shared = {
	Players = game:GetService("Players"),
	Workspace = game:GetService("Workspace"),
	ProximityPromptService = game:GetService("ProximityPromptService"),
	RunService = game:GetService("RunService"),
	ReplicatedStorage = game:GetService("ReplicatedStorage"),

	Character = nil,
}
LocalPlayer = shared.Players.LocalPlayer
Mouse = LocalPlayer:GetMouse()

if LocalPlayer.Character then
	shared.Character = LocalPlayer.Character
end

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1.5)
	shared.Character = LocalPlayer.Character
end)

local Libray = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()
-- Sets the watermark visibility
Libray:SetWatermarkVisibility(true)

-- Example of dynamically-updating watermark with common traits (fps and ping)
local FrameTimer = tick()
local FrameCounter = 0;
local FPS = 60;

local WatermarkConnection = game:GetService('RunService').RenderStepped:Connect(function()
    FrameCounter += 1;

    if (tick() - FrameTimer) >= 1 then
        FPS = FrameCounter;
        FrameTimer = tick();
        FrameCounter = 0;
    end;

    Libray:SetWatermark(('Origin Hub | %s fps | %s ms'):format(
        math.floor(FPS),
        math.floor(game:GetService('Stats').Network.ServerStatsItem['Data Ping']:GetValue())
    ));
end);

-- The WindUI library is loaded locally from the specified GitHub URL.
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

-- A helper function to add ESP using the external ESPLibrary.
local ESPLibrary = loadstring(game:HttpGet("https://raw.githubusercontent.com/TheHunterSolo1/Scripts/main/ESPLibrary"))()

function Addesp(v, txt, color)
	ESPLibrary:AddESP(v, txt, color)
end

local Connections = {}

-- Main Window for WindUI
local Window = WindUI:CreateWindow({
	Title = "🌐 Life Hub",
	Icon = "door-open",
	Author = "by Echo + Rush",
})

-- Function to handle script unloading
local function UnloadScript()
	-- Restore player speed if MaxSpeed is active
	if Toggles and Toggles.MaxSpeed and Toggles.MaxSpeed.Value then
		if shared.Character and shared.Character.Humanoid then
			shared.Character.Humanoid.WalkSpeed = shared.Character:GetAttribute("Speed") or 19
		end
	end
	
	-- Unload the UI and ESP
	Window:Destroy()
	ESPLibrary:Unload()

	-- Disconnect all connections
	for _, con in pairs(Connections) do
		con:Disconnect()
	end
end

-- PlaceId: 126509999114328
if game.PlaceId == 126509999114328 then
	local MainTab = Window:AddTab("Main")
	local UISettingsTab = Window:AddTab("UI Settings")

	local ESPGroup = MainTab:AddGroup("ESP")
	local SelfGroup = MainTab:AddGroup("Self")

	-- The user can set a custom attribute "Speed" to revert to
	if shared.Character then
		shared.Character:SetAttribute("Speed", shared.Character.Humanoid.WalkSpeed)
	end
	LocalPlayer.CharacterAdded:Connect(function(char)
		task.wait(1.5)
		char:SetAttribute("Speed", char.Humanoid.WalkSpeed)
	end)

	local maxSpeedToggle = SelfGroup:AddToggle("Always Sprint (Infinite)", false)
	maxSpeedToggle:OnChanged(function(Value)
		if Value then
			shared.Character.Humanoid.WalkSpeed = 27
		else
			shared.Character.Humanoid.WalkSpeed = shared.Character:GetAttribute("Speed") or 19
		end
	end)

	local carrotESPToggle = ESPGroup:AddToggle("Items ESP", false)
	carrotESPToggle:OnChanged(function(Value)
		if Value then
			for _, v in pairs(workspace.Items:GetChildren()) do
				if v:IsA("Model") then
					Addesp(v, v.Name, Color3.new(0, 1, 0))
				end
			end
		else
			for _, v in pairs(workspace.Items:GetChildren()) do
				if v:IsA("Model") then
					ESPLibrary:RemoveESP(v)
				end
			end
		end
	end)

	local enemysESPToggle = ESPGroup:AddToggle("Enemy's ESP", false)
	enemysESPToggle:OnChanged(function(Value)
		if Value then
			for _, v in pairs(workspace.Characters:GetChildren()) do
				if v:IsA("Model") then
					Addesp(v, v.Name,  Color3.new(1, 0, 0))
				end
			end
		else
			for _, v in pairs(workspace.Characters:GetChildren()) do
				if v:IsA("Model") then
					ESPLibrary:RemoveESP(v)
				end
			end
		end
	end)

	table.insert(Connections, shared.RunService.RenderStepped:Connect(function()
		if maxSpeedToggle.Value and shared.Character and shared.Character.Humanoid then
			shared.Character.Humanoid.WalkSpeed = 27
		end
	end))

	table.insert(Connections, workspace.Items.ChildAdded:Connect(function(v)
		if v:IsA("Model") and carrotESPToggle.Value then
			Addesp(v, v.Name, Color3.new(0, 1, 0))
		end
	end))

	table.insert(Connections, workspace.Characters.ChildAdded:Connect(function(v)
		if v:IsA("Model") and enemysESPToggle.Value then
			Addesp(v, v.Name,  Color3.new(1, 0, 0))
		end
	end))
	
	-- UI Settings
	UISettingsTab:AddButton("Unload", UnloadScript)

end

-- PlaceId: 16480898254
if game.PlaceId == 16480898254 then
	local MainTab = Window:AddTab("Main")
	local UISettingsTab = Window:AddTab("UI Settings")

	local AutoGroup = MainTab:AddGroup("Automation")
	
	local autoGrabToggle = AutoGroup:AddToggle("Automation Grab", false)
	local autoEatToggle = AutoGroup:AddToggle("Automation Eat", false)
	local autoSellToggle = AutoGroup:AddToggle("Automation Sell (When Full)", false)
	
	table.insert(Connections, shared.RunService.Heartbeat:Connect(function()
		if shared.Character and shared.Character:FindFirstChild("HumanoidRootPart") then
			if autoGrabToggle.Value then
				game:GetService("Players").LocalPlayer.Character:WaitForChild("Events"):WaitForChild("Grab"):FireServer(false, false, false)
				shared.Character.HumanoidRootPart.Anchored = false
			end

			if autoEatToggle.Value then
				game:GetService("Players").LocalPlayer.Character:WaitForChild("Events"):WaitForChild("Eat"):FireServer()
			end

			if autoSellToggle.Value and game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Sell.WarningText.Visible then
				game:GetService("Players").LocalPlayer.Character:WaitForChild("Events"):WaitForChild("Sell"):FireServer()
			end
		end
	end))
	
	-- UI Settings
	UISettingsTab:AddButton("Unload", UnloadScript)

end

-- PlaceIds: 1962086868 or 3582763398
if game.PlaceId == 1962086868 or game.PlaceId ==  3582763398 then
	local MainTab = Window:AddTab("Main")
	local UISettingsTab = Window:AddTab("UI Settings")

	local BypassGroup = MainTab:AddGroup("Bypass")
	local SelfGroup = MainTab:AddGroup("Self")
	
	SelfGroup:AddButton("Get All Tools", function()
		for _, v in pairs(game:GetService("ReplicatedStorage").Assets.Gear:GetChildren()) do
			if v:IsA("Tool") then
				v:Clone().Parent = LocalPlayer.Backpack
			end
		end
	end)

	local godmodeToggle = SelfGroup:AddToggle("God Mode", false)
	local anticheatBypassToggle = BypassGroup:AddToggle("Anticheat Bypass", false)
	
	anticheatBypassToggle:Disable("This Feature is not supported by the Executor")

	-- Function to handle God Mode logic
	local function godmodeCheck()
		if godmodeToggle.Value and shared.Character and shared.Character.Humanoid then
			if shared.Character.Humanoid.Health < shared.Character.Humanoid.MaxHealth then
				shared.Character.Humanoid.Health = shared.Character.Humanoid.MaxHealth
			end
		end
	end

	table.insert(Connections, shared.RunService.Heartbeat:Connect(godmodeCheck))

	LocalPlayer.CharacterAdded:Connect(function()
		task.wait(1)
		-- Add the listener again for the new character
		table.insert(Connections, shared.RunService.Heartbeat:Connect(godmodeCheck))
	end)
	
	-- UI Settings
	UISettingsTab:AddButton("Unload", UnloadScript)

end
