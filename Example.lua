local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Ali-lov3/Zyper/main/Source.lua"))()

local Window = Library:CreateWindow({
	Name = "Zyper",
	ConfigFolder = "Zyper/Example",
	Accent = Color3.fromRGB(59, 130, 246),
	ToggleKey = Enum.KeyCode.RightShift,
	Scale = 1,
	Watermark = true,
})

local Combat = Window:Tab("Combat")
local Aim = Combat:SubTab("Aim")

local General = Aim:Section({ Name = "General", Side = "Left", SubSections = { "Main", "Filter" } })

General.Main:Toggle({ Name = "Enabled", Default = false, Tooltip = "Turns aim on", Callback = function(value)
	print("Enabled", value)
end })

General.Main:Checkbox({ Name = "Visible only", Default = true, Callback = function(value)
	print("Visible only", value)
end })

General.Main:Radio({ Name = "Priority", Values = { "Distance", "Health", "Random" }, Callback = function(value)
	print("Priority", value)
end })

General.Main:Slider({ Name = "Field of view", Min = 0, Max = 360, Default = 120, Suffix = "°", Callback = function(value)
	print("Field of view", value)
end })

General.Main:RangeSlider({ Name = "Distance range", Min = 0, Max = 1000, Default = { 80, 640 }, Callback = function(low, high)
	print("Distance range", low, high)
end })

General.Main:Divider()
General.Main:Paragraph({ Name = "Note", Text = "Settings are saved per config." })

General.Filter:Toggle({ Name = "Team check" })
General.Filter:Checkbox({ Name = "Ignore friends" })
General.Filter:Label("More filters soon")

local Appearance = Aim:Section({ Name = "Appearance", Side = "Right" })

Appearance:Dropdown({ Name = "Target part", Values = { "Head", "Torso", "Random" }, Callback = function(value)
	print("Target part", value)
end })

Appearance:MultiDropdown({ Name = "Show on screen", Values = { "Box", "Name", "Health bar" }, Default = { "Box", "Name" }, Callback = function(values)
	print("Show on screen", table.concat(values, ", "))
end })

Appearance:ColorPicker({ Name = "Box color", Default = Color3.fromRGB(59, 130, 246), Callback = function(color)
	print("Box color", color)
end })

Appearance:Textbox({ Name = "Custom text", Placeholder = "Type here...", Callback = function(text)
	print("Custom text", text)
end })

Appearance:Stepper({ Name = "Amount", Min = 0, Max = 10, Default = 3, Callback = function(value)
	print("Amount", value)
end })

Appearance:Progress({ Name = "Loading assets", Default = 68 })

Appearance:Keybind({ Name = "Action key", Default = Enum.KeyCode.E, Pressed = function()
	print("Action")
end })

Appearance:Button({ Name = "Notify", Primary = true, Callback = function()
	Window:Notify({ Title = "Zyper", Text = "Button pressed.", Duration = 3 })
end })

for _, name in ipairs({ "Visuals", "Movement", "World" }) do
	Window:Tab(name):SubTab("General", "General")
end

Window:Settings(Window:Tab("Settings"))
Window:LoadAutoload()
Window:Notify({ Title = "Zyper", Text = "Loaded." })
