local ToggleSwitch = require("@components/ToggleSwitch")
local React = require("@packages/React")

local commonConfig = require("@ui/config")
local config = commonConfig.search
local font = commonConfig.font

local Search = require("@components/search/Search")
local TreeView = require("@components/search/TreeView")

local create = React.createElement
local useState = React.useState

-----------------------------------------

local function node(text: string): TreeView.TreeNode
	local enabled, setEnabled = useState(true)
	return {
		Id = text,
		Element = create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 45),
			BackgroundTransparency = 1,
			Text = text .. " (Enabled: " .. tostring(enabled) .. ")",
			FontFace = font,
			TextSize = 15,
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, {
			create("UIPadding", {
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
			}),
			create(ToggleSwitch, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromScale(0.1, 0.5),
				Default = enabled,
				onChanged = setEnabled,
			}),
		}),
	}
end

local function Example()
	local nodes = { node("Animations"), node("Makeup"), node("Backgrounds") }

	local open, setOpen = useState(false)
	local query, setQuery = useState("")

	return create("ScreenGui", {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
	}, {
		create("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.3),
			Size = UDim2.fromOffset(450, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = config.backgroundColor,
			BorderSizePixel = 0,
		}, {
			create("UICorner", {
				CornerRadius = UDim.new(0, config.cornerRadius),
			}),
			create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			create(Search, {
				LayoutOrder = 1,
				Transparent = true,
				onChanged = setQuery,
				onIconActivated = function()
					setOpen(not open)
				end,
			}),
			create(TreeView, {
				LayoutOrder = 2,
				Nodes = nodes,
				Open = open,
				Query = query,
			}),
			create("UIDragDetector"),
		}),
	})
end

return Example
