local React = require("@packages/React")
local createElement = React.createElement
local ReactRoblox = require("@packages/ReactRoblox")
local createRoot = ReactRoblox.createRoot

local app1 = require("@ui/apps/sliderTest")
local app2 = require("@ui/apps/searchTest")

-----------------------------------------

local localPlayer = game:GetService("Players").LocalPlayer
local uiContainer = localPlayer:WaitForChild("PlayerGui") :: PlayerGui

createRoot(Instance.new("Folder")):render(createElement(React.StrictMode, nil, {
	ReactRoblox.createPortal(createElement(app1), uiContainer),
	ReactRoblox.createPortal(createElement(app2), uiContainer),
}))
