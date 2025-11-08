-- Misery Hub UI Library v3
-- Loadstring-ready version
-- https://discord.gg/eyuQ76RcAF
-- Made by Lua Copilot 🔨🤖🔧

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- UI creation helper
local function create(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

-- Main library table
local Misery = {}
Misery.ThemeColor = Color3.fromRGB(170, 0, 0)

-- Create base screen
local screenGui = create("ScreenGui", {
	Name = "MiseryUI",
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ResetOnSpawn = false,
	Parent = LocalPlayer:WaitForChild("PlayerGui")
})

-- Draggable frame
local mainFrame = create("Frame", {
	BackgroundColor3 = Color3.fromRGB(26, 26, 26),
	BorderSizePixel = 0,
	Size = UDim2.new(0, 520, 0, 440),
	Position = UDim2.new(0.2, 0, 0.2, 0)
}, screenGui)

create("UICorner", { CornerRadius = UDim.new(0, 8) }, mainFrame)
local uiStroke = create("UIStroke", { Color = Misery.ThemeColor, Thickness = 1.2, Transparency = 0.2 }, mainFrame)

-- Title bar
local title = create("TextLabel", {
	Text = "MISERY HUB",
	TextColor3 = Misery.ThemeColor,
	Font = Enum.Font.GothamBold,
	TextSize = 36,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 50)
}, mainFrame)

-- Discord footer
local discordFooter = create("TextLabel", {
	Text = "💬 Join our Discord: https://discord.gg/eyuQ76RcAF",
	Font = Enum.Font.GothamSemibold,
	TextColor3 = Misery.ThemeColor,
	TextScaled = true,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 25),
	Position = UDim2.new(0, 0, 1, -25)
}, mainFrame)
create("UIStroke", { Color = Misery.ThemeColor, Transparency = 0.6, Thickness = 0.5 }, discordFooter)

discordFooter.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if setclipboard then
			setclipboard("https://discord.gg/eyuQ76RcAF")
		end
		print("🔗 Discord link copied to clipboard!")
	end
end)

-- Dragging
local dragging, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- Container for tabs
local tabHolder = create("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 40),
	Position = UDim2.new(0, 0, 0, 50)
}, mainFrame)

local tabButtons = {}
local tabContent = {}

function Misery:CreateTab(name)
	local button = create("TextButton", {
		Text = name,
		Font = Enum.Font.GothamBold,
		TextColor3 = Misery.ThemeColor,
		TextScaled = true,
		BackgroundTransparency = 0.9,
		BackgroundColor3 = Color3.fromRGB(40, 40, 40),
		Size = UDim2.new(0, 120, 0, 35),
		Parent = tabHolder
	})
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, button)

	local content = create("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -90),
		Position = UDim2.new(0, 0, 0, 90),
		Visible = false,
		Parent = mainFrame,
		CanvasSize = UDim2.new(0, 0, 2, 0)
	})

	tabButtons[button] = content
	tabContent[name] = content

	local xOffset = (#tabButtons - 1) * 125
	button.Position = UDim2.new(0, xOffset, 0, 0)

	button.MouseButton1Click:Connect(function()
		for b, c in pairs(tabButtons) do
			b.BackgroundTransparency = 0.9
			c.Visible = false
		end
		button.BackgroundTransparency = 0.7
		content.Visible = true
	end)

	local tabAPI = {}

	function tabAPI:CreateButton(text, callback)
		local btn = create("TextButton", {
			Text = text,
			Font = Enum.Font.GothamSemibold,
			TextColor3 = Misery.ThemeColor,
			TextScaled = true,
			BackgroundTransparency = 0.8,
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			Size = UDim2.new(0.9, 0, 0, 40),
			Parent = content
		})
		create("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
		btn.MouseButton1Click:Connect(callback)
	end

	function tabAPI:CreateToggle(text, default, callback)
		local toggle = create("TextButton", {
			Text = text .. ": " .. tostring(default),
			Font = Enum.Font.GothamSemibold,
			TextColor3 = Misery.ThemeColor,
			TextScaled = true,
			BackgroundTransparency = 0.8,
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			Size = UDim2.new(0.9, 0, 0, 40),
			Parent = content
		})
		create("UICorner", { CornerRadius = UDim.new(0, 6) }, toggle)
		local state = default
		toggle.MouseButton1Click:Connect(function()
			state = not state
			toggle.Text = text .. ": " .. tostring(state)
			callback(state)
		end)
	end

	function tabAPI:CreateSlider(text, min, max, default, callback)
		local sliderFrame = create("Frame", {
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			Size = UDim2.new(0.9, 0, 0, 40),
			Parent = content
		})
		create("UICorner", { CornerRadius = UDim.new(0, 6) }, sliderFrame)
		local label = create("TextLabel", {
			Text = text .. ": " .. default,
			Font = Enum.Font.GothamSemibold,
			TextColor3 = Misery.ThemeColor,
			TextScaled = true,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = sliderFrame
		})
		local slider = create("TextButton", {
			BackgroundColor3 = Misery.ThemeColor,
			Size = UDim2.new((default - min)/(max - min), 0, 1, 0),
			Parent = sliderFrame
		})
		create("UICorner", { CornerRadius = UDim.new(0, 6) }, slider)
		local dragging = false
		slider.MouseButton1Down:Connect(function() dragging = true end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local pos = math.clamp((input.Position.X - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X, 0, 1)
				slider.Size = UDim2.new(pos, 0, 1, 0)
				local value = math.floor(min + (max - min) * pos)
				label.Text = text .. ": " .. value
				callback(value)
			end
		end)
	end

	function tabAPI:CreateKeybind(text, keyCode, callback)
		local keybind = create("TextButton", {
			Text = text .. " [" .. keyCode.Name .. "]",
			Font = Enum.Font.GothamSemibold,
			TextColor3 = Misery.ThemeColor,
			TextScaled = true,
			BackgroundTransparency = 0.8,
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			Size = UDim2.new(0.9, 0, 0, 40),
			Parent = content
		})
		create("UICorner", { CornerRadius = UDim.new(0, 6) }, keybind)
		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == keyCode then
				callback()
			end
		end)
	end

	function tabAPI:CreateTextbox(text, callback)
		local box = create("TextBox", {
			Text = text,
			Font = Enum.Font.GothamSemibold,
			TextColor3 = Misery.ThemeColor,
			TextScaled = true,
			BackgroundTransparency = 0.8,
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			Size = UDim2.new(0.9, 0, 0, 40),
			ClearTextOnFocus = true,
			Parent = content
		})
		create("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
		box.FocusLost:Connect(function()
			callback(box.Text)
		end)
	end

	return tabAPI
end

function Misery:Notify(text, duration)
	local note = create("TextLabel", {
		Text = text,
		Font = Enum.Font.GothamBold,
		TextColor3 = Misery.ThemeColor,
		TextScaled = true,
		BackgroundTransparency = 0.2,
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		Size = UDim2.new(0, 300, 0, 40),
		Position = UDim2.new(0.35, 0, 0.05, 0),
		Parent = screenGui
	})
	create("UICorner", { CornerRadius = UDim.new(0, 6) }, note)
	TweenService:Create(note, TweenInfo.new(0.5), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
	task.delay(duration or 2, function()
		note:Destroy()
	end)
end

return Misery
