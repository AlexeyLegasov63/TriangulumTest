local RunService = game:GetService("RunService")

local React = require("@packages/React")

local config = require("@ui/config").toggleSlider
local props = require("@ui/props")

local create = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local useSpringProgress = require("@hooks/useSpringProgress")

local travelWidth = 1 - config.thumbWidth

-----------------------------------------

type Properties = props.T & {
	--[[
        Uncontrolled initial value (Optional)
    ]]
	Default: boolean?,
	--[[
        Controlled value (Optional)
    ]]
	Value: boolean?,
	--[[
        Callback when the value changes (Optional)
    ]]
	onChanged: ((boolean) -> ())?,
}

local function ToggleSwitch(properties: Properties)
	-- Determine the initial value of the switch based on the provided properties
	local initialValue = false
	if properties.Value ~= nil then
		initialValue = properties.Value
	elseif properties.Default ~= nil then
		initialValue = properties.Default
	end

	-- Position of the thumb, 0..1
	local progress, spring = useSpringProgress(if initialValue then 1 else 0)

	-- Create references for the track, thumb, and drag detector
	local trackRef = useRef(nil :: TextButton?) -- Clickable track
	local railRef = useRef(nil :: Frame?) -- Rail that bounds the thumb's movement
	local thumbRef = useRef(nil :: Frame?) -- The thumb itself
	local detectorRef = useRef(nil :: UIDragDetector?)

	-- Other state variables for managing drag behavior
	local valueRef = useRef(initialValue) -- Store the current value of the switch for reference in callbacks
	local onChangedRef = useRef(properties.onChanged or function() end) -- Default to a no-op function if onChanged is not provided

	-- For cuteee anmation
	local dragRef = useRef({
		startProgress = 0,
		lastProgress = 0,
		lastTime = 0,
		velocity = 0,
	})

	-- Sync with external value if provided
	useEffect(function()
		if properties.Value ~= nil then
			valueRef.current = properties.Value
		end
	end, { properties.Value })

	-- Update state
	local function update(value: boolean, velocity: number)
		spring.setGoal(if value then 1 else 0, velocity)

		if value ~= valueRef.current then
			valueRef.current = value

			local callback = onChangedRef.current
			if callback then
				callback(value)
			end
		end
	end

	-- Native drag handling
	useEffect(function()
		local rail = railRef.current
		local thumb = thumbRef.current
		local detector = detectorRef.current

		if not rail or not thumb or not detector then
			return -- No-op if the refs aren't ready yet
		end

		detector.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
		detector.DragAxis = Vector2.new(1, 0)
		detector.ResponseStyle = Enum.UIDragDetectorResponseStyle.Scale
		detector.BoundingUI = rail

		local drag = dragRef.current -- Non-null

		local connections = {
			detector.DragStart:Connect(function()
				spring.stop() -- Stop auto anim

				local current = spring.getPosition()
				drag.startProgress = current
				drag.lastProgress = current
				drag.lastTime = os.clock()
				drag.velocity = 0
			end),

			detector.DragContinue:Connect(function()
				local p = math.clamp(thumb.Position.X.Scale / travelWidth, 0, 1)
				local now = os.clock()
				local dt = now - drag.lastTime -- genial
				if dt > 0 then
					drag.velocity = drag.velocity * 0.5 + ((p - drag.lastProgress) / dt) * 0.5
				end
				drag.lastProgress = p
				drag.lastTime = now

				spring.setImmediate(p) -- Move the thumb to the new position immediately
			end),

			detector.DragEnd:Connect(function()
				local p = spring.getPosition()
				local velocity = drag.velocity

				if os.clock() - drag.lastTime > 0.08 then
					velocity = 0
				end

				local travelPixels = rail.AbsoluteSize.X * travelWidth
				local movedPixels = math.abs(p - drag.startProgress) * travelPixels

				local nextValue: boolean
				if movedPixels < 5 then -- If the drag distance is less than 5 pixels, consider it as a tap and toggle the value
					nextValue = not valueRef.current
				elseif math.abs(velocity) > 1 then
					nextValue = velocity > 0 -- If the velocity is greater than 1, decide the next value based on the direction of the drag
				else
					nextValue = p >= 0.5 -- New state
				end

				update(nextValue, velocity)
			end),
		}

		return function()
			-- Disconnect all connections
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, {})

	-- Wer weiss wo... wer weiss wie... wer weiss wann... wer weiss warum...
	return create("Frame", {
		Size = properties.Size or UDim2.fromOffset(69, 30),
		Position = properties.Position,
		AnchorPoint = properties.AnchorPoint,
		LayoutOrder = properties.LayoutOrder,
		ZIndex = properties.ZIndex,

		BackgroundTransparency = 1,
	}, {
		create("UIAspectRatioConstraint", {
			AspectRatio = config.aspectRatio,
			DominantAxis = Enum.DominantAxis.Height,
		}),
		create("TextButton", {
			ref = trackRef,

			AutoButtonColor = false,
			Selectable = false,
			Text = "",

			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = progress:map(function(p)
				return config.disabledColor:Lerp(config.enabledColor, math.clamp(p, 0, 1))
			end),

			-- Toggle the switch when the track is clicked
			[React.Event.Activated] = function()
				valueRef.current = not valueRef.current
				spring.setGoal(if valueRef.current then 1 else 0)
			end,
		}, {
			create("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			create("UIGradient", {
				Rotation = 90,
				Color = progress:map(function(p)
					p = math.clamp(p, 0, 1)
					return ColorSequence.new(
						config.disabledGradient.Keypoints[1].Value:Lerp(config.enabledGradient.Keypoints[1].Value, p),
						config.disabledGradient.Keypoints[2].Value:Lerp(config.enabledGradient.Keypoints[2].Value, p)
					)
				end),
			}),
			create("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Color = Color3.new(), -- Make border a little darker than the track
				Thickness = 0.1,
				Transparency = 0.9,
			}),
			create("UIPadding", {
				PaddingTop = UDim.new(config.thumbPadding, 0),
				PaddingBottom = UDim.new(config.thumbPadding, 0),
				PaddingLeft = UDim.new(config.thumbPadding / config.aspectRatio, 0),
				PaddingRight = UDim.new(config.thumbPadding / config.aspectRatio, 0),
			}),
			-- Rail
			create("Frame", {
				ref = railRef,

				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, {
				-- Thumb
				create("Frame", {
					ref = thumbRef,

					Active = true,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = progress:map(function(p)
						return UDim2.fromScale(math.clamp(p, 0, 1) * travelWidth, 0.5)
					end),
					Size = UDim2.fromScale(config.thumbWidth, 1),
					BackgroundColor3 = config.thumbColor,
					ZIndex = 2,
				}, {
					create("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					create("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.82, 0.82, 0.82)),
					}),
					-- Detector
					create("UIDragDetector", {
						ref = detectorRef,
					}),
				}),
			}),
		}),
	})
end

return ToggleSwitch
