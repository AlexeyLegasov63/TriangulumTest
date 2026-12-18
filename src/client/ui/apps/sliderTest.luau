local React = require("@packages/React")

local create = React.createElement
local useState = React.useState

-------------------------------

local ToggleSwitch = require("@components/ToggleSwitch")

-------------------------------

local function App()
	local enabled, setEnabled = useState(true)

	return create("ScreenGui", {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
	}, {
		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(280, 100),
			BackgroundColor3 = Color3.fromRGB(25, 27, 32),
			BorderSizePixel = 0,
		}, {
			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
			}),
			create("TextLabel", {
				Position = UDim2.fromOffset(18, 0),
				Size = UDim2.new(1, -110, 1, 0),
				BackgroundTransparency = 1,
				Text = enabled and "Feature enabled" or "Feature disabled",
				TextColor3 = Color3.fromRGB(240, 240, 245),
				TextSize = 15,
				Font = Enum.Font.GothamMedium,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			create("Frame", {
				Position = UDim2.new(1, -82, 0.5, -17),
				Size = UDim2.fromOffset(64, 34),
				BackgroundTransparency = 1,
			}, {
				create(ToggleSwitch, {
					Default = enabled,
					onChanged = setEnabled,
				}),
			}),
			create("UIDragDetector"),
		}),
	})
end

return App
