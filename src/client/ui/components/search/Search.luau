local React = require("@packages/React")

local commonConfig = require("@ui/config")
local config = commonConfig.search
local font = commonConfig.font
local props = require("@ui/props")

local create = React.createElement

local useEffect = React.useEffect
local useState = React.useState

-----------------------------------------

type Properties = props.T & {
	--[[
        Uncontrolled initial text (Optional)
    ]]
	Default: string?,
	--[[
        Controlled text (Optional)
    ]]
	Value: string?,
	--[[
        Placeholder text, "Search" by default (Optional)
    ]]
	PlaceholderText: string?,
	--[[
        Removes the own background so it can sit inside another panel (Optional)
    ]]
	Transparent: boolean?,
	--[[
        Callback when the text changes (Optional)
    ]]
	onChanged: ((string) -> ())?,
	--[[
        Callback when the right icon is pressed (Optional)
    ]]
	onIconActivated: (() -> ())?,
}

local function Search(properties: Properties)
	-- Determine the initial text based on the provided properties
	local initialValue = ""
	if properties.Value ~= nil then
		initialValue = properties.Value
	elseif properties.Default ~= nil then
		initialValue = properties.Default
	end

	local text, setText = useState(initialValue)

	-- Sync with external value if provided
	useEffect(function()
		if properties.Value ~= nil then
			setText(properties.Value)
		end
	end, { properties.Value })

	return create("Frame", {
		Size = properties.Size or UDim2.new(1, 0, 0, config.height),

		Position = properties.Position,
		AnchorPoint = properties.AnchorPoint,
		LayoutOrder = properties.LayoutOrder,
		ZIndex = properties.ZIndex,

		BackgroundColor3 = config.backgroundColor,
		BackgroundTransparency = if properties.Transparent then 1 else 0,
	}, {
		create("UICorner", {
			CornerRadius = UDim.new(0, config.cornerRadius),
		}),
		create("UIPadding", {
			PaddingLeft = UDim.new(0, config.paddingX),
			PaddingRight = UDim.new(0, config.paddingX),
		}),
		-- Magnifier
		create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0.0, 0.5),
			Size = UDim2.fromScale(config.iconSize, config.iconSize),
			BackgroundTransparency = 1,
			Image = config.searchIcon,
			ImageColor3 = config.iconColor,
		}, {

			create("UIAspectRatioConstraint", {
				AspectRatio = 1,
				DominantAxis = Enum.DominantAxis.Height,
			}),
		}),
		-- Input
		create("TextBox", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 1),
			BackgroundTransparency = 1,

			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = text,
			PlaceholderText = properties.PlaceholderText or "Search",
			PlaceholderColor3 = config.placeholderColor,
			TextColor3 = config.textColor,
			FontFace = font,
			TextScaled = true,

			[React.Change.Text] = function(rbx: TextBox)
				if rbx.Text == text then
					return
				end

				setText(rbx.Text)
				if properties.onChanged then
					properties.onChanged(rbx.Text)
				end
			end,
		}, {
			create("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
			}),
		}),
		-- Filter icon
		create("ImageButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(config.iconSize, config.iconSize),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Image = config.filterIcon,
			ImageColor3 = config.iconColor,
			ZIndex = 2,

			[React.Event.Activated] = function()
				if properties.onIconActivated then
					properties.onIconActivated()
				end
			end,
		}, {

			create("UIAspectRatioConstraint", {
				AspectRatio = 1,
				DominantAxis = Enum.DominantAxis.Height,
			}),
		}),
	})
end

return Search
