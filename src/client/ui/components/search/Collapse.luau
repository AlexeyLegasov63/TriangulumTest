local React = require("@packages/React")
local ReactRipple = require("@packages/ReactRipple")

local props = require("@ui/props")

local create = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local joinBindings = React.joinBindings

local useTween = ReactRipple.useTween

-----------------------------------------

type Properties = props.T & {
	--[[
        Whether the content is expanded
    ]]
	Open: boolean?,

	children: any?,
}

local function Collapse(properties: Properties)
	local open = properties.Open == true

	-- 0 = closed .. 1 = open
	local progress, tween = useTween(if open then 1 else 0, {
		easing = "quadOut",
		duration = 0.75,
	})
	local height, setHeight = useBinding(0) -- Full height

	useEffect(function()
		tween:setGoal(if open then 1 else 0)
	end, { open })

	local animatedSize = joinBindings({ progress, height }):map(function(values: { number })
		return UDim2.new(1, 0, 0, math.round(values[2] * math.max(values[1], 0)))
	end)

	return create("Frame", {
		Size = animatedSize,
		LayoutOrder = properties.LayoutOrder,
		ZIndex = properties.ZIndex,

		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		Content = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,

			BackgroundTransparency = 1,

			[React.Change.AbsoluteSize] = function(rbx: Frame)
				setHeight(rbx.AbsoluteSize.Y)
			end,
		}, {
			Layout = create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			Children = create(React.Fragment, nil, properties.children),
		}),
	})
end

return Collapse
