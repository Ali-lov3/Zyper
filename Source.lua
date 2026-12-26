local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Library = {}

local function hex(value)
	return Color3.fromHex(value)
end

local Theme = {
	Window = hex("0d0d0d"), Panel = hex("141414"), Field = hex("1d1d1d"), Popup = hex("202020"),
	Line = hex("2c2c2c"), Border = hex("555555"), Muted = hex("858585"), Text = hex("d6d6d6"),
	White = hex("ffffff"), Black = hex("000000"), Accent = hex("3b82f6"),
}

local Regular, Bold = Enum.Font.GothamBold, Enum.Font.GothamBlack

local function new(class, props, children)
	local object = Instance.new(class)
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	if object:IsA("GuiButton") then
		object.AutoButtonColor = false
	end
	if object:IsA("TextButton") then
		object.Text = ""
	end
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do
		object[key] = value
	end
	for _, child in ipairs(children or {}) do
		child.Parent = object
	end
	if object:IsA("TextButton") then
		local glow = Instance.new("Frame")
		glow.Name = "Glow"
		glow.BorderSizePixel = 0
		glow.BackgroundColor3 = Color3.new(1, 1, 1)
		glow.BackgroundTransparency = 1
		glow.Size = UDim2.fromScale(1, 1)
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, 4)
		round.Parent = glow
		glow.Parent = object
		local function shine(value)
			tween(glow, { BackgroundTransparency = value }, 0.35)
		end
		object.MouseEnter:Connect(function()
			shine(0.95)
		end)
		object.MouseLeave:Connect(function()
			shine(1)
		end)
		object.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				shine(0.86)
			end
		end)
		object.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				shine(1)
			end
		end)
	end
	object.Parent = parent
	return object
end

local ready = false

local function tween(object, props, duration)
	if not ready then
		for key, value in pairs(props) do
			object[key] = value
		end
		return
	end
	TweenService:Create(object, TweenInfo.new(duration or 0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), props):Play()
end

local saved = setmetatable({}, { __mode = "k" })
local tokens = setmetatable({}, { __mode = "k" })

local function transparencies(object)
	if object:IsA("UIStroke") then
		return { "Transparency" }
	end
	if not object:IsA("GuiObject") then
		return {}
	end
	local keys = { "BackgroundTransparency" }
	if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
		table.insert(keys, "TextTransparency")
	elseif object:IsA("ImageLabel") then
		table.insert(keys, "ImageTransparency")
	elseif object:IsA("ScrollingFrame") then
		table.insert(keys, "ScrollBarImageTransparency")
	end
	return keys
end

local function fade(root, visible, duration, done)
	local token = {}
	tokens[root] = token
	local objects = root:GetDescendants()
	table.insert(objects, root)
	for _, object in ipairs(objects) do
		local keys = object.Name == "Cover" and {} or transparencies(object)
		if #keys > 0 then
			local original = saved[object]
			if not original then
				original = {}
				for _, key in ipairs(keys) do
					original[key] = object[key]
				end
				saved[object] = original
			end
			local goal = {}
			for _, key in ipairs(keys) do
				goal[key] = visible and original[key] or 1
			end
			if duration > 0 then
				TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), goal):Play()
			else
				for key, value in pairs(goal) do
					object[key] = value
				end
			end
		end
	end
	task.delay(duration, function()
		if tokens[root] ~= token then
			return
		end
		if visible then
			for _, object in ipairs(objects) do
				saved[object] = nil
			end
		end
		if done then
			done()
		end
	end)
end

local function appear(object, duration)
	fade(object, false, 0)
	fade(object, true, duration or 0.6)
end

local function corner(radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 4) })
end

local function stroke(color, thickness)
	return new("UIStroke", { Color = color or Theme.Line, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function label(parent, value, size, color, font, props)
	local object = new("TextLabel", {
		Parent = parent, BackgroundTransparency = 1, Text = value, TextSize = size or 13,
		TextColor3 = color or Theme.Text, Font = font or Regular, TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(1, 1),
	})
	for key, item in pairs(props or {}) do
		object[key] = item
	end
	return object
end

local function list(parent, padding, horizontal)
	return new("UIListLayout", {
		Parent = parent, Padding = UDim.new(0, padding), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		VerticalAlignment = horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
	})
end

local function textWidth(value, size, font)
	return TextService:GetTextSize(value, size, font, Vector2.new(1000, 100)).X
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local ok, Lucide = pcall(function()
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"))()
end)

local IconNames = {
	Combat = "crosshair", Visuals = "eye", Movement = "chevrons-right", World = "globe", Settings = "settings",
	Aim = "target", Weapons = "sword", Targets = "user", General = "sliders-horizontal", Appearance = "droplet",
	Check = "check", Down = "chevron-down",
}

local function resolveIcon(name)
	if not ok or not Lucide then
		return nil
	end
	local found, asset = pcall(Lucide.GetAsset, IconNames[name] or name)
	return found and asset or nil
end

local function icon(parent, name, color, position)
	local image = new("ImageLabel", { Parent = parent, BackgroundTransparency = 1, Size = UDim2.fromOffset(18, 18), Position = position, AnchorPoint = Vector2.new(0, 0.5), ImageColor3 = color })
	local asset = resolveIcon(name) or resolveIcon("General")
	if asset then
		image.Image = asset.Url
		image.ImageRectOffset = asset.ImageRectOffset
		image.ImageRectSize = asset.ImageRectSize
	end
	return image
end

local function tint(image, color)
	tween(image, { ImageColor3 = color })
end

function Library:CreateWindow(config)
	config = config or {}
	Theme.Accent = config.Accent or hex("3b82f6")
	local title = config.Name or "Zyper"
	local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	local Window = { Tabs = {}, Connections = {}, Rows = {}, Flags = {}, UserScale = config.Scale or 1, Muted = false }
	local gui = new("ScreenGui", { Name = title, AutoLocalize = false, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local root = new("Frame", { Parent = gui, BackgroundColor3 = Theme.Window, AnchorPoint = Vector2.new(0.5, 0.5) }, { corner(8) })
	local rootStroke = stroke(hex("4a4a4a"))
	rootStroke.Parent = root
	local target = UDim2.fromScale(0.5, 0.5)
	local open = true
	local scale = new("UIScale", { Parent = root })

	local function connect(signal, callback)
		local connection = signal:Connect(callback)
		table.insert(Window.Connections, connection)
		return connection
	end

	local activeDrag
	local function drag(object, callback, scroller)
		object.Active = true
		object.InputBegan:Connect(function(input)
			if isPress(input) and not activeDrag then
				local pages = {}
				local ancestor = scroller and object.Parent
				while ancestor do
					if ancestor:IsA("ScrollingFrame") then
						ancestor.ScrollingEnabled = false
						table.insert(pages, ancestor)
					end
					ancestor = ancestor.Parent
				end
				activeDrag = { input = input, callback = callback, pages = pages }
				callback(input.Position, true)
			end
		end)
	end
	connect(UserInputService.InputChanged, function(input)
		if activeDrag and (input == activeDrag.input or (activeDrag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			activeDrag.callback(input.Position, false)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if activeDrag and (input == activeDrag.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			for _, page in ipairs(activeDrag.pages) do
				page.ScrollingEnabled = true
			end
			activeDrag = nil
		end
	end)

	local header = new("Frame", { Parent = root, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58) })
	local titleWidth = textWidth(title, 22, Bold)
	label(header, title, 22, Theme.White, Bold, { Position = UDim2.fromOffset(20, 0), Size = UDim2.new(0, titleWidth, 1, 0) })
	local search = new("TextBox", { Parent = header, BackgroundColor3 = Theme.Field, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(120, 30), Text = "", PlaceholderText = "Search", TextColor3 = Theme.Text, PlaceholderColor3 = Theme.Muted, Font = Regular, TextSize = 12, ClearTextOnFocus = false }, { corner(), stroke() })
	local searchStroke = search:FindFirstChildOfClass("UIStroke")
	search.Focused:Connect(function()
		tween(searchStroke, { Color = Theme.Accent })
	end)
	search.FocusLost:Connect(function()
		tween(searchStroke, { Color = Theme.Line })
	end)
	local tabBar = new("ScrollingFrame", { Parent = header, BackgroundTransparency = 1, Position = UDim2.fromOffset(titleWidth + 44, 0), Size = UDim2.new(1, -(titleWidth + 190), 1, 0), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0 })
	list(tabBar, 14, true)
	new("Frame", { Parent = root, BackgroundColor3 = Theme.Line, Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 1) })
	local body = new("Frame", { Parent = root, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 59), Size = UDim2.new(1, 0, 1, -59) })

	local cover = new("Frame", { Name = "Cover", Parent = body, BackgroundColor3 = Theme.Window, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10 })
	local function reveal(top)
		cover.Position = UDim2.fromOffset(0, top)
		cover.Size = UDim2.new(1, 0, 1, -top)
		cover.BackgroundTransparency = 0
		tween(cover, { BackgroundTransparency = 1 }, 0.6)
	end

	local blocker = new("TextButton", { Parent = root, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Visible = false })
	local popup
	local closeResults
	local function closePopup()
		local old = popup
		popup = nil
		if old then
			old.Interactable = false
			fade(old, false, 0.3, function()
				old:Destroy()
			end)
		end
		blocker.Visible = false
	end
	blocker:FindFirstChild("Glow"):Destroy()
	blocker.Activated:Connect(closePopup)

	local function openPopup(anchor, height)
		closePopup()
		local offset = (anchor.AbsolutePosition - root.AbsolutePosition) / scale.Scale
		local width = anchor.AbsoluteSize.X / scale.Scale
		local y = offset.Y + anchor.AbsoluteSize.Y / scale.Scale + 8
		if y + height > root.Size.Y.Offset - 8 then
			y = math.max(8, offset.Y - height - 8)
		end
		blocker.Visible = true
		popup = new("Frame", { Parent = root, BackgroundColor3 = Theme.Popup, Position = UDim2.fromOffset(offset.X, y), Size = UDim2.fromOffset(width, height), ZIndex = 21, Active = true }, { corner(12), stroke(hex("6a6a6a")) })
		local opened = popup
		task.defer(function()
			if popup == opened then
				appear(opened, 0.4)
			end
		end)
		return popup
	end

	local toggleButton = new("TextButton", { Parent = gui, BackgroundColor3 = Theme.Window, Position = UDim2.new(0, 12, 0.5, -22), Size = UDim2.fromOffset(44, 44), Text = string.sub(title, 1, 1), TextColor3 = Theme.White, Font = Bold, TextSize = 22 }, { corner(12), stroke(hex("4a4a4a")) })
	function Window:Toggle()
		closePopup()
		closeResults()
		open = not open
		if open then
			root.Visible = true
		end
		fade(root, open, 0.6, function()
			if not open then
				root.Visible = false
			end
		end)
	end
	toggleButton.Activated:Connect(function()
		Window:Toggle()
	end)

	local tooltip = new("TextLabel", { Parent = gui, BackgroundColor3 = Theme.Accent, TextColor3 = Theme.White, Font = Regular, TextSize = 12, Visible = false, ZIndex = 50, BackgroundTransparency = 1, TextTransparency = 1 }, { corner() })
	local function addTooltip(object, value)
		if not value then
			return
		end
		object.MouseEnter:Connect(function()
			tooltip.Text = value
			tooltip.Size = UDim2.fromOffset(textWidth(value, 12, Regular) + 18, 26)
			local at = object.AbsolutePosition - gui.AbsolutePosition
			tooltip.Position = UDim2.fromOffset(math.clamp(at.X, 4, math.max(4, gui.AbsoluteSize.X - tooltip.Size.X.Offset - 4)), math.clamp(at.Y + 26, 4, math.max(4, gui.AbsoluteSize.Y - 30)))
			tooltip.Visible = true
			tween(tooltip, { BackgroundTransparency = 0, TextTransparency = 0 }, 0.2)
		end)
		object.MouseLeave:Connect(function()
			tween(tooltip, { BackgroundTransparency = 1, TextTransparency = 1 }, 0.2)
		end)
	end

	local function reflow()
		local view = gui.AbsoluteSize
		local portrait = view.X < view.Y
		local baseWidth, baseHeight = portrait and 480 or 760, 440
		local fit = math.min(view.X * 0.8 / baseWidth, view.Y * 0.75 / baseHeight, 1.25)
		local s = math.min(fit * Window.UserScale, view.X * 0.98 / baseWidth, view.Y * 0.95 / baseHeight)
		local width, height = baseWidth, baseHeight
		scale.Scale = s
		root.Size = UDim2.fromOffset(width, height)
		target = UDim2.fromScale(0.5, 0.5)
		root.Position = target
		search.Visible = width >= 640
		tabBar.Size = UDim2.new(1, -(titleWidth + (search.Visible and 190 or 56)), 1, 0)
		for _, tab in ipairs(Window.Tabs) do
			for _, sub in ipairs(tab.Subs) do
				sub.Layout(width < 620)
			end
		end
		closePopup()
	end

	local start, origin
	drag(header, function(position, began)
		if began then
			start, origin = position, root.Position
			target = origin
		else
			local delta = position - start
			local view = gui.AbsoluteSize
			local limitX = math.max(0, (view.X - root.Size.X.Offset * scale.Scale) / 2)
			local limitY = math.max(0, (view.Y - root.Size.Y.Offset * scale.Scale) / 2)
			target = UDim2.new(0.5, math.clamp(origin.X.Offset + delta.X, -limitX, limitX), 0.5, math.clamp(origin.Y.Offset + delta.Y, -limitY, limitY))
			closePopup()
		end
	end)

	connect(RunService.RenderStepped, function(delta)
		root.Position = root.Position:Lerp(target, 1 - math.exp(-delta * 4.5))
	end)

	local function elements(container, info)
		local Elements = {}

		local function row(name, height, tip)
			local frame = new("Frame", { Parent = container, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height), LayoutOrder = #container:GetChildren() })
			if name and name ~= "" then
				table.insert(Window.Rows, { frame = frame, name = name, info = info })
			end
			addTooltip(frame, tip)
			return frame
		end

		local function fire(options, ...)
			if options.Callback then
				task.spawn(options.Callback, ...)
			end
		end

		local function register(options, element)
			if not options.NoSave then
				Window.Flags[info.path .. " › " .. options.Name] = element
			end
		end

		local function switch(options, style)
			local frame = row(options.Name, 28, options.Tooltip)
			local button = new("TextButton", { Parent = frame, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
			local box, knob, mark
			if style == "toggle" then
				label(button, options.Name)
				box = new("Frame", { Parent = button, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(38, 20) }, { corner(10), stroke() })
				knob = new("Frame", { Parent = box, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14) }, { corner(7) })
			else
				box = new("Frame", { Parent = button, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(18, 18) }, { corner(), stroke() })
				mark = icon(box, "Check", Theme.White, UDim2.new(0, 0, 0.5, 0))
				label(button, options.Name, 13, Theme.Text, Regular, { Position = UDim2.fromOffset(28, 0) })
			end
			local element = { Value = options.Default == true }
			function element:Set(value)
				self.Value = value == true
				tween(box, { BackgroundColor3 = self.Value and Theme.Accent or Theme.Field })
				if knob then
					tween(knob, { Position = UDim2.new(0, self.Value and 28 or 10, 0.5, 0), BackgroundColor3 = self.Value and Theme.White or Theme.Muted })
				else
					tween(mark, { ImageTransparency = self.Value and 0 or 1 })
				end
				fire(options, self.Value)
			end
			button.Activated:Connect(function()
				element:Set(not element.Value)
			end)
			element:Set(element.Value)
			register(options, element)
			return element
		end

		function Elements:Toggle(options)
			return switch(options, "toggle")
		end

		function Elements:Checkbox(options)
			return switch(options, "check")
		end

		function Elements:Radio(options)
			local frame = row(options.Name, 28 + #options.Values * 24, options.Tooltip)
			label(frame, options.Name, 13, nil, nil, { Size = UDim2.new(1, 0, 0, 24) })
			local dots = {}
			local element = {}
			function element:Set(value)
				self.Value = value
				for name, dot in pairs(dots) do
					tween(dot, { BackgroundColor3 = name == value and Theme.Accent or Theme.Field })
				end
				fire(options, value)
			end
			for i, name in ipairs(options.Values) do
				local button = new("TextButton", { Parent = frame, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, i * 24), Size = UDim2.new(1, 0, 0, 24) })
				dots[name] = new("Frame", { Parent = button, Position = UDim2.fromOffset(2, 5), Size = UDim2.fromOffset(14, 14) }, { corner(7), stroke(Theme.Border, 2) })
				label(button, name, 12, nil, nil, { Position = UDim2.fromOffset(26, 0) })
				button.Activated:Connect(function()
					element:Set(name)
				end)
			end
			element:Set(options.Default or options.Values[1])
			register(options, element)
			return element
		end

		local function slider(options, ranged)
			local frame = row(options.Name, 42, options.Tooltip)
			local min, max, step = options.Min or 0, options.Max or 100, options.Step or 1
			label(frame, options.Name, 13, nil, nil, { Size = UDim2.new(1, 0, 0, 18) })
			local shown = label(frame, "", 12, Theme.White, nil, { Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Right })
			local hit = new("Frame", { Parent = frame, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 24) })
			local track = new("Frame", { Parent = hit, BackgroundColor3 = Theme.Field, Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6) }, { corner(3) })
			local fill = new("Frame", { Parent = track, BackgroundColor3 = Theme.Accent }, { corner(3) })
			local function knob()
				return new("Frame", { Parent = track, BackgroundColor3 = Theme.Accent, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14) }, { corner(7), stroke(Theme.Black, 2) })
			end
			local low, high = ranged and knob(), knob()
			local element = { Ranged = ranged }
			local function press(input)
				if isPress(input) then
					tween(high, { Size = UDim2.fromOffset(18, 18) }, 0.3)
					if low then
						tween(low, { Size = UDim2.fromOffset(18, 18) }, 0.3)
					end
					input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							tween(high, { Size = UDim2.fromOffset(14, 14) }, 0.4)
							if low then
								tween(low, { Size = UDim2.fromOffset(14, 14) }, 0.4)
							end
						end
					end)
				end
			end
			hit.InputBegan:Connect(press)
			local function snap(value)
				return math.clamp(math.floor((value - min) / step + 0.5) * step + min, min, max)
			end
			local function alpha(value)
				return (value - min) / (max - min)
			end
			function element:Set(a, b)
				local suffix = options.Suffix or ""
				if ranged then
					a, b = snap(a), snap(b)
					a, b = math.min(a, b), math.max(a, b)
					self.Value = { a, b }
					tween(low, { Position = UDim2.fromScale(alpha(a), 0.5) }, 0.18)
					tween(high, { Position = UDim2.fromScale(alpha(b), 0.5) }, 0.18)
					tween(fill, { Position = UDim2.fromScale(alpha(a), 0), Size = UDim2.fromScale(alpha(b) - alpha(a), 1) }, 0.18)
					shown.Text = a .. " – " .. b .. suffix
					fire(options, a, b)
				else
					a = snap(a)
					self.Value = a
					tween(high, { Position = UDim2.fromScale(alpha(a), 0.5) }, 0.18)
					tween(fill, { Size = UDim2.fromScale(alpha(a), 1) }, 0.18)
					shown.Text = a .. suffix
					fire(options, a)
				end
			end
			local side
			drag(hit, function(position, began)
				local value = min + math.clamp((position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * (max - min)
				if not ranged then
					element:Set(value)
					return
				end
				local a, b = element.Value[1], element.Value[2]
				if began then
					side = math.abs(value - a) < math.abs(value - b) and 1 or 2
				end
				if side == 1 then
					element:Set(math.min(value, b), b)
				else
					element:Set(a, math.max(value, a))
				end
			end, true)
			if ranged then
				local default = options.Default or { min, max }
				element:Set(default[1], default[2])
			else
				element:Set(options.Default or min)
			end
			register(options, element)
			return element
		end

		function Elements:Slider(options)
			return slider(options, false)
		end

		function Elements:RangeSlider(options)
			return slider(options, true)
		end

		function Elements:Textbox(options)
			local frame = row(options.Name, 52, options.Tooltip)
			label(frame, options.Name, 13, nil, nil, { Size = UDim2.new(1, 0, 0, 18) })
			local input = new("TextBox", { Parent = frame, BackgroundColor3 = Theme.Field, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 32), Text = options.Default or "", PlaceholderText = options.Placeholder or "", TextColor3 = Theme.Text, PlaceholderColor3 = Theme.Muted, Font = Regular, TextSize = 12, ClearTextOnFocus = false }, { corner(), stroke() })
			local outline = input:FindFirstChildOfClass("UIStroke")
			input.Focused:Connect(function()
				tween(outline, { Color = Theme.Accent })
			end)
			input.FocusLost:Connect(function()
				tween(outline, { Color = Theme.Line })
			end)
			local element = { Value = input.Text }
			function element:Set(value)
				input.Text = value
				self.Value = value
				fire(options, value)
			end
			input.FocusLost:Connect(function()
				element:Set(input.Text)
			end)
			register(options, element)
			return element
		end

		function Elements:Button(options)
			local frame = row(options.Name, 34, options.Tooltip)
			local button = new("TextButton", { Parent = frame, BackgroundColor3 = options.Primary and Theme.Accent or Theme.Field, Size = UDim2.fromScale(1, 1), Text = options.Name, TextColor3 = options.Primary and Theme.White or Theme.Text, Font = options.Primary and Bold or Regular, TextSize = 12 }, { corner(), stroke() })
			button.Activated:Connect(function()
				button.BackgroundTransparency = 0.35
				tween(button, { BackgroundTransparency = 0 }, 0.4)
				fire(options)
			end)
			return button
		end

		function Elements:Label(value)
			local object = label(row(value, 20), value)
			return { Set = function(_, text) object.Text = text end }
		end

		function Elements:Paragraph(options)
			local frame = row(options.Name, 66)
			frame.BackgroundTransparency = 0
			frame.BackgroundColor3 = Theme.Field
			corner().Parent = frame
			new("Frame", { Parent = frame, BackgroundColor3 = Theme.Accent, Size = UDim2.new(0, 3, 1, 0) })
			label(frame, options.Name, 12, Theme.White, Bold, { Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -20, 0, 18) })
			label(frame, options.Text, 12, Theme.Muted, Regular, { Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -20, 0, 34), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		end

		function Elements:Divider()
			local frame = row("", 8)
			new("Frame", { Parent = frame, BackgroundColor3 = Theme.Line, Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1) })
		end

		function Elements:Progress(options)
			local frame = row(options.Name, 32, options.Tooltip)
			label(frame, options.Name, 13, nil, nil, { Size = UDim2.new(1, 0, 0, 18) })
			local shown = label(frame, "", 12, Theme.White, nil, { Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Right })
			local track = new("Frame", { Parent = frame, BackgroundColor3 = Theme.Field, Position = UDim2.fromOffset(0, 23), Size = UDim2.new(1, 0, 0, 8) }, { corner() })
			local fill = new("Frame", { Parent = track, BackgroundColor3 = Theme.Accent }, { corner() })
			local element = {}
			function element:Set(value)
				self.Value = math.clamp(value, 0, 100)
				tween(fill, { Size = UDim2.fromScale(self.Value / 100, 1) }, 0.5)
				shown.Text = math.floor(self.Value) .. "%"
			end
			element:Set(options.Default or 0)
			return element
		end

		function Elements:Stepper(options)
			local frame = row(options.Name, 32, options.Tooltip)
			label(frame, options.Name)
			local box = new("Frame", { Parent = frame, BackgroundColor3 = Theme.Field, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(138, 32) }, { corner(), stroke() })
			local shown = label(box, "", 13, Theme.White, nil, { TextXAlignment = Enum.TextXAlignment.Center })
			local element = {}
			function element:Set(value)
				self.Value = math.clamp(value, options.Min or 0, options.Max or 100)
				shown.Text = self.Value .. (options.Suffix or "")
				if ready then
					shown.TextTransparency = 1
					tween(shown, { TextTransparency = 0 })
				end
				fire(options, self.Value)
			end
			for i, sign in ipairs({ "−", "+" }) do
				local button = new("TextButton", { Parent = box, BackgroundTransparency = 1, Position = UDim2.fromOffset((i - 1) * 102, 0), Size = UDim2.fromOffset(36, 32), Text = sign, TextColor3 = Theme.White, Font = Bold, TextSize = 16 })
				button.Activated:Connect(function()
					element:Set(element.Value + (i == 1 and -1 or 1) * (options.Step or 1))
				end)
			end
			element:Set(options.Default or options.Min or 0)
			register(options, element)
			return element
		end

		local function dropdown(options, multi)
			local frame = row(options.Name, 52, options.Tooltip)
			label(frame, options.Name, 13, nil, nil, { Size = UDim2.new(1, 0, 0, 18) })
			local field = new("TextButton", { Parent = frame, BackgroundColor3 = Theme.Field, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 32) }, { corner(), stroke() })
			local shown = label(field, "", 12, Theme.Text, nil, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -42, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
			local arrow = icon(field, "Down", Theme.Muted, UDim2.new(1, -28, 0.5, 0))
			local selected = {}
			local element = {}
			local function update()
				local names = {}
				for _, value in ipairs(options.Values) do
					if selected[value] then
						table.insert(names, value)
					end
				end
				element.Value = multi and names or names[1]
				shown.Text = #names > 0 and table.concat(names, ", ") or "None"
				if ready then
					shown.TextTransparency = 1
					tween(shown, { TextTransparency = 0 })
				end
				fire(options, element.Value)
			end
			function element:Set(value)
				selected = {}
				for _, item in ipairs(type(value) == "table" and value or { value }) do
					selected[item] = true
				end
				update()
			end
			function element:Refresh(values, value)
				options.Values = values
				self:Set(value or values[1])
			end
			field.Activated:Connect(function()
				local panel = openPopup(field, math.min(#options.Values * 38 + 12, 202))
				tween(arrow, { Rotation = 180 })
				panel:GetPropertyChangedSignal("Interactable"):Connect(function()
					tween(arrow, { Rotation = 0 })
				end)
				local scroll = new("ScrollingFrame", { Parent = panel, BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), CanvasSize = UDim2.fromOffset(0, #options.Values * 38), ScrollBarThickness = 2 })
				list(scroll, 4)
				for i, value in ipairs(options.Values) do
					local item = new("TextButton", { Parent = scroll, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = i }, { corner(8) })
					local text = label(item, value, 13, nil, nil, { Position = UDim2.fromOffset(14, 0) })
					local function paint()
						tween(item, { BackgroundColor3 = selected[value] and Theme.Accent or Theme.Popup }, 0.2)
						tween(text, { TextColor3 = selected[value] and Theme.White or Theme.Text }, 0.2)
					end
					paint()
					item.Activated:Connect(function()
						if multi then
							selected[value] = not selected[value] or nil
							paint()
							update()
						else
							element:Set(value)
							closePopup()
						end
					end)
				end
			end)
			element:Set(options.Default or (multi and {} or options.Values[1]))
			register(options, element)
			return element
		end

		function Elements:Dropdown(options)
			return dropdown(options, false)
		end

		function Elements:MultiDropdown(options)
			return dropdown(options, true)
		end

		function Elements:Keybind(options)
			local frame = row(options.Name, 30, options.Tooltip)
			label(frame, options.Name)
			local button = new("TextButton", { Parent = frame, BackgroundColor3 = Theme.Field, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(110, 28), TextColor3 = Theme.Text, Font = Regular, TextSize = 12 }, { corner(), stroke() })
			local element = {}
			local listening = false
			local function show()
				button.Text = listening and "Press a key..." or element.Value
				tween(button:FindFirstChildOfClass("UIStroke"), { Color = listening and Theme.Accent or Theme.Line })
			end
			function element:Set(value)
				self.Value = typeof(value) == "EnumItem" and value.Name or value
				listening = false
				show()
				fire(options, self.Value)
			end
			button.Activated:Connect(function()
				listening = not listening
				show()
			end)
			connect(UserInputService.InputBegan, function(input)
				if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then
					return
				end
				if listening then
					if input.KeyCode == Enum.KeyCode.Escape then
						listening = false
						show()
					else
						element:Set(input.KeyCode)
					end
				elseif input.KeyCode.Name == element.Value and options.Pressed then
					options.Pressed()
				end
			end)
			element:Set(options.Default or Enum.KeyCode.RightShift)
			register(options, element)
			return element
		end

		function Elements:ColorPicker(options)
			local frame = row(options.Name, 28, options.Tooltip)
			label(frame, options.Name)
			local swatch = new("TextButton", { Parent = frame, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(34, 20) }, { corner(), stroke() })
			local element = {}
			local h, s, v = (options.Default or Theme.Accent):ToHSV()
			local refresh
			local function apply()
				element.Value = Color3.fromHSV(h, s, v)
				tween(swatch, { BackgroundColor3 = element.Value })
				if refresh then
					refresh()
				end
				fire(options, element.Value)
			end
			function element:Set(color)
				h, s, v = color:ToHSV()
				apply()
			end
			swatch.Activated:Connect(function()
				local panel = openPopup(frame, 176)
				local area = new("Frame", { Parent = panel, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -50, 0, 120) }, { corner() })
				local function overlay(color, rotation, from, to)
					new("Frame", { Parent = area, BackgroundColor3 = color, Size = UDim2.fromScale(1, 1) }, { corner(), new("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(from, to) }) })
				end
				overlay(Theme.White, 0, 0, 1)
				overlay(Theme.Black, 90, 1, 0)
				local cursor = new("Frame", { Parent = area, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), ZIndex = 3 }, { corner(6), stroke(Theme.White, 2) })
				local bar = new("Frame", { Parent = panel, BackgroundColor3 = Theme.White, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(20, 120) }, { corner() })
				local keys = {}
				for i = 0, 6 do
					table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 0.9, 0.95)))
				end
				new("UIGradient", { Parent = bar, Rotation = 90, Color = ColorSequence.new(keys) })
				local mark = new("Frame", { Parent = bar, BackgroundColor3 = Theme.White, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 6, 0, 4) }, { stroke(Theme.Black) })
				local input = new("TextBox", { Parent = panel, BackgroundColor3 = Theme.Field, Position = UDim2.fromOffset(10, 140), Size = UDim2.new(1, -20, 0, 26), TextColor3 = Theme.Text, Font = Regular, TextSize = 12, ClearTextOnFocus = false }, { corner(), stroke() })
				refresh = function()
					area.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
					cursor.Position = UDim2.fromScale(s, 1 - v)
					mark.Position = UDim2.fromScale(0.5, h)
					input.Text = "#" .. string.upper(element.Value:ToHex())
				end
				local own = refresh
				panel.Destroying:Connect(function()
					if refresh == own then
						refresh = nil
					end
				end)
				local function point(object, position)
					local p = (Vector2.new(position.X, position.Y) - object.AbsolutePosition) / object.AbsoluteSize
					return math.clamp(p.X, 0, 1), math.clamp(p.Y, 0, 1)
				end
				drag(area, function(position)
					local x, y = point(area, position)
					s, v = x, 1 - y
					apply()
				end)
				drag(bar, function(position)
					local _, y = point(bar, position)
					h = math.min(y, 0.999)
					apply()
				end)
				input.FocusLost:Connect(function()
					local ok, color = pcall(Color3.fromHex, input.Text)
					if ok then
						element:Set(color)
					end
				end)
				refresh()
			end)
			apply()
			register(options, element)
			return element
		end

		return Elements
	end

	function Window:Tab(name, iconName)
		local Tab = { Subs = {} }
		local width = textWidth(name, 14, Bold) + 26
		local button = new("TextButton", { Parent = tabBar, BackgroundTransparency = 1, Size = UDim2.new(0, width, 1, 0), LayoutOrder = #self.Tabs + 1 })
		local image = icon(button, iconName or name, Theme.Muted, UDim2.fromScale(0, 0.5))
		local text = label(button, name, 14, Theme.Muted, Regular, { Position = UDim2.fromOffset(26, 0) })
		local underline = new("Frame", { Parent = button, BackgroundColor3 = Theme.Accent, Position = UDim2.new(0.5, 0, 1, -3), AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 0, 0, 3), BackgroundTransparency = 1 }, { corner(2) })
		local page = new("Frame", { Parent = body, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false })
		local subBar = new("ScrollingFrame", { Parent = page, BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 5), Size = UDim2.new(1, -28, 0, 36), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0 })
		list(subBar, 6, true)
		new("UIPadding", { Parent = subBar, PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) })

		function Tab.Select()
			closePopup()
			reveal(0)
			for _, other in ipairs(Window.Tabs) do
				local active = other == Tab
				other.Page.Visible = active
				tween(other.Underline, { BackgroundTransparency = active and 0 or 1, Size = UDim2.new(active and 1 or 0, 0, 0, 3) })
				tween(other.Text, { TextColor3 = active and Theme.White or Theme.Muted })
				tint(other.Icon, active and Theme.Accent or Theme.Muted)
			end
		end
		Tab.Page, Tab.Underline, Tab.Text, Tab.Icon = page, underline, text, image
		button.Activated:Connect(Tab.Select)

		function Tab:SubTab(subName, subIcon)
			local Sub = {}
			local chip = new("TextButton", { Parent = subBar, BackgroundColor3 = Theme.Field, Size = UDim2.fromOffset(textWidth(subName, 12, Regular) + 46, 28), LayoutOrder = #self.Subs + 1 }, { corner() })
			local chipStroke = stroke(Theme.Border)
			chipStroke.Parent = chip
			local chipIcon = icon(chip, subIcon or subName, Theme.Muted, UDim2.new(0, 10, 0.5, 0))
			local chipText = label(chip, subName, 12, Theme.Muted, Regular, { Position = UDim2.fromOffset(34, 0) })
			local scroll = new("ScrollingFrame", { Parent = page, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 48), Size = UDim2.new(1, -32, 1, -60), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3, Visible = false })
			local function column()
				local frame = new("Frame", { Parent = scroll, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y })
				list(frame, 12)
				return frame
			end
			local left, right = column(), column()
			scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopup)
			local stacked = false
			local function place()
				local y = left.AbsoluteSize.Y / scale.Scale
				right.Position = stacked and UDim2.fromOffset(1, y + 12) or UDim2.new(0.5, 6, 0, 1)
			end
			left:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

			function Sub.Layout(single)
				stacked = single
				left.Position = UDim2.fromOffset(1, 1)
				left.Size = single and UDim2.new(1, -8, 0, 0) or UDim2.new(0.5, -7, 0, 0)
				right.Size = single and UDim2.new(1, -8, 0, 0) or UDim2.new(0.5, -7, 0, 0)
				place()
			end

			function Sub.Select()
				closePopup()
				reveal(42)
				for _, other in ipairs(Tab.Subs) do
					local active = other == Sub
					other.Scroll.Visible = active
					tween(other.Chip, { BackgroundTransparency = active and 0 or 1 })
					tween(other.Stroke, { Transparency = active and 0 or 1 })
					tween(other.Text, { TextColor3 = active and Theme.White or Theme.Muted })
					tint(other.Icon, active and Theme.Accent or Theme.Muted)
				end
			end
			Sub.Scroll, Sub.Chip, Sub.Stroke, Sub.Text, Sub.Icon = scroll, chip, chipStroke, chipText, chipIcon
			chip.Activated:Connect(Sub.Select)

			function Sub:Section(options)
				local parent = options.Side == "Right" and right or left
				local panel = new("Frame", { Parent = parent, BackgroundColor3 = Theme.Panel, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = #parent:GetChildren() }, { corner(6), stroke() })
				local top = new("Frame", { Parent = panel, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) })
				icon(top, options.Icon or options.Name, Theme.White, UDim2.new(0, 14, 0.5, 0))
				label(top, options.Name, 14, Theme.White, Bold, { Position = UDim2.fromOffset(40, 0) })
				new("Frame", { Parent = top, BackgroundColor3 = Theme.Line, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1) })
				local holder = new("ScrollingFrame", { Parent = panel, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -48), CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3 })
				local layout = list(holder, 0)
				local function fit()
					local contentHeight = layout.AbsoluteContentSize.Y / scale.Scale
					local available = scroll.AbsoluteSize.Y / scale.Scale - 2
					holder.CanvasSize = UDim2.fromOffset(0, contentHeight)
					tween(panel, { Size = UDim2.new(1, 0, 0, math.max(92, math.min(contentHeight + 48, available))) })
				end
				layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
				scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
				holder:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopup)
				local function content()
					local frame = new("Frame", { Parent = holder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, {
						new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }),
					})
					list(frame, 10)
					return frame
				end
				if not options.SubSections then
					return elements(content(), {
						path = name .. " › " .. subName .. " › " .. options.Name,
						scroll = scroll,
						holder = holder,
						open = function()
							Tab.Select()
							Sub.Select()
						end,
					})
				end
				local switches = new("Frame", { Parent = top, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X })
				list(switches, 4, true)
				local pages, Section = {}, {}
				local function show(target)
					closePopup()
					for _, entry in ipairs(pages) do
						local active = entry.name == target
						local changed = active and not entry.frame.Visible
						entry.frame.Visible = active
						if changed and ready then
							appear(entry.frame, 0.5)
						end
						tween(entry.button, { BackgroundColor3 = active and Theme.Accent or Theme.Field, TextColor3 = active and Theme.White or Theme.Muted })
					end
				end
				for i, part in ipairs(options.SubSections) do
					local small = new("TextButton", { Parent = switches, Size = UDim2.fromOffset(textWidth(part, 12, Regular) + 20, 24), Text = part, Font = Regular, TextSize = 12, LayoutOrder = i }, { corner() })
					local frame = content()
					pages[i] = { name = part, button = small, frame = frame }
					Section[part] = elements(frame, {
						path = name .. " › " .. subName .. " › " .. options.Name .. " › " .. part,
						scroll = scroll,
						holder = holder,
						open = function()
							Tab.Select()
							Sub.Select()
							show(part)
						end,
					})
					small.Activated:Connect(function()
						show(part)
					end)
				end
				show(options.SubSections[1])
				return Section
			end

			table.insert(self.Subs, Sub)
			if #self.Subs == 1 then
				Sub.Select()
			end
			reflow()
			return Sub
		end

		table.insert(self.Tabs, Tab)
		if #self.Tabs == 1 then
			Tab.Select()
		end
		return Tab
	end

	local results
	local touching = false

	function closeResults()
		local old = results
		results = nil
		if old then
			old.Interactable = false
			fade(old, false, 0.3, function()
				old:Destroy()
			end)
		end
	end

	local function scrollTo(scroller, object)
		local y = (object.AbsolutePosition.Y - scroller.AbsolutePosition.Y) / scale.Scale + scroller.CanvasPosition.Y
		tween(scroller, { CanvasPosition = Vector2.new(0, math.max(0, y - 12)) }, 0.6)
	end

	local function jump(entry)
		touching = false
		search:ReleaseFocus()
		search.Text = ""
		closeResults()
		entry.info.open()
		task.delay(0.15, function()
			scrollTo(entry.info.scroll, entry.info.holder.Parent)
			scrollTo(entry.info.holder, entry.frame)
			local mark = new("Frame", { Name = "Cover", Parent = entry.frame, BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, Position = UDim2.fromOffset(-8, -4), Size = UDim2.new(1, 16, 1, 8) }, { corner(6) })
			local outline = stroke(Theme.Accent, 2)
			outline.Name = "Cover"
			outline.Transparency = 1
			outline.Parent = mark
			tween(mark, { BackgroundTransparency = 0.82 })
			tween(outline, { Transparency = 0 })
			task.delay(2, function()
				tween(mark, { BackgroundTransparency = 1 }, 0.7)
				tween(outline, { Transparency = 1 }, 0.7)
				task.delay(0.7, function()
					mark:Destroy()
				end)
			end)
		end)
	end

	local function suggest()
		local query = string.lower(search.Text)
		local matches = {}
		for _, entry in ipairs(Window.Rows) do
			local title = string.lower(entry.name)
			local at = string.find(title, query, 1, true)
			local rank = at == 1 and 1 or at and 2 or string.find(string.lower(entry.info.path), query, 1, true) and 3
			if rank then
				table.insert(matches, { entry = entry, rank = rank, order = #matches })
			end
		end
		table.sort(matches, function(a, b)
			if a.rank ~= b.rank then
				return a.rank < b.rank
			end
			return a.order < b.order
		end)

		local opening = results == nil
		if results then
			results:Destroy()
		end
		local count = math.min(#matches, 6)
		results = new("Frame", { Parent = root, BackgroundColor3 = Theme.Popup, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 50), Size = UDim2.fromOffset(280, math.max(count, 1) * 46 + 12), ZIndex = 30, Active = true }, { corner(10), stroke(Theme.Border) })
		if count == 0 then
			label(results, "No results", 12, Theme.Muted, Regular, { TextXAlignment = Enum.TextXAlignment.Center })
		end
		for i = 1, count do
			local entry = matches[i].entry
			local item = new("TextButton", { Parent = results, BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 6 + (i - 1) * 46), Size = UDim2.new(1, -12, 0, 44) })
			local title = entry.name
			local at, last = string.find(string.lower(title), query, 1, true)
			if at and query ~= "" then
				title = string.sub(title, 1, at - 1) .. '<font color="#' .. Theme.Accent:ToHex() .. '">' .. string.sub(title, at, last) .. "</font>" .. string.sub(title, last + 1)
			end
			label(item, title, 13, Theme.White, Bold, { Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -16, 0, 18), RichText = true, TextTruncate = Enum.TextTruncate.AtEnd })
			label(item, entry.info.path, 10, Theme.Muted, Regular, { Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -16, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd })
			item.InputBegan:Connect(function(input)
				if isPress(input) then
					touching = true
				end
			end)
			item.Activated:Connect(function()
				jump(entry)
			end)
		end
		if opening then
			appear(results, 0.35)
		end
	end

	search.Focused:Connect(suggest)
	search:GetPropertyChangedSignal("Text"):Connect(function()
		if search:IsFocused() then
			suggest()
		end
	end)
	search.FocusLost:Connect(function(enter)
		if enter and results and search.Text ~= "" then
			local query = string.lower(search.Text)
			for _, entry in ipairs(Window.Rows) do
				if string.find(string.lower(entry.name), query, 1, true) then
					jump(entry)
					return
				end
			end
		end
		task.delay(0.3, function()
			if not touching and not search:IsFocused() then
				closeResults()
			end
		end)
	end)
	connect(UserInputService.InputEnded, function(input)
		if touching and isPress(input) then
			task.delay(0.1, function()
				touching = false
			end)
		end
	end)

	local toasts = new("Frame", { Parent = gui, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 280, 0.6, 0) })
	list(toasts, 8).VerticalAlignment = Enum.VerticalAlignment.Bottom

	function Window:Notify(options)
		if self.Muted then
			return
		end
		local toast = new("Frame", { Parent = toasts, BackgroundColor3 = Theme.Window, Size = UDim2.new(1, 0, 0, 62) }, { corner(6), stroke(hex("4a4a4a")) })
		label(toast, options.Title, 13, Theme.White, Bold, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -20, 0, 18) })
		label(toast, options.Text or "", 12, Theme.Muted, Regular, { Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -20, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd })
		local bar = new("Frame", { Parent = toast, BackgroundColor3 = Theme.Accent, Position = UDim2.new(0, 10, 1, -5), Size = UDim2.new(1, -20, 0, 2) })
		local duration = options.Duration or 3
		bar:TweenSize(UDim2.fromOffset(0, 2), "Out", "Linear", duration)
		appear(toast, 0.6)
		task.delay(duration, function()
			fade(toast, false, 0.6, function()
				toast:Destroy()
			end)
		end)
	end

	function Window:Watermark()
		local mark = new("Frame", { Parent = gui, BackgroundColor3 = Theme.Window, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(220, 30) }, { corner(), stroke(hex("4a4a4a")), new("UIScale", { Scale = scale.Scale }) })
		label(mark, title, 13, Theme.White, Bold, { Position = UDim2.fromOffset(12, 0) })
		local stats = label(mark, "", 12, Theme.Muted, Regular, { Size = UDim2.new(1, -12, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
		task.defer(appear, mark, 0.8)
		self.Mark = mark
		local frames, passed = 0, 0
		connect(RunService.RenderStepped, function(delta)
			frames += 1
			passed += delta
			if passed >= 0.5 then
				stats.Text = string.format("%d fps   %d ms", frames / passed, Players.LocalPlayer:GetNetworkPing() * 1000)
				frames, passed = 0, 0
			end
		end)
	end

	local folder = config.ConfigFolder or title
	local configs = folder .. "/configs"
	local autoload = folder .. "/autoload.txt"
	local hasFiles = writefile and readfile and isfile and isfolder and makefolder and listfiles and delfile

	local function clean(value)
		return (string.gsub(value or "", "[^%w _%-]", ""))
	end

	local function pathOf(value)
		return configs .. "/" .. value .. ".json"
	end

	local function prepare()
		if not hasFiles then
			Window:Notify({ Title = "Not supported", Text = "Your executor has no file functions." })
			return false
		end
		local current = ""
		for part in string.gmatch(folder, "[^/]+") do
			current = current == "" and part or current .. "/" .. part
			if not isfolder(current) then
				makefolder(current)
			end
		end
		if not isfolder(configs) then
			makefolder(configs)
		end
		return true
	end

	function Window:ListConfigs()
		local names = {}
		if hasFiles and isfolder(configs) then
			for _, file in ipairs(listfiles(configs)) do
				local found = string.match(file, "([^/\\]+)%.json$")
				if found then
					table.insert(names, found)
				end
			end
		end
		table.sort(names)
		return names
	end

	function Window:SaveConfig(value)
		value = clean(value)
		if value == "" then
			self:Notify({ Title = "No name", Text = "Type a config name first." })
			return false
		end
		if not prepare() then
			return false
		end
		local data = {}
		for flag, element in pairs(self.Flags) do
			local current = element.Value
			if typeof(current) == "Color3" then
				data[flag] = { color = current:ToHex() }
			else
				data[flag] = current
			end
		end
		local success = pcall(function()
			writefile(pathOf(value), HttpService:JSONEncode(data))
		end)
		self:Notify({ Title = success and "Config saved" or "Save failed", Text = value })
		return success
	end

	function Window:LoadConfig(value)
		value = clean(value)
		if value == "" or not prepare() or not isfile(pathOf(value)) then
			self:Notify({ Title = "Load failed", Text = "Config not found." })
			return false
		end
		local success, data = pcall(function()
			return HttpService:JSONDecode(readfile(pathOf(value)))
		end)
		if not success or type(data) ~= "table" then
			self:Notify({ Title = "Load failed", Text = "Config is damaged." })
			return false
		end
		for flag, stored in pairs(data) do
			local element = self.Flags[flag]
			if element then
				pcall(function()
					if type(stored) == "table" and stored.color then
						element:Set(Color3.fromHex(stored.color))
					elseif element.Ranged then
						element:Set(stored[1], stored[2])
					else
						element:Set(stored)
					end
				end)
			end
		end
		self:Notify({ Title = "Config loaded", Text = value })
		return true
	end

	function Window:Settings(tab)
		local sub = tab:SubTab("Manager", "folder")
		local files = sub:Section({ Name = "Configs", Side = "Left", Icon = "save" })
		local menu = sub:Section({ Name = "Settings", Side = "Right", Icon = "settings" })
		local typed = files:Textbox({ Name = "Config name", Placeholder = "Type a name...", NoSave = true })
		local picked = files:Dropdown({ Name = "Saved configs", Values = self:ListConfigs(), NoSave = true })
		local function refresh(value)
			picked:Refresh(self:ListConfigs(), value)
		end
		local status = files:Label("Autoload: none")
		local function showAutoload()
			status:Set("Autoload: " .. (hasFiles and isfile(autoload) and readfile(autoload) or "none"))
		end
		showAutoload()
		files:Button({ Name = "Save config", Primary = true, Callback = function()
			local value = clean(typed.Value ~= "" and typed.Value or picked.Value)
			if self:SaveConfig(value) then
				refresh(value)
			end
		end })
		files:Button({ Name = "Load config", Callback = function()
			self:LoadConfig(picked.Value)
		end })
		files:Button({ Name = "Delete config", Callback = function()
			local value = clean(picked.Value)
			if value ~= "" and prepare() and isfile(pathOf(value)) then
				delfile(pathOf(value))
				if isfile(autoload) and readfile(autoload) == value then
					delfile(autoload)
				end
				showAutoload()
				refresh()
				self:Notify({ Title = "Config deleted", Text = value })
			end
		end })
		files:Button({ Name = "Refresh list", Callback = function()
			refresh(picked.Value)
		end })
		files:Button({ Name = "Set as autoload", Callback = function()
			local value = clean(picked.Value)
			if value ~= "" and prepare() then
				writefile(autoload, value)
				showAutoload()
				self:Notify({ Title = "Autoload set", Text = value })
			end
		end })
		files:Button({ Name = "Remove autoload", Callback = function()
			if hasFiles and isfile(autoload) then
				delfile(autoload)
				showAutoload()
				self:Notify({ Title = "Autoload removed" })
			end
		end })
		menu:Stepper({ Name = "UI size", Min = 60, Max = 130, Step = 5, Default = math.floor(self.UserScale * 100 + 0.5), Suffix = "%", Callback = function(value)
			if self.UserScale ~= value / 100 then
				self.UserScale = value / 100
				reflow()
			end
		end })
		menu:Toggle({ Name = "Watermark", Default = config.Watermark ~= false, Callback = function(value)
			if value and not self.Mark then
				self:Watermark()
			elseif self.Mark then
				self.Mark.Visible = value
			end
		end })
		menu:Toggle({ Name = "Notifications", Default = true, Callback = function(value)
			self.Muted = not value
		end })
		menu:Keybind({ Name = "Open / Close", Default = toggleKey, Pressed = function()
			self:Toggle()
		end })
		menu:Button({ Name = "Unload UI", Callback = function()
			self:Destroy()
		end })
	end

	function Window:LoadAutoload()
		task.delay(0.5, function()
			if hasFiles and isfile(autoload) then
				self:LoadConfig(readfile(autoload))
			end
		end)
	end

	function Window:Destroy()
		for _, connection in ipairs(self.Connections) do
			connection:Disconnect()
		end
		gui:Destroy()
	end

	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), reflow)
	reflow()
	if config.Watermark ~= false then
		Window:Watermark()
	end
	ready = false
	task.defer(function()
		ready = true
		appear(root, 0.8)
		appear(toggleButton, 0.8)
	end)
	return Window
end

return Library
