local tools = require("@ui/tools")
local linearGradient = tools.linearGradient

local idleColor = Color3.fromHex("5b6068")
local whiteColor = Color3.fromHex("ffffff")

return {
	font = Font.new("rbxasset://fonts/families/BuilderExtended.json", Enum.FontWeight.SemiBold),

	whiteColor = whiteColor,
	idleColor = idleColor,

	toggleSlider = {
		aspectRatio = 2.15, --! Estimated value
		thumbPadding = 0.12,
		thumbWidth = 0.565, --! Estimated value
		thumbColor = whiteColor,
		enabledColor = Color3.fromHex("55ff7f"),
		disabledColor = Color3.fromHex("#7c7c7c"),
		enabledGradient = linearGradient(whiteColor, Color3.fromHex("#9f9f9f")),
		disabledGradient = linearGradient(whiteColor, Color3.fromHex("#686868")),
	},

	search = {
		height = 50,
		paddingX = 6,
		iconSize = 0.85,
		cornerRadius = 12,
		backgroundColor = Color3.fromHex("252a2d"),
		textColor = whiteColor,
		placeholderColor = idleColor,
		iconColor = idleColor,
		searchIcon = "rbxassetid://118685771787843",
		filterIcon = "rbxassetid://125905994976657",
	},

	tree = {
		paddingX = 14,
		dividerColor = Color3.fromHex("33363c"),
		dividerHeight = 2,
	},
}
