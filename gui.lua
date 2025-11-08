-- Misery UI Library v2 🔥
-- by Lua Copilot
-- Complete modern Roblox UI Library (Buttons, Toggles, Sliders, Keybinds)

local Misery = {}
Misery.__index = Misery

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Helper function to make new UI instances quickly
local function create(class, props, parent)
	local inst = Instance.new(class)
	for i, v in pairs(props) do
		inst[i] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

--================= WINDOW CREATION =================--
function Misery:CreateWindow(titleText)
	local window = {}
	setmetatable(window, Misery)

	-- ScreenGui
	local gui = create("ScreenGui", {
		Name = "MiseryUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	-- Main Frame
	local frame = create("Frame", {
		BackgroundColor3 = Color3.fromRGB(15, 15, 15),
		Size = UDim2.new(0, 500, 0, 380),
		Position = UDim2.new(0.3, 0, 0.25, 0),
		BorderSizePixel = 0,
		Active = true,
	}, gui)
	create("UICorner", {CornerRadius = UDim.new(0, 10)}, frame)
	create("UIStroke", {Color = Color3.fromRGB(255, 0, 0), Thickness = 1.2}, frame)
	create("UIGradient", {
		Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		},
		Rotation = 90
	}, frame)

	-- Title Bar
	local titleBar = create("Frame", {
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		Size = UDim2.new(1, 0, 0, 45),
		BorderSizePixel = 0
	}, frame)
	create("UICorner", {CornerRadius = UDim.new(0, 10)}, titleBar)

	create("TextLabel", {
		Text = titleText or "Misery Hub",
		Font = Enum.Font.GothamBlack,
		TextColor3 = Color3.fromRGB(255, 0, 0),
		TextScaled = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -45, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Left
	}, titleBar)

	local close = create("TextButton", {
		Text = "×",
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(255, 0, 0),
		TextScaled = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 45, 1, 0),
		Position = UDim2.new(1, -45, 0, 0)
	}, titleBar)

	close.MouseButton1Click:Connect(function()
		gui.Enabled = not gui.Enabled
	end)

	-- Drag support
	local dragging, dragStart, startPos
	local function update(input)
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or
		   input.UserInputType == Enum.UserInputType.Touch then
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
	UIS.InputChanged:Connect(function(input)
		if dragging then update(input) end
	end)

	-- Content Area
	local tabHolder = create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		Position = UDim2.new(0, 0, 0, 50)
	}, frame)

	local contentHolder = create("Frame", {
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		Size = UDim2.new(1, -20, 1, -100),
		Position = UDim2.new(0, 10, 0, 90),
		BorderSizePixel = 0
	}, frame)
	create("UICorner", {CornerRadius = UDim.new(0, 8)}, contentHolder)

	window.Tabs = {}
	window._gui = gui
	window._contentHolder = contentHolder
	window._tabHolder = tabHolder

	--================= TAB CREATION =================--
	function window:CreateTab(tabName)
		local tab = {}
		tab.Name = tabName
		tab.Elements = {}

		tab.Frame = create("ScrollingFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = false,
			Parent = contentHolder,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollBarThickness = 4
		})

		tab.Layout = create("UIListLayout", {
			Padding = UDim.new(0, 10),
			HorizontalAlignment = Enum.HorizontalAlignment.Center
		}, tab.Frame)

		tab.Button = create("TextButton", {
			Text = tabName,
			Font = Enum.Font.Gotham,
			TextColor3 = Color3.fromRGB(255, 0, 0),
			TextScaled = true,
			BackgroundColor3 = Color3.fromRGB(40, 40, 40),
			BackgroundTransparency = 0.4,
			Size = UDim2.new(0.23, 0, 1, 0),
			Position = UDim2.new(#window.Tabs * 0.25 + 0.02, 0, 0, 0)
		}, tabHolder)
		create("UICorner", {CornerRadius = UDim.new(0, 6)}, tab.Button)

		tab.Button.MouseButton1Click:Connect(function()
			for _, t in ipairs(window.Tabs) do
				t.Frame.Visible = false
			end
			tab.Frame.Visible = true
		end)

		if #window.Tabs == 0 then
			tab.Frame.Visible = true
		end
		table.insert(window.Tabs, tab)

		--================= BUTTON =================--
		function tab:CreateButton(text, callback)
			local btn = create("TextButton", {
				Text = text,
				Font = Enum.Font.GothamBold,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundColor3 = Color3.fromRGB(60, 0, 0),
				Size = UDim2.new(0.9, 0, 0, 40),
				TextScaled = true,
				Parent = tab.Frame
			})
			create("UICorner", {CornerRadius = UDim.new(0, 6)}, btn)
			btn.MouseButton1Click:Connect(function()
				pcall(callback)
			end)
		end

		--================= TOGGLE =================--
		function tab:CreateToggle(label, default, callback)
			local toggle = {}
			local state = default or false

			local frame = create("Frame", {
				BackgroundColor3 = Color3.fromRGB(30, 30, 30),
				Size = UDim2.new(0.9, 0, 0, 40),
				Parent = tab.Frame
			})
			create("UICorner", {CornerRadius = UDim.new(0, 6)}, frame)

			local text = create("TextLabel", {
				Text = label,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Font = Enum.Font.Gotham,
				BackgroundTransparency = 1,
				Size = UDim2.new(0.7, 0, 1, 0),
				Position = UDim2.new(0.05, 0, 0, 0)
			}, frame)

			local box = create("TextButton", {
				Text = "",
				Size = UDim2.new(0, 30, 0, 30),
				Position = UDim2.new(0.9, 0, 0.5, -15),
				BackgroundColor3 = state and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(50, 50, 50),
				Parent = frame
			})
			create("UICorner", {CornerRadius = UDim.new(0, 4)}, box)

			box.MouseButton1Click:Connect(function()
				state = not state
				box.BackgroundColor3 = state and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(50, 50, 50)
				pcall(callback, state)
			end)
		end

		--================= SLIDER =================--
		function tab:CreateSlider(label, min, max, default, callback)
			local value = default or min
			local dragging = false

			local sliderFrame = create("Frame", {
				BackgroundColor3 = Color3.fromRGB(30, 30, 30),
				Size = UDim2.new(0.9, 0, 0, 50),
				Parent = tab.Frame
			})
			create("UICorner", {CornerRadius = UDim.new(0, 6)}, sliderFrame)

			local labelText = create("TextLabel", {
				Text = label .. ": " .. value,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.Gotham,
				TextScaled = true,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0.5, 0)
			}, sliderFrame)

			local bar = create("Frame", {
				BackgroundColor3 = Color3.fromRGB(60, 0, 0),
				Size = UDim2.new(0.9, 0, 0, 8),
				Position = UDim2.new(0.05, 0, 0.6, 0),
				Parent = sliderFrame
			})
			create("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)

			local fill = create("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 0, 0),
				Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
				Parent = bar
			})
			create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

			local function updateSlider(inputX)
				local rel = math.clamp((inputX - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
				value = math.floor(min + (max - min) * rel)
				fill.Size = UDim2.new(rel, 0, 1, 0)
				labelText.Text = label .. ": " .. value
				pcall(callback, value)
			end

			bar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					dragging = true
					updateSlider(input.Position.X)
				end
			end)
			UIS.InputChanged:Connect(function(input)
				if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
					updateSlider(input.Position.X)
				end
			end)
			UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					dragging = false
				end
			end)
		end

		--================= KEYBIND =================--
		function tab:CreateKeybind(label, defaultKey, callback)
			local currentKey = defaultKey or Enum.KeyCode.E
			local waiting = false

			local bindFrame = create("Frame", {
				BackgroundColor3 = Color3.fromRGB(30, 30, 30),
				Size = UDim2.new(0.9, 0, 0, 40),
				Parent = tab.Frame
			})
			create("UICorner", {CornerRadius = UDim.new(0, 6)}, bindFrame)

			local labelText = create("TextLabel", {
				Text = label .. ": " .. currentKey.Name,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.Gotham,
				TextScaled = true,
				BackgroundTransparency = 1,
				Size = UDim2.new(0.8, 0, 1, 0),
				Position = UDim2.new(0.05, 0, 0, 0)
			}, bindFrame)

			local keyBtn = create("TextButton", {
				Text = "Change",
				TextColor3 = Color3.fromRGB(255, 0, 0),
				Font = Enum.Font.GothamBold,
				TextScaled = true,
				BackgroundTransparency = 1,
				Size = UDim2.new(0.2, 0, 1, 0),
				Position = UDim2.new(0.8, 0, 0, 0)
			}, bindFrame)

			keyBtn.MouseButton1Click:Connect(function()
				waiting = true
				labelText.Text = label .. ": ..."
			end)

			UIS.InputBegan:Connect(function(input, processed)
				if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
					currentKey = input.KeyCode
					labelText.Text = label .. ": " .. currentKey.Name
					waiting = false
				elseif not processed and input.KeyCode == currentKey then
					pcall(callback)
				end
			end)
		end

		return tab
	end
--================= DISCORD FOOTER =================--
local discordFrame = create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 30),
    Position = UDim2.new(0, 0, 1, -35),
    Parent = frame
})

local discordText = create("TextLabel", {
    Text = "Join our Discord 💬 | https://discord.gg/eyuQ76RcAF",
    Font = Enum.Font.GothamSemibold,
    TextColor3 = Color3.fromRGB(180, 0, 0),
    TextScaled = true,
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    TextWrapped = true
}, discordFrame)

-- Optional subtle glow
local glow = create("UIStroke", {
    Color = Color3.fromRGB(255, 0, 0),
    Thickness = 0.5,
    Transparency = 0.7
}, discordText)

	return window
end

return Misery
