local React = require("@packages/React")
local createElement = React.createElement
local ReactRoblox = require("@packages/ReactRoblox")
local createRoot = ReactRoblox.createRoot
local createPortal = ReactRoblox.createPortal

local apps = { require("@ui/apps/sliderTest"), require("@ui/apps/searchTest") }

-----------------------------------------

local localPlayer = game:GetService("Players").LocalPlayer
local uiContainer = localPlayer:WaitForChild("PlayerGui") :: PlayerGui

createRoot(Instance.new("Folder")):render(createElement(React.StrictMode, nil, {
	createPortal(createElement(apps[1]), uiContainer),
	createPortal(createElement(apps[2]), uiContainer),
}))
