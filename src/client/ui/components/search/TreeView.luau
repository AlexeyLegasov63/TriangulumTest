local React = require("@packages/React")

local config = require("@ui/config").tree
local props = require("@ui/props")

local Collapse = require("./Collapse")

local create = React.createElement

-----------------------------------------

export type TreeNode = {
	--[[
        Used for search, matched against Query
    ]]
	Id: string,
	--[[
        Anything you want to show
    ]]
	Element: React.ReactNode,
}

type Properties = props.T & {
	Nodes: { TreeNode },
	--[[
        Whether the tree is open (Optional)
    ]]
	Open: boolean?,
	--[[
        Only nodes whose Id contains this text are shown (Optional)
    ]]
	Query: string?,
}

local function Tree(properties: Properties)
	local query = string.lower(properties.Query or "")

	-- The divider is the first item, so it folds away together with the tree
	local items: { [string]: React.ReactNode } = {}

	local first = true
	for index, node in properties.Nodes do
		if query ~= "" and not string.find(string.lower(node.Id), query, 1, true) then
			continue
		end

		-- Add a divider before the first node
		if not first then
			items["Divider_" .. node.Id] = create("Frame", {
				LayoutOrder = index + 2,
				Size = UDim2.new(1, -config.paddingX * 2, 0, config.dividerHeight),
				BackgroundColor3 = config.dividerColor,
				BorderSizePixel = 0,
			})
		end
		first = false

		items[node.Id] = create("Frame", {
			LayoutOrder = index + 3,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Element = node.Element,
		})
	end

	return create(Collapse, {
		Open = properties.Open,
		LayoutOrder = properties.LayoutOrder,
		ZIndex = properties.ZIndex,
	}, items)
end

return Tree
