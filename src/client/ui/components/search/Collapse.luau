local React = require("@packages/React")

local props = require("@ui/props")

local create = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local joinBindings = React.joinBindings

local useSpringProgress = require("@hooks/useSpringProgress")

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

	local progress, spring = useSpringProgress(if open then 1 else 0) -- 0 = closed .. 1 = open
	local height, setHeight = useBinding(0) -- Full height

	useEffect(function()
		spring.setGoal(if open then 1 else 0)
	end, { open })

	return create("Frame", {
		Size = joinBindings({ progress, height }):map(function(values: { number })
			return UDim2.new(1, 0, 0, math.round(values[2] * math.max(values[1], 0)))
		end),
		LayoutOrder = properties.LayoutOrder,
		ZIndex = properties.ZIndex,

		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		create("Frame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,

			[React.Change.AbsoluteSize] = function(rbx: Frame)
				setHeight(rbx.AbsoluteSize.Y)
			end,
		}, {
			create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			-- FADE
			create(React.Fragment, nil, properties.children),
		}),
	})
end

return Collapse
